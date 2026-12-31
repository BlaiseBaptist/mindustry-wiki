//! finder box RECIPE K W H [options]: README.md says what each option does.




use finder::{attack::{attack, lumps, orders, Effort}, geo, print, recipe::*, search::*, world};

use std::sync::{atomic::{AtomicBool, AtomicU32, AtomicU64, AtomicUsize, Ordering::Relaxed}, Arc, Mutex};
use std::time::Instant;

fn number(v: &str, d: u64) -> u64 { std::env::var(v).map_or(d, |x| x.parse().unwrap()) }

pub struct Found { pub geos: Vec<geo::Geo>, pub parts: Vec<(Part, bool)>, pub starts: usize, pub nodes: u64, pub ticks: u64, pub fails: [u64; 4], pub complete: bool, pub seconds: f64, /** how much of the tree was seen, each division counted in equal parts */ pub share: f64, /** the cheapest print that passed */ pub best: Option<(u32, Part)>, /** passed, but its cheapest print has no node in range or fails when it runs by itself */ pub doubt: Vec<Part>, /** `best` is the print of an earlier row: nothing is cheaper */ pub known: bool, /** ruled out as no node reaches everything */ pub far: u64 }

/// Every print of m machines in the box that passes the runs of `a`.
/// With `cheap` only the cheapest, and nothing that costs `below` or more.
fn search(r: &Recipe, m: usize, w: i32, h: i32, a: &Ask, cheap: bool, below: u32, threads: usize, limit: f64) -> Found {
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
    let found = Mutex::new((vec![], [0u64; 4], 0.0f64, 0u64));
    let bound = AtomicU32::new(below);
    let best = Mutex::new((None, vec![]));
    let quick = number("QUICK", 6);
    let most = number("MOST", 2_000_000) as usize;
    std::thread::scope(|s| for _ in 0..threads { s.spawn(|| {
        let mut run = Runner::new(r, &geos, a, &bound);
        let mut stack: Vec<Part> = vec![];
        let (mut fails, mut n, mut waits, mut mine, mut done_, mut far) = ([0; 4], 0u64, false, vec![], 0.0f64, 0u64);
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
            if let Some(mut x) = run.step(p, &mut stack, &mut fails) {
                if cheap && x.1 {
                    let g = &geos[x.0.geo as usize];
                    if a.part == 0 { bound.store(0, Relaxed); best.lock().unwrap().0 = Some((0, x.0)); continue; }
                    let done = print::finish(r, g, &x.0);
                    // nothing for two small nodes or a large one either; three or more are left open
                    if done.is_none() && (0..g.cells.len()).filter(|&c| x.0.dom[c] & g.kinds[c].node != 0).count() < 3 { far += 1; done_ += share; continue; }
                    let done = done.filter(|q| run.passes(q));
                    let Some(q) = done else { best.lock().unwrap().1.push(x.0); continue };
                    let c = print::cost(r, g, &q);
                    if c >= bound.load(Relaxed) { if run.least(&x.0) < bound.load(Relaxed) { best.lock().unwrap().1.push(x.0); } done_ += share; continue; }
                    let e = Effort { beams: quick, width: 12, ways: 6, depth: 20 };
                    if let Some(st) = (if a.hardy { lumps(&mut run, &q, &a.parts(), number("ROUGH", 6) as u32, n) } else { None }).or_else(|| orders(&mut run, &q, &a.parts(), number("SHUFFLES", 100) as u32, n, &|| c >= bound.load(Relaxed))).or_else(|| attack(&mut run, &q, &a.parts(), &e, n, &|| c >= bound.load(Relaxed))) {
                        // all have to pass this from now on; the part goes on from there
                        a.stages.write().unwrap().push(Arc::new(st));
                        x.0.share = share;
                        stack.push(x.0);
                        continue;
                    }
                    let mut b = best.lock().unwrap();
                    if c < bound.load(Relaxed) { bound.store(c, Relaxed); b.0 = Some((c, q)); } else if run.least(&x.0) < bound.load(Relaxed) { b.1.push(x.0); }
                    done_ += share;
                    continue;
                } else { mine.push(x); }
            }
            let new = stack.len() - before;
            if new == 0 { done_ += share; } else { for q in &mut stack[before..] { q.share = share / new as f64; } if cheap { stack[before..].sort_by_cached_key(|q| std::cmp::Reverse(run.least(q))); } }
            if stack.len() > 1 && idle.load(Relaxed) > 0 { let k = stack.len() / 2; pool.lock().unwrap().extend(stack.drain(..k)); }
        }
        nodes.fetch_add(n, Relaxed);
        ticks.fetch_add(run.ticks, Relaxed);
        if run.dead > 0 { println!("# {} prints without a way ran and failed", run.dead); }
        let mut f = found.lock().unwrap();
        f.0.append(&mut mine);
        f.2 += done_;
        f.3 += far;
        for i in 0..4 { f.1[i] += fails[i]; }
    }); });
    let (parts, fails, share, far) = found.into_inner().unwrap();
    let (best, mut doubt) = best.into_inner().unwrap();
    let c = bound.into_inner();
    let mut parts = parts;
    if cheap { let b = AtomicU32::new(c); let run = Runner::new(r, &geos, a, &b); parts.retain(|p| run.least(&p.0) < c); doubt.retain(|p| run.least(p) < c); }
    Found { best, doubt, far, known: false, geos, parts, starts, nodes: nodes.into_inner(), ticks: ticks.into_inner(), fails, complete: !cut.into_inner(), seconds: start.elapsed().as_secs_f64(), share }
}

