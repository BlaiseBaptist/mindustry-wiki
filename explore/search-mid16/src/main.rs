//! Looks for dense prints with one coal inlet (up to 20 smelters) and ceil(k/10) sand inlets, by
//! simulated annealing with explore/sim2 as the judge.
//! Grown from explore/search-mid11 (itself from explore/window/dense).
//!   mid16 search W H K SECONDS SEED SLOWER THREADS [SMALLER PRINT...]   prints that run go to out/, the pool to pool/
//!   mid16 test RUNS SECONDS FILE...                 random neighbor orders, counters and rates
//!   mid16 range RUNS SECONDS STEPS FILE...          which requests between 1.5(k-1) and 1.5k it serves
//!   WANT=w before a command: judge and search for that request (silicon/s) instead of full speed
//!   mid16 accept TICKS BUDGET RUNS FILE...          sim2 drift at all rates, to results/accept/
//!   mid16 judge|show FILE...                        read FILE turns a drawing into JSON
use sim2::print::{Inlet, Outlet, Print};
use sim2::orders::Orders;
use sim2::*;
use std::sync::atomic::Ordering;
use std::sync::Mutex;
use std::time::{Duration, Instant};

#[derive(Clone, Copy, PartialEq, Debug)]
struct Cell {
    block: Block,
    rot: usize,
    item: u8,
    /// Bridges: length of the link in direction `rot`, 0 for none.
    hop: i32,
    /// Edge tiles that are not belts: the sides (a bit each) over which silicon may leave.
    out: u8,
    /// 1 sand (the full one), 2 coal, 3 sand (the rest, from 11 smelters on)
    inlet: u8,
}
const EMPTY: Cell = Cell { block: Block::Void, rot: 0, item: NO_ITEM, hop: 0, out: 0, inlet: 0 };

/// The requested silicon rate in thousandths a second; 0 is full speed, 1.5 a smelter.
static WANT: std::sync::atomic::AtomicU64 = std::sync::atomic::AtomicU64::new(0);
fn want(k: usize) -> f64 {
    match WANT.load(Ordering::Relaxed) { 0 => 1.5 * k as f64, w => w as f64 / 1000.0 }
}
/// Item and least rate of the inlet with this code: all sand inlets but one are full at 30/s (P10).
fn feed(code: u8, k: usize) -> (u8, f64) {
    let w = want(k);
    match code {
        1 => (SAND, (2.0 * w).min(30.0)),
        2 => (COAL, w),
        _ => (SAND, 2.0 * w - 30.0),
    }
}
/// The same print for another request.
fn rated(p: &Print, w: f64) -> Print {
    let mut q = p.clone();
    q.want = w;
    let full = p.inlets.iter().enumerate().filter(|i| i.1.item == SAND).max_by(|a, b| a.1.rate.total_cmp(&b.1.rate).then(b.0.cmp(&a.0))).unwrap().0;
    for (n, i) in q.inlets.iter_mut().enumerate() { i.rate = if i.item == COAL { w } else if n == full { (2.0 * w).min(30.0) } else { 2.0 * w - 30.0 }; }
    q
}

struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }
    fn below(&mut self, n: usize) -> usize {
        ((self.next() >> 20) % n as u64) as usize
    }
    fn unit(&mut self) -> f64 {
        (self.next() >> 11) as f64 / (1u64 << 53) as f64
    }
}

#[derive(Clone)]
struct Plan {
    w: i32,
    h: i32,
    /// Lower left tiles.
    ovens: Vec<(i32, i32)>,
    /// -1 hole, else the smelter.
    map: Vec<i16>,
    cells: Vec<Cell>,
    /// Tiles near smelters that miss something; changes happen there more often.
    hot: Vec<usize>,
}

