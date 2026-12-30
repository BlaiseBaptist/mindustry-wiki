//! halves PRINT.json SEED SECONDS: tests a fact that a proof of the 6x9 could rest on. While the end of a supply line holds
//! items, each half (4 smelters) gets at least what 4 smelters use, but for a fixed number of items, until all 4 are nearly
//! full. Prints the largest shortfall seen in short and in long runs: if they are the same, the fact is plausible.
use sim2::print::Print;
use sim2::*;

struct Dice(u64);
impl Dice {
    fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9e3779b97f4a7c15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        z ^ (z >> 31)
    }
    fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let p = Print::parse(&std::fs::read_to_string(&a[1]).unwrap()).unwrap();
    let mut rng = Dice(a[2].parse().unwrap());
    let end = std::time::Instant::now() + std::time::Duration::from_secs(a[3].parse().unwrap());
    let ovens: Vec<usize> = (0..p.tiles.len()).filter(|&i| p.tiles[i].block == Block::Smelter).collect();
    let mid = p.size().1 / 2;
    let half: Vec<usize> = ovens.iter().map(|&i| (p.tiles[i].y > mid) as usize).collect();
    let port = |item: u8| {
        let q = p.inlets.iter().find(|q| q.item == item).unwrap();
        p.tiles.iter().position(|t| (t.x, t.y) == (q.x, q.y)).unwrap()
    };
    let ports = [port(SAND), port(COAL)];
    // [short or long run][item]: the largest shortfall, in 40ths of an item
    let (mut worst, mut idle, mut runs) = ([[0i64; 2]; 2], [0u64; 2], [0u32; 2]);
    while std::time::Instant::now() < end {
        let long = rng.below(4) == 0;
        let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
        let supply = [1.0, 1.0, 0.95, 0.88][rng.below(4)];
        let o = Options { timing, neighbors: Neighbors::Shuffled(rng.next()), feed: FeedCount::Pattern, exact_clock: true, supply, ..Options::default() };
        let (site, _) = p.site(&o).unwrap();
        let mut w = World::new(&site, &o).unwrap();
        let mut lag = [[0i64; 2]; 2];
        let mut had = [[0i64; 2]; 2];
        let (mut mode, mut left) = ([0usize; 2], [0usize; 2]);
        for t in 0..if long { 400_000 } else { 20_000 } {
            for k in 0..2 {
                if left[k] == 0 { let top = [20, 300, 3000][rng.below(3)]; left[k] = 1 + rng.below(top); mode[k] = rng.below(4); }
                left[k] -= 1;
                w.bring(k, match mode[k] { 0 => false, 1 => true, 2 => t % 2 == 0, _ => rng.below(3) == 0 });
            }
            w.tick();
            let crafts = w.crafts();
            for (n, item) in [SAND, COAL].into_iter().enumerate() {
                let need = 2 - n as i64;
                let (mut got, mut full) = ([0i64; 2], [true; 2]);
                for (s, &i) in ovens.iter().enumerate() {
                    let have = w.holds(i)[item as usize] as i64;
                    got[half[s]] += have + need * crafts[s] as i64;
                    full[half[s]] &= have >= 8;
                }
                for h in 0..2 {
                    let l = &mut lag[n][h];
                    *l = if full[h] || w.holds(ports[n])[item as usize] == 0 { 0 } else { (*l + 4 * need - 40 * (got[h] - had[n][h])).max(0) };
                    worst[long as usize][n] = worst[long as usize][n].max(*l);
                }
                had[n] = got;
            }
        }
        runs[long as usize] += 1;
        idle[long as usize] = idle[long as usize].max(if supply < 1.0 { 0 } else { w.idle().iter().sum() });
    }
    for (l, name) in ["20,000 ticks", "400,000 ticks"].iter().enumerate() {
        println!("{}: {} runs of {name}: a half got at most {:.1} sand and {:.1} coal too little; at full rate at most {} smelter ticks lost", a[1], runs[l], worst[l][0] as f64 / 40.0, worst[l][1] as f64 / 40.0, idle[l]);
    }
}
