//! Irregular supply that tries to make a print fall behind.
//!
//! In each tick an inlet brings 0 or 1 item, in any pattern, but in every stretch of t ticks in which its backlog (at most
//! 5 items) isn't full at least floor(r t) items. With r = num / den that is a small automaton (`FeedCount::Pattern`):
//! `debt` rises by num a tick; at den an item must come and den is taken off; an item that comes earlier sets it to 0, and
//! so does a full backlog. A constant rate r is the supply that never brings an item early.
use crate::*;
use std::collections::{HashMap, HashSet};

/// What one inlet does for a while.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Habit {
    /// Only what it must.
    Late,
    /// An item each tick.
    Flood,
    /// An item each tick as long as fewer than so many wait.
    Upto(u32),
    /// Only what it must, but also an item in the first and then every so many ticks.
    Every(u32),
}
impl Habit {
    fn brings(self, stock: u32, t: u32) -> bool {
        match self {
            Habit::Late => false,
            Habit::Flood => true,
            Habit::Upto(n) => stock < n,
            Habit::Every(n) => t % n == 0,
        }
    }
    fn random(rng: &mut Rng) -> Habit {
        match rng.below(8) {
            0..=3 => Habit::Late,
            4 => Habit::Flood,
            5 => Habit::Upto(1 + rng.below(4) as u32),
            _ => Habit::Every(2 + rng.below(38) as u32),
        }
    }
}

/// So many ticks with one habit per inlet.
#[derive(Clone, PartialEq, Eq, Debug)]
pub struct Leg {
    pub ticks: u32,
    pub habits: Vec<Habit>,
}
impl Leg {
    pub fn run(&self, w: &mut World) {
        self.each(w, |_| {});
    }
    /// Calls `f` after each tick.
    pub fn each(&self, w: &mut World, mut f: impl FnMut(&World)) {
        for t in 0..self.ticks {
            for (k, h) in self.habits.iter().enumerate() {
                let stock = w.stock(k);
                w.bring(k, h.brings(stock, t));
            }
            w.tick();
            f(w);
        }
    }
}

/// Crafter-ticks missing so far, against what is asked of the print (`World::spare`), times `spare.1`. Only the crafters
/// that make what the print is there for count.
pub fn lost(w: &World) -> i64 {
    w.late() as i64 * w.spare.1 as i64 - w.now * w.spare.0 as i64
}

/// A way to make a print fail: `legs`, then `round` again and again. Every `ticks` ticks from `start` on lose `lost`
/// smelter-ticks: for ever if `exact`, as the state repeats, else in all of a long run.
#[derive(Clone, Debug)]
pub struct Failure {
    pub legs: Vec<Leg>,
    pub round: Vec<Leg>,
    pub start: u64,
    pub ticks: u64,
    pub lost: f64,
    pub silicon: u64,
    pub exact: bool,
}

/// Repeats `round` until the state repeats, or at most `limit` ticks: then the second half counts.
pub fn follow(w: &World, round: &[Leg], limit: u64) -> Failure {
    let mut w = w.clone();
    let begin = w.now as u64;
    let long: u64 = round.iter().map(|l| l.ticks as u64).sum();
    let count = |w: &World| (w.now as u64, lost(w), w.made());
    let unit = w.spare.1 as f64;
    let done = |a: (u64, i64, u64), b: (u64, i64, u64), exact| Failure {
        legs: vec![], round: round.to_vec(), start: a.0, ticks: b.0 - a.0, lost: (b.1 - a.1) as f64 / unit, silicon: b.2 - a.2, exact,
    };
    let (mut key, mut saved) = (vec![], vec![]);
    let (mut at, mut half) = (count(&w), None);
    let (mut n, mut next) = (0u64, 1u64.max(64 / long));
    while w.now as u64 - begin < limit {
        round.iter().for_each(|l| l.run(&mut w));
        n += 1;
        w.key(&mut key);
        if key == saved {
            return done(at, count(&w), true);
        }
        if n == next {
            std::mem::swap(&mut saved, &mut key);
            at = count(&w);
            next *= 2;
        }
        if half.is_none() && w.now as u64 - begin >= limit / 2 {
            half = Some(count(&w));
        }
    }
    done(half.unwrap(), count(&w), false)
}

