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
// turns CASES N PART: like pick, for every start of the gates that can matter. A gate's rotation sets its bit for items
// moving east (rotation 1, 3) and north (rotation 2, 3). Two rotations that never change the time of the leak in the N orders tried
// share a run. Prints one line a run: line of the case, its name, rotation of each gate, tick, order.
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect(); let n: u64 = a[1].parse().unwrap(); let part: usize = a[2].parse().unwrap(); let mut total = 0;
    for (at, l) in std::fs::read_to_string(&a[0]).unwrap().lines().enumerate().filter(|x| x.0 % 4 == part) {
        let (name, p) = load(l);
        let gates: Vec<(i32, i32)> = p.tiles.iter().filter(|t| matches!(t.block, Block::Overflow | Block::Underflow)).map(|t| (t.x, t.y)).collect();
        let run = |rots: &[usize], h: u64| -> (u64, String, usize) {
            let mut q = p.reordered(if h == 0 { Neighbors::Placed } else { Neighbors::Shuffled(h) });
            for t in &mut q.tiles { if let Some(g) = gates.iter().position(|g| *g == (t.x, t.y)) { t.rot = rots[g] } }
            for i in &mut q.inlets { i.rate = if p.tiles.iter().any(|t| t.block == Block::Phase && t.x == i.x && t.y == i.y) { 30.0 } else { 11.0 } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Placed, power_first: true, ..Options::default() };
            let mut w = q.world(&o).unwrap(); let m = q.site(&o).unwrap().0.places.len();
            for t in 1..=1500 { w.tick(); if w.delivered(0) + w.delivered(1) > 0 { return (t, q.tiles.iter().map(|t| format!("{},{}", t.x, t.y)).collect::<Vec<_>>().join(" "), m) } }
            (9999, String::new(), m)
        };
        // which of the two bits of each gate changes anything
        let mut bits: Vec<Vec<usize>> = vec![];
        for g in 0..gates.len() {
            let same = |r: usize| (0..24u64).all(|h| (0..4usize).all(|o| { let mut x = vec![o; gates.len()]; x[g] = 0; let mut y = x.clone(); y[g] = r; run(&x, h).0 == run(&y, h).0 }));
            let (east, north) = (!same(1), !same(2)); bits.push(match (north, east) { (false, false) => vec![0], (true, false) => vec![0, 2], (false, true) => vec![0, 1], _ => vec![0, 1, 2, 3] });
        }
        let mut all: Vec<Vec<usize>> = vec![vec![]];
        for b in &bits { all = all.iter().flat_map(|x| b.iter().map(move |r| { let mut y = x.clone(); y.push(*r); y })).collect() }
        for x in &all { let b = (0..=n).map(|h| run(x, h)).min().unwrap(); total += 1; println!("{at} | {name} | gates {gates:?} rot {x:?} reads {} | tick {} blocks {} | {}", bits.iter().map(|b| match b.len() { 1 => "-", 2 => if b[1] == 1 { "e" } else { "n" }, _ => "en" }).collect::<Vec<_>>().join(","), b.0, b.2, b.1) }
    }
    eprintln!("{total} runs");
}
