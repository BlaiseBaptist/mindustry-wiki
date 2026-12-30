//! marks PRINT.json SECONDS [float]: random legs of uneven supply, neighbour orders and counters; keeps the states that lose
//! most or hold least/most, and prints per item the least held when its inlet is full and the most held when a smelter
//! stands still for want of it (all blocks, outside ones and the backlog too). Rates: as filed.
use sim2::{*, adversary::*, print::Print};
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
    // [item][early/late]: least at full; [item][early/late][smelter]: most at idle
    let out = Mutex::new(([[u32::MAX; 2]; 2], vec![[[0u32; 2]; 2]; 6]));
    std::thread::scope(|s| for th in 0..4u64 { let (p, out) = (&p, &out); s.spawn(move || {
        let mut rng = Rng(th * 7919 + 13);
        while t0.elapsed().as_secs() < secs {
            let o = Options { timing, feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(rng.next()), counters: Counters::Random(rng.next()), exact_clock: true, ..Options::default() };
            let site = p.site(&o).unwrap().0;
            let w0 = World::new(&site, &o).unwrap();
            let n = w0.neighbors().len();
            let ov: Vec<usize> = (0..n).filter(|&b| w0.block(b) == Block::Smelter).collect();
            let (mut lo, mut hi) = ([[u32::MAX; 2]; 2], vec![[[0u32; 2]; 2]; 6]);
            let mut kept = vec![w0];
            let weight: Vec<[f64; 3]> = (0..n).map(|_| [0; 3].map(|_| if rng.below(3) == 0 { rng.below(5) as f64 - 2.0 } else { 0.0 })).collect();
            let zeal = [0.0, 1.0, 10.0][rng.below(3)];
            let longest = [40, 200, 1000][rng.below(3)];
            for _ in 0..24 { let mut all = vec![];
                for w in &kept { for _ in 0..6 {
                    let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
                    let mut v = w.clone(); let mut idle = v.idle();
                    leg.each(&mut v, |v| {
                        let late = (v.now > 6000) as usize;
                        let h: Vec<[u32; 4]> = (0..n).map(|b| v.holds(b)).collect();
                        let sum = |i: usize| h.iter().map(|x| x[i]).sum::<u32>() + v.stock_of(1 - i);
                        // feed 0 is coal, feed 1 sand; items: SAND 0, COAL 1
                        for k in 0..2 { if v.stock_of(k) >= 5 { let i = 1 - k; lo[k][late] = lo[k][late].min(sum(i)); } }
                        let now = v.idle();
                        for (j, &b) in ov.iter().enumerate() { if now[j] > idle[j] {
                            if h[b][1] < 1 { hi[j][0][late] = hi[j][0][late].max(sum(1)); }
                            if h[b][0] < 2 { hi[j][1][late] = hi[j][1][late].max(sum(0)); }
                        } }
                        idle = now;
                    });
                    let sc = zeal * lost(&v) as f64 + weight.iter().enumerate().map(|(b, c)| (0..3).map(|i| c[i] * v.holds(b)[i] as f64).sum::<f64>()).sum::<f64>();
                    all.push((sc, v));
                } }
                all.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap()); all.truncate(6);
                kept = all.into_iter().map(|x| x.1).collect();
            }
            let mut g = out.lock().unwrap();
            for k in 0..2 { for l in 0..2 { g.0[k][l] = g.0[k][l].min(lo[k][l]); for j in 0..6 { g.1[j][k][l] = g.1[j][k][l].max(hi[j][k][l]); } } }
        }
    }); });
    let g = out.into_inner().unwrap();
    for k in 0..2 { println!("{}: least held at a full inlet: {} to tick 6000, {} after; most held when a smelter lacks it (to tick 6000, after): {:?}", ["coal", "sand"][k], g.0[k][0], g.0[k][1], (0..6).map(|j| g.1[j][k]).collect::<Vec<_>>()); }
}
