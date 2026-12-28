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

/// Slides a smelter one tile; the two vacated tiles take the letters it runs over.
fn slide(s: &mut St, r: &mut Rng) {
    let j = r.n(s.sm.len());
    let d = r.n(4);
    let (x, y) = s.sm[j];
    let (u, v) = (x + DX[d], y + DY[d]);
    if u < 0 || v < 0 || u + 1 >= s.w || v + 1 >= s.h { return }
    let own = |a: i32, b: i32, x: i32, y: i32| a >= x && b >= y && a < x + 2 && b < y + 2;
    let mut fresh = vec![];
    let mut old = vec![];
    for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
        if !own(u + dx, v + dy, x, y) { fresh.push(s.i(u + dx, v + dy)) }
        if !own(x + dx, y + dy, u, v) { old.push(s.i(x + dx, y + dy)) }
    }
    if fresh.iter().any(|&i| s.g[i] == 'S') { return }
    for (&a, &b) in fresh.iter().zip(&old) {
        s.g[b] = s.g[a];
        s.g[a] = 'S';
        s.to[a] = None;
        s.to[b] = None;
        let (w, p) = (s.w, (a as i32 % s.w, a as i32 / s.w));
        let q = (b as i32 % w, b as i32 / w);
        for t in s.to.iter_mut() { if *t == Some(p) { *t = Some(q) } }
        for i in s.ins.iter_mut() { if (i.x, i.y) == p { i.x = q.0; i.y = q.1 } }
        for o in s.outs.iter_mut() { if (o.x, o.y) == p { o.x = q.0; o.y = q.1 } }
    }
    s.sm[j] = (u, v);
}
fn tidy(s: &mut St) {
    let (w, h) = (s.w, s.h);
    for i in 0..s.g.len() {
        if let Some((x, y)) = s.to[i] {
            let (a, b) = (i as i32 % w, i as i32 / w);
            let r = if s.g[i] == 'P' { 12 } else { 4 };
            let same = (a == x && (b - y).abs() <= r) || (b == y && (a - x).abs() <= r);
            if s.g[i] != s.g[s.i(x, y)] || !same || !"PB".contains(s.g[i]) { s.to[i] = None }
        }
    }
    let edge = |x: i32, y: i32, d: u8| { let (u, v) = (x + DX[d as usize], y + DY[d as usize]); u < 0 || v < 0 || u >= w || v >= h };
    for i in s.ins.iter_mut() { if !edge(i.x, i.y, i.from) { if let Some(d) = (0..4).find(|&d| edge(i.x, i.y, d)) { i.from = d } } }
    s.outs.retain(|o| edge(o.x, o.y, o.side));
}
/// SIDES=digits limits the sides ports may face (0 east .. 3 south); COALAT=x,y,side fixes the
/// first coal inlet.
fn sides() -> &'static Vec<u8> {
    static S: std::sync::OnceLock<Vec<u8>> = std::sync::OnceLock::new();
    S.get_or_init(|| std::env::var("SIDES").unwrap_or("0123".into()).bytes().map(|b| b - b'0').collect())
}
fn coal_at() -> Option<(i32, i32, u8)> {
    static S: std::sync::OnceLock<Option<(i32, i32, u8)>> = std::sync::OnceLock::new();
    *S.get_or_init(|| std::env::var("COALAT").ok().map(|v| { let q: Vec<i32> = v.split(',').map(|x| x.parse().unwrap()).collect(); (q[0], q[1], q[2] as u8) }))
}
fn edge(s: &St, r: &mut Rng) -> (i32, i32, u8) {
    let side = sides()[r.n(sides().len())];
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
        let (x, y, side) = if j == 0 { coal_at().unwrap_or(edge(s, r)) } else { edge(s, r) };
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
        && p.outlets.iter().all(|o| sides().contains(&o.side))
        && s.ins.iter().all(|i| sides().contains(&i.from))
        && coal_at().map_or(true, |c| (s.ins[0].x, s.ins[0].y, s.ins[0].from) == c)
}

