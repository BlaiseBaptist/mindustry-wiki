//! chain <k> [save.json]: the 2-high chain print for k = 2..4 smelters, 6k tiles:
//!   AA^NBB.CC^     A B C smelters; 2 sorter set to sand = coal inlet (from the south);
//!   AA25BBUCC.     5 inverted sorter set to sand = sand inlet; ^ titanium conveyor = outlet;
//! N node; U unset unloader, which levels coal and sand into the next smelter (it must not touch
//! a belt, or it unloads coal and sand onto it). k = 4 adds "^DD." / ".DDU" on the left.
//! Tiles: 12 (k = 2), 20 (k = 3), 28 (k = 4).
//! TIGHT=1: the outlet of each added smelter is an unloader set to silicon above U ("AA^NBBuCC" /
//! "AA25BBUCC"), which hands silicon out to the north and never touches a belt: 18 and 24 tiles.
//! Runs it on explore/sim2: Float timing, 600 s, exact supply and coal, sand, both doubled, with
//! placed, reversed and 8 shuffled neighbour orders. Exit code 0 only if every run is "ok".
use sim2::print::{Inlet, Outlet, Print};
use sim2::{Block, Neighbors, Options, Place, COAL, SAND};
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let k: usize = a[1].parse().unwrap();
    assert!((2..=4).contains(&k));
    // core at x0..x0+5; k = 3 adds "U CC ^" on the right, k = 4 also "^ DD U" on the left
    let tight = std::env::var("TIGHT").is_ok();
    let x0: i32 = if k == 4 { 4 } else { 0 };
    let mut tiles = vec![Place::new(Block::Smelter, x0, 0, 0), Place::new(Block::Smelter, x0 + 4, 0, 0)];
    let mut s2 = Place::new(Block::Sorter, x0 + 2, 0, 0); s2.item = Some(SAND);
    let mut s5 = Place::new(Block::InvertedSorter, x0 + 3, 0, 0); s5.item = Some(SAND);
    tiles.push(s2); tiles.push(s5);
    tiles.push(Place::new(Block::Titanium, x0 + 2, 1, 1));
    let mut outlets = vec![Outlet { x: x0 + 2, y: 1, side: 1 }];
    let mut links = vec![(x0, 0)];
    if k >= 3 {
        tiles.push(Place::new(Block::Unloader, x0 + 6, 0, 0));
        tiles.push(Place::new(Block::Smelter, x0 + 7, 0, 0)); links.push((x0 + 7, 0));
        if tight { let mut u = Place::new(Block::Unloader, x0 + 6, 1, 0); u.item = Some(sim2::SILICON); tiles.push(u); outlets.push(Outlet { x: x0 + 6, y: 1, side: 1 }); }
        else { tiles.push(Place::new(Block::Titanium, x0 + 9, 1, 1)); outlets.push(Outlet { x: x0 + 9, y: 1, side: 1 }); }
    }
    if k == 4 {
        tiles.push(Place::new(Block::Unloader, 3, 0, 0));
        tiles.push(Place::new(Block::Smelter, if tight { 1 } else { 1 }, 0, 0)); links.push((1, 0));
        if tight { let mut u = Place::new(Block::Unloader, 3, 1, 0); u.item = Some(sim2::SILICON); tiles.push(u); outlets.push(Outlet { x: 3, y: 1, side: 1 }); }
        else { tiles.push(Place::new(Block::Titanium, 0, 1, 1)); outlets.push(Outlet { x: 0, y: 1, side: 1 }); }
    }
    let mut n = Place::new(Block::Node, x0 + 3, 1, 0); n.links = Some(links); tiles.push(n);
    let print = Print { name: format!("k{k} chain"), tiles,
        inlets: vec![Inlet { item: COAL, x: x0 + 2, y: 0, from: 3, rate: 1.5 * k as f64 }, Inlet { item: SAND, x: x0 + 3, y: 0, from: 3, rate: 3.0 * k as f64 }],
        outlets, nodes: vec![(x0 + 3, 1)], want: 1.5 * k as f64 };
    let (w, h) = print.size();
    println!("{}: {w}x{h} = {} tiles, cost {}", print.name, w * h, print.cost());
    let mut bad = 0;
    let mut orders = vec![Neighbors::Placed, Neighbors::Reversed]; for s in 1..=8 { orders.push(Neighbors::Shuffled(s)); }
    for nb in orders { for (cm, sm) in [(1.0, 1.0), (2.0, 1.0), (1.0, 2.0), (2.0, 2.0)] {
        let mut p = print.clone(); p.inlets[0].rate *= cm; p.inlets[1].rate *= sm;
        match p.measure(&Options { neighbors: nb, ..Options::default() }, 600) {
            Ok(r) => { if r.status != "ok" { bad += 1; if bad <= 3 { println!("  {nb:?} coal x{cm} sand x{sm}: {} {:.3}/s {:?} {:?}", r.status, r.rate, r.smelters, r.problems); } } }
            Err(e) => { bad += 1; println!("  {nb:?}: error {e}"); } } } }
    println!("{}", if bad == 0 { "every run ok: 10 neighbour orders x 4 supplies x 600 s" } else { "FAILS" });
    if let Some(f) = a.get(2) { std::fs::write(f, print.json()).unwrap(); }
    std::process::exit(if bad == 0 { 0 } else { 1 });
}
