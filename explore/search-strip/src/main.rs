//! Strip modules: prints of a fixed height whose left and right edges exchange nothing with an equal
//! neighbour, so that they can be put side by side any number of times. Simulated annealing with
//! explore/sim2 as the judge. The annealer began as explore/window/dense of claude/bend-window2.
//!   strip search MODE W H K SIDES SECONDS SEED SLOWER [START.txt]
//!     MODE half: K smelters, inert left edge, the coal inlet in the last column, which is shared with a
//!          mirrored copy; full: both edges inert, exact supply; end: right edge inert, every supply; free
//!     SIDES: where ports may be, some of n, s, e, w
//!   strip test MODE ORDERS SECONDS FILE...   random neighbour orders under every supply of the mode
//!   strip make K [draw]     the family's print for K smelters
//!   strip long ORDERS SECONDS FILE...     smelter ticks lost in each quarter of a run, at the rates in the file
//!   strip show FILE... | read FILE | pair FILE (a half's drawing to the pair's JSON)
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
    /// Edge tiles that are not belts: silicon may leave here.
    out: bool,
    /// 1 + item for an inlet
    inlet: u8,
}
mod family;

const EMPTY: Cell = Cell { block: Block::Void, rot: 0, item: NO_ITEM, hop: 0, out: false, inlet: 0 };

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

#[derive(Clone, Copy, PartialEq, Debug)]
enum Mode { Half, Full, End, Free }

#[derive(Clone)]
struct Plan {
    w: i32,
    h: i32,
    mode: Mode,
    /// Sides on which ports may be, a bit each.
    sides: u8,
    /// Lower left tiles.
    ovens: Vec<(i32, i32)>,
    /// -1 hole, else the smelter.
    map: Vec<i16>,
    cells: Vec<Cell>,
}

/// Whether nothing can pass between `a` and `b`, its neighbour to the east. Conservative.
fn inert(a: Cell, b: Cell) -> bool {
    use Block::*;
    // `d` is the side of the giver on which the taker stands.
    let moves = |g: Cell, t: Cell, d: usize| {
        let gives = match g.block {
            Smelter | Junction | Router | Distributor | Sorter | InvertedSorter | Overflow | Underflow | Unloader => true,
            Bridge | Phase => g.hop == 0,
            Conveyor | Titanium | Armored => g.rot == d,
            _ => false,
        };
        let back = (d + 2) % 4;
        let takes = match t.block {
            Smelter => g.block != Smelter,
            Conveyor | Titanium => t.rot != back,
            Armored => t.rot == d || g.block.is_belt() && t.rot != back,
            Bridge | Phase => t.hop > 0 && t.rot != back,
            Junction | Router | Distributor | Sorter | InvertedSorter | Overflow | Underflow => true,
            _ => false,
        };
        gives && takes || g.block == Unloader && matches!(t.block, Smelter | Plastanium | MassDriver)
    };
    !moves(a, b, 0) && !moves(b, a, 2)
}