impl Plan {
    fn at(&self, x: i32, y: i32) -> usize {
        (y * self.w + x) as usize
    }
    fn inside(&self, x: i32, y: i32) -> bool {
        x >= 0 && y >= 0 && x < self.w && y < self.h
    }
    fn holes(&self) -> Vec<usize> {
        (0..self.map.len()).filter(|&i| self.map[i] < 0).collect()
    }
    /// Sides of a tile that face out of the box.
    fn outer(&self, i: usize) -> Vec<usize> {
        let (x, y) = (i as i32 % self.w, i as i32 / self.w);
        (0..4).filter(|&d| !self.inside(x + D4[d].0, y + D4[d].1)).collect()
    }
    /// Some of the sides a tile has on the edge.
    fn sides(&self, i: usize, rng: &mut Rng) -> u8 {
        let o = self.outer(i);
        match o.len() {
            0 => 0,
            1 => 1 << o[0],
            _ => [1 << o[0], 1 << o[1], 1 << o[0] | 1 << o[1]][rng.below(3)],
        }
    }
    fn random(w: i32, h: i32, k: usize, sands: usize, rng: &mut Rng) -> Plan {
        loop {
            let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], hot: vec![] };
            // Fill with smelters: random spots, packed towards a random corner order.
            let mut spots: Vec<(i32, i32)> = (0..(w - 1) * (h - 1)).map(|i| (i % (w - 1), i / (w - 1))).collect();
            for i in (1..spots.len()).rev() {
                spots.swap(i, rng.below(i + 1));
            }
            let free = |p: &Plan, x: i32, y: i32| p.inside(x, y) && p.inside(x + 1, y + 1) && [(0, 0), (1, 0), (0, 1), (1, 1)].iter().all(|d| p.map[p.at(x + d.0, y + d.1)] < 0);
            while p.ovens.len() < k {
                // prefer spots that touch many filled tiles or walls
                let best = spots.iter().filter(|s| free(&p, s.0, s.1)).max_by_key(|s| {
                    let mut n = 0;
                    for (dx, dy) in [(-1, 0), (-1, 1), (2, 0), (2, 1), (0, -1), (1, -1), (0, 2), (1, 2)] {
                        let (x, y) = (s.0 + dx, s.1 + dy);
                        n += (!p.inside(x, y) || p.map[p.at(x, y)] >= 0) as usize;
                    }
                    n * 2 + (s.0 * 7 + s.1 * 13 + k as i32) as usize % 3
                });
                let Some(&(x, y)) = best else { break };
                p.put(p.ovens.len(), x, y);
            }
            if p.ovens.len() < k {
                continue;
            }
            for i in p.holes() {
                p.cells[i] = p.role(i, rng);
            }
            let edge: Vec<usize> = p.holes().into_iter().filter(|&i| !p.outer(i).is_empty()).collect();
            if edge.len() < sands + 1 || p.holes().len() < sands + 2 {
                continue;
            }
            for code in [2u8, 1, 3].into_iter().take(1 + sands) {
                loop {
                    let i = edge[rng.below(edge.len())];
                    if p.cells[i].inlet == 0 {
                        p.cells[i] = p.port(i, code, rng);
                        break;
                    }
                }
            }
            return p;
        }
    }
    fn put(&mut self, o: usize, x: i32, y: i32) {
        if o == self.ovens.len() {
            self.ovens.push((x, y));
        }
        self.ovens[o] = (x, y);
        for d in [(0, 0), (1, 0), (0, 1), (1, 1)] {
            let i = self.at(x + d.0, y + d.1);
            self.map[i] = o as i16;
            self.cells[i] = EMPTY;
        }
    }
    /// The inlet tile: above 11/s it has to be a phase conveyor.
    fn port(&self, i: usize, code: u8, rng: &mut Rng) -> Cell {
        let need = feed(code, self.ovens.len()).1;
        let mut c = if need > 11.0 || rng.below(3) == 0 { Cell { block: Block::Phase, ..EMPTY } } else { self.role(i, rng) };
        while matches!(c.block, Block::Void | Block::Node | Block::Unloader) || c.block == Block::Conveyor && need > 4.0 {
            c = self.role(i, rng);
        }
        if need > 11.0 && rng.below(4) == 0 {
            c = self.link(i, c, rng);
        }
        let o = self.outer(i);
        if c.block.is_belt() && o.contains(&c.rot) {
            c.rot = (c.rot + 2) % 4;
        }
        c.inlet = code;
        c.out = 0;
        c
    }
    /// Links a bridge to a random hole in range.
    fn link(&self, i: usize, mut c: Cell, rng: &mut Rng) -> Cell {
        let (x, y) = (i as i32 % self.w, i as i32 / self.w);
        let far = if c.block == Block::Phase { 12 } else { 4 };
        let mut to = vec![];
        for d in 0..4 {
            for n in 1..=far {
                let (u, v) = (x + D4[d].0 * n, y + D4[d].1 * n);
                if self.inside(u, v) && self.map[self.at(u, v)] < 0 {
                    // targets that are such a block already are three times as likely
                    let same = self.cells[self.at(u, v)].block == c.block;
                    (0..if same { 3 } else { 1 }).for_each(|_| to.push((d, n)));
                }
            }
        }
        if !to.is_empty() {
            (c.rot, c.hop) = to[rng.below(to.len())];
        }
        c
    }
    fn role(&self, i: usize, rng: &mut Rng) -> Cell {
        use Block::*;
        let edge = self.outer(i);
        let mut c = EMPTY;
        c.rot = rng.below(4);
        let r = rng.below(100);
        c.block = match r {
            0..=9 => Node,
            10..=34 => Unloader,
            35..=49 => Titanium,
            50..=51 => Conveyor,
            52..=53 => Armored,
            54..=65 => Sorter,
            66..=75 => InvertedSorter,
            76..=81 => Overflow,
            82..=85 => Underflow,
            86..=91 => Bridge,
            92..=95 => Phase,
            96..=97 => Junction,
            98 => Router,
            _ => Void,
        };
        match c.block {
            Unloader => c.item = [NO_ITEM, NO_ITEM, NO_ITEM, SAND, COAL, SILICON][rng.below(6)],
            Sorter | InvertedSorter => c.item = [NO_ITEM, SAND, COAL, SILICON, SILICON][rng.below(5)],
            Bridge | Phase if rng.below(3) > 0 => c = self.link(i, c, rng),
            _ => {}
        }
        if !edge.is_empty() {
            if c.block.is_belt() && rng.below(2) == 0 {
                c.rot = edge[rng.below(edge.len())];
            }
            if !c.block.is_belt() && !matches!(c.block, Unloader | Node | Void) && rng.below(2) == 0 { c.out = self.sides(i, rng); }
        }
        c
    }
    /// One of the 8 positions: bit 2 mirrors left and right, then `t & 3` quarter turns counterclockwise.
    fn turned(&self, t: usize) -> Plan { self.turn(t) }
    /// Without column `c` and the smelters that stand in it. Links shorten if they cross it.
    fn cut(&self, c: i32) -> Plan {
        let w = self.w - 1;
        let mut q = Plan { w, h: self.h, ovens: vec![], map: vec![-1; (w * self.h) as usize], cells: vec![EMPTY; (w * self.h) as usize], hot: vec![] };
        for i in self.holes() {
            let (x, y) = (i as i32 % self.w, i as i32 / self.w);
            if x == c { continue; }
            let mut t = self.cells[i];
            let to = x + D4[t.rot].0 * t.hop;
            if t.hop > 0 && (x - c) * (to - c) < 0 { t.hop -= 1; }
            let j = q.at(x - (x > c) as i32, y);
            q.cells[j] = t;
        }
        for &(x, y) in &self.ovens { if x != c && x + 1 != c { q.put(q.ovens.len(), x - (x > c) as i32, y); } }
        q
    }
    fn turn(&self, t: usize) -> Plan {
        let mut p = self.clone();
        for step in 0..(t & 3) + (t >> 2) {
            let mirror = t >> 2 == 1 && step == 0;
            let (w, h) = if mirror { (p.w, p.h) } else { (p.h, p.w) };
            let mut q = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], hot: vec![] };
            let side = |d: usize| if mirror { [2, 1, 0, 3][d] } else { (d + 1) % 4 };
            for i in p.holes() {
                let (x, y) = (i as i32 % p.w, i as i32 / p.w);
                let mut c = p.cells[i];
                c.rot = side(c.rot);
                c.out = (0..4).filter(|&d| p.cells[i].out >> d & 1 != 0).map(|d| 1 << side(d)).sum();
                let j = if mirror { q.at(p.w - 1 - x, y) } else { q.at(p.h - 1 - y, x) };
                q.cells[j] = c;
            }
            for &(x, y) in &p.ovens { let n = q.ovens.len(); if mirror { q.put(n, p.w - 2 - x, y) } else { q.put(n, p.h - 2 - y, x) } }
            p = q;
        }
        p
    }
    /// A linked pair of phase conveyors (seldom bridges); an end that is one already keeps its own link.
    fn pair(&mut self, holes: &[usize], rng: &mut Rng) -> bool {
        let i = holes[rng.below(holes.len())];
        let block = if rng.below(4) == 0 { Block::Bridge } else { Block::Phase };
        let mut c = self.link(i, Cell { block, inlet: self.cells[i].inlet, ..EMPTY }, rng);
        if c.hop == 0 { return false; }
        if c.inlet > 0 && feed(c.inlet, self.ovens.len()).1 > 11.0 { c.block = Block::Phase; }
        let (x, y) = (i as i32 % self.w + D4[c.rot].0 * c.hop, i as i32 / self.w + D4[c.rot].1 * c.hop);
        let j = self.at(x, y);
        self.cells[i] = c;
        if self.cells[j].block != c.block {
            if self.cells[j].inlet > 0 { return false; }
            self.cells[j] = Cell { block: c.block, ..EMPTY };
        }
        true
    }
    fn change(&mut self, rng: &mut Rng) -> bool {
        let mut holes = self.holes();
        if !self.hot.is_empty() && rng.below(2) == 0 {
            let near: Vec<usize> = holes.iter().copied().filter(|i| self.hot.contains(i)).collect();
            if !near.is_empty() { holes = near; }
        }
        match rng.below(14) {
            12 => return self.pair(&holes, rng),
            13 => {
                // an inlet moves to another tile of the edge
                let holes = self.holes();
                let from: Vec<usize> = holes.iter().copied().filter(|&i| self.cells[i].inlet > 0).collect();
                let to: Vec<usize> = holes.iter().copied().filter(|&i| !self.outer(i).is_empty()).collect();
                let (i, j) = (from[rng.below(from.len())], to[rng.below(to.len())]);
                if i == j { return false; }
                let (a, b) = (self.cells[i].inlet, self.cells[j].inlet);
                self.cells[j] = self.port(j, a, rng);
                if b > 0 { self.cells[i].inlet = b; } else if rng.below(2) == 0 { self.cells[i] = self.role(i, rng); } else { self.cells[i].inlet = 0; }
            }
            0..=5 => {
                let i = holes[rng.below(holes.len())];
                self.cells[i] = match self.cells[i].inlet {
                    0 => self.role(i, rng),
                    n => self.port(i, n, rng),
                };
            }
            6 | 7 => {
                let any = self.holes();
                let (i, j) = (holes[rng.below(holes.len())], any[rng.below(any.len())]);
                if i == j { return false; }
                self.cells.swap(i, j);
                for q in [i, j] {
                    if self.cells[q].hop > 0 {
                        self.cells[q] = self.link(q, self.cells[q], rng);
                    }
                    if self.cells[q].inlet > 0 && self.outer(q).is_empty() { return false; }
                    if self.cells[q].out > 0 { self.cells[q].out = self.sides(q, rng); }
                }
            }
            8 => {
                // small change of one block
                let i = holes[rng.below(holes.len())];
                let c = self.cells[i];
                let mut n = c;
                match c.block {
                    b if b.is_belt() => n.rot = rng.below(4),
                    Block::Unloader => n.item = [NO_ITEM, SAND, COAL, SILICON][rng.below(4)],
                    Block::Sorter | Block::InvertedSorter => {
                        n.item = [NO_ITEM, SAND, COAL, SILICON][rng.below(4)];
                        if rng.below(2) == 0 { n.block = Block::InvertedSorter } else { n.block = Block::Sorter }
                    }
                    Block::Bridge | Block::Phase => {
                        n.hop = 0;
                        if rng.below(3) > 0 { n = self.link(i, n, rng); }
                    }
                    _ => n.out = if n.out > 0 && rng.below(3) > 0 || c.inlet > 0 || matches!(c.block, Block::Node | Block::Void) { 0 } else { self.sides(i, rng) },
                }
                if n.inlet > 0 && n.block.is_belt() && self.outer(i).contains(&n.rot) { return false; }
                self.cells[i] = n;
            }
            _ => {
                // slide one or two smelters
                let near: Vec<usize> = if rng.below(2) == 0 { self.hot.iter().filter(|&&i| self.map[i] >= 0).map(|&i| self.map[i] as usize).collect() } else { vec![] };
                let o = if near.is_empty() { rng.below(self.ovens.len()) } else { near[rng.below(near.len())] };
                let d = rng.below(4);
                if !self.slide(o, d, rng) { return false; }
                if rng.below(3) == 0 {
                    let (a, b) = (rng.below(self.ovens.len()), rng.below(4));
                    let mut q = self.clone();
                    if q.slide(a, b, rng) { *self = q; }
                }
            }
        }
        true
    }
    /// Marks the tiles within two of a smelter that misses a tenth of its work or more.
    fn mark(&mut self, miss: &[f64]) {
        self.hot = (0..self.map.len()).filter(|&i| {
            let (x, y) = (i as i32 % self.w, i as i32 / self.w);
            self.ovens.iter().zip(miss).any(|(o, &m)| m > 0.1 && x >= o.0 - 2 && x <= o.0 + 3 && y >= o.1 - 2 && y <= o.1 + 3)
        }).collect();
    }
    fn slide(&mut self, o: usize, d: usize, rng: &mut Rng) -> bool {
        let (x, y) = self.ovens[o];
        let (dx, dy) = D4[d];
        let (nx, ny) = (x + dx, y + dy);
        if !self.inside(nx, ny) || !self.inside(nx + 1, ny + 1) { return false; }
        let old: Vec<usize> = [(0, 0), (1, 0), (0, 1), (1, 1)].iter().map(|q| self.at(x + q.0, y + q.1)).collect();
        let new: Vec<usize> = [(0, 0), (1, 0), (0, 1), (1, 1)].iter().map(|q| self.at(nx + q.0, ny + q.1)).collect();
        // push a smelter in the way along too
        for &i in &new {
            let q = self.map[i];
            if q >= 0 && q as usize != o && !self.slide(q as usize, d, rng) { return false; }
        }
        let moved: Vec<Cell> = new.iter().filter(|i| !old.contains(i)).map(|&i| self.cells[i]).collect();
        let left: Vec<usize> = old.iter().copied().filter(|i| !new.contains(i)).collect();
        for &i in &old { self.map[i] = -1; }
        self.put(o, nx, ny);
        for (n, &i) in left.iter().enumerate() {
            let mut c = moved[n];
            if c.inlet > 0 && self.outer(i).is_empty() { return false; }
            if c.hop > 0 { c = self.link(i, c, rng); }
            if c.out > 0 { c.out = self.sides(i, rng); }
            self.cells[i] = c;
        }
        true
    }

    /// Prints side by side, every second one turned by 180 degrees; coal inlets beyond the first of
    /// every 20 smelters become plain tiles.
    fn join(prints: &[Print]) -> Plan {
        let h = prints[0].size().1;
        let w = prints.iter().map(|p| p.size().0).sum();
        let mut plan = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], hot: vec![] };
        let mut left = 0;
        let k: usize = prints.iter().map(|p| p.smelters()).sum();
        let (mut coals, mut sand) = (k.div_ceil(20), 0u8);
        for (n, p) in prints.iter().enumerate() {
            let turn = n % 2 == 1;
            let wide = p.size().0;
            let spot = |x: i32, y: i32, s: i32| if turn { (left + wide - x - s, h - y - s) } else { (left + x, y) };
            for t in &p.tiles {
                let (x, y) = spot(t.x, t.y, t.block.size());
                if t.block == Block::Smelter {
                    plan.put(plan.ovens.len(), x, y);
                    continue;
                }
                let r = |d: usize| if turn { (d + 2) % 4 } else { d };
                let mut c = Cell { block: t.block, rot: r(t.rot), item: t.item.unwrap_or(NO_ITEM), ..EMPTY };
                if let Some((u, v)) = t.to {
                    let (dx, dy) = (u - t.x, v - t.y);
                    c.rot = r(if dx > 0 { 0 } else if dy > 0 { 1 } else if dx < 0 { 2 } else { 3 });
                    c.hop = dx.abs() + dy.abs();
                }
                if let Some(i) = p.inlets.iter().find(|i| (i.x, i.y) == (t.x, t.y)) {
                    if i.item == SAND { if p.inlets.iter().filter(|j| j.item == SAND).count() == 2 { let full = p.inlets.iter().filter(|j| j.item == SAND).all(|j| j.rate <= i.rate); c.inlet = if full && sand == 0 { sand = 1; 1 } else { 3 }; } else if sand < 2 { c.inlet = 1 + 2 * sand; sand += 1; } } else if coals > 0 { c.inlet = 2; coals -= 1; }
                }
                if !t.block.is_belt() { p.outlets.iter().filter(|o| (o.x, o.y) == (t.x, t.y)).for_each(|o| c.out |= 1 << r(o.side)); }
                let i = plan.at(x, y);
                plan.cells[i] = c;
            }
            left += wide;
        }
        plan
    }

    fn print(&self) -> Option<Print> {
        let k = self.ovens.len();
        let mut p = Print { name: format!("{}x{} k={k}", self.w, self.h), want: want(k), ..Print::default() };
        for &(x, y) in &self.ovens {
            p.tiles.push(Place::new(Block::Smelter, x, y, 0));
        }
        let mut nodes = vec![];
        for i in self.holes() {
            let c = self.cells[i];
            let (x, y) = (i as i32 % self.w, i as i32 / self.w);
            if c.block == Block::Void { continue; }
            if c.block == Block::Node { nodes.push((x, y)); continue; }
            let mut t = Place::new(c.block, x, y, if c.block.is_belt() { c.rot } else { 0 });
            if c.item != NO_ITEM { t.item = Some(c.item); }
            if c.hop > 0 {
                let (u, v) = (x + D4[c.rot].0 * c.hop, y + D4[c.rot].1 * c.hop);
                if self.inside(u, v) {
                    let q = self.cells[self.at(u, v)];
                    if q.block == c.block && !(q.hop > 0 && q.rot == (c.rot + 2) % 4 && q.hop == c.hop) { t.to = Some((u, v)); }
                }
            }
            p.tiles.push(t);
            let outer = self.outer(i);
            if c.inlet > 0 {
                let from = if c.block.is_belt() && outer.contains(&((c.rot + 2) % 4)) { (c.rot + 2) % 4 } else { *outer.iter().find(|&&d| !(c.block.is_belt() && c.rot == d))? };
                let (item, rate) = feed(c.inlet, k);
                p.inlets.push(Inlet { item, x, y, from, rate });
            } else if c.block.is_belt() && outer.contains(&c.rot) {
                p.outlets.push(Outlet { x, y, side: c.rot });
            } else {
                p.outlets.extend(outer.iter().filter(|&&d| c.out >> d & 1 != 0).map(|&side| Outlet { x, y, side }));
            }
        }
        if nodes.is_empty() || p.outlets.is_empty() { return None; }
        // power: every node links the nearest users it doesn't touch, and the nodes form a chain
        let users: Vec<(i32, i32, i32)> = p.tiles.iter().filter(|t| t.block == Block::Smelter || t.block == Block::Phase && t.to.is_some()).map(|t| (t.x, t.y, t.block.size())).collect();
        let gap = |n: (i32, i32), u: (i32, i32, i32)| {
            let g = |c: i32, lo: i32| (2 * lo - 2 * c - 1).max(2 * c + 1 - 2 * (lo + u.2)).max(0);
            let (a, b) = (g(n.0, u.0), g(n.1, u.1));
            (a * a + b * b, a <= 1 && b <= 1 && (a == 0 || b == 0))
        };
        let mut done = vec![false; users.len()];
        for n in &nodes {
            for (u, d) in users.iter().zip(&mut done) { *d |= gap(*n, *u).1; }
        }
        // Every node joins an earlier one: by laser, or through a user that both reach.
        let reach = |n: usize, u: usize| gap(nodes[n], users[u]).0 < 144;
        let mut room = vec![10usize; nodes.len()];
        room[0] -= 1;
        let mut first: Vec<Vec<(i32, i32)>> = vec![vec![]; nodes.len()];
        for j in 1..nodes.len() {
            let direct = (0..j).filter(|&i| room[i] > 0 && gap(nodes[i], (nodes[j].0, nodes[j].1, 1)).0 < 144).max_by_key(|&i| room[i]);
            if let Some(i) = direct {
                if !gap(nodes[i], (nodes[j].0, nodes[j].1, 1)).1 { first[i].push(nodes[j]); room[i] -= 1; room[j] -= 1; }
                continue;
            }
            let shared = (0..j).flat_map(|i| (0..users.len()).map(move |u| (i, u))).filter(|&(i, u)| {
                [i, j].iter().all(|&n| gap(nodes[n], users[u]).1 || reach(n, u) && room[n] > 0)
            }).min_by_key(|&(i, u)| 2 - gap(nodes[i], users[u]).1 as i32 - gap(nodes[j], users[u]).1 as i32);
            if let Some((i, u)) = shared {
                let at = (users[u].0, users[u].1);
                for n in [i, j] { if !gap(nodes[n], users[u]).1 && !first[n].contains(&at) { first[n].push(at); room[n] -= 1; } }
                done[u] = true;
            }
        }
        // Which node links which user: a matching, so that nobody goes without if it can be helped.
        let need: Vec<usize> = (0..users.len()).filter(|&u| !done[u]).collect();
        let mut held: Vec<Vec<usize>> = vec![vec![]; nodes.len()];
        fn place(u: usize, reach: &dyn Fn(usize, usize) -> bool, room: &[usize], held: &mut Vec<Vec<usize>>, seen: &mut Vec<bool>) -> bool {
            for n in 0..room.len() {
                if seen[n] || !reach(n, u) { continue; }
                seen[n] = true;
                if held[n].len() < room[n] { held[n].push(u); return true; }
                for m in 0..held[n].len() {
                    let other = held[n][m];
                    if place(other, reach, room, held, seen) { held[n][m] = u; return true; }
                }
            }
            false
        }
        for u in need { place(u, &reach, &room, &mut held, &mut vec![false; nodes.len()]); }
        for (i, &n) in nodes.iter().enumerate() {
            let mut links = first[i].clone();
            links.extend(held[i].iter().map(|&u| (users[u].0, users[u].1)));
            let mut t = Place::new(Block::Node, n.0, n.1, 0);
            t.links = Some(links);
            p.tiles.push(t);
        }
        p.nodes = vec![nodes[0]];
        Some(p)
    }
}