fn text(g: &geo::Geo, p: &Part) -> String {
    let t: Vec<String> = (0..g.cells.len()).map(|c| format!("{:?}={}", g.cells[c], known(g, p, c).map_or(format!("any of {}", p.dom[c].count_ones()), |t| format!("{t:?}")))).collect();
    let o = |b: u64| (0..g.outer.len()).filter(|i| b >> i & 1 == 1).map(|i| format!("{:?}{}", g.outer[i].2, ["E", "N", "W", "S"][g.outer[i].1 as usize])).collect::<Vec<_>>().join(" ");
    format!("machines {:?} dists {:?} in {} out {} | {}", g.machines, g.dists, p.ports.iter().map(|&x| o(1 << x)).collect::<Vec<_>>().join(","), o(p.yes), t.join(" ")) + &p.nodes.iter().filter(|n| n.1).map(|n| format!(" large node {:?}", n.0)).collect::<String>()
}

const HEAD: &str = "recipe\tneeds\tbox\ttiles\tmachines\tload\trate\tplacements\tstarts\tparts\tleak\tslow\tbehind\tfar\topen\tcheapest\tresult\tseconds";

fn row(r: &Recipe, k: u32, m: usize, w: i32, h: i32, a: &Ask, f: &Found) {
    let open = f.parts.iter().filter(|x| !x.1).count() + f.doubt.len();
    let load = if a.part == 0 { "any".to_string() } else { format!("{} {:.2}", if a.hardy { "hardy" } else if a.upto { "to" } else { "at" }, a.part as f64 / PARTS as f64) };
    let result = if !f.complete { format!("cut at {:.4}", f.share) } else if f.best.is_none() && f.parts.is_empty() && f.doubt.is_empty() { "none".to_string() } else if a.part == 0 { "some pass the flood".to_string() } else { "complete".to_string() };
    println!("{}\t{k}\t{w}x{h}\t{}\t{m}\t{load}\t{:.4}\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{open}\t{}\t{result}\t{:.1}", r.name, w * h, a.rate(r), f.geos.len(), f.starts, f.nodes, f.fails[0], f.fails[1], f.fails[2], f.far, if a.part == 0 { "-".to_string() } else { f.best.as_ref().map_or("-".to_string(), |b| b.0.to_string()) }, f.seconds);
    use std::io::Write;
    std::io::stdout().flush().unwrap();
}

