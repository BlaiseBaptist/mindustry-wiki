//! chosen PRINTS: explore/rest/orders/order.rs of claude/bend2-rest 76e02bf (same orders, lucks and rates), reading prints as JSON lines. For each print the choice with the
//! earliest tick at which coal or sand has left the print, how many blocks and visits that is, and the runs without a leak by tick 3000.
use sim2::{print::Print, *};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let p = Print::parse(l).unwrap(); let mut best: Option<(u64, f64, f64, u64, u64, usize)> = None; let (mut none, mut runs, mut last) = (0, 0, 0); let mut full = (0, 0);
        for &(s, c) in &[(10.0, 5.0), (11.0, 5.0), (10.0, 11.0), (11.0, 11.0)] { for h in 0..8u64 { for k in 0..12u64 {
            let mut q = p.reordered(Neighbors::Shuffled(100 + h)); for i in &mut q.inlets { i.rate = if i.item == SAND { s } else { c } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
            let Ok(mut w) = q.world(&o) else { println!("NO WORLD {}", p.name); continue }; let n = q.site(&o).unwrap().0.places.len(); runs += 1; let mut leak = 0;
            for t in 1..=3000 { w.tick(); if w.delivered(0) + w.delivered(1) > 0 { leak = t; break } }
            if s == 11.0 && c == 11.0 { full.0 += 1; if leak == 0 { full.1 += 1 } }
            last = last.max(leak);
            if leak == 0 { none += 1 } else if best.map_or(true, |b| leak < b.0) { best = Some((leak, s, c, h, k, n)) }
        } } }
        println!("{} | latest {last} runs {runs} without a leak {none} at full supply {}/{} | {}", best.map_or("NEVER".into(), |b| format!("tick {} sand {} coal {} order {} luck {} blocks {} visits {}", b.0, b.1, b.2, b.3, b.4, b.5, b.0 * b.5 as u64)), full.1, full.0, p.name);
    }
}
