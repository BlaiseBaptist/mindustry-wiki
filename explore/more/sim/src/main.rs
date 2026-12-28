//! more PLANTS cases K SEED N TICKS [full]        random cases as text, for trace and trace.mjs
//! more PLANTS trace < cases                      the state after every tick
//! more PLANTS survey K SEED SECONDS TICKS [full|built|close] how far the smelters fall behind the request
//! more PLANTS jams K SEED SECONDS TICKS [wild]   what is held when supply is refused or a smelter is idle
//! more PLANTS hunt K SEED SECONDS GOAL           the same by hill climbing on supply, luck and order
//! more PLANTS jump 4 SEED SECONDS TICKS N [weak]  is the 6x4's candidate kept from made-up states that satisfy it?
//! K = 14: the 6x4 of model/SixByFour.bend, without an unloader.
//! PLANTS: folder with plant files K-0 (Nominal) and K-1 (Float) from trace.mjs.
mod machine;
use machine::*;
use std::{fs, io::{self, BufRead, Write}, time::Instant};

pub struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; self.0.wrapping_mul(0x2545F4914F6CDD1D) >> 11 }
    fn below(&mut self, n: u64) -> u64 { self.next() % n }
    fn pick<T: Copy>(&mut self, v: &[T]) -> T { v[self.below(v.len() as u64) as usize] }
}
#[derive(Clone, Debug)]
pub struct Case { k: usize, float: bool, ask: (u64, u64), coal: (u64, u64), sand: (u64, u64), orders: Vec<Vec<u8>>, used: Vec<Vec<u8>>, order: Vec<u8> }

