//! gifts < PRINTS: a print a line, in the form of explore/sim2, with "drinkers": the places of the crafters that count,
//! among the crafters of the print, and "crafts": how many they must do a second, together.
//!
//! The supply is as the law allows it: at least the rate over any stretch in which fewer than 5 items wait, but in
//! random bursts and pauses. A print passes if its crafts don't fall further behind between tick 40,000 and tick 160,000.
//! Then every inlet in turn stops for a while, and the print must be back at its pace.
use sim2::print::Print;
use sim2::*;
use std::io::{BufRead, Write};
use std::sync::{atomic::{AtomicUsize, Ordering::Relaxed}, Mutex};

struct Rng(u64);
impl Rng {
    fn below(&mut self, n: usize) -> usize {
        self.0 = self.0.wrapping_add(0x9e3779b97f4a7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        ((z ^ (z >> 31)) % n as u64) as usize
    }
}
fn number(line: &str, key: &str) -> f64 {
    let at = line.find(key).unwrap() + key.len();
    line[at..].chars().skip_while(|c| ": ".contains(*c)).take_while(|c| "0123456789.".contains(*c)).collect::<String>().parse().unwrap()
}
fn list(line: &str, key: &str) -> Vec<usize> {
    let at = line.find(key).unwrap() + key.len();
    let s = &line[at + line[at..].find('[').unwrap() + 1..];
    s[..s.find(']').unwrap()].split(',').map(|x| x.trim().parse().unwrap()).collect()
}
fn test(line: &str, seed: u64) -> (f64, f64) {
    let p = Print::parse(line).unwrap();
    let (rate, who) = (number(line, "\"crafts\""), list(line, "\"drinkers\""));
    let o = Options { feed: FeedCount::Pattern, luck: seed, neighbors: if seed % 2 == 0 { Neighbors::Placed } else { Neighbors::Shuffled(seed) }, ..Options::default() };
    let mut w = p.world(&o).unwrap_or_else(|e| panic!("{}: {e}", p.name));
    let mut rng = Rng(seed + 1);
    w.shuffle(seed);
    let feeds = w.tabs().len();
    let mut left = vec![0usize; feeds];
    let mut run = |w: &mut World, ticks: usize| for _ in 0..ticks {
        for k in 0..feeds {
            if left[k] == 0 {
                let long = [4, 60, 900][rng.below(3)];
                left[k] = 1 + rng.below(long);
                w.bring(k, rng.below(2) == 0);
            }
            left[k] -= 1;
        }
        w.tick();
    };
    let done = |w: &World| { let c = w.crafts(); who.iter().map(|&i| c[i]).sum::<u64>() as f64 };
    let behind = |w: &World, t: f64| rate * t / 60.0 - done(w);
    run(&mut w, 40_000);
    let a = behind(&w, 40_000.0);
    run(&mut w, 120_000);
    let growth = behind(&w, 160_000.0) - a;
    let mut worst = 0f64;
    for k in 0..feeds {
        w.stop(k, true);
        run(&mut w, 2000);
        w.stop(k, false);
        run(&mut w, 20_000);
        let b = done(&w);
        run(&mut w, 60_000);
        worst = worst.max(rate * 1000.0 - (done(&w) - b));
    }
    (growth, worst)
}
fn main() {
    let lines: Vec<String> = std::io::stdin().lock().lines().map(|l| l.unwrap()).filter(|l| l.starts_with('{')).collect();
    let (next, out) = (AtomicUsize::new(0), Mutex::new(vec![(0.0, 0.0); lines.len()]));
    std::thread::scope(|s| for _ in 0..4 {
        s.spawn(|| loop {
            let i = next.fetch_add(1, Relaxed);
            if i >= lines.len() { break }
            let r = test(&lines[i], i as u64);
            out.lock().unwrap()[i] = r;
        });
    });
    let mut o = std::io::stdout().lock();
    for (g, w) in out.into_inner().unwrap() { writeln!(o, "{g:.3} {w:.3}").unwrap() }
}
