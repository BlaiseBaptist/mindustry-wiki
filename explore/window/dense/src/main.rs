//! Looks for dense prints with one coal inlet (up to 20 smelters) and ceil(k/10) sand inlets, by
//! simulated annealing with explore/sim2 as the judge.
//!   dense search W H K SECONDS [SEED] [--from FILE]   prints that run are written to out/
//!   dense test FILE...                                every supply, neighbor order and feed style
//!   dense show FILE...
use sim2::print::{Inlet, Outlet, Print};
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
                let sands = if item == SAND { (k as f64 / 10.0).ceil() } else { 1.0 };
                p.inlets.push(Inlet { item, x, y, from, rate: need / sands });
            } else if c.block.is_belt() && outer.contains(&c.rot) {
                p.outlets.push(Outlet { x, y, side: c.rot });
            } else if c.out && !outer.is_empty() {
                p.outlets.push(Outlet { x, y, side: outer[0] });
            }
        }
        if nodes.is_empty() || p.outlets.is_empty() || p.inlets.iter().filter(|i| i.item == COAL).count() != 1 { return None; }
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

/// The mean of a run with flooded inlets and, once that goes well, one with exact supply.
fn judge(p: &Plan, ticks: u64) -> f64 {
    let a = judge_at(p, ticks, true);
    if a > 1.5 { a } else { (a + judge_at(p, ticks, false)) / 2.0 }
}

/// Smelters' worth of silicon missing, plus fines.
fn judge_at(p: &Plan, ticks: u64, flood: bool) -> f64 {
    let k = p.ovens.len() as f64;
    let Some(mut print) = p.print() else { return k + 3.0 };
    for i in &mut print.inlets {
        if flood { i.rate = if i.rate > 11.0 { 30.0 } else { 11.0 }; }
    }
    let Ok(mut w) = print.world(&Options { timing: Timing::Nominal, ..Options::default() }) else { return k + 3.0 };
    let fed = |w: &World| w.crafts().iter().sum::<u64>() as f64 / k;
    let half = ticks / 2;
    for _ in 0..half { w.tick(); }
    let a = w.crafts();
    let sent = w.delivered(SILICON);
    if fed(&w) == 0.0 { return k + 1.0; }
    for _ in half..ticks { w.tick(); }
    let most = (ticks - half) as f64 / 40.0;
    let made: Vec<f64> = w.crafts().iter().zip(&a).map(|(b, a)| ((b - a) as f64 / most).min(1.0)).collect();
    let out = ((w.delivered(SILICON) - sent) as f64 / most).min(k);
    let mut cost = 0.0;
    for m in &made { cost += 1.0 - m; }
    // what is made has to leave
    cost += 0.5 * (made.iter().sum::<f64>() - out).max(0.0);
    let leak = w.delivered(SAND) + w.delivered(COAL);
    if leak > 0 { cost += 0.6 + (leak as f64 / ticks as f64 * 4.0).min(1.0); }
    cost
}

/// Every supply, order and feed style; the first failure as text.
fn test(p: &Print, seconds: u64) -> Result<(), String> {
    let orders = [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(1), Neighbors::Shuffled(2), Neighbors::Shuffled(3), Neighbors::Shuffled(4), Neighbors::Shuffled(5), Neighbors::Shuffled(6)];
    for (coal, sand) in [(1.0, 1.0), (1.5, 1.5), (3.0, 1.0), (1.0, 1.8), (1.05, 1.3)] {
        let mut q = p.clone();
        for i in &mut q.inlets {
            let cap = if i.rate > 11.0 { 30.0 } else { 11.0 };
            i.rate = (i.rate * if i.item == COAL { coal } else { sand }).min(cap);
        }
        for n in orders {
            for (via, timing) in [(Via::Direct, Timing::Float), (Via::Belt, Timing::Float)] {
                let r = q.measure(&Options { neighbors: n, via, timing, ..Options::default() }, seconds)?;
                if r.status != "ok" { return Err(format!("coal x{coal} sand x{sand} {n:?} {via:?}: {} {:.3}/s {:?} {:?}", r.status, r.rate, r.problems, r.smelters)); }
            }
        }
    }
    Ok(())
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

fn search(w: i32, h: i32, k: usize, seconds: u64, seed: u64) {
    if (((w / 2) * (h / 2)) as usize) < k { return println!("{w}x{h} can't hold {k} smelters"); }
    let stop = Instant::now() + Duration::from_secs(seconds);
    let best = Mutex::new(f64::INFINITY);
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
                    let mut p = Plan::random(w, h, k, sands, &mut rng);
                    let mut cost = judge(&p, 1600);
                    let (mut top, mut top_plan) = (cost, p.clone());
                    let steps = 6000 * k as u64;
                    for n in 0..steps {
                        if n % 64 == 0 && (Instant::now() > stop || found.load(Ordering::Relaxed)) { break; }
                        let heat = 0.35 * (0.02f64 / 0.35).powf(n as f64 / steps as f64);
                        let mut q = p.clone();
                        if !q.change(&mut rng) { continue; }
                        let c = judge(&q, 1600);
                        evals.fetch_add(1, Ordering::Relaxed);
                        if c <= cost || rng.unit() < ((cost - c) / heat).exp() {
                            (p, cost) = (q, c);
                            if cost < top {
                                (top, top_plan) = (cost, p.clone());
                                if top < 0.15 && judge(&p, 12000) < 0.02 {
                                    let print = p.print().unwrap();
                                    match test(&print, 120) {
                                        Ok(()) => {
                                            std::fs::create_dir_all("out").unwrap();
                                            let f = format!("out/k{k}-{w}x{h}-{seed}-{t}.json");
                                            std::fs::write(&f, print.json()).unwrap();
                                            println!("FOUND {f}\n{}", draw(&print));
                                            found.store(true, Ordering::Relaxed);
                                            break;
                                        }
                                        Err(e) => if rng.below(20) == 0 { println!("near miss: {}", &e[..e.len().min(150)]) },
                                    }
                                    top = 0.15;
                                }
                            }
                        }
                    }
                    let mut b = best.lock().unwrap();
                    if top < *b {
                        *b = top;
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
        Some("search") => search(n(1).unwrap() as i32, n(2).unwrap() as i32, n(3).unwrap() as usize, n(4).unwrap_or(60), n(5).unwrap_or(1)),
        Some("test") => for f in &a[1..] {
            let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
            println!("{f}: {:?}", test(&p, 600));
        },
        Some("show") => for f in &a[1..] { println!("{f}\n{}", draw(&Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap())); },
        _ => println!("see the top of src/main.rs"),
    }
}
