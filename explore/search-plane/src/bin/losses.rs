//! losses TICKS ORDERS print.json...: do losses stop? For random orders at exact supply: ticks stood still, summed over
//! the smelters, in each tenth of the run, and items the inlets did not take in by then.
use search_plane::judge::*;
use sim2::{orders::Orders, print::Print, Via};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (ticks, orders) = (a[0].parse::<u64>().unwrap(), a[1].parse::<u64>().unwrap());
    let supply: usize = std::env::var("SUP").map_or(0, |x| x.parse().unwrap());
    let base: u64 = std::env::var("SEED").map_or(0, |x| x.parse().unwrap());
    for f in &a[2..] {
        let p = at(&Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap(), supply);
        println!("{f}");
        let next = std::sync::atomic::AtomicU64::new(0);
        let threads = std::env::var("TH").map_or(4, |x| x.parse().unwrap());
        std::thread::scope(|s| for _ in 0..threads { s.spawn(|| loop {
            let n = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            if n >= orders { break; }
            let o = options(supply, if std::env::var("VIA").is_ok_and(|v| v == "belt") { Via::Belt } else { Via::Direct });
            let (site, _) = p.site(&o).unwrap();
            let mut w = Orders::new(&site, &o).unwrap().sample(base + n);
            let (mut row, mut was) = (vec![], 0);
            let mut early = vec![];
            for _ in 0..10 {
                early = w.idle();
                for _ in 0..ticks / 10 { w.tick(); }
                let idle: u64 = w.idle().iter().sum();
                row.push(idle - was);
                was = idle;
            }
            // Smelters that stand more than a tenth of the last part.
            let dead: Vec<usize> = w.idle().iter().zip(&early).enumerate().filter(|(_, (a, b))| *a - *b > ticks / 100).map(|(i, _)| i).collect();
            if !dead.is_empty() { let at: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block == sim2::Block::Smelter).map(|t| (t.x, t.y)).collect(); println!("  standing: {:?}", dead.iter().map(|&i| at[i]).collect::<Vec<_>>()); }
            let missed: Vec<String> = w.fed().iter().zip(&site.feeds).map(|(&got, f)| format!("{:.0}", o.rate(f.item, f.rate).min(30.0) * ticks as f64 / 60.0 - got as f64)).collect();
            println!("  order {}: {row:?}  not taken in: {}  other items out: {}", base + n, missed.join(" "), w.delivered(0) + w.delivered(1));
        }); });
    }
}
