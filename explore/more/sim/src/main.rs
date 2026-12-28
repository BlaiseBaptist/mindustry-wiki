//! more PLANTS cases K SEED N TICKS [full]        random cases as text, for trace and trace.mjs
//! more PLANTS trace < cases                      the state after every tick
//! more PLANTS survey K SEED SECONDS TICKS [full|built|close] how far the smelters fall behind the request
//! more PLANTS jams K SEED SECONDS TICKS [wild]   what is held when supply is refused or a smelter is idle
//! more PLANTS hunt K SEED SECONDS GOAL           the same by hill climbing on supply, luck and order
//! more PLANTS jump 4 SEED SECONDS TICKS N [weak]  is the 6x4's candidate kept from made-up states that satisfy it?
//! K = 14: the 6x4 of model/FourRuns.bend, without an unloader.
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
