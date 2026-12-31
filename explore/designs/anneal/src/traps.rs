// A guaranteed supply with random habits for a while, then one steady habit of each inlet: does the print stay slow for ever?
// Every run has its own building order, neighbor order, start of the unloaders' counters and timing.
use sim2::print::Print;
use sim2::*;

pub struct Dice(pub u64);
impl Dice {
    pub fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e3779b97f4a7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        z ^ (z >> 31)
    }
    pub fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}

/// Whether an inlet with so many items waiting brings one.
pub fn brings(habit: usize, stock: u32, t: u64) -> bool {
    match habit { 0 => false, 1 => true, 2 => stock < 1, 3 => stock < 3, h => t % (h as u64) == 0 }
}

/// kind: building order: 0 placed, 1 reversed, 2 random. The share of the work that is missing in the end, and whether coal or sand got out.
pub fn trap(p: &Print, supply: f64, need: f64, kind: usize, rng: &mut Dice) -> Option<(f64, String)> {
    let (_, _, lost, how) = run(p, supply, kind, rng)?;
    Some((((lost as f64 - 200.0) / 6000.0 - (p.smelters() as f64 - need)).max(0.0), how))
}
/// The print and the habits at the end of the same run.
#[allow(dead_code)]
pub fn trapped(p: &Print, supply: f64, kind: usize, rng: &mut Dice) -> Option<(World, Vec<usize>)> {
    run(p, supply, kind, rng).map(|r| (r.0, r.1))
}
fn run(p: &Print, supply: f64, kind: usize, rng: &mut Dice) -> Option<(World, Vec<usize>, u64, String)> {
    let (tiles, near) = (rng.next() % 1_000_000, rng.next() % 1_000_000);
    let order = [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(tiles)][kind];
    let timing = if rng.below(3) > 0 { Timing::Nominal } else { Timing::Float };
    let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, supply, ..Options::default() };
    let q = p.reordered(order);
    let (site, _) = q.site(&o).ok()?;
    // Also the unloaders' counters: the game may leave any value in them.
    let mut w = sim2::orders::Orders::new(&site, &o).ok()?.sample(near);
    if !w.powered().iter().all(|&x| x) { return None; }
    let n = q.inlets.len();
    let habit = |rng: &mut Dice| -> usize { [0, 0, 1, 1, 2, 3, 4 + rng.below(40)][rng.below(7)] };
    let mut h = vec![0; n];
    // Three of four runs go into the steady habit while the print is still filling up.
    let early = rng.below(4) > 0;
    for _ in 0..if early { rng.below(12) } else { 20 + rng.below(60) } {
        for x in &mut h { *x = habit(rng); }
        let top = if early { 40 } else { [40, 40, 400, 2000][rng.below(4)] };
        for t in 0..1 + rng.below(top) as u64 {
            for k in 0..n { let s = w.tabs()[k].0; w.bring(k, brings(h[k], s, t)); }
            w.tick();
        }
        if w.delivered(COAL) + w.delivered(SAND) > 0 { return None; }
    }
    for x in &mut h { *x = habit(rng); }
    let mut had = 0;
    for t in 0..12_000u64 {
        if t == 6000 { had = w.idle().iter().sum(); }
        for k in 0..n { let s = w.tabs()[k].0; w.bring(k, brings(h[k], s, t)); }
        w.tick();
    }
    let idle: u64 = w.idle().iter().sum::<u64>() - had;
    let how = format!("{order:?} neighbors {near} {timing:?} habits {h:?}");
    Some((w, h, idle, how))
}
