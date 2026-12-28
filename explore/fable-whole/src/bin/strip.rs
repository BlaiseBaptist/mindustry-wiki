//! strip <h> <p_from> <p_to>: for an endless strip of height h whose picture repeats every p
//! columns, the most smelters per period that the clean model allows and the simulator accepts
//! (on the torus). Prints area per smelter. Env: SECS, TRIES.
use fable_whole::sat::{self, Outcome};

fn main() {
    let a: Vec<usize> = std::env::args().skip(1).map(|s| s.parse().unwrap()).collect();
    let (h, p0, p1) = (a[0], a[1], a[2]);
    let tries: usize = std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(60);
    let secs: u64 = std::env::var("SECS").ok().and_then(|s| s.parse().ok()).unwrap_or(600);
    for p in p0..=p1 {
        let mut k = (h * p * 10 / 64).max(1);
        // walk down from the tile bound until something runs
        loop {
            if k == 0 { println!("h={h} p={p}: nothing"); break; }
            let spec = sat::Spec { w: p as i32, h: h as i32, k, outlets: (k + 6) / 7, links: 9, chain: 2 * (p + h), corner2: false, dirty: false, wrap: true, mixed: sat::env_flag("MIXED") };
            match sat::find(spec, tries, secs, &format!("strip{}_{}_{}_{}", std::process::id(), h, p, k)) {
                Outcome::Found(l, t) => {
                    println!("h={h} p={p}: {k} smelters per period, {:.3} tiles per smelter ({t} rejected)", (h * p) as f64 / k as f64);
                    for row in l.render() { println!("    {row}"); }
                    break;
                }
                Outcome::Unsat(t) => { if t > 0 { println!("h={h} p={p} k={k}: none ({t} candidates failed the simulator)"); } k -= 1; }
                Outcome::Unknown => { println!("h={h} p={p} k={k}: UNKNOWN (time limit)"); k -= 1; }
                Outcome::GaveUp => { println!("h={h} p={p} k={k}: GAVE UP"); k -= 1; }
            }
        }
    }
}
