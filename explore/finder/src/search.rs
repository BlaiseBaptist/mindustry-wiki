//! Branch and bound by simulation. A print starts with every free tile open. It runs until something asks an open tile a
//! question that its types answer differently; then the tile's types are divided. A run that ends badly before that
//! ends badly for everything the open tiles can become.
use crate::{geo::*, recipe::*, world::*};
use std::sync::atomic::{AtomicU32, Ordering::Relaxed};

#[derive(Clone, Debug)]
pub struct Part { pub geo: u32, pub ports: Vec<u8>, pub dom: Vec<Set>, pub yes: u64, pub no: u64, pub stage: u8, pub worst: (u64, u64), /** its share of the whole search */ pub share: f64 }

/// One run that a print has to pass.
#[derive(Clone, Debug)]
pub struct Stage { pub comes: Vec<Come>, /** see `Runner::order_of` */ pub order: u64, pub float: bool, /** of the neighbours' order and the unloaders' counters; 0: as built */ pub seed: u64, pub beam: bool }

/// What is asked of a print: more than k - 1 machines' worth of product (`quarters` 0), or `quarters` / 4 of a machine's.
pub struct Ask { pub k: u32, pub quarters: u32, pub ticks: u32, pub stages: Vec<Stage> }

/// The supplies to try at a guarantee of `quarters` / 4 machines: all late, one early and the rest late, one late and the rest early, and rough ones.
pub fn supplies(r: &Recipe, quarters: u32, rough: u32) -> Vec<Vec<Come>> {
    let n = r.inputs.len();
    let g: Vec<(u32, u32)> = r.inputs.iter().map(|&i| (r.need[i as usize] * quarters, 4 * r.time)).collect();
    let late: Vec<Come> = g.iter().map(|&(a, b)| Come::Late(a, b)).collect();
    let mut v = vec![late.clone()];
    if n > 1 {
        for i in 0..n { let mut x = late.clone(); x[i] = Come::Flood; v.push(x); }
        if n > 2 { for i in 0..n { let mut x = vec![Come::Flood; n]; x[i] = late[i]; v.push(x); } }
    }
    for s in 0..rough { v.push(g.iter().enumerate().map(|(i, &(a, b))| match (s + i as u32) % 5 { 4 => Come::Flood, 3 => late[i], _ => Come::Rough(a, b, s * 7 + i as u32) }).collect()); }
    v
}

impl Ask {
    /// hard: how many rough supplies, each with an order, counters and timing of its own.
    pub fn new(r: &Recipe, k: u32, quarters: u32, ticks: u32, order: u64, hard: u32) -> Ask {
        let n = r.inputs.len();
        let plain = |comes: Vec<Come>| Stage { comes, order, float: false, seed: 0, beam: false };
        let mut stages = vec![plain(vec![Come::Flood; n])];
        if quarters > 0 {
            let all = supplies(r, quarters, hard);
            let easy = all.len() - hard as usize;
            stages.extend(all[..easy].iter().cloned().map(plain));
            if hard > 0 {
                // the flood and the late supplies again with other orders and the game's rounding
                for (i, o) in [(0u64, 1u64), (1, 2), (2, 3), (3, 5)] {
                    let float = i % 2 == 0;
                    stages.push(Stage { comes: vec![Come::Flood; n], order: o, float, seed: i, beam: i % 2 == 1 });
                    for (j, c) in all[..easy].iter().enumerate() { stages.push(Stage { comes: c.clone(), order: o + 4 * j as u64, float: float ^ (j % 2 == 1), seed: i * 9 + j as u64, beam: j % 2 == 0 }); }
                }
                for (j, c) in all[easy..].iter().enumerate() { stages.push(Stage { comes: c.clone(), order: 40 + j as u64 / 2, float: j % 2 == 1, seed: 100 + j as u64, beam: j % 3 == 0 }); }
            }
        }
        Ask { k, quarters, ticks, stages }
    }
    /// Is sold in ticks enough?
    pub fn enough(&self, r: &Recipe, sold: u64, ticks: u64) -> bool {
        if self.quarters == 0 { sold * r.time as u64 > (self.k - 1) as u64 * r.amount as u64 * ticks } else { sold * 4 * r.time as u64 >= self.quarters as u64 * r.amount as u64 * ticks }
    }
    /// Product a second that the least request of this kind asks for.
    pub fn rate(&self, r: &Recipe) -> f64 { r.rate() * if self.quarters == 0 { (self.k - 1) as f64 } else { self.quarters as f64 / 4.0 } }
}

