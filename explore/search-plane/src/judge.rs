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