/// A rate num / (1 + pred) from the use up to what the block carries.
fn rate(r: &mut Rng, lo: (u64, u64), hi: u64) -> (u64, u64) {
    match r.below(6) {
        0 | 1 => lo,
        2 => (hi, 0),
        3 => { let d = r.pick(&[7, 100, 997]); ((lo.0 * d / (lo.1 + 1) + 1).min(hi * d), d - 1) }
        _ => { let d = r.below(60) + 1; let a = (lo.0 * d).div_ceil(lo.1 + 1); (a + r.below((hi * d).saturating_sub(a) + 1), d - 1) }
    }
}
fn case(r: &mut Rng, k: usize, m: &Plant, full: bool, built: bool) -> Case {
    let (name, k) = (k, k % 10);
    let top = (3 * k as u64, 1);
    let ask = if full || r.below(10) < 3 { top } else { let d = r.pick(&[1, 2, 3, 7, 10, 60, 100]); (1 + r.below((3 * k as u64 * d / 2).max(1)), d - 1) };
    let ask = if ask.0 * 2 > top.0 * (ask.1 + 1) { top } else { ask };
    let n = m.parts.len(); let mut order = vec![];
    if built { order = m.order.clone(); for i in (1..order.len()).rev() { order.swap(i, r.below(i as u64 + 1) as usize); } }
    Case { k: name, float: r.below(2) == 1, ask, coal: rate(r, ask, 11), sand: rate(r, (2 * ask.0, ask.1), 30),
        orders: (0..n).map(|_| (0..6).map(|_| r.below(7) as u8).collect()).collect(),
        used: (0..n).map(|_| (0..6).map(|_| r.below(5) as u8).collect()).collect(), order }
}
fn plant(c: &Case, base: &Plant) -> (Plant, Live) {
    let mut m = base.lucky(&c.orders, &c.used);
    for f in m.feeds.iter_mut() { let r = if f.item == COAL { c.coal } else { c.sand }; f.num = r.0; f.den = 60 * (r.1 + 1); }
    let mut x = m.begin(); if !c.order.is_empty() { x.order = c.order.clone(); }
    (m, x)
}
fn main() {
    let a: Vec<String> = std::env::args().collect(); let num = |i: usize| a[i].parse::<u64>().unwrap();
    let base = |k: usize, float: bool| Plant::parse(&fs::read_to_string(format!("{}/{k}-{}", a[1], float as u8)).unwrap());
    match a[2].as_str() {
        "cases" => { let k = num(3) as usize; let b = base(k, true); let mut r = Rng(num(4) * 7919 + 1);
            for i in 0..num(5) { let c = case(&mut r, k, &b, a.len() > 7, i % 3 == 0); let f = |v: &Vec<Vec<u8>>| v.iter().flatten().map(|x| x.to_string()).collect::<Vec<_>>().join(" ");
                println!("{k} {} {} {} {} {} {} {} {} {} {}", c.float as u8, c.coal.0, c.coal.1, c.sand.0, c.sand.1, num(6), b.parts.len(), f(&c.orders), f(&c.used),
                    c.order.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(" ")); } }
        "trace" => { let mut out = io::BufWriter::new(io::stdout());
            for l in io::stdin().lock().lines() { let v: Vec<u64> = l.unwrap().split_whitespace().map(|x| x.parse().unwrap()).collect(); let n = v[7] as usize;
                let get = |o: usize| (0..n).map(|i| v[8 + o + 6 * i..14 + o + 6 * i].iter().map(|x| *x as u8).collect()).collect();
                let c = Case { k: v[0] as usize, float: v[1] == 1, ask: (0, 0), coal: (v[2], v[3]), sand: (v[4], v[5]), orders: get(0), used: get(6 * n), order: v[8 + 12 * n..].iter().map(|x| *x as u8).collect() };
                let (m, mut x) = plant(&c, &base(c.k, c.float)); for _ in 0..v[6] { x.step(&m); writeln!(out, "{}", x.show()).unwrap(); } } }
        "jams" => jams(&a, [&base(num(3) as usize, false), &base(num(3) as usize, true)]),
        "hunt" => hunt(&a, [&base(num(3) as usize, false), &base(num(3) as usize, true)]),
        "map" => map(&a, [&base(num(3) as usize, false), &base(num(3) as usize, true)]),
        "jump" => jump(&a, [&base(4, false), &base(4, true)]),
        "quad" => quad(&a, [&base(14, false), &base(14, true)]),
        "survey" => survey(&a, [&base(num(3) as usize, false), &base(num(3) as usize, true)]),
        _ => panic!("see the top of main.rs"),
    }
}
fn survey(a: &[String], base: [&Plant; 2]) {
    let k: usize = a[3].parse().unwrap(); let ticks: u64 = a[6].parse().unwrap(); let secs: f64 = a[5].parse().unwrap();
    let mode = a.get(7).map(|s| s.as_str()).unwrap_or(""); let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3); let t0 = Instant::now();
    let (mut n, mut worst, mut grew, mut faults, mut kept, mut made) = (0u64, 0f64, 0u64, 0u64, 0i64, 0u8);
    while t0.elapsed().as_secs_f64() < secs {
        let mut c = case(&mut r, k, base[1], mode.contains("full"), mode.contains("built"));
        // close: rates within a few percent above the use, one or both, with many different steps
        if mode.contains("close") { let mut near = |u: (u64, u64), top: u64| { let d = 1000 + r.below(9000); let lo = (u.0 * d).div_ceil(u.1 + 1); ((lo + r.below(1 + lo / 16)).min(top * d), d - 1) };
            let (a, b) = (near(c.ask, 11), near((2 * c.ask.0, c.ask.1), 30)); match n % 3 { 0 => c.coal = a, 1 => c.sand = b, _ => { c.coal = a; c.sand = b; } } }
        let (m, mut x) = plant(&c, base[c.float as usize]);
        let (owed, per) = (2 * c.ask.0 as i64, 3 * (c.ask.1 as i64 + 1)); let (mut d, mut top, mut half, mut work, mut sold) = (0i64, 0i64, 0i64, 0i64, 0i64);
        for t in 0..ticks {
            x.step(&m); d = (d + owed - per * x.worked as i64).max(0); top = top.max(d); work += x.worked as i64; sold += x.sold as i64; kept = kept.max(work - 40 * sold);
            if t == ticks / 2 { half = top; }
            for y in &x.cells { if let Cell::Smelt { have, .. } = y { made = made.max(have[SI]); } }
        }
        n += 1; faults += x.fault as u64; let b = top as f64 / per as f64;
        if b > worst { worst = b; println!("  {b:.0} behind: ask {:?} coal {:?} sand {:?} float {}", c.ask, c.coal, c.sand, c.float); }
        if top > half + per { grew += 1; if grew <= 4 { println!("  still growing {:.0} -> {b:.0}: ask {:?} coal {:?} sand {:?} float {}", half as f64 / per as f64, c.ask, c.coal, c.sand, c.float); } }
    }
    println!("k {k} seed {} runs {n} of {ticks} ticks: most behind {worst:.0} smelter-ticks, grew in the second half {grew}, faults {faults}, work not sold {kept}, most silicon in a smelter {made}", a[4]);
}

