//! small K W H [threads] [part/parts] [seconds]
//! Copy of explore/sat/small with `ends` repaired as in explore/search-lim9 (4d89ff7) and the variable
//! EASY: 0 no unloader; 1 each unloader touches two smelters at most and no gate or sorter; 2 no limit;
//! 3 smelters and unloaders form a forest for coal and for sand: no smelter can be reached on two ways,
//! every belt and bridge gets one item only, no router, junction, distributor or plastanium;
//! 4 every block, but an unloader must be set to an item;
//! 5 every block, but no unset unloader has to do more than it always can (a third of its moves for each item): the
//! smelters that sand can't reach without unloaders are at most one for each unset unloader and three for each one set
//! to sand; for coal two and seven.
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
            // m: the movers. One may be coal inlet, sand inlet and outlet at once; at least one node.
            if m == 0 || m.count_ones() as usize == free.len() { continue; }
            if !seen.insert(canon(w, h, &s, &free.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, &p)| p).collect::<Vec<_>>())) { continue; }
            let mut mv = vec![];
            for (i, &p) in free.iter().enumerate() { if m >> i & 1 == 1 { mv.push(p); } }
            let g = geo_of(w, h, &s, &mv, &[]);
            if g.touch.iter().any(|t| t.is_empty()) { continue; }
            // With distributors: one, or two that don't overlap, then the other movers single. A
            // box with room for more than two would need 13 free tiles.
            if mv.len() >= 6 && easy() != 3 {
                assert!(free.len() < 13);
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

/// Where items of one kind can get, over-approximated. Wild movers do everything.
struct Flood<'a> { g: &'a Geo, t: &'a [T], item: u8, smelters: u32, exits: u64, seen: Vec<u32>, stack: Vec<(u8, u8, u8)>, ports: [(u8, u8); 2], still: bool }
impl<'a> Flood<'a> {
    fn new(g: &'a Geo, t: &'a [T], item: u8, ports: [(u8, u8); 2]) -> Self { Flood { g, t, item, smelters: 0, exits: 0, seen: vec![0; t.len()], stack: vec![], ports, still: false } }
    /// An item moving in direction d reaches mover j. n: gates and sorters passed in this call.
    /// from belt: the giver is a belt.
    fn enter(&mut self, j: u8, d: u8, n: u8, belt: bool) {
        let back = (d + 2) % 4;
        let ok = match self.t[j as usize] {
            Wild => true,
            Belt(2, r) => r != back && (belt || r == d),
            Belt(_, r) => r != back,
            Junction => true,
            // the linked side refuses; an unlinked end takes only from links
            Span(_, 99) => false,
            Span(_, to) => { let (a, b) = (self.g.movers[j as usize], self.g.movers[to as usize]); let l = if b.0 > a.0 { 0 } else if b.1 > a.1 { 1 } else if b.0 < a.0 { 2 } else { 3 }; l != back }
            Sorter(..) | Gate(_) => n < 2,
            Router | Dist => true,
            Unloader(_) => false,
        };
        if ok { self.push(j, d, n); }
    }
    fn push(&mut self, j: u8, d: u8, n: u8) {
        if self.t[j as usize] == Dist {
            for i in 0..self.g.dist.len() { if self.g.dist[i].contains(&j) { for m in self.g.dist[i] { if self.seen[m as usize] == 0 { self.seen[m as usize] = 1; self.stack.push((m, 4, 0)); } } } }
            return;
        }
        // state: direction (4 = held), gates passed
        let instant = matches!(self.t[j as usize], Sorter(..) | Gate(_));
        let (d, n) = if instant { (d, n) } else if self.t[j as usize] == Junction { (d, 0) } else { (4, 0) };
        let bit = 1u32 << (d * 3 + n);
        if self.seen[j as usize] & bit == 0 { self.seen[j as usize] |= bit; self.stack.push((j, d, n)); }
    }
    fn give(&mut self, j: u8, d: u8, n: u8) {
        let belt = matches!(self.t[j as usize], Belt(0..=2, _) | Wild);
        match self.g.side[j as usize][d as usize] {
            None => if !self.ports.contains(&(j, d)) && !self.pumps(j) && !self.supplied(j) { self.exits |= 1 << (j * 4 + d); },
            Some(Cell::Smelter(s)) => if self.item != SILICON { self.smelter(s); },
            Some(Cell::Mover(m)) => self.enter(m, d, n, belt),
            Some(Cell::Inert) => {}
        }
    }
    fn smelter(&mut self, s: u8) {
        if self.smelters >> s & 1 == 1 { return; }
        self.smelters |= 1 << s;
        self.lift(s);
    }
    /// Unloaders beside smelter s take the item out.
    fn lift(&mut self, s: u8) {
        if self.still { return; }
        for i in 0..self.g.touch[s as usize].len() {
            let (j, _) = self.g.touch[s as usize][i];
            if match self.t[j as usize] { Wild | Unloader(3) => true, Unloader(i) => i == self.item, _ => false } { self.push(j, 4, 0); }
        }
    }
    fn run(&mut self) {
        while let Some((j, d, n)) = self.stack.pop() {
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
        match self.t[j as usize] { Unloader(0 | 1) => true, Unloader(3) => self.g.side[j as usize].iter().any(|c| matches!(c, Some(Cell::Smelter(_)))), _ => false }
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
/// get to at most. "One of the items of S surely comes to j" means: as long as j takes items, one more of them comes
/// some day. S is coal at the coal inlet and sand at the sand inlet: without them the print stops. It goes on
/// from j to a neighbour m if j hands all of S to m whenever m takes one, in turn with j's other neighbours, and j
/// can't be stuck with another item: only one item can get into j, or everything that can finds a way on
/// (`free`), or j holds nothing (sorter, gate). Others may keep m full, so at m the set is all of coal
/// and sand that can get there. (README: silicon alone is taken not to keep a block full for ever.)
fn leaks(g: &Geo, t: &[T], ports: [(u8, u8); 2], seen: &[u32; 3], o: (u8, u8)) -> bool {
    let cells = |j: u8| if t[j as usize] == Dist { *g.dist.iter().find(|c| c.contains(&j)).unwrap() } else { [j; 4] };
    let mut free = vec![0u32; t.len()];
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
    let raw = |j: u8| (0..2u8).filter(|&i| seen[i as usize] >> j & 1 == 1).fold(0u8, |a, i| a | 1 << i);
    let one = |j: u8| (0..3).filter(|&i| seen[i] >> j & 1 == 1).count() == 1;
    let holds = |m: u8| !matches!(t[m as usize], Sorter(..) | Gate(_));
    let mut done = vec![0u32; t.len()];
    let mut todo: Vec<(u8, u8, bool, u8)> = vec![(ports[0].0, (ports[0].1 + 2) % 4, false, 1 << COAL), (ports[1].0, (ports[1].1 + 2) % 4, false, 1 << SAND)];
    // An unset unloader (or one set to this item) beside a smelter takes the item out of it, since
    // it serves blocks that can't be unloaded before smelters (Unloader.comparator), then by
    // load, then by last use. A belt or bridge can lose to an emptier block, so those count
    // only when no other mover is beside the unloader (an outlet can't be, see `pumps`).
    for item in [COAL, SAND] { for (u, x) in t.iter().enumerate() {
        if !matches!(x, Unloader(3)) && *x != Unloader(item) { continue; }
        if !g.side[u].iter().any(|c| matches!(c, Some(Cell::Smelter(_)))) { continue; }
        let alone = g.side[u].iter().filter(|c| matches!(c, Some(Cell::Mover(_)))).count() == 1;
        for e in 0..4u8 { if let Some(Cell::Mover(m)) = g.side[u][e as usize] {
            if match t[m as usize] {
                Router | Dist | Junction | Sorter(..) | Gate(_) => true,
                Belt(0 | 1, r) => alone && r != (e + 2) % 4,
                Belt(2, r) => alone && r == e,
                Span(_, to) => alone && to != 99 && toward(g, m as usize, to as usize) != (e + 2) % 4,
                _ => false,
            } { todo.push((m, e, false, if holds(m) { raw(m) } else { 1 << item })); }
        } }
    } }
    while let Some((j, d, inst, set)) = todo.pop() {
        let x = t[j as usize];
        let gate = !holds(j);
        if gate && inst { continue; }
        let d = if gate || x == Junction { d } else { 4 };
        let bit = 1 << (d * 4 + set);
        if done[j as usize] & bit != 0 { continue; }
        done[j as usize] |= bit;
        let on = gate || one(j) || free[j as usize] >> d & 1 == 1;
        let sides: Vec<u8> = match x {
            Belt(0..=2, r) => vec![r],
            Junction | Gate(false) => vec![d],
            Router | Dist => vec![0, 1, 2, 3],
            Sorter(i, inv) => {
                let ahead = |k: u8| (i == k) != inv;
                let its = || [COAL, SAND].into_iter().filter(|k| set >> k & 1 == 1);
                if its().all(ahead) { vec![d] } else if !its().any(ahead) { vec![(d + 1) % 4, (d + 3) % 4] } else { continue }
            }
            Gate(true) => vec![(d + 1) % 4, (d + 3) % 4],
            Span(_, 99) => ends(g, t, j),
            Span(_, to) => { if on { todo.push((to, 4, false, raw(to))); } continue }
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
                    } { todo.push((m, e, gate, if holds(m) { raw(m) } else { set })); }
                }
                _ => {}
            }
        } }
    }
    false
}

