//! Whether an irregular supply can make a print fall behind for ever, one item at a time, for every update order,
//! every neighbor order and both timings at once.
//!
//! It works for prints of crafters that all make the same item and use none of what they make, in which every supply line
//! and every flip bit serves one item (`apart` checks that) and nothing takes what they use out of a crafter. What follows
//! says smelter, coal, sand and 40 ticks; any other crafter stands there with its own items, counts and time T. Then:
//! - Whether a line's items get on depends on nothing but the line and how much of that item each smelter holds.
//!   Everything else shows only in when the smelters use an item.
//! - A craft takes at least 40 ticks, so between 40 n and 40 n + 40 a smelter uses its coal (or sand) at most once.
//!   (Some crafters take a tick less than T now and then: 29 for 30, 89 for 90, see README.md. For those this answers for a
//!   crafter that never does. `drift` follows the real one.) Nothing else is asked of the smelters here: they may use it at any tick, before or after the belts move.
//! - An unloader may move coal and sand between two smelters, if it is unset and has a silicon sorter to put things into
//!   (`World::pull`). Its turns come at most 6 ticks apart and go round the at most 3 items that can move. So in any 18
//!   ticks in which coal can move all the time it moves coal: from the fuller smelter, to one of the two that has room.
//!   Here it may do so in any tick, and must between 20 n and 20 n + 20, unless it couldn't at some tick. With m items for 3
//!   it is the least divisor of T from 6 m on for 20.
//! - Belts, bridges and phase conveyors may be updated in any order in each tick. (Sleeping changes the game's order.)
//! - The end of a bridge may begin its round of the neighbors with any of them, in each tick.
//! So this follows more than what can happen, and a print that passes never falls behind for good. One that doesn't may
//! still be fine.
//! - Work is lost for want of the item only in a tick that begins with too little of it in a smelter. (Such a tick need
//!   not lose any: a belt may bring an item just before the smelter's turn.)
//! - If work is lost again and again for want of the item, less is used than the rate brings, without end. So the backlog
//!   is full again and again, and so is one smelter starved again and again. In the end that smelter begins every tick
//!   starved, or it is fed again each time. The first is looked for among the states in which it is starved. For the
//!   second it is enough to go from the states with a full backlog to those that can follow in which it is starved, from
//!   those to the ones in which it isn't, and from those to the ones with a full backlog, until none is left
//!   (`Verdict::rounds`) or nothing changes.
use crate::*;
use crate::recipes::Recipe;
use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, AtomicUsize, Ordering::Relaxed};

/// Every state of the belts, flip bits and feeds of one item, and what a tick does to it.
pub struct Line {
    pub item: u8,
    pub smelters: usize,
    recipes: Vec<&'static Recipe>,
    /// Ticks of a craft of those that use the item.
    time: usize,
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

/// An unloader between two smelters.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Pull {
    pub ends: [usize; 2],
    /// It moves the item at least once in so many ticks, if it can.
    pub within: usize,
}

