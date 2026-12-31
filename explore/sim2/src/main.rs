//! sim2 run [options] design.json...      measure like tests/model-banks.mjs (default 1200 s)
//! sim2 forever [options] design.json...  find the repeating state (Nominal timing, exact feeds)
//! sim2 orders [options] design.json...   try every neighbor order and start of the unloaders'
//!                                        counters, or --count random ones if above --limit
//! sim2 drift [options] design.json...   Float timing for --ticks N (default 1e9), skipping what repeats:
//!                                        do pauses keep coming back? All orders,
//!                                        in parts that behave the same, at most --limit runs
//! sim2 adversary [options] design.json...  irregular supply that tries to make it fall behind: --count beams, each
//!                                        with other neighbor orders, then --stages one after the other from
//!                                        the worst state. With --ticks N a failure is written as a case
//! sim2 lumps [options] design.json...    supply in lumps with long pauses, each inlet by itself, then several: does the
//!                                        print get back to full speed? With the tiles as placed, reversed and in --count
//!                                        random orders. With --ticks N a failure is written as a case
//! sim2 split [options] design.json...    whether it never can, exactly, one item at a time, for every update order,
//!                                        neighbor order and both timings, if each supply line serves one item
//! sim2 cases [options] design.json...    write cases for game/Compare.java
//! sim2 fuzz [options]                    the same for random prints (--seed, --count)
//! sim2 show [options] cases.txt NAME T   print the state after tick T of a case
//! sim2 speed [options] design.json...    ticks a second
//! Options: --seconds N, --ticks N, --timing float|nominal, --feed float|exact, --via direct|belt,
//! --supply F, --coal F, --sand F, --extra ITEM=F (more or less of one item), --neighbors placed|reversed|SEED, --tiles placed|reversed|SEED (the placement order),
//! --counters zero|SEED, --clock TICKS, --power last|first, --json, --wide,
//! --fast (titanium conveyors for the plain ones outside the print, which take its silicon away),
//! --past-leaks (drift goes on after coal or sand got out, to find what repeats),
//! --order N,N,... (for run and cases: one way for each choice, as sim2 drift prints them)
//! --ask R (adversary: only R silicon a second is asked for, and coal and sand come for that; default: all smelters work),
//! --only ITEM (split),
//! --of BLOCK,BLOCK (fuzz: these crafters instead of smelters), --stocked (fuzz: with items in them at the start),
//! --lumpy SEED (cases: supply in random lumps and pauses, each inlet by itself),
//! --lumpy SEED (cases: random lumps and pauses, each inlet by itself),
//! --steps N (fuzz: stocked prints only, in which a unit leaves that was upgraded N times or more),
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
    let (mut limit, mut tiles, mut mix, mut stages) = (20_000, Neighbors::Placed, false, 8);
    let (mut one, mut fast, mut past) = (None, false, false);
    let (mut ask, mut only) = (None, None);
    let (mut of, mut stocked) = (vec![Block::Smelter], false);
    let mut lumpy: Option<u64> = None;
    let mut steps = 0;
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
            "--extra" => {
                let v = value();
                let (item, rate) = v.split_once('=').unwrap_or_else(|| die("--extra needs ITEM=F"));
                let k = NAMES.iter().position(|n| *n == item).unwrap_or_else(|| die("unknown item"));
                o.extra[k] = rate.parse().unwrap_or_else(|_| die("bad --extra"));
            }
            "--coal" => o.extra[COAL as usize] = value().parse().unwrap_or_else(|_| die("bad --coal")),
            "--sand" => o.extra[SAND as usize] = value().parse().unwrap_or_else(|_| die("bad --sand")),
            "--timing" => o.timing = if value() == "nominal" { Timing::Nominal } else { Timing::Float },
            "--luck" => o.luck = number(&value()),
            "--feed" => o.feed = if value() == "float" { FeedCount::Float } else { FeedCount::Exact },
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
            "--stages" => stages = number(&value()) as usize,
            "--order" => one = Some(value().split(',').map(|n| number(n) as usize).collect::<Vec<_>>()),
            "--ask" => ask = Some(value().parse::<f64>().unwrap_or_else(|_| die("bad --ask"))),
            "--only" => only = Some(value()),
            "--of" => of = value().split(',').map(|n| Block::parse(n).filter(|b| b.crafts() || b.booster().is_some() || b.plant().is_some()).unwrap_or_else(|| die(&format!("no crafter {n}")))).collect(),
            "--steps" => steps = number(&value()) as usize,
            "--lumpy" => lumpy = Some(number(&value())),
            "--stocked" => stocked = true,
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
        "run" | "forever" | "speed" | "orders" | "drift" => {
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
        "split" => {
            let mut bad = false;
            for f in &files {
                match load(f).and_then(|p| splits(f, &p.reordered(tiles), &o, &only)) {
                    Ok(ok) => bad |= !ok,
                    Err(e) => {
                        println!("{f}: not decided: {e}");
                        bad = true;
                    }
                }
            }
            std::process::exit(bad as i32);
        }
        "adversary" => {
            let mut bad = false;
            for f in &files {
                let e = adversary::Effort { beams: count, ..Default::default() };
                match load(f).and_then(|p| adversaries(f, &p.reordered(tiles), &o, e, stages, seed, ticks, ask)) {
                    Ok(ok) => bad |= !ok,
                    Err(e) => {
                        println!("{f}: error: {e}");
                        bad = true;
                    }
                }
            }
            std::process::exit(bad as i32);
        }
        "lumps" => {
            let mut bad = false;
            for f in &files {
                match load(f).and_then(|p| lumps(f, &p, &o, count, seed, ticks, ask)) {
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
                        None if lumpy.is_some() => cases::write_lumpy(f, &site, &o, ticks.unwrap_or(3000), lumpy.unwrap()),
                        None => cases::write(f, &site, &o, ticks.unwrap_or(3000)),
                        Some(ways) => cases::write_world(f, &site, chosen(&site, &o, ways), &o, ticks.unwrap_or(3000)),
                    }),
                    Err(e) => eprintln!("{f}: skipped: {e}"),
                }
            }
        }
        "fuzz" => {
            let (mut crafts, mut units) = (0, [0; 5]);
            for n in seed..seed + count {
                let site = cases::random_of(n, wide, &of);
                if mix {
                    o.neighbors = Neighbors::Shuffled(n);
                    o.counters = Counters::Random(n);
                    o.power_first = n % 2 == 0;
                    o.luck = n % 3;
                    // Around the powers of two where the float clock gets coarser.
                    o.clock = [0, 1 << 24, 1 << 25, 1 << 26, 12_345_678][n as usize % 5] - if n % 3 == 0 { 700 } else { 0 };
                    o.clock = o.clock.max(0);
                }
                let mut good = ticks.unwrap_or(1500);
                if stocked && World::new(&site, &o).is_ok() {
                    // How much of this is about work that gets done.
                    let mut w = cases::stocked(&site, World::new(&site, &o).unwrap(), n);
                    // Up to where blocks burn, if they do.
                    good = (0..ticks.unwrap_or(1500)).take_while(|_| { w.tick(); !w.burning() && w.spilled()[1] == 0.0 }).count() as u64;
                    if steps > 0 && w.units().iter().enumerate().all(|(i, &n)| i % 5 < steps || n == 0) {
                        continue;
                    }
                    crafts += w.crafts().iter().sum::<u64>();
                    w.units().iter().enumerate().for_each(|(i, n)| units[i % 5] += n);
                }
                let name = format!("fuzz-{n}{}", if wide { "-wide" } else { "" });
                let ticks = good;
                if stocked {
                    match World::new(&site, &o) {
                        Ok(w) => print!("{}", cases::write_world(&name, &site, cases::stocked(&site, w, n), &o, ticks)),
                        Err(e) => eprintln!("{name}: skipped: {e}"),
                    }
                } else {
                    print!("{}", cases::write(&name, &site, &o, ticks));
                }
            }
            if stocked {
                eprintln!("CRAFTS {crafts}\nUNITS {} by step {units:?}", units.iter().sum::<u64>());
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

fn speed(p: &Print, o: &Options, ticks: u64) -> Result<bool, String> {
    let mut w = p.world(o)?;
    let t = std::time::Instant::now();
    (0..ticks).for_each(|_| w.tick());
    println!("{}: {:.2} million ticks/s, {} silicon", p.name, ticks as f64 / t.elapsed().as_secs_f64() / 1e6, w.made());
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
                    match print::cycle(w.clone(), ticks) {
                        Ok(r) => (if r.full() { "full speed for ever" } else { "not full speed" }, r.silicon as f64 * 60.0 / r.ticks as f64),
                        // Then at least: does any crafter pause after the first minute?
                        Err(_) => {
                            let mut w = w;
                            (0..3600).for_each(|_| w.tick());
                            let (was, made) = (w.crafts(), w.made());
                            (0..ticks).for_each(|_| w.tick());
                            let busy = w.crafts().iter().zip(&was).zip(&w.times().0).all(|((a, b), t)| (a - b + 1) * *t as u64 >= ticks);
                            (if busy { "no repeat found, no pause either" } else { "no repeat found, and pauses" }, (w.made() - made) as f64 * 60.0 / ticks as f64)
                        }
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
        o.supply, o.extra[1], o.extra[0], o.via, if p.outside.iter().all(|t| t.block != Block::Conveyor) { "" } else { ", plain belts outside" }, if o.clock == 0 { "exact".into() } else { format!("from {}", o.clock) });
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
            d.repeat.as_ref().map_or(String::new(), |r| format!(", from tick {} on every {} ticks the same: smelters stand still {:?}, {} coal and sand and {} silicon leave", r.start, r.ticks, r.idle, r.leaked, r.made)));
    }
    Ok(left == 0 && !seen.keys().any(|v| v.starts_with("RETURN") || v.starts_with("LEAK")))
}

