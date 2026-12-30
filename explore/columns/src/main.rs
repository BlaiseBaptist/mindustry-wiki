//! columns A|B|C : every choice of blocks and ports on a strip of four smelters in 11 x 2, by the steps of
//! model/Chain.bend. Prints what is left once each smelter has a walk for coal, sand and silicon, and
//! which of those have no walk of coal or sand to an outlet.
use std::{collections::BTreeMap, sync::{atomic::*, Mutex}};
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
            Tray(_) => if self.tray(j) { self.put(j, 0, 0) },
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
    fn run(&mut self) { while !self.todo.is_empty() { self.step() } }
    fn step(&mut self) {
        if let Some((j, d, n)) = self.todo.pop() {
            match self.t[j] {
                Inert => {}
                Hub | Unl(_) => for e in 0..4 { self.give(j, e, 0) },
                Cross => self.give(j, d, 0),
                Belt(r) | Armored(r) => self.give(j, r as usize, 0),
                Tray(r) => for e in 0..4 {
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
/// The kinds on a shortest walk of coal or sand from an inlet to an outlet, no smelter between.
fn shape(f: &Foot, t: &[T; 6], p: &Ports) -> String {
    let mut best: Option<Vec<usize>> = None;
    for it in [COAL, SAND] {
        let mut from: BTreeMap<(usize, usize, usize), Vec<usize>> = BTreeMap::new();
        let mut l = flood(f, t, p, it); l.through = false;
        for j in 0..f.n { for d in 0..4 { if p[j][d] & it != 0 && f.side[j][d] == S::Out { l.enter(j, (d + 2) % 4, 0, true, true) } } }
        for x in &l.todo { from.insert(*x, vec![x.0]); }
        let mut row = std::mem::take(&mut l.todo);
        'far: while !row.is_empty() {
            let mut more = vec![];
            for x in row {
                l.out = false; l.todo = vec![x];
                let way = from[&x].clone();
                l.step();
                if l.out { if best.as_ref().map_or(true, |b| way.len() < b.len()) { best = Some(way) } break 'far }
                for y in std::mem::take(&mut l.todo) { let mut w = way.clone(); w.push(y.0); from.insert(y, w); more.push(y) }
            }
            row = more;
        }
    }
    best.map_or("none".into(), |b| b.iter().map(|&j| kind(t[j])).collect::<String>())
}
fn kind(x: T) -> &'static str { match x { Inert => ".", Hub => "R", Cross => "X", Belt(_) => "B", Armored(_) => "A", Tray(_) => "T", Sort(_) => "F", Gate => "G", Unl(_) => "U", End(_) => "E", Link(..) => "S", Unknown => "?" } }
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
static NODES: AtomicU64 = AtomicU64::new(0);
type Found = (u64, u64, BTreeMap<String, (u64, String)>);
fn blocks(f: &Foot, order: &[usize], i: usize, t: &mut [T; 6], got: &mut Found) {
    NODES.fetch_add(1, Ordering::Relaxed);
    for a in 0..f.n { if let Link(ph, k) = t[a] { match t[k as usize] {
        Unknown => {} End(q) if q == ph => {} Link(q, m) if q == ph && m as usize != a => {} _ => return } } }
    if !t.iter().take(f.n).any(|x| matches!(x, Inert | Unknown)) { return }
    let any: Ports = [[ANY; 4]; 6];
    if !served(f, t, &any) { return }
    if i == order.len() { let mut p = any; ports(f, t, 0, &mut p, got); return }
    for x in options(f, order[i]) { t[order[i]] = x; blocks(f, order, i + 1, t, got) }
    t[order[i]] = Unknown;
}
fn ports(f: &Foot, t: &[T; 6], i: usize, p: &mut Ports, got: &mut Found) {
    if !served(f, t, p) { return }
    let free: Vec<(usize, usize)> = (0..f.n).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| f.side[j][d] == S::Out && t[j] != Inert).collect();
    if i == free.len() {
        got.0 += 1;
        let leak = [COAL, SAND].iter().any(|&it| poured(f, t, p, it, true).out);
        let short = [COAL, SAND].iter().any(|&it| poured(f, t, p, it, false).out);
        if !leak { got.1 += 1 }
        let key = if std::env::args().count() > 2 { String::new() } else { t.iter().take(f.n).map(|x| match x { Inert => ".".into(), Hub => "R".into(), Cross => "X".into(), Belt(_) => "B".into(), Armored(_) => "A".into(), Tray(_) => "T".into(), Sort(_) => "F".into(), Gate => "G".into(), Unl(_) => "U".into(), End(_) => "E".into(), Link(_, k) => format!("{k}"), Unknown => "?".to_string() }).collect::<String>() };
        // An unloader on an outlet that lets coal or sand and touches a smelter; alone: no other mover touches that smelter.
        let tap = |alone: bool| (0..f.n).any(|j| matches!(t[j], Unl(s) if s & 3 != 0) && (0..4).any(|d| f.side[j][d] == S::Out && p[j][d] & EXIT != 0)
            && (0..4u8).any(|q| f.side[j].contains(&S::Oven(q)) && (!alone || (0..f.n).all(|i| i == j || t[i] == Inert || !f.side[i].contains(&S::Oven(q))))));
        let k = format!("{} {key}", if short { if std::env::args().nth(2).as_deref() == Some("w") { format!("walk {}", shape(f, t, p)) } else { "walk".into() } } else if tap(true) { "tap-alone".to_string() } else if tap(false) { "tap".to_string() } else if leak { "far-tap".to_string() } else { "TIGHT".to_string() });
        let e = got.2.entry(k).or_insert_with(|| (0, format!("{t:?} {:?}", free.iter().map(|&(j, d)| (j, d, p[j][d])).filter(|x| x.2 != 0).collect::<Vec<_>>())));
        e.0 += 1; return
    }
    let (j, d) = free[i];
    for v in [0, COAL, SAND, EXIT] { p[j][d] = v; ports(f, t, i + 1, p, got) }
    p[j][d] = ANY;
}
fn main() {
    let which = std::env::args().nth(1).unwrap();
    let f = foot(match &which[..] { "A" => [0, 3, 5, 8], "B" => [0, 3, 5, 9], _ => [0, 3, 6, 9] });
    println!("cells {:?}", f.pos);
    let order: Vec<usize> = (0..6).collect();
    let (a, b) = (options(&f, 0), options(&f, 1));
    let next = AtomicUsize::new(0);
    let all: Mutex<Found> = Mutex::new((0, 0, BTreeMap::new()));
    std::thread::scope(|s| for _ in 0..4 { s.spawn(|| {
        let mut got: Found = (0, 0, BTreeMap::new());
        loop {
            let i = next.fetch_add(1, Ordering::Relaxed);
            if i >= a.len() * b.len() { break }
            let mut t = [Unknown; 6];
            t[0] = a[i % a.len()]; t[1] = b[i / a.len()];
            blocks(&f, &order, 2, &mut t, &mut got);
        }
        let mut g = all.lock().unwrap();
        g.0 += got.0; g.1 += got.1;
        for (k, v) in got.2 { let e = g.2.entry(k).or_insert((0, v.1)); e.0 += v.0 }
    }); });
    let g = all.into_inner().unwrap();
    println!("{which}: {} nodes, {} left, {} without a leaking walk", NODES.load(Ordering::Relaxed), g.0, g.1);
    for (k, (n, e)) in g.2 { println!("{k}  {n}  {e}") }
}
