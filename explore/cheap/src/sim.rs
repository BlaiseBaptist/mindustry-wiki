//! A port of model/Blocks.bend, for the blocks a print below the known price can hold: belts,
//! junctions, routers, sorters, gates, plastanium conveyors, smelters and nodes. Arrivals are
//! those of model/AnySupply.bend: an inlet brings one item or none in a tick, at most five wait.
pub const SAND: u8 = 0;
pub const COAL: u8 = 1;
pub const SIL: u8 = 2;
const ONE: u32 = 536870912;
const GAP: u32 = 214748368;
const SIDE: u32 = 375809632;
const MID: u32 = 268435456;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum B { Smelter, Node, Conveyor, Titanium, Armored, Plastanium, Junction, Sorter, Inverted, Router, Overflow, Underflow, Void }
use B::*;
pub fn cost(b: B) -> u32 {
    match b { Smelter => 55, Node => 8, Conveyor => 1, Titanium | Armored | Plastanium | Junction | Router => 3, Sorter | Inverted => 4, Overflow | Underflow => 6, Void => 0 }
}
pub fn size(b: B) -> i32 { if b == Smelter { 2 } else { 1 } }
pub fn is_belt(b: B) -> bool { matches!(b, Conveyor | Titanium | Armored) }
pub fn is_gate(b: B) -> bool { matches!(b, Sorter | Inverted | Overflow | Underflow) }
/// rot and every direction: 0 east, 1 north, 2 west, 3 south. set: 3 is none.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Tile { pub b: B, pub x: i32, pub y: i32, pub rot: u8, pub set: u8 }
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct In { pub x: i32, pub y: i32, pub from: u8, pub item: u8 }
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Out { pub x: i32, pub y: i32, pub dir: u8 }
pub const DX: [i32; 4] = [1, 0, -1, 0];
pub const DY: [i32; 4] = [0, 1, 0, -1];

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Cell {
    Belt { n: u8, it: [u8; 3], p: [u32; 3], low: u32, nap: u8 },
    Smelt { coal: u8, sand: u8, made: u8, prog: u32, turn: u8 },
    Held { item: u8, from: u8, gate: bool, age: u8, turns: [u8; 3] },
    Lanes { seen: bool, n: [u8; 4], it: [[u8; 6]; 4], age: [[u8; 6]; 4] },
    Flips([bool; 4]),
    Tray { last: u8, count: u8, full: bool, cool: u8, warm: u8, turn: u8 },
    Still,
}
#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Dock { Hauls, Loads, Unloads }
#[derive(Clone, Debug)]
pub struct Part { pub b: B, pub rot: u8, pub set: u8, pub front: i8, pub aligned: bool, pub near: Vec<(u8, u8)>, pub four: [i8; 4], pub dock: Dock }
#[derive(Clone, Copy, Debug)]
pub struct Feed { pub entry: u8, pub dir: u8, pub back: u8, pub item: u8 }
#[derive(Clone)]
pub struct World {
    pub parts: Vec<Part>, pub feeds: Vec<Feed>, pub cells: Vec<Cell>, pub order: Vec<u8>, pub levels: Vec<u8>,
    pub clock: u8, pub warm: bool, pub fault: bool, pub sold: u32, pub crafts: Vec<u32>, pub places: Vec<Tile>,
    pub float: bool, pub got: Vec<[u32; 2]>,
}
#[derive(Clone, Copy)]
struct From { idx: u8, belt: bool, inst: bool, third: bool, over: bool }
fn plain(i: u8) -> From { From { idx: i, belt: false, inst: false, third: false, over: false } }
fn rounded(s: u32) -> u32 {
    if s < 16777216 { return s; }
    let mut half = 1u32;
    while (s as u64) >= (half as u64) * 33554432 { half *= 2; }
    let bit = half * 2;
    let tie = if s & bit == 0 { half - 1 } else { half };
    (s + tie) & !(bit - 1)
}
fn above(a: u32, b: u32) -> u32 { if b < a { rounded(a - b) } else { 0 } }
fn lead(p: u32, sp: u32, lim: u32) -> u32 { rounded(p + sp).min(lim).min(ONE) }
fn follow(q: u32, ahead: u32, sp: u32, lim: u32) -> u32 { rounded(q + above(above(ahead, GAP), q).min(sp)).min(lim).min(ONE) }