impl Plan {
    fn column(&self, x: i32) -> Vec<Cell> {
        (0..self.h).map(|y| { let i = self.at(x, y); if self.map[i] >= 0 { Cell { block: Block::Smelter, ..EMPTY } } else { self.cells[i] } }).collect()
    }
    /// The mirror image, left for right.
    fn mirror(&self) -> Plan {
        let mut p = Plan { ovens: vec![], map: vec![-1; self.map.len()], ..self.clone() };
        for y in 0..self.h {
            for x in 0..self.w {
                let c = self.cells[self.at(x, y)];
                let i = p.at(self.w - 1 - x, y);
                p.cells[i] = Cell { rot: if c.rot % 2 == 0 && (c.block.is_belt() || c.hop > 0) { 2 - c.rot } else { c.rot }, ..c };
            }
        }
        for &(x, y) in &self.ovens { p.put(p.ovens.len(), self.w - 2 - x, y); }
        p
    }
    /// The mirror image, top for bottom.
    fn flip(&self) -> Plan {
        let mut p = Plan { ovens: vec![], map: vec![-1; self.map.len()], ..self.clone() };
        for y in 0..self.h {
            for x in 0..self.w {
                let c = self.cells[self.at(x, y)];
                let i = p.at(x, self.h - 1 - y);
                p.cells[i] = Cell { rot: if c.rot % 2 == 1 && (c.block.is_belt() || c.hop > 0) { 4 - c.rot } else { c.rot }, ..c };
            }
        }
        for &(x, y) in &self.ovens { p.put(p.ovens.len(), x, self.h - 2 - y); }
        p
    }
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
        (0..4).filter(|&d| self.sides >> d & 1 == 1 && !self.inside(x + D4[d].0, y + D4[d].1)).collect()
    }
    fn random(w: i32, h: i32, k: usize, mode: Mode, sides: u8, rng: &mut Rng) -> Plan {
        let sands = k.div_ceil(10);
        loop {
            let mut p = Plan { w, h, mode, sides, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize] };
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
            for n in 0..=sands {
                loop {
                    let i = edge[rng.below(edge.len())];
                    let last = edge.iter().any(|&i| i as i32 % w == w - 1);
                    if n == 0 && mode == Mode::Half && last && i as i32 % w != w - 1 { continue; }
                    if p.cells[i].inlet == 0 {
                        p.cells[i] = p.port(i, if n == 0 { COAL } else { SAND }, rng);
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
    fn port(&self, i: usize, item: u8, rng: &mut Rng) -> Cell {
        let need = self.ovens.len() as f64 * if item == COAL { 1.5 } else { 3.0 };
        let mut c = if need > 11.0 { Cell { block: Block::Phase, ..EMPTY } } else { self.role(i, rng) };
        while matches!(c.block, Block::Void | Block::Node | Block::Unloader) {
            c = self.role(i, rng);
        }
        if need > 11.0 && rng.below(4) == 0 {
            c = self.link(i, c, rng);
        }
        let o = self.outer(i);
        if c.block.is_belt() && o.contains(&c.rot) {
            c.rot = (c.rot + 2) % 4;
        }
        c.inlet = 1 + item;
        c.out = false;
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
            0..=7 => Node,
            8..=45 => Unloader,
            46..=53 => Titanium,
            54 => Conveyor,
            55 => Armored,
            56..=68 => Sorter,
            69..=79 => InvertedSorter,
            80..=84 => Overflow,
            85..=88 => Underflow,
            89..=90 => Bridge,
            91..=96 => Phase,
            97 => Junction,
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
            c.out = !c.block.is_belt() && !matches!(c.block, Unloader | Node | Void) && rng.below(2) == 0;
        }
        c
    }
    fn change(&mut self, rng: &mut Rng) -> bool {
        let holes = self.holes();
        match rng.below(12) {
            0..=5 => {
                let i = holes[rng.below(holes.len())];
                self.cells[i] = match self.cells[i].inlet {
                    0 => self.role(i, rng),
                    n => self.port(i, n - 1, rng),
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
                    if self.outer(q).is_empty() { self.cells[q].out = false; }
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
                    _ => n.out = !n.out && !self.outer(i).is_empty() && c.inlet == 0 && !matches!(c.block, Block::Node | Block::Void),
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
                    self.slide(a, b, rng);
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
            if self.outer(i).is_empty() { c.out = false; }
            self.cells[i] = c;
        }
        true
    }

    /// The half and its mirror image, with the last column in common.
    fn pair(&self) -> Plan {
        let (w, h) = (2 * self.w - 1, self.h);
        let (mode, sides) = (Mode::Full, self.sides);
        let mut p = Plan { w, h, mode, sides, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize] };
        for y in 0..h {
            for x in 0..self.w {
                let c = self.cells[self.at(x, y)];
                let (i, j) = (p.at(x, y), p.at(w - 1 - x, y));
                p.cells[i] = c;
                if x < self.w - 1 {
                    p.cells[j] = Cell { rot: if c.rot % 2 == 0 && (c.block.is_belt() || c.hop > 0) { 2 - c.rot } else { c.rot }, ..c };
                }
            }
        }
        for &(x, y) in &self.ovens { p.put(p.ovens.len(), x, y); }
        for &(x, y) in &self.ovens { p.put(p.ovens.len(), w - 2 - x, y); }
        p
    }
    /// How many tiles break the rules of the mode's edges.
    fn faults(&self) -> usize {
        let mut n = 0;
        let what = |x: i32, y: i32| { let i = self.at(x, y); if self.map[i] >= 0 { Cell { block: Block::Smelter, ..EMPTY } } else { self.cells[i] } };
        if self.mode != Mode::Free {
            for y in 0..self.h {
                let c = what(0, y);
                let m = Cell { rot: if c.rot % 2 == 0 { 2 - c.rot } else { c.rot }, ..c };
                n += (self.mode != Mode::End && !inert(m, c)) as usize;
                if self.mode != Mode::Half {
                    let c = what(self.w - 1, y);
                    let m = Cell { rot: if c.rot % 2 == 0 { 2 - c.rot } else { c.rot }, ..c };
                    n += !inert(c, m) as usize;
                }
            }
        }
        if self.mode == Mode::Half {
            for y in 0..self.h {
                let c = what(self.w - 1, y);
                n += (c.block == Block::Smelter || (c.block.is_belt() || c.hop > 0) && c.rot % 2 == 0) as usize;
            }
            n += (0..self.cells.len()).filter(|&i| self.cells[i].inlet == 1 + COAL && i as i32 % self.w != self.w - 1).count();
        }
        n
    }

    fn print(&self) -> Option<Print> {
        let k = self.ovens.len();
        let mut p = Print { name: format!("{}x{} k={k}", self.w, self.h), want: 1.5 * k as f64, ..Print::default() };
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
                let item = c.inlet - 1;
                // All but the last inlet of an item are full.
                let need = k as f64 * if item == COAL { 1.5 } else { 3.0 };
                let before = p.inlets.iter().filter(|i| i.item == item).count() as f64 * 30.0;
                p.inlets.push(Inlet { item, x, y, from, rate: (need - before).min(30.0) });
            } else if c.block.is_belt() && outer.contains(&c.rot) {
                p.outlets.push(Outlet { x, y, side: c.rot });
            } else if c.out && !outer.is_empty() {
                p.outlets.push(Outlet { x, y, side: outer[0] });
            }
        }
        if nodes.is_empty() || p.outlets.is_empty() { return None; }
        for (n, links) in nodes.iter().zip(power(&p.tiles, &nodes)) {
            let mut t = Place::new(Block::Node, n.0, n.1, 0);
            t.links = Some(links);
            p.tiles.push(t);
        }
        p.nodes = vec![nodes[0]];
        Some(p)
    }
}

/// The links of each node. One link of every node stays free, for the grid or the next module.
fn power(tiles: &[Place], nodes: &[(i32, i32)]) -> Vec<Vec<(i32, i32)>> {
    let users: Vec<(i32, i32, i32)> = tiles.iter().filter(|t| t.block == Block::Smelter || t.block == Block::Phase && t.to.is_some()).map(|t| (t.x, t.y, t.block.size())).collect();
    let gap = |n: (i32, i32), u: (i32, i32, i32)| {
        let g = |c: i32, lo: i32| (2 * lo - 2 * c - 1).max(2 * c + 1 - 2 * (lo + u.2)).max(0);
        let (a, b) = (g(n.0, u.0), g(n.1, u.1));
        (a * a + b * b, a <= 1 && b <= 1 && (a == 0 || b == 0))
    };
    let near = |n: (i32, i32), u| { let g = gap(n, u); !g.1 && g.0 < 144 };
    let mut links = vec![vec![]; nodes.len()];
    // Which connected group every node and user is in; users come after the nodes.
    let mut group: Vec<usize> = (0..nodes.len() + users.len()).collect();
    fn join(group: &mut [usize], a: usize, b: usize) { let (a, b) = (group[a], group[b]); group.iter_mut().filter(|g| **g == b).for_each(|g| *g = a); }
    let mut done = vec![false; users.len()];
    for (i, &n) in nodes.iter().enumerate() {
        for (u, &user) in users.iter().enumerate() { if gap(n, user).1 { done[u] = true; join(&mut group, i, nodes.len() + u); } }
        for (j, &m) in nodes.iter().enumerate() { if gap(n, (m.0, m.1, 1)).1 { join(&mut group, i, j); } }
    }
    let mut left: Vec<usize> = (0..users.len()).filter(|&u| !done[u]).collect();
    left.sort_by_key(|&u| nodes.iter().filter(|&&n| near(n, users[u])).count());
    // Leave room to join the nodes to each other.
    let most = if nodes.len() > 1 { 8 } else { 9 };
    for pass in 0..2 {
        for &u in &left {
            if done[u] { continue; }
            let Some(i) = (0..nodes.len()).filter(|&i| near(nodes[i], users[u]) && links[i].len() < most + pass).min_by_key(|&i| links[i].len()) else { continue };
            links[i].push((users[u].0, users[u].1));
            done[u] = true;
            join(&mut group, i, nodes.len() + u);
        }
    }
    // A link between two nodes counts at both ends.
    let mut degree: Vec<usize> = links.iter().map(Vec::len).collect();
    for i in 0..nodes.len() {
        for j in 0..nodes.len() {
            if group[i] == group[j] || degree[i] >= 9 { continue; }
            if near(nodes[i], (nodes[j].0, nodes[j].1, 1)) && degree[j] < 9 {
                links[i].push(nodes[j]);
                (degree[i], degree[j]) = (degree[i] + 1, degree[j] + 1);
                join(&mut group, i, j);
            } else if let Some(u) = (0..users.len()).find(|&u| group[nodes.len() + u] == group[j] && near(nodes[i], users[u])) {
                links[i].push((users[u].0, users[u].1));
                degree[i] += 1;
                join(&mut group, i, j);
            }
        }
    }
    links
}

/// Factors on the coal and sand rates; what an inlet can't carry is cut off.
const SUPPLIES: [(f64, f64); 17] = [
    (1.0, 1.0), (1.02, 1.02), (30.0, 30.0), (3.0, 1.8), (1.0, 1.8), (3.0, 1.0), (1.5, 1.5), (1.01, 1.01), (1.05, 1.05), (1.1, 1.1), (1.2, 1.2),
    (1.02, 1.0), (1.0, 1.02), (1.1, 1.0), (1.0, 1.1), (30.0, 1.0), (1.0, 30.0),
];
/// A half's coal inlet is shared: it may get anything from its need to all of it.
const HALF: [(f64, f64); 5] = [(1.0, 1.0), (2.0, 1.0), (1.02, 1.0), (1.3, 1.0), (1.1, 1.0)];
fn supplies(mode: Mode) -> &'static [(f64, f64)] {
    match mode { Mode::Full => &SUPPLIES[..1], Mode::Half => &HALF, _ => &SUPPLIES }
}

