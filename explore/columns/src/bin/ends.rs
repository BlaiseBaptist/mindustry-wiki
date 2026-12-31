//! board A|B|C [out.txt] : the case tree for model/LastBoard.bend, with the same rules as that file.
//! A tile holds a set of what it may still be; a leaf is shut by a walk of coal or sand to an outlet (Out), by a
//! smelter that coal or sand can't reach (Unfed), one whose silicon can't leave (Stuck), or no node (Full).
//! Left out against main.rs, to the weaker side: the kind and the range of a link, which way a plastanium conveyor
//! points, and that an armored conveyor takes from the side only from conveyors.
//! Tray is a plastanium conveyor that faces one or is faced by one; any other carries nothing and counts as Inert.
//! A stack that it hands to a gate, a sorter or a junction may leave there in any direction.
//! A stop is a tile, a direction and how many gates were passed, as in Chain.Stop.
use std::{sync::atomic::{AtomicU64, AtomicBool, Ordering::Relaxed}, sync::Mutex, time::Instant};
#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum K { Inert, Hub, Cross, Gate, Tray, Load(u8), End, Belt(u8), Arm(u8), Sort(u8), Unl(u8), Link(u8, u8) }
use K::*;
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum S { Out, Oven(u8), Cell(u8) }
const D: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
struct Foot { pos: Vec<(i32, i32)>, side: Vec<[S; 4]>, near: Vec<Vec<(usize, usize)>>, opt: Vec<Vec<K>> }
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
    let opt = (0..6).map(|j| { let mut v = vec![Inert, Hub, Cross, Gate, Tray, End]; for r in 0..4 { v.extend([Load(r), Belt(r), Arm(r)]) } for s in 0..8 { v.push(Sort(s)) } for s in [1, 2, 4, 7] { v.push(Unl(s)) }
        for k in 0..6 { for d in 0..4 { if LINE.load(Relaxed) == 0 || k == j || k != j && (pos[j].0 == pos[k].0 || pos[j].1 == pos[k].1) && d as usize == toward2(&pos, j, k) { v.push(Link(k as u8, d)) } } } v }).collect();
    Foot { pos, side, near, opt }
}
fn toward2(pos: &[(i32, i32)], a: usize, b: usize) -> usize { let (p, q) = (pos[a], pos[b]); if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 } }
static LINE: AtomicU64 = AtomicU64::new(0);
fn back(d: usize) -> usize { (d + 2) % 4 }
fn turn(d: usize, e: usize) -> bool { e == (d + 1) % 4 || e == (d + 3) % 4 }
fn toward(f: &Foot, a: usize, b: usize) -> usize { let (p, q) = (f.pos[a], f.pos[b]); if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 } }
/// The kind hands item i to side e when the item stands at a stop with direction d. (An end next to a link: see `way`.)
fn gives(k: K, d: usize, e: usize, i: usize) -> bool { match k {
    Hub | Tray | Load(_) | Unl(_) | End => true, Cross => e == d, Gate => e == d || turn(d, e), Sort(s) => if s >> i & 1 == 1 { e == d } else { turn(d, e) }, Belt(r) | Arm(r) => e == r as usize, _ => false } }
/// The kind on tile j takes an item that moves in direction d. belt: from a conveyor. port: from an inlet.
fn takes(f: &Foot, j: usize, k: K, d: usize, belt: bool, port: bool) -> bool { match k {
    Hub | Load(_) | Cross | Gate | Sort(_) => true, Belt(r) => r as usize != back(d), Arm(r) => r as usize == d || belt && r as usize != back(d), End => port, Link(_, r) => port || r as usize != back(d), _ => false } }