/// The direction from mover a to mover b in the same row or column.
fn toward(g: &Geo, a: usize, b: usize) -> u8 {
    let (a, b) = (g.movers[a], g.movers[b]);
    if b.0 > a.0 { 0 } else if b.1 > a.1 { 1 } else if b.0 < a.0 { 2 } else { 3 }
}

/// Can the supply outside put an item into port block t from side s?
fn port_ok(t: T, s: u8, need: f64) -> bool {
    // Blocks.carries: what one inlet may bring
    need <= match t { Wild | Span(1, _) => 30.0, Belt(0, _) => 4.0, _ => 11.0 } && match t {
        Wild | Junction | Router | Dist | Sorter(..) | Gate(_) | Span(..) => true,
        Belt(_, r) => r != s,
        Unloader(_) => false,
    }
}

/// NOLEAK=1 leaves the rule `leaks` out, to compare.
fn noleak() -> bool {
    static N: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *N.get_or_init(|| std::env::var("NOLEAK").is_ok())
}

/// EASY=3, for complete prints.
fn forest(g: &Geo, t: &[T], ports: [(u8, u8); 2]) -> bool {
    if easy() != 3 { return true; }
    [COAL, SAND].into_iter().all(|item| {
        let mut up: Vec<usize> = (0..g.smelters.len()).collect();
        fn root(up: &[usize], mut a: usize) -> usize { while up[a] != a { a = up[a]; } a }
        t.iter().enumerate().all(|(j, x)| {
            if !matches!(x, Unloader(3)) && *x != Unloader(item) { return true; }
            let mut f = Flood::new(g, t, item, ports);
            f.still = true;
            f.push(j as u8, 4, 0);
            f.run();
            for c in g.side[j] { if let Some(Cell::Smelter(s)) = c { f.smelters |= 1 << s; } }
            let v: Vec<usize> = (0..up.len()).filter(|s| f.smelters >> s & 1 == 1).collect();
            v.windows(2).all(|w| { let (a, b) = (root(&up, w[0]), root(&up, w[1])); up[a] = b; a != b })
        })
    })
}

