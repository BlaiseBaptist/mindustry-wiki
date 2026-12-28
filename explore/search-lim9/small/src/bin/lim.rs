//! lim K W H [threads] [part/parts] [seconds] [outdir]
//! `small` with more cuts (README.md in explore/search-lim9 gives the reason for each) and an exact verdict.
//! Every print of K smelters in a W x H box under P1-P12 and the corrected ports, by exhaustion:
//! tiling x inert cells (node or empty) x ports x block types and settings, pruned by
//! reachability (flood), then simulated by explore/sim2. README.md, "New blocks", says why each
//! filter is safe and what is sampled.
use sim2::{*, print::{Print, Inlet, Outlet}};
use std::sync::{atomic::*, Mutex};

const RANGE: [i32; 2] = [4, 12];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum T {
    Wild,
    /// 0 plain, 1 titanium, 2 armored, 3 plastanium
    Belt(u8, u8),
    Junction,
    /// kind (0 bridge, 1 phase), target mover or 99
    Span(u8, u8),
    /// item (3: none), inverted
    Sorter(u8, bool),
    Router,
    Gate(bool),
    Unloader(u8),
    /// one of the four tiles of a distributor
    Dist,
}
use T::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Cell { Smelter(u8), Mover(u8), Inert }

/// A tiling with its inert cells.
#[derive(Clone)]
struct Geo { canon: Vec<u8>, /// the four tiles of each distributor
    dist: Vec<[u8; 4]>, smelters: Vec<(i32, i32)>, movers: Vec<(i32, i32)>, inert: Vec<(i32, i32)>,
    /// per mover and side: what is there (None: outside the box)
    side: Vec<[Option<Cell>; 4]>, touch: Vec<Vec<(u8, u8)>> }

fn tilings(w: i32, h: i32, k: usize) -> Vec<Vec<(i32, i32)>> {
    fn go(w: i32, h: i32, k: usize, c: i32, used: &mut Vec<bool>, s: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if s.len() == k { out.push(s.clone()); return; }
        for c in c..w * h {
            let (x, y) = (c % w, c / w);
            if x + 1 >= w || y + 1 >= h { continue; }
            let f = [c, c + 1, c + w, c + w + 1];
            if f.iter().any(|&i| used[i as usize]) { continue; }
            f.iter().for_each(|&i| used[i as usize] = true);
            s.push((x, y));
            go(w, h, k, c + 1, used, s, out);
            s.pop();
            f.iter().for_each(|&i| used[i as usize] = false);
        }
    }
    let mut out = vec![];
    go(w, h, k, 0, &mut vec![false; (w * h) as usize], &mut vec![], &mut out);
    out
}

/// The least drawing of a tiling under the symmetries of its box.
fn canon(w: i32, h: i32, s: &[(i32, i32)], movers: &[(i32, i32)]) -> Vec<u8> {
    (0..if w == h { 8 } else { 4 }).map(|t| {
        let f = |x: i32, y: i32| { let x = if t & 1 == 1 { w - 1 - x } else { x }; let y = if t & 2 == 2 { h - 1 - y } else { y }; if t & 4 == 4 { (y, x) } else { (x, y) } };
        let mut g = vec![0u8; (w * h) as usize];
        for &(a, b) in s { let (p, q) = (f(a, b), f(a + 1, b + 1)); g[(p.1.min(q.1) * w + p.0.min(q.0)) as usize] = 1; }
        for &(x, y) in movers { let (x, y) = f(x, y); g[(y * w + x) as usize] = 2; }
        g
    }).min().unwrap()
}

fn geo_of(w: i32, h: i32, s: &[(i32, i32)], movers: &[(i32, i32)], dist: &[(i32, i32)]) -> Geo {
    let mut cell = vec![Cell::Inert; (w * h) as usize];
    for (i, &(a, b)) in s.iter().enumerate() { for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { cell[((b + dy) * w + a + dx) as usize] = Cell::Smelter(i as u8); } }
    for (i, p) in movers.iter().enumerate() { cell[(p.1 * w + p.0) as usize] = Cell::Mover(i as u8); }
    let inert = (0..w * h).filter(|&c| cell[c as usize] == Cell::Inert).map(|c| (c % w, c / w)).collect();
    let side: Vec<[Option<Cell>; 4]> = movers.iter().map(|&(x, y)| std::array::from_fn(|d| {
        let (u, v) = (x + D4[d].0, y + D4[d].1);
        (0 <= u && u < w && 0 <= v && v < h).then(|| cell[(v * w + u) as usize])
    })).collect();
    // per smelter: (mover, side of the mover on which the smelter is)
    let touch = (0..s.len()).map(|i| (0..movers.len()).flat_map(|j| (0..4).filter(|&d| side[j][d] == Some(Cell::Smelter(i as u8))).map(|d| (j as u8, d as u8)).collect::<Vec<_>>()).collect()).collect();
    let at = |x: i32, y: i32| movers.iter().position(|&m| m == (x, y)).unwrap() as u8;
    let dist = dist.iter().map(|&(x, y)| [at(x, y), at(x + 1, y), at(x, y + 1), at(x + 1, y + 1)]).collect();
    Geo { dist, canon: canon(w, h, s, movers), smelters: s.to_vec(), movers: movers.to_vec(), inert, side, touch }
}

fn geos(w: i32, h: i32, k: usize) -> Vec<Geo> {
    let mut seen = std::collections::HashSet::new();
    let mut out = vec![];
    for s in tilings(w, h, k) {
        let covered = |x: i32, y: i32| s.iter().any(|&(a, b)| a <= x && x < a + 2 && b <= y && y < b + 2);
        let free: Vec<(i32, i32)> = (0..w * h).map(|c| (c % w, c / w)).filter(|&(x, y)| !covered(x, y)).collect();
        for m in 0u32..1 << free.len() {
            // m: the movers. Ports may share a block (R2), so one is the least; at least one node.
            if m.count_ones() < 1 || m.count_ones() as usize == free.len() { continue; }
            if !seen.insert(canon(w, h, &s, &free.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, &p)| p).collect::<Vec<_>>())) { continue; }
            let mut mv = vec![];
            for (i, &p) in free.iter().enumerate() { if m >> i & 1 == 1 { mv.push(p); } }
            let g = geo_of(w, h, &s, &mv, &[]);
            if g.touch.iter().filter(|t| t.is_empty()).count() > spare() { continue; }
            // With distributors: one, or two that don't overlap, then the other movers single. Three
            // would need 12 tiles, two single ports (phase conveyors) and a node besides.
            if mv.len() >= 6 {
                assert!(free.len() < 13 || 3 * k as i32 > 11 && 3 * k > 22 && free.len() < 15);
                let sq: Vec<(i32, i32)> = mv.iter().copied().filter(|&(x, y)| [(1, 0), (0, 1), (1, 1)].iter().all(|&(a, b)| mv.contains(&(x + a, y + b)))).collect();
                for (i, &a) in sq.iter().enumerate() {
                    out.push(geo_of(w, h, &s, &mv, &[a]));
                    for &b in &sq[i + 1..] { if (a.0 - b.0).abs() > 1 || (a.1 - b.1).abs() > 1 { out.push(geo_of(w, h, &s, &mv, &[a, b])); } }
                }
            }
            out.push(g);
        }
    }
    out
}


/// Where items of one kind can get, over-approximated, as a graph. Wild movers do everything.
/// Nodes: j * 16 + d * 3 + n (mover j, direction d or 4 = held, gates passed), 256 + smelter, 320 + side of a mover.
const SM: u16 = 256;
const EX: u16 = 320;
struct Flood<'a> { g: &'a Geo, t: &'a [T], item: u8, smelters: u32, exits: u64, seen: [u32; 16], stack: Vec<(u8, u8, u8)>, ports: [(u8, u8); 2], closed: u64, edges: Vec<(u16, u16)>, from: u16, start: u16, /// keep the edges
    record: bool }
