//! creep SECONDS SEED SAND five.json: how far can coal alone push the lag? Long beam search on the lag, coal in random fine patterns.
//! SAND: 0 as late as allowed, 1 flooded, 2 random for each leg.
use sim2::{adversary::*, orders::Orders, print::Print, *};
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (secs, seed, sandy): (f64, u64, u32) = (a[0].parse().unwrap(), a[1].parse().unwrap(), a[2].parse().unwrap());
    let p = Print::parse(&std::fs::read_to_string(&a[3]).unwrap()).unwrap();
    let t0 = std::time::Instant::now();
    let mut rng = Rng(seed);
    let first = p.inlets[0].item == COAL;
    let timing = if seed % 2 == 0 { Timing::Nominal } else { Timing::Float };
    let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, power_first: true, ..Options::default() };
    let site = p.site(&o).unwrap().0;
    let orders = Orders::new(&site, &o).unwrap();
    // spread: the smelters' coal, sorted; the lower the poorest one, the better for the adversary
    let score = |w: &World| -> f64 {
        let idle = w.idle(); let ov = (0..w.neighbors().len()).filter(|&b| w.block(b) == Block::Smelter);
        let mut c: Vec<i64> = ov.enumerate().map(|(i, b)| 40 * w.holds(b)[COAL as usize] as i64 - (w.now as i64 - idle[i] as i64).rem_euclid(40)).collect();
        c.sort(); lost(w) as f64 + 0.05 * ((c[4] + c[3]) as f64 - (c[0] + c[1]) as f64)
    };
    let mut beam: Vec<World> = (0..64).map(|_| orders.sample(rng.next())).collect();
    let (mut best, mut at, mut depth, mut said) = (0i64, 0u64, 0, 0);
    while t0.elapsed().as_secs_f64() < secs {
        depth += 1;
        let mut next: Vec<(f64, World)> = vec![];
        for w in &beam { for j in 0..6 {
            let mut v = w.clone(); if j == 0 { next.push((score(&v) - 0.3, v)); continue; }
            let long = [10, 40, 120, 400][rng.below(4)];
            for _ in 0..1 + rng.below(4) {
                let coal = match rng.below(8) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(12) as u32) };
                let sand = match (sandy, rng.below(3)) { (0, _) | (2, 0) => Habit::Late, (1, _) | (2, 1) => Habit::Flood, _ => Habit::Every(2 + rng.below(20) as u32) };
                let leg = Leg { ticks: 1 + rng.below(long) as u32, habits: if first { vec![coal, sand] } else { vec![sand, coal] } };
                leg.each(&mut v, |w| { let l = lost(w); if l > best { best = l; at = w.now as u64; } });
            }
            next.push((score(&v) + rng.below(100) as f64 * 0.02, v));
        } }
        next.sort_by(|x, y| y.0.total_cmp(&x.0)); let mut seen = std::collections::HashSet::new();
        beam = next.into_iter().filter(|x| { let mut k = vec![]; x.1.key(&mut k); seen.insert(k) }).take(64).map(|x| x.1).collect();
        if best >= said + 20 || depth % 400 == 0 { said = best; println!("seed {seed} sand {sandy} {timing:?} depth {depth} lag {best} at tick {at}"); }
    }
    println!("seed {seed} sand {sandy} {timing:?}: most {best} at tick {at}, depth {depth}");
}