/// The optimistic check. Some(exits silicon can use) if every smelter can get both items and get
/// rid of its silicon.
fn feasible(g: &Geo, t: &[T], ports: [(u8, u8); 2]) -> Option<u64> {
    let all = (1u32 << g.smelters.len()) - 1;
    let (mut used, mut seen) = (0u32, [0u32; 3]);
    let mark = |f: &Flood, used: &mut u32| for (j, x) in f.seen.iter().enumerate() { if *x != 0 { *used |= 1 << j; } };
    for (item, p) in [(COAL, ports[0]), (SAND, ports[1])] {
        let mut f = Flood::new(g, t, item, ports);
        let j = p.0 as usize;
        // an unlinked bridge end is fed by a link from outside
        if matches!(t[j], Span(..)) { f.push(p.0, 4, 0) } else { f.enter(p.0, (p.1 + 2) % 4, 0, true) }
        f.run();
        if f.smelters != all { return None; }
        if easy() == 5 {
            let mut d = Flood::new(g, t, item, ports);
            d.still = true;
            if matches!(t[j], Span(..)) { d.push(p.0, 4, 0) } else { d.enter(p.0, (p.1 + 2) % 4, 0, true) }
            d.run();
            let can: u32 = t.iter().map(|x| match x { Wild => 7, Unloader(3) => if item == SAND { 1 } else { 2 }, Unloader(i) if *i == item => if item == SAND { 3 } else { 7 }, _ => 0 }).sum();
            if all.count_ones() - d.smelters.count_ones() > can { return None; }
        }
        mark(&f, &mut used);
        mark(&f, &mut seen[item as usize]);
    }
    let mut exits = 0;
    let mut each = vec![];
    for s in 0..g.smelters.len() {
        let mut f = Flood::new(g, t, SILICON, ports);
        for i in 0..g.touch[s].len() { let (j, d) = g.touch[s][i]; f.enter(j, (d + 2) % 4, 0, false); }
        f.lift(s as u8);
        f.run();
        if f.exits == 0 { return None; }
        exits |= f.exits;
        each.push(f.exits);
        mark(&f, &mut used);
        mark(&f, &mut seen[SILICON as usize]);
    }
    if easy() == 3 && !t.contains(&Wild) && t.iter().enumerate().any(|(j, x)| matches!(x, Belt(..) | Span(..)) && (0..3).filter(|&i| seen[i] >> j & 1 == 1).count() != 1) { return None; }
    let l = (0..64u32).filter(|&b| !noleak() && exits >> b & 1 == 1 && leaks(g, t, ports, &seen, ((b / 4) as u8, (b % 4) as u8))).fold(0u64, |a, b| a | 1 << b);
    if each.iter().any(|e| e & !l == 0) { return None; }
    exits &= !l;
    // A block that no item can enter is the same as a node or an empty tile: that print is
    // counted with the tile inert.
    if used.count_ones() as usize != t.len() { return None; }
    if t.iter().enumerate().any(|(j, x)| match *x {
        // A sorter set to an item that never comes is a sorter set to nothing.
        Sorter(i, _) if i < 3 => seen[i as usize] >> j & 1 == 0,
        // An armored conveyor without a block at its sides that it would refuse is a titanium one.
        Belt(2, r) => [1, 3].iter().all(|e| match g.side[j][((r + e) % 4) as usize] {
            None | Some(Cell::Inert) => true,
            Some(Cell::Smelter(_)) => false,
            Some(Cell::Mover(m)) => matches!(t[m as usize], Belt(0..=2, _)),
        }),
        _ => false,
    }) { return None; }
    Some(exits)
}

