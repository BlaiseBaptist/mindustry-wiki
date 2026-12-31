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
fn near(f: &Foot, j: usize, q: usize) -> bool {
    // the four smelters' columns are those no tile has
    let c = 2 * f.pos[j].0 + 1; let xs: Vec<i32> = (0..11).filter(|&x| !f.pos.iter().any(|p| p.0 == x)).collect();
    let o = xs[2 * q]; let g = (2 * o - c).max(0) + (c - 2 * o - 4).max(0); g * g < 144
}
static CROSS: AtomicBool = AtomicBool::new(false);
static ONE: AtomicBool = AtomicBool::new(false);
static UP: AtomicBool = AtomicBool::new(false);
static NODES: AtomicU64 = AtomicU64::new(0);
type Found = (u64, u64, BTreeMap<String, (u64, String)>);
fn blocks(f: &Foot, order: &[usize], i: usize, t: &mut [T; 6], got: &mut Found) {
    NODES.fetch_add(1, Ordering::Relaxed);
    for a in 0..f.n { if let Link(ph, k) = t[a] { match t[k as usize] {
        Unknown => {} End(q) if q == ph => {} Link(q, m) if q == ph && m as usize != a => {} _ => return } } }
    if !(0..4).all(|q| (0..f.n).any(|j| matches!(t[j], Inert | Unknown) && near(f, j, q))) { return }
    let any: Ports = [[ANY; 4]; 6];
    if !served(f, t, &any) { return }
    if i == order.len() {
        if CROSS.load(Ordering::Relaxed) { for a in 0..f.n { if let Link(true, c) = t[a] { let c = c as usize; for d in 0..4 {
            if f.side[a][d] == S::Out && f.side[c][d] == S::Out && f.side[a].contains(&S::Cell(c as u8)) && matches!(t[c], End(_) | Link(..)) {
                let mut p = any; p[a][d] = 0; p[c][d] = COAL | SAND; crossed(f, t, 0, &mut p, got) } } } } return }
        let mut p = any; ports(f, t, 0, &mut p, got); return }
    for x in options(f, order[i]) { t[order[i]] = x; blocks(f, order, i + 1, t, got) }
    t[order[i]] = Unknown;
}
fn crossed(f: &Foot, t: &[T; 6], i: usize, p: &mut Ports, got: &mut Found) {
    // every other port may only be an outlet
    if i == 0 { for j in 0..f.n { for d in 0..4 { if p[j][d] == ANY { p[j][d] = if t[j] == Inert { 0 } else { EXIT } } } } }
    if !served(f, t, p) { return }
    let free: Vec<(usize, usize)> = (0..f.n).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| f.side[j][d] == S::Out && p[j][d] == EXIT).collect();
    if free.is_empty() { return }
    for m in 1..1u32 << free.len() {
        let mut q = *p; for (k, &(j, d)) in free.iter().enumerate() { if m >> k & 1 == 0 { q[j][d] = 0 } }
        if !served(f, t, &q) { continue }
        got.0 += 1;
        let leak = [COAL, SAND].iter().any(|&it| poured(f, t, &q, it, true).out); if !leak { got.1 += 1 }
        let tap = (0..f.n).any(|j| t[j] == Unl(7) && (0..4).any(|d| q[j][d] & EXIT != 0 && f.side[j][d] == S::Out));
        let w = trail(f, t, &q, 0, 0).0;
        let k = format!("{} {}", if tap { "LAW" } else { "free" }, if w <= 39 { "IN" } else { "NONE" });
        if !tap { println!("V {k} | {t:?} | {:?}", (0..f.n).flat_map(|j| (0..4).map(move |d| (j, d))).map(|(j, d)| (j, d, q[j][d])).filter(|x| x.2 != 0 && f.side[x.0][x.1] == S::Out).collect::<Vec<_>>()) }
        got.2.entry(k).or_insert((0, String::new())).0 += 1;
    }
}
fn ports(f: &Foot, t: &[T; 6], i: usize, p: &mut Ports, got: &mut Found) {
    if !served(f, t, p) { return }
    if ONE.load(Ordering::Relaxed) && [COAL, SAND].iter().any(|&v| p.iter().flatten().filter(|&&x| x == v).count() > 1) { return }
    let free: Vec<(usize, usize)> = (0..f.n).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| f.side[j][d] == S::Out && t[j] != Inert).collect();
    if i == free.len() {
        got.0 += 1;
        let leak = [COAL, SAND].iter().any(|&it| poured(f, t, p, it, true).out);
        let short = [COAL, SAND].iter().any(|&it| poured(f, t, p, it, false).out);
        if !leak { got.1 += 1 }
        let key = if false { String::new() } else { t.iter().take(f.n).map(|x| match x { Inert => ".".into(), Hub => "R".into(), Cross => "X".into(), Belt(_) => "B".into(), Armored(_) => "A".into(), Tray(_) => "T".into(), Sort(_) => "F".into(), Gate => "G".into(), Unl(_) => "U".into(), End(_) => "E".into(), Link(_, k) => format!("{k}"), Unknown => "?".to_string() }).collect::<String>() };
        // worst over: gates over/under, belts plain/titanium
        let ng = t.iter().filter(|x| **x == Gate).count(); let nb = t.iter().filter(|x| matches!(x, Belt(_))).count();
        let mut worst = (0u32, 0u8);
        for g in 0..1u32 << ng { for b in 0..1u32 << nb { let w = trail(f, t, p, g, b); if w.0 > worst.0 { worst = w } } }
        // the tap law: a raw-capable unloader with an outlet, beside a smelter
        let mut law = 0; // 0 none, 1 holds with <=2 others, 2 only with 3 others, 3 other neighbours
        for j in 0..f.n { if let Unl(s) = t[j] { if s & 3 != 0 && (0..4).any(|d| p[j][d] & EXIT != 0 && f.side[j][d] == S::Out) {
            let ov: Vec<u8> = (0..4).filter_map(|d| if let S::Oven(q) = f.side[j][d] { Some(q) } else { None }).collect();
            if ov.is_empty() { continue }
            let plain = (0..4).all(|d| if let S::Cell(m) = f.side[j][d] { !matches!(t[m as usize], Tray(_)) } else { true });
            let few = ov.iter().all(|q| (0..f.n).filter(|&m| m != j && matches!(t[m], Unl(_)) && f.side[m].contains(&S::Oven(*q))).count() <= 2);
            let v = if s != 7 { 5 } else if plain && few { 1 } else if plain { 2 } else if few { 3 } else { 4 };
            if law == 0 || v < law { law = v }
        } } }
        let walk = ["free", "LAW", "law-3us", "law-tray", "law-both", "law-set"][law];
        let tag = format!("{}{}{}{}", if worst.1 & 1 != 0 { " oven" } else { "" }, if worst.1 & 2 != 0 { " cross" } else { "" }, if worst.1 & 4 != 0 { " bridge" } else { "" }, if worst.1 & 8 != 0 { " both" } else { "" });
        let _ = &key;
        let kk = key.clone(); let k = if worst.0 <= 39 { format!("{walk} IN{tag}") } else if worst.0 < 100000 { format!("{walk} LATE{tag}") } else { format!("{walk} NONE") };
        if walk != "LAW" { println!("V {k} | {t:?} | {:?}", free.iter().map(|&(j, d)| (j, d, p[j][d])).filter(|x| x.2 != 0).collect::<Vec<_>>()) }
        let k = if walk != "LAW" { format!("{k} {kk}") } else { k }; let e = got.2.entry(k).or_insert_with(|| (0, format!("{t:?} {:?}", free.iter().map(|&(j, d)| (j, d, p[j][d])).filter(|x| x.2 != 0).collect::<Vec<_>>())));
        e.0 += 1; return
    }
    let (j, d) = free[i];
    for v in [0, COAL, SAND, EXIT] { p[j][d] = v; ports(f, t, i + 1, p, got) }
    p[j][d] = ANY;
}
/// Least time of a trail for coal or sand from an inlet to an outlet in the empty print, if the luck helps.
/// flags: 1 smelter and unloader, 2 junction, 4 bridge conveyor, 8 a sorter with two sides that take.
fn trail(f: &Foot, t: &[T; 6], p: &Ports, over: u32, plain: u32) -> (u32, u8) {
    let rank = |j: usize, g: &dyn Fn(&T) -> bool| t[..j].iter().filter(|x| g(x)).count();
    let is_over = |j: usize| over >> rank(j, &|x| *x == Gate) & 1 == 0;
    let is_plain = |j: usize| plain >> rank(j, &|x| matches!(x, Belt(_))) & 1 == 0;
    // places: 0..6 tiles, 6..10 ovens, 10 out
    fn takes(f: &Foot, t: &[T; 6], p: &Ports, it: u8, j: usize, d: usize, belt: bool, n: usize, io: &dyn Fn(usize) -> bool, fl: u8, out: &mut Vec<(usize, u8)>) {
        // item leaves tile j to side d
        match f.side[j][d] {
            S::Out => if p[j][d] & EXIT != 0 { out.push((10, fl)) },
            S::Oven(q) => if it != SIL { out.push((6 + q as usize, fl)) },
            S::Cell(m) => into(f, t, p, it, m as usize, d, belt, n, io, fl, out),
        }
    }
    fn into(f: &Foot, t: &[T; 6], p: &Ports, it: u8, m: usize, d: usize, belt: bool, n: usize, io: &dyn Fn(usize) -> bool, fl: u8, out: &mut Vec<(usize, u8)>) {
        match t[m] {
            Hub => out.push((m, fl)),
            Cross => { let mut o = vec![]; takes(f, t, p, it, m, d, false, 0, io, fl | 2, &mut o); out.append(&mut o) }
            Belt(r) => if r as usize != (d + 2) % 4 { out.push((m, fl)) },
            Armored(r) => if r as usize == d || belt && r as usize != (d + 2) % 4 { out.push((m, fl)) },
            Link(_, k) => if f.dir(m, k as usize) != (d + 2) % 4 { out.push((m, fl)) },
            Sort(_) | Gate => if n < 2 {
                let mut fr = vec![]; takes(f, t, p, it, m, d, false, n + 1, io, fl, &mut fr);
                let (mut l, mut r) = (vec![], vec![]);
                takes(f, t, p, it, m, (d + 1) % 4, false, n + 1, io, fl, &mut l); takes(f, t, p, it, m, (d + 3) % 4, false, n + 1, io, fl, &mut r);
                let two = !l.is_empty() && !r.is_empty();
                let mut sides: Vec<(usize, u8)> = l.into_iter().chain(r).map(|x| (x.0, if two { x.1 | 8 } else { x.1 })).collect();
                match t[m] { Sort(s) => if s & it != 0 { out.append(&mut fr) } else { out.append(&mut sides) },
                    _ => if io(m) { if fr.is_empty() { out.append(&mut sides) } else { out.append(&mut fr) } } else if sides.is_empty() { out.append(&mut fr) } else { out.append(&mut sides) } }
            },
            _ => {}
        }
    }
    let mut best = (1000000u32, 0u8);
    for it in [COAL, SAND] {
        let mut dist = [(1000000u32, 0u8); 11]; let mut done = [false; 11];
        let mut relax = |dist: &mut [(u32, u8); 11], x: usize, w: u32, fl: u8| if w < dist[x].0 { dist[x] = (w, fl) };
        for j in 0..f.n { for d in 0..4 { if p[j][d] & it != 0 && p[j][d] != ANY && f.side[j][d] == S::Out {
            let inn = (d + 2) % 4; let mut o = vec![];
            let w = match t[j] { Belt(r) if r as usize == inn => { o.push((j, 0)); if is_plain(j) { 15 } else { 6 } } Belt(r) if r as usize != d => { o.push((j, 0)); if is_plain(j) { 15 + 29 } else { 6 + 13 } }
                Armored(r) if r as usize == inn => { o.push((j, 0)); 6 } Armored(r) if r as usize != d => { o.push((j, 0)); 19 }
                End(true) | Link(true, _) => { o.push((j, 0)); 2 + 3 } End(false) => { o.push((j, 4)); 6 + 75 } Link(false, _) => { o.push((j, 0)); 19 }
                _ => { into(f, t, p, it, j, inn, true, 0, &is_over, 0, &mut o); 19 } };
            for (x, fl) in o { relax(&mut dist, x, w + if fl & 2 != 0 { 27 } else { 0 }, fl) }
        } } }
        loop {
            let Some(x) = (0..11).filter(|&x| !done[x] && dist[x].0 < 1000000).min_by_key(|&x| dist[x].0) else { break };
            done[x] = true; let (w, fl) = dist[x]; if x == 10 { break }
            let mut steps: Vec<(usize, u32, u8)> = vec![];
            let mut push = |j: usize, d: usize, wait: u32, belt: bool, fl: u8, slow: bool| { let mut o = vec![]; takes(f, t, p, it, j, d, belt, 0, &is_over, fl, &mut o);
                for (y, g) in o { let sl = if slow { match f.side[j][d] { S::Cell(m) if matches!(t[m as usize], Hub | Gate) || matches!(t[m as usize], Sort(_)) => 8, _ => wait } } else { wait };
                    steps.push((y, sl + if g & 2 != 0 && fl & 2 == 0 { 27 } else { 0 }, g)) } };
            if x < 6 { match t[x] {
                Hub => for e in 0..4 { push(x, e, 1, false, fl, true) },
                Belt(r) => push(x, r as usize, if is_plain(x) { 29 } else { 13 }, true, fl, false),
                Armored(r) => push(x, r as usize, 13, true, fl, false),
                End(ph) => for e in 0..4 { let shut = (0..f.n).any(|i| t[i] == Link(ph, x as u8) && f.dir(x, i) == e); if !shut { push(x, e, 1, false, fl, false) } },
                _ => {} }
                if let Link(ph, k) = t[x] { steps.push((k as usize, if ph { 3 } else { 75 }, if ph { fl } else { fl | 4 })) }
            } else { for m in 0..f.n { if f.side[m].contains(&S::Oven((x - 6) as u8)) && matches!(t[m], Unl(s) if s & it != 0) { for e in 0..4 { if f.side[m][e] != S::Oven((x - 6) as u8) { push(m, e, 6, false, fl | 1, false) } } } } }
            for (y, c, g) in steps { relax(&mut dist, y, w + c, g) }
        }
        // the hand to the outlet counts, not what follows
        if dist[10].0 < best.0 { best = dist[10] }
    }
    best
}
fn main() {
    UP.store(std::env::args().any(|a| a == "up"), Ordering::Relaxed); CROSS.store(std::env::args().any(|a| a == "cross"), Ordering::Relaxed); ONE.store(std::env::args().any(|a| a == "one"), Ordering::Relaxed);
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
