//! Looks for dense prints with one coal inlet (up to 20 smelters) and ceil(k/10) sand inlets, by
//! simulated annealing with explore/sim2 as the judge.
//!   dense search W H K SECONDS [SEED] [SLOWER]   prints that run are written to out/
//!   dense grow SECONDS SEED SLOWER FILE...            the same, starting from prints side by side
//!   dense extend SECONDS SEED SLOWER DW DK FILE...    from prints side by side with DW columns and DK smelters more
//!   dense test ORDERS SECONDS FILE...                 random neighbor orders under every supply
//!   dense why COAL SAND ORDERS SECONDS FILE...        what the orders that keep pausing have in common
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
    /// Edge tiles that are not belts: silicon may leave here.
    out: bool,
    /// 1 + item for an inlet
    inlet: u8,
}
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

#[derive(Clone)]
struct Plan {
    w: i32,
    h: i32,
    /// Lower left tiles.
    ovens: Vec<(i32, i32)>,
    /// -1 hole, else the smelter.
    map: Vec<i16>,
    cells: Vec<Cell>,
    /// While two prints grow together: what the coal inlets beyond the allowed number still bring, as a share
    /// of an even split. The search takes it down to 0 and then removes them.
    spare: f64,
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
    fn random(w: i32, h: i32, k: usize, sands: usize, rng: &mut Rng) -> Plan {
        loop {
            let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], spare: 0.0 };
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

    /// Prints side by side, every second one turned by 180 degrees; coal inlets beyond the first of
    /// every 20 smelters become plain tiles.
    fn join(prints: &[Print]) -> Plan {
        // JOIN: turn (default), flip (mirrored), and the same with a leading s: one above the other, drawn sideways
        let how = std::env::var("JOIN").unwrap_or("turn".into());
        let (side, how) = (how.starts_with('s'), how.trim_start_matches('s').to_string());
        let size = |p: &Print| if side { (p.size().1, p.size().0) } else { p.size() };
        // ROW=n: n empty rows on top
        let more: i32 = std::env::var("ROW").ok().and_then(|x| x.parse().ok()).unwrap_or(0);
        let h = size(&prints[0]).1;
        let w = prints.iter().map(|p| size(p).0).sum();
        let mut plan = Plan { w, h: h + more, ovens: vec![], map: vec![-1; (w * (h + more)) as usize], cells: vec![EMPTY; (w * (h + more)) as usize], spare: 0.0 };
        let mut left = 0;
        let k: usize = prints.iter().map(|p| p.smelters()).sum();
        let mut coals = k.div_ceil(20);
        if std::env::var("DRAIN").is_ok() && prints.len() > coals {
            coals = prints.len();
            plan.spare = 1.0;
        }
        for (n, p) in prints.iter().enumerate() {
            let turn = n % 2 == 1;
            let wide = size(p).0;
            let spot = |x: i32, y: i32, s: i32| {
                let (x, y) = if side { (y, x) } else { (x, y) };
                if !turn { (left + x, y) } else if how == "flip" { (left + wide - x - s, y) } else { (left + wide - x - s, h - y - s) }
            };
            for t in &p.tiles {
                let (x, y) = spot(t.x, t.y, t.block.size());
                if t.block == Block::Smelter {
                    plan.put(plan.ovens.len(), x, y);
                    continue;
                }
                let r = |d: usize| {
                    let d = if side { d ^ 1 } else { d };
                    if turn && (how != "flip" || d % 2 == 0) { (d + 2) % 4 } else { d }
                };
                let mut c = Cell { block: t.block, rot: r(t.rot), item: t.item.unwrap_or(NO_ITEM), ..EMPTY };
                if let Some((u, v)) = t.to {
                    let (dx, dy) = (u - t.x, v - t.y);
                    c.rot = r(if dx > 0 { 0 } else if dy > 0 { 1 } else if dx < 0 { 2 } else { 3 });
                    c.hop = dx.abs() + dy.abs();
                }
                if let Some(i) = p.inlets.iter().find(|i| (i.x, i.y) == (t.x, t.y)) {
                    if i.item == SAND { c.inlet = 1 + SAND } else if coals > 0 { c.inlet = 1 + COAL; coals -= 1; }
                }
                c.out = !t.block.is_belt() && p.outlets.iter().any(|o| (o.x, o.y) == (t.x, t.y));
                let i = plan.at(x, y);
                plan.cells[i] = c;
            }
            left += wide;
        }
        // with empty rows on top, what was at the top edge moves up: an inlet drops into a gate, an outlet gets belts
        for x in 0..w {
            let i = plan.at(x, h - 1);
            if more == 0 || plan.map[i] >= 0 { continue; }
            let c = plan.cells[i];
            if c.inlet > 0 {
                let top = plan.at(x, h);
                plan.cells[top] = Cell { block: Block::Phase, inlet: c.inlet, ..EMPTY };
                plan.cells[i] = Cell { block: Block::Overflow, ..EMPTY };
            } else if c.out || c.block.is_belt() && c.rot == 1 {
                plan.cells[i].out = false;
                for y in h..h + more {
                    let j = plan.at(x, y);
                    plan.cells[j] = Cell { block: Block::Titanium, rot: 1, ..EMPTY };
                }
            }
        }
        plan
    }

