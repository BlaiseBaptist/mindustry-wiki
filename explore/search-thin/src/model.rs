//! The automaton: a print of height h read cell by cell, bottom to top, west to east.
//! README.md states the conditions; every one is necessary for a working print.
//!
//! Three "support" relations, one per item. `x <- y` for coal and sand: y hands the item to x.
//! For silicon: x hands its silicon to y. A block is *good* for coal when coal gets to it from the
//! inlet, for silicon when silicon in it can get to an outlet. Every smelter must be good for all three.

use crate::few::Few;

pub const GOOD: u16 = 1 << 15;

/// What a side of a placed block shows to the block that comes next to it.
#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Class {
    /// nothing that moves items: node, empty, outside
    X,
    /// left half of a smelter, bottom and top: the next cell east is the same smelter
    Sb,
    St,
    /// a bottom left smelter cell: the next cell north is the same smelter
    Su,
    /// a finished side of a smelter
    S,
    /// unloader
    U,
    /// a mover that an unloader may take from (plastanium)
    P,
    /// any other mover
    N,
}
use Class::*;
const CLASSES: [Class; 8] = [X, Sb, St, Su, S, U, P, N];

/// Labels: a number of a node in `dep`, or one of these.
pub const OK: u8 = 15;
pub const NO: u8 = 14;

/// `need`, bit per item: across this side the block may become good for the item (coal and sand:
/// they come in here; silicon: it goes out here). `give`: across this side it may make the next
/// block good (coal and sand go out, silicon comes in). `lab`: who the block is, per item.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Tok { pub class: Class, pub need: u8, pub give: u8, pub lab: [u8; 3] }
pub const EMPTY: Tok = Tok { class: X, need: 0, give: 0, lab: [NO; 3] };

/// A bridge or phase link still open at the cut.
#[derive(Clone, Copy, PartialEq, Eq, Debug, PartialOrd, Ord)]
pub struct Link {
    /// row; 31: runs north in this column
    pub row: u8,
    /// true: the tile sends towards tiles still to come; false: it is the target of a link still to come
    pub sends: bool,
    pub age: u8,
    /// a target that some link has already chosen
    pub used: bool,
    /// not 0: the tile that has another open link with the same number (one sends, one waits)
    pub tag: u8,
    pub t: LT,
}
/// need, give and labels of a link, as in `Tok`
#[derive(Clone, Copy, PartialEq, Eq, Debug, PartialOrd, Ord)]
pub struct LT { pub need: u8, pub give: u8, pub lab: [u8; 3] }
const NOLINK: Link = Link { row: 0, sends: false, age: 0, used: false, tag: 0, t: LT { need: 0, give: 0, lab: [NO; 3] } };
pub const UP: u8 = 31;
pub const SKY: u8 = 15;

#[derive(Clone, Debug)]
pub struct State {
    pub tok: Few<Tok, 6>,
    pub up: Tok,
    pub links: Few<Link, 24>,
    /// per item and node: the nodes any of which would make it good; GOOD if it is
    pub dep: [Few<u16, 14>; 3],
    /// per item: sets of nodes, one of each must become good
    pub want: [Few<u16, 14>; 3],
    /// inlets left, coal and sand
    pub left: [u8; 2],
    /// nodes still to count, columns since the last node, age of the oldest smelter without one
    pub nodes: u8,
    pub near: u8,
    pub dark: u8,
    /// an outlet has been placed
    pub exit: bool,
}

#[derive(Clone, Debug)]
pub struct Cfg {
    pub h: usize,
    pub inlets: [u8; 2],
    /// the inlets that must be a phase conveyor (all above 11/s): number of coal and sand inlets that needn't
    pub big: [bool; 2],
    pub nodes: u8,
    /// range of a link (12: phase conveyor); 0: any distance
    pub range: u8,
    /// items that count (coal, sand, silicon); the others are everywhere for free
    pub items: [bool; 3],
    /// laser range counts
    pub laser: bool,
    /// for the bound for every k: inlets don't run out
    pub endless: bool,
    /// no rule about leaks: every mover, unloader or link end at the edge is an outlet too and hands out all it gets
    pub open: bool,
}

/// What stands in a cell, for witnesses.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Cell {
    Inert,
    Smelter,
    /// "-" : the rest of a smelter
    Part,
    Mover,
    Unloader,
    End,
    /// link direction 0 E 1 N 2 W 3 S
    Start(u8),
    /// outlet side, modes of coal, sand (0 straight along the edge, 1 turning), silicon (0 from the back, 1 from the sides, 2 all)
    Out(u8, u8, u8, u8),
    /// an unloader or a bridge end that is an outlet
    OutU(u8),
    OutE(u8),
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Step { pub cell: Cell, pub coal: bool, pub sand: bool }

