//! Looks for prints of surge smelters in a given box.
//!   surge find WIDTH HEIGHT SMELTERS [--seconds N] [--seed N] [--large]
//!   surge follow PRINT BEAMS MILLION_TICKS
//! Simulated annealing on every core: change a block, a setting, a port or a maker's place, run the print for a while
//! in sim2, and keep what makes more. What it finds is only a candidate: it is run again with uneven supply, other
//! orders and both timings before it is printed. Finding nothing proves nothing.
use sim2::print::{Inlet, Outlet, Print};
use sim2::*;
use std::collections::HashSet;
#[allow(dead_code)]
#[path = "../../../sim2/src/cases.rs"]
mod cases;
use std::sync::{atomic::{AtomicBool, AtomicU64, Ordering::Relaxed}, Mutex};
use std::time::{Duration, Instant};

pub struct Dice(pub u64);
impl Dice {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }
    fn unit(&mut self) -> f64 {
        (self.next() >> 11) as f64 / (1u64 << 53) as f64
    }
    fn pick<T: Copy>(&mut self, v: &[T]) -> T {
        v[self.below(v.len())]
    }
}

/// A side of an edge tile that looks out of the box.
type Face = (i32, i32, usize);

#[derive(Clone)]
struct Plan {
    w: i32,
    h: i32,
    makers: Vec<(i32, i32)>,
    /// Of each cell; `None` under a maker or a large node, and where nothing stands.
    cells: Vec<Option<Place>>,
    node: (i32, i32),
    large: bool,
    plain: bool,
    inlets: [Face; 4],
    outlets: Vec<Face>,
}

const ITEMS: [u8; 4] = [COPPER, LEAD, TITANIUM, SILICON];
/// What one smelter eats a second.
const EATS: [f64; 4] = [2.4, 3.2, 1.6, 2.4];

