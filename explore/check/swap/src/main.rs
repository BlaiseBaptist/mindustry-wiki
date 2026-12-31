//! swap PRINT.json ASK SWAPS SECONDS OUTDIR [SEED]
//! Looks for prints that keep ASK silicon a second under the law's supply and outlets, by changing the service blocks of
//! PRINT: smelters, inlets and the node stay, outlets may come and go. Every way to change one tile, then random changes of up to SWAPS tiles, each
//! from the best prints so far, for SECONDS. What passes the quick runs is written to OUTDIR, for `sim2 adversary`.
use sim2::print::{Outlet, Print};
use sim2::*;
use std::collections::HashSet;
use std::sync::Mutex;
use std::time::{Duration, Instant};

/// Smelter-ticks missing against `need` a tick after `ticks`, counted from tick `from`; `None` if coal or sand got out.
/// brings: by feed, one item every so many ticks at most besides what the rule wants (0: none).
fn missing(w: &mut World, need: f64, from: u64, ticks: u64, brings: &[u32]) -> Option<f64> {
    let n = w.idle().len() as f64;
    let mut had = 0;
    for t in 0..ticks {
        if t == from {
            had = w.idle().iter().sum();
        }
        for (k, &b) in brings.iter().enumerate() {
            w.bring(k, b > 0 && t % b as u64 == 0);
        }
        w.tick();
        if t % 512 == 0 && w.delivered(COAL) + w.delivered(SAND) > 0 {
            return None;
        }
    }
    let idle: u64 = w.idle().iter().sum::<u64>() - had;
    (w.delivered(COAL) + w.delivered(SAND) == 0).then(|| idle as f64 - (n - need) * (ticks - from) as f64)
}

