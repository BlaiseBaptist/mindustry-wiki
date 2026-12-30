//! worth PRINT.json SEED SECONDS C R: tests a potential for a proof of the 6x9 at every rate. For one item, in items:
//!   F_h = what the smelters and belts of half h hold (less the part of a craft that is done)
//!   S   = what the end, the phase conveyor outside and the backlog hold, and what the supply is behind
//!   worth = min(F_1, C) + min(F_2, C) + min(R, S + (F_1 - C)+ + (F_2 - C)+)
//! Wanted: in each tick worth rises by at least asked - done, or is at its cap 2 C + R, but for a fixed number of items.
//! Prints the largest shortfall in short and long runs, and whether a smelter ever lacked the item at the cap.
use sim2::print::Print;
use sim2::*;

struct Dice(u64);
impl Dice {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e3779b97f4a7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let p = Print::parse(&std::fs::read_to_string(&a[1]).unwrap()).unwrap();
    let mut rng = Dice(a[2].parse().unwrap());
    let end = std::time::Instant::now() + std::time::Duration::from_secs(a[3].parse().unwrap());
    let (c, r): (f64, f64) = (a[4].parse().unwrap(), a[5].parse().unwrap());
    let mid = p.size().1 / 2;
    let ovens: Vec<usize> = (0..p.tiles.len()).filter(|&i| p.tiles[i].block == Block::Smelter).collect();
    let oven_half: Vec<usize> = ovens.iter().map(|&i| (p.tiles[i].y > mid) as usize).collect();
    // 0 and 1: a half, 2: an end
    let part: Vec<usize> = (0..p.tiles.len()).map(|i| if p.tiles[i].block != Block::Smelter && p.tiles[i].y == mid { 2 } else { (p.tiles[i].y > mid) as usize }).collect();
    let feeds: Vec<usize> = [SAND, COAL].iter().map(|&m| p.inlets.iter().position(|q| q.item == m).unwrap()).collect();
    let (mut worst, mut runs, mut lacks, mut capped) = ([[0f64; 2]; 2], [0u32; 2], [0u64; 2], [0u64; 2]);
    while std::time::Instant::now() < end {
        let long = rng.below(4) == 0;
        let supply = [1.0, 1.0, 0.98, 0.92, 0.8, 0.6, 0.3][rng.below(7)];
        let o = Options { timing: Timing::Nominal, neighbors: Neighbors::Shuffled(rng.next()), feed: FeedCount::Pattern, exact_clock: true, supply, ..Options::default() };
        let (site, _) = p.site(&o).unwrap();
        let _ = site;
        let supply = o.supply;
        let ask = 8.0 * supply;
        let (hard, mut scarce) = (rng.below(3) > 0, rng.below(2));
        let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
        let mut w = sim2::print::Print::world(&p, &Options { timing, ..o }).unwrap();
        let (mut mode, mut left) = ([0usize; 2], [0usize; 2]);
        let (mut had, mut short, mut before) = ([0f64; 2], [0f64; 2], w.idle());
        let all = w.neighbors().len();
        for t in 0..if long { 300_000u64 } else { 20_000 } {
            for k in 0..2 {
                if left[k] == 0 { let top = [20, 300, 3000][rng.below(3)]; left[k] = 1 + rng.below(top); mode[k] = if hard { [0, 1][(rng.below(8) != 0) as usize ^ (k == scarce) as usize] } else { rng.below(5) }; if hard && k == scarce && rng.below(6) == 0 { scarce = 1 - scarce; } }
                left[k] -= 1;
                let stock = w.tabs()[k].0;
                w.bring(k, match mode[k] { 0 => false, 1 => true, 2 => t % 2 == 0, 3 => stock < 5, _ => rng.below(3) == 0 });
            }
            let lacking: Vec<[bool; 2]> = ovens.iter().map(|&i| [w.holds(i)[SAND as usize] < 2, w.holds(i)[COAL as usize] < 1]).collect();
            w.tick();
            let (idle, crafts) = (w.idle(), w.crafts());
            let done = ovens.len() as f64 - idle.iter().zip(&before).map(|(a, b)| a - b).sum::<u64>() as f64;
            for (n, item) in [SAND, COAL].into_iter().enumerate() {
                let steps = 20.0 * (n + 1) as f64; // smelter ticks an item is good for
                let mut f = [0f64; 3];
                for i in 0..all { f[if i < part.len() { part[i] } else { 2 }] += w.holds(i)[item as usize] as f64; }
                for (s, &h) in oven_half.iter().enumerate() { f[h] -= ((t + 1 - idle[s]) as f64 - 40.0 * crafts[s] as f64) / steps; }
                let tab = w.tabs()[feeds[n]];
                let s = f[2] + tab.0 as f64 + tab.1 as f64 / tab.3 as f64;
                let worth = f[0].min(c) + f[1].min(c) + r.min(s + (f[0] - c).max(0.0) + (f[1] - c).max(0.0));
                let cap = worth >= 2.0 * c + r - 1e-9;
                if t > 0 { short[n] = if cap { 0.0 } else { (short[n] + (ask - done) / steps - (worth - had[n])).max(0.0) }; }
                worst[long as usize][n] = worst[long as usize][n].max(short[n]);
                if cap { capped[n] += 1; lacks[n] += (0..ovens.len()).filter(|&s| idle[s] > before[s] && lacking[s][n]).count() as u64; }
                had[n] = worth;
            }
            before = idle;
        }
        runs[long as usize] += 1;
    }
    println!("C {c} R {r}: {runs:?} short and long runs: shortfall of sand, coal in short runs {:.2?}, in long runs {:.2?}; ticks at the cap {capped:?}, lacks there {lacks:?}", worst[0], worst[1]);
}
