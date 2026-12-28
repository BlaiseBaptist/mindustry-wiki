//! trim IN.json OUT.json [SEED]: takes out what a bare piece can do without. After each removal it must still serve all
//! five rates at all supplies (one order each, 600 s; LOSS items may be missing), and at the end with 4 orders of 3000 s.
//! A node keeps two free slots, so that pieces can be joined.
use search_plane::{judge::*, mini::Rng, print::outside};
use sim2::{print::Print, Block};
fn good(p: &Print, orders: u64, seconds: u64, loss: f64) -> bool {
    // Links made to and from each node.
    let nodes: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block == Block::Node).map(|t| (t.x, t.y)).collect();
    let used = |n: (i32, i32)| p.tiles.iter().filter_map(|t| t.links.as_ref().map(|l| if (t.x, t.y) == n { l.len() } else { l.iter().filter(|&&x| x == n).count() })).sum::<usize>();
    if nodes.is_empty() || !nodes.iter().any(|&n| used(n) <= 8) { return false; }
    let mut p = p.clone();
    if !p.nodes.iter().any(|n| nodes.contains(n)) { p.nodes = vec![*nodes.iter().min_by_key(|&&n| used(n)).unwrap()]; }
    let o = outside(&p);
    rates_for(p.smelters()).into_iter().rev().all(|w| serves(&o, w, orders, seconds, loss).is_none())
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let loss = std::env::var("LOSS").map_or(8.0, |x| x.parse().unwrap());
    let mut p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let mut rng = Rng(a.get(2).map_or(1, |x| x.parse().unwrap()));
    let was = p.cost();
    let mut left: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block != Block::Smelter).map(|t| (t.x, t.y))
        .filter(|&t| !p.inlets.iter().any(|i| (i.x, i.y) == t) && !p.outlets.iter().any(|o| (o.x, o.y) == t)).collect();
    
    while !left.is_empty() {
        let t = left.swap_remove(rng.below(left.len()));
        if p.tiles.iter().any(|q| q.to == Some(t)) || p.tiles.iter().any(|q| (q.x, q.y) == t && q.to.is_some_and(|to| to.1 >= p.size().1)) { continue; }
        let mut q = p.clone();

        let gone = q.tiles.iter().position(|q| (q.x, q.y) == t).unwrap();
        q.tiles.remove(gone);
        for n in &mut q.tiles { if let Some(l) = &mut n.links { l.retain(|l| *l != t); } }
        q.nodes.retain(|n| *n != t);
        if good(&q, 1, 600, loss) { p = q; }
    }
    if p.nodes.is_empty() { p.nodes = vec![p.tiles.iter().find(|t| t.block == Block::Node).map(|t| (t.x, t.y)).unwrap()]; }
    let ok = good(&p, 4, 3000, loss);
    println!("{}: cost {was} -> {}, {} unloaders, {}", a[0].rsplit('/').next().unwrap(), p.cost(), p.tiles.iter().filter(|t| t.block == Block::Unloader).count(), if ok { "passes" } else { "FAILS" });
    if ok { std::fs::write(&a[1], p.json()).unwrap(); }
}
