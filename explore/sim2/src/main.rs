//! sim2 run [options] design.json...      measure like tests/model-banks.mjs (default 1200 s)
//! sim2 forever [options] design.json...  find the repeating state (Nominal timing, exact feeds)
//! sim2 orders [options] design.json...   try every neighbor order and start of the unloaders'
//!                                        counters, or --count random ones if above --limit
//! sim2 drift [options] design.json...   Float timing for --ticks N (default 1e9), skipping what repeats:
//!                                        do pauses keep coming back? All orders,
//!                                        in parts that behave the same, at most --limit runs
//! sim2 cases [options] design.json...    write cases for game/Compare.java
//! sim2 fuzz [options]                    the same for random prints (--seed, --count)
//! sim2 show [options] cases.txt NAME T   print the state after tick T of a case
//! sim2 uneven [options] design.json...   --count runs of --ticks N (default 1e6), each with another uneven supply,
//!                                        order, start of the counters and timing: how much time is lost?
//! sim2 speed [options] design.json...    ticks a second
//! Options: --seconds N, --ticks N, --timing float|nominal, --feed float|exact|SEED (uneven), --via direct|belt,
//! --supply F, --coal F, --sand F, --lead F, --neighbors placed|reversed|SEED, --tiles placed|reversed|SEED (the placement order),
//! --counters zero|SEED, --clock TICKS, --power last|first, --json, --wide,
//! --fast (titanium conveyors for the plain ones outside the print, which take its silicon away),
//! --past-leaks (drift goes on after coal or sand got out, to find what repeats),
//! --order N,N,... (for run and cases: one way for each choice, as sim2 drift prints them)
//! --mix (fuzz with random neighbors, counters, clock and power order)
use sim2::orders::Orders;
use sim2::print::{self, item_name, Print};
use sim2::*;
use std::fmt::Write;

