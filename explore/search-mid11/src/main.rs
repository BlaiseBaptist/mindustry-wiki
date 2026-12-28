//! Looks for dense prints with one coal inlet (up to 20 smelters) and ceil(k/10) sand inlets, by
//! simulated annealing with explore/sim2 as the judge.
//!   dense search W H K SECONDS [SEED] [SLOWER]   prints that run are written to out/
//!   dense grow SECONDS SEED SLOWER FILE...            the same, starting from prints side by side
//!   dense extend SECONDS SEED SLOWER DW DK FILE...    from prints side by side with DW columns and DK smelters more
//!   dense test ORDERS SECONDS FILE...                 random neighbor orders under every supply
//!   dense show FILE...                               drawings; read FILE turns a drawing into JSON
use sim2::print::{Inlet, Outlet, Print};
use sim2::orders::Orders;
use sim2::*;
use std::sync::atomic::{AtomicBool, Ordering};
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
    /// Bits: 1 sand (the full inlet), 2 coal, 4 sand (the rest, from 11 smelters on). One block may be several.
    inlet: u8,
}
const EMPTY: Cell = Cell { block: Block::Void, rot: 0, item: NO_ITEM, hop: 0, out: 0, inlet: 0 };

/// The silicon asked for a second (RATE in the environment); full speed of all smelters unless set.
static RATE: std::sync::Mutex<f64> = std::sync::Mutex::new(0.0);
thread_local!(static ASKED: std::cell::Cell<f64> = const { std::cell::Cell::new(-1.0) });
fn asked(k: usize) -> f64 {
    let full = 1.5 * k as f64;
    let r = ASKED.get();
    let r = if r < 0.0 { let r = *RATE.lock().unwrap(); ASKED.set(r); r } else { r };
    if r > 0.0 { r.min(full) } else { full }
}
fn ask(rate: f64) {
    *RATE.lock().unwrap() = rate;
    ASKED.set(rate);
}
/// Item and rate of the inlet with this bit: all sand inlets but one are full at 30/s (P10).
fn feed(code: u8, k: usize) -> (u8, f64) {
    let w = asked(k);
    match code {
        1 => (SAND, (2.0 * w).min(30.0)),
        2 => (COAL, w),
        _ => (SAND, 2.0 * w - 30.0),
    }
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
            let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize] };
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
            for code in [2u8, 1, 4].into_iter().take(1 + sands) {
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
        let need: f64 = [1, 2, 4].iter().filter(|&b| code & b != 0).map(|&b| feed(b, self.ovens.len()).1).sum();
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
        c.out = if o.len() == 2 && !c.block.is_belt() && rng.below(3) == 0 { 1 << o[rng.below(2)] } else { 0 };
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
    fn change(&mut self, rng: &mut Rng) -> bool {
        let holes = self.holes();
        match rng.below(13) {
            12 => {
                // one inlet moves to another tile, which may be an inlet already
                let from: Vec<usize> = holes.iter().copied().filter(|&i| self.cells[i].inlet > 0).collect();
                let edge: Vec<usize> = holes.iter().copied().filter(|&i| !self.outer(i).is_empty()).collect();
                let i = from[rng.below(from.len())];
                let j = if rng.below(3) == 0 { from[rng.below(from.len())] } else { edge[rng.below(edge.len())] };
                if i == j { return false; }
                let bits: Vec<u8> = [1, 2, 4].into_iter().filter(|b| self.cells[i].inlet & b != 0).collect();
                let b = bits[rng.below(bits.len())];
                let left = self.cells[i].inlet & !b;
                self.cells[j] = self.port(j, self.cells[j].inlet | b, rng);
                self.cells[i] = if left == 0 { self.role(i, rng) } else { self.port(i, left, rng) };
            }
            0..=5 => {
                let i = holes[rng.below(holes.len())];
                self.cells[i] = match self.cells[i].inlet {
                    0 => self.role(i, rng),
                    n => self.port(i, n, rng),
                };
            }
            6 | 7 => {
                let (i, j) = (holes[rng.below(holes.len())], holes[rng.below(holes.len())]);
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
                    _ => n.out = if n.out > 0 && rng.below(3) > 0 || c.inlet > 0 && self.outer(i).len() < 2 || matches!(c.block, Block::Node | Block::Void) { 0 } else { self.sides(i, rng) },
                }
                if n.inlet > 0 && n.block.is_belt() && self.outer(i).contains(&n.rot) { return false; }
                self.cells[i] = n;
            }
            _ => {
                // slide one or two smelters
                let o = rng.below(self.ovens.len());
                let d = rng.below(4);
                if !self.slide(o, d, rng) { return false; }
                if rng.below(3) == 0 {
                    let (a, b) = (rng.below(self.ovens.len()), rng.below(4));
                    if !self.slide(a, b, rng) { return false; }
                }
            }
        }
        true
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
        let mut plan = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize] };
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
                for i in p.inlets.iter().filter(|i| (i.x, i.y) == (t.x, t.y)) {
                    let most = p.inlets.iter().all(|j| j.item != SAND || j.rate <= i.rate);
                    if i.item == SAND { if prints.len() == 1 { c.inlet |= if most { 1 } else { 4 }; } else if sand < 2 { c.inlet |= 1 + 3 * sand; sand += 1; } } else if coals > 0 { c.inlet |= 2; coals -= 1; }
                }
                if !t.block.is_belt() { p.outlets.iter().filter(|o| (o.x, o.y) == (t.x, t.y)).for_each(|o| c.out |= 1 << r(o.side)); }
                let i = plan.at(x, y);
                plan.cells[i] = c;
            }
            left += wide;
        }
        plan
    }

    /// Inserts `dw` columns at a random place that cuts no smelter (or at an end) and puts `dk` smelters there.
    fn extend(&self, dw: i32, dk: usize, rng: &mut Rng) -> Plan {
        loop {
            let at = rng.below(self.w as usize + 1) as i32;
            if self.ovens.iter().any(|o| o.0 == at - 1) && rng.below(8) > 0 { continue; }
            let w = self.w + dw;
            let mut p = Plan { w, h: self.h, ovens: vec![], map: vec![-1; (w * self.h) as usize], cells: vec![EMPTY; (w * self.h) as usize] };
            for y in 0..self.h {
                for x in 0..self.w {
                    let i = p.at(if x < at { x } else { x + dw }, y);
                    p.cells[i] = self.cells[self.at(x, y)];
                }
            }
            for &(x, y) in &self.ovens {
                p.put(p.ovens.len(), if x < at - 1 || x < at && dw == 0 { x } else if x < at { x } else { x + dw }, y);
            }
            for i in p.holes() {
                let x = i as i32 % w;
                if x >= at && x < at + dw { p.cells[i] = p.role(i, rng); }
            }
            let mut left = dk;
            for _ in 0..400 {
                if left == 0 { break; }
                let (x, y) = (rng.below(w as usize - 1) as i32, rng.below(self.h as usize - 1) as i32);
                let spots = [(0, 0), (1, 0), (0, 1), (1, 1)].map(|d| p.at(x + d.0, y + d.1));
                if spots.iter().all(|&i| p.map[i] < 0 && p.cells[i].inlet == 0) { p.put(p.ovens.len(), x, y); left -= 1; continue; }
                let (o, d) = (rng.below(p.ovens.len()), rng.below(4));
                let mut q = p.clone();
                if q.slide(o, d, rng) { p = q; }
            }
            if left > 0 { continue; }
            // a bridge over the new columns may have lost its other end
            let k = p.ovens.len();
            for code in [2u8, 1, 4].into_iter().take(1 + k.div_ceil(10)) {
                while p.cells.iter().filter(|c| c.inlet & code != 0).count() < 1 {
                    let edge: Vec<usize> = p.holes().into_iter().filter(|&i| !p.outer(i).is_empty() && p.cells[i].inlet == 0).collect();
                    if edge.is_empty() { break; }
                    let i = edge[rng.below(edge.len())];
                    p.cells[i] = p.port(i, code, rng);
                }
            }
            for i in p.holes() {
                for d in 0..4 { if !p.outer(i).contains(&d) { p.cells[i].out &= !(1 << d); } }
                // small prints may have had another block as their inlet
                if p.cells[i].inlet > 0 && p.cells[i].block != Block::Phase { p.cells[i] = p.port(i, p.cells[i].inlet, rng); }
            }
            return p;
        }
    }

    fn print(&self) -> Option<Print> {
        let k = self.ovens.len();
        let mut p = Print { name: format!("{}x{} k={k}", self.w, self.h), want: asked(k), ..Print::default() };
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
                let outer: Vec<usize> = outer.iter().copied().filter(|&d| c.out >> d & 1 == 0).collect();
                let from = if c.block.is_belt() && outer.contains(&((c.rot + 2) % 4)) { (c.rot + 2) % 4 } else { *outer.iter().find(|&&d| !(c.block.is_belt() && c.rot == d))? };
                for b in [1, 2, 4] {
                    if c.inlet & b != 0 {
                        let (item, rate) = feed(b, k);
                        p.inlets.push(Inlet { item, x, y, from, rate });
                    }
                }
                p.outlets.extend((0..4).filter(|d| c.out >> d & 1 != 0).map(|side| Outlet { x, y, side }));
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
        for (i, &n) in nodes.iter().enumerate() {
            let mut links = vec![];
            let mut room = 10 - (i == 0) as usize - (i > 0) as usize - (i + 1 < nodes.len()) as usize;
            if i + 1 < nodes.len() { links.push(nodes[i + 1]); }
            let mut near: Vec<usize> = (0..users.len()).filter(|&u| !done[u] && gap(n, users[u]).0 < 144).collect();
            near.sort_by_key(|&u| -gap(n, users[u]).0);
            for u in near {
                if room == 0 { break; }
                room -= 1;
                done[u] = true;
                links.push((users[u].0, users[u].1));
            }
            let mut t = Place::new(Block::Node, n.0, n.1, 0);
            t.links = Some(links);
            p.tiles.push(t);
        }
        p.nodes = vec![nodes[0]];
        Some(p)
    }
}