/// The print with its rates multiplied, up to what the inlet block can carry.
fn supplied(p: &Print, (coal, sand): (f64, f64)) -> Print {
    let mut q = p.clone();
    for i in &mut q.inlets {
        let phase = p.tiles.iter().any(|t| (t.x, t.y) == (i.x, i.y) && t.block == Block::Phase);
        i.rate = (i.rate * if i.item == COAL { coal } else { sand }).min(if phase { 30.0 } else { 11.0 });
    }
    q
}

fn orders(p: &Print, supply: (f64, f64), via: Via) -> Option<Orders> {
    let o = Options { via, ..Options::default() };
    let q = supplied(p, supply);
    let (site, notes) = q.site(&o).ok()?;
    if !notes.is_empty() { return None; }
    Orders::new(&site, &o).ok()
}

/// 0.5 and more: smelters' worth of silicon missing, plus fines. Below: half the share of random neighbor
/// orders, counters and supplies in which some smelter pauses or something but silicon leaves. Stops early
/// when the result is sure to be above `limit`.
fn judge(p: &Plan, ticks: u64, limit: f64, salt: u64) -> f64 {
    let faults = p.faults() as f64 * 0.6;
    if faults > limit { return faults; }
    let limit = limit - faults;
    faults + run(p, ticks, limit, salt)
}
fn run(p: &Plan, ticks: u64, limit: f64, salt: u64) -> f64 {
    let k = p.ovens.len() as f64;
    let list = supplies(p.mode);
    let first = list.len().min(2);
    let Some(print) = p.print() else { return k + 3.0 };
    let mut sum = 0.0;
    let mut all = vec![];
    if p.mode == Mode::Half && std::env::var("PAIR").is_ok() {
        // Halves that run by themselves are judged on in pairs, at the one supply that a pair has.
        for (n, &s) in list[..first].iter().enumerate() {
            let Some(o) = orders(&print, s, Via::Direct) else { return k + 3.0 };
            let ovens: Vec<usize> = (0..print.tiles.len()).filter(|&b| print.tiles[b].block == Block::Smelter).collect();
            let mut w = o.sample(n as u64 * 7);
            for &b in &ovens { for i in [SAND, COAL] { w.put(b, i, 5); } }
            sum += short(w, ticks / 4, ticks, k, (limit - 0.5).max(0.0) * first as f64 + 0.5, &ovens) / first as f64;
            if sum > 1.5 || 0.5 + sum > limit { return 0.5 + sum * first as f64 / (n + 1) as f64; }
        }
        return if sum > 0.3 { 0.5 + sum } else { run(&p.pair(), ticks, limit, salt) };
    }
    for (n, &s) in list[..first].iter().enumerate() {
        let Some(o) = orders(&print, s, Via::Direct) else { return k + 3.0 };
        let mut w = o.sample(n as u64 * 7);
        // Half full from the start, to see what lasts sooner.
        let ovens: Vec<usize> = (0..print.tiles.len()).filter(|&b| print.tiles[b].block == Block::Smelter).collect();
        for &b in &ovens { for i in [SAND, COAL] { w.put(b, i, 5); } }
        sum += short(w, ticks / 4, ticks, k, (limit - 0.5).max(0.0) * first as f64 + 0.5, &ovens) / first as f64;
        if sum > 1.5 || 0.5 + sum > limit { return 0.5 + sum * first as f64 / (n + 1) as f64; }
        all.push(o);
    }
    if sum > 0.03 { return 0.5 + sum; }
    for &s in &list[first..] { all.extend(orders(&print, s, Via::Direct)); }
    // Belts that fall asleep, anywhere on the map, change the update order: try other ones too.
    for n in 0..all.len() as u64 { all.extend(orders(&print.reordered(Neighbors::Shuffled(salt * 100 + n)), list[n as usize], Via::Direct)); }
    let (mut bad, runs) = (0, 120);
    for n in 0..runs {
        let mut w = all[n % all.len()].sample(salt * 1000 + n as u64);
        // At exactly full supply nothing lost is made up for: allow 1 smelter tick in 2000 there.
        let fine = if p.mode == Mode::Full { loses(&mut w, 18_000, 26_000, k as u64 * 4) } else { steady(&mut w, 18_000, 24_000) };
        if !fine { bad += 1; }
        if 0.5 * bad as f64 / runs as f64 > limit { break; }
    }
    0.5 * bad as f64 / runs as f64
}
/// Whether at most `most` smelter ticks are lost after `settle`, and nothing but silicon leaves.
fn loses(w: &mut World, settle: u64, ticks: u64, most: u64) -> bool {
    for _ in 0..settle { w.tick(); }
    let a: u64 = w.idle().iter().sum();
    for n in settle..ticks {
        w.tick();
        if n % 500 == 0 && w.idle().iter().sum::<u64>() > a + most { return false; }
    }
    w.idle().iter().sum::<u64>() <= a + most && w.powered().iter().all(|&x| x) && w.delivered(SAND) + w.delivered(COAL) == 0
}
fn steady(w: &mut World, settle: u64, ticks: u64) -> bool {
    for _ in 0..settle { w.tick(); }
    let a: u64 = w.idle().iter().sum();
    for n in settle..ticks {
        w.tick();
        if n % 500 == 0 && w.idle().iter().sum::<u64>() > a { return false; }
    }
    w.idle().iter().sum::<u64>() == a && w.powered().iter().all(|&x| x) && w.delivered(SAND) + w.delivered(COAL) == 0
}
/// Smelters' worth of silicon missing between `from` and the end. Gives up halfway if that is far above `limit`.
fn short(mut w: World, from: u64, ticks: u64, k: f64, limit: f64, ovens: &[usize]) -> f64 {
    for _ in 0..from { w.tick(); }
    let a = w.crafts();
    let sent = w.delivered(SILICON);
    let mut cost = 0.0;
    for part in 1..=2 {
        let till = from + (ticks - from) * part / 2;
        while (w.now as u64) < till { w.tick(); }
        let most = (till - from) as f64 / 40.0;
        let made: Vec<f64> = w.crafts().iter().zip(&a).map(|(b, a)| ((b - a) as f64 / most).min(1.0)).collect();
        let out = ((w.delivered(SILICON) - sent) as f64 / most).min(k);
        // A smelter that got one of its two items, or can't get rid of its silicon, is closer than one without any.
        cost = made.iter().zip(ovens).map(|(m, &b)| (1.0 - m) * { let h = w.holds(b); if h[0] > 5 || h[1] > 5 || h[2] > 5 { 0.8 } else { 1.0 } }).sum();
        // what is made has to leave
        cost += 0.5 * (made.iter().sum::<f64>() - out - 0.04 * k / part as f64).max(0.0);
        let leak = w.delivered(SAND) + w.delivered(COAL);
        if leak > 0 { cost += 0.6 + (leak as f64 / w.now as f64 * 4.0).min(1.0); }
        if part == 1 && cost > 1.3 * limit + 0.6 { break; }
    }
    cost
}