impl Plan {
    fn faces(&self) -> Vec<Face> {
        let mut out = vec![];
        for y in 0..self.h {
            for x in 0..self.w {
                if self.taken(x, y) {
                    continue;
                }
                for (d, on) in [x == self.w - 1, y == self.h - 1, x == 0, y == 0].into_iter().enumerate() {
                    if on {
                        out.push((x, y, d));
                    }
                }
            }
        }
        out
    }
    fn on_maker(&self, x: i32, y: i32) -> bool {
        self.makers.iter().any(|&(a, b)| (a..a + 3).contains(&x) && (b..b + 3).contains(&y))
    }
    fn on_node(&self, x: i32, y: i32) -> bool {
        let s = if self.large { 2 } else { 1 };
        (self.node.0..self.node.0 + s).contains(&x) && (self.node.1..self.node.1 + s).contains(&y)
    }
    fn taken(&self, x: i32, y: i32) -> bool {
        self.on_maker(x, y) || self.on_node(x, y)
    }
    fn free(&self) -> Vec<(i32, i32)> {
        (0..self.h).flat_map(|y| (0..self.w).map(move |x| (x, y))).filter(|&(x, y)| !self.taken(x, y)).collect()
    }
    fn block(&self, d: &mut Dice, x: i32, y: i32) -> Option<Place> {
        use Block::*;
        let mut block = d.pick(&[
            Sorter, Sorter, Sorter, InvertedSorter, InvertedSorter, InvertedSorter, Overflow, Overflow, Overflow, Underflow, Underflow,
            Conveyor, Titanium, Titanium, Armored, Router, Junction, Unloader, Unloader, Unloader, Bridge, Bridge, Plastanium, Phase, Node,
        ]);
        // PLAIN=1: no unloaders, bridges, phase or plastanium conveyors (easier to prove).
        while self.plain && matches!(block, Unloader | Bridge | Phase | Plastanium) {
            block = d.pick(&[Sorter, InvertedSorter, Overflow, Underflow, Conveyor, Titanium, Armored, Router, Junction]);
        }
        let mut p = Place::new(block, x, y, 0);
        match block {
            Node => return None,
            Sorter | InvertedSorter => p.item = Some(d.pick(&[COPPER, LEAD, TITANIUM, SILICON, SURGE])),
            Unloader => p.item = d.pick(&[None, None, Some(COPPER), Some(LEAD), Some(TITANIUM), Some(SILICON), Some(SURGE)]),
            Conveyor | Titanium | Armored | Plastanium => p.rot = d.below(4),
            Bridge | Phase => {
                let range = if block == Bridge { 4 } else { 12 };
                let to: Vec<(i32, i32)> = self.free().into_iter().filter(|&(u, v)| (u == x) != (v == y) && (u - x).abs() + (v - y).abs() <= range).collect();
                if !to.is_empty() && d.below(3) > 0 {
                    p.to = Some(d.pick(&to));
                }
            }
            _ => {}
        }
        Some(p)
    }
    fn at(&mut self, x: i32, y: i32) -> &mut Option<Place> {
        &mut self.cells[(y * self.w + x) as usize]
    }
    /// Places the makers and the node anew; `None` if they don't fit.
    fn place(&mut self, d: &mut Dice, n: usize) -> bool {
        for _ in 0..200 {
            self.makers.clear();
            self.node = (-9, -9);
            for _ in 0..n {
                let spots: Vec<(i32, i32)> = (0..self.h - 2).flat_map(|y| (0..self.w - 2).map(move |x| (x, y)))
                    .filter(|&(x, y)| self.makers.iter().all(|&(a, b)| (a - x).abs() >= 3 || (b - y).abs() >= 3)).collect();
                if spots.is_empty() {
                    break;
                }
                self.makers.push(d.pick(&spots));
            }
            if self.makers.len() == n && self.seat(d) {
                return true;
            }
        }
        false
    }
    fn seat(&mut self, d: &mut Dice) -> bool {
        let s = if self.large { 2 } else { 1 };
        self.node = (-9, -9);
        let spots: Vec<(i32, i32)> = (0..=self.h - s).flat_map(|y| (0..=self.w - s).map(move |x| (x, y)))
            .filter(|&(x, y)| (0..s * s).all(|i| !self.on_maker(x + i % s, y + i / s))).collect();
        if spots.is_empty() {
            return false;
        }
        self.node = d.pick(&spots);
        true
    }
    fn fill(&mut self, d: &mut Dice) {
        self.cells = vec![None; (self.w * self.h) as usize];
        for (x, y) in self.free() {
            *self.at(x, y) = self.block(d, x, y);
        }
    }
    /// Ports that no longer look out move elsewhere. `false` if there is no room.
    fn mend(&mut self, d: &mut Dice) -> bool {
        let faces = self.faces();
        if faces.len() < 5 {
            return false;
        }
        let mut used = HashSet::new();
        for i in 0..4 {
            if !faces.contains(&self.inlets[i]) || !used.insert(self.inlets[i]) {
                let open: Vec<Face> = faces.iter().copied().filter(|f| !self.inlets.contains(f) && !used.contains(f)).collect();
                self.inlets[i] = d.pick(&open);
                used.insert(self.inlets[i]);
            }
        }
        self.outlets.retain(|f| faces.contains(f) && !used.contains(f));
        if self.outlets.is_empty() {
            let open: Vec<Face> = faces.iter().copied().filter(|f| !used.contains(f)).collect();
            self.outlets.push(d.pick(&open));
        }
        for f in self.inlets.into_iter().chain(self.outlets.clone()) {
            if self.at(f.0, f.1).is_none() {
                *self.at(f.0, f.1) = (0..99).find_map(|_| self.block(d, f.0, f.1));
            }
        }
        // An inlet for more than 11 a second has to be a phase conveyor.
        let n = self.makers.len() as f64;
        for (i, f) in self.inlets.into_iter().enumerate() {
            if EATS[i] * n > 11.0 && self.at(f.0, f.1).as_ref().map_or(true, |p| p.block != Block::Phase) {
                *self.at(f.0, f.1) = (0..999).find_map(|_| self.block(d, f.0, f.1).filter(|p| p.block == Block::Phase));
            }
        }
        for f in self.outlets.clone() {
            if let Some(p) = self.at(f.0, f.1) {
                if p.block.is_belt() {
                    p.rot = f.2;
                }
            }
        }
        for f in self.inlets {
            if let Some(p) = self.at(f.0, f.1) {
                if p.block.is_belt() && p.rot == f.2 {
                    p.rot = (f.2 + 2) % 4;
                }
            }
        }
        true
    }
    fn change(&mut self, d: &mut Dice) -> bool {
        match d.below(20) {
            0 => {
                // A maker moves by a tile.
                let i = d.below(self.makers.len());
                let (dx, dy) = D4[d.below(4)];
                let (x, y) = (self.makers[i].0 + dx, self.makers[i].1 + dy);
                if x < 0 || y < 0 || x > self.w - 3 || y > self.h - 3 || self.makers.iter().enumerate().any(|(j, m)| j != i && (m.0 - x).abs() < 3 && (m.1 - y).abs() < 3) {
                    return false;
                }
                self.makers[i] = (x, y);
                if (0..9).any(|k| self.on_node(x + k % 3, y + k / 3)) && !self.seat(d) {
                    return false;
                }
            }
            1 => {
                if !self.seat(d) {
                    return false;
                }
            }
            2 | 3 => {
                let i = d.below(4);
                let j = d.below(5);
                if j < 4 {
                    self.inlets.swap(i, j);
                } else if !self.outlets.is_empty() {
                    let j = d.below(self.outlets.len());
                    std::mem::swap(&mut self.inlets[i], &mut self.outlets[j]);
                }
            }
            4 | 5 => {
                let faces = self.faces();
                self.inlets[d.below(4)] = d.pick(&faces);
            }
            6 | 7 => {
                let faces = self.faces();
                if self.outlets.len() > 1 && d.below(2) == 0 {
                    let i = d.below(self.outlets.len());
                    self.outlets.swap_remove(i);
                } else {
                    if d.below(2) == 0 {
                        self.outlets.clear();
                    }
                    let f = d.pick(&faces);
                    if !self.outlets.contains(&f) {
                        self.outlets.push(f);
                    }
                }
            }
            8 => {
                let free = self.free();
                let ((a, b), (x, y)) = (d.pick(&free), d.pick(&free));
                let (mut p, mut q) = (self.at(a, b).take(), self.at(x, y).take());
                if let Some(p) = &mut p { (p.x, p.y) = (x, y); }
                if let Some(q) = &mut q { (q.x, q.y) = (a, b); }
                *self.at(x, y) = p;
                if (a, b) != (x, y) {
                    *self.at(a, b) = q;
                }
            }
            _ => {
                let free = self.free();
                if free.is_empty() { return false; }
                let (x, y) = d.pick(&free);
                *self.at(x, y) = self.block(d, x, y);
            }
        }
        // What a maker or the node moved away from or onto.
        for y in 0..self.h {
            for x in 0..self.w {
                if self.taken(x, y) {
                    *self.at(x, y) = None;
                }
            }
        }
        for c in self.cells.iter_mut().flatten() {
            if let Some((x, y)) = c.to {
                if self.makers.iter().any(|&(a, b)| (a..a + 3).contains(&x) && (b..b + 3).contains(&y)) || (x, y) == self.node {
                    c.to = None;
                }
            }
        }
        self.mend(d)
    }
    fn print(&self) -> Option<Print> {
        let n = self.makers.len() as f64;
        let mut p = Print { name: format!("k{}-{}x{}", self.makers.len(), self.w, self.h), want: 0.8 * n, ..Print::default() };
        let mut node = Place::new(if self.large { Block::LargeNode } else { Block::Node }, self.node.0, self.node.1, 0);
        let mut links: Vec<(i32, i32)> = self.makers.clone();
        for &(x, y) in &self.makers {
            p.tiles.push(Place::new(Block::SurgeSmelter, x, y, 0));
        }
        for c in self.cells.iter().flatten() {
            if c.block == Block::Phase && c.to.is_some() {
                links.push((c.x, c.y));
            }
            p.tiles.push(c.clone());
        }
        let near = |a: &(i32, i32), s: i32| {
            let m = if self.large { 2 } else { 1 };
            let (x, y) = self.node;
            let ox = x < a.0 + s && a.0 < x + m;
            let oy = y < a.1 + s && a.1 < y + m;
            ox && (y + m == a.1 || a.1 + s == y) || oy && (x + m == a.0 || a.0 + s == x)
        };
        links.retain(|l| !near(l, if self.makers.contains(l) { 3 } else { 1 }));
        if !links.is_empty() {
            node.links = Some(links);
        }
        p.tiles.push(node);
        p.nodes = vec![self.node];
        for (i, f) in self.inlets.iter().enumerate() {
            let rate = EATS[i] * n;
            let block = self.cells[(f.1 * self.w + f.0) as usize].as_ref()?.block;
            if rate > match block { Block::Conveyor => 4.0, Block::Phase => 30.0, _ => 11.0 } {
                return None;
            }
            p.inlets.push(Inlet { item: ITEMS[i], x: f.0, y: f.1, from: f.2, rate });
        }
        p.outlets = self.outlets.iter().map(|f| Outlet { x: f.0, y: f.1, side: f.2 }).collect();
        Some(p)
    }
}

