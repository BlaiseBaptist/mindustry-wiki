//! turned PRINTS ORDERS: like chosen.rs, but for every stored rotation of every gate and sorter (it sets two of the turn bits at the start), at full supply,
//! neighbours in placement order, over ORDERS building orders. A line for each print and rotation: the earliest leak, the order, the runs without a leak by tick 2000.
use sim2::{print::Print, *};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect(); let n: u64 = a[1].parse().unwrap(); let (at, of): (usize, usize) = (a[2].parse().unwrap(), a[3].parse().unwrap());
    for (li, l) in std::fs::read_to_string(&a[0]).unwrap().lines().enumerate() { if li % of != at { continue }
        let p = Print::parse(l).unwrap(); let gs: Vec<usize> = (0..p.tiles.len()).filter(|&i| matches!(p.tiles[i].block, Block::Overflow | Block::Underflow | Block::Sorter | Block::InvertedSorter)).collect();
        for r in 0..4usize.pow(gs.len() as u32) {
            let mut v = p.clone(); for (k, &g) in gs.iter().enumerate() { v.tiles[g].rot = r / 4usize.pow(k as u32) % 4 } for i in &mut v.inlets { i.rate = 11.0 }
            let mut best = (9999u64, 0); let mut none = 0; let mut worst = 0;
            for h in 0..n { let q = v.reordered(Neighbors::Shuffled(h)); let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Placed, power_first: true, ..Options::default() };
                let mut w = q.world(&o).unwrap(); let mut leak = 0; for t in 1..=2000 { w.tick(); if w.delivered(0) + w.delivered(1) > 0 { leak = t; break } }
                if leak == 0 { none += 1 } else { worst = worst.max(leak); if leak < best.0 { best = (leak, h) } } }
            println!("{li} rot {r}/{} tick {} order {} worst {worst} none {none}", 4usize.pow(gs.len() as u32), best.0, best.1);
        } }
}
