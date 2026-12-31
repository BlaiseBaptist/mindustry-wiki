// early CASES ORDERS LUCKS: per case and rates, over random tile orders: the first tick coal or sand leaves, best luck.
use sim2::{print::{Inlet, Outlet, Print}, *};
fn load(l: &str) -> (String, Print) {
    let p: Vec<&str> = l.split(';').collect();
    let n = |s: &str| s.split_whitespace().map(|x| x.parse::<i32>().unwrap()).collect::<Vec<_>>();
    let nd = n(p[2]); let node = (nd[0], nd[1]);
    let mut q = Print { want: 6.0, nodes: vec![node], ..Print::default() };
    for x in n(p[1]) { q.tiles.push(Place::new(Block::Smelter, x, 0, 0)); }
    let w: Vec<&str> = p[3].split_whitespace().collect();
    for c in w.chunks(6) {
        let v: Vec<i32> = c[1..].iter().map(|x| x.parse().unwrap()).collect();
        let b = match c[0] { "Phase" => Block::Phase, "Over" => Block::Overflow, "Under" => Block::Underflow, "Router" => Block::Router, "Inv" => Block::InvertedSorter, "Unl" => Block::Unloader, x => panic!("{x}") };
        let mut t = Place::new(b, v[0], v[1], 0);
        if v[2] != 9 { t.item = Some(1 - v[2] as u8) }
        if v[3] >= 0 { t.to = Some((v[3], v[4])) }
        q.tiles.push(t);
    }
    let mut t = Place::new(Block::Node, node.0, node.1, 0);
    t.links = Some(q.tiles.iter().filter(|t| matches!(t.block, Block::Smelter | Block::Phase)).map(|t| (t.x, t.y)).collect());
    q.tiles.push(t);
    for c in n(p[4]).chunks(4) { q.inlets.push(Inlet { item: 1 - c[0] as u8, x: c[1], y: c[2], from: c[3] as usize, rate: 11.0 }) }
    for c in n(p[5]).chunks(3) { q.outlets.push(Outlet { x: c[0], y: c[1], side: c[2] as usize }) }
    (p[0].to_string(), q)
}
fn old_main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (os, ls): (u64, u64) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l);
        if p.outlets.len() > 1 { continue }
        let phase = |x: i32, y: i32| p.tiles.iter().any(|t| t.x == x && t.y == y && t.block == Block::Phase);
        let mut out = format!("{name}");
        for &(sand, coal) in &[(9.2, 4.6), (9.2, 11.0), (11.0, 4.6), (11.0, 11.0), (30.0, 4.6), (9.2, 30.0), (30.0, 30.0)] {
            if p.inlets.iter().any(|i| { let r = if i.item == SAND { sand } else { coal }; r > 11.0 && !phase(i.x, i.y) }) { continue }
            let mut v = vec![]; let mut sil = 0;
            for s in 0..os {
                let mut q = p.reordered(Neighbors::Shuffled(100 + s));
                for i in &mut q.inlets { i.rate = if i.item == SAND { sand } else { coal } }
                let mut best = 6000;
                for k in 0..ls {
                    let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
                    let mut w = q.world(&o).unwrap();
                    for t in 1..best { w.tick(); if w.delivered(SAND) + w.delivered(COAL) > 0 { best = t; if s == 0 || true { sil = sil.max(w.crafts().iter().sum()) } break } }
                }
                v.push(best);
            }
            v.sort();
            out += &format!(" | s{sand} c{coal}: {} {} {} si{sil}", v[0], v[v.len() / 2], v[v.len() - 1]);
        }
        println!("{out}");
    }
}
// width CASES ORDERS LUCKS : best luck and rates per case, then the number of different states (without the order) per tick, for
// one order for the whole run and for a new order each tick.
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (os, ls): (u64, u64) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l);
        if p.outlets.len() > 1 { continue }
        let phase = |x: i32, y: i32| p.tiles.iter().any(|t| t.x == x && t.y == y && t.block == Block::Phase);
        let leaks = |w: &World| w.delivered(SAND) + w.delivered(COAL) > 0;
        let mut best = (6000, 0.0, 0.0, 0);
        for &(sand, coal) in &[(10.0, 5.0), (10.0, 11.0), (11.0, 5.0), (11.0, 11.0), (30.0, 5.0), (10.0, 30.0), (30.0, 30.0)] {
            if p.inlets.iter().any(|i| { let r = if i.item == SAND { sand } else { coal }; r > 11.0 && !phase(i.x, i.y) }) { continue }
            let mut q = p.clone();
            for i in &mut q.inlets { i.rate = if i.item == SAND { sand } else { coal } }
            for k in 0..ls {
                let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
                let mut worst = 0;
                for s in 0..6 {
                    let mut w = q.world(&o).unwrap(); w.shuffle(s + 1);
                    let mut t = 0; while t < best.0 && !leaks(&w) { w.tick(); t += 1 }
                    worst = worst.max(t);
                }
                if worst < best.0 { best = (worst, sand, coal, k) }
            }
        }
        let mut q = p.clone();
        for i in &mut q.inlets { i.rate = if i.item == SAND { best.1 } else { best.2 } }
        let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(best.3), power_first: true, ..Options::default() };
        let mut out = format!("{name} | {best:?}");
        for each in [false, true] {
            let mut seen: Vec<std::collections::HashSet<Vec<Vec<u32>>>> = vec![Default::default(); 6001];
            let (mut lo, mut hi, mut made) = (6000, 0, 0);
            for s in 0..os {
                let mut w = q.world(&o).unwrap(); w.shuffle(s + 1);
                let mut t = 0;
                while t < 1500 && !leaks(&w) {
                    if each { w.shuffle(s * 7919 + t as u64 * 31 + 5) }
                    w.tick(); t += 1;
                    let mut g = w.state_groups(); let n = g.len(); g.remove(n - 1); 
                    if s < 1500 { seen[t].insert(g); }
                }
                lo = lo.min(t); hi = hi.max(t); made = made.max(w.crafts().iter().sum::<u64>());
            }
            let ws: Vec<usize> = (1..=lo).map(|t| seen[t].len()).collect();
            out += &format!(" | each {each}: {lo}-{hi} made {made} width max {} at 60:{} 120:{} end:{}", ws.iter().max().unwrap(), ws.get(60).unwrap_or(&0), ws.get(120).unwrap_or(&0), ws[ws.len() - 1]);
        }
        println!("{out}");
    }
}
