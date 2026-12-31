//! Looks for small prints of a chain: raw items in, k final crafters (2x2), p pulverizers (1x1) that make their sand.
//! usage: find CHAIN k p W H rate seconds seed [max-found] [options]     CHAIN: silicon | metaglass | pyratite
//! Annealing over whole layouts. The cost counts what an item can reach by the blocks' own rules (BLOCKS.md):
//! crafters without an ingredient, products with no way out, and items that get where they block. A layout of
//! cost 0 is only a candidate: Try.java runs it in the game. rate: finals a second asked of the print.
use std::collections::HashSet;
use std::time::Instant;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
enum B { Empty, Fin(u8), Part, Mill, Node, Belt(u8), Arm(u8), Over, Under, Sort(u8), Inv(u8), Router, Junction }
use B::*;
const DX: [i32; 4] = [1, 0, -1, 0];
const DY: [i32; 4] = [0, 1, 0, -1];

struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; self.0 }
    fn below(&mut self, n: usize) -> usize { ((self.next() >> 11) % n as u64) as usize }
    fn unit(&mut self) -> f64 { (self.next() >> 11) as f64 / (1u64 << 53) as f64 }
}

struct Chain { name: &'static str, block: &'static str, out: &'static str, items: Vec<&'static str>, use_: Vec<f64> }
// items[0] = scrap, items[1] = sand, items[2..n-1] other raws, the last is the product.
fn chain(name: &str) -> Chain {
    match name {
        "silicon" => Chain { name: "silicon", block: "silicon-smelter", out: "silicon", items: vec!["scrap", "sand", "coal", "silicon"], use_: vec![0., 2., 1.] },
        "metaglass" => Chain { name: "metaglass", block: "kiln", out: "metaglass", items: vec!["scrap", "sand", "lead", "metaglass"], use_: vec![0., 1., 1.] },
        "pyratite" => Chain { name: "pyratite", block: "pyratite-mixer", out: "pyratite", items: vec!["scrap", "sand", "coal", "lead", "pyratite"], use_: vec![0., 2., 1., 2.] },
        _ => panic!("unknown chain"),
    }
}

#[derive(Clone)]
struct Lay { w: i32, h: i32, c: Vec<B>, ins: Vec<(i32, i32, u8)>, outs: Vec<(i32, i32, u8)> } // ins by raw item: cell, direction of travel

struct Ctx { n: usize, k: usize, p: usize, needs: u32, raws: Vec<usize>, gates: bool, plain: bool }