/// How much of the wanted rate a print makes, with a little for each input that reaches a maker.
fn score(p: &Print, o: &Options, ticks: u64) -> f64 {
    let Ok((site, _)) = p.site(o) else { return -9.0 };
    let Ok(mut w) = World::new(&site, o) else { return -9.0 };
    let half = ticks / 2;
    let n = p.crafters();
    let mut met = vec![[0u32; 4]; n];
    let mut before = 0;
    for t in 0..ticks {
        if t == half {
            before = w.made();
        }
        w.tick();
        if t % 50 == 49 {
            for (i, m) in met.iter_mut().enumerate() {
                let h = w.holds(i);
                for k in 0..4 {
                    m[k] = m[k].max(h[ITEMS[k] as usize]);
                }
            }
        }
        if t == 600 && w.crafts().iter().all(|&c| c == 0) {
            break;
        }
    }
    let out = (w.made() - before) as f64 / (half as f64 / 75.0) / n as f64;
    let fed = met.iter().flatten().map(|&m| (m > 0) as u32).sum::<u32>() as f64 / (4 * n) as f64;
    let crafts = w.crafts();
    let ran = crafts.iter().map(|&c| (c as f64 / (ticks as f64 / 75.0)).min(1.0)).sum::<f64>() / n as f64;
    let leaks = w.leaked() as f64;
    let whole = if out >= 1.0 && leaks == 0.0 { 0.2 } else { 0.0 };
    whole + out.min(1.0) + 0.3 * fed + 0.4 * ran - 0.3 * (leaks / (leaks + 20.0))
        - (leaks > 0.0) as u32 as f64 * 0.05
}

