//! Whether an irregular supply can make a print fall behind for ever, one item at a time, for every update order,
//! every neighbor order and both timings at once.
//!
//! It works for prints in which every supply line and every flip bit serves one item (`apart` checks that) and
//! nothing takes coal or sand out of a smelter. Then:
//! - Whether a line's items get on depends on nothing but the line and how much of that item each smelter holds.
//!   Everything else shows only in when the smelters use an item.
//! - A craft takes at least 40 ticks, so between 40 n and 40 n + 40 a smelter uses its coal (or sand) at most once.
//!   Nothing else is asked of the smelters here: they may use it at any tick, before or after the belts move.
//! - Belts may be updated in any order in each tick. (Sleeping changes the game's order.)
//! So this follows more than what can happen, and a print that passes never falls behind for good. One that doesn't may
//! still be fine.
//! - Work is lost for want of the item only in a tick that begins with too little of it in a smelter.
//! - If work is lost again and again, a loop loses some. In it less is used than the rate brings, so the backlog must be
//!   full at some tick of the loop. The smelter that is starved there is starved on all of the loop, or it is fed again.
//!   The first kind is looked for among the states in which it is starved. For the second it is enough to go from the
//!   states with a full backlog to those that can follow in which it is starved, from those to the ones in which it isn't,
//!   and from those to the ones with a full backlog, until none is left (`Verdict::rounds`) or nothing changes.
use crate::*;
use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, AtomicUsize, Ordering::Relaxed};

/// Every state of the belts, flip bits and feeds of one item, and what a tick does to it.
pub struct Line {
    pub item: u8,
    pub smelters: usize,
    /// Update orders of the belts that were followed.
    pub orders: usize,
    /// By state and which smelters have room: where in `next` the different outcomes of all orders and all that the feeds
    /// may bring begin. An outcome is the next state, and the smelter that got an item.
    first: Vec<u32>,
    next: Vec<(u32, u8)>,
    full: Vec<bool>,
    /// The belts that hold the item, and all states of them, of the feeds and of the flip bits.
    belts: Vec<usize>,
    traces: Vec<(Vec<u32>, Vec<u32>)>,
}
const NONE: u8 = 255;

impl Line {
    pub fn states(&self) -> usize {
        self.full.len()
    }

    /// `w`: a new world with `FeedCount::Pattern` whose feeds all bring `item`.
    pub fn new(w: &World, item: u8, limit: usize) -> Result<Line, String> {
        let k = w.idle().len();
        let feeds = w.tabs().len();
        // The belts that ever hold the item.
        let mut belts = vec![];
        let mut line = Line::follow(w, item, k, feeds, &[w.movers()], limit, &mut belts)?;
        if belts.len() > 1 {
            let mut orders: Vec<Vec<usize>> = vec![vec![]];
            for i in 0..belts.len() {
                orders = orders.iter().flat_map(|o| (0..=i).map(|at| [&o[..at], &belts[i..=i], &o[at..]].concat()).collect::<Vec<_>>()).collect();
            }
            // Items might get elsewhere with another order.
            let before = belts.len();
            line = Line::follow(w, item, k, feeds, &orders, limit, &mut belts)?;
            if belts.len() != before {
                return Err("a belt is used in some update orders only".into());
            }
        }
        Ok(line)
    }