/// Attacks a finished print from all threads.
fn storm(r: &Recipe, g: &geo::Geo, p: &Part, a: &Ask, beams: u64, threads: usize) -> Option<Stage> {
    let (gs, bound, found) = ([g.clone()], AtomicU32::new(u32::MAX), Mutex::new(None));
    let p = Part { geo: 0, ..p.clone() };
    std::thread::scope(|s| for t in 0..threads as u64 { let (gs, bound, found, p) = (&gs, &bound, &found, &p); s.spawn(move || {
        let e = Effort { beams: beams.div_ceil(threads as u64), width: 12, ways: 6, depth: 20 };
        let mut run = Runner::new(r, gs, a, bound);
        if a.hardy { if let Some(st) = lumps(&mut run, p, &a.parts(), 40, 77 + t) { *found.lock().unwrap() = Some(st); return; } }
        if let Some(st) = orders(&mut run, p, &a.parts(), 1000, 33 + t, &|| found.lock().unwrap().is_some()) { *found.lock().unwrap() = Some(st); return; }
        let x = attack(&mut run, p, &a.parts(), &e, 1000 + t, &|| found.lock().unwrap().is_some());
        if x.is_some() { *found.lock().unwrap() = x; }
    }); });
    found.into_inner().unwrap()
}

/// The same, unless the print has been through it for all loads of `a` before.
fn safe(r: &Recipe, g: &geo::Geo, p: &Part, a: &Ask, beams: u64, threads: usize) -> Option<Stage> {
    static STOOD: Mutex<Vec<(String, u32)>> = Mutex::new(vec![]);
    let name = format!("{} {} {}", r.name, a.hardy, text(g, p));
    if STOOD.lock().unwrap().iter().any(|x| x.0 == name && a.part <= x.1) { return None; }
    let x = storm(r, g, p, a, beams, threads);
    if x.is_none() && a.upto { STOOD.lock().unwrap().push((name, a.part)); }
    x
}

/// The loads from more than 0 to k machines, in twentieths, at which a finished print keeps its rate under all that is tried.
fn loads(r: &Recipe, g: &geo::Geo, p: &Part, k: u32, threads: usize) -> Vec<u32> {
    let (gs, bound, next, ok) = ([g.clone()], AtomicU32::new(u32::MAX), AtomicU32::new(1), Mutex::new(vec![]));
    let p = Part { geo: 0, ..p.clone() };
    std::thread::scope(|s| for _ in 0..threads { s.spawn(|| loop {
        let i = next.fetch_add(1, Relaxed);
        if i > 20 * k { break; }
        let part = i * PARTS / 20;
        let a = Ask::new(r, i.div_ceil(20), part, false, 40000, 0, 24);
        let mut run = Runner::new(r, &gs, &a, &bound);
        if run.carries(&p, part) && run.passes(&p) && attack(&mut run, &p, &[part], &Effort { beams: number("BEAMS", 200) / 40, width: 12, ways: 6, depth: 20 }, i as u64, &|| false).is_none() { ok.lock().unwrap().push(i); }
    }); });
    let mut v = ok.into_inner().unwrap();
    v.sort();
    v
}
fn ranges(v: &[u32]) -> String {
    let mut out: Vec<(u32, u32)> = vec![];
    for &i in v { match out.last_mut() { Some(l) if l.1 + 1 == i => l.1 = i, _ => out.push((i, i)) } }
    if out.is_empty() { return "none".into(); }
    out.iter().map(|&(a, b)| if a == b { format!("{:.2}", a as f64 / 20.0) } else { format!("{:.2}-{:.2}", a as f64 / 20.0, b as f64 / 20.0) }).collect::<Vec<_>>().join(" ")
}

/// Cost, machines and print.
type Winner = (u32, usize, geo::Geo, Part);

