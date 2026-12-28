//! verify LIMIT ORDERS SHORT < configs
//! For each config: runs Float to an exactly repeated state (LIMIT ticks at most) and compares
//! one period with full speed; then tries ORDERS random tile orders and small rate changes for
//! SHORT ticks. A repeated state with silicon*T_craft = k*period is a proof (by computation) that
//! the print keeps up for ever under Float: a saturated smelter crafts 69905 times in 2796201 ticks.
use fast::{print::*, *};
use std::io::BufRead;
use std::sync::{atomic::*, Mutex};
fn main() {
    let a: Vec<u64> = std::env::args().skip(1).map(|x| x.parse().unwrap()).collect();
    let ls: Vec<String> = std::io::stdin().lock().lines().map(|l| l.unwrap()).collect();
    let next = AtomicUsize::new(0);
    let out = Mutex::new(());
    std::thread::scope(|sc| { for _ in 0..4 { sc.spawn(|| loop {
        let q = next.fetch_add(1, Ordering::Relaxed);
        if q >= ls.len() { break; }
        let (p, c) = Print::read(&ls[q]);
        let k = p.of(Kind::Smelter).len() as u64;
        let mut s = String::new();
        for t in [Timing::Nominal, Timing::Float] {
            let m = p.compile(&c, t);
            s += &match m.cycle(a[0]) {
                Err(e) => format!("{t:?} FAILS {e:?}; "),
                Ok(None) => format!("{t:?} no repeat, no silicon on a feed in {} ticks; ", a[0]),
                Ok(Some((b, l, ta))) => {
                    // crafts possible in l ticks: l/40 (Nominal), l*69905/2796201 (Float)
                    let full = if t == Timing::Nominal { ta.sold * 40 >= k * l } else { ta.sold as u128 * 2796201 >= (k * l) as u128 * 69905 };
                    format!("{t:?} {} start<={b} period={l} silicon={} taken={:?}; ", if full { "FOREVER-FULL" } else { "SHORT" }, ta.sold, ta.taken)
                }
            };
        }
        let mut r = Rng(4242 + q as u64);
        let ok = |c: &Config, t: Timing| { let m = p.compile(c, t); m.run(&mut m.start(), a[2], 2000, k).is_ok() };
        let mut n = 0;
        for _ in 0..a[1] { let mut d = c.clone(); r.shuffle(&mut d.order); if ok(&d, Timing::Float) { n += 1; } }
        s += &format!("orders {n}/{}; ", a[1]);
        for (name, f) in [("-10%", (9, 10)), ("-2%", (49, 50)), ("+2%", (51, 50)), ("+10%", (11, 10))] {
            let mut d = c.clone();
            for i in &mut d.inlets { i.num *= f.0; i.den *= f.1; }
            s += &format!("rates {name}: {}; ", if ok(&d, Timing::Float) { "ok" } else { "fails" });
        }
        s += &format!("drift: {}", if ok(&c, Timing::Drift) { "ok" } else { "fails" });
        let _l = out.lock().unwrap();
        println!("{}\n   {}", ls[q], s);
    }); } });
}
