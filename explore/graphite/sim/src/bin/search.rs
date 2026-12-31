//! press-search W H K CAP [--all]
//! Every print of K presses in a W x H box whose blocks besides the presses cost at most CAP: which of them
//! run at full speed (Nominal timing, supply 1 and 1.5), cheapest first. One coal inlet, up to three outlets.
//! Left out: distributors, mass drivers, and plastanium conveyors unless two are side by side.
use press::print::{Inlet, Outlet, Print};
use press::*;
use std::sync::{atomic::{AtomicUsize, Ordering::Relaxed}, Mutex};

type Cell = Option<Place>;

fn presses(w: i32, h: i32, k: usize) -> Vec<Vec<(i32, i32)>> {
    let mut out: Vec<Vec<(i32, i32)>> = vec![];
    let spots: Vec<(i32, i32)> = (0..h - 1).flat_map(|y| (0..w - 1).map(move |x| (x, y))).collect();
    fn go(spots: &[(i32, i32)], from: usize, k: usize, now: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if now.len() == k {
            return out.push(now.clone());
        }
        for i in from..spots.len() {
            let (x, y) = spots[i];
            if now.iter().all(|&(a, b)| (a - x).abs() >= 2 || (b - y).abs() >= 2) {
                now.push((x, y));
                go(spots, i + 1, k, now, out);
                now.pop();
            }
        }
    }
    go(&spots, 0, k, &mut vec![], &mut out);
    // One of each set of mirror images and turns.
    out.retain(|l| {
        let images = (0..8).filter(|&m| m < 4 || w == h).map(|m| {
            let mut v: Vec<(i32, i32)> = l.iter().map(|&(x, y)| {
                let x = if m & 1 == 1 { w - 2 - x } else { x };
                let y = if m & 2 == 2 { h - 2 - y } else { y };
                if m & 4 == 4 { (y, x) } else { (x, y) }
            }).collect();
            v.sort_by_key(|&(x, y)| (y, x));
            v
        });
        let mut own = l.clone();
        own.sort_by_key(|&(x, y)| (y, x));
        images.min().unwrap() == own
    });
    out
}

/// The blocks a cell may hold.
fn choices(x: i32, y: i32, free: &[(i32, i32)], cap: u32) -> Vec<Cell> {
    use Block::*;
    let mut v = vec![None];
    let p = |b, r| Place::new(b, x, y, r);
    for r in 0..4 {
        v.extend([Some(p(Conveyor, r)), Some(p(Titanium, r)), Some(p(Armored, r))]);
        let (dx, dy) = D4[r];
        if free.contains(&(x + dx, y + dy)) || free.contains(&(x - dx, y - dy)) {
            v.push(Some(p(Plastanium, r)));
        }
    }
    v.extend([Some(p(Junction, 0)), Some(p(Router, 0)), Some(p(Overflow, 0)), Some(p(Underflow, 0))]);
    for item in [None, Some(COAL), Some(GRAPHITE)] {
        for b in [Sorter, InvertedSorter, Unloader] {
            v.push(Some(Place { item, ..p(b, 0) }));
        }
    }
    for b in [Bridge, Phase] {
        v.push(Some(p(b, 0)));
        for &(a, c) in free {
            let range = if b == Bridge { 4 } else { 12 };
            if (a == x) != (c == y) && (a - x).abs() + (c - y).abs() <= range {
                v.push(Some(Place { to: Some((a, c)), ..p(b, 0) }));
            }
        }
    }
    v.retain(|c| c.as_ref().map_or(0, |c| c.block.cost()) <= cap);
    v
}

