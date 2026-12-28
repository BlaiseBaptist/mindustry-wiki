//! shared-blocks SKELETONS [--sim] : every choice of blocks on the skeletons of skeletons.py.
//!
//! For each skeleton: every block and setting for the P tiles (and U's item, S and E as bridge or
//! phase conveyor), and every use of the free sides (nothing, coal, sand, out). `flood` follows
//! items through the actual blocks, over-approximated; a choice is dropped only if coal or sand can't
//! get to some smelter, or some smelter's silicon can't get to an outlet. --sim runs the rest, in 16 orders of the tiles, at the full
//! supply rule P11 lets the outside offer: 1.5 (k - 1) silicon/s or less there refutes the
//! print for every request that needs k smelters. RUNS marks what is above.
use sim2::{print::{cycle, Inlet, Outlet, Print}, *};
use std::{collections::BTreeMap, sync::{atomic::*, Mutex}};

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum T { Empty, Belt(Block, usize), Junction, Sorter(u8, bool), Router, Gate(bool), Unl(u8), Span(bool, usize) }
use T::*;
const NONE: usize = 99;

struct Foot { ovens: Vec<(i32, i32)>, node: (i32, i32), mov: Vec<(i32, i32)>, side: Vec<[Side; 4]> }
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Side { Out, Oven(usize), Mover(usize), Node }
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Use { Nothing, In(u8), Exit }

impl Foot {
    fn new(w: i32, h: i32, ovens: Vec<(i32, i32)>, node: (i32, i32), mov: Vec<(i32, i32)>) -> Foot {
        let at = |x: i32, y: i32| {
            if x < 0 || y < 0 || x >= w || y >= h { return Side::Out; }
            if let Some(i) = mov.iter().position(|&m| m == (x, y)) { return Side::Mover(i); }
            if let Some(i) = ovens.iter().position(|&(a, b)| (a..a + 2).contains(&x) && (b..b + 2).contains(&y)) { return Side::Oven(i); }
            Side::Node
        };
        let side = mov.iter().map(|&(x, y)| [0, 1, 2, 3].map(|d| at(x + D4[d].0, y + D4[d].1))).collect();
        Foot { ovens, node, mov, side }
    }
    fn toward(&self, a: usize, b: usize) -> usize {
        let (p, q) = (self.mov[a], self.mov[b]);
        if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 }
    }
}