type Edges = Vec<(u16, u16)>;
thread_local! { static POOL: std::cell::RefCell<(Vec<Vec<(u8, u8, u8)>>, Vec<Edges>)> = const { std::cell::RefCell::new((vec![], vec![])) }; }
impl Drop for Flood<'_> {
    fn drop(&mut self) { let (mut a, mut b) = (std::mem::take(&mut self.stack), std::mem::take(&mut self.edges)); a.clear(); b.clear(); POOL.with_borrow_mut(|p| { p.0.push(a); p.1.push(b); }); }
}
impl<'a> Flood<'a> {
    fn new(g: &'a Geo, t: &'a [T], item: u8, ports: [(u8, u8); 2]) -> Self { Flood { g, t, item, smelters: 0, exits: 0, seen: [0; 16], stack: POOL.with_borrow_mut(|p| p.0.pop()).unwrap_or_default(), ports, closed: 0, edges: POOL.with_borrow_mut(|p| p.1.pop()).unwrap_or_default(), from: u16::MAX, start: u16::MAX, record: true } }
    fn accepts(&self, j: u8, d: u8, n: u8, belt: bool) -> bool {
        let back = (d + 2) % 4;
        match self.t[j as usize] {
            Wild => true,
            Belt(2, r) => r != back && (belt || r == d),
            Belt(_, r) => r != back,
            Junction => true,
            // the linked side refuses; an unlinked end takes only from links
            Span(_, 99) => false,
            Span(_, to) => toward(self.g, j as usize, to as usize) != back,
            Sorter(..) | Gate(_) => n < 2,
            Router | Dist => true,
            Unloader(_) => false,
        }
    }
    /// An item moving in direction d reaches mover j. n: gates and sorters passed in this call.
    /// belt: the giver is a belt.
    fn enter(&mut self, j: u8, d: u8, n: u8, belt: bool) { if self.accepts(j, d, n, belt) { self.push(j, d, n); } }
    fn edge(&mut self, to: u16) { if self.from == u16::MAX { if self.start == u16::MAX { self.start = to } } else if self.record { self.edges.push((self.from, to)) } }
    fn mark(&mut self, j: u8, d: u8, n: u8) {
        self.edge(j as u16 * 16 + (d * 3 + n) as u16);
        let bit = 1u32 << (d * 3 + n);
        if self.seen[j as usize] & bit == 0 { self.seen[j as usize] |= bit; self.stack.push((j, d, n)); }
    }
    fn push(&mut self, j: u8, d: u8, n: u8) {
        if self.t[j as usize] == Dist {
            for i in 0..self.g.dist.len() { if self.g.dist[i].contains(&j) { for m in self.g.dist[i] { self.mark(m, 4, 0); } } }
            return;
        }
        let instant = matches!(self.t[j as usize], Sorter(..) | Gate(_));
        let (d, n) = if instant { (d, n) } else if self.t[j as usize] == Junction { (d, 0) } else { (4, 0) };
        self.mark(j, d, n);
    }
    fn give(&mut self, j: u8, d: u8, n: u8) {
        let belt = matches!(self.t[j as usize], Belt(0..=2, _) | Wild);
        match self.g.side[j as usize][d as usize] {
            None => if self.closed >> (j * 4 + d) & 1 == 0 && !self.ports.contains(&(j, d)) && !self.pumps(j) && !self.supplied(j) { self.exits |= 1 << (j * 4 + d); self.edge(EX + (j * 4 + d) as u16); },
            Some(Cell::Smelter(s)) => if self.item != SILICON { self.smelter(s); },
            Some(Cell::Mover(m)) => self.enter(m, d, n, belt),
            Some(Cell::Inert) => {}
        }
    }
    fn smelter(&mut self, s: u8) {
        self.edge(SM + s as u16);
        if self.smelters >> s & 1 == 1 { return; }
        self.smelters |= 1 << s;
        let f = std::mem::replace(&mut self.from, SM + s as u16);
        self.lift(s);
        self.from = f;
    }
    /// Unloaders beside smelter s take the item out.
    fn lift(&mut self, s: u8) {
        for i in 0..self.g.touch[s as usize].len() {
            let (j, _) = self.g.touch[s as usize][i];
            if match self.t[j as usize] { Wild | Unloader(3) => true, Unloader(i) => i == self.item, _ => false } { self.push(j, 4, 0); }
        }
    }
    /// The silicon of smelter s.
    fn craft(&mut self, s: u8) {
        self.from = SM + s as u16;
        for i in 0..self.g.touch[s as usize].len() { let (j, d) = self.g.touch[s as usize][i]; self.enter(j, (d + 2) % 4, 0, false); }
        self.lift(s);
    }
    fn run(&mut self) {
        while let Some((j, d, n)) = self.stack.pop() {
            self.from = j as u16 * 16 + (d * 3 + n) as u16;
            match self.t[j as usize] {
                Wild => {
                    for e in 0..4 { self.give(j, e, 0); }
                    // it may become plastanium, which an unloader empties
                    for e in 0..4 { if let Some(Cell::Mover(m)) = self.g.side[j as usize][e] { if matches!(self.t[m as usize], Unloader(_)) { self.push(m, 4, 0); } } }
                    for m in 0..self.t.len() as u8 { if m != j && matches!(self.t[m as usize], Wild | Span(..)) && self.inline(j, m, 12) { self.push(m, 4, 0); } }
                }
                Belt(3, r) => { for e in 0..4 { if e != (r + 2) % 4 { self.give(j, e, 0); } }
                    // an unloader may take from a plastanium tile
                    for e in 0..4 { if let Some(Cell::Mover(m)) = self.g.side[j as usize][e] { if matches!(self.t[m as usize], Unloader(_) | Wild) { self.push(m, 4, 0); } } } }
                Belt(_, r) => self.give(j, r, 0),
                Junction => self.give(j, d, 0),
                Span(_, 99) => for e in 0..4 { self.give(j, e, 0); },
                Span(_, to) => self.push(to, 4, 0),
                Sorter(i, inv) => if (i == self.item) != inv { self.give(j, d, n + 1); } else { self.give(j, (d + 1) % 4, n + 1); self.give(j, (d + 3) % 4, n + 1); },
                Gate(_) => for e in [0, 1, 3] { self.give(j, (d + e) % 4, n + 1); },
                Router | Dist => for e in 0..4 { self.give(j, e, 0); },
                Unloader(_) => for e in 0..4 { self.give(j, e, 0); },
            }
        }
    }
    /// j is an unloader that can't move silicon, or an unset one beside a smelter: into an outlet it
    /// would pump the smelter's coal and sand too, since the belt outside keeps taking.
    fn pumps(&self, j: u8) -> bool {
        match self.t[j as usize] { Unloader(0 | 1) => true, Unloader(3) => beside(self.g, j as usize), _ => false }
    }
    /// Coal or sand surely comes to j, and j hands it to every side that takes it: j is a router,
    /// distributor, or bridge or phase end, and the way from an inlet to j has no other branch. (If
    /// an item could stay on that way for ever, the only inlet for it would be blocked.) So
    /// an outlet beside j leaks.
    fn supplied(&self, j: u8) -> bool {
        matches!(self.t[j as usize], Span(_, 99) | Router | Dist) && self.ports.iter().any(|p| {
            let (mut m, mut d) = (p.0, (p.1 + 2) % 4);
            for _ in 0..2 * self.t.len() {
                let ahead = match self.t[m as usize] {
                    Span(_, 99) | Router => return m == j,
                    Dist => return self.g.dist.iter().any(|g| g.contains(&m) && g.contains(&j)),
                    Span(_, to) => { m = to; continue }
                    Belt(0..=2, r) => r,
                    Junction => d,
                    _ => return false,
                };
                match self.g.side[m as usize][ahead as usize] { Some(Cell::Mover(n)) => { m = n; d = ahead; } _ => return false }
                // entering a linked or unlinked bridge from a block, or a belt head-on, is refused
                match self.t[m as usize] { Span(_, 99) | Wild => return false, Belt(_, r) if r == (d + 2) % 4 => return false, _ => {} }
            }
            false
        })
    }
    fn inline(&self, a: u8, b: u8, r: i32) -> bool {
        let (p, q) = (self.g.movers[a as usize], self.g.movers[b as usize]);
        (p.0 == q.0 && (p.1 - q.1).abs() <= r) || (p.1 == q.1 && (p.0 - q.0).abs() <= r)
    }
}

/// Does mover j surely touch a smelter that gets coal and sand? With smelters to spare it must touch more than those.
fn beside(g: &Geo, j: usize) -> bool {
    let m = g.side[j].iter().fold(0u32, |a, c| if let Some(Cell::Smelter(s)) = c { a | 1 << s } else { a });
    m.count_ones() as usize > spare()
}

/// Does item i, moving in direction e, always get into the thing at that side of j in the end, when
/// `o` is an outlet? `free`: movers that never stay full (bit 4), or for junctions the lanes that don't.
fn goes(g: &Geo, t: &[T], o: (u8, u8), free: &[u32], j: u8, e: u8, i: u8, inst: bool, belt: bool) -> bool {
    match g.side[j as usize][e as usize] {
        None => (j, e) == o,
        Some(Cell::Mover(m)) => {
            let back = (e + 2) % 4;
            let on = |d: u8| goes(g, t, o, free, m, d, i, true, false);
            match t[m as usize] {
                Belt(2, r) => r != back && (belt || r == e) && free[m as usize] >> 4 & 1 == 1,
                Belt(0 | 1, r) => r != back && free[m as usize] >> 4 & 1 == 1,
                Router | Dist => free[m as usize] >> 4 & 1 == 1,
                Span(_, to) => to != 99 && toward(g, m as usize, to as usize) != back && free[m as usize] >> 4 & 1 == 1,
                Junction => free[m as usize] >> e & 1 == 1,
                Sorter(k, inv) => !inst && if (k == i) != inv { on(e) } else { on((e + 1) % 4) || on((e + 3) % 4) },
                Gate(_) => !inst && (on(e) || on((e + 1) % 4) || on((e + 3) % 4)),
                _ => false,
            }
        }
        _ => false,
    }
}

/// Sides on which an unlinked bridge or phase end hands items out: not towards a block linked to it.
fn ends(g: &Geo, t: &[T], j: u8) -> Vec<u8> {
    // an open tile in line may become a bridge linked to j, which then hands out nothing on that side
    let line = |m: usize| { let (p, q) = (g.movers[j as usize], g.movers[m]); m != j as usize && (p.0 == q.0 && (p.1 - q.1).abs() <= 12 || p.1 == q.1 && (p.0 - q.0).abs() <= 12) };
    (0..4).filter(|&e| !t.iter().enumerate().any(|(m, y)| (matches!(y, Span(_, to) if *to == j) || *y == Wild && line(m)) && toward(g, j as usize, m) == e)).collect()
}

/// Would coal or sand surely come out if (j, d) = o were an outlet? `seen`: per item, the movers it can
/// get to at most. "i surely comes to j" means: as long as j takes items, one more i comes some day. It holds for the
/// inlet block. It goes on from j to a neighbour if j hands i to that neighbour whenever it takes
/// one, in turn with the others, and j can't be stuck with another item: nothing but i gets into j,
/// or everything that does always finds a way on (`free`), or j holds nothing (sorter, gate).
fn leaks(g: &Geo, t: &[T], ports: [(u8, u8); 2], seen: &[u32; 3], o: (u8, u8)) -> bool {
    let cells = |j: u8| if t[j as usize] == Dist { *g.dist.iter().find(|c| c.contains(&j)).unwrap() } else { [j; 4] };
    let mut free = [0u32; 16];
    loop {
        let mut more = false;
        for j in 0..t.len() as u8 {
            let its = || (0..3u8).filter(|&i| seen[i as usize] >> j & 1 == 1);
            let new = match t[j as usize] {
                Belt(0..=2, r) => (its().all(|i| goes(g, t, o, &free, j, r, i, false, true)) as u32) << 4,
                Router => (its().all(|i| (0..4).any(|e| goes(g, t, o, &free, j, e, i, false, false))) as u32) << 4,
                Dist => (its().all(|i| cells(j).iter().any(|&c| (0..4).any(|e| goes(g, t, o, &free, c, e, i, false, false)))) as u32) << 4,
                Span(_, 99) => { let v = ends(g, t, j); (its().all(|i| v.iter().any(|&e| goes(g, t, o, &free, j, e, i, false, false))) as u32) << 4 }
                Span(_, to) => free[to as usize] & 16,
                Junction => (0..4).filter(|&e| its().all(|i| goes(g, t, o, &free, j, e, i, false, false))).fold(0, |a, e| a | 1 << e),
                _ => 0,
            };
            if new & !free[j as usize] != 0 { free[j as usize] |= new; more = true; }
        }
        if !more { break; }
    }
    for (item, p) in [(COAL, ports[0]), (SAND, ports[1])] {
        let mixed = (0..3).filter(|&i| i != item as usize).fold(0, |a, i| a | seen[i]);
        let mut done = [0u32; 16];
        let mut todo: Vec<(u8, u8, bool)> = Vec::with_capacity(24);
        todo.push((p.0, (p.1 + 2) % 4, false));
        // An unset unloader (or one set to this item) beside a smelter takes the item out of it, since
        // it serves blocks that can't be unloaded before smelters (Unloader.comparator), then by
        // load, then by last use. A belt or bridge can lose to an emptier block, so those count
        // only when no other mover is beside the unloader (an outlet can't be, see `pumps`).
        for (u, x) in t.iter().enumerate() {
            if !matches!(x, Unloader(3)) && *x != Unloader(item) { continue; }
            if !beside(g, u) { continue; }
            let alone = g.side[u].iter().filter(|c| matches!(c, Some(Cell::Mover(_)))).count() == 1;
            for e in 0..4u8 { if let Some(Cell::Mover(m)) = g.side[u][e as usize] {
                if match t[m as usize] {
                    Router | Dist | Junction | Sorter(..) | Gate(_) => true,
                    Belt(0 | 1, r) => alone && r != (e + 2) % 4,
                    Belt(2, r) => alone && r == e,
                    Span(_, to) => alone && to != 99 && toward(g, m as usize, to as usize) != (e + 2) % 4,
                    _ => false,
                } { todo.push((m, e, false)); }
            } }
        }
        while let Some((j, d, inst)) = todo.pop() {
            let x = t[j as usize];
            let gate = matches!(x, Sorter(..) | Gate(_));
            if gate && inst { continue; }
            let d = if gate || x == Junction { d } else { 4 };
            if done[j as usize] >> d & 1 == 1 { continue; }
            done[j as usize] |= 1 << d;
            let on = gate || mixed >> j & 1 == 0 || free[j as usize] >> d & 1 == 1;
            let sides: Vec<u8> = match x {
                Belt(0..=2, r) => vec![r],
                Junction | Gate(false) => vec![d],
                Router | Dist => vec![0, 1, 2, 3],
                Sorter(i, inv) if (i == item) != inv => vec![d],
                Sorter(..) | Gate(true) => vec![(d + 1) % 4, (d + 3) % 4],
                Span(_, 99) => ends(g, t, j),
                Span(_, to) => { if on { todo.push((to, 4, false)); } continue }
                _ => continue,
            };
            let cs = cells(j);
            for j in cs { for &e in &sides {
                match g.side[j as usize][e as usize] {
                    None => if (j, e) == o { return true; },
                    Some(Cell::Mover(m)) if on && (x != Dist || !cs.contains(&m)) => {
                        let belt = matches!(x, Belt(..));
                        let back = (e + 2) % 4;
                        if match t[m as usize] {
                            Belt(2, r) => r != back && (belt || r == e),
                            Belt(0 | 1, r) => r != back,
                            Junction | Sorter(..) | Gate(_) | Router | Dist => true,
                            Span(_, to) => to != 99 && toward(g, m as usize, to as usize) != back,
                            _ => false,
                        } { todo.push((m, e, gate)); }
                    }
                    _ => {}
                }
            } }
        }
    }
    false
}

