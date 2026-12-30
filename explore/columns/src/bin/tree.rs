//! tree A|B|C [seconds] : a small case tree for the claim of main.rs. Each free tile and each open side has a set
//! of what it may be. A leaf is shut: some smelter can't be served at best, or coal or sand gets out at worst.
use std::{sync::atomic::*, time::Instant};
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum T { Inert, Hub, Cross, Belt(u8), Armored(u8), Tray(u8), Sort(u8), Gate, Unl(u8), End(bool), Link(bool, u8) }
use T::*;
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum S { Out, Oven(u8), Cell(u8) }
const D: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];
struct Foot { pos: Vec<(i32, i32)>, side: Vec<[S; 4]>, opt: Vec<Vec<T>> }
const COAL: u8 = 1; const SAND: u8 = 2; const SIL: u8 = 4;
fn foot(ov: [i32; 4]) -> Foot {
    let own = |x: i32| ov.iter().position(|&o| o == x || o + 1 == x);
    let mut pos = vec![];
    for x in 0..11 { if own(x).is_none() { for y in 0..2 { pos.push((x, y)) } } }
    let side = pos.iter().map(|&(x, y): &(i32, i32)| [0, 1, 2, 3].map(|d: usize| {
        let (a, b) = (x + D[d].0, y + D[d].1);
        if a < 0 || a > 10 || b < 0 || b > 1 { S::Out } else if let Some(q) = own(a) { S::Oven(q as u8) }
        else { S::Cell(pos.iter().position(|&p| p == (a, b)).unwrap() as u8) }
    })).collect();
    let mut opt = vec![];
    for j in 0..6 {
        let mut v = vec![Inert, Hub, Cross, Gate, End(false), End(true)];
        for r in 0..4 { v.extend([Belt(r), Armored(r), Tray(r)]) }
        for s in 0..8 { v.push(Sort(s)) }
        for s in [1, 2, 4, 7] { v.push(Unl(s)) }
        for k in 0..6 { if k != j { let (a, b): ((i32, i32), (i32, i32)) = (pos[j], pos[k]);
            if a.0 == b.0 || a.1 == b.1 { v.push(Link(true, k as u8)); if (a.0 - b.0).abs() <= 4 { v.push(Link(false, k as u8)) } } } }
        opt.push(v);
    }
    Foot { pos, side, opt }
}
fn dir(f: &Foot, a: usize, b: usize) -> usize {
    let (p, q) = (f.pos[a], f.pos[b]);
    if q.0 > p.0 { 0 } else if q.1 > p.1 { 1 } else if q.0 < p.0 { 2 } else { 3 }
}
/// port sets: bit 0 nothing, 1 coal, 2 sand, 3 out.
#[derive(Clone, Copy, PartialEq, Eq)]
struct St { c: [u64; 6], p: [[u8; 4]; 6] }
struct Env { f: Foot, m: Masks }
#[derive(Clone, Copy, PartialEq)] enum How { Best, Worst }
/// States of a tile: 0..3 a junction by direction, 4..7 a sorter or gate that is the first, 8..11 the second, 12 anything else.
/// give[j][item][state][side], take[j][dir][belt or not or port]: which options do.
struct Masks { give: [[[[u64; 4]; 13]; 3]; 6], take: [[[u64; 3]; 4]; 6], cross: [u64; 6], gate: [u64; 6], tray: [u64; 6], traydir: [[u64; 4]; 6], belt: [u64; 6], unl: [[u64; 3]; 6],
    end: [[u64; 2]; 6], link: [[[u64; 6]; 2]; 6], node: [u64; 6], span: [[[u64; 6]; 2]; 6], near: [Vec<usize>; 4] }
