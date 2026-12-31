//! anneal W H SMELTERS ASK SYM UNLOADERS SECONDS SEED OUTDIR
//! Looks for a W x H print with SMELTERS smelters that makes ASK silicon a second with one coal and one sand inlet
//! (phase conveyors without a link of their own, or titanium belts and gates at 11 a second or less), under the law's outlets.
//! SYM: none, row (mirrored top to bottom), col (left to right), turn (by half a turn). Ports and nodes needn't be mirrored.
//! UNLOADERS: the most that may stand in the print. Simulated annealing with restarts on every core; what passes the
//! runs of `judge` is written to OUTDIR for `sim2 adversary`.
use sim2::print::{Inlet, Outlet, Print};
use sim2::*;
mod traps;
use std::collections::HashSet;
use std::sync::Mutex;
use std::time::{Duration, Instant};

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
struct Cell {
    block: Block, // Node stands for empty
    rot: usize,
    item: Option<u8>,
    /// Link: direction and distance; 0 is none.
    to: (usize, i32),
    out: bool,
}
const EMPTY: Cell = Cell { block: Block::Void, rot: 0, item: None, to: (0, 0), out: false };

#[derive(Clone, Copy, PartialEq, Eq)]
enum Sym { None, Row, Col, Turn }

#[derive(Clone)]
struct Gene {
    /// One smelter of each pair, or of itself if it is its own image.
    smelters: Vec<(i32, i32)>,
    cells: Vec<Cell>,
    ports: [(i32, i32, usize); 2],
    nodes: Vec<(i32, i32)>,
}

struct Task { belts: bool, beams: bool, mid: Vec<char>, w: i32, h: i32, k: usize, ask: f64, sym: Sym, unloaders: usize, nodes: usize }

struct Dice(u64);
impl Dice {
    fn below(&mut self, n: usize) -> usize {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        ((z ^ (z >> 31)) % n as u64) as usize
    }
    fn unit(&mut self) -> f64 { self.below(1 << 30) as f64 / (1u64 << 30) as f64 }
}

