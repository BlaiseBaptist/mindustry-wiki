//! hunt K W H SECONDS THREADS SEED [ALPHABET]: anneal prints of K smelters in a W x H box
//! over all blocks. Judge: simulated crafts and deliveries, with full and exact supply.
#[path = "../blocks.rs"]
mod blocks;
#[path = "../print.rs"]
mod print;
use blocks::*;
use print::*;
use std::sync::{atomic::*, Arc, Mutex};
use std::time::Instant;

struct Rng(u64);
impl Rng {
    fn n(&mut self, m: usize) -> usize {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        ((self.0 >> 11) % m as u64) as usize
    }
    fn f(&mut self) -> f64 {
        self.n(1 << 30) as f64 / (1u64 << 30) as f64
    }
}

#[derive(Clone)]
struct St {
    w: i32,
    h: i32,
    sm: Vec<(i32, i32)>,
    g: Vec<char>, // free cells' letters; 'S' under a smelter
    to: Vec<Option<(i32, i32)>>,
    ins: Vec<Inlet>,
    outs: Vec<Outlet>,
}
impl St {
    fn i(&self, x: i32, y: i32) -> usize {
        (y * self.w + x) as usize
    }
    fn print(&self) -> Print {
        let mut t: Vec<Tile> = self.sm.iter().map(|&(x, y)| Tile { k: K::Smelter, x, y, rot: 0, to: None }).collect();
        for y in 0..self.h {
            for x in 0..self.w {
                let i = self.i(x, y);
                if self.g[i] != 'S' {
                    if let Some((k, rot)) = kind(self.g[i]) {
                        t.push(Tile { k, x, y, rot, to: self.to[i] });
                    }
                }
            }
        }
        Print::build(self.w, self.h, t, self.ins.clone(), self.outs.clone())
    }
    fn free(&self) -> Vec<usize> {
        (0..self.g.len()).filter(|&i| self.g[i] != 'S').collect()
    }
}

/// Every packing of k smelters in the box (up to `cap`) that could work at all: each smelter
/// touches a free cell, smelters and groups of adjoining free cells hang together (a bridge may
/// join two groups with cells in one row or column at most 12 apart), enough free cells for the
/// node and the ports, those on the edge. Exact (complete) when it returns false.
fn packings(k: usize, w: i32, h: i32, phases: usize, cap: usize, r: Option<&mut Rng>, out: &mut Vec<Vec<(i32, i32)>>) -> bool {
    struct C<'a> { k: usize, w: i32, h: i32, ph: usize, cap: usize, r: Option<&'a mut Rng>, steps: u64, skip: f64 }
    fn go(c: &mut C, a: i32, used: &mut Vec<u8>, left: usize, sm: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) -> bool {
        c.steps += 1;
        if out.len() >= c.cap || c.steps > 300_000_000 || c.r.is_some() && c.steps > 20_000 { return true }
        let (w, h) = (c.w, c.h);
        let mut a = a;
        while a < w * h && used[(a % h * w + a / h) as usize] != 0 { a += 1 }
        if a == w * h {
            if sm.len() == c.k && hangs(sm, used, w, h, c.ph) { out.push(sm.clone()) }
            return false;
        }
        let (x, y) = (a / h, a % h);
        let i = |x: i32, y: i32| (y * w + x) as usize;
        let fits = x + 1 < w && y + 1 < h && used[i(x + 1, y)] == 0 && used[i(x, y + 1)] == 0 && used[i(x + 1, y + 1)] == 0 && sm.len() < c.k;
        let p = c.skip;
        let first = c.r.as_mut().map_or(false, |r| r.f() < p);
        for pass in 0..2 {
            if (pass == 0) != first {
                if fits {
                    for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { used[i(x + dx, y + dy)] = 1 }
                    sm.push((x, y));
                    let m = go(c, a + 1, used, left, sm, out);
                    sm.pop();
                    for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { used[i(x + dx, y + dy)] = 0 }
                    if m { return true }
                }
            } else if left > 0 {
                used[i(x, y)] = 2;
                let m = go(c, a + 1, used, left - 1, sm, out);
                used[i(x, y)] = 0;
                if m { return true }
            }
        }
        false
    }
    let mut r = r;
    let skip = r.as_mut().map_or(0.0, |r| 0.02 + 0.6 * r.f());
    go(&mut C { k, w, h, ph: phases, cap, r, steps: 0, skip }, 0, &mut vec![0; (w * h) as usize], (w * h) as usize - 4 * k, &mut vec![], out)
}
fn hangs(sm: &[(i32, i32)], used: &[u8], w: i32, h: i32, ph: usize) -> bool {
    let n = used.len();
    let mut id: Vec<usize> = (0..n).collect();
    fn root(id: &mut Vec<usize>, mut a: usize) -> usize { while id[a] != a { id[a] = id[id[a]]; a = id[a] } a }
    let i = |x: i32, y: i32| (y * w + x) as usize;
    let mut touched = vec![false; n];
    let mut own = vec![usize::MAX; n];
    for (j, &(x, y)) in sm.iter().enumerate() { for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { let a = i(x + dx, y + dy); own[a] = j; let r = i(x, y); let ra = root(&mut id, a); let rr = root(&mut id, r); id[ra] = rr } }
    let mut edge = 0;
    for y in 0..h { for x in 0..w {
        let a = i(x, y);
        if used[a] == 2 && (x == 0 || y == 0 || x == w - 1 || y == h - 1) { edge += 1 }
        for (u, v) in [(x + 1, y), (x, y + 1)] {
            if u >= w || v >= h { continue }
            let b = i(u, v);
            if used[a] == 2 || used[b] == 2 {
                let (p, q) = (root(&mut id, a), root(&mut id, b));
                id[p] = q;
                for (s, t) in [(a, b), (b, a)] { if own[s] != usize::MAX && used[t] == 2 { touched[own[s]] = true } }
            }
        }
    } }
    if edge < ph.max(3) || sm.len() > 1 && (0..sm.len()).any(|j| !touched[j]) { return false }
    let all = |id: &mut Vec<usize>| { let r = root(id, 0); (0..n).all(|a| root(id, a) == r) };
    if all(&mut id) { return true }
    for a in 0..n { if used[a] == 2 { for b in 0..a { if used[b] == 2 {
        let (x, y, u, v) = (a as i32 % w, a as i32 / w, b as i32 % w, b as i32 / w);
        if (x == u && (y - v).abs() <= 12) || (y == v && (x - u).abs() <= 12) { let (p, q) = (root(&mut id, a), root(&mut id, b)); id[p] = q }
    } } } }
    all(&mut id)
}