/// What could go where, if everything accepted whatever it ever could: whether every press can get coal and be
/// rid of its graphite, and whether every block is of use.
struct Reach<'a> {
    w: i32,
    h: i32,
    at: &'a [i32],
    cells: &'a [Cell],
    n: usize,
    /// The cells not chosen yet: they could be anything, so whatever gets there can go anywhere.
    open: u32,
}
impl Reach<'_> {
    fn who(&self, x: i32, y: i32) -> i32 {
        if (0..self.w).contains(&x) && (0..self.h).contains(&y) { self.at[(y * self.w + x) as usize] } else { -9 }
    }
    /// Presses 0.., free cells 100.. Items that enter `start` = (x, y, direction): the presses reached, the open
    /// sides reached, the cells passed.
    fn flow(&self, starts: &[(i32, i32, usize)], item: u8, used: &mut u32) -> (u32, Vec<(i32, i32, usize)>) {
        use Block::*;
        let (mut fed, mut out) = (0u32, vec![]);
        let mut seen = [[false; 5]; 16];
        let mut todo: Vec<(i32, i32, usize, bool)> = starts.iter().map(|s| (s.0, s.1, s.2, true)).collect();
        let mut free = false;
        while let Some((x, y, d, belt)) = todo.pop() {
            let who = self.who(x, y);
            if who == -9 {
                out.push((x - D4[d].0, y - D4[d].1, d));
                continue;
            }
            if who < 100 {
                if who >= 0 { fed |= 1 << who; }
                continue;
            }
            let c = (who - 100) as usize;
            if self.open >> c & 1 == 1 {
                if !std::mem::replace(&mut free, true) {
                    // All open cells and all ends of bridges.
                    for v in 0..self.h { for u in 0..self.w {
                        let i = self.who(u, v) - 100;
                        if i < 0 { continue }
                        let bridge = self.cells[i as usize].as_ref().is_some_and(|c| matches!(c.block, Bridge | Phase));
                        if self.open >> i & 1 == 1 || bridge {
                            if bridge { *used |= 1 << i; }
                            for e in 0..4 { todo.push((u + D4[e].0, v + D4[e].1, e, true)); }
                        }
                    } }
                }
                continue;
            }
            let Some(p) = &self.cells[c] else { continue };
            let step = |e: usize| (x + D4[e].0, y + D4[e].1, e);
            let back = (d + 2) % 4;
            let exits: Vec<usize> = match p.block {
                Conveyor | Titanium | Armored => {
                    if p.rot == back || p.block == Armored && !belt && p.rot != d { continue }
                    vec![p.rot]
                }
                Plastanium => if p.rot == back { continue } else { vec![0, 1, 2, 3] },
                Junction => vec![d],
                Router | Overflow | Underflow => (0..4).filter(|&e| p.block == Router || e != back).collect(),
                Sorter | InvertedSorter => {
                    if (p.item == Some(item)) != (p.block == InvertedSorter) { vec![d] } else { vec![(d + 1) % 4, (d + 3) % 4] }
                }
                Bridge | Phase => match p.to {
                    Some(t) => {
                        if (x - t.0).signum() == D4[d].0 && (y - t.1).signum() == D4[d].1 { continue }
                        let e = (0..4).find(|&e| (D4[e].0, D4[e].1) == ((t.0 - x).signum(), (t.1 - y).signum())).unwrap();
                        let j = (self.who(t.0, t.1) - 100) as usize;
                        *used |= 1 << c;
                        if self.open >> j & 1 == 1 { todo.push((t.0, t.1, e, false)); continue }
                        let Some(q) = &self.cells[j] else { continue };
                        if q.block != p.block || seen[j][4] { continue }
                        seen[j][4] = true;
                        *used |= 1 << j;
                        if q.to.is_some() {
                            // Goes on along its own link.
                            todo.push((t.0, t.1, e, false));
                        } else {
                            for e2 in 0..4 {
                                if e2 != (e + 2) % 4 { todo.push((t.0 + D4[e2].0, t.1 + D4[e2].1, e2, false)); }
                            }
                        }
                        continue;
                    }
                    // An end takes items from outside only through an inlet's own link.
                    None => if starts.contains(&(x, y, d)) && item == COAL { vec![0, 1, 2, 3] } else { continue },
                },
                _ => continue,
            };
            *used |= 1 << c;
            if std::mem::replace(&mut seen[c][d], true) { continue }
            for e in exits {
                let (u, v, e) = step(e);
                todo.push((u, v, e, p.block.is_belt()));
            }
        }
        (fed, out)
    }
    fn beside(&self, k: usize) -> Vec<(i32, i32, usize)> {
        let mut v = vec![];
        for y in 0..self.h { for x in 0..self.w { if self.who(x, y) == k as i32 {
            for d in 0..4 { let t = (x + D4[d].0, y + D4[d].1); if self.who(t.0, t.1) != k as i32 { v.push((t.0, t.1, d)); } }
        } } }
        v
    }
    /// The open sides that graphite can reach, if the print is of any use with this inlet.
    fn good(&self, inlet: (i32, i32, usize)) -> Option<Vec<(i32, i32, usize)>> {
        let all = (1u32 << self.n) - 1;
        let mut used = 0;
        let (mut fed, _) = self.flow(&[inlet], COAL, &mut used);
        let mut lifts: Vec<(usize, i32, i32, Option<u8>)> = self.cells.iter().enumerate().filter_map(|(i, c)| c.as_ref().filter(|c| c.block == Block::Unloader).map(|c| (i, c.x, c.y, c.item))).collect();
        for y in 0..self.h { for x in 0..self.w {
            let i = self.who(x, y) - 100;
            if i >= 0 && self.open >> i & 1 == 1 { lifts.push((i as usize, x, y, None)); }
        } }
        let around = |x: i32, y: i32| (0..4).map(move |d| (x + D4[d].0, y + D4[d].1, d));
        loop {
            let was = fed;
            for &(i, x, y, item) in &lifts {
                if item != Some(GRAPHITE) && around(x, y).any(|(u, v, _)| { let w = self.who(u, v); (0..100).contains(&w) && fed >> w & 1 == 1 }) {
                    let mut u2 = 0;
                    let got = self.flow(&around(x, y).filter(|t| self.who(t.0, t.1) != -9).collect::<Vec<_>>(), COAL, &mut u2).0;
                    if got != 0 { used |= 1 << i | u2; }
                    fed |= got;
                }
            }
            if fed == was { break }
        }
        if fed != all { return None }
        let mut sides = vec![];
        for k in 0..self.n {
            // Cells beside the press, not the outside: an outlet is a block of the print.
            let mut starts: Vec<_> = self.beside(k).into_iter().filter(|t| self.who(t.0, t.1) >= 100).collect();
            let mut mine = 0;
            for &(i, x, y, item) in &lifts {
                if item != Some(COAL) && around(x, y).any(|(u, v, _)| self.who(u, v) == k as i32) {
                    starts.extend(around(x, y));
                    mine |= 1 << i;
                }
            }
            let out = self.flow(&starts, GRAPHITE, &mut used).1;
            if out.is_empty() { return None }
            used |= mine;
            for o in out { if !sides.contains(&o) { sides.push(o); } }
        }
        let placed = self.cells.iter().enumerate().filter(|(_, c)| c.is_some()).fold(0, |m, (i, _)| m | 1 << i);
        // The belt that brings the coal stands at the inlet's side.
        sides.retain(|s| (s.0, s.1, s.2) != (inlet.0, inlet.1, (inlet.2 + 2) % 4));
        // A belt hands on only where it points; anything else gets a belt outside.
        (used & placed == placed && !sides.is_empty()).then_some(sides)
    }
}

