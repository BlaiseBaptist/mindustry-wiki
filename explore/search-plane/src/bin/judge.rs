//! judge SECONDS ORDERS print.json...: random orders at every supply, direct and by belt.
use search_plane::judge::*;
use sim2::{print::Print, Via};
use std::sync::{atomic::{AtomicUsize, Ordering::Relaxed}, Mutex};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (seconds, orders) = (a[0].parse::<u64>().unwrap(), a[1].parse::<usize>().unwrap());
    let base: u64 = std::env::var("SEED").map_or(0, |x| x.parse().unwrap());
    for f in &a[2..] {
        let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
        let (w, h) = p.size();
        // SUP=0,9: only these supplies.
        let sup: Vec<usize> = std::env::var("SUP").map_or((0..SUPPLIES.len()).collect(), |s| s.split(',').map(|x| x.parse().unwrap()).collect());
        let kinds = sup.len() * 2;
        let jobs = kinds * orders;
        let next = AtomicUsize::new(0);
        let bad = Mutex::new(vec![(0usize, String::new()); SUPPLIES.len() * 2]);
        std::thread::scope(|s| for _ in 0..std::env::var("TH").map_or(4, |x| x.parse().unwrap()) { s.spawn(|| loop {
            let j = next.fetch_add(1, Relaxed);
            if j >= jobs { break; }
            let c = sup[j % kinds / 2] * 2 + j % 2;
            let via = if c % 2 == 0 { Via::Direct } else { Via::Belt };
            if let Err(e) = sample(&p, c / 2, via, base + (j / kinds) as u64, seconds) {
                let mut b = bad.lock().unwrap();
                b[c].0 += 1;
                b[c].1 = e;
            }
        }); });
        let bad = bad.into_inner().unwrap();
        let sum: usize = bad.iter().map(|b| b.0).sum();
        println!("{f}: {w}x{h} = {}, {} smelters, cost {}: {} of {jobs} runs bad ({orders} orders x {} supplies x 2, {seconds} s)", w * h, p.smelters(), p.cost(), sum, sup.len());
        let mut shown = 0;
        for (c, b) in bad.iter().enumerate() { if b.0 > 0 && { shown += 1; shown <= 6 } { println!("   {} {}: {} bad, {}", SUPPLIES[c / 2].0, ["direct", "belt"][c % 2], b.0, b.1); } }
    }
}