/// `known`: a print that does what is asked; then only cheaper ones are looked for.
/// The cheapest print of the box for what is asked, over all numbers of machines in `ms`; a winner that a long attack
/// breaks starts the search again with that supply. Prints the rows.
fn solve(r: &Recipe, k: u32, w: i32, h: i32, a: &Ask, ms: &[usize], known: Option<&Winner>, threads: usize, limit: f64) -> Option<Winner> {
    let start = Instant::now();
    loop {
        let mut below = known.map_or(number("BELOW", u32::MAX as u64) as u32, |x| x.0);
        let mut all = vec![];
        for &m in ms {
            let f = search(r, m, w, h, a, true, below, threads, limit);
            if let Some(b) = &f.best { below = b.0; }
            all.push((m, f));
        }
        let best = all.iter().filter_map(|(_, f)| f.best.as_ref().map(|b| (b.0, &f.geos[b.1.geo as usize], &b.1))).min_by_key(|b| b.0);
        if std::env::var("LOUD").is_ok() { eprintln!("{:.1}s stages {} best {:?}", start.elapsed().as_secs_f64(), a.stages.read().unwrap().len(), best.map(|b| (b.0, text(b.1, b.2)))); }
        if let Some((_, g, p)) = best { if let Some(st) = safe(r, g, p, a, number("BEAMS", 200), threads) { a.stages.write().unwrap().push(Arc::new(st)); if start.elapsed().as_secs_f64() < 3.0 * limit { continue; } println!("#   the print below is broken by a long attack; no time to go on"); } }
        let best = best.map(|(c, g, p)| (c, g.machines.len(), g.clone(), p.clone()));
        for (m, f) in &mut all {
            // the known one if nothing is cheaper
            if best.is_none() { if let Some(x) = known.filter(|x| x.1 == *m) { f.known = true; f.geos = vec![x.2.clone()]; f.best = Some((x.0, Part { geo: 0, ..x.3.clone() })); } }
            row(r, k, *m, w, h, a, f);
            show(r, k, w, h, a, f, threads);
        }
        return best.or(known.cloned());
    }
}

fn show(r: &Recipe, k: u32, w: i32, h: i32, a: &Ask, f: &Found, threads: usize) {
    let n = number("SHOW", 0) as usize;
    for (p, sure) in f.parts.iter().take(n) { println!("#   {} {:?} {}", if *sure { "good" } else { "open" }, p.worst, text(&f.geos[p.geo as usize], p)); }
    for p in f.doubt.iter().take(n) { println!("#   doubt {}", text(&f.geos[p.geo as usize], p)); }
    let Some((c, p)) = &f.best else { return };
    let g = &f.geos[p.geo as usize];
    println!("#   oil {:?}", g.oil.as_ref().map(|n| (n.blocks.iter().map(|b| ((b.0 as i32 % g.w, b.0 as i32 / g.w), b.1)).collect::<Vec<_>>(), &n.ports)));
    println!("#   cheapest {c}: {}", if f.known { "the print of an earlier row for all loads up to its own".to_string() } else { text(g, p) });
    if a.part == 0 { return; }
    // for smaller requests too the attack has been at every load; else each print is tried once at all loads
    if !a.upto && !f.known {
        static KNOWN: Mutex<Vec<(String, String)>> = Mutex::new(vec![]);
        let name = format!("{} {}", r.name, text(g, p));
        let old = KNOWN.lock().unwrap().iter().find(|x| x.0 == name).map(|x| x.1.clone());
        let v = old.unwrap_or_else(|| { let v = ranges(&loads(r, g, p, k, threads)); KNOWN.lock().unwrap().push((name, v.clone())); v });
        println!("#   keeps loads {v}");
    }
    if f.known { return; }
    if let Ok(d) = std::env::var("OUT") {
        let name = format!("{}-k{k}-{w}x{h}-{}{:.2}", r.name, if a.hardy { "hardy" } else if a.upto { "to" } else { "at" }, a.part as f64 / PARTS as f64);
        std::fs::create_dir_all(&d).unwrap();
        std::fs::write(format!("{d}/{name}.json"), print::json(r, g, p, &Runner::order_of(g, 0), &name, a.rate(r))).unwrap();
    }
}