/// Factors for coal and sand; 99 means as much as the inlet block carries (R1: every rate in between counts).
const SUPPLIES: [(f64, f64); 14] = [(1.0, 1.0), (99.0, 99.0), (1.02, 1.02), (1.1, 1.1), (1.0, 99.0), (99.0, 1.0), (1.05, 1.05), (1.01, 1.01), (1.2, 1.2),
    (1.5, 1.5), (3.0, 1.8), (1.0, 1.05), (1.05, 1.0), (1.02, 1.5)];

/// The print with its rates multiplied, up to what the inlet block can carry.
fn supplied(p: &Print, (coal, sand): (f64, f64)) -> Print {
    let mut q = p.clone();
    let whole: f64 = p.inlets.iter().filter(|i| i.item == SAND).map(|i| i.rate).sum();
    for i in &mut q.inlets {
        let phase = p.tiles.iter().any(|t| (t.x, t.y) == (i.x, i.y) && t.block == Block::Phase);
        let cap = if phase { 30.0 } else { 11.0 };
        // Of two sand inlets the first is full, so the other takes all that comes on top.
        i.rate = if i.item == COAL { i.rate * coal } else if whole > 30.0 && i.rate < 30.0 { whole * sand - 30.0 } else { i.rate * sand }.min(cap);
    }
    q
}