/// Random neighbor orders and counters under every supply, straight in and through real belts, with the
/// game's Float timing. Pauses in the first 1000 seconds are fine, any later one is a failure.
fn test(p: &Print, mode: Mode, count: u64, seconds: u64) -> Result<(), String> {
    let mut lost = vec![];
    for &s in supplies(mode) {
        for via in [Via::Direct, Via::Belt] {
            let count = if via == Via::Belt { count.min(100) } else { count };
            let o: Vec<Orders> = (0..8).filter_map(|n| orders(&if n == 0 { p.clone() } else { p.reordered(Neighbors::Shuffled(n)) }, s, via)).collect();
            if o.len() < 8 { return Err("bad ports".into()); }
            let (next, bad) = (std::sync::atomic::AtomicU64::new(0), std::sync::atomic::AtomicU64::new(0));
            std::thread::scope(|t| for _ in 0..4 {
                t.spawn(|| loop {
                    let n = next.fetch_add(1, Ordering::Relaxed);
                    if n >= count || bad.load(Ordering::Relaxed) > 20 { break; }
                    let mut w = o[n as usize % 8].sample(77_000 + n);
                    let good = if mode == Mode::Full { loses(&mut w, 60_000, 60_000 + seconds * 60, p.smelters() as u64 * seconds * 60 / 5000) } else { steady(&mut w, 60_000, 60_000 + seconds * 60) };
                    if !good { bad.fetch_add(1, Ordering::Relaxed); }
                });
            });
            let bad = bad.load(Ordering::Relaxed);
            if bad > 0 { lost.push(format!("coal x{} sand x{} {via:?}: {bad} of {count}", s.0, s.1)); }
        }
    }
    if lost.is_empty() { Ok(()) } else { Err(lost.join("; ")) }
}