/// Runs at supply `s`: nothing but graphite leaves, and as much as `k` presses make.
fn runs(p: &Print, s: f64, ticks: u64) -> bool {
    let o = Options { timing: Timing::Nominal, supply: s, ..Options::default() };
    let Ok((site, notes)) = p.site(&o) else { return false };
    if !notes.is_empty() { return false }
    let Ok(mut w) = World::new(&site, &o) else { return false };
    let k = p.smelters() as u64;
    let mut at = 0;
    for t in 1..=ticks {
        w.tick();
        if t % 60 == 0 && w.delivered(COAL) > 0 { return false }
        if t == 2700 && w.crafts().iter().any(|&c| c == 0) { return false }
        if t == ticks / 2 { at = w.delivered(GRAPHITE); if at < k * (ticks / 2) / 90 * 3 / 5 { return false } }
    }
    w.delivered(COAL) == 0 && w.delivered(GRAPHITE) - at + 1 >= k * (ticks - ticks / 2) / 90
}

/// The most that is ever missing of what the presses should make, after a start of a minute, and whether
/// something else left.
fn missing(p: &Print, site: &Site, w: &mut World, ticks: u64) -> Option<(i64, i64)> {
    let k = p.smelters() as i64;
    let _ = site;
    let (mut half, mut most) = (0, 0);
    for t in 1..=ticks as i64 {
        w.tick();
        if t % 90 == 0 && t >= 3600 {
            if w.delivered(COAL) > 0 { return None }
            let m = k * (t / 90) - w.delivered(GRAPHITE) as i64;
            if t <= ticks as i64 / 2 { half = half.max(m) } else { most = most.max(m) }
        }
    }
    Some((half, most))
}