/// With `turned` the supplies stand in the other update order. The game goes by the order of placement, and
/// where two supplies share a block that decides whose item gets a free place in it.
fn orders(p: &Print, supply: (f64, f64), via: Via, turned: bool) -> Option<Orders> {
    let o = Options { via, ..Options::default() };
    let mut q = supplied(p, supply);
    if turned { q.inlets.reverse(); }
    let (site, notes) = q.site(&o).ok()?;
    // sim2 also counts the linked phase conveyor of a supply beside a sink, which hands out nothing.
    if notes.iter().any(|n| !n.starts_with("phase-conveyor")) { return None; }
    Orders::new(&site, &o).ok()
}

/// 0.5 and more: smelters' worth of silicon missing, plus fines. Below: half the share of random neighbor
/// orders, counters and supplies in which some smelter pauses or something but silicon leaves. Stops early
/// when the result is sure to be above `limit`.
fn judge(p: &Plan, ticks: u64, limit: f64, salt: u64) -> f64 {
    let k = p.ovens.len() as f64;
    let need = asked(p.ovens.len()) / 1.5;
    let least = (need - k + cut_off(p) as f64 - 0.05).max(0.0);
    if 0.5 + least > limit { return 0.5 + least; }
    let Some(print) = p.print() else { return k + 3.0 };
    let mut sum = 0.0;
    let mut all = vec![];
    for (n, &s) in SUPPLIES[..2].iter().enumerate() {
        let Some(o) = orders(&print, s, Via::Direct, n == 1) else { return k + 3.0 };
        // The smelters start with a few items, or a big print would take minutes to fill.
        let mut s = short(o.sample(n as u64 * 7), ticks / 2, ticks / 2, k);
        if s > 0.02 && s < 0.5 { s = s.min(short(o.sample(n as u64 * 7), 5000, ticks / 2, k)); }
        sum += s / 2.0;
        if sum > 1.5 || sum > 0.03 && 0.5 + sum > limit { return 0.5 + sum * 2.0 / (n + 1) as f64; }
        all.push(o);
    }
    if sum > 0.03 { return 0.5 + sum; }
    for (n, &s) in SUPPLIES[2..].iter().enumerate() { all.extend(orders(&print, s, if n % 3 == 1 { Via::Belt } else { Via::Direct }, n % 2 == 0)); }
    // The first 60 runs count most; only what passes them all gets the other 240, then 600 more. The ones that failed
    // lately come first: the sum is the same, but it passes the limit sooner.
    let mut cost = 0.0;
    for (from, to, weight) in [(0, 60, 0.5 / 60.0), (60, 300, 0.02 / 240.0), (300, 900, 0.004 / 600.0)] {
        let mut order: Vec<usize> = (from..to).collect();
        LATELY.with_borrow(|l| order.sort_by_key(|n| l.iter().rev().position(|m| m == n).unwrap_or(999)));
        for n in order {
            let mut w = all[n % all.len()].sample(salt * 1000 + n as u64);
            // A run with pauses counts half, and up to twice that if they are long.
            let lost = pauses(&mut w, 12_000, if from == 0 { 18_000 } else { 24_000 });
            if lost > 0 {
                cost += weight * (0.5 + 0.5 * (lost as f64 / (k * 100.0)).min(1.0));
                LATELY.with_borrow_mut(|l| { l.retain(|&m| m != n); l.push(n); if l.len() > 20 { l.remove(0); } });
            }
            if cost > limit { return cost; }
        }
        if cost > 0.0 { return cost + [0.02, 0.004, 0.0][(from > 0) as usize + (from > 60) as usize]; }
    }
    cost
}
thread_local!(static LATELY: std::cell::RefCell<Vec<usize>> = const { std::cell::RefCell::new(vec![]) });
fn pauses(w: &mut World, settle: u64, ticks: u64) -> u64 {
    for _ in 0..settle { w.tick(); }
    let (a, sent): (u64, _) = (w.idle().iter().sum(), w.delivered(SILICON));
    for _ in settle..ticks { w.tick(); }
    let lost = match missing(w, sent, ticks - settle, 5.0) {
        Some(n) => n * 40,
        None => w.idle().iter().sum::<u64>() - a,
    };
    if w.powered().iter().all(|&x| x) && w.delivered(SAND) + w.delivered(COAL) == 0 { lost } else { lost.max(1000) }
}
/// If less than full speed is asked: the silicon that is missing, beyond `slack` items.
fn missing(w: &World, sent: u64, ticks: u64, slack: f64) -> Option<u64> {
    let k = w.idle().len();
    let rate = asked(k);
    if rate > 1.5 * k as f64 - 1e-6 { return None; }
    Some((rate * ticks as f64 / 60.0 - slack - (w.delivered(SILICON) - sent) as f64).max(0.0).ceil() as u64)
}
fn steady(w: &mut World, settle: u64, ticks: u64) -> bool {
    for _ in 0..settle { w.tick(); }
    let (a, sent): (u64, _) = (w.idle().iter().sum(), w.delivered(SILICON));
    let full = missing(w, sent, 0, 0.0).is_none();
    for n in settle..ticks {
        w.tick();
        if n % 500 == 0 && (full && w.idle().iter().sum::<u64>() > a || missing(w, sent, n - settle, 25.0) > Some(0)) { return false; }
    }
    missing(w, sent, ticks - settle, 5.0).map_or(w.idle().iter().sum::<u64>() == a, |m| m == 0) && w.powered().iter().all(|&x| x) && w.delivered(SAND) + w.delivered(COAL) == 0
}
fn short(mut w: World, half: u64, ticks: u64, k: f64) -> f64 {
    let need = asked(k as usize) / 1.5;
    let ticks = half + ticks;
    w.prime(4);
    for _ in 0..half { w.tick(); }
    let a = w.crafts();
    let sent = w.delivered(SILICON);
    if a.iter().sum::<u64>() == 0 { return k + 1.0; }
    for _ in half..ticks { w.tick(); }
    let most = (ticks - half) as f64 / 40.0;
    let made: Vec<f64> = w.crafts().iter().zip(&a).map(|(b, a)| ((b - a) as f64 / most).min(1.0)).collect();
    let out = ((w.delivered(SILICON) - sent) as f64 / most).min(k);
    let mut cost = 0.0;
    let all = made.iter().sum::<f64>();
    cost += (need - all - if need < k - 1e-6 { 0.1 } else { 0.0 }).max(0.0);
    // what is made has to leave
    cost += 0.5 * (all.min(need) - out - 0.02 * k).max(0.0);
    let leak = w.delivered(SAND) + w.delivered(COAL);
    if leak > 0 { cost += 0.6 + (leak as f64 / ticks as f64 * 4.0).min(1.0); }
    cost
}

