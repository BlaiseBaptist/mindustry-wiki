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
// pick CASES N: at full supply (every inlet as much as its block carries), neighbours in the order of the tiles:
// of N orders of the tiles the one with the earliest leak. Prints the order as positions x,y.
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect(); let n: u64 = a[1].parse().unwrap();
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l); let mut best: Option<(u64, String, usize)> = None; let (mut none, mut own) = (0, 0);
        for h in 0..=n {
            let mut q = p.reordered(if h == 0 { Neighbors::Placed } else { Neighbors::Shuffled(h) });
            for i in 0..q.inlets.len() { let i = &mut q.inlets[i]; i.rate = if p.tiles.iter().any(|t| t.block == Block::Phase && t.x == i.x && t.y == i.y) { 30.0 } else { 11.0 } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Placed, power_first: true, ..Options::default() };
            let mut w = q.world(&o).unwrap(); let m = q.site(&o).unwrap().0.places.len(); let mut leak = 0;
            for t in 1..=1500 { w.tick(); if w.delivered(0) + w.delivered(1) > 0 { leak = t; break } }
            if h == 0 { own = leak } if leak == 0 { none += 1 } else if best.as_ref().map_or(true, |b| leak < b.0) { best = Some((leak, q.tiles.iter().map(|t| format!("{},{}", t.x, t.y)).collect::<Vec<_>>().join(" "), m)) }
        }
        match best { Some(b) => println!("{name} | tick {} blocks {} own order {own} none {none} | {}", b.0, b.2, b.1), None => println!("{name} | NEVER") }
    }
}
