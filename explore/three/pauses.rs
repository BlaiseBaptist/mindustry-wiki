//! pauses print.json seeds first-seed: an inlet, or both, gets its items in lumps with long pauses (far less than the print needs), then steady full supply.
//! Does the print come back to full work? Tiles placed in order, reversed and shuffled; both timings; random neighbor orders and counters.
use sim2::*;
struct Rng(u64);
impl Rng { fn below(&mut self, n: u64) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); (z ^ (z >> 31)) % n } }
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let text = std::fs::read_to_string(&a[1]).unwrap();
    let (n, first): (u64, u64) = (a[2].parse().unwrap(), a[3].parse().unwrap());
    let threads = std::thread::available_parallelism().unwrap().get() as u64;
    let bad = std::sync::Mutex::new(Vec::new());
    let least = std::sync::Mutex::new(vec![(i64::MAX, 0u64); 5]);
    std::thread::scope(|s| for t in 0..threads {
        let (text, bad, least) = (&text, &bad, &least);
        s.spawn(move || for seed in (first..first + n).filter(|k| k % threads == t) {
            let mut rng = Rng(seed.wrapping_mul(0x9E3779B97F4A7C15) ^ 77);
            let tiles = match seed % 4 { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, _ => Neighbors::Shuffled(seed) };
            let p = print::Print::parse(text).unwrap().reordered(tiles);
            let o = Options { timing: if seed / 4 % 2 == 0 { Timing::Nominal } else { Timing::Float }, feed: FeedCount::Pattern, supply: 1e-3,
                neighbors: Neighbors::Shuffled(seed ^ 5), counters: Counters::Random(seed), ..Default::default() };
            let mut w = p.world(&o).unwrap();
            let rates: Vec<f64> = p.inlets.iter().map(|i| i.rate / 60.0).collect();
            let mode = (seed / 8 % 5) as usize; // 0, 1: only this inlet has pauses; 2: both; 3: long floods and stops of both; 4: one stops for good for a while
            let k = rates.len();
            let (mut left, mut on, mut owed) = (vec![0u32; k], vec![true; k], vec![0f64; k]);
            let storm = 2000 + rng.below(20000);
            let steady = 24000;
            let mut before = 0u64;
            for tick in 0..storm + steady {
                if tick == storm + steady / 2 { before = w.crafts().iter().sum() }
                for i in 0..k {
                    let calm = tick >= storm || (mode < 2 && i % 2 != mode);
                    owed[i] += rates[i];
                    let due = owed[i] >= 1.0; if due { owed[i] -= 1.0 }
                    if calm { w.bring(i, due); continue }
                    if left[i] == 0 { on[i] = !on[i]; left[i] = match mode { 3 => 200 + rng.below(3000) as u32, 4 => if on[i] { 1 + rng.below(100) as u32 } else { 1000 + rng.below(6000) as u32 },
                        _ => if on[i] { 1 + rng.below(60) as u32 } else { 20 + rng.below(900) as u32 } } }
                    left[i] -= 1;
                    w.bring(i, on[i]);
                }
                w.tick();
            }
            let made = w.crafts().iter().sum::<u64>() - before;
            let want = (p.smelters() as i64) * (steady as i64 / 2) / 40;
            let gap = made as i64 - want;
            let mut l = least.lock().unwrap(); if gap < l[mode].0 { l[mode] = (gap, seed) } drop(l);
            if gap < -12 { bad.lock().unwrap().push((seed, gap)) }
        });
    });
    let mut b = bad.into_inner().unwrap(); b.sort();
    println!("{}: {} runs from {}; {} do not come back; fewest crafts against full work in the last 12000 ticks, by mode: {:?}; first bad {:?}", a[1], n, first, b.len(), least.into_inner().unwrap(), &b[..b.len().min(8)]);
}