fn easy() -> u8 {
    static N: std::sync::OnceLock<u8> = std::sync::OnceLock::new();
    *N.get_or_init(|| std::env::var("EASY").map_or(2, |x| x.parse().unwrap()))
}

/// How many different smelters touch mover j.
fn near(g: &Geo, j: usize) -> usize {
    let mut v: Vec<u8> = g.side[j].iter().filter_map(|c| match c { Some(Cell::Smelter(s)) => Some(*s), _ => None }).collect();
    v.sort(); v.dedup(); v.len()
}

/// EASY=1: no unloader next to a tile that could pass its items to a third smelter.
fn plain_unloaders(g: &Geo, t: &[T]) -> bool {
    easy() != 1 || t.iter().enumerate().all(|(j, x)| !matches!(x, Unloader(_)) || g.side[j].iter().all(|c| match c {
        Some(Cell::Mover(m)) => match t[*m as usize] { Sorter(i, _) => { let _ = i; matches!(x, Unloader(k) if *k == 2) } Gate(_) | Router | Dist | Junction => matches!(x, Unloader(2)), _ => true },
        _ => true }))
}

fn types(g: &Geo, j: usize) -> Vec<T> {
    if g.dist.iter().any(|d| d.contains(&(j as u8))) { return vec![Dist]; }
    let single = |m: usize| !g.dist.iter().any(|d| d.contains(&(m as u8)));
    let mut v = vec![Junction, Router, Gate(false), Gate(true)];
    for i in 0..4 { v.push(Sorter(i, false)); v.push(Sorter(i, true)); v.push(Unloader(i)); }
    if easy() == 0 || easy() == 1 && near(g, j) > 2 { v.retain(|t| !matches!(t, Unloader(0 | 1 | 3))); }
    if easy() == 4 { v.retain(|t| *t != Unloader(3)); }
    if easy() == 3 { v.retain(|t| !matches!(t, Junction | Router)); }
    if easy() == 0 { v.retain(|t| !matches!(t, Unloader(_))); }
    for b in 0..4 { for r in 0..4 { v.push(Belt(b, r)); } }
    if easy() == 3 { v.retain(|t| !matches!(t, Belt(3, _))); }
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
    let mut p = Print { want: 1.5 * ns as f64, ..Print::default() };
    let node = *g.inert.iter().min_by_key(|n| g.smelters.iter().map(|s| (s.0 - n.0).abs().max((s.1 - n.1).abs())).max()).unwrap();
    for &i in order {
        let mut return_to = false;
        let tile = if i < ns { Place::new(Block::Smelter, g.smelters[i].0, g.smelters[i].1, 0) }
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
                Wild => unreachable!(),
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
        p.inlets.push(Inlet { item: [COAL, SAND][i], x, y, from: d as usize, rate: [1.5, 3.0][i] * ns as f64 });
    }
    for j in 0..nm { for d in 0..4 { if exits >> (j * 4 + d) & 1 == 1 { p.outlets.push(Outlet { x: g.movers[j].0, y: g.movers[j].1, side: d }); } } }
    p.nodes.push(node);
    p
}

