//! Which requests does a print serve? For each request w (silicon a second) and each supply that rule P11 allows for it
//! (coal from w, sand from 2w, up to what the inlet blocks carry, each separately) this runs sim2 with Nominal timing
//! until the state repeats, for every neighbour order and counter start, and compares the exact rate of the cycle with w.
//! Where nothing repeats within the limit, the silicon of the second half counts, --slack items (default 10) more
//! or less for what is on its way: "measured". A real shortage grows with --limit, this doesn't.
//!   rates [--sample N] [--limit TICKS] [--runs N] W,W,.. PRINT.json..
use sim2::{print::*, *};
use std::sync::Mutex;

fn carries(b: Block) -> f64 {
    match b {
        Block::Phase => 30.0,
        Block::Conveyor => 4.0,
        _ => 11.0,
    }
}

/// The print asked for w, with this much coal and sand in all.
fn asked(p: &Print, w: f64, coal: f64, sand: f64) -> Print {
    let mut q = p.clone();
    q.want = w;
    for (item, want) in [(COAL, coal), (SAND, sand)] {
        let mut left = p.inlets.iter().filter(|i| i.item == item).count();
        let total: f64 = p.inlets.iter().filter(|i| i.item == item).map(|i| i.rate).sum();
        // Some files feed one inlet through several blocks outside: those keep their shares. Otherwise all
        // inlets of an item but the last are full (Law.enough).
        let shared = left as f64 > (want / 30.0).ceil();
        let mut want = want;
        for i in q.inlets.iter_mut().filter(|i| i.item == item) {
            left -= 1;
            i.rate = if shared { i.rate / total * want } else if left > 0 { 30.0 } else { want };
            if shared { continue }
            want -= i.rate;
        }
    }
    q
}

struct Found {
    /// The lowest rate of a cycle: silicon and ticks.
    least: Option<(u64, u64)>,
    orders: u128,
    runs: usize,
    open: u128,
    foreign: bool,
    endless: usize,
}

fn less(a: (u64, u64), b: (u64, u64)) -> bool {
    (a.0 as u128) * (b.1 as u128) < (b.0 as u128) * (a.1 as u128)
}

fn sweep(p: &Print, via: Via, sample: u64, limit: u64, most: usize, slack: u64) -> Result<Found, String> {
    let o = Options { timing: Timing::Nominal, via, ..Options::default() };
    let (site, notes) = p.site(&o)?;
    if !notes.is_empty() {
        return Err(notes.join("; "));
    }
    let all = orders::Orders::new(&site, &o)?;
    let mut f = Found { least: None, orders: all.count(), runs: 0, open: 0, foreign: false, endless: 0 };
    let mut take = |r: Result<Forever, Forever>| {
        f.runs += 1;
        match r {
            Ok(c) => {
                f.foreign |= c.foreign;
                let r = (c.silicon, c.ticks);
                if f.least.is_none_or(|l| less(r, l)) {
                    f.least = Some(r);
                }
            }
            Err(c) => {
                f.endless += 1;
                f.foreign |= c.foreign;
                let r = (c.silicon + slack, c.ticks);
                if f.least.is_none_or(|l| less(r, l)) {
                    f.least = Some(r);
                }
            }
        }
    };
    if sample > 0 {
        for s in 0..sample {
            take(follow(&mut all.sample(s * 7919 + 1), limit));
        }
        return Ok(f);
    }
    let mut parts = vec![all.whole()?];
    let mut n = 0;
    while let Some(i) = (0..parts.len()).max_by_key(|&i| parts[i].count()) {
        if n == most {
            break;
        }
        n += 1;
        let part = parts.swap_remove(i);
        let mut w = all.first(&part);
        take(follow(&mut w, limit));
        let covered = all.covered(&part, &w);
        parts.extend(part.without(&covered));
    }
    f.open = parts.iter().map(|p| p.count()).sum();
    Ok(f)
}