/// The value that all have.
pub(crate) fn one<T: PartialEq>(mut all: impl Iterator<Item = T>) -> Option<T> {
    let first = all.next()?;
    all.all(|x| x == first).then_some(first)
}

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
        // Again with these alone: an idle phase conveyor of another item still counts its ticks.
        if belts.len() > 1 || w.movers() != belts {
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
        let recipes = w.recipes();
        let time = one(recipes.iter().filter(|r| r.needs(item) > 0).map(|r| r.time as usize)).ok_or("no crafter uses it, or ones that take different times")?;
        let mut line = Line { item, smelters: k, recipes, time, orders: orders.len(), first: vec![0], next: vec![], full: vec![], belts: vec![], traces: vec![] };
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
                    for (brings, turn) in (0..1usize << feeds).flat_map(|b| (0..w.ends()).map(move |t| (b, t))) {
                        let mut v = all[at].clone();
                        v.turn_to(turn);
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
    /// The smelters with an unloader between them.
    pull: Option<Pull>,
    /// Ticks of a craft.
    time: usize,
    /// Of each smelter: how much of the item a craft uses, how much it holds, and the product of `most + 1` before it.
    /// One that doesn't use the item has 0 of all.
    need: Vec<usize>,
    most: Vec<usize>,
    low: Vec<usize>,
    /// The product of all; 2^smelters, twice that with an unloader: whether it did its duty since the last 20 n
    counts: usize,
    used: usize,
}

/// A tick so far.
#[derive(Clone, Copy)]
struct Now {
    have: [usize; 8],
    used: usize,
}

impl Graph<'_> {
    fn new(line: &Line, pull: Option<Pull>) -> Graph<'_> {
        let need: Vec<usize> = line.recipes.iter().map(|r| r.needs(line.item) as usize).collect();
        let most: Vec<usize> = line.recipes.iter().map(|r| if r.needs(line.item) > 0 { r.capacity as usize } else { 0 }).collect();
        let low = (0..=line.smelters).map(|s| most[..s].iter().map(|m| m + 1).product()).collect::<Vec<usize>>();
        Graph { line, pull, time: line.time, counts: low[line.smelters], need, most, low, used: 1 << (line.smelters + pull.is_some() as usize) }
    }
    fn size(&self) -> usize {
        self.time * self.used * self.counts * self.line.states()
    }
    /// Whether smelter `s` may stand still for want of the item in a tick that begins like this.
    fn starved(&self, i: usize, s: usize) -> bool {
        // The unloader may take one in the middle of the tick.
        let more = self.pull.is_some_and(|p| p.ends.contains(&s)) as usize;
        self.need[s] > 0 && i / self.line.states() / self.low[s] % (self.most[s] + 1) < self.need[s] + more
    }
    fn index(&self, clock: usize, now: &Now, l: usize) -> usize {
        (0..self.line.smelters).rev().fold(clock * self.used + now.used, |a, s| a * (self.most[s] + 1) + now.have[s]) * self.line.states() + l
    }

    /// Calls `f` with every state one tick later.
    fn next(&self, i: usize, mut f: impl FnMut(usize)) {
        let line = self.line;
        let l = i % line.states();
        let i = i / line.states();
        let (mut c, used, clock) = (i % self.counts, i / self.counts % self.used, i / self.counts / self.used);
        let mut have = [0usize; 8];
        for (h, m) in have.iter_mut().zip(&self.most) {
            *h = c % (m + 1);
            c /= m + 1;
        }
        let now = Now { have, used };
        match self.pull {
            None => self.uses(now, |s| now.have[s] == self.most[s], &mut |now| self.belts(now, l, &mut |now, l| {
                self.uses(now, |_| true, &mut |now| self.end(clock, now, l, &mut f));
            })),
            Some(p) => {
                let p = p.ends;
                let near = |s: usize| p.contains(&s);
                // Before the belts or after them.
                self.uses(now, |s| near(s) || now.have[s] == self.most[s], &mut |now| self.turn(now, p, &mut |now| self.uses(now, |s| near(s) && now.have[s] == self.most[s], &mut |now| {
                    self.belts(now, l, &mut |now, l| self.uses(now, |_| true, &mut |now| self.end(clock, now, l, &mut f)));
                })));
                self.uses(now, |s| now.have[s] == self.most[s], &mut |now| self.belts(now, l, &mut |now, l| {
                    self.uses(now, near, &mut |now| self.turn(now, p, &mut |now| {
                        self.uses(now, |_| true, &mut |now| self.end(clock, now, l, &mut f));
                    }));
                }));
            }
        }
    }
    /// Any of the smelters for which `may` is true use the item, if they can. Elsewhere it makes no difference.
    fn uses(&self, now: Now, may: impl Fn(usize) -> bool, f: &mut dyn FnMut(Now)) {
        let can = (0..self.line.smelters).filter(|&s| self.need[s] > 0 && may(s) && now.used >> s & 1 == 0 && now.have[s] >= self.need[s]).fold(0, |a, s| a | 1usize << s);
        let mut some = can;
        loop {
            let mut now = now;
            now.used |= some;
            (0..self.line.smelters).filter(|s| some >> s & 1 == 1).for_each(|s| now.have[s] -= self.need[s]);
            f(now);
            if some == 0 {
                return;
            }
            some = (some - 1) & can;
        }
    }
    fn belts(&self, now: Now, l: usize, f: &mut dyn FnMut(Now, usize)) {
        let line = self.line;
        let room = (0..line.smelters).filter(|&s| now.have[s] < self.most[s]).fold(0, |a, s| a | 1 << s);
        let at = (l << line.smelters) + room;
        for &(to, got) in &line.next[line.first[at] as usize..line.first[at + 1] as usize] {
            let mut now = now;
            if got != NONE {
                now.have[got as usize] += 1;
            }
            f(now, to as usize);
        }
    }
    /// The unloader between `p` moves an item or doesn't.
    fn turn(&self, now: Now, p: [usize; 2], f: &mut dyn FnMut(Now)) {
        let duty = self.used / 2;
        let [a, b] = p.map(|s| now.have[s]);
        if a + b == 0 || a == self.most[p[0]] && b == self.most[p[1]] {
            return f(Now { used: now.used | duty, ..now });
        }
        f(now);
        for (from, _) in p.iter().zip([a, b]).filter(|x| x.1 == a.max(b)) {
            for &to in p.iter().filter(|&&s| now.have[s] < self.most[s]) {
                let mut now = Now { used: now.used | duty, ..now };
                now.have[to] += 1;
                now.have[*from] -= 1;
                f(now);
            }
        }
    }
    fn end(&self, clock: usize, mut now: Now, l: usize, f: &mut dyn FnMut(usize)) {
        if self.pull.is_some_and(|p| clock % p.within == p.within - 1) {
            let duty = self.used / 2;
            if now.used & duty == 0 {
                return;
            }
            now.used &= !duty;
        }
        if clock == self.time - 1 {
            now.used = 0;
        }
        f(self.index((clock + 1) % self.time, &now, l));
    }

    /// Adds everything that can be reached from its members to `seen`.
    fn reach(&self, seen: &Set) {
        let grow = |new: &mut Vec<usize>, i: usize| { self.next(i, |j| if seen.add(j) { new.push(j) }); };
        // A part of the set at a time, so that the lists stay short.
        let (all, step) = (seen.0.len(), seen.0.len().div_ceil(256).max(1 << 16));
        for from in (0..all).step_by(step) {
            let mut front: Vec<usize> = share(step.min(all - from), 1 << 10, |words, new| {
                for w in words {
                    members(from + w, seen.0[from + w].load(Relaxed), |i| grow(new, i));
                }
            });
            while !front.is_empty() {
                front = share(front.len(), 1000, |part, new| front[part].iter().for_each(|&i| grow(new, i)));
            }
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

/// `pull` comes from `World::pull`.
pub fn decide(line: &Line, pull: Option<Pull>) -> Result<Verdict, String> {
    let (k, states) = (line.smelters, line.states());
    let g = Graph::new(line, pull);
    // Two sets of one bit a state, and one of those with a certain smelter starved.
    if g.size() > 40_000_000_000 {
        return Err(format!("{} states of the line with {k} smelters are {} in all: too many for memory", states, g.size()));
    }
    let starved = |i: usize, s: usize| g.starved(i, s);
    let full = |i: usize| line.full[i % states];
    let set = Set::new(g.size());
    set.add(0);
    g.reach(&set);
    let mut v = Verdict { item: line.item, line: states, states: set.len(), after_full: 0, losing: 0, rounds: Some(0) };
    g.keep(&set, full);
    g.reach(&set);
    let begin = set;
    v.after_full = begin.len();
    eprintln!("  {}: {} states with smelters, {} after a full backlog", NAMES[line.item as usize], v.states, v.after_full);
    let work = begin.copy();
    g.keep(&work, |i| (0..k).any(|s| starved(i, s)));
    v.losing = work.len();
    for s in (0..k).filter(|&s| g.need[s] > 0) {
        // Loops on which s begins every tick starved. They pass clock 0 and a full backlog: go from one to the other, among
        // the starved, until nothing is left or changes. (Without a full backlog each item comes just in time.)
        work.take(&begin);
        g.keep(&work, |i| starved(i, s));
        // `seen` leaves out the states with more in s.
        let (low, all) = (states * g.low[s], g.most[s] + 1);
        let few = (0..all).filter(|n| starved(n * low, s)).count();
        let small = |i: usize| (i / low / all * few + i / low % all) * low + i % low;
        let large = |j: usize| (j / low / few * all + j / low % few) * low + j % low;
        let seen = Set::new(g.size() / all * few);
        let list = |set: &Set, back: &(dyn Fn(usize) -> usize + Sync), f: &(dyn Fn(usize) -> bool + Sync)| share(set.0.len(), 1 << 14, |words, out| {
            for w in words {
                members(w, set.0[w].load(Relaxed), |j| { let i = back(j); if f(i) { out.push(i) } });
            }
        });
        let follow = |mut front: Vec<usize>| while !front.is_empty() {
            front = share(front.len(), 1000, |part, new| front[part].iter().for_each(|&i| {
                g.next(i, |j| if work.has(j) && seen.add(small(j)) { new.push(j) });
            }));
        };
        let zero = |i: usize| i < g.used * g.counts * states;
        let mut front = list(&work, &|i| i, &zero);
        while !front.is_empty() {
            let n = front.len();
            seen.clear();
            follow(front);
            front = list(&seen, &large, &full);
            seen.clear();
            front.iter().for_each(|&i| { seen.add(small(i)); });
            follow(front);
            front = list(&seen, &large, &zero);
            if front.len() == n {
                v.rounds = None;
                return Ok(v);
            }
        }
        drop(seen);
        eprintln!("  smelter {s}: never starved for good");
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
            eprintln!("  smelter {s}, round {round}: {n} states with a full backlog, then {now}");
            if now == 0 {
                break;
            }
            v.rounds = v.rounds.max(Some(round));
            if now == n {
                // The sets only shrink: the same number is the same set.
                v.rounds = None;
                return Ok(v);
            }
            n = now;
        }
    }
    Ok(v)
}

/// What smelters that share a way out make, whatever they do.
#[derive(Clone, Debug)]
pub struct Vent {
    pub smelters: Vec<usize>,
    pub orders: usize,
    pub states: usize,
    /// The most of it that ever waits in one of them. With `full` it would stand still.
    pub most: u32,
    pub full: u32,
}

/// Whether silicon can ever stop a smelter: like `Line`, for all update orders and neighbor orders. A smelter finishes at
/// most one craft between 40 n and 40 n + 40, at any tick, and offers silicon to any neighbor first, then and every 5
/// ticks. `flows` and `pull` come from `World::apart` and
/// `World::pull`.
pub fn vent(w: &World, flows: &[(usize, usize, u8)], pull: Option<Pull>, limit: usize) -> Result<Vec<Vent>, String> {
    let smelters = w.smelters();
    let product = w.products()[0];
    if product >= ITEMS as u8 {
        return Ok(vec![]);
    }
    let recipes = w.recipes();
    let within = pull.map_or(1, |p| p.within as i64);
    let mut group: Vec<usize> = (0..w.neighbors().len()).collect();
    for &(b, src, _) in flows.iter().filter(|f| f.2 == product && w.block(f.0) != Block::Void) {
        let (a, b) = (group[b], group[src]);
        group.iter_mut().filter(|g| **g == a).for_each(|g| *g = b);
    }
    let mut out: Vec<Vent> = vec![];
    let mut groups: Vec<usize> = smelters.iter().map(|&s| group[s]).collect();
    groups.sort();
    groups.dedup();
    for g in groups {
        let mine: Vec<usize> = (0..smelters.len()).filter(|&s| group[smelters[s]] == g).collect();
        let of = one(mine.iter().map(|&s| recipes[s])).ok_or("different crafters share a way out")?;
        let time = of.time as i64;
        if time % 5 != 0 {
            return Err(format!("a craft of {time} ticks"));
        }
        let takers: Vec<Vec<usize>> = (0..smelters.len()).map(|s| {
            let near = &w.neighbors()[smelters[s]];
            let all: Vec<usize> = (0..near.len()).filter(|&i| flows.contains(&(near[i], smelters[s], product))).collect();
            if all.is_empty() { vec![0] } else { all }
        }).collect();
        let hauler = (0..group.len()).find(|&b| group[b] == g && w.block(b) == Block::Unloader);
        let parts: Vec<usize> = (0..group.len()).filter(|&b| group[b] == g && (smelters.contains(&b) || w.movers().contains(&b) || Some(b) == hauler)).collect();
        let mut orders: Vec<Vec<usize>> = vec![vec![]];
        for i in 0..parts.len() {
            orders = orders.iter().flat_map(|o| (0..=i).map(|at| [&o[..at], &parts[i..=i], &o[at..]].concat()).collect::<Vec<_>>()).collect();
        }
        let mut start = w.clone();
        start.tick();
        start.still();
        let mut seen: std::collections::HashSet<u128> = std::collections::HashSet::new();
        let mut key = vec![];
        // The tick within 40, who has crafted, whether the unloader did its duty since the last 20 n, and the rest.
        let mut stack = vec![(0i64, 0usize, false, start)];
        let mut most = 0;
        while let Some((clock, used, duty, at)) = stack.pop() {
            let ways: Vec<Vec<(bool, [usize; 2])>> = mine.iter().map(|&s| {
                let made: &[bool] = if used >> s & 1 == 1 { &[false] } else { &[false, true] };
                let waiting = at.holds(smelters[s])[product as usize] > 0;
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
                let (next, now) = if clock == time - 1 { (0, 0) } else { (clock + 1, now) };
                let hauls: &[(bool, bool)] = if hauler.is_some() { &[(false, false), (true, false), (true, true)] } else { &[(false, false)] };
                for (order, &(turn, second)) in orders.iter().flat_map(|o| hauls.iter().map(move |h| (o, h))) {
                    let mut v = at.clone();
                    v.vented(order, vents.clone(), clock + time - 1);
                    v.haul(turn, second);
                    v.tick();
                    v.still_vented();
                    let duty = duty || v.hauled();
                    if clock % within == within - 1 && !duty && hauler.is_some() {
                        continue;
                    }
                    let duty = duty && clock % within != within - 1;
                    most = most.max(mine.iter().map(|&s| v.holds(smelters[s])[product as usize]).max().unwrap());
                    v.key(&mut key);
                    key.extend([next as u32, now as u32, duty as u32]);
                    if seen.insert(drift::hash(&key)) {
                        if seen.len() > limit {
                            return Err(format!("more than {limit} states of what they make"));
                        }
                        stack.push((next, now, duty, v));
                    }
                }
            }
        }
        out.push(Vent { smelters: mine, orders: orders.len(), states: seen.len(), most, full: (of.capacity - of.gives(product) + 1) as u32 });
    }
    Ok(out)
}

/// Runs `w` with any arrivals and checks that each tick is a step `decide` knows of. Says after how many ticks it isn't.
pub fn check(line: &Line, pull: Option<Pull>, mut w: World, ticks: u64, seed: u64) -> Result<(), u64> {
    let g = Graph::new(line, pull);
    // Flip bits that never change here serve another item.
    let mine: Vec<u32> = (0..line.traces[0].1.len()).map(|k| line.traces.iter().fold(0, |a, t| a | t.1[k])).collect();
    let trace = |w: &World| {
        let (a, b) = w.traces(line.item, &line.belts);
        (a, b.iter().zip(&mine).map(|(b, m)| b & m).collect::<Vec<u32>>())
    };
    let ids: HashMap<&(Vec<u32>, Vec<u32>), usize> = line.traces.iter().enumerate().map(|(i, t)| (t, i)).collect();
    let mut rng = Rng(seed);
    let (mut used, mut at, mut crafts) = (0, vec![], w.crafts());
    let mut ways = vec![1; w.tabs().len()];
    for t in 0..ticks {
        if rng.below(300) == 0 {
            ways.iter_mut().for_each(|w| *w = [1, 1, 2, 10, 60, 1_000_000][rng.below(6)]);
        }
        ways.iter().enumerate().for_each(|(k, &n)| w.bring(k, rng.below(n) == 0));
        w.tick();
        let clock = t as usize % g.time;
        let now = w.crafts();
        (0..now.len()).filter(|&s| now[s] > crafts[s] && g.need[s] > 0).for_each(|s| used |= 1 << s);
        crafts = now;
        if clock == g.time - 1 {
            used = 0;
        }
        let mut have = [0; 8];
        w.stores(line.item).iter().enumerate().filter(|x| g.need[x.0] > 0).for_each(|(s, &n)| have[s] = n as usize);
        let &l = ids.get(&trace(&w)).ok_or(t)?;
        // Whether the unloader did its duty can't be seen: all ways that fit what can.
        let fit: Vec<usize> = [0, 1 << line.smelters].iter().take(1 + pull.is_some() as usize)
            .map(|duty| g.index((clock + 1) % g.time, &Now { have, used: used | duty }, l)).collect();
        let mut now = vec![];
        at.iter().for_each(|&from| { g.next(from, |j| if fit.contains(&j) && !now.contains(&j) { now.push(j) }); });
        if at.is_empty() && t == 0 {
            now = fit;
        }
        if now.is_empty() {
            return Err(t);
        }
        at = now;
    }
    Ok(())
}