/// Work held as coal (40 an item) and sand (20), with the feed's backlog, less what the crafts under way have done.
pub fn held(m: &Plant, x: &Live, float: bool) -> [f64; 2] {
    let (mut coal, mut sand, mut done) = (0f64, 0f64, 0f64);
    for c in &x.cells { match c {
        Cell::Smelt { have, p, .. } => { sand += have[0] as f64; coal += have[1] as f64; done += if float { *p as f64 / 13421772.8 } else { *p as f64 }; }
        Cell::Stock { have, .. } => { sand += have[0] as f64; coal += have[1] as f64; }
        Cell::Belt { n, item, .. } => for j in 0..*n as usize { if item[j] == 0 { sand += 1.0 } else if item[j] == 1 { coal += 1.0 } },
        _ => {} } }
    for (j, f) in m.feeds.iter().enumerate() { let v = x.levels[j] as f64 / f.den as f64; if f.item == COAL { coal += v } else { sand += v } }
    [40.0 * coal - done, 20.0 * sand - done]
}
fn ovens(x: &Live) -> Vec<[u8; 3]> { x.cells.iter().filter_map(|c| if let Cell::Smelt { have, .. } = c { Some(*have) } else { None }).collect() }
/// What the print holds when supply is thrown away, and when a smelter is idle.
fn jams(a: &[String], base: [&Plant; 2]) {
    let k: usize = a[3].parse().unwrap(); let ticks: u64 = a[6].parse().unwrap(); let secs: f64 = a[5].parse().unwrap();
    let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3); let t0 = Instant::now();
    let mut least = [f64::MAX; 2]; let mut at = [String::new(), String::new()]; let mut late = [f64::MAX; 2];
    let mut idle: std::collections::BTreeMap<(usize, usize), (f64, f64, String)> = Default::default(); // most held of the item an idle smelter lacks
    while t0.elapsed().as_secs_f64() < secs {
        let c = case(&mut r, k, base[1], false, false); let (mut m, mut x) = plant(&c, base[c.float as usize]);
        let wild = a.get(7).is_some(); let mut turn = 0;
        for t in 0..ticks {
            // wild: the supply changes now and then, to anything from nothing to the most the block carries
            if wild && t == turn { turn = t + 1 + r.pick(&[10, 50, 200, 1000, 3000]) * (1 + r.below(10)) / 5;
                for (j, f) in m.feeds.iter_mut().enumerate() { let top = if f.item == COAL { 11 } else { 30 }; let lv = x.levels[j] * 6000 / f.den; f.den = 6000; x.levels[j] = lv;
                    f.num = match r.below(4) { 0 => 0, 1 => top * 100, 2 => (k as u64 % 10 * 150 * if f.item == COAL { 1 } else { 2 }).min(top * 100), _ => r.below(top * 100 + 1) }; } }
            x.step(&m); let e = held(&m, &x, c.float);
            for (j, f) in m.feeds.iter().enumerate() { let i = if f.item == COAL { 0 } else { 1 }; if x.levels[j] == 5 * f.den {
                if e[i] < least[i] { least[i] = e[i]; at[i] = format!("tick {t} {:?}", ovens(&x)); } if t > 5000 { late[i] = late[i].min(e[i]); } } }
            for (o, i) in m.parts.iter().enumerate().filter(|(_, p)| matches!(p, Part::Oven { .. })).map(|(i, _)| i).enumerate() { if x.busy >> i & 1 == 0 {
                let Cell::Smelt { have, .. } = x.cells[i] else { continue };
                for (z, short) in [have[1] == 0, have[0] < 2].iter().enumerate() { if *short { let v = idle.entry((o, z)).or_insert((0.0, 0.0, String::new()));
                    if e[z] > v.0 { v.0 = e[z]; v.2 = format!("tick {t} {:?}", ovens(&x)); } if t > 5000 { v.1 = v.1.max(e[z]); } } }
            } }
        }
    }
    println!("k {k}: least held when supply is thrown away: coal {:.0} (after 5000 ticks {:.0}) {}\n   sand {:.0} (after 5000 ticks {:.0}) {}", least[0], late[0], at[0], least[1], late[1], at[1]);
    for ((o, z), v) in idle { println!("   smelter {o} idle for want of {}: at most {:.0} held (after 5000 ticks {:.0}) {}", ["coal", "sand"][z], v.0, v.1, v.2); }
}