impl Task {
    /// The image of a square block with its corner at x, y.
    fn image(&self, x: i32, y: i32, size: i32) -> (i32, i32) {
        match self.sym {
            Sym::None => (x, y),
            Sym::Row => (x, self.h - y - size),
            Sym::Col => (self.w - x - size, y),
            Sym::Turn => (self.w - x - size, self.h - y - size),
        }
    }
    fn turn(&self, d: usize) -> usize {
        match self.sym {
            Sym::None => d,
            Sym::Row => [0, 3, 2, 1][d],
            Sym::Col => [2, 1, 0, 3][d],
            Sym::Turn => (d + 2) % 4,
        }
    }
    fn all(&self, s: &[(i32, i32)]) -> Vec<(i32, i32)> {
        let mut v = vec![];
        for &(x, y) in s {
            v.push((x, y));
            let i = self.image(x, y, 2);
            if i != (x, y) { v.push(i); }
        }
        v
    }
    /// Which tiles smelters cover, if none overlap.
    fn cover(&self, s: &[(i32, i32)]) -> Option<Vec<bool>> {
        let mut c = vec![false; (self.w * self.h) as usize];
        for (x, y) in self.all(s) {
            if x < 0 || y < 0 || x + 2 > self.w || y + 2 > self.h { return None; }
            for (u, v) in [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)] {
                let i = (v * self.w + u) as usize;
                if c[i] || v == self.h / 2 && self.mid.get(u as usize).map_or(false, |m| *m != '?') { return None; }
                c[i] = true;
            }
        }
        Some(c)
    }
    /// Room for two ports and an outlet at the edge.
    fn open(&self, s: &[(i32, i32)]) -> bool {
        self.cover(s).map_or(false, |c| {
            let edge = |i: usize| { let (x, y) = (i as i32 % self.w, i as i32 / self.w); x == 0 || y == 0 || x == self.w - 1 || y == self.h - 1 };
            (0..c.len()).filter(|&i| !c[i] && edge(i)).count() >= 3 + (self.mid.len() > 0) as usize * 0
        })
    }
    /// Scans the tiles in order; the first open one gets a smelter or stays free, as long as enough free ones are left.
    fn tiling(&self, z: &mut Dice) -> Vec<(i32, i32)> {
        let spare = self.w * self.h - 4 * self.k as i32;
        let share = 4.0 * spare as f64 / (4.0 * spare as f64 + 4.0 * self.k as f64);
        loop {
            let (mut s, mut steps) = (vec![], 0);
            if self.fill(&mut s, 0, spare, share, &mut steps, z) { return s; }
        }
    }
    fn fill(&self, s: &mut Vec<(i32, i32)>, from: i32, spare: i32, share: f64, steps: &mut usize, z: &mut Dice) -> bool {
        *steps += 1;
        if *steps > 3000 { return false; }
        if self.all(s).len() == self.k { return self.open(s); }
        let c = self.cover(s).unwrap();
        let mut at = from;
        while at < self.w * self.h && c[at as usize] { at += 1; }
        if at == self.w * self.h || spare < 0 { return false; }
        let first = z.unit() < share;
        for free in [first, !first] {
            if free {
                if self.fill(s, at + 1, spare - 1, share, steps, z) { return true; }
            } else {
                s.push((at % self.w, at / self.w));
                if self.cover(s).is_some() && self.all(s).len() <= self.k && self.fill(s, at + 1, spare, share, steps, z) { return true; }
                s.pop();
            }
        }
        false
    }
    fn cell(&self, z: &mut Dice) -> Cell {
        let out = z.below(4) == 0;
        let rot = z.below(4);
        let item = Some([SAND, COAL, SILICON][z.below(3)]);
        let c = |block| Cell { block, rot: 0, item: None, to: (0, 0), out };
        if self.beams {
            let far = 1 + z.below(self.w.max(self.h) as usize - 1) as i32;
            return match z.below(14) {
                0..=1 => Cell { rot, out: true, ..c(Block::Titanium) },
                2..=3 => Cell { to: (rot, far), out: false, ..c(Block::Phase) },
                4..=5 => Cell { out: false, ..c(Block::Phase) },
                6..=7 => Cell { item, ..c(Block::Sorter) },
                8..=9 => Cell { item, ..c(Block::InvertedSorter) },
                10 => c(Block::Overflow),
                11..=12 => c(Block::Underflow),
                _ => EMPTY,
            };
        }
        if self.belts {
            return match z.below(16) {
                0 => Cell { rot, out: true, ..c(Block::Conveyor) },
                1 => Cell { rot, out: true, ..c(Block::Titanium) },
                2..=4 => Cell { rot, out: true, ..c(Block::Armored) },
                5..=6 => c(Block::Junction),
                7..=8 => Cell { item, ..c(Block::Sorter) },
                9..=10 => Cell { item, ..c(Block::InvertedSorter) },
                11..=12 => c(Block::Overflow),
                13..=14 => c(Block::Underflow),
                _ => c(Block::Router),
            };
        }
        match z.below(if self.unloaders > 0 { 24 } else { 20 }) {
            0..=1 => Cell { rot, out: true, ..c(Block::Conveyor) },
            2..=3 => Cell { rot, out: true, ..c(Block::Titanium) },
            4..=5 => Cell { rot, out: true, ..c(Block::Armored) },
            6 => c(Block::Junction),
            7..=8 => Cell { to: (rot, 1 + z.below(self.w.max(self.h) as usize - 1) as i32), out: false, ..c(Block::Phase) },
            9..=10 => c(Block::Phase),
            11..=12 => Cell { item, ..c(Block::Sorter) },
            13..=14 => Cell { item, ..c(Block::InvertedSorter) },
            15 => c(Block::Overflow),
            16..=17 => c(Block::Underflow),
            18 => c(Block::Router),
            19 => if z.below(2) == 0 { EMPTY } else { Cell { to: (rot, 1 + z.below(3) as i32), out: false, ..c(Block::Bridge) } },
            20 => Cell { item: Some(SILICON), ..c(Block::Unloader) },
            21 => Cell { item, ..c(Block::Unloader) },
            _ => c(Block::Unloader),
        }
    }
    fn port(&self, z: &mut Dice) -> (i32, i32, usize) {
        match z.below(4) {
            0 => (self.w - 1, z.below(self.h as usize) as i32, 0),
            1 => (z.below(self.w as usize) as i32, self.h - 1, 1),
            2 => (0, z.below(self.h as usize) as i32, 2),
            _ => (z.below(self.w as usize) as i32, 0, 3),
        }
    }
    /// A gene that draws the print again (SEED=file); links of nodes are worked out anew.
    fn read(&self, p: &Print) -> Gene {
        let mut g = Gene { smelters: vec![], cells: vec![EMPTY; (self.w * self.h) as usize], ports: [(0, 0, 0); 2], nodes: vec![] };
        for t in &p.tiles {
            match t.block {
                Block::Smelter => g.smelters.push((t.x, t.y)),
                Block::Node => g.nodes.push((t.x, t.y)),
                _ => {
                    let to = t.to.map_or((0, 0), |(x, y)| {
                        let (dx, dy) = (x - t.x, y - t.y);
                        (if dx > 0 { 0 } else if dy > 0 { 1 } else if dx < 0 { 2 } else { 3 }, dx.abs() + dy.abs())
                    });
                    g.cells[(t.y * self.w + t.x) as usize] = Cell { block: t.block, rot: t.rot, item: t.item, to, out: p.outlets.iter().any(|o| (o.x, o.y) == (t.x, t.y)) };
                }
            }
        }
        for i in &p.inlets { g.ports[if i.item == COAL { 0 } else { 1 }] = (i.x, i.y, i.from); }
        g
    }
    fn start(&self, z: &mut Dice) -> Gene {
        if let Ok(f) = std::env::var("SEED") {
            let mut g = self.read(&Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap());
            for _ in 0..1 + z.below(6) { g = self.change(&g, z); }
            return g;
        }
        let smelters = self.tiling(z);
        let cells = (0..self.w * self.h).map(|_| self.cell(z)).collect();
        let mut g = Gene { smelters, cells, ports: [(0, 0, 0); 2], nodes: vec![] };
        self.mend(&mut g, z);
        g
    }
    /// Ports and nodes that stand in smelters or on each other move.
    fn mend(&self, g: &mut Gene, z: &mut Dice) {
        let c = self.cover(&g.smelters).unwrap();
        for (x, m) in self.mid.iter().enumerate() {
            let i = (self.h / 2 * self.w) as usize + x;
            let f = |block, item| Cell { block, rot: 0, item, to: (0, 0), out: false };
            let side = if x == 0 { 2 } else { 0 };
            match m {
                '1' => g.ports[0] = (x as i32, self.h / 2, side),
                '2' => g.ports[1] = (x as i32, self.h / 2, side),
                '%' => g.cells[i] = f(Block::InvertedSorter, Some(COAL)),
                '/' => g.cells[i] = f(Block::InvertedSorter, Some(SAND)),
                'w' => g.cells[i] = f(Block::Underflow, None),
                'o' => g.cells[i] = f(Block::Overflow, None),
                _ => {}
            }
        }
        let mut used = vec![];
        for i in 0..2 {
            while c[(g.ports[i].1 * self.w + g.ports[i].0) as usize] || used.contains(&(g.ports[i].0, g.ports[i].1)) || g.ports[i] == (0, 0, 0) {
                g.ports[i] = self.port(z);
            }
            used.push((g.ports[i].0, g.ports[i].1));
        }
        g.nodes.resize(self.nodes, (-1, 0));
        for i in 0..self.nodes {
            while g.nodes[i].0 < 0 || c[(g.nodes[i].1 * self.w + g.nodes[i].0) as usize] || used.contains(&g.nodes[i]) {
                g.nodes[i] = (z.below(self.w as usize) as i32, z.below(self.h as usize) as i32);
            }
            used.push(g.nodes[i]);
        }
    }
    fn print(&self, g: &Gene) -> Print {
        let mut p = Print { name: "anneal".into(), want: self.ask, ..Print::default() };
        for (x, y) in self.all(&g.smelters) { p.tiles.push(Place::new(Block::Smelter, x, y, 0)); }
        let c = self.cover(&g.smelters).unwrap();
        for y in 0..self.h {
            for x in 0..self.w {
                if c[(y * self.w + x) as usize] || g.nodes.contains(&(x, y)) { continue; }
                if let Some(i) = g.ports.iter().position(|q| (q.0, q.1) == (x, y)) {
                    p.tiles.push(Place::new(Block::Phase, x, y, 0));
                    let (item, rate) = if i == 0 { (COAL, self.ask) } else { (SAND, 2.0 * self.ask) };
                    p.inlets.push(Inlet { item, x, y, from: g.ports[i].2, rate });
                    continue;
                }
                let j = self.image(x, y, 1);
                let flip = (j.1, j.0) < (y, x);
                let at = if flip { j } else { (x, y) };
                let c = g.cells[(at.1 * self.w + at.0) as usize];
                if c.block == Block::Void { continue; }
                let r = |d| if flip { self.turn(d) } else { d };
                let mut t = Place::new(c.block, x, y, if c.block.is_belt() { r(c.rot) } else { 0 });
                t.item = c.item;
                if c.to.1 > 0 {
                    let d = D4[r(c.to.0)];
                    t.to = Some((x + d.0 * c.to.1, y + d.1 * c.to.1));
                }
                p.tiles.push(t);
                if c.out {
                    for (d, edge) in [x == self.w - 1, y == self.h - 1, x == 0, y == 0].into_iter().enumerate() {
                        if edge && (!c.block.is_belt() || r(c.rot) == d) { p.outlets.push(Outlet { x, y, side: d }); }
                    }
                }
            }
        }
        // A node links what it can reach; the next links one thing that has power already, then more.
        let mut need: Vec<(i32, i32, i32)> = p.tiles.iter().filter(|t| t.block == Block::Smelter || t.block == Block::Phase && t.to.is_some()).map(|t| (t.x, t.y, t.block.size())).collect();
        let mut lit: Vec<(i32, i32, i32)> = vec![];
        let reach = |x: i32, y: i32, t: (i32, i32, i32)| {
            let g = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + t.2)).max(0);
            g(2 * x + 1, t.0).pow(2) + g(2 * y + 1, t.1).pow(2) < 144
        };
        let touch = |x: i32, y: i32, t: (i32, i32, i32)| {
            let (a, b) = ((t.0..t.0 + t.2).contains(&x), (t.1..t.1 + t.2).contains(&y));
            a && (y == t.1 - 1 || y == t.1 + t.2) || b && (x == t.0 - 1 || x == t.0 + t.2)
        };
        for (i, &(x, y)) in g.nodes.iter().enumerate() {
            let mut n = Place::new(Block::Node, x, y, 0);
            let mut l = vec![];
            if i > 0 && !lit.iter().any(|&t| touch(x, y, t)) {
                match lit.iter().find(|&&t| reach(x, y, t)) {
                    Some(t) => l.push((t.0, t.1)),
                    None => { if need.is_empty() { continue; } }
                }
            }
            need.retain(|&t| {
                if touch(x, y, t) { lit.push(t); return false; }
                if l.len() < 9 && reach(x, y, t) { l.push((t.0, t.1)); lit.push(t); return false; }
                true
            });
            lit.push((x, y, 1));
            n.links = Some(l);
            p.tiles.push(n);
        }
        p.nodes = g.nodes.iter().take(1).copied().collect();
        p
    }
    fn unloaders(&self, p: &Print) -> usize { p.tiles.iter().filter(|t| t.block == Block::Unloader).count() }

    /// 0 is a print that does all that is asked in a short run; the lower the better.
    fn cost(&self, p: &Print, worst: f64) -> f64 {
        if p.outlets.is_empty() || self.unloaders(p) > self.unloaders { return 99.0; }
        let o = Options { timing: Timing::Nominal, exact_clock: true, power_first: true, ..Options::default() };
        let Ok((site, _)) = p.site(&o) else { return 99.0 };
        let Ok(mut w) = World::new(&site, &o) else { return 99.0 };
        let dark = w.powered().iter().filter(|x| !**x).count();
        let n = self.k as f64;
        let mut had = vec![];
        let (mut fed, mut wet) = ([0.0f64; 2], 0.0);
        for t in 1..=1800u32 {
            w.tick();
            if t == 800 { had = w.crafts(); }
            if t % 150 == 0 {
                let lost = (w.delivered(COAL) + w.delivered(SAND)) as f64;
                if lost > 0.0 { wet = lost; }
                if t == 900 {
                    // What it is worth if every smelter that has started keeps its pace so far: well over `worst` is out.
                    let c = w.crafts();
                    let going: f64 = c.iter().map(|&c| if c >= 6 { 1.0 } else { c as f64 / 6.0 }).sum();
                    let hope = (self.ask / 1.5 - going).max(0.0) / (self.ask / 1.5) + if wet > 0.0 { 0.15 } else { 0.0 };
                    if hope > worst + 0.1 { return hope + 0.2; }
                }
                for s in 0..self.k {
                    let h = w.holds(s);
                    fed[0] += (h[COAL as usize] > 0) as u8 as f64 / 12.0;
                    fed[1] += (h[SAND as usize] > 1) as u8 as f64 / 12.0;
                }
            }
        }
        if had.is_empty() { had = w.crafts(); }
        let made: f64 = w.crafts().iter().zip(&had).map(|(a, b)| ((a - b) as f64 / 25.0).min(1.0)).sum();
        let first: f64 = w.crafts().iter().map(|&c| (c as f64 / 5.0).min(1.0)).sum();
        let miss = (self.ask / 1.5 - made).max(0.0) / (self.ask / 1.5);
        let leak = if wet > 0.0 { 0.15 + 0.35 * (wet / 1200.0).min(1.0) } else { 0.0 };
        // Work done counts most; then that smelters start at all and hold what they need.
        miss + 0.15 * (1.0 - first / n) + 0.1 * (1.0 - fed[0] / n).max(0.0) * miss + 0.1 * (1.0 - fed[1] / n).max(0.0) * miss + leak + 0.02 * dark as f64
    }

    fn change(&self, g: &Gene, z: &mut Dice) -> Gene {
        let mut n = g.clone();
        for _ in 0..=z.below(2) + z.below(2) * z.below(2) {
            let i = loop {
                let i = z.below((self.w * self.h) as usize);
                let (x, y) = (i as i32 % self.w, i as i32 / self.w);
                let j = self.image(x, y, 1);
                if (j.1, j.0) >= (y, x) { break i; }
            };
            match z.below(40) {
                0..=20 => n.cells[i] = self.cell(z),
                21..=23 => n.cells[i].out ^= true,
                24..=25 => n.cells[i].rot = z.below(4),
                26..=27 => { let j = z.below(n.cells.len()); n.cells.swap(i, j); }
                28 => n.cells[i] = EMPTY,
                29..=30 if self.mid.is_empty() => { let q = z.below(2); n.ports[q] = self.port(z); }
                31 => { let q = z.below(n.nodes.len()); n.nodes[q].0 = -1; }
                32 if self.mid.is_empty() => { let q = z.below(2); n.ports.swap(0, 1); let _ = q; }
                33..=37 => {
                    // A smelter moves one step, and the tiles it leaves take those it covers.
                    let s = z.below(n.smelters.len());
                    let d = D4[z.below(4)];
                    let (x, y) = n.smelters[s];
                    let mut m = n.smelters.clone();
                    m[s] = (x + d.0, y + d.1);
                    if self.open(&m) && self.all(&m).len() == self.k {
                        for a in 0..2 {
                            let (gone, new) = if d.0 != 0 { ((if d.0 > 0 { x } else { x + 1 }, y + a), (if d.0 > 0 { x + 2 } else { x - 1 }, y + a)) }
                                else { ((x + a, if d.1 > 0 { y } else { y + 1 }), (x + a, if d.1 > 0 { y + 2 } else { y - 1 })) };
                            let q = |p: (i32, i32)| (p.1 * self.w + p.0) as usize;
                            n.cells.swap(q(gone), q(new));
                        }
                        n.smelters = m;
                    }
                }
                _ => {
                    let s = z.below(n.smelters.len());
                    let mut m = n.smelters.clone();
                    m[s] = (z.below(self.w as usize - 1) as i32, z.below(self.h as usize - 1) as i32);
                    if self.open(&m) && self.all(&m).len() == self.k { n.smelters = m; }
                }
            }
        }
        self.mend(&mut n, z);
        n
    }
}