/// Coal, sand and silicon one at a time, for all orders and both timings: whether supply can make it fall behind for good.
fn splits(f: &str, p: &Print, o: &Options, only: &Option<String>) -> Result<bool, String> {
    let o = Options { feed: FeedCount::Pattern, ..o.clone() };
    let (site, _) = p.site(&o)?;
    let w = World::new(&site, &o)?;
    let flows = w.apart()?;
    let pull = w.pull(&flows)?;
    let mut good = true;
    let wanted = |name: &str| only.as_ref().is_none_or(|o| o == name);
    let mut items: Vec<u8> = w.items().iter().rev().copied().filter(|i| site.feeds.iter().any(|f| f.item == *i)).collect();
    items.retain(|&i| wanted(NAMES[i as usize]));
    for item in items {
        let name = NAMES[item as usize];
        let mut s = site.clone();
        s.feeds.retain(|x| x.item == item);
        let line = split::Line::new(&World::new(&s, &o)?, item, 1_000_000)?;
        eprintln!("{f}: {name}: line {} states in {} belt orders", line.states(), line.orders);
        let v = split::decide(&line, pull)?;
        good &= v.rounds.is_some();
        println!("{f}: {name}: {}: line {} states in {} belt orders, with smelters {}, after a full backlog {}, {} of them starved", match v.rounds {
            Some(n) => format!("never behind for good, at most {n} rounds"),
            None => "not shown".into(),
        }, v.line, line.orders, v.states, v.after_full, v.losing);
    }
    let made = NAMES[w.products()[0] as usize];
    for v in if wanted(made) { split::vent(&w, &flows, pull, 30_000_000)? } else { vec![] } {
        good &= v.most < v.full;
        println!("{f}: {made} of smelters {:?}: at most {} wait: {} states in {} orders", v.smelters, v.most, v.states, v.orders);
    }
    println!("{f}: {}", match (good, only) {
        (true, None) => "PASS, exact".into(),
        (true, Some(o)) => format!("{o} passes, exact"),
        _ => String::from("not shown"),
    });
    Ok(good)
}