mod cases;

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    if args.is_empty() {
        return eprintln!("{}", include_str!("main.rs").lines().take_while(|l| l.starts_with("//!")).map(|l| &l[3..]).collect::<Vec<_>>().join("\n"));
    }
    let command = args.remove(0);
    let mut o = Options::default();
    let (mut seconds, mut ticks, mut json, mut seed, mut count, mut wide) = (1200, None, false, 1, 100, false);
    let (mut limit, mut tiles, mut mix) = (20_000, Neighbors::Placed, false);
    let (mut one, mut fast, mut past) = (None, false, false);
    let mut files = vec![];
    let mut it = args.into_iter();
    while let Some(a) = it.next() {
        let mut value = || it.next().unwrap_or_else(|| die(&format!("{a} needs a value")));
        match a.as_str() {
            "--seconds" => seconds = number(&value()),
            "--ticks" => ticks = Some(number(&value())),
            "--seed" => seed = number(&value()),
            "--count" => count = number(&value()),
            "--supply" => o.supply = value().parse().unwrap_or_else(|_| die("bad --supply")),
            "--coal" => o.extra[COAL as usize] = value().parse().unwrap_or_else(|_| die("bad --coal")),
            "--lead" => o.extra[LEAD as usize] = value().parse().unwrap_or_else(|_| die("bad --lead")),
            "--sand" => o.extra[SAND as usize] = value().parse().unwrap_or_else(|_| die("bad --sand")),
            "--timing" => o.timing = if value() == "nominal" { Timing::Nominal } else { Timing::Float },
            "--feed" => {
                o.feed = match value().as_str() {
                    "float" => FeedCount::Float,
                    "exact" => FeedCount::Exact,
                    n => FeedCount::Uneven(number(n)),
                }
            }
            "--via" => o.via = if value() == "belt" { Via::Belt } else { Via::Direct },
            "--neighbors" => o.neighbors = order(&value()),
            "--tiles" => tiles = order(&value()),
            "--counters" => {
                o.counters = match value().as_str() {
                    "zero" => Counters::Zero,
                    n => Counters::Random(number(n)),
                }
            }
            "--clock" => o.clock = number(&value()) as i64,
            "--power" => o.power_first = value() == "first",
            "--limit" => limit = number(&value()),
            "--order" => one = Some(value().split(',').map(|n| number(n) as usize).collect::<Vec<_>>()),
            "--fast" => fast = true,
            "--past-leaks" => past = true,
            "--mix" => mix = true,
            "--json" => json = true,
            "--wide" => wide = true,
            _ if a.starts_with("--") => die(&format!("unknown option {a}")),
            _ => files.push(a),
        }
    }
    match command.as_str() {
        "run" | "forever" | "uneven" | "speed" | "orders" | "drift" => {
            let mut bad = false;
            for f in &files {
                let result = load(f).map(|p| {
                    let mut p = p.reordered(tiles);
                    if fast {
                        p.fast_outlets();
                    }
                    p
                }).and_then(|p| match command.as_str() {
                    "drift" => drifts(f, &p, &o, ticks.unwrap_or(1_000_000_000), limit as usize, past),
                    "orders" => orders(f, &p, &o, seconds, ticks.unwrap_or(4_000_000), limit, count),
                    "run" => run(f, &p, &o, seconds, json, &one),
                    "uneven" => uneven(f, &p, &o, ticks.unwrap_or(1_000_000), seed, count),
                    "speed" => speed(&p, &o, ticks.unwrap_or(5_000_000)),
                    _ => forever(f, &p, &o, ticks.unwrap_or(4_000_000)),
                });
                match result {
                    Ok(ok) => bad |= !ok,
                    Err(e) => {
                        println!("{f}: error: {e}");
                        bad = true;
                    }
                }
            }
            std::process::exit(bad as i32);
        }
        "cases" => {
            for f in &files {
                let mut p = load(f).unwrap_or_else(|e| die(&e)).reordered(tiles);
                if fast {
                    p.fast_outlets();
                }
                match p.site(&o) {
                    Ok((site, _)) => print!("{}", match &one {
                        None => cases::write(f, &site, &o, ticks.unwrap_or(3000)),
                        Some(ways) => cases::write_world(f, &site, chosen(&site, &o, ways), &o, ticks.unwrap_or(3000)),
                    }),
                    Err(e) => eprintln!("{f}: skipped: {e}"),
                }
            }
        }
        "fuzz" => {
            for n in seed..seed + count {
                let site = cases::random(n, wide);
                if mix {
                    o.neighbors = Neighbors::Shuffled(n);
                    o.counters = Counters::Random(n);
                    o.power_first = n % 2 == 0;
                    // Around the powers of two where the float clock gets coarser.
                    o.clock = [0, 1 << 24, 1 << 25, 1 << 26, 12_345_678][n as usize % 5] - if n % 3 == 0 { 700 } else { 0 };
                    o.clock = o.clock.max(0);
                }
                print!("{}", cases::write(&format!("fuzz-{n}{}", if wide { "-wide" } else { "" }), &site, &o, ticks.unwrap_or(1500)));
            }
        }
        "show" => print!("{}", cases::show(&std::fs::read_to_string(&files[0]).unwrap(), &files[1], number(&files[2]))),
        _ => die(&format!("unknown command {command}")),
    }
}

fn die(text: &str) -> ! {
    eprintln!("{text}");
    std::process::exit(2)
}
fn order(s: &str) -> Neighbors {
    match s {
        "placed" => Neighbors::Placed,
        "reversed" => Neighbors::Reversed,
        n => Neighbors::Shuffled(number(n)),
    }
}
fn number(s: &str) -> u64 {
    s.parse().unwrap_or_else(|_| die(&format!("not a number: {s}")))
}
fn load(f: &str) -> Result<Print, String> {
    Print::parse(&std::fs::read_to_string(f).map_err(|e| e.to_string())?)
}