/// Only a print that makes all it should, and lets nothing else out, scores more than this.
const WHOLE: f64 = 1.75;

/// How many ticks the makers stood still, and whether that went on, over uneven runs.
fn steady(p: &Print, runs: u64, ticks: u64) -> Result<u64, String> {
    let mut worst = 0;
    for n in 0..runs {
        let o = Options {
            feed: if n < 4 { FeedCount::Exact } else { FeedCount::Float },
            neighbors: Neighbors::Shuffled(n),
            counters: Counters::Random(n),
            timing: if n % 2 == 0 { Timing::Float } else { Timing::Nominal },
            via: if n % 4 < 2 { Via::Direct } else { Via::Belt },
            ..Options::default()
        };
        let p = if n % 8 < 4 { p.reordered(Neighbors::Shuffled(n)) } else { p.clone() };
        let (site, notes) = p.site(&o)?;
        if let Some(n) = notes.first() {
            return Err(n.clone());
        }
        let mut w = World::new(&site, &o)?;
        let mut half = 0;
        for t in 0..ticks {
            if t == ticks / 2 {
                half = w.idle().iter().sum();
            }
            w.tick();
            for f in &site.feeds {
                let h = w.holds(f.entry);
                if (0..h.len()).any(|i| i != f.item as usize && h[i] > 0) {
                    return Err("a foreign item on an inlet".into());
                }
            }
        }
        let lost: u64 = w.idle().iter().sum();
        if w.leaked() > 0 {
            return Err("leaks".into());
        }
        if !w.powered().iter().all(|&x| x) {
            return Err("no power".into());
        }
        if lost > half + 800 || half > 20 * 75 * p.crafters() as u64 {
            return Err(format!("run {n}: {half} ticks lost in the first half, {} in the second", lost - half));
        }
        worst = worst.max(lost);
        // Lumps with long pauses, with other tile and neighbor orders.
        if n % 4 == 1 {
            let mut w = World::new(&site, &Options { feed: FeedCount::Pattern, ..o.clone() })?;
            w.spare = (0, 1);
            if let Some(f) = lumps::search(&w, n) {
                return Err(format!("run {n}: lumps on {:?}, {} lost", f.stopped, f.lost));
            }
        }
    }
    Ok(worst)
}

