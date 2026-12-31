//! sort A|B|C [out.txt] : case trees on the board of model/LastBoard.bend. From explore/columns/src/bin/board.rs (claude/bend2-columns), with other
//! leaves: a view that serves all four smelters, has one coal and one sand inlet and a node in reach of each smelter is in a named box:
//! a tap, a trail of at most 39 ticks whatever the gates are, or an underflow gate over an end. No plastanium conveyors.
//! A tile holds a set of what it may still be; a leaf is shut by a walk of coal or sand to an outlet (Out), by a
//! smelter that coal or sand can't reach (Unfed), one whose silicon can't leave (Stuck), or no node (Full).
//! Left out against main.rs, to the weaker side: the kind and the range of a link, which way a plastanium conveyor
//! points, and that an armored conveyor takes from the side only from conveyors.
//! Tray is a plastanium conveyor that faces one or is faced by one; any other carries nothing and counts as Inert.
//! A stack that it hands to a gate, a sorter or a junction may leave there in any direction.
//! A stop is a tile, a direction and how many gates were passed, as in Chain.Stop.
use std::{sync::atomic::{AtomicU64, AtomicBool, Ordering::Relaxed}, sync::Mutex, time::Instant};
#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum K { Inert, Hub, Cross, Gate, Tray, End, Belt(u8), Arm(u8), Sort(u8), Unl(u8), Link(u8, u8) }
use K::*;
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum S { Out, Oven(u8), Cell(u8) }
const D: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
struct Foot { ov: [i32; 4], pos: Vec<(i32, i32)>, side: Vec<[S; 4]>, near: Vec<Vec<(usize, usize)>>, opt: Vec<Vec<K>> }
fn foot(ov: [i32; 4], w: i32) -> Foot {
    let own = |x: i32| ov.iter().position(|&o| o == x || o + 1 == x);
    let mut pos = vec![];
    for x in 0..w { if own(x).is_none() { for y in 0..2 { pos.push((x, y)) } } }
    let side: Vec<[S; 4]> = pos.iter().map(|&(x, y): &(i32, i32)| [0, 1, 2, 3].map(|d: usize| {
        let (a, b) = (x + D[d].0, y + D[d].1);
        if a < 0 || a >= w || b < 0 || b > 1 { S::Out } else if let Some(q) = own(a) { S::Oven(q as u8) }
        else { S::Cell(pos.iter().position(|&p| p == (a, b)).unwrap() as u8) }
    })).collect();
    // near[q]: the tiles that touch smelter q, with the side of the tile
    let near = (0..4u8).map(|q| (0..6).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| side[j][d] == S::Oven(q)).collect()).collect();
    let opt = (0..6).map(|j| { let mut v = vec![Inert, Hub, Cross, Gate, End]; for r in 0..4 { v.extend([Belt(r), Arm(r)]) } for s in 0..8 { v.push(Sort(s)) } for s in [1, 2, 4, 7] { v.push(Unl(s)) }
        for k in 0..6 { for d in 0..4 { if LINE.load(Relaxed) == 0 || k == j || k != j && (pos[j].0 == pos[k].0 || pos[j].1 == pos[k].1) && d as usize == toward2(&pos, j, k) { v.push(Link(k as u8, d)) } } } v }).collect();
    Foot { ov, pos, side, near, opt }
}
fn toward2(pos: &[(i32, i32)], a: usize, b: usize) -> usize { let (p, q) = (pos[a], pos[b]); if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 } }
static EXACT: AtomicBool = AtomicBool::new(false);
static LINE: AtomicU64 = AtomicU64::new(0);
fn reaches(f: &Foot, j: usize, q: usize) -> bool { let c = 2 * f.pos[j].0 + 1; let o = f.ov[q]; let g = (2 * o - c).max(0) + (c - 2 * o - 4).max(0); g * g < 144 }
fn back(d: usize) -> usize { (d + 2) % 4 }
fn turn(d: usize, e: usize) -> bool { e == (d + 1) % 4 || e == (d + 3) % 4 }
fn toward(f: &Foot, a: usize, b: usize) -> usize { let (p, q) = (f.pos[a], f.pos[b]); if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 } }
/// The kind hands item i to side e when the item stands at a stop with direction d. (An end next to a link: see `way`.)
fn gives(k: K, d: usize, e: usize, i: usize) -> bool { match k {
    Hub | Tray | Unl(_) | End => true, Cross => e == d, Gate => e == d || turn(d, e), Sort(s) => if s >> i & 1 == 1 { e == d } else { turn(d, e) }, Belt(r) | Arm(r) => e == r as usize, _ => false } }
/// The kind on tile j takes an item that moves in direction d. belt: from a conveyor. port: from an inlet.
fn takes(f: &Foot, j: usize, k: K, d: usize, belt: bool, port: bool) -> bool { match k {
    Hub | Tray | Cross | Gate | Sort(_) => true, Belt(r) => r as usize != back(d), Arm(r) => r as usize == d || belt && r as usize != back(d), End => port, Link(_, r) => port || r as usize != back(d), _ => false } }