/// A search with other neighbor orders in each beam (the first has the file's), then `stages` one after the other.
/// With `ticks` a failure is written as a case for the game.
fn lumps(f: &str, p: &Print, o: &Options, count: u64, seed: u64, ticks: Option<u64>, ask: Option<f64>) -> Result<bool, String> {
    let o = Options { supply: o.supply * ask.map_or(1.0, |r| r / p.want), feed: FeedCount::Pattern, exact_clock: true, ..o.clone() };
    let one = |n: u64| -> Result<Option<String>, String> {
        let order = match n {
            0 => Neighbors::Placed,
            1 => Neighbors::Reversed,
            n => Neighbors::Shuffled(seed + n),
        };
        let mut o = o.clone();
        if n > 0 {
            (o.neighbors, o.counters) = (order, Counters::Random(seed + n));
        }
        let site = p.reordered(order).site(&o)?.0;
        let mut w = World::new(&site, &o)?;
        // Only what the print is there for, if its crafters could make more.
        if let Some(r) = ask {
            w.spare = w.spare_at(r)?;
        } else if !p.makes_units() && p.want < p.most() * 0.999 {
            // Where that can't be asked for: full speed.
            w.spare = w.spare_at(p.want).unwrap_or(w.spare);
        }
        Ok(sim2::lumps::search(&w, seed + n).map(|x| match ticks {
            Some(t) => cases::write_fed(f, &site, w.clone(), &o, t, &x.arrivals),
            None => format!("{f}: FAILS, tiles {order:?}: inlets {:?} stopped now and then, all {} at the end: {}", x.stopped, if x.flooded { "flood" } else { "steady" },
                if x.leak { "something else than the product got out".into() } else if x.dead { format!("JAMMED, {} crafter-ticks lost in the last 20000 ticks", x.lost) } else { format!("{} crafter-ticks lost in the last 20000 ticks", x.lost) }),
        }))
    };
    let next = std::sync::atomic::AtomicU64::new(0);
    let mut found: Vec<(u64, Result<Option<String>, String>)> = std::thread::scope(|s| {
        let all: Vec<_> = (0..std::thread::available_parallelism().map_or(1, |n| n.get())).map(|_| s.spawn(|| {
            let mut out = vec![];
            loop {
                let n = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                if n >= count + 2 {
                    return out;
                }
                out.push((n, one(n)));
            }
        })).collect();
        all.into_iter().flat_map(|t| t.join().unwrap()).collect()
    });
    found.sort_by_key(|x| x.0);
    let mut bad = vec![];
    for (_, r) in found {
        bad.extend(r?);
    }
    match (bad.first(), ticks) {
        (None, _) => println!("{f}: lumps and pauses: always back at full speed, {} building orders", count + 2),
        (Some(b), Some(_)) => print!("{b}"),
        (Some(b), None) => println!("{b} ({} of {} building orders fail)", bad.len(), count + 2),
    }
    Ok(bad.is_empty())
}

