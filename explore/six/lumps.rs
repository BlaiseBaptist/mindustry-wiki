//! lumps PRINT.json SECONDS [float]: each inlet by itself brings lumps of 1 to 400 items (one a tick), then nothing for up to 6000
//! ticks, against every guarantee. Then supply comes evenly again, just enough, or in plenty, for 24,000 ticks. A smelter that stood still in
//! the last 6000 of them hasn't recovered. Tiles placed, reversed and in random orders, random neighbours and counters.
use sim2::{*, print::Print};
use std::sync::Mutex;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let secs: u64 = a[1].parse().unwrap();
    let timing = if a.get(2).is_some() { Timing::Float } else { Timing::Nominal };
    let t0 = std::time::Instant::now();
    let out = Mutex::new((0u64, 0u64, 0u64, 0u64));
    std::thread::scope(|s| for th in 0..4u64 { let (p, out) = (&p, &out); s.spawn(move || {
        let mut rng = Rng(th * 7919 + 77);
        while t0.elapsed().as_secs() < secs {
            let kind = rng.below(4);
            let q = match kind { 0 => p.clone(), 1 => p.reordered(Neighbors::Reversed), _ => p.reordered(Neighbors::Shuffled(rng.next())) };
            let o = Options { timing, feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(rng.next()), counters: Counters::Random(rng.next()), exact_clock: true, supply: std::env::var("SUPPLY").map_or(1.0, |v| v.parse().unwrap()), ..Options::default() };
            let mut w = World::new(&q.site(&o).unwrap().0, &o).unwrap();
            if rng.below(2) == 0 { w.shuffle(rng.next()); }
            let mut left = [0u32; 2]; let mut on = [false; 2];
            let long = [200, 1500, 6000][rng.below(3)];
            for _ in 0..2000 + rng.below(30000) {
                for k in 0..2 { if left[k] == 0 { on[k] = !on[k]; left[k] = 1 + if on[k] { rng.below(400) } else { rng.below(long) } as u32; } left[k] -= 1; w.pause(k, !on[k]); w.bring(k, on[k]); }
                w.tick();
            }
            let plenty = rng.below(4);
            for k in 0..2 { w.pause(k, false); w.bring(k, plenty >> k & 1 == 1); }
            for _ in 0..18000 { w.tick(); }
            let before = w.idle();
            for _ in 0..6000 { w.tick(); }
            let miss: Vec<u64> = w.idle().iter().zip(&before).map(|(a, b)| a - b).collect();
            let m: u64 = miss.iter().sum();
            let mut g = out.lock().unwrap(); g.0 += 1; g.3 = g.3.max(m); if m > 0 { g.1 += 1; if m > std::env::var("MOST").map_or(400, |v| v.parse().unwrap()) { g.2 += 1; if g.2 < 6 { println!("kind {kind} plenty {plenty}: still standing {miss:?}, held {:?}", (0..w.neighbors().len()).map(|b| w.holds(b)).collect::<Vec<_>>()); } } }
        }
    }); });
    let g = out.into_inner().unwrap();
    println!("{} {:?}: {} runs, {} with any stand in the last 6000 ticks, {} with more than 400 smelter ticks, most {}", a[0].rsplit('/').next().unwrap(), timing, g.0, g.1, g.2, g.3);
}
