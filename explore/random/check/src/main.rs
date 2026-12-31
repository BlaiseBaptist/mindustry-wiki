//! Runs prints of separators and disassemblers in the simulator, with every sort of luck and supply.
//!
//!   random-check [--ticks N] [--orders N] [--cheap] [--write DIR] FILE...
//!
//! FILE has one print a line (as random-search writes them) or one print in all. The outlets say what they carry: goal, rest or all.
//! A print passes if in every run, once it has warmed up, no machine ever stands still, every outlet gets only what it is there
//! for, and what waits in the machines doesn't pile up. --cheap tries plain conveyors in place of titanium ones first.
//!
//! Luck: the game's own numbers, always the same item (each in turn), runs of one item, and all machines the same or each its own.
//! Supply of scrap: even, in random lumps that keep the rate, or a flood. Orders: tiles and neighbours as placed, reversed and at random.
use sim2::json::Json;
use sim2::print::{item_id, Print};
use sim2::*;

struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }
}

#[derive(Clone, Copy, Debug)]
enum Luck {
    Game(u64),
    Only(usize),
    /// Runs of one item of random length; each machine by itself.
    Runs(u64, usize),
    /// The same for all machines at once.
    Same(u64, usize),
}

/// How long a run may take to get going.
const WARM: u64 = 3000;

fn class(goal: u8, carries: &str, item: u8) -> bool {
    match carries {
        "goal" => item == goal,
        "rest" => item != goal && item != SCRAP,
        _ => item != SCRAP,
    }
}

/// None if all is well. The second number: the most items any machine held after the warm-up, its input left out.
fn run(p: &Print, goal: u8, carries: &[String], o: &Options, luck: Luck, supply: usize, seed: u64, ticks: u64) -> Result<u32, String> {
    let (site, _) = p.site(&Options { feed: if p.inlets.iter().any(|i| i.item == SCRAP) { FeedCount::Pattern } else { FeedCount::Exact }, ..o.clone() })?;
    let o = Options { feed: if p.inlets.iter().any(|i| i.item == SCRAP) { FeedCount::Pattern } else { FeedCount::Exact }, luck: if let Luck::Game(l) = luck { l } else { 0 }, ..o.clone() };
    let mut w = World::new(&site, &o)?;
    let machines: Vec<usize> = w.seeds().iter().map(|s| s.0).collect();
    let recipe = w.block(machines[0]).recipe().unwrap();
    let kinds: Vec<(u8, i32)> = recipe.draws.iter().map(|d| (d.0, (0..).find(|&s| recipe.drawn(s) == d.0).unwrap())).collect();
    let mut rng = Rng(seed);
    let mut now: Vec<(usize, usize)> = vec![(0, 0); machines.len()];
    let mut crafts = vec![0; machines.len()];
    let (mut late, mut most) = (0, 0);
    let scrap: Vec<usize> = (0..site.feeds.len()).filter(|&f| site.feeds[f].item == SCRAP).collect();
    let mut lumps = vec![(0usize, false); scrap.len()];
    for t in 0..ticks {
        if !matches!(luck, Luck::Game(_)) {
            let done = w.crafts();
            for m in 0..machines.len() {
                let k = match luck {
                    Luck::Only(k) => k,
                    Luck::Runs(_, n) => {
                        if done[m] != crafts[m] || t == 0 {
                            if now[m].1 == 0 {
                                now[m] = (rng.below(kinds.len()), 1 + rng.below(n));
                            }
                            now[m].1 -= 1;
                        }
                        now[m].0
                    }
                    Luck::Same(_, n) => {
                        if m == 0 && (done[0] != crafts[0] || t == 0) {
                            if now[0].1 == 0 {
                                now[0] = (rng.below(kinds.len()), 1 + rng.below(n));
                            }
                            now[0].1 -= 1;
                        }
                        now[0].0
                    }
                    _ => unreachable!(),
                };
                w.reseed(machines[m], kinds[k].1);
            }
            crafts = done;
        }
        for (&k, lump) in scrap.iter().zip(&mut lumps) {
            let bring = match supply {
                0 => false,
                1 => true,
                _ => {
                    if lump.0 == 0 {
                        let long = [5, 60, 600][rng.below(3)];
                        *lump = (1 + rng.below(long), rng.below(2) == 0);
                    }
                    lump.0 -= 1;
                    lump.1
                }
            };
            w.bring(k, bring);
        }
        w.tick();
        if t == WARM {
            late = w.late();
        }
        if t > WARM {
            for &m in &machines {
                let h = w.holds(m);
                most = most.max((0..ITEMS).filter(|&i| recipe.needs(i as u8) == 0).map(|i| h[i]).sum::<u32>());
            }
            // Scrap that comes in lumps may find a machine empty for a moment only while it warms up.
            if w.late() > late {
                return Err(format!("a machine stands still at tick {}", w.now));
            }
        }
    }
    if w.spilled() != [0.0; LIQUIDS] {
        return Err("slag spills".into());
    }
    for (v, c) in w.voids().iter().zip(carries) {
        for i in 0..ITEMS {
            if v[i] > 0 && !class(goal, c, i as u8) {
                return Err(format!("an outlet for {c} got item {}", NAMES[i]));
            }
        }
    }
    if w.powered().iter().any(|x| !x) {
        return Err("no power".into());
    }
    Ok(most)
}

