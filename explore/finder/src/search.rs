//! Branch and bound by simulation. A print starts with every free tile open. It runs until something asks an open tile a
//! question that its types answer differently; then the tile's types are divided. A run that ends badly before that
//! ends badly for everything the open tiles can become.
use crate::{geo::*, recipe::*, world::*};

#[derive(Clone, Debug)]
pub struct Part { pub geo: u32, pub ports: Vec<u8>, pub dom: Vec<Set>, pub yes: u64, pub no: u64, pub stage: u8, pub worst: (u64, u64), /** its share of the whole search */ pub share: f64 }

/// What is asked of a print: more than `over` / 4 or at least `least` / 4 machines' worth of product.
pub struct Ask { pub k: u32, /** quarters of a machine; 0: anything above k - 1 machines */ pub quarters: u32, pub ticks: u32, pub stages: Vec<Vec<Come>> }

impl Ask {
    pub fn new(r: &Recipe, k: u32, quarters: u32, ticks: u32) -> Ask {
        let n = r.inputs.len();
        let mut stages = vec![vec![Come::Flood; n]];
        if quarters > 0 {
            let late: Vec<Come> = r.inputs.iter().map(|&i| Come::Late(r.need[i as usize] * quarters, 4 * r.time)).collect();
            stages.push(late.clone());
            if n > 1 {
                for i in 0..n { let mut v = late.clone(); v[i] = Come::Flood; stages.push(v); }
                if n > 2 { for i in 0..n { let mut v = vec![Come::Flood; n]; v[i] = late[i]; stages.push(v); } }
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
pub enum End { Event(Event), Leak, Slow, Good(u64, u64), Unsettled }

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

pub struct Runner<'a> { pub r: &'a Recipe, pub gs: &'a [Geo], pub a: &'a Ask, pub order: u64, key: Vec<u32>, saved: Vec<u32>, pub ticks: u64, rng: Rng, verify: usize, pub dead: u64 }
impl<'a> Runner<'a> {
    pub fn new(r: &'a Recipe, gs: &'a [Geo], a: &'a Ask, order: u64) -> Self { Runner { r, gs, a, order, key: vec![], saved: vec![], ticks: 0, rng: Rng(99), verify: std::env::var("VERIFY").map_or(0, |x| x.parse().unwrap()), dead: 0 } }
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
        let order = Self::order_of(g, self.order);
        let mut w = World::new(self.r, g, &Setup { ports: &p.ports, dom: &p.dom, yes: p.yes, no: p.no, order: &order, float: false, seed: 0, awake: self.verify > 0, beam: false });
        for (f, c) in w.feeds.iter_mut().zip(&self.a.stages[stage]) { f.come = *c; }
        let end = self.follow(&mut w);
        self.ticks += w.now as u64;
        end
    }
    pub fn follow(&mut self, w: &mut World) -> End {
        let product = self.r.product as usize;
        let n = self.r.n();
        let (mut next, mut at, mut sold) = (20u32, 0u32, 0u64);
        w.key(&mut self.saved);
        while w.now < self.a.ticks {
            w.tick();
            if let Some(e) = w.event.get() { return End::Event(e); }
            if (0..n).any(|i| i != product && w.sold[i] > 0) { return End::Leak; }
            if w.now % 20 != 0 { continue; }
            w.key(&mut self.key);
            if self.key == self.saved {
                let (s, t) = (w.sold[product] - sold, (w.now - at) as u64);
                return if self.a.enough(self.r, s, t) { End::Good(s, t) } else { End::Slow };
            }
            if w.now >= next { std::mem::swap(&mut self.key, &mut self.saved); at = w.now; sold = w.sold[product]; next = w.now * 2; }
        }
        End::Unsettled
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
        if matches!(end, End::Event(_) | End::Unsettled) { return; }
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
    /// One step of the search. Some: the part has passed every supply, or a run did not settle.
    pub fn step(&mut self, p: Part, out: &mut Vec<Part>, fails: &mut [u64; 4]) -> Option<(Part, bool)> {
        if self.first(&p, out) { return None; }
        let mut p = p;
        let mut sure = true;
        while (p.stage as usize) < self.a.stages.len() {
            let end = self.run(&p, p.stage as usize);
            if self.verify > 0 { self.check(&p, end); }
            match end {
                End::Leak => { fails[0] += 1; return None; }
                End::Slow => { fails[1] += 1; return None; }
                End::Unsettled => { fails[2] += 1; sure = false; }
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
