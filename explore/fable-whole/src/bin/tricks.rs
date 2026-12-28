//! tricks <k> <w> <h>: enumerate every candidate of the DIRTY static model (feed belts may run
//! alongside smelters) and try to make one run by choice of belt types and tile order.
//! Reports any print that the simulator accepts. Exact-need inlet rates only.
use fable_whole::layout::*;
use fable_whole::{power, sat, sim};

fn main() {
    let a: Vec<usize> = std::env::args().skip(1).take(3).map(|s| s.parse().unwrap()).collect();
    let (k, w, h) = (a[0], a[1] as i32, a[2] as i32);
    let max: usize = std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(100000);
    let spec = sat::Spec { w, h, k, outlets: (k + 7) / 8, links: 10, chain: (w * h) as usize, corner2: std::env::var("CORNER2").is_ok(), dirty: true, wrap: false, mixed: sat::env_flag("MIXED") };
    let mut m = sat::Model::build(spec);
    let (mut cands, mut sims, mut unwired) = (0usize, 0usize, 0usize);
    let mut seed: u64 = 12345;
    loop {
        if cands >= max { println!("STOPPED after {cands} candidates"); break; }
        match m.cnf.solve(&format!("tr{}_{}", k, std::process::id()), 0) {
            None => { println!("UNKNOWN"); break; }
            Some(None) => { println!("EXHAUSTED k={k} {w}x{h}: {cands} static candidates ({unwired} unwirable), {sims} simulated variants, none runs"); break; }
            Some(Some(model)) => {
                cands += 1;
                let mut l = m.decode(&model);
                if !power::wire(&mut l) { unwired += 1; m.block_power(&model); continue; }
                let belts: Vec<usize> = (0..l.tiles.len()).filter(|&i| l.tiles[i].block.is_belt()).collect();
                let nb = belts.len().min(12);
                for mask in 0..(1u32 << nb) {
                    let mut v = l.clone();
                    for (j, &b) in belts.iter().take(nb).enumerate() { v.tiles[b].block = if mask >> j & 1 == 1 { Block::Titanium } else { Block::Conveyor }; }
                    for ord in 0..4 {
                        let mut u = v.clone();
                        if ord > 0 {
                            // permute tiles (keeping inlet / link indices right)
                            let n = u.tiles.len();
                            let mut perm: Vec<usize> = (0..n).collect();
                            if ord == 1 { perm.reverse(); } else { for i in (1..n).rev() { seed = seed.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407); let j = (seed >> 33) as usize % (i + 1); perm.swap(i, j); } }
                            let mut inv = vec![0; n];
                            for (new, &old) in perm.iter().enumerate() { inv[old] = new; }
                            u.tiles = perm.iter().map(|&o| v.tiles[o].clone()).collect();
                            for i in u.inlets.iter_mut() { i.tile = inv[i.tile]; }
                            for lk in u.links.iter_mut() { *lk = (inv[lk.0], inv[lk.1]); }
                            u.grid = u.grid.map(|g| inv[g]);
                        }
                        sims += 1;
                        if let Ok(Some(r)) = sim::judge(&u, 200_000) {
                            if r.full && r.smelters >= k {
                                for row in u.render() { println!("{row}"); }
                                println!("TRICK RUNS k={k} {w}x{h} area {} order {ord} {:?}", w * h, r);
                                if let Some(f) = std::env::args().nth(4) { std::fs::write(&f, u.to_text()).unwrap(); }
                                std::process::exit(10);
                            }
                        }
                    }
                }
                m.block(&model);
            }
        }
    }
}
