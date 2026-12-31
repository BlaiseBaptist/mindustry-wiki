//! replay SECONDS five.json: the invariant of model/FiveSand.bend on real runs of FiveBelt.five in sim2, after every tick.
//! Supply keeps AnyUp's promise at just the rate used, with items early or late in random stretches (sim2's adversary habits).
//! The clocks of 6 and 8, P's turn and O's beat aren't read: x6 = x8 = 1, u6 = u8 = 5, and any t and p may fit. c = 0.
use sim2::{adversary::*, orders::Orders, print::Print, *};
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let secs: f64 = a[0].parse().unwrap();
    let p = Print::parse(&std::fs::read_to_string(&a[1]).unwrap()).unwrap();
    let t0 = std::time::Instant::now();
    let (mut rng, mut ticks, mut runs, mut bad, mut open, mut full, mut most) = (Rng(5), 0u64, 0, 0u64, 0u64, 0u64, 0);
    let mut lines = [0u64; 4];
    while t0.elapsed().as_secs_f64() < secs {
        let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
        let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, power_first: true, ..Options::default() };
        let mut w = Orders::new(&p.site(&o).unwrap().0, &o).unwrap().sample(rng.next());
        let nb = w.neighbors().len();
        let ovens: Vec<usize> = (0..nb).filter(|&b| w.block(b) == Block::Smelter).collect();
        let phases: Vec<usize> = (0..nb).filter(|&b| w.block(b) == Block::Phase).collect();
        let (send, end) = if w.sends(phases[0]) { (phases[0], phases[1]) } else { (phases[1], phases[0]) };
        assert!(ovens.len() == 5 && phases.len() == 2 && w.sends(send) && !w.sends(end));
        // who is who, from the file: L top left, A bottom left, H, R, E
        let who = |b: usize| { let t: Vec<_> = p.tiles.iter().filter(|t| t.block == Block::Smelter).collect(); let q = &t[ovens.iter().position(|&x| x == b).unwrap()]; (q.x, q.y) };
        let name = |b: usize| match who(b) { (0, 2) => 0, (2, 1) => 1, (0, 0) => 2, (4, 0) => 3, (5, 2) => 4, z => panic!("{z:?}") };
        runs += 1;
        for _ in 0..60 {
            let long = [40, 400, 2000][rng.below(3)];
            let leg = Leg { ticks: 1 + rng.below(long) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
            leg.each(&mut w, |w| {
                ticks += 1;
                let mut y = [0i64; 5];
                let (idle, tabs) = (w.idle(), w.tabs());
                for (i, &b) in ovens.iter().enumerate() {
                    let prog = (w.now as i64 - idle[i] as i64).rem_euclid(40);
                    y[name(b)] = 20 * w.holds(b)[SAND as usize] as i64 + 39 - prog + 1;
                }
                let lag = { let l = lost(w); (l as f64 / w.spare.1 as f64).ceil() as i64 };
                most = most.max(lag);
                let n = (200 + lag).max(0); let [l, h, a, r, e] = y; let s = l + h + a + r + e;
                let waits = tabs.iter().enumerate().filter(|(k, _)| p.inlets[*k].item == SAND).map(|x| x.1.0 as i64).sum::<i64>();
                let q = w.holds(end)[SAND as usize] as i64; let k = w.holds(send)[SAND as usize] as i64 + waits;
                let main = n <= 1225 && n + 1 <= 1165 + a && n + 1 <= 1165 + r && n + 2 <= 1105 + a + r;
                let count = n <= s + 20 * (q + k) + 20;
                let (mut arm, mut mode) = (false, false);
                for t in 0..2 { for p in 0..2 {
                    let v = (20 * q + 10 * p).min(20);
                    let ar = if q == 10 { 2 * n + 20 <= 2 * s + 1030 } else { 2 * n <= 2 * s + 40 * q + 620 + 10 * p };
                    let op = n <= s + 35 + v; let fu = 400 <= 2 * e + 40 + 20 * t + v && 288 + 20 * t <= 2 * h + 40 + v && 386 <= h + e + 40 + v && 1638 <= 5 * l + s + v;
                    arm |= ar; mode |= q + k <= 1 || op || fu; if t + p == 2 { if op { open += 1 } if fu { full += 1 } }
                } }
                for (i, ok) in [main, count, arm, mode].into_iter().enumerate() { if !ok { lines[i] += 1; } }
                if !(main && count && arm && mode) { bad += 1; if bad < 4 { println!("run {runs} {timing:?} tick {}: lag {lag} y {y:?} q {q} k {k} main {main} count {count} arm {arm} mode {mode}", w.now); } }
            });
        }
    }
    println!("{runs} runs, {ticks} ticks, invariant broken after {bad} of them (main, count, arm, mode: {lines:?}); open {open}, full {full}, most lag {most}");
}
