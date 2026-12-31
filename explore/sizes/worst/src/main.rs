//! The worst supply for a print that has nothing to spare: rounds of pauses and floods, repeated for ever.
//!
//!   worst SECONDS SEED print.json RATE...
//!
//! Every supply keeps the guarantee of model/AnySupply.bend (`FeedCount::Pattern`, as in sim2 adversary). A climber starts
//! with a random order of the tiles, some random legs and a random round of 1 to 5 legs, and changes the round as long as
//! that loses more. Half of the climbers go by what one round loses for ever, half by how far the print falls behind
//! between two ticks. Lost work is counted in smelter-ticks against what the rate asks: 40 of them are one silicon.
//! Work lost for ever needs a round that loses more than 0 each time; every candidate, however slow, is followed until the state repeats or for 100 million ticks.
use sim2::{adversary::*, orders::Orders, *};
use std::sync::Mutex;
use std::time::{Duration, Instant};

struct Rng(u64);
impl Rng {
    fn below(&mut self, n: usize) -> usize {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        ((z ^ (z >> 31)) % n as u64) as usize
    }
}
const HABITS: [Habit; 4] = [Habit::Late, Habit::Late, Habit::Flood, Habit::Flood];

fn habit(r: &mut Rng) -> Habit {
    match r.below(6) {
        k @ 0..=3 => HABITS[k],
        4 => Habit::Upto(1 + r.below(4) as u32),
        _ => Habit::Every(2 + r.below(38) as u32),
    }
}
fn leg(r: &mut Rng, feeds: usize) -> Leg {
    let most = [12, 60, 300, 1500, 5000][r.below(5)];
    Leg { ticks: 1 + r.below(most) as u32, habits: (0..feeds).map(|_| habit(r)).collect() }
}
fn change(r: &mut Rng, x: &[Leg], feeds: usize) -> Vec<Leg> {
    let mut x = x.to_vec();
    let k = r.below(x.len());
    match r.below(6) {
        0 if x.len() < 7 => x.insert(k, leg(r, feeds)),
        1 if x.len() > 1 => { x.remove(k); }
        2 => { let f = r.below(feeds); x[k].habits[f] = habit(r); }
        3 => x[k].ticks = 1 + (x[k].ticks as f64 * (0.5 + r.below(100) as f64 / 66.0)) as u32,
        4 => x[k].ticks = (x[k].ticks + r.below(9) as u32).saturating_sub(4).max(1),
        _ => x[k] = leg(r, feeds),
    }
    x
}
#[derive(Clone, Copy, Default, Debug)]
struct Seen { /// Lost a million ticks at the end.
    pace: f64, /// Most behind since the start, most behind an earlier tick.
    most: f64, fall: f64 }

fn look(w: &World, round: &[Leg], warm: i64, long: i64) -> Seen {
    let (mut w, unit) = (w.clone(), w.spare.1 as f64);
    let (begin, mut low) = (w.now, lost(&w));
    let (mut most, mut fall) = (low, 0);
    let mut mark = None;
    while w.now - begin < warm + long {
        for l in round {
            l.each(&mut w, |w| { let x = lost(w); most = most.max(x); fall = fall.max(x - low); low = low.min(x); });
        }
        if mark.is_none() && w.now - begin >= warm { mark = Some((w.now, lost(&w))); }
    }
    let m = mark.unwrap();
    Seen { pace: if w.now > m.0 { (lost(&w) - m.1) as f64 / unit / (w.now - m.0) as f64 * 1e6 } else { f64::MIN }, most: most as f64 / unit, fall: fall as f64 / unit }
}