/// The direction from mover a to mover b in the same row or column.
fn toward(g: &Geo, a: usize, b: usize) -> u8 {
    let (a, b) = (g.movers[a], g.movers[b]);
    if b.0 > a.0 { 0 } else if b.1 > a.1 { 1 } else if b.0 < a.0 { 2 } else { 3 }
}

/// Can the supply outside put an item into port block t from side s?
fn port_ok(t: T, s: u8, big: bool) -> bool {
    if big { return matches!(t, Wild | Span(1, _)); }
    match t { Wild | Junction | Router | Dist | Sorter(..) | Gate(_) | Span(..) => true, Belt(_, r) => r != s, Unloader(_) => false }
}

/// Most items a second, in hundredths, that go through a mover in the long run (source: README.md, cut C).
fn cap(t: T) -> Option<i64> {
    match t { Unloader(_) => Some(1100), Belt(0, _) => Some(600), Belt(1 | 2, _) => Some(1300), Span(0, to) if to != 99 => Some(1136), Span(1, to) if to != 99 => Some(3000), _ => None }
}

/// Least total weight on a way from any start to every node; an edge costs the weight of the mover it leads into (`into`)
/// or starts from (backwards).
fn dist(edges: &[(u16, u16)], starts: impl Iterator<Item = u16>, w: &[i64; 16], back: bool, d: &mut [i64; 384]) {
    let c = |x: u16| if x < 256 { w[(x / 16) as usize] } else { 0 };
    for s in starts { d[s as usize] = c(s); }
    loop {
        let mut more = false;
        for &(a, b) in edges {
            let (a, b) = if back { (b, a) } else { (a, b) };
            let v = d[a as usize] + c(b);
            if v < d[b as usize] { d[b as usize] = v; more = true; }
        }
        if !more { break; }
    }
}

/// The least a print must spend: the n - spare smelters with the cheapest ways at full speed (none can do more).
fn cheapest(n: usize, d: &[i64; 384]) -> i64 {
    let v = &d[SM as usize..SM as usize + n];
    if slack() == 0 { return v.iter().sum(); }
    let mut v = v.to_vec();
    v.sort();
    v[..n - slack() as usize].iter().sum()
}

struct Nets<'a> { coal: &'a [(u16, u16)], sand: &'a [(u16, u16)], sil: &'a [(u16, u16)], start: [u16; 2], exits: u64 }

/// Cut C. Every item a smelter needs, and every silicon it makes, uses each mover on its way once at least. With weights w on
/// the movers the items need demand * (least weight of a way) of weighted throughput; the movers have cap * w.
fn overload(n: usize, nets: &Nets, w: &[i64; 16], t: &[T]) -> bool {
    let room: i64 = t.iter().enumerate().map(|(j, &x)| if w[j] > 0 { w[j] * cap(x).unwrap() } else { 0 }).sum();
    let mut need = 0;
    for (e, s, q) in [(nets.coal, nets.start[0], 150), (nets.sand, nets.start[1], 300)] {
        let mut d = [1 << 40; 384];
        dist(e, [s].into_iter(), w, false, &mut d);
        need += q * cheapest(n, &d);
    }
    let mut d = [1 << 40; 384];
    dist(nets.sil, (0..64).filter(|b| nets.exits >> b & 1 == 1).map(|b| EX + b), w, true, &mut d);
    need += 150 * cheapest(n, &d);
    need > room
}

/// full: try every set of limited movers; else all and each unloader alone.
fn overloaded(n: usize, nets: &Nets, t: &[T], full: bool) -> bool {
    let lim: Vec<usize> = (0..t.len()).filter(|&j| cap(t[j]).is_some()).collect();
    let un: Vec<usize> = lim.iter().copied().filter(|&j| matches!(t[j], Unloader(_) | Belt(0, _) | Span(0, _))).collect();
    if un.is_empty() { return false; }
    let mut w = [0i64; 16];
    for &j in &un { w[j] = 1; }
    if overload(n, nets, &w, t) { return true; }
    if un.len() > 1 { for &j in &un { let mut w = [0i64; 16]; w[j] = 1; if overload(n, nets, &w, t) { return true; } } }
    if full {
        for m in 1u32..1 << lim.len() { let mut w = [0i64; 16]; for (i, &j) in lim.iter().enumerate() { if m >> i & 1 == 1 { w[j] = 1; } } if overload(n, nets, &w, t) { return true; } }
    }
    false
}

/// The optimistic check. Some(exits silicon can use) if every smelter can get both items and get
/// rid of its silicon, fast enough.
fn feasible(g: &Geo, t: &[T], ports: [(u8, u8); 2], cuts: u32, closed: u64) -> Option<(u64, [[u32; 16]; 3])> {
    let ns = g.smelters.len();
    if cuts & 4 == 4 && !powered(g, t) { return None; }
    let few = |m: u32| (m.count_ones() as usize) < ns - spare();
    let mut seen = [[0u32; 16]; 3];
    // the ways matter only if some mover on them is limited
    let limited = t.iter().any(|&x| matches!(x, Unloader(_) | Belt(0, _) | Span(0, 0..=98)));
    let [mut fc, mut fs] = [Flood::new(g, t, COAL, ports), Flood::new(g, t, SAND, ports)];
    for (f, p) in [(&mut fs, ports[1]), (&mut fc, ports[0])] {
        f.record = limited;
        // an unlinked bridge end is fed by a link from outside
        if matches!(t[p.0 as usize], Span(..)) { f.push(p.0, 4, 0) } else { f.enter(p.0, (p.1 + 2) % 4, 0, true) }
        if f.stack.is_empty() { return None; }
        f.run();
        if few(f.smelters) { return None; }
    }
    let mut f = Flood::new(g, t, SILICON, ports);
    f.closed = closed;
    // only a smelter that gets both makes silicon
    let fed = fc.smelters & fs.smelters;
    if few(fed) { return None; }
    for s in 0..ns { if fed >> s & 1 == 1 { f.craft(s as u8); } }
    f.run();
    (seen[COAL as usize], seen[SAND as usize], seen[SILICON as usize]) = (fc.seen, fs.seen, f.seen);
    let mut nets = Nets { coal: &fc.edges, sand: &fs.edges, sil: &f.edges, start: [fc.start, fs.start], exits: 0 };
    let mut exits = f.exits;
    if exits == 0 { return None; }
    // which smelters get to an exit in e
    let ends = |e: u64| { let mut d = [1 << 40; 384]; dist(nets.sil, (0..64).filter(|b| e >> b & 1 == 1).map(|b| EX + b), &[0; 16], true, &mut d); !few((0..ns).filter(|&i| fed >> i & 1 == 1 && d[SM as usize + i] == 0).fold(0, |a, i| a | 1 << i)) };
    if !ends(exits) { return None; }
    let bits = seen.map(|v| v.iter().enumerate().fold(0u32, |a, (j, x)| if *x != 0 { a | 1 << j } else { a }));
    // bit 16: keep prints that are the same as another one
    let same = cuts & 16 == 0;
    if same && (bits[0] | bits[1] | bits[2]).count_ones() as usize != t.len() { return None; }
    let l = (0..64u32).filter(|&b| exits >> b & 1 == 1 && leaks(g, t, ports, &bits, ((b / 4) as u8, (b % 4) as u8))).fold(0u64, |a, b| a | 1 << b);
    exits &= !l;
    if exits == 0 || l != 0 && !ends(exits) { return None; }
    // A block that no item can enter is the same as a node or an empty tile: that print is
    // counted with the tile inert.
    if same && t.iter().enumerate().any(|(j, x)| match *x {
        // A sorter set to an item that never comes is a sorter set to nothing.
        Sorter(i, _) if i < 3 => bits[i as usize] >> j & 1 == 0,
        // An armored conveyor without a block at its sides that it would refuse is a titanium one.
        Belt(2, r) => [1, 3].iter().all(|e| match g.side[j][((r + e) % 4) as usize] {
            None | Some(Cell::Inert) => true,
            Some(Cell::Smelter(_)) => false,
            Some(Cell::Mover(m)) => matches!(t[m as usize], Belt(0..=2, _)),
        }),
        _ => false,
    }) { return None; }
    nets.exits = exits;
    if cuts & 1 == 1 && overloaded(ns, &nets, t, !t.contains(&Wild)) { return None; }
    Some((exits, seen))
}

/// Cut E, only for finished prints. What an instant block or an unloader does with everything that can get to it:
/// two settings with the same list act the same in every tick, so only the first setting is kept.
fn acts(g: &Geo, t: &[T], ports: [(u8, u8); 2], seen: &[[u32; 16]; 3], j: usize, x: T) -> Vec<u8> {
    let mut out = vec![];
    // may the thing at side e take item i moving in direction e, n gates passed?
    let takes = |e: u8, i: u8, n: u8| match g.side[j][e as usize] {
        None => !ports.contains(&(j as u8, e)),
        Some(Cell::Smelter(_)) => i != SILICON,
        Some(Cell::Inert) => false,
        Some(Cell::Mover(m)) => Flood::new(g, t, i, ports).accepts(m, e, n, false),
    };
    match x {
        Sorter(..) | Gate(_) => for i in 0..3u8 { for d in 0..4u8 { for n in 0..2u8 { if seen[i as usize][j] >> (d * 3 + n) & 1 == 1 {
            let (a, b, l, r) = (takes(d, i, n + 1), takes((d + 3) % 4, i, n + 1), takes((d + 1) % 4, i, n + 1), 0);
            // first choice, then the pair; the turn of a pair starts with the right side in a sorter, the left in a gate
            let pair = |first: u8| match (b, l) { (false, false) => 0, (true, false) => 1, (false, true) => 2, _ => first } + r;
            match x {
                Sorter(k, inv) => if (k == i) != inv { out.extend([a as u8, 0]) } else { let p = pair(3); out.extend([if p == 0 { 0 } else { p + 1 }, 0]) },
                Gate(u) => { let p = pair(4); let p = if p == 0 { 0 } else { p + 1 }; let s = a as u8;
                    let v = if u { [p, s] } else { [s, p] };
                    out.extend(if v[0] == 0 { [v[1], 0] } else { v }) }
                _ => {}
            }
        } } } },
        Unloader(k) => for i in 0..3u8 { if k == 3 || k == i {
            let gives = |e: usize| match g.side[j][e] { Some(Cell::Smelter(_)) => true, Some(Cell::Mover(m)) => matches!(t[m as usize], Belt(3, _)), _ => false };
            let who = |e: usize| match g.side[j][e] { Some(Cell::Smelter(s)) => s as usize, _ => 100 + e };
            if (0..4).any(|a| gives(a) && (0..4).any(|b| who(a) != who(b) && takes(b as u8, i, 0))) { out.push(i); }
        } },
        _ => {}
    }
    out
}

/// Is every sorter, gate and unloader the first of its kind that does what it does? An unloader that never moves anything counts
/// as an inert tile.
fn first_of_kind(g: &Geo, t: &[T], ports: [(u8, u8); 2], seen: &[[u32; 16]; 3]) -> bool {
    const KIND: [T; 10] = [Sorter(3, true), Sorter(3, false), Gate(false), Gate(true), Sorter(2, false), Sorter(2, true), Sorter(0, false), Sorter(0, true), Sorter(1, false), Sorter(1, true)];
    (0..t.len()).all(|j| match t[j] {
        Sorter(..) | Gate(_) => { let a = acts(g, t, ports, seen, j, t[j]); KIND.iter().take_while(|&&y| y != t[j]).all(|&y| acts(g, t, ports, seen, j, y) != a) }
        Unloader(3) => acts(g, t, ports, seen, j, t[j]).len() > 1,
        Unloader(_) => acts(g, t, ports, seen, j, t[j]).len() == 1,
        _ => true,
    })
}