const REACH: u8 = 6;

/// May an item move from a block of class a into one of class b that touches it?
fn moves(a: Class, b: Class, i: usize) -> bool {
    if b == U { matches!(a, S | P) } else { a != S || i == 2 }
}

impl State {
    pub fn start(c: &Cfg) -> State {
        let mut tok = Few::new(EMPTY);
        for _ in 0..c.h { tok.push(EMPTY); }
        State { tok, up: EMPTY, links: Few::new(NOLINK), dep: [Few::new(0); 3], want: [Few::new(0); 3], left: c.inlets, nodes: c.nodes, near: 99, dark: 0, exit: false }
    }
    /// What the bound on the rest of the print depends on: inlets left, nodes to count, no outlet yet.
    pub fn class(&self, c: &Cfg) -> usize { (((self.left[0].min(c.inlets[0]) as usize * (c.inlets[1] as usize + 1)) + self.left[1].min(c.inlets[1]) as usize) * 4 + self.nodes as usize) * 2 + !self.exit as usize }
    pub fn classes(c: &Cfg) -> Vec<State> {
        let mut v = vec![];
        for a in 0..=c.inlets[0] { for b in 0..=c.inlets[1] { for n in 0..4 { for e in [true, false] { let s = State::perfect(c, [a, b], n, e); assert!(s.class(c) == v.len()); v.push(s); } } } }
        v
    }
    /// A cut at least as good as any other of its class: whatever stands west of it is one block that touches
    /// every row, gives every item it can get, takes silicon, and has links over the cut in every row as often as
    /// wanted (tag SKY). It is good for an item once an inlet (an outlet) is placed; until then the rest must do it.
    pub fn perfect(c: &Cfg, left: [u8; 2], nodes: u8, exit: bool) -> State {
        let mut s = State::start(c);
        let done = [left[0] < c.inlets[0] || !c.items[0], left[1] < c.inlets[1] || !c.items[1], exit || !c.items[2]];
        let lab = s.block(done, c);
        for i in 0..3 { if !done[i] { s.want[i].push(1 << lab[i]); } }
        for t in s.tok.iter_mut() { *t = Tok { class: P, need: 7, give: 7, lab }; }
        s.nodes = nodes;
        s.near = c.laser as u8;
        s.left = left;
        s.exit = exit;
        for r in 0..c.h as u8 { for sends in [false, true] { s.links.push(Link { row: r, sends, age: 1, used: true, tag: SKY, t: if sends { LT { need: 4, give: 3, lab } } else { LT { need: 3, give: 4, lab } } }); } }
        assert!(s.tidy());
        s
    }
    /// A new block: its labels.
    fn block(&mut self, good: [bool; 3], c: &Cfg) -> [u8; 3] {
        std::array::from_fn(|i| if good[i] || !c.items[i] { OK } else { self.dep[i].push(0); assert!(self.dep[i].len() < 14); self.dep[i].len() as u8 - 1 })
    }
    /// y good makes x good
    fn edge(&mut self, i: usize, x: u8, y: u8) {
        if x == y || x >= NO || y == NO { return; }
        let d = &mut self.dep[i];
        if d[x as usize] == GOOD { return; }
        let b = 1u16 << x;
        let add = if y == OK || d[y as usize] == GOOD { GOOD } else { d[y as usize] | 1 << y };
        for z in 0..d.len() { if (z == x as usize || d[z] & b != 0) && d[z] != GOOD { d[z] = if add == GOOD { GOOD } else { d[z] | add }; } }
    }
    fn touch(&mut self, a: Tok, b: Tok) {
        for (x, y) in [(a, b), (b, a)] {
            for i in 0..3 {
                if x.need & y.give >> 0 & 1 << i == 0 { continue; }
                let (from, to) = if i < 2 { (y, x) } else { (x, y) };
                if moves(from.class, to.class, i) { self.edge(i, x.lab[i], y.lab[i]); }
            }
        }
    }
    /// Brings the state into a normal form: what can't matter any more is dropped. False if some smelter
    /// can't be helped, or a link carries nothing of use (then a node in place of its tile is as good).
    pub fn tidy(&mut self) -> bool {
        for i in 0..3 {
            let n = self.dep[i].len();
            let bit = 1u8 << i;
            let d = &self.dep[i];
            // gates: nodes that may still become good directly
            let (mut gate, mut gives) = (0u16, 0u16);
            let mut look = |need: &mut u8, give: u8, lab: &mut u8| {
                if *lab < NO && d[*lab as usize] == GOOD { *lab = OK; }
                if *lab >= NO { *need &= !bit; }
                if *need & bit != 0 { gate |= 1 << *lab; }
                if give & bit != 0 && *lab < NO { gives |= 1 << *lab; }
            };
            for t in self.tok.iter_mut().chain([&mut self.up]) { look(&mut t.need, t.give, &mut t.lab[i]); }
            for l in self.links.iter_mut() { look(&mut l.t.need, l.t.give, &mut l.t.lab[i]); }
            // R(x): the gates that would make x good
            let mut r = [0u16; 16];
            for x in 0..n { r[x] = if d[x] == GOOD { GOOD } else { (d[x] | 1 << x) & gate }; }
            // gates that make each other good are one
            let mut rep: [u8; 16] = std::array::from_fn(|x| x as u8);
            for x in 0..n { if gate >> x & 1 == 1 { for y in 0..x { if gate >> y & 1 == 1 && rep[y] == y as u8 && r[x] >> y & 1 == 1 && r[y] >> x & 1 == 1 { rep[x] = y as u8; break; } } } }
            let merge = |m: u16| if m == GOOD { GOOD } else { let mut o = 0; for x in 0..n { if m >> x & 1 == 1 { o |= 1 << rep[x]; } } o };
            for x in r.iter_mut() { *x = merge(*x); }
            let mut w: Few<u16, 14> = Few::new(0);
            for &c in self.want[i].iter() {
                let (mut full, mut sat) = (0, false);
                for o in 0..n { if c >> o & 1 == 1 { if r[o] == GOOD { sat = true; } else { full |= r[o]; } } }
                if sat { continue; }
                if full == 0 { return false; }
                w.push(full);
            }
            w.sort_by_key(|c| (c.count_ones(), *c));
            let mut keep: Few<u16, 14> = Few::new(0);
            for &c in w.iter() { if !keep.iter().any(|&k| k & c == k) { keep.push(c); } }
            // of use: gates in a set, or that make something good that gives
            let mut useful = keep.iter().fold(0, |a, &c| a | c);
            for x in 0..n { if gives >> x & 1 == 1 && r[x] != GOOD { useful |= r[x]; } }
            // new numbers, in the order of the cut
            let mut ids: Few<(u16, bool, u8), 14> = Few::new((0, false, 0));
            let mut fix = |need: &mut u8, give: &mut u8, lab: &mut u8| {
                if *lab == OK { if *give & bit == 0 { *lab = NO; } return; }
                if *lab == NO { *give &= !bit; *need &= !bit; return; }
                let x = *lab as usize;
                if r[x] == 0 { *give &= !bit; }
                if useful >> rep[x] & 1 == 0 { *need &= !bit; }
                if (*need | *give) & bit == 0 { *lab = NO; return; }
                let g = gate >> x & 1 == 1 && useful >> rep[x] & 1 == 1;
                let key = (r[x], g, if g { rep[x] } else { 0 });
                *lab = match ids.iter().position(|k| *k == key) { Some(j) => j, None => { ids.push(key); ids.len() - 1 } } as u8;
            };
            for t in self.tok.iter_mut().chain([&mut self.up]) { fix(&mut t.need, &mut t.give, &mut t.lab[i]); }
            for l in self.links.iter_mut() { fix(&mut l.t.need, &mut l.t.give, &mut l.t.lab[i]); }
            let ren = |m: u16, me: usize| { let mut o = 0; for (j, k) in ids.iter().enumerate() { if k.1 && j != me && m >> k.2 & 1 == 1 { o |= 1 << j; } } o };
            self.dep[i].clear();
            for (j, k) in ids.iter().enumerate() { self.dep[i].push(ren(k.0, j)); }
            self.want[i].clear();
            for &c in keep.iter() { self.want[i].push(ren(c, 99)); }
            self.want[i].sort();
        }
        for t in self.tok.iter_mut().chain([&mut self.up]) { if t.need | t.give == 0 && matches!(t.class, S | U | P | N) { *t = EMPTY; } }
        if self.links.iter().any(|l| l.t.need | l.t.give == 0 && l.tag != SKY && (l.sends || !l.used)) { return false; }
        self.links.retain(|l| l.t.need | l.t.give != 0);
        if self.links.iter().any(|l| l.tag != 0 && l.tag != SKY) {
            let old = self.links;
            for l in self.links.iter_mut() { if l.tag != SKY && old.iter().filter(|m| m.tag == l.tag).count() < 2 { l.tag = 0; } }
        }
        self.links.sort();
        let mut seen: Few<u8, 24> = Few::new(0);
        for l in self.links.iter_mut() { if l.tag > 0 && l.tag != SKY { l.tag = match seen.iter().position(|&t| t == l.tag) { Some(j) => j, None => { seen.push(l.tag); seen.len() - 1 } } as u8 + 1; } }
        true
    }
    pub fn key(&self) -> Box<[u8]> {
        let mut v = Vec::with_capacity(48);
        let t = |need: u8, give: u8, lab: [u8; 3], v: &mut Vec<u8>| { v.push(need | give << 4); v.push(lab[0] | lab[1] << 4); v.push(lab[2]); };
        for x in self.tok.iter().chain([&self.up]) {
            if x.class == X { v.push(0); continue; }
            v.push(x.class as u8);
            t(x.need, x.give, x.lab, &mut v);
        }
        v.extend([self.left[0] | self.left[1] << 3 | self.nodes << 6, self.near.min(30) | (self.exit as u8) << 7, self.dark]);
        v.push(self.links.len() as u8);
        for l in self.links.iter() { v.push(l.row | (l.sends as u8) << 5 | (l.used as u8) << 6); v.push(l.age | l.tag << 4); t(l.t.need, l.t.give, l.t.lab, &mut v); }
        for i in 0..3 {
            v.push(self.dep[i].len() as u8 | (self.want[i].len() as u8) << 4);
            for d in self.dep[i].iter().chain(self.want[i].iter()) { v.extend(d.to_le_bytes()); }
        }
        v.into()
    }
    pub fn read(k: &[u8], h: usize) -> State {
        struct R<'a>(&'a [u8], usize);
        impl R<'_> {
            fn b(&mut self) -> u8 { self.1 += 1; self.0[self.1 - 1] }
            fn m(&mut self) -> u16 { let a = self.b(); u16::from_le_bytes([a, self.b()]) }
            fn l(&mut self) -> LT { let (a, b, c) = (self.b(), self.b(), self.b()); LT { need: a & 7, give: a >> 4, lab: [b & 15, b >> 4, c] } }
            fn t(&mut self) -> Tok { let c = CLASSES[self.b() as usize]; if c == X { return EMPTY; } let l = self.l(); Tok { class: c, need: l.need, give: l.give, lab: l.lab } }
        }
        let mut r = R(k, 0);
        let mut tok = Few::new(EMPTY);
        for _ in 0..h { tok.push(r.t()); }
        let up = r.t();
        let (f, near, dark) = (r.b(), r.b(), r.b());
        let n = r.b();
        let mut links = Few::new(NOLINK);
        for _ in 0..n { let (x, y) = (r.b(), r.b()); links.push(Link { row: x & 31, sends: x >> 5 & 1 == 1, used: x >> 6 & 1 == 1, age: y & 15, tag: y >> 4, t: r.l() }); }
        let (mut dep, mut want) = ([Few::new(0); 3], [Few::new(0); 3]);
        for i in 0..3 { let n = r.b(); for _ in 0..n & 15 { let m = r.m(); dep[i].push(m); } for _ in 0..n >> 4 { let m = r.m(); want[i].push(m); } }
        State { tok, up, links, dep, want, left: [f & 7, f >> 3 & 7], nodes: f >> 6, near: near & 127, dark, exit: near >> 7 == 1 }
    }
    /// A smelter starts in this column: is a node near enough on the west?
    fn lit(&mut self) { if self.near > REACH && self.dark == 0 { self.dark = 1; } }
}

