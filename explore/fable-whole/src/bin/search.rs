//! search <k> <w> <h> [outlets] : is there a clean print with >= k smelters in w x h that runs?
//! Prints the picture if found. Env: DIRTY=1 drops the clean rule, CORNER2=1 allows two inlets
//! on a corner belt, TRIES=n candidates to simulate (default 50), SECS=n SAT time limit.
use fable_whole::{power, sat, sim};

fn main() {
    let a: Vec<usize> = std::env::args().skip(1).map(|s| s.parse().unwrap()).collect();
    let (k, w, h) = (a[0], a[1] as i32, a[2] as i32);
    let outlets = a.get(3).copied().unwrap_or((k + 6) / 7);
    let tries: usize = std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(50);
    let secs: u64 = std::env::var("SECS").ok().and_then(|s| s.parse().ok()).unwrap_or(0);
    let spec = sat::Spec { w, h, k, outlets, links: 9, chain: (w + h) as usize * 2, corner2: std::env::var("CORNER2").is_ok(), dirty: std::env::var("DIRTY").is_ok(), wrap: std::env::var("WRAP").is_ok(), mixed: sat::env_flag("MIXED") };
    let mut m = sat::Model::build(spec);
    for t in 0..tries {
        match m.cnf.solve(&format!("s{k}_{w}x{h}_{}", std::process::id()), secs) {
            None => { println!("UNKNOWN k={k} {w}x{h} (time limit)"); std::process::exit(3); }
            Some(None) => { println!("UNSAT k={k} {w}x{h} outlets>={outlets} after {t} rejected candidates"); std::process::exit(if t == 0 { 20 } else { 21 }); }
            Some(Some(model)) => {
                let mut l = m.decode(&model);
                let wired = power::wire(&mut l);
                let v = sim::judge(&l, 500_000);
                let ok = wired && matches!(&v, Ok(Some(v)) if v.full && v.smelters >= k);
                if ok || std::env::var("SHOW").is_ok() { for r in l.render() { println!("{r}"); } println!("{:?} wired {wired} cost {}", v, l.cost()); }
                if ok { println!("FOUND k={k} {w}x{h} area {} (candidate {t})", w * h); std::process::exit(10); }
                if wired { m.block(&model); } else { m.block_power(&model); }
            }
        }
    }
    println!("GAVEUP k={k} {w}x{h}: {tries} candidates failed the simulator");
    std::process::exit(4);
}
