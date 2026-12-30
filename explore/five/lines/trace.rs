//! trace PRINT16.json SECONDS SEED nominal|float RUNS_KEPT: runs candidate k5-7x4-18 with hostile arrivals, random neighbour orders, counters and
//! update orders, and writes the state after the feeds and after each block's update as 16-bit numbers for the checker that check.py makes.
use sim2::{*, adversary::*, print::Print, orders::Orders};
use std::io::Write;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let secs: u64 = a[1].parse().unwrap(); let mut rng = Rng(a[2].parse().unwrap());
    let float = a[3] == "float";
    let o = Options { timing: if float { Timing::Float } else { Timing::Nominal }, feed: FeedCount::Pattern, exact_clock: true, power_first: true, ..Options::default() };
    let site = p.site(&o).unwrap().0; let all = Orders::new(&site, &o).unwrap();
    // places in file order: A R H L E j 6 w 8 i g P N, then the outside blocks: the coal belt and the sand's phase conveyor
    let (ov, six, eight, pe) = ([3usize, 2, 0, 1, 4], 6usize, 8usize, 11usize);
    let n = site.places.len();
    let belt = (13..n).find(|&b| site.places[b].block.is_belt()).unwrap(); let out = (13..n).find(|&b| site.places[b].block == Block::Phase).unwrap();
    let kind = |b: usize| -> i16 { if b == NO { 0 } else if let Some(i) = ov.iter().position(|&x| x == b) { 1 + i as i16 } else if b == six { 6 } else if b == eight { 7 } else if b == belt { 8 } else if b == pe { 9 } else if b == out { 10 } else { -2 } };
    let e_at = |w: &World| w.neighbors()[pe].iter().position(|&b| b == ov[4]).unwrap() as u32;
    let g_at = |w: &World| w.neighbors()[pe].iter().position(|&b| b == 10).unwrap() as u32;
    let snap = |w: &World, k: i16, buf: &mut Vec<u8>| {
        let mut v = vec![k]; let b: Vec<[u32; 5]> = ov.iter().map(|&x| w.bare(x)).collect();
        for x in &b { v.push(x[1] as i16); } for x in &b { v.push(x[0] as i16); } for x in &b { v.push(x[2].min(39) as i16); }
        v.push(w.bare(belt)[0] as i16); v.extend([0i16; 3]);
        let t = w.tabs(); let kc = site.feeds.iter().position(|f| f.item == COAL).unwrap(); let ks = 1 - kc;
        v.push(t[kc].0 as i16); v.push((t[kc].1 * 40 / t[kc].3) as i16);
        let (o1, p1) = (w.bare(out), w.bare(pe));
        v.push(o1[0] as i16); v.push(p1[0] as i16); v.push(o1[2] as i16);
        // whose turn: the first of E and the gate from cdump on
        let m = w.neighbors()[pe].len() as u32; let c = p1[3]; let d = |x: u32| (x + m - c) % m; v.push((d(e_at(w)) < d(g_at(w))) as i16);
        v.push(t[ks].0 as i16); v.push((t[ks].1 * 20 / t[ks].3) as i16);
        for u in [six, eight] { let l = w.bare(u); v.push(if float { (l[0] as u64 * 11 / 2097152) as i16 } else { l[0] as i16 }); v.push(l[1] as i16); }
        v.extend([-9i16; 2]);
        for x in v { buf.extend(x.to_le_bytes()); }
    };
    let t0 = std::time::Instant::now(); let mut so = std::io::stdout().lock(); let mut buf = vec![];
    while t0.elapsed().as_secs() < secs {
        let mut w = all.sample(rng.next()); w.shuffle(rng.next()); w.tick(); // the first tick has no link yet
        let zeal = [0.0, 1.0, 5.0][rng.below(3)]; let longest = [8, 40, 200, 600][rng.below(4)];
        let ks: Vec<usize> = (0..n).collect(); let wt: Vec<[f64; 2]> = ks.iter().map(|_| [0; 2].map(|_| if rng.below(3) == 0 { rng.below(9) as f64 - 4.0 } else { 0.0 })).collect();
        // a small beam finds a hostile way, leg by leg; the best leg is then played again with the recorder on
        snap(&w, -1, &mut buf);
        for _ in 0..40 {
            let mut best: Option<(f64, Leg)> = None;
            for _ in 0..6 {
                let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
                let mut v = w.clone(); leg.run(&mut v);
                let sc = zeal * lost(&v) as f64 + ks.iter().map(|&b| { let h = v.holds(b); wt[b][0] * h[0] as f64 + wt[b][1] * h[1] as f64 }).sum::<f64>();
                if best.as_ref().map_or(true, |b| sc > b.0) { best = Some((sc, leg)); }
            }
            let leg = best.unwrap().1;
            for t in 0..leg.ticks {
                for (k, h) in leg.habits.iter().enumerate() {
                    let s = w.tabs()[k].0;
                    let b = match *h { Habit::Late => false, Habit::Flood => true, Habit::Upto(n) => s < n, Habit::Every(n) => t % n == 0 };
                    w.bring(k, b);
                }
                w.tick_with(&mut |w, b| { let k = kind(b); if k >= 0 { snap(w, k, &mut buf) } });
            }
            if buf.len() > 1 << 20 { if so.write_all(&buf).is_err() { return } buf.clear(); }
        }
    }
    so.write_all(&buf).ok();
}