impl Lay {
    fn at(&self, x: i32, y: i32) -> Option<B> { if x < 0 || y < 0 || x >= self.w || y >= self.h { None } else { Some(self.c[(y * self.w + x) as usize]) } }
    fn accepts(&self, cx: &Ctx, x: i32, y: i32, d: u8, it: usize, belt: bool, deep: u8) -> bool {
        // would the block at x, y take item `it` that moves in direction d? belt: it comes from a conveyor.
        let Some(b) = self.at(x, y) else { return self.outs.iter().any(|&(ox, oy, od)| od == d && ox + DX[od as usize] == x && oy + DY[od as usize] == y) };
        match b {
            Empty | Part | Node => { if b == Part { self.fin(x, y).is_some() && cx.needs >> it & 1 == 1 } else { false } }
            Fin(_) => cx.needs >> it & 1 == 1,
            Mill => it == 0,
            Belt(r) => d != (r + 2) % 4,
            Arm(r) => d == r || belt && d != (r + 2) % 4,
            Router | Junction => if b == Router { true } else { self.accepts(cx, x + DX[d as usize], y + DY[d as usize], d, it, false, deep) },
            _ => deep < 2 && self.gate_ways(b, d, it).iter().any(|&e| e < 4 && self.accepts(cx, x + DX[e as usize], y + DY[e as usize], e, it, false, deep + 1)),
        }
    }
    fn gate_ways(&self, b: B, d: u8, it: usize) -> [u8; 3] {
        let (l, r) = ((d + 1) % 4, (d + 3) % 4);
        match b {
            Over | Under => [d, l, r],
            Sort(s) => if s as usize == it { [d, 9, 9] } else { [l, r, 9] },
            Inv(s) => if s as usize != it { [d, 9, 9] } else { [l, r, 9] },
            _ => [9, 9, 9],
        }
    }
    fn fin(&self, x: i32, y: i32) -> Option<usize> { // number of the final crafter that covers a cell
        for (dx, dy) in [(0, 0), (-1, 0), (0, -1), (-1, -1)] { if let Some(Fin(i)) = self.at(x + dx, y + dy) { return Some(i as usize); } }
        None
    }
    fn cost(&self, cx: &Ctx) -> i32 {
        let n = self.c.len();
        let mut seen = vec![0u32; n * 4 * 2]; // per cell, direction, from a belt?: items that got in
        let mut stack: Vec<(i32, i32, u8, usize, bool, u8)> = Vec::with_capacity(64);
        let mut bad = 0;
        let (mut got, mut mill_on) = ([0u32; 16], vec![false; n]);
        let mut fin_on = [false; 16];
        for (i, &(x, y, d)) in self.ins.iter().enumerate() {
            let it = cx.raws[i];
            if self.accepts(cx, x, y, d, it, true, 0) { stack.push((x, y, d, it, true, 0)); } else { bad += 4; }
        }
        let mut sold = 0u32; let mut gave = [false; 64];
        let mut mill_gives = vec![false; n]; let mut fin_gives = [false; 16];
        // push tries to hand an item on; true if it is taken
        while let Some((x, y, d, it, belt, deep)) = stack.pop() {
            let Some(b) = self.at(x, y) else { sold |= 1 << it; continue };
            let i = (y * self.w + x) as usize;
            let bit = &mut seen[(i * 4 + d as usize) * 2 + belt as usize];
            if *bit >> it & 1 == 1 { continue; } *bit |= 1 << it;
            let mut hand = |x: i32, y: i32, e: u8, it: usize, belt: bool, deep: u8| -> bool {
                let (nx, ny) = (x + DX[e as usize], y + DY[e as usize]);
                if self.accepts(cx, nx, ny, e, it, belt, deep) { stack.push((nx, ny, e, it, belt, deep)); true } else { false }
            };
            match b {
                Mill => if !mill_on[i] { mill_on[i] = true; for e in 0..4 { if hand(x, y, e, 1, false, 0) { mill_gives[i] = true; } } },
                Fin(_) | Part => {
                    let f = self.fin(x, y).unwrap(); got[f] |= 1 << it;
                    if got[f] == cx.needs && !fin_on[f] {
                        fin_on[f] = true;
                        let (fx, fy) = self.origin(f);
                        for (px, py, e) in [(fx + 1, fy, 0u8), (fx + 1, fy + 1, 0), (fx, fy + 1, 1), (fx + 1, fy + 1, 1), (fx, fy, 2), (fx, fy + 1, 2), (fx, fy, 3), (fx + 1, fy, 3)] {
                            if hand(px, py, e, cx.n - 1, false, 0) { fin_gives[f] = true; }
                        }
                    }
                }
                Belt(r) | Arm(r) => if !hand(x, y, r, it, true, 0) { bad += 1; },
                Router => { let mut ok = false; for e in 0..4 { if hand(x, y, e, it, false, 0) && e != (d + 2) % 4 { ok = true; } } if !ok { bad += 1; } }
                Junction => { hand(x, y, d, it, false, 0); }
                _ => for e in self.gate_ways(b, d, it) { if e < 4 { hand(x, y, e, it, false, deep + 1); } },
            }
        }
        let _ = &mut gave;
        for f in 0..cx.k { bad += 3 * (cx.needs & !got[f]).count_ones() as i32; if !fin_gives[f] { bad += 2; } }
        for i in 0..n { if self.c[i] == Mill && !(mill_on[i] && mill_gives[i]) { bad += if mill_on[i] { 2 } else { 3 }; } }
        for it in 0..cx.n - 1 { if sold >> it & 1 == 1 { bad += 3; } }
        // an inlet block holds its own item only
        for (j, &(x, y, _)) in self.ins.iter().enumerate() {
            let i = (y * self.w + x) as usize; let mut all = 0; for d in 0..8 { all |= seen[i * 8 + d]; }
            if matches!(self.c[i], Belt(_) | Arm(_) | Router) { bad += 2 * (all & !(1 << cx.raws[j])).count_ones() as i32; }
        }
        bad
    }
    fn origin(&self, f: usize) -> (i32, i32) { let i = self.c.iter().position(|&b| b == Fin(f as u8)).unwrap() as i32; (i % self.w, i / self.w) }
}

