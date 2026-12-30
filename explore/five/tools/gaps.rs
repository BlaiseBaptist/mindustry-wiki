//! gaps PRINT.json SECONDS WIDTH TICKS [float]: how far apart supply can push the stock of two smelters, for every ordered pair and
//! item: a beam over short legs that makes stock(i) - stock(j) large, new neighbour order each round, from the empty start or a
//! random prelude. Also the least stock of each smelter 6000 ticks after the start.
use sim2::{*, adversary::*, print::Print, orders::Orders};
use std::sync::Mutex;
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 { self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15); let mut z = self.0; z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9); z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB); z ^ (z >> 31) }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let p = Print::parse(&std::fs::read_to_string(&a[0]).unwrap()).unwrap();
    let (secs, width, ticks): (u64, usize, i64) = (a[1].parse().unwrap(), a[2].parse().unwrap(), a[3].parse().unwrap());
    let timing = if a.get(4).is_some() { Timing::Float } else { Timing::Nominal };
    let o = Options { timing, feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
    let site = p.site(&o).unwrap().0;
    let all = Orders::new(&site, &o).unwrap();
    let t0 = std::time::Instant::now();
    let out = Mutex::new(([[[-99i32; 5]; 5]; 2], [[99i32; 5]; 2], [[99i32; 5]; 2], 0u64));
    std::thread::scope(|s| for th in 0..4u64 { let (all, out) = (&all, &out); s.spawn(move || {
        let mut rng = Rng(77 + th);
        while t0.elapsed().as_secs() < secs {
            let mut w = all.sample(rng.next());
            let ov: Vec<usize> = (0..w.neighbors().len()).filter(|&b| w.block(b) == Block::Smelter).collect();
            for _ in 0..rng.below(40) { let leg = Leg { ticks: 1 + rng.below(200) as u32, habits: (0..2).map(|_| match rng.below(4) { 0 | 1 => Habit::Late, 2 => Habit::Flood, _ => Habit::Every(2 + rng.below(38) as u32) }).collect() }; leg.run(&mut w); }
            let (i, j, k) = (rng.below(5), rng.below(5), rng.below(2)); if i == j { continue; }
            let mut g = [[[-99i32; 5]; 5]; 2]; let mut l = [[99i32; 5]; 2]; let mut f = [[99i32; 5]; 2];
            let t1 = w.now; let mut kept = vec![w]; let mut key = vec![];
            while kept[0].now < t1 + ticks {
                let step = 1 + rng.below(8) as u32; let mut next = vec![]; let mut seen = std::collections::HashSet::new();
                for x in &kept { for c in 0..4 {
                    let habits = vec![if c & 1 == 0 { Habit::Late } else { Habit::Flood }, if c >= 2 { Habit::Late } else { Habit::Flood }];
                    let mut v = x.clone();
                    Leg { ticks: step, habits }.each(&mut v, |v| { let h: Vec<[u32; 4]> = ov.iter().map(|&b| v.holds(b)).collect();
                        for q in 0..2 { for a in 0..5 { for b in 0..5 { g[q][a][b] = g[q][a][b].max(h[a][q] as i32 - h[b][q] as i32); } if v.now > 6000 { l[q][a] = l[q][a].min(h[a][q] as i32); }
                            if v.stock_of(1 - q) >= 5 { f[q][a] = f[q][a].min(h[a][q] as i32); } } } });
                    v.key(&mut key); use std::hash::{Hash, Hasher}; let mut hh = std::collections::hash_map::DefaultHasher::new(); key.hash(&mut hh);
                    if !seen.insert(hh.finish()) { continue; }
                    let h = |b: usize| v.holds(ov[b])[k] as f64;
                    let sc = h(i) - h(j) + rng.below(1000) as f64 / 400.0;
                    next.push((sc, v));
                } }
                next.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap()); next.truncate(width);
                kept = next.into_iter().map(|x| x.1).collect();
            }
            let mut o = out.lock().unwrap(); o.3 += 1;
            for q in 0..2 { for a in 0..5 { o.1[q][a] = o.1[q][a].min(l[q][a]); o.2[q][a] = o.2[q][a].min(f[q][a]); for b in 0..5 { o.0[q][a][b] = o.0[q][a][b].max(g[q][a][b]); } } }
        }
    }); });
    let o = out.into_inner().unwrap(); println!("{} rounds", o.3);
    for q in 0..2 { println!("{}: row i, column j: most stock(i) - stock(j)", ["sand", "coal"][q]); for a in 0..5 { println!("  {:?}  least after tick 6000: {}, least at a full inlet: {}", o.0[q][a], o.1[q][a], o.2[q][a]); } }
}