fn long(f: &str, p: &Print, count: u64, seconds: u64) {
    let o: Vec<Orders> = (0..8).filter_map(|n| orders(&if n == 0 { p.clone() } else { p.reordered(Neighbors::Shuffled(n)) }, (1.0, 1.0), Via::Direct)).collect();
    let next = std::sync::atomic::AtomicU64::new(0);
    let all = Mutex::new(vec![]);
    std::thread::scope(|t| for _ in 0..4 {
        t.spawn(|| loop {
            let n = next.fetch_add(1, Ordering::Relaxed);
            if n >= count { break; }
            let mut w = o[n as usize % 8].sample(5_000 + n);
            let mut lost = vec![0];
            for _ in 0..4 {
                for _ in 0..seconds * 15 { w.tick(); }
                lost.push(w.idle().iter().sum::<u64>());
            }
            let lost: Vec<u64> = lost.windows(2).map(|w| w[1] - w[0]).collect();
            let fed: u64 = w.fed().iter().sum();
            all.lock().unwrap().push((lost[3], lost, fed as f64 / seconds as f64, w.delivered(SAND) + w.delivered(COAL)));
        });
    });
    let mut all = all.into_inner().unwrap();
    all.sort_by_key(|a| a.0);
    let bad = all.iter().filter(|a| a.0 > 0).count();
    println!("{f}: {bad} of {count} still lose ticks in the last quarter of {seconds} s; middle and worst: {:?} {:?}", all[all.len() / 2], all[all.len() - 1]);
}

