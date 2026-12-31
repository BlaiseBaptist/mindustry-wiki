//! Looks for prints with k pyratite mixers and k blast mixers by annealing: anneal K W H OUTDIR SECONDS SEED [kp]
//! Same blocks and rules as the full search (main.rs). The cost of a layout counts what is missing: a raw item that doesn't
//! get to a mixer, pyratite that gets to no blast mixer, blast compound with no way out, a belt or a lane of a junction with two items (that jams), a wrong item
//! that gets out. Layouts of cost 0 run in sim2 as in main.rs. One inlet for each item, one outlet.
use sim2::print::{Inlet, Outlet, Print};
use sim2::*;
use std::collections::HashSet;
use std::hash::{Hash, Hasher};

#[derive(Clone, Copy, PartialEq, Debug, Hash)]
enum C { Empty, P(u8), B(u8), Node, Belt(u8), Sort(u8), Inv(u8), Over, Under, Junc }
use C::*;
const DX: [i32; 4] = [1, 0, -1, 0];
const DY: [i32; 4] = [0, 1, 0, -1];
const RAW: [u8; 4] = [COAL, LEAD, SAND, SPORE];
const ITEM: [u8; 6] = [COAL, LEAD, SAND, SPORE, PYRATITE, BLAST];
const RATE: [f64; 4] = [0.75, 1.5, 1.5, 0.75];

