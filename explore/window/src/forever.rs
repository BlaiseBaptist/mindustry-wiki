//! Shows that a design runs at full speed for ever under Float timing.
//!
//! Under Float a craft takes 40 ticks, but about one in 69,905 takes 41. The
//! length depends only on the smelter's own progress value, so all smelters go
//! through the same list of lengths, each from its own first craft. As long as
//! nobody idles, two smelters therefore differ by at most one extra tick, the
//! one the later smelter has not had yet. Until the first extra tick (after
//! 2.7 million ticks) Float and Nominal agree.
//!
//! So: run Nominal for WARM ticks, then follow *every* way of giving extra
//! ticks to smelters, at any craft, as long as no smelter is more than one
//! ahead of another. If the set of states closes with no silicon on a feed
//! belt, no wrong item at an outlet and no idle smelter tick, the design runs
//! for ever under Float. Parts of a print that never exchange items are
//! followed separately, once no belt can fall asleep (sleeping is the only
//! thing that changes the update order).

use crate::game::layout::*;
use crate::game::sim::*;
use crate::side::*;
use std::collections::HashSet;

pub const WARM: u64 = 4000;

fn exits(p: &Part) -> Vec<usize> {
    let f = |e: &Exit| if let Exit::Into { cell, .. } = e { Some(*cell) } else { None };
    match p {
        Part::Track { exit, .. } => f(exit).into_iter().collect(),
        Part::Oven { outs, .. } => outs.iter().filter_map(f).collect(),
        Part::Fixed => vec![],
    }
}

/// Independent groups of parts: no exit leads from one to another.
fn groups(m: &Machine) -> Vec<Vec<usize>> {
    let n = m.parts.len();
    let mut g: Vec<usize> = (0..n).collect();
    loop {
        let mut ch = false;
        for i in 0..n {
            for j in exits(&m.parts[i]) {
                let a = g[i].min(g[j]);
                if g[i] != a || g[j] != a {
                    g[i] = a;
                    g[j] = a;
                    ch = true;
                }
            }
        }
        if !ch {
            break;
        }
    }
    let mut out: Vec<Vec<usize>> = vec![];
    for r in 0..n {
        let v: Vec<usize> = (0..n).filter(|&i| g[i] == r).collect();
        if !v.is_empty() {
            out.push(v);
        }
    }
    out
}

/// The machine and state of some parts alone, keeping their update order.
fn restrict(m: &Machine, s: &State, keep: &[usize]) -> (Machine, State) {
    let at = |i: usize| keep.iter().position(|&k| k == i).unwrap();
    let fix = |e: Exit| match e {
        Exit::Into { cell, side } => Exit::Into { cell: at(cell), side },
        e => e,
    };
    let parts = keep
        .iter()
        .map(|&i| match &m.parts[i] {
            Part::Track { speed, exit, aligned } => Part::Track { speed: *speed, exit: fix(*exit), aligned: *aligned },
            Part::Oven { powered, outs } => Part::Oven { powered: *powered, outs: outs.iter().map(|&e| fix(e)).collect() },
            Part::Fixed => Part::Fixed,
        })
        .collect();
    let mut feeds = vec![];
    let mut levels = vec![];
    for (f, l) in m.feeds.iter().zip(&s.levels) {
        if keep.contains(&f.port) {
            feeds.push(Feed { port: at(f.port), ..f.clone() });
            levels.push(*l);
        }
    }
    let st = State {
        cells: keep.iter().map(|&i| s.cells[i]).collect(),
        order: s.order.iter().filter(|i| keep.contains(i)).map(|&i| at(i)).collect(),
        levels,
        clock: s.clock,
        fault: s.fault,
    };
    (Machine { parts, feeds, timing: m.timing }, st)
}

fn progress(c: &Cell) -> f32 {
    if let Cell::Smelt { progress, .. } = c { *progress } else { 0.0 }
}