    /// Inserts `dw` columns at a random place that cuts no smelter (or at an end) and puts `dk` smelters there.
    fn extend(&self, dw: i32, dk: usize, rng: &mut Rng) -> Plan {
        loop {
            let at = rng.below(self.w as usize + 1) as i32;
            if self.ovens.iter().any(|o| o.0 == at - 1) && rng.below(8) > 0 { continue; }
            let w = self.w + dw;
            let mut p = Plan { w, h: self.h, ovens: vec![], map: vec![-1; (w * self.h) as usize], cells: vec![EMPTY; (w * self.h) as usize], spare: 0.0 };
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
            for (item, per) in [(COAL, 20), (SAND, 10)] {
                while p.cells.iter().filter(|c| c.inlet == 1 + item).count() < k.div_ceil(per) {
                    let edge: Vec<usize> = p.holes().into_iter().filter(|&i| !p.outer(i).is_empty() && p.cells[i].inlet == 0).collect();
                    if edge.is_empty() { break; }
                    let i = edge[rng.below(edge.len())];
                    p.cells[i] = p.port(i, item, rng);
                }
            }
            for i in p.holes() {
                if p.outer(i).is_empty() { p.cells[i].out = false; }
                // small prints may have had another block as their inlet
                if p.cells[i].inlet > 0 && p.cells[i].block != Block::Phase { p.cells[i] = p.port(i, p.cells[i].inlet - 1, rng); }
            }
            return p;
        }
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
                let need = k as f64 * if item == COAL { 1.5 } else { 3.0 };
                let sands = (k as f64 / if item == SAND { 10.0 } else { 20.0 }).ceil();
                let mut rate = need / sands;
                if item == COAL && self.spare > 0.0 {
                    let all = self.cells.iter().filter(|c| c.inlet == 1 + COAL).count() as f64;
                    let late = p.inlets.iter().filter(|i| i.item == COAL).count() as f64 >= sands;
                    rate = if late { need / all * self.spare } else { (need - need / all * self.spare * (all - sands)) / sands };
                }
                p.inlets.push(Inlet { item, x, y, from, rate });
            } else if c.block.is_belt() && outer.contains(&c.rot) {
                p.outlets.push(Outlet { x, y, side: c.rot });
            } else if c.out && !outer.is_empty() {
                // a corner block may need both sides: a sorter turns what doesn't match
                p.outlets.extend(outer.iter().map(|&side| Outlet { x, y, side }));
            }
        }
        if nodes.is_empty() || p.outlets.is_empty() { return None; }
        // power: nodes in reach of each other form a tree, one of each group hangs on the grid, and a matching gives every
        // user that touches no node one of the free links
        let users: Vec<(i32, i32, i32)> = p.tiles.iter().filter(|t| t.block == Block::Smelter || t.block == Block::Phase && t.to.is_some()).map(|t| (t.x, t.y, t.block.size())).collect();
        let gap = |n: (i32, i32), u: (i32, i32, i32)| {
            let g = |c: i32, lo: i32| (2 * lo - 2 * c - 1).max(2 * c + 1 - 2 * (lo + u.2)).max(0);
            let (a, b) = (g(n.0, u.0), g(n.1, u.1));
            (a * a + b * b, a <= 1 && b <= 1 && (a == 0 || b == 0))
        };
        let mut links = vec![vec![]; nodes.len()];
        let mut room = vec![10usize; nodes.len()];
        let mut served = vec![false; users.len()];
        room[0] -= 1;
        let (mut tree, mut roots) = (vec![0], vec![0]);
        loop {
            let next = tree.iter().flat_map(|&a| (0..nodes.len()).map(move |b| (a, b))).filter(|&(a, b)| !tree.contains(&b) && room[a] > 0)
                .map(|(a, b)| (gap(nodes[a], (nodes[b].0, nodes[b].1, 1)).0, a, b)).filter(|x| x.0 < 144).min();
            let Some((_, a, b)) = next else {
                // two nodes that link the same user share its power
                let near = |n: usize, u: usize| { let g = gap(nodes[n], users[u]); g.1 || g.0 < 144 && room[n] > 0 };
                let via = tree.iter().flat_map(|&a| (0..nodes.len()).map(move |b| (a, b))).filter(|x| !tree.contains(&x.1))
                    .find_map(|(a, b)| (0..users.len()).filter(|&u| near(a, u) && near(b, u)).map(|u| (a, b, u)).next());
                if let Some((a, b, u)) = via {
                    for n in [a, b] {
                        if !gap(nodes[n], users[u]).1 && !links[n].contains(&(users[u].0, users[u].1)) {
                            links[n].push((users[u].0, users[u].1));
                            room[n] -= 1;
                        }
                    }
                    served[u] = true;
                    tree.push(b);
                    continue;
                }
                // too far from the others: this node hangs on the grid itself
                let Some(b) = (0..nodes.len()).find(|b| !tree.contains(b)) else { break };
                room[b] -= 1;
                tree.push(b);
                roots.push(b);
                continue;
            };
            links[a].push(nodes[b]);
            room[a] -= 1;
            room[b] -= 1;
            tree.push(b);
        }
        let mut owner = vec![usize::MAX; users.len()];
        let mut load = vec![vec![]; nodes.len()];
        for u in 0..users.len() {
            if served[u] || tree.iter().any(|&n| gap(nodes[n], users[u]).1) { continue; }
            // breadth first: u to a node with room, or through a user that can move to another node
            let mut from = vec![usize::MAX; nodes.len()];
            let mut queue = std::collections::VecDeque::from([u]);
            let mut end = None;
            'find: while let Some(v) = queue.pop_front() {
                for &n in &tree {
                    if from[n] != usize::MAX || gap(nodes[n], users[v]).0 >= 144 { continue; }
                    from[n] = v;
                    if load[n].len() < room[n] { end = Some(n); break 'find; }
                    queue.extend(&load[n]);
                }
            }
            while let Some(n) = end {
                let v = from[n];
                let old = owner[v];
                load[n].push(v);
                owner[v] = n;
                end = if old == usize::MAX { None } else { load[old].retain(|&x| x != v); Some(old) };
            }
        }
        for (n, &(x, y)) in nodes.iter().enumerate() {
            links[n].extend(load[n].iter().map(|&u| (users[u].0, users[u].1)));
            let mut t = Place::new(Block::Node, x, y, 0);
            t.links = Some(links[n].clone());
            p.tiles.push(t);
        }
        p.nodes = roots.iter().map(|&n| nodes[n]).collect();
        Some(p)
    }
}