fn touching(p: &Tile, q: &Tile) -> Option<u8> {
    let (ps, qs) = (size(p.b), size(q.b));
    let ox = p.x < q.x + qs && q.x < p.x + ps;
    let oy = p.y < q.y + qs && q.y < p.y + ps;
    if oy && q.x == p.x + ps { return Some(0); }
    if ox && q.y == p.y + ps { return Some(1); }
    if oy && q.x + qs == p.x { return Some(2); }
    if ox && q.y + qs == p.y { return Some(3); }
    None
}
pub fn overlap(p: &Tile, q: &Tile) -> bool {
    p.x < q.x + size(q.b) && q.x < p.x + size(p.b) && p.y < q.y + size(q.b) && q.y < p.y + size(p.b)
}
impl World {
    /// Smelters all have power. None: outside blocks overlap, or two plastanium conveyors touch.
    pub fn new(tiles: &[Tile], ins: &[In], outs: &[Out], float: bool) -> Option<World> {
        let find = |x: i32, y: i32| tiles.iter().position(|t| x >= t.x && x < t.x + size(t.b) && y >= t.y && y < t.y + size(t.b));
        let mut places = tiles.to_vec();
        let mut leads = vec![];
        for i in ins {
            let k = find(i.x, i.y)?;
            let t = tiles[k];
            let (dx, dy, dir) = (DX[i.from as usize], DY[i.from as usize], (i.from + 2) % 4);
            if is_belt(t.b) && t.rot == dir { leads.push((k, i.x + dx, i.y + dy, dir, i.item)); }
            else {
                let b = if is_belt(t.b) { t.b } else { Titanium };
                leads.push((places.len(), i.x + 2 * dx, i.y + 2 * dy, dir, i.item));
                places.push(Tile { b, x: i.x + dx, y: i.y + dy, rot: dir, set: 3 });
            }
        }
        let mut voids = vec![];
        for o in outs {
            let t = tiles[find(o.x, o.y)?];
            let (dx, dy) = (DX[o.dir as usize], DY[o.dir as usize]);
            if is_belt(t.b) && t.rot == o.dir { voids.push(Tile { b: Void, x: o.x + dx, y: o.y + dy, rot: o.dir, set: 3 }); }
            else {
                places.push(Tile { b: Conveyor, x: o.x + dx, y: o.y + dy, rot: o.dir, set: 3 });
                voids.push(Tile { b: Void, x: o.x + 2 * dx, y: o.y + 2 * dy, rot: o.dir, set: 3 });
            }
        }
        let mut feeds = vec![];
        for l in &leads {
            feeds.push(Feed { entry: l.0 as u8, dir: l.3, back: places.len() as u8, item: l.4 });
            places.push(Tile { b: Conveyor, x: l.1, y: l.2, rot: l.3, set: 3 });
        }
        places.extend(voids);
        for i in 0..places.len() { for j in 0..i { if overlap(&places[i], &places[j]) { return None; } } }
        let mut parts = vec![];
        for t in &places {
            let mut near = vec![];
            let mut four = [-1i8; 4];
            for (k, q) in places.iter().enumerate() { if let Some(d) = touching(t, q) { near.push((k as u8, d)); } }
            for &(k, d) in near.iter().rev() { four[d as usize] = k as i8; }
            let front = if is_belt(t.b) || t.b == Plastanium { four[t.rot as usize] } else { -1 };
            let aligned = front >= 0 && is_belt(places[front as usize].b) && places[front as usize].rot == t.rot;
            parts.push(Part { b: t.b, rot: t.rot, set: t.set, front, aligned, near, four, dock: Dock::Hauls });
        }
        // Two plastanium conveyors in line: the first loads, the second unloads. Any other two only stand there.
        for k in 0..parts.len() { if parts[k].b == Plastanium && parts[k].front >= 0 {
            let f = parts[k].front as usize;
            if parts[f].b == Plastanium && parts[f].rot == parts[k].rot { parts[k].dock = Dock::Loads; parts[f].dock = Dock::Unloads; }
        } }
        let cells: Vec<Cell> = places.iter().map(|t| match t.b {
            Smelter => Cell::Smelt { coal: 0, sand: 0, made: 0, prog: 0, turn: 0 },
            Conveyor | Titanium | Armored => Cell::Belt { n: 0, it: [0; 3], p: [0; 3], low: ONE, nap: 0 },
            Junction => Cell::Lanes { seen: true, n: [0; 4], it: [[0; 6]; 4], age: [[0; 6]; 4] },
            Sorter | Inverted | Overflow | Underflow => Cell::Flips([t.rot & 1 == 1, t.rot & 2 == 2, false, false]),
            Router => Cell::Held { item: 3, from: 0, gate: false, age: 0, turns: [0; 3] },
            Plastanium => Cell::Tray { last: 3, count: 0, full: false, cool: 0, warm: 0, turn: 0 },
            _ => Cell::Still,
        }).collect();
        let order = (0..places.len() as u8).filter(|&k| !matches!(places[k as usize].b, Node | Sorter | Inverted | Overflow | Underflow)).collect();
        let n = places.len();
        Some(World { parts, levels: vec![0; feeds.len()], feeds, cells, order, clock: 0, warm: false, fault: false, sold: 0, crafts: vec![0; n], places, float, got: vec![[0; 2]; n] })
    }
    fn take(&self, k: usize, dir: u8, f: From, item: u8, tock: bool) -> Option<Cell> {
        let p = &self.parts[k];
        match self.cells[k] {
            Cell::Belt { n, mut it, p: mut pos, low, .. } => {
                // M.meet: dir against rot. head on: refused.
                if (dir + 2) % 4 == p.rot { return None; }
                let side = dir != p.rot;
                let open = if side { SIDE < low } else { GAP <= low };
                if !open || (p.b == Armored && side && !f.belt) || n == 3 { return None; }
                it[n as usize] = item; pos[n as usize] = if side { MID } else { 0 };
                Some(Cell::Belt { n: n + 1, it, p: pos, low, nap: 0 })
            }
            Cell::Smelt { coal, sand, made, prog, turn } => match item {
                COAL if coal < 10 => Some(Cell::Smelt { coal: coal + 1, sand, made, prog, turn }),
                SAND if sand < 10 => Some(Cell::Smelt { coal, sand: sand + 1, made, prog, turn }),
                _ => None,
            },
            Cell::Held { item: h, turns, .. } => if h == 3 { Some(Cell::Held { item, from: f.idx, gate: f.over, age: 0, turns }) } else { None },
            Cell::Lanes { seen, mut n, mut it, mut age } => {
                let d = dir as usize;
                if n[d] < 6 && p.four[d] >= 0 { let i = n[d] as usize; it[d][i] = item; age[d][i] = (seen == tock) as u8; n[d] += 1; Some(Cell::Lanes { seen, n, it, age }) } else { None }
            }
            Cell::Tray { last, count, cool, warm, turn, .. } => {
                if p.dock == Dock::Loads && warm == 0 && (count == 0 || last == item) && count < 10 && p.front != f.idx as i8 {
                    Some(Cell::Tray { last: item, count: count + 1, full: true, cool, warm, turn }) } else { None }
            }
            _ => None,
        }
    }
    fn plan(&self, k: usize, dir: u8, f: From, item: u8, fuel: u8) -> Option<(u8, Option<u8>)> {
        let p = &self.parts[k];
        let Cell::Flips(bits) = self.cells[k] else { return None };
        let on = From { idx: k as u8, belt: false, inst: true, third: f.inst, over: p.b == Overflow };
        let ok = |d: u8| p.four[d as usize] >= 0 && self.accepts(fuel - 1, p.four[d as usize] as usize, d, on, item);
        let (l, r, b) = ((dir + 1) % 4, (dir + 3) % 4, (dir + 2) % 4);
        let split = |a: u8, oa: bool, c: u8, oc: bool, at: u8| match (oa, oc) {
            (true, true) => Some((if bits[at as usize] { c } else { a }, Some(at))),
            (true, false) => Some((a, None)), (false, true) => Some((c, None)), _ => None };
        match p.b {
            Overflow => if ok(dir) { Some((dir, None)) } else { split(l, ok(l), r, ok(r), b) },
            Underflow => split(l, ok(l), r, ok(r), b).or_else(|| if ok(dir) { Some((dir, None)) } else { None }),
            _ => { let same = p.set == item; let ahead = if p.b == Sorter { same } else { !same };
                if ahead { if ok(dir) { Some((dir, None)) } else { None } } else { split(r, ok(r), l, ok(l), dir) } }
        }
    }
    fn accepts(&self, fuel: u8, k: usize, dir: u8, f: From, item: u8) -> bool {
        if fuel == 0 { return false; }
        match self.parts[k].b { Void => true, b if is_gate(b) => !f.third && self.plan(k, dir, f, item, fuel).is_some(), _ => self.take(k, dir, f, item, false).is_some() }
    }
    fn hand(&mut self, fuel: u8, k: usize, dir: u8, f: From, item: u8, tock: bool) {
        assert!(fuel > 0);
        match self.parts[k].b {
            Void => if item == SIL { self.sold += 1 } else { self.fault = true },
            b if is_gate(b) => {
                let (d, flip) = self.plan(k, dir, f, item, fuel).unwrap();
                if let (Some(at), Cell::Flips(bits)) = (flip, &mut self.cells[k]) { bits[at as usize] ^= true; }
                let on = From { idx: k as u8, belt: false, inst: true, third: f.inst, over: b == Overflow };
                self.hand(fuel - 1, self.parts[k].four[d as usize] as usize, d, on, item, tock)
            }
            _ => {
                let woke = matches!(self.cells[k], Cell::Belt { nap: 60, .. });
                if self.parts[k].b == Smelter { self.got[k][item as usize] += 1; }
                self.cells[k] = self.take(k, dir, f, item, tock).unwrap();
                if woke { self.order.push(k as u8); }
            }
        }
    }
    fn give(&mut self, k: i8, dir: u8, f: From, item: u8, tock: bool) -> bool {
        if k < 0 || !self.accepts(3, k as usize, dir, f, item) { return false; }
        self.hand(3, k as usize, dir, f, item, tock); true
    }
    fn scan(&self, me: usize, turn: u8, item: u8, skip: i32) -> Option<(u8, u8, u8)> {
        let near = &self.parts[me].near;
        for late in [true, false] { for (k, &(to, dir)) in near.iter().enumerate() {
            if (turn as usize <= k) == late && to as i32 != skip && self.accepts(3, to as usize, dir, plain(me as u8), item) { return Some((k as u8, to, dir)); }
        } }
        None
    }
    fn update(&mut self, i: usize, fire: bool, tock: bool) {
        let b = self.parts[i].b;
        match self.cells[i] {
            Cell::Belt { n, it, p, nap, .. } => {
                let (front, rot, aligned) = (self.parts[i].front, self.parts[i].rot, self.parts[i].aligned);
                let sp = if b == Conveyor { 18790482 } else { 43003360 };
                let lim = if aligned { let l = if let Cell::Belt { low, .. } = self.cells[front as usize] { low } else { ONE }; rounded(ONE - above(GAP, l)) } else { ONE };
                let mut c = (0u8, [0u8; 3], [0u32; 3]);
                let mut gone = 0;
                let from = From { idx: i as u8, belt: true, inst: false, third: false, over: false };
                while gone < n && { let q = lead(p[gone as usize], sp, lim); q >= ONE && self.give(front, rot, from, it[gone as usize], tock) } { gone += 1; }
                let mut ahead = 0; let mut low = ONE;
                for j in gone..n {
                    let q = if j == gone { lead(p[j as usize], sp, lim) } else { follow(p[j as usize], ahead, sp, lim) };
                    c.1[c.0 as usize] = it[j as usize]; c.2[c.0 as usize] = q; c.0 += 1; ahead = q; low = low.min(q);
                }
                let nap = if n == 0 { if nap < 60 { nap + 1 } else { nap } } else { 0 };
                self.cells[i] = Cell::Belt { n: c.0, it: c.1, p: c.2, low, nap };
            }
            Cell::Smelt { mut coal, mut sand, mut made, mut prog, mut turn } => {
                let (gain, full) = if self.float { (13421773, ONE) } else { (1, 40) };
                if self.warm && made < 10 && coal >= 1 && sand >= 2 {
                    let p = rounded(prog + gain);
                    if p < full { prog = p.min(ONE); } else {
                        coal -= 1; sand -= 2; self.crafts[i] += 1; prog = p - full;
                        if let Some((k, to, dir)) = self.scan(i, turn, SIL, -1) { self.hand(3, to as usize, dir, plain(i as u8), SIL, tock); turn = k + 1; } else { made += 1; }
                    }
                }
                if fire && made > 0 {
                    if let Some((k, to, dir)) = self.scan(i, turn, SIL, -1) { self.hand(3, to as usize, dir, plain(i as u8), SIL, tock); turn = k + 1; made -= 1; }
                }
                self.cells[i] = Cell::Smelt { coal, sand, made, prog, turn };
            }
            Cell::Held { item, from, gate, age, mut turns } if item < 3 => {
                let age = (age + 1).min(8);
                self.cells[i] = Cell::Held { item, from, gate, age, turns };
                if let Some((k, to, dir)) = self.scan(i, turns[item as usize], item, if gate { from as i32 } else { -1 }) {
                    let slow = self.parts[to as usize].b == Router || is_gate(self.parts[to as usize].b);
                    if age == 8 || !slow {
                        turns[item as usize] = k + 1;
                        self.hand(3, to as usize, dir, plain(i as u8), item, tock);
                        self.cells[i] = Cell::Held { item: 3, from: 0, gate: false, age: 0, turns };
                    }
                }
            }
            Cell::Lanes { mut n, mut it, mut age, .. } => {
                for d in 0..4usize { if n[d] > 0 && age[d][0] >= 26 && self.give(self.parts[i].four[d], d as u8, plain(i as u8), it[d][0], tock) {
                    for j in 1..6 { it[d][j - 1] = it[d][j]; age[d][j - 1] = age[d][j]; } n[d] -= 1; it[d][n[d] as usize] = 0; age[d][n[d] as usize] = 0; } }
                for d in 0..4 { for j in 0..n[d] as usize { age[d][j] = (age[d][j] + 1).min(26); } }
                self.cells[i] = Cell::Lanes { seen: tock, n, it, age };
            }
            Cell::Tray { last, mut count, full, cool, warm, mut turn } => {
                let (cool, warm) = (cool.saturating_sub(1), warm.saturating_sub(1));
                self.cells[i] = Cell::Tray { last, count, full, cool, warm, turn };
                if !full || cool > 0 { return; }
                if self.parts[i].dock == Dock::Unloads {
                    while count > 0 { let Some((k, to, dir)) = self.scan(i, turn, last, -1) else { break };
                        self.hand(3, to as usize, dir, plain(i as u8), last, tock); turn = k + 1; count -= 1; }
                    self.cells[i] = if count == 0 { Cell::Tray { last: 3, count, full: false, cool: 0, warm: 0, turn } } else { Cell::Tray { last, count, full: true, cool: 0, warm: 0, turn } };
                } else if self.parts[i].dock == Dock::Hauls || count > 9 {
                    let f = self.parts[i].front;
                    if f >= 0 { if let Cell::Tray { count: c2, full: false, turn: t2, .. } = self.cells[f as usize] {
                        self.cells[i] = Cell::Tray { last, count: 0, full: false, cool: 30, warm: 15, turn };
                        self.cells[f as usize] = Cell::Tray { last, count: c2 + count, full: true, cool: 16, warm: 0, turn: t2 };
                    } }
                }
            }
            _ => {}
        }
    }
    /// Another luck: the neighbors of every building in the order that `pick` draws.
    pub fn shuffle(&mut self, pick: &mut dyn FnMut(u64) -> u64) {
        for p in &mut self.parts { for i in (1..p.near.len()).rev() { let j = pick(i as u64 + 1) as usize; p.near.swap(i, j); } }
    }
    /// One tick; bring: does an item come at each feed.
    pub fn tick(&mut self, bring: &[bool]) {
        self.clock = if self.clock >= 19 { 0 } else { self.clock + 1 };
        let (fire, tock) = (self.clock % 5 == 0, self.clock % 2 == 0);
        for f in 0..self.feeds.len() {
            let Feed { entry, dir, back, item } = self.feeds[f];
            let mut l = self.levels[f] + bring[f] as u8;
            for _ in 0..6 { if l >= 1 && self.give(entry as i8, dir, From { idx: back, belt: true, inst: false, third: false, over: false }, item, tock) { l -= 1; } }
            self.levels[f] = l.min(5);
        }
        // The order with done and todo as Blocks.run has them.
        let mut i = 0;
        while i < self.order.len() {
            let k = self.order[i] as usize;
            self.update(k, fire, tock);
            if let Cell::Belt { nap: 60, .. } = self.cells[k] { self.order.swap_remove(i); } else { i += 1; }
        }
        self.warm = true;
    }
}
/// The count of model/AnySupply.owed: an inlet owes less than one item at num/den a tick.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub struct Debt { pub num: u32, pub den: u32, pub owed: u32 }
impl Debt {
    pub fn must(&self) -> bool { self.owed + self.num >= self.den }
    pub fn after(&mut self, came: bool, full: bool) -> bool {
        self.owed = if full { 0 } else if came { (self.owed + self.num).saturating_sub(self.den) } else { self.owed + self.num };
        self.owed < self.den
    }
}
