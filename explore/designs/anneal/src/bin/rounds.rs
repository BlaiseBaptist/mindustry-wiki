//! rounds PRINT.json SEED SECONDS [SUPPLY]: how often a full backlog and then an empty end can follow each other before the smelters
//! never lack that item again. `habits` are drawn to make such rounds: floods until the backlog is full, then only what the
//! guarantee brings. Prints for each number of rounds in how many runs a smelter still stood still for want of the item.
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
    let mut late = [[0u32; 12]; 2];
    let (mut most, mut runs) = ([0u32; 2], 0);
    let _ = &half;
    let (mut filled, mut low, mut span, mut last) = ([0u32; 2], [99u32; 2], [0u64; 2], [0u64; 2]);
    while std::time::Instant::now() < end {
        let timing = if rng.below(2) == 0 { Timing::Nominal } else { Timing::Float };
        let supply = a.get(4).map_or(1.0, |x| x.parse().unwrap());
        let o = Options { timing, supply, neighbors: Neighbors::Shuffled(rng.next()), feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
        let (site, _) = p.site(&o).unwrap();
        let mut w = World::new(&site, &o).unwrap();
        let feeds: Vec<usize> = (0..2).map(|n| p.inlets.iter().position(|q| q.item == [SAND, COAL][n]).unwrap()).collect();
        let (mut full, mut rounds, mut starved) = ([false; 2], [0u32; 2], [[false; 12]; 2]);
        let mut before = w.idle();
        let (mut flood, mut left) = ([true; 2], [0usize; 2]);
        for t in 0..60_000u64 {
            for n in 0..2 {
                // Turn the flood off at a full backlog or some time after it, and on again when the end is empty or some time after.
                let (stock, empty) = (w.tabs()[feeds[n]].0, w.holds(ports[n])[[SAND, COAL][n] as usize] == 0);
                if left[n] == 0 && (flood[n] && stock == 5 || !flood[n] && empty) { left[n] = 1 + rng.below(200); }
                if left[n] > 0 { left[n] -= 1; if left[n] == 0 { flood[n] = !flood[n]; } }
                w.bring(feeds[n], flood[n] && t % 2 == 0 || rng.below(50) == 0);
                if full[n] { low[n] = low[n].min(w.holds(ports[n])[[SAND, COAL][n] as usize]); }
                if stock == 5 && !full[n] && rounds[n] == 0 { filled[n] += 1; last[n] = t; }
                if stock == 5 { full[n] = true; } else if full[n] && empty { full[n] = false; rounds[n] += 1; }
            }
            let short: Vec<[bool; 2]> = ovens.iter().map(|&i| [w.holds(i)[SAND as usize] < 2, w.holds(i)[COAL as usize] < 1]).collect();
            w.tick();
            let now = w.idle();
            for s in 0..ovens.len() {
                if now[s] > before[s] { for n in 0..2 { if short[s][n] { if full[n] { span[n] = span[n].max(t - last[n]); } starved[n][rounds[n].min(11) as usize] = true; } } }
            }
            before = now;
        }
        for n in 0..2 { most[n] = most[n].max(rounds[n]); for r in 0..12 { late[n][r] += starved[n][r] as u32; } }
        runs += 1;
    }
    println!("runs with a full backlog of sand, coal {filled:?}; after it the end held at least {low:?}; the last lack at most {span:?} ticks later");
    for (n, name) in ["sand", "coal"].iter().enumerate() {
        println!("{}: {runs} runs, up to {} rounds of {name}; runs with a smelter that lacked it after 0, 1, ... 10, 11 or more rounds: {:?}", a[1], most[n], late[n]);
    }
}