type Uses = Vec<[Use; 4]>;
struct Flood<'a> { f: &'a Foot, t: &'a [T], u: &'a Uses, item: u8, seen: [u32; 8], ovens: u32, out: bool, todo: Vec<(usize, usize, usize)> }
impl Flood<'_> {
    /// The item moves in direction d into mover j, after n sorters or gates in this call.
    fn enter(&mut self, j: usize, d: usize, n: usize, belt: bool) {
        let back = (d + 2) % 4;
        let ok = match self.t[j] {
            Empty | Unl(_) | Span(_, NONE) => false,
            Belt(Block::Armored, r) => r != back && (belt || r == d),
            Belt(_, r) => r != back,
            Span(_, to) => self.f.toward(j, to) != back,
            Sorter(..) | Gate(_) => n < 2,
            _ => true,
        };
        if ok { self.put(j, d, n) }
    }
    fn put(&mut self, j: usize, d: usize, n: usize) {
        let (d, n) = match self.t[j] { Sorter(..) | Gate(_) => (d, n), Junction => (d, 0), _ => (0, 0) };
        let bit = 1 << (d * 3 + n);
        if self.seen[j] & bit == 0 { self.seen[j] |= bit; self.todo.push((j, d, n)); }
    }
    fn give(&mut self, j: usize, d: usize, n: usize) {
        match self.f.side[j][d] {
            Side::Out => if self.u[j][d] == Use::Exit { self.out = true },
            Side::Oven(q) => if self.item != SILICON && self.ovens >> q & 1 == 0 {
                self.ovens |= 1 << q;
                self.lift(q);
            },
            Side::Mover(m) => self.enter(m, d, n, matches!(self.t[j], Belt(b, _) if b != Block::Plastanium)),
            Side::Node => {}
        }
    }
    /// Unloaders beside smelter q take the item.
    fn lift(&mut self, q: usize) {
        for j in 0..self.t.len() {
            if self.f.side[j].contains(&Side::Oven(q)) && matches!(self.t[j], Unl(i) if i == OTHER || i == self.item) { self.put(j, 0, 0) }
        }
    }
    fn run(&mut self) {
        while let Some((j, d, n)) = self.todo.pop() {
            match self.t[j] {
                Empty => {}
                Belt(Block::Plastanium, r) => for e in 0..4 {
                    if e != (r + 2) % 4 { self.give(j, e, 0) }
                    if let Side::Mover(m) = self.f.side[j][e] { if matches!(self.t[m], Unl(i) if i == OTHER || i == self.item) { self.put(m, 0, 0) } }
                },
                Belt(_, r) => self.give(j, r, 0),
                Junction => self.give(j, d, 0),
                Sorter(i, inv) => if (i == self.item) != inv { self.give(j, d, n + 1) } else { self.give(j, (d + 1) % 4, n + 1); self.give(j, (d + 3) % 4, n + 1) },
                Gate(_) => for e in [0, 1, 3] { self.give(j, (d + e) % 4, n + 1) },
                Span(_, to) if to != NONE => self.put(to, 0, 0),
                Router | Unl(_) | Span(..) => for e in 0..4 { self.give(j, e, 0) },
            }
        }
    }
}
fn flood<'a>(f: &'a Foot, t: &'a [T], u: &'a Uses, item: u8) -> Flood<'a> { Flood { f, t, u, item, seen: [0; 8], ovens: 0, out: false, todo: vec![] } }

fn fed(f: &Foot, t: &[T], u: &Uses, item: u8) -> bool {
    let mut l = flood(f, t, u, item);
    for j in 0..t.len() { for d in 0..4 { if u[j][d] == Use::In(item) {
        if let Span(_, NONE) = t[j] { l.put(j, 0, 0) } else { l.enter(j, (d + 2) % 4, 0, true) }
    } } }
    l.run();
    l.ovens.count_ones() as usize == f.ovens.len()
}
fn drained(f: &Foot, t: &[T], u: &Uses) -> bool {
    (0..f.ovens.len()).all(|q| {
        let mut l = flood(f, t, u, SILICON);
        for j in 0..t.len() { for d in 0..4 { if f.side[j][d] == Side::Oven(q) { l.enter(j, (d + 2) % 4, 0, false) } } }
        l.lift(q);
        l.run();
        l.out
    })
}

/// Items a second an inlet of this block may take (Blocks.carries).
fn carry(t: T) -> f64 {
    match t { Span(true, _) => 30.0, Belt(Block::Conveyor, _) => 4.0, _ => 11.0 }
}

fn plain() -> Vec<T> {
    let mut v = vec![Empty, Junction, Router, Gate(false), Gate(true)];
    for b in [Block::Conveyor, Block::Titanium, Block::Armored, Block::Plastanium] { for r in 0..4 { v.push(Belt(b, r)) } }
    for i in 0..4 { for inv in [false, true] { v.push(Sorter(i, inv)) } }
    v
}

