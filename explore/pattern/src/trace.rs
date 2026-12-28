//! Checks sim.rs against the recorded v160.9 game traces in
//! tests/fixtures/traces/silicon.json (format: tests/model-traces.mjs).
//! Each tick's core line is rebuilt in the game's numbering and float bits and
//! its FNV-1a hash compared with the recording.
use crate::sim::*;
use serde_json::Value;

fn fnv(s: &str) -> u32 {
    let mut h: u32 = 0x811c9dc5;
    for b in s.encode_utf16() {
        h = (h ^ b as u32).wrapping_mul(0x01000193);
    }
    h
}

fn b64(s: &str) -> Vec<u8> {
    let t = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    let mut out = vec![];
    let (mut acc, mut bits) = (0u32, 0);
    for c in s.bytes() {
        if c == b'=' {
            break;
        }
        let v = t.iter().position(|&x| x == c).unwrap() as u32;
        acc = acc << 6 | v;
        bits += 6;
        if bits >= 8 {
            bits -= 8;
            out.push((acc >> bits) as u8);
        }
    }
    out
}

struct Build {
    role: String,
    block: String,
    x: i32,
    y: i32,
    rot: i32,
    near: Vec<usize>,
    links: Vec<usize>,
}

fn list(s: &str) -> Vec<usize> {
    if s == "-" { vec![] } else { s.split(',').map(|v| v.parse().unwrap()).collect() }
}

fn size(b: &str) -> i32 {
    if b == "silicon-smelter" { 2 } else { 1 }
}

fn covers(b: &Build, x: i32, y: i32) -> bool {
    let n = size(&b.block);
    b.x <= x && x < b.x + n && b.y <= y && y < b.y + n
}

fn front(rot: i32, x: i32, y: i32) -> (i32, i32) {
    match rot {
        0 => (x + 1, y),
        1 => (x, y + 1),
        2 => (x - 1, y),
        _ => (x, y - 1),
    }
}

/// How an item moving in direction `moving` meets a belt facing `facing`.
pub fn meet(k: usize, moving: i32, facing: i32) -> Exit {
    if moving == facing {
        Exit::Into { cell: k, side: false }
    } else if (moving - facing).abs() == 2 {
        Exit::Wall
    } else {
        Exit::Into { cell: k, side: true }
    }
}

/// Direction from a smelter at (x, y) to a 1x1 tile touching it, if it touches.
pub fn touch(x: i32, y: i32, bx: i32, by: i32) -> Option<i32> {
    let iny = by >= y && by < y + 2;
    let inx = bx >= x && bx < x + 2;
    if bx == x + 2 && iny {
        Some(0)
    } else if by == y + 2 && inx {
        Some(1)
    } else if bx + 1 == x && iny {
        Some(2)
    } else if by + 1 == y && inx {
        Some(3)
    } else {
        None
    }
}

fn hex(f: f32) -> String {
    format!("{:08x}", f.to_bits())
}

fn letter(i: Item) -> char {
    match i {
        Item::Coal => 'c',
        Item::Sand => 'a',
        Item::Silicon => 's',
    }
}