/// Hill climbing on the supply (a schedule of rates in blocks of ticks), the luck and the order, to make the print
/// refuse supply while it holds little (goal 0 coal, 1 sand) or a smelter idle while it holds much (2 coal, 3 sand).
fn hunt(a: &[String], base: [&Plant; 2]) {
    let k: usize = a[3].parse().unwrap(); let secs: f64 = a[5].parse().unwrap(); let goal: usize = a[6].parse().unwrap();
    let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3); let t0 = Instant::now(); let mut best_all = f64::MIN; let mut line = String::new(); let mut starts = 0;
    let len = 48usize; let step = 40u64; // 1920 ticks
    let run = |c: &Case, plan: &Vec<[u64; 2]>| -> (f64, String) {
        let (mut m, mut x) = plant(c, base[c.float as usize]); let mut best = f64::MIN; let mut at = String::new();
        for f in m.feeds.iter_mut() { f.den = 6000; }
        for (b, p) in plan.iter().enumerate() {
            for f in m.feeds.iter_mut() { f.num = p[if f.item == COAL { 0 } else { 1 }]; }
            for t in 0..step { x.step(&m); let e = held(&m, &x, c.float);
                let v = if goal == 4 { // a smelter idle while both totals are at their marks: 0 or more breaks the counting
                        let full = match k { 14 => [1500.0, 1300.0], 4 => [1400.0, 1080.0], 5 => [1870.0, 1120.0], _ => [2660.0, 1300.0] };
                        if x.worked < k as u32 % 10 && (b as u64 * step + t > 0) { (e[0] - full[0]).min(e[1] - full[1]) } else { f64::MIN } }
                    else if goal < 2 { let j = m.feeds.iter().position(|f| f.item == [COAL, SAND][goal]).unwrap(); if x.levels[j] == 30000 { -e[goal] } else { f64::MIN } }
                    else { let z = goal - 2; if (b as u64 * step + t > 0) && m.parts.iter().enumerate().any(|(i, p)| matches!(p, Part::Oven { .. }) && x.busy >> i & 1 == 0 && matches!(x.cells[i], Cell::Smelt { have, .. } if if z == 0 { have[COAL] == 0 } else { have[SAND] < 2 })) { e[z] } else { f64::MIN } };
                if v > best { best = v; at = format!("tick {} coal,sand,silicon {:?}", b as u64 * step + t, ovens(&x).iter().map(|h| [h[1], h[0], h[2]]).collect::<Vec<_>>()); } }
        }
        (best, at)
    };
    let top = [1100u64, 3000];
    while t0.elapsed().as_secs_f64() < secs {
        starts += 1; let mut c = case(&mut r, k, base[1], false, starts % 2 == 0);
        let level = |r: &mut Rng, z: usize| match r.below(5) { 0 => 0, 1 | 2 => top[z], _ => r.below(top[z] + 1) };
        let mut plan: Vec<[u64; 2]> = vec![]; while plan.len() < len { let v = [level(&mut r, 0), level(&mut r, 1)]; for _ in 0..1 + r.below(16) { if plan.len() < len { plan.push(v); } } }
        let (mut best, mut at) = run(&c, &plan); let mut stale = 0;
        while stale < 400 && t0.elapsed().as_secs_f64() < secs {
            let (mut c2, mut p2) = (c.clone(), plan.clone());
            match r.below(8) { 0 => { let i = r.below(c2.orders.len() as u64) as usize; for v in c2.orders[i].iter_mut() { *v = r.below(7) as u8; } for v in c2.used[i].iter_mut() { *v = r.below(5) as u8; } }
                1 => c2.float ^= true,
                2 => if c2.order.len() > 1 { let (i, j) = (r.below(c2.order.len() as u64) as usize, r.below(c2.order.len() as u64) as usize); c2.order.swap(i, j); },
                3 => { let i = r.below(len as u64) as usize; let v = p2[i]; let j = r.below(len as u64) as usize; p2[j] = v; }
                _ => { let i = r.below(len as u64) as usize; let n = 1 + r.below(8) as usize; let z = r.below(2) as usize; let v = level(&mut r, z); for q in p2.iter_mut().skip(i).take(n) { q[z] = v; } } }
            let (v, w) = run(&c2, &p2);
            if v >= best { if v > best { stale = 0; } best = v; at = w; c = c2; plan = p2; } else { stale += 1; }
        }
        if best > best_all { best_all = best; line = at; }
    }
    println!("k {k} {}: {:.0} after {starts} starts, {line}", ["coal refused, least held", "sand refused, least held", "idle without coal, most held", "idle without sand, most held", "idle, both totals over their marks by"][goal], if goal == 4 { best_all } else { best_all.abs() });
}