fn print_of(f: &Foot, t: &[T], u: &Uses, rots: usize) -> Print {
    let mut p = Print { want: 1.5 * f.ovens.len() as f64, nodes: vec![f.node], ..Print::default() };
    for &(x, y) in &f.ovens { p.tiles.push(Place::new(Block::Smelter, x, y, 0)); }
    let mut r = rots;
    for (j, &(x, y)) in f.mov.iter().enumerate() {
        let some = |i: u8| if i == OTHER { None } else { Some(i) };
        let mut turn = || { let a = r % 4; r /= 4; a };
        let mut b = match t[j] {
            Empty => continue,
            Belt(b, r) => Place::new(b, x, y, r),
            Junction => Place::new(Block::Junction, x, y, 0),
            Router => Place::new(Block::Router, x, y, 0),
            Sorter(i, inv) => { let mut b = Place::new(if inv { Block::InvertedSorter } else { Block::Sorter }, x, y, turn()); b.item = some(i); b }
            Gate(under) => Place::new(if under { Block::Underflow } else { Block::Overflow }, x, y, turn()),
            Unl(i) => { let mut b = Place::new(Block::Unloader, x, y, 0); b.item = some(i); b }
            Span(ph, _) => Place::new(if ph { Block::Phase } else { Block::Bridge }, x, y, 0),
        };
        if let Span(_, to) = t[j] { if to != NONE { b.to = Some(f.mov[to]); } }
        p.tiles.push(b);
    }
    let mut n = Place::new(Block::Node, f.node.0, f.node.1, 0);
    n.links = Some(p.tiles.iter().filter(|t| matches!(t.block, Block::Smelter | Block::Phase)).map(|t| (t.x, t.y)).collect());
    p.tiles.push(n);
    for j in 0..t.len() { for d in 0..4 {
        let (x, y) = f.mov[j];
        match u[j][d] {
            Use::Nothing => {}
            Use::Exit => p.outlets.push(Outlet { x, y, side: d }),
            Use::In(item) => {
                let rate = carry(t[j]);
                if let Span(false, NONE) = t[j] {
                    // An outside bridge two tiles away, as in Blocks.led.
                    let (a, b) = (x + 2 * D4[d].0, y + 2 * D4[d].1);
                    let mut o = Place::new(Block::Bridge, a, b, (d + 2) % 4);
                    o.to = Some((x, y));
                    p.outside.push(o);
                    p.inlets.push(Inlet { item, x: a, y: b, from: d, rate });
                } else { p.inlets.push(Inlet { item, x, y, from: d, rate }) }
            }
        }
    } }
    p
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let sim = args.iter().any(|a| a == "--sim");
    let text = std::fs::read_to_string(&args[0]).unwrap();
    let lines: Vec<&str> = text.lines().collect();
    let next = AtomicUsize::new(0);
    let out = Mutex::new(());
    std::thread::scope(|s| for _ in 0..4 { s.spawn(|| loop {
        let i = next.fetch_add(1, Ordering::Relaxed);
        if i >= lines.len() { break }
        let part: Vec<&str> = lines[i].split(';').collect();
        let nums = |s: &str| s.split_whitespace().map(|n| n.parse::<i32>().unwrap()).collect::<Vec<_>>();
        let pairs = |s: &str| nums(s).chunks(2).map(|c| (c[0], c[1])).collect::<Vec<_>>();
        let wh = nums(part[0]);
        let f = Foot::new(wh[0], wh[1], pairs(part[1]), pairs(part[2])[0], pairs(part[3]));
        let to = nums(part[5]);
        let r = skeleton(&f, part[4], &to, sim);
        let _g = out.lock().unwrap();
        println!("{} node {:?} {} {:?}: {} choices, {} pass the flood{}", i, f.node, part[4], to, r.0, r.1, if sim { format!(", best {:?}", r.2) } else { String::new() });
        for x in r.3.iter().take(6) { println!("     {x}"); }
    }); });
}

/// "leaks" as soon as coal or sand has left; else the silicon a second of the repeating state; for a
/// run that finds none, what 400,000 ticks made, marked ~.
fn verdict(p: &Print, o: &Options, least: f64) -> String {
    let mut w = p.world(o).unwrap();
    for _ in 0..20_000 {
        w.tick();
        if w.delivered(SAND) + w.delivered(COAL) > 0 { return "leaks".into(); }
    }
    let told = |r: f64, mark: &str| format!("{}{mark}{:.1}", if r > least { ">" } else { "" }, (r * 10.0).ceil() / 10.0);
    match cycle(w, 200_000) {
        Ok(c) if c.foreign => "leaks".into(),
        Ok(c) => told(c.silicon as f64 * 60.0 / c.ticks as f64, ""),
        Err(_) => {
            let mut w = p.world(o).unwrap();
            for _ in 0..400_000 { w.tick(); }
            if w.delivered(SAND) + w.delivered(COAL) > 0 { "leaks".into() } else { told(w.delivered(SILICON) as f64 * 60.0 / 400_000.0, "~") }
        }
    }
}