pub fn validate(path: &str, verbose: bool) -> (usize, usize, Vec<String>) {
    let text = std::fs::read_to_string(path).expect("fixture");
    let v: Value = serde_json::from_str(&text).unwrap();
    let traces = v["traces"].as_object().unwrap();
    let (mut ok, mut total) = (0, 0);
    let mut notes = vec![];
    for (name, t) in traces {
        // As in model-traces.mjs: skip the rejected print, Sim.java's float feeds and the auto-linked one.
        if t.get("rejected").is_some() || name.contains("float feed") || name.contains("auto-linked") {
            continue;
        }
        total += 1;
        let builds: Vec<Build> = t["builds"]
            .as_array()
            .unwrap()
            .iter()
            .map(|b| Build {
                role: b[0].as_str().unwrap().into(),
                block: b[1].as_str().unwrap().into(),
                x: b[2].as_i64().unwrap() as i32,
                y: b[3].as_i64().unwrap() as i32,
                rot: b[4].as_i64().unwrap() as i32,
                near: list(b[5].as_str().unwrap()),
                links: list(b[6].as_str().unwrap()),
            })
            .collect();
        let tiles: Vec<usize> = (0..builds.len()).filter(|&i| builds[i].role == "tile").collect();
        let at = |x: i32, y: i32| tiles.iter().copied().find(|&i| covers(&builds[i], x, y));
        let out = builds.iter().position(|b| b.role == "out").unwrap();
        let node = tiles.iter().copied().find(|&i| builds[i].block == "power-node");
        let mut parts = vec![];
        for (i, b) in builds.iter().enumerate() {
            let speed = if b.block == "titanium-conveyor" { titanium_speed() } else { conveyor_speed() };
            let p = match b.block.as_str() {
                "conveyor" | "titanium-conveyor" if b.role == "tile" => {
                    let (fx, fy) = front(b.rot, b.x, b.y);
                    if (fx, fy) == (builds[out].x, builds[out].y) {
                        Part::Track { speed, exit: Exit::Sink, aligned: false }
                    } else {
                        match at(fx, fy) {
                            None => Part::Track { speed, exit: Exit::Wall, aligned: false },
                            Some(k) => match builds[k].block.as_str() {
                                "silicon-smelter" => Part::Track { speed, exit: Exit::Into { cell: k, side: false }, aligned: false },
                                "power-node" => Part::Track { speed, exit: Exit::Wall, aligned: false },
                                _ => {
                                    let e = meet(k, b.rot, builds[k].rot);
                                    let aligned = matches!(e, Exit::Into { side: false, .. });
                                    Part::Track { speed, exit: e, aligned }
                                }
                            },
                        }
                    }
                }
                "conveyor" => Part::Track { speed, exit: Exit::Wall, aligned: false },
                "silicon-smelter" => {
                    let mut outs = vec![];
                    for &k in &tiles {
                        let o = &builds[k];
                        if o.block == "conveyor" || o.block == "titanium-conveyor" {
                            if let Some(r) = touch(b.x, b.y, o.x, o.y) {
                                let e = meet(k, r, o.rot);
                                if e != Exit::Wall {
                                    outs.push(e)
                                }
                            }
                        }
                    }
                    // The model's power rule: the node touches it or links to it.
                    let powered = node.map_or(false, |n| {
                        touch(b.x, b.y, builds[n].x, builds[n].y).is_some() || builds[n].links.contains(&i)
                    });
                    let _ = &b.near;
                    Part::Oven { powered, outs }
                }
                _ => Part::Fixed,
            };
            parts.push(p);
        }
        let port_of = |role: &str| {
            let f = builds.iter().find(|b| b.role == role).unwrap();
            let (fx, fy) = front(f.rot, f.x, f.y);
            at(fx, fy).unwrap()
        };
        let feeds = vec![
            Feed { port: port_of("feed-coal"), item: Item::Coal, num: 1, den: 40, side: false },
            Feed { port: port_of("feed-sand"), item: Item::Sand, num: 1, den: 20, side: false },
        ];
        let m = Machine { parts, feeds, timing: Timing::Float };
        let order = list(t["group"].as_str().unwrap());
        let mut s = m.start(order);
        let hashes = b64(t["hashes"].as_str().unwrap());
        let ticks = hashes.len() / 4;
        let mut first_diff = 0;
        let mut any_silicon = false;
        for tick in 1..=ticks {
            let r = m.step(&mut s);
            any_silicon |= r.silicon > 0;
            let mut line = format!("{} {} {} ", r.silicon, r.fed[0], r.fed[1]);
            for (i, b) in builds.iter().enumerate() {
                match s.cells[i] {
                    Cell::Belt { items, len, low, nap } => {
                        line.push('B');
                        for k in 0..len as usize {
                            if k > 0 {
                                line.push(',')
                            }
                            line.push(letter(items[k].0));
                            line += &hex(items[k].1);
                        }
                        line += &format!("/{}/{} ", hex(low), nap);
                    }
                    Cell::Smelt { coal, sand, made, progress, turn } => {
                        let Part::Oven { outs, .. } = &m.parts[i] else { unreachable!() };
                        let pos = if turn == 0 {
                            0
                        } else {
                            let Exit::Into { cell, .. } = outs[turn as usize - 1] else { unreachable!() };
                            (b.near.iter().position(|&n| n == cell).unwrap() + 1) % b.near.len()
                        };
                        line += &format!("S{}/{}/{}/{}/{}/{} ", coal, sand, made, hex(progress), pos, s.clock);
                    }
                    Cell::Still => {}
                }
            }
            line.push('o');
            line += &s.order.iter().map(|o| o.to_string()).collect::<Vec<_>>().join(",");
            if s.fault {
                line += " fault";
            }
            let want = u32::from_be_bytes([hashes[4 * (tick - 1)], hashes[4 * tick - 3], hashes[4 * tick - 2], hashes[4 * tick - 1]]);
            if fnv(&line) != want {
                first_diff = tick;
                if verbose {
                    let shown = t["states"].get(&tick.to_string()).map(|x| x[1].to_string()).unwrap_or_default();
                    eprintln!("{name}: tick {tick}\n  sim  {line}\n  game {shown}");
                }
                break;
            }
        }
        if first_diff == 0 {
            ok += 1;
            notes.push(format!("{name}: all {ticks} ticks match"));
        } else if name == "powered by the source" && !any_silicon {
            notes.push(format!("{name}: differs from tick {first_diff} as model/MACHINE.md expects (trial's source powers the smelter); sim delivers nothing"));
        } else {
            notes.push(format!("{name}: FIRST DIFFERENCE at tick {first_diff}"));
        }
    }
    (ok, total, notes)
}