const SUPPLIES: [(f64, f64); 5] = [(1.0, 1.0), (3.0, 1.8), (1.0, 1.8), (3.0, 1.0), (1.5, 1.5)];

/// The print with its rates multiplied, up to what the inlet block can carry.
fn supplied(p: &Print, (coal, sand): (f64, f64)) -> Print {
    let mut q = p.clone();
    for i in &mut q.inlets {
        let cap = if i.rate > 11.0 { 30.0 } else { 11.0 };
        i.rate = (i.rate * if i.item == COAL { coal } else { sand }).min(cap);
    }
    q
}

fn orders(p: &Print, supply: (f64, f64), via: Via) -> Option<Orders> {
    let o = Options { via, ..Options::default() };
    let q = supplied(p, supply);
    let (site, notes) = q.site(&o).ok()?;
    // a feeder beside an outlet sink is noted, but what leaks there is measured, so that alone is no reason
    if notes.iter().any(|n| !n.contains("also delivers into the outlet sink")) { return None; }
    Orders::new(&site, &o).ok()
}

/// 0.5 and more: smelters' worth of silicon missing, plus fines. Below: half the share of random neighbor
/// orders, counters and supplies in which some smelter pauses or something but silicon leaves. Stops early
/// when the result is sure to be above `limit`.
/// Orders (supply, seed) that made an earlier candidate of this search fail, newest last. Rare failures are
/// missed by a small sample, so every later candidate has to pass these as well.
static HARD: Mutex<Vec<(usize, u64)>> = Mutex::new(vec![]);

