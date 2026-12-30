//! lines PRINT16.json SECONDS [float]: the counts of INVARIANT.md on hostile runs of candidate k5-7x4-16. Per item: loss = L+ less all of the
//! item (progress taken off), 0 at the start. Prints the most loss by what the far smelters hold when the supply side is full, the
//! most L+, and what all hold at least when an arrival is forgiven and most when a smelter lacks the item.
use sim2::{*, adversary::*, print::Print, orders::Orders};
use std::sync::Mutex;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
#[derive(Clone)] struct Seen { w: World, l: f64, loss: [f64; 2] }
#[derive(Clone, Debug)] struct Top { dry: [[f64; 5]; 2], lvl: [[[i32; 5]; 5]; 2], l: f64, cap: [f64; 2], idle: [u32; 2], forg: [u32; 2], cell: [std::collections::BTreeMap<(u32, u32), (f64, f64)>; 2] }
const W: [f64; 2] = [20.0, 40.0]; // sand, coal
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let secs: u64 = a[1].parse().unwrap();
    let timing = if a.get(2).is_some() { Timing::Float } else { Timing::Nominal };
    let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, power_first: true, ..Options::default() };
    let site = p.site(&o).unwrap().0; let all = Orders::new(&site, &o).unwrap();
    let t0 = std::time::Instant::now();
    let none = Top { dry: [[-1.0; 5]; 2], lvl: [[[-99; 5]; 5]; 2], l: 0.0, cap: [-1e9; 2], idle: [0; 2], forg: [999; 2], cell: Default::default() };
    let out = Mutex::new(none.clone());
    std::thread::scope(|s| for th in 0..4u64 { let (all, out, none) = (&all, &out, &none); s.spawn(move || {
        let mut rng = Rng(3 + th); let mut top = none.clone(); let grain = if timing == Timing::Float { 40.0 } else { 1.0 };
        while t0.elapsed().as_secs() < secs {
            let w = all.sample(rng.next()); let n = w.neighbors().len();
            let ov: Vec<usize> = (0..n).filter(|&b| w.block(b) == Block::Smelter).collect();
            let zeal = [0.0, 1.0, 5.0][rng.below(3)]; let k = rng.below(2);
            let wt: Vec<f64> = (0..n).map(|_| if rng.below(3) == 0 { rng.below(9) as f64 - 4.0 } else { 0.0 }).collect();
            let longest = [8, 40, 200, 600][rng.below(4)];
            let mut kept = vec![Seen { w, l: 0.0, loss: [0.0; 2] }];
            for _ in 0..40 { let mut next = vec![];
                for x in &kept { for _ in 0..5 {
                    let mut v = x.clone();
                    let leg = Leg { ticks: 1 + rng.below(longest) as u32, habits: (0..2).map(|_| match rng.below(6) { 0..=2 => Habit::Late, 3 => Habit::Flood, 4 => Habit::Upto(1 + rng.below(4) as u32), _ => Habit::Every(2 + rng.below(38) as u32) }).collect() };
                    let mut idle: u64 = v.w.idle().iter().sum(); let (mut l, mut loss) = (v.l, v.loss);
                    let held = |w: &World, q: usize| -> (f64, u32) { let f = 1 - q; let it: u32 = (0..n).map(|b| w.holds(b)[q]).sum::<u32>() + w.stock_of(f); let t = w.tabs()[f];
                        (W[q] * (it as f64 + t.1 as f64 / t.3 as f64) - grain * w.progress_of().iter().sum::<f64>(), it) };
                    leg.each(&mut v.w, |w| {
                        let i2: u64 = w.idle().iter().sum(); let work = 5.0 - (i2 - idle) as f64; idle = i2;
                        l = f64::max(0.0, l + 5.0 - work); top.l = top.l.max(l);
                        for q in 0..2 { let (h, it) = held(w, q); loss[q] = l - h;
                            let c: Vec<u32> = ov.iter().map(|&b| w.holds(b)[q]).collect(); let need = 2 - q as u32;
                            if c.iter().any(|&x| x < need) && i2 > 0 && work < 5.0 { top.idle[q] = top.idle[q].max(it); }
                            // supply side: smelters fed by gates, everything outside, waiting
                            let far = if q == 1 { c[0] + c[1] + c[4] } else { c[0] + c[1] };
                            let side = it - far; for x in 0..5 { if c[x] < need { top.dry[q][x] = top.dry[q][x].max(l); for y in 0..5 { top.lvl[q][x][y] = top.lvl[q][x][y].max(c[y] as i32); } } } let full = w.stock_of(1 - q) >= 5;
                            if full { top.forg[q] = top.forg[q].min(it); }
                            let e = top.cell[q].entry((side / 2 * 2, far / 4 * 4)).or_insert((-1e9, 0.0)); if loss[q] > e.0 { e.0 = loss[q]; } e.1 = e.1.max(l);
                            top.cap[q] = top.cap[q].max(loss[q]);
                        }
                    });
                    v.l = l; v.loss = loss;
                    let sc = zeal * l + loss[k] / 20.0 * rng.below(3) as f64 + (0..n).map(|b| wt[b] * v.w.holds(b)[k] as f64).sum::<f64>();
                    next.push((sc, v));
                } }
                next.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap()); next.truncate(5); kept = next.into_iter().map(|x| x.1).collect();
            }
        }
        let mut g = out.lock().unwrap(); g.l = g.l.max(top.l); for q in 0..2 { for x in 0..5 { g.dry[q][x] = g.dry[q][x].max(top.dry[q][x]); for y in 0..5 { g.lvl[q][x][y] = g.lvl[q][x][y].max(top.lvl[q][x][y]); } } }
        for q in 0..2 { g.cap[q] = g.cap[q].max(top.cap[q]); g.idle[q] = g.idle[q].max(top.idle[q]); g.forg[q] = g.forg[q].min(top.forg[q]);
            for (k, v) in &top.cell[q] { let e = g.cell[q].entry(*k).or_insert((-1e9, 0.0)); e.0 = e.0.max(v.0); e.1 = e.1.max(v.1); } }
    }); });
    let g = out.into_inner().unwrap(); println!("most L+ {}", g.l); for q in 0..2 { println!("{}: most L+ when A R H L E lacks it {:?}; most the others hold then {:?}", ["sand", "coal"][q], g.dry[q], g.lvl[q]); }
    for q in 0..2 { println!("{}: most loss {:.0}; most held when idle for it {}; least held at a full inlet {}", ["sand", "coal"][q], g.cap[q], g.idle[q], g.forg[q]);
        println!("  most loss (and L+) by supply side (rows) and far smelters (columns, in fours)");
        let rows: std::collections::BTreeSet<u32> = g.cell[q].keys().map(|k| k.0).collect(); let cols: std::collections::BTreeSet<u32> = g.cell[q].keys().map(|k| k.1).collect();
        print!("      "); for c in &cols { print!("{c:>10}"); } println!();
        for r in rows { print!("  {r:>3} "); for c in &cols { match g.cell[q].get(&(r, *c)) { Some(v) => print!("{:>6.0}/{:<3.0}", v.0, v.1), None => print!("         .") } } println!(); } }
}