/// 6x4: the most of an item in B, C (coal) or everywhere else (sand) and outside, for each stock of A and D.
/// Climbs from schedules that reached a high value for some pair.
fn map(a: &[String], base: [&Plant; 2]) {
    let k: usize = a[3].parse().unwrap(); let secs: f64 = a[5].parse().unwrap(); let item = if a[6] == "coal" { COAL } else { SAND }; let (p, q): (usize, usize) = (a[7].parse().unwrap(), a[8].parse().unwrap());
    let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3); let t0 = Instant::now(); let top = [1100u64, 3000];
    let mut best = vec![[-1i64; 11]; 11]; let mut from: Vec<Vec<Option<(Case, Vec<[u64; 2]>)>>> = vec![vec![None; 11]; 11];
    let level = |r: &mut Rng, z: usize| match r.below(5) { 0 => 0, 1 | 2 => top[z], _ => r.below(top[z] + 1) };
    let mut runs = 0u64;
    while t0.elapsed().as_secs_f64() < secs {
        runs += 1; let (x0, y0) = (r.below(11) as usize, r.below(11) as usize);
        let (c, plan) = match (&from[x0][y0], r.below(8)) { (Some((c, plan)), 1..) => { let (mut c2, mut p2) = (c.clone(), plan.clone());
                for _ in 0..1 + r.below(3) { match r.below(8) { 0 => { let i = r.below(c2.orders.len() as u64) as usize; for v in c2.orders[i].iter_mut() { *v = r.below(7) as u8; } for v in c2.used[i].iter_mut() { *v = r.below(5) as u8; } }
                    1 => c2.float ^= true,
                    2 => { let i = r.below(48) as usize; p2.remove(i); p2.push([1100, 3000]); }
                    _ => { let i = r.below(48) as usize; let n = 1 + r.below(8) as usize; let z = r.below(2) as usize; let v = level(&mut r, z); for w in p2.iter_mut().skip(i).take(n) { w[z] = v; } } } } (c2, p2) }
            _ => { let c = case(&mut r, k, base[1], false, runs % 2 == 0); let mut p = vec![]; while p.len() < 48 { let v = [level(&mut r, 0), level(&mut r, 1)]; for _ in 0..1 + r.below(16) { if p.len() < 48 { p.push(v); } } } (c, p) } };
        let (mut m, mut x) = plant(&c, base[c.float as usize]); for f in m.feeds.iter_mut() { f.den = 6000; }
        let mut keep = vec![];
        for v in &plan { for f in m.feeds.iter_mut() { f.num = v[if f.item == COAL { 0 } else { 1 }]; }
            for _ in 0..40 { x.step(&m); let mut e = 0i64; let (mut h, mut g) = (0, 0);
                for (i, cell) in x.cells.iter().enumerate() { match cell { Cell::Smelt { have, .. } => if i == p { h = have[item] as usize } else if i == q { g = have[item] as usize } else { e += have[item] as i64 },
                    Cell::Stock { have, .. } => e += have[item] as i64, Cell::Belt { n, item: it, .. } => e += it[..*n as usize].iter().filter(|z| **z as usize == item).count() as i64, _ => {} } }
                for (j, f) in m.feeds.iter().enumerate() { if f.item == item { e += (x.levels[j] / f.den) as i64; } }
                if e > best[h][g] { best[h][g] = e; keep.push((h, g)); } } }
        for (h, g) in keep { from[h][g] = Some((c.clone(), plan.clone())); }
    }
    println!("{} runs {runs}: most elsewhere, rows part {p} holds 0..10, columns part {q} holds 0..10", a[6]);
    for l in best { println!("   {}", l.iter().map(|v| format!("{v:3}")).collect::<String>()); }
}

/// The 6x4 from made-up states: any stock, crafts, unloader turn and flip bits allowed by the candidate
///   D >= 2 -> A >= 9,   D <= 1 -> coal in B, C and outside <= 2 A + 9        (A, D, B, C: parts 0, 3, 4, 5)
/// and then N, whether each line of the counting holds: refused -> at its mark; idle -> one total under its mark.
/// weak: leaves the second line of the candidate out.
fn jump(a: &[String], base: [&Plant; 2]) {
    let mut r = Rng(a[4].parse::<u64>().unwrap() * 104729 + 3); let secs: f64 = a[5].parse().unwrap(); let ticks: u64 = a[6].parse().unwrap(); let c0: i64 = a[7].parse().unwrap(); let weak = a.len() > 8;
    let t0 = Instant::now(); let (mut n, mut bad) = (0u64, [0u64; 4]); let mut first: [Option<String>; 4] = Default::default();
    let ok = |x: &Live, m: &Plant| -> [bool; 2] { let h = |i: usize| if let Cell::Smelt { have, .. } = x.cells[i] { have[COAL] as i64 } else { 0 };
        let mut e = h(4) + h(5); for c in &x.cells { if let Cell::Belt { n, item, .. } = c { e += item[..*n as usize].iter().filter(|z| **z as usize == COAL).count() as i64; } }
        for (j, f) in m.feeds.iter().enumerate() { if f.item == COAL { e += (x.levels[j] / f.den) as i64; } }
        [h(3) < 2 || h(0) >= 9, h(3) >= 2 || e <= 2 * h(0) + c0] };
    while t0.elapsed().as_secs_f64() < secs {
        let c = case(&mut r, 4, base[1], false, true); let (mut m, mut x) = plant(&c, base[c.float as usize]); for f in m.feeds.iter_mut() { f.den = 6000; }
        // some ticks first, so that belts and stacks hold what they can; then new stocks
        for f in m.feeds.iter_mut() { f.num = r.below(if f.item == COAL { 1101 } else { 3001 }); }
        for _ in 0..r.below(400) { x.step(&m); }
        loop { for i in [0usize, 3, 4, 5] { let v = [r.below(11) as u8, r.below(11) as u8, 0]; let p0 = r.below(40) as u32; let p0 = if c.float { p0 * 13421773 } else { p0 };
                if let Cell::Smelt { have, p, .. } = &mut x.cells[i] { *have = v; *p = if v[0] >= 2 && v[1] >= 1 { p0 } else { 0 }; } }
            if let Cell::Lift { last, timer, .. } = &mut x.cells[2] { *last = r.below(3) as u8; *timer = 11 * r.below(6) as u32; }
            let k = ok(&x, &m); if k[0] && (k[1] || weak) { break; } }
        n += 1; let mut seen = [false; 4]; let start = format!("coal,sand {:?}", ovens(&x).iter().map(|h| [h[1], h[0]]).collect::<Vec<_>>()); let mut turn = 0;
        for t in 0..ticks { if t == turn { turn = t + 20 + r.below(300); for f in m.feeds.iter_mut() { let top = if f.item == COAL { 1100 } else { 3000 }; f.num = match r.below(3) { 0 => 0, 1 => top, _ => r.below(top + 1) }; } }
            x.step(&m); let e = held(&m, &x, c.float); let k = ok(&x, &m); let full = [1400.0, 1080.0]; let mut low = false;
            for (j, f) in m.feeds.iter().enumerate() { let i = if f.item == COAL { 0 } else { 1 }; low |= x.levels[j] == 5 * f.den && e[i] < full[i]; }
            let now = [!k[0], !k[1], low, x.worked < 4 && x.clock != 0 && e[0] >= full[0] && e[1] >= full[1]];
            for i in 0..4 { if now[i] && !seen[i] { seen[i] = true; bad[i] += 1; if first[i].is_none() { first[i] = Some(format!("tick {t} from {start}: now {:?}", ovens(&x).iter().map(|h| [h[1], h[0]]).collect::<Vec<_>>())); } } } }
    }
    println!("6x4, {n} made-up starts of {ticks} ticks, N = {c0}{}: broken by", if weak { ", second line left out" } else { "" });
    for i in 0..4 { println!("   {:7} {} {}", bad[i], ["D >= 2 -> A >= 9", "D <= 1 -> rest <= 2 A + N", "refused -> at the mark", "idle -> one under the mark"][i], first[i].clone().unwrap_or_default()); }
}