fn masks(f: &Foot) -> Masks {
    let set = |j: usize, g: &dyn Fn(T) -> bool| f.opt[j].iter().enumerate().filter(|(_, &x)| g(x)).fold(0u64, |a, (i, _)| a | 1 << i);
    let mut m = Masks { give: [[[[0; 4]; 13]; 3]; 6], take: [[[0; 3]; 4]; 6], cross: [0; 6], gate: [0; 6], tray: [0; 6], traydir: [[0; 4]; 6], belt: [0; 6], unl: [[0; 3]; 6], end: [[0; 2]; 6], link: [[[0; 6]; 2]; 6], node: [0; 6], span: [[[0; 6]; 2]; 6], near: Default::default() };
    for q in 0..4 { m.near[q] = (0..6).filter(|&j| f.side[j].contains(&S::Oven(q as u8))).collect() }
    for j in 0..6 {
        m.cross[j] = set(j, &|x| x == Cross); m.gate[j] = set(j, &|x| matches!(x, Sort(_) | Gate)); m.tray[j] = set(j, &|x| matches!(x, Tray(_)));
        m.belt[j] = set(j, &|x| matches!(x, Belt(_) | Armored(_))); m.node[j] = set(j, &|x| x == Inert);
        for d in 0..4 { m.traydir[j][d] = set(j, &|x| x == Tray(d as u8));
            for (n, belt, port) in [(0, false, false), (1, true, false), (2, true, true)] { m.take[j][d][n] = set(j, &|x| match x {
                Hub | Tray(_) => true, Belt(r) => r as usize != (d + 2) % 4, Armored(r) => r as usize == d || belt && r as usize != (d + 2) % 4,
                End(_) => port, Link(_, k) => port || dir(f, j, k as usize) != (d + 2) % 4, _ => false }) } }
        for i in 0..3 { m.unl[j][i] = set(j, &|x| matches!(x, Unl(s) if s >> i & 1 != 0));
            for e in 0..4 {
                for d in 0..4 { let turn = e == (d + 1) % 4 || e == (d + 3) % 4;
                    m.give[j][i][d][e] = if e == d { m.cross[j] } else { 0 };
                    let g = set(j, &|x| match x { Sort(s) => if s >> i & 1 != 0 { e == d } else { turn }, Gate => e == d || turn, _ => false });
                    m.give[j][i][4 + d][e] = g; m.give[j][i][8 + d][e] = g }
                m.give[j][i][12][e] = set(j, &|x| match x { Hub | Unl(_) | Tray(_) | End(_) => true, Belt(r) | Armored(r) => r as usize == e, _ => false });
            } }
        for (n, ph) in [false, true].into_iter().enumerate() { m.end[j][n] = set(j, &|x| x == End(ph));
            for k in 0..6 { m.link[j][n][k] = set(j, &|x| x == Link(ph, k as u8)); m.span[j][n][k] = set(j, &|x| x == End(ph) || matches!(x, Link(q, i) if q == ph && i as usize != k)) } }
    }
    m
}
impl Env {
    fn is(&self, c: u64, m: u64, h: How) -> bool { if h == How::Best { c & m != 0 } else { c & !m == 0 } }
    /// Which options are left at best, once a plastanium conveyor that can't run is taken out.
    fn tray(&self, st: &St, j: usize, r: usize, h: How) -> bool {
        let m = &self.m;
        matches!(self.f.side[j][r], S::Cell(k) if self.is(st.c[k as usize], m.tray[k as usize], h)) ||
            (0..4).any(|d| matches!(self.f.side[j][d], S::Cell(k) if self.is(st.c[k as usize], m.traydir[k as usize][(d + 2) % 4], h)))
    }
    fn flood(&self, st: &St, i: usize, h: How, from: Option<usize>) -> (u8, bool) {
        let (f, m) = (&self.f, &self.m); let best = h == How::Best;
        let mut c = st.c;
        let mut stiff = [false; 6];
        for j in 0..6 { for r in 0..4 { if st.c[j] & m.traydir[j][r] != 0 && !self.tray(st, j, r, h) { if best { c[j] &= !m.traydir[j][r] } else { stiff[j] = true } } } }
        let mut seen = [0u16; 6]; let mut ov = 0u8; let mut todo = [(0u8, 0u8); 80]; let mut n = 0;
        macro_rules! put { ($j:expr, $s:expr) => {{ let (j, s) = ($j, $s); if seen[j] >> s & 1 == 0 && !(stiff[j] && s == 12) { seen[j] |= 1 << s; todo[n] = (j as u8, s as u8); n += 1 } }} }
        macro_rules! enter { ($j:expr, $d:expr, $deep:expr, $b:expr) => {{ let (j, d, deep, b): (usize, usize, usize, usize) = ($j, $d, $deep, $b);
            if self.is(c[j], m.take[j][d][b], h) && c[j] != 0 { put!(j, 12) }
            if self.is(c[j], m.cross[j], h) && c[j] != 0 { put!(j, d) }
            if deep < 2 && self.is(c[j], m.gate[j], h) && c[j] != 0 { put!(j, 4 + 4 * deep + d) } }} }
        let lets = |j: usize| c[j] != 0 && self.is(c[j], m.unl[j][i], h);
        match from {
            Some(q) => for &j in &m.near[q] { for d in 0..4 { if f.side[j][d] == S::Oven(q as u8) { enter!(j, (d + 2) % 4, 0, 0) } } if lets(j) { put!(j, 12) } },
            None => { for j in 0..6 { for d in 0..4 { if f.side[j][d] == S::Out && (if best { st.p[j][d] >> (i + 1) & 1 != 0 } else { st.p[j][d] == 2 << i }) { enter!(j, (d + 2) % 4, 0, 2) } } }
                if !best { for q in 0..4 { for &j in &m.near[q] { if lets(j) { put!(j, 12) } } } } }
        }
        while n > 0 {
            n -= 1; let (j, s) = (todo[n].0 as usize, todo[n].1 as usize);
            let deep = if s == 12 { 0 } else { s / 4 };
            for e in 0..4 {
                let mut g = m.give[j][i][s][e];
                if s == 12 { for ph in 0..2 { if g & m.end[j][ph] & c[j] != 0 && (0..6).any(|a| a != j && m.link[a][ph][j] != 0 && dir(f, j, a) == e && (if best { c[a] == m.link[a][ph][j] } else { c[a] & m.link[a][ph][j] != 0 })) { g &= !m.end[j][ph] } } }
                let ok = self.is(c[j], g, h);
                match f.side[j][e] {
                    S::Out => if ok && (if best { st.p[j][e] & 8 != 0 } else { st.p[j][e] == 8 }) { if !best || i == 2 { return (15, true) } },
                    S::Oven(q) => if best && i != 2 && ok && ov >> q & 1 == 0 { ov |= 1 << q; for &a in &m.near[q as usize] { if lets(a) { put!(a, 12) } } },
                    S::Cell(k) => { let k = k as usize;
                        if best { if c[j] & g & m.belt[j] != 0 { enter!(k, e, deep, 1) } if c[j] & g & !m.belt[j] != 0 { enter!(k, e, deep, 0) } }
                        else if ok { enter!(k, e, deep, self.is(c[j], m.belt[j], h) as usize) }
                        if s == 12 && self.is(c[j], m.tray[j], h) && lets(k) { put!(k, 12) }
                        if s == 12 && self.is(c[j], m.traydir[j][e], h) && self.is(c[k], m.tray[k], h) { put!(k, 12) }
                    }
                }
            }
            if s == 12 { for ph in 0..2 { for k in 0..6 { if m.link[j][ph][k] != 0 && self.is(c[j], m.link[j][ph][k], h) && self.is(c[k], m.span[k][ph][j], h) { put!(k, 12) } } } }
        }
        (ov, false)
    }
    /// 0: open. 1..: which test shuts it.
    fn shut(&self, st: &St) -> u8 {
        if st.c.contains(&0) || st.p.iter().flatten().any(|&x| x == 0) { return 1 }
        if !(0..6).any(|j| st.c[j] & self.m.node[j] != 0) { return 1 }
        for i in 0..2 { if self.flood(st, i, How::Worst, None).1 { return 2 } }
        for i in 0..2 { let r = self.flood(st, i, How::Best, None); if r.0 != 15 { return 3 } }
        for q in 0..4 { if !self.flood(st, 2, How::Best, Some(q)).1 { return 4 } }
        0
    }
    fn cuts(&self, st: &St) -> Vec<(St, St)> { self.cuts_in(st, 63) }
    /// Cuts of the tiles in the set `on` only.
    fn cuts_in(&self, st: &St, on: u8) -> Vec<(St, St)> {
        let mut v = vec![];
        let kinds: Vec<Box<dyn Fn(T) -> bool>> = vec![
            Box::new(|x| x == Inert), Box::new(|x| x == Hub), Box::new(|x| x == Cross), Box::new(|x| x == Gate), Box::new(|x| matches!(x, Sort(_))), Box::new(|x| matches!(x, Sort(_) | Gate)), Box::new(|x| matches!(x, Unl(_))),
            Box::new(|x| matches!(x, End(_))), Box::new(|x| matches!(x, Link(..))), Box::new(|x| matches!(x, Link(..) | End(_))), Box::new(|x| matches!(x, Belt(_) | Armored(_))), Box::new(|x| matches!(x, Tray(_))), Box::new(|x| matches!(x, Armored(_))), Box::new(|x| matches!(x, Belt(_) | Armored(_) | Tray(_))),
            Box::new(|x| matches!(x, End(true) | Link(true, _)))];
        let mut push = |j: usize, m: u64| { let (a, b) = (st.c[j] & m, st.c[j] & !m); if a != 0 && b != 0 { let (mut x, mut y) = (*st, *st); x.c[j] = a; y.c[j] = b; v.push((x, y)) } };
        for j in (0..6).filter(|j| on >> j & 1 == 1) {
            let set = |g: &dyn Fn(T) -> bool| self.f.opt[j].iter().enumerate().filter(|(_, &x)| g(x)).fold(0u64, |a, (i, _)| a | 1 << i);
            for g in &kinds { push(j, set(g.as_ref())) }
            for r in 0..4u8 { push(j, set(&|x| matches!(x, Belt(q) | Armored(q) | Tray(q) if q == r))) }
            for b in [1u8, 2, 4] { push(j, set(&|x| matches!(x, Sort(s) if s & b != 0))); push(j, set(&|x| matches!(x, Unl(s) if s & b != 0))); }
            push(j, set(&|x| matches!(x, Unl(7))));
            for k in 0..6u8 { push(j, set(&|x| matches!(x, Link(_, m) if m == k))) }
        }
        for j in (0..6).filter(|j| on >> j & 1 == 1) { for d in 0..4 { if self.f.side[j][d] == S::Out { for m in [1u8, 2, 4, 8, 6] { let (a, b) = (st.p[j][d] & m, st.p[j][d] & !m); if a != 0 && b != 0 { let (mut x, mut y) = (*st, *st); x.p[j][d] = a; y.p[j][d] = b; v.push((x, y)) } } } } }
        v
    }
    /// Cuts with one side shut are made at once; then the cut whose sides have the most such cuts.
    fn solve(&self, st: St, depth: u32) -> [u64; 6] {
        let mut st = st; let mut n = [0u64; 6];
        if DONE.load(Ordering::Relaxed) { n[0] += 1; return n }
        let s = self.shut(&st); if s > 0 { n[s as usize] += 1; return n }
        let mut open: Vec<(St, St)>;
        loop {
            open = vec![]; let mut moved = false;
            for (a, b) in self.cuts(&st) {
                let (x, y) = (self.shut(&a), self.shut(&b));
                if x > 0 && y > 0 { n[x as usize] += 1; n[y as usize] += 1; return n }
                if x > 0 { n[x as usize] += 1; st = b; moved = true; break }
                if y > 0 { n[y as usize] += 1; st = a; moved = true; break }
                open.push((a, b));
            }
            if !moved { break }
        }
        if open.is_empty() { println!("OPEN {:?} {:?}", st.c.iter().enumerate().map(|(j, &m)| self.f.opt[j].iter().enumerate().filter(|(i, _)| m >> i & 1 == 1).map(|x| *x.1).collect::<Vec<_>>()).collect::<Vec<_>>(), st.p); n[5] += 1; return n }
        let score = |s: &St| { let mut k = 0; let mut t = 0; for (a, b) in self.cuts(s) { t += 1; if self.shut(&a) > 0 || self.shut(&b) > 0 { k += 1 } } (k as f64 + 1.0) / (t as f64 + 1.0) };
        let best = open.iter().map(|(a, b)| { let (x, y) = (score(a), score(b)); (x * y + 0.1 * (x + y), (*a, *b)) }).max_by(|a, b| a.0.partial_cmp(&b.0).unwrap()).unwrap().1;
        let (l, r) = if depth < 6 { std::thread::scope(|s| { let h = s.spawn(|| self.solve(best.0, depth + 1)); let r = self.solve(best.1, depth + 1); (h.join().unwrap(), r) }) } else { (self.solve(best.0, depth + 1), self.solve(best.1, depth + 1)) };
        for i in 0..6 { n[i] += l[i] + r[i] }
        n
    }
}
impl Env {
    /// Cuts the tiles in `on` only; what no further cut helps to shut is left over.
    fn stage(&self, st: St, on: u8, n: &mut [u64; 6], left: &mut Vec<St>) {
        let mut st = st;
        let s = self.shut(&st); if s > 0 { n[s as usize] += 1; return }
        let mut open: Vec<(St, St)>;
        loop {
            open = vec![]; let mut moved = false;
            for (a, b) in self.cuts_in(&st, on) {
                let (x, y) = (self.shut(&a), self.shut(&b));
                if x > 0 && y > 0 { n[x as usize] += 1; n[y as usize] += 1; return }
                if x > 0 { n[x as usize] += 1; st = b; moved = true; break }
                if y > 0 { n[y as usize] += 1; st = a; moved = true; break }
                open.push((a, b));
            }
            if !moved { break }
        }
        let score = |s: &St| { let mut k = 0; let mut t = 0; for (a, b) in self.cuts_in(s, on) { t += 1; if self.shut(&a) > 0 || self.shut(&b) > 0 { k += 1 } } (k as f64, (k as f64 + 1.0) / (t as f64 + 1.0)) };
        let best = open.iter().map(|(a, b)| { let (x, y) = (score(a), score(b)); (if x.0 + y.0 == 0.0 { 0.0 } else { x.1 * y.1 + 0.1 * (x.1 + y.1) }, (*a, *b)) }).max_by(|a, b| a.0.partial_cmp(&b.0).unwrap());
        match best { Some((v, (a, b))) if v > 0.0 => { self.stage(a, on, n, left); self.stage(b, on, n, left) } _ => left.push(st) }
    }
    fn show(&self, st: &St, on: u8) -> String {
        (0..6).filter(|j| on >> j & 1 == 1).map(|j| { let v: Vec<String> = self.f.opt[j].iter().enumerate().filter(|(i, _)| st.c[j] >> i & 1 == 1).map(|x| format!("{:?}", x.1)).collect(); format!("{} {:?}", if v.len() > 12 { format!("{} kinds", v.len()) } else { v.join(" ") }, (0..4).filter(|&d| self.f.side[j][d] == S::Out).map(|d| st.p[j][d]).collect::<Vec<_>>()) }).collect::<Vec<_>>().join(" | ")
    }
}
static DONE: AtomicBool = AtomicBool::new(false);
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let f = foot(match &a[1][..] { "A" => [0, 3, 5, 8], "B" => [0, 3, 5, 9], _ => [0, 3, 6, 9] });
    let m = masks(&f); let e = Env { f, m }; let t = Instant::now();
    let secs: u64 = a.get(2).map_or(55, |x| x.parse().unwrap());
    std::thread::spawn(move || { std::thread::sleep(std::time::Duration::from_secs(secs)); DONE.store(true, Ordering::Relaxed) });
    let mut st = St { c: [0; 6], p: [[15; 4]; 6] };
    for j in 0..6 { st.c[j] = (1 << e.f.opt[j].len()) - 1; for d in 0..4 { if e.f.side[j][d] != S::Out { st.p[j][d] = 1 } } }
    if a.len() == 5 && a[3] == "pair" {
        // the two outer columns each alone, their boxes merged by the coarse kinds of the two tiles, then both together
        let ons = if a[1] == "A" { [3u8, 12] } else { [3u8, 48] };
        let sides: Vec<Vec<St>> = ons.iter().map(|&on| {
            let mut n = [0; 6]; let mut l = vec![]; e.stage(st, on, &mut n, &mut l);
            println!("tiles {on}: {:?} leaves, {} left over; {:?}", n, l.len(), t.elapsed());
            let class = |j: usize, c: u64| { let mut k = 0u8; for (i, x) in e.f.opt[j].iter().enumerate() { if c >> i & 1 == 1 { k |= match x { Link(_, m) => if *m as usize / 2 == j / 2 { 16 } else { 1 }, End(_) => 2, Unl(7) => 4, _ => 8 } } } k };
            let mut g: Vec<((u8, u8), St)> = vec![];
            let js: Vec<usize> = (0..6).filter(|j| on >> j & 1 == 1).collect();
            for s in l { let k = if a[4] == "fine" { (g.len() as u8, 0) } else { (class(js[0], s.c[js[0]]), class(js[1], s.c[js[1]])) };
                if let Some(x) = g.iter_mut().find(|x| x.0 == k) { for j in 0..6 { x.1.c[j] |= s.c[j]; for d in 0..4 { x.1.p[j][d] |= s.p[j][d] } } } else { g.push((k, s)) } }
            for x in &g { println!("   {:?} {}", x.0, e.show(&x.1, on)) }
            g.into_iter().map(|x| x.1).collect() }).collect();
        let mut n = [0; 6]; let mut l = vec![];
        for x in &sides[0] { for y in &sides[1] {
            let mut s = *x; for j in 0..6 { if ons[1] >> j & 1 == 1 { s.c[j] = y.c[j]; s.p[j] = y.p[j] } }
            let b: u64 = n.iter().sum(); let r = e.solve(s, 0); for i in 0..6 { n[i] += r[i] } let _ = b; l.push(r.iter().sum::<u64>());
        } }
        println!("both: {:?} leaves, {} in all, by pair {:?}; {:?}", n, n.iter().sum::<u64>(), l, t.elapsed());
        return;
    }
    if a.len() > 3 {
        // stages: sets of tiles, one after the other
        let mut left = vec![st];
        for on in a[3..].iter().map(|x| x.parse::<u8>().unwrap()) {
            let mut n = [0; 6]; let mut l2 = vec![]; for s in &left { e.stage(*s, on, &mut n, &mut l2) }
            println!("tiles {on}: {:?} leaves, {} left over; {:?}", n, l2.len(), t.elapsed());
            if l2.len() < 60 { for s in &l2 { println!("   {}", e.show(s, on)) } }
            left = l2;
        }
        return;
    }
    let n = e.solve(st, 0);
    println!("{} leaves: {} cut short, {} empty, {} get out, {} unfed, {} stuck, {} open; {:?}", a[1], n[0], n[1], n[2], n[3], n[4], n[5], t.elapsed());
}