/// How far each inlet's rate lies between what the smelters use (0) and what its block carries (1).
type Supply = [f64; 3];
/// Exact and flooded first; the rest are the rates of rule R1 and each item alone.
const SUPPLIES: [Supply; 4] = [[0.0; 3], [1.0; 3], [0.0, 1.0, 1.0], [1.0, 0.0, 0.0]];

/// The print with its rates raised, up to what the inlet block can carry. Inlets: coal, full sand, other sand.
fn supplied(p: &Print, s: Supply) -> Print {
    let mut q = p.clone();
    for i in &mut q.inlets {
        let phase = p.tiles.iter().any(|t| (t.x, t.y) == (i.x, i.y) && t.block == Block::Phase);
        let cap = if phase { 30.0 } else { 11.0 };
        let more = if i.item == COAL { s[0] } else if p.inlets.iter().any(|j| j.item == SAND && j.rate > i.rate) { s[2] } else { s[1] };
        i.rate = i.rate.min(cap) + more * (cap - i.rate).max(0.0);
    }
    q
}
/// A random point of the range; often at an end, and often close above exact, where jams hide.
fn some_supply(rng: &mut Rng) -> Supply {
    let mut one = || match rng.below(6) { 0 | 1 => 0.0, 2 => 1.0, 3 => rng.unit() * 0.1, 4 => rng.unit() * 0.4, _ => rng.unit() };
    [one(), one(), one()]
}