/// Ghosts of the invariant in explore/more/SIXBYFOUR.md, in 1 / m of a tick's work where they are credits.
#[derive(Clone, Debug)]
struct Ghost { a: [i64; 4], g: [i64; 2], coal: Vec<i64>, half: [(Vec<i64>, bool); 2] }
const OVEN: [usize; 4] = [0, 3, 7, 8]; // A, D (from the side), C, E (from behind); A, C on belt 6, D, E on belt 9
fn smelt(x: &Live, i: usize) -> ([i64; 3], i64) { if let Cell::Smelt { have, p, .. } = x.cells[i] { ([have[0] as i64, have[1] as i64, have[2] as i64], p as i64) } else { panic!() } }
fn stock(x: &Live, i: usize) -> (i64, i64) { if let Cell::Stock { have, count, .. } = x.cells[i] { (have[SAND] as i64, count as i64) } else { panic!() } }
fn belt(x: &Live, i: usize) -> (usize, [u32; 3]) { if let Cell::Belt { n, y, .. } = x.cells[i] { (n as usize, y) } else { panic!() } }
fn sums(x: &Live, h: &Ghost) -> [i64; 2] { let a: i64 = h.a.iter().sum(); let o = |k: usize| OVEN.iter().map(|i| smelt(x, *i).0[k]).sum::<i64>();
    [40 * (o(COAL) + belt(x, 1).0 as i64) + a, 20 * (o(SAND) + stock(x, 2).0 + stock(x, 11).0) + a] }