#[derive(Clone, Copy, PartialEq, Debug)]
pub enum End { Event(Event), Leak, Slow, Good(u64, u64), /** no exact repeat, but short of the rate over a long time */ Behind, /** no exact repeat; kept the rate over a long time */ Kept, Unsettled }

pub fn known(g: &Geo, p: &Part, c: usize) -> Option<T> { (p.dom[c].count_ones() == 1).then(|| g.kinds[c].t[p.dom[c].trailing_zeros() as usize]) }

/// False if no choice for the open tiles can work, by reach alone.
pub fn alive(r: &Recipe, g: &Geo, need: u32, p: &mut Part) -> bool {
    let nc = g.cells.len();
    // links go to spans of the same kind that don't link back
    for c in 0..nc {
        if let Some(T::Span(k, to)) = known(g, p, c) { if to != NONE {
            let t = to as usize;
            let kt = &g.kinds[t];
            p.dom[t] &= kt.spans & !kt.to[c] & kt.t.iter().enumerate().filter(|(_, x)| matches!(x, T::Span(q, _) if *q == k)).fold(0, |a, (i, _)| a | 1 << i);
        } }
    }
    for c in 0..nc {
        if p.dom[c] & g.kinds[c].spans & !g.kinds[c].ends != 0 { for m in 0..nc { if p.dom[c] & g.kinds[c].to[m] != 0 && p.dom[m] & g.kinds[m].spans == 0 { p.dom[c] &= !g.kinds[c].to[m]; } } }
        if p.dom[c] == 0 { return false; }
    }
    if (r.power || (0..nc).any(|c| matches!(known(g, p, c), Some(T::Span(true, to)) if to != NONE))) && !(0..nc).any(|c| p.dom[c] & g.kinds[c].node != 0) { return false; }
    let mut run = (1u32 << g.machines.len()) - 1;
    for (i, &o) in p.ports.iter().enumerate() {
        let (c, side, _) = g.outer[o as usize];
        let mut f = Flood::new(r, g, &p.dom, r.inputs[i], vec![]);
        if c >= 100 { f.dist(c - 100); } else {
            f.enter(c, (side + 2) % 4, 0, true);
            if p.dom[c as usize] & g.kinds[c as usize].spans != 0 { f.link(c); }
        }
        f.run();
        run &= f.machines;
        if run.count_ones() < need { return false; }
    }
    let ports = p.ports.iter().fold(0u64, |a, &o| a | 1 << o);
    let mut n = 0;
    for m in 0..g.machines.len() as u8 {
        if run >> m & 1 == 0 { continue; }
        let mut f = Flood::new(r, g, &p.dom, r.product, vec![]);
        for &(c, d) in &g.touch[m as usize] { f.enter(c, d, 0, false); }
        for &i in &g.machine_dist[m as usize] { f.dist(i); }
        f.lift(m);
        f.run();
        if f.outer & !p.no & !ports != 0 { n += 1; }
    }
    n >= need
}

