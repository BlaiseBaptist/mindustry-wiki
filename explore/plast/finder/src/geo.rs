//! Where the machines stand, what a free tile can become, and the reachability test.
use crate::recipe::*;

/// East, north, west, south.
pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
pub const NONE: u8 = 255;

/// What one free tile can be.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum T {
    Empty,
    Node,
    /// 0 plain, 1 titanium, 2 armored; the way it points
    Belt(u8, u8),
    Plast(u8),
    Junction,
    Router,
    /// overflow, or underflow if true
    Gate(bool),
    /// item (NONE: no setting), inverted
    Sorter(u8, bool),
    Unloader(u8),
    /// phase conveyor if true, else bridge; the target cell or NONE
    Span(bool, u8),
}
use T::*;
impl T {
    pub fn cost(self) -> u32 {
        match self { Empty => 0, Node => 8, Belt(0, _) => 1, Belt(..) | Plast(_) | Junction | Router => 3, Gate(_) => 6, Sorter(..) => 4, Unloader(_) => 55, Span(false, _) => 12, Span(true, _) => 32 }
    }
    pub fn instant(self) -> bool { matches!(self, Gate(_) | Sorter(..)) }
    pub fn belt(self) -> bool { matches!(self, Belt(..)) }
    /// Blocks.carries: items a second that one inlet may bring.
    pub fn carries(self) -> f64 { match self { Belt(0, _) => 4.0, Span(true, _) => 30.0, _ => 11.0 } }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum At { Out, Machine(u8), Cell(u8), Dist(u8), /** a pipe: no item goes there */ Pipe }

pub type Set = u128;

/// Of one free tile: its types and, as bits over them, how they behave.
#[derive(Clone, Default)]
pub struct Kinds {
    /// cheapest first
    pub t: Vec<T>,
    pub costs: Vec<u32>,
    /// from the side it is asked, by a belt or not
    pub takes: [[Set; 2]; 4],
    /// handing on: item, direction of travel (4: held), direction out
    pub out: Vec<[[Set; 4]; 5]>,
    /// bits of gates and sorters, of belts, of plastanium, of spans without a link
    pub instant: Set,
    pub unload: Set,
    pub belts: Set,
    pub plast: Set,
    pub ends: Set,
    pub spans: Set,
    /// unloaders that take item i
    pub lifts: Vec<Set>,
    /// per cell: the types that link to it
    pub to: Vec<Set>,
    pub plast_rot: [Set; 4],
    pub empty: Set,
    pub node: Set,
}

#[derive(Clone)]
pub struct Geo {
    pub w: i32,
    pub h: i32,
    pub machines: Vec<(i32, i32)>,
    pub dists: Vec<(i32, i32)>,
    pub cells: Vec<(i32, i32)>,
    pub side: Vec<[At; 4]>,
    /// per machine: cells and the side of the machine's edge as seen from the machine (travel direction into the cell)
    pub touch: Vec<Vec<(u8, u8)>>,
    pub dist_out: Vec<Vec<(At, u8)>>,
    pub machine_dist: Vec<Vec<u8>>,
    pub kinds: Vec<Kinds>,
    /// outer sides that can be ports: (cell or 100 + distributor, side, the tile)
    pub outer: Vec<(u8, u8, (i32, i32))>,
    /// permutations of `outer` that the box's symmetries make
    pub autos: Vec<Vec<u8>>,
    /// The pipes that bring the liquid to all machines.
    pub oil: Option<crate::net::Net>,
}

pub fn dir(a: (i32, i32), b: (i32, i32)) -> u8 {
    if b.0 > a.0 { 0 } else if b.1 > a.1 { 1 } else if b.0 < a.0 { 2 } else { 3 }
}

fn place(w: i32, h: i32, s: i32, k: usize, c: i32, used: &mut Vec<bool>, at: &mut Vec<(i32, i32)>, out: &mut dyn FnMut(&[(i32, i32)], &Vec<bool>)) {
    if k == 0 { out(at, used); return; }
    for c in c..w * h {
        let (x, y) = (c % w, c / w);
        if x + s > w || y + s > h { continue; }
        let f: Vec<usize> = (0..s * s).map(|i| (c + i % s + i / s * w) as usize).collect();
        if f.iter().any(|&i| used[i]) { continue; }
        f.iter().for_each(|&i| used[i] = true);
        at.push((x, y));
        place(w, h, s, k - 1, c + 1, used, at, out);
        at.pop();
        f.iter().for_each(|&i| used[i] = false);
    }
}

/// Symmetry t of the box, for a square of size s at x, y.
fn turn(w: i32, h: i32, t: i32, s: i32, (x, y): (i32, i32)) -> (i32, i32) {
    let x = if t & 1 == 1 { w - s - x } else { x };
    let y = if t & 2 == 2 { h - s - y } else { y };
    if t & 4 == 4 { (y, x) } else { (x, y) }
}
fn turn_side(t: i32, d: u8) -> u8 {
    let (mut x, mut y) = D4[d as usize];
    if t & 1 == 1 { x = -x; }
    if t & 2 == 2 { y = -y; }
    if t & 4 == 4 { std::mem::swap(&mut x, &mut y); }
    D4.iter().position(|&e| e == (x, y)).unwrap() as u8
}

/// Every way to place m machines and any number of distributors in the box, up to symmetry.
pub fn geos(r: &Recipe, w: i32, h: i32, m: usize) -> Vec<Geo> {
    let mut seen = std::collections::HashSet::new();
    let mut out = vec![];
    let turns = if w == h { 8 } else { 4 };
    let free = w * h - m as i32 * r.size * r.size;
    if free < 1 { return out; }
    place(w, h, r.size, m, 0, &mut vec![false; (w * h) as usize], &mut vec![], &mut |ms, used| {
        for nd in 0..=(free / 4) as usize {
            place(w, h, 2, nd, 0, &mut used.clone(), &mut vec![], &mut |ds, used| {
                let key = |t: i32| { let mut a: Vec<_> = ms.iter().map(|&p| turn(w, h, t, r.size, p)).collect(); let mut b: Vec<_> = ds.iter().map(|&p| turn(w, h, t, 2, p)).collect(); a.sort(); b.sort(); (a, b) };
                let me = key(0);
                if !seen.insert((0..turns).map(key).min().unwrap()) { return; }
                let cells: Vec<(i32, i32)> = (0..w * h).filter(|&c| !used[c as usize]).map(|c| (c % w, c / w)).collect();
                if r.liquid.is_some() {
                    // the liquid's net first; its tiles are walls for the items
                    for net in wet(r, w, h, ms, &cells, nd) {
                        let left: Vec<(i32, i32)> = cells.iter().copied().filter(|&(x, y)| net.mask >> (y * w + x) & 1 == 0).collect();
                        let mut g = build(r, w, h, ms, ds, left);
                        g.autos = vec![(0..g.outer.len() as u8).collect()];
                        g.oil = Some(net);
                        if g.outer.len() < 2 || g.touch.iter().zip(&g.machine_dist).any(|(a, b)| a.is_empty() && b.is_empty()) { continue; }
                        out.push(g);
                    }
                    return;
                }
                if cells.is_empty() && (r.power || ds.is_empty()) { return; }
                let mut g = build(r, w, h, ms, ds, cells);
                let at: Vec<((i32, i32), u8)> = g.outer.iter().map(|o| (o.2, o.1)).collect();
                g.autos = (0..turns).filter(|&t| key(t) == me).map(|t| at.iter().map(|&(p, d)| { let q = (turn(w, h, t, 1, p), turn_side(t, d)); at.iter().position(|&x| x == q).unwrap() as u8 }).collect()).collect();
                // each machine has to touch something that moves items
                if g.touch.iter().zip(&g.machine_dist).filter(|(a, b)| !a.is_empty() || !b.is_empty()).count() == 0 { return; }
                out.push(g);
            });
        }
    });
    out
}

/// The nets for the liquid on these free cells, without those that take the same tiles and more and cost as much.
fn wet(r: &Recipe, w: i32, h: i32, ms: &[(i32, i32)], cells: &[(i32, i32)], nd: usize) -> Vec<crate::net::Net> {
    let g = crate::net::Grid::new(w, h, r.size, ms);
    let free = cells.iter().fold(0u64, |a, &(x, y)| a | 1 << (y * w + x));
    // a node (or a large one, which takes more) and one tile for the items at least
    let most = (cells.len() + 4 * nd).saturating_sub(2);
    let most = std::env::var("PIPES").ok().map_or(most, |v| v.parse::<usize>().unwrap().min(most));
    let all = crate::net::nets(&g, true, true, r.liquid.as_ref().unwrap().1, most, 5_000_000, false);
    if all.len() >= 5_000_000 { eprintln!("too many nets for the liquid: some are left out"); }
    // of each set of tiles the cheapest
    let mut best = std::collections::HashMap::<u64, crate::net::Net>::new();
    for n in all { if n.mask & !free != 0 { continue; } let e = best.entry(n.mask).or_insert_with(|| n.clone()); if n.cost < e.cost { *e = n; } }
    let mut v: Vec<_> = best.into_values().collect();
    v.sort_by_key(|n| (n.mask.count_ones(), n.cost, n.mask));
    let mut keep: Vec<crate::net::Net> = vec![];
    for n in v { if !keep.iter().any(|k| k.mask & !n.mask == 0 && k.cost <= n.cost) { keep.push(n); } }
    keep
}

pub fn build(r: &Recipe, w: i32, h: i32, ms: &[(i32, i32)], ds: &[(i32, i32)], cells: Vec<(i32, i32)>) -> Geo {
    let what = |x: i32, y: i32| -> At {
        if x < 0 || y < 0 || x >= w || y >= h { return At::Out; }
        let hit = |v: &[(i32, i32)], s: i32| v.iter().position(|&(a, b)| a <= x && x < a + s && b <= y && y < b + s).map(|i| i as u8);
        if let Some(i) = hit(ms, r.size) { At::Machine(i) } else if let Some(i) = hit(ds, 2) { At::Dist(i) } else { hit(&cells, 1).map_or(At::Pipe, At::Cell) }
    };
    let edge = |(x, y): (i32, i32), s: i32| -> Vec<((i32, i32), u8)> { (0..4u8).flat_map(|d| (0..s).map(move |i| (match d { 0 => (x + s - 1, y + i), 1 => (x + i, y + s - 1), 2 => (x, y + i), _ => (x + i, y) }, d))).collect() };
    let step = |(x, y): (i32, i32), d: u8| (x + D4[d as usize].0, y + D4[d as usize].1);
    let side: Vec<[At; 4]> = cells.iter().map(|&c| std::array::from_fn(|d| { let (x, y) = step(c, d as u8); what(x, y) })).collect();
    let (mut touch, mut machine_dist) = (vec![], vec![]);
    for &m in ms {
        let (mut a, mut b) = (vec![], vec![]);
        for (p, d) in edge(m, r.size) { let (x, y) = step(p, d); match what(x, y) { At::Cell(c) => a.push((c, d)), At::Dist(i) if !b.contains(&i) => b.push(i), _ => {} } }
        touch.push(a);
        machine_dist.push(b);
    }
    let mut outer = vec![];
    for (i, &c) in cells.iter().enumerate() { for d in 0..4u8 { if side[i][d as usize] == At::Out { outer.push((i as u8, d, c)); } } }
    let mut dist_out = vec![];
    for (i, &q) in ds.iter().enumerate() {
        let mut v = vec![];
        for (p, d) in edge(q, 2) { let (x, y) = step(p, d); match what(x, y) { At::Out => outer.push((100 + i as u8, d, p)), a => v.push((a, d)) } }
        dist_out.push(v);
    }
    let kinds = (0..cells.len()).map(|j| kinds(r, &cells, &side, j)).collect();
    assert!(outer.len() <= 64 && cells.len() < 60);
    Geo { w, h, machines: ms.to_vec(), dists: ds.to_vec(), cells, side, touch, dist_out, machine_dist, kinds, outer, autos: vec![], oil: None }
}

fn kinds(r: &Recipe, cells: &[(i32, i32)], side: &[[At; 4]], j: usize) -> Kinds {
    let n = r.n();
    let mut t = vec![Empty, Node];
    for v in 0..3 { for d in 0..4 { t.push(Belt(v, d)); } }
    for d in 0..4 { t.push(Plast(d)); }
    t.extend([Junction, Router, Gate(false), Gate(true)]);
    for i in (0..n as u8).chain([NONE]) { t.push(Sorter(i, false)); t.push(Sorter(i, true)); }
    // An unloader takes from machines and plastanium conveyors only, and needs somebody to give to.
    for i in (0..n as u8).chain([NONE]) { t.push(Unloader(i)); }
    for k in [false, true] {
        t.push(Span(k, NONE));
        for (m, &q) in cells.iter().enumerate() {
            let p = cells[j];
            let far = if p.0 == q.0 { (p.1 - q.1).abs() } else if p.1 == q.1 { (p.0 - q.0).abs() } else { 99 };
            if m != j && far <= if k { 12 } else { 4 } { t.push(Span(k, m as u8)); }
        }
    }
    // An armored conveyor differs from a titanium one only in what it refuses at its sides, so it needs a neighbour there.
    t.retain(|x| match *x { Belt(2, d) => [1, 3].iter().any(|e| side[j][((d + e) % 4) as usize] != At::Out), _ => true });
    assert!(t.len() <= 128, "too many types");
    t.sort_by_key(|x| x.cost());
    let set = |f: &dyn Fn(T) -> bool| t.iter().enumerate().filter(|(_, x)| f(**x)).fold(0 as Set, |a, (i, _)| a | 1 << i);
    let toward = |to: u8| dir(cells[j], cells[to as usize]);
    let takes = std::array::from_fn(|s| std::array::from_fn(|b| set(&|x| {
        let (s, go) = (s as u8, (s as u8 + 2) % 4);
        match x {
            Empty | Node | Unloader(_) | Span(_, NONE) => false,
            Belt(2, d) => d != s && (b == 1 || d == go),
            Belt(_, d) | Plast(d) => d != s,
            Span(_, to) => toward(to) != s,
            _ => true,
        }
    })));
    let out = (0..n as u8).map(|i| std::array::from_fn(|d| std::array::from_fn(|e| set(&|x| {
        let (d, e) = (d as u8, e as u8);
        match x {
            Belt(_, r) => e == r,
            Plast(r) => d == 4 && e != (r + 2) % 4,
            Router => true,
            Span(_, NONE) => d == 4,
            Junction => d == e,
            Gate(_) => d < 4 && e != (d + 2) % 4,
            Sorter(k, inv) => d < 4 && if (k == i) != inv { d == e } else { (d + e) % 2 == 1 },
            _ => false,
        }
    })))).collect();
    Kinds {
        costs: t.iter().map(|x| x.cost()).collect(),
        takes, out,
        instant: set(&|x| x.instant()), unload: set(&|x| matches!(x, Unloader(_))), belts: set(&|x| x.belt()), plast: set(&|x| matches!(x, Plast(_))),
        ends: set(&|x| matches!(x, Span(_, NONE))), spans: set(&|x| matches!(x, Span(..))),
        lifts: (0..n as u8).map(|i| set(&|x| x == Unloader(i) || x == Unloader(NONE))).collect(),
        to: (0..cells.len()).map(|m| set(&|x| matches!(x, Span(_, to) if to as usize == m))).collect(),
        plast_rot: std::array::from_fn(|d| set(&|x| x == Plast(d as u8))),
        empty: set(&|x| x == Empty), node: set(&|x| x == Node),
        t,
    }
}

/// Everything one item can reach if every open tile does whatever any of its types does.
pub struct Flood<'a> {
    g: &'a Geo,
    dom: &'a [Set],
    item: usize,
    product: bool,
    pub machines: u32,
    pub outer: u64,
    seen: [u32; 60],
    dists: u32,
    stack: Vec<(u8, u8, u8)>,
}
impl<'a> Flood<'a> {
    pub fn new(r: &Recipe, g: &'a Geo, dom: &'a [Set], item: u8, stack: Vec<(u8, u8, u8)>) -> Self {
        Flood { g, dom, item: item as usize, product: item == r.product, machines: 0, outer: 0, seen: [0; 60], dists: 0, stack }
    }
    fn mark(&mut self, c: u8, d: u8, n: u8) {
        let bit = 1u32 << (d * 3 + n);
        if self.seen[c as usize] & bit == 0 { self.seen[c as usize] |= bit; self.stack.push((c, d, n)); }
    }
    /// Travelling in direction d into cell c, after n gates or sorters in this call.
    pub fn enter(&mut self, c: u8, d: u8, n: u8, belt: bool) {
        let k = &self.g.kinds[c as usize];
        let ok = self.dom[c as usize] & k.takes[((d + 2) % 4) as usize][belt as usize];
        if ok & k.instant != 0 && n < 2 { self.mark(c, d, n + 1); }
        if ok & !k.instant != 0 { self.mark(c, d, 0); }
    }
    pub fn dist(&mut self, i: u8) {
        if self.dists >> i & 1 == 1 { return; }
        self.dists |= 1 << i;
        for k in 0..self.g.dist_out[i as usize].len() { let (a, d) = self.g.dist_out[i as usize][k]; self.go(a, d, 0, false); }
        for (o, x) in self.g.outer.iter().enumerate() { if x.0 == 100 + i { self.outer |= 1 << o; } }
    }
    /// Into a bridge or phase conveyor over a link.
    pub fn link(&mut self, c: u8) { self.mark(c, 4, 0); }
    fn go(&mut self, a: At, d: u8, n: u8, belt: bool) {
        match a { At::Out | At::Pipe => {} At::Machine(m) => if !self.product { self.machine(m) }, At::Dist(i) => self.dist(i), At::Cell(c) => self.enter(c, d, n, belt) }
    }
    pub fn machine(&mut self, m: u8) {
        if self.machines >> m & 1 == 1 { return; }
        self.machines |= 1 << m;
        self.lift(m);
    }
    /// Unloaders beside machine m.
    pub fn lift(&mut self, m: u8) {
        for i in 0..self.g.touch[m as usize].len() {
            let c = self.g.touch[m as usize][i].0;
            self.lifter(c);
        }
    }
    fn lifter(&mut self, c: u8) {
        if self.dom[c as usize] & self.g.kinds[c as usize].lifts[self.item] == 0 || self.seen[c as usize] >> 31 & 1 == 1 { return; }
        self.seen[c as usize] |= 1 << 31;
        for e in 0..4u8 { self.leave(c, e, 0, false); }
    }
    fn leave(&mut self, c: u8, e: u8, n: u8, belt: bool) {
        match self.g.side[c as usize][e as usize] {
            At::Out => { let o = self.g.outer.iter().position(|x| x.0 == c && x.1 == e).unwrap(); self.outer |= 1 << o; }
            a => self.go(a, e, n, belt),
        }
    }
    pub fn run(&mut self) {
        while let Some((c, d, n)) = self.stack.pop() {
            let k = &self.g.kinds[c as usize];
            let dom = self.dom[c as usize] & if n > 0 { k.instant } else { !k.instant };
            // only types that this item can have entered this way
            let dom = if d == 4 { dom & (k.spans | k.plast) } else { let s = &k.takes[((d + 2) % 4) as usize]; dom & (s[0] | s[1]) };
            for e in 0..4u8 {
                let o = dom & k.out[self.item][d as usize][e as usize];
                if o & k.belts != 0 { self.leave(c, e, 0, true); }
                if o & !k.belts != 0 { self.leave(c, e, n, false); }
            }
            if dom & k.spans & !k.ends != 0 { for m in 0..self.dom.len() { if dom & k.to[m] != 0 && self.dom[m] & self.g.kinds[m].spans != 0 { self.mark(m as u8, 4, 0); } } }
            if dom & k.plast != 0 {
                for r in 0..4u8 { if dom & k.plast_rot[r as usize] != 0 { if let At::Cell(m) = self.g.side[c as usize][r as usize] { if self.dom[m as usize] & self.g.kinds[m as usize].plast & !self.g.kinds[m as usize].plast_rot[((r + 2) % 4) as usize] != 0 { self.mark(m, 4, 0); } } } }
                for e in 0..4 { if let At::Cell(m) = self.g.side[c as usize][e] { self.lifter(m); } }
            }
        }
    }
}