impl State {
    /// Between columns: the state or its reflection (rows upside down), whichever has the smaller key. True: reflected.
    pub fn upright(&mut self) -> bool {
        let mut m = self.clone();
        let h = m.tok.len();
        m.tok.reverse();
        for t in m.tok.iter_mut() { t.class = match t.class { Sb => St, St => Sb, c => c }; }
        for l in m.links.iter_mut() { l.row = h as u8 - 1 - l.row; }
        m.tidy();
        if m.key() < self.key() { *self = m; true } else { false }
    }
}

/// Where the cell is.
#[derive(Clone, Copy)]
pub struct At { pub r: usize, pub first: bool, pub last: bool }


/// Every way to fill cell `at`. `f` gets the next state, the smelters begun and what was placed.
/// Sides are pairs of item bits (in, out), numbered 0 east, 1 north, 2 west, 3 south.
/// `more`: only ways that begin a smelter (or go on with one) are wanted.
pub fn place(s: &State, at: At, c: &Cfg, more: bool, f: &mut dyn FnMut(State, u8, Step)) {
    let r = at.r;
    let (west, south) = (s.tok[r], if r == 0 { EMPTY } else { s.up });
    let plain = |cell| Step { cell, coal: false, sand: false };
    let smelter = |lab: [u8; 3]| Tok { class: S, need: 7, give: 3, lab };
    // the east half of a smelter
    if matches!(west.class, Sb | St) {
        let mut n = s.clone();
        let t = smelter(west.lab);
        if west.class == Sb { n.touch(south, t); n.up = EMPTY; } else { n.up = t; }
        n.tok[r] = t;
        f(n, 0, plain(Cell::Part));
        return;
    }
    if south.class == Su {
        let mut n = s.clone();
        let t = smelter(south.lab);
        n.touch(west, t);
        n.tok[r] = Tok { class: St, ..t };
        n.up = t;
        f(n, 0, plain(Cell::Part));
        return;
    }
    if r + 1 < c.h && !at.last && !matches!(s.tok[r + 1].class, Sb | St) {
        let mut n = s.clone();
        let o = n.block([false; 3], c);
        for i in 0..3 { if c.items[i] { n.want[i].push(1 << o[i]); } }
        let t = smelter(o);
        n.touch(west, t);
        n.touch(south, t);
        n.tok[r] = Tok { class: Sb, ..t };
        n.up = Tok { class: Su, ..t };
        n.lit();
        f(n, 1, plain(Cell::Smelter));
    }
    if more { return; }
    {
        let mut n = s.clone();
        n.tok[r] = EMPTY;
        n.up = EMPTY;
        n.nodes = n.nodes.saturating_sub(1);
        n.near = 0;
        n.dark = 0;
        f(n, 0, plain(Cell::Inert));
    }
    let outside: [bool; 4] = [at.last, r + 1 == c.h, at.first, r == 0];
    // Inlets this cell can be: subsets of what is left.
    let faces = outside.iter().filter(|x| **x).count();
    let ports = |phase: bool, may: [bool; 2]| -> Vec<(bool, bool)> {
        let mut v = vec![(false, false)];
        let ok = |i: usize| (c.endless || s.left[i] > 0) && may[i] && (phase || !c.big[i]);
        if ok(0) { v.push((true, false)); }
        if ok(1) { v.push((false, true)); }
        // an outside block pushes one item; two links may come from one side
        if ok(0) && ok(1) && (phase || faces >= 2) { v.push((true, true)); }
        v
    };
    let any = outside.iter().any(|&x| x);
    // put a block down: sides (in, out), inlets, silicon outlet
    let put = |n: &mut State, class: Class, sides: [(u8, u8); 4], (coal, sand): (bool, bool), exit: bool| -> [u8; 3] {
        let o = n.block([coal, sand, exit], c);
        if coal && !c.endless { n.left[0] -= 1; }
        if sand && !c.endless { n.left[1] -= 1; }
        n.exit |= exit;
        let t = |d: usize| { let (i, u) = sides[d]; if i | u == 0 { EMPTY } else { Tok { class, need: i & 3 | u & 4, give: u & 3 | i & 4, lab: o } } };
        n.touch(west, t(2));
        n.touch(south, t(3));
        n.tok[r] = t(0);
        n.up = t(1);
        o
    };
    // a mover that isn't an outlet does everything a router and a plastanium conveyor do
    for p in ports(false, [any; 2]) {
        let mut n = s.clone();
        put(&mut n, P, [(7, 7); 4], p, c.open && any);
        f(n, 0, Step { cell: Cell::Mover, coal: p.0, sand: p.1 });
    }
    {
        let mut n = s.clone();
        put(&mut n, U, [(7, 7); 4], (false, false), c.open && any);
        f(n, 0, plain(Cell::Unloader));
    }
    // outlets
    for d in 0..4 {
        if !outside[d] || c.open { continue; }
        let back = (d + 2) % 4;
        let mut n = s.clone();
        put(&mut n, U, [(4, 4); 4], (false, false), true);
        f(n, 0, plain(Cell::OutU(d as u8)));
        for (cm, sm, qm) in [(0, 0, 2), (0, 1, 0), (0, 1, 1), (1, 0, 0), (1, 0, 1), (1, 1, 2)] {
            let mode = [cm, sm];
            // an inlet pushes in along the edge if the item goes straight, else from the back
            let may: [bool; 2] = std::array::from_fn(|i| if mode[i] == 0 { outside[(d + 1) % 4] || outside[(d + 3) % 4] } else { outside[back] });
            for p in ports(false, may) {
                // both along the edge from the same side, or more ports than sides
                if p.0 && p.1 && (faces < 3 || cm == sm && !(cm == 0 && outside[(d + 1) % 4] && outside[(d + 3) % 4])) { continue; }
                let mut sides = [(0u8, 0u8); 4];
                for i in 0..2 {
                    for e in [(d + 1) % 4, (d + 3) % 4] { sides[e].1 |= 1 << i; if mode[i] == 0 { sides[e].0 |= 1 << i; } }
                    if mode[i] == 1 { sides[back].0 |= 1 << i; }
                }
                if qm != 1 { sides[back].0 |= 4; }
                if qm != 0 { for e in [(d + 1) % 4, (d + 3) % 4] { sides[e].0 |= 4; } }
                let mut n = s.clone();
                put(&mut n, N, sides, p, true);
                f(n, 0, Step { cell: Cell::Out(d as u8, cm, sm, qm), coal: p.0, sand: p.1 });
            }
        }
    }
    // bridge and phase conveyor tiles
    let row = r as u8;
    let from_west: Vec<usize> = (0..s.links.len()).filter(|&i| s.links[i].sends && s.links[i].row == row).collect();
    let from_south: Vec<usize> = (0..s.links.len()).filter(|&i| s.links[i].sends && s.links[i].row == UP).collect();
    for a in 0u32..1 << from_west.len() { for b in 0u32..1 << from_south.len() {
        let closed: Vec<usize> = from_west.iter().enumerate().filter(|x| a >> x.0 & 1 == 1).chain(from_south.iter().enumerate().filter(|x| b >> x.0 & 1 == 1)).map(|x| *x.1).collect();
        for wait in 0..4 {
            let (east, north) = (wait & 1 == 1, wait & 2 == 2);
            if east && at.last || north && r + 1 == c.h { continue; }
            // `n` after the links into the tile are made; o is the tile
            let links_in = |n: &mut State, o: [u8; 3], tag: [u8; 2]| {
                for &i in &closed { let l = s.links[i].t; for k in 0..2 { n.edge(k, o[k], l.lab[k]); } n.edge(2, l.lab[2], o[2]); }
                let mut i = 0;
                n.links.retain(|l| { i += 1; l.tag == SKY || !closed.contains(&(i - 1)) });
                let t = LT { need: 3, give: 4, lab: o };
                if east { n.links.push(Link { row, sends: false, age: 0, used: false, tag: tag[0], t }); }
                if north { n.links.push(Link { row: UP, sends: false, age: 0, used: false, tag: tag[1], t }); }
            };
            // the end of a link: hands out on every side no link comes from
            let mut sides = [(0u8, 7u8); 4];
            if a != 0 { sides[2].1 = 0; }
            if b != 0 { sides[3].1 = 0; }
            if east { sides[0].1 = 0; }
            if north { sides[1].1 = 0; }
            for p in ports(true, [any; 2]) {
                if closed.is_empty() && wait == 0 && !p.0 && !p.1 { continue; }
                let mut n = s.clone();
                let o = put(&mut n, N, sides, p, c.open && any);
                links_in(&mut n, o, [0; 2]);
                f(n, 0, Step { cell: Cell::End, coal: p.0, sand: p.1 });
            }
            if !c.open && (!closed.is_empty() || wait != 0) { for d in 0..4 { if outside[d] {
                let mut n = s.clone();
                let mut q = sides;
                for x in &mut q { x.1 &= 4; }
                let o = put(&mut n, N, q, (false, false), true);
                // only silicon may ever come here
                links_in(&mut n, [NO, NO, o[2]], [0; 2]);
                f(n, 0, plain(Cell::OutE(d as u8)));
                break;
            } } }
            // the start of a link (it may be the end of others)
            for d in 0..4usize {
                if d == 0 && at.last || d == 1 && r + 1 == c.h { continue; }
                let mut sides = [(7u8, 0u8); 4];
                sides[d].0 = 0;
                let may = [any; 2];
                for p in ports(true, may) {
                    let mut n = s.clone();
                    let o = put(&mut n, N, sides, p, false);
                    let tag = 1 + s.links.iter().map(|l| l.tag).filter(|&t| t != SKY).max().unwrap_or(0);
                    links_in(&mut n, o, [if d == 0 { tag } else { 0 }, if d == 1 { tag } else { 0 }]);
                    let st = Step { cell: Cell::Start(d as u8), coal: p.0, sand: p.1 };
                    if d < 2 {
                        n.links.push(Link { row: if d == 0 { row } else { UP }, sends: true, age: 0, used: false, tag, t: LT { need: 4, give: 3, lab: o } });
                        f(n, 0, st);
                        continue;
                    }
                    let lane = if d == 2 { row } else { UP };
                    for l in s.links.iter() {
                        if l.sends || l.row != lane { continue; }
                        // two tiles that link to each other are both unlinked
                        if l.tag > 0 && l.tag != SKY && closed.iter().any(|&i| s.links[i].tag == l.tag) { continue; }
                        let j = n.links.iter().position(|m| m == l).unwrap();
                        for more in [false, true] {
                            if !more && l.tag == SKY { continue; }
                            let mut m = n.clone();
                            for k in 0..2 { m.edge(k, l.t.lab[k], o[k]); }
                            m.edge(2, o[2], l.t.lab[2]);
                            if more { m.links[j].used = true; } else { m.links.remove(j); }
                            f(m, 0, st);
                        }
                    }
                }
            }
        }
    } }
}