/// sim2's `cycle`, which takes the world away; here the orders that went the same way are still needed.
fn follow(w: &mut World, limit: u64) -> Result<Forever, Forever> {
    let (mut saved, mut key, mut next) = (vec![], vec![], 1u64);
    let (mut from, mut crafts, mut fed, mut out) = (0, w.crafts(), w.fed(), 0);
    let mut half = (0, 0);
    for t in 1..=limit {
        if t == limit / 2 + 1 { half = (t - 1, w.delivered(SILICON)) }
        w.tick();
        w.key(&mut key);
        if key == saved {
            return Ok(Forever {
                start: from,
                ticks: t - from,
                crafts: w.crafts().iter().zip(&crafts).map(|(a, b)| a - b).collect(),
                fed: w.fed().iter().zip(&fed).map(|(a, b)| a - b).collect(),
                silicon: w.delivered(SILICON) - out,
                foreign: w.delivered(SAND) + w.delivered(COAL) > 0,
            });
        }
        if t == next {
            std::mem::swap(&mut saved, &mut key);
            (from, crafts, fed, out) = (t, w.crafts(), w.fed(), w.delivered(SILICON));
            next *= 2;
        }
    }
    let foreign = w.delivered(SAND) + w.delivered(COAL) > 0;
    Err(Forever { start: half.0, ticks: limit - half.0, crafts: vec![], fed: vec![], silicon: w.delivered(SILICON) - half.1, foreign })
}

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    let mut take = |name: &str, d: u64| match args.iter().position(|a| a == name) {
        Some(i) => {
            args.remove(i);
            args.remove(i).parse().unwrap()
        }
        None => d,
    };
    let slack = take("--slack", 10);
    let (sample, limit, most) = (take("--sample", 0), take("--limit", 1_000_000), take("--runs", 3000) as usize);
    if args.len() < 2 {
        eprintln!("rates [--sample N] [--limit TICKS] [--runs N] W,W,.. PRINT.json..");
        std::process::exit(1);
    }
    let rates: Vec<f64> = args[0].split(',').map(|w| w.parse().unwrap()).collect();
    for file in &args[1..] {
        let p = Print::parse(&std::fs::read_to_string(file).unwrap()).unwrap();
        let name = file.rsplit('/').next().unwrap();
        let top = |item: u8| -> f64 {
            let mut seen = vec![];
            p.inlets.iter().filter(|i| i.item == item).map(|i| {
                if seen.contains(&(i.x, i.y)) { return 0.0 }
                seen.push((i.x, i.y));
                p.tiles.iter().find(|t| (t.x, t.y) == (i.x, i.y)).map_or(11.0, |t| carries(t.block))
            }).sum()
        };
        // model/Blocks.bend, entry_of: a phase end without a link is always fed by an outside phase conveyor. sim2's Direct
        // puts a belt there at 11/s or less, which it never takes from; Belt does what the law says.
        let bare = |item: u8| p.inlets.iter().any(|i| i.item == item && p.tiles.iter().any(|t| (t.x, t.y) == (i.x, i.y) && t.block == Block::Phase && t.to.is_none()));
        for &w in &rates {
            let steps = |need: f64, top: f64| -> Vec<f64> {
                let mut v: Vec<f64> = [1.0, 1.02, 1.1].iter().map(|f| (need * f * 1e4).round() / 1e4).filter(|&r| r < top).collect();
                v.push(top);
                v
            };
            let mut jobs = vec![];
            for &c in &steps(w, top(COAL)) {
                for &s in &steps(2.0 * w, top(SAND)) {
                    for via in [Via::Direct, Via::Belt] {
                        if via == Via::Direct && (bare(COAL) && c <= 11.0 || bare(SAND) && s <= 11.0) { continue }
                        jobs.push((c, s, via));
                    }
                }
            }
            let (todo, done) = (Mutex::new(jobs.clone()), Mutex::new(vec![]));
            std::thread::scope(|t| {
                for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
                    t.spawn(|| loop {
                        let Some(j) = todo.lock().unwrap().pop() else { break };
                        let r = sweep(&asked(&p, w, j.0, j.1), j.2, sample, limit, most, slack);
                        done.lock().unwrap().push((j, r));
                    });
                }
            });
            let (mut bad, mut unsure, mut runs, mut orders, mut least) = (vec![], vec![], 0, 0, None);
            for ((c, s, via), r) in done.into_inner().unwrap() {
                let at = format!("coal {c} sand {s} {}", if via == Via::Belt { "belt" } else { "direct" });
                match r {
                    Err(e) => bad.push(format!("{at}: {e}")),
                    Ok(f) => {
                        runs += f.runs;
                        orders = f.orders;
                        if let Some(l) = f.least {
                            if least.is_none_or(|m| less(l, m)) { least = Some(l) }
                            // silicon / ticks * 60 >= w, w a multiple of 0.0001.
                            if f.foreign || (l.0 as u128) * 600_000 < (w * 1e4).round() as u128 * l.1 as u128 {
                                bad.push(format!("{at}: {}{:.4}/s", if f.foreign { "coal or sand gets out, " } else { "" }, l.0 as f64 * 60.0 / l.1 as f64));
                            }
                        }
                        if f.open > 0 || f.endless > 0 { unsure.push(format!("{at}: {} orders open, {} runs measured", f.open, f.endless)) }
                    }
                }
            }
            bad.sort();
            unsure.sort();
            let n = jobs.len();
            println!("{name} w={w}: {} | {} of {n} supplies served, {} | {orders} orders{}, {runs} runs | least {:.4}/s{}{}",
                if !bad.is_empty() { "NO" } else if !unsure.is_empty() { "yes, not all exact" } else { "yes" }, n - bad.len(), if unsure.is_empty() { "none open".into() } else { format!("{} not settled", unsure.len()) },
                if sample > 0 { " (sampled)" } else { "" }, least.map_or(0.0, |l: (u64, u64)| l.0 as f64 * 60.0 / l.1 as f64),
                if bad.is_empty() { String::new() } else { format!(" | fails: {}", bad.iter().take(4).cloned().collect::<Vec<_>>().join("; ")) },
                if unsure.is_empty() { String::new() } else { format!(" | {}", unsure[0]) });
        }
    }
}
