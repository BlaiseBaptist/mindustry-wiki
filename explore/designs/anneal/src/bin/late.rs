//! late SEED MILLIONS PRINT.json [ASK]: every inlet brings only what the guarantee wants, for so many million ticks. Prints the work missing against ASK in
//! each tenth: a print that keeps up loses only a bounded amount, so the later ones must be 0.
use sim2::print::Print;
use sim2::*;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let p = Print::parse(&std::fs::read_to_string(&a[3]).unwrap()).unwrap();
    let (seed, part): (u64, u64) = (a[1].parse().unwrap(), a[2].parse::<u64>().unwrap() * 100_000);
    let tiles = match seed % 3 { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, _ => Neighbors::Shuffled(seed) };
    for timing in [Timing::Nominal, Timing::Float] {
        let ask: f64 = a.get(4).map_or(p.want, |x| x.parse().unwrap());
        let spare = ((p.smelters() as f64 - ask / 1.5) * part as f64) as i64;
        let o = Options { timing, supply: ask / p.want, feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
        let q = p.reordered(tiles);
        let (site, _) = q.site(&o).unwrap();
        let mut w = sim2::orders::Orders::new(&site, &o).unwrap().sample(seed);
        let mut had = 0;
        let lost: Vec<i64> = (0..10).map(|_| {
            for _ in 0..part { w.tick(); }
            let now: u64 = w.idle().iter().sum();
            let l = (now - had) as i64 - spare;
            had = now;
            l
        }).collect();
        println!("{} seed {seed} {tiles:?} {timing:?} at {ask}: smelter ticks lost in each tenth of {} million: {lost:?}", a[3].rsplit('/').next().unwrap(), a[2]);
    }
}