/// Smelter-ticks missing in runs of the law's supply; None if coal or sand gets out. `brings` as in explore/check/swap.
fn judge(p: &Print, ask: f64) -> f64 {
    let n = p.smelters() as f64;
    let mut sum = 0.0;
    for (i, (timing, neighbors, ticks, brings)) in [
        (Timing::Nominal, Neighbors::Placed, 24_000, [0u32, 0]),
        (Timing::Nominal, Neighbors::Reversed, 24_000, [0, 1]),
        (Timing::Float, Neighbors::Shuffled(5), 24_000, [1, 0]),
        (Timing::Float, Neighbors::Shuffled(6), 60_000, [0, 0]),
        (Timing::Nominal, Neighbors::Shuffled(7), 60_000, [1, 1]),
        (Timing::Nominal, Neighbors::Shuffled(8), 60_000, [7, 3]),
        (Timing::Nominal, Neighbors::Shuffled(9), 60_000, [0, 1]),
        (Timing::Nominal, Neighbors::Shuffled(10), 60_000, [1, 0]),
        (Timing::Nominal, Neighbors::Shuffled(11), 60_000, [0, 0]),
    ].into_iter().enumerate() {
        let o = Options { timing, neighbors, feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
        let Ok((site, _)) = p.site(&o) else { return 99.0 };
        let Ok(mut w) = World::new(&site, &o) else { return 99.0 };
        let mut had = 0;
        for t in 0..ticks {
            if t == 6000 { had = w.idle().iter().sum(); }
            for (k, &b) in brings.iter().enumerate() { w.bring(k, b > 0 && t % b as u64 == 0); }
            w.tick();
            if t % 512 == 0 && w.delivered(COAL) + w.delivered(SAND) > 0 { return 50.0; }
        }
        let idle = (w.idle().iter().sum::<u64>() - had) as f64;
        let m = ((idle - 300.0) / (ticks - 6000) as f64 - (n - ask / 1.5)).max(0.0);
        sum += m;
        if m > 0.0 { return sum + (9 - i) as f64; }
    }
    sum
}

fn draw(p: &Print, w: i32, h: i32) -> String {
    let mut g = vec![vec!['.'; w as usize]; h as usize];
    let mut n = 0;
    for t in &p.tiles {
        let inlet = p.inlets.iter().find(|i| (i.x, i.y) == (t.x, t.y));
        let item = |i: Option<u8>| match i { Some(SAND) => 0, Some(COAL) => 1, Some(SILICON) => 2, _ => 3 };
        let c = match t.block {
            Block::Smelter => { n += 1; (b'A' + n - 1) as char }
            _ if inlet.is_some() => if inlet.unwrap().item == COAL { '1' } else { '2' },
            Block::Conveyor | Block::Titanium => ['>', '^', '<', 'v'][t.rot],
            Block::Armored => ['}', 'n', '{', 'u'][t.rot],
            Block::Phase => if t.to.is_some() { 'p' } else { 'e' },
            Block::Bridge => 'b', Block::Junction => '+', Block::Router => 'r',
            Block::Sorter => ['s', 'c', 'i', '?'][item(t.item)],
            Block::InvertedSorter => ['/', '%', '!', '?'][item(t.item)],
            Block::Overflow => 'o', Block::Underflow => 'w', Block::Node => '*',
            Block::Unloader => ['5', '6', '7', '8'][item(t.item)],
            _ => '?',
        };
        for a in 0..t.block.size() { for b in 0..t.block.size() { g[(t.y + a) as usize][(t.x + b) as usize] = c; } }
    }
    let mut s: String = g.iter().rev().map(|r| r.iter().collect::<String>() + "\n").collect();
    for t in &p.tiles { if let Some(to) = t.to { s += &format!("{},{}->{},{} ", t.x, t.y, to.0, to.1); } }
    s += &p.outlets.iter().map(|o| format!("out {},{} {} ", o.x, o.y, ["e", "n", "w", "s"][o.side])).collect::<String>();
    s
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let n = |i: usize| a[i].parse::<f64>().unwrap();
    let k = n(2) as usize;
    let sym = match a[4].as_str() { "row" => Sym::Row, "col" => Sym::Col, "turn" => Sym::Turn, _ => Sym::None };
    let t = Task { belts: std::env::var("PAL").map_or(false, |p| p == "1"), beams: std::env::var("PAL").map_or(false, |p| p == "2"), mid: std::env::var("MID").unwrap_or_default().chars().collect(), w: n(0) as i32, h: n(1) as i32, k, ask: n(3), sym, unloaders: n(5) as usize, nodes: std::env::var("NODES").map_or(if k > 8 { 2 } else { 1 }, |s| s.parse().unwrap()) };
    let end = Instant::now() + Duration::from_secs(n(6) as u64);
    let out = &a[8];
    std::fs::create_dir_all(out).unwrap();
    let steps: usize = std::env::var("STEPS").map_or(20_000, |s| s.parse().unwrap());
    let threads: u64 = std::env::var("THREADS").map_or(4, |s| s.parse().unwrap());
    // Best cost and print, prints written, runs and evaluations.
    let state = Mutex::new((99.0f64, String::new(), HashSet::<String>::new(), 0usize, 0usize, 99.0f64));
    std::thread::scope(|s| for core in 0..threads {
        let (t, state) = (&t, &state);
        let mut z = Dice((n(7) as u64).wrapping_mul(1_000_003) + core * 7_919);
        s.spawn(move || while Instant::now() < end {
            let mut g = t.start(&mut z);
            let mut cost = t.cost(&t.print(&g), 99.0);
            let mut best = (cost, g.clone());
            for i in 0..steps {
                if i % 64 == 0 && Instant::now() > end { break; }
                let heat = std::env::var("HEAT").map_or(0.06, |h| h.parse::<f64>().unwrap()) * (1.0 - i as f64 / steps as f64).powi(2) + 0.002;
                let m = t.change(&g, &mut z);
                let c = t.cost(&t.print(&m), cost);
                if c <= cost || z.unit() < ((cost - c) / heat).exp() { g = m; cost = c; }
                if cost < best.0 {
                    best = (cost, g.clone());
                    if cost < 1e-3 {
                        let p = t.print(&g);
                        let mut j = judge(&p, t.ask);
                        if j == 0.0 {
                            let mut d = traps::Dice(z.0);
                            let runs = 1500;
                            for r in 0..runs {
                                if traps::trap(&p, 1.0, t.ask / 1.5, r % 3, &mut d).map_or(true, |m| m.0 > 0.0) { j = 1.0 - r as f64 / runs as f64; break; }
                            }
                        }
                        let mut st = state.lock().unwrap();
                        st.5 = st.5.min(j);
                        if j == 0.0 && st.2.insert(p.json()) {
                            let f = format!("{}/{:03}-cost{}.json", out, st.2.len(), p.cost());
                            std::fs::write(&f, p.json()).unwrap();
                            if st.2.len() <= 4 { println!("{f}\n{}", draw(&p, t.w, t.h)); }
                        }
                        if j == 0.0 { break; }
                        // Wants to go on from here: treat as nearly good.
                        best.0 = 1e-3 + 1e-3 * j;
                    }
                }
            }
            let mut st = state.lock().unwrap();
            st.3 += 1;
            if best.0 < st.0 { st.0 = best.0; st.1 = draw(&t.print(&best.1), t.w, t.h); }
        });
    });
    let st = state.into_inner().unwrap();
    println!("{}: {} starts, {} pass, best judged {:.3}, best cost {:.4}\n{}", a.join(" "), st.3, st.2.len(), st.5, st.0, st.1);
}