fn draw(p: &Print) -> String {
    let (w, h) = p.size();
    let mut g = vec![vec!["..".to_string(); w as usize]; h as usize];
    let (left, low) = (p.tiles.iter().map(|t| t.x).min().unwrap(), p.tiles.iter().map(|t| t.y).min().unwrap());
    for (n, t) in p.tiles.iter().enumerate() {
        let item = |i: Option<u8>| match i { Some(SAND) => 's', Some(COAL) => 'c', Some(SILICON) => 'i', _ => '0' };
        let arrow = ['>', '^', '<', 'v'];
        let inlet = p.inlets.iter().find(|i| (i.x, i.y) == (t.x, t.y)).map(|i| if i.item == COAL { 'C' } else { 'S' });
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
        for a in 0..t.block.size() { for b in 0..t.block.size() { g[(t.y - low + b) as usize][(t.x - left + a) as usize] = s.clone(); } }
    }
    g.iter().rev().map(|r| r.iter().map(|s| format!("{s:<4}")).collect::<String>() + "\n").collect()
}

/// The plan of a drawing as `draw` makes it: four characters a tile, top row first.
fn read(text: &str) -> Plan {
    let rows: Vec<Vec<char>> = text.lines().map(|l| format!("{l:<400}").chars().collect()).collect();
    let (w, h) = (text.lines().map(|l| l.trim_end().len().div_ceil(4)).max().unwrap() as i32, rows.len() as i32);
    let (mode, sides) = (Mode::Free, 10);
    let mut p = Plan { w, h, mode, sides, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize] };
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
            t.inlet = match c { 'S' => 1 + SAND, 'C' => 1 + COAL, _ => 0 };
            t.out = c == 'o' && !t.block.is_belt();
            p.cells[i] = t;
        }
    }
    p
}

