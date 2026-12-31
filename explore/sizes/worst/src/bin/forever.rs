//! One round of supply repeated for ever, from many states: how much work is lost after 1, 2, 4, ... million ticks.
//!   forever RATE TICKS STARTS SEED print.json LEG...      LEG = ticks:habit:habit...   habit = L(ate) F(lood) e(very)N u(p to)N
//! Per start: the most smelter-ticks behind (against the first million) in each stretch, and whether the state repeats exactly.
use sim2::{adversary::*, orders::Orders, *};
use std::sync::atomic::{AtomicU64, Ordering::SeqCst};
fn habit(x: &str) -> Habit {
    match (&x[..1], x[1..].parse().unwrap_or(0)) { ("L", _) => Habit::Late, ("F", _) => Habit::Flood, ("e", n) => Habit::Every(n), (_, n) => Habit::Upto(n) }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (rate, ticks, n, seed): (f64, i64, u64, u64) = (a[0].parse().unwrap(), a[1].parse().unwrap(), a[2].parse().unwrap(), a[3].parse().unwrap());
    let p = print::Print::parse(&std::fs::read_to_string(&a[4]).unwrap()).unwrap();
    let round: Vec<Leg> = a[5..].iter().map(|x| { let v: Vec<&str> = x.split(':').collect(); Leg { ticks: v[0].parse().unwrap(), habits: v[1..].iter().map(|x| habit(x)).collect() } }).collect();
    let next = AtomicU64::new(0);
    std::thread::scope(|s| for _ in 0..4 { s.spawn(|| loop {
        let k = next.fetch_add(1, SeqCst);
        if k >= n { return; }
        let timing = if k % 2 == 0 { Timing::Nominal } else { Timing::Float };
        let tiles = [Neighbors::Reversed, Neighbors::Placed][(k / 2 % 2) as usize];
        let base = Options::default();
        let o = Options { supply: base.supply * rate / p.want, feed: FeedCount::Pattern, exact_clock: true, timing, ..base };
        let site = p.clone().reordered(tiles).site(&o).unwrap().0;
        let mut w = Orders::new(&site, &o).unwrap().sample(seed * 1000 + k);
        w.spare = w.spare_at(rate).unwrap();
        let unit = w.spare.1 as f64;
        // Another start: some thousand ticks of it, begun in the middle of the round.
        let feeds = w.tabs().len();
        Leg { ticks: 1 + (k * 977 % 9001) as u32, habits: vec![if k % 3 == 0 { Habit::Flood } else { Habit::Late }; feeds] }.run(&mut w);
        let (begin, mut stop, mut most, mut first) = (w.now, 1_000_000, i64::MIN, None);
        let (mut line, mut rep) = (String::new(), String::from("no exact repeat"));
        let (mut key, mut saved, mut count, mut mark, mut at) = (vec![], vec![], 0u64, 64u64, (0, 0));
        while w.now - begin < ticks {
            for l in &round { l.run(&mut w); most = most.max(lost(&w)); }
            count += 1;
            w.key(&mut key);
            if key == saved { rep = format!("repeats every {} ticks, losing {:.3}", w.now - at.0, (lost(&w) - at.1) as f64 / unit); break; }
            if count == mark { std::mem::swap(&mut key, &mut saved); at = (w.now, lost(&w)); mark *= 2; }
            if w.now - begin >= stop { let f = *first.get_or_insert(most); line += &format!(" {:.1}", (most - f) as f64 / unit); most = i64::MIN; stop *= 2; }
        }
        println!("{k} {timing:?} {tiles:?}:{line}; {rep}");
    }); });
}