/// Random neighbor orders and counters under every supply, straight in and through real belts, with the
/// game's Float timing. Pauses in the first 1000 seconds are fine, any later one is a failure.
fn test(p: &Print, count: u64, seconds: u64, most: u64) -> Result<(), String> {
    let mut lost = vec![];
    for s in SUPPLIES {
        for (via, turned) in [(Via::Direct, false), (Via::Belt, true), (Via::Direct, true), (Via::Belt, false)] {
            let o = orders(p, s, via, turned).ok_or("bad ports")?;
            let (next, bad) = (std::sync::atomic::AtomicU64::new(0), std::sync::atomic::AtomicU64::new(0));
            std::thread::scope(|t| for _ in 0..4 {
                t.spawn(|| loop {
                    let n = next.fetch_add(1, Ordering::Relaxed);
                    if n >= count || bad.load(Ordering::Relaxed) > most { break; }
                    if !steady(&mut o.sample(77_000 + n), 60_000, 60_000 + seconds * 60) { bad.fetch_add(1, Ordering::Relaxed); }
                });
            });
            let bad = bad.load(Ordering::Relaxed);
            if bad > 0 && most == 0 { return Err(format!("coal x{} sand x{} {via:?}", s.0, s.1)); }
            if bad > 0 { lost.push(format!("coal x{} sand x{} {via:?}{}: {bad} of {count}", s.0, s.1, if turned { " turned" } else { "" })); }
        }
    }
    if lost.is_empty() { Ok(()) } else { Err(lost.join("; ")) }
}