fn transport(r: &mut Rng, cx: &Ctx) -> B {
    let s = r.below(4) as u8;
    match r.below(if cx.plain { 8 } else { 13 }) {
        0 => Empty, 1..=5 => Belt(s), 6 | 7 => Arm(s), 8 | 9 => if cx.gates { Over } else { Belt(s) }, 10 => Sort(r.below(cx.n) as u8), 11 => if cx.gates { Under } else { Inv(r.below(cx.n) as u8) }, _ => match r.below(3) { 0 => Router, 1 => Junction, _ => Inv(r.below(cx.n) as u8) },
    }
}
fn edge(r: &mut Rng, w: i32, h: i32, inward: bool) -> (i32, i32, u8) {
    let i = r.below((2 * (w + h)) as usize) as i32;
    let (x, y, out) = if i < w { (i, 0, 3) } else if i < 2 * w { (i - w, h - 1, 1) } else if i < 2 * w + h { (0, i - 2 * w, 2) } else { (w - 1, i - 2 * w - h, 0) };
    (x, y, if inward { (out + 2) % 4 } else { out })
}
// Two ports may share a block, but not a side of it, and a port is a transport block (the law asks no more).
fn ports_ok(m: &Lay) -> bool {
    let ps: Vec<(i32, i32, u8)> = m.ins.iter().map(|&(x, y, d)| (x, y, (d + 2) % 4)).chain(m.outs.iter().copied()).collect();
    !(0..ps.len()).any(|i| (0..i).any(|j| ps[i] == ps[j])) && ps.iter().all(|&(x, y, _)| matches!(m.at(x, y), Some(Belt(_) | Arm(_) | Over | Under | Sort(_) | Inv(_) | Router | Junction)))
        && m.outs.iter().all(|&(x, y, d)| !matches!(m.at(x, y), Some(Belt(r) | Arm(r)) if r != d))
}
fn free(l: &Lay, x: i32, y: i32) -> bool { !matches!(l.at(x, y), None | Some(Fin(_)) | Some(Part)) }
fn place(l: &mut Lay, f: u8, r: &mut Rng, cx: &Ctx) -> bool {
    for _ in 0..200 {
        let (x, y) = (r.below((l.w - 1) as usize) as i32, r.below((l.h - 1) as usize) as i32);
        if [(0, 0), (1, 0), (0, 1), (1, 1)].iter().all(|&(a, b)| free(l, x + a, y + b)) {
            let mut lost = Vec::new();
            for (a, b) in [(0, 0), (1, 0), (0, 1), (1, 1)] { let i = ((y + b) * l.w + x + a) as usize; if matches!(l.c[i], Mill | Node) { lost.push(l.c[i]); } l.c[i] = if a + b == 0 { Fin(f) } else { Part }; }
            for b in lost { if !drop(l, b, r) { return false; } }
            let _ = cx; return true;
        }
    }
    false
}
fn drop(l: &mut Lay, b: B, r: &mut Rng) -> bool {
    for _ in 0..200 { let i = r.below(l.c.len()); if !matches!(l.c[i], Fin(_) | Part | Mill | Node) { l.c[i] = b; return true; } }
    false
}

