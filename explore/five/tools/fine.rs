//! fine PRINT.json SECONDS WIDTH TICKS SMELTERS ITEM [float] [seed]: a beam over short legs of supply (1 to 9 ticks late or flooding, for each
//! inlet) that keeps ITEM (sand or coal) from the smelters listed (0,3: counted in the file's order). Each round takes a new
//! neighbour order and new counters. Reports the smelter-ticks lost over time in the best one.
use sim2::{*, adversary::*, print::Print, orders::Orders};
use std::sync::Mutex;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
struct Node { w: World, legs: Option<std::sync::Arc<Link>>, score: f64 }
struct Link { leg: Leg, up: Option<std::sync::Arc<Link>> }
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let (secs, width, ticks): (u64, usize, i64) = (a[1].parse().unwrap(), a[2].parse().unwrap(), a[3].parse().unwrap());
    let set: Vec<usize> = a[4].split(',').map(|x| x.parse().unwrap()).collect();
    let (item, need) = if a[5] == "sand" { (0usize, 2.0) } else { (1, 1.0) };
    let timing = if a.get(6).map_or(false, |x| x == "float") { Timing::Float } else { Timing::Nominal };
    let seed: u64 = a.get(7).map_or(1, |x| x.parse().unwrap());
    let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
    let site = p.site(&o).unwrap().0;
    let all = Orders::new(&site, &o).unwrap();
    let fixed: Option<u64> = a.get(8).and_then(|x| x.parse().ok());
    let t0 = std::time::Instant::now();
    let best = Mutex::new((0u64, String::new()));
    let rounds = std::sync::atomic::AtomicU64::new(0);
    std::thread::scope(|s| for th in 0..4u64 { let (all, set, best, rounds) = (&all, &set, &best, &rounds); s.spawn(move || {
        let mut rng = Rng(seed * 1009 + th);
        while t0.elapsed().as_secs() < secs {
            let n = fixed.unwrap_or_else(|| rng.next());
            let w0 = all.sample(n);
            let ov: Vec<usize> = (0..w0.neighbors().len()).filter(|&b| w0.block(b) == Block::Smelter).collect();
            let unit = 40.0 / need; let grain = if timing == Timing::Float { 40.0 } else { 1.0 };
            let score = |w: &World| -> f64 { let (idle, pr) = (w.idle(), w.progress_of());
                set.iter().map(|&j| idle[j] as f64 - unit * w.holds(ov[j])[item] as f64 + grain * pr[j]).sum::<f64>() };
            let mut w0 = w0;
            for _ in 0..rng.below(30) { let leg = Leg { ticks: 1 + rng.below(120) as u32, habits: (0..2).map(|_| match rng.below(4) { 0 | 1 => Habit::Late, 2 => Habit::Flood, _ => Habit::Every(2 + rng.below(38) as u32) }).collect() }; leg.run(&mut w0); }
            let (t1, l1) = (w0.now, lost(&w0)); let mut deep = f64::MAX; let mut path: Vec<(i64, i64)> = vec![];
            let left = |w: &World| -> f64 { let pr = w.progress_of(); set.iter().map(|&j| unit * w.holds(ov[j])[item] as f64 - grain * pr[j]).sum::<f64>() };
            let mut kept = vec![Node { score: score(&w0), w: w0, legs: None }];
            let mut trace = vec![]; let mut low = vec![]; let mut key = vec![];
            while kept[0].w.now < t1 + ticks {
                let step = 1 + rng.below(6) as u32;
                let before = kept[0].w.now / 1000;
                let mut next: Vec<Node> = vec![]; let mut seen = std::collections::HashSet::new();
                for x in &kept { for c in 0..4 {
                    if c >= 2 && rng.below(4) > 0 { continue; }
                    let habits = vec![if c & 1 == 0 { Habit::Late } else { Habit::Flood }, if c >= 2 { Habit::Late } else { Habit::Flood }];
                    let leg = Leg { ticks: step, habits };
                    let mut v = x.w.clone(); leg.run(&mut v);
                    v.key(&mut key);
                    use std::hash::{Hash, Hasher}; let mut h = std::collections::hash_map::DefaultHasher::new(); key.hash(&mut h);
                    if !seen.insert(h.finish()) { continue; }
                    let sc = score(&v) + rng.below(1000) as f64 / 1000.0 * 6.0;
                    next.push(Node { w: v, legs: Some(std::sync::Arc::new(Link { leg, up: x.legs.clone() })), score: sc });
                } }
                next.sort_by(|a, b| b.score.partial_cmp(&a.score).unwrap()); next.truncate(width);
                kept = next;
                { let d = kept.iter().map(|x| left(&x.w)).fold(f64::MAX, f64::min) as i64; let k = ((kept[0].w.now - t1) / 1000) as usize; while path.len() <= k { path.push((i64::MAX, 0)); } path[k].0 = path[k].0.min(d); path[k].1 = lost(&kept[0].w) as i64 - l1 as i64; }
                if kept[0].w.now > t1 + ticks / 2 { deep = deep.min(kept.iter().map(|x| left(&x.w)).fold(f64::MAX, f64::min)); }
                if kept[0].w.now / 1000 > before { trace.push(kept.iter().map(|x| lost(&x.w)).max().unwrap()); low.push(set.iter().map(|&j| kept[0].w.holds(ov[j])[item]).sum::<u32>()); }
                if t0.elapsed().as_secs() > secs + 25 { break; }
            }
            rounds.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            let x = kept.iter().max_by_key(|x| lost(&x.w)).unwrap();
            let late = lost(&x.w).saturating_sub(trace.get(trace.len() / 2).copied().unwrap_or(0));
            if std::env::var("ALL").is_ok() { println!("{} {n} {} {path:?}", deep as i64, late); }
            let mut b = best.lock().unwrap();
            if late >= b.0 { let h: Vec<_> = ov.iter().map(|&b| x.w.holds(b)[..3].to_vec()).collect();
                *b = (late, format!("order {n}: lost after each 1000 ticks {trace:?}, held then {low:?}, idle {:?}, hold sand/coal/silicon {h:?}", x.w.idle())); }
        }
    }); });
    let b = best.into_inner().unwrap(); println!("{} {} {} rounds {}: {}", a[0].rsplit('/').next().unwrap(), a[4], a[5], rounds.into_inner(), b.1);
}
