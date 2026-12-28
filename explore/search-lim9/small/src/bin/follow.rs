//! follow PRINT.json LOG [--via direct|belt] [--supply F] [--coal F] [--sand F] [--ticks N] [--threads N] [--seconds N] [--limit RUNS]
//! `sim2 drift` (the same `drift::drift`, the same parts of the orders, the same verdicts), but every finished part goes to LOG at once
//! and a new start goes on where LOG ends. Largest open part first. Stops at --seconds and says how much is left.
use sim2::{drift::drift, orders::{Orders, Part}, print::Print, *};
use std::{collections::BTreeMap, io::Write, sync::Mutex, time::Instant};

fn show(p: &Part) -> String { p.0.iter().map(|v| v.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(",")).collect::<Vec<_>>().join(";") }
fn read(s: &str) -> Part { Part(s.split(';').map(|v| v.split(',').filter(|x| !x.is_empty()).map(|x| x.parse().unwrap()).collect()).collect()) }

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let opt = |n: &str| a.iter().position(|x| x == n).map(|i| a[i + 1].clone());
    let num = |n: &str, d: f64| opt(n).map_or(d, |x| x.parse().unwrap());
    let mut p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    if a.iter().any(|x| x == "--fast") { p.fast_outlets(); }
    let o = Options { exact_clock: true, timing: Timing::Float, via: if opt("--via").as_deref() == Some("belt") { Via::Belt } else { Via::Direct },
        supply: num("--supply", 1.0), extra: [num("--sand", 1.0), num("--coal", 1.0)], ..Options::default() };
    let (ticks, threads, seconds, limit) = (num("--ticks", 1e10) as u64, num("--threads", 4.0) as usize, num("--seconds", 60.0), num("--limit", 2e4) as usize);
    let (site, _) = p.site(&o).unwrap();
    let all = Orders::new(&site, &o).unwrap();
    // LOG: P parent / C covered / verdict. Replaying it gives the open parts.
    let mut open: BTreeMap<String, Part> = BTreeMap::new();
    let w = all.whole().unwrap();
    open.insert(show(&w), w);
    let mut seen: BTreeMap<String, (u128, usize, u64, u64, u64, u64)> = BTreeMap::new();
    let mut runs = 0;
    let note = |seen: &mut BTreeMap<String, (u128, usize, u64, u64, u64, u64)>, f: &[&str], n: u128| {
        let g = |i: usize| f[i].parse::<u64>().unwrap();
        let e = seen.entry(f[2].to_string()).or_insert((0, 0, 0, 0, u64::MAX, 0));
        *e = (e.0 + n, e.1 + 1, e.2.max(g(3)), e.3.max(g(4)), e.4.min(g(5)), e.5.max(g(6)));
    };
    for l in std::fs::read_to_string(&a[1]).unwrap_or_default().lines() {
        let f: Vec<&str> = l.split('|').collect();
        if f.len() < 8 { continue; } // a line cut off by a stop
        let (part, cov) = (open.remove(f[0]).expect("log fits the print and options"), read(f[1]));
        for r in part.without(&cov) { open.insert(show(&r), r); }
        note(&mut seen, &f, cov.count());
        runs += 1;
    }
    let log = std::fs::OpenOptions::new().create(true).append(true).open(&a[1]).unwrap();
    let start = Instant::now();
    let st = Mutex::new((open, seen, runs, 0usize, log, BTreeMap::<String, Part>::new()));
    std::thread::scope(|s| for _ in 0..threads { s.spawn(|| loop {
        let (key, part) = {
            let mut g = st.lock().unwrap();
            if g.2 + g.3 >= limit || start.elapsed().as_secs_f64() > seconds || g.0.is_empty() && g.3 == 0 { break; }
            let Some(k) = g.0.iter().max_by_key(|(_, p)| p.count()).map(|(k, _)| k.clone()) else { drop(g); std::thread::sleep(std::time::Duration::from_millis(5)); continue };
            let p = g.0.remove(&k).unwrap();
            g.3 += 1;
            g.5.insert(k.clone(), p.clone());
            (k, p)
        };
        let mut d = drift(all.first(&part), ticks, 200_000_000, false);
        let cov = all.covered(&part, &d.end.take().unwrap());
        let late = d.idle_after(d.ticks / 2);
        let verdict = match (&d.repeat, d.leak) {
            (Some(r), Some(_)) if r.leaked > 0 => "LEAK: coal or sand leaves for ever, repeats exactly",
            (None, Some(_)) => "LEAK",
            (Some(r), Some(_)) if r.idle.iter().all(|&i| i == 0) => "LEAK: only at first",
            (Some(r), _) if r.idle.iter().all(|&i| i == 0) => "repeats exactly without pauses",
            (Some(_), _) => "RETURN: repeats exactly with pauses",
            _ if late == 0 => "no pause in the second half",
            _ => "RETURN: still pauses in the second half",
        };
        let l = format!("{key}|{}|{verdict}|{}|{late}|{}|{}|{}", show(&cov), d.idle_after(6000), d.ticks, d.pauses.last().map_or(0, |p| p.0), d.simulated);
        let mut g = st.lock().unwrap();
        writeln!(g.4, "{l}").unwrap();
        g.3 -= 1; g.2 += 1;
        g.5.remove(&key);
        for r in part.without(&cov) { g.0.insert(show(&r), r); }
        note(&mut g.1, &l.split('|').collect::<Vec<_>>(), cov.count());
    }); });
    let g = st.into_inner().unwrap();
    let left: u128 = g.0.values().map(|p| p.count()).sum();
    println!("{}: {} orders in {} runs, {left} left open, supply {} coal {} sand {} {:?}, {:.0}s", a[0].rsplit('/').next().unwrap(), all.count(), g.2, o.supply, o.extra[1], o.extra[0], o.via, start.elapsed().as_secs_f64());
    for (v, (n, runs, lost, late, least, last)) in &g.1 { println!("  {v}: {n} in {runs} runs; at most {lost} ticks lost after tick 6000, {late} in the second half, last pause at {last}; {least} ticks or more"); }
}
