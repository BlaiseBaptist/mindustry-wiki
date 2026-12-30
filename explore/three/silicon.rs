//! silicon PRINT16.json SECONDS [float]: hostile supply, random neighbor orders and counters; the most finished silicon that each
//! smelter ever held, and for how many ticks in a row it held at least 1..=9. For sim2's src/bin (claude/bend2-check).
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
    let out = Mutex::new((vec![0u32; 5], vec![[0u32; 10]; 5], 0u64, 0u32));
    std::thread::scope(|s| for th in 0..3u64 { let (p, out) = (&p, &out); s.spawn(move || {
        let mut rng = Rng(th * 7919 + 13);
        while t0.elapsed().as_secs() < secs {
            let o = Options { timing, feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(rng.next()), counters: Counters::Random(rng.next()), exact_clock: true, ..Options::default() };
            let site = p.site(&o).unwrap().0;
            let w0 = World::new(&site, &o).unwrap();
            let n = w0.neighbors().len();
            let ov: Vec<usize> = (0..n).filter(|&b| w0.block(b) == Block::Smelter).collect();
            let (mut hi, mut row, mut sum) = (vec![0u32; 5], vec![[0u32; 10]; 5], 0u32);
            let mut kept = vec![(w0, vec![[0u32; 10]; 5])];
            let wt: Vec<f64> = (0..5).map(|_| if rng.below(2) == 0 { rng.below(5) as f64 } else { 0.0 }).collect();
            let longest = [5, 20, 100, 600][rng.below(4)];
            for _ in 0..60 { let mut all = vec![];
                for (w, r) in &kept { for _ in 0..6 {
                    let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
                    let mut v = w.clone(); let mut r = r.clone();
                    leg.each(&mut v, |v| { let mut all5 = 0;
                        for (j, &b) in ov.iter().enumerate() { let m = v.holds(b)[2]; all5 += m; hi[j] = hi[j].max(m);
                            for q in 1..10 { r[j][q] = if m as usize >= q { r[j][q] + 1 } else { 0 }; row[j][q] = row[j][q].max(r[j][q]); } }
                        sum = sum.max(all5); });
                    let sc = ov.iter().enumerate().map(|(j, &b)| wt[j] * v.holds(b)[2] as f64).sum::<f64>() + rng.below(100) as f64 / 200.0;
                    all.push((sc, (v, r)));
                } }
                all.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap()); all.truncate(6);
                kept = all.into_iter().map(|x| x.1).collect();
            }
            let mut g = out.lock().unwrap(); g.2 += 1; g.3 = g.3.max(sum);
            for j in 0..5 { g.0[j] = g.0[j].max(hi[j]); for q in 0..10 { g.1[j][q] = g.1[j][q].max(row[j][q]); } }
        }
    }); });
    let g = out.into_inner().unwrap();
    println!("{:?}, {} beams, smelters A R H L E: most held {:?}, most in all {}", timing, g.2, g.0, g.3);
    for j in 0..5 { println!("  {} ticks in a row with at least 1, 2, ..: {:?}", ["A", "R", "H", "L", "E"][j], &g.1[j][1..]); }
}
