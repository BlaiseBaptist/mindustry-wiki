//! dirty <k> <w> <h> [save]: rule P8 search among prints with side belts. Enumerates every candidate
//! of the DIRTY static model without merged belts (a feed belt may run beside a smelter), and for
//! each tries belt types x tile orders x supply multipliers (2, 3, 6 times the use) under Float
//! timing from an empty start. A variant passes the probe if it delivers full Float speed during
//! ticks 1.0M..1.5M; the first such is then run to an exact repeat (judge_float_x).
use fable_whole::layout::*;
use fable_whole::{power, sat, sim};

fn main() {
    let a: Vec<usize> = std::env::args().skip(1).take(3).map(|s| s.parse().unwrap()).collect();
    let (k, w, h) = (a[0], a[1] as i32, a[2] as i32);
    let max: usize = std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(100000);
    let spec = sat::Spec { w, h, k, outlets: (k + 7) / 8, links: 9, chain: (w * h) as usize, corner2: false, dirty: true, wrap: false, mixed: sat::env_flag("MIXED") };
    let mut m = sat::Model::build(spec);
    let (mut cands, mut sims, mut unwired, mut near) = (0usize, 0usize, 0usize, 0usize);
    let full = |t: u64| (k as u64) * t * 69905 / 2796201;
    loop {
        if cands >= max { println!("STOPPED after {cands} candidates, {sims} variants, {near} passed the short probe"); break; }
        match m.cnf.solve(&format!("dy{}_{}", k, std::process::id()), 0) {
            None => { println!("UNKNOWN"); break; }
            Some(None) => { println!("EXHAUSTED k={k} {w}x{h}: {cands} static candidates ({unwired} unwirable), {sims} variants, {near} passed the short probe, none runs for ever"); break; }
            Some(Some(model)) => {
                cands += 1;
                let mut l = m.decode(&model);
                if !power::wire(&mut l) { unwired += 1; m.block_power(&model); continue; }
                for types in 0..3 {
                    let mut v = l.clone();
                    for (i, t) in v.tiles.iter_mut().enumerate() { if t.block.is_belt() {
                        let is_inlet_tree = types == 2 && l.tiles[i].block == Block::Conveyor;
                        t.block = match types { 0 => Block::Conveyor, 1 => Block::Titanium, _ => if is_inlet_tree { Block::Conveyor } else { Block::Titanium } };
                    } }
                    for ord in 0..2 {
                        let mut u = v.clone();
                        if ord == 1 {
                            let n = u.tiles.len();
                            let perm: Vec<usize> = (0..n).rev().collect();
                            let mut inv = vec![0; n];
                            for (new, &old) in perm.iter().enumerate() { inv[old] = new; }
                            u.tiles = perm.iter().map(|&o| v.tiles[o].clone()).collect();
                            for i in u.inlets.iter_mut() { i.tile = inv[i.tile]; }
                            for lk in u.links.iter_mut() { *lk = (inv[lk.0], inv[lk.1]); }
                            u.grid = u.grid.map(|g| inv[g]);
                        }
                        for mult in [(2u32, 1u32), (3, 1), (6, 1)] {
                            sims += 1;
                            let Ok((s1, f1)) = sim::probe_float(&u, mult, 120_000, 40_000) else { continue };
                            if f1 || s1 + 2 < full(40_000) { continue; }
                            let Ok((s2, f2)) = sim::probe_float(&u, mult, 1_500_000, 500_000) else { continue };
                            if f2 || s2 + 2 < full(500_000) { continue; }
                            near += 1;
                            for row in u.render() { println!("{row}"); }
                            println!("PROBE PASSES k={k} {w}x{h} area {} types {types} order {ord} supply x{}: checking for ever ...", w * h, mult.0);
                            if let Ok(Some(r)) = sim::judge_float_x(&u, mult, 400_000_000) {
                                println!("  {:?}", r);
                                if r.full {
                                    println!("SIDE-BELT PRINT RUNS FOR EVER k={k} {w}x{h} area {} supply x{}", w * h, mult.0);
                                    if let Some(f) = std::env::args().nth(4) { std::fs::write(&f, u.to_text()).unwrap(); }
                                    std::process::exit(10);
                                }
                            } else { println!("  no repeat"); }
                        }
                    }
                }
                m.block(&model);
            }
        }
    }
}