fn adversaries(f: &str, p: &Print, o: &Options, e: adversary::Effort, stages: usize, seed: u64, ticks: Option<u64>, ask: Option<f64>) -> Result<bool, String> {
    let o = Options { supply: o.supply * ask.map_or(1.0, |r| r / p.want), feed: FeedCount::Pattern, exact_clock: true, ..o.clone() };
    let (site, _) = p.site(&o)?;
    let all = orders::Orders::new(&site, &o)?;
    let mut first = World::new(&site, &o)?;
    let spare = match ask {
        None => (0, 1),
        Some(r) => first.spare_at(r)?,
    };
    first.spare = spare;
    // All orders if there are beams enough, else random ones.
    let whole = all.count() < e.beams as u128;
    let start = |n: u64| {
        let mut w = match n {
            0 => first.clone(),
            n if whole => all.world((n - 1) as u128 % all.count()),
            n => all.sample(n),
        };
        w.spare = spare;
        w
    };
    let name = ask.map_or(format!("{:?}", o.timing), |r| format!("{:?} at {r}/s", o.timing));
    let r = adversary::search(start, e, seed);
    let mut found = r.failure.map(|(n, x)| (start(n), x));
    let mut gains = vec![];
    if found.is_none() && stages > 0 {
        let few = adversary::Effort { beams: e.beams.div_ceil(20), ..e };
        for n in 0..3 {
            let (gain, x, _) = adversary::chase(&start(n), few, stages, seed);
            gains.push(gain);
            found = found.or(x.map(|x| (start(n), x)));
        }
    }
    let Some((w, x)) = found else {
        println!("{f}: {name}: no failure found: {} beams, {} ticks, {} of {} orders; lost at most {}, after tick 6000 {}; one after the other {gains:?}",
            r.beams, r.ticks, if whole { "all".into() } else { format!("{} random ones", r.beams) }, all.count(), r.worst / spare.1 as i64, r.late / spare.1 as i64);
        return Ok(true);
    };
    let x = adversary::shorten(&w, &x);
    match ticks {
        Some(t) => print!("{}", cases::write_fed(f, &site, w.clone(), &o, t, &adversary::arrivals(&w, &x, t))),
        None => println!("{f}: {name}: FAILS: {x}"),
    }
    Ok(false)
}