/// The supplies without those that differ only by what an inlet can't take anyway.
fn distinct(p: &Print) -> Vec<(&'static str, Vec<f64>)> {
    let c = p.caps();
    let mut v: Vec<(&'static str, Vec<f64>)> = vec![];
    for (n, r) in supplies(p).into_iter().take(4) {
        let r: Vec<f64> = r.iter().zip(&c).map(|(a, b)| a.min(*b)).collect();
        if !v.iter().any(|(_, q)| *q == r) { v.push((n, r)) }
    }
    v
}
/// LONG=1: judge by long runs, to polish a print that is nearly right.
fn long() -> bool {
    static S: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *S.get_or_init(|| std::env::var("LONG").is_ok())
}
/// Stops early once the score can't reach `floor`.
fn score(s: &St, k: usize, floor: f64) -> f64 {
    let p = s.print();
    let pow = (0..k).filter(|&i| p.power[i]).count() as f64;
    let (warm, n) = if k > 12 { (3000, 2400) } else { (1200, 1600) };
    let mut worst = f64::MAX;
    for (o, (_, q)) in distinct(&p).into_iter().enumerate() {
        let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
        let Ok(site) = site(&to_sim2(&p, &q), &opt) else { return 0.0 };
        let Ok(all) = sim2::orders::Orders::new(&site, &opt) else { return 0.0 };
        let mut m = all.sample(o as u64);
        for _ in 0..warm { m.tick() }
        let (a, c, idle, fed) = (m.delivered(SIL), m.crafts(), m.idle(), m.fed());
        for _ in 0..n { m.tick() }
        let ideal = k as f64 * n as f64 / 40.0;
        let mut v = 0.6 * (m.delivered(SIL) - a) as f64 / ideal;
        let done = m.crafts();
        v += 0.2 * (0..k).map(|i| (done[i] - c[i]) as f64).sum::<f64>() / ideal;
        for i in 0..k {
            let st = m.holds(i);
            v += 0.05 / k as f64 * ((st[0] >= 2 || done[i] > 0) as u8 as f64 + (st[1] >= 1 || done[i] > 0) as u8 as f64);
        }
        let stood: u64 = m.idle().iter().zip(&idle).map(|(a, b)| a - b).sum();
        v = v.min(1.0) - 0.05 * (stood as f64 / (k as f64 * n as f64)).sqrt();
        // A full inlet that refuses an item loses it for good.
        let caps = p.caps();
        for (i, f) in site.feeds.iter().enumerate() {
            let cap = p.inlets.iter().zip(&caps).filter(|(q, _)| q.item == f.item).map(|(_, c)| *c).fold(0.0, f64::max);
            let ask = q.iter().zip(&p.inlets).filter(|(_, q)| q.item == f.item).map(|(r, _)| *r).fold(0.0, f64::max);
            if ask < cap { continue }
            let n_of = site.feeds.iter().filter(|g| g.item == f.item).count() as f64;
            let want = q.iter().zip(&p.inlets).filter(|(_, q)| q.item == f.item).map(|(r, _)| *r).sum::<f64>() / n_of * n as f64 / 60.0;
            let lost = 1.0 - (m.fed()[i] - fed[i]) as f64 / want - 2.0 / want;
            v -= 0.05 * lost.max(0.0).sqrt();
        }
        v += 0.1 * pow / k as f64;
        if m.delivered(SAND) + m.delivered(COAL) > 0 { v *= 0.3 }
        worst = worst.min(v);
        if v < 0.6 || worst < floor.min(0.9985) { break }
    }
    if worst < 0.9985 { return worst }
    // Closer: ten other orders for longer, graded by standstill and by what full inlets refuse.
    let sets = distinct(&p);
    let of = sets.len();
    let (mut pen, mut slack, mut refused) = (0.0, 0.0, 0.0);
    for j in 0..if long() { 6 } else { 10usize } {
        let q = &sets[j % of].1;
        let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
        let s = site(&to_sim2(&p, q), &opt).unwrap();
        let mut m = sim2::orders::Orders::new(&s, &opt).unwrap().sample(20 + j as u64);
        let (warm, n) = if long() { (40_000, 60_000) } else if k > 12 { (6000, 6000) } else { (2000, 4000) };
        for _ in 0..warm { m.tick() }
        let (idle, fed) = (m.idle(), m.fed().iter().sum::<u64>());
        let mut low = 0;
        for t in 0..n {
            m.tick();
            if t % 7 == 0 { for i in 0..k { let h = m.holds(i); low += (h[0] <= 3) as u64 + (h[1] <= 1) as u64; } }
        }
        slack += (low as f64 * 7.0 / (k as f64 * n as f64)).sqrt() * if long() { 10.0 / 6.0 } else { 1.0 };
        if m.delivered(SAND) + m.delivered(COAL) > 0 { return 0.9 }
        let stood: u64 = m.idle().iter().zip(&idle).map(|(a, b)| a - b).sum();
        pen += (stood as f64 / (k as f64 * n as f64)).sqrt() * 0.5;
        let caps = p.caps();
        if q.iter().zip(&caps).all(|(r, c)| r >= c) {
            let want = q.iter().sum::<f64>() * n as f64 / 60.0;
            let lost = (1.0 - (m.fed().iter().sum::<u64>() - fed + 3) as f64 / want).max(0.0).sqrt();
            pen += 2.0 * lost;
            refused += lost;
        }
        if pen > 2.0 { return 1.0 }
        let top = 1.0 + 0.05 * (1.0 - pen / 2.0) + 0.05 * (1.0 - slack / 10.0) + if refused > 0.0 { 0.0 } else { 0.1 };
        if top < floor { return top }
    }
    // Smelters that come close to running dry (3 sand or 1 coal left) will do so in some order.
    let base = 1.0 + 0.05 * (1.0 - pen / 2.0) + 0.05 * (1.0 - slack / 10.0);
    if refused > 0.0 || pen > 0.3 { return base }
    // Close to right: eight orders for longer, graded by the standstill in the second half.
    let (mut good, mut left) = (0.0, 8.0);
    for o in 0..8usize {
        let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
        let all = sim2::orders::Orders::new(&site(&to_sim2(&p, &sets[o % of].1), &opt).unwrap(), &opt).unwrap();
        let ticks = if long() { 500_000 } else { 200_000 };
        let d = sim2::drift::drift(all.sample(50 + o as u64), 1 << 40, ticks, false);
        let stood = d.idle_after(d.ticks / 2) as f64 / (k as f64 * d.ticks as f64 / 2.0);
        good += if d.leak.is_some() { 0.0 } else if stood == 0.0 { 1.0 } else { (0.9 - 5.0 * stood.sqrt()).max(0.1) };
        left -= 1.0;
        if base + (good + left) / 80.0 < floor { return base + good / 80.0 }
    }
    if good == 8.0 { 1.2 + base } else { base + good / 80.0 }
}

/// A start state from a design file (the format of `prints`), placed at (ox, oy) in the box.
fn seed_state(path: &str, w: i32, h: i32, ox: i32, oy: i32) -> St {
    let text = std::fs::read_to_string(path).unwrap();
    let side = |s: &str| SIDE.iter().position(|q| *q == s).unwrap() as u8;
    let rows: Vec<&str> = text.lines().filter(|l| !l.is_empty() && !l.starts_with('#') && !["in ", "out ", "to "].iter().any(|p| l.starts_with(p))).collect();
    let mut s = St { w, h, sm: vec![], g: vec!['.'; (w * h) as usize], to: vec![None; (w * h) as usize], ins: vec![], outs: vec![] };
    for (r, row) in rows.iter().enumerate() {
        for (x, c) in row.chars().enumerate() {
            let (x, y) = (x as i32 + ox, (rows.len() - 1 - r) as i32 + oy);
            let i = s.i(x, y);
            s.g[i] = if c == 's' { 'S' } else { c };
            if c == 'S' { s.sm.push((x, y)) }
        }
    }
    for l in text.lines() {
        let f: Vec<&str> = l.split_whitespace().collect();
        let n = |i: usize| f[i].parse::<i32>().unwrap();
        match f.first() {
            Some(&"in") => s.ins.push(Inlet { item: (f[1] == "coal") as u8, x: n(2) + ox, y: n(3) + oy, from: side(f[4]) }),
            Some(&"out") => s.outs.push(Outlet { x: n(1) + ox, y: n(2) + oy, side: side(f[3]) }),
            Some(&"to") => { let i = s.i(n(1) + ox, n(2) + oy); s.to[i] = Some((n(3) + ox, n(4) + oy)) }
            _ => {}
        }
    }
    s.ins.sort_by_key(|i| i.item != COAL);
    s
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
    let from = std::env::var("FROM").ok();
    let heat: f64 = std::env::var("HEAT").ok().map_or(if from.is_some() { 0.008 } else { 0.03 }, |h| h.parse().unwrap());
    let phases = k.div_ceil(10) + k.div_ceil(20) + 1; // port tiles: inlets and an outlet
    let mut list = vec![];
    let cut = from.is_some() || packings(k, w, h, phases, if k > 9 { 20_000 } else { 200_000 }, None, &mut list);
    if !cut && list.is_empty() {
        println!("# impossible k={k} {w}x{h}={}: no packing hangs together", w * h);
        return;
    }
    let list = Arc::new(list);
    let hs: Vec<_> = (0..th).map(|t| {
        let from = from.clone();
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
                let sm = if from.is_some() { vec![] } else if cut {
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
                let mut free = s.free();
                for &i in &free {
                    s.g[i] = alpha[r.n(alpha.len())];
                }
                for j in 0..if from.is_some() { 0 } else { s.ins.len() } {
                    s.ins[j].x = -1;
                    set_inlet(&mut s, j, needs[j], &mut r);
                    if s.ins[j].x < 0 { break }
                }
                for _ in 0..if from.is_some() { 0 } else { 3 } { set_outlet(&mut s, &mut r) }
                if from.is_none() && (s.ins.iter().any(|i| i.x < 0) || !valid(&mut s, &needs)) { continue }
                if let Some(f) = &from {
                    let mut f = f.split(',');
                    let path = f.next().unwrap();
                    let (ox, oy) = (f.next().map_or(0, |x| x.parse().unwrap()), f.next().map_or(0, |x| x.parse().unwrap()));
                    s = seed_state(path, w, h, ox, oy);
                    assert!(s.sm.len() == k && s.ins.len() == needs.len(), "seed has {} smelters, {} inlets", s.sm.len(), s.ins.len());
                    free = s.free();
                }
                let mut cur = score(&s, k, 0.0);
                let steps = 250 * free.len() * free.len().max(8) / 8;
                let mut top = cur;
                let mut since = 0;
                for n in 0..if from.is_some() { usize::MAX } else { steps } {
                    if n % 64 == 0 && (done.load(Ordering::Relaxed) || t0.elapsed().as_secs() >= secs as u64) { return }
                    let part = if from.is_some() { t0.elapsed().as_secs_f64() / secs as f64 } else { n as f64 / steps as f64 };
                    let temp = heat * (1.0 - part).max(0.0).powi(2) + 0.0002;
                    let mut q = s.clone();
                    for _ in 0..1 + r.n(2) {
                        match r.n(12) {
                            11 => { slide(&mut q, &mut r); free = q.free() }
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
                    tidy(&mut q);
                    if !valid(&mut q, &needs) { free = s.free(); continue }
                    let floor = cur + temp * r.f().max(1e-12).ln();
                    let v = score(&q, k, floor);
                    runs.fetch_add(1, Ordering::Relaxed);
                    if v >= floor { s = q; cur = v; } else { free = s.free() }
                    if cur > top + 1e-9 { top = cur; since = 0 } else { since += 1 }
                    if cur > best.lock().unwrap().0 {
                        let mut b = best.lock().unwrap();
                        if cur > b.0 { *b = (cur, dump(&s)) }
                    }
                    if cur > 2.0 && v == cur && accept(&s.print()) {
                        if !done.swap(true, Ordering::Relaxed) {
                            let p = s.print();
                            println!("# FOUND k={k} {w}x{h}={} cost {} after {:.0}s", w * h, p.cost(), t0.elapsed().as_secs_f64());
                            print!("{}", dump(&s));
                        }
                        return;
                    }
                    if since > steps / 3 && from.is_none() { break }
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