fn judge(p: &Plan, ticks: u64, limit: f64, salt: u64) -> f64 {
    let k = p.ovens.len() as f64;
    let Some(print) = p.print() else { return k + 3.0 };
    if p.spare > 0.0 {
        let mut sum = 0.0;
        for n in 0..1 {
            // always by phase link: a belt, as sim2 has it up to 11/s, can't feed an end
            let Some(o) = orders(&print, (1.0, 1.0), Via::Belt) else { return k + 3.0 };
            sum += short(o.sample(n * 7), 2 * ticks, k);
            if 0.5 + sum > limit { break; }
        }
        return 0.5 + sum;
    }
    let mut sum = 0.0;
    let mut all = vec![];
    for (n, &s) in SUPPLIES[..2].iter().enumerate() {
        let Some(o) = orders(&print, s, Via::Direct) else { return k + 3.0 };
        sum += short(o.sample(n as u64 * 7), ticks, k) / 2.0;
        if sum > 1.5 || 0.5 + sum > limit { return 0.5 + sum * 2.0 / (n + 1) as f64; }
        all.push(o);
    }
    if sum > 0.03 { return 0.5 + sum; }
    for &s in &SUPPLIES[2..] { all.extend(orders(&print, s, Via::Direct)); }
    let hard: Vec<(usize, u64)> = HARD.lock().unwrap().iter().rev().take(60).copied().collect();
    let (mut bad, runs) = (0, 120 + hard.len());
    for n in 0..runs {
        let mut w = match hard.get(n) {
            Some(&(s, seed)) => all[s].sample(seed),
            None => all[n % all.len()].sample(salt * 1000 + n as u64),
        };
        if !steady(&mut w, 18_000, 24_000) { bad += 1; }
        if 0.5 * bad as f64 / runs as f64 > limit { break; }
    }
    0.5 * bad as f64 / runs as f64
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
fn short(mut w: World, ticks: u64, k: f64) -> f64 {
    let half = ticks / 2;
    for _ in 0..half { w.tick(); }
    let a = w.crafts();
    let sent = w.delivered(SILICON);
    if a.iter().sum::<u64>() == 0 { return k + 1.0; }
    for _ in half..ticks { w.tick(); }
    let most = (ticks - half) as f64 / 40.0;
    let made: Vec<f64> = w.crafts().iter().zip(&a).map(|(b, a)| ((b - a) as f64 / most).min(1.0)).collect();
    let out = ((w.delivered(SILICON) - sent) as f64 / most).min(k);
    let mut cost = 0.0;
    for m in &made { cost += 1.0 - m; }
    // what is made has to leave
    cost += 0.5 * (made.iter().sum::<f64>() - out - 0.02 * k).max(0.0);
    let leak = w.delivered(SAND) + w.delivered(COAL);
    if leak > 0 { cost += 0.6 + (leak as f64 / ticks as f64 * 4.0).min(1.0); }
    cost
}

/// Random neighbor orders and counters under every supply, straight in and through real belts, with the
/// game's Float timing. Pauses in the first 1000 seconds are fine, any later one is a failure.
fn test(p: &Print, count: u64, seconds: u64) -> Result<(), String> {
    let mut lost = vec![];
    for (at, s) in SUPPLIES.into_iter().enumerate() {
        for via in [Via::Direct, Via::Belt] {
            let count = if via == Via::Belt { count.min(100) } else { count };
            let o = orders(p, s, via).ok_or("bad ports")?;
            let (next, bad) = (std::sync::atomic::AtomicU64::new(0), std::sync::atomic::AtomicU64::new(0));
            std::thread::scope(|t| for _ in 0..4 {
                t.spawn(|| loop {
                    let n = next.fetch_add(1, Ordering::Relaxed);
                    if n >= count || bad.load(Ordering::Relaxed) > 20 { break; }
                    if !steady(&mut o.sample(77_000 + n), 60_000, 60_000 + seconds * 60) {
                        bad.fetch_add(1, Ordering::Relaxed);
                        if via == Via::Direct { HARD.lock().unwrap().push((at, 77_000 + n)); }
                    }
                });
            });
            let bad = bad.load(Ordering::Relaxed);
            if bad > 0 { lost.push(format!("coal x{} sand x{} {via:?}: {bad} of {count}", s.0, s.1)); }
        }
    }
    if lost.is_empty() { Ok(()) } else { Err(lost.join("; ")) }
}

/// Which random orders keep pausing under one supply, which smelters starve then, and which orders of two
/// neighbors go with it most.
fn why(p: &Print, supply: (f64, f64), count: u64, seconds: u64) {
    let o = orders(p, supply, Via::Direct).unwrap();
    let next = std::sync::atomic::AtomicU64::new(0);
    let runs = Mutex::new(vec![]);
    std::thread::scope(|t| for _ in 0..4 {
        t.spawn(|| loop {
            let n = next.fetch_add(1, Ordering::Relaxed);
            if n >= count { break; }
            let mut w = o.sample(n);
            for _ in 0..60_000 { w.tick(); }
            let a = w.idle();
            for _ in 0..seconds * 60 { w.tick(); }
            let lost: Vec<u64> = w.idle().iter().zip(&a).map(|(b, a)| b - a).collect();
            runs.lock().unwrap().push((n, lost, w.neighbors().to_vec(), w));
        });
    });
    let runs = runs.into_inner().unwrap();
    let bad: Vec<_> = runs.iter().filter(|r| r.1.iter().sum::<u64>() > 0).collect();
    println!("coal x{} sand x{}: {} of {count} orders keep pausing", supply.0, supply.1, bad.len());
    for r in bad.iter().take(8) {
        println!("  order {}: ticks lost by each smelter in {seconds} s {:?}", r.0, r.1);
    }
    if bad.is_empty() { return; }
    let name = |b: usize| match p.tiles.get(b) { Some(t) => format!("{:?}({},{})", t.block, t.x, t.y), None => format!("outside{b}") };
    if let Some(r) = bad.first() {
        for b in 0..r.2.len().min(p.tiles.len()) { println!("  order {}: {} holds {:?}", r.0, name(b), r.3.holds(b)); }
    }
    let mut pairs = vec![];
    for b in 0..runs[0].2.len() {
        let near = &runs[0].2[b];
        for &x in near { for &y in near { if x < y {
            let first = |r: &Vec<Vec<usize>>| r[b].iter().position(|&n| n == x) < r[b].iter().position(|&n| n == y);
            let all = runs.iter().filter(|r| first(&r.2)).count();
            let hit = bad.iter().filter(|r| first(&r.2)).count();
            let share = hit as f64 / bad.len() as f64 - all as f64 / runs.len() as f64;
            pairs.push((share.abs(), format!("{}: {} before {} in {hit} of {} bad and {all} of all", name(b), name(x), name(y), bad.len())));
        } } }
    }
    pairs.sort_by(|a, b| b.0.total_cmp(&a.0));
    for x in pairs.iter().take(8) { println!("  {}", x.1); }
}

fn draw(p: &Print) -> String {
    let (w, h) = p.size();
    let mut g = vec![vec!["..".to_string(); w as usize]; h as usize];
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
        for a in 0..t.block.size() { for b in 0..t.block.size() { g[(t.y + b) as usize][(t.x + a) as usize] = s.clone(); } }
    }
    g.iter().rev().map(|r| r.iter().map(|s| format!("{s:<4}")).collect::<String>() + "\n").collect()
}

