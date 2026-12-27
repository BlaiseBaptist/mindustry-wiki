//! Replays the recorded game traces (tests/fixtures/traces/silicon.json) with Float timing and
//! compares every tick's core line by its FNV-1a hash, as tests/model-traces.mjs does.
use base64::Engine;
use fable_whole::layout::*;
use fable_whole::sim::*;

fn fnv(s: &str) -> u32 { let mut h: u32 = 0x811c9dc5; for c in s.bytes() { h = (h ^ c as u32).wrapping_mul(0x01000193); } h }
fn bits(u: u32) -> String { format!("{:08x}", (u as f32 / 536870912.0).to_bits()) }

fn main() {
    let path = std::env::args().nth(1).unwrap_or("../../tests/fixtures/traces/silicon.json".into());
    let v: serde_json::Value = serde_json::from_str(&std::fs::read_to_string(&path).unwrap()).unwrap();
    let mut bad = 0;
    let mut checked = 0;
    for (name, t) in v["traces"].as_object().unwrap() {
        if name == "broken" || name.contains("float feed") || name.contains("auto-linked") { println!("skip   {name}"); continue; }
        let builds = t["builds"].as_array().unwrap();
        let mut tiles = vec![];
        let mut near: Vec<Vec<String>> = vec![];
        let mut node_links: Vec<usize> = vec![];
        let mut node = None;
        for b in builds {
            let b = b.as_array().unwrap();
            near.push(b[5].as_str().unwrap().split(',').map(|s| s.to_string()).collect());
            if b[0] != "tile" { continue; }
            let block = match b[1].as_str().unwrap() { "silicon-smelter" => Block::Smelter, "conveyor" => Block::Conveyor, "titanium-conveyor" => Block::Titanium, _ => Block::Node };
            if block == Block::Node { node = Some(tiles.len()); node_links = b[6].as_str().unwrap().split(',').filter_map(|s| s.parse().ok()).collect(); }
            tiles.push(Tile { block, x: b[2].as_i64().unwrap() as i32, y: b[3].as_i64().unwrap() as i32, rot: b[4].as_i64().unwrap() as u8 });
        }
        // Power as the model has it: the node touches the smelter or links to it.
        let nd = &tiles[node.unwrap()];
        let powered: Vec<bool> = tiles.iter().enumerate().map(|(i, q)| q.block == Block::Smelter && (node_links.contains(&i) || {
            let (x, y) = (q.x, q.y);
            (nd.x == x + 2 || nd.x + 1 == x) && nd.y >= y && nd.y < y + 2 || (nd.y == y + 2 || nd.y + 1 == y) && nd.x >= x && nd.x < x + 2
        })).collect();
        let (m, order) = compile_legacy(&tiles, Timing::Float, &powered, (1, 40), (1, 20));
        let mut st = m.start(order);
        let hashes = base64::engine::general_purpose::STANDARD.decode(t["hashes"].as_str().unwrap()).unwrap();
        let ticks = hashes.len() / 4;
        let mut first = 0;
        let mut total = 0;
        for tick in 1..=ticks {
            let r = m.tick(&mut st);
            total += r.silicon;
            let mut parts = vec![];
            for (i, c) in st.cells.iter().enumerate() {
                match c {
                    Cell::Belt { n, it, pos, low, nap } => {
                        let items: Vec<String> = (0..*n as usize).map(|j| format!("{}{}", ["c", "a", "s"][it[j] as usize], bits(pos[j]))).collect();
                        parts.push(format!("B{}/{}/{}", items.join(","), bits(*low), nap));
                    }
                    Cell::Smelt { coal, sand, made, progress, turn } => {
                        let outs: Vec<u32> = match &m.parts[i] { Part::Oven { outs, .. } => outs.iter().filter_map(|e| if let Exit::Into(k, _) = e { Some(*k) } else { None }).collect(), _ => vec![] };
                        let position = if *turn == 0 { 0 } else {
                            let who = outs[*turn as usize - 1].to_string();
                            (near[i].iter().position(|s| *s == who).map_or(0, |p| p + 1)) % near[i].len()
                        };
                        parts.push(format!("S{}/{}/{}/{}/{}/{}", coal, sand, made, bits(*progress), position, st.clock));
                    }
                    Cell::Still => {}
                }
            }
            let order: Vec<String> = st.order.iter().map(|i| i.to_string()).collect();
            let line = format!("{} {} {} {} o{}{}", r.silicon, r.taken[0], r.taken[1], parts.join(" "), order.join(","), if st.fault { " fault" } else { "" });
            let want = u32::from_be_bytes(hashes[(tick - 1) * 4..tick * 4].try_into().unwrap());
            if fnv(&line) != want && first == 0 {
                first = tick;
                if let Some(s) = t["states"].get(tick.to_string()) { println!("  model {line}\n  game  {}", s[1]); }
            }
        }
        let expect_diff = name == "powered by the source";
        let ok = if expect_diff { first > 0 && total == 0 } else { first == 0 };
        if !ok { bad += 1; }
        checked += 1;
        println!("{} {name}: {ticks} ticks, {}", if ok { "ok    " } else { "FAIL  " },
            if first == 0 { format!("every tick matches ({total} silicon)") } else { format!("first differs at tick {first}{}", if expect_diff { " (expected: the trial's source touches the smelter)" } else { "" }) });
    }
    println!("{checked} traces replayed, {bad} unexpected differences");
    if bad > 0 { std::process::exit(1); }
}
