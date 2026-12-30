//! silicon_a PRINT16.json SECONDS RATE(silicon a second) [float]: an attack on A's way out. A shares its belt with what the unloader 6 takes from
//! H and R. Fine legs of supply; the score is A's backlog, 40 * finished + progress, and what 6 has put on the belt lately.
//! Prints the most A held and the longest run of its belt cycles with no gap. For sim2's src/bin (claude/bend2-check).
use sim2::{*, adversary::*, print::Print};
use std::sync::Mutex;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
#[derive(Clone)] struct S { w: World, wait: u32, longest: u32, made: u64, puts: f64, gone: u64 }
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let r: f64 = a[2].parse().unwrap();
    let text = std::fs::read_to_string(&a[0]).unwrap().replace("\"rate\":7.5", &format!("\"rate\":{}", r)).replace("\"rate\":15", &format!("\"rate\":{}", 2.0 * r));
    let p = Print::parse(&text).unwrap();
    let secs: u64 = a[1].parse().unwrap();
    let timing = if a.get(3).is_some() { Timing::Float } else { Timing::Nominal };
    let t0 = std::time::Instant::now();
    let out = Mutex::new((0u32, 0u32, 0f64, 0u64));
    std::thread::scope(|s| for th in 0..3u64 { let (p, out) = (&p, &out); s.spawn(move || {
        let mut rng = Rng(th * 7919 + 77);
        while t0.elapsed().as_secs() < secs {
            let o = Options { timing, feed: FeedCount::Pattern, neighbors: Neighbors::Shuffled(rng.next()), counters: Counters::Random(rng.next()), exact_clock: true, ..Options::default() };
            let site = p.site(&o).unwrap().0;
            let w0 = World::new(&site, &o).unwrap();
            let (mut top, mut hi, mut best) = (0u32, 0u32, 0f64);
            let longest = [3, 8, 15, 40][rng.below(4)]; let len = [500, 1500, 4000][rng.below(3)] / longest;
            let mut kept = vec![S { w: w0, wait: 0, longest: 0, made: 0, puts: 0.0, gone: 0 }];
            for _ in 0..len { let mut all = vec![];
                for x in &kept { for _ in 0..8 {
                    let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
                    let mut v = x.clone(); let mut old = (v.w.holds(0)[2], v.w.crafts()[0], v.w.holds(15)[2]); let (mut wait, mut lg, mut puts) = (v.wait, v.longest, v.puts);
                    leg.each(&mut v.w, |w| { let m = w.holds(0)[2]; let c = w.crafts()[0]; let b = w.holds(15)[2];
                        let went = old.0 as i64 + (c - old.1) as i64 - m as i64; puts *= 0.99;
                        if b as i64 - old.2 as i64 - went >= 1 { puts += 1.0; }
                        if m > 0 { wait += 1 } else { wait = 0 } lg = lg.max(wait); hi = hi.max(m); old = (m, c, b); });
                    v.wait = wait; v.longest = lg; v.puts = puts; top = top.max(lg);
                    let work: i64 = v.w.idle()[0] as i64;
                    let sc = 40.0 * v.w.holds(0)[2] as f64 + v.wait as f64 + 25.0 * puts - 0.2 * (work - x.w.idle()[0] as i64) as f64 + rng.below(100) as f64 / 20.0; best = best.max(puts);
                    all.push((sc, v));
                } }
                all.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap()); all.truncate(8);
                kept = all.into_iter().map(|x| x.1).collect();
            }
            let mut g = out.lock().unwrap(); g.0 = g.0.max(hi); g.1 = g.1.max(top); g.2 = g.2.max(best); g.3 += 1;
        }
    }); });
    let g = out.into_inner().unwrap();
    println!("{:?} rate {}: {} beams, A held at most {}, waited at most {} ticks; 6 put (weighted, 2 per 40 ticks would be 5.0) {:.2}", timing, r, g.3, g.0, g.1, g.2);
}
