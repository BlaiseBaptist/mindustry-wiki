//! lumps SEED SECONDS PRINT.json...: supply in lumps with long pauses, each inlet by itself. An inlet floods, brings its share
//! or brings nothing at all, for up to 20,000 ticks at a time. Then each brings its exact share or all it can: after 6,000 ticks every smelter must work
//! again, or the print has jammed. Each run has its own building order (placed, reversed, random), neighbor order and timing.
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
    let secs: f64 = a[2].parse().unwrap();
    for f in &a[3..] {
        let p = Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap();
        let mut rng = Dice(a[1].parse().unwrap());
        let end = std::time::Instant::now() + std::time::Duration::from_secs_f64(secs);
        // By building order: placed, reversed, random
        let (mut runs, mut jams, mut first, mut slow) = ([0u32; 3], [0u32; 3], vec![], 0u64);
        while std::time::Instant::now() < end {
            let kind = rng.below(3);
            let (tiles, near) = (rng.next() % 1_000_000, rng.next() % 1_000_000);
            let q = match kind { 0 => p.reordered(Neighbors::Placed), 1 => p.reordered(Neighbors::Reversed), _ => p.reordered(Neighbors::Shuffled(tiles)) };
            let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
            // The guarantee is next to nothing, so `bring` decides.
            let o = Options { timing, neighbors: Neighbors::Shuffled(near), feed: FeedCount::Pattern, exact_clock: true, supply: 1e-6, ..Options::default() };
            let mut w = q.world(&o).unwrap();
            let n = q.inlets.len();
            let share: Vec<f64> = q.inlets.iter().map(|i| i.rate / 60.0).collect();
            let (mut mode, mut left, mut due) = (vec![0; n], vec![0usize; n], vec![0f64; n]);
            let mut step = |w: &mut World, modes: &[usize]| {
                for k in 0..n {
                    due[k] = (due[k] + share[k]).min(5.0);
                    let b = match modes[k] { 0 => false, 1 => true, _ => due[k] >= 1.0 };
                    if b { due[k] -= due[k].min(1.0); }
                    w.bring(k, b);
                }
                w.tick();
            };
            for round in 0..6 {
                for _ in 0..[2000, 20_000, 60_000][rng.below(3)] {
                    for k in 0..n {
                        if left[k] == 0 { let top = [50, 600, 5000, 20_000][rng.below(4)]; left[k] = 1 + rng.below(top); mode[k] = rng.below(3); }
                        left[k] -= 1;
                    }
                    step(&mut w, &mode);
                }
                let all: Vec<usize> = (0..n).map(|_| 1 + rng.below(2)).collect();
                for _ in 0..6000 { step(&mut w, &all); }
                let had: Vec<u64> = w.idle();
                for _ in 0..4000 { step(&mut w, &all); }
                let lost: u64 = w.idle().iter().zip(&had).map(|(a, b)| a - b).sum();
                slow = slow.max(lost);
                // Below the full rate the smelters stand idle now and then by themselves.
                let spare = (4000.0 * (p.smelters() as f64 - p.want / 1.5)).max(0.0) as u64;
                if lost > 800 + spare {
                    jams[kind] += 1;
                    if first.len() < 3 { first.push(format!("{} tiles {} neighbors {near} {timing:?}: {lost} of {} smelter ticks lost after round {round}", ["placed", "reversed", "random"][kind], if kind == 2 { tiles } else { 0 }, 4000 * p.smelters())); }
                    break;
                }
            }
            runs[kind] += 1;
        }
        println!("{}: jams {jams:?} of {runs:?} runs (placed, reversed, random tiles), at most {slow} smelter ticks lost while recovering {first:?}", f.rsplit('/').next().unwrap());
    }
}