fn boxes(r: &Recipe, k: i32, area: i32) -> Vec<(i32, i32)> { (r.size..=area).filter(|h| area % h == 0 && area / h >= *h && area > k * r.size * r.size).map(|h| (area / h, h)).collect() }

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let threads = number("THREADS", 4) as usize;
    let n = |i: usize| a[i].parse::<i32>().unwrap();
    let (ticks, limit, hard) = (number("TICKS", 40000) as u32, number("LIMIT", 1 << 40) as f64, number("HARD", 12) as u32);
    // machines more than needed: never cheaper, but tried too
    let most = |r: &Recipe, k: u32, w: i32, h: i32| (k as usize..).take_while(move |&m| (m as i32 * r.size * r.size) < w * h).collect::<Vec<_>>();
    match a[0].as_str() {
        "head" => println!("{HEAD}"),
        // box RECIPE K W H: with LOAD 0 every design that passes the flood, else the cheapest for LOAD twentieths of a machine, and with UPTO=1 for all less too
        "box" => {
            let r = Recipe::load(&a[1]);
            let (k, w, h) = (n(2) as u32, n(3), n(4));
            let ask = Ask::new(&r, k, number("LOAD", 0) as u32 * PARTS / 20, number("UPTO", 0) == 1 || number("HARDY", 0) == 1, ticks, number("ORDER", 0), hard);
            let ask = Ask { hardy: number("HARDY", 0) == 1, ..ask };
            let ms = most(&r, k, w, h);
            if number("CHEAP", 1) == 1 && ask.part > 0 { solve(&r, k, w, h, &ask, &ms, None, threads, limit); return; }
            for m in ms {
                let f = search(&r, m, w, h, &ask, number("CHEAP", 1) == 1, u32::MAX, threads, limit);
                row(&r, k, m, w, h, &ask, &f);
                if std::env::var("COUNT").is_ok() { println!("# stands for {}", f.parts.iter().map(|(p, _)| p.dom.iter().map(|d| d.count_ones() as u128).product::<u128>() << (f.geos[p.geo as usize].outer.len() as u32 - (p.yes | p.no).count_ones())).sum::<u128>()); }
                show(&r, k, w, h, &ask, &f, threads);
            }
        }
        // table RECIPE K FROM TO: boxes of those areas, smallest first, until every quarter load has its smallest box
        "table" => {
            let r = Recipe::load(&a[1]);
            let k = n(2) as u32;
            // 0 hardy to all, 1 to the load, 2 at the load
            let kinds = std::env::var("KINDS").unwrap_or("hta".into());
            let mut left: Vec<(u8, u32)> = [(0, k * PARTS)].into_iter().chain((0..4).flat_map(|i| [(1, k * PARTS - i * PARTS / 4), (2, k * PARTS - i * PARTS / 4)])).filter(|x| kinds.contains(['h', 't', 'a'][x.0 as usize])).collect();
            for area in n(3)..=n(4) {
                let mut found = vec![];
                for (w, h) in boxes(&r, k as i32, area) {
                    let ask = Ask::new(&r, k, 0, false, ticks, 0, 0);
                    let mut try_ = vec![];
                    for m in most(&r, k, w, h) {
                        let f = search(&r, m, w, h, &ask, true, u32::MAX, threads, limit);
                        if m > k as usize && f.geos.is_empty() { break; }
                        row(&r, k, m, w, h, &ask, &f);
                        if f.best.is_some() || !f.complete || !f.parts.is_empty() || !f.doubt.is_empty() { try_.push(m); }
                    }
                    if try_.is_empty() { continue; }
                    let mut scripts = vec![];
                    let mut last: Option<Winner> = None;
                    for &(kind, part) in &left {
                        let upto = kind < 2;
                        let a = Ask { hardy: kind == 0, ..Ask::new(&r, k, part, upto, ticks, 0, hard) };
                        // what broke prints before breaks them here too
                        if upto { a.stages.write().unwrap().extend(scripts.iter().filter(|s: &&Arc<Stage>| s.part <= part).cloned()); }
                        // a print for all loads to L also does for L alone and for all to less; one for L alone only for that
                        let x = solve(&r, k, w, h, &a, &try_, last.as_ref(), threads, limit);
                        if x.is_some() { found.push((kind, part)); }
                        if upto { last = x; }
                        if upto { scripts = a.stages.read().unwrap().iter().filter(|s| s.script.is_some() && !s.comes.iter().any(|c| matches!(c, world::Come::Lumps(..)))).cloned().collect(); }
                    }
                }
                left.retain(|x| !found.contains(x));
                if left.is_empty() { break; }
            }
        }
        x => panic!("unknown command {x}"),
    }
}
