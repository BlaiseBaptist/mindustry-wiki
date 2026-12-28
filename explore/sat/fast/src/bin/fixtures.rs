//! fixtures: replays configs (stdin, "name # config # ticks") under Float and prints the result.
use fast::{print::*, *};
use std::io::BufRead;
fn main() {
    for l in std::io::stdin().lock().lines() {
        let l = l.unwrap();
        let f: Vec<&str> = l.split('#').collect();
        let (p, c) = Print::read(f[1]);
        let n: u64 = f[2].trim().parse().unwrap();
        let k = p.of(Kind::Smelter).len() as u64;
        for t in [Timing::Float, Timing::Nominal] {
            let m = p.compile(&c, t);
            let (mut st, mut ta) = (m.start(), m.tally());
            let (mut half, mut dirty) = (0, 0);
            for i in 0..n { m.tick(&mut st, &mut ta); if i == n / 2 { half = ta.sold; } if ta.on_feed && dirty == 0 { dirty = i + 1; } }
            print!("{:?}: {:.4}/s of {} silicon-on-feed@{} wrong={}  ", t, (ta.sold - half) as f64 * 120.0 / n as f64, k as f64 * 1.5, dirty, ta.wrong);
        }
        println!("{}", f[0]);
    }
}
