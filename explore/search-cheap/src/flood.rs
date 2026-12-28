//! Where items can get, over-approximated: taken over from explore/sat/small (claude/bend-sat2), with
//! empty tiles as a type of their own and open tiles that can only become what the money left can buy.
use crate::*;

/// Where items of one kind can get, over-approximated. Wild movers do everything.
pub struct Flood<'a> { cap: i32, pub lifts: bool, /** of open tiles: whom they refuse */ pub no: &'a [u8], g: &'a Geo, t: &'a [T], item: u8, pub smelters: u32, pub exits: u64, pub seen: Vec<u32>, stack: Vec<(u8, u8, u8)>, ports: [(u8, u8); 2] }
impl<'a> Flood<'a> {
    pub fn new(g: &'a Geo, t: &'a [T], item: u8, ports: [(u8, u8); 2], cap: i32) -> Self { Flood { cap, lifts: cap >= 55, no: &[], g, t, item, smelters: 0, exits: 0, seen: vec![0; t.len()], stack: vec![], ports } }
    /// An item moving in direction d reaches mover j. n: gates and sorters passed in this call.
    /// from belt: the giver is a belt.
    pub fn enter(&mut self, j: u8, d: u8, n: u8, belt: bool) {
        let back = (d + 2) % 4;
        let ok = match self.t[j as usize] {
            Wild => self.cap > 0 && (self.no.is_empty() || self.no[j as usize] >> (2 * back + belt as u8) & 1 == 0),
            Inert | Node => false,
            Belt(2, r) => r != back && (belt || r == d),
            // only a loading end takes items: it faces another plastanium conveyor that doesn't face back
            Belt(3, r) => r != back && self.ahead(j, r) != 0,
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
    /// What a plastanium conveyor faces: 0 none of its kind (or one that faces back), 1 an open tile, 2 another.
    fn ahead(&self, j: u8, r: u8) -> u8 {
        match self.g.side[j as usize][r as usize] {
            Some(Cell::Mover(m)) => match self.t[m as usize] { Wild => 1, Belt(3, q) if q != (r + 2) % 4 => 2, _ => 0 },
            _ => 0,
        }
    }
    pub fn push(&mut self, j: u8, d: u8, n: u8) {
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
    pub fn give(&mut self, j: u8, d: u8, n: u8) {
        let belt = matches!(self.t[j as usize], Belt(0..=2, _));
        let open = self.t[j as usize] == Wild;
        match self.g.side[j as usize][d as usize] {
            None => if !self.ports.contains(&(j, d)) && !self.pumps(j) && !self.supplied(j) { self.exits |= 1 << (j * 4 + d); },
            Some(Cell::Smelter(s)) => if self.item != SILICON { self.smelter(s); },
            Some(Cell::Mover(m)) => { self.enter(m, d, n, belt || open); if open { self.enter(m, d, n, false); } }
            Some(Cell::Inert) => {}
        }
    }
    pub fn smelter(&mut self, s: u8) {
        if self.smelters >> s & 1 == 1 { return; }
        self.smelters |= 1 << s;
        self.lift(s);
    }
    /// Unloaders beside smelter s take the item out.
    pub fn lift(&mut self, s: u8) {
        for i in 0..self.g.touch[s as usize].len() {
            let (j, _) = self.g.touch[s as usize][i];
            if match self.t[j as usize] { Wild => self.lifts, Unloader(3) => true, Unloader(i) => i == self.item, _ => false } { self.push(j, 4, 0); }
        }
    }
    pub fn run(&mut self) {
        while let Some((j, d, n)) = self.stack.pop() {
            match self.t[j as usize] {
                Inert | Node => {}
                Wild => {
                    for e in 0..4 { self.give(j, e, 0); }
                    // it may become plastanium, which an unloader empties
                    for e in 0..4 { if let Some(Cell::Mover(m)) = self.g.side[j as usize][e] { if matches!(self.t[m as usize], Unloader(_)) { self.push(m, 4, 0); } } }
                    // or feed one
                    for e in 0..4u8 { if let Some(Cell::Mover(m)) = self.g.side[j as usize][e as usize] { if matches!(self.t[m as usize], Belt(3, r) if r != (e + 2) % 4) { self.push(m, 4, 0); } } }
                    for m in 0..self.t.len() as u8 { if m != j && self.may_link(j, m) { self.push(m, 4, 0); } }
                }
                Belt(3, r) => {
                    let ahead = self.ahead(j, r);
                    if ahead > 0 { if let Some(Cell::Mover(m)) = self.g.side[j as usize][r as usize] { self.push(m, 4, 0); } }
                    // only an unloading end hands items out: nothing of its kind ahead, one behind that faces it
                    let behind = match self.g.side[j as usize][(r as usize + 2) % 4] { Some(Cell::Mover(m)) => matches!(self.t[m as usize], Wild) || self.t[m as usize] == Belt(3, r), _ => false };
                    if ahead < 2 && behind { for e in 0..4 { if e != (r + 2) % 4 { self.give(j, e, 0); } } }
                    // an unloader may take from a plastanium tile
                    for e in 0..4 { if let Some(Cell::Mover(m)) = self.g.side[j as usize][e] { if (matches!(self.t[m as usize], Unloader(_)) || self.t[m as usize] == Wild && self.lifts) { self.push(m, 4, 0); } } } }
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
    pub fn pumps(&self, j: u8) -> bool {
        match self.t[j as usize] { Unloader(0 | 1) => true, Unloader(3) => self.g.side[j as usize].iter().any(|c| matches!(c, Some(Cell::Smelter(_)))), _ => false }
    }
    /// Coal or sand surely comes to j, and j hands it to every side that takes it: j is a router,
    /// distributor, or bridge or phase end, and the way from an inlet to j has no other branch. (If
    /// an item could stay on that way for ever, the only inlet for it would be blocked.) So
    /// an outlet beside j leaks.
    pub fn supplied(&self, j: u8) -> bool {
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
    /// Could wild mover j become a bridge or phase conveyor linked to m, within the money left?
    pub fn may_link(&self, j: u8, m: u8) -> bool {
        match self.t[m as usize] {
            Wild => self.cap >= 24 && self.inline(j, m, 4) || self.cap >= 64 && self.inline(j, m, 12),
            Span(0, _) => self.cap >= 12 && self.inline(j, m, 4),
            Span(1, _) => self.cap >= 32 && self.inline(j, m, 12),
            _ => false,
        }
    }
    pub fn inline(&self, a: u8, b: u8, r: i32) -> bool {
        let (p, q) = (self.g.movers[a as usize], self.g.movers[b as usize]);
        (p.0 == q.0 && (p.1 - q.1).abs() <= r) || (p.1 == q.1 && (p.0 - q.0).abs() <= r)
    }
}

/// Does item i, moving in direction e, always get into the thing at that side of j in the end, when
/// `o` is an outlet? `free`: movers that never stay full (bit 4), or for junctions the lanes that don't.
pub fn goes(g: &Geo, t: &[T], o: (u8, u8), free: &[u32], j: u8, e: u8, i: u8, inst: bool, belt: bool) -> bool {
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
pub fn ends(g: &Geo, t: &[T], j: u8) -> Vec<u8> {
    (0..4).filter(|&e| !t.iter().enumerate().any(|(m, y)| matches!(y, Span(_, to) if *to == j) && toward(g, j as usize, m) == e)).collect()
}

/// Would coal or sand surely come out if (j, d) = o were an outlet? `seen`: per item, the movers it can
/// get to at most. "i surely comes to j" means: as long as j takes items, one more i comes some day. It holds for the
/// inlet block. It goes on from j to a neighbour if j hands i to that neighbour whenever it takes
/// one, in turn with the others, and j can't be stuck with another item: nothing but i gets into j,
/// or everything that does always finds a way on (`free`), or j holds nothing (sorter, gate).
pub fn leaks(g: &Geo, t: &[T], ports: [(u8, u8); 2], seen: &[u32; 3], o: (u8, u8)) -> bool {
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
    for (item, p) in [(COAL, ports[0]), (SAND, ports[1])] {
        let mixed = (0..3).filter(|&i| i != item as usize).fold(0, |a, i| a | seen[i]);
        let mut done = vec![0u32; t.len()];
        let mut todo: Vec<(u8, u8, bool)> = vec![(p.0, (p.1 + 2) % 4, false)];
        // An unset unloader (or one set to this item) beside a smelter takes the item out of it, since
        // it serves blocks that can't be unloaded before smelters (Unloader.comparator), then by
        // load, then by last use. A belt or bridge can lose to an emptier block, so those count
        // only when no other mover is beside the unloader (an outlet can't be, see `pumps`).
        for (u, x) in t.iter().enumerate() {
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
pub fn toward(g: &Geo, a: usize, b: usize) -> u8 {
    let (a, b) = (g.movers[a], g.movers[b]);
    if b.0 > a.0 { 0 } else if b.1 > a.1 { 1 } else if b.0 < a.0 { 2 } else { 3 }
}