/// The plan of a drawing as `draw` makes it: four characters a tile, top row first.
fn read(text: &str) -> Plan {
    let rows: Vec<Vec<char>> = text.lines().map(|l| format!("{l:<400}").chars().collect()).collect();
    let (w, h) = (text.lines().map(|l| l.trim_end().len().div_ceil(4)).max().unwrap() as i32, rows.len() as i32);
    let mut p = Plan { w, h, ovens: vec![], map: vec![-1; (w * h) as usize], cells: vec![EMPTY; (w * h) as usize], spare: 0.0 };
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

fn search(w: i32, h: i32, k: usize, seconds: u64, seed: u64, slow: u64, start: Option<(Plan, i32, usize)>) {
    let start = &start;
    if (((w / 2) * (h / 2)) as usize) < k { return println!("{w}x{h} can't hold {k} smelters"); }
    let stop = Instant::now() + Duration::from_secs(seconds);
    let best = Mutex::new(f64::INFINITY);
    let lowest = Mutex::new(1.0f64);
    let evals = std::sync::atomic::AtomicU64::new(0);
    let found = AtomicBool::new(false);
    std::thread::scope(|s| {
        for t in 0..4u64 {
            let (best, evals, found, lowest) = (&best, &evals, &found, &lowest);
            s.spawn(move || {
                let mut rng = Rng(0x9E3779B97F4A7C15u64.wrapping_mul(seed * 64 + t + 1) | 1);
                (0..20).for_each(|_| { rng.next(); });
                let sands = k.div_ceil(10);
                while Instant::now() < stop && !found.load(Ordering::Relaxed) {
                    let (mut p, hot) = match start {
                        None => (Plan::random(w, h, k, sands, &mut rng), 0.35),
                        Some((p, 0, 0)) => (p.clone(), if p.spare > 0.0 { 0.05 } else { 0.12 }),
                        Some((p, dw, dk)) => (p.extend(*dw, *dk, &mut rng), 0.2),
                    };
                    let mut cost = judge(&p, 1600, 99.0, 1);
                    let (mut top, mut top_plan) = (cost, p.clone());
                    let steps = 6000 * k as u64 * slow;
                    for n in 0..steps {
                        if n % 16 == 0 && (Instant::now() > stop || found.load(Ordering::Relaxed)) { break; }
                        let heat = hot * (0.01f64 / hot).powf(n as f64 / steps as f64);
                        if p.spare > 0.0 && n % 8 == 0 && cost < 0.5 + 0.02 * k as f64 {
                            let before = p.clone();
                            let step = 0.01 + 0.04 * rng.unit();
                            p.spare = if p.spare > step { p.spare - step } else { 0.0 };
                            if p.spare == 0.0 {
                                let mut left = k.div_ceil(20);
                                for c in p.cells.iter_mut().filter(|c| c.inlet == 1 + COAL) {
                                    if left > 0 { left -= 1; } else { c.inlet = 0; }
                                }
                            }
                            let c = judge(&p, 1600, 99.0, 1);
                            // too big a step for this candidate: keep it as it was and look on
                            if c > cost + 1.0 { p = before; } else { cost = c; }
                            (top, top_plan) = (cost, p.clone());
                            if p.spare < *lowest.lock().unwrap() {
                                *lowest.lock().unwrap() = p.spare;
                                println!("spare {:.2} cost {cost:.3} after {n}", p.spare);
                                if let Some(x) = p.print() {
                                    std::fs::create_dir_all("out").unwrap();
                                    std::fs::write(format!("out/drain-k{k}-{w}x{h}-{seed}.json"), x.json()).unwrap();
                                }
                            }
                        }
                        let mut q = p.clone();
                        if !q.change(&mut rng) { continue; }
                        let limit = cost - heat * rng.unit().max(1e-9).ln();
                        let c = judge(&q, 1600, limit, 1);
                        evals.fetch_add(1, Ordering::Relaxed);
                        if c <= limit {
                            (p, cost) = (q, c);
                            if cost < top { (top, top_plan) = (cost, p.clone()); }
                            if cost < 0.004 && judge(&p, 1600, 0.0, 2 + n) == 0.0 {
                                let print = p.print().unwrap();
                                match test(&print, 60, 1000).and_then(|_| test(&print, 400, 500)) {
                                    Ok(()) => {
                                        std::fs::create_dir_all("out").unwrap();
                                        let f = format!("out/r{k}-{w}x{h}-{seed}-{t}.json");
                                        std::fs::write(&f, print.json()).unwrap();
                                        println!("FOUND {f}\n{}", draw(&print));
                                        found.store(true, Ordering::Relaxed);
                                        break;
                                    }
                                    Err(e) => {
                                        println!("near miss: {}", &e[..e.len().min(300)]);
                                        cost = judge(&p, 1600, 99.0, 1);
                                        (top, top_plan) = (cost, p.clone());
                                    }
                                }
                            }
                        }
                    }
                    let mut b = best.lock().unwrap();
                    if top_plan.spare == 0.0 && top < *b {
                        *b = top;
                        {
                            if let Some(p) = top_plan.print() {
                                std::fs::create_dir_all("out").unwrap();
                                std::fs::write(format!("out/best-k{k}-{w}x{h}-{seed}.json"), p.json()).unwrap();
                            }
                        }
                        println!("cost {top:.3}\n{}", top_plan.print().map(|p| draw(&p)).unwrap_or_default());
                    }
                }
            });
        }
    });
    println!("{w}x{h} k={k}: {} evaluations, best {:.3}, found {}", evals.load(Ordering::Relaxed), best.lock().unwrap(), found.load(Ordering::Relaxed));
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let n = |i: usize| a.get(i).and_then(|s| s.parse::<u64>().ok());
    match a.first().map(String::as_str) {
        Some("search") => search(n(1).unwrap() as i32, n(2).unwrap() as i32, n(3).unwrap() as usize, n(4).unwrap_or(60), n(5).unwrap_or(1), n(6).unwrap_or(1), None),
        Some("grow") => {
            let ps: Vec<Print> = a[4..].iter().map(|f| Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap()).collect();
            let p = Plan::join(&ps);
            println!("start {:.3}\n{}", judge(&p, 1600, 99.0, 1), p.print().map(|p| draw(&p)).unwrap_or_default());
            std::fs::write("out/start.json", p.print().map(|q| q.json()).unwrap_or_default()).unwrap();
            search(p.w, p.h, p.ovens.len(), n(1).unwrap(), n(2).unwrap(), n(3).unwrap(), Some((p, 0, 0)));
        }
        Some("extend") => {
            let ps: Vec<Print> = a[6..].iter().map(|f| Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap()).collect();
            let (p, dw, dk) = (Plan::join(&ps), n(4).unwrap() as i32, n(5).unwrap() as usize);
            search(p.w + dw, p.h, p.ovens.len() + dk, n(1).unwrap(), n(2).unwrap(), n(3).unwrap(), Some((p, dw, dk)));
        }
        Some("read") => {
            let p = read(&std::fs::read_to_string(&a[1]).unwrap());
            println!("{}", p.print().unwrap().json());
        }
        Some("why") => {
            let num = |i: usize| a[i].parse::<f64>().unwrap();
            for f in &a[5..] { why(&Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap(), (num(1), num(2)), num(3) as u64, num(4) as u64); }
        }
        Some("test") => for f in &a[3..] {
            let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
            println!("{f}: {:?}", test(&p, n(1).unwrap(), n(2).unwrap()));
        },
        Some("show") => for f in &a[1..] { println!("{f}\n{}", draw(&Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap())); },
        _ => println!("see the top of src/main.rs"),
    }
}
