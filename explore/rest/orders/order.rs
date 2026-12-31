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
// order CASES: for every design (second outlets too) the building order, lucks and rates (sampled) with the fewest visits until raw items reach a void.
// Rates are whole and at least what four smelters at 5 silicon/s use: sand 10 or 11, coal 5 or 11 (30 where the inlet is a phase conveyor).
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l); let mut best: Option<(u64, f64, f64, u64, u64, usize)> = None; let mut none = 0; let mut runs = 0;
        let top = if name.contains(" C ") { 30.0 } else { 11.0 };
        for &(s, c) in &[(10.0, 5.0), (11.0, 5.0), (10.0, top), (top, 5.0), (top, top), (11.0, 11.0)] { for h in 0..8u64 { for k in 0..12u64 {
            let mut q = p.reordered(Neighbors::Shuffled(100 + h)); for i in &mut q.inlets { i.rate = if i.item == SAND { s } else { c } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
            let Ok(mut w) = q.world(&o) else { continue }; let n = q.site(&o).unwrap().0.places.len(); runs += 1; let mut leak = 0;
            for t in 1..=3000 { w.tick(); if w.delivered(0) + w.delivered(1) > 0 { leak = t; break } }
            if leak == 0 { none += 1 } else if best.map_or(true, |b| leak < b.0) { best = Some((leak, s, c, h, k, n)) }
        } } }
        println!("{name} | {} | runs {runs} without a leak by tick 3000: {none}", best.map_or("NEVER".into(), |b| format!("tick {} sand {} coal {} order {} luck {} blocks {}", b.0, b.1, b.2, b.3, b.4, b.5)));
    }
}
