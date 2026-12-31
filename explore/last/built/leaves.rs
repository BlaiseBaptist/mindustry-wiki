//! leaves PRINTS ORDERS AT OF: how many runs a proof by running needs for each print. For each building order: which of the two turn bits a stored rotation sets, for each gate
//! and sorter, change anything before a raw item lies on an outlet belt; the runs are then 2^(those bits). The order with the least runs times ticks is taken.
use sim2::{print::Print, *};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect(); let n: u64 = a[1].parse().unwrap(); let (at, of): (usize, usize) = (a[2].parse().unwrap(), a[3].parse().unwrap());
    for (li, l) in std::fs::read_to_string(&a[0]).unwrap().lines().enumerate() { if li % of != at { continue }
        let p = Print::parse(l).unwrap(); let gs: Vec<usize> = (0..p.tiles.len()).filter(|&i| matches!(p.tiles[i].block, Block::Overflow | Block::Underflow | Block::Sorter | Block::InvertedSorter)).collect();
        let all = 4usize.pow(gs.len() as u32); let mut best = (f64::MAX, 0, 0, 0, 0);
        for h in 0..n { let mut tr: Vec<(u64, u64)> = vec![];
            for r in 0..all { let mut v = p.clone(); for (k, &g) in gs.iter().enumerate() { v.tiles[g].rot = r / 4usize.pow(k as u32) % 4 } for i in &mut v.inlets { i.rate = 11.0 }
                let q = v.reordered(Neighbors::Shuffled(h)); let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Placed, power_first: true, ..Options::default() };
                let site = q.site(&o).unwrap().0; let outs: Vec<usize> = q.outlets.iter().map(|e| { let (dx, dy) = [(1, 0), (0, 1), (-1, 0), (0, -1)][e.side]; site.places.iter().position(|q| q.x == e.x + dx && q.y == e.y + dy).unwrap() }).collect();
                let mut w = q.world(&o).unwrap(); let mut hash = 7u64; let mut leak = 0;
                for t in 1..=400u64 { w.tick(); for b in 0..site.places.len() { let x = w.holds(b); for y in 0..3 { hash = hash.wrapping_mul(1099511628211).wrapping_add(x[y] as u64 + 1) } }
                    if outs.iter().any(|&b| { let x = w.holds(b); x[0] + x[1] > 0 }) { leak = t; break } }
                tr.push((hash, leak)); }
            let mut bits = 0; for b in 0..2 * gs.len() { if (0..all).any(|r| tr[r] != tr[r ^ (1 << b)]) { bits += 1 } }
            let worst = tr.iter().map(|x| x.1).max().unwrap(); let mean = tr.iter().map(|x| x.1).sum::<u64>() as f64 / all as f64; let mut d = tr.clone(); d.sort(); d.dedup();
            let cost = d.len() as f64 * mean; if cost < best.0 { best = (cost, h, bits, d.len(), worst) } }
        println!("{li} gates {} outlets {} order {} bits {} runs {} worst {} cost {:.0}", gs.len(), p.outlets.len(), best.1, best.2, best.3, best.4, best.0);
    }
}