/// Cut N: a node has 10 links. If only one tile can be a node, every smelter and every sending phase conveyor that doesn't touch
/// it needs a link of its own, and the grid needs one, unless the grid's node stands beside it, which takes an edge tile.
/// Each sending phase conveyor must also be in range of some tile that can be a node.
fn powered(g: &Geo, t: &[T]) -> bool {
    let near = |a: (i32, i32), p: (i32, i32), z: i32| { let (dx, dy) = ((p.0 - a.0).max(a.0 - p.0 - z + 1).max(0), (p.1 - a.1).max(a.1 - p.1 - z + 1).max(0)); dx + dy == 1 };
    let reach = |a: (i32, i32), p: (i32, i32), z: i32| {
        let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + z)).max(0);
        let (dx, dy) = (gap(2 * a.0 + 1, p.0), gap(2 * a.1 + 1, p.1));
        dx * dx + dy * dy < 144
    };
    let sends = |j: usize| matches!(t[j], Span(1, to) if to != 99);
    if (0..t.len()).any(|j| sends(j) && !g.inert.iter().any(|&a| reach(a, g.movers[j], 1))) { return false; }
    if g.inert.len() > 1 { return true; }
    let a = g.inert[0];
    let users = g.smelters.iter().filter(|&&p| !near(a, p, 2)).count().saturating_sub(spare()) + (0..t.len()).filter(|&j| sends(j) && !near(a, g.movers[j], 1)).count();
    let all = g.movers.iter().chain(&g.inert).chain(&g.smelters);
    let (w, h) = (all.clone().map(|p| p.0).max().unwrap(), all.map(|p| p.1).max().unwrap());
    let (w, h) = (w.max(g.smelters.iter().map(|p| p.0 + 1).max().unwrap()), h.max(g.smelters.iter().map(|p| p.1 + 1).max().unwrap()));
    users <= if a.0 == 0 || a.1 == 0 || a.0 == w || a.1 == h { 10 } else { 9 }
}

/// Cut P: every smelter, and every phase conveyor that sends, needs a node: beside it or within laser range (`linkValid`: the
/// edge less than 6 tiles from the node's centre). Only inert tiles can be nodes.
fn lit(g: &Geo) -> bool {
    g.smelters.iter().filter(|&&(x, y)| !g.inert.iter().any(|&(a, b)| {
        let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + 2)).max(0);
        let (dx, dy) = (gap(2 * a + 1, x), gap(2 * b + 1, y));
        dx * dx + dy * dy < 144
    })).count() <= spare()
}

fn types(g: &Geo, j: usize) -> Vec<T> {
    if g.dist.iter().any(|d| d.contains(&(j as u8))) { return vec![Dist]; }
    let single = |m: usize| !g.dist.iter().any(|d| d.contains(&(m as u8)));
    let mut v = vec![Junction, Router, Gate(false), Gate(true)];
    for i in 0..4 { v.push(Sorter(i, false)); v.push(Sorter(i, true)); v.push(Unloader(i)); }
    for b in 0..4 { for r in 0..4 { v.push(Belt(b, r)); } }
    for kd in 0..2 {
        v.push(Span(kd, 99));
        for m in 0..g.movers.len() { if m != j && single(m) {
            let (p, q) = (g.movers[j], g.movers[m]);
            let d = if p.0 == q.0 { (p.1 - q.1).abs() } else if p.1 == q.1 { (p.0 - q.0).abs() } else { 99 };
            if d <= RANGE[kd as usize] { v.push(Span(kd, m as u8)); }
        } }
    }
    v
}

fn links_ok(t: &[T]) -> bool {
    t.iter().enumerate().all(|(j, x)| match *x {
        Span(k, to) if to != 99 => match t[to as usize] { Wild => true, Span(k2, t2) => k2 == k && t2 as usize != j, _ => false },
        _ => true,
    })
}

/// The design as sim2 (and tests/fixtures/banks) writes it.
fn design(g: &Geo, t: &[T], ports: [(u8, u8); 2], exits: u64, order: &[usize]) -> Print {
    let (ns, nm) = (g.smelters.len(), g.movers.len());
    let mut p = Print { want: 1.5 * (ns - spare()) as f64, ..Print::default() };
    let node = *g.inert.iter().min_by_key(|n| g.smelters.iter().map(|s| (s.0 - n.0).abs().max((s.1 - n.1).abs())).max()).unwrap();
    for &i in order {
        let mut return_to = false;
        let tile = if i < ns { let mut q = Place::new(Block::Smelter, g.smelters[i].0, g.smelters[i].1, 0); if DARK.load(Ordering::Relaxed) == i { q.hint = 1 << 31; } q }
        else if i == ns + nm {
            let mut q = Place::new(Block::Node, node.0, node.1, 0);
            let near = |x: i32, y: i32, s: i32| (node.0 >= x - 1 && node.0 <= x + s && node.1 >= y && node.1 < y + s) || (node.1 >= y - 1 && node.1 <= y + s && node.0 >= x && node.0 < x + s);
            let mut l: Vec<(i32, i32)> = g.smelters.iter().copied().filter(|&(x, y)| !near(x, y, 2)).collect();
            for (j, x) in t.iter().enumerate() { if let Span(1, to) = x { if *to != 99 && !near(g.movers[j].0, g.movers[j].1, 1) { l.push(g.movers[j]); } } }
            q.links = Some(l);
            q
        } else {
            let j = i - ns;
            let (x, y) = g.movers[j];
            let (b, r, item, to) = match t[j] {
                Belt(b, r) => ([Block::Conveyor, Block::Titanium, Block::Armored, Block::Plastanium][b as usize], r, 3, 99),
                Junction => (Block::Junction, 0, 3, 99),
                Span(k, to) => (if k == 0 { Block::Bridge } else { Block::Phase }, 0, 3, to),
                Sorter(i, inv) => (if inv { Block::InvertedSorter } else { Block::Sorter }, 0, i, 99),
                Router => (Block::Router, 0, 3, 99),
                Dist => { if g.dist.iter().any(|d| d[0] == j as u8) { p.tiles.push(Place::new(Block::Distributor, x, y, 0)); } return_to = true; (Block::Router, 0, 3, 99) }
                Gate(u) => (if u { Block::Underflow } else { Block::Overflow }, 0, 3, 99),
                Unloader(i) => (Block::Unloader, 0, i, 99),
                Wild => (Block::Unknown, 0, 3, 99),
            };
            let mut q = Place::new(b, x, y, r as usize);
            if item < 3 { q.item = Some(item); }
            if to != 99 { q.to = Some(g.movers[to as usize]); }
            q
        };
        if !return_to { p.tiles.push(tile); }
    }
    for (i, &(j, d)) in ports.iter().enumerate() {
        let (x, y) = g.movers[j as usize];
        p.inlets.push(Inlet { item: [COAL, SAND][i], x, y, from: d as usize, rate: [1.5, 3.0][i] * (ns - spare()) as f64 });
    }
    for j in 0..nm { for d in 0..4 { if exits >> (j * 4 + d) & 1 == 1 { p.outlets.push(Outlet { x: g.movers[j].0, y: g.movers[j].1, side: d }); } } }
    p.nodes.push(node);
    p
}

/// The print with supply and sinks: a titanium conveyor outside pushes into each inlet; an
/// unlinked bridge or phase end, and any inlet above 11/s, is fed by a bridge or phase
/// conveyor two tiles out, with its own power; a titanium conveyor takes from each outlet.
/// ideal: the grid also powers every smelter and phase conveyor directly, wherever the nodes are.
fn site(p: &Print, rate: [f64; 2], ideal: bool) -> Site {
    let mut s = Site { places: p.tiles.clone(), ..Site::default() };
    let at = |x: i32, y: i32, d: usize, n: i32| (x + D4[d].0 * n, y + D4[d].1 * n);
    let mut backs = vec![];
    for i in &p.inlets {
        let t = p.tiles.iter().position(|t| { let z = t.block.size(); (t.x..t.x + z).contains(&i.x) && (t.y..t.y + z).contains(&i.y) }).unwrap();
        let (b, linked) = (p.tiles[t].block, p.tiles[t].to.is_some());
        let back = (i.from + 2) % 4;
        let span = matches!(b, Block::Bridge | Block::Phase) && (!linked || i.rate > 11.0);
        // the second of two inlets on one side of one block stands further out
        let more = if s.places.len() > p.tiles.len() && p.inlets[0].x == i.x && p.inlets[0].y == i.y && p.inlets[0].from == i.from { 2 } else { 0 };
        let o = at(i.x, i.y, i.from, if span { 2 + more } else { 1 });
        let mut q = Place::new(if span { b } else { Block::Titanium }, o.0, o.1, back);
        if span { q.to = Some((i.x, i.y)); s.grid.push(s.places.len()); }
        s.places.push(q);
        let r = rate[(i.item == SAND) as usize];
        let most = if span && b == Block::Phase { 30.0 } else { 11.0 };
        let r = if r > 0.0 { r.min(most) } else { most };
        backs.push((s.places.len() - 1, at(o.0, o.1, i.from, 1), back, i.item, r));
    }
    for o in &p.outlets {
        let q = at(o.x, o.y, o.side, 1);
        s.places.push(Place::new(Block::Titanium, q.0, q.1, o.side));
    }
    for (e, q, r, item, rate) in backs { s.places.push(Place::new(Block::Conveyor, q.0, q.1, r)); s.feeds.push(Feed { entry: e, back: s.places.len() - 1, item, rate }); }
    for o in &p.outlets { let q = at(o.x, o.y, o.side, 2); s.places.push(Place::new(Block::Void, q.0, q.1, o.side)); }
    let n = p.tiles.iter().position(|t| t.block == Block::Node).unwrap();
    s.grid.insert(0, n);
    if ideal { for (i, t) in p.tiles.iter().enumerate() { if t.block.uses_power() { s.grid.push(i); } } }
    s
}

/// What one site does in the end, followed exactly (`drift`) with Float timing in the neighbour order given.
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Debug)]
enum End { /// repeats exactly with every smelter at full speed and nothing but silicon out
    Works, /// the same, but coal or sand got out at first
    LeaksFirst, /// repeats exactly: coal or sand leaves for ever
    Leaks, /// repeats exactly: smelters stand still for ever
    Stops, /// no exact repeat within the budget, no pause in the second half
    OpenGood, /// no exact repeat within the budget, still pauses or leaks
    OpenBad, Invalid }
fn follow(s: &Site, nb: Neighbors, limit: u64, budget: u64) -> (End, Vec<bool>) {
    let o = Options { neighbors: nb, exact_clock: true, ..Options::default() };
    let Ok(w) = World::new(s, &o) else { return (End::Invalid, vec![]) };
    if !w.powered().iter().all(|&x| x) { return (End::Invalid, vec![]); }
    let d = sim2::drift::drift(w, limit, budget, true);
    let used = d.end.as_ref().unwrap().voids().iter().map(|v| v.iter().sum::<u64>() > 0).collect();
    (match (&d.repeat, d.leak) {
        (Some(r), _) if r.leaked > 0 => End::Leaks,
        (Some(r), _) if r.idle.iter().any(|&i| i > 0) => End::Stops,
        (Some(_), None) => End::Works,
        (Some(_), Some(_)) => End::LeaksFirst,
        (None, None) if d.idle_after(d.ticks / 2) == 0 => End::OpenGood,
        _ => End::OpenBad,
    }, used)
}

fn text(t: &[T]) -> String { t.iter().map(|x| format!("{x:?}")).collect::<Vec<_>>().join(" ").replace(", ", ",") }