fn chosen(site: &Site, o: &Options, ways: &[usize]) -> World {
    let all = Orders::new(site, o).unwrap_or_else(|e| die(&e));
    if ways.len() != all.choices().len() || ways.iter().zip(all.choices()).any(|(&w, c)| w as u128 >= c.2) {
        die(&format!("--order needs a way for each of the choices {:?}", all.choices()));
    }
    all.first(&orders::Part(ways.iter().map(|&w| vec![w]).collect()))
}

fn run(f: &str, p: &Print, o: &Options, seconds: u64, json: bool, one: &Option<Vec<usize>>) -> Result<bool, String> {
    let r = match one {
        None => p.measure(o, seconds)?,
        Some(ways) => {
            let (site, notes) = p.site(o)?;
            p.measure_world(&site, &notes, chosen(&site, o, ways), o, seconds)
        }
    };
    let list = |v: &[f64]| v.iter().map(|x| format!("{x:.4}")).collect::<Vec<_>>().join(", ");
    let ((w, h), cost) = (p.size(), p.cost());
    if json {
        let quoted = |s: &str| format!("\"{}\"", s.replace('\\', "\\\\").replace('"', "\\\""));
        let inlets: Vec<String> = r.inlets.iter().map(|i| format!("{{\"item\":\"{}\",\"asked\":{},\"fed\":{:.4}}}", item_name(i.0), i.1, i.2)).collect();
        println!("{{\"file\":{},\"name\":{},\"status\":\"{}\",\"width\":{w},\"height\":{h},\"cost\":{cost},\"rate\":{:.4},\"want\":{},\"outlets\":[{}],\"smelters\":[{}],\"idle\":{:?},\"pauses\":{},\"inlets\":[{}],\"problems\":[{}]}}",
            quoted(f), quoted(&p.name), r.status, r.rate, p.want, list(&r.outlets), list(&r.smelters), r.idle, format!("{:?}", r.pauses).replace('(', "[").replace(')', "]"), inlets.join(","),
            r.problems.iter().map(|s| quoted(s)).collect::<Vec<_>>().join(","));
    } else {
        let mut s = format!("{f}: {}, {:.4} silicon/s (want {}), {w}x{h}, cost {cost}\n", r.status, r.rate, p.want);
        writeln!(s, "  smelters {}   outlets {}", list(&r.smelters), list(&r.outlets)).unwrap();
        writeln!(s, "  ticks stood still in the second half {:?}, (tick, smelter) after tick 6000 {:?}", r.idle, r.pauses).unwrap();
        for i in &r.inlets {
            writeln!(s, "  inlet {}: {:.4}/s of {}", item_name(i.0), i.2, i.1).unwrap();
        }
        r.problems.iter().for_each(|x| writeln!(s, "  problem: {x}").unwrap());
        print!("{s}");
    }
    Ok(r.status == "ok")
}

fn forever(f: &str, p: &Print, o: &Options, limit: u64) -> Result<bool, String> {
    let r = p.forever(o, limit)?;
    println!("{f}: {} for ever (Nominal): from tick {} every {} ticks crafts {:?}, silicon out {}, fed {:?}{}",
        if r.full() { "FULL SPEED" } else { "not full speed" }, r.start, r.ticks, r.crafts, r.silicon, r.fed,
        if r.foreign { ", coal or sand got out" } else { "" });
    Ok(r.full())
}