/// Drops blocks a print can do without, and takes cheaper ones.
fn trim(p: &Print) -> Print {
    let mut p = p.clone();
    let good = |q: &Print| q.crafters() == p.crafters() && score(q, &Options::default(), 4000) > WHOLE && steady(q, 16, 20_000).is_ok();
    let mut best = p.clone();
    let mut again = true;
    let end = Instant::now() + Duration::from_secs(90);
    while again && Instant::now() < end {
        again = false;
        for i in 0..best.tiles.len() {
            let t = best.tiles[i].clone();
            if t.block.crafts() || t.block.is_node() {
                continue;
            }
            let port = best.inlets.iter().map(|i| (i.x, i.y)).chain(best.outlets.iter().map(|o| (o.x, o.y))).any(|q| q == (t.x, t.y));
            let mut tries = vec![];
            if !port {
                let mut q = best.clone();
                q.tiles.remove(i);
                tries.push(q);
            }
            for b in [Block::Conveyor, Block::Titanium, Block::Router, Block::Junction, Block::Sorter, Block::InvertedSorter] {
                if b.cost() < t.block.cost() {
                    for rot in 0..if b.is_belt() { 4 } else { 1 } {
                        for item in if b == Block::Sorter || b == Block::InvertedSorter { vec![Some(COPPER), Some(LEAD), Some(TITANIUM), Some(SILICON), Some(SURGE), None] } else { vec![None] } {
                            let mut q = best.clone();
                            q.tiles[i] = Place { rot, item, ..Place::new(b, t.x, t.y, rot) };
                            let ok = q.inlets.iter().filter(|i| (i.x, i.y) == (t.x, t.y)).all(|i| b != Block::Conveyor || i.rate <= 4.0);
                            if ok {
                                tries.push(q);
                            }
                        }
                    }
                }
            }
            for q in tries {
                if Instant::now() > end { break; }
                if q.size() == best.size() && good(&q) {
                    best = q;
                    again = true;
                    break;
                }
            }
            if again {
                break;
            }
        }
    }
    p = best;
    p
}