fn orders(p: &Print, supply: Supply, via: Via) -> Option<Orders> {
    let o = Options { via, ..Options::default() };
    let q = supplied(p, supply);
    let (site, notes) = q.site(&o).ok()?;
    // sim2 also counts the linked phase conveyor of a supply beside a sink, which hands out nothing.
    if notes.iter().any(|n| !n.starts_with("phase-conveyor")) { return None; }
    Orders::new(&site, &o).ok()
}

/// 0.5 and more: smelters' worth of silicon missing, plus fines. Below: half the share of random neighbor
/// orders, counters and supplies in which some smelter pauses or something but silicon leaves. Stops early
/// when the result is sure to be above `limit`.
fn judge(p: &Plan, ticks: u64, limit: f64, salt: u64) -> f64 { judge_by(p, ticks, limit, salt, &mut vec![], &[], &mut vec![]) }
/// Also says how much each smelter misses, and what each case costs. `old` are the costs of the plan it came from:
/// a plan that falls behind them in the first cases is given up.
fn judge_by(p: &Plan, ticks: u64, limit: f64, salt: u64, miss: &mut Vec<f64>, old: &[f64], new: &mut Vec<f64>) -> f64 {
    let k = p.ovens.len() as f64;
    let least = (cut_off(p) as f64 - (k - want(p.ovens.len()) / 1.5)).max(0.0);
    if 0.5 + least > limit { return 0.5 + least; }
    let Some(print) = p.print() else { return k + 3.0 };
    // Flooded first: it fills fastest, and what fails there nearly always fails at the exact rates too.
    let most = limit - 0.5;
    let Some(flood) = orders(&print, SUPPLIES[1], Via::Direct) else { return k + 3.0 };
    let x = look(flood.sample(7), ticks, k, most + 0.15, miss);
    if x > most + 0.15 || x > 1.6 { return 0.5 + x; }
    let Some(exact) = orders(&print, SUPPLIES[0], Via::Direct) else { return k + 3.0 };
    let y = look(exact.sample(0), ticks, k, 2.0 * most - x, miss);
    let sum = (x + y) / 2.0;
    if sum > 0.12 { return 0.5 + sum; }
    let mut all = vec![exact, flood];
    for &s in &SUPPLIES[2..] { all.extend(orders(&print, s, Via::Direct)); }
    let mut rng = Rng(0x9E3779B97F4A7C15 ^ (salt << 17));
    (0..9).for_each(|_| { rng.next(); });
    let (mut bad, runs) = (0.0, CASES);
    for n in 0..runs {
        let mut w = if n % 2 == 0 { all[n / 2 % all.len()].sample(salt * 1000 + n as u64) } else {
            let Some(o) = orders(&print, some_supply(&mut rng), Via::Direct) else { bad += 1.0; continue };
            o.sample(salt * 1000 + n as u64)
        };
        fill(&mut w);
        let x = pausing(&mut w, 14_000, 6_000, print.want);
        bad += x;
        new.push(x);
        if old.len() > n && bad > old[..=n].iter().sum::<f64>() + 1.7 { return 99.0; }
        if 0.5 * bad / runs as f64 > limit { break; }
    }
    0.5 * bad / runs as f64
}
/// 0 for a run that keeps up with the request, else 0.2 to 1, more the more is missing.
const CASES: usize = 40;
fn pausing(w: &mut World, settle: u64, ticks: u64, want: f64) -> f64 {
    // what falls far behind needs no long look
    for _ in 0..settle / 2 { w.tick(); }
    let a = w.delivered(SILICON);
    for _ in 0..1000 { w.tick(); }
    if ((w.delivered(SILICON) - a) as f64) < want * 1000.0 / 60.0 - 40.0 { return 1.0; }
    for _ in 0..settle / 2 - 1000 { w.tick(); }
    let a = w.delivered(SILICON);
    for _ in 0..ticks { w.tick(); }
    if w.delivered(SAND) + w.delivered(COAL) > 0 { return 1.0; }
    let lost = want * ticks as f64 / 60.0 - (w.delivered(SILICON) - a) as f64;
    if lost <= 3.0 { 0.0 } else { 0.2 + 0.8 * (lost / (ticks as f64 / 40.0)).min(1.0).sqrt() }
}
/// Every smelter begins with 10 coal and 10 sand, as after a long time with more than enough.
fn fill(w: &mut World) {
    for b in 0..w.neighbors().len() {
        if w.block(b) == Block::Smelter { w.put(b, COAL, 10); w.put(b, SAND, 10); }
    }
}
/// Silicon keeps up with the request: no more than 5 items are lost after `settle`.
fn steady(w: &mut World, settle: u64, ticks: u64, want: f64) -> bool {
    for _ in 0..settle { w.tick(); }
    let a = w.delivered(SILICON);
    for n in settle..ticks {
        w.tick();
        if n % 500 == 0 && ((w.delivered(SILICON) - a) as f64) < want * (n - settle) as f64 / 60.0 - 5.0 { return false; }
    }
    w.delivered(SAND) + w.delivered(COAL) == 0
}
/// Smelters' worth of silicon missing, looked at longer the closer it comes.
fn look(mut w: World, ticks: u64, k: f64, most: f64, miss: &mut Vec<f64>) -> f64 {
    for _ in 0..ticks / 4 { w.tick(); }
    let s = short(&mut w, ticks / 4, k, miss);
    if s > most + 0.8 { return s; }
    let s = short(&mut w, ticks / 2, k, miss);
    if s > most + 0.3 || s > 1.6 || s < 0.005 { return s; }
    for _ in 0..ticks { w.tick(); }
    short(&mut w, ticks, k, miss)
}
fn short(w: &mut World, ticks: u64, k: f64, miss: &mut Vec<f64>) -> f64 {
    let (a, sent) = (w.crafts(), w.delivered(SILICON));
    for _ in 0..ticks { w.tick(); }
    let most = ticks as f64 / 40.0;
    let made: Vec<f64> = w.crafts().iter().zip(&a).map(|(b, a)| ((b - a) as f64 / most).min(1.0)).collect();
    *miss = made.iter().map(|m| 1.0 - m).collect();
    if made.iter().sum::<f64>() == 0.0 { return k + 1.0; }
    let out = ((w.delivered(SILICON) - sent) as f64 / most).min(k);
    let mut cost = (want(k as usize) / 1.5 - made.iter().sum::<f64>()).max(0.0);
    // what is made has to leave
    cost += 0.5 * (made.iter().sum::<f64>() - out - 0.05 * k).max(0.0);
    let leak = w.delivered(SAND) + w.delivered(COAL);
    if leak > 0 { cost += 0.6 + (leak as f64 / w.now as f64 * 4.0).min(1.0); }
    cost
}

