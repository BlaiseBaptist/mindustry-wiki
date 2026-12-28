//! The two 8x4 prints of model/SixRuns.bend: 0 the cheaper one, 1 the one with coal at the top.
//! eight PLANTS cases P SEED N TICKS          random cases as text, for trace and trace.mjs
//! eight PLANTS trace < cases                 the state after every tick
//! eight PLANTS runs P SEED SECONDS TICKS MODE how far the smelters fall behind the request
//!   MODE: exact (8.0, just 8 coal and 16 sand), close (8.0, up to 1 % more), rich (8.0, any more), any (any request),
//!   and +nominal or +float for one timing. lift=N: unloaders at N a second. rate=N: asked, in thousandths.
//! eight PLANTS most P SEED SECONDS TICKS MODE  the silicon a second it makes when 9.0 are asked: least, middle, most, and each smelter's
//! eight PLANTS slip P SEED TICKS MODE       one long Float run at 8.0: how far behind, every eighth of it. slow=N: N more units
//!   for an unloader's turn (it takes 11439011, at 2097152 a tick). TICKS 8 prints the case for `again`
//! eight PLANTS losers P SEED SECONDS TICKS MODE slow=N   Float at 8.0: orders that keep falling behind, one case a line
//! eight PLANTS again TICKS < cases           cases at 8.0 for so many ticks, side by side: behind after every eighth
//! PLANTS: folder with P-0 (Nominal) and P-1 (Float) from trace.mjs.
mod machine;
use machine::*;
use std::{fs, io::{self, BufRead, Write}, time::Instant};

pub struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; self.0.wrapping_mul(0x2545F4914F6CDD1D) >> 11 }
    fn below(&mut self, n: u64) -> u64 { self.next() % n }
    fn pick<T: Copy>(&mut self, v: &[T]) -> T { v[self.below(v.len() as u64) as usize] }
}
/// Rates are num / (1 + pred) a second.
type Rate = (u64, u64);
#[derive(Clone, Debug)]
pub struct Case { k: usize, float: bool, ask: Rate, coal: Rate, sand: Rate, orders: Vec<Vec<u8>>, used: Vec<Vec<u8>> }