fn peaks(w: &World, round: &[Leg], limit: i64) -> String {
    let (mut w, begin, mut stop, mut most, mut line) = (w.clone(), w.now, 5_000_000, i64::MIN, String::new());
    while w.now - begin < limit {
        for l in round { l.run(&mut w); most = most.max(lost(&w)); }
        if w.now - begin >= stop { line += &format!(" {:.1}", most as f64 / w.spare.1 as f64); most = i64::MIN; stop *= 2; }
    }
    line
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (secs, seed): (u64, u64) = (a[0].parse().unwrap(), a[1].parse().unwrap());
    let p = print::Print::parse(&std::fs::read_to_string(&a[2]).unwrap()).unwrap();
    for rate in a[3..].iter().map(|x| x.parse::<f64>().unwrap()) {
        let end = Instant::now() + Duration::from_secs(secs);
        // Best by pace, most, fall; tries, climbers, confirmed losses for ever.
        let all = Mutex::new((Seen { pace: f64::MIN, ..Default::default() }, String::new(), String::new(), 0u64, 0u64, vec![], 0u64, f64::MIN));
        std::thread::scope(|s| for t in 0..std::thread::available_parallelism().unwrap().get() as u64 { let (all, p) = (&all, &p); s.spawn(move || {
            let mut r = Rng(seed * 1009 + t * 7919 + (rate * 100.0) as u64);
            while Instant::now() < end {
                let timing = if r.below(3) == 0 { Timing::Nominal } else { Timing::Float };
                let base = Options::default();
                let o = Options { supply: base.supply * rate / p.want, feed: FeedCount::Pattern, exact_clock: true, timing, ..base };
                let tiles = [Neighbors::Placed, Neighbors::Reversed][r.below(2)];
                let site = p.clone().reordered(tiles).site(&o).unwrap().0;
                let orders = Orders::new(&site, &o).unwrap();
                let mut w = orders.sample(r.below(1 << 30) as u64);
                w.spare = w.spare_at(rate).unwrap();
                let feeds = w.tabs().len();
                for _ in 0..r.below(5) { leg(&mut r, feeds).run(&mut w); }
                let by_pace = r.below(2) == 0;
                let value = |x: &Seen| if by_pace { x.pace } else { x.fall };
                // The start-up is counted in `most` alone.
                let from_empty = w.now == 0;
                if !from_empty { while w.now < 6_000 { leg(&mut r, feeds).run(&mut w); } }
                let mut round: Vec<Leg> = (0..1 + r.below(5)).map(|_| leg(&mut r, feeds)).collect();
                let mut best = look(&w, &round, 20_000, 40_000);
                let (mut n, mut stuck) = (1, 0);
                while stuck < 60 && Instant::now() < end {
                    let y = change(&mut r, &round, feeds);
                    let v = look(&w, &y, 20_000, 40_000);
                    n += 1;
                    if value(&v) > value(&best) { stuck = 0; } else { stuck += 1; }
                    if value(&v) >= value(&best) { best = v; round = y; }
                    let mut g = all.lock().unwrap();
                    g.0.most = g.0.most.max(v.most);
                    if !from_empty && v.fall > g.0.fall { g.0.fall = v.fall; g.2 = format!("{round:?}"); }
                }
                let mut sure = vec![];
                // However little is lost: until the state repeats, or 100 million ticks (then the second half must lose too).
                if best.pace > 0.0 {
                    let f = follow(&w, &round, 100_000_000);
                    best.pace = f.lost / f.ticks as f64 * 1e6;
                    // Half against half also differs by a wobble of the debt: the most it is behind, in stretches twice as long each time, shows
                    // whether it grows.
                    if f.lost > if f.exact { 0.0 } else { 20.0 } { println!("  suspect at {rate}, most behind up to 5, 10, 20, ... million ticks:{}", peaks(&w, &round, 640_000_000)); sure.push(format!("{timing:?} {tiles:?} loses {} in {} ticks, repeats {}: {round:?}", f.lost, f.ticks, f.exact)); }
                    let mut g = all.lock().unwrap();
                    if f.exact { g.6 += 1 } else { g.7 = f64::max(g.7, f.lost) }
                }
                let mut g = all.lock().unwrap();
                g.3 += n; g.4 += 1; g.5.extend(sure);
                if by_pace && best.pace > g.0.pace { g.0.pace = best.pace; g.1 = format!("{round:?}"); }
            }
        }); });
        let g = all.into_inner().unwrap();
        println!("{} at {rate}: {} rounds, {} climbers; for ever: {} rounds lose, at worst {:.3} a million ticks ({} slow ones repeat exactly, the others lost at most {:.1} in 50 million); furthest behind {:.0} smelter-ticks ({:.1} silicon), furthest behind an earlier tick {:.0} ({:.1} silicon)\n  worst pace {}\n  worst fall {}",
            a[2].rsplit('/').next().unwrap(), g.3, g.4, g.5.len(), g.0.pace, g.6, g.7, g.0.most, g.0.most / 40.0, g.0.fall, g.0.fall / 40.0, g.1, g.2);
        for x in g.5.iter().take(5) { println!("  LOSES {x}"); }
    }
}