/// Every choice of ports for a placement, each once up to the placement's own symmetries.
pub fn starts(r: &Recipe, g: &Geo, geo: u32, a: &Ask) -> Vec<Part> {
    let full: Vec<Set> = g.kinds.iter().map(|k| if k.t.len() == 128 { !0 } else { (1 << k.t.len()) - 1 }).collect();
    let n = r.inputs.len();
    let mut out = vec![];
    let mut go = vec![vec![]];
    while let Some(v) = go.pop() {
        if v.len() < n { for o in 0..g.outer.len() as u8 { if !v.contains(&o) { let mut w: Vec<u8> = v.clone(); w.push(o); go.push(w); } } continue; }
        if g.autos.iter().any(|t| v.iter().map(|&o| t[o as usize]).collect::<Vec<_>>() < v) { continue; }
        let mut dom = full.clone();
        let mut ok = true;
        for (i, &o) in v.iter().enumerate() {
            let (c, side, _) = g.outer[o as usize];
            let use_ = r.use_of(r.inputs[i], a.rate(r));
            if c >= 100 { ok &= use_ <= 11.0; continue; }
            let k = &g.kinds[c as usize];
            dom[c as usize] &= (k.takes[side as usize][1] | k.ends) & k.t.iter().enumerate().filter(|(_, x)| x.carries() >= use_).fold(0, |a, (i, _)| a | 1 << i);
        }
        let mut p = Part { geo, ports: v, dom, yes: 0, no: 0, stage: 0, worst: (1, 0), share: 0.0 };
        if ok && alive(r, g, a.k, &mut p) { out.push(p); }
    }
    out
}

