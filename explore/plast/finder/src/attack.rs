//! Irregular supply that tries to make a finished print fall behind: the beam search of explore/sim2/src/adversary.rs
//! (claude/bend2-check, claude/bend2-sims) on this simulator. What it finds becomes a run that all further prints of
//! the box have to pass.
use crate::{recipe::*, search::*, world::*};

/// What an inlet does for a while, besides bringing what it owes.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Habit { Late, Flood, /** an item each tick while fewer than so many wait */ Upto(u32), /** an item in the first and then every so many ticks */ Every(u32) }
impl Habit {
    pub fn brings(self, level: u32, t: u32) -> bool { match self { Habit::Late => false, Habit::Flood => true, Habit::Upto(n) => level < n, Habit::Every(n) => t % n == 0 } }
    fn random(rng: &mut Rng) -> Habit { match rng.below(8) { 0..=3 => Habit::Late, 4 => Habit::Flood, 5 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) } }
}
#[derive(Clone, PartialEq, Eq, Debug)]
pub struct Leg { pub ticks: u32, pub habits: Vec<Habit> }
/// The legs once, then the round for ever.
#[derive(Clone, PartialEq, Eq, Debug)]
pub struct Script { pub legs: Vec<Leg>, pub round: Vec<Leg> }

fn run(w: &mut World, l: &Leg) { for t in 0..l.ticks { w.tick_with(&|i, f| f.must() || l.habits[i].brings(f.level, t)); } }

/// Machine-ticks missing so far, times PARTS.
fn lost(r: &Recipe, w: &World, part: u32) -> i64 { w.now as i64 * part as i64 - (w.work(r.time) * PARTS as f64) as i64 }

pub struct Effort { pub beams: u64, pub width: usize, pub ways: usize, pub depth: usize }

/// A run of `r` that the print fails: exactly so, or for a long time where the state doesn't repeat.
pub fn attack(run_: &mut Runner, p: &Part, parts: &[u32], e: &Effort, seed: u64, stop: &dyn Fn() -> bool) -> Option<Stage> {
    let r = run_.r;
    let feeds = r.inputs.len();
    for n in 0..e.beams {
        if stop() { return None; }
        let mut rng = Rng(seed.wrapping_mul(1_000_003).wrapping_add(n));
        let part = parts[rng.below(parts.len())];
        let st = Stage { part, comes: r.inputs.iter().map(|&i| Come::Late(r.need[i as usize] * part, PARTS * r.time)).collect(), order: if n % 3 == 0 { 0 } else { 2 + rng.below(1 << 20) as u64 }, float: rng.below(2) == 1, seed: if n % 4 == 0 { 0 } else { 1 + rng.below(1 << 20) as u64 }, beam: rng.below(2) == 1, script: None };
        let start = run_.world(p, &st);
        let nb = start.blocks();
        let zeal = [0.0, 0.1, 1.0, 10.0][rng.below(4)];
        let some = 1 + rng.below(4);
        let weight: Vec<Vec<f64>> = (0..nb).map(|_| (0..r.n()).map(|_| if rng.below(some) == 0 { rng.below(5) as f64 - 2.0 } else { 0.0 }).collect()).collect();
        let longest = [40, 200, 1000, 4000][rng.below(4)];
        let score = |w: &World| zeal * lost(r, w, part) as f64 / PARTS as f64 + weight.iter().enumerate().map(|(b, v)| v.iter().enumerate().map(|(i, v)| if *v == 0.0 { 0.0 } else { v * 3.0 * w.load(b as u8, i as u8) as f64 }).sum::<f64>()).sum::<f64>();
        let mut kept: Vec<(World, Vec<Leg>)> = vec![(start.clone(), vec![])];
        let mut key = vec![];
        for d in 1..=e.depth {
            let mut seen = std::collections::HashSet::new();
            let mut all = vec![];
            for (w, legs) in &kept { for _ in 0..e.ways {
                let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..feeds).map(|_| Habit::random(&mut rng)).collect() };
                let mut v = w.clone();
                run(&mut v, &leg);
                run_.ticks += leg.ticks as u64;
                v.key(&mut key);
                if seen.insert(key.clone()) { all.push((score(&v), v, [&legs[..], &[leg]].concat())); }
            } }
            all.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap());
            all.truncate(e.width);
            kept = all.into_iter().map(|(_, w, l)| (w, l)).collect();
            for (w, legs) in kept.iter().take(if d == e.depth { 4 } else { 2 }) {
                // one of the mixes of late and early inlets, at the end every one
                let one = rng.below(1 << feeds) as u32;
                let mixes = (0..1u32 << feeds).filter(|&m| m == one || d == e.depth && feeds < 4).map(|m| vec![Leg { ticks: 20, habits: (0..feeds).map(|k| if m >> k & 1 == 1 { Habit::Flood } else { Habit::Late }).collect() }]);
                let again = (1..=4.min(legs.len())).filter(|_| d == e.depth).map(|n| legs[legs.len() - n..].to_vec());
                for round in mixes.chain(again) {
                    // rounds of a multiple of 20 ticks, the clocks that a state doesn't hold
                    let mut round = round;
                    let over = round.iter().map(|l| l.ticks).sum::<u32>() % 20;
                    if over > 0 { round.last_mut().unwrap().ticks += 20 - over; }
                    // a short run finds candidates; the exact run decides
                    let mut v = w.clone();
                    let long: u32 = round.iter().map(|l| l.ticks).sum();
                    let times = 3000 / long + 2;
                    let mut half = 0;
                    for t in 0..times { if t == times / 2 { half = lost(r, &v, part); } for l in &round { run(&mut v, l); } }
                    run_.ticks += (times * long) as u64;
                    if lost(r, &v, part) - half <= 0 { continue; }
                    let st = Stage { script: Some(Script { legs: legs.clone(), round }), ..st.clone() };
                    if matches!(run_.run_stage(p, &st), End::Slow | End::Behind | End::Leak) { return Some(st); }
                }
            }
        }
    }
    None
}

