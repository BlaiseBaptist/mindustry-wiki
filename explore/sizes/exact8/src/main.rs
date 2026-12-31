//! Does a print keep up at exactly 8 silicon a second (160 units), in the game's own timing, over billions of ticks?
//!
//!   exact8 TICKS PARTS ORDERS print.json...
//!
//! model/AnySupply.bend asks for the smelters' working ticks there: with six smelters, 8 a second is 16/3 working ticks a tick,
//! so they may stand still for 2/3 of a tick a tick, and be behind by a constant at most. The debt is what they stood still
//! beyond that. TICKS are cut into PARTS, and the debt at the end of each is printed, for the supplies 8 and 16 (exact),
//! 8.8 and 17.6, 11 and 30 (full), with the tiles as placed and reversed, and ORDERS random neighbor orders and unloader starts of each.
//! Only the worst run of a print is printed, and how many of its runs end behind by more than at a quarter of the time.
use sim2::{drift::drift, orders::Orders, *};
use std::sync::{atomic::{AtomicUsize, Ordering::Relaxed}, Mutex};

/// Debt in thirds of a tick at the end of each part, whether it repeats exactly, and if so the debt a repeat adds.
fn debts(mut w: World, part: u64, parts: u64) -> (Vec<i64>, Option<(u64, i64)>) {
    let (mut debt, mut out) = (0i64, vec![]);
    for _ in 0..parts {
        let (now, idle) = (w.now as u64, w.idle().iter().sum::<u64>());
        let d = drift(w, now + part, now + 40_000_000, false);
        debt += 3 * (d.idle.iter().sum::<u64>() - idle) as i64 - 2 * (d.ticks - now) as i64;
        out.push(debt);
        if d.leak.is_some() { out.push(i64::MAX); return (out, None); }
        if let Some(r) = d.repeat { return (out, Some((r.ticks, 3 * r.idle.iter().sum::<u64>() as i64 - 2 * r.ticks as i64))); }
        if d.ticks < now + part { out.push(i64::MIN); return (out, None); } // too much to simulate
        w = d.end.unwrap();
    }
    (out, None)
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (ticks, parts, orders): (u64, u64, u64) = (a[0].parse().unwrap(), a[1].parse().unwrap(), a[2].parse().unwrap());
    let (next, print) = (AtomicUsize::new(3), Mutex::new(()));
    std::thread::scope(|s| for _ in 0..4 { s.spawn(|| loop {
        let k = next.fetch_add(1, Relaxed);
        if k >= a.len() { break; }
        let mut all = vec![];
        for (coal, sand) in [(8.0, 16.0), (8.8, 17.6), (11.0, 30.0)] {
            for (tiles, t) in [("placed", Neighbors::Placed), ("reversed", Neighbors::Reversed)] {
                let mut p = print::Print::parse(&std::fs::read_to_string(&a[k]).unwrap()).unwrap().reordered(t);
                for i in &mut p.inlets { i.rate = if i.item == COAL { coal } else { sand }; }
                let o = Options { exact_clock: true, timing: Timing::Float, ..Options::default() };
                let site = p.site(&o).unwrap().0;
                let every = Orders::new(&site, &o).unwrap();
                for seed in 0..orders { all.push((debts(every.sample(seed), ticks / parts, parts), coal, tiles, seed)); }
            }
        }
        let grows = |x: &(Vec<i64>, Option<(u64, i64)>)| match x.1 { Some((_, g)) => g > 0, None => x.0.last() > x.0.get(parts as usize / 4) };
        let n = all.iter().filter(|x| grows(&x.0)).count();
        let bad = all.iter().max_by_key(|x| (grows(&x.0), *x.0.0.last().unwrap())).unwrap();
        let _l = print.lock().unwrap();
        println!("{} behind {n} of {} | worst: coal {} tiles {} order {} | debt in thirds of a tick {:?} repeat {:?}", a[k].rsplit('/').next().unwrap(), all.len(), bad.1, bad.2, bad.3, bad.0.0, bad.0.1);
    }); });
}