fn draw(p: &Print) -> String {
    let (w, h) = p.size();
    let mut g = vec![vec!["..".to_string(); w as usize]; h as usize];
    for (n, t) in p.tiles.iter().enumerate() {
        let item = |i: Option<u8>| match i { Some(SAND) => 's', Some(COAL) => 'c', Some(SILICON) => 'i', _ => '0' };
        let arrow = ['>', '^', '<', 'v'];
        // S and T: the full and the other sand inlet, C coal, W both sands, X coal and T, Y coal and S, Z all.
        let mask: usize = p.inlets.iter().filter(|i| (i.x, i.y) == (t.x, t.y)).map(|i| if i.item == COAL { 2 } else if p.inlets.iter().any(|j| j.item == SAND && j.rate > i.rate) { 4 } else { 1 }).sum();
        let inlet = (mask > 0).then(|| ['?', 'S', 'C', 'Y', 'T', 'W', 'X', 'Z'][mask]);
        let link = t.to.map_or('*', |(x, y)| arrow[if x > t.x { 0 } else if y > t.y { 1 } else if x < t.x { 2 } else { 3 }]);
        let mut s: String = match t.block {
            Block::Smelter => { let c = (b'A' + (n % 26) as u8) as char; [c, c].iter().collect() }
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
    let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize] };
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
            t.inlet = match c { 'S' => 1, 'C' => 2, 'T' => 4, 'W' => 5, 'X' => 6, 'Y' => 3, 'Z' => 7, _ => 0 };
            if c == 'o' && !t.block.is_belt() { p.outer(i).iter().for_each(|d| t.out |= 1 << d); }
            p.cells[i] = t;
        }
    }
    p
}