    fn follow(w: &World, item: u8, k: usize, feeds: usize, orders: &[Vec<usize>], limit: usize, belts: &mut Vec<usize>) -> Result<Line, String> {
        let mut line = Line { item, smelters: k, orders: orders.len(), first: vec![0], next: vec![], full: vec![], belts: vec![], traces: vec![] };
        let mut start = w.clone();
        start.still();
        let mut ids: HashMap<Vec<u32>, u32> = HashMap::new();
        let mut key = vec![];
        start.key(&mut key);
        ids.insert(key.clone(), 0);
        line.full.push(false);
        let mut all = vec![start];
        let mut at = 0;
        while at < all.len() {
            for room in 0..1usize << k {
                let from = line.next.len();
                for order in orders {
                    for brings in 0..1usize << feeds {
                        let mut v = all[at].clone();
                        let had = v.still_with(order, item, room);
                        (0..feeds).for_each(|f| v.bring(f, brings >> f & 1 == 1));
                        v.tick();
                        let got: Vec<usize> = v.stores(item).iter().zip(&had).enumerate().flat_map(|(s, (a, b))| vec![s; (a - b) as usize]).collect();
                        if got.len() > 1 {
                            return Err("two items reach smelters in one tick".into());
                        }
                        if v.stray(item) {
                            return Err("the item leaves the print or meets another".into());
                        }
                        v.still();
                        for b in v.movers() {
                            if v.holds(b)[item as usize] > 0 && !belts.contains(&b) {
                                belts.push(b);
                            }
                        }
                        v.key(&mut key);
                        let n = ids.len() as u32;
                        let to = *ids.entry(key.clone()).or_insert(n);
                        if to == n {
                            line.full.push(v.tabs().iter().any(|t| t.0 == 5));
                            all.push(v);
                            if all.len() > limit {
                                return Err(format!("a supply line has more than {limit} states"));
                            }
                        }
                        let end = (to, got.first().map_or(NONE, |&s| s as u8));
                        if !line.next[from..].contains(&end) {
                            line.next.push(end);
                        }
                    }
                }
                line.first.push(line.next.len() as u32);
            }
            at += 1;
        }
        line.belts = belts.clone();
        line.traces = all.iter().map(|w| w.traces(item, belts)).collect();
        Ok(line)
    }
}

#[derive(Clone, Debug)]
pub struct Verdict {
    pub item: u8,
    /// Of the supply line, and of line and smelters: that can be reached at all, and after a full backlog.
    pub line: usize,
    pub states: usize,
    pub after_full: usize,
    /// Of those: with too little in a smelter.
    pub losing: usize,
    /// How often a full backlog, a starved smelter and that smelter fed again can follow each other; `None`: for ever.
    pub rounds: Option<usize>,
}

struct Set(Vec<AtomicU64>);
impl Set {
    fn new(n: usize) -> Set {
        Set((0..n.div_ceil(64)).map(|_| AtomicU64::new(0)).collect())
    }
    fn add(&self, i: usize) -> bool {
        let bit = 1 << (i % 64);
        self.0[i / 64].load(Relaxed) & bit == 0 && self.0[i / 64].fetch_or(bit, Relaxed) & bit == 0
    }
    fn has(&self, i: usize) -> bool {
        self.0[i / 64].load(Relaxed) >> (i % 64) & 1 == 1
    }
    fn copy(&self) -> Set {
        Set(self.0.iter().map(|x| AtomicU64::new(x.load(Relaxed))).collect())
    }
    fn clear(&self) {
        self.0.iter().for_each(|x| x.store(0, Relaxed));
    }
    fn take(&self, other: &Set) {
        self.0.iter().zip(&other.0).for_each(|(a, b)| a.store(b.load(Relaxed), Relaxed));
    }
    fn len(&self) -> usize {
        self.0.iter().map(|x| x.load(Relaxed).count_ones() as usize).sum()
    }
}

