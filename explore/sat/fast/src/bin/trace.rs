//! trace TIMING TICKS < configs: prints a digest of the whole state every tick block, for
//! comparison with sim.py (compare.py).
use fast::{print::*, *};
use std::io::BufRead;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let t = match a[1].as_str() { "float" => Timing::Float, "nominal" => Timing::Nominal, _ => Timing::Drift };
    let n: u64 = a[2].parse().unwrap();
    for l in std::io::stdin().lock().lines() {
        let l = l.unwrap();
        let (p, c) = Print::read(&l);
        let m = p.compile(&c, t);
        let (mut st, mut ta) = (m.start(), m.tally());
        let mut h: u64 = 0;
        let mut mix = |v: u64| h = (h.wrapping_mul(1000003) ^ v) & 0xffffffffffff;
        for _ in 0..n {
            m.tick(&mut st, &mut ta);
            if ta.wrong { mix(999); break; }
            for c in &st.cells { match *c {
                Cell::Belt { n, it, pos, low, nap } => { mix(n as u64); for j in 0..n as usize { mix(it[j] as u64); mix(pos[j] as u64); } mix(low as u64); mix(nap as u64); }
                Cell::Smelt { coal, sand, made, prog, turn } => for v in [coal as u64, sand as u64, made as u64, prog as u64, turn as u64] { mix(v) },
                Cell::Still => {}
            } }
            for &o in &st.order { mix(o as u64); }
            for &v in &st.levels { mix(v); }
            mix(ta.sold);
        }
        println!("{} {}", h, ta.sold);
    }
}
