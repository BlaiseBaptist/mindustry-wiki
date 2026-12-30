//! Every field of every building in every tick of tests/fixtures/traces/blocks.json, which
//! tests/block-traces.mjs documents. dumpTimer and acceptTimer are ticks since the timer fired.
use sim2::json::Json;
use sim2::print::item_id;
use sim2::*;
use std::collections::BTreeMap;

fn num(j: &Json) -> f64 {
    j.num().unwrap_or_else(|| panic!("not a number: {j:?}"))
}
fn ints(j: &Json) -> Vec<usize> {
    j.arr().unwrap().iter().map(|n| num(n) as usize).collect()
}
fn obj(j: &Json) -> &[(String, Json)] {
    match j {
        Json::Obj(o) => o,
        _ => panic!("not an object: {j:?}"),
    }
}
fn item(j: &Json) -> u32 {
    j.str().map_or(u32::MAX, |s| item_id(s) as u32)
}
fn bits(j: &Json) -> u32 {
    (num(j) as f32).to_bits()
}
fn index(j: &Json) -> u32 {
    j.num().map_or(u32::MAX, |n| n as u32)
}
/// By item, without `OTHER`.
fn counts(j: &Json) -> [u32; KINDS] {
    let mut n = [0; KINDS];
    obj(j).iter().for_each(|(k, v)| n[item_id(k) as usize] = num(v) as u32);
    n
}

/// The recorded fields in the numbers and order of `World::state_groups`.
fn wanted(block: Block, f: &BTreeMap<&str, &Json>, now: f64, w: &World, me: usize) -> Vec<u32> {
    let age = |j: &Json, cap: f64| (now - num(j)).min(cap) as u32;
    let mut v = vec![];
    match block {
        Block::Conveyor | Block::Titanium | Block::Armored => {
            let belt = f["belt"].arr().unwrap();
            v.push(belt.len() as u32);
            for i in belt.iter().rev() {
                let i = i.arr().unwrap();
                v.extend([item(&i[0]), bits(&i[1])]);
            }
            v.extend([bits(f["minitem"]), num(f["mid"]) as u32, num(f["sleep"]) as u32]);
        }
        Block::Smelter | Block::Mixer => {
            v.extend(counts(f["items"]));
            v.extend([bits(f["progress"]), num(f["cdump"]) as u32, num(f["dumpTimer"]).min(5.0) as u32]);
        }
        Block::Router | Block::Distributor => {
            v.push(item(f["lastItem"]));
            if v[0] != u32::MAX {
                v.extend([index(f["lastInput"]), (num(f["time"]).min(1.0) * 8.0) as u32]);
            }
            v.extend(counts(f["cycles"]));
        }
        Block::Junction => {
            for lane in f["sides"].arr().unwrap() {
                let lane = lane.arr().unwrap();
                v.push(lane.len() as u32);
                lane.iter().for_each(|i| v.extend([item(&i.arr().unwrap()[0]), age(&i.arr().unwrap()[1], 26.0)]));
            }
        }
        Block::Bridge | Block::Phase => {
            v.extend(counts(f["items"]));
            // The turn among items isn't recorded.
            v.extend([w.state_groups()[me][KINDS], num(f["cdump"]) as u32]);
            if block == Block::Phase {
                v.extend([num(f["counter"]) as u32, w.state_groups()[me][KINDS + 3]]);
            } else {
                let buffer = f["buffer"].arr().unwrap();
                v.extend([num(f["acceptTimer"]).min(4.0) as u32, buffer.len() as u32]);
                buffer.iter().for_each(|i| v.extend([item(&i.arr().unwrap()[0]), age(&i.arr().unwrap()[1], 74.0)]));
            }
        }
        Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow => v.push(num(f["flip"]) as u32),
        Block::Unloader => {
            v.push(bits(f["timer"]));
            let mine = w.state_groups()[me].len();
            let possible = f["possible"].arr().unwrap();
            if mine % 2 == 0 {
                // An unset one starts before the first item, as after the last. These games had 4 sand, 5 coal and 9
                // silicon only.
                v.push(match num(f["rotations"]) as u32 { 4 => SAND, 5 => COAL, 9 => SILICON, 0 => PYRATITE, n => panic!("item {n}") } as u32);
            }
            for (p, q) in possible.iter().map(|p| p.arr().unwrap()).zip(w.partners(me)) {
                v.extend([num(&p[0]) as u32, num(&p[1]) as u32]);
                assert_eq!((num(&p[2]) == 1.0, num(&p[3]) == 1.0, num(&p[4]) as f32), (q.2, q.3, q.4), "partner {q:?}");
            }
        }
        Block::Plastanium => {
            v.extend([num(f["mode"]) as u32, f["link"].num().is_some() as u32, bits(f["cooldown"]), item(f["lastItem"])]);
            v.extend(counts(f["items"]));
            v.push(num(f["cdump"]) as u32);
        }
        Block::MassDriver => {
            v.extend(counts(f["items"]));
            let mode = ["idle", "accepting", "shooting"].iter().position(|m| Some(*m) == f["mode"].str()).unwrap();
            let waiting = ints(f["waiting"]);
            v.extend([mode as u32, bits(f["angle"]), bits(f["reload"]), num(f["cdump"]) as u32, waiting.len() as u32]);
            v.extend(waiting.iter().map(|&n| n as u32));
        }
        Block::Node | Block::BigNode | Block::Void => {}
    }
    v
}

