//! Looks through all prints of a box with one pyratite mixer (P) and one blast mixer (B): coal, lead, sand and spore
//! pods come in, blast compound goes out. usage: chain W H OUTDIR [threads] [only cheaper than]
//! A layout is P, B, a power node and on every other tile nothing or one of: conveyor, sorter or inverted sorter for one
//! of the six items, overflow or underflow gate, junction. First only where items can get by the blocks' rules (BLOCKS.md):
//! each raw item needs a side of the box from which it gets to its mixer, pyratite has to get to B, blast compound out,
//! nothing else out, and no belt may carry two items. What is left runs in sim2: steady, in other orders, with pauses.
use sim2::print::{Inlet, Outlet, Print};
use sim2::*;
use std::collections::BTreeMap;
use std::sync::{atomic::{AtomicU64, AtomicUsize, Ordering::Relaxed}, Mutex};

#[derive(Clone, Copy, PartialEq, Debug)]
enum C { Empty, P, B, Node, Belt(usize), Sort(u8), Inv(u8), Over, Under, Junc }
const DX: [i32; 4] = [1, 0, -1, 0];
const DY: [i32; 4] = [0, 1, 0, -1];
const RAW: [u8; 4] = [COAL, LEAD, SAND, SPORE];
const RATE: [f64; 4] = [0.75, 1.5, 1.5, 0.75];

#[derive(Default, Clone, Copy)]
struct Reach { p: bool, b: bool, out: u64, belts: u64, seen: u128 }

