//! again SEED SECONDS TICKS PRINT.json [ASK]: finds a trap (../traps.rs) in the file's own building order, or with ASK in any, then follows it for TICKS more:
//! how much work is missing in each fifth of them, and whether the state of the print repeats exactly.
use sim2::print::Print;
use sim2::*;
#[path = "../traps.rs"]
mod traps;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let p = Print::parse(&std::fs::read_to_string(&a[4]).unwrap()).unwrap();
    let ask: f64 = a.get(5).map_or(p.want, |x| x.parse().unwrap());
    let (supply, need) = (ask / p.want, ask / 1.5);
    let (mut hits, mut last) = (0, 0);
    let mut rng = traps::Dice(a[1].parse().unwrap());
    let end = std::time::Instant::now() + std::time::Duration::from_secs_f64(a[2].parse().unwrap());
    let long: u64 = a[3].parse().unwrap();
    while std::time::Instant::now() < end {
        let kind = if a.len() > 5 { rng.below(3) } else { 0 };
        let from = rng.0;
        let Some((m, how)) = traps::trap(&p, supply, need, kind, &mut rng) else { continue };
        if m == 0.0 { continue; }
        let (w, h) = traps::trapped(&p, supply, kind, &mut traps::Dice(from)).unwrap();
        let mut w: World = w;
        let mut lost = vec![];
        let mut seen = std::collections::HashMap::new();
        let mut round = None;
        for part in 0..5 {
            let had: u64 = w.idle().iter().sum();
            for t in 0..long / 5 {
                for k in 0..h.len() { let s = w.tabs()[k].0; w.bring(k, traps::brings(h[k], s, t)); }
                w.tick();
                if part == 4 && round.is_none() && h.iter().all(|&x| x < 4) {
                    let mut key = vec![];
                    w.key(&mut key);
                    if let Some(old) = seen.insert(key, t) { round = Some(t - old); }
                    if seen.len() > 200_000 { seen.clear(); }
                }
            }
            lost.push((w.idle().iter().sum::<u64>() - had) as f64 / (long / 5) as f64 - (p.smelters() as f64 - need));
        }
        hits += 1;
        if lost[4] > 0.0005 { last += 1; }
        println!("{how}: at first {m:.2} smelters missing; in {long} ticks more, by fifths: {lost:.3?}; repeats every {round:?} ticks");
    }
    println!("{} at {ask}: {hits} runs still short after 12,000 ticks, {last} of them at the end too", a[4].rsplit('/').next().unwrap());
}