#[derive(Default, Clone, Copy)]
struct Reach { p: u32, b: u32, out: u128, belts: [u128; 2], seen: [u128; 2] }
#[derive(Clone, Hash, PartialEq)]
struct Lay { w: i32, h: i32, c: Vec<C>, kp: usize, k: usize, ps: Vec<(i32, i32)>, bs: Vec<(i32, i32)>, node: usize, ins: [usize; 4], out: usize }
impl Lay {
    fn at(&self, x: i32, y: i32) -> Option<usize> { (x >= 0 && y >= 0 && x < self.w && y < self.h).then(|| (y * self.w + x) as usize) }
    fn go(&self, x: i32, y: i32, d: usize, it: u8, fast: bool, r: &mut Reach) {
        match self.at(x + DX[d], y + DY[d]) { None => r.out |= 1 << (self.at(x, y).unwrap() * 4 + d), Some(n) => self.enter(n, d, it, fast, r) }
    }
    fn enter(&self, n: usize, d: usize, it: u8, fast: bool, r: &mut Reach) {
        let bit = n * 8 + d * 2 + fast as usize; if r.seen[bit / 128] >> (bit % 128) & 1 == 1 { return } r.seen[bit / 128] |= 1 << (bit % 128);
        let (x, y) = (n as i32 % self.w, n as i32 / self.w);
        let turn = |r: &mut Reach| for e in [(d + 1) % 4, (d + 3) % 4] { self.go(x, y, e, it, true, r) };
        match self.c[n] {
            Empty | Node => {}
            P(i) => if it == COAL || it == LEAD || it == SAND { r.p |= 1 << i },
            B(i) => if it == PYRATITE || it == SPORE { r.b |= 1 << i },
            Belt(o) => if d != (o as usize + 2) % 4 && r.belts[0] >> n & 1 == 0 { r.belts[0] |= 1 << n; self.go(x, y, o as usize, it, false, r) },
            Junc => { r.belts[1] |= 1 << (n * 4 + d); self.go(x, y, d, it, false, r) }
            _ if fast => {}
            Sort(s) => if s == it { self.go(x, y, d, it, true, r) } else { turn(r) },
            Inv(s) => if s != it { self.go(x, y, d, it, true, r) } else { turn(r) },
            Over | Under => { self.go(x, y, d, it, true, r); turn(r) }
        }
    }
    fn from(&self, (x, y): (i32, i32), it: u8, r: &mut Reach) {
        for (cx, cy, d) in [(2, 0, 0), (2, 1, 0), (0, 2, 1), (1, 2, 1), (-1, 0, 2), (-1, 1, 2), (0, -1, 3), (1, -1, 3)] { if let Some(m) = self.at(x + cx, y + cy) { self.enter(m, d, it, false, r) } }
    }
    fn cost(&self) -> i32 {
        let (mut bad, mut belts, all_p, all_b) = (0, [0u128; 2], (1u32 << self.kp) - 1, (1u32 << self.k) - 1);
        let mut out = 0u128;
        let mut mix = |r: &Reach, bad: &mut i32| { for i in 0..2 { *bad += (belts[i] & r.belts[i]).count_ones() as i32 * 2; belts[i] |= r.belts[i] } };
        for i in 0..4 { let mut r = Reach::default(); self.enter(self.ins[i] / 4, (self.ins[i] % 4 + 2) % 4, RAW[i], false, &mut r);
            bad += 2 * if i == 3 { (all_b & !r.b).count_ones() } else { (all_p & !r.p).count_ones() } as i32; mix(&r, &mut bad); out |= r.out }
        let (mut py, mut got) = (Reach::default(), 0);
        for &p in &self.ps { let mut r = Reach::default(); self.from(p, PYRATITE, &mut r); if r.b == 0 { bad += 2 } got |= r.b; for i in 0..2 { py.belts[i] |= r.belts[i] } py.out |= r.out }
        bad += 2 * (all_b & !got).count_ones() as i32; mix(&py, &mut bad); out |= py.out;
        let mut bl = Reach::default();
        for &b in &self.bs { let mut r = Reach::default(); self.from(b, BLAST, &mut r); if r.out >> self.out & 1 == 0 { bad += 2 } for i in 0..2 { bl.belts[i] |= r.belts[i] } }
        mix(&bl, &mut bad);
        bad + (out >> self.out & 1) as i32 * 3
    }
    fn print(&self) -> Print {
        let block = |n: &str| Block::parse(n).unwrap();
        let mut p = Print { want: 0.75 * self.k as f64, product: vec![BLAST], ..Print::default() };
        let mut links = vec![];
        for &(x, y) in &self.ps { p.tiles.push(Place::new(block("pyratite-mixer"), x, y, 0)); links.push((x, y)) }
        for &(x, y) in &self.bs { p.tiles.push(Place::new(block("blast-mixer"), x, y, 0)); links.push((x, y)) }
        for n in 0..self.c.len() { let (x, y) = (n as i32 % self.w, n as i32 / self.w);
            let mut add = |b: Block, rot: usize, item: Option<u8>| { let mut t = Place::new(b, x, y, rot); t.item = item; p.tiles.push(t) };
            match self.c[n] { Belt(o) => add(block("conveyor"), o as usize, None), Sort(s) => add(Block::Sorter, 0, Some(s)), Inv(s) => add(Block::InvertedSorter, 0, Some(s)),
                Over => add(Block::Overflow, 0, None), Under => add(Block::Underflow, 0, None), Junc => add(Block::Junction, 0, None), _ => {} } }
        let n = self.node as i32; let mut t = Place::new(Block::Node, n % self.w, n / self.w, 0); t.links = Some(links); p.nodes = vec![(t.x, t.y)]; p.tiles.push(t);
        for i in 0..4 { let c = self.ins[i] as i32 / 4; p.inlets.push(Inlet { item: RAW[i], x: c % self.w, y: c / self.w, from: self.ins[i] % 4, rate: RATE[i] * self.k as f64 }) }
        let c = self.out as i32 / 4; p.outlets.push(Outlet { x: c % self.w, y: c / self.w, side: self.out % 4 });
        p
    }
}
fn grade(p: &Print) -> u8 {
    let order = |n: u64| match n { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, n => Neighbors::Shuffled(n) };
    let steady = |n: u64, s: u64| { let o = Options { neighbors: order(n), ..Options::default() }; p.reordered(order(n)).measure(&o, s).map_or(false, |r| r.status == "ok") };
    if !steady(0, 100) { return 0 }
    if !(1..12).all(|n| steady(n, 200)) { return 1 }
    for n in 0..10 {
        let mut o = Options { feed: FeedCount::Pattern, exact_clock: true, neighbors: order(n), ..Options::default() };
        if n > 0 { o.counters = Counters::Random(n) }
        let Ok((site, _)) = p.reordered(order(n)).site(&o) else { return 2 };
        let Ok(w) = World::new(&site, &o) else { return 2 };
        if lumps::search(&w, n).is_some() { return 2 }
    }
    3
}
struct Rn(u64);
impl Rn { fn next(&mut self) -> u64 { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; self.0 } fn below(&mut self, n: usize) -> usize { ((self.next() >> 11) % n as u64) as usize } fn unit(&mut self) -> f64 { (self.next() >> 11) as f64 / (1u64 << 53) as f64 } }