struct Lay { w: i32, h: i32, c: Vec<C> }
impl Lay {
    fn at(&self, x: i32, y: i32) -> Option<usize> { (x >= 0 && y >= 0 && x < self.w && y < self.h).then(|| (y * self.w + x) as usize) }
    /// The item leaves tile x, y in direction d. fast: it comes out of a block that hands on at once.
    fn go(&self, x: i32, y: i32, d: usize, it: u8, fast: bool, r: &mut Reach, deep: u8) {
        let Some(n) = self.at(x + DX[d], y + DY[d]) else { r.out |= 1 << (self.at(x, y).unwrap() * 4 + d); return };
        self.enter(n, d, it, fast, r, deep);
    }
    fn enter(&self, n: usize, d: usize, it: u8, fast: bool, r: &mut Reach, deep: u8) {
        let bit = 1u128 << (n * 8 + d * 2 + fast as usize); if r.seen & bit != 0 { return } r.seen |= bit;
        let (x, y) = (n as i32 % self.w, n as i32 / self.w);
        let turn = |r: &mut Reach| for e in [(d + 1) % 4, (d + 3) % 4] { self.go(x, y, e, it, true, r, deep + 1) };
        match self.c[n] {
            C::Empty | C::Node => {}
            C::P => r.p |= it == COAL || it == LEAD || it == SAND,
            C::B => r.b |= it == PYRATITE || it == SPORE,
            C::Belt(o) => if d != (o + 2) % 4 && r.belts >> n & 1 == 0 { r.belts |= 1 << n; self.go(x, y, o, it, false, r, deep + 1) },
            C::Junc => self.go(x, y, d, it, false, r, deep + 1),
            _ if fast => {}
            C::Sort(s) => if s == it { self.go(x, y, d, it, true, r, deep + 1) } else { turn(r) },
            C::Inv(s) => if s != it { self.go(x, y, d, it, true, r, deep + 1) } else { turn(r) },
            C::Over | C::Under => { self.go(x, y, d, it, true, r, deep + 1); turn(r) }
        }
    }
    fn from(&self, who: C, it: u8) -> Reach {
        let mut r = Reach::default();
        for n in 0..self.c.len() { if self.c[n] == who { let (x, y) = (n as i32 % self.w, n as i32 / self.w);
            for d in 0..4 { if let Some(m) = self.at(x + DX[d], y + DY[d]) { if self.c[m] != who { self.enter(m, d, it, false, &mut r, 0) } } } } }
        r
    }
    /// Ports: sides for the four raw items and the way out, and all of them together must do.
    fn ports(&self, free: &[usize], f: &mut impl FnMut(&[usize; 4], usize)) {
        let py = self.from(C::P, PYRATITE);
        if !py.b { return }
        let bl = self.from(C::B, BLAST);
        let outs = bl.out & !py.out;
        if outs == 0 || py.belts & bl.belts != 0 { return }
        let mut ways: [Vec<(usize, Reach)>; 4] = Default::default();
        for &n in free {
            let (x, y) = (n as i32 % self.w, n as i32 / self.w);
            if matches!(self.c[n], C::Empty | C::Node) { continue }
            for e in 0..4 { if self.at(x + DX[e], y + DY[e]).is_none() { for i in 0..4 {
                let mut r = Reach::default();
                self.enter(n, (e + 2) % 4, RAW[i], false, &mut r, 0);
                if (if i == 3 { r.b } else { r.p }) && r.belts & (py.belts | bl.belts) == 0 { ways[i].push((n * 4 + e, r)) }
            } } }
        }
        if ways.iter().any(|w| w.is_empty()) { return }
        for a in &ways[0] { for b in &ways[1] { if a.0 == b.0 || a.1.belts & b.1.belts != 0 { continue }
            for c in &ways[2] { if c.0 == a.0 || c.0 == b.0 || c.1.belts & (a.1.belts | b.1.belts) != 0 { continue }
                for d in &ways[3] { if [a.0, b.0, c.0].contains(&d.0) || d.1.belts & (a.1.belts | b.1.belts | c.1.belts) != 0 { continue }
                    let dirty = a.1.out | b.1.out | c.1.out | d.1.out;
                    let used = [a.0, b.0, c.0, d.0];
                    let mut o = outs & !dirty; while o != 0 { let s = o.trailing_zeros() as usize; o &= o - 1; if !used.contains(&s) { f(&used, s) } }
        } } } }
    }
    fn print(&self, ins: &[usize; 4], out: usize) -> Print {
        let mut p = Print { want: 0.75, product: vec![BLAST], ..Print::default() };
        let (mut seen_p, mut seen_b, mut links) = (false, false, vec![]);
        for n in 0..self.c.len() { let (x, y) = (n as i32 % self.w, n as i32 / self.w);
            let mut add = |b: Block, rot: usize, item: Option<u8>| { let mut t = Place::new(b, x, y, rot); t.item = item; p.tiles.push(t) };
            match self.c[n] {
                C::P => if !seen_p { seen_p = true; links.push((x, y)); add(Block::parse("pyratite-mixer").unwrap(), 0, None) },
                C::B => if !seen_b { seen_b = true; links.push((x, y)); add(Block::parse("blast-mixer").unwrap(), 0, None) },
                C::Belt(o) => add(Block::parse("conveyor").unwrap(), o, None),
                C::Sort(s) => add(Block::Sorter, 0, Some(s)), C::Inv(s) => add(Block::InvertedSorter, 0, Some(s)),
                C::Over => add(Block::Overflow, 0, None), C::Under => add(Block::Underflow, 0, None), C::Junc => add(Block::Junction, 0, None),
                C::Empty | C::Node => {}
            } }
        let n = self.c.iter().position(|c| *c == C::Node).unwrap() as i32;
        let mut t = Place::new(Block::Node, n % self.w, n / self.w, 0); t.links = Some(links); p.nodes = vec![(t.x, t.y)]; p.tiles.push(t);
        for i in 0..4 { let c = ins[i] as i32 / 4; p.inlets.push(Inlet { item: RAW[i], x: c % self.w, y: c / self.w, from: ins[i] % 4, rate: RATE[i] }) }
        let c = out as i32 / 4; p.outlets.push(Outlet { x: c % self.w, y: c / self.w, side: out % 4 });
        p
    }
}