fn retarget(s: &mut St, i: usize, r: &mut Rng) {
    s.to[i] = None;
    let c = s.g[i];
    if c != 'P' && c != 'B' {
        return;
    }
    let (x, y) = (i as i32 % s.w, i as i32 / s.w);
    if s.ins.iter().any(|q| (q.x, q.y) == (x, y)) && r.n(3) > 0 {
        return;
    }
    let range = if c == 'P' { 12 } else { 4 };
    let c2: Vec<_> = s.free().into_iter().filter(|&j| {
        let (u, v) = (j as i32 % s.w, j as i32 / s.w);
        j != i && s.g[j] == c && (u == x && (v - y).abs() <= range || v == y && (u - x).abs() <= range) && s.to[j] != Some((x, y))
    }).collect();
    if !c2.is_empty() && r.n(4) > 0 {
        let j = c2[r.n(c2.len())];
        s.to[i] = Some((j as i32 % s.w, j as i32 / s.w));
    }
}

fn edge(s: &St, r: &mut Rng) -> (i32, i32, u8) {
    let side = r.n(4) as u8;
    let (x, y) = match side {
        0 => (s.w - 1, r.n(s.h as usize) as i32),
        1 => (r.n(s.w as usize) as i32, s.h - 1),
        2 => (0, r.n(s.h as usize) as i32),
        _ => (r.n(s.w as usize) as i32, 0),
    };
    (x, y, side)
}
const TAKES: &str = "rlud0123caqijkOGPB><^vRJ";
fn set_inlet(s: &mut St, j: usize, need: f64, r: &mut Rng) {
    for _ in 0..60 {
        let (x, y, side) = edge(s, r);
        let i = s.i(x, y);
        if s.g[i] == 'S' || s.ins.iter().enumerate().any(|(q, a)| q != j && (a.x, a.y) == (x, y)) {
            continue;
        }
        if need > 11.0 {
            s.g[i] = 'P';
            if r.n(3) > 0 { s.to[i] = None }
        } else if !TAKES.contains(s.g[i]) || r.n(2) == 0 {
            s.g[i] = TAKES.chars().nth(r.n(TAKES.len())).unwrap();
            s.to[i] = None;
        }
        s.ins[j].x = x;
        s.ins[j].y = y;
        s.ins[j].from = side;
        s.outs.retain(|o| (o.x, o.y) != (x, y));
        return;
    }
}
fn set_outlet(s: &mut St, r: &mut Rng) {
    if s.outs.len() > 0 && r.n(2) == 0 { let j = r.n(s.outs.len()); s.outs.swap_remove(j); if r.n(2) == 0 { return } }
    for _ in 0..40 {
        let (x, y, side) = edge(s, r);
        let i = s.i(x, y);
        if "caqijkOGPBQRJ".contains(s.g[i]) && !s.ins.iter().any(|a| (a.x, a.y) == (x, y)) && !s.outs.iter().any(|a| (a.x, a.y, a.side) == (x, y, side)) {
            s.outs.push(Outlet { x, y, side });
            return;
        }
    }
}
/// Inlets must sit on something that takes items, phases when the rate asks; outlets on a block.
fn valid(s: &mut St, needs: &[f64]) -> bool {
    for (i, n) in s.ins.iter().zip(needs) {
        let c = s.g[s.i(i.x, i.y)];
        if !(c == 'P' || *n <= 11.0 && TAKES.contains(c) && (*n <= 4.0 || !"><^v".contains(c))) { return false }
    }
    if (0..s.ins.len()).any(|a| (0..a).any(|b| (s.ins[a].x, s.ins[a].y) == (s.ins[b].x, s.ins[b].y))) { return false }
    let (g, w, ins) = (&s.g, s.w, &s.ins);
    s.outs.retain(|o| "caqijkOGPBQRJ".contains(g[(o.y * w + o.x) as usize]) && !ins.iter().any(|i| (i.x, i.y) == (o.x, o.y)));
    // an inlet belt must not point out of the box
    let p = s.print();
    !p.outlets.is_empty() && p.legal_ports()
}