/// check: reads prints in the text form of check.py and says whether the static filter keeps them.
fn check(path: &str) {
    for l in std::fs::read_to_string(path).unwrap().lines() {
        let f: Vec<&str> = l.split('|').collect();
        let n = |s: &str| -> Vec<i32> { s.split_whitespace().map(|x| x.parse().unwrap()).collect() };
        let (box_, sm, ports) = (n(f[1]), n(f[2]), n(f[4]));
        let sm: Vec<(i32, i32)> = sm.chunks(2).map(|c| (c[0], c[1])).collect();
        let (mut at, mut ty) = (vec![], vec![]);
        for m in f[3].split(';') { let v: Vec<&str> = m.split_whitespace().collect(); let u = |i: usize| -> u8 { v[i].parse().unwrap() };
            at.push((u(0) as i32, u(1) as i32));
            ty.push(match v[2] { "belt" => Belt(u(3), u(4)), "junction" => Junction, "span" => Span(u(3), u(4)), "sorter" => Sorter(u(3), u(4) == 1), "router" => Router, "gate" => Gate(u(3) == 1), "unloader" => Unloader(u(3)), x => panic!("{x}") });
        }
        // the geometry may come out mirrored or turned: build it directly from the print
        let g = geo_of(box_[0], box_[1], &sm, &at, &[]);
        let big = bigs(sm.len());
        let ports = [(ports[0] as u8, ports[1] as u8), (ports[2] as u8, ports[3] as u8)];
        // too many ways to fill bigger boxes
        let listed = if box_[0] * box_[1] - 4 * sm.len() as i32 > 12 { "not looked up".to_string() } else { geos(box_[0], box_[1], sm.len()).iter().any(|h| h.canon == g.canon).to_string() };
        println!("{}: listed {} ports ok {} static {:?} types listed {}", f[0], listed, (0..2).all(|i| port_ok(ty[ports[i].0 as usize], ports[i].1, big[i])),
            feasible(&g, &ty, ports, 7, 0).map(|(e, seen)| { print!("first of kind {} lit {} ", first_of_kind(&g, &ty, ports, &seen), lit(&g)); e }).map(|e| (0..64u32).filter(|&b| e >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>()), (0..ty.len()).all(|j| types(&g, j).contains(&ty[j])));
    }
}


/// Add up to 8 numbers per block of jobs; the progress file has one line for each finished block.
const COUNTS: [&str; 12] = ["jobs", "static", "kept", "runs", "leaks", "stops", "leaks first only", "open bad", "open good", "works", "nodes", "prints"];
/// The same places with LAZY: finished prints, traps, runs, leaks, stops, runs without a verdict, open tiles in failed runs, survivors, nodes.
const LAZY: [&str; 12] = ["jobs", "finished", "traps", "runs", "leaks", "stops", "static dead", "no verdict", "open tiles", "survivors", "nodes", "stops without exact repeat"];

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    for (v, n, d) in [(&SPARE, "SPARE", 0), (&ABOVE, "ABOVE", 0), (&DARK, "DARK", 99)] { v.store(std::env::var(n).map_or(d, |x| x.parse().unwrap()), Ordering::Relaxed); }
    if a[0] == "check" { return check(&a[1]); }
    if a[0] == "rate" { return rate(&a[1..]); }
    if a[0] == "one" {
        // one ROW/ROW/... CJ CS SJ SS: one drawing (top row first; capitals smelters, small letters open tiles in reading order from
        // the bottom, dots nodes or empty) with its coal and sand inlets (mover, side)
        let rows: Vec<Vec<char>> = a[1].split('/').rev().map(|r| r.chars().collect()).collect();
        let (mut sm, mut mv) = (vec![], vec![]);
        let mut seen = std::collections::HashSet::new();
        for (y, r) in rows.iter().enumerate() { for (x, &c) in r.iter().enumerate() {
            if c.is_ascii_uppercase() && seen.insert(c) { sm.push((x as i32, y as i32)); }
            if c.is_ascii_lowercase() { mv.push((x as i32, y as i32)); }
        } }
        let n: Vec<u8> = a[2..6].iter().map(|x| x.parse().unwrap()).collect();
        let g = geo_of(rows[0].len() as i32, rows.len() as i32, &sm, &mv, &[]);
        let mut c = [0u64; 12];
        let env = |n: &str, d: usize| std::env::var(n).map_or(d, |x| x.parse().unwrap());
        let big = [1.5 * sm.len() as f64 > 11.0, 3.0 * sm.len() as f64 > 11.0];
        let t = std::time::Instant::now();
        Lazy { g: &g, ports: [(n[0], n[1]), (n[2], n[3])], cuts: env("CUTS", 15) as u32, place: env("PLACE", 0), few: env("FEW", 4), every: env("EVERY", 1), again: env("AGAIN", 0) == 1, c: &mut c, good: &mut |p, x| println!("SURVIVES {x}\n{}", p.json()), found: vec![] }.start(big);
        println!("{}; {:.1} s", LAZY.iter().zip(c).skip(1).map(|(a, b)| format!("{a} {b}")).collect::<Vec<_>>().join(", "), t.elapsed().as_secs_f64());
        return;
    }
    let (k, w, h): (usize, i32, i32) = (a[0].parse().unwrap(), a[1].parse().unwrap(), a[2].parse().unwrap());
    let threads: usize = a.get(3).map_or(4, |x| x.parse().unwrap());
    let limit: f64 = a.get(4).map_or(f64::MAX, |x| x.parse().unwrap());
    // where finished blocks and survivors go
    let dir = a.get(5).cloned();
    // which cuts: 1 throughput, 2 same action, 4 laser range, 8 corners. Default all.
    let cuts: u32 = std::env::var("CUTS").map_or(15, |x| x.parse().unwrap());
    let (list, dry, mono) = (std::env::var("LIST").is_ok(), std::env::var("STATIC").is_ok(), std::env::var("MONO").is_ok());
    let shared = std::env::var("SHARED").map_or(true, |x| x != "0");
    let lazy = std::env::var("LAZY").map_or(true, |x| x != "0");
    let every: usize = std::env::var("EVERY").map_or(2, |x| x.parse().unwrap());
    let again = std::env::var("AGAIN").is_ok();
    let few: usize = std::env::var("FEW").map_or(3, |x| x.parse().unwrap());
    let place: usize = std::env::var("PLACE").map_or(0, |x| x.parse().unwrap());
    let nplace: usize = std::env::var("PLACES").map_or(3, |x| x.parse().unwrap());
    let mut start = std::time::Instant::now();
    let gs: Vec<Geo> = geos(w, h, k).into_iter().filter(|g| cuts & 4 == 0 || lit(g)).collect();
    let big = bigs(k);
    // jobs: geometry x coal port x sand port
    let raw: Vec<(usize, [(u8, u8); 2])> = gs.iter().enumerate().flat_map(|(i, g)| {
        let ports: Vec<(u8, u8)> = (0..g.movers.len()).flat_map(|j| (0..4).filter(|&d| g.side[j][d].is_none()).map(|d| (j as u8, d as u8)).collect::<Vec<_>>()).collect();
        let mut v = vec![];
        // A phase inlet takes its items from the link and gives none to the side they come from, and its other outer side is no
        // outlet (coal or sand would leave): at a corner the two sides are one print.
        let twice = |i: usize, p: (u8, u8)| cuts & 8 == 8 && big[i] && ports.iter().any(|q| q.0 == p.0 && q.1 < p.1);
        for &c in &ports { for &s in &ports {
            if twice(0, c) || twice(1, s) { continue; }
            // both inlets in one block, from one side: counted once. (30/s a block would rule this out from k = 7 on; SHARED=0 does.)
            if c.0 == s.0 && (c != s || !shared || !big[1]) { continue; }
            if c.0 != s.0 && g.dist.iter().any(|d| d.contains(&c.0) && d.contains(&s.0)) { continue; }
            if (0..2).any(|i| big[i] && g.dist.iter().any(|d| d.contains(&[c, s][i].0))) { continue; }
            v.push((i, [c, s]));
        } }
        v
    }).collect();
    let mut jobs = raw.clone();
    let mut r = 88172645463325252u64;
    for i in (1..jobs.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; jobs.swap(i, (r % (i as u64 + 1)) as usize); }
    // BRUTE=N: N random whole prints a thread, simulated without any filter. Whatever works must pass the filter.
    if let Ok(x) = std::env::var("BRUTE") {
        let total: u64 = x.parse().unwrap();
        let (good, bad, all) = (AtomicUsize::new(0), AtomicUsize::new(0), AtomicUsize::new(0));
        std::thread::scope(|sc| { for q in 0..threads as u64 { let (gs, jobs, good, bad, all, start) = (&gs, &raw, &good, &bad, &all, &start); sc.spawn(move || {
            let mut r = 88172645463325252u64 ^ (q + 1 + std::env::var("SEED").map_or(0, |x| x.parse::<u64>().unwrap()) * 64) << 20;
            let mut die = |n: usize| { r ^= r << 13; r ^= r >> 7; r ^= r << 17; (r >> 11) as usize % n };
            for _ in 0..total {
                if start.elapsed().as_secs_f64() > limit { break; }
                let (gi, ports) = jobs[die(jobs.len())];
                let g = &gs[gi];
                let t: Vec<T> = (0..g.movers.len()).map(|j| { let v: Vec<T> = types(g, j).into_iter().filter(|&t| (0..2).all(|i| ports[i].0 as usize != j || port_ok(t, ports[i].1, big[i]))).collect(); if v.is_empty() { Wild } else { v[die(v.len())] } }).collect();
                if t.contains(&Wild) || !links_ok(&t) { continue; }
                let sides: Vec<u64> = (0..t.len()).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| g.side[j][d].is_none() && !ports.contains(&(j as u8, d as u8))).map(|(j, d)| 1u64 << (j * 4 + d)).collect();
                let e: u64 = sides.iter().filter(|_| die(2) == 0).sum();
                if e == 0 { continue; }
                all.fetch_add(1, Ordering::Relaxed);
                let order: Vec<usize> = (0..=g.smelters.len() + t.len()).collect();
                if fails(g, &t, ports, e, &order) { continue; }
                good.fetch_add(1, Ordering::Relaxed);
                let shut = sides.iter().sum::<u64>() & !e;
                if feasible(g, &t, ports, 17, shut).is_none_or(|(x, _)| x & e == 0) { bad.fetch_add(1, Ordering::Relaxed); println!("REFUSED ports {ports:?} open {:?} smelters {:?} movers {:?}: {}", (0..64u32).filter(|&b| e >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, text(&t)); }
            }
        }); } });
        println!("{k} smelters, silicon of {}, {w}x{h}: {} random prints simulated, {} work, {} of them refused by the filter; {:.0}s", k - spare(), all.into_inner(), good.into_inner(), bad.into_inner(), start.elapsed().as_secs_f64());
        return;
    }
    let comp = std::env::var("COMPARE").is_ok();
    #[allow(non_snake_case)]
    let BLOCK: usize = if comp { 1 } else { 8 };
    let blocks = jobs.len().div_ceil(BLOCK);
    let mut done = vec![false; blocks];
    let mut sum = [0u64; 12];
    let mut spent = 0.0;
    let log = dir.as_ref().map(|d| {
        std::fs::create_dir_all(d).unwrap();
        let p = format!("{d}/progress.txt");
        for l in std::fs::read_to_string(&p).unwrap_or_default().lines() {
            let v: Vec<&str> = l.split_whitespace().collect();
            if v.len() != 15 || v[14] != "." { continue; }
            let b: usize = v[0].parse().unwrap();
            if std::mem::replace(&mut done[b], true) { continue; }
            for i in 0..12 { sum[i] += v[i + 1].parse::<u64>().unwrap(); }
            spent += v[13].parse::<f64>().unwrap();
        }
        std::fs::OpenOptions::new().create(true).append(true).open(p).unwrap()
    });
    let todo: Vec<usize> = (0..blocks).filter(|&b| !done[b]).collect();
    eprintln!("k={k} {w}x{h}: {} geometries, {} port choices, {} of {blocks} blocks to do, set up in {:.0}s", gs.len(), jobs.len(), todo.len(), start.elapsed().as_secs_f64());
    start = std::time::Instant::now();
    let start = start;
    let tally = Mutex::new([0u64; 8]);
    let (n, sh) = (AtomicUsize::new(0), Mutex::new((sum, spent, log, 0usize)));
    std::thread::scope(|sc| { for _ in 0..threads { sc.spawn(|| loop {
        let q = n.fetch_add(1, Ordering::Relaxed);
        if q >= todo.len() || start.elapsed().as_secs_f64() > limit { break; }
        let b = todo[q];
        let t0 = std::time::Instant::now();
        let mut c = [0u64; 12];
        for &(gi, ports) in &jobs[b * BLOCK..((b + 1) * BLOCK).min(jobs.len())] {
            c[0] += 1;
            if comp { let mut m = [0; 8]; compare(&gs[gi], ports, big, few, every, &mut m); let mut l = tally.lock().unwrap(); for i in 0..8 { l[i] += m[i]; } continue; }
            if lazy {
                let mut z = Lazy { g: &gs[gi], ports, cuts, place, few, every, again, c: &mut c, good: &mut |p, x| {
                    let mut l = sh.lock().unwrap();
                    l.3 += 1;
                    println!("SURVIVES {}: {x}", l.3);
                    if let Some(d) = &dir { let id = std::fs::read_dir(d).unwrap().count(); p.name = format!("k{k}-{w}x{h}-{id}"); std::fs::write(format!("{d}/open-{id}.json"), p.json()).unwrap(); }
                }, found: vec![] };
                z.start(big);
                continue;
            }
            job(&gs[gi], ports, big, cuts, mono, &mut c, &mut |g, t, exits, c| {
                if list { let _l = sh.lock().unwrap(); println!("KEPT ports {:?} exits {:?} smelters {:?} movers {:?}: {}", ports, (0..64u32).filter(|&b| exits >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, text(t)); }
                if !dry { judge(g, t, ports, exits, nplace, c, &mut |p, e| {
                    let mut l = sh.lock().unwrap();
                    l.3 += 1;
                    println!("SURVIVES {e:?} {}: {}", l.3, text(t));
                    if let Some(d) = &dir { let id = std::fs::read_dir(d).unwrap().count(); p.name = format!("k{k}-{w}x{h}-{id}"); std::fs::write(format!("{d}/{e:?}-{id}.json"), p.json()).unwrap(); }
                }); }
            });
        }
        let s = t0.elapsed().as_secs_f64();
        let mut l = sh.lock().unwrap();
        for i in 0..12 { l.0[i] += c[i]; }
        l.1 += s;
        if let Some(f) = &mut l.2 { use std::io::Write; writeln!(f, "{b} {} {s:.2} .", c.map(|x| x.to_string()).join(" ")).unwrap(); }
    }); } });
    if comp {
        let v = *tally.lock().unwrap();
        println!("k={k} {w}x{h}: {} of {} port choices, uncut prints {}, in a surviving set {}, not in one or cut {}, surviving sets without cuts {}, with cuts {}, prints not in one that pass in the fixed placement order {} (all but {} fail in another), VIOLATIONS {}; {:.0}s",
            n.load(Ordering::Relaxed).min(jobs.len()), jobs.len(), v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7], start.elapsed().as_secs_f64());
        return;
    }
    let l = sh.into_inner().unwrap();
    println!("k={k} {w}x{h} area {} free {}: {} geometries, {} of {} port choices, {}: {}; {:.0} core s, this run {:.0}s", w * h, w * h - 4 * k as i32, gs.len(), l.0[0], jobs.len(),
        if l.0[0] as usize == jobs.len() { "complete" } else { "NOT COMPLETE" }, (if lazy { LAZY } else { COUNTS }).iter().zip(l.0).skip(1).map(|(a, b)| format!("{a} {b}")).collect::<Vec<_>>().join(", "), l.1, start.elapsed().as_secs_f64());
}