fn show(l: &Lay, ch: &Chain, cx: &Ctx, name: &str, rate: f64) -> (String, i32) {
    let per = |i: usize| ch.use_[i] / if ch.name == "pyratite" { 1. } else { 1. } * rate;
    let mut s = format!("design {name}\n"); let mut cost = 0;
    let mut node = (0, 0); let mut links = Vec::new();
    let raw = |i: usize| if i == 0 { per(1) } else { per(i) };
    for y in 0..l.h { for x in 0..l.w {
        let b = l.at(x, y).unwrap();
        let (n, r, c, v) = match b {
            Fin(_) => { links.push((x, y)); (ch.block, 0, "-".to_string(), match ch.block { "kiln" => 120, "pyratite-mixer" => 75, _ => 55 }) }
            Mill => { links.push((x, y)); ("pulverizer", 0, "-".into(), 55) }
            Node => { node = (x, y); continue }
            Belt(r) => if rate_fast(cx, rate) { ("titanium-conveyor", r, "-".into(), 3) } else { ("conveyor", r, "-".into(), 1) },
            Arm(r) => ("armored-conveyor", r, "-".into(), 3), Over => ("overflow-gate", 0, "-".into(), 6), Under => ("underflow-gate", 0, "-".into(), 6),
            Sort(i) => ("sorter", 0, ch.items[i as usize].into(), 4), Inv(i) => ("inverted-sorter", 0, ch.items[i as usize].into(), 4),
            Router => ("router", 0, "-".into(), 3), Junction => ("junction", 0, "-".into(), 3), Empty | Part => continue,
        };
        s += &format!("{n} {x} {y} {r} {c}\n"); cost += v;
    } }
    let ls: Vec<String> = links.iter().map(|(x, y)| format!("{}:{}", x - node.0, y - node.1)).collect();
    s += &format!("power-node {} {} 0 {}\n", node.0, node.1, ls.join(",")); cost += 8;
    for (i, &(x, y, d)) in l.ins.iter().enumerate() { let it = cx.raws[i]; s += &format!("in {} {x} {y} {d} {}\n", ch.items[it], raw(it)); }
    for &(x, y, d) in &l.outs { s += &format!("out {} {x} {y} {d} {}\n", ch.out, rate); }
    s += &format!("grid {} {}\n", node.0, node.1);
    (s, cost)
}
fn rate_fast(_: &Ctx, rate: f64) -> bool { rate > 1.9 }

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let ch = chain(&a[1]);
    let v = |i: usize| a[i].parse::<f64>().unwrap();
    let (k, p, w, h, rate, secs, seed) = (v(2) as usize, v(3) as usize, v(4) as i32, v(5) as i32, v(6), v(7), v(8) as u64);
    let want = a.get(9).map_or(50, |x| x.parse().unwrap());
    let opt = a.get(10).cloned().unwrap_or_default();
    let n = ch.items.len();
    let cx = Ctx { n, k, p, needs: (1..n - 1).map(|i| 1 << i).sum(), raws: (0..n - 1).filter(|&i| i != 1).collect(), gates: !opt.contains("nogate"), plain: opt.contains("plain") };
    let outs: usize = opt.split("outs=").nth(1).map_or(1, |x| x[..1].parse().unwrap());
    let mut r = Rng(seed.wrapping_mul(0x9E3779B97F4A7C15) | 1);
    let start = Instant::now(); let mut found: HashSet<String> = HashSet::new(); let mut runs = 0u64; let mut best = 999;
    'out: while start.elapsed().as_secs_f64() < secs {
        runs += 1;
        let mut l = Lay { w, h, c: vec![Empty; (w * h) as usize], ins: vec![], outs: vec![] };
        for f in 0..k { if !place(&mut l, f as u8, &mut r, &cx) { continue 'out; } }
        for _ in 0..p { if !drop(&mut l, Mill, &mut r) { continue 'out; } }
        if !drop(&mut l, Node, &mut r) { continue; }
        for b in l.c.iter_mut() { if *b == Empty { *b = transport(&mut r, &cx); } }
        let mut tries = 0;
        loop {
            l.ins.clear(); l.outs.clear();
            for _ in &cx.raws { let e = edge(&mut r, w, h, true); l.ins.push(e); }
            for _ in 0..outs { let e = edge(&mut r, w, h, false); l.outs.push(e); }
            if ports_ok(&l) { break; }
            tries += 1; if tries > 300 { continue 'out; }
        }
        let mut c = l.cost(&cx); let steps = 6000 + 300 * w * h; let mut stale = 0;
        for t in 0..steps {
            let temp = 1.6 * (1. - t as f64 / steps as f64) + 0.12;
            let mut m = l.clone();
            match r.below(20) {
                0 => { let f = r.below(k) as u8; let (x, y) = m.origin(f as usize); for (a, b) in [(0, 0), (1, 0), (0, 1), (1, 1)] { m.c[((y + b) * w + x + a) as usize] = transport(&mut r, &cx); } if !place(&mut m, f, &mut r, &cx) { continue; } }
                1..=4 => { let i = r.below(m.c.len()); let j = r.below(m.c.len()); if matches!(m.c[i], Fin(_) | Part) || matches!(m.c[j], Fin(_) | Part) { continue; } m.c.swap(i, j); }
                5..=7 => { let i = r.below(m.ins.len()); m.ins[i] = edge(&mut r, w, h, true); }
                8 | 9 => { let i = r.below(m.outs.len()); m.outs[i] = edge(&mut r, w, h, false); }
                _ => { let i = r.below(m.c.len()); if matches!(m.c[i], Fin(_) | Part | Mill | Node) { continue; } m.c[i] = transport(&mut r, &cx); }
            }
            if !ports_ok(&m) { continue; }
            let e = m.cost(&cx);
            if e <= c || r.unit() < ((c - e) as f64 / temp).exp() { if e == c { stale += 1; } l = m; c = e; }
            if c < best { best = c; }
            if c == 0 { break; }
        }
        let _ = stale;
        if c == 0 {
            // drop what isn't needed
            for i in 0..l.c.len() { if !matches!(l.c[i], Fin(_) | Part | Mill | Node | Empty) { let old = l.c[i]; if l.ins.iter().chain(l.outs.iter()).any(|&(x, y, _)| (y * w + x) as usize == i) { continue; } l.c[i] = Empty; if l.cost(&cx) != 0 { l.c[i] = old; } } }
            let (s, cost) = show(&l, &ch, &cx, &format!("{}-{}-{}x{}-{}-{}-c", ch.name, k, w, h, seed, found.len()), rate);
            let body = s.split_once('\n').unwrap().1.to_string();
            if found.insert(body.clone()) { let first = s.split_once('\n').unwrap().0; print!("{first}{cost}\n{body}"); if found.len() >= want { break; } }
        }
    }
    eprintln!("{} {}x{} k={} p={}: {} runs, {} found, best {}", ch.name, w, h, k, cx.p, runs, found.len(), best);
}