/// Belts that lead into a smelter: silicon there would jam them.
fn feeding(m: &Machine) -> Vec<usize> {
    let mut v: Vec<bool> = m.parts.iter().map(|p| matches!(p, Part::Oven { .. })).collect();
    let ovens = v.clone();
    loop {
        let mut ch = false;
        for i in 0..v.len() {
            if !v[i] && matches!(m.parts[i], Part::Track { .. }) && exits(&m.parts[i]).iter().any(|&j| v[j]) {
                v[i] = true;
                ch = true;
            }
        }
        if !ch {
            break;
        }
    }
    (0..v.len()).filter(|&i| v[i] && !ovens[i]).collect()
}

/// Every state from `s`, with extra ticks given out freely. Ok(states seen).
fn close(m: &Machine, s: State, cap: usize) -> Result<usize, String> {
    let ovens: Vec<usize> = (0..m.parts.len()).filter(|&i| matches!(m.parts[i], Part::Oven { .. })).collect();
    let feed = feeding(m);
    let n = ovens.len();
    let mut seen: HashSet<Vec<u32>> = HashSet::new();
    let key = |s: &State, lag: u32| {
        let mut k = state_key(s);
        k.push(lag);
        k
    };
    seen.insert(key(&s, 0));
    let mut todo = vec![(s, 0u32)];
    while let Some((s, lag)) = todo.pop() {
        let before: Vec<f32> = ovens.iter().map(|&i| progress(&s.cells[i])).collect();
        let mut t = s;
        m.step(&mut t);
        if t.fault {
            return Err("fault".into());
        }
        if t.order.len() != m.parts.len() {
            return Err("a belt fell asleep".into());
        }
        for &i in &feed {
            if let Cell::Belt { items, len, .. } = t.cells[i] {
                if items[..len as usize].iter().any(|a| a.0 == Item::Silicon) {
                    return Err("silicon on a feed belt".into());
                }
            }
        }
        let mut fresh = vec![];
        for (j, &i) in ovens.iter().enumerate() {
            let p = progress(&t.cells[i]);
            if p == before[j] {
                return Err("a smelter idles".into());
            }
            if p == 0.0 && before[j] > 0.0 {
                fresh.push(j);
            }
        }
        for pick in 0..1u32 << fresh.len() {
            let mut lag = lag;
            let mut u = t.clone();
            let mut ok = true;
            for (b, &j) in fresh.iter().enumerate() {
                if pick >> b & 1 == 1 {
                    if lag >> j & 1 == 1 {
                        ok = false; // already one ahead
                    }
                    lag |= 1 << j;
                    if let Cell::Smelt { progress, .. } = &mut u.cells[ovens[j]] {
                        *progress = -1.0;
                    }
                }
            }
            if !ok {
                continue;
            }
            if lag == (1 << n) - 1 {
                lag = 0;
            }
            if seen.insert(key(&u, lag)) {
                if seen.len() > cap {
                    return Err(format!("more than {} states", cap));
                }
                todo.push((u, lag));
            }
        }
    }
    Ok(seen.len())
}

/// Ok(total states) if the design runs at full speed for ever.
pub fn forever(d: &Design, cap: usize) -> Result<usize, String> {
    let (mut m, mut s) = d.start().parts();
    m.timing = Timing::Nominal;
    let feed = feeding(&m);
    for _ in 0..WARM {
        m.step(&mut s);
        for &i in &feed {
            if let Cell::Belt { items, len, .. } = s.cells[i] {
                if items[..len as usize].iter().any(|a| a.0 == Item::Silicon) {
                    return Err("silicon on a feed belt at the start".into());
                }
            }
        }
    }
    if s.fault || s.order.len() != m.parts.len() {
        return Err("fault or sleeping belt after the start".into());
    }
    let mut total = 0;
    for g in groups(&m) {
        let (a, b) = restrict(&m, &s, &g);
        total += close(&a, b, cap)?;
    }
    Ok(total)
}