/// 4 * deep + direction.
type At = usize;
/// Where kind k holds an item that moved in direction d with n gates passed; 12 if too deep.
fn arrive(k: K, d: usize, n: usize) -> At { match k { Gate | Sort(_) => if n < 2 { 4 * (n + 1) + d } else { 12 }, Cross => d, _ => 0 } }
fn stands(k: K, a: At) -> bool { match k { Gate | Sort(_) => true, Cross => a < 4, _ => a == 0 } }
fn is_belt(k: K) -> bool { matches!(k, Belt(_) | Arm(_)) }
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
struct St { c: [u64; 6], p: [[u8; 4]; 6] }
#[derive(Clone, Debug)]
enum Leaf { Named(Name), Unfed(usize, usize), Stuck(usize), Twice(usize), Far(usize), Held(usize, usize) }
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Name { Tap, Trail, SetTrail, Gate }
#[derive(Clone, Debug)]
enum Tree { Leaf(Leaf), Cut(usize, usize, Box<Tree>, Box<Tree>), Port(usize, usize, u8, Box<Tree>, Box<Tree>), Left }
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Test { Is(K), Gates, Sorts, Unls, Links, Spans, Belts, Tracks, Points(u8), Passes(u8), Lets(u8), To(u8), Aims(u8) }
fn test(t: Test, k: K) -> bool { match t { Test::To(j) => matches!(k, Link(i, _) if i == j), Test::Aims(r) => matches!(k, Link(_, q) if q == r),
    Test::Is(x) => k == x, Test::Gates => matches!(k, Gate | Sort(_)), Test::Sorts => matches!(k, Sort(_)), Test::Unls => matches!(k, Unl(_)), Test::Links => matches!(k, Link(..)), Test::Spans => matches!(k, Link(..) | End),
    Test::Belts => is_belt(k), Test::Tracks => is_belt(k) || k == Tray, Test::Points(r) => matches!(k, Belt(q) | Arm(q) if q == r), Test::Passes(i) => matches!(k, Sort(s) if s >> i & 1 == 1), Test::Lets(i) => matches!(k, Unl(s) if s >> i & 1 == 1) } }
