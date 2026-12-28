//! search MODE ORDERS SPEEDCAP STOP [JOBS] < grids      (JOBS: random sample of the configs)
//! For every static solution (one grid per line, rows top first, '/' between): every inlet
//! choice, every side, belt speeds and tile orders. MODE:
//!   exact    1.5 coal and 3 sand per smelter, every split in sixths of a belt share
//!   ample    every inlet at its belt's capacity (5/s conveyor, 10/s titanium)
//!   nominal  as exact, but judged by Nominal timing alone (the old rule)
//! SPEEDCAP: at most this many speed assignments (all when 2^belts fits, else both uniform ones
//! and random ones). STOP: stop a grid after this many working configs.
//! Prints per grid: grid # tried # working # complete # silicon-on-feed,short,wrong # config;config
use fast::{print::*, *};
use std::io::BufRead;
use std::sync::{atomic::*, Mutex};

fn comps(n: u64, parts: usize) -> Vec<Vec<u64>> {
    if parts == 1 { return vec![vec![n]]; }
    let mut v = vec![];
    for a in 1..=n.saturating_sub(parts as u64 - 1) { for mut r in comps(n - a, parts - 1) { r.insert(0, a); v.push(r); } }
    v
}

fn product<T: Clone>(xs: &[Vec<T>]) -> Vec<Vec<T>> {
    xs.iter().fold(vec![vec![]], |acc, x| acc.iter().flat_map(|a| x.iter().map(move |b| { let mut c = a.clone(); c.push(b.clone()); c })).collect())
}

/// Every choice of inlets (belt, item, side, share) that gives k smelters both items.
fn choices(p: &Print, k: usize, exact: bool, cap: usize) -> (Vec<Vec<Inlet>>, bool) {
    let mut per: Vec<Vec<Vec<Inlet>>> = vec![];
    for (s, spots) in p.spots() {
        let mut opts: Vec<Vec<Inlet>> = vec![];
        if p.powered(s) {
            for m in 0..3usize.pow(spots.len() as u32) {
                let lab: Vec<(usize, u8)> = spots.iter().enumerate().filter_map(|(i, &b)| match m / 3usize.pow(i as u32) % 3 { 0 => None, x => Some((b, x as u8 - 1)) }).collect();
                let nc = lab.iter().filter(|l| l.1 == 0).count();
                let ns = lab.len() - nc;
                if nc == 0 || ns == 0 || nc > 6 || ns > 12 { continue; }
                let sides = product(&lab.iter().map(|l| p.froms(l.0)).collect::<Vec<_>>());
                let (cc, cs) = if exact { (comps(6, nc), comps(12, ns)) } else { (vec![vec![0; nc]], vec![vec![0; ns]]) };
                for sd in &sides { for a in &cc { for b in &cs {
                    let (mut ia, mut ib) = (a.iter(), b.iter());
                    opts.push(lab.iter().zip(sd).map(|(l, &from)| Inlet { b: l.0, item: l.1, from, num: *(if l.1 == 0 { ia.next() } else { ib.next() }).unwrap(), den: 240 }).collect());
                } } }
            }
        }
        opts.sort_by_key(|o| o.len());
        per.push(opts);
    }
    let fed: Vec<&Vec<Vec<Inlet>>> = per.iter().filter(|o| !o.is_empty()).collect();
    if fed.len() < k { return (vec![], true); }
    // More smelters than k never happens in the boxes searched (checked by the caller).
    let total: f64 = fed.iter().map(|o| o.len() as f64).product();
    if total <= cap as f64 {
        let v = product(&fed.into_iter().cloned().collect::<Vec<_>>());
        return (v.into_iter().map(|c| c.concat()).collect(), true);
    }
    let mut r = Rng(12345);
    ((0..cap).map(|_| fed.iter().flat_map(|o| o[r.below(o.len())].clone()).collect()).collect(), false)
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let mode = a[1].clone();
    let (nord, scap, stop): (usize, usize, usize) = (a[2].parse().unwrap(), a[3].parse().unwrap(), a[4].parse().unwrap());
    let cap: usize = a.get(5).map_or(usize::MAX, |x| x.parse().unwrap());
    let grids: Vec<String> = std::io::stdin().lock().lines().map(|l| l.unwrap()).filter(|l| !l.is_empty()).collect();
    let next = AtomicUsize::new(0);
    let out = Mutex::new(());
    std::thread::scope(|sc| { for _ in 0..4 { sc.spawn(|| loop {
        let g = next.fetch_add(1, Ordering::Relaxed);
        if g >= grids.len() { break; }
        let p = Print::parse(&grids[g]);
        let k = p.of(Kind::Smelter).len();
        let belts = p.of(Kind::Belt);
        let exact = mode != "ample";
        let (ch, mut complete) = choices(&p, k, exact, 4000);
        let mut r = Rng(777);
        let speeds: Vec<u64> = if (belts.len() as u32) < 20 && 1usize << belts.len() <= scap { (0..1u64 << belts.len()).collect() } else {
            complete = false;
            let mut v = vec![0, (1u64 << belts.len()) - 1];
            while v.len() < scap { v.push(r.next() & ((1u64 << belts.len()) - 1)); }
            v
        };
        let ords = orders(&p, nord.saturating_sub(4), 99);
        let ords = &ords[..nord.min(ords.len())];
        let mut jobs: Vec<(u32, u32, u32)> = vec![];
        for i in 0..ch.len() { for j in 0..speeds.len() { for o in 0..ords.len() { jobs.push((i as u32, j as u32, o as u32)); } } }
        r.shuffle(&mut jobs);
        if jobs.len() > cap { jobs.truncate(cap); complete = false; }
        let (mut tried, mut works, mut why) = (0u64, vec![], [0u64; 3]);
        for (i, j, o) in jobs {
            let mut fast = vec![false; p.blocks.len()];
            for (n, &b) in belts.iter().enumerate() { fast[b] = speeds[j as usize] >> n & 1 == 1; }
            let mut inlets = ch[i as usize].clone();
            if !exact { for q in &mut inlets { q.num = 1; q.den = if fast[q.b] { 6 } else { 12 }; } }
            let c = Config { inlets, fast, order: ords[o as usize].clone() };
            tried += 1;
            let kk = k as u64;
            let res = if mode == "nominal" {
                let m = p.compile(&c, Timing::Nominal);
                m.run(&mut m.start(), 12000, 1000, kk)
            } else {
                let m = p.compile(&c, Timing::Float);
                m.run(&mut m.start(), 12000, 1000, kk).and_then(|_| {
                    if exact { let m = p.compile(&c, Timing::Drift); m.run(&mut m.start(), 2_000_000, 10000, kk) }
                    else { m.run(&mut m.start(), 200_000, 10000, kk) }
                })
            };
            match res {
                Ok(_) => { works.push(p.show(&c)); if works.len() >= stop { break; } }
                Err((Fail::SiliconOnFeed, _)) => why[0] += 1,
                Err((Fail::Short, _)) => why[1] += 1,
                Err((Fail::WrongItemOut, _)) => why[2] += 1,
            }
        }
        let _l = out.lock().unwrap();
        println!("{}#{}#{}#{}#{},{},{}#{}", p.grid, tried, works.len(), complete, why[0], why[1], why[2], works.join("@"));
    }); } });
}