/// Random neighbor orders, counters and rates, straight in and through real belts, with the game's Float
/// timing. Pauses in the first 1000 seconds are fine, any later one is a failure. Returns failures of runs.
fn test(p: &Print, count: u64, seconds: u64, threads: u64, seed: u64) -> (u64, u64, Vec<String>) {
    let (next, bad) = (std::sync::atomic::AtomicU64::new(0), std::sync::atomic::AtomicU64::new(0));
    let notes = Mutex::new(vec![]);
    std::thread::scope(|t| for _ in 0..threads {
        t.spawn(|| loop {
            let n = next.fetch_add(1, Ordering::Relaxed);
            if n >= count || bad.load(Ordering::Relaxed) > count / 12 + 1 { break; }
            let mut rng = Rng((seed * 1_000_003 + n + 1).wrapping_mul(0x9E3779B97F4A7C15) | 1);
            (0..9).for_each(|_| { rng.next(); });
            let s = if n % 3 == 0 { SUPPLIES[n as usize / 3 % 4] } else { some_supply(&mut rng) };
            let via = if n % 4 == 3 { Via::Belt } else { Via::Direct };
            let ok = orders(p, s, via).is_some_and(|o| {
                let mut w = o.sample(rng.next());
                // From empty smelters, with a long time to fill at the least supply, or from full ones.
                let settle = if n % 2 == 0 { 240_000 } else { fill(&mut w); 30_000 };
                steady(&mut w, settle, settle + seconds * 60, p.want)
            });
            if !ok { bad.fetch_add(1, Ordering::Relaxed); notes.lock().unwrap().push(format!("{s:.2?} {via:?}")); }
        });
    });
    (bad.load(Ordering::Relaxed), next.load(Ordering::Relaxed).min(count), notes.into_inner().unwrap())
}

/// `sim2 drift` at every setting: rates times (coal, sand) straight in and by belt, up to `ticks`, simulating at most
/// `budget` ticks a run, `runs` runs a setting. One line each goes to results/accept/, and what is there is skipped.
fn accept(file: &str, p: &Print, ticks: u64, budget: u64, runs: usize) {
    let name = std::path::Path::new(file).file_stem().unwrap().to_str().unwrap();
    std::fs::create_dir_all("results/accept").unwrap();
    let out = format!("results/accept/{name}.txt");
    let mut set: Vec<(f64, f64)> = [1.0, 1.01, 1.02, 1.05, 1.1, 1.2, 1.5].iter().map(|&f| (f, f)).collect();
    set.extend([(3.0, 1.0), (1.0, 1.8), (30.0, 30.0)]);
    for f in [1.01, 1.02, 1.05, 1.1, 1.2] { set.extend([(f, 1.0), (1.0, f)]); }
    for (coal, sand) in set {
        for via in [Via::Direct, Via::Belt] {
            let key = format!("coal x{coal} sand x{sand} {via:?}:");
            let old = std::fs::read_to_string(&out).unwrap_or_default();
            if old.contains(&key) { continue; }
            let t = Instant::now();
            let o = Options { via, exact_clock: true, ..Options::default() };
            let mut q = p.clone();
            for i in &mut q.inlets { i.rate = (i.rate * if i.item == COAL { coal } else { sand }).min(30.0); }
            let (site, _) = q.site(&o).unwrap();
            let all = Orders::new(&site, &o).unwrap();
            let (done, left) = sim2::drift::sweep(&all, ticks, budget, runs, false).unwrap();
            let total = all.count() as f64;
            let open: f64 = left.iter().map(|p| p.count() as f64).sum();
            let same = done.iter().filter(|(_, d)| d.repeat.as_ref().is_some_and(|r| r.leaked == 0 && r.idle.iter().all(|&i| i == 0))).count();
            let leaks = done.iter().filter(|(_, d)| d.leak.is_some()).count();
            let late = |d: &sim2::drift::Drift| d.repeat.as_ref().map_or(d.idle_after(d.ticks / 2) > 0, |r| r.idle.iter().any(|&i| i > 0));
            let back = done.iter().filter(|(_, d)| late(d)).count();
            let lost = done.iter().map(|(_, d)| d.idle_after(60_000)).max().unwrap_or(0);
            let last = done.iter().filter_map(|(_, d)| d.pauses.last().map(|p| p.0)).max().unwrap_or(0);
            let least = done.iter().map(|(_, d)| d.ticks).min().unwrap_or(0);
            let line = format!("{key} {} runs cover {:.3e} of {total:.3e} orders; {same} repeat exactly without pauses, {back} pause in the second half, {leaks} leak; at most {lost} ticks lost after tick 60000, last pause at {last}, shortest run {least} ticks, {:.0} s\n", done.len(), total - open, t.elapsed().as_secs_f64());
            print!("{name} {line}");
            std::fs::write(&out, old + &line).unwrap();
            if back + leaks > 0 { return println!("{name} FAILS"); }
        }
    }
    println!("{name} passed what was run");
}

fn tag() -> String {
    match WANT.load(Ordering::Relaxed) { 0 => String::new(), w => format!("-w{}", w as f64 / 1000.0) }
}

/// The requests between 1.5(k - 1) and 1.5k that a print serves in random orders at random supplies.
fn range(f: &str, p: &Print, count: u64, seconds: u64, steps: u64) {
    let k = p.smelters() as f64;
    println!("{f}: {}x{} k={k} cost {}", p.size().0, p.size().1, p.cost());
    for n in 0..=steps {
        let w = 1.5 * (k - 1.0) + if n == 0 { 0.01 } else { 1.5 * n as f64 / steps as f64 };
        let (bad, runs, notes) = test(&rated(p, w), count, seconds, 4, 11);
        println!("  w {w:.3}: {bad} of {runs} fail  {}", notes.iter().take(4).cloned().collect::<Vec<_>>().join("; "));
    }
}

fn draw(p: &Print) -> String {
    let (w, h) = p.size();
    let mut g = vec![vec!["..".to_string(); w as usize]; h as usize];
    for (n, t) in p.tiles.iter().enumerate() {
        let item = |i: Option<u8>| match i { Some(SAND) => 's', Some(COAL) => 'c', Some(SILICON) => 'i', _ => '0' };
        let arrow = ['>', '^', '<', 'v'];
        let inlet = p.inlets.iter().find(|i| (i.x, i.y) == (t.x, t.y)).map(|i| if i.item == COAL { 'C' } else if p.inlets.iter().any(|j| j.item == SAND && j.rate > i.rate) { 'T' } else { 'S' });
        let link = t.to.map_or('*', |(x, y)| arrow[if x > t.x { 0 } else if y > t.y { 1 } else if x < t.x { 2 } else { 3 }]);
        let mut s: String = match t.block {
            Block::Smelter => { let c = b"ABCDEFGHIJKLMOPQRSTUVWXYZ"[n % 25] as char; [c, c].iter().collect() }
            Block::Conveyor => format!("{}-", arrow[t.rot]),
            Block::Titanium => format!("{}=", arrow[t.rot]),
            Block::Armored => format!("{}#", arrow[t.rot]),
            Block::Unloader => format!("U{}", item(t.item)),
            Block::Sorter => format!("+{}", item(t.item)),
            Block::InvertedSorter => format!("!{}", item(t.item)),
            Block::Overflow => "og".into(),
            Block::Underflow => "ug".into(),
            Block::Bridge => format!("b{link}"),
            Block::Phase => format!("p{link}"),
            Block::Node => "NN".into(),
            Block::Junction => "jj".into(),
            Block::Router => "rr".into(),
            _ => "??".into(),
        };
        s.push(inlet.unwrap_or(if p.outlets.iter().any(|o| (o.x, o.y) == (t.x, t.y)) { 'o' } else { ' ' }));
        for a in 0..t.block.size() { for b in 0..t.block.size() { g[(t.y + b) as usize][(t.x + a) as usize] = s.clone(); } }
    }
    g.iter().rev().map(|r| r.iter().map(|s| format!("{s:<4}")).collect::<String>() + "\n").collect()
}

/// The plan of a drawing as `draw` makes it: four characters a tile, top row first.
fn read(text: &str) -> Plan {
    let rows: Vec<Vec<char>> = text.lines().map(|l| format!("{l:<400}").chars().collect()).collect();
    let (w, h) = (text.lines().map(|l| l.trim_end().len().div_ceil(4)).max().unwrap() as i32, rows.len() as i32);
    let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], hot: vec![] };
    let tok = |x: i32, y: i32| { let r = &rows[(h - 1 - y) as usize]; let i = x as usize * 4; (r[i], r[i + 1], r[i + 2]) };
    let arrow = |c: char| "> ^ < v".split(' ').position(|a| a.starts_with(c));
    for y in 0..h {
        for x in 0..w {
            let (a, b, c) = tok(x, y);
            let i = p.at(x, y);
            if a.is_ascii_uppercase() && a == b && a != 'N' {
                if p.map[i] < 0 { p.put(p.ovens.len(), x, y); }
                continue;
            }
            let item = match b { 's' => SAND, 'c' => COAL, 'i' => SILICON, _ => NO_ITEM };
            let mut t = EMPTY;
            t.block = match (a, b) {
                ('N', _) => Block::Node, ('U', _) => Block::Unloader, ('+', _) => Block::Sorter, ('!', _) => Block::InvertedSorter,
                ('o', _) => Block::Overflow, ('u', _) => Block::Underflow, ('b', _) => Block::Bridge, ('p', _) => Block::Phase,
                ('j', _) => Block::Junction, ('r', _) => Block::Router, (_, '-') => Block::Conveyor, (_, '=') => Block::Titanium, (_, '#') => Block::Armored,
                _ => Block::Void,
            };
            if "U+!".contains(a) { t.item = item; }
            if t.block.is_belt() { t.rot = arrow(a).unwrap(); }
            if let (Block::Bridge | Block::Phase, Some(d)) = (t.block, arrow(b)) {
                t.rot = d;
                t.hop = (1..=12).find(|n| p.inside(x + D4[d].0 * n, y + D4[d].1 * n) && tok(x + D4[d].0 * n, y + D4[d].1 * n).0 == a).unwrap_or(0);
            }
            t.inlet = match c { 'S' => 1, 'C' => 2, 'T' => 3, _ => 0 };
            if c == 'o' && !t.block.is_belt() { p.outer(i).iter().for_each(|d| t.out |= 1 << d); }
            p.cells[i] = t;
        }
    }
    p
}