struct Graph<'a> {
    line: &'a Line,
    /// 11^smelters, 2^smelters
    counts: usize,
    used: usize,
}
impl Graph<'_> {
    fn size(&self) -> usize {
        40 * self.used * self.counts * self.line.states()
    }
    /// Calls `f` with every state one tick later; says whether the tick loses work.
    fn next(&self, i: usize, mut f: impl FnMut(usize)) -> bool {
        let line = self.line;
        let (k, l) = (line.smelters, i % line.states());
        let i = i / line.states();
        let (mut c, bits, clock) = (i % self.counts, i / self.counts % self.used, i / self.counts / self.used);
        let use_ = if line.item == SAND { 2 } else { 1 };
        let mut have = [0usize; 8];
        for h in &mut have[..k] {
            *h = c % 11;
            c /= 11;
        }
        // Each smelter: 0 nothing, 1 uses before the belts, 2 after them. That only differs for a full one.
        let ways: [usize; 8] = std::array::from_fn(|s| if s >= k || bits >> s & 1 == 1 || have[s] < use_ { 1 } else if have[s] == 10 { 3 } else { 2 });
        let all: usize = ways[..k].iter().product();
        for mut way in 0..all {
            let (mut room, mut used, mut left) = (0, bits, have);
            for s in 0..k {
                let w = way % ways[s];
                way /= ways[s];
                if w > 0 {
                    used |= 1 << s;
                    left[s] -= use_;
                }
                if have[s] < 10 || w == 1 {
                    room |= 1 << s;
                }
            }
            let (clock, used) = if clock == 39 { (0, 0) } else { (clock + 1, used) };
            let base = (0..k).rev().fold(clock * self.used + used, |a, s| a * 11 + left[s]);
            let at = (l << k) + room;
            for &(to, got) in &line.next[line.first[at] as usize..line.first[at + 1] as usize] {
                let up = if got == NONE { 0 } else { 11usize.pow(got as u32) };
                f((base + up) * line.states() + to as usize);
            }
        }
        have[..k].iter().any(|&h| h < use_)
    }

    /// Adds everything that can be reached from its members to `seen`.
    fn reach(&self, seen: &Set) {
        let grow = |new: &mut Vec<usize>, i: usize| { self.next(i, |j| if seen.add(j) { new.push(j) }); };
        let mut front: Vec<usize> = share(seen.0.len(), 1 << 14, |words, new| {
            for w in words {
                members(w, seen.0[w].load(Relaxed), |i| grow(new, i));
            }
        });
        while !front.is_empty() {
            front = share(front.len(), 1000, |part, new| front[part].iter().for_each(|&i| grow(new, i)));
        }
    }
    /// Keeps the members of `set` for which `f` is true.
    fn keep(&self, set: &Set, f: impl Fn(usize) -> bool + Sync) {
        share(set.0.len(), 1 << 14, |words, _| {
            for w in words {
                let old = set.0[w].load(Relaxed);
                let mut new = 0;
                members(w, old, |i| new |= (f(i) as u64) << (i % 64));
                set.0[w].store(new, Relaxed);
            }
        });
    }
}

fn members(word: usize, mut bits: u64, mut f: impl FnMut(usize)) {
    while bits != 0 {
        f(word * 64 + bits.trailing_zeros() as usize);
        bits &= bits - 1;
    }
}
/// `f` for every part of 0..n, on all processors, and all that it adds.
fn share(n: usize, step: usize, f: impl Fn(std::ops::Range<usize>, &mut Vec<usize>) + Sync) -> Vec<usize> {
    let at = AtomicUsize::new(0);
    let work = || {
        let mut out = vec![];
        loop {
            let a = at.fetch_add(step, Relaxed);
            if a >= n {
                return out;
            }
            f(a..(a + step).min(n), &mut out);
        }
    };
    let threads = if n < 2 * step { 1 } else { std::thread::available_parallelism().map_or(1, |n| n.get()) };
    if threads == 1 {
        return work();
    }
    std::thread::scope(|s| {
        let all: Vec<_> = (0..threads).map(|_| s.spawn(work)).collect();
        let mut out = vec![];
        all.into_iter().for_each(|t| out.append(&mut t.join().unwrap()));
        out
    })
}