/// After the top cell of a column. False: this can't become a print.
pub fn finish(s: &mut State, c: &Cfg, last: bool) -> bool {
    s.up = EMPTY;
    // a link along the column ends in it; a target must have been chosen
    if s.links.iter().any(|l| l.row == UP && (l.sends || !l.used)) { return false; }
    s.links.retain(|l| l.row != UP);
    for l in s.links.iter_mut() { l.age += 1; }
    let r = if c.range == 0 { 99 } else { c.range };
    if last || s.links.iter().any(|l| l.age > r) {
        if s.links.iter().any(|l| (last || l.age > r) && l.tag != SKY && (l.sends || !l.used)) { return false; }
        s.links.retain(|l| !last && l.age <= r);
    }
    if c.range == 0 { for l in s.links.iter_mut() { l.age = 1; } }
    if c.laser {
        s.near = (s.near + 1).min(REACH + 1);
        if s.dark > 0 { s.dark += 1; if s.dark > 8 { return false; } }
    } else { s.near = 0; s.dark = 0; }
    if last { for t in s.tok.iter_mut() { *t = EMPTY; } if s.dark > 0 || s.nodes > 0 { return false; } }
    s.tidy()
}

/// A state written by the ports of the cut (tokens, then links), to compare states.
pub struct View {
    pub v: i32,
    near: u8, dark: u8,
    class: Vec<Class>,
    links: Vec<Link>,
    /// per item and port: the need ports that make it good (1 << 31: it is good), 0: gives nothing
    give: [Vec<u32>; 3],
    want: [Vec<u32>; 3],
    pub weight: i32,
}
impl State {
    /// States with different groups are never compared.
    pub fn group(&self) -> Box<[u8]> {
        let mut g: Vec<u8> = self.tok.iter().chain([&self.up]).map(|t| if matches!(t.class, Sb | St | Su) { t.class as u8 } else { 0 }).collect();
        g.extend([self.left[0], self.left[1], self.nodes, self.exit as u8]);
        g.into()
    }
    pub fn view(&self, v: i32) -> View {
        let nt = self.tok.len() + 1;
        let (mut give, mut want): ([Vec<u32>; 3], [Vec<u32>; 3]) = Default::default();
        let mut weight = v * 1000 - self.near as i32 - 4 * self.dark as i32;
        for i in 0..3 {
            let ports: Vec<(u8, u8, u8)> = self.tok.iter().chain([&self.up]).map(|t| (t.need, t.give, t.lab[i])).chain(self.links.iter().map(|l| (l.t.need, l.t.give, l.t.lab[i]))).map(|(a, b, l)| (a >> i & 1, b >> i & 1, l)).collect();
            let mut at = [0u32; 16];
            for (p, x) in ports.iter().enumerate() { if x.0 == 1 { at[x.2 as usize] |= 1 << p; } }
            let full = |m: u16| (0..self.dep[i].len()).filter(|&o| m >> o & 1 == 1).fold(0, |a, o| a | at[o]);
            give[i] = ports.iter().map(|x| if x.1 == 0 { 0 } else if x.2 == OK { 1 << 31 } else { full(self.dep[i][x.2 as usize] | 1 << x.2) }).collect();
            want[i] = self.want[i].iter().map(|&m| full(m)).collect();
            weight += give[i].iter().map(|m| if m >> 31 == 1 { 40 } else { m.count_ones() as i32 }).sum::<i32>() - want[i].iter().map(|m| 40 - m.count_ones() as i32).sum::<i32>();
        }
        weight -= 600 * (self.left[0] + self.left[1] + self.nodes) as i32 + if self.exit { 0 } else { 600 };
        for l in self.links.iter() { weight -= l.age as i32; }
        let _ = nt;
        View { v, near: self.near, dark: self.dark, class: self.tok.iter().chain([&self.up]).map(|t| t.class).collect(), links: self.links.to_vec(), give, want, weight }
    }
}
impl View {
    /// Whatever completes b completes self, with at least as many smelters; perhaps with nodes for some tiles.
    pub fn beats(&self, b: &View) -> bool {
        if self.v < b.v || self.near > b.near || self.dark > b.dark || self.links.len() > b.links.len() { return false; }
        for (x, y) in self.class.iter().zip(&b.class) { if x != y && *y != X && !(*x == P && matches!(y, N | S)) { return false; } }
        let nt = self.class.len();
        for i in 0..3 {
            if self.want[i].len() > 0 && b.want[i].is_empty() { return false; }
            for p in 0..nt { let (x, y) = (self.give[i][p], b.give[i][p]); if x >> 31 == 0 && (y >> 31 == 1 || y != 0 && x == 0) { return false; } }
        }
        // links that offer nothing may be missing in self
        let mut map = [GONE; 24];
        self.pair(b, &mut map, 0, 0)
    }
    fn pair(&self, b: &View, map: &mut [u8; 24], n: usize, used: u32) -> bool {
        let nt = self.class.len();
        if n == b.links.len() { return self.links.len() == used.count_ones() as usize && self.with(b, map); }
        let v = &b.links[n];
        if self.links.len() - used.count_ones() as usize > b.links.len() - n { return false; }
        let mut last: Option<&Link> = None;
        for (j, u) in self.links.iter().enumerate() {
            if used >> j & 1 == 1 || u.row != v.row || u.sends != v.sends || u.age > v.age || (u.tag == SKY) != (v.tag == SKY) || !u.used && v.used || u.tag != 0 && v.tag == 0 { continue; }
            if last == Some(u) { continue; }
            last = Some(u);
            if (0..3).any(|i| { let (x, y) = (self.give[i][nt + j], b.give[i][nt + n]); x >> 31 == 0 && (y >> 31 == 1 || y != 0 && x == 0) }) { continue; }
            map[n] = j as u8;
            if self.pair(b, map, n + 1, used | 1 << j) { return true; }
        }
        map[n] = GONE;
        v.tag != SKY && (0..3).all(|i| b.give[i][nt + n] == 0) && self.pair(b, map, n + 1, used)
    }
    fn with(&self, b: &View, map: &[u8; 24]) -> bool {
        // two links of one tile in self must be two links of one tile in b
        for (n, v) in b.links.iter().enumerate() { if map[n] == GONE { continue; } let u = &self.links[map[n] as usize]; if u.tag == 0 || u.tag == SKY { continue; }
            for (m, w) in b.links.iter().enumerate() { if m != n && map[m] != GONE && self.links[map[m] as usize].tag == u.tag && w.tag != v.tag { return false; } } }
        let nt = self.class.len();
        let tr = |m: u32| -> u32 { if m >> nt == 0 || m >> 31 == 1 { return m; } let mut o = m & ((1 << nt) - 1); let mut k = m >> nt << nt; while k != 0 { let x = map[k.trailing_zeros() as usize - nt]; o |= if x == GONE { 1 << 30 } else { 1 << (nt + x as usize) }; k &= k - 1; } o };
        for i in 0..3 {
            for (p, &y) in b.give[i].iter().enumerate() {
                if y == 0 { continue; }
                let x = self.give[i][if p < nt { p } else { nt + map[p - nt] as usize }];
                if x >> 31 == 0 && tr(y) & !x != 0 { return false; }
            }
            for w in &self.want[i] { if !b.want[i].iter().any(|&u| tr(u) & !w == 0) { return false; } }
        }
        true
    }
}
const GONE: u8 = 99;