pub struct Runner<'a> { pub r: &'a Recipe, pub gs: &'a [Geo], pub a: &'a Ask, /** no print that costs this or more */ pub bound: &'a AtomicU32, key: Vec<u32>, saved: Vec<u32>, pub ticks: u64, rng: Rng, verify: usize, pub dead: u64 }
impl<'a> Runner<'a> {
    pub fn new(r: &'a Recipe, gs: &'a [Geo], a: &'a Ask, bound: &'a AtomicU32) -> Self { Runner { r, gs, a, bound, key: vec![], saved: vec![], ticks: 0, rng: Rng(99), verify: std::env::var("VERIFY").map_or(0, |x| x.parse().unwrap()), dead: 0 } }
    pub fn order_of(g: &Geo, order: u64) -> Vec<u8> {
        let mut v: Vec<u8> = (0..(g.machines.len() + g.dists.len() + g.cells.len()) as u8).collect();
        if order == 1 { v.reverse(); } else if order > 1 { Rng(order).shuffle(&mut v); }
        v
    }
    /// Choices that can't wait for the run.
    fn first(&mut self, p: &Part, out: &mut Vec<Part>) -> bool {
        let g = &self.gs[p.geo as usize];
        for &o in &p.ports {
            let c = g.outer[o as usize].0 as usize;
            if c >= 100 || group(&g.kinds[c], p.dom[c]).is_some() { continue; }
            // what stands outside depends on whether it is a belt, or a bridge without a link
            let own = p.dom[c] & (g.kinds[c].belts | g.kinds[c].ends);
            if own != 0 { self.split(p, c, own, out); return true; }
        }
        for c in 0..g.cells.len() {
            if !matches!(known(g, p, c), Some(T::Plast(_))) { continue; }
            for e in 0..4 { if let At::Cell(m) = g.side[c][e] { let m = m as usize; let own = p.dom[m] & g.kinds[m].plast; if own != 0 && p.dom[m].count_ones() > 1 { self.split(p, m, own, out); return true; } } }
        }
        false
    }
    /// Each type of `single` by itself, the others together.
    fn split(&mut self, p: &Part, c: usize, single: Set, out: &mut Vec<Part>) {
        let g = &self.gs[p.geo as usize];
        let rest = p.dom[c] & !single;
        assert!(p.dom[c] & single != 0 && (rest != 0 || group(&g.kinds[c], p.dom[c]).is_none()), "a split that divides nothing: cell {c} {:?} single {single:b} {:?}", p, g.cells);
        for s in groups(&g.kinds[c], p.dom[c] & single).into_iter().chain((rest != 0).then_some(rest)) {
            let mut q = p.clone();
            q.dom[c] = s;
            let whole = (self.verify > 0).then(|| q.clone());
            if alive(self.r, g, self.a.k, &mut q) { out.push(q); } else if let Some(q) = whole { self.dead(&q); }
        }
    }
    /// Runs one supply. Good: the product sold in so many ticks of the state that repeats.
    pub fn run(&mut self, p: &Part, stage: usize) -> End {
        let g = &self.gs[p.geo as usize];
        let st = &self.a.stages[stage];
        let order = Self::order_of(g, st.order);
        let mut w = World::new(self.r, g, &Setup { ports: &p.ports, dom: &p.dom, yes: p.yes, no: p.no, order: &order, float: st.float, seed: st.seed, awake: self.verify > 0, beam: st.beam });
        for (f, c) in w.feeds.iter_mut().zip(&st.comes) { f.come = *c; }
        let end = self.follow(&mut w);
        self.ticks += w.now as u64;
        end
    }
    pub fn follow(&mut self, w: &mut World) -> End {
        let product = self.r.product as usize;
        let n = self.r.n();
        // under Float the machines' work counts, else what is delivered
        let amount = self.r.amount as u64;
        let made = |w: &World| if w.float { w.each().iter().sum::<u64>() * amount } else { w.sold[product] };
        let rough = w.feeds.iter().any(|f| matches!(f.come, Come::Rough(..)));
        let step = if rough { PERIOD } else { 20 };
        let most = if rough { self.a.ticks.max(40 * PERIOD) } else { self.a.ticks };
        let (mut next, mut at, mut sold) = (step, 0u32, 0u64);
        w.key(&mut self.saved);
        let mut half = 0;
        while w.now < most {
            w.tick();
            if w.now == most / 2 { half = made(w); }
            if let Some(e) = w.event.get() { return End::Event(e); }
            if (0..n).any(|i| i != product && w.sold[i] > 0) { return End::Leak; }
            if w.now % step != 0 { continue; }
            w.key(&mut self.key);
            if self.key == self.saved {
                let (s, t) = (made(w) - sold, (w.now - at) as u64);
                return if self.a.enough(self.r, s, t) { End::Good(s, t) } else { End::Slow };
            }
            if w.now >= next { std::mem::swap(&mut self.key, &mut self.saved); at = w.now; sold = made(w); next = w.now * 2; }
        }
        // a machine's store of slack for each machine
        let slack = 12 * amount * w.each().len() as u64;
        if self.a.quarters == 0 { End::Unsettled } else if self.a.enough(self.r, made(w) - half + slack, (most - most / 2) as u64) { End::Kept } else { End::Behind }
    }
    /// A print that reach alone ruled out has to fail when it runs.
    fn dead(&mut self, p: &Part) {
        let g = &self.gs[p.geo as usize];
        'some: for _ in 0..self.verify {
            let mut q = p.clone();
            for c in 0..g.cells.len() { let v: Vec<Set> = one(q.dom[c]).collect(); q.dom[c] = v[self.rng.below(v.len())]; }
            let t: Vec<T> = (0..g.cells.len()).map(|c| known(g, &q, c).unwrap()).collect();
            // without power, or with a link to nothing, it is no print
            if self.r.power && !t.contains(&T::Node) { continue; }
            for x in t.iter().enumerate() { if let (c, T::Span(k, to)) = (x.0, *x.1) { if to != NONE {
                if !matches!(t[to as usize], T::Span(q, back) if q == k && back as usize != c) || k && !t.contains(&T::Node) { continue 'some; }
            } } }
            for o in 0..g.outer.len() { if (p.yes | p.no) >> o & 1 == 0 { if self.rng.below(2) == 0 { q.yes |= 1 << o } else { q.no |= 1 << o } } }
            let e = self.run(&q, 0);
            self.dead += 1;
            assert!(!matches!(e, End::Good(..)), "ruled out {p:?}\nprint {q:?} {e:?}\ncells {:?} types {t:?} machines {:?}", g.cells, g.machines);
        }
    }
    /// Any print that the part stands for has to end as the part did.
    fn check(&mut self, p: &Part, end: End) {
        if matches!(end, End::Event(_) | End::Unsettled | End::Kept | End::Behind) { return; }
        let g = &self.gs[p.geo as usize];
        for _ in 0..self.verify {
            let mut q = p.clone();
            let mut fits = true;
            for c in 0..g.cells.len() {
                let v: Vec<Set> = one(q.dom[c]).collect();
                if v.is_empty() { fits = false; break; }
                q.dom[c] = v[self.rng.below(v.len())];
                // only for what links leave open
                let (r, k) = (self.r, self.a.k);
                if !alive(r, g, k, &mut q) { fits = false; break; }
            }
            if !fits { continue; }
            for o in 0..g.outer.len() { if (p.yes | p.no) >> o & 1 == 0 { if self.rng.below(2) == 0 { q.yes |= 1 << o } else { q.no |= 1 << o } } }
            let e = self.run(&q, p.stage as usize);
            let same = match (end, e) { (End::Good(a, b), End::Good(c, d)) => a * d == b * c, (a, b) => a == b };
            assert!(same, "part {p:?} {end:?}\nprint {q:?} {e:?}\ncells {:?} types {:?}", g.cells, (0..g.cells.len()).map(|c| known(g, &q, c).unwrap()).collect::<Vec<_>>());
        }
    }
    /// No print that the part stands for costs less.
    pub fn least(&self, p: &Part) -> u32 {
        let g = &self.gs[p.geo as usize];
        let mut sum = self.r.cost * g.machines.len() as u32 + 8 * g.dists.len() as u32;
        let (mut node, mut more) = (!self.r.power, 8);
        for c in 0..g.cells.len() {
            let k = &g.kinds[c];
            // k.t is sorted by cost
            let own = k.costs[p.dom[c].trailing_zeros() as usize];
            sum += own;
            if p.dom[c] == k.node { node = true; }
            if p.dom[c] & k.node != 0 { more = more.min(8 - own.min(8)); }
        }
        sum + if node { 0 } else { more }
    }
    /// Does a finished print pass every run?
    pub fn passes(&mut self, p: &Part) -> bool { (0..self.a.stages.len()).all(|i| { let e = self.run(p, i); let ok = matches!(e, End::Good(..) | End::Kept); if !ok && std::env::var("WHY").is_ok() { println!("# {i} {:?} {e:?}", self.a.stages[i]); } ok }) }
    /// One step of the search. Some: the part has passed every supply, or a run did not settle.
    pub fn step(&mut self, p: Part, out: &mut Vec<Part>, fails: &mut [u64; 4]) -> Option<(Part, bool)> {
        if self.least(&p) >= self.bound.load(Relaxed) { return None; }
        if self.first(&p, out) { return None; }
        let mut p = p;
        let mut sure = true;
        while (p.stage as usize) < self.a.stages.len() {
            let end = self.run(&p, p.stage as usize);
            if self.verify > 0 { self.check(&p, end); }
            match end {
                End::Leak => { fails[0] += 1; return None; }
                End::Slow => { fails[1] += 1; return None; }
                End::Behind => { fails[2] += 1; return None; }
                End::Kept => {}
                End::Unsettled => { fails[3] += 1; sure = false; }
                End::Good(s, t) => if s * p.worst.1 < p.worst.0 * t || p.worst.1 == 0 { p.worst = (s, t); },
                End::Event(e) => {
                    let g = &self.gs[p.geo as usize];
                    match e {
                        Event::Ask { cell, side, belt } => { let c = cell as usize; let t = if side == 4 { p.dom[c] } else { takers(g, &p.dom, c, side as usize, belt) }; self.split(&p, c, t, out); }
                        Event::Exist { cell } => { let c = cell as usize; self.split(&p, c, g.kinds[c].empty, out); }
                        Event::Act { cell, items } => { let c = cell as usize; let t = (0..self.r.n()).filter(|i| items >> i & 1 == 1).fold(0, |a, i| a | g.kinds[c].lifts[i]); self.split(&p, c, t, out); }
                        Event::Divide { cell, codes } => { let c = cell as usize; let t = one(p.dom[c]).filter(|b| code(g.kinds[c].t[b.trailing_zeros() as usize]) & codes != 0).fold(0, |a, b| a | b); self.split(&p, c, t, out); }
                        Event::Link { from, to, phase } => { let c = from as usize; let t = links(&g.kinds[c], phase, to as usize); self.split(&p, c, t, out); }
                        Event::Outlet(o) => for yes in [true, false] { let mut q = p.clone(); if yes { q.yes |= 1 << o } else { q.no |= 1 << o } if yes || alive(self.r, g, self.a.k, &mut q) { out.push(q); } },
                    }
                    return None;
                }
            }
            p.stage += 1;
        }
        Some((p, sure))
    }
}