/// Tries boxes w x h with k smelters. Starts are random, or `seeds` (smaller prints) in random positions side by
/// side; the best plans are kept in a pool on disk, taken up again and heated.
fn search(w: i32, h: i32, k: usize, seconds: u64, seed: u64, slow: f64, threads: u64, seeds: &[Plan]) {
    if (((w / 2) * (h / 2)) as usize) < k { return println!("{w}x{h} can't hold {k} smelters"); }
    let stop = Instant::now() + Duration::from_secs(seconds);
    std::fs::create_dir_all("pool").unwrap();
    std::fs::create_dir_all("out").unwrap();
    let file = format!("pool/k{k}-{w}x{h}{}.pool", tag());
    // (cost, times taken without gain, plan)
    let mut start: Vec<(f64, u32, Plan)> = vec![];
    for t in std::fs::read_to_string(&file).or_else(|_| std::fs::read_to_string(format!("pool/k{k}-{w}x{h}.pool"))).unwrap_or_default().split("====\n").filter(|t| t.starts_with("cost")) {
        let p = Plan::join(&[load_text(t.split_once('\n').unwrap().1)]);
        if p.ovens.len() == k && (p.w, p.h) == (w, h) { start.push((judge(&p, 1600, 99.0, 1), 0, p)); }
    }
    start.sort_by(|a, b| a.0.total_cmp(&b.0));
    let pool = Mutex::new(start);
    let evals = std::sync::atomic::AtomicU64::new(0);
    let finds = std::sync::atomic::AtomicU64::new(0);
    let fits: Vec<(usize, usize)> = (0..seeds.len()).flat_map(|a| (0..seeds.len()).map(move |b| (a, b))).filter(|&(a, b)| {
        let n = seeds[a].ovens.len() + seeds[b].ovens.len();
        n <= k + 1 && n + 3 >= k
    }).collect();
    // seeds that nearly are what is wanted: cut or filled up
    let alone: Vec<usize> = (0..seeds.len()).filter(|&a| { let q = &seeds[a]; q.ovens.len() + 2 >= k && q.ovens.len() <= k + 3 && (q.w * q.h - w * h).abs() <= 24 }).collect();
    std::thread::scope(|s| {
        for t in 0..threads {
            let (pool, evals, finds, fits, file, alone) = (&pool, &evals, &finds, &fits, &file, &alone);
            s.spawn(move || {
                let mut rng = Rng(0x9E3779B97F4A7C15u64.wrapping_mul(seed * 64 + t + 1) | 1);
                (0..20).for_each(|_| { rng.next(); });
                while Instant::now() < stop {
                    let old = {
                        let l = pool.lock().unwrap();
                        if l.len() >= 6 && rng.below(3) > 0 || l.len() >= 14 && rng.below(5) > 0 {
                            let i = rng.below(l.len()).min(rng.below(l.len()));
                            Some((l[i].0, l[i].2.clone()))
                        } else { None }
                    };
                    let from = old.as_ref().map(|o| o.0);
                    let (mut p, hot) = match old {
                        Some((_, p)) => { let h = if from.unwrap() < 0.5 { [0.015, 0.04, 0.1][rng.below(3)] } else { [0.06, 0.15, 0.3][rng.below(3)] }; (p, h) },
                        None => {
                            let made = if fits.is_empty() && alone.is_empty() || rng.below(6) == 0 { None } else { (0..60).find_map(|_| {
                                if !alone.is_empty() && (rng.below(2) == 0 || fits.is_empty()) {
                                    let mut a = seeds[alone[rng.below(alone.len())]].turned(rng.below(8));
                                    while a.w > w { a = a.cut(rng.below(a.w as usize) as i32); }
                                    a = a.turned(1);
                                    while a.w > h { a = a.cut(rng.below(a.w as usize) as i32); }
                                    let none = Plan { w: 0, h: 0, ovens: vec![], map: vec![], cells: vec![], hot: vec![] };
                                    return splice(&a.turned(3), &none, w, h, k, &mut rng);
                                }
                                if fits.is_empty() { return None; }
                                let (a, b) = fits[rng.below(fits.len())];
                                splice(&seeds[a], &seeds[b], w, h, k, &mut rng)
                            }) };
                            (made.unwrap_or_else(|| Plan::random(w, h, k, k.div_ceil(10), &mut rng)), 0.35)
                        }
                    };
                    let mut cases: Vec<f64> = vec![];
                    let mut cost = judge_by(&p, 1600, 99.0, 1, &mut vec![], &[], &mut cases);
                    if cases.len() < CASES { cases.clear(); }
                    let (mut top, mut top_plan) = (cost, p.clone());
                    let (begun, span) = (Instant::now(), 300.0 * slow);
                    let steps = (4000.0 * k as f64 * slow) as u64;
                    for n in 0..steps {
                        let past = begun.elapsed().as_secs_f64() / span;
                        if past > 1.0 || Instant::now() > stop { break; }
                        let heat = hot * (0.004f64 / hot).powf((n as f64 / steps as f64).max(past));
                        let mut q = p.clone();
                        if !q.change(&mut rng) { continue; }
                        if rng.below(4) == 0 && !q.change(&mut rng) { continue; }
                        let limit = cost - heat * rng.unit().max(1e-9).ln();
                        let mut miss = vec![];
                        let mut new = vec![];
                        let c = judge_by(&q, 1600, limit, 1, &mut miss, &cases, &mut new);
                        evals.fetch_add(1, Ordering::Relaxed);
                        if c <= limit {
                            (p, cost) = (q, c);
                            cases = if new.len() == CASES { new } else { vec![] };
                            p.mark(&miss);
                            if cost < top { (top, top_plan) = (cost, p.clone()); }
                            if cost < 0.004 && judge(&p, 1600, 0.51, 2 + n) < 0.02 {
                                let print = p.print().unwrap();
                                let (bad, runs, notes) = test(&print, 200, 600, 1, n + 1);
                                if bad == 0 {
                                    let f = format!("out/r{k}-{w}x{h}{}-c{}-{seed}-{t}-{n}.json", tag(), print.cost());
                                    std::fs::write(&f, print.json()).unwrap();
                                    println!("FOUND {f}\n{}", draw(&print));
                                    finds.fetch_add(1, Ordering::Relaxed);
                                    top = 0.0; top_plan = p.clone();
                                    break;
                                }
                                println!("near miss: {bad} of {runs} {}", notes.iter().take(5).cloned().collect::<Vec<_>>().join("; "));
                                cost = 0.004 + 0.4 * bad as f64 / runs as f64;
                            }
                        }
                    }
                    let mut l = pool.lock().unwrap();
                    if let Some(f) = from {
                        if let Some(i) = l.iter().position(|q| q.0 == f) {
                            if top < f { l.remove(i); } else { l[i].1 += 1; if l[i].1 > 12 { l.remove(i); } }
                        }
                    }
                    if from.is_none_or(|f| top < f) && !l.iter().any(|q| (q.0 - top).abs() < 1e-9) {
                        if l.iter().all(|q| top < q.0) { println!("cost {top:.3} ({} evals)\n{}", evals.load(Ordering::Relaxed), top_plan.print().map(|p| draw(&p)).unwrap_or_default()); }
                        l.push((top, 0, top_plan));
                        l.sort_by(|a, b| a.0.total_cmp(&b.0));
                        l.truncate(24);
                    }
                    let text: String = l.iter().filter_map(|q| Some(format!("cost {}\n{}====\n", q.0, q.2.print()?.json()))).collect();
                    std::fs::write(file, text).unwrap();
                }
            });
        }
    });
    println!("{w}x{h} k={k}: {} evaluations, best {:.3}, finds {}", evals.load(Ordering::Relaxed), pool.lock().unwrap().first().map_or(99.0, |q| q.0), finds.load(Ordering::Relaxed));
}

