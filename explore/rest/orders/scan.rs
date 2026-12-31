use sim2::{print::{Inlet, Outlet, Print}, *}; use std::collections::HashSet;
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
// scan CASES: hub cases, sand 11, coal rates; per luck: distinct sampled states until the leak, latest leak (new order each tick)
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l); let mut best = vec![];
        for &c in &[5.5, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0] { for k in 0..80u64 {
            let mut q = p.clone(); for i in &mut q.inlets { i.rate = if i.item == SAND { 11.0 } else { c } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
            let mut seen: HashSet<(u32, Vec<Vec<u32>>)> = HashSet::new(); let mut late = 0; let mut sil = 0;
            for h in 0..10u64 { let mut w = q.world(&o).unwrap();
                for t in 1..=1200u64 { w.shuffle(h * 7919 + t * 31 + 5); w.tick(); late = late.max(t); if w.delivered(0) + w.delivered(1) > 0 { break } let mut g = w.state_groups(); g.pop(); seen.insert((t as u32, g)); } sil = sil.max(w.delivered(2)); }
            best.push((late, seen.len(), c, k, sil));
        } }
        best.sort_by(|a, b| a.partial_cmp(b).unwrap()); let e = best[0]; best.sort_by(|a, b| a.1.cmp(&b.1)); println!("{name} {} | earliest {e:?} | fewest {:?}", if p.inlets.iter().any(|i| i.item == SAND && i.x == 8) { "sand@Y" } else { "coal@Y" }, &best[..2]);
    }
}