/// The work missing in quick runs, one harder than the other; 0 if it passes all.
fn judge(p: &Print, supply: f64, need: f64) -> f64 {
    let bad = 1e9;
    let mut sum = 0.0;
    for (i, (timing, neighbors, ticks, brings)) in [
        (Timing::Nominal, Neighbors::Placed, 12_000, [0, 0]),
        (Timing::Nominal, Neighbors::Reversed, 24_000, [0, 1]),
        (Timing::Float, Neighbors::Shuffled(5), 24_000, [1, 0]),
        (Timing::Float, Neighbors::Shuffled(6), 60_000, [0, 0]),
        (Timing::Nominal, Neighbors::Shuffled(7), 60_000, [1, 1]),
        (Timing::Nominal, Neighbors::Shuffled(8), 60_000, [7, 3]),
    ].into_iter().enumerate() {
        let o = Options { timing, neighbors, supply, feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
        let Ok((site, _)) = p.site(&o) else { return bad };
        let Ok(mut w) = World::new(&site, &o) else { return bad };
        if !w.powered().iter().all(|&x| x) {
            return bad;
        }
        let from = 6000;
        let Some(m) = missing(&mut w, need, from, ticks, &brings) else { return bad };
        // A run may end in the middle of a small round.
        let m = (m / (ticks - from) as f64 - 300.0 / (ticks - from) as f64).max(0.0);
        sum += m;
        if m > 0.0 {
            return sum + (6 - i) as f64;
        }
    }
    sum
}

fn choices() -> Vec<(Block, usize, Option<u8>)> {
    let mut v = vec![];
    for b in [Block::Sorter, Block::InvertedSorter, Block::Unloader] {
        v.extend([SAND, COAL, SILICON].map(|i| (b, 0, Some(i))));
    }
    v.extend([Block::Unloader, Block::Overflow, Block::Underflow, Block::Router, Block::Junction].map(|b| (b, 0, None)));
    for b in [Block::Titanium, Block::Armored, Block::Conveyor] {
        v.extend((0..4).map(|r| (b, r, None)));
    }
    v
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let base = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let ask: f64 = a[1].parse().unwrap();
    let (swaps, seconds): (u64, u64) = (a[2].parse().unwrap(), a[3].parse().unwrap());
    let mut seed: u64 = a.get(5).map_or(1, |s| s.parse().unwrap());
    std::fs::create_dir_all(&a[4]).unwrap();
    let (supply, need) = (ask / base.want, ask / 1.5);
    let inlet = |t: &Place| base.inlets.iter().any(|i| (i.x, i.y) == (t.x, t.y));
    let free: Vec<usize> = (0..base.tiles.len()).filter(|&i| !matches!(base.tiles[i].block, Block::Smelter | Block::Node | Block::Phase | Block::Bridge) && !inlet(&base.tiles[i])).collect();
    let kinds = choices();
    // The sides of these tiles that look out of the print: where an outlet can be.
    let (x0, y0) = (base.tiles.iter().map(|t| t.x).min().unwrap(), base.tiles.iter().map(|t| t.y).min().unwrap());
    let far = |t: &Place| (t.x + t.block.size(), t.y + t.block.size());
    let (w, h) = (base.tiles.iter().map(|t| far(t).0).max().unwrap() - x0, base.tiles.iter().map(|t| far(t).1).max().unwrap() - y0);
    let edges: Vec<(i32, i32, usize)> = free.iter().flat_map(|&i| {
        let t = &base.tiles[i];
        [(t.x == x0 + w - 1, 0), (t.y == y0 + h - 1, 1), (t.x == x0, 2), (t.y == y0, 3)].into_iter().filter(|e| e.0).map(|e| (t.x, t.y, e.1)).collect::<Vec<_>>()
    }).collect();
    let first = judge(&base, supply, need);
    println!("{}: {} free tiles, the print itself misses {first:.4}", a[0], free.len());
    let end = Instant::now() + Duration::from_secs(seconds);
    // Score and print, best first; what was seen; how many passed.
    let state = Mutex::new((vec![(first, base.clone())], HashSet::new(), 0usize, 0usize));
    let singles: Vec<(usize, usize)> = free.iter().flat_map(|&i| (0..kinds.len()).map(move |k| (i, k))).collect();
    let next = std::sync::atomic::AtomicUsize::new(0);
    std::thread::scope(|s| {
        for worker in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            seed += 1;
            let mut z = seed.wrapping_mul(0x9E3779B97F4A7C15) ^ worker as u64;
            let (state, singles, next, kinds, free, base, a, edges) = (&state, &singles, &next, &kinds, &free, &base, &a, &edges);
            s.spawn(move || {
                let mut dice = |n: usize| {
                    z ^= z << 13;
                    z ^= z >> 7;
                    z ^= z << 17;
                    ((z >> 20) % n as u64) as usize
                };
                while Instant::now() < end {
                    let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
                    let mut p = base.clone();
                    let put = |p: &mut Print, i: usize, k: usize| {
                        let t = &mut p.tiles[i];
                        (t.block, t.rot, t.item) = kinds[k];
                    };
                    if let Some(&(i, k)) = singles.get(i) {
                        put(&mut p, i, k);
                    } else {
                        let st = state.lock().unwrap();
                        p = st.0[dice(st.0.len()).min(dice(st.0.len()))].1.clone();
                        drop(st);
                        for _ in 0..=dice(swaps as usize) {
                            put(&mut p, free[dice(free.len())], dice(kinds.len()));
                        }
                        if dice(3) == 0 {
                            let e = edges[dice(edges.len())];
                            match p.outlets.iter().position(|o| (o.x, o.y, o.side) == e) {
                                Some(i) if p.outlets.len() > 1 => drop(p.outlets.remove(i)),
                                Some(_) => {}
                                None => p.outlets.push(Outlet { x: e.0, y: e.1, side: e.2 }),
                            }
                        }
                    }
                    let key = p.json();
                    if !state.lock().unwrap().1.insert(key) {
                        continue;
                    }
                    let score = judge(&p, supply, need);
                    let mut st = state.lock().unwrap();
                    st.3 += 1;
                    if score == 0.0 {
                        st.2 += 1;
                        p.want = ask;
                        p.inlets.iter_mut().for_each(|i| i.rate = if i.item == SAND { 2.0 * ask } else { ask });
                        let name = format!("{}/{:03}-cost{}.json", a[4], st.2, p.cost());
                        std::fs::write(&name, p.json()).unwrap();
                        println!("passes the quick runs: {name}");
                    } else if score < 1e8 {
                        let at = st.0.partition_point(|x| x.0 <= score);
                        st.0.insert(at, (score, p));
                        st.0.truncate(60);
                    }
                }
            });
        }
    });
    let st = state.into_inner().unwrap();
    println!("{} prints tried, {} pass, the best of the others miss {:?}", st.3, st.2, st.0.iter().take(5).map(|x| (x.0 * 1e4).round() / 1e4).collect::<Vec<_>>());
}
