//! Checks blocks.rs against tests/fixtures/traces/blocks.json: belt contents and positions,
//! stocks and deliveries of every building on every tick.
#[path = "../blocks.rs"]
mod blocks;
use blocks::*;
use serde_json::Value;
fn item(s: &str) -> u8 { match s { "sand" => SAND, "coal" => COAL, _ => SIL } }
fn main() {
    let v: Value = serde_json::from_str(&std::fs::read_to_string(std::env::args().nth(1).unwrap()).unwrap()).unwrap();
    let (mut good, mut bad, mut skip) = (0, 0, 0);
    'case: for (name, t) in v["traces"].as_object().unwrap() {
        let builds = t["builds"].as_array().unwrap();
        let d = &t["design"];
        let mut all = vec![];
        let mut prox = vec![];
        for b in builds {
            let (x, y) = (b[2].as_i64().unwrap() as i32, b[3].as_i64().unwrap() as i32);
            let tile = d["tiles"].as_array().unwrap().iter().find(|q| b[0] == "tile" && q["x"] == b[2] && q["y"] == b[3]);
            let it = tile.and_then(|q| q["item"].as_str()).map_or(3, item);
            let k = match b[1].as_str().unwrap() {
                "silicon-smelter" => K::Smelter,
                "conveyor" => K::Belt { speed: 0, armored: false },
                "titanium-conveyor" => K::Belt { speed: 1, armored: false },
                "armored-conveyor" => K::Belt { speed: 1, armored: true },
                "power-node" | "power-source" => K::Node,
                "item-void" => K::Sink,
                "unloader" => K::Unloader(it),
                "sorter" => K::Sorter { item: it, inv: false },
                "inverted-sorter" => K::Sorter { item: it, inv: true },
                "overflow-gate" => K::Gate { under: false },
                "underflow-gate" => K::Gate { under: true },
                "router" => K::Router,
                "junction" => K::Junction,
                "phase-conveyor" => K::Phase,
                "bridge-conveyor" => K::Bridge,
                _ => { skip += 1; println!("skip {name}"); continue 'case }
            };
            let to = tile.and_then(|q| q["to"].as_array()).map(|a| (a[0].as_i64().unwrap() as i32, a[1].as_i64().unwrap() as i32));
            all.push(Tile { k, x, y, rot: b[4].as_u64().unwrap() as u8, to });
            prox.push(b[5].as_array().unwrap().iter().map(|q| q.as_u64().unwrap() as u16).collect());
        }
        let powered: Vec<bool> = builds.iter().map(|_| !d["nodes"].as_array().unwrap().is_empty()).collect();
        let feeds: Vec<usize> = (0..builds.len()).filter(|&i| builds[i][0] == "feed").collect();
        let direct: Vec<_> = d["inlets"].as_array().unwrap().iter().zip(&feeds).map(|(i, &f)| {
            let (x, y) = (i["x"].as_i64().unwrap() as i32, i["y"].as_i64().unwrap() as i32);
            let at = all.iter().position(|t| x >= t.x && y >= t.y && x < t.x + size(t.k) && y < t.y + size(t.k)).unwrap();
            (f as u16, at as u16, item(i["item"].as_str().unwrap()), i["rate"].as_f64().unwrap())
        }).collect();
        let mut s = Sim::recorded(&all, prox, &powered, &direct);
        for q in d["start"].as_array().unwrap_or(&vec![]) {
            let at = all.iter().position(|t| q["x"] == t.x && q["y"] == t.y).unwrap();
            s.put(at, ["sand", "coal", "silicon"].map(|n| q["items"][n].as_u64().unwrap_or(0) as u8));
        }
        let mut state = t["start"]["state"].clone();
        for (n, tick) in t["ticks"].as_array().unwrap().iter().enumerate() {
            s.step();
            if let Some(o) = tick["state"].as_object() { for (i, f) in o { for (a, b) in f.as_object().unwrap() { state[i][a] = b.clone() } } }
            for i in 0..all.len() {
                let (belt, items) = s.look(i);
                let q = &state[i.to_string()];
                let ok = match all[i].k {
                    K::Belt { .. } => q["belt"].is_null() || { let w = q["belt"].as_array().unwrap(); w.len() == belt.len() && w.iter().zip(&belt).all(|(a, b)| item(a[0].as_str().unwrap()) == b.0 && a[1].as_f64().unwrap() as f32 == b.1) },
                    K::Smelter | K::Phase | K::Bridge | K::Router => q["items"].is_null() || ["sand", "coal", "silicon"].iter().zip(items).all(|(a, b)| q["items"][*a].as_u64().unwrap_or(0) == b as u64),
                    _ => true,
                };
                if !ok {
                    println!("DIFF {name}: tick {} building {i} {:?}: game {} here {:?} {:?}", n + 1, all[i].k, q, belt, items);
                    bad += 1;
                    continue 'case;
                }
            }
        }
        good += 1;
    }
    println!("{good} match, {bad} differ, {skip} skipped");
}
