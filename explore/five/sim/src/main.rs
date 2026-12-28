//! five PLANTS climb GOAL SEED SECONDS [ARG]: hill climbing on supply, luck and order for the most of a goal (see `goal`).
mod machine;
mod inv;
use inv::*;
use machine::*;
use std::{fs, time::Instant};
pub struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; self.0.wrapping_mul(0x2545F4914F6CDD1D) >> 11 }
    fn below(&mut self, n: u64) -> u64 { self.next() % n }
}
/// parts of the print
pub const OVENS: [usize; 5] = [1, 4, 6, 7, 9];
#[derive(Clone)]
struct Case { float: bool, orders: Vec<Vec<u8>>, used: Vec<Vec<u8>>, order: Vec<u8>, plan: Vec<[u64; 2]> }
/// what is held: coal and sand of a smelter, its progress in ticks
pub struct Seen { pub c: [i64; 5], pub s: [i64; 5], pub p: [f64; 5], pub oc: i64, pub os: i64, pub p10: i64, pub full: [bool; 2], pub idle: [bool; 5], pub tc: f64, pub ts: f64 }
pub fn see(m: &Plant, x: &Live, float: bool) -> Seen {
    let mut e = Seen { c: [0; 5], s: [0; 5], p: [0.0; 5], oc: 0, os: 0, p10: 0, full: [false; 2], idle: [false; 5], tc: 0.0, ts: 0.0 };
    for (k, i) in OVENS.iter().enumerate() { if let Cell::Smelt { have, p, .. } = x.cells[*i] { e.c[k] = have[1] as i64; e.s[k] = have[0] as i64; e.p[k] = if float { p as f64 / 13421772.8 } else { p as f64 }; e.idle[k] = x.busy >> i & 1 == 0; } }
    if let Cell::Belt { n, .. } = x.cells[13] { e.oc = n as i64; }
    if let Cell::Stock { have, .. } = x.cells[10] { e.p10 = have[0] as i64; e.os += have[0] as i64; }
    if let Cell::Stock { have, .. } = x.cells[14] { e.os += have[0] as i64; }
    let done: f64 = e.p.iter().sum(); let mut back = [0.0; 2];
    for (j, f) in m.feeds.iter().enumerate() { let i = if f.item == COAL { 0 } else { 1 }; back[i] = x.levels[j] as f64 / f.den as f64; e.full[i] = x.levels[j] == 5 * f.den; }
    e.tc = 40.0 * (e.c.iter().sum::<i64>() as f64 + e.oc as f64 + back[0]) - done; e.ts = 20.0 * (e.s.iter().sum::<i64>() as f64 + e.os as f64 + back[1]) - done;
    e.oc += back[0] as i64; e.os += back[1] as i64; e
}
/// Goals; None: nothing to see in this state.
fn goal(g: &str, a: i64, e: &Seen) -> Option<f64> {
    let k = (g.as_bytes()[1] - b'0') as usize; let h = |i: usize| 10 - e.c[i]; let z = |i: usize| 10 - e.s[i];
    match &g[..1] {
        "r" => if e.full[k] { Some(-[e.tc, e.ts][k]) } else { None },                  // refused: least total
        "c" => if e.idle[k] && e.c[k] == 0 { Some(e.tc) } else { None },              // idle for coal: most coal
        "s" => if e.idle[k] && e.s[k] < 2 && e.c[k] > 0 { Some(e.ts) } else { None },  // idle for sand: most sand
        "w" => if e.idle[k] && e.s[k] < 2 && e.c[k] > 0 && e.tc >= a as f64 { Some(e.ts) } else { None }, // the same with much coal
        "h" => if e.full[0] { Some(if k == 5 { (h(0) + h(1) + h(3)) as f64 } else { h(k) as f64 }) } else { None },
        "y" => if e.full[1] { Some(if k == 5 { (z(0) + z(1)) as f64 } else { z(k) as f64 }) } else { None },
        "o" => if e.oc >= a { Some((h(0) + h(1) + h(3)) as f64) } else { None },          // holes with a outside
        "b" => if e.c[2] >= a { Some(if k == 5 { (h(0) + h(1) + h(3)) as f64 } else { h(k) as f64 }) } else { None }, // holes when S6 has a
        "v" => if e.s[2] >= a { Some(if k == 5 { (z(0) + z(1)) as f64 } else { z(k) as f64 }) } else { None },
        // most coal (l) or sand (m) in S6 while: 0 S1, 1 S4, 3 S7 has at most a; 5 S1 + S7 at most a; 7, 8: S9 against S1 + S4 + S7 holes
        "l" => match k { 5 => if e.c[0] + e.c[3] <= a { Some(e.c[2] as f64) } else { None }, 7 => if e.c[4] >= a { Some((h(0) + h(1) + h(3)) as f64 + 0.01 * e.c[2] as f64) } else { None }, 8 => if e.c[4] >= a { Some((h(0) + h(1) + h(2) + h(3)) as f64) } else { None }, _ => if e.c[k] <= a { Some(e.c[2] as f64) } else { None } },
        "m" => match k { 5 => if e.s[0] <= a { Some((e.s[2] + e.s[3]) as f64) } else { None }, 6 => if e.s[0] <= a { Some((e.s[2] + e.s[3] + e.os) as f64) } else { None }, 7 => if e.s[1] <= a { Some((e.s[2] + e.s[3] + e.s[0]) as f64) } else { None }, _ => if e.s[k] <= a { Some(e.s[2] as f64) } else { None } },
        "p" => { let y = (e.c[2] + e.oc) as f64; let l = a as f64 / 100.0; Some(match k { 0 => y - l * (e.c[0] + e.c[3]) as f64, 1 => (e.c[0] - e.c[3]) as f64, 2 => (e.c[3] - e.c[0]) as f64, 3 => y - l * e.c[1] as f64, 4 => y - l * (e.c[0] + e.c[3] + e.c[1]) as f64, 5 => if e.oc >= 4 { -e.c[2] as f64 } else { return None }, 6 => (e.c[0] - e.c[2]) as f64, 7 => (e.c[3] - e.c[2]) as f64, 8 => if e.oc >= 4 { -e.c[4] as f64 } else { return None }, _ => (e.c[1] - e.c[2]) as f64 }) }
        _ => None }
}
fn random(r: &mut Rng, m: &Plant, len: usize) -> Case {
    let n = m.parts.len(); let mut order = m.order.clone(); for i in (1..order.len()).rev() { order.swap(i, r.below(i as u64 + 1) as usize); }
    let mut plan = vec![[0; 2]; len]; let mut t = 0; while t < len { let d = 1 + r.below(16) as usize; let v = level(r); for q in t..(t + d).min(len) { plan[q] = v; } t += d; }
    Case { float: r.below(2) == 1, orders: (0..n).map(|_| (0..6).map(|_| r.below(7) as u8).collect()).collect(), used: (0..n).map(|_| (0..6).map(|_| r.below(5) as u8).collect()).collect(), order, plan }
}
fn level(r: &mut Rng) -> [u64; 2] { let mut o = [0; 2]; for (j, top) in [1100u64, 3000].iter().enumerate() { o[j] = match r.below(4) { 0 => 0, 1 => *top, 2 => [750, 1500][j], _ => r.below(top + 1) }; } o }
fn play(c: &Case, base: [&Plant; 2], g: &str, a: i64) -> (f64, String) {
    let mut m = base[c.float as usize].lucky(&c.orders, &c.used); for f in m.feeds.iter_mut() { f.den = 6000; } let mut x = m.begin(); x.order = c.order.clone();
    let mut best = (f64::MIN, String::new());
    for (b, p) in c.plan.iter().enumerate() { for f in m.feeds.iter_mut() { f.num = p[if f.item == COAL { 0 } else { 1 }]; }
        for t in 0..40 { x.step(&m); if b + t == 0 { continue; } let e = see(&m, &x, c.float);
            if let Some(v) = goal(g, a, &e) { if v > best.0 { best = (v, format!("t {} coal {:?} +{} sand {:?} +{} total {:.0} {:.0}", b * 40 + t, e.c, e.oc, e.s, e.os, e.tc, e.ts)); } } } }
    best
}
fn main() {
    let a: Vec<String> = std::env::args().collect(); let base = |f: u8| Plant::parse(&fs::read_to_string(format!("{}/5-{f}", a[1])).unwrap()); let (b0, b1) = (base(0), base(1)); let base = [&b0, &b1];
    if a[2] == "inv" { return keep(&a, base); }
    let g = a[3].clone(); let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3); for _ in 0..20 { r.next(); } let secs: f64 = a[5].parse().unwrap(); let arg: i64 = a.get(6).map(|x| x.parse().unwrap()).unwrap_or(0);
    let t0 = Instant::now(); let mut all = (f64::MIN, String::new()); let mut starts = 0;
    while t0.elapsed().as_secs_f64() < secs { starts += 1;
        let mut c = random(&mut r, base[0], 48); let mut v = play(&c, base, &g, arg);
        for _ in 0..12 { let d = random(&mut r, base[0], 48); let w = play(&d, base, &g, arg); if w.0 > v.0 { v = w; c = d; } }
        let mut dry = 0; while dry < 400 && t0.elapsed().as_secs_f64() < secs { let mut d = c.clone();
            match r.below(8) { 0 => { let z = random(&mut r, base[0], 48); d.orders = z.orders; } 1 => { let z = random(&mut r, base[0], 48); d.used = z.used; } 2 => { let (i, j) = (r.below(d.order.len() as u64) as usize, r.below(d.order.len() as u64) as usize); d.order.swap(i, j); } 3 => d.float = !d.float,
                4 => { let i = r.below(48) as usize; let k = r.below(48) as usize; let z = d.plan[i]; d.plan.remove(i); d.plan.insert(k, z); }
                _ => { let i = r.below(48) as usize; let k = 1 + r.below(8) as usize; let z = level(&mut r); let one = r.below(3) as usize; for q in i..(i + k).min(48) { for j in 0..2 { if one != j { d.plan[q][j] = z[j]; } } } } }
            let w = play(&d, base, &g, arg); if w.0 >= v.0 { if w.0 > v.0 { dry = 0; } v = w; c = d; } dry += 1; }
        if v.0 > all.0 { all = v; } }
    println!("{g} {arg}: {:.0} ({starts} starts) {}", all.0, all.1);
}