fn more(r: &mut Rng, lo: Rate, hi: u64, mode: &str) -> Rate {
    if mode.contains("exact") || r.below(4) == 0 { return lo; }
    let d = 1000 + r.below(9000); let a = (lo.0 * d).div_ceil(lo.1 + 1);
    let room = if mode.contains("close") { a / 100 } else { (hi * d).saturating_sub(a) };
    ((a + r.below(room + 1)).min(hi * d), d - 1)
}
fn case(r: &mut Rng, k: usize, n: usize, mode: &str, rate: u64) -> Case {
    let ask = if mode.contains("any") && r.below(10) > 2 { let d = r.pick(&[1, 2, 3, 7, 10, 60, 100]); (1 + r.below(8 * d), d - 1) } else if rate == 8000 { (8, 0) } else { (rate, 999) };
    let float = if mode.contains("nominal") { false } else { mode.contains("float") || r.below(2) == 1 };
    let flat = r.below(20) == 0;
    Case { k, float, ask, coal: more(r, ask, 11, mode), sand: more(r, (2 * ask.0, ask.1), 30, mode),
        orders: (0..n).map(|_| (0..6).map(|_| if flat { 0 } else { r.below(7) as u8 }).collect()).collect(),
        used: (0..n).map(|_| (0..6).map(|_| if flat { 0 } else { r.below(5) as u8 }).collect()).collect() }
}
fn plant(c: &Case, base: &Plant) -> (Plant, Live) {
    let mut m = base.lucky(&c.orders, &c.used);
    for f in m.feeds.iter_mut() { let r = if f.item == COAL { c.coal } else { c.sand }; f.num = r.0; f.den = 60 * (r.1 + 1); }
    let x = m.begin(); (m, x)
}
fn line(c: &Case, ticks: u64) -> String {
    let f = |v: &Vec<Vec<u8>>| v.iter().flatten().map(|x| x.to_string()).collect::<Vec<_>>().join(" ");
    format!("{} {} {} {} {} {} {ticks} {} {} {}", c.k, c.float as u8, c.coal.0, c.coal.1, c.sand.0, c.sand.1, c.orders.len(), f(&c.orders), f(&c.used))
}
fn main() {
    let a: Vec<String> = std::env::args().collect(); let num = |i: usize| a[i].parse::<u64>().unwrap();
    let opt = |name: &str, or: u64| a.iter().find_map(|s| s.strip_prefix(name).and_then(|v| v.parse().ok())).unwrap_or(or);
    let base = |k: usize, float: bool| { let mut m = Plant::parse(&fs::read_to_string(format!("{}/{k}-{}", a[1], float as u8)).unwrap());
        for p in m.parts.iter_mut() { if let Part::Lifter { unit, .. } = p { *unit = (*unit as u64 * opt("lift=", 1100) / 1100) as u32; }
            if let Part::Lifter { full, .. } = p { *full += opt("slow=", 0) as u32; } } m };
    match a[2].as_str() {
        "cases" => { let k = num(3) as usize; let n = base(k, true).parts.len(); let mut r = Rng(num(4) * 7919 + 1);
            for i in 0..num(5) { println!("{}", line(&case(&mut r, k, n, ["exact", "rich", "any"][i as usize % 3], 8000), num(6))); } }
        "trace" => { let mut out = io::BufWriter::new(io::stdout());
            for l in io::stdin().lock().lines() { let v: Vec<u64> = l.unwrap().split_whitespace().map(|x| x.parse().unwrap()).collect(); let n = v[7] as usize;
                let get = |o: usize| (0..n).map(|i| v[8 + o + 6 * i..14 + o + 6 * i].iter().map(|x| *x as u8).collect()).collect();
                let c = Case { k: v[0] as usize, float: v[1] == 1, ask: (0, 0), coal: (v[2], v[3]), sand: (v[4], v[5]), orders: get(0), used: get(6 * n) };
                let (m, mut x) = plant(&c, &base(c.k, c.float)); for _ in 0..v[6] { x.step(&m); writeln!(out, "{}", x.show()).unwrap(); } } }
        "runs" => { let k = num(3) as usize; let bs = [base(k, false), base(k, true)]; runs(k, &bs, num(4), num(5) as f64, num(6), &a[7], opt("rate=", 8000)) }
        "again" => { let secs = num(3); let mut hs = vec![];
            for l in io::stdin().lock().lines() { let v: Vec<u64> = l.unwrap().split_whitespace().map(|x| x.parse().unwrap()).collect(); let n = v[7] as usize;
                let get = |o: usize| (0..n).map(|i| v[8 + o + 6 * i..14 + o + 6 * i].iter().map(|x| *x as u8).collect()).collect();
                let c = Case { k: v[0] as usize, float: v[1] == 1, ask: (8, 0), coal: (v[2], v[3]), sand: (v[4], v[5]), orders: get(0), used: get(6 * n) };
                let b = base(c.k, c.float); hs.push(std::thread::spawn(move || again(&c, &b, secs))); }
            for h in hs { h.join().unwrap(); } }
        "losers" => { let k = num(3) as usize; losers(k, &base(k, true), num(4), num(5) as f64, num(6), &a[7]) }
        "slip" => { let k = num(3) as usize; slip(k, &base(k, true), num(4), num(5), &a[6]) }
        "most" => { let k = num(3) as usize; let bs = [base(k, false), base(k, true)]; most(k, &bs, num(4), num(5) as f64, num(6), &a[7]) }
        _ => panic!("see the top of main.rs"),
    }
}
fn runs(k: usize, base: &[Plant; 2], seed: u64, secs: f64, ticks: u64, mode: &str, rate: u64) {
    let mut r = Rng(seed * 104729 + 3); let t0 = Instant::now(); let (mut n, mut faults, mut grew, mut most, mut shown) = (0u64, 0u64, [0u64; 2], [0f64; 2], 0); let mut of = [0u64; 2];
    while t0.elapsed().as_secs_f64() < secs {
        let c = case(&mut r, k, base[0].parts.len(), mode, rate); let (m, mut x) = plant(&c, &base[c.float as usize]);
        let (owed, per) = (2 * c.ask.0 as i64, 3 * (c.ask.1 as i64 + 1)); let (mut d, mut top, mut half, mut sold) = (0i64, 0i64, 0i64, 0i64);
        for t in 0..ticks { x.step(&m); d = (d + owed - per * x.worked as i64).max(0); top = top.max(d); sold += x.sold as i64; if t == ticks / 2 { half = top; } }
        let f = c.float as usize; n += 1; of[f] += 1; faults += x.fault as u64; let b = top as f64 / per as f64; most[f] = most[f].max(b);
        if top > half + per { grew[f] += 1; if shown < 3 { shown += 1; println!("  GROWS {:.0} -> {b:.0}: ask {:?} coal {:?} sand {:?} float {} sold {:.4}/s\n    {}", half as f64 / per as f64, c.ask, c.coal, c.sand, c.float, sold as f64 * 60.0 / ticks as f64, if shown == 1 { line(&c, ticks) } else { String::new() }); } }
    }
    println!("print {k} {mode} rate {rate} seed {seed}: {n} runs of {ticks} ticks; Nominal {} runs, {} grew, most behind {:.0}; Float {} runs, {} grew, most behind {:.0}; faults {faults}", of[0], grew[0], most[0], of[1], grew[1], most[1]);
}