/// The most ticks the crafters stood still, together, by the time a quarter, half and all of the run was over.
/// If a print keeps up, some constant bounds this however long it runs.
fn uneven(f: &str, p: &Print, o: &Options, ticks: u64, seed: u64, count: u64) -> Result<bool, String> {
    use std::sync::{atomic::{AtomicU64, Ordering::Relaxed}, Mutex};
    let next = AtomicU64::new(seed);
    let worst = Mutex::new(([(0, 0); 3], None, 0));
    p.world(o)?;
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| loop {
                let n = next.fetch_add(1, Relaxed);
                if n >= seed + count {
                    break;
                }
                let o = Options {
                    feed: FeedCount::Uneven(n),
                    neighbors: Neighbors::Shuffled(n),
                    counters: Counters::Random(n),
                    timing: if n % 2 == 0 { Timing::Float } else { Timing::Nominal },
                    via: if n % 4 < 2 { Via::Direct } else { Via::Belt },
                    ..o.clone()
                };
                let p = if n % 8 < 4 { p.reordered(Neighbors::Shuffled(n)) } else { p.clone() };
                let mut w = p.world(&o).unwrap();
                let mut lost = [0; 3];
                for t in 1..=ticks {
                    w.tick();
                    for (k, part) in [4, 2, 1].into_iter().enumerate() {
                        if t == ticks / part {
                            lost[k] = w.idle().iter().sum();
                        }
                    }
                }
                let mut worst = worst.lock().unwrap();
                for k in 0..3 {
                    worst.0[k] = worst.0[k].max((lost[k], n));
                }
                worst.2 = worst.2.max(lost[2] - lost[1]);
                if w.leaked() > 0 && worst.1.is_none() {
                    worst.1 = Some(n);
                }
            });
        }
    });
    let (lost, leak, late) = worst.into_inner().unwrap();
    println!("{f}: {count} uneven runs of {ticks} ticks: most ticks lost (run) {:?} after a quarter, half, all; at most {late} in the second half{}", lost, leak.map_or(String::new(), |n| format!("; LEAK in run {n}")));
    Ok(leak.is_none())
}

fn speed(p: &Print, o: &Options, ticks: u64) -> Result<bool, String> {
    let mut w = p.world(o)?;
    let t = std::time::Instant::now();
    (0..ticks).for_each(|_| w.tick());
    println!("{}: {:.2} million ticks/s, {} silicon", p.name, ticks as f64 / t.elapsed().as_secs_f64() / 1e6, w.product());
    Ok(true)
}

fn orders(f: &str, p: &Print, o: &Options, seconds: u64, ticks: u64, limit: u64, count: u64) -> Result<bool, String> {
    use std::collections::BTreeMap;
    use std::sync::{atomic::{AtomicU64, Ordering::Relaxed}, Mutex};
    let (site, notes) = p.site(o)?;
    let all = Orders::new(&site, o)?;
    let every = all.count() <= limit as u128;
    let runs = if every { all.count() as u64 } else { count };
    let next = AtomicU64::new(0);
    // Status: how often, the first, and the lowest rate.
    let seen = Mutex::new(BTreeMap::<String, (u64, u64, f64)>::new());
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| loop {
                let n = next.fetch_add(1, Relaxed);
                if n >= runs {
                    break;
                }
                let w = if every { all.world(n as u128) } else { all.sample(n) };
                let (status, rate) = if o.timing == Timing::Nominal {
                    match print::cycle(w, ticks) {
                        Ok(r) => (if r.full() { "full speed for ever" } else { "not full speed" }, r.silicon as f64 * 60.0 / r.ticks as f64),
                        Err(_) => ("no repeat found", 0.0),
                    }
                } else {
                    let r = p.measure_world(&site, &notes, w, o, seconds);
                    // A print that runs at full speed for ever never pauses.
                    (if r.status == "ok" && !r.pauses.is_empty() { "ok, but smelters paused" } else { r.status }, r.rate)
                };
                let mut seen = seen.lock().unwrap();
                let e = seen.entry(status.into()).or_insert((0, n, rate));
                *e = (e.0 + 1, e.1.min(n), e.2.min(rate));
            });
        }
    });
    let seen = seen.into_inner().unwrap();
    println!("{f}: {} {runs} of {} orders{}", if every { "all" } else { "random" }, all.count(),
        if o.timing == Timing::Nominal { ", Nominal timing".into() } else { format!(", {seconds} s each") });
    for (status, (n, first, rate)) in &seen {
        println!("  {status}: {n}, first {first}, lowest rate {rate:.4}");
    }
    Ok(seen.keys().all(|s| s == "ok" || s == "full speed for ever"))
}