/// A print that keeps up under every test: the first test that fails.
fn robust(p: &Print, ticks: u64, orders: u64) -> Option<String> {
    let k = p.smelters() as f64;
    let top = 11.0 / (k * 4.0 / 3.0);
    let feeds: Vec<(f64, FeedCount)> = [1.0, 1.0005, 1.03, 1.3, 2.0, top].iter().filter(|&&s| s <= top + 1e-9).map(|&s| (s, FeedCount::Exact))
        .chain((1..=6).map(|n| (1.0, FeedCount::Uneven(n)))).collect();
    let tests: Vec<(usize, u64)> = (0..feeds.len()).flat_map(|f| (0..orders).map(move |n| (f, n))).collect();
    let (next, bad) = (AtomicUsize::new(0), Mutex::new(None));
    std::thread::scope(|t| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            t.spawn(|| loop {
                let i = next.fetch_add(1, Relaxed);
                if i >= tests.len() || bad.lock().unwrap().is_some() { break }
                let (f, n) = tests[i];
                let o = Options {
                    supply: feeds[f].0, feed: feeds[f].1, via: if n % 2 == 0 { Via::Direct } else { Via::Belt },
                    timing: if n % 4 < 2 { Timing::Float } else { Timing::Nominal }, ..Options::default()
                };
                // The tiles in the file's order and in others.
                let q = if n < 8 { p.clone() } else { p.reordered(Neighbors::Shuffled(n)) };
                let (site, _) = q.site(&o).unwrap();
                let all = orders::Orders::new(&site, &o).unwrap();
                let mut w = if (n as u128) < all.count() && n < 4 { all.world(n as u128) } else { all.sample(n) };
                let r = missing(&q, &site, &mut w, ticks);
                if !matches!(r, Some((h, m)) if m <= h + 6) {
                    *bad.lock().unwrap() = Some(format!("supply {:.4} {:?} order {n}: {}", feeds[f].0, feeds[f].1, r.map_or("coal gets out".into(), |(h, m)| format!("{h} missing at most in the first half, {m} in the second"))));
                }
            });
        }
    });
    bad.into_inner().unwrap()
}

/// Lumpy supply (LUMPS or FAIR_LUMPS in lib.rs), then steady supply for two minutes: the runs after which
/// the print doesn't make all it can in the last 60 seconds, that is, jams for good.
fn jams(p: &Print, base: u64, runs: u64, first: bool) -> Vec<String> {
    let k = p.smelters() as u64;
    let (next, bad) = (AtomicUsize::new(0), Mutex::new(vec![]));
    std::thread::scope(|t| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            t.spawn(|| loop {
                let n = next.fetch_add(1, Relaxed) as u64;
                if n >= runs || first && !bad.lock().unwrap().is_empty() { break }
                let o = Options {
                    supply: 1.0, feed: FeedCount::Uneven(base + n), via: if n / 4 % 2 == 0 { Via::Direct } else { Via::Belt },
                    timing: if n / 8 % 4 == 3 { Timing::Nominal } else { Timing::Float }, neighbors: Neighbors::Shuffled(n), ..Options::default()
                };
                // Built in the file's order, backwards and at random.
                let q = match n % 3 { 0 => p.clone(), 1 => p.reordered(Neighbors::Reversed), _ => p.reordered(Neighbors::Shuffled(n)) };
                let mut w = World::new(&q.site(&o).unwrap().0, &o).unwrap();
                let end = LUMPS_END + 7200;
                let mut at = 0;
                for t in 1..=end { w.tick(); if t == end - 3600 { at = w.delivered(GRAPHITE); } }
                let made = w.delivered(GRAPHITE) - at;
                if made + 3 < k * 40 || w.delivered(COAL) > 0 {
                    bad.lock().unwrap().push((n, format!("seed {} via {:?} {:?} neighbors {n}: {made} of {} graphite in the last minute, {} coal got out", base + n, o.via, o.timing, k * 40, w.delivered(COAL))));
                }
            });
        }
    });
    let mut b = bad.into_inner().unwrap();
    b.sort();
    b.into_iter().map(|x| x.1).collect()
}