/// 4 * deep + direction.
type At = usize;
/// Where kind k holds an item that moved in direction d with n gates passed; 12 if too deep.
fn arrive(k: K, d: usize, n: usize) -> At { match k { Gate | Sort(_) => if n < 2 { 4 * (n + 1) + d } else { 12 }, Cross => d, _ => 0 } }
fn stands(k: K, a: At) -> bool { match k { Gate | Sort(_) => true, Cross => a < 4, _ => a == 0 } }
fn is_belt(k: K) -> bool { matches!(k, Belt(_) | Arm(_)) }
#[derive(Clone, Copy, PartialEq, Eq, Hash)]
struct St { c: [u64; 6], p: [[u8; 4]; 6] }
#[derive(Clone, Debug)]
enum Leaf { Out(usize, Vec<(usize, At)>), Unfed(usize, usize), Stuck(usize), Tap(usize), Dark(usize), Lone(usize) }
#[derive(Clone, Debug)]
enum Tree { Leaf(Leaf), Cut(usize, usize, Box<Tree>, Box<Tree>), Port(usize, usize, u8, Box<Tree>, Box<Tree>), Left }
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Test { Is(K), Loads, Gates, Sorts, Unls, Links, Spans, Belts, Tracks, Points(u8), Passes(u8), Lets(u8), To(u8), Aims(u8) }
fn test(t: Test, k: K) -> bool { match t { Test::To(j) => matches!(k, Link(i, _) if i == j), Test::Aims(r) => matches!(k, Link(_, q) if q == r),
    Test::Is(x) => k == x, Test::Loads => matches!(k, Load(_)), Test::Gates => matches!(k, Gate | Sort(_)), Test::Sorts => matches!(k, Sort(_)), Test::Unls => matches!(k, Unl(_)), Test::Links => matches!(k, Link(..)), Test::Spans => matches!(k, Link(..) | End),
    Test::Belts => is_belt(k), Test::Tracks => is_belt(k) || matches!(k, Tray | Load(_)), Test::Points(r) => matches!(k, Belt(q) | Arm(q) if q == r), Test::Passes(i) => matches!(k, Sort(s) if s >> i & 1 == 1), Test::Lets(i) => matches!(k, Unl(s) if s >> i & 1 == 1) } }
