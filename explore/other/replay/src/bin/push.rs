//! push SECONDS SEED [WEIGHT] five.json: a beam search for supply that pushes the main line of FiveSand: lag + (what A and R may still lack of sand).
//! The limit is 1025. x6 = x8 = 1, so what is found is a lower bound of the true worst. Prints the best state of each round.
use sim2::{adversary::*, orders::Orders, print::Print, *};
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (secs, seed): (f64, u64) = (a[0].parse().unwrap(), a[1].parse().unwrap());
    let p = Print::parse(&std::fs::read_to_string(&a[2]).unwrap()).unwrap();
    let t0 = std::time::Instant::now();
    let mut rng = Rng(seed);
    let mut all = 0i64;
    let mut round = 0;
    while t0.elapsed().as_secs_f64() < secs {
        round += 1;
        let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
        let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, power_first: true, ..Options::default() };
        let site = p.site(&o).unwrap().0;
        let orders = Orders::new(&site, &o).unwrap();
        let smelters: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block == Block::Smelter).map(|t| (t.x as i32, t.y as i32)).collect();
        let at = |x: i32, y: i32| smelters.iter().position(|&s| s == (x, y)).unwrap();
        let ids = [at(0, 2), at(2, 1), at(0, 0), at(4, 0), at(5, 2)];
        let look = |w: &World| -> (i64, i64, [i64; 5], [i64; 5]) {
            let idle = w.idle(); let ov: Vec<usize> = (0..w.neighbors().len()).filter(|&b| w.block(b) == Block::Smelter).collect();
            let (mut s, mut c) = ([0i64; 5], [0i64; 5]);
            for i in 0..5 { let k = ids[i]; let prog = (w.now as i64 - idle[k] as i64).rem_euclid(40); let h = w.holds(ov[k]); s[i] = 20 * h[SAND as usize] as i64 - prog; c[i] = 40 * h[COAL as usize] as i64 - prog; }
            let lag = lost(w); (lag, lag + (21 - s[2]).max(0) + (21 - s[3]).max(0), s, c)
        };
        let mut beam: Vec<(World, Vec<String>)> = (0..60).map(|_| (orders.sample(rng.next()), vec![])).collect(); let mut log: Vec<String> = vec![];
        let (mut best, mut what, mut stale) = (0i64, String::new(), 0);
        while stale < std::env::var("STALE").map_or(25, |s| s.parse().unwrap()) && t0.elapsed().as_secs_f64() < secs {
            let mut next: Vec<(i64, World, Vec<String>)> = vec![]; let old = best;
            for (w, l0) in &beam { for j in 0..8 {
                let mut v = w.clone(); let mut l = l0.clone(); let mut was = w.idle();
                if j > 0 {
                    let long = [12, 40, 150, 600][rng.below(4)];
                    let leg = Leg { ticks: 1 + rng.below(long) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
                    leg.each(&mut v, |w| { let (lag, m, s, c) = look(w); let now = w.idle();
                        for i in 0..5 { let k = ids[i]; if now[k] > was[k] && lag > 860 { l.push(format!("  t {} {} idle, main {m} lag {lag} sand {s:?} coal {c:?} free P {} O {} belt {}", w.now, ["L","H","A","R","E"][i], w.tabs()[1].0, w.tabs()[0].0, (0..w.neighbors().len()).filter(|&b| matches!(w.block(b), Block::Conveyor | Block::Titanium)).map(|b| w.holds(b)[COAL as usize]).sum::<u32>())); } } was = now;
                        if m > best { log = l.clone(); best = m; what = format!("lag {lag} sand {s:?} coal {c:?}"); } });
                }
                let (lag, m, _, _) = look(&v); next.push((2 * m + lag + rng.below(20) as i64, v, l));
            } }
            next.sort_by_key(|x| -x.0); let mut seen = std::collections::HashSet::new();
            beam = next.into_iter().filter(|x| { let mut k = vec![]; x.1.key(&mut k); seen.insert(k) }).take(60)
                .map(|x| (x.1, x.2)).collect();
            if best > old { stale = 0 } else { stale += 1 }
        }
        if best > all { let n = log.len(); println!("{}", log[n.saturating_sub(60)..].join("\n")); } all = all.max(best);
        println!("seed {seed} round {round} {timing:?}: main {best}, {what}");
    }
    println!("seed {seed}: most {all}");
}