#[test]
fn block_traces() {
    let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/fixtures/traces/blocks.json");
    let json = Json::parse(&std::fs::read_to_string(path).unwrap()).unwrap();
    let traces = obj(json.get("traces").unwrap());
    assert_eq!(traces.len(), 46);
    for (name, t) in traces {
        let (mut site, mut near, mut voids, mut source) = (Site::default(), vec![], vec![], None);
        let design = t.get("design").unwrap();
        let tiles = design.get("tiles").unwrap().arr().unwrap();
        let builds: Vec<&[Json]> = t.get("builds").unwrap().arr().unwrap().iter().map(|b| b.arr().unwrap()).collect();
        for (i, b) in builds.iter().enumerate() {
            let role = b[0].str().unwrap();
            // The power source is a node to everything that matters here.
            let block = if role == "source" { Block::Node } else { Block::parse(b[1].str().unwrap()).unwrap() };
            let mut p = Place::new(block, num(&b[2]) as i32, num(&b[3]) as i32, num(&b[4]) as usize);
            if role == "tile" {
                let is = |t: &Json, k: &str, v: i32| num(t.get(k).unwrap()) as i32 == v;
                let tile = tiles.iter().find(|t| is(t, "x", p.x) && is(t, "y", p.y)).unwrap();
                p.item = tile.get("item").and_then(Json::str).map(item_id);
                p.to = tile.get("to").and_then(Json::point);
                p.links = tile.get("links").map(|l| l.arr().unwrap().iter().filter_map(Json::point).collect());
            }
            match role {
                "out" => voids.push(i),
                "source" => source = Some(i),
                _ => {}
            }
            site.places.push(p);
            near.push(ints(&b[5]));
        }
        if let Some(s) = source {
            site.grid.push(ints(&builds[s][6])[0]);
        }
        let at = |x: i32, y: i32| site.places.iter().position(|p| (p.x, p.y) == (x, y)).unwrap();
        let inlets = design.get("inlets").unwrap().arr().unwrap();
        let feeds: Vec<Feed> = inlets.iter().map(|i| {
            let (x, y) = (num(i.get("x").unwrap()) as i32, num(i.get("y").unwrap()) as i32);
            let side = ["east", "north", "west", "south"].iter().position(|s| i.get("from").unwrap().str() == Some(s)).unwrap();
            let item = item_id(i.get("item").unwrap().str().unwrap());
            Feed { entry: at(x, y), back: at(x + D4[side].0, y + D4[side].1), item, rate: num(i.get("rate").unwrap()) }
        }).collect();
        site.feeds = feeds;
        let mut w = World::with_neighbors(&site, &Options { power_first: true, ..Options::default() }, near).unwrap();
        for s in design.get("start").and_then(Json::arr).unwrap_or(&[]) {
            let b = at(num(s.get("x").unwrap()) as i32, num(s.get("y").unwrap()) as i32);
            obj(s.get("items").unwrap()).iter().for_each(|(k, n)| w.put(b, item_id(k), num(n) as u32));
        }
        let start = t.get("start").unwrap();
        let mut fields: Vec<BTreeMap<&str, &Json>> = vec![BTreeMap::new(); builds.len()];
        let mut order = ints(start.get("order").unwrap());
        for (i, f) in obj(start.get("state").unwrap()) {
            fields[i.parse::<usize>().unwrap()].extend(obj(f).iter().map(|(k, v)| (k.as_str(), v)));
        }
        let (mut fed, mut out) = (vec![0u64; inlets.len()], vec![[0u64; KINDS + 1]; voids.len()]);
        for (tick, k) in t.get("ticks").unwrap().arr().unwrap().iter().enumerate() {
            let now = tick + 1;
            w.tick();
            if let Some(o) = k.get("order") {
                order = ints(o);
            }
            if let Some(s) = k.get("state") {
                for (i, f) in obj(s) {
                    fields[i.parse::<usize>().unwrap()].extend(obj(f).iter().map(|(k, v)| (k.as_str(), v)));
                }
            }
            for i in k.get("in").and_then(Json::arr).unwrap_or(&[]) {
                fed[num(&i.arr().unwrap()[0]) as usize] += num(&i.arr().unwrap()[1]) as u64;
            }
            for o in k.get("out").and_then(Json::arr).unwrap_or(&[]) {
                out[num(&o.arr().unwrap()[0]) as usize][item(&o.arr().unwrap()[1]) as usize] += 1;
            }
            let groups = w.state_groups();
            for (i, f) in fields.iter().enumerate() {
                let block = site.places[i].block;
                if block != Block::Void {
                    let want = wanted(block, f, now as f64, &w, i);
                    assert_eq!(groups[i], want, "{name}, tick {now}: {i} {}", block.name());
                }
            }
            let mine: Vec<usize> = groups.last().unwrap()[1..=groups.last().unwrap()[0] as usize].iter().map(|&i| i as usize).collect();
            assert_eq!(mine, order, "{name}, tick {now}: update order");
            assert_eq!(w.fed(), fed, "{name}, tick {now}: inlets");
            assert_eq!(w.voids(), out, "{name}, tick {now}: outlets");
        }
    }
}