fn search(mode: Mode, w: i32, h: i32, k: usize, sides: u8, seconds: u64, seed: u64, slow: u64, start: Option<Plan>) {
    let start = &start;
    let tag = format!("{mode:?}-k{k}-{w}x{h}-{seed}").to_lowercase();
    let stop = Instant::now() + Duration::from_secs(seconds);
    let best = Mutex::new(f64::INFINITY);
    let evals = std::sync::atomic::AtomicU64::new(0);
    let found = AtomicBool::new(false);
    std::fs::create_dir_all("out").unwrap();
    let threads = std::env::var("THREADS").ok().and_then(|s| s.parse().ok()).unwrap_or(4u64);
    std::thread::scope(|s| {
        for t in 0..threads {
            let (best, evals, found, tag) = (&best, &evals, &found, &tag);
            s.spawn(move || {
                let mut rng = Rng(0x9E3779B97F4A7C15u64.wrapping_mul(seed * 64 + t + 1) | 1);
                (0..20).for_each(|_| { rng.next(); });
                while Instant::now() < stop && !found.load(Ordering::Relaxed) {
                    let (mut p, hot) = match start {
                        None => (Plan::random(w, h, k, mode, sides, &mut rng), 0.35),
                        Some(p) => (p.clone(), 0.12),
                    };
                    let mut cost = judge(&p, 1100, 99.0, 1);
                    let (mut top, mut top_plan) = (cost, p.clone());
                    let steps = 6000 * k as u64 * slow;
                    let mut tests = 0;
                    for n in 0..steps {
                        if n % 16 == 0 && (Instant::now() > stop || found.load(Ordering::Relaxed)) { break; }
                        let heat = hot * (0.01f64 / hot).powf(n as f64 / steps as f64);
                        let mut q = p.clone();
                        if !q.change(&mut rng) { continue; }
                        let limit = cost - heat * rng.unit().max(1e-9).ln();
                        let c = judge(&q, 1100, limit, 1);
                        evals.fetch_add(1, Ordering::Relaxed);
                        if c <= limit {
                            (p, cost) = (q, c);
                            if cost < top { (top, top_plan) = (cost, p.clone()); }
                            if cost < 0.004 && tests < 60 && judge(&p, 1100, 0.0, 2 + n) == 0.0 {
                                tests += 1;
                                let whole = if mode == Mode::Half { p.pair() } else { p.clone() };
                                let print = whole.print().unwrap();
                                let ok = match judge(&whole, 3000, 0.02, 5) { c if c > 0.02 => Err(format!("pair costs {c:.3}")), _ => Ok(()) };
                                match ok.and_then(|_| test(&print, whole.mode, 40, 1000)).and_then(|_| test(&print, whole.mode, 400, 500)) {
                                    Ok(()) => {
                                        let f = format!("out/{tag}-{t}");
                                        std::fs::write(format!("{f}.json"), print.json()).unwrap();
                                        std::fs::write(format!("{f}.txt"), draw(&p.print().unwrap())).unwrap();
                                        println!("FOUND {f} cost {}\n{}", print.cost(), draw(&print));
                                        found.store(true, Ordering::Relaxed);
                                        break;
                                    }
                                    Err(e) => println!("near miss: {}", &e[..e.len().min(300)]),
                                }
                            }
                        }
                    }
                    let mut b = best.lock().unwrap();
                    if top < *b {
                        *b = top;
                        if let Some(p) = top_plan.print() { std::fs::write(format!("out/best-{tag}.txt"), draw(&p)).unwrap(); }
                        println!("cost {top:.3} faults {}\n{}", top_plan.faults(), top_plan.print().map(|p| draw(&p)).unwrap_or_default());
                    }
                }
            });
        }
    });
    println!("{tag}: {} evaluations, best {:.3}, found {}", evals.load(Ordering::Relaxed), best.lock().unwrap(), found.load(Ordering::Relaxed));
}

