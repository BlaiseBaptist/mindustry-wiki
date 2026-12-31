//! leaves PRINTS ORDERS AT OF: the runs a proof by running needs for each print. For each building order: which of the two turn bits a stored rotation sets, for each gate
//! and sorter, change anything before a raw item lies on an outlet belt; the runs are then 2^(those bits). The order with the least runs times ticks is taken.
use sim2::{print::Print, *};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect(); let n: u64 = a[1].parse().unwrap(); let (at, of): (usize, usize) = (a[2].parse().unwrap(), a[3].parse().unwrap());
    for (li, l) in std::fs::read_to_string(&a[0]).unwrap().lines().enumerate() { if li % of != at { continue }
        let p = Print::parse(l).unwrap(); let gs: Vec<usize> = (0..p.tiles.len()).filter(|&i| matches!(p.tiles[i].block, Block::Overflow | Block::Underflow | Block::Sorter | Block::InvertedSorter)).collect();
        let all = 4usize.pow(gs.len() as u32); let mut best = (f64::MAX, 0, vec![], vec![], String::new());
        for h in 0..n { let mut tr: Vec<(u64, u64, usize)> = vec![]; let mut ord = String::new();
            for r in 0..all { let mut v = p.clone(); for (k, &g) in gs.iter().enumerate() { v.tiles[g].rot = r / 4usize.pow(k as u32) % 4 } for i in &mut v.inlets { i.rate = 11.0 }
                let q = v.reordered(Neighbors::Shuffled(h)); let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Placed, power_first: true, ..Options::default() };
                let site = q.site(&o).unwrap().0; if r == 0 { ord = q.tiles.iter().map(|t| format!("{},{}", t.x, t.y)).collect::<Vec<_>>().join(" ") } let outs: Vec<usize> = q.outlets.iter().map(|e| { let (dx, dy) = [(1, 0), (0, 1), (-1, 0), (0, -1)][e.side]; site.places.iter().position(|q| q.x == e.x + dx && q.y == e.y + dy).unwrap() }).collect();
                let mut w = q.world(&o).unwrap(); let mut hash = 7u64; let mut leak = 0; let mut belt = 0;
                for t in 1..=400u64 { w.tick(); for b in 0..site.places.len() { let x = w.holds(b); for y in 0..3 { hash = hash.wrapping_mul(1099511628211).wrapping_add(x[y] as u64 + 1) } }
                    if let Some(&b) = outs.iter().find(|&&b| { let x = w.holds(b); x[0] + x[1] > 0 }) { leak = t; belt = b; break } }
                tr.push((hash, leak, belt)); }
            let bits: Vec<usize> = (0..2 * gs.len()).filter(|b| (0..all).any(|r| tr[r] != tr[r ^ (1 << b)])).collect();
            let runs: Vec<(u64, usize)> = (0..1usize << bits.len()).map(|c| { let r = bits.iter().enumerate().map(|(k, b)| (c >> k & 1) << b).sum::<usize>(); (tr[r].1, tr[r].2) }).collect();
            let cost = runs.iter().map(|x| x.0).sum::<u64>() as f64; if cost < best.0 { best = (cost, h, bits, runs, ord) } }
        // bits: 2 * (place of the gate among the gates of the print) + 0 for the first turn bit, 1 for the second. runs: tick and belt for each choice of them, the first bit changing fastest.
        println!("{li};{};{};{}", best.4, best.2.iter().map(|b| { let g = &p.tiles[gs[b / 2]]; format!("{},{},{}", g.x, g.y, b % 2) }).collect::<Vec<_>>().join(" "), best.3.iter().map(|x| format!("{},{}", x.0, x.1)).collect::<Vec<_>>().join(" "));
    }
}