/// All finished prints of one geometry and port choice that no cut drops.
fn job(g: &Geo, ports: [(u8, u8); 2], big: [bool; 2], cuts: u32, mono: bool, c: &mut [u64; 12], f: &mut dyn FnMut(&Geo, &[T], u64, &mut [u64; 12])) {
    let nm = g.movers.len();
    let ts: Vec<Vec<T>> = (0..nm).map(|j| types(g, j).into_iter().filter(|&t| (0..2).all(|i| ports[i].0 as usize != j || port_ok(t, ports[i].1, big[i]))).collect()).collect();
    let mut t: Vec<T> = ts.iter().map(|x| if x[..] == [Dist] { Dist } else { Wild }).collect();
    if feasible(g, &t, ports, cuts, 0).is_none() { return; }
    let dom: Vec<(usize, Vec<T>)> = ts.into_iter().enumerate().filter(|(_, v)| v[..] != [Dist]).collect();
    // Fail first: before each choice, drop the types that `feasible` refuses with all open movers
    // wild, then fill the mover with the fewest left. Since wild only allows more, no print is lost.
    fn go(g: &Geo, mut dom: Vec<(usize, Vec<T>)>, t: &mut Vec<T>, ports: [(u8, u8); 2], cuts: u32, mono: bool, c: &mut [u64; 12], f: &mut dyn FnMut(&Geo, &[T], u64, &mut [u64; 12])) {
        c[10] += 1;
        if dom.is_empty() {
            let Some((e, seen)) = feasible(g, t, ports, cuts, 0) else { return };
            c[1] += 1;
            if mono && c[1] % 97 == 1 { for m in 0u32..1 << t.len() {
                let y: Vec<T> = (0..t.len()).map(|j| if m >> j & 1 == 1 && t[j] != Dist { Wild } else { t[j] }).collect();
                assert!(feasible(g, &y, ports, cuts, 0).is_some(), "not monotone: {} / {}", text(t), text(&y));
            } }
            if cuts & 2 == 2 && !first_of_kind(g, t, ports, &seen) { return; }
            c[2] += 1;
            f(g, t, e, c);
            return;
        }
        for (j, v) in dom.iter_mut() {
            v.retain(|&x| { t[*j] = x; links_ok(t) && feasible(g, t, ports, cuts, 0).is_some() });
            t[*j] = Wild;
            if v.is_empty() { return; }
        }
        let best = (0..dom.len()).min_by_key(|&i| dom[i].1.len()).unwrap();
        let (j, v) = dom.swap_remove(best);
        for x in v { t[j] = x; go(g, dom.clone(), t, ports, cuts, mono, c, f); }
        t[j] = Wild;
    }
    go(g, dom, &mut t, ports, cuts, mono, c, f);
}

/// Every choice of outlets, with the supply more than enough (phase inlets 30/s, others 11/s). A choice fails if in each of
/// `places` placement orders some neighbour order ends in a leak or a stop that repeats exactly for ever. An outlet that nothing
/// came to in such a run makes no difference: the choices without it fail the same way.
fn judge(g: &Geo, t: &[T], ports: [(u8, u8); 2], exits: u64, places: usize, c: &mut [u64; 12], good: &mut dyn FnMut(&mut Print, End)) {
    let (ns, nm) = (g.smelters.len(), g.movers.len());
    let bits: Vec<u32> = (0..64).filter(|&b| exits >> b & 1 == 1).collect();
    let base: Vec<usize> = (0..=ns + nm).collect();
    let mut orders = vec![base.clone(), base.iter().rev().copied().collect(), [(ns..=ns + nm).collect::<Vec<_>>(), (0..ns).collect()].concat()];
    let mut r = 88172645463325252u64;
    while orders.len() < places { let mut v = base.clone(); for i in (1..v.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; v.swap(i, (r % (i as u64 + 1)) as usize); } orders.push(v); }
    orders.truncate(places);
    let mut sets: Vec<u32> = (1..1u32 << bits.len()).collect();
    sets.sort_by_key(|m| std::cmp::Reverse(m.count_ones()));
    // per placement order: (outlets of a run that failed, those that were used)
    let mut dead: Vec<Vec<(u32, u32)>> = vec![vec![]; places];
    for m in sets {
        c[11] += 1;
        let e: u64 = bits.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, &b)| 1u64 << b).sum();
        let mine: Vec<usize> = (0..bits.len()).filter(|i| m >> i & 1 == 1).collect();
        for (i, o) in orders.iter().enumerate() {
            if dead[i].iter().any(|&(e, u)| m & !e == 0 && u & !m == 0) { continue; }
            let mut p = design(g, t, ports, e, o);
            let mut worst = End::Works;
            let s = site(&p, [0.0, 0.0], true);
            let mut failed = false;
            for (x, nb) in [Neighbors::Placed, Neighbors::Reversed].into_iter().chain((1..12).map(Neighbors::Shuffled)).enumerate() {
                c[3] += 1;
                let mut v = follow(&s, nb, 10_000_000_000, 20_000);
                if v.0 == End::OpenBad { c[3] += 1; v = follow(&s, nb, 10_000_000_000, 400_000); }
                match v.0 {
                    End::Leaks | End::Stops => {
                        if x > 0 || i > 0 {} // counted once a run
                        c[if v.0 == End::Leaks { 4 } else { 5 }] += 1;
                        dead[i].push((m, mine.iter().enumerate().filter(|(j, _)| v.1[*j]).fold(0, |a, (_, &b)| a | 1 << b)));
                        failed = true;
                        break;
                    }
                    End::Invalid => panic!("invalid print {}", text(t)),
                    y => worst = worst.max(y),
                }
            }
            if !failed {
                c[match worst { End::LeaksFirst => 6, End::OpenBad => 7, End::OpenGood => 8, _ => 9 }] += 1;
                good(&mut p, worst);
                break;
            }
        }
    }
}

/// Does the finished print fail in one of the lazy search's scenes, by simulation alone?
fn fails(g: &Geo, t: &[T], ports: [(u8, u8); 2], open: u64, order: &[usize]) -> bool {
    // a supply that is in the range of every rate the print could be asked for
    let k = g.smelters.len() as f64;
    let need = [1.5 * k, 3.0 * k];
    let p = design(g, t, ports, open, order);
    SCENES.iter().any(|&(nb, f)| {
        let st = site(&p, [f[0] * need[0], f[1] * need[1]], true);
        let o = Options { neighbors: nb, exact_clock: true, ..Options::default() };
        let (d, _) = drive(&|| World::new(&st, &o).unwrap());
        late(&d) || d.leak.is_some() || short(&d)
    })
}
/// How many smelters more than the silicon asked for needs (`SPARE`): so many may stand still, or all may run slower.
/// `DARK=i`: smelter i gets no power (99: all do).
static DARK: AtomicUsize = AtomicUsize::new(99);
static SPARE: AtomicUsize = AtomicUsize::new(0);
fn spare() -> usize { SPARE.load(Ordering::Relaxed) }
/// `ABOVE=1`: with m = smelters - SPARE, any rate above (m - 1) * 1.5 silicon/s will do, not only m * 1.5.
static ABOVE: AtomicUsize = AtomicUsize::new(0);
fn above() -> bool { ABOVE.load(Ordering::Relaxed) == 1 }
/// How many smelters' worth of standing still is too much (from this on with `ABOVE`, more than this without).
fn slack() -> u64 { spare() as u64 + above() as u64 }
/// No exact repeat (an unloader's timer drifts on), but in the second half the print misses 1 % or more of one smelter in a run of
/// a million ticks, or 10 % in one of 300,000. Measured, not proved: counted apart.
fn late(d: &sim2::drift::Drift) -> bool {
    let half = d.ticks / 2;
    let idle = d.idle_after(half);
    let miss = idle.saturating_sub(slack() * half);
    // with `ABOVE`: not 0.0075 silicon/s more than one smelter fewer would make
    if above() && d.ticks >= 300_000 && d.repeat.is_none() && d.leak.is_none() && idle + half / 200 >= slack() * half { return true; }
    d.repeat.is_none() && d.leak.is_none() && (d.ticks >= 1_000_000 && miss * 100 >= half || d.ticks >= 300_000 && miss * 10 >= half)
}
/// Follows a print; again with a longer budget if that may decide it.
fn drive(new: &dyn Fn() -> World) -> (sim2::drift::Drift, u64) {
    let d = sim2::drift::drift_to(new(), 100_000_000, 12_000, true, true);
    if !late(&d) && d.leak.is_none() && d.repeat.is_none() && d.end.as_ref().unwrap().trap().is_none() && d.idle_after(d.ticks / 2) + above() as u64 * d.ticks / 20 > slack() * (d.ticks / 2) { return (sim2::drift::drift_to(new(), 100_000_000, 400_000, true, true), 2); }
    (d, 1)
}
/// Above 11/s an inlet must be a phase conveyor: for the least rate asked for (a coal inlet at 10.5 may be anything).
fn bigs(n: usize) -> [bool; 2] {
    let least = 1.5 * (n - slack() as usize) as f64 + if above() { 0.01 } else { 0.0 };
    [least > 11.0, 2.0 * least > 11.0]
}
/// It makes less silicon than asked, for ever.
fn short(d: &sim2::drift::Drift) -> bool { d.repeat.as_ref().is_some_and(|r| { let i = r.idle.iter().sum::<u64>(); i > slack() * r.ticks || above() && i == slack() * r.ticks }) }

