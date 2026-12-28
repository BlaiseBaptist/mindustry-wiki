//! sim2 as judge, over the supplies of the task (R1) and random neighbour orders and counters.
use sim2::{orders::Orders, print::Print, Options, Via};

/// (name, supply, coal, sand)
pub const SUPPLIES: [(&str, f64, f64, f64); 21] = [
    ("exact", 1.0, 1.0, 1.0), ("x1.01", 1.01, 1.0, 1.0), ("x1.02", 1.02, 1.0, 1.0), ("x1.05", 1.05, 1.0, 1.0), ("x1.1", 1.1, 1.0, 1.0),
    ("x1.2", 1.2, 1.0, 1.0), ("x1.5", 1.5, 1.0, 1.0), ("coal x3", 1.0, 3.0, 1.0), ("sand x1.8", 1.0, 1.0, 1.8), ("full", 0.0, 0.0, 0.0),
    ("coal x1.01", 1.0, 1.01, 1.0), ("coal x1.02", 1.0, 1.02, 1.0), ("coal x1.05", 1.0, 1.05, 1.0), ("coal x1.1", 1.0, 1.1, 1.0), ("coal x1.5", 1.0, 1.5, 1.0),
    ("sand x1.01", 1.0, 1.0, 1.01), ("sand x1.02", 1.0, 1.0, 1.02), ("sand x1.05", 1.0, 1.0, 1.05), ("sand x1.1", 1.0, 1.0, 1.1), ("sand x1.5", 1.0, 1.0, 1.5),
    ("coal x1.2", 1.0, 1.2, 1.0)];

pub fn options(n: usize, via: Via) -> Options {
    let (_, supply, coal, sand) = SUPPLIES[n];
    Options { supply: if supply == 0.0 { 1.0 } else { supply }, extra: if supply == 0.0 { [1.0; 2] } else { [sand, coal] }, via, ..Options::default() }
}
/// The print with every inlet at 40/s, more than a phase conveyor carries, for "full".
pub fn at(p: &Print, n: usize) -> Print {
    let mut q = p.clone();
    if SUPPLIES[n].1 == 0.0 { q.inlets.iter_mut().for_each(|i| i.rate = 40.0); }
    q
}

/// One random order: the status, or what went wrong. A pause after half the time is a fault. Less than `loss` crafts
/// may be missing in the second half.
pub fn sample(p: &Print, supply: usize, via: Via, seed: u64, seconds: u64) -> Result<(), String> {
    let o = options(supply, via);
    let q = at(p, supply);
    let (site, notes) = q.site(&o)?;
    let w = Orders::new(&site, &o)?.sample(seed);
    let r = q.measure_world(&site, &notes, w, &o, seconds);
    let idle: u64 = r.idle.iter().sum();
    if r.status == "ok" && idle == 0 { return Ok(()); }
    Err(format!("{} {:.4}/s, idle {idle}, {:?}", r.status, r.rate, r.problems.first()))
}

/// Supplies for a requested rate, as factors on coal and sand; 0: every inlet asks for more than a phase conveyor carries.
pub const RANGE: [(f64, f64); 27] = [(1.0, 1.0), (1.01, 1.01), (1.02, 1.02), (1.05, 1.05), (1.1, 1.1), (1.2, 1.2), (1.5, 1.5), (0.0, 0.0), (0.0, 1.0), (1.0, 0.0),
    (1.01, 1.0), (1.02, 1.0), (1.05, 1.0), (1.1, 1.0), (1.2, 1.0), (1.5, 1.0), (3.0, 1.0), (1.0, 1.01), (1.0, 1.02), (1.0, 1.05), (1.0, 1.1), (1.0, 1.2), (1.0, 1.5), (1.0, 1.8),
    (0.0, 1.05), (1.05, 0.0), (0.0, 1.3)];
/// The print with inlets for the rate `w`: all of an item but the last are full.
pub fn asked(p: &Print, w: f64, (coal, sand): (f64, f64)) -> Print {
    let mut q = p.clone();
    for (item, need, f) in [(sim2::COAL, w, coal), (sim2::SAND, 2.0 * w, sand)] {
        let mut left = need;
        for i in q.inlets.iter_mut().filter(|i| i.item == item) {
            let part = left.min(30.0).max(0.0);
            left -= part;
            i.rate = if f == 0.0 { 40.0 } else { (part * f).min(40.0) };
        }
    }
    q
}
/// How many items of silicon less than w x time come out in the second half, for one random order. Err: coal or sand gets out.
pub fn short(p: &Print, w: f64, supply: (f64, f64), via: Via, seed: u64, seconds: u64) -> Result<f64, String> {
    let o = Options { via, ..Options::default() };
    let (site, _) = asked(p, w, supply).site(&o)?;
    let mut s = Orders::new(&site, &o)?.sample(seed);
    let half = seconds * 30;
    for _ in 0..half { s.tick(); }
    let was = s.delivered(sim2::SILICON);
    for _ in 0..half { s.tick(); }
    if s.delivered(sim2::COAL) + s.delivered(sim2::SAND) > 0 { return Err("coal or sand gets out".into()); }
    Ok(w * half as f64 / 60.0 - (s.delivered(sim2::SILICON) - was) as f64)
}
/// Rates to test for k smelters: just above what k - 1 make, up to all of them.
pub fn rates_for(k: usize) -> Vec<f64> { [0.02, 0.3, 0.6, 0.9, 1.0].map(|f| 1.5 * (k as f64 - 1.0 + f)).to_vec() }
/// The first fault over all supplies, `orders` orders each; up to `loss` items may be missing.
pub fn serves(p: &Print, w: f64, orders: u64, seconds: u64, loss: f64) -> Option<String> {
    for seed in 0..orders { for (n, &s) in RANGE.iter().enumerate() {
        match short(p, w, s, Via::Direct, seed * 977 + n as u64, seconds) {
            Err(e) => return Some(format!("w {w:.3}, coal x{} sand x{}: {e}", s.0, s.1)),
            Ok(x) if x > loss => return Some(format!("w {w:.3}, coal x{} sand x{}: {x:.1} short", s.0, s.1)),
            _ => (),
        }
    } }
    None
}
