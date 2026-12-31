//! crossed : the strips with a crossed inlet (Chain.crossed), read as model/Chain.bend has them. The phase conveyor `a` at the
//! crossed inlet has no link that holds, nor has the one two tiles outside it. That one can only hand to what stands beside it:
//! the outside blocks of the port of the neighbouring tile `c` on the same side. So both items come in at c, whatever c is, and
//! nothing comes in at a. All other open sides may be outlets. Steps: places with a crossed inlet, boards, those that serve
//! four smelters, those left without a tap (an unset unloader beside a smelter at an outlet).
use std::{collections::BTreeMap, sync::atomic::*};
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum T { Unknown, Inert, Hub, Cross, Belt(u8), Armored(u8), Tray(u8), Sort(u8), Gate, Unl(u8), End(bool), Link(bool, u8) }
use T::*;
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum S { Out, Oven(u8), Cell(u8) }
struct Foot { n: usize, pos: Vec<(i32, i32)>, side: Vec<[S; 4]> }
const D: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
fn foot(ov: [i32; 4]) -> Foot {
    let own = |x: i32| ov.iter().position(|&o| o == x || o + 1 == x);
    let mut pos = vec![];
    for x in 0..11 { if own(x).is_none() { for y in 0..2 { pos.push((x, y)) } } }
    let side = pos.iter().map(|&(x, y)| [0, 1, 2, 3].map(|d: usize| {
        let (a, b) = (x + D[d].0, y + D[d].1);
        if a < 0 || a > 10 || b < 0 || b > 1 { S::Out } else if let Some(q) = own(a) { S::Oven(q as u8) }
        else { S::Cell(pos.iter().position(|&p| p == (a, b)).unwrap() as u8) }
    })).collect();
    Foot { n: pos.len(), pos, side }
}
impl Foot {
    fn dir(&self, a: usize, b: usize) -> usize {
        let (p, q) = (self.pos[a], self.pos[b]);
        if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 }
    }
}
const COAL: u8 = 1; const SAND: u8 = 2; const SIL: u8 = 4; const EXIT: u8 = 4; const ANY: u8 = 7;
type Ports = [[u8; 4]; 6];
struct Flood<'a> { f: &'a Foot, t: &'a [T; 6], p: &'a Ports, it: u8, seen: [u16; 6], ovens: u8, out: bool, todo: Vec<(usize, usize, usize)>, through: bool }
impl Flood<'_> {
    fn put(&mut self, j: usize, d: usize, n: usize) {
        let b = 1 << (d * 3 + n);
        if self.seen[j] & b == 0 { self.seen[j] |= b; self.todo.push((j, d, n)) }
    }
    fn enter(&mut self, j: usize, d: usize, n: usize, belt: bool, port: bool) {
        match self.t[j] {
            Unknown | Hub => self.put(j, 0, 0),
            Cross => self.put(j, d, 0),
            Belt(r) => if r as usize != (d + 2) % 4 { self.put(j, 0, 0) },
            Armored(r) => if r as usize == d || belt && r as usize != (d + 2) % 4 { self.put(j, 0, 0) },
            Tray(_) => if self.faces(j) && !self.later(j) { self.put(j, 0, 0) },
            Sort(_) | Gate => if n < 2 { self.put(j, d, n + 1) },
            End(_) => if port { self.put(j, 0, 0) },
            Link(_, k) => if port || self.f.dir(j, k as usize) != (d + 2) % 4 { self.put(j, 0, 0) },
            Inert | Unl(_) => {}
        }
    }
    fn faces(&self, j: usize) -> bool {
        if let Tray(r) = self.t[j] { if let S::Cell(m) = self.f.side[j][r as usize] { return matches!(self.t[m as usize], Tray(_) | Unknown) } }
        false
    }
    // a tray placed earlier faces j: then j doesn't load
    fn later(&self, j: usize) -> bool {
        let up = UP.load(Ordering::Relaxed);
        (0..4).any(|d| if let S::Cell(m) = self.f.side[j][d] { let m = m as usize; matches!(self.t[m], Tray(r) if r as usize == (d + 2) % 4) && if up { m < j } else { m > j } } else { false })
    }
    fn tray(&self, j: usize) -> bool { self.faces(j) || self.pushed(j) }
    fn pushed(&self, j: usize) -> bool {
        (0..4).any(|d| if let S::Cell(m) = self.f.side[j][d] { match self.t[m as usize] { Unknown => true, Tray(r) => r as usize == (d + 2) % 4, _ => false } } else { false })
    }
    fn draws(&self, m: usize) -> bool { match self.t[m] { Unknown => true, Unl(s) => s & self.it != 0, _ => false } }
    fn lift(&mut self, q: u8) { for j in 0..self.f.n { if self.f.side[j].contains(&S::Oven(q)) && self.draws(j) { self.put(j, 0, 0) } } }
    fn give(&mut self, j: usize, d: usize, n: usize) {
        match self.f.side[j][d] {
            S::Out => if self.p[j][d] & EXIT != 0 { self.out = true },
            S::Oven(q) => if self.it != SIL && self.ovens >> q & 1 == 0 { self.ovens |= 1 << q; if self.through { self.lift(q) } },
            S::Cell(m) => self.enter(m as usize, d, n, matches!(self.t[j], Belt(_) | Armored(_) | Unknown), false),
        }
    }
    fn again(&mut self, q: u8) { if self.ovens >> q & 1 == 0 { self.ovens |= 1 << q; for j in 0..self.f.n { for d in 0..4 { if self.f.side[j][d] == S::Oven(q) { self.enter(j, (d + 2) % 4, 0, false, false) } } } self.lift(q) } }
    fn run(&mut self) { while !self.todo.is_empty() { self.step() } }
    fn step(&mut self) {
        if let Some((j, d, n)) = self.todo.pop() {
            match self.t[j] {
                Inert => {}
                Hub | Unl(_) => for e in 0..4 { self.give(j, e, 0) },
                Cross => self.give(j, d, 0),
                Belt(r) | Armored(r) => self.give(j, r as usize, 0),
                Tray(r) => for e in 0..4 {
                    if let S::Oven(q) = self.f.side[j][e] { if e == r as usize && self.it == SIL { self.again(q) } }
                    self.give(j, e, 0);
                    if let S::Cell(m) = self.f.side[j][e] { if self.draws(m as usize) || e == r as usize && self.t[m as usize] != Inert { self.put(m as usize, 0, 0) } }
                },
                Sort(s) => if s & self.it != 0 { self.give(j, d, n) } else { self.give(j, (d + 1) % 4, n); self.give(j, (d + 3) % 4, n) },
                Gate => for e in [0, 1, 3] { self.give(j, (d + e) % 4, n) },
                Link(_, k) => self.put(k as usize, 0, 0),
                End(ph) => for e in 0..4 {
                    let shut = (0..self.f.n).any(|i| self.t[i] == Link(ph, j as u8) && self.f.dir(j, i) == e);
                    if !shut { self.give(j, e, 0) }
                },
                Unknown => { for e in 0..4 { self.give(j, e, 0) }
                    for m in 0..self.f.n { if m != j && matches!(self.t[m], Unknown | End(_) | Link(..)) { self.put(m, 0, 0) } } }
            }
        }
    }
}
fn flood<'a>(f: &'a Foot, t: &'a [T; 6], p: &'a Ports, it: u8) -> Flood<'a> { Flood { f, t, p, it, seen: [0; 6], ovens: 0, out: false, todo: vec![], through: true } }
fn poured<'a>(f: &'a Foot, t: &'a [T; 6], p: &'a Ports, it: u8, through: bool) -> Flood<'a> {
    let mut l = flood(f, t, p, it); l.through = through;
    for j in 0..f.n { for d in 0..4 { if p[j][d] & it != 0 && f.side[j][d] == S::Out { l.enter(j, (d + 2) % 4, 0, true, true) } } }
    l.run(); l
}
fn served(f: &Foot, t: &[T; 6], p: &Ports) -> bool {
    poured(f, t, p, COAL, true).ovens == 15 && poured(f, t, p, SAND, true).ovens == 15 && (0..4u8).all(|q| {
        let mut l = flood(f, t, p, SIL);
        for j in 0..f.n { for d in 0..4 { if f.side[j][d] == S::Oven(q) { l.enter(j, (d + 2) % 4, 0, false, false) } } }
        l.lift(q); l.run(); l.out
    })
}
fn options(f: &Foot, j: usize) -> Vec<T> {
    let mut v = vec![Inert, Hub, Cross, Gate, End(false), End(true)];
    for r in 0..4 { v.extend([Belt(r), Armored(r), Tray(r)]) }
    for s in 0..8 { v.push(Sort(s)) }
    for s in [1, 2, 4, 7] { v.push(Unl(s)) }
    for k in 0..f.n { if k != j {
        let (a, b) = (f.pos[j], f.pos[k]);
        if a.0 == b.0 || a.1 == b.1 { v.push(Link(true, k as u8)); if (a.0 - b.0).abs() <= 4 { v.push(Link(false, k as u8)) } }
    } }
    v
}
fn near(f: &Foot, j: usize, q: usize) -> bool {
    // the four smelters' columns are those no tile has
    let c = 2 * f.pos[j].0 + 1; let xs: Vec<i32> = (0..11).filter(|&x| !f.pos.iter().any(|p| p.0 == x)).collect();
    let o = xs[2 * q]; let g = (2 * o - c).max(0) + (c - 2 * o - 4).max(0); g * g < 144
}
static UP: AtomicBool = AtomicBool::new(false);
struct Got { boards: u64, served: u64, left: u64, how: BTreeMap<String, u64> }
fn blocks(f: &Foot, a: usize, c: usize, d: usize, i: usize, t: &mut [T; 6], got: &mut Got) {
    for x in 0..f.n { if let Link(ph, k) = t[x] { match t[k as usize] {
        Unknown => {} End(q) if q == ph => {} Link(q, m) if q == ph && m as usize != x => {} _ => return } } }
    if !(0..4).all(|q| (0..f.n).any(|j| matches!(t[j], Inert | Unknown) && near(f, j, q))) { return }
    let mut p: Ports = [[EXIT; 4]; 6]; p[a][d] = 0; p[c][d] = COAL | SAND;
    if i == f.n { got.boards += 1 }
    if !served(f, t, &p) { return }
    if i == f.n {
        got.served += 1;
        let free: Vec<(usize, usize)> = (0..f.n).flat_map(|j| (0..4).map(move |e| (j, e))).filter(|&(j, e)| f.side[j][e] == S::Out && p[j][e] == EXIT && t[j] != Inert).collect();
        for m in 1..1u32 << free.len() {
            let mut q = p; for (k, &(j, e)) in free.iter().enumerate() { if m >> k & 1 == 0 { q[j][e] = 0 } }
            if !served(f, t, &q) { continue }
            let tap = (0..f.n).any(|j| t[j] == Unl(7) && (0..4).any(|e| f.side[j][e] == S::Out && q[j][e] & EXIT != 0) && (0..4).any(|e| matches!(f.side[j][e], S::Oven(_))));
            if tap { *got.how.entry("tap".into()).or_insert(0) += 1 } else { got.left += 1; if got.left < 20 { println!("LEFT a {a} c {c} side {d} {t:?} {q:?}") } }
        }
        return
    }
    if t[i] != Unknown { return blocks(f, a, c, d, i + 1, t, got) }
    for x in options(f, i) { if i == c && x == Inert { continue } t[i] = x; blocks(f, a, c, d, i + 1, t, got) }
    t[i] = Unknown;
}
fn main() {
    UP.store(std::env::args().any(|a| a == "up"), Ordering::Relaxed);
    for (name, ov) in [("A", [0, 3, 5, 8]), ("B", [0, 3, 5, 9]), ("C", [0, 3, 6, 9])] {
        let f = foot(ov); let (mut one, mut both) = (0, 0); let mut got = Got { boards: 0, served: 0, left: 0, how: BTreeMap::new() };
        for a in 0..f.n { for d in 0..4 { if f.side[a][d] == S::Out {
            one += 1;
            for c in 0..f.n { let (p, q) = (f.pos[a], f.pos[c]);
                if (p.0 - q.0).abs() + (p.1 - q.1).abs() == 1 && f.side[c][d] == S::Out {
                    both += 1; let mut t = [Unknown; 6]; t[a] = End(true); blocks(&f, a, c, d, 0, &mut t, &mut got) } }
        } } }
        println!("{name}: {one} open sides, {both} with a neighbour on the same side; cuts reach {} full boards, {} serve four smelters, {} with a way out for each choice of outlets left; {:?}", got.boards, got.served, got.left, got.how);
    }
}