/// rate FILE RUNS MINUTES w w ...: what the print makes when asked for w silicon/s, at coal from w and sand from 2 w to what the inlet
/// block carries, each apart, in random neighbour orders, counters and placement orders. Powered only as the print itself links.
/// Prints per w and supply the least rate over the runs (second half of the time) and how many leaked.
fn rate(a: &[String]) {
    let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let (runs, minutes): (u64, u64) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    let ks = p.tiles.iter().filter(|t| t.block == Block::Smelter).count();
    let cap = |i: usize| { let q = &p.inlets[i]; if p.tiles.iter().any(|t| t.block == Block::Phase && t.x == q.x && t.y == q.y) { 30.0 } else { 11.0 } };
    let (c, n) = (p.inlets.iter().position(|i| i.item == COAL).unwrap(), p.inlets.iter().position(|i| i.item == SAND).unwrap());
    let ticks = minutes * 3600;
    for w in &a[3..] {
        let w: f64 = w.parse().unwrap();
        let steps = |lo: f64, hi: f64| -> Vec<f64> { let mut v = vec![lo]; for f in [1.02, 1.1, 1.3] { if lo * f < hi { v.push(lo * f); } } if hi > lo { v.push(hi); } v };
        let mut jobs = vec![];
        for &x in &steps(w, cap(c)) { for &y in &steps(2.0 * w, cap(n)) { for r in 0..runs { jobs.push((x, y, r)); } } }
        let (next, out) = (AtomicUsize::new(0), Mutex::new(vec![]));
        std::thread::scope(|sc| { for _ in 0..4 { sc.spawn(|| loop {
            let i = next.fetch_add(1, Ordering::Relaxed);
            let Some(&(x, y, r)) = jobs.get(i) else { break };
            let mut q = Print { tiles: p.tiles.clone(), inlets: p.inlets.clone(), outlets: p.outlets.clone(), nodes: p.nodes.clone(), ..Print::default() };
            let mut z = 88172645463325252u64 ^ (r + 1) << 24;
            for i in (1..q.tiles.len()).rev() { z ^= z << 13; z ^= z >> 7; z ^= z << 17; if r > 0 { q.tiles.swap(i, (z % (i as u64 + 1)) as usize); } }
            let st = site(&q, [x, y], false);
            let nb = match r { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, _ => Neighbors::Shuffled(r) };
            let mut e = World::new(&st, &Options { neighbors: nb, exact_clock: true, counters: if r < 2 { Counters::Zero } else { Counters::Random(r) }, ..Options::default() }).unwrap();
            if r == 0 && i == 0 { println!("{}: {ks} smelters, powered {:?}", a[0].rsplit('/').next().unwrap(), e.powered()); }
            // P4: silicon keeps up with w within a constant. Largest backlog w * t - delivered in the first and in the second half.
            let mut late = [0f64; 2];
            let mut half = 0;
            for t in 1..=ticks { e.tick(); let h = (t > ticks / 2) as usize; if t == ticks / 2 { half = e.delivered(SILICON); } if t % 60 == 0 { late[h] = late[h].max(w * t as f64 / 60.0 - e.delivered(SILICON) as f64); } }
            let v = (e.delivered(SILICON) - half) as f64 / (ticks / 2) as f64 * 60.0;
            let grows = late[1] - late[0];
            out.lock().unwrap().push((x, y, r, v, e.delivered(COAL) + e.delivered(SAND), grows, late[1]));
        }); } });
        let out = out.into_inner().unwrap();
        let mut keys: Vec<(u64, u64)> = out.iter().map(|o| (o.0.to_bits(), o.1.to_bits())).collect();
        keys.sort(); keys.dedup();
        // the backlog grew by more than 5 items
        let short = |v: f64| v > 5.0;
        println!("asked {w}: {} runs of {minutes} min, {} short, {} leak; least rate {:.4}, largest backlog {:.0} items, grew by at most {:.1}", out.len(), out.iter().filter(|o| short(o.5)).count(), out.iter().filter(|o| o.4 > 0).count(), out.iter().map(|o| o.3).fold(99.0, f64::min), out.iter().map(|o| o.6).fold(0.0, f64::max), out.iter().map(|o| o.5).fold(-99.0, f64::max));
        if std::env::var("SHORT").is_err() { for (x, y) in keys { let v: Vec<_> = out.iter().filter(|o| (o.0.to_bits(), o.1.to_bits()) == (x, y)).collect();
            println!("   coal {:5.2} sand {:5.2}: least {:.4}, most {:.4}, short {}, leak {}", f64::from_bits(x), f64::from_bits(y), v.iter().map(|o| o.3).fold(99.0, f64::min), v.iter().map(|o| o.3).fold(0.0, f64::max), v.iter().filter(|o| short(o.5)).count(), v.iter().filter(|o| o.4 > 0).count()); } }
    }
}

/// The lazy search against every single print of the uncut filter, simulated alone.
fn compare(g: &Geo, ports: [(u8, u8); 2], big: [bool; 2], few: usize, every: usize, n: &mut [u64; 8]) {
    let lazy = |cuts: u32| { let mut c = [0; 12]; let mut z = Lazy { g, ports, cuts, place: 0, few, every, again: false, c: &mut c, good: &mut |_, _| {}, found: vec![] }; z.start(big); z.found };
    let (plain, cut) = (lazy(0), lazy(15));
    n[3] += plain.len() as u64;
    n[4] += cut.len() as u64;
    let base: Vec<usize> = (0..=g.smelters.len() + g.movers.len()).collect();
    let mut kept = false;
    job(g, ports, big, 0, false, &mut [0; 12], &mut |g, t, exits, _| {
        // a plastanium conveyor with none in front or behind neither loads nor accepts (StackConveyor.java 226, 382): the print with an inert tile there
        let alone = |j: usize| matches!(t[j], Belt(3, r) if !(0..4u8).any(|e| matches!(g.side[j][e as usize], Some(Cell::Mover(m)) if matches!(t[m as usize], Belt(3, q) if e == r && q != (r + 2) % 4 || q == (e + 2) % 4 && e != r))));
        if (0..t.len()).any(alone) { return; }
        let bits: Vec<u32> = (0..64).filter(|&b| exits >> b & 1 == 1).collect();
        for m in 1..1u32 << bits.len() {
            let e: u64 = bits.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, &b)| 1u64 << b).sum();
            n[0] += 1;
            let some = |v: &[(u64, u64, Vec<T>)]| v.iter().any(|(o, c, u)| o & !e == 0 && c & e == 0 && u == t);
            let power = World::new(&site(&design(g, t, ports, e, &base), [0.0, 0.0], false), &Options::default()).is_ok_and(|w| w.powered().iter().all(|&x| x));
            let had = some(&plain);
            // cut E keeps one of several that act alike, and cut N asks for power
            let lost = !had || power && (!lit(g) || feasible(g, t, ports, 5, exits & !e).is_none());
            n[1] += had as u64;
            if had && !lost { kept |= power; continue; }
            // the new search lacks it: it must fail
            n[2] += 1;
            if fails(g, t, ports, e, &base) { continue; }
            n[5] += 1;
            let mut r = 88172645463325252u64;
            let bad = (0..200).any(|_| { let mut v = base.clone(); for i in (1..v.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; v.swap(i, (r % (i as u64 + 1)) as usize); } fails(g, t, ports, e, &v) });
            if !bad { n[6] += 1; n[7] += 1; println!("VIOLATION lazy has it {had}, powered {power}: ports {ports:?} open {e:x} smelters {:?} movers {:?}: {}", g.smelters, g.movers, text(t)); }
        }
    });
    if kept && cut.is_empty() { n[7] += 1; println!("VIOLATION no survivor with cuts: ports {ports:?} smelters {:?} movers {:?}", g.smelters, g.movers); }
}

/// The search that picks a block only when the simulation asks for it. A node is a set of prints: for every mover the types it may
/// still have, for every outer side of a mover whether an outlet stands there (or not decided). It runs the print with `Unknown` tiles in
/// one neighbour order and supply. Coal or sand that gets out, or an exact repeat in which a smelter stands still, happens in the same way in
/// every print of the set (nothing asked an open tile): all are out. If the run asks an open tile, the set is split by the answer.
struct Lazy<'a> { g: &'a Geo, ports: [(u8, u8); 2], cuts: u32, place: usize, few: usize, every: usize, again: bool, c: &'a mut [u64; 12], good: &'a mut dyn FnMut(&mut Print, String), /// survivors: outlets, closed sides, blocks
    found: Vec<(u64, u64, Vec<T>)> }
#[derive(Clone)]
struct Set { dom: Vec<Vec<T>>, open: u64, closed: u64, scene: usize, /// what the filter last saw: it only has to run again if this changed
    seen: Vec<T>, sides: u64 }

/// Neighbour orders and supplies tried one after the other, times the need of coal and sand; 0: all the block carries.
const SCENES: [(Neighbors, [f64; 2]); 14] = [(Neighbors::Placed, [0.0, 0.0]), (Neighbors::Reversed, [0.0, 0.0]), (Neighbors::Shuffled(1), [0.0, 0.0]), (Neighbors::Placed, [1.0, 1.0]),
    (Neighbors::Placed, [0.0, 1.0]), (Neighbors::Placed, [1.0, 0.0]), (Neighbors::Shuffled(2), [0.0, 0.0]), (Neighbors::Shuffled(3), [0.0, 0.0]), (Neighbors::Shuffled(4), [1.02, 1.02]), (Neighbors::Shuffled(5), [1.0, 1.0]),
    (Neighbors::Shuffled(6), [0.0, 0.0]), (Neighbors::Shuffled(7), [0.0, 0.0]), (Neighbors::Shuffled(8), [1.05, 1.05]), (Neighbors::Shuffled(9), [0.0, 0.0])];