fn find(w: i32, h: i32, n: usize, seconds: u64, seed: u64, large: bool) {
    let end = Instant::now() + Duration::from_secs(seconds);
    let seen = Mutex::new((HashSet::<u32>::new(), 0f64, 0usize));
    let runs = AtomicU64::new(0);
    let (starts, stop) = (AtomicU64::new(0), AtomicBool::new(false));
    std::thread::scope(|s| {
        for c in 0..std::env::var("THREADS").ok().and_then(|t| t.parse().ok()).unwrap_or(std::thread::available_parallelism().map_or(1, |n| n.get())) as u64 {
            let (seen, runs, starts, stop) = (&seen, &runs, &starts, &stop);
            s.spawn(move || {
                let mut d = Dice(seed * 1000 + c);
                let o = Options { timing: Timing::Nominal, ..Options::default() };
                while Instant::now() < end && !stop.load(Relaxed) {
                    let mut p = Plan { w, h, makers: vec![], cells: vec![], node: (-9, -9), large, plain: std::env::var("PLAIN").is_ok(), inlets: [(-1, 0, 0), (-2, 0, 0), (-3, 0, 0), (-4, 0, 0)], outlets: vec![] };
                    if !p.place(&mut d, n) {
                        println!("{n} makers and a node don't fit into {w}x{h}");
                        stop.store(true, Relaxed);
                        return;
                    }
                    p.fill(&mut d);
                    if !p.mend(&mut d) {
                        continue;
                    }
                    starts.fetch_add(1, Relaxed);
                    let ticks = 2400;
                    let mut now = p.print().map_or(-9.0, |q| score(&q, &o, ticks));
                    let steps = 6000 * n;
                    for step in 0..steps {
                        if step % 64 == 0 && Instant::now() > end {
                            break;
                        }
                        let mut q = p.clone();
                        for _ in 0..1 + (d.below(3) == 0) as usize {
                            if !q.change(&mut d) {
                                break;
                            }
                        }
                        if !q.mend(&mut d) {
                            continue;
                        }
                        let Some(print) = q.print() else { continue };
                        let s = score(&print, &o, ticks);
                        runs.fetch_add(1, Relaxed);
                        let heat = 0.06 * (1.0 - step as f64 / steps as f64) + 0.002;
                        if s >= now || d.unit() < ((s - now) / heat).exp() {
                            (p, now) = (q, s);
                            let mut b = seen.lock().unwrap();
                            if s > b.1 {
                                b.1 = s;
                            }
                            drop(b);
                            if s > WHOLE {
                                if let Ok(_) = steady(&print, 40, 40_000) {
                                    // The dropped blocks may have mattered in some building orders only.
                                    println!("RAW {n} makers {w}x{h} cost {}\n{}", print.cost(), print.json());
                                    let t = trim(&print);
                                    let t = if steady(&t, 200, 20_000).is_ok() { t } else if steady(&print, 200, 20_000).is_ok() { print.clone() } else { break };
                                    let cost = t.cost();
                                    let mut b = seen.lock().unwrap();
                                    if b.0.insert(cost) && (b.2 == 0 || (cost as usize) < b.2) {
                                        b.2 = cost as usize;
                                        println!("FOUND {n} makers {w}x{h} cost {cost}\n{}", t.json());
                                    }
                                    break;
                                }
                            }
                        }
                    }
                }
            });
        }
    });
    let b = seen.into_inner().unwrap();
    println!("{n} makers in {w}x{h}{}: {} runs from {} starts in {seconds} s, best score {:.3} of 1.9, cheapest {}", if large { ", large node" } else { "" },
        runs.into_inner(), starts.into_inner(), b.1, if b.2 == 0 { "none".into() } else { b.2.to_string() });
}