#[derive(Default)]
struct Tab { give: [[[u64; 4]; 12]; 3], take: [[[u64; 12]; 3]; 4], port: [[u64; 12]; 4], lets: [u64; 3], tray: u64, stack: u64, mild: u64, inert: u64, unl: u64, unls: u64, load: u64, face: [u64; 4], span: u64, link: [u64; 6], aim: [u64; 4], here: [u64; 12], sure: [[[[u64; 12]; 2]; 3]; 4], belt: u64, end: u64, cut: Vec<u64> }
struct Env { f: Foot, tests: Vec<Test>, t: Vec<Tab> }
static WORK: AtomicU64 = AtomicU64::new(0); static OPEN: AtomicU64 = AtomicU64::new(0); static COUNT: AtomicBool = AtomicBool::new(false);
fn any(c: u64, m: u64) -> bool { if COUNT.load(Relaxed) { WORK.fetch_add(c.count_ones() as u64, Relaxed); } c & m != 0 }
fn all(c: u64, m: u64) -> bool { c & !m == 0 }
impl Env {
    fn new(f: Foot, tests: Vec<Test>) -> Env {
        let t = (0..6).map(|j| { let set = |g: &dyn Fn(K) -> bool| f.opt[j].iter().enumerate().filter(|(_, &x)| g(x)).fold(0u64, |a, (i, _)| a | 1u64 << i); let mut t = Tab::default();
            for i in 0..3 { t.lets[i] = set(&|k| matches!(k, Unl(s) if s >> i & 1 == 1)); for a in 0..12 { for e in 0..4 { t.give[i][a][e] = set(&|k| stands(k, a) && gives(k, a % 4, e, i)) } } }
            for b in 0..4 { for a in 0..12 { t.port[b][a] = set(&|k| takes(&f, j, k, b, true, true) && arrive(k, b, 0) == a);
                for n in 0..3 { t.take[b][n][a] = set(&|k| takes(&f, j, k, b, true, false) && arrive(k, b, n) == a); for l in 0..2 { t.sure[b][n][l][a] = set(&|k| takes(&f, j, k, b, l == 1, false) && arrive(k, b, n) == a) } } } }
            t.tray = set(&|k| matches!(k, Tray | Load(_))); t.stack = set(&|k| k == Tray); t.mild = set(&|k| matches!(k, Belt(_) | Arm(_) | Hub | Gate | Sort(0) | Sort(7) | End | Link(..))); t.load = set(&|k| matches!(k, Load(_))); for r in 0..4 { t.face[r] = set(&|k| k == Load(r as u8)) } t.unl = set(&|k| k == Unl(7)); t.unls = set(&|k| matches!(k, Unl(_))); t.inert = set(&|k| k == Inert); t.end = set(&|k| k == End); t.span = set(&|k| matches!(k, End | Link(..))); t.belt = set(&is_belt); for r in 0..4 { t.aim[r] = set(&|x| matches!(x, Link(_, q) if q == r as u8)) } for k in 0..6 { t.link[k] = set(&|x| matches!(x, Link(t, _) if t == k as u8)) } for a in 0..12 { t.here[a] = set(&|k| stands(k, a)) }
            t.cut = tests.iter().map(|&q| set(&|k| test(q, k))).collect(); t }).collect();
        Env { f, tests, t }
    }
    /// Coal or sand, backwards from smelter q: true if no inlet for it is met, at best.
    fn unfed(&self, s: &St, i: usize, q: usize) -> bool {
        let f = &self.f; let mut seen = [0u16; 6]; let mut ov = 1u8 << q; let mut todo = vec![(6 + q, 0)];
        while let Some((j, at)) = todo.pop() {
            let mut put = |j: usize, a: At| if seen[j] >> a & 1 == 0 { seen[j] |= 1 << a; todo.push((j, a)) };
            if j >= 6 { for &(a, e) in &f.near[j - 6] { for d in 0..12 { if any(s.c[a], self.t[a].give[i][d][e]) { put(a, d) } } } continue }
            let t = &self.t[j]; let c = s.c[j]; if !any(c, t.here[at]) { continue }
            let mut ovens = vec![];
            for e in 0..4 { let b = back(e); match f.side[j][e] {
                S::Out => if s.p[j][e] >> (i + 1) & 1 == 1 && any(c, t.port[b][at]) { return false },
                S::Oven(p) => if at == 0 && ov >> p & 1 == 0 && any(c, t.lets[i]) { ov |= 1 << p; ovens.push((6 + p as usize, 0)) },
                S::Cell(a) => { let a = a as usize;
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
        let mut ov = 1u8 << q;
        macro_rules! out { ($q:expr) => { for &(j, e) in &f.near[$q] { for a in 0..12 { if any(s.c[j], self.t[j].take[back(e)][0][a]) { put!(j, a) } } if any(s.c[j], self.t[j].lets[2]) { put!(j, 0) } } } }
        out!(q);
        while let Some((j, at)) = todo.pop() {
            let t = &self.t[j]; let c = s.c[j];
            for e in 0..4 { match f.side[j][e] { S::Oven(p) => if at == 0 && ov >> p & 1 == 0 && any(c, t.stack) { ov |= 1 << p; out!(p as usize) },
                S::Out => if s.p[j][e] >> 3 & 1 == 1 && any(c, t.give[2][at][e]) { return false },
                S::Cell(a) => { let a = a as usize;
                    if any(c, t.give[2][at][e]) { for x in 0..12 { if any(s.c[a], self.t[a].take[e][at / 4][x]) { put!(a, x) } } }
                    if at == 0 && any(c, t.tray) { for x in 0..4 { put!(a, x) } } } } }
            if at == 0 { for a in 0..6 { if a != j && any(c, t.link[a]) { put!(a, 0) } } }
        }
        true
    }
    /// A walk of item i to an outlet that every choice allows: from an inlet, or from an unloader at a smelter.
    fn way(&self, s: &St, i: usize) -> Option<Vec<(usize, At)>> {
        let f = &self.f; let mut seen = [0u16; 6]; let mut l: Vec<((usize, At), usize)> = vec![]; let mut n = 0;
        macro_rules! put { ($j:expr, $a:expr) => {{ let (j, a) = ($j, $a); if seen[j] >> a & 1 == 0 { seen[j] |= 1 << a; l.push(((j, a), n)) } }} }
        for j in 0..6 { let t = &self.t[j]; if !all(s.c[j], t.mild) { continue } for e in 0..4 {
            if f.side[j][e] == S::Out && s.p[j][e] == 2 << i { for a in 0..12 { if all(s.c[j], t.port[back(e)][a]) { put!(j, a) } } }
 } }
        let start = l.len();
        while n < l.len() {
            let (j, at) = l[n].0; let t = &self.t[j]; let c = s.c[j];
            for e in 0..4 {
                // an end gives nothing to the side a link comes from
                let held = c & t.end != 0 && (0..6).any(|a| a != j && s.c[a] & self.t[a].link[j] & self.t[a].aim[back(e)] != 0);
                if held || !all(c, t.give[i][at][e]) { continue }
                match f.side[j][e] { S::Oven(_) => {}
                    S::Out => if s.p[j][e] == 8 { let mut r = vec![]; let mut a = n; loop { r.push(l[a].0); if a < start { break } a = l[a].1 } r.reverse(); return Some(r) },
                    S::Cell(a) => { let a = a as usize; if !all(s.c[a], self.t[a].mild) { continue } for x in 0..12 { if all(s.c[a], self.t[a].sure[e][at / 4][all(c, t.belt) as usize][x]) { put!(a, x) } } } }
            }
            for a in 0..6 { if a != j && all(c, t.link[a]) && all(s.c[a], self.t[a].mild) { put!(a, 0) } }
            n += 1;
        }
        None
    }
    /// Tile j is for sure an unloader set to nothing with an outlet, beside a smelter, with no tray beside it and at most three unloaders at each smelter there.
    fn tap(&self, s: &St, j: usize) -> bool {
        let f = &self.f; let t = &self.t; if !all(s.c[j], t[j].unl) { return false }
        let ov: Vec<u8> = f.side[j].iter().filter_map(|x| if let S::Oven(q) = x { Some(*q) } else { None }).collect();
        (0..4).any(|e| f.side[j][e] == S::Out && s.p[j][e] == 8) && !ov.is_empty()
            && f.side[j].iter().all(|x| if let S::Cell(a) = x { s.c[*a as usize] & t[*a as usize].tray == 0 } else { true })
            && ov.iter().all(|&q| (0..6).filter(|&m| f.side[m].contains(&S::Oven(q)) && s.c[m] & t[m].unls != 0).count() <= 3)
    }
    /// A node on tile j lights smelter q (the test of Blocks.laser with the range of a node).
    fn reach(&self, j: usize, q: usize) -> bool {
        let c = 2 * self.f.pos[j].0 + 1; let xs: Vec<i32> = (0..11).filter(|&x| !self.f.pos.iter().any(|p| p.0 == x)).collect();
        let o = xs[2 * q]; let g = (2 * o - c).max(0) + (c - 2 * o - 4).max(0); g * g < 144
    }
    fn shut(&self, s: &St) -> Option<Leaf> {
        for i in 0..2 { if let Some(w) = self.way(s, i) { return Some(Leaf::Out(i, w)) } }
        for j in 0..6 { if self.tap(s, j) { return Some(Leaf::Tap(j)) } }
        for j in 0..6 { if all(s.c[j], self.t[j].load) && (0..4).all(|e| s.c[j] & self.t[j].face[e] == 0 || if let S::Cell(a) = self.f.side[j][e] { let a = a as usize; s.c[a] & self.t[a].tray & !self.t[a].face[back(e)] == 0 } else { true }) { return Some(Leaf::Lone(j)) } }
        for q in 0..4 { if (0..6).all(|j| !self.reach(j, q) || s.c[j] & self.t[j].inert == 0) { return Some(Leaf::Dark(q)) } }
        for q in 0..4 { for i in 0..2 { if self.unfed(s, i, q) { return Some(Leaf::Unfed(i, q)) } } if self.stuck(s, q) { return Some(Leaf::Stuck(q)) } }
        None
    }
    /// There is one inlet for coal and one for sand: with one of them here, there is none at the other sides.
    fn sole(&self, s: &mut St, j: usize, d: usize, a: u8, m: u8) {
        if m == 2 || m == 4 { for k in 0..6 { for e in 0..4 { if (k, e) != (j, d) { s.p[k][e] &= !m } } } }
        s.p[j][d] = a;
    }
    fn cuts(&self, s: &St, on: u8) -> Vec<(Cut, St, St)> {
        let mut v = vec![];
        for j in (0..6).filter(|j| on >> j & 1 == 1) { let mut got: Vec<u64> = vec![];
            for (n, &m) in self.t[j].cut.iter().enumerate() { let (a, b) = (s.c[j] & m, s.c[j] & !m); if a == 0 || b == 0 || got.contains(&a) || got.contains(&b) { continue } got.push(a);
                let (mut x, mut y) = (*s, *s); x.c[j] = a; y.c[j] = b; v.push((Cut::Kind(j, n), x, y)) }
            for d in 0..4 { if self.f.side[j][d] == S::Out { for m in [1u8, 2, 4, 8, 6] { let (a, b) = (s.p[j][d] & m, s.p[j][d] & !m); if a != 0 && b != 0 { let (mut x, mut y) = (*s, *s); self.sole(&mut x, j, d, a, m); y.p[j][d] = b; v.push((Cut::Port(j, d, m), x, y)) } } } } }
        v
    }
    /// Cuts with one side shut at once; then the cut whose sides have the most such cuts. `on`: which tiles may be cut.
    fn solve(&self, s: St, on: u8, left: &mut Vec<St>) -> Tree {
        if let Some(l) = self.shut(&s) { return Tree::Leaf(l) }
        let mut open = vec![];
        for (c, a, b) in self.cuts(&s, on) {
            match (self.shut(&a), self.shut(&b)) {
                (Some(x), Some(y)) => return c.tree(Tree::Leaf(x), Tree::Leaf(y)),
                (Some(x), None) => { let r = self.solve(b, on, left); return c.tree(Tree::Leaf(x), r) }
                (None, Some(y)) => { let r = self.solve(a, on, left); return c.tree(r, Tree::Leaf(y)) }
                _ => open.push((c, a, b)) } }
        let score = |s: &St| { let c = self.cuts(s, on); let k = c.iter().filter(|(_, a, b)| self.shut(a).is_some() || self.shut(b).is_some()).count(); (k as f64, (k as f64 + 1.0) / (c.len() as f64 + 1.0)) };
        let best = open.into_iter().map(|(c, a, b)| { let (x, y) = (score(&a), score(&b)); (if x.0 + y.0 == 0.0 { 0.0 } else { x.1 * y.1 + 0.1 * (x.1 + y.1) }, c, a, b) }).max_by(|a, b| a.0.partial_cmp(&b.0).unwrap());
        match best { Some((v, c, a, b)) if v > 0.0 || on == 63 => { let x = self.solve(a, on, left); let y = self.solve(b, on, left); c.tree(x, y) } _ => { if on == 63 && OPEN.fetch_add(1, Relaxed) < 20 { println!("OPEN {}", self.show(&s, on)) } left.push(s); Tree::Left } }
    }
    fn kinds(&self, j: usize, c: u64) -> Vec<K> { self.f.opt[j].iter().enumerate().filter(|(i, _)| c >> i & 1 == 1).map(|x| *x.1).collect() }
    fn show(&self, s: &St, on: u8) -> String { (0..6).filter(|j| on >> j & 1 == 1).map(|j| format!("{:?} {:?}", self.kinds(j, s.c[j]), (0..4).filter(|&d| self.f.side[j][d] == S::Out).map(|d| s.p[j][d]).collect::<Vec<_>>())).collect::<Vec<_>>().join(" | ") }
    /// What the checker does over a tree, in tests of one kind.
    fn work(&self, t: &Tree, s: &St) -> u64 { match t {
        Tree::Leaf(l) => { let w = WORK.load(Relaxed); match l { Leaf::Out(_, p) => return 40 * p.len() as u64, Leaf::Unfed(i, q) => { self.unfed(s, *i, *q); } Leaf::Stuck(q) => { self.stuck(s, *q); } Leaf::Tap(_) | Leaf::Dark(_) | Leaf::Lone(_) => return 40 } WORK.load(Relaxed) - w }
        Tree::Left => 0,
        Tree::Cut(j, t, a, b) => { let (mut x, mut y) = (*s, *s); x.c[*j] &= self.t[*j].cut[*t]; y.c[*j] &= !self.t[*j].cut[*t]; s.c[*j].count_ones() as u64 + self.work(a, &x) + self.work(b, &y) }
        Tree::Port(j, d, m, a, b) => { let (mut x, mut y) = (*s, *s); let here = s.p[*j][*d] & m; self.sole(&mut x, *j, *d, here, *m); y.p[*j][*d] &= !m; 4 + self.work(a, &x) + self.work(b, &y) } } }
}
#[derive(Clone, Copy)]
enum Cut { Kind(usize, usize), Port(usize, usize, u8) }
impl Cut { fn tree(self, a: Tree, b: Tree) -> Tree { match self { Cut::Kind(j, t) => Tree::Cut(j, t, Box::new(a), Box::new(b)), Cut::Port(j, d, m) => Tree::Port(j, d, m, Box::new(a), Box::new(b)) } } }
// ---- Printing for Bend ----
const R4: [&str; 4] = ["Game.East{}", "Game.North{}", "Game.West{}", "Game.South{}"]; const IT: [&str; 3] = ["B.Coal{}", "B.Sand{}", "B.Sil{}"];
fn tf(b: bool) -> &'static str { if b { "True{}" } else { "False{}" } }
fn set3(s: u8) -> String { format!("{}, {}, {}", tf(s & 1 != 0), tf(s & 2 != 0), tf(s & 4 != 0)) }
impl Env {
    fn b_kind(&self, j: usize, k: K) -> String { match k { Belt(r) => format!("B.Belt{{{}}}", R4[r as usize]), Arm(r) => format!("B.Arm{{{}}}", R4[r as usize]), Load(r) => format!("B.Load{{{}}}", R4[r as usize]), Sort(s) => format!("B.Sort{{{}}}", set3(s)), Unl(s) => format!("B.Unl{{{}}}", set3(s)),
        Link(t, r) => format!("B.Link{{{}n, {}}}", t, R4[r as usize]), k => format!("B.{k:?}{{}}") } }
    fn b_mask(&self, s: &St) -> String { let v: Vec<String> = (0..6).map(|j| { let ks: Vec<String> = self.kinds(j, s.c[j]).into_iter().map(|k| self.b_kind(j, k)).collect();
        let ps: Vec<String> = (0..4).map(|d| { let v: Vec<&str> = ["B.Shut{}", "B.In{B.Coal{}}", "B.In{B.Sand{}}", "B.Way{}"].into_iter().enumerate().filter(|(i, _)| s.p[j][d] >> i & 1 == 1).map(|x| x.1).collect(); format!("[{}]", v.join(", ")) }).collect();
        format!("B.Mask{{[{}], {}}}", ks.join(", "), ps.join(", ")) }).collect(); format!("[{}]", v.join(",\n    ")) }
    fn b_test(&self, t: Test) -> String { match t { Test::Is(Inert) => "B.Dead{}".into(), Test::Is(Hub) => "B.Hubs{}".into(), Test::Is(Cross) => "B.Crosses{}".into(), Test::Is(Gate) => "B.Overs{}".into(), Test::Is(End) => "B.Ends{}".into(), Test::Is(Tray) => "B.Packs{}".into(), Test::Is(Load(r)) => format!("B.Faces{{{}}}", R4[r as usize]),
        Test::Is(Arm(r)) => format!("B.Armed{{{}}}", R4[r as usize]), Test::To(k) => format!("B.To{{{k}n}}"), Test::Aims(r) => format!("B.Aims{{{}}}", R4[r as usize]), Test::Is(_) => "B.Frees{}".into(), Test::Points(r) => format!("B.Points{{{}}}", R4[r as usize]), Test::Passes(i) => format!("B.Passes{{{}}}", IT[i as usize]), Test::Lets(i) => format!("B.Lets{{{}}}", IT[i as usize]), t => format!("B.{t:?}{{}}") } }
    fn b_tree(&self, t: &Tree, rest: &mut dyn Iterator<Item = usize>, o: &mut String) { match t {
        Tree::Leaf(Leaf::Out(i, w)) => { let v: Vec<String> = w.iter().map(|&(j, a)| format!("B.At{{{j}n, {}, {}n}}", R4[a % 4], a / 4)).collect(); o.push_str(&format!("B.Leak{{{}, [{}]}}", IT[*i], v.join(", "))) }
        Tree::Leaf(Leaf::Unfed(i, q)) => o.push_str(&format!("B.Starve{{{}, {q}n}}", IT[*i])), Tree::Leaf(Leaf::Stuck(q)) => o.push_str(&format!("B.Starve{{B.Sil{{}}, {q}n}}")), Tree::Leaf(Leaf::Tap(j)) => o.push_str(&format!("B.Tap{{{j}n}}")), Tree::Leaf(Leaf::Lone(j)) => o.push_str(&format!("B.Lone{{{j}n}}")), Tree::Leaf(Leaf::Dark(q)) => o.push_str(&format!("B.Dark{{{q}n}}")),
        Tree::Left => o.push_str(&format!("B.Rest{{{}n}}", rest.next().unwrap())),
        Tree::Cut(j, t, a, b) => { o.push_str(&format!("B.Cut{{{j}n, {}, ", self.b_test(self.tests[*t]))); self.b_tree(a, rest, o); o.push_str(", "); self.b_tree(b, rest, o); o.push('}') }
        Tree::Port(j, d, m, a, b) => { let (q, sw) = match m { 1 => ("B.Shuts{}", false), 2 => ("B.Of{B.Coal{}}", false), 4 => ("B.Of{B.Sand{}}", false), 8 => ("B.Outs{}", false), _ => ("B.Ins{}", false) }; let _ = sw;
            if *m == 2 || *m == 4 { o.push_str(&format!("B.Sole{{{j}n, {}, {}, ", R4[*d], IT[*m as usize / 4])) } else { o.push_str(&format!("B.Gap{{{j}n, {}, {q}, ", R4[*d])) } self.b_tree(a, rest, o); o.push_str(", "); self.b_tree(b, rest, o); o.push('}') } } }
    fn b_foot(&self) -> String { let v: Vec<String> = self.f.side.iter().map(|s| format!("B.Sides{{{}}}", s.iter().map(|x| match x { S::Out => "B.Rim{}".to_string(), S::Oven(q) => format!("B.Fire{{{q}n}}"), S::Cell(a) => format!("B.By{{{a}n}}") }).collect::<Vec<_>>().join(", "))).collect(); format!("[{}]", v.join(",\n    ")) }
}
fn count(t: &Tree, n: &mut [u64; 7]) { match t { Tree::Leaf(l) => n[match l { Leaf::Out(..) => 0, Leaf::Unfed(..) => 1, Leaf::Stuck(_) => 2, Leaf::Tap(_) => 3, Leaf::Dark(_) | Leaf::Lone(_) => 6 }] += 1, Tree::Left => n[4] += 1, Tree::Cut(_, _, a, b) | Tree::Port(_, _, _, a, b) => { n[5] += 1; count(a, n); count(b, n) } } }
fn main() {
    let a: Vec<String> = std::env::args().collect(); let t0 = Instant::now();
    LINE.store(if std::env::var("FREE").is_ok() { 0 } else { 1 }, Relaxed); // FREE=1: links between any two tiles, in any direction (does not close)
    let f = foot(match &a[1][..] { "A" => [0, 3, 5, 8], "B" => [0, 3, 5, 9], _ => [0, 3, 6, 9] }, 11);
    let mut tests = vec![Test::Is(Inert), Test::Is(Hub), Test::Is(Cross), Test::Is(Gate), Test::Gates, Test::Sorts, Test::Unls, Test::Is(End), Test::Links, Test::Spans, Test::Belts, Test::Is(Tray), Test::Loads, Test::Tracks];
    for r in 0..4 { tests.push(Test::Points(r)) } for i in 0..3 { tests.push(Test::Passes(i)); tests.push(Test::Lets(i)) } for r in 0..4 { tests.push(Test::Is(Arm(r))); tests.push(Test::Is(Load(r))); tests.push(Test::Aims(r)) } for k in 0..6 { tests.push(Test::To(k)) } tests.push(Test::Is(Unl(7)));
    let e = Env::new(f, tests); let _ = &e.tests;
    let mut st = St { c: [0; 6], p: [[15; 4]; 6] };
    for j in 0..6 { st.c[j] = ((1u64 << e.f.opt[j].len()) - 1); for d in 0..4 { if e.f.side[j][d] != S::Out { st.p[j][d] = 1 } } }
    let ons: Vec<u8> = match &a[1][..] { "A" => vec![3, 12], "B" => vec![3], _ => vec![3, 48] };
    let mut total = [0u64; 7]; let mut sides = vec![]; let mut trees = vec![]; let mut boxes: Vec<Vec<usize>> = vec![];
    for &on in &ons {
        let mut l = vec![]; let t = e.solve(st, on, &mut l); let mut n = [0; 7]; count(&t, &mut n);
        let class = |c: u64, j: usize| e.kinds(j, c).iter().fold(0u8, |m, k| m | match k { Link(t, _) => if *t as usize / 2 == j / 2 { 16 } else { 1 }, End => 2, Unl(7) => 4, _ => 8 });
        let mut g: Vec<((u8, u8), St)> = vec![]; let js: Vec<usize> = (0..6).filter(|j| on >> j & 1 == 1).collect();
        println!("tiles {on}: {n:?}, {} left over; {:?}", l.len(), t0.elapsed());
        let mut nums = vec![];
        for s in l { let c = (class(s.c[js[0]], js[0]), class(s.c[js[1]], js[1]));
            nums.push(g.iter().position(|x| x.0 == c).unwrap_or(g.len()));
            if let Some(x) = g.iter_mut().find(|x| x.0 == c) { for j in 0..6 { x.1.c[j] |= s.c[j]; for d in 0..4 { x.1.p[j][d] |= s.p[j][d] } } } else { g.push((c, s)) } }
        for x in &g { println!("    {:?} {}", x.0, e.show(&x.1, on)) }
        for i in 0..7 { total[i] += n[i] } sides.push((on, g)); trees.push((st, t)); boxes.push(nums);
    }
    let mut starts: Vec<St> = sides[0].1.iter().map(|x| x.1).collect();
    if sides.len() == 2 { let on = sides[1].0; starts = starts.iter().flat_map(|x| sides[1].1.iter().map(move |y| { let mut s = *x; for j in 0..6 { if on >> j & 1 == 1 { s.c[j] = y.1.c[j]; s.p[j] = y.1.p[j] } } s })).collect() }
    let next = AtomicU64::new(0); let res = Mutex::new(vec![None; starts.len()]);
    std::thread::scope(|sc| { for _ in 0..4 { sc.spawn(|| loop { let i = next.fetch_add(1, Relaxed) as usize; if i >= starts.len() { break } let t = e.solve(starts[i], 63, &mut vec![]); res.lock().unwrap()[i] = Some(t); }); } });
    let mut n = [0; 7]; for (i, t) in res.into_inner().unwrap().into_iter().enumerate() { let t = t.unwrap(); count(&t, &mut n); trees.push((starts[i], t)) }
    for i in 0..7 { total[i] += n[i] }
    COUNT.store(true, Relaxed); let k: Vec<u64> = trees.iter().map(|(s, t)| e.work(t, s)).collect();
    println!("both: {n:?} of {} starts; in all {total:?} (trail, unfed, stuck, tap, left, cuts, dark), {} tests {:?}; {:?}", starts.len(), k.iter().sum::<u64>(), &k[..ons.len()], t0.elapsed());
    if let Some(dir) = a.get(2) {
        // FOOT, FULL, one TREE a line with the number of its start; BOX: the boxes of each stage
        let lamps: Vec<String> = (0..4).map(|q| format!("[{}]", (0..6).filter(|&j| e.reach(j, q)).map(|j| format!("{j}n")).collect::<Vec<_>>().join(", "))).collect();
        let mut o = format!("LAMPS\n[{}]\nFOOT\n{}\nFULL\n{}\n", lamps.join(", "), e.b_foot(), e.b_mask(&st));
        for (n, (on, g)) in sides.iter().enumerate() { let mut t = String::new(); e.b_tree(&trees[n].1, &mut boxes[n].iter().copied(), &mut t); o += &format!("STAGE {n} {on}\n{t}\n"); for x in g { o += &format!("BOX\n{}\n", e.b_mask(&x.1)) } }
        for (s, t) in &trees[ons.len()..] { let mut x = String::new(); e.b_tree(t, &mut std::iter::empty(), &mut x); o += &format!("START\n{}\nTREE\n{x}\n", e.b_mask(s)) }
        std::fs::write(dir, o).unwrap();
    }
}