fn mode(s: &str) -> Mode {
    match s { "half" => Mode::Half, "full" => Mode::Full, "end" => Mode::End, _ => Mode::Free }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let n = |i: usize| a.get(i).and_then(|s| s.parse::<u64>().ok()).expect("a number is missing");
    let print = |f: &String| Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
    match a.first().map(String::as_str) {
        Some("search") => {
            let sides = a[5].chars().map(|c| 1u8 << "enws".find(c).unwrap()).sum();
            let start = a.get(9).map(|f| Plan { mode: mode(&a[1]), sides, ..read(&std::fs::read_to_string(f).unwrap()) });
            search(mode(&a[1]), n(2) as i32, n(3) as i32, n(4) as usize, sides, n(6), n(7), n(8), start);
        }
        Some("make") => {
            let p = family::make(n(1) as usize).unwrap();
            println!("{}", if a.get(2).is_some() { draw(&p) } else { p.json() });
        }
        Some("read") => println!("{}", read(&std::fs::read_to_string(&a[1]).unwrap()).print().unwrap().json()),
        Some("pair") => println!("{}", read(&std::fs::read_to_string(&a[1]).unwrap()).pair().print().unwrap().json()),
        Some("test") => for f in &a[4..] { println!("{f}: {:?}", test(&print(f), mode(&a[1]), n(2), n(3))); },
        Some("long") => for f in &a[3..] { long(f, &print(f), n(1), n(2)); },
        Some("show") => for f in &a[1..] { println!("{f}\n{}", draw(&print(f))); },
        _ => println!("see the top of src/main.rs"),
    }
}
