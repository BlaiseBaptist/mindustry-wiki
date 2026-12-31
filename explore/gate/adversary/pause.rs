// Feeds that stop: `sim2`'s own world, arrivals by hand. The rule's own rate is set near 0 so that it forces nothing.
// Copy it to explore/sim2/examples/ and run `cargo run --release --example pause -- FILES`.
use sim2::*;
fn main() {
    for file in std::env::args().skip(1) { let base = print::Print::parse(&std::fs::read_to_string(&file).unwrap()).unwrap();
    for (rn, rd) in [(30u64, 19u64), (9, 5), (2, 1)] { for (who, name) in [(COAL, "coal"), (SAND, "sand")] { let mut line = String::new();
        for pause in [20u64, 60, 200, 600, 3000] { let (mut dead, mut bad, mut n) = (0, 0, 0);
            for order in 0..12u64 { for timing in [Timing::Nominal, Timing::Float] { for lead in [1000u64, 1007, 2513] {
                let nb = match order { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, s => Neighbors::Shuffled(s) };
                let mut o = Options::default(); o.timing = timing; o.feed = FeedCount::Pattern; o.neighbors = nb;
                let p = base.reordered(nb); let (mut site, _) = p.site(&o).unwrap(); for f in &mut site.feeds { f.rate = 0.0001; }
                let items: Vec<u8> = site.feeds.iter().map(|f| f.item).collect();
                let mut w = World::new(&site, &o).unwrap(); let mut acc = vec![0u64; items.len()]; let (back, long) = (lead + pause, 4000); let mut from = 0;
                for t in 0..back + 2 * long { for (k, &it) in items.iter().enumerate() {
                        let off = it == who && t >= lead && t < back; let num = if it == COAL { rn } else { 2 * rn }; let mut b = false;
                        if !off { acc[k] += num; if acc[k] >= 60 * rd { acc[k] -= 60 * rd; b = true; } } w.bring(k, b); }
                    w.tick(); if t == back + long { from = w.delivered(SILICON); } }
                let got = w.delivered(SILICON) - from; n += 1; dead += (got == 0) as u32; bad += (got * 100 < long * rn / (60 * rd) * 98) as u32;
            } } }
            line += &format!("  {pause}: {bad} ({dead} dead) of {n}"); }
        println!("{} at {rn}/{rd}, {name} stops, then steady:{line}", base.name); } } }
}