#[derive(Default)]
struct Tab { give: [[[u64; 4]; 12]; 3], take: [[[u64; 12]; 3]; 4], port: [[u64; 12]; 4], lets: [u64; 3], tray: u64, inert: u64, span: u64, link: [u64; 6], aim: [u64; 4], here: [u64; 12], sure: [[[[u64; 12]; 2]; 3]; 4], belt: u64, end: u64, cut: Vec<u64> }
struct Env { f: Foot, tests: Vec<Test>, t: Vec<Tab> }
static FREE: AtomicU64 = AtomicU64::new(3); thread_local! { static MEM: std::cell::RefCell<std::collections::HashMap<St, bool>> = Default::default(); static SET: std::cell::Cell<bool> = const { std::cell::Cell::new(false) } } static PORTS: AtomicU64 = AtomicU64::new(10); static POW: AtomicU64 = AtomicU64::new(100); static NODES: AtomicU64 = AtomicU64::new(0); static WORK: AtomicU64 = AtomicU64::new(0); static OPEN: AtomicU64 = AtomicU64::new(0); static COUNT: AtomicBool = AtomicBool::new(false);
fn any(c: u64, m: u64) -> bool { if COUNT.load(Relaxed) { WORK.fetch_add(c.count_ones() as u64, Relaxed); } c & m != 0 }
fn all(c: u64, m: u64) -> bool { c & !m == 0 }
impl Env {
    fn new(f: Foot, tests: Vec<Test>) -> Env {
        let t = (0..6).map(|j| { let set = |g: &dyn Fn(K) -> bool| f.opt[j].iter().enumerate().filter(|(_, &x)| g(x)).fold(0u64, |a, (i, _)| a | 1u64 << i); let mut t = Tab::default();
            for i in 0..3 { t.lets[i] = set(&|k| matches!(k, Unl(s) if s >> i & 1 == 1)); for a in 0..12 { for e in 0..4 { t.give[i][a][e] = set(&|k| stands(k, a) && gives(k, a % 4, e, i)) } } }
            for b in 0..4 { for a in 0..12 { t.port[b][a] = set(&|k| takes(&f, j, k, b, true, true) && arrive(k, b, 0) == a);
                for n in 0..3 { t.take[b][n][a] = set(&|k| takes(&f, j, k, b, true, false) && arrive(k, b, n) == a); for l in 0..2 { t.sure[b][n][l][a] = set(&|k| takes(&f, j, k, b, l == 1, false) && arrive(k, b, n) == a) } } } }
            t.tray = set(&|k| k == Tray); t.inert = set(&|k| k == Inert); t.end = set(&|k| k == End); t.span = set(&|k| matches!(k, End | Link(..))); t.belt = set(&is_belt); for r in 0..4 { t.aim[r] = set(&|x| matches!(x, Link(_, q) if q == r as u8)) } for k in 0..6 { t.link[k] = set(&|x| matches!(x, Link(t, _) if t == k as u8)) } for a in 0..12 { t.here[a] = set(&|k| stands(k, a)) }
            t.cut = tests.iter().map(|&q| set(&|k| test(q, k))).collect(); t }).collect();
        Env { f, tests, t }
    }
    /// Coal or sand, backwards from smelter q: true if no inlet for it is met, at best.
    fn unfed(&self, s: &St, i: usize, q: usize) -> bool {
        let f = &self.f; let mut seen = [0u16; 6]; let mut ov = 1u8 << q; let mut todo = vec![(6 + q, 0)];
        while let Some((j, at)) = todo.pop() {
            let mut put = |j: usize, a: At| if seen[j] >> a & 1 == 0 { seen[j] |= 1 << a; todo.push((j, a)) };
            if j >= 6 { for &(a, e) in &f.near[j - 6] { if self.blind(s, a, e) { continue } for d in 0..12 { if any(s.c[a], self.t[a].give[i][d][e]) { put(a, d) } } } continue }
            let t = &self.t[j]; let c = s.c[j]; if !any(c, t.here[at]) { continue }
            let mut ovens = vec![];
            for e in 0..4 { let b = back(e); match f.side[j][e] {
                S::Out => if s.p[j][e] >> (i + 1) & 1 == 1 && any(c, t.port[b][at]) { return false },
                S::Oven(p) => if at == 0 && ov >> p & 1 == 0 && any(c, t.lets[i]) { ov |= 1 << p; ovens.push((6 + p as usize, 0)) },
                S::Cell(a) => { let a = a as usize; if self.blind(s, a, b) { continue }
                    for n in 0..3 { if any(c, t.take[b][n][at]) { for d in 0..4 { if any(s.c[a], self.t[a].give[i][4 * n + d][b]) { put(a, 4 * n + d) } } } }
                    if at < 4 && any(s.c[a], self.t[a].tray) && any(c, t.here[at] & !t.inert) { put(a, 0) } } } }
            if at == 0 && any(c, t.span) { for a in 0..6 { if a != j && any(s.c[a], self.t[a].link[j]) { put(a, 0) } } }
            todo.extend(ovens);
        }
        true
    }
    /// Silicon from smelter q: true if it meets no outlet, at best.
    fn stuck(&self, s: &St, q: usize) -> bool {
        let f = &self.f; let mut seen = [0u16; 6]; let mut todo: Vec<(usize, At)> = vec![];
        macro_rules! put { ($j:expr, $a:expr) => {{ let (j, a) = ($j, $a); if seen[j] >> a & 1 == 0 { seen[j] |= 1 << a; todo.push((j, a)) } }} }
        for &(j, e) in &f.near[q] { for a in 0..12 { if any(s.c[j], self.t[j].take[back(e)][0][a]) { put!(j, a) } } if any(s.c[j], self.t[j].lets[2]) { put!(j, 0) } }
        while let Some((j, at)) = todo.pop() {
            let t = &self.t[j]; let c = s.c[j];
            for e in 0..4 { match f.side[j][e] { S::Oven(_) => {}
                S::Out => if s.p[j][e] >> 3 & 1 == 1 && any(c, t.give[2][at][e]) { return false },
                S::Cell(a) => { let a = a as usize;
                    if any(c, t.give[2][at][e]) { for x in 0..12 { if any(s.c[a], self.t[a].take[e][at / 4][x]) { put!(a, x) } } }
                    if at == 0 && any(c, t.tray) { for x in 0..4 { put!(a, x) } } } } }
            if at == 0 { for a in 0..6 { if a != j && any(c, t.link[a]) { put!(a, 0) } } }
        }
        true
    }
    /// Two sides that can only be inlets for i.
    fn twice(&self, s: &St, i: usize) -> bool { let mut n = 0; for j in 0..6 { for d in 0..4 { if s.p[j][d] == 2 << i { n += 1 } } } n > 1 }
    /// No tile that could be the node reaches smelter q.
    fn far(&self, s: &St, q: usize) -> bool { (0..6).all(|j| s.c[j] & self.t[j].inert == 0 || !reaches(&self.f, j, q)) }
    /// Nothing beside smelter q hands it item i: an end gives nothing to the side a link comes from.
    fn blind(&self, s: &St, j: usize, e: usize) -> bool { s.c[j] & !self.t[j].end == 0 && (0..6).any(|b| b != j && s.c[b] & !(self.t[b].link[j] & self.t[b].aim[back(e)]) == 0) }
    fn held(&self, s: &St, i: usize, q: usize) -> bool { self.f.near[q].iter().all(|&(j, e)| (0..12).all(|a| { let c = s.c[j] & self.t[j].give[i][a][e];
        c == 0 || c & !self.t[j].end == 0 && (0..6).any(|b| b != j && s.c[b] & !(self.t[b].link[j] & self.t[b].aim[back(e)]) == 0) })) }
    /// An unset unloader for sure, beside a smelter, with an outlet, and no smelter beside it has four unloaders.
    fn tap(&self, s: &St) -> bool { (0..6).any(|j| self.tap_on(s, j)) }
    fn tap_place(&self, s: &St) -> (usize, usize) { let j = (0..6).find(|&j| self.tap_on(s, j)).unwrap(); (j, (0..4).find(|&e| self.f.side[j][e] == S::Out && s.p[j][e] == 8).unwrap()) }
    fn tap_on(&self, s: &St, j: usize) -> bool { let f = &self.f; (self.sure(s, j, &|k| k == Unl(7)) && (0..4).any(|e| f.side[j][e] == S::Out && s.p[j][e] == 8)
        && (0..4).any(|e| matches!(f.side[j][e], S::Oven(_)))
        && (0..4).all(|e| if let S::Cell(a) = f.side[j][e] { !self.tray(s, a as usize) } else { true })
        && (0..4).all(|q| !f.near[q].iter().any(|x| x.0 == j) || f.near[q].iter().filter(|x| self.may(s, x.0, &|k| matches!(k, Unl(_)))).count() <= 3)) }
    /// Tile a may be a plastanium conveyor. An idle one is a link to its own tile that points at a smelter (no real link does), one
    /// that loads is a link to a tile beside it, and the one it faces is an end.
    fn tray(&self, s: &St, a: usize) -> bool { let f = &self.f; let near = |a: usize, b: usize| (0..4).any(|e| f.side[a][e] == S::Cell(b as u8));
        self.may(s, a, &|k| matches!(k, Link(b, r) if if b as usize == a { matches!(f.side[a][r as usize], S::Oven(_)) } else { near(a, b as usize) }))
            || self.may(s, a, &|k| k == End) && (0..6).any(|b| b != a && near(b, a) && self.may(s, b, &|k| matches!(k, Link(c, _) if c as usize == a))) }
    fn sure(&self, s: &St, j: usize, g: &dyn Fn(K) -> bool) -> bool { self.f.opt[j].iter().enumerate().all(|(n, &k)| s.c[j] >> n & 1 == 0 || g(k)) }
    fn may(&self, s: &St, j: usize, g: &dyn Fn(K) -> bool) -> bool { !self.sure(s, j, &|k| !g(k)) }
    /// Raw item that moves over side e of tile j (n gates passed): the holding tiles it surely can go to (6: the outlet), with the ticks.
    fn onto(&self, s: &St, i: usize, j: usize, e: usize, n: usize, ov: u8, o: &mut Vec<(usize, u32)>) { match self.f.side[j][e] {
        S::Out => if s.p[j][e] == 8 { o.push((6, 0)) }, S::Oven(_) => {}
        S::Cell(a) => self.into(s, i, a as usize, e, n, ov, o) } }
    fn into(&self, s: &St, i: usize, a: usize, d: usize, n: usize, ov: u8, o: &mut Vec<(usize, u32)>) {
        if self.sure(s, a, &|k| k == Hub || matches!(k, Link(_, r) | Belt(r) if r as usize != back(d)) || matches!(k, Arm(r) if r as usize == d)) { o.push((a, 0)); return }
        let gate = self.sure(s, a, &|k| k == Gate); let set = SET.get(); let fr = self.sure(s, a, &|k| k == Sort(7) || set && matches!(k, Sort(x) if x >> i & 1 == 1)); let tu = self.sure(s, a, &|k| k == Sort(0) || set && matches!(k, Sort(x) if x >> i & 1 == 0));
        if n >= 2 || !(gate || fr || tu) { return }
        let (l, r) = ((d + 1) % 4, (d + 3) % 4); let over = ov >> a & 1 == 1;
        let front = fr || gate && (over || self.shuts(s, a, l) && self.shuts(s, a, r)); let sides = tu || gate && (!over || self.shuts(s, a, d));
        if front { self.onto(s, i, a, d, n + 1, ov, o) } if sides { for (x, y) in [(l, r), (r, l)] { if set || self.shuts(s, a, y) { self.onto(s, i, a, x, n + 1, ov, o) } } } }
    /// What lies over side e of tile j surely takes no coal or sand from it.
    fn shuts(&self, s: &St, j: usize, e: usize) -> bool { match self.f.side[j][e] { S::Oven(_) => false, S::Out => s.p[j][e] & 8 == 0,
        S::Cell(a) => self.sure(s, a as usize, &|k| matches!(k, Inert | Unl(_) | End) || matches!(k, Link(_, r) if r as usize == back(e))) } }
    fn trail(&self, s: &St, ov: u8) -> bool {
        for i in 0..2 { let mut best = [u32::MAX; 7]; let mut todo: Vec<(usize, u32)> = vec![];
            for j in 0..6 { for e in 0..4 { if self.f.side[j][e] == S::Out && s.p[j][e] == 2 << i {
                if self.sure(s, j, &|k| k == End || matches!(k, Link(..))) { if (0..6).any(|a| self.phase(s, j, a) && (self.linked(s, j, a) || self.linked(s, a, j))) { todo.push((j, 5)) } } else { let mut o = vec![]; self.into(s, i, j, back(e), 0, ov, &mut o); todo.extend(o.into_iter().map(|x| (x.0, 19))) } } } }
            while let Some((j, w)) = todo.pop() { if w > 39 || w >= best[j] { continue } best[j] = w; if j == 6 { return true }
                if self.sure(s, j, &|k| k == Hub || k == End) { let hub = !self.sure(s, j, &|k| k == End); for e in 0..4 {
                    if !hub && (0..6).any(|a| a != j && s.c[a] & self.t[a].link[j] & self.t[a].aim[back(e)] != 0) { continue }
                    let slow = hub && matches!(self.f.side[j][e], S::Cell(a) if !self.sure(s, a as usize, &|k| matches!(k, Link(..))));
                    let mut o = vec![]; self.onto(s, i, j, e, 0, ov, &mut o); todo.extend(o.into_iter().map(|x| (x.0, w + if slow { 8 } else { 1 }))) } }
                for r in 0..4 { if self.sure(s, j, &|k| matches!(k, Belt(q) | Arm(q) if q as usize == r)) { let mut o = vec![]; self.onto(s, i, j, r, 0, ov, &mut o); todo.extend(o.into_iter().map(|x| (x.0, w + 29))) } }
                for a in 0..6 { if a != j && s.c[j] & !self.t[j].link[a] == 0 && self.phase(s, j, a) { todo.push((a, w + 3)) } } } }
        false }
    fn linked(&self, s: &St, a: usize, b: usize) -> bool { a != b && s.c[a] & !self.t[a].link[b] == 0 }
    /// The link from j to a is of phase conveyors: longer than 4, or one of the two is on such a link.
    fn phase(&self, s: &St, j: usize, a: usize) -> bool { let long = |x: usize, y: usize| (self.f.pos[x].0 - self.f.pos[y].0).abs() > 4;
        long(j, a) || (0..6).any(|b| long(b, j) && s.c[b] & !self.t[b].link[j] == 0 || long(a, b) && s.c[a] & !self.t[a].link[b] == 0 || b != j && long(b, a) && s.c[b] & !self.t[b].link[a] == 0) }
    /// A trail for each choice of overflow and underflow gates.
    fn trails(&self, s: &St) -> bool { let g: Vec<usize> = (0..6).filter(|&j| self.sure(s, j, &|k| k == Gate)).collect();
        (0..1u8 << g.len()).all(|m| self.trail(s, g.iter().enumerate().fold(0, |a, (n, &j)| a | (m >> n & 1) << j))) }
    fn settrail(&self, s: &St) -> bool { SET.set(true); let r = self.trails(s); SET.set(false); r }
    /// An end that a long link feeds, no outlet at it; beside it a gate with the outlet.
    fn gate(&self, s: &St) -> bool { let f = &self.f; (0..6).any(|j| self.sure(s, j, &|k| k == End) && (0..4).all(|e| f.side[j][e] != S::Out || s.p[j][e] & 8 == 0)
        && (0..6).any(|a| s.c[a] & !self.t[a].link[j] == 0 && (f.pos[a].0 - f.pos[j].0).abs() > 4)
        && (0..4).any(|e| if let S::Cell(x) = f.side[j][e] { let x = x as usize; self.sure(s, x, &|k| k == Gate) && f.side[x][e] == S::Out && s.p[x][e] == 8 } else { false })) }
    fn shut(&self, s: &St) -> Option<Leaf> {
        for i in 0..2 { if self.twice(s, i) { return Some(Leaf::Twice(i)) } }
        for q in 0..4 { if self.far(s, q) { return Some(Leaf::Far(q)) } }
        for q in 0..4 { for i in 0..2 { if self.unfed(s, i, q) { return Some(Leaf::Unfed(i, q)) } } if self.stuck(s, q) { return Some(Leaf::Stuck(q)) } }
        if self.tap(s) { return Some(Leaf::Named(Name::Tap)) } if EXACT.load(Relaxed) && !self.one_view(s) { return None }
        if self.trails(s) { return Some(Leaf::Named(Name::Trail)) } if self.gate(s) { return Some(Leaf::Named(Name::Gate)) }
        None
    }
    /// Nothing is left to choose: one kind on each tile, one port on each open side; an outlet on a dull tile may be there or not.
    fn one_view(&self, s: &St) -> bool { (0..6).all(|j| s.c[j].count_ones() == 1 && (0..4).all(|d| s.p[j][d].count_ones() == 1 || s.p[j][d] == 9 && s.c[j] & !self.t[j].inert == 0)) }
    fn is_shut(&self, s: &St) -> bool { MEM.with(|m| { if let Some(&r) = m.borrow().get(s) { return r } let r = self.shut(s).is_some(); let mut m = m.borrow_mut(); if m.len() > 3_000_000 { m.clear() } m.insert(*s, r); r }) }
    fn cuts(&self, s: &St, on: u8) -> Vec<(Cut, St, St)> {
        let mut v = vec![];
        for j in (0..6).filter(|j| on >> j & 1 == 1) { let mut got: Vec<u64> = vec![];
            for (n, &m) in self.t[j].cut.iter().enumerate() { let (a, b) = (s.c[j] & m, s.c[j] & !m); if a == 0 || b == 0 || got.contains(&a) || got.contains(&b) { continue } got.push(a);
                let (mut x, mut y) = (*s, *s); x.c[j] = a; y.c[j] = b; v.push((Cut::Kind(j, n), x, y)) }
            for d in 0..4 { if self.f.side[j][d] == S::Out { for m in [1u8, 2, 4, 8, 6] { let (a, b) = (s.p[j][d] & m, s.p[j][d] & !m); if a != 0 && b != 0 { let (mut x, mut y) = (*s, *s); x.p[j][d] = a; y.p[j][d] = b; v.push((Cut::Port(j, d, m), x, y)) } } } } }
        v
    }
    /// Cuts with one side shut at once; then the cut whose sides have the most such cuts. `on`: which tiles may be cut.
    fn solve(&self, s: St, on: u8, left: &mut Vec<St>) -> Tree {
        if let Some(l) = self.shut(&s) { return Tree::Leaf(l) }
        if NODES.fetch_add(1, Relaxed) % 200 == 199 { eprintln!("{} nodes", NODES.load(Relaxed)) }
        let mut open = vec![];
        for (c, a, b) in self.cuts(&s, on) {
            match (self.is_shut(&a), self.is_shut(&b)) {
                (true, true) => return c.tree(Tree::Leaf(self.shut(&a).unwrap()), Tree::Leaf(self.shut(&b).unwrap())),
                (true, false) => { let x = self.shut(&a).unwrap(); let r = self.solve(b, on, left); return c.tree(Tree::Leaf(x), r) }
                (false, true) => { let y = self.shut(&b).unwrap(); let r = self.solve(a, on, left); return c.tree(r, Tree::Leaf(y)) }
                _ => open.push((c, a, b)) } }
        // how much is left (as a power of 2) once every side that is shut at once is taken off
        let w = PORTS.load(Relaxed) as f64 / 10.0;
        let left_over = |s: &St| -> f64 { let mut r = *s;
            for (_, a, b) in self.cuts(s, on) { let keep = match (self.is_shut(&a), self.is_shut(&b)) { (true, true) => return 0.0, (true, false) => b, (false, true) => a, _ => continue };
                for j in 0..6 { r.c[j] &= keep.c[j]; for d in 0..4 { r.p[j][d] &= keep.p[j][d] } } }
            let mut m = 0.0; for j in 0..6 { if r.c[j] == 0 { return 0.0 } m += (r.c[j].count_ones() as f64).log2(); for d in 0..4 { if r.p[j][d] == 0 { return 0.0 } m += w * (r.p[j][d].count_ones() as f64).log2() } }
            (m * POW.load(Relaxed) as f64 / 100.0).exp2() };
        let best = open.into_iter().map(|(c, a, b)| (left_over(&a) + left_over(&b), c, a, b)).min_by(|a, b| a.0.partial_cmp(&b.0).unwrap());
        match best { _ if self.settrail(&s) && (!EXACT.load(Relaxed) || self.one_view(&s)) => Tree::Leaf(Leaf::Named(Name::SetTrail)), Some((_, c, a, b)) => { if FREE.fetch_update(Relaxed, Relaxed, |n| if n > 0 { Some(n - 1) } else { None }).is_ok() {
                let (x, y) = std::thread::scope(|sc| { let h = sc.spawn(|| { let r = self.solve(a, on, &mut vec![]); FREE.fetch_add(1, Relaxed); r }); let y = self.solve(b, on, left); (h.join().unwrap(), y) }); return c.tree(x, y) }
            let x = self.solve(a, on, left); let y = self.solve(b, on, left); c.tree(x, y) } _ => { if on == 63 && OPEN.fetch_add(1, Relaxed) < 400 { println!("OPEN {}", self.show(&s, on)) } left.push(s); Tree::Left } }
    }
    fn kinds(&self, j: usize, c: u64) -> Vec<K> { self.f.opt[j].iter().enumerate().filter(|(i, _)| c >> i & 1 == 1).map(|x| *x.1).collect() }
    fn show(&self, s: &St, on: u8) -> String { (0..6).filter(|j| on >> j & 1 == 1).map(|j| format!("{:?} {:?}", self.kinds(j, s.c[j]), (0..4).filter(|&d| self.f.side[j][d] == S::Out).map(|d| s.p[j][d]).collect::<Vec<_>>())).collect::<Vec<_>>().join(" | ") }
    /// What the checker does over a tree, in tests of one kind.
    fn work(&self, t: &Tree, s: &St) -> u64 { match t {
        Tree::Leaf(l) => { let w = WORK.load(Relaxed); match l { Leaf::Unfed(i, q) => { self.unfed(s, *i, *q); } Leaf::Stuck(q) => { self.stuck(s, *q); } _ => return 40 } WORK.load(Relaxed) - w }
        Tree::Left => 0,
        Tree::Cut(j, t, a, b) => { let (mut x, mut y) = (*s, *s); x.c[*j] &= self.t[*j].cut[*t]; y.c[*j] &= !self.t[*j].cut[*t]; s.c[*j].count_ones() as u64 + self.work(a, &x) + self.work(b, &y) }
        Tree::Port(j, d, m, a, b) => { let (mut x, mut y) = (*s, *s); x.p[*j][*d] &= m; y.p[*j][*d] &= !m; 4 + self.work(a, &x) + self.work(b, &y) } } }
}
#[derive(Clone, Copy)]
enum Cut { Kind(usize, usize), Port(usize, usize, u8) }
impl Cut { fn tree(self, a: Tree, b: Tree) -> Tree { match self { Cut::Kind(j, t) => Tree::Cut(j, t, Box::new(a), Box::new(b)), Cut::Port(j, d, m) => Tree::Port(j, d, m, Box::new(a), Box::new(b)) } } }
// ---- Printing for Bend ----
const R4: [&str; 4] = ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"]; const IT: [&str; 3] = ["B.Coal{}", "B.Sand{}", "B.Sil{}"];
fn tf(b: bool) -> &'static str { if b { "True{}" } else { "False{}" } }
fn set3(s: u8) -> String { format!("{}, {}, {}", tf(s & 1 != 0), tf(s & 2 != 0), tf(s & 4 != 0)) }
impl Env {
    fn b_kind(&self, j: usize, k: K) -> String { match k { Belt(r) => format!("B.Belt{{{}}}", R4[r as usize]), Arm(r) => format!("B.Arm{{{}}}", R4[r as usize]), Sort(s) => format!("B.Sort{{{}}}", set3(s)), Unl(s) => format!("B.Unl{{{}}}", set3(s)),
        Link(t, r) => format!("B.Link{{{}n, {}}}", t, R4[r as usize]), k => format!("B.{k:?}{{}}") } }
    fn b_mask(&self, s: &St) -> String { let v: Vec<String> = (0..6).map(|j| { let ks: Vec<String> = self.kinds(j, s.c[j]).into_iter().map(|k| self.b_kind(j, k)).collect();
        let ps: Vec<String> = (0..4).map(|d| { let v: Vec<&str> = ["B.Shut{}", "B.In{B.Coal{}}", "B.In{B.Sand{}}", "B.Way{}"].into_iter().enumerate().filter(|(i, _)| s.p[j][d] >> i & 1 == 1).map(|x| x.1).collect(); format!("[{}]", v.join(", ")) }).collect();
        format!("B.Mask{{[{}], {}}}", ks.join(", "), ps.join(", ")) }).collect(); format!("[{}]", v.join(",\n    ")) }
    fn b_test(&self, t: Test) -> String { match t { Test::Is(Inert) => "B.Dead{}".into(), Test::Is(Hub) => "B.Hubs{}".into(), Test::Is(Cross) => "B.Crosses{}".into(), Test::Is(Gate) => "B.Overs{}".into(), Test::Is(End) => "B.Ends{}".into(), Test::Is(Tray) => "B.Trays{}".into(),
        Test::Is(Arm(r)) => format!("B.Armed{{{}}}", R4[r as usize]), Test::To(k) => format!("B.To{{{k}n}}"), Test::Aims(r) => format!("B.Aims{{{}}}", R4[r as usize]), Test::Is(_) => "B.Frees{}".into(), Test::Points(r) => format!("B.Points{{{}}}", R4[r as usize]), Test::Passes(i) => format!("B.Passes{{{}}}", IT[i as usize]), Test::Lets(i) => format!("B.Lets{{{}}}", IT[i as usize]), t => format!("B.{t:?}{{}}") } }
    /// Tests of a tree as text for LastSort.Tree; `bs`: the boxes.
    fn b_tree(&self, t: &Tree, s: &St, bs: &[St], o: &mut String) { match t {
        Tree::Leaf(Leaf::Named(Name::Tap)) => { let (j, x) = self.tap_place(s); o.push_str(&format!("S.Tap{{{j}n, {}}}", R4[x])) }
        Tree::Leaf(Leaf::Named(_)) => o.push_str(&format!("S.Rest{{{}n}}", bs.iter().position(|b| inside(s, b)).expect("box"))),
        Tree::Leaf(Leaf::Unfed(i, q)) => o.push_str(&format!("S.Starve{{{}, {q}n}}", IT[*i])), Tree::Leaf(Leaf::Stuck(q)) => o.push_str(&format!("S.Starve{{B.Sil{{}}, {q}n}}")),
        Tree::Leaf(Leaf::Twice(i)) => { let v: Vec<(usize, usize)> = (0..6).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| s.p[j][d] == 2 << i).collect(); o.push_str(&format!("S.Twice{{{}, {}n, {}, {}n, {}}}", IT[*i], v[0].0, R4[v[0].1], v[1].0, R4[v[1].1])) }
        Tree::Leaf(Leaf::Far(q)) => o.push_str(&format!("S.Far{{{q}n}}")), Tree::Leaf(Leaf::Held(..)) | Tree::Left => panic!(),
        Tree::Cut(j, t, a, b) => { let (mut x, mut y) = (*s, *s); x.c[*j] &= self.t[*j].cut[*t]; y.c[*j] &= !self.t[*j].cut[*t];
            o.push_str(&format!("S.Cut{{{j}n, {}, ", self.b_test(self.tests[*t]))); self.b_tree(a, &x, bs, o); o.push_str(", "); self.b_tree(b, &y, bs, o); o.push('}') }
        Tree::Port(j, d, m, a, b) => { let (mut x, mut y) = (*s, *s); x.p[*j][*d] &= m; y.p[*j][*d] &= !m; let q = match m { 1 => "B.Shuts{}", 2 => "B.Of{B.Coal{}}", 4 => "B.Of{B.Sand{}}", 8 => "B.Outs{}", _ => "B.Ins{}" };
            o.push_str(&format!("S.Gap{{{j}n, {}, {q}, ", R4[*d])); self.b_tree(a, &x, bs, o); o.push_str(", "); self.b_tree(b, &y, bs, o); o.push('}') } } }
    fn b_foot(&self) -> String { let v: Vec<String> = self.f.side.iter().map(|s| format!("B.Sides{{{}}}", s.iter().map(|x| match x { S::Out => "B.Rim{}".to_string(), S::Oven(q) => format!("B.Fire{{{q}n}}"), S::Cell(a) => format!("B.By{{{a}n}}") }).collect::<Vec<_>>().join(", "))).collect(); format!("[{}]", v.join(",\n    ")) }
}
fn count(t: &Tree, n: &mut [u64; 6]) { match t { Tree::Leaf(l) => n[match l { Leaf::Named(..) => 0, Leaf::Unfed(..) => 1, Leaf::Stuck(_) => 2, _ => 3 }] += 1, Tree::Left => n[4] += 1, Tree::Cut(_, _, a, b) | Tree::Port(_, _, _, a, b) => { n[5] += 1; count(a, n); count(b, n) } } }
fn main() {
    let a: Vec<String> = std::env::args().collect(); let t0 = Instant::now();
    if let Some(x) = a.get(3) { PORTS.store(x.parse().unwrap(), Relaxed) } if let Some(x) = a.get(4) { POW.store(x.parse().unwrap(), Relaxed) }
    EXACT.store(std::env::var("EXACT").is_ok(), Relaxed); // EXACT=1: a trail or gate leaf holds one view only
    LINE.store(if std::env::var("FREE").is_ok() { 0 } else { 1 }, Relaxed); // FREE=1: links between any two tiles, in any direction (does not close)
    let f = foot(match &a[1][..] { "A" => [0, 3, 5, 8], "B" => [0, 3, 5, 9], _ => [0, 3, 6, 9] }, 11);
    let mut tests = vec![Test::Is(Inert), Test::Is(Hub), Test::Is(Cross), Test::Is(Gate), Test::Gates, Test::Sorts, Test::Unls, Test::Is(End), Test::Links, Test::Spans, Test::Belts, Test::Is(Tray), Test::Tracks];
    for r in 0..4 { tests.push(Test::Points(r)) } for i in 0..3 { tests.push(Test::Passes(i)); tests.push(Test::Lets(i)) } for r in 0..4 { tests.push(Test::Is(Arm(r))); tests.push(Test::Aims(r)) } for k in 0..6 { tests.push(Test::To(k)) } tests.push(Test::Is(Unl(7)));
    let e = Env::new(f, tests); let _ = &e.tests;
    let mut st = St { c: [0; 6], p: [[15; 4]; 6] };
    for j in 0..6 { st.c[j] = ((1u64 << e.f.opt[j].len()) - 1); for d in 0..4 { if e.f.side[j][d] != S::Out { st.p[j][d] = 1 } } }
    let mut l = vec![]; let t = e.solve(st, 63, &mut l); let mut n = [0; 6]; count(&t, &mut n);
    COUNT.store(true, Relaxed); let k = e.work(&t, &st);
    println!("{n:?} (named, unfed, stuck, twice far or held, open, cuts), {k} tests; {:?}", t0.elapsed());
    let mut names = vec![]; e.names(&t, &st, &mut names);
    for x in [Name::Tap, Name::Trail, Name::SetTrail, Name::Gate] { println!("{x:?}: {}", names.iter().filter(|y| y.0 == x).count()) }
    // the shapes: each named view made as wide as its name allows
    let mut shapes: Vec<(Name, St, usize)> = vec![];
    for (x, s) in &names { if *x == Name::Tap { continue }
        if let Some(y) = shapes.iter_mut().find(|y| y.0 == *x && inside(s, &y.1)) { y.2 += 1; continue }
        let w = if EXACT.load(Relaxed) { let mut r = *s; for j in 0..6 { if s.c[j] & !e.t[j].inert == 0 { for d in 0..4 { if e.f.side[j][d] == S::Out && s.p[j][d] & 9 != 0 { r.p[j][d] = 9 } } } } r } else { e.widen(*x, *s, &st) }; shapes.push((*x, w, 1)) }
    if a.len() > 2 && a[2] != "-" { let bs: Vec<St> = shapes.iter().map(|x| x.1).collect(); let mut o = String::new(); e.b_tree(&t, &st, &bs, &mut o);
        let rs: Vec<String> = (0..6).map(|j| format!("[{}]", (0..4).filter(|&q| reaches(&e.f, j, q)).map(|q| format!("{q}n")).collect::<Vec<_>>().join(", "))).collect();
        std::fs::write(&a[2], format!("FOOT\n{}\nREACH\n[{}]\nFULL\n{}\nTREE\n{o}\n{}", e.b_foot(), rs.join(", "), e.b_mask(&st), bs.iter().map(|b| format!("BOX\n{}\n", e.b_mask(b))).collect::<String>())).unwrap() }
    for (x, s, n) in &shapes { println!("SHAPE {x:?} {n} {}", (0..6).map(|j| if s.c[j] == st.c[j] && s.p[j] == st.p[j] { "*".to_string() } else { format!("{} {:?}", if s.c[j] == st.c[j] { "*".to_string() } else { format!("{:?}", e.kinds(j, s.c[j])) }, (0..4).filter(|&d| e.f.side[j][d] == S::Out).map(|d| s.p[j][d]).collect::<Vec<_>>()) }).collect::<Vec<_>>().join(" | ")) }
}
fn inside(s: &St, b: &St) -> bool { (0..6).all(|j| s.c[j] & !b.c[j] == 0 && (0..4).all(|d| s.p[j][d] & !b.p[j][d] == 0)) }
impl Env { fn named(&self, x: Name, s: &St) -> bool { match x { Name::Tap => self.tap(s), Name::Trail => self.trails(s), Name::SetTrail => self.settrail(s), Name::Gate => self.gate(s) } }
    fn widen(&self, x: Name, mut s: St, full: &St) -> St { for j in 0..6 { let mut r = s; r.c[j] = full.c[j]; if self.named(x, &r) { s = r }
        for d in 0..4 { let mut r = s; r.p[j][d] = full.p[j][d]; if self.named(x, &r) { s = r } } }
        for j in 0..6 { for b in 0..64 { let mut r = s; r.c[j] |= full.c[j] & 1u64 << b; if r != s && self.named(x, &r) { s = r } } for d in 0..4 { for b in 0..4 { let mut r = s; r.p[j][d] |= full.p[j][d] & 1 << b; if r != s && self.named(x, &r) { s = r } } } } s }
    fn names(&self, t: &Tree, s: &St, o: &mut Vec<(Name, St)>) { match t { Tree::Leaf(Leaf::Named(n)) => o.push((*n, *s)), Tree::Leaf(_) | Tree::Left => {}
    Tree::Cut(j, t, a, b) => { let (mut x, mut y) = (*s, *s); x.c[*j] &= self.t[*j].cut[*t]; y.c[*j] &= !self.t[*j].cut[*t]; self.names(a, &x, o); self.names(b, &y, o) }
    Tree::Port(j, d, m, a, b) => { let (mut x, mut y) = (*s, *s); x.p[*j][*d] &= m; y.p[*j][*d] &= !m; self.names(a, &x, o); self.names(b, &y, o) } } } }
