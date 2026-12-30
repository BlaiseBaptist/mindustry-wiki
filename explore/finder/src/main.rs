//! finder box RECIPE K W H [options]: README.md says what each option does.




use finder::{geo, print, recipe::*, search::*, world};

use std::sync::{atomic::{AtomicBool, AtomicU64, AtomicUsize, Ordering::Relaxed}, Mutex};
use std::time::Instant;

fn number(v: &str, d: u64) -> u64 { std::env::var(v).map_or(d, |x| x.parse().unwrap()) }

pub struct Found { pub geos: Vec<geo::Geo>, pub parts: Vec<(Part, bool)>, pub starts: usize, pub nodes: u64, pub ticks: u64, pub fails: [u64; 4], pub complete: bool, pub seconds: f64, /** how much of the tree was seen, each division counted in equal parts */ pub share: f64 }

/// Every print of m machines in the box that passes the runs of `a`.
fn search(r: &Recipe, m: usize, w: i32, h: i32, a: &Ask, order: u64, threads: usize, limit: f64) -> Found {
    let start = Instant::now();
    let geos = geo::geos(r, w, h, m);
    let next = AtomicUsize::new(0);
    let jobs = Mutex::new(vec![]);
    std::thread::scope(|s| for _ in 0..threads { s.spawn(|| loop { let i = next.fetch_add(1, Relaxed); if i >= geos.len() { break; } let mut v = starts(r, &geos[i], i as u32, a); jobs.lock().unwrap().append(&mut v); }); });
    let mut jobs = jobs.into_inner().unwrap();
    // a fixed random order, so that a search that is cut has seen a fair sample
    jobs.sort_by(|a, b| (a.geo, &a.ports).cmp(&(b.geo, &b.ports)));
    world::Rng(7).shuffle(&mut jobs);
    let starts = jobs.len();
    for j in &mut jobs { j.share = 1.0 / starts as f64; }
    let pool = Mutex::new(jobs);
    let (idle, cut) = (AtomicUsize::new(0), AtomicBool::new(false));
    let (nodes, ticks) = (AtomicU64::new(0), AtomicU64::new(0));
    let found = Mutex::new((vec![], [0u64; 4], 0.0f64));
    let most = number("MOST", 2_000_000) as usize;
    std::thread::scope(|s| for _ in 0..threads { s.spawn(|| {
        let mut run = Runner::new(r, &geos, a, order);
        let mut stack: Vec<Part> = vec![];
        let (mut fails, mut n, mut waits, mut mine, mut done) = ([0; 4], 0u64, false, vec![], 0.0f64);
        loop {
            let Some(p) = stack.pop().or_else(|| pool.lock().unwrap().pop()) else {
                if !waits { idle.fetch_add(1, Relaxed); waits = true; }
                if idle.load(Relaxed) == threads { break; }
                std::thread::sleep(std::time::Duration::from_micros(300));
                continue;
            };
            if waits { idle.fetch_sub(1, Relaxed); waits = false; }
            n += 1;
            if n % 1024 == 0 && start.elapsed().as_secs_f64() > limit || mine.len() > most { cut.store(true, Relaxed); }
            if cut.load(Relaxed) { stack.clear(); pool.lock().unwrap().clear(); continue; }
            let (share, before) = (p.share, stack.len());
            if let Some(x) = run.step(p, &mut stack, &mut fails) { mine.push(x); }
            let new = stack.len() - before;
            if new == 0 { done += share; } else { for q in &mut stack[before..] { q.share = share / new as f64; } }
            if stack.len() > 1 && idle.load(Relaxed) > 0 { let k = stack.len() / 2; pool.lock().unwrap().extend(stack.drain(..k)); }
        }
        nodes.fetch_add(n, Relaxed);
        ticks.fetch_add(run.ticks, Relaxed);
        if run.dead > 0 { println!("# {} prints without a way ran and failed", run.dead); }
        let mut f = found.lock().unwrap();
        f.0.append(&mut mine);
        f.2 += done;
        for i in 0..4 { f.1[i] += fails[i]; }
    }); });
    let (parts, fails, share) = found.into_inner().unwrap();
    Found { geos, parts, starts, nodes: nodes.into_inner(), ticks: ticks.into_inner(), fails, complete: !cut.into_inner(), seconds: start.elapsed().as_secs_f64(), share }
}

fn text(g: &geo::Geo, p: &Part) -> String {
    let t: Vec<String> = (0..g.cells.len()).map(|c| format!("{:?}={}", g.cells[c], known(g, p, c).map_or(format!("any of {}", p.dom[c].count_ones()), |t| format!("{t:?}")))).collect();
    let o = |b: u64| (0..g.outer.len()).filter(|i| b >> i & 1 == 1).map(|i| format!("{:?}{}", g.outer[i].2, ["E", "N", "W", "S"][g.outer[i].1 as usize])).collect::<Vec<_>>().join(" ");
    format!("machines {:?} dists {:?} in {} out {} | {}", g.machines, g.dists, p.ports.iter().map(|&x| o(1 << x)).collect::<Vec<_>>().join(","), o(p.yes), t.join(" "))
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let threads = number("THREADS", 4) as usize;
    match a[0].as_str() {
        // box RECIPE K W H, or sweep RECIPE K FROM TO: every box of an area in that range
        "box" | "sweep" => {
            let r = Recipe::load(&a[1]);
            let n = |i: usize| a[i].parse::<i32>().unwrap();
            let k = n(2) as usize;
            let boxes = if a[0] == "box" { vec![(n(3), n(4))] } else {
                (n(3)..=n(4)).flat_map(|s| (r.size..=s).filter(move |h| s % h == 0 && s / h >= *h).map(move |h| (s / h, h))).filter(|b| b.0 * b.1 > k as i32 * r.size * r.size).collect()
            };
            let ask = Ask::new(&r, k as u32, number("QUARTERS", 0) as u32, number("TICKS", 40000) as u32);
            for (w, h) in boxes { for m in k.. {
                if m as i32 * r.size * r.size >= w * h { break; }
                let f = search(&r, m, w, h, &ask, number("ORDER", 0), threads, number("SECONDS", 1 << 40) as f64);
                if m > k && f.geos.is_empty() { break; }
                let open = f.parts.iter().filter(|x| !x.1).count();
                println!("{}\t{k}\t{w}x{h}\t{}\t{m}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{open}\t{}\t{:.1}\t{}", r.name, w * h, ask.quarters, number("ORDER", 0), f.geos.len(), f.starts, f.nodes, f.fails[0], f.fails[1], f.parts.len() - open, if f.complete { "complete".to_string() } else { format!("cut at {:.4}", f.share) }, f.seconds, f.ticks / 1_000_000);
                if std::env::var("COUNT").is_ok() { println!("# stands for {}", f.parts.iter().map(|(p, _)| p.dom.iter().map(|d| d.count_ones() as u128).product::<u128>() << (f.geos[p.geo as usize].outer.len() as u32 - (p.yes | p.no).count_ones())).sum::<u128>()); };
                for (p, sure) in f.parts.iter().take(number("SHOW", 0) as usize) { println!("#   {} {:?} {}", if *sure { "good" } else { "open" }, p.worst, text(&f.geos[p.geo as usize], p)); }
                use std::io::Write; std::io::stdout().flush().unwrap();
            } }
        }
        x => panic!("unknown command {x}"),
    }
}