/// The print with supply and sinks as model/Blocks.bend places them (Print::site). rate 0: as much as
/// the inlet's block may bring (Blocks.carries).
/// ideal: the grid also powers every smelter and phase conveyor directly, wherever the nodes are.
fn site(p: &Print, rate: [f64; 2], ideal: bool) -> Site {
    let mut q = p.clone();
    for i in &mut q.inlets {
        let r = rate[(i.item == SAND) as usize];
        let b = p.tiles.iter().find(|t| { let z = t.block.size(); (t.x..t.x + z).contains(&i.x) && (t.y..t.y + z).contains(&i.y) }).unwrap().block;
        i.rate = if r > 0.0 { r } else { match b { Block::Phase => 30.0, Block::Conveyor => 4.0, _ => 11.0 } };
    }
    let mut s = q.site(&Options::default()).unwrap().0;
    if ideal { for (i, t) in p.tiles.iter().enumerate() { if t.block.uses_power() { s.grid.push(i); } } }
    s
}

/// Runs one site; Ok if no coal or sand gets out and every smelter crafts at full speed after
/// `warm` ticks for `len` ticks, with its silicon out.
fn runs(s: &Site, k: usize, nb: Neighbors, warm: u64, len: u64) -> Result<(), &'static str> {
    let o = Options { neighbors: nb, ..Options::default() };
    let mut w = World::new(s, &o).map_err(|_| "invalid")?;
    if !w.powered().iter().all(|&x| x) { return Err("power"); }
    let bad = |w: &World| w.delivered(SAND) + w.delivered(COAL) > 0;
    for t in 0..warm {
        w.tick();
        if t % 100 == 99 && bad(&w) { return Err("leak"); }
        if t == (if warm < 10000 { 800 } else { 5000 }) && warm < 40000 && w.crafts().iter().any(|&c| c == 0) { return Err("starved"); }
    }
    let (c0, d0) = (w.crafts(), w.delivered(SILICON));
    let mut done = 0;
    let step = 1000.min(len);
    while done < len {
        for _ in 0..step { w.tick(); }
        done += step;
        if bad(&w) { return Err("leak"); }
        // at most one craft short for the edges of the window
        if w.crafts().iter().zip(&c0).any(|(a, b)| (a - b + 1) * 4001 < done * 100) { return Err("slow"); }
    }
    if ((w.delivered(SILICON) - d0) as usize + 12 * k) * 4001 < k * len as usize * 100 { return Err("silicon stays"); }
    Ok(())
}