pub fn decide(line: &Line) -> Verdict {
    let (k, states) = (line.smelters, line.states());
    let g = Graph { line, counts: 11usize.pow(k as u32), used: 1 << k };
    let least = if line.item == SAND { 2 } else { 1 };
    let starved = |i: usize, s: usize| i / states / 11usize.pow(s as u32) % 11 < least;
    let full = |i: usize| line.full[i % states];
    let set = Set::new(g.size());
    set.add(0);
    g.reach(&set);
    let mut v = Verdict { item: line.item, line: states, states: set.len(), after_full: 0, losing: 0, rounds: Some(0) };
    g.keep(&set, full);
    g.reach(&set);
    let begin = set;
    v.after_full = begin.len();
    let work = begin.copy();
    g.keep(&work, |i| (0..k).any(|s| starved(i, s)));
    v.losing = work.len();
    for s in 0..k {
        // Loops on which s is always starved. They pass clock 0: go from there to there, among the starved, until nothing
        // is left or changes.
        work.take(&begin);
        g.keep(&work, |i| starved(i, s));
        let zero = |i: usize| i < g.used * g.counts * states;
        let seen = Set::new(g.size());
        let mut front = share(work.0.len(), 1 << 14, |words, out| {
            for w in words {
                members(w, work.0[w].load(Relaxed), |i| if zero(i) { out.push(i) });
            }
        });
        while !front.is_empty() {
            let n = front.len();
            seen.clear();
            for _ in 0..40 {
                front = share(front.len(), 1000, |part, new| front[part].iter().for_each(|&i| {
                    g.next(i, |j| if work.has(j) && seen.add(j) { new.push(j) });
                }));
            }
            if front.len() == n {
                v.rounds = None;
                return v;
            }
        }
        drop(seen);
        // Loops on which it is starved at times: full backlog, starved, not starved, and again.
        work.take(&begin);
        g.keep(&work, full);
        let mut n = work.len();
        for round in 1.. {
            g.reach(&work);
            g.keep(&work, |i| starved(i, s));
            g.reach(&work);
            g.keep(&work, |i| !starved(i, s));
            g.reach(&work);
            g.keep(&work, full);
            let now = work.len();
            if now == 0 {
                break;
            }
            v.rounds = v.rounds.max(Some(round));
            if now == n {
                // The sets only shrink: the same number is the same set.
                v.rounds = None;
                return v;
            }
            n = now;
        }
    }
    v
}

/// The silicon of smelters that share a way out, whatever they do.
#[derive(Clone, Debug)]
pub struct Vent {
    pub smelters: Vec<usize>,
    pub orders: usize,
    pub states: usize,
    /// The most silicon that ever waits in one of them. With 10 it would stand still.
    pub most: u32,
}

/// Whether silicon can ever stop a smelter: like `Line`, for all update orders and neighbor orders. A smelter finishes at
/// most one craft between 40 n and 40 n + 40, at any tick, and offers silicon to any neighbor first, then and every 5
/// ticks. `flows` comes from `World::apart`.
pub fn vent(w: &World, flows: &[(usize, usize, u8)], limit: usize) -> Result<Vec<Vent>, String> {
    let smelters = w.smelters();
    let mut group: Vec<usize> = (0..w.neighbors().len()).collect();
    for &(b, src, _) in flows.iter().filter(|f| f.2 == SILICON && w.block(f.0) != Block::Void) {
        let (a, b) = (group[b], group[src]);
        group.iter_mut().filter(|g| **g == a).for_each(|g| *g = b);
    }
    let mut out: Vec<Vent> = vec![];
    let mut groups: Vec<usize> = smelters.iter().map(|&s| group[s]).collect();
    groups.sort();
    groups.dedup();
    for g in groups {
        let mine: Vec<usize> = (0..smelters.len()).filter(|&s| group[smelters[s]] == g).collect();
        let takers: Vec<Vec<usize>> = (0..smelters.len()).map(|s| {
            let near = &w.neighbors()[smelters[s]];
            let all: Vec<usize> = (0..near.len()).filter(|&i| flows.contains(&(near[i], smelters[s], SILICON))).collect();
            if all.is_empty() { vec![0] } else { all }
        }).collect();
        let parts: Vec<usize> = (0..group.len()).filter(|&b| group[b] == g && (smelters.contains(&b) || w.movers().contains(&b))).collect();
        let mut orders: Vec<Vec<usize>> = vec![vec![]];
        for i in 0..parts.len() {
            orders = orders.iter().flat_map(|o| (0..=i).map(|at| [&o[..at], &parts[i..=i], &o[at..]].concat()).collect::<Vec<_>>()).collect();
        }
        let mut start = w.clone();
        start.tick();
        start.still();
        let mut seen: std::collections::HashSet<u128> = std::collections::HashSet::new();
        let mut key = vec![];
        // The tick within 40, who has crafted, and the rest.
        let mut stack = vec![(0i64, 0usize, start)];
        let mut most = 0;
        while let Some((clock, used, at)) = stack.pop() {
            let ways: Vec<Vec<(bool, [usize; 2])>> = mine.iter().map(|&s| {
                let made: &[bool] = if used >> s & 1 == 1 { &[false] } else { &[false, true] };
                let waiting = at.holds(smelters[s])[SILICON as usize] > 0;
                made.iter().flat_map(|&m| takers[s].iter().map(move |&a| (m, a))).flat_map(|(m, a)| takers[s].iter().map(move |&b| (m, [a, b])))
                    .filter(|&(m, [a, b])| (m || a == takers[s][0]) && (clock % 5 == 0 && (waiting || m) || b == takers[s][0])).collect()
            }).collect();
            let all: usize = ways.iter().map(|w| w.len()).product();
            for mut n in 0..all {
                let mut vents = vec![(false, [0, 0]); smelters.len()];
                let mut now = used;
                for (w, &s) in ways.iter().zip(&mine) {
                    vents[s] = w[n % w.len()];
                    n /= w.len();
                    now |= (vents[s].0 as usize) << s;
                }
                let (next, now) = if clock == 39 { (0, 0) } else { (clock + 1, now) };
                for order in &orders {
                    let mut v = at.clone();
                    v.vented(order, vents.clone(), clock + 39);
                    v.tick();
                    v.still_vented();
                    most = most.max(mine.iter().map(|&s| v.holds(smelters[s])[SILICON as usize]).max().unwrap());
                    v.key(&mut key);
                    key.extend([next as u32, now as u32]);
                    if seen.insert(drift::hash(&key)) {
                        if seen.len() > limit {
                            return Err(format!("more than {limit} states of silicon"));
                        }
                        stack.push((next, now, v));
                    }
                }
            }
        }
        out.push(Vent { smelters: mine, orders: orders.len(), states: seen.len(), most });
    }
    Ok(out)
}