#[derive(Clone, Copy, Debug)]
pub struct Effort {
    /// Beams started, states kept in each, how many ways each goes on, and how often.
    pub beams: u64,
    pub width: usize,
    pub ways: usize,
    pub depth: usize,
}
impl Default for Effort {
    fn default() -> Effort {
        Effort { beams: 200, width: 12, ways: 6, depth: 20 }
    }
}

#[derive(Clone, Default)]
pub struct Found {
    /// With the number of the beam that found it.
    pub failure: Option<(u64, Failure)>,
    /// The most smelter-ticks lost by the end of any leg, and the most after tick 6000 of any beam.
    pub worst: i64,
    pub late: i64,
    pub ticks: u64,
    pub beams: u64,
    /// The state that has lost the most, the work it lost since the start of its beam, and the way to it.
    pub best: Option<(i64, World, Vec<Leg>)>,
}

/// A beam search for a failure. `start` gives the world of each beam. Each prefers lost work and, with weights of its own,
/// much or little of each item in each block. The best states are followed under every mix of late and flooding inlets,
/// and the last legs of the best at the end are repeated. It stops at the first failure.
pub fn search(start: impl Fn(u64) -> World + Sync, e: Effort, seed: u64) -> Found {
    let next = std::sync::atomic::AtomicU64::new(0);
    let out = std::sync::Mutex::new(Found::default());
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| loop {
                let n = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                if n >= e.beams || out.lock().unwrap().failure.is_some() {
                    break;
                }
                let f = beam(&start(n), e, seed.wrapping_mul(1_000_003).wrapping_add(n));
                let mut o = out.lock().unwrap();
                o.worst = o.worst.max(f.worst);
                o.late = o.late.max(f.late);
                o.ticks += f.ticks;
                o.beams += 1;
                if f.best.as_ref().map_or(0, |b| b.0) > o.best.as_ref().map_or(0, |b| b.0) {
                    o.best = f.best;
                }
                if o.failure.is_none() {
                    o.failure = f.failure.map(|x| (n, x.1));
                }
            });
        }
    });
    out.into_inner().unwrap()
}

/// Searches again and again, each time from the state that lost the most so far: what each of up to `stages` searches
/// could lose. Work can only be lost for ever if this need not end.
pub fn chase(start: &World, e: Effort, stages: usize, seed: u64) -> (Vec<i64>, Option<Failure>, u64) {
    let (mut w, mut legs, mut gains, mut ticks) = (start.clone(), vec![], vec![], 0);
    for n in 0..stages {
        let f = search(|_| w.clone(), e, seed + n as u64);
        ticks += f.ticks;
        if let Some((_, x)) = f.failure {
            return (gains, Some(Failure { legs: [&legs[..], &x.legs].concat(), ..x }), ticks);
        }
        match f.best {
            Some((gain, v, more)) => {
                gains.push(gain / start.spare.1 as i64);
                w = v;
                legs.extend(more);
            }
            None => {
                gains.push(0);
                break;
            }
        }
    }
    (gains, None, ticks)
}

/// Whether `round` for ever loses work. A short run finds a candidate, two longer ones have to confirm it: in the second
/// half of each work must still be lost. (With Float timing small losses may last some 100,000 ticks and then end.)
fn fails(w: &World, round: &[Leg], ticks: &mut u64) -> Option<Failure> {
    [6_000, 200_000, 8_000_000].into_iter().try_fold(None, |_, limit| {
        let f = follow(w, round, limit);
        *ticks += f.start + f.ticks - w.now as u64;
        // A repeat settles it, one way or the other.
        // With time to spare a stretch that doesn't repeat may lose a little by chance.
        if f.lost <= if f.exact || w.spare.0 == 0 { 0.0 } else { 400.0 * (limit as f64 / 200_000.0).clamp(0.1, 1.0) } { Err(None) } else if f.exact { Err(Some(f)) } else { Ok(Some(f)) }
    }).unwrap_or_else(|f| f)
}

/// Every mix of late and flooding inlets for ever.
fn mixes(feeds: usize) -> impl Iterator<Item = Vec<Leg>> {
    (0..1u32 << feeds).map(move |mask| {
        vec![Leg { ticks: 1, habits: (0..feeds).map(|k| if mask >> k & 1 == 1 { Habit::Flood } else { Habit::Late }).collect() }]
    })
}