fn score(s: &St, k: usize) -> f64 {
    let p = s.print();
    let pow = (0..k).filter(|&i| p.power[i]).count() as f64;
    let (warm, n) = (1200, 1600);
    let mut worst = f64::MAX;
    for (_, q) in supplies(&p).into_iter().take(4) {
        let opt = sim2::Options { neighbors: sim2::Neighbors::Placed, via: sim2::Via::Direct, ..Default::default() };
        let Ok(mut m) = to_sim2(&p, &q).world(&opt) else { return 0.0 };
        for _ in 0..warm { m.tick() }
        let (a, c) = (m.delivered(SIL), m.crafts());
        for _ in 0..n { m.tick() }
        let ideal = k as f64 * n as f64 / 40.0;
        let mut v = 0.6 * (m.delivered(SIL) - a) as f64 / ideal;
        let done = m.crafts();
        v += 0.2 * (0..k).map(|i| (done[i] - c[i]) as f64).sum::<f64>() / ideal;
        for i in 0..k {
            let st = m.holds(i);
            v += 0.05 / k as f64 * ((st[0] >= 2 || done[i] > 0) as u8 as f64 + (st[1] >= 1 || done[i] > 0) as u8 as f64);
        }
        v += 0.1 * pow / k as f64;
        if m.delivered(SAND) + m.delivered(COAL) > 0 { v *= 0.3 }
        worst = worst.min(v);
        if v < 0.6 { break }
    }
    worst
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let v = |i: usize| a[i].parse::<usize>().unwrap();
    let (k, w, h, secs, th, seed) = (v(0), v(1) as i32, v(2) as i32, v(3), v(4), v(5));
    let alpha: Arc<Vec<char>> = Arc::new(a.get(6).cloned().unwrap_or("NNNUUUCCAAQQcaqijkOG>^<v0123rludPBBRJ.".into()).chars().collect());
    let done = Arc::new(AtomicBool::new(false));
    let best = Arc::new(Mutex::new((0.0f64, String::new())));
    let runs = Arc::new(AtomicU64::new(0));
    let t0 = Instant::now();
    let phases = k.div_ceil(10) + k.div_ceil(20) + 1; // port tiles: inlets and an outlet
    let mut list = vec![];
    let cut = packings(k, w, h, phases, 200_000, None, &mut list);
    if !cut && list.is_empty() {
        println!("# impossible k={k} {w}x{h}={}: no packing hangs together", w * h);
        return;
    }
    let list = Arc::new(list);
    let hs: Vec<_> = (0..th).map(|t| {
        let (done, best, alpha, runs, list) = (done.clone(), best.clone(), alpha.clone(), runs.clone(), list.clone());
        std::thread::spawn(move || {
            let mut r = Rng(0x9E3779B97F4A7C15u64.wrapping_mul((seed * 64 + t + 1) as u64) | 1);
            let mut needs = vec![];
            let mut ins0 = vec![];
            for (it, rate) in [(COAL, 1.5), (SAND, 3.0)] {
                let mut left = rate * k as f64;
                while left > 0.0 {
                    needs.push(left.min(30.0));
                    ins0.push(Inlet { item: it, x: 0, y: 0, from: 2 });
                    left -= 30.0;
                }
            }
            while !done.load(Ordering::Relaxed) && t0.elapsed().as_secs() < secs as u64 {
                let sm = if cut {
                    let mut o = vec![];
                    packings(k, w, h, phases, 1, Some(&mut r), &mut o);
                    let Some(x) = o.pop() else { continue };
                    x
                } else { list[r.n(list.len())].clone() };
                let mut s = St { w, h, sm, g: vec!['.'; (w * h) as usize], to: vec![None; (w * h) as usize], ins: ins0.clone(), outs: vec![] };
                for &(x, y) in &s.sm.clone() {
                    for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                        let i = s.i(x + dx, y + dy);
                        s.g[i] = 'S';
                    }
                }
                let free = s.free();
                for &i in &free {
                    s.g[i] = alpha[r.n(alpha.len())];
                }
                for j in 0..s.ins.len() {
                    s.ins[j].x = -1;
                    set_inlet(&mut s, j, needs[j], &mut r);
                    if s.ins[j].x < 0 { break }
                }
                for _ in 0..3 { set_outlet(&mut s, &mut r) }
                if s.ins.iter().any(|i| i.x < 0) || !valid(&mut s, &needs) { continue }
                let mut cur = score(&s, k);
                let steps = 250 * free.len().max(4);
                let mut top = cur;
                let mut since = 0;
                for n in 0..steps {
                    if n % 64 == 0 && (done.load(Ordering::Relaxed) || t0.elapsed().as_secs() >= secs as u64) { return }
                    let temp = 0.03 * (1.0 - n as f64 / steps as f64) + 0.001;
                    let mut q = s.clone();
                    for _ in 0..1 + r.n(2) {
                        match r.n(11) {
                            10 => set_outlet(&mut q, &mut r),
                            0 | 1 => { let j = r.n(q.ins.len()); set_inlet(&mut q, j, needs[j], &mut r) }
                            2 => { // swap two free cells
                                let (a, b) = (free[r.n(free.len())], free[r.n(free.len())]);
                                q.g.swap(a, b); q.to[a] = None; q.to[b] = None;
                            }
                            3 => { let c: Vec<_> = free.iter().copied().filter(|&i| "PB".contains(q.g[i])).collect(); if !c.is_empty() { let i = c[r.n(c.len())]; retarget(&mut q, i, &mut r) } }
                            _ => { let i = free[r.n(free.len())]; q.g[i] = alpha[r.n(alpha.len())]; retarget(&mut q, i, &mut r) }
                        }
                    }
                    for i in 0..q.g.len() { if let Some((x, y)) = q.to[i] { if q.g[q.i(x, y)] != q.g[i] { q.to[i] = None } } }
                    if !valid(&mut q, &needs) { continue }
                    let v = score(&q, k);
                    runs.fetch_add(1, Ordering::Relaxed);
                    if v >= cur || r.f() < ((v - cur) / temp).exp() { s = q; cur = v; }
                    if cur > top + 1e-9 { top = cur; since = 0 } else { since += 1 }
                    if cur > best.lock().unwrap().0 {
                        let mut b = best.lock().unwrap();
                        if cur > b.0 { *b = (cur, dump(&s)) }
                    }
                    if cur > 0.985 && judge(&s.print(), 12, 40000, true).is_empty() {
                        if !done.swap(true, Ordering::Relaxed) {
                            let p = s.print();
                            println!("# FOUND k={k} {w}x{h}={} cost {} after {:.0}s", w * h, p.cost(), t0.elapsed().as_secs_f64());
                            print!("{}", dump(&s));
                        }
                        return;
                    }
                    if since > steps / 4 { break }
                }
            }
        })
    }).collect();
    for h in hs { h.join().unwrap() }
    if !done.load(Ordering::Relaxed) {
        let b = best.lock().unwrap();
        println!("# none k={k} {w}x{h}={} in {secs}s, {} packings{}, {} runs, best score {:.3}", w * h, list.len(), if cut { "+" } else { " (all)" }, runs.load(Ordering::Relaxed), b.0);
        for l in b.1.lines() { println!("#   {l}") }
    }
}
fn dump(s: &St) -> String {
    let p = s.print();
    let mut o = p.rows().join("\n") + "\n";
    for i in &s.ins { o += &format!("in {} {} {} {}\n", ITEM[i.item as usize], i.x, i.y, SIDE[i.from as usize]) }
    for q in &s.outs { o += &format!("out {} {} {}\n", q.x, q.y, SIDE[q.side as usize]) }
    for t in &p.tiles { if let Some((x, y)) = t.to { o += &format!("to {} {} {x} {y}\n", t.x, t.y) } }
    o
}