fn search(w: i32, h: i32, k: usize, seconds: u64, seed: u64, slow: u64, heat: f64, start: Option<(Plan, i32, usize)>) {
    let start = &start;
    if (((w / 2) * (h / 2)) as usize) < k { return println!("{w}x{h} can't hold {k} smelters"); }
    let stop = Instant::now() + Duration::from_secs(seconds);
    let best = Mutex::new((f64::INFINITY, None::<Plan>));
    let evals = std::sync::atomic::AtomicU64::new(0);
    let found = AtomicBool::new(false);
    std::thread::scope(|s| {
        for t in 0..4u64 {
            let (best, evals, found) = (&best, &evals, &found);
            s.spawn(move || {
                let mut rng = Rng(0x9E3779B97F4A7C15u64.wrapping_mul(seed * 64 + t + 1) | 1);
                (0..20).for_each(|_| { rng.next(); });
                let sands = k.div_ceil(10);
                while Instant::now() < stop && !found.load(Ordering::Relaxed) {
                    // Once something nearly runs, two chains in three start from it again, less hot.
                    let near = best.lock().unwrap().clone();
                    let again = near.0 < 1.3 && rng.below(3) > 0;
                    let (mut p, hot) = if again { (near.1.unwrap(), [0.15, 0.08, 0.04][rng.below(3)]) } else { match start {
                        None => (Plan::random(w, h, k, sands, &mut rng), heat),
                        Some((p, 0, 0)) => (p.clone(), heat),
                        Some((p, dw, dk)) => (p.extend(*dw, *dk, &mut rng), heat),
                    } };
                    let salt = 1 + rng.below(1_000_000) as u64;
                    let mut cost = judge(&p, 2000, 99.0, salt);
                    let (mut top, mut top_plan) = (cost, p.clone());
                    let steps = 6000 * k as u64 * slow / if again { 2 } else { 1 };
                    for n in 0..steps {
                        if n % 16 == 0 && (Instant::now() > stop || found.load(Ordering::Relaxed)) { break; }
                        let heat = hot * (0.0003f64 / hot).powf(n as f64 / steps as f64);
                        let mut q = p.clone();
                        if !q.change(&mut rng) { continue; }
                        let limit = cost - heat * rng.unit().max(1e-9).ln();
                        let c = judge(&q, 2000, limit, salt);
                        evals.fetch_add(1, Ordering::Relaxed);
                        if c <= limit {
                            (p, cost) = (q, c);
                            if cost < top { (top, top_plan) = (cost, p.clone()); }
                            if cost == 0.0 {
                                let print = p.print().unwrap();
                                match test(&print, 24, 400, 0).and_then(|_| test(&print, 100, 400, 0)) {
                                    Ok(()) => {
                                        std::fs::create_dir_all("out").unwrap();
                                        let f = format!("out/r{k}-{w}x{h}-{:.2}-{seed}-{t}.json", asked(k));
                                        std::fs::write(&f, print.json()).unwrap();
                                        println!("FOUND {f}\n{}", draw(&print));
                                        found.store(true, Ordering::Relaxed);
                                        break;
                                    }
                                    Err(e) => println!("near miss: {}", &e[..e.len().min(300)]),
                                }
                            }
                        }
                    }
                    let mut b = best.lock().unwrap();
                    if top < b.0 {
                        *b = (top, Some(top_plan.clone()));
                        if top < 0.5 {
                            if let Some(p) = top_plan.print() {
                                std::fs::create_dir_all("out").unwrap();
                                std::fs::write(format!("out/best-k{k}-{w}x{h}-{:.2}-{seed}.json", asked(k)), p.json()).unwrap();
                            }
                        }
                        println!("cost {top:.5}\n{}", top_plan.print().map(|p| draw(&p)).unwrap_or_default());
                    }
                }
            });
        }
    });
    println!("{w}x{h} k={k} rate {:.2}: {} evaluations, best {:.5}, found {}", asked(k), evals.load(Ordering::Relaxed), best.lock().unwrap().0, found.load(Ordering::Relaxed));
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
            if c.inlet & if item == COAL { 2 } else { 5 } != 0 {
                let o = p.outer(i);
                let from = if c.block.is_belt() { 4 } else { *o.iter().find(|&&d| c.out >> d & 1 == 0).unwrap_or(&o[0]) };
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

/// The rates above `(k - 1) * 1.5` that a print serves in samples: every supply, `count` orders each.
fn range(f: &str, count: u64) {
    let p = Plan::join(&[load(f)]);
    let k = p.ovens.len();
    let mut good = vec![];
    for step in [1, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30] {
        let w = 1.5 * (k - 1) as f64 + 0.05 * step as f64;
        ask(w);
        let q = p.print().unwrap();
        // most rates that fail do so at once
        let r = if judge(&p, 2000, 0.4, 1) >= 0.4 { Err("fails in most orders".into()) } else { test(&q, count, 60, 20) };
        println!("{f}: {w:.2}/s {}", match &r { Ok(()) => "serves".into(), Err(e) => format!("no: {}", &e[..e.len().min(110)]) });
        if r.is_ok() { good.push(w); }
    }
    println!("{f}: {}x{} = {}, cost {}: serves {good:.2?}", p.w, p.h, p.w * p.h, p.print().unwrap().cost());
}

/// `sim2 drift` at the asked rate: every order in at most `limit` runs, up to tick `ticks`, for one supply. A run
/// is good if nothing but silicon leaves and, at full speed, no pause comes back, or, below that, silicon
/// keeps up with the rate (in the round that repeats exactly, or to within 300 items after all ticks).
fn drifts(p: &Print, supply: (f64, f64), via: Via, turned: bool, limit: usize, ticks: u64) -> (bool, String) {
    let o = Options { via, exact_clock: true, ..Options::default() };
    let mut q = supplied(p, supply);
    if turned { q.inlets.reverse(); }
    let site = match q.site(&o) { Ok(s) => s.0, Err(e) => return (false, e) };
    let all = Orders::new(&site, &o).unwrap();
    let (runs, left) = match sim2::drift::sweep(&all, ticks, 200_000_000, limit, false) { Ok(r) => r, Err(e) => return (false, e) };
    let full = asked(p.smelters()) > 1.5 * p.smelters() as f64 - 1e-6;
    let (mut exact, mut long, mut bad, mut last, mut short) = (0u128, 0u128, 0u128, 0, 0u64);
    for (part, d) in &runs {
        let pauses = d.idle_after(d.ticks / 2) > 0;
        let good = d.leak.is_none() && match &d.repeat {
            Some(r) if full => r.idle.iter().all(|&i| i == 0) && r.leaked == 0,
            Some(r) => r.leaked == 0 && r.silicon as f64 * 60.0 >= asked(p.smelters()) * r.ticks as f64 * (1.0 - 1e-9),
            None if full => !pauses,
            None => d.silicon as f64 + 300.0 >= asked(p.smelters()) * d.ticks as f64 / 60.0,
        };
        *(if !good { &mut bad } else if d.repeat.is_some() { &mut exact } else { &mut long }) += part.count();
        if d.repeat.is_none() { short = if short == 0 { d.ticks } else { short.min(d.ticks) }; }
        last = last.max(d.pauses.last().map_or(0, |p| p.0));
    }
    let open: u128 = left.iter().map(|p| p.count()).sum();
    (bad == 0, format!("{} of {} orders in {} runs: repeats exactly {exact}, good without a repeat {long} (at least {short} ticks), BAD {bad}; last pause at {last}", all.count() - open, all.count(), runs.len()))
}
/// R1: all supplies, straight in and by belt. One line each; lines that are in `log` already are skipped.
fn accept(f: &str, limit: usize, ticks: u64, log: &str) {
    use std::io::Write;
    let p = load(f);
    if p.want < 1.5 * p.smelters() as f64 { ask(p.want); }
    let shared = p.inlets.iter().enumerate().any(|(n, i)| p.inlets[..n].iter().any(|j| (i.x, i.y) == (j.x, j.y)));
    let fs = [1.0, 1.01, 1.02, 1.05, 1.1, 1.2, 1.5, 99.0];
    let mut list: Vec<(f64, f64)> = fs.iter().map(|&f| (f, f)).collect();
    list.extend([(3.0, 1.0), (1.0, 1.8)]);
    for f in &fs[1..] { list.extend([(*f, 1.0), (1.0, *f)]); }
    list.dedup();
    let had = std::fs::read_to_string(log).unwrap_or_default();
    for s in list {
        for via in [Via::Direct, Via::Belt] {
            for turned in [false, true] {
                if turned && !shared { continue; }
                let head = format!("{:.3}/s coal x{} sand x{} {via:?}{}:", p.want, s.0, s.1, if turned { " turned" } else { "" });
                if had.contains(&head) { continue; }
                let t = Instant::now();
                let (ok, line) = drifts(&p, s, via, turned, limit, ticks);
                let line = format!("{head} {} {line}; {:.0} s\n", if ok { "ok" } else { "FAILS" }, t.elapsed().as_secs_f64());
                print!("{line}");
                std::fs::OpenOptions::new().create(true).append(true).open(log).unwrap().write_all(line.as_bytes()).unwrap();
                if !ok { return; }
            }
        }
    }
    println!("{f}: ACCEPTED at every tested supply");
}

fn main() {
    if let Some(w) = std::env::var("RATE").ok().and_then(|w| w.parse().ok()) { ask(w); }
    let a: Vec<String> = std::env::args().skip(1).collect();
    let n = |i: usize| a.get(i).and_then(|s| s.parse::<u64>().ok());
    match a.first().map(String::as_str) {
        Some("search") => search(n(1).unwrap() as i32, n(2).unwrap() as i32, n(3).unwrap() as usize, n(4).unwrap_or(60), n(5).unwrap_or(1), n(6).unwrap_or(1), 0.35, None),
        Some("grow") => {
            let ps: Vec<Print> = a[4..].iter().map(|f| load(f)).collect();
            let p = Plan::join(&ps);
            println!("start {:.3}\n{}", judge(&p, 2000, 99.0, 1), p.print().map(|p| draw(&p)).unwrap_or_default());
            search(p.w, p.h, p.ovens.len(), n(1).unwrap(), n(2).unwrap(), n(3).unwrap(), 0.12, Some((p, 0, 0)));
        }
        Some("polish") => {
            // polish SECONDS SEED SLOWER THOUSANDTHS FILE: from one print, as hot as THOUSANDTHS of a smelter
            let p = Plan::join(&[load(&a[5])]);
            search(p.w, p.h, p.ovens.len(), n(1).unwrap(), n(2).unwrap(), n(3).unwrap(), n(4).unwrap() as f64 / 1000.0, Some((p, 0, 0)));
        }
        Some("range") => for f in &a[2..] { range(f, n(1).unwrap()); },
        // accept FILE LIMIT TICKS LOG
        Some("accept") => accept(&a[1], n(2).unwrap() as usize, n(3).unwrap(), &a[4]),
        Some("extend") => {
            let ps: Vec<Print> = a[6..].iter().map(|f| load(f)).collect();
            let (p, dw, dk) = (Plan::join(&ps), n(4).unwrap() as i32, n(5).unwrap() as usize);
            search(p.w + dw, p.h, p.ovens.len() + dk, n(1).unwrap(), n(2).unwrap(), n(3).unwrap(), 0.25, Some((p, dw, dk)));
        }
        Some("read") => {
            let p = read(&std::fs::read_to_string(&a[1]).unwrap());
            println!("{}", p.print().unwrap().json());
        }
        Some("test") => for f in &a[3..] {
            let p = load(f);
            println!("{f}: {:?}", test(&p, n(1).unwrap(), n(2).unwrap(), 20));
        },
        Some("judge") => for f in &a[1..] {
            let p = Plan::join(&[load(f)]);
            let t = Instant::now();
            println!("{f}: cut off {} judge {:.4} in {:?}\n{}", cut_off(&p), judge(&p, 2000, 99.0, 1), t.elapsed(), draw(&p.print().unwrap()));
        },
        Some("show") => for f in &a[1..] { println!("{f}\n{}", draw(&load(f))); },
        _ => println!("see the top of src/main.rs"),
    }
}

/// Reads a design and moves its corner to 0,0; what stands outside is dropped.
fn load(f: &str) -> Print {
    let mut p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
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
