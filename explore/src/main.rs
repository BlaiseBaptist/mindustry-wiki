mod layout;
mod search;
mod sim;

use layout::*;
use std::io::Read;

// Input for `trace`: cases separated by lines "CASE <ticks>", each followed by
// tiles "block x y rot [lx,ly ...]". Prints one raw model line per tick.
fn trace_mode() {
    let mut s = String::new();
    std::io::stdin().read_to_string(&mut s).unwrap();
    let mut cases: Vec<(usize, Vec<Tile>)> = vec![];
    for line in s.lines() {
        let f: Vec<&str> = line.split_whitespace().collect();
        if f.is_empty() {
            continue;
        }
        if f[0] == "CASE" {
            cases.push((f[1].parse().unwrap(), vec![]));
            continue;
        }
        let block = match f[0] {
            "silicon-smelter" => Block::Smelter,
            "conveyor" => Block::Conveyor,
            "titanium-conveyor" => Block::Titanium,
            "power-node" => Block::Node,
            b => panic!("block {}", b),
        };
        let links = f[4..]
            .iter()
            .map(|l| {
                let (a, b) = l.split_once(',').unwrap();
                (a.parse().unwrap(), b.parse().unwrap())
            })
            .collect();
        cases.last_mut().unwrap().1.push(Tile { block, x: f[1].parse().unwrap(), y: f[2].parse().unwrap(), rot: f[3].parse::<u8>().unwrap() & 3, links });
    }
    for (ticks, tiles) in cases {
        let (m, mut st) = old_machine(&tiles, Timing::Float);
        for _ in 0..ticks {
            let r = sim::tick(&m, &mut st);
            println!("{}", sim::raw_line(&m, &st, &r));
        }
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    match args.get(1).map(|s| s.as_str()) {
        Some("trace") => trace_mode(),
        Some(_) => search::cli(&args[1..]),
        None => eprintln!("usage: banks trace | search ..."),
    }
}
