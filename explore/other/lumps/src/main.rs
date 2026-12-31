//! lumps SECONDS PRINT.json...: does a print recover from supply that comes in lumps with long pauses?
//! Each inlet by itself, or all at once, gets lumps of 1 to 400 items (one a tick while there is room) with pauses of 1 to 5000 ticks, for up to
//! 30,000 ticks; the other inlets are steady, flooded or empty meanwhile. This breaks the promise of AnyUp on purpose. Then all inlets
//! are steady at just the rate used. A print passes if no smelter is idle in the last 10,000 of 60,000 such ticks.
//! Tiles placed in the order of the file, reversed, or shuffled; neighbor orders and counters likewise.
use sim2::{adversary::*, orders::Orders, print::Print, *};
use std::sync::Mutex;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let secs: f64 = a[0].parse().unwrap();
    for f in &a[1..] {
        let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
        let ni = p.inlets.len();
        let rates: Vec<f64> = p.inlets.iter().map(|i| i.rate / 60.0).collect();
        let t0 = std::time::Instant::now();
        let out = Mutex::new((0u64, 0u64, vec![0u64; ni + 1], String::new(), 0u64));
        std::thread::scope(|s| for th in 0..2u64 { let (p, rates, out) = (&p, &rates, &out); s.spawn(move || {
            let mut rng = Rng(11 + th);
            while t0.elapsed().as_secs_f64() < secs {
                let mut q = p.clone();
                let build = rng.below(3);
                if build == 1 { q.tiles.reverse() } else if build == 2 { for i in (1..q.tiles.len()).rev() { let j = rng.below(i + 1); q.tiles.swap(i, j) } }
                let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
                // the promise is set almost to nothing, so that `bring` alone decides
                let o = Options { timing, feed: FeedCount::Pattern, supply: 0.0001, exact_clock: true, power_first: true, ..Options::default() };
                let site = match q.site(&o) { Ok(x) => x.0, Err(e) => { eprintln!("{f}: {e}"); return } };
                let mut w = match rng.below(3) {
                    0 => World::new(&site, &Options { neighbors: Neighbors::Placed, ..o.clone() }).unwrap(),
                    1 => World::new(&site, &Options { neighbors: Neighbors::Reversed, ..o.clone() }).unwrap(),
                    _ => Orders::new(&site, &o).unwrap().sample(rng.next()),
                };
                let who = rng.below(ni + 1); // ni: all of them
                let other = rng.below(3);
                let (big, long) = ([8, 60, 400][rng.below(3)], [60, 600, 5000][rng.below(3)]);
                let steady = |t: u64, k: usize| ((t + 1) as f64 * rates[k] + 1e-9).floor() > (t as f64 * rates[k] + 1e-9).floor();
                let mut left = vec![(0usize, 0usize); ni]; // items left of the lump, ticks left of the pause
                let rough = 2000 + rng.below(28000) as u64;
                for t in 0..rough { for k in 0..ni {
                    let b = if who == ni || who == k {
                        if left[k] == (0, 0) { left[k] = (1 + rng.below(big), 1 + rng.below(long)); }
                        if left[k].0 > 0 { if w.tabs()[k].0 < 5 { left[k].0 -= 1; true } else { false } } else { left[k].1 -= 1; false }
                    } else { match other { 0 => steady(t, k), 1 => true, _ => false } };
                    w.bring(k, b); } w.tick(); }
                for t in 0..50000 { for k in 0..ni { w.bring(k, steady(t, k)); } w.tick(); }
                let i0: u64 = w.idle().iter().sum();
                for t in 50000..60000 { for k in 0..ni { w.bring(k, steady(t, k)); } w.tick(); }
                let idle = w.idle().iter().sum::<u64>() - i0;
                let mut g = out.lock().unwrap(); g.0 += 1; if idle > 0 { g.1 += 1; g.2[who] += 1; if idle > g.4 { g.4 = idle; g.3 = format!("build {build}, {timing:?}, uneven {who}, others {other}, lumps {big}, pauses {long}, {rough} ticks: {idle} idle of the last 10,000; lost {}", lost(&w)); } }
            }
        }); });
        let g = out.into_inner().unwrap();
        println!("{f}: {} runs, {} don't recover {}", g.0, g.1, if g.1 > 0 { format!("(by uneven inlet, last is all: {:?}); worst: {}", g.2, g.3) } else { String::new() });
    }
}