/// Cases for the game: lumps on every inlet with long pauses, tiles and neighbors in random order.
fn lump_cases(file: &str, count: u64, ticks: u64) {
    let p = Print::parse(&std::fs::read_to_string(file).unwrap()).unwrap();
    for n in 0..count {
        let o = Options { feed: FeedCount::Pattern, exact_clock: true, neighbors: Neighbors::Shuffled(n), counters: Counters::Random(n), ..Options::default() };
        let site = p.reordered(Neighbors::Shuffled(n)).site(&o).unwrap().0;
        let mut rng = Dice(n + 1);
        let arrivals: Vec<Vec<u64>> = (0..site.feeds.len()).map(|k| {
            let mut out = vec![];
            let mut t = 1;
            while t < ticks {
                // Case n % (feeds + 1): only that inlet has pauses, or all have.
                let calm = n as usize % (site.feeds.len() + 1);
                let lump = 1 + rng.below(60) as u64;
                let pause = if calm < site.feeds.len() && calm != k { 0 } else { rng.below([40, 400, 1500][(rng.0 >> 9) as usize % 3]) as u64 };
                out.extend((t..t + 5 * lump).step_by(5).filter(|&t| t <= ticks));
                t += 5 * lump + pause;
            }
            out
        }).collect();
        print!("{}", cases::write_fed(&format!("{}-lump{n}", p.name), &site, World::new(&site, &o).unwrap(), &o, ticks, &arrivals));
    }
}

/// A supply that `sim2 adversary` calls a failure, followed for `long` ticks: smelter-ticks lost after each eighth. A loss that stops
/// growing is none.
fn follow(file: &str, tiles: Neighbors, timing: Timing, beams: u64, long: u64) -> Result<(), String> {
    let p = Print::parse(&std::fs::read_to_string(file).unwrap())?.reordered(tiles);
    let o = Options { feed: FeedCount::Pattern, exact_clock: true, timing, ..Options::default() };
    let (site, _) = p.site(&o)?;
    let all = orders::Orders::new(&site, &o)?;
    let mut first = World::new(&site, &o)?;
    first.spare = (0, 1);
    let start = |n: u64| {
        let mut w = if n == 0 { first.clone() } else if all.count() < beams as u128 { all.world((n - 1) as u128 % all.count()) } else { all.sample(n) };
        w.spare = (0, 1);
        w
    };
    let r = adversary::search(start, adversary::Effort { beams, ..Default::default() }, 1);
    let Some((n, f)) = r.failure else {
        println!("{file} {timing:?}: no failure, {beams} beams, lost at most {}", r.worst);
        return Ok(());
    };
    let mut w = start(n);
    f.legs.iter().for_each(|l| l.run(&mut w));
    let mut out = vec![];
    for k in 1..=8 {
        while (w.now as u64) < k * long / 8 {
            f.round.iter().for_each(|l| l.run(&mut w));
        }
        out.push(adversary::lost(&w));
    }
    println!("{file} {timing:?}: beam {n}, exact {}, {} per {} ticks; lost after each {} ticks: {out:?}, each smelter {:?}", f.exact, f.lost, f.ticks, long / 8, w.idle());
    Ok(())
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let num = |i: usize| args.get(i).and_then(|a| a.parse::<u64>().ok()).unwrap_or_else(|| { eprintln!("see the top of src/main.rs"); std::process::exit(2) });
    let opt = |k: &str, or: u64| args.iter().position(|a| a == k).map_or(or, |i| num(i + 1));
    match args.first().map(String::as_str) {
        Some("find") => find(num(1) as i32, num(2) as i32, num(3) as usize, opt("--seconds", 60), opt("--seed", 1), args.iter().any(|a| a == "--large")),
        Some("follow") => for tiles in [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(7)] {
            for timing in [Timing::Float, Timing::Nominal] {
                follow(&args[1], tiles, timing, num(2), num(3) * 1_000_000).unwrap();
            }
        },
        Some("lumps") => lump_cases(&args[1], num(2), num(3)),
        _ => { num(99); }
    }
}