fn beam(start: &World, e: Effort, seed: u64) -> Found {
    let mut rng = Rng(seed);
    let n = start.neighbors().len();
    let feeds = start.tabs().len();
    let mut out = Found::default();
    // What this beam likes: lost work, and so much for each item in each block.
    let zeal = [0.0, 0.1, 1.0, 10.0][rng.below(4)];
    let some = 1 + rng.below(4);
    let items = start.items().to_vec();
    let weight: Vec<Vec<f64>> = (0..n).map(|_| items.iter().map(|_| if rng.below(some) == 0 { rng.below(5) as f64 - 2.0 } else { 0.0 }).collect()).collect();
    let longest = [40, 200, 1000, 4000][rng.below(4)];
    let score = |w: &World| {
        zeal * lost(w) as f64 / w.spare.1 as f64 + weight.iter().enumerate().map(|(b, v)| v.iter().zip(&items).map(|(v, &i)| v * w.holds(b)[i as usize] as f64).sum::<f64>()).sum::<f64>()
    };
    // The world, how it came about, and what it had lost by tick 6000.
    let mut kept: Vec<(World, Vec<Leg>, i64)> = vec![(start.clone(), vec![], lost(start))];
    let mut key = vec![];
    for d in 1..=e.depth {
        let mut seen = HashSet::new();
        let mut all = vec![];
        for (w, legs, early) in &kept {
            for _ in 0..e.ways {
                let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..feeds).map(|_| Habit::random(&mut rng)).collect() };
                let (mut v, mut early) = (w.clone(), *early);
                leg.each(&mut v, |v| if v.now <= 6000 { early = lost(v) });
                out.ticks += leg.ticks as u64;
                out.worst = out.worst.max(lost(&v));
                out.late = out.late.max(lost(&v) - early);
                v.key(&mut key);
                if seen.insert(drift::hash(&key)) {
                    let gain = lost(&v) - lost(start);
                    if gain > out.best.as_ref().map_or(0, |b| b.0) {
                        out.best = Some((gain, v.clone(), [&legs[..], &[leg.clone()]].concat()));
                    }
                    all.push((score(&v), v, [&legs[..], &[leg]].concat(), early));
                }
            }
        }
        all.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap());
        all.truncate(e.width);
        kept = all.into_iter().map(|(_, w, l, e)| (w, l, e)).collect();
        // Follow the best two, at the end all.
        for (w, legs, _) in kept.iter().take(if d == e.depth { e.width } else { 2 }) {
            let again = (1..=4.min(legs.len())).filter(|_| d == e.depth).map(|n| legs[legs.len() - n..].to_vec());
            for round in mixes(feeds).chain(again) {
                if let Some(f) = fails(w, &round, &mut out.ticks) {
                    out.failure = Some((0, Failure { legs: legs.clone(), ..f }));
                    return out;
                }
            }
        }
    }
    out
}

/// The same failure with fewer and shorter legs, if it stays one.
pub fn shorten(start: &World, f: &Failure) -> Failure {
    let test = |legs: &[Leg]| {
        let mut w = start.clone();
        legs.iter().for_each(|l| l.run(&mut w));
        fails(&w, &f.round, &mut 0).filter(|x| x.exact >= f.exact).map(|x| Failure { legs: legs.to_vec(), ..x })
    };
    let mut best = f.clone();
    loop {
        let mut tries: Vec<Vec<Leg>> = vec![];
        for i in 0..best.legs.len() {
            let mut l = best.legs.clone();
            l.remove(i);
            tries.push(l);
            for cut in [best.legs[i].ticks / 2, best.legs[i].ticks / 8, 1] {
                if cut > 0 && cut < best.legs[i].ticks {
                    let mut l = best.legs.clone();
                    l[i].ticks -= cut;
                    tries.push(l);
                }
            }
            for k in 0..best.legs[i].habits.len() {
                if best.legs[i].habits[k] != Habit::Late {
                    let mut l = best.legs.clone();
                    l[i].habits[k] = Habit::Late;
                    tries.push(l);
                }
            }
        }
        match tries.iter().find_map(|l| test(l)) {
            Some(f) => best = f,
            None => return best,
        }
    }
}