impl State {
    /// The text form of certificates: sides | links | per item needs, gives, wants | nodes.
    pub fn text(&self) -> String {
        let v = self.view(0);
        let m = |x: &u32| if x >> 31 == 1 { "*".to_string() } else { x.to_string() };
        let mut o = v.class.iter().take(self.tok.len()).map(|c| match c { X => '.', Sb => 'l', St => 't', S => 'S', U => 'U', P => 'P', _ => 'N' }).collect::<String>();
        o += "|";
        for l in self.links.iter() { o += &format!("{} {} {} {} {} ", l.row, l.sends as u8, l.age, l.used as u8, l.tag); }
        // the port `up` is empty between columns: leave it out
        let h = self.tok.len();
        let cut = |x: u32| if x >> 31 == 1 { x } else { x & ((1 << h) - 1) | x >> (h + 1) << h };
        for i in 0..3 {
            let need = self.tok.iter().chain([&self.up]).map(|t| t.need).chain(self.links.iter().map(|l| l.t.need)).enumerate().fold(0u32, |a, (p, n)| a | ((n >> i & 1) as u32) << p);
            let g: Vec<String> = v.give[i].iter().enumerate().filter(|x| x.0 != h).map(|x| m(&cut(*x.1))).collect();
            let w: Vec<String> = v.want[i].iter().map(|x| m(&cut(*x))).collect();
            o += &format!("|{}|{}|{}", cut(need), g.join(" "), w.join(" "));
        }
        o + &format!("|{} {}", self.near, self.dark)
    }
}