fn orders(p: &Print, n: usize) -> Vec<(Print, Options)> {
    let mut v = vec![];
    for (i, tiles) in [Neighbors::Placed, Neighbors::Reversed].into_iter().chain((0..n as u64).map(Neighbors::Shuffled)).enumerate() {
        for timing in [Timing::Float, Timing::Nominal] {
            let near = if i % 3 == 0 { Neighbors::Placed } else if i % 3 == 1 { Neighbors::Reversed } else { Neighbors::Shuffled(i as u64) };
            let counters = if i % 2 == 0 { Counters::Zero } else { Counters::Random(i as u64) };
            v.push((p.reordered(tiles), Options { timing, neighbors: near, counters, power_first: i % 2 == 1, ..Options::default() }));
        }
    }
    v
}

fn check(p: &Print, goal: u8, carries: &[String], n: usize, ticks: u64) -> Result<(u32, usize), String> {
    let mut most = 0;
    let mut runs = 0;
    let scrap = p.inlets.iter().any(|i| i.item == SCRAP);
    for (k, (q, o)) in orders(p, n).iter().enumerate() {
        let lucks = [Luck::Game(k as u64), Luck::Only(0), Luck::Only(1), Luck::Only(2), Luck::Only(3), Luck::Runs(1, 1), Luck::Runs(1, 40), Luck::Same(1, 1), Luck::Same(1, 40)];
        for (l, &luck) in lucks.iter().enumerate() {
            for supply in if scrap { 0..3 } else { 0..1 } {
                most = most.max(run(q, goal, carries, o, luck, supply, (k * 100 + l) as u64, ticks).map_err(|e| format!("{e} ({luck:?}, supply {supply}, order {k})"))?);
                runs += 1;
            }
        }
    }
    Ok((most, runs))
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let opt = |name: &str| args.iter().position(|a| a == name);
    let num = |name: &str, or: u64| opt(name).map_or(or, |i| args[i + 1].parse().unwrap());
    let (ticks, n) = (num("--ticks", 12000), num("--orders", 6) as usize);
    let cheap = opt("--cheap").is_some();
    let mut files = vec![];
    let mut i = 0;
    while i < args.len() {
        match args[i].as_str() {
            "--ticks" | "--orders" | "--write" => i += 1,
            "--cheap" => {}
            f => files.push(f.to_string()),
        }
        i += 1;
    }
    let mut jobs: Vec<(String, String)> = vec![];
    for f in &files {
        let text = std::fs::read_to_string(f).unwrap();
        if Json::parse(&text).is_ok() { jobs.push((f.clone(), text)) } else { jobs.extend(text.lines().filter(|l| !l.is_empty()).map(|l| (f.clone(), l.to_string()))) }
    }
    let next = std::sync::atomic::AtomicUsize::new(0);
    let lines = std::sync::Mutex::new(vec![]);
    std::thread::scope(|s| {
        for _ in 0..4 {
            s.spawn(|| loop {
                let j = next.fetch_add(1, std::sync::atomic::Ordering::SeqCst);
                let Some((_, text)) = jobs.get(j) else { break };
                let json = Json::parse(text).unwrap();
                let goal = item_id(json.get("goal").and_then(Json::str).unwrap());
                let carries: Vec<String> = json.get("outlets").and_then(Json::arr).unwrap().iter().map(|o| o.get("carries").and_then(Json::str).unwrap().to_string()).collect();
                let base = match Print::parse(text) { Ok(p) => p, Err(e) => { lines.lock().unwrap().push((9999, format!("BAD {e}"))); continue } };
                let belts: Vec<usize> = (0..base.tiles.len()).filter(|&i| base.tiles[i].block == Block::Titanium).collect();
                let mut ways: Vec<u32> = if cheap { (0..1 << belts.len().min(6)).collect() } else { vec![0] };
                ways.sort_by_key(|w| w.count_ones());
                let mut last = String::new();
                // A short look first; the slower belts are tried only if the fast ones do.
                if let Err(e) = check(&base, goal, &carries, 0, 5000) {
                    ways.clear();
                    last = format!("FAIL {} cost {}: {e}", base.name, base.cost());
                }
                for w in ways {
                    let mut p = base.clone();
                    if cheap {
                        belts.iter().enumerate().filter(|(b, _)| w >> b & 1 == 0).for_each(|(_, &i)| p.tiles[i].block = Block::Conveyor);
                    }
                    let (a, b) = p.size();
                    let at = format!("{} {a}x{b} cost {} outlets {}", p.name, p.cost(), carries.len());
                    match check(&p, goal, &carries, 0, 5000).and_then(|_| check(&p, goal, &carries, n, ticks)) {
                        Ok((most, runs)) => {
                            last = format!("PASS {at}: {runs} runs, at most {most} waiting");
                            if let Some(d) = opt("--write") {
                                let mut out = text.clone();
                                if cheap {
                                    // Only the belts change.
                                    let mut at = 0;
                                    for b in 0..belts.len() {
                                        let k = at + out[at..].find("titanium-conveyor").unwrap();
                                        let name = if w >> b & 1 == 0 { "conveyor" } else { "titanium-conveyor" };
                                        out.replace_range(k..k + 17, name);
                                        at = k + name.len();
                                    }
                                }
                                std::fs::write(format!("{}/{}.json", args[d + 1], p.name), out).unwrap();
                            }
                            break;
                        }
                        Err(e) => last = format!("FAIL {at}: {e}"),
                    }
                }
                lines.lock().unwrap().push((base.cost(), last));
            });
        }
    });
    let mut l = lines.into_inner().unwrap();
    l.sort();
    l.iter().for_each(|x| println!("{}", x.1));
}