/// The ticks from 1 to `ticks` in which each inlet brings an item.
pub fn arrivals(start: &World, f: &Failure, ticks: u64) -> Vec<Vec<u64>> {
    let mut w = start.clone();
    let mut out = vec![vec![]; w.tabs().len()];
    let mut before = w.brought();
    for l in f.legs.iter().chain(f.round.iter().cycle()) {
        l.each(&mut w, |w| {
            let now = w.brought();
            (0..out.len()).filter(|&k| now[k] > before[k]).for_each(|k| out[k].push(w.now as u64));
            before = now;
        });
        if w.now as u64 >= ticks {
            break;
        }
    }
    out.iter_mut().for_each(|o| o.retain(|&t| t <= ticks));
    out
}

impl std::fmt::Display for Failure {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        self.legs.iter().try_for_each(|l| write!(f, "{} ticks {:?}, ", l.ticks, l.habits))?;
        write!(f, "then for ever")?;
        self.round.iter().try_for_each(|l| write!(f, " {} ticks {:?},", l.ticks, l.habits))?;
        write!(f, " which from tick {} on loses {:.1} smelter-ticks and gives {} silicon every {} ticks{}", self.start, self.lost, self.silicon, self.ticks,
            if self.exact { "" } else { " (seen, no repeat)" })
    }
}

/// All states that can be reached from `w`, whatever the inlets bring, if there are at most `limit`.
#[derive(Clone, Debug)]
pub struct Reach {
    pub states: usize,
    pub complete: bool,
    /// Ticks from one of these states to another that lose work.
    pub losing: usize,
    /// Whether one of them lies on a loop: then the supply can lose work for ever. Only known if complete.
    pub fails: bool,
}
pub fn reach(w: World, limit: usize) -> Reach {
    let mut seen: HashMap<u128, u32> = HashMap::new();
    let mut key = vec![];
    w.key(&mut key);
    seen.insert(drift::hash(&key), 0);
    let mut stack = vec![(w, 0u32)];
    let mut edges: Vec<(u32, u32, bool)> = vec![];
    while let Some((w, from)) = stack.pop() {
        let free = w.free();
        let mut mask = free;
        loop {
            let mut v = w.clone();
            (0..v.tabs().len()).for_each(|k| v.bring(k, mask >> k & 1 == 1));
            v.tick();
            v.key(&mut key);
            let n = seen.len() as u32;
            let to = *seen.entry(drift::hash(&key)).or_insert(n);
            edges.push((from, to, lost(&v) > lost(&w)));
            if to == n {
                if seen.len() >= limit {
                    return Reach { states: seen.len(), complete: false, losing: edges.iter().filter(|e| e.2).count(), fails: false };
                }
                stack.push((v, to));
            }
            if mask == 0 {
                break;
            }
            mask = (mask - 1) & free;
        }
    }
    let losing = edges.iter().filter(|e| e.2).count();
    Reach { states: seen.len(), complete: true, losing, fails: losing > 0 && on_loop(seen.len(), &edges) }
}

/// Whether a marked edge lies on a loop: keep only what can be reached from marked edges within what is kept, until
/// nothing changes. If anything is left, each of its states has a marked edge behind it, without end.
fn on_loop(n: usize, edges: &[(u32, u32, bool)]) -> bool {
    let mut next: Vec<Vec<(u32, bool)>> = vec![vec![]; n];
    edges.iter().for_each(|&(a, b, m)| next[a as usize].push((b, m)));
    let mut kept = vec![true; n];
    loop {
        let mut new = vec![false; n];
        let mut stack: Vec<u32> = (0..n).filter(|&a| kept[a]).flat_map(|a| next[a].iter().filter(|e| e.1).map(|e| e.0)).collect();
        while let Some(a) = stack.pop() {
            if !std::mem::replace(&mut new[a as usize], true) {
                stack.extend(next[a as usize].iter().map(|e| e.0));
            }
        }
        if new == kept || new.iter().all(|x| !x) {
            return new.iter().any(|&x| x);
        }
        kept = new;
    }
}
