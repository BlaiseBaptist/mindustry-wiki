//! Every recorded trace and every measured print in tests/fixtures.
use sim2::json::Json;
use sim2::print::Print;
use sim2::*;
use std::path::{Path, PathBuf};

fn fixtures() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../../tests/fixtures")
}

fn fnv(s: &str) -> u32 {
    s.bytes().fold(0x811c9dc5, |h, b| (h ^ b as u32).wrapping_mul(0x01000193))
}

/// The bytes of a base64 string.
fn bytes(s: &str) -> Vec<u8> {
    const A: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let (mut out, mut acc, mut n) = (vec![], 0u32, 0);
    for c in s.bytes().filter(|&c| c != b'=') {
        acc = acc << 6 | A.iter().position(|&a| a == c).unwrap() as u32;
        n += 6;
        if n >= 8 {
            n -= 8;
            out.push((acc >> n) as u8);
        }
    }
    out
}

/// The core line of tests/model-traces.mjs.
fn core(w: &World, site: &Site, before: &(u64, Vec<u64>)) -> String {
    let groups = w.state_groups();
    let fed = w.fed();
    let mut s = format!("{} {} {} ", w.delivered(SILICON) - before.0, fed[0] - before.1[0], fed[1] - before.1[1]);
    for (p, g) in site.places.iter().zip(&groups) {
        if p.block.is_belt() {
            let n = g[0] as usize;
            let items: Vec<String> =
                (0..n).rev().map(|i| format!("{}{:08x}", b" acs"[g[1 + 2 * i] as usize] as char, g[2 + 2 * i])).collect();
            s += &format!("B{}/{:08x}/{} ", items.join(","), g[2 * n + 1], g[2 * n + 3]);
        } else if p.block == Block::Smelter {
            s += &format!("S{}/{}/{}/{:08x}/{}/{} ", g[COAL as usize], g[SAND as usize], g[SILICON as usize], g[KINDS], g[KINDS + 1], g[KINDS + 2]);
        }
    }
    let order = groups.last().unwrap();
    let list: Vec<String> = order[1..=order[0] as usize].iter().map(|i| i.to_string()).collect();
    s + "o" + &list.join(",")
}

#[test]
fn recorded_traces() {
    let json = Json::parse(&std::fs::read_to_string(fixtures().join("traces/silicon.json")).unwrap()).unwrap();
    let Some(Json::Obj(traces)) = json.get("traces") else { panic!() };
    let mut compared = 0;
    for (name, t) in traces {
        let Some(builds) = t.get("builds").and_then(Json::arr) else { continue };
        let mut site = Site::default();
        let mut near = vec![];
        let ints = |j: &Json| j.str().unwrap().split(',').filter_map(|n| n.parse::<usize>().ok()).collect::<Vec<_>>();
        for b in builds {
            let b = b.arr().unwrap();
            // The trial's power source is a node to everything that matters here.
            let block = b[1].str().unwrap();
            let block = if block == "power-source" { Block::Node } else { Block::parse(block).unwrap() };
            let n = |i: usize| b[i].num().unwrap() as i32;
            site.places.push(Place::new(block, n(2), n(3), n(4) as usize));
            near.push(ints(&b[5]));
        }
        for (i, b) in builds.iter().enumerate() {
            if site.places[i].block == Block::Node {
                let tile = |j: usize| (site.places[j].x, site.places[j].y);
                // Links are recorded at both ends; naming one twice would remove it.
                let links = ints(&b.arr().unwrap()[6]).into_iter().filter(|&j| site.places[j].block != Block::Node || j > i);
                site.places[i].links = Some(links.map(tile).collect());
            }
        }
        // Links between nodes are only named by the first, or its partner would clear them.
        let role = |r: &str| builds.iter().position(|b| b.arr().unwrap()[0].str() == Some(r)).unwrap();
        site.grid.push(role("source"));
        let last = role("source");
        site.places[last].links = None;
        for (role_, item, rate) in [("feed-coal", COAL, 1.5), ("feed-sand", SAND, 3.0)] {
            let back = role(role_);
            let (x, y) = (site.places[back].x + 1, site.places[back].y);
            let entry = site.places.iter().position(|p| (p.x, p.y) == (x, y)).unwrap();
            site.feeds.push(Feed { entry, back, item, rate });
        }
        let feed = if name.contains("float feed") { FeedCount::Float } else { FeedCount::Exact };
        let mut w = World::with_neighbors(&site, &Options { feed, ..Options::default() }, near).unwrap();
        for (tick, want) in bytes(t.get("hashes").unwrap().str().unwrap()).chunks(4).enumerate() {
            let before = (w.delivered(SILICON), w.fed());
            w.tick();
            let line = core(&w, &site, &before);
            assert_eq!(fnv(&line), u32::from_be_bytes(want.try_into().unwrap()), "{name}, tick {}: {line}", tick + 1);
        }
        compared += 1;
    }
    assert_eq!(compared, 21);
}

fn prints(dir: &Path, out: &mut Vec<PathBuf>) {
    for e in std::fs::read_dir(dir).unwrap() {
        let p = e.unwrap().path();
        if p.is_dir() {
            prints(&p, out);
        } else {
            out.push(p);
        }
    }
}

/// The results measured in the real game, 20 minutes each.
#[test]
fn measured_prints() {
    let mut files = vec![];
    prints(&fixtures().join("banks"), &mut files);
    assert!(files.len() >= 35);
    for f in files {
        let name = f.file_stem().unwrap().to_str().unwrap();
        let print = Print::parse(&std::fs::read_to_string(&f).unwrap()).unwrap();
        let want = match name {
            "unlinked-nodes" | "source-touch" => "unpowered",
            _ if name.ends_with("titanium-conveyor-1.5") || name.ends_with("titanium-conveyor-1.6") || name.ends_with("titanium-conveyor-3") => "wrong item",
            "beltfirst-conveyor-1.6" | "smelterfirst-conveyor-1.6" => "wrong item",
            _ => "ok",
        };
        for neighbors in [Neighbors::Placed, Neighbors::Reversed] {
            for feed in [FeedCount::Float, FeedCount::Exact] {
                let r = print.measure(&Options { feed, neighbors, ..Options::default() }, 1200).unwrap();
                assert_eq!(r.status, want, "{name} {feed:?} {neighbors:?}: {r:?}");
            }
        }
    }
}