fn drifts(f: &str, p: &Print, o: &Options, ticks: u64, runs: usize, past: bool) -> Result<bool, String> {
    use std::collections::BTreeMap;
    let o = Options { exact_clock: o.clock == 0, timing: Timing::Float, ..o.clone() };
    let (site, _) = p.site(&o)?;
    let all = Orders::new(&site, &o)?;
    let (runs, left) = drift::sweep(&all, ticks, 200_000_000, runs, past)?;
    let left: u128 = left.iter().map(|p| p.count()).sum();
    println!("{f}: {} orders in {} runs, {left} left open, supply {} coal {} sand {} {:?}{}, clock {}", all.count(), runs.len(),
        o.supply, o.extra[COAL as usize], o.extra[SAND as usize], o.via, if p.outside.iter().all(|t| t.block != Block::Conveyor) { "" } else { ", plain belts outside" }, if o.clock == 0 { "exact".into() } else { format!("from {}", o.clock) });
    // Verdict: how often, the first, most ticks lost, most in the second half, least length, last pause
    let mut seen = BTreeMap::<String, (u128, usize, u64, u64, u64, u64)>::new();
    for (part, d) in &runs {
        let late = d.idle_after(d.ticks / 2);
        let verdict = match (&d.repeat, d.leak) {
            (Some(r), Some(_)) if r.leaked > 0 => "LEAK: coal or sand leaves for ever, repeats exactly".into(),
            (None, Some(_)) => String::from("LEAK"),
            (Some(r), Some(_)) if r.idle.iter().all(|&i| i == 0) => "LEAK: only at first".into(),
            (Some(r), _) if r.idle.iter().all(|&i| i == 0) => "proved: repeats exactly without pauses".into(),
            (Some(_), _) => format!("RETURN: repeats exactly with pauses{}", if d.leak.is_some() { ", leaks before" } else { "" }),
            _ if late == 0 => "no pause in the second half".into(),
            _ => String::from("RETURN: still pauses in the second half"),
        };
        let e = seen.entry(verdict).or_insert((0, 0, 0, 0, u64::MAX, 0));
        *e = (e.0 + part.count(), e.1 + 1, e.2.max(d.idle_after(6000)), e.3.max(late), e.4.min(d.ticks), e.5.max(d.pauses.last().map_or(0, |p| p.0)));
    }
    for (v, (n, runs, lost, late, least, last)) in &seen {
        println!("  {v}: {n} in {runs} runs; at most {lost} ticks lost after tick 6000, {late} in the second half, last pause at {last}; {least} ticks or more");
    }
    // For example one that repeats, if any.
    if let Some((part, d)) = runs.iter().filter(|(_, d)| (past || d.leak.is_none()) && (d.idle_after(d.ticks / 2) > 0 || d.repeat.as_ref().is_some_and(|r| r.leaked > 0 || r.idle.iter().any(|&i| i > 0)))).max_by_key(|(_, d)| d.repeat.is_some()) {
        let ways: Vec<String> = part.0.iter().map(|w| w[0].to_string()).collect();
        println!("  for example --order {}: (tick, smelter, ticks) {:?}{}", ways.join(","), d.pauses.iter().filter(|p| p.0 > 6000).take(8).collect::<Vec<_>>(),
            d.repeat.as_ref().map_or(String::new(), |r| format!(", from tick {} on every {} ticks the same: smelters stand still {:?}, {} coal and sand and {} silicon leave", r.start, r.ticks, r.idle, r.leaked, r.silicon)));
    }
    Ok(left == 0 && !seen.keys().any(|v| v.starts_with("RETURN") || v.starts_with("LEAK")))
}