/// How much it makes with all the supply it takes: after TICKS / 4 to settle.
fn most(k: usize, base: &[Plant; 2], seed: u64, secs: f64, ticks: u64, mode: &str) {
    let mut r = Rng(seed * 104729 + 3); let t0 = Instant::now(); let mut all: Vec<(f64, bool, Vec<f64>, String)> = vec![];
    while t0.elapsed().as_secs_f64() < secs {
        let mut c = case(&mut r, k, base[0].parts.len(), mode, 8000); if !mode.contains("exact") { c.coal = (11, 0); c.sand = (30, 0); } let (m, mut x) = plant(&c, &base[c.float as usize]);
        let skip = ticks / 4; let mut n = 0u64; let mut each = vec![0u64; m.parts.len()];
        for t in 0..ticks { x.step(&m); if t >= skip { n += x.worked as u64; for i in 0..each.len() { each[i] += (x.busy >> i & 1) as u64; } } }
        let u = |v: u64| v as f64 / (ticks - skip) as f64; let ovens = m.parts.iter().enumerate().filter(|(_, p)| matches!(p, Part::Oven { .. })).map(|(i, _)| u(each[i])).collect();
        all.push((u(n) * 1.5, c.float, ovens, line(&c, ticks)));
    }
    all.sort_by(|a, b| a.0.partial_cmp(&b.0).unwrap()); let n = all.len();
    for (name, i) in [("least", 0), ("middle", n / 2), ("most", n - 1)] { let v = &all[i]; println!("  {name} {:.5}/s float {} smelters {:?}", v.0, v.1, v.2.iter().map(|x| (x * 1000.0).round() / 1000.0).collect::<Vec<_>>()); }
    println!("print {k} seed {seed}: {n} runs of {ticks} ticks, below 8.0: {}; the least: {}", all.iter().filter(|v| v.0 < 7.99999).count(), all[0].3);
}

fn slip(k: usize, base: &Plant, seed: u64, ticks: u64, mode: &str) {
    let mut r = Rng(seed * 104729 + 3); let mut c = case(&mut r, k, base.parts.len(), mode, 8000); c.float = true; if mode == "full" { c.coal = (11, 0); c.sand = (30, 0); }
    if ticks == 8 { println!("{}", line(&c, ticks)); return; }
    let (m, mut x) = plant(&c, base); let mut out = vec![]; let (mut d, mut top) = (0i64, 0i64);
    for t in 1..=ticks { x.step(&m); d = (d + 16 - 3 * x.worked as i64).max(0); top = top.max(d); if t % (ticks / 8) == 0 { out.push(top / 3); } }
    println!("print {k} seed {seed} {mode} coal {:?} sand {:?}: most behind so far {out:?} fault {}", c.coal, c.sand, x.fault);
}

/// The most behind so far, after every eighth of the run.
fn again(c: &Case, base: &Plant, ticks: u64) {
    let (m, mut x) = plant(c, base); let mut out = vec![]; let (mut d, mut top) = (0i64, 0i64);
    for t in 1..=ticks { x.step(&m); d = (d + 16 - 3 * x.worked as i64).max(0); top = top.max(d); if t % (ticks / 8) == 0 { out.push(top / 3); } }
    println!("print {} float {} coal {:?} sand {:?}, {ticks} ticks: most behind so far {out:?} fault {}\n  orders {:?}\n  counters {:?}", c.k, c.float, c.coal, c.sand, x.fault, c.orders, c.used);
}
fn losers(k: usize, base: &Plant, seed: u64, secs: f64, ticks: u64, mode: &str) {
    let mut r = Rng(seed * 104729 + 3); let t0 = Instant::now(); let (mut n, mut bad) = (0, 0);
    while t0.elapsed().as_secs_f64() < secs {
        let mut c = case(&mut r, k, base.parts.len(), mode, 8000); c.float = true; if mode == "full" { c.coal = (11, 0); c.sand = (30, 0); } let (m, mut x) = plant(&c, base);
        let mut at = [0i64; 4]; let (mut d, mut top) = (0i64, 0i64);
        for t in 1..=ticks { x.step(&m); d = (d + 16 - 3 * x.worked as i64).max(0); top = top.max(d); if t % (ticks / 4) == 0 { at[(4 * t / ticks - 1) as usize] = top / 3; } }
        n += 1; if at[1] > at[0] + 5 && at[2] > at[1] + 5 && at[3] > at[2] + 5 { bad += 1; eprintln!("print {k} {mode} coal {:?} sand {:?} {at:?}", c.coal, c.sand); println!("{}", line(&c, ticks)); }
    }
    eprintln!("print {k} {mode} seed {seed}: {n} orders and supplies of {ticks} ticks, {bad} keep falling behind");
}
