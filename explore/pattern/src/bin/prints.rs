#[path = "../blocks.rs"]
mod blocks;
#[path = "../print.rs"]
mod print;
use blocks::*;
use print::*;
use std::io::Write;

/// A design file: rows of text, then lines `in coal|sand x y side`, `out x y side`, `to x y x2 y2`.
pub fn load(path: &str) -> Print {
    let s = std::fs::read_to_string(path).unwrap();
    let (mut rows, mut ins, mut br, mut outs) = (vec![], vec![], vec![], vec![]);
    for l in s.lines() {
        let f: Vec<&str> = l.split_whitespace().collect();
        if f.is_empty() || l.starts_with('#') { continue }
        match f[0] {
            "in" => ins.push(Inlet { item: ITEM.iter().position(|i| *i == f[1]).unwrap() as u8, x: f[2].parse().unwrap(), y: f[3].parse().unwrap(), from: SIDE.iter().position(|i| *i == f[4]).unwrap() as u8 }),
            "out" => outs.push(Outlet { x: f[1].parse().unwrap(), y: f[2].parse().unwrap(), side: SIDE.iter().position(|i| *i == f[3]).unwrap() as u8 }),
            "to" => { let v: Vec<i32> = f[1..].iter().map(|x| x.parse().unwrap()).collect(); br.push(((v[0], v[1]), (v[2], v[3]))) }
            _ => rows.push(l.to_string()),
        }
    }
    Print::parse(&rows, &br, ins, outs)
}

fn show(p: &Print) {
    for r in p.rows() { println!("  {r}") }
    println!("  k={} {}x{}={} cost {} power {} ports-ok {}", p.k(), p.w, p.h, p.w * p.h, p.cost(), p.all_power(), p.legal_inlets());
    let (n, t) = (std::env::var("ORDERS").map_or(200, |v| v.parse().unwrap()), std::env::var("SECS").map_or(1200, |v| v.parse::<u64>().unwrap()));
    // threads over the orders
    let bad: Vec<String> = std::thread::scope(|s| {
        let h: Vec<_> = (0..4u64).map(|j| s.spawn(move || judge(p, 1000 + j * n / 4..1000 + (j + 1) * n / 4, t * 60, false))).collect();
        h.into_iter().flat_map(|h| h.join().unwrap()).collect()
    });
    println!("  sim2, 5 supplies x {n} random orders and counters, {t} s: {}", if bad.is_empty() { "no returning pauses".into() } else { format!("{} fail: {}", bad.len(), bad[0]) });
}

/// Per supply, how long each smelter stands still in four quarters of `ticks`.
fn idle(p: &Print, ticks: u64) {
    for (n, r) in supplies(p).into_iter().take(if ticks < 100_000 { 1 } else { 5 }) {
        let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
        let s = site(&to_sim2(p, &r), &opt).unwrap();
        let mut w = sim2::orders::Orders::new(&s, &opt).unwrap().sample(0);
        let mut was = w.idle();
        for q in 0..4 {
            let sold = w.delivered(SIL);
            let mut held = vec![[0u64; 2]; p.k()];
            for t in 0..ticks / 4 { w.tick(); if t % 50 == 0 { for i in 0..p.k() { let h = w.holds(i); held[i][0] += h[0] as u64; held[i][1] += h[1] as u64; } } }
            println!("   mean sand/coal {}", held.iter().map(|h| format!("{:.0}/{:.0}", h[0] as f64 * 200.0 / ticks as f64, h[1] as f64 * 200.0 / ticks as f64)).collect::<Vec<_>>().join(" "));
            let now = w.idle();
            println!("{n:10} q{q} silicon {:.3} idle {:?}", (w.delivered(SIL) - sold) as f64 * 240.0 / ticks as f64, now.iter().zip(&was).map(|(a, b)| a - b).collect::<Vec<_>>());
            was = now;
        }
    }
    println!("{:?}", p.tiles.iter().filter(|t| t.k == K::Smelter).map(|t| (t.x, t.y)).collect::<Vec<_>>());
}

/// `drifts` for random orders of every supply, on 4 threads.
fn drift(p: &Print) {
    let var = |n: &str, d: u64| std::env::var(n).map_or(d, |v| v.parse().unwrap());
    let (n, limit, budget) = (var("ORDERS", 20), var("TICKS", 1_000_000_000), var("BUDGET", 5_000_000));
    for (name, r) in supplies(p) {
        let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
        let all = sim2::orders::Orders::new(&site(&to_sim2(p, &r), &opt).unwrap(), &opt).unwrap();
        let next = std::sync::atomic::AtomicU64::new(0);
        let out = std::sync::Mutex::new((vec![], vec![]));
        std::thread::scope(|s| for _ in 0..4 { s.spawn(|| loop {
            let o = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            if o >= n { break }
            let r = drifts(all.sample(o), limit, budget);
            let mut l = out.lock().unwrap();
            match r { Ok(t) => l.0.push(t), Err(e) => l.1.push(format!("order {o}: {e}")) }
        }); });
        let (good, bad) = out.into_inner().unwrap();
        println!("  {name:10} {} of {n} orders: pauses end, the last at tick {}{}", good.len(), good.iter().max().unwrap_or(&0), bad.first().map_or(String::new(), |b| format!("; {b}")));
    }
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a.get(1).map_or(false, |c| c == "idle") { return idle(&load(&a[2]), a[3].parse().unwrap()) }

    let a: Vec<String> = std::env::args().skip(1).collect();
    match a[0].as_str() {
        // show FILE.. ; json OUTDIR FILE..
        "show" => for f in &a[1..] { println!("{f}"); show(&load(f)) },
        "drift" => for f in &a[1..] { println!("{f}"); drift(&load(f)) },
        "json" => for f in &a[2..] {
            let p = load(f);
            let base = std::path::Path::new(f).file_stem().unwrap().to_str().unwrap();
            for (tag, r) in supplies(&p).into_iter().take(4) {
                let tag = tag.replace(' ', "-").replace("+50%", "plus50");
                let t = format!("{base}-{tag}");
                std::fs::File::create(format!("{}/{t}.json", a[1])).unwrap().write_all(p.json(&format!("{t}: {} smelters, {}x{}", p.k(), p.w, p.h), &r).as_bytes()).unwrap();
            }
        },
        _ => {}
    }
}
