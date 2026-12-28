//! serves SECONDS ORDERS print.json...: which rates does a print serve? For five rates between (k - 1) x 1.5 and k x 1.5
//! and 27 supplies: random orders, each direct and by belt, in which more than LOSS (6) items are missing in the second half.
use search_plane::judge::*;
use sim2::{print::Print, Via};
use std::sync::{atomic::{AtomicU64, Ordering::Relaxed}, Mutex};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (seconds, orders): (u64, u64) = (a[0].parse().unwrap(), a[1].parse().unwrap());
    let get = |k: &str, d: f64| std::env::var(k).map_or(d, |x| x.parse().unwrap());
    let (loss, base, threads) = (get("LOSS", 6.0), get("SEED", 0.0) as u64, get("TH", 4.0) as usize);
    for f in &a[2..] {
        let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
        // K: the rates for so many smelters, if the print has spare ones.
        let ws = rates_for(get("K", p.smelters() as f64) as usize);
        let jobs = (ws.len() * RANGE.len() * 2) as u64 * orders;
        let (next, bad) = (AtomicU64::new(0), Mutex::new(vec![(0, f64::MIN, String::new()); ws.len()]));
        std::thread::scope(|s| for _ in 0..threads { s.spawn(|| loop {
            let n = next.fetch_add(1, Relaxed) as usize;
            if n as u64 >= jobs { break; }
            let (i, m, v) = (n % ws.len(), n / ws.len() % RANGE.len(), n / ws.len() / RANGE.len());
            let r = short(&p, ws[i], RANGE[m], [Via::Direct, Via::Belt][v % 2], base + n as u64, seconds);
            let mut b = bad.lock().unwrap();
            let x = r.as_ref().map_or(1e9, |x| *x);
            if x > loss { b[i].0 += 1; }
            if x > b[i].1 { b[i].1 = x; b[i].2 = format!("coal x{} sand x{} seed {}", RANGE[m].0, RANGE[m].1, base + n as u64); }
        }); });
        let (w, h) = p.size();
        println!("{} {w}x{h}, {} smelters, cost {}: {} runs a rate of {seconds} s", f.rsplit('/').next().unwrap(), p.smelters(), p.cost(), jobs / ws.len() as u64);
        for (w, b) in ws.iter().zip(bad.lock().unwrap().iter()) { println!("   {w:.3}/s: {} bad, worst {:.1} items short ({})", b.0, b.1, b.2); }
    }
}