/// Two plans in random positions (turned, mirrored) side by side or one above the other in a w x h box. Rows or
/// columns that are left over go between or around them and get random blocks; smelters are added or taken away.
fn splice(a: &Plan, b: &Plan, w: i32, h: i32, k: usize, rng: &mut Rng) -> Option<Plan> {
    let (a, b) = if b.w == 0 { (a.clone(), b.clone()) } else { (a.turned(rng.below(8)), b.turned(rng.below(8))) };
    let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], hot: vec![] };
    let up = rng.below(2) == 0;
    let (sw, sh) = if up { (a.w.max(b.w), a.h + b.h) } else { (a.w + b.w, a.h.max(b.h)) };
    if sw > w || sh > h || (w - sw) * h + (h - sh) * w > 45 { return None; }
    for i in p.holes() { p.cells[i] = p.role(i, rng); if p.cells[i].block == Block::Phase || p.cells[i].block == Block::Bridge { p.cells[i].hop = 0; } }
    let mut coal = rng.below(2) == 0;
    let mut full = rng.below(2) == 0;
    let (gx, gy) = ((w - sw) as usize, (h - sh) as usize);
    let (cx, cy) = (rng.below(gx + 1) as i32, rng.below(gy + 1) as i32);
    for (n, q) in [&a, &b].into_iter().enumerate() {
        let (mut x0, mut y0) = (cx, cy);
        if n == 1 { if up { y0 = cy + a.h + rng.below(gy - cy as usize + 1) as i32; } else { x0 = cx + a.w + rng.below(gx - cx as usize + 1) as i32; } }
        for i in q.holes() {
            let j = p.at(x0 + i as i32 % q.w, y0 + i as i32 / q.w);
            let mut c = q.cells[i];
            if c.inlet == 2 { if !coal { c.inlet = 0; } coal = !coal; } else if c.inlet > 0 { c.inlet = if full { 1 } else { 3 }; full = !full; }
            p.cells[j] = c;
        }
        for &(x, y) in &q.ovens { p.put(p.ovens.len(), x0 + x, y0 + y); }
    }
    while p.ovens.len() > k {
        let o = p.ovens.swap_remove(rng.below(p.ovens.len()));
        for d in [(0, 0), (1, 0), (0, 1), (1, 1)] { let i = p.at(o.0 + d.0, o.1 + d.1); p.map[i] = -1; }
        for m in 0..p.ovens.len() { let o = p.ovens[m]; p.put(m, o.0, o.1); }
        for i in p.holes() { if p.cells[i].block == Block::Void && rng.below(2) == 0 { p.cells[i] = p.role(i, rng); } }
    }
    for _ in 0..1500 {
        if p.ovens.len() == k { break; }
        let (x, y) = (rng.below(w as usize - 1) as i32, rng.below(h as usize - 1) as i32);
        if [(0, 0), (1, 0), (0, 1), (1, 1)].iter().all(|d| { let i = p.at(x + d.0, y + d.1); p.map[i] < 0 && p.cells[i].inlet == 0 }) { p.put(p.ovens.len(), x, y); continue; }
        let mut q = p.clone();
        if q.slide(rng.below(p.ovens.len()), rng.below(4), rng) { p = q; }
    }
    if p.ovens.len() < k { return None; }
    for code in [2u8, 1, 3].into_iter().take(1 + k.div_ceil(10)) {
        // an inlet that is no longer at the edge is an end inside now
        for i in p.holes() { if p.cells[i].inlet == code && p.outer(i).is_empty() { p.cells[i].inlet = 0; } }
        if !p.holes().iter().any(|&i| p.cells[i].inlet == code) {
            let edge: Vec<usize> = p.holes().into_iter().filter(|&i| !p.outer(i).is_empty() && p.cells[i].inlet == 0).collect();
            if edge.is_empty() { return None; }
            let i = edge[rng.below(edge.len())];
            p.cells[i] = p.port(i, code, rng);
        }
    }
    for i in p.holes() {
        for d in 0..4 { if !p.outer(i).contains(&d) { p.cells[i].out &= !(1 << d); } }
        if p.cells[i].inlet > 0 && p.cells[i].block != Block::Phase { p.cells[i] = p.port(i, p.cells[i].inlet, rng); }
    }
    Some(p)
}

/// Runs `count` random orders at one supply and says which smelters pause, and how often it goes wrong by
/// which neighbor (its place) comes first at each block whose order counts. For unloaders: by the one longest unused.
fn why(p: &Print, count: u64, supply: Supply) {
    let all = orders(p, supply, Via::Direct).unwrap();
    let (site, _) = supplied(p, supply).site(&Options::default()).unwrap();
    let choices = all.choices();
    let runs: Mutex<Vec<(Vec<usize>, Vec<u64>)>> = Mutex::new(vec![]);
    let next = std::sync::atomic::AtomicU64::new(0);
    std::thread::scope(|t| for _ in 0..4 { t.spawn(|| loop {
        let n = next.fetch_add(1, Ordering::Relaxed);
        if n >= count { break; }
        let mut rng = Rng((n + 1).wrapping_mul(0x9E3779B97F4A7C15) | 1);
        (0..9).for_each(|_| { rng.next(); });
        let picks: Vec<usize> = choices.iter().map(|c| rng.below(c.2 as usize)).collect();
        let mut w = all.first(&sim2::orders::Part(picks.iter().map(|&k| vec![k]).collect()));
        for _ in 0..60_000 { w.tick(); }
        let a = w.idle();
        for _ in 0..12_000 { w.tick(); }
        runs.lock().unwrap().push((picks, w.idle().iter().zip(&a).map(|(b, a)| b - a).collect()));
    }); });
    let runs = runs.into_inner().unwrap();
    let bad = |r: &(Vec<usize>, Vec<u64>)| r.1.iter().sum::<u64>() > 0;
    println!("{} of {} runs pause", runs.iter().filter(|r| bad(r)).count(), runs.len());
    for (s, o) in p.tiles.iter().filter(|t| t.block == Block::Smelter).enumerate() {
        let (n, sum) = runs.iter().fold((0, 0), |m, r| (m.0 + (r.1[s] > 0) as u64, m.1 + r.1[s]));
        if n > 0 { println!("  smelter at {},{}: pauses in {n} runs, {:.0} ticks of 12000 on average there", o.x, o.y, sum as f64 / n as f64); }
    }
    let mut lines = vec![];
    for (c, (b, who, _)) in choices.iter().enumerate() {
        let split: Vec<(usize, u64, u64)> = (0..who.len()).map(|f| {
            let of: Vec<_> = runs.iter().filter(|r| r.0[c] % who.len() == f).collect();
            (who[f], of.iter().filter(|r| bad(r)).count() as u64, of.len() as u64)
        }).collect();
        let share: Vec<f64> = split.iter().map(|x| x.1 as f64 / x.2.max(1) as f64).collect();
        let gap = share.iter().cloned().fold(0.0, f64::max) - share.iter().cloned().fold(1.0, f64::min);
        let at = |i: usize| format!("{} {},{}", site.places[i].block.name(), site.places[i].x, site.places[i].y);
        lines.push((gap, format!("  {} first: {}", at(*b), split.iter().map(|x| format!("{} {}/{}", at(x.0), x.1, x.2)).collect::<Vec<_>>().join(" | "))));
    }
    lines.sort_by(|a, b| b.0.total_cmp(&a.0));
    lines.iter().take(6).for_each(|l| println!("{}", l.1));
}