/// inv runs|jump SEED SECONDS MARGIN: climb for the least of one margin along runs, or after one tick from a made-up state that has all of them.
fn keep(a: &[String], base: [&Plant; 2]) {
    let k = param(); let jump = a[3] == "jump"; let secs: f64 = a[5].parse().unwrap(); let w: usize = a[6].parse().unwrap(); let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3 + w as u64); for _ in 0..20 { r.next(); }
    let t0 = Instant::now(); let mut all = (f64::MAX, String::new()); let mut starts = 0;
    let play = |c: &Case| -> (f64, String) { let mut m = base[c.float as usize].lucky(&c.orders, &c.used); for f in m.feeds.iter_mut() { f.den = 6000; } let mut x = m.begin(); x.order = c.order.clone(); let mut best = (f64::MAX, String::new());
        for (b, p) in c.plan.iter().enumerate() { for f in m.feeds.iter_mut() { f.num = p[if f.item == COAL { 0 } else { 1 }]; } for t in 0..40 { x.step(&m); let v = if w >= 20 { gauge(&m, &x, c.float, w - 20) } else { margins(&m, &x, c.float, &k)[w] }; if v < best.0 { let e = see(&m, &x, c.float); best = (v, format!("t {} coal {:?} +{} sand {:?} waits {:.0?} door {:.1?} silicon {} {}", b * 40 + t, e.c, e.oc, e.s, waits(&m, &x), door(&m, &x), silicon(&x, 1), silicon(&x, 6))); } } } best };
    while t0.elapsed().as_secs_f64() < secs { starts += 1;
        if !jump { let mut c = random(&mut r, base[0], 48); let mut v = play(&c); let mut dry = 0;
            while dry < 300 && t0.elapsed().as_secs_f64() < secs { let mut d = c.clone(); match r.below(6) { 0 => { let z = random(&mut r, base[0], 48); d.orders = z.orders; } 1 => { let z = random(&mut r, base[0], 48); d.used = z.used; } 2 => d.float = !d.float, _ => { let i = r.below(48) as usize; let n = 1 + r.below(8) as usize; let z = level(&mut r); let one = r.below(3) as usize; for q in i..(i + n).min(48) { for j in 0..2 { if one != j { d.plan[q][j] = z[j]; } } } } }
                let q = play(&d); if q.0 <= v.0 { if q.0 < v.0 { dry = 0; } v = q; c = d; } dry += 1; }
            if v.0 < all.0 { all = v; } continue; }
        // a state some way along a run, then changed piece by piece
        let c = random(&mut r, base[0], 48); let mut m = base[c.float as usize].lucky(&c.orders, &c.used); for f in m.feeds.iter_mut() { f.den = 6000; } let mut x = m.begin(); x.order = c.order.clone();
        for b in 0..r.below(48) as usize { for f in m.feeds.iter_mut() { f.num = c.plan[b][if f.item == COAL { 0 } else { 1 }]; } for _ in 0..40 { x.step(&m); } }
        for _ in 0..r.below(40) { x.step(&m); }
        let only: Option<usize> = std::env::var("lead").ok().map(|x| x.parse().unwrap()); let good = |x: &Live, m: &Plant| only.map_or(true, |q| kind(m, x) == q) && margins(m, x, c.float, &k).iter().all(|v| *v >= 0.0);
        if !good(&x, &m) { continue; }
        let clean = std::env::var("clean").is_ok(); let after = |x: &Live, m: &Plant| { let mut z = x.clone(); z.step(m); if clean && wasted(m, x, &z) != 0 { return 99.0; } margins(m, &z, c.float, &k)[w] };
        let mut v = after(&x, &m); let mut dry = 0;
        while dry < 3000 { dry += 1; let mut z = x.clone(); let mut q = m.clone(); for _ in 0..1 + r.below(3) { fudge(&mut r, &mut z, &mut q, c.float); } if !good(&z, &q) { continue; } let u = after(&z, &q); if u <= v { if u < v { dry = 0; } v = u; x = z; m = q; } }
        if v < all.0 { let e = see(&m, &x, c.float); let mut z = x.clone(); z.step(&m); let f = see(&m, &z, c.float); all = (v, format!("coal {:?} +{} sand {:?} waits {:.1?} door {:.1?} p {:.0?} -> coal {:?} +{} waits {:.1?} door {:.1?} before {:.1?}", e.c, e.oc, e.s, waits(&m, &x), door(&m, &x), e.p, f.c, f.oc, waits(&m, &z), door(&m, &z), margins(&m, &x, c.float, &k)[w])); }
    }
    println!("{:7} {} {:.2} ({starts}) {}", if w >= 20 { format!("g{}", w - 20) } else { NAMES[w].to_string() }, a[3], all.0, all.1);
}
fn fudge(r: &mut Rng, x: &mut Live, m: &mut Plant, float: bool) {
    match r.below(9) {
        0 | 1 | 2 => { let i = OVENS[r.below(5) as usize]; if let Cell::Smelt { have, .. } = &mut x.cells[i] { have[1] = r.below(11) as u8; } }
        3 => { let i = OVENS[r.below(5) as usize]; if let Cell::Smelt { have, .. } = &mut x.cells[i] { have[0] = r.below(11) as u8; } }
        4 => { let i = OVENS[r.below(5) as usize]; let q = r.below(40) as u32; if let Cell::Smelt { p, .. } = &mut x.cells[i] { *p = if float { q * 13421773 } else { q }; } }
        5 => { let i = [2, 8][r.below(2) as usize]; let s = r.below(4) > 0; let t = r.below(61) as u32; if let Cell::Lift { timer, last, .. } = &mut x.cells[i] { *last = r.below(if i == 8 { 2 } else { 3 }) as u8; if s { *timer = if let Part::Lifter { full, .. } = m.parts[i] { (full as u64 * t as u64 / 60) as u32 } else { 0 }; } } }
        6 => { let j = m.feeds.iter().position(|f| f.item == COAL).unwrap(); x.levels[j] = r.below(30001); }
        7 => { let f = &mut m.feeds; let i = r.below(2) as usize; f[i].num = if r.below(2) == 0 { [1100, 3000][(f[i].item != COAL) as usize] } else { 0 }; }
        _ => { let n = r.below(4) as usize; let mut y = [0u32; 3]; let mut top = ONE as i64; let mut k = 0; for q in 0..n { let v = if r.below(3) == 0 { top } else { let v = top - r.below(1 + top as u64 / 2) as i64; if r.below(2) == 0 { v - v % 43003360 } else { v } }; if v < 0 { break; } y[q] = v as u32; top = v - 214748368; k = q + 1; if top < 0 { break; } }
            x.cells[13] = Cell::Belt { n: k as u8, item: [1; 3], y, low: if k == 0 { ONE } else { y[k - 1] }, nap: 0 }; if k > 0 { for w in k..3 { if let Cell::Belt { item, .. } = &mut x.cells[13] { item[w] = 0; } } if !x.order.contains(&13) { x.order.push(13); } } }
    }
}