/// How far a print gets: 0 fails at once, 1 steady as placed, 2 also in other orders, 3 also with lumps and pauses.
fn grade(p: &Print) -> u8 {
    let order = |n: u64| match n { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, n => Neighbors::Shuffled(n) };
    let steady = |n: u64, s: u64| { let o = Options { neighbors: order(n), ..Options::default() }; p.reordered(order(n)).measure(&o, s).map_or(false, |r| r.status == "ok") };
    if !steady(0, 120) { return 0 }
    if !(1..8).all(|n| steady(n, 200)) { return 1 }
    for n in 0..8 {
        let mut o = Options { feed: FeedCount::Pattern, exact_clock: true, neighbors: order(n), ..Options::default() };
        if n > 0 { o.counters = Counters::Random(n) }
        let Ok((site, _)) = p.reordered(order(n)).site(&o) else { return 2 };
        let Ok(w) = World::new(&site, &o) else { return 2 };
        if lumps::search(&w, n).is_some() { return 2 }
    }
    3
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let (w, h): (i32, i32) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    let threads: usize = a.get(4).map_or(2, |t| t.parse().unwrap());
    let mut kinds = vec![C::Empty, C::Over, C::Under, C::Junc];
    kinds.extend((0..4).map(C::Belt));
    for i in [COAL, LEAD, SAND, SPORE, PYRATITE, BLAST] { kinds.push(C::Sort(i)); kinds.push(C::Inv(i)) }
    // Places of P, B and the node, but for mirror images.
    let mut bases = vec![];
    for p in 0..(w * h) { for b in 0..(w * h) { for n in 0..(w * h) {
        let (px, py, bx, by) = (p % w, p / w, b % w, b / w);
        if px + 1 >= w || py + 1 >= h || bx + 1 >= w || by + 1 >= h || (px - bx).abs() < 2 && (py - by).abs() < 2 { continue }
        let mut c = vec![C::Empty; (w * h) as usize];
        for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { c[((py + dy) * w + px + dx) as usize] = C::P; c[((by + dy) * w + bx + dx) as usize] = C::B }
        if c[n as usize] != C::Empty { continue }
        let key = |px: i32, py: i32, bx: i32, by: i32, nx: i32, ny: i32| (px, py, bx, by, nx, ny);
        let (nx, ny) = (n % w, n / w);
        let me = key(px, py, bx, by, nx, ny);
        if key(w - 2 - px, py, w - 2 - bx, by, w - 1 - nx, ny) < me || key(px, h - 2 - py, bx, h - 2 - by, nx, h - 1 - ny) < me || key(w - 2 - px, h - 2 - py, w - 2 - bx, h - 2 - by, w - 1 - nx, h - 1 - ny) < me { continue }
        c[n as usize] = C::Node; bases.push(c);
    } } }
    let free_n = (w * h - 9) as u32; let all = (kinds.len() as u64).pow(free_n);
    // Only what is cheaper than the best so far is run.
    let least = AtomicU64::new(a.get(5).map_or(u64::MAX, |x| x.parse().unwrap()));
    let next = AtomicUsize::new(0); let count: [AtomicU64; 5] = Default::default();
    std::fs::create_dir_all(&a[3]).unwrap();
    let best = Mutex::new(BTreeMap::<(u8, u32), Vec<String>>::new());
    std::thread::scope(|s| { for _ in 0..threads { s.spawn(|| loop {
        let i = next.fetch_add(1, Relaxed); let Some(base) = bases.get(i) else { break };
        let free: Vec<usize> = (0..base.len()).filter(|&n| base[n] == C::Empty).collect();
        let mut l = Lay { w, h, c: base.clone() };
        for code in 0..all {
            let mut k = code; for &n in &free { l.c[n] = kinds[(k % kinds.len() as u64) as usize]; k /= kinds.len() as u64 }
            let mut tried = 0;
            l.ports(&free, &mut |ins, out| { count[4].fetch_add(1, Relaxed); tried += 1; if tried > 6 { return }
                let mut p = l.print(ins, out); if p.cost() as u64 >= least.load(Relaxed) { return } let g = grade(&p); if g == 3 { least.fetch_min(p.cost() as u64, Relaxed); } count[g as usize].fetch_add(1, Relaxed);
                if g >= 2 { let cost = p.cost(); p.name = format!("chain-{w}x{h}-g{g}-{cost}"); let mut b = best.lock().unwrap(); let v = b.entry((g, cost)).or_default(); if v.len() < 12 { v.push(p.json()); std::fs::write(format!("{}/{w}x{h}-g{g}-c{cost}-{}.json", a[3], v.len()), p.json()).unwrap() } } });
        }
        eprintln!("{}/{} by reach {} fails {} steady {} orders {} pauses {}", i + 1, bases.len(), count[4].load(Relaxed), count[0].load(Relaxed), count[1].load(Relaxed), count[2].load(Relaxed), count[3].load(Relaxed));
    }); } });
}
