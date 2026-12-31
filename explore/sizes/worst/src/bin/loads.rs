//! What goes into and out of each smelter a second, once a print has settled.
//!   loads RATE FLOOD(0|1) ORDERS print.json
use sim2::{adversary::*, orders::Orders, *};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (rate, flood, n): (f64, bool, u64) = (a[0].parse().unwrap(), a[1] == "1", a[2].parse().unwrap());
    let p = print::Print::parse(&std::fs::read_to_string(&a[3]).unwrap()).unwrap();
    let base = Options::default();
    let o = Options { supply: base.supply * rate / p.want, feed: FeedCount::Pattern, exact_clock: true, timing: Timing::Float, ..base };
    let site = p.site(&o).unwrap().0;
    let orders = Orders::new(&site, &o).unwrap();
    for seed in 0..n {
        let mut w = orders.sample(seed);
        let feeds = w.tabs().len();
        let leg = |ticks| Leg { ticks, habits: vec![if flood { Habit::Flood } else { Habit::Late }; feeds] };
        leg(60_000).run(&mut w);
        let smelters: Vec<usize> = (0..w.neighbors().len()).filter(|&b| w.block(b).crafts()).collect();
        let (made, crafts) = (w.made(), w.crafts());
        let mut flows = vec![[[0u64; 2]; 3]; smelters.len()];
        let ticks = 240_000u32;
        let mut old: Vec<_> = smelters.iter().map(|&b| w.holds(b)).collect();
        let mut done = w.crafts();
        leg(ticks).each(&mut w, |w| {
            let now = w.crafts();
            for (k, &b) in smelters.iter().enumerate() {
                let h = w.holds(b);
                let c = (now[k] - done[k]) as i64;
                for (i, (item, use_)) in [(COAL, 1), (SAND, 2), (SILICON, -1)].into_iter().enumerate() {
                    let x = h[item as usize] as i64 - old[k][item as usize] as i64 + use_ * c;
                    flows[k][i][(x < 0) as usize] += x.unsigned_abs();
                }
                old[k] = h;
            }
            done = now;
        });
        let s = 60.0 / ticks as f64;
        let r = |x: u64| format!("{:.2}", x as f64 * s);
        println!("order {seed}: {:.4} silicon/s", (w.made() - made) as f64 * s);
        for (k, _) in smelters.iter().enumerate() {
            let f = &flows[k];
            println!("  smelter {k}: makes {}  coal in {} out {}  sand in {} out {}  silicon in {} out {}", r(w.crafts()[k] - crafts[k]), r(f[0][0]), r(f[0][1]), r(f[1][0]), r(f[1][1]), r(f[2][0]), r(f[2][1]));
        }
    }
}