fn skeleton(f: &Foot, kinds: &str, to: &[i32], sim: bool) -> (u64, u64, BTreeMap<String, u64>, Vec<String>) {
    let n = f.mov.len();
    let options: Vec<Vec<T>> = kinds.chars().enumerate().map(|(i, c)| match c {
        'P' => plain(),
        'U' => (0..4).map(Unl).collect(),
        _ => vec![Span(false, to[i] as usize), Span(true, to[i] as usize)],
    }).collect();
    let free: Vec<(usize, usize)> = (0..n).flat_map(|j| (0..4).map(move |d| (j, d))).filter(|&(j, d)| f.side[j][d] == Side::Out).collect();
    let (mut all, mut pass) = (0, 0);
    // A request that needs k smelters asks for more than this.
    let least = 1.5 * (f.ovens.len() - 1) as f64;
    let (mut best, mut shown) = (BTreeMap::new(), vec![]);
    let total: usize = options.iter().map(|o| o.len()).product();
    'types: for mut c in 0..total {
        let t: Vec<T> = options.iter().map(|o| { let x = o[c % o.len()]; c /= o.len(); x }).collect();
        // Only equal kinds of bridge link, and a bridge reaches 4 tiles.
        for j in 0..n { if let Span(ph, m) = t[j] { if m != NONE {
            let Span(q, _) = t[m] else { continue 'types };
            let len = (f.mov[j].0 - f.mov[m].0).abs() + (f.mov[j].1 - f.mov[m].1).abs();
            if q != ph || !ph && len > 4 { continue 'types }
        } } }
        'uses: for mut a in 0..4usize.pow(free.len() as u32) {
            let mut u: Uses = vec![[Use::Nothing; 4]; n];
            let mut ins = [0, 0];
            for &(j, d) in &free {
                let x = [Use::Nothing, Use::In(SAND), Use::In(COAL), Use::Exit][a % 4]; a /= 4;
                u[j][d] = x;
                let ok = match (x, t[j]) {
                    (Use::Nothing, _) => true,
                    (_, Empty) => false,
                    // The inlet's block must carry what k smelters need at least.
                    (Use::In(_), Unl(_)) => false,
                    (Use::In(i), b) if carry(b) <= least * if i == SAND { 2.0 } else { 1.0 } => false,
                    (Use::In(_), Belt(_, r)) => r != d,
                    (Use::In(_), Span(_, m)) if m != NONE => f.toward(j, m) != d,
                    (Use::Exit, Belt(b, r)) if b != Block::Plastanium => r == d,
                    (Use::Exit, Span(_, m)) => m == NONE,
                    _ => true,
                };
                if !ok { continue 'uses }
                if let Use::In(i) = x { ins[i as usize] += 1; }
            }
            if ins != [1, 1] { continue }
            all += 1;
            if !fed(f, &t, &u, SAND) || !fed(f, &t, &u, COAL) || !drained(f, &t, &u) { continue }
            pass += 1;
            if shown.len() < 6 { shown.push(format!("{t:?} {:?}", free.iter().map(|&(j, d)| (j, d, u[j][d])).filter(|x| x.2 != Use::Nothing).collect::<Vec<_>>())); }
            if sim {
                let turns = t.iter().filter(|x| matches!(x, Sorter(..) | Gate(_))).count();
                for rots in 0..4usize.pow(turns as u32) {
                    let p = print_of(f, &t, &u, rots);
                    let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, ..Options::default() };
                    let orders = [Neighbors::Placed, Neighbors::Reversed].into_iter().chain((1..=14).map(Neighbors::Shuffled));
                    for order in orders {
                        let what = verdict(&p.reordered(order), &o, least);
                        if what.starts_with('>') { println!("RUNS {what}: {}", p.json()); }
                        *best.entry(what).or_insert(0) += 1;
                    }
                }
            }
        }
    }
    (all, pass, best, shown)
}