/// Which smelters get each item at best, and whose silicon can leave, by following items through the
/// blocks without counting them. Every smelter that misses one of the three costs its whole output, so
/// this is a lower limit for `short` that costs next to nothing.
fn cut_off(p: &Plan) -> usize {
    let n = p.map.len();
    let mut ok = vec![3u8; p.ovens.len()];
    let mut ends = vec![0u8; n]; // sides from which a link arrives
    for i in 0..n {
        let c = p.cells[i];
        if c.hop > 0 {
            let (x, y) = (i as i32 % p.w + D4[c.rot].0 * c.hop, i as i32 / p.w + D4[c.rot].1 * c.hop);
            if p.inside(x, y) && p.cells[p.at(x, y)].block == c.block { ends[p.at(x, y)] |= 1 << ((c.rot + 2) % 4); }
        }
    }
    let linked = |i: usize| {
        let c = p.cells[i];
        if c.hop == 0 { return None; }
        let (x, y) = (i as i32 % p.w + D4[c.rot].0 * c.hop, i as i32 / p.w + D4[c.rot].1 * c.hop);
        (p.inside(x, y) && p.cells[p.at(x, y)].block == c.block).then(|| p.at(x, y))
    };
    let mut seen = vec![0u8; n]; // by side of entry; bit 4: in the block
    let mut todo: Vec<(usize, usize)> = vec![];
    let walk = |item: u8, seen: &mut Vec<u8>, todo: &mut Vec<(usize, usize)>, got: &mut Vec<bool>| -> bool {
        let mut left = false;
        while let Some((i, from)) = todo.pop() {
            // the item is in tile i, having come in over side `from` (4: no matter)
            if seen[i] >> from & 1 != 0 { continue; }
            seen[i] |= 1 << from;
            let c = p.cells[i];
            use Block::*;
            if let Some(t) = linked(i) { todo.push((t, 4)); continue; }
            let turn = |straight: bool| if from == 4 { 15u8 } else if straight { 1 << ((from + 2) % 4) } else { 15 & !(1 << from) & !(1 << ((from + 2) % 4)) };
            let to = match c.block {
                b if b.is_belt() => 1 << c.rot,
                Sorter => turn(c.item == item),
                InvertedSorter => turn(c.item != item),
                Overflow | Underflow => 15 & !(if from < 4 { 1 << from } else { 0 }),
                Junction => turn(true),
                Bridge | Phase => 15 & !ends[i],
                Unloader if c.item == NO_ITEM || c.item == item => 15,
                Router => 15,
                _ => 0,
            };
            if c.out & to != 0 || c.block.is_belt() && p.outer(i).contains(&c.rot) { left = true; }
            let (x, y) = (i as i32 % p.w, i as i32 / p.w);
            for d in 0..4 {
                if to >> d & 1 == 0 || !p.inside(x + D4[d].0, y + D4[d].1) { continue; }
                enter(p, p.at(x + D4[d].0, y + D4[d].1), d, item, todo, got, &linked);
            }
        }
        left
    };
    for item in [SAND, COAL] {
        seen.iter_mut().for_each(|s| *s = 0);
        let mut got = vec![false; p.ovens.len()];
        for i in 0..n {
            let c = p.cells[i];
            if c.inlet > 0 && (c.inlet == 2) == (item == COAL) {
                let o = p.outer(i);
                let from = if c.block.is_belt() { 4 } else { o[0] };
                todo.push((i, from));
            }
        }
        walk(item, &mut seen, &mut todo, &mut got);
        for (o, g) in ok.iter_mut().zip(&got) { if !g { *o = 0; } }
    }
    let mut lost = 0;
    for o in 0..p.ovens.len() {
        if ok[o] == 0 { lost += 1; continue; }
        seen.iter_mut().for_each(|s| *s = 0);
        let mut got = vec![true; p.ovens.len()]; // silicon doesn't pass through others
        around(p, o, SILICON, &mut todo, &mut got, &linked);
        if !walk(SILICON, &mut seen, &mut todo, &mut got) { lost += 1; }
        todo.clear();
    }
    lost
}
/// Where an item that a block pushes over its side `d` into tile `i` goes on.
fn enter(p: &Plan, i: usize, d: usize, item: u8, todo: &mut Vec<(usize, usize)>, got: &mut Vec<bool>, linked: &dyn Fn(usize) -> Option<usize>) {
    use Block::*;
    let from = (d + 2) % 4;
    if p.map[i] >= 0 {
        let o = p.map[i] as usize;
        if item != SILICON && !got[o] {
            got[o] = true;
            around(p, o, item, todo, got, linked);
        }
        return;
    }
    let c = p.cells[i];
    match c.block {
        Void | Node | Unloader => {}
        b if b.is_belt() => if c.rot != from { todo.push((i, 4)) },
        Bridge | Phase => if linked(i).is_some() && c.rot != from { todo.push((i, 4)) },
        _ => todo.push((i, from)),
    }
}
/// What leaves smelter `o` by itself (silicon) or through unloaders.
fn around(p: &Plan, o: usize, item: u8, todo: &mut Vec<(usize, usize)>, got: &mut Vec<bool>, linked: &dyn Fn(usize) -> Option<usize>) {
    let (x, y) = p.ovens[o];
    for (u, v, d) in [(2, 0, 0), (2, 1, 0), (0, 2, 1), (1, 2, 1), (-1, 0, 2), (-1, 1, 2), (0, -1, 3), (1, -1, 3)] {
        if !p.inside(x + u, y + v) { continue; }
        let i = p.at(x + u, y + v);
        let c = p.cells[i];
        if c.block == Block::Unloader { if c.item == NO_ITEM || c.item == item { todo.push((i, 4)); } }
        else if item == SILICON && p.map[i] < 0 { enter(p, i, d, item, todo, got, linked); }
    }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let n = |i: usize| a.get(i).and_then(|s| s.parse::<u64>().ok());
    if let Ok(w) = std::env::var("WANT") { WANT.store((w.parse::<f64>().unwrap() * 1000.0).round() as u64, Ordering::Relaxed); }
    match a.first().map(String::as_str) {
        Some("range") => for f in &a[4..] { range(f, &load(f), n(1).unwrap(), n(2).unwrap(), n(3).unwrap()); },
        Some("search") => {
            let seeds: Vec<Plan> = a[8..].iter().map(|f| Plan::join(&[load(f)])).collect();
            search(n(1).unwrap() as i32, n(2).unwrap() as i32, n(3).unwrap() as usize, n(4).unwrap(), n(5).unwrap(), a[6].parse().unwrap(), n(7).unwrap(), &seeds)
        }
        Some("why") => why(&load(&a[1]), n(2).unwrap(), [a[3].parse().unwrap(), a[4].parse().unwrap(), a[5].parse().unwrap()]),
        // follow RUNS TICKS COAL SAND1 SAND2 FILE: what is missing so far at eight moments: silicon out, coal and sand refused
        Some("follow") => {
            let p = load(&a[6]);
            let p = if WANT.load(Ordering::Relaxed) > 0 { rated(&p, want(0)) } else { p };
            let o = orders(&p, [a[3].parse().unwrap(), a[4].parse().unwrap(), a[5].parse().unwrap()], Via::Direct).unwrap();
            let all: Vec<String> = std::thread::scope(|t| (0..n(1).unwrap()).map(|r| { let (o, p) = (&o, &p); t.spawn(move || {
                let mut w = o.sample(r);
                let mut items: Vec<u8> = p.inlets.iter().map(|i| i.item).collect();
                let head = items[0];
                items.sort_by_key(|&i| i != head);
                (0..8).map(|_| {
                    for _ in 0..n(2).unwrap() / 8 { w.tick(); }
                    let t = w.now as f64 / 60.0;
                    let coal: f64 = w.fed().iter().zip(&items).filter(|f| *f.1 == COAL).map(|f| *f.0 as f64).sum();
                    let sand: f64 = w.fed().iter().sum::<u64>() as f64 - coal;
                    format!("{:.0} {:.0} {:.0}", p.want * t - w.delivered(SILICON) as f64, p.want * t - coal, 2.0 * p.want * t - sand)
                }).collect::<Vec<_>>().join(" | ")
            }) }).collect::<Vec<_>>().into_iter().map(|h| h.join().unwrap()).collect());
            all.iter().for_each(|l| println!("{l}"));
        }
        Some("again") => println!("{}", Plan::join(&[load(&a[1])]).print().unwrap().json()),
        Some("read") => println!("{}", read(&std::fs::read_to_string(&a[1]).unwrap()).print().unwrap().json()),
        Some("test") => for f in &a[3..] {
            let (bad, runs, notes) = test(&load(f), n(1).unwrap(), n(2).unwrap(), 4, 7);
            println!("{f}: {bad} of {runs} fail {}", notes.join("; "));
        },
        Some("accept") => for f in &a[4..] { accept(f, &load(f), n(1).unwrap(), n(2).unwrap(), n(3).unwrap() as usize); },
        Some("judge") => for f in &a[1..] {
            let p = Plan::join(&[load(f)]);
            let t = Instant::now();
            println!("{f}: cut off {} judge {:.4} in {:?}\n{}", cut_off(&p), judge(&p, 1600, 99.0, 1), t.elapsed(), draw(&p.print().unwrap()));
        },
        Some("show") => for f in &a[1..] { println!("{f}\n{}", draw(&load(f))); },
        _ => println!("see the top of src/main.rs"),
    }
}

/// Reads a design and moves its corner to 0,0; what stands outside is dropped.
fn load(f: &str) -> Print {
    load_text(&std::fs::read_to_string(f).unwrap())
}
fn load_text(text: &str) -> Print {
    let mut p = Print::parse(text).unwrap();
    let (x, y) = (p.tiles.iter().map(|t| t.x).min().unwrap(), p.tiles.iter().map(|t| t.y).min().unwrap());
    for t in &mut p.tiles {
        (t.x, t.y) = (t.x - x, t.y - y);
        if let Some(q) = &mut t.to { *q = (q.0 - x, q.1 - y); }
        t.links.iter_mut().flatten().for_each(|q| *q = (q.0 - x, q.1 - y));
    }
    p.inlets.iter_mut().for_each(|i| (i.x, i.y) = (i.x - x, i.y - y));
    p.outlets.iter_mut().for_each(|i| (i.x, i.y) = (i.x - x, i.y - y));
    p.nodes.iter_mut().for_each(|i| *i = (i.0 - x, i.1 - y));
    p
}