fn main() {
    if std::env::args().nth(1).as_deref() == Some("sift") {
        // press-search sift RUNS < found: of the prints of --all, the cheapest that stand lumpy supply and the hard tests.
        let runs = std::env::args().nth(2).unwrap().parse().unwrap();
        let mut left = None;
        let mut seen = std::collections::BTreeMap::new();
        for line in std::io::stdin().lines().map(|l| l.unwrap()) {
            let (c, p) = line.split_once(' ').unwrap();
            let c: u32 = c.parse().unwrap();
            if left.is_some_and(|l| c > l) { break }
            let print = Print::parse(p).unwrap();
            let e = seen.entry(c).or_insert([0; 4]);
            e[0] += 1;
            if jams(&print, FAIR_LUMPS, runs, true).len() > 0 { e[1] += 1; continue }
            if jams(&print, LUMPS, runs, true).len() > 0 { e[2] += 1; continue }
            if robust(&print, 36_000, 24).is_some() { e[3] += 1; continue }
            println!("{c} {p}");
            left = Some(c);
        }
        for (c, e) in seen { eprintln!("  cost {c}: {} prints; {} jam inside the law, {} more with dry pauses, {} more fail the hard tests", e[0], e[1], e[2], e[3]) }
        return;
    }
    if std::env::args().nth(1).as_deref() == Some("jams") {
        // press-search jams RUNS design.json...
        let a: Vec<String> = std::env::args().skip(2).collect();
        let runs = a[0].parse().unwrap();
        for f in &a[1..] {
            let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
            for (name, base) in [("lumps with dry pauses", LUMPS), ("lumps inside the law", FAIR_LUMPS), ("habits inside the law", HABITS)] {
                if std::env::var("KIND").is_ok_and(|k| !name.contains(&k)) { continue }
                let b = jams(&p, base, runs, false);
                println!("{f}: {name}: {} of {runs} runs jam{}", b.len(), b.iter().take(3).map(|s| format!("\n    {s}")).collect::<String>());
            }
        }
        return;
    }
    if std::env::args().nth(1).as_deref() == Some("robust") {
        // press-search robust TICKS ORDERS design.json...
        let a: Vec<String> = std::env::args().skip(2).collect();
        for f in &a[2..] {
            let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
            println!("{f}: {}", robust(&p, a[0].parse().unwrap(), a[1].parse().unwrap()).unwrap_or("keeps up in every test".into()));
        }
        return;
    }
    let a: Vec<String> = std::env::args().skip(1).collect();
    let n = |i: usize| a[i].parse::<i32>().unwrap();
    let (w, h, k, cap) = (n(0), n(1), n(2) as usize, n(3) as u32);
    let layouts = presses(w, h, k);
    let mut jobs = vec![];
    let mut dead = 0;
    for l in &layouts {
        let mut at = vec![-1i32; (w * h) as usize];
        for (i, &(x, y)) in l.iter().enumerate() {
            for (u, v) in [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)] { at[(v * w + u) as usize] = i as i32; }
        }
        let mut free = vec![];
        for y in 0..h { for x in 0..w { if at[(y * w + x) as usize] < 0 { at[(y * w + x) as usize] = 100 + free.len() as i32; free.push((x, y)); } } }
        let touched = (0..k as i32).all(|i| free.iter().any(|&(x, y)| D4.iter().any(|d| { let (u, v) = (x + d.0, y + d.1); (0..w).contains(&u) && (0..h).contains(&v) && at[(v * w + u) as usize] == i })));
        if !touched { dead += 1; continue }
        let picks: Vec<Vec<Cell>> = free.iter().map(|&(x, y)| choices(x, y, &free, cap)).collect();
        for i in 0..picks[0].len() { for j in 0..picks.get(1).map_or(1, |p| p.len()) { jobs.push((l.clone(), at.clone(), free.clone(), picks.clone(), i, j)); } }
    }
    eprintln!("{w}x{h}, {k} presses: {} ways to place them, {dead} with a press that no other block touches, {} parts", layouts.len(), jobs.len());
    let (next, tried, simmed) = (AtomicUsize::new(0), AtomicUsize::new(0), AtomicUsize::new(0));
    let found = Mutex::new(vec![]);
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| loop {
                let j = next.fetch_add(1, Relaxed);
                let Some((l, at, free, picks, i0, i1)) = jobs.get(j) else { break };
                let m = free.len();
                let mut idx = vec![0; m];
                idx[0] = *i0;
                if m > 1 { idx[1] = *i1; }
                let prices: Vec<Vec<u32>> = picks.iter().map(|p| p.iter().map(|c| c.as_ref().map_or(0, |c| c.block.cost())).collect()).collect();
                // Whether some choice of the cells after c could make a print of use.
                let could = |idx: &[usize], c: usize| -> bool {
                    let cells: Vec<Cell> = (0..m).map(|i| if i <= c { picks[i][idx[i]].clone() } else { None }).collect();
                    let open = (1u32 << m) - (2u32 << c);
                    let r = Reach { w, h, at, cells: &cells, n: k, open };
                    free.iter().enumerate().any(|(i, &(x, y))| {
                        if open >> i & 1 == 0 && !cells[i].as_ref().is_some_and(|c| c.block != Block::Unloader) { return false }
                        (0..4).any(|d| {
                            let (u, v) = (x - D4[d].0, y - D4[d].1);
                            !((0..w).contains(&u) && (0..h).contains(&v)) && r.good((x, y, d)).is_some()
                        })
                    })
                };
                if m > 2 && !could(&idx, 1) { continue }
                loop {
                    let cost: u32 = (0..m).map(|c| prices[c][idx[c]]).sum();
                    if cost <= cap {
                        tried.fetch_add(1, Relaxed);
                        let cells: Vec<Cell> = (0..m).map(|c| picks[c][idx[c]].clone()).collect();
                        let r = Reach { w, h, at, cells: &cells, n: k, open: 0 };
                        for c in cells.iter().flatten() {
                            if c.block == Block::Unloader || matches!(c.block, Block::Bridge | Block::Phase) && c.to.is_some() && false { continue }
                            for d in 0..4 {
                                let (u, v) = (c.x - D4[d].0, c.y - D4[d].1);
                                if (0..w).contains(&u) && (0..h).contains(&v) { continue }
                                let Some(sides) = r.good((c.x, c.y, d)) else { continue };
                                for mask in 1u32..1 << sides.len() {
                                    if mask.count_ones() > 3 { continue }
                                    let mut p = Print { want: k as f64 * 2.0 / 3.0 - 1e-9, ..Print::default() };
                                    p.tiles = l.iter().map(|&(x, y)| Place::new(Block::Press, x, y, 0)).chain(cells.iter().flatten().cloned()).collect();
                                    p.inlets.push(Inlet { item: COAL, x: c.x, y: c.y, from: (d + 2) % 4, rate: k as f64 * 4.0 / 3.0 });
                                    for (i, s) in sides.iter().enumerate() { if mask >> i & 1 == 1 { p.outlets.push(Outlet { x: s.0, y: s.1, side: s.2 }); } }
                                    simmed.fetch_add(1, Relaxed);
                                    if runs(&p, 1.0, 7200) && runs(&p, 1.5, 7200) {
                                        found.lock().unwrap().push((p.cost(), p.json().replace('\n', " ")));
                                    }
                                }
                            }
                        }
                    }
                    let mut c = m;
                    let done = 'next: loop {
                        // The next choice for the last cell that has one, then the first that fits for those after it.
                        if c <= 2 { break true }
                        c -= 1;
                        idx[c] += 1;
                        loop {
                            let before: u32 = (0..c).map(|i| prices[i][idx[i]]).sum();
                            while idx[c] < picks[c].len() && (before + prices[c][idx[c]] > cap || c + 1 < m && !could(&idx, c)) { idx[c] += 1; }
                            if idx[c] == picks[c].len() { idx[c] = 0; continue 'next }
                            c += 1;
                            if c == m { break 'next false }
                            idx[c] = 0;
                        }
                    };
                    if done { break }
                }
            });
        }
    });
    let mut found = found.into_inner().unwrap();
    found.sort();
    found.dedup();
    eprintln!("  {} fillings within the cost, {} simulated, {} run", tried.into_inner(), simmed.into_inner(), found.len());
    if a.iter().any(|x| x == "--all") {
        return found.iter().for_each(|(c, p)| println!("{c} {p}"));
    }
    // The cheapest that keep up under the hard tests.
    let (mut good, mut left) = (0, None);
    for (c, p) in &found {
        if left.is_some_and(|l| *c > l) { break }
        match robust(&Print::parse(p).unwrap(), 36_000, 24) {
            None => { println!("{c} {p}"); good += 1; left = Some(*c); }
            Some(why) => if good == 0 { eprintln!("  cost {c} fails: {why}") },
        }
    }
    eprintln!("  {good} prints keep up at the lowest cost");
}