impl Lazy<'_> {
    fn start(&mut self, big: [bool; 2]) {
        let nm = self.g.movers.len();
        let dom: Vec<Vec<T>> = (0..nm).map(|j| types(self.g, j).into_iter().filter(|&t| (0..2).all(|i| self.ports[i].0 as usize != j || port_ok(t, self.ports[i].1, big[i]))).collect()).collect();
        self.node(Set { dom, open: 0, closed: 0, scene: 0, seen: vec![], sides: 0 });
    }
    fn view(&self, s: &Set) -> Vec<T> { s.dom.iter().map(|v| if v.len() == 1 { v[0] } else { Wild }).collect() }
    /// May block x at j take item i that moves in direction d?
    fn may(&self, t: &[T], s: &Set, j: usize, x: T, d: u8, i: u8, belt: bool) -> bool {
        let g = self.g;
        // what stands on side e of j may take it (from an instant block that got it straight from a storing one)
        let on = |e: u8, n: u8| match g.side[j][(e % 4) as usize] {
            // an open side that takes coal or sand is a leak: such a print fails anyway
            None => i == SILICON && !self.ports.contains(&(j as u8, e % 4)) && s.closed >> (j as u8 * 4 + e % 4) & 1 == 0,
            Some(Cell::Smelter(_)) => i != SILICON,
            Some(Cell::Inert) => false,
            Some(Cell::Mover(m)) => Flood::new(g, t, i, self.ports).accepts(m, e % 4, n, false),
        };
        match x {
            Sorter(k, inv) => if (k == i) != inv { on(d, 1) } else { on(d + 1, 1) || on(d + 3, 1) },
            Gate(_) => on(d, 1) || on(d + 1, 1) || on(d + 3, 1),
            Junction => g.side[j][d as usize].is_some() || s.closed >> (j as u8 * 4 + d) & 1 == 0,
            _ => { let mut y = t.to_vec(); y[j] = x; let f = Flood::new(g, &y, i, self.ports); let a = f.accepts(j as u8, d, 0, belt); drop(f); a }
        }
    }
    /// The set without those j whose type isn't in v. False if none is left or no print of it can work.
    fn with(&self, s: &Set, j: usize, v: Vec<T>) -> Option<Set> {
        if v.is_empty() { return None; }
        let mut n = s.clone();
        n.dom[j] = v;
        Some(n)
    }
    /// A split of mover j: one set for each type in `one` (settings that act alike only once), one for all others.
    fn split(&mut self, s: &Set, j: usize, one: &dyn Fn(T) -> bool) {
        let (v, rest): (Vec<T>, Vec<T>) = s.dom[j].iter().partition(|&&x| one(x));
        if let Some(n) = self.with(s, j, rest) { self.node(n); }
        let mut t = self.view(s);
        let mut done: Vec<Vec<u8>> = vec![];
        for x in v {
            if self.cuts & 2 == 2 && matches!(x, Sorter(..) | Gate(_) | Unloader(_)) {
                t[j] = x;
                // everything may come from everywhere, unless the flood says no
                let Some((_, seen)) = feasible(self.g, &t, self.ports, self.cuts, s.closed) else { self.c[6] += 1; continue };
                let mut a = acts(self.g, &t, self.ports, &seen, j, x);
                if let Unloader(_) = x { a.push(9); if a.len() == 1 { continue; } } // moves nothing: the same as an inert tile
                if done.contains(&a) { continue; }
                done.push(a);
            }
            let n = self.with(s, j, vec![x]).unwrap();
            self.node(n);
        }
    }
    fn node(&mut self, mut s: Set) {
        self.c[10] += 1;
        let g = self.g;
        let mut t = self.view(&s);
        // Fail first: drop every type that the filter refuses while the other open tiles may be anything, until nothing changes.
        // It costs more than a run, so only after `every` new choices.
        let news = s.seen.len().max(1) * s.seen.is_empty() as usize * 99 + t.iter().zip(&s.seen).filter(|(a, b)| a != b).count() + (s.open | s.closed != s.sides) as usize;
        if !links_ok(&t) || !feasible(g, &t, self.ports, self.cuts, s.closed).is_some_and(|(e, _)| s.open & !e == 0) { self.c[6] += 1; return; }
        if news >= self.every { loop {
            let mut more = false;
            let mut by: Vec<usize> = (0..t.len()).filter(|&j| t[j] == Wild).collect();
            by.sort_by_key(|&j| s.dom[j].len());
            for j in by { if t[j] == Wild {
                let mut v = std::mem::take(&mut s.dom[j]);
                let n = v.len();
                // Only this matters: is none left, or few? So stop when enough are found possible (they come first in the next node).
                let mut i = 0;
                while i < v.len() && i <= self.few.max(1) {
                    t[j] = v[i];
                    if links_ok(&t) && feasible(g, &t, self.ports, self.cuts, s.closed).is_some_and(|(e, _)| s.open & !e == 0) { i += 1; } else { v.remove(i); }
                }
                if v.is_empty() { self.c[6] += 1; return; }
                t[j] = if v.len() == 1 { more = true; v[0] } else { Wild };
                if v.len() == 1 && n == 1 { more = false; }
                s.dom[j] = v;
            } }
            if !more || !self.again { break; }
        }
            s.seen = t.clone();
            s.sides = s.open | s.closed;
        }
        let nm = t.len();
        if !links_ok(&t) { self.c[6] += 1; return; }
        // a linked end must be a bridge of the same kind that doesn't link back
        for j in 0..nm { if let Span(k, to) = t[j] { if to != 99 && t[to as usize] == Wild {
            let v: Vec<T> = s.dom[to as usize].iter().copied().filter(|&x| matches!(x, Span(k2, t2) if k2 == k && t2 as usize != j)).collect();
            for x in v { let n = self.with(&s, to as usize, vec![x]).unwrap(); self.node(n); }
            return;
        } } }
        let Some((exits, _)) = feasible(g, &t, self.ports, self.cuts, s.closed) else { self.c[6] += 1; return };
        // an outlet that coal or sand surely gets to
        if s.open & !exits != 0 { self.c[6] += 1; return; }
        for j in 0..nm { match t[j] {
            // an unlinked end gives nothing to a side a link comes from
            Span(k, 99) => for m in 0..nm { if t[m] == Wild && s.dom[m].contains(&Span(k, j as u8)) { return self.split(&s, m, &|x| x == Span(k, j as u8)); } },
            // plastanium: which one loads and unloads depends on those beside it. One alone does nothing: like an inert tile.
            Belt(3, r) => {
                let mut mate = false;
                for e in 0..4u8 { if let Some(Cell::Mover(m)) = g.side[j][e as usize] { let m = m as usize;
                    if t[m] == Wild && s.dom[m].iter().any(|x| matches!(x, Belt(3, _))) { return self.split(&s, m, &|x| matches!(x, Belt(3, _))); }
                    if let Belt(3, q) = t[m] { mate |= e == r && q != (r + 2) % 4 || q == (e + 2) % 4 && e != r; }
                } }
                if !mate { self.c[6] += 1; return; }
            }
            _ => {}
        } }
        // the supply stands differently for a bridge than for a belt
        for q in self.ports { if t[q.0 as usize] == Wild { return self.split(&s, q.0 as usize, &|_| true); } }
        if let Some(j) = (0..nm).filter(|&j| t[j] == Wild && s.dom[j].len() <= self.few).min_by_key(|&j| s.dom[j].len()) { return self.split(&s, j, &|_| true); }
        // run it
        let ns = g.smelters.len();
        let mut order: Vec<usize> = match self.place { 1 => (0..=ns + nm).rev().collect(), 2 => (ns..=ns + nm).chain(0..ns).collect(), _ => (0..=ns + nm).collect() };
        if self.place > 2 { let mut r = 88172645463325252u64 ^ (self.place as u64) << 32; for i in (1..order.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; order.swap(i, (r % (i as u64 + 1)) as usize); } }
        let mut p = design(g, &t, self.ports, s.open, &order);
        for q in p.tiles.iter_mut().filter(|q| q.block == Block::Unknown) {
            let j = g.movers.iter().position(|&m| m == (q.x, q.y)).unwrap();
            for d in 0..4u8 { for i in 0..3u8 {
                let belt = matches!(g.side[j][((d + 2) % 4) as usize], Some(Cell::Mover(m)) if matches!(t[m as usize], Belt(0..=2, _)));
                if s.dom[j].iter().any(|&x| self.may(&t, &s, j, x, d, i, belt)) { q.hint |= 1 << (3 * d + i); }
            } }
            for i in 0..3u8 { if s.dom[j].iter().any(|&x| x == Unloader(3) || x == Unloader(i)) { q.hint |= 1 << (12 + i); } }
        }
        let need = [1.5 * ns as f64, 3.0 * ns as f64];
        for scene in s.scene..SCENES.len() {
            let (nb, f) = SCENES[scene];
            let mut st = site(&p, [f[0] * need[0], f[1] * need[1]], true);
            // outer sides that aren't decided: only silicon asks (coal or sand would leak, or find no outlet)
            let tiles = p.tiles.len();
            for j in 0..nm { for d in 0..4u8 { let b = j as u8 * 4 + d; if g.side[j][d as usize].is_none() && !self.ports.contains(&(j as u8, d)) && (s.open | s.closed) >> b & 1 == 0 {
                let mut q = Place::new(Block::Unknown, g.movers[j].0 + D4[d as usize].0, g.movers[j].1 + D4[d as usize].1, 0);
                q.hint = (0..4).fold(1 << 15, |a, d| a | 1 << (3 * d + SILICON as u32));
                st.places.push(q);
            } } }
            let o = Options { neighbors: nb, exact_clock: true, ..Options::default() };
            let (d, runs) = drive(&|| match World::new(&st, &o) { Ok(w) => w, Err(e) => panic!("{e}: {}", text(&t)) });
            self.c[3] += runs;
            if let Some((b, dir, item)) = d.end.as_ref().unwrap().trap() {
                self.c[2] += 1;
                let q = &st.places[b];
                let n = Set { scene, ..s.clone() };
                if b < tiles {
                    let j = g.movers.iter().position(|&m| m == (q.x, q.y)).unwrap();
                    let belt = matches!(g.side[j][((dir + 2) % 4) as usize], Some(Cell::Mover(m)) if matches!(t[m as usize], Belt(0..=2, _)));
                    let hit: Vec<T> = s.dom[j].iter().copied().filter(|&x| match dir { 5 => true, 4 => x == Unloader(3) || x == Unloader(item), _ => self.may(&t, &s, j, x, dir, item, belt) }).collect();
                    assert!(!hit.is_empty());
                    return self.split(&n, j, &|x| hit.contains(&x));
                }
                // an outer side: closed, or an outlet
                let (j, e) = (0..nm).flat_map(|j| (0..4u8).map(move |e| (j, e))).find(|&(j, e)| (g.movers[j].0 + D4[e as usize].0, g.movers[j].1 + D4[e as usize].1) == (q.x, q.y) && g.side[j][e as usize].is_none()).unwrap();
                self.node(Set { closed: n.closed | 1 << (j as u8 * 4 + e), ..n.clone() });
                self.node(Set { open: n.open | 1 << (j as u8 * 4 + e), ..n });
                return;
            }
            let slack = late(&d);
            let bad = slack || d.leak.is_some() || short(&d);
            if bad {
                self.c[if slack { 11 } else if d.leak.is_some() { 4 } else { 5 }] += 1;
                self.c[8] += t.iter().filter(|&&x| x == Wild).count() as u64;
                self.c[1] += !t.contains(&Wild) as u64;
                return;
            }
            if d.repeat.is_none() { self.c[7] += 1; }
        }
        // it passed with open tiles that nothing asked: fill them in
        if let Some(j) = (0..nm).filter(|&j| t[j] == Wild).min_by_key(|&j| s.dom[j].len()) { return self.split(&Set { scene: SCENES.len(), ..s.clone() }, j, &|_| true); }
        self.c[9] += 1;
        self.found.push((s.open, s.closed, t.clone()));
        let mut p = design(g, &t, self.ports, s.open, &order);
        p.tiles.retain(|q| q.block != Block::Unknown);
        let x = format!("ports {:?} open {:?} smelters {:?} movers {:?}: {}{}", self.ports, (0..64u32).filter(|&b| s.open >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, text(&t), if t.contains(&Wild) { "; the Wild tiles were never asked" } else { "" });
        (self.good)(&mut p, x);
    }
}