/// What does not hold between two ticks. l, m: the work asked a tick is l / m.
fn broken(x: &Live, h: &Ghost, l: i64, m: i64) -> Option<String> {
    let v = sums(x, h); let (n2, _) = stock(x, 2); let (n11, c11) = stock(x, 11); let w = 2 - c11;
    if h.g[0] > 200 * m || h.g[1] > 100 * m || h.g.iter().any(|g| *g < 0) { return Some(format!("credit {:?}", h.g)); }
    let r = (h.coal.last().copied().unwrap_or(0) - 7).max(0);
    if r > 16 || !(h.g[0] + l * r <= 200 * m || v[0] >= 1477 + 4 * r) { return Some(format!("coal {} r {r} x {}", h.g[0], v[0])); }
    if n11 == 10 && !(h.g[1] + w * l <= 100 * m || v[1] >= 1177 + 4 * w) { return Some(format!("sand {} w {w} x {}", h.g[1], v[1])); }
    if n2 == 10 && w == 1 && v[1] < 20 * (50 + n11) - 4 { return Some(format!("full end, x {}", v[1])); }
    for s in 0..2 { let (a, c) = (h.a[s], h.a[s + 2]); let (ds, back) = (&h.half[s].0, h.half[s].1); let rear = ds.last().copied().unwrap_or(0); let made = smelt(x, OVEN[s]).0[SI];
        if smelt(x, OVEN[s + 2]).0[SI] > 0 || made > 1 { return Some(format!("silicon waits {s}")); }
        if back { if rear > 29 || rear + 10 > c { return Some(format!("half {s}: behind {rear} c {c}")); } }
        else if rear > 41 || rear > a + 2 || (rear > 15 && rear > c + 2) { return Some(format!("half {s}: side {rear} a {a} c {c}")); }
        if made == 1 { let mut k = 1; while (x.clock as i64 + k) % 5 != 0 || rear > k + 7 { k += 1; } if (!back && rear > 0) || a < rear + 10 || a < 13 + k || c < k { return Some(format!("half {s}: waits, {rear} a {a} k {k}")); } } }
    None
}
fn after(b: &Live, x: &Live, h: &Ghost, l: i64, m: i64) -> Result<Ghost, String> {
    let mut o = h.clone(); let mut works = 0; let mut craft = [false; 4];
    for i in 0..4 { let (p, q) = (smelt(b, OVEN[i]).1, smelt(x, OVEN[i]).1); if p != q { works += 1; if q < p { craft[i] = true; o.a[i] = 39; } else { o.a[i] = (o.a[i] - 1).max(0); } } }
    for (j, item, q, cap) in [(0, COAL, 40 * m, 200 * m), (1, SAND, 20 * m, 100 * m)] { let g = (h.g[j] + l - q * x.took[item] as i64).max(0);
        if g > cap { let full = sums(x, &o)[j]; if full + cap / m < [1677, 1277][j] { return Err(format!("lost item {j} at {full}")); } } o.g[j] = g.min(cap); }
    let v = sums(x, &o); if works < 4 && b.warm && v[0] * m + o.g[0] >= 1677 * m && v[1] * m + o.g[1] >= 1277 * m { return Err(format!("idle at {v:?}")); }
    // coal goes in before every visit
    let (n, y) = belt(x, 1); let mut e = h.coal.clone(); for _ in 0..x.took[COAL] { let v = e.last().map(|q| q + 5).unwrap_or(0).max(13); e.push(v); }
    let gone = e.len() - n; if gone == 0 && n > 0 && y[0] == machine::ONE && e[0] <= 1 { e = (0..n as i64).map(|z| if z == 0 { 0 } else { 12 + 5 * (z - 1) }).collect(); } else { for z in e.iter_mut() { *z = (*z - 1).max(0); } e.drain(..gone); }
    o.coal = e;
    for s in 0..2 { let i = [6, 9][s]; let made = |y: &Live, k: usize| smelt(y, OVEN[k]).0[SI]; let into = |k: usize| craft[k] as i64 + made(b, k) - made(x, k);
        let mut left = [into(s), into(s + 2)]; let (e, back) = (&mut o.half[s].0, &mut o.half[s].1); if left.iter().any(|z| *z < 0 || *z > 1) { return Err(format!("belt {i} gets {left:?}")); }
        for z in &x.order { let z = *z as usize; if z == i { for q in e.iter_mut() { *q = (*q - 1).max(0); } if e.first() == Some(&0) { e.remove(0); } }
            for q in 0..2 { if z == OVEN[s + 2 * q] && left[q] == 1 { left[q] = 0; let v = e.last().map(|q| q + 12).unwrap_or(0).max([15, 29][q]); e.push(v); *back = q == 1; } } }
        if e.last().copied().unwrap_or(0) == 0 { *back = false; }
        if e.len() != belt(x, i).0 && !(e.len() > belt(x, i).0 || b.cells[i] == x.cells[i]) { return Err(format!("belt {i}: {e:?}")); } while e.len() > belt(x, i).0 { e.remove(0); } }
    Ok(o)
}
/// quad SEED SECONDS runs TICKS | jump: the invariant along runs, or one tick from made-up states at its edge.
fn quad(a: &[String], base: [&Plant; 2]) {
    let mut r = Rng(a[3].parse::<u64>().unwrap() * 7907 + 5); let secs: f64 = a[4].parse().unwrap(); let t0 = Instant::now(); let jump = a[5] == "jump"; let ticks: u64 = if jump { 1 } else { a[6].parse().unwrap() };
    let (mut n, mut fails) = (0u64, 0u64); let mut tried = 0u64; let mut edge = [0u64; 4];
    while t0.elapsed().as_secs_f64() < secs {
        let c = case(&mut r, 14, base[1], false, true); let (mut m, mut x) = plant(&c, base[c.float as usize]); spoil(&mut m, a.last().unwrap()); let (l, u) = (2 * c.ask.0 as i64, 3 * (c.ask.1 as i64 + 1));
        let mut h = Ghost { a: [39; 4], g: [0; 2], coal: vec![], half: [(vec![], false), (vec![], false)] };
        if jump { tried += 1;
            for f in m.feeds.iter_mut() { f.num = l as u64; f.den = u as u64 * if f.item == COAL { 40 } else { 20 }; }
            for _ in 0..5 { x.step(&m); } x.clock = r.below(20) as u8; h.a = [0; 4].map(|_: i32| r.below(40) as i64);
            let rich = r.below(3);
            for i in 0..4 { let z = if r.below(4) == 0 { r.below(3) } else { 0 }; h.a[i] = if r.below(4) == 0 { r.below(3) as i64 } else { h.a[i] }; let v = |r: &mut Rng| if rich == 0 { 10 - r.below(2) as u8 } else { r.below(11) as u8 };
                if let Cell::Smelt { have, p, .. } = &mut x.cells[OVEN[i]] { *have = [v(&mut r), v(&mut r), 0]; if z > 0 { have[z as usize - 1] = r.below(2) as u8; } let q = 39 - h.a[i] as u32; *p = if c.float { q * 13421773 } else { q }; } }
            for i in [2, 11] { if let Cell::Stock { have, count, .. } = &mut x.cells[i] { have[SAND] = if r.below(3) == 0 { r.below(11) as u8 } else { 10 }; if i == 11 { *count = r.below(2) as u8; } } }
            let mut fill = |r: &mut Rng, i: usize, item: usize, most: i64, gap: i64, v: u32, up: usize| -> Vec<i64> { let k = r.below(up as u64 + 1) as usize; let mut e: Vec<i64> = vec![]; let mut top = most; for _ in 0..k { let low = 0; if top < low { break; } let z = low + r.below((top - low + 1) as u64) as i64; e.insert(0, z); top = z - gap; }
                let mut y = [0u32; 3]; for (q, z) in e.iter().enumerate() { y[q] = machine::ONE.saturating_sub(*z as u32 * v); if q > 0 { y[q] = y[q].min(y[q - 1].saturating_sub(214748368)); } }
                x.cells[i] = Cell::Belt { n: e.len() as u8, item: [item as u8; 3], y, low: if e.is_empty() { machine::ONE } else { y[e.len() - 1] }, nap: 0 }; e };
            h.coal = fill(&mut r, 1, COAL, 23, 5, 43003328, 3); for s in 0..2 { let back = r.below(2) == 0; h.half[s] = (fill(&mut r, [6, 9][s], SI, if back { 29 } else { 41 }, 12, 18790450, 3), back); if back && h.half[s].0.is_empty() { h.half[s].1 = false; } }
            for s in 0..2 { if r.below(3) == 0 { if let Cell::Smelt { have, .. } = &mut x.cells[OVEN[s]] { have[SI] = 1; } } }
            x.order = c.order.clone();
            for j in 0..2 { let top = [200, 100][j] * u; h.g[j] = match r.below(4) { 0 => top, 1 => (top - l * r.below(16) as i64).max(0), _ => r.below(top as u64 + 1) as i64 }; }
            for (j, f) in m.feeds.iter().enumerate() { let i = if f.item == COAL { 0 } else { 1 }; x.levels[j] = h.g[i] as u64; }
            if broken(&x, &h, l, u).is_some() { continue; }
            if x.cells.iter().enumerate().any(|(i, c)| if let Cell::Belt { n, y, .. } = c { let _ = i; (1..*n as usize).any(|q| y[q - 1] < y[q] + 214748368) } else { false }) { continue; }
            let v = sums(&x, &h); if h.g[0] > 196 * u { edge[0] += 1; } if h.g[1] > 96 * u { edge[1] += 1; } if v[1] > 1100 { edge[2] += 1; } if (0..2).any(|s| smelt(&x, OVEN[s]).0[SI] == 1) { edge[3] += 1; } }
        n += 1;
        for t in 0..ticks { let b = x.clone(); x.step(&m); let got = after(&b, &x, &h, l, u).and_then(|o| match broken(&x, &o, l, u) { Some(e) => Err(format!("{e} {o:?}")), None => Ok(o) });
            match got { Ok(o) => h = o, Err(e) => { fails += 1; if fails < 4 { println!("tick {t} ask {:?} float {} FAILS: {e}\n   before {h:?} l {l} m {u} clock {}\n   {}\n   {}", c.ask, c.float, b.clock, b.show(), x.show()); } break; } } }
    }
    println!("quad {} seed {}: {n} cases of {ticks} ticks, {fails} fail; made up {tried}, near the edge {edge:?}", a[5], a[3]);
}

/// Spoiled prints: the test must see them fail.
fn spoil(m: &mut Plant, how: &str) {
    match how { "slow" => if let Part::Track { speed, .. } = &mut m.parts[6] { *speed = *speed / 4 * 3; }, "lazy" => if let Part::Track { speed, .. } = &mut m.parts[1] { *speed /= 5; },
        "dead" => if let Part::Phase { near, .. } = &mut m.parts[2] { near.retain(|w| w.0 != 5); }, "cut" => if let Part::Gate { near, .. } = &mut m.parts[4] { near[0] = usize::MAX; }, _ => {} }
}
