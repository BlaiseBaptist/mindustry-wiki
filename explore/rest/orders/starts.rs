use sim2::{print::{Inlet, Outlet, Print}, *};
fn load(l: &str) -> (String, Print) {
    let p: Vec<&str> = l.split(';').collect();
    let n = |s: &str| s.split_whitespace().map(|x| x.parse::<i32>().unwrap()).collect::<Vec<_>>();
    let nd = n(p[2]); let node = (nd[0], nd[1]);
    let mut q = Print { want: 6.0, nodes: vec![node], ..Print::default() };
    for c in n(p[1]).chunks(2) { q.tiles.push(Place::new(Block::Smelter, c[0], c[1], 0)); }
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
// starts PRINTS STARTS N PART: for each start of the gates and sorters in STARTS (static_bits.py: line of the case, x,y:rotation ...) the first of
// N tile orders with the soonest leak at full supply. Prints: line of the case | the start | tick | order.
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect(); let n: u64 = a[2].parse().unwrap(); let part: usize = a[3].parse().unwrap();
    let cases: Vec<String> = std::fs::read_to_string(&a[0]).unwrap().lines().map(|l| l.to_string()).collect();
    for (_, l) in std::fs::read_to_string(&a[1]).unwrap().lines().enumerate().filter(|x| x.0 % 4 == part) {
        let mut w = l.split_whitespace(); let at: usize = w.next().unwrap().parse().unwrap(); let (_, p) = load(&cases[at]);
        let rots: Vec<(i32, i32, usize)> = w.map(|g| { let (p, r) = g.split_once(':').unwrap(); let (x, y) = p.split_once(',').unwrap(); (x.parse().unwrap(), y.parse().unwrap(), r.parse().unwrap()) }).collect();
        let run = |h: u64| -> (u64, String) {
            let mut q = p.reordered(if h == 0 { Neighbors::Placed } else { Neighbors::Shuffled(h) });
            for t in &mut q.tiles { if let Some(g) = rots.iter().find(|g| (g.0, g.1) == (t.x, t.y)) { t.rot = g.2 } }
            for i in &mut q.inlets { i.rate = if p.tiles.iter().any(|t| t.block == Block::Phase && t.x == i.x && t.y == i.y) { 30.0 } else { 11.0 } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Placed, power_first: true, ..Options::default() };
            let mut w = q.world(&o).unwrap();
            for t in 1..=1500 { w.tick(); if w.delivered(0) + w.delivered(1) > 0 { return (t, q.tiles.iter().map(|t| format!("{},{}", t.x, t.y)).collect::<Vec<_>>().join(" ")) } }
            (9999, String::new())
        };
        let mut b = (99999, String::new()); for h in 0..n { let r = run(h); if r.0 < b.0 { b = r } }
        println!("{} | {} | {} | {}", at, l.split_once(' ').unwrap().1, b.0, b.1);
    }
}