/// Runs `w` with any arrivals and checks that each tick is a step `decide` knows of. Says after how many ticks it isn't.
pub fn check(line: &Line, mut w: World, ticks: u64, seed: u64) -> Result<(), u64> {
    let g = Graph { line, counts: 11usize.pow(line.smelters as u32), used: 1 << line.smelters };
    // Flip bits that never change here serve another item.
    let mine: Vec<u32> = (0..line.traces[0].1.len()).map(|k| line.traces.iter().fold(0, |a, t| a | t.1[k])).collect();
    let trace = |w: &World| {
        let (a, b) = w.traces(line.item, &line.belts);
        (a, b.iter().zip(&mine).map(|(b, m)| b & m).collect::<Vec<u32>>())
    };
    let ids: HashMap<&(Vec<u32>, Vec<u32>), usize> = line.traces.iter().enumerate().map(|(i, t)| (t, i)).collect();
    let mut rng = Rng(seed);
    let (mut used, mut at, mut crafts) = (0, None, w.crafts());
    let mut ways = vec![1; w.tabs().len()];
    for t in 0..ticks {
        if rng.below(300) == 0 {
            ways.iter_mut().for_each(|w| *w = [1, 1, 2, 10, 60, 1_000_000][rng.below(6)]);
        }
        ways.iter().enumerate().for_each(|(k, &n)| w.bring(k, rng.below(n) == 0));
        w.tick();
        let clock = t as usize % 40;
        let now = w.crafts();
        (0..now.len()).filter(|&s| now[s] > crafts[s]).for_each(|s| used |= 1 << s);
        crafts = now;
        if clock == 39 {
            used = 0;
        }
        let counts = w.stores(line.item).iter().rev().fold(0, |a, &n| a * 11 + n as usize);
        let i = ids.get(&trace(&w)).map(|l| ((((clock + 1) % 40) * g.used + used) * g.counts + counts) * line.states() + l).ok_or(t)?;
        if let Some(from) = at {
            let mut found = false;
            g.next(from, |j| found |= i == j);
            if !found {
                return Err(t);
            }
        }
        at = Some(i);
    }
    Ok(())
}