/// Silicon a second in the long run; -1 if coal or sand gets out.
fn rate(s: &Site) -> f64 {
    let Ok(mut w) = World::new(s, &Options::default()) else { return -1.0 };
    let mut from = 0;
    for t in 0..60000 {
        if t == 30000 { from = w.delivered(SILICON); }
        w.tick();
        if t % 100 == 99 && w.delivered(SAND) + w.delivered(COAL) > 0 { return -1.0; }
    }
    (w.delivered(SILICON) - from) as f64 / 500.0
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
        let big = [1.5 * sm.len() as f64, 3.0 * sm.len() as f64];
        let ports = [(ports[0] as u8, ports[1] as u8), (ports[2] as u8, ports[3] as u8)];
        // too many ways to fill bigger boxes
        let listed = if box_[0] * box_[1] - 4 * sm.len() as i32 > 12 { "not looked up".to_string() } else { geos(box_[0], box_[1], sm.len()).iter().any(|h| h.canon == g.canon).to_string() };
        println!("{}: listed {} ports ok {} static {:?} types listed {}", f[0], listed, (0..2).all(|i| port_ok(ty[ports[i].0 as usize], ports[i].1, big[i])),
            feasible(&g, &ty, ports).map(|e| (0..64u32).filter(|&b| e >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>()), (0..ty.len()).all(|j| types(&g, j).contains(&ty[j])));
    }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    if a[0] == "check" { return check(&a[1]); }
    let (k, w, h): (usize, i32, i32) = (a[0].parse().unwrap(), a[1].parse().unwrap(), a[2].parse().unwrap());
    let threads: usize = a.get(3).map_or(4, |x| x.parse().unwrap());
    let (part, parts) = a.get(4).map_or((0, 1), |x| { let (p, q) = x.split_once('/').unwrap(); (p.parse::<usize>().unwrap(), q.parse::<usize>().unwrap()) });
    let limit: u64 = a.get(5).map_or(u64::MAX, |x| x.parse().unwrap());
    let out = a.get(6).cloned();
    let shuffles: Option<usize> = std::env::var("SHUFFLES").ok().map(|x| x.parse().unwrap());
    let all = std::env::var("ALL").is_ok() || shuffles.is_some();
    let list = std::env::var("LIST").is_ok();
    let (fixed, mono, quick) = (std::env::var("STATIC").is_ok(), std::env::var("MONO").is_ok(), std::env::var("QUICK").is_ok());
    // only the port choices that the search left out before: both inlets on one block, or fewer than three movers
    let shared = std::env::var("SHARED").is_ok();
    // RATE=r: a request of r silicon/s instead of full speed. MEASURE=1: how much silicon each candidate makes
    // with full inlets, the least of three placement orders; needs no full speed. Prints the best.
    let ask: f64 = std::env::var("RATE").map_or(1.5 * k as f64, |x| x.parse().unwrap());
    let measure = std::env::var("MEASURE").is_ok();
    let best = Mutex::new((0.0f64, 0u64, 0u64, 0u64));
    let start = std::time::Instant::now();
    let gs = geos(w, h, k);
    // jobs: geometry x coal port x sand port
    let mut jobs = vec![];
    for (i, g) in gs.iter().enumerate() {
        let ports: Vec<(u8, u8)> = (0..g.movers.len()).flat_map(|j| (0..4).filter(|&d| g.side[j][d].is_none()).map(|d| (j as u8, d as u8)).collect::<Vec<_>>()).collect();
        for &c in &ports { for &s in &ports { if c != s && (!shared || g.movers.len() < 3 || c.0 == s.0 || g.dist.iter().any(|d| d.contains(&c.0) && d.contains(&s.0))) { let t: Vec<T> = (0..g.movers.len()).map(|j| if types(g, j) == [Dist] { Dist } else { Wild }).collect(); if feasible(g, &t, [c, s]).is_some() { jobs.push((i, [c, s])); } } } }
    }
    // in random order, so that an unfinished run is a fair sample
    let mut r = 88172645463325252u64;
    for i in (1..jobs.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; jobs.swap(i, (r % (i as u64 + 1)) as usize); }
    let (n, total) = (AtomicUsize::new(0), jobs.len());
    let (stat, simmed, good, nopower, cut) = (AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0), AtomicBool::new(false));
    let why = Mutex::new(std::collections::BTreeMap::<&'static str, u64>::new());
    let shown = Mutex::new(0);
    std::thread::scope(|sc| { for _ in 0..threads { sc.spawn(|| loop {
        let q = n.fetch_add(1, Ordering::Relaxed);
        if q >= total { break; }
        if q % parts != part { continue; }
        if start.elapsed().as_secs() > limit { cut.store(true, Ordering::Relaxed); break; }
        if q % 500 == 0 { eprintln!("{q} of {total} port choices, {} static, {} runs, {} work, {:.0}s", stat.load(Ordering::Relaxed), simmed.load(Ordering::Relaxed), good.load(Ordering::Relaxed), start.elapsed().as_secs_f64()); }
        let (gi, ports) = jobs[q];
        let g = &gs[gi];
        let nm = g.movers.len();
        let big = [ask, 2.0 * ask];
        let ts: Vec<Vec<T>> = (0..nm).map(|j| types(g, j).into_iter().filter(|&t| (0..2).all(|i| ports[i].0 as usize != j || port_ok(t, ports[i].1, big[i]))).collect()).collect();
        let mut t: Vec<T> = ts.iter().map(|x| if x[..] == [Dist] { Dist } else { Wild }).collect();
        // Fail first: before each choice, drop the types that `feasible` refuses with all open
        // movers wild, then fill the mover with the fewest left. Since wild only allows more, no
        // print is lost.
        fn go(g: &Geo, mut dom: Vec<(usize, Vec<T>)>, t: &mut Vec<T>, ports: [(u8, u8); 2], f: &mut dyn FnMut(&[T], u64) -> bool) -> bool {
            if dom.is_empty() { return !forest(g, t, ports) || feasible(g, t, ports).is_none_or(|e| f(t, e)); }
            for (j, v) in dom.iter_mut() {
                v.retain(|&x| { t[*j] = x; links_ok(t) && plain_unloaders(g, t) && feasible(g, t, ports).is_some() });
                t[*j] = Wild;
                if v.is_empty() { return true; }
            }
            let best = (0..dom.len()).min_by_key(|&i| dom[i].1.len()).unwrap();
            let (j, v) = dom.swap_remove(best);
            for x in v { t[j] = x; if !go(g, dom.clone(), t, ports, f) { t[j] = Wild; return false; } }
            t[j] = Wild;
            true
        }
        let dom = ts.iter().cloned().enumerate().filter(|(_, v)| v[..] != [Dist]).collect();
        let ns = g.smelters.len();
        let base: Vec<usize> = (0..=ns + nm).collect();
        let mut orders = vec![base.clone(), base.iter().rev().copied().collect::<Vec<_>>()];
        orders.push([(ns..=ns + nm).collect::<Vec<_>>(), (0..ns).collect()].concat());
        if quick { orders.truncate(1); }
        if let Some(n) = shuffles {
            // random placement orders
            let mut r = 88172645463325252u64;
            orders = (0..n).map(|_| { let mut v = base.clone(); for i in (1..v.len()).rev() { r ^= r << 13; r ^= r >> 7; r ^= r << 17; v.swap(i, (r % (i as u64 + 1)) as usize); } v }).collect();
        } else if all {
            // every placement order (the node does not update, so it stays last)
            orders = vec![vec![]];
            for i in 0..ns + nm { orders = orders.iter().flat_map(|o: &Vec<usize>| (0..=o.len()).map(move |j| { let mut v = o.clone(); v.insert(j, i); v })).collect(); }
            for o in &mut orders { o.push(ns + nm); }
        }
        let mut tally = std::collections::BTreeMap::<&'static str, u64>::new();
        let mut found = 0u64;
        go(g, dom, &mut t, ports, &mut |t: &[T], exits: u64| {
            stat.fetch_add(1, Ordering::Relaxed);
            found += 1;
            if stat.load(Ordering::Relaxed) % 5000 == 0 { eprintln!("{} static, {} runs, {} work, {:.0}s", stat.load(Ordering::Relaxed), simmed.load(Ordering::Relaxed), good.load(Ordering::Relaxed), start.elapsed().as_secs_f64()); }
            if found % 64 == 0 && start.elapsed().as_secs() > limit { cut.store(true, Ordering::Relaxed); return false; }
            if mono && found % 97 == 1 { for m in 0u32..1 << nm {
                // a static solution must stay feasible when any set of its movers is open again
                let y: Vec<T> = (0..nm).map(|j| if m >> j & 1 == 1 && t[j] != Dist { Wild } else { t[j] }).collect();
                assert!(feasible(g, &y, ports).is_some(), "not monotone: {} / {}", text(t), text(&y));
            } }
            if fixed { return true; }
            if list { let _l = shown.lock().unwrap(); println!("STATIC ports {:?} exits {:?} smelters {:?} movers {:?} inert {:?}: {}", ports, (0..64u32).filter(|&b| exits >> b & 1 == 1).map(|b| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, g.inert, text(t)); }
            let bits: Vec<u32> = (0..64).filter(|&b| exits >> b & 1 == 1).collect();
            for m in 1u32..1 << bits.len() {
                let e: u64 = bits.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, &b)| 1u64 << b).sum();
                if measure {
                    let r = orders.iter().map(|o| rate(&site(&design(g, t, ports, e, o), [0.0, 0.0], true))).fold(f64::MAX, f64::min);
                    let mut b = best.lock().unwrap();
                    if r > 0.0 { b.1 += 1; } else if r == 0.0 { b.2 += 1; } else { b.3 += 1; }
                    if r > b.0 + 0.001 {
                        b.0 = r;
                        println!("RATE {r:.4} ports {ports:?} smelters {:?} movers {:?} inert {:?}: {}", g.smelters, g.movers, g.inert, text(t));
                        if let Some(dir) = &out { let mut p = design(g, t, ports, e, &orders[0]); p.want = ask; for i in &mut p.inlets { i.rate = if i.item == SAND { 2.0 * ask } else { ask }; } std::fs::write(format!("{dir}/rate-{r:.3}.json"), p.json()).unwrap(); }
                    }
                    continue;
                }
                let mut hit = None;
                for o in &orders {
                    simmed.fetch_add(1, Ordering::Relaxed);
                    let p = design(g, t, ports, e, o);
                    let need = [1.5 * k as f64, 3.0 * k as f64];
                    let r = (|| {
                        // both flooded, exact, one flooded; then more neighbor orders
                        for (i, r) in [[0.0, 0.0], need, [0.0, need[1]], [need[0], 0.0]].into_iter().enumerate() { runs(&site(&p, r, true), k, Neighbors::Placed, 1500, 2000).or_else(|x| if all && x != "leak" && x != "power" { runs(&site(&p, r, true), k, Neighbors::Placed, 40000, 4000) } else if !quick && i == 0 && matches!(x, "starved" | "slow") { runs(&site(&p, r, true), k, Neighbors::Placed, 10000, 4000) } else { Err(x) }).map_err(|x| ["flood ", "exact ", "coal+ ", "sand+ "][i].to_string() + x)?; }
                        for sd in 0..12u64 { for r in [[0.0, 0.0], need, [0.0, need[1]], [need[0], 0.0]] { runs(&site(&p, r, true), k, if sd == 0 { Neighbors::Reversed } else { Neighbors::Shuffled(sd) }, 3000, 6000).map_err(|x| "orders ".to_string() + x)?; } }
                        Ok::<(), String>(())
                    })();
                    match r { Ok(()) => { hit = Some(p); break; } Err(x) => { let leak = x == "flood leak"; *tally.entry(Box::leak(x.into_boxed_str())).or_default() += 1; if leak && !all { break; } } }
                }
                if let Some(mut p) = hit {
                    // the print's own node, with its links
                    if runs(&site(&p, [0.0, 0.0], false), k, Neighbors::Placed, 1500, 2000).is_err() { nopower.fetch_add(1, Ordering::Relaxed); }
                    let id = good.fetch_add(1, Ordering::Relaxed);
                    let mut s = shown.lock().unwrap();
                    *s += 1;
                    p.name = format!("k{k}-{w}x{h}-{id}");
                    if *s <= 12 { println!("WORKS {} ports {:?} exits {:?} smelters {:?} movers {:?} inert {:?}: {}", p.name, ports, bits.iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|(_, b)| (b / 4, b % 4)).collect::<Vec<_>>(), g.smelters, g.movers, g.inert, text(t)); }
                    if let Some(dir) = &out { if *s <= 100000 { std::fs::write(format!("{dir}/{}.json", p.name), p.json()).unwrap(); } }
                    break;
                }
            }
            true
        });
        let mut wm = why.lock().unwrap();
        for (a, b) in tally { *wm.entry(a).or_default() += b; }
    }); } });
    if measure { let b = best.lock().unwrap(); println!("best rate {:.4} silicon/s; {} prints with their outlets make some, {} stall, {} leak", b.0, b.1, b.2, b.3); }
    println!("k={k} {w}x{h} area {} extra {}: {} geometries, {} of {} port choices, {} static solutions, {} runs, {} work ({} of them not with one node), {} in {:.0}s; fails {:?}", w * h, w * h - 4 * k as i32, gs.len(), n.load(Ordering::Relaxed).min(total), total,
        stat.load(Ordering::Relaxed), simmed.load(Ordering::Relaxed), good.load(Ordering::Relaxed), nopower.load(Ordering::Relaxed), if cut.load(Ordering::Relaxed) { "STOPPED EARLY" } else { "complete" }, start.elapsed().as_secs_f64(), why.lock().unwrap());
}