/// Supply in lumps with pauses, more than the law asks: on each inlet by itself, the others late or early, and on all; in the
/// order of placing, reversed and at random. After it only the guarantee comes. A run that never gets back to its rate.
pub fn lumps(run_: &mut Runner, p: &Part, parts: &[u32], times: u32, seed: u64) -> Option<Stage> {
    let r = run_.r;
    let mut rng = Rng(seed);
    let n = r.inputs.len();
    for t in 0..times { for which in 0..=n { for order in 0..3u64 {
        let part = if t % 3 == 0 { parts[0] } else { parts[rng.below(parts.len())] };
        let comes = r.inputs.iter().enumerate().map(|(i, &x)| {
            let (a, b) = (r.need[x as usize] * part, PARTS * r.time);
            if i == which || which == n { Come::Lumps(a, b, rng.below(1 << 20) as u32) } else if (t + i as u32) % 2 == 0 { Come::Late(a, b) } else { Come::Flood }
        }).collect();
        let st = Stage { part, comes, order: if order < 2 { order } else { 2 + rng.below(1 << 20) as u64 }, float: rng.below(2) == 1, seed: if t % 2 == 0 { 0 } else { 1 + rng.below(1 << 20) as u64 }, beam: rng.below(2) == 1, script: None };
        if matches!(run_.run_stage(p, &st), End::Slow | End::Behind | End::Leak) { return Some(st); }
    } } }
    None
}

/// Simple supplies, the same for ever, but each run with another order of placing and of neighbours and other counters:
/// some prints only fail in a few of thousands of those.
pub fn orders(run_: &mut Runner, p: &Part, parts: &[u32], times: u32, seed: u64, stop: &dyn Fn() -> bool) -> Option<Stage> {
    let r = run_.r;
    let mut rng = Rng(seed);
    for t in 0..times {
        if stop() { return None; }
        let part = if t % 2 == 0 { parts[0] } else { parts[rng.below(parts.len())] };
        let late: Vec<Come> = r.inputs.iter().map(|&i| Come::Late(r.need[i as usize] * part, PARTS * r.time)).collect();
        let (comes, script) = match t % 4 {
            0 => (vec![Come::Flood; r.inputs.len()], None),
            1 => (late, None),
            _ => {
                let habits = r.inputs.iter().map(|&i| match rng.below(4) {
                    0 => Habit::Late,
                    1 => Habit::Flood,
                    // up to twice what is guaranteed
                    _ => { let gap = PARTS * r.time / (r.need[i as usize] * part); Habit::Every((gap / 2 + rng.below(gap as usize / 2 + 1) as u32).max(1)) }
                }).collect();
                (late, Some(Script { legs: vec![], round: vec![Leg { ticks: 20 * (1 + rng.below(60) as u32), habits }] }))
            }
        };
        let st = Stage { part, comes, order: match t % 5 { 0 => 0, 1 => 1, _ => 2 + rng.below(1 << 20) as u64 }, float: rng.below(2) == 1, seed: 1 + rng.below(1 << 20) as u64, beam: rng.below(2) == 1, script };
        if matches!(run_.run_stage(p, &st), End::Slow | End::Behind | End::Leak) { return Some(st); }
    }
    None
}