fn main() {
    let a: Vec<String> = std::env::args().collect(); let num = |i: usize| a[i].parse::<usize>().unwrap();
    let (k, w, h, secs) = (num(1), num(2) as i32, num(3) as i32, num(5) as u64); let kp = a.get(7).map_or(k, |x| x.parse().unwrap());
    let mut g = Rn(num(6) as u64 * 7919 + 13); for _ in 0..9 { g.next(); }
    let mut kinds = vec![Empty, Over, Under, Junc]; kinds.extend((0..4).map(Belt)); kinds.extend((0..4).map(Belt)); for i in ITEM { kinds.push(Sort(i)); kinds.push(Inv(i)) }
    let sides: Vec<usize> = (0..(w * h) as usize).flat_map(|n| (0..4).map(move |d| (n, d))).filter(|&(n, d)| { let (x, y) = (n as i32 % w + DX[d], n as i32 / w + DY[d]); x < 0 || y < 0 || x >= w || y >= h }).map(|(n, d)| n * 4 + d).collect();
    std::fs::create_dir_all(&a[4]).unwrap();
    let t0 = std::time::Instant::now(); let mut done = HashSet::new(); let mut n = [0u64; 5];
    while t0.elapsed().as_secs() < secs {
        // A start: the mixers and the node at random places, and everything else at random.
        let mut l = Lay { w, h, c: vec![Empty; (w * h) as usize], k, kp, ps: vec![], bs: vec![], node: 0, ins: [0; 4], out: 0 };
        let mut ok = true;
        for i in 0..kp + k { let mut put = false; for _ in 0..60 { let (x, y) = (g.below(w as usize - 1) as i32, g.below(h as usize - 1) as i32);
                let cs: Vec<usize> = [(0, 0), (1, 0), (0, 1), (1, 1)].iter().map(|&(a, b)| l.at(x + a, y + b).unwrap()).collect();
                if cs.iter().all(|&c| l.c[c] == Empty) { let v = if i < kp { l.ps.push((x, y)); P(i as u8) } else { l.bs.push((x, y)); B((i - kp) as u8) }; cs.iter().for_each(|&c| l.c[c] = v); put = true; break } }
            if !put { ok = false; break } }
        if !ok { continue }
        let mut free: Vec<usize> = (0..l.c.len()).filter(|&c| l.c[c] == Empty).collect();
        l.node = free.swap_remove(g.below(free.len())); l.c[l.node] = Node;
        let open: Vec<usize> = sides.iter().copied().filter(|s| free.contains(&(s / 4))).collect(); if open.len() < 5 { continue }
        for &c in &free { l.c[c] = kinds[g.below(kinds.len())] }
        let mut pick: Vec<usize> = open.clone(); for i in 0..5 { let j = i + g.below(pick.len() - i); pick.swap(i, j) } l.ins.copy_from_slice(&pick[..4]); l.out = pick[4];
        let mut cost = l.cost(); let steps = 60_000; let mut temp = 2.0f64;
        for _ in 0..steps {
            temp = (temp * 0.99992).max(0.25);
            let old = (l.ins, l.out, l.node); let mut cell = None;
            match g.below(10) {
                0..=5 => { let c = free[g.below(free.len())]; cell = Some((c, l.c[c])); l.c[c] = kinds[g.below(kinds.len())] }
                6 => { let i = g.below(free.len()); let c = free[i]; let v = l.c[c]; l.c[l.node] = v; l.c[c] = Node; free[i] = l.node; l.node = c;
                    let s = l.cost(); let bad = l.ins.iter().chain([&l.out]).any(|s| s / 4 == c);
                    if bad || s > cost && g.unit() >= ((cost - s) as f64 / temp).exp() { l.c[old.2] = Node; l.c[c] = v; free[i] = c; l.node = old.2 } else { cost = s } continue }
                _ => { let i = g.below(5); let s = open[g.below(open.len())]; if s / 4 == l.node { continue }
                    let mine = if i < 4 { l.ins[i] } else { l.out };
                    if l.out == s { l.out = mine } if let Some(j) = l.ins.iter().position(|&q| q == s) { l.ins[j] = mine } if i < 4 { l.ins[i] = s } else { l.out = s } }
            }
            if l.ins.iter().chain([&l.out]).any(|s| s / 4 == l.node) { (l.ins, l.out, _) = old; if let Some((c, v)) = cell { l.c[c] = v } continue }
            let s = l.cost();
            if s > cost && g.unit() >= ((cost - s) as f64 / temp).exp() { (l.ins, l.out, _) = old; if let Some((c, v)) = cell { l.c[c] = v } } else { cost = s }
            if cost == 0 { let mut hs = std::collections::hash_map::DefaultHasher::new(); l.hash(&mut hs);
                if done.insert(hs.finish()) { n[4] += 1; let mut p = l.print(); let q = grade(&p); n[q as usize] += 1;
                    if q >= 2 { let c = p.cost(); p.name = format!("chain{k}-{w}x{h}"); std::fs::write(format!("{}/{w}x{h}-g{q}-c{c}-{}-{}.json", a[4], a[6], n[q as usize]), p.json()).unwrap() } }
                if t0.elapsed().as_secs() >= secs { break } }
        }
    }
    println!("{k}+{kp} {w}x{h} seed {}: by reach {}, fails {}, steady {}, orders {}, pauses {}", a[6], n[4], n[0], n[1], n[2], n[3]);
}
