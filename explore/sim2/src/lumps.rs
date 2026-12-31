//! Supply with lumps and long pauses, longer than the rate allows: does the print get going again afterwards?
//!
//! `adversary` keeps every inlet to its rate over any stretch. Here some inlets stop altogether for up to 4000 ticks and
//! bring items as fast as they go in between, each inlet by itself first, then all but one, then all. Then every inlet brings its
//! rate again, or floods, and the print must be back at full speed.
use crate::*;

#[derive(Clone, Debug)]
pub struct Stop {
    /// The inlets that stopped, by number.
    pub stopped: Vec<usize>,
    pub flooded: bool,
    /// Crafter-ticks lost in the last `LAST` ticks, and whether some crafter stood still in all of them.
    pub lost: u64,
    pub dead: bool,
    /// Something but the product got out.
    pub leak: bool,
    /// The ticks in which each inlet brought an item.
    pub arrivals: Vec<Vec<u64>>,
}
/// Time to get going again, and the time looked at after that.
const AGAIN: u64 = 20_000;
const LAST: u64 = 20_000;

/// Runs copies of `start`, which must have `FeedCount::Pattern`. `Some`: one that didn't get back to full speed.
/// Less than one crafter-tick in 1000 lost at the end counts as full speed.
pub fn search(start: &World, seed: u64) -> Option<Stop> {
    let feeds = start.tabs().len();
    let mut victims: Vec<Vec<usize>> = (0..feeds).map(|k| vec![k]).collect();
    if feeds > 2 {
        victims.extend((0..feeds).map(|k| (0..feeds).filter(|&j| j != k).collect()));
    }
    if feeds > 1 {
        victims.push((0..feeds).collect());
    }
    let mut rng = Rng(seed);
    for stopped in victims {
        // What the others do meanwhile, and what all do afterwards.
        for (rich, flooded) in [(false, false), (true, false), (false, true), (true, true)] {
            let mut w = start.clone();
            let mut arrivals = vec![vec![]; feeds];
            let mut before = w.brought();
            let mut tick = |w: &mut World| {
                w.tick();
                for (k, n) in w.brought().into_iter().enumerate() {
                    if n > before[k] {
                        arrivals[k].push(w.now as u64);
                        before[k] = n;
                    }
                }
            };
            // Sometimes from an empty print, sometimes from one that runs.
            for _ in 0..[0, 3000][rng.below(2)] {
                tick(&mut w);
            }
            for _ in 0..3 + rng.below(6) {
                let long = [40, 400, 4000][rng.below(3)];
                let (lump, pause) = (1 + rng.below(60), 1 + rng.below(long));
                for t in 0..lump + pause {
                    for k in 0..feeds {
                        let mine = stopped.contains(&k);
                        w.stop(k, mine && t >= lump);
                        w.bring(k, if mine { t < lump } else { rich });
                    }
                    tick(&mut w);
                }
            }
            for k in 0..feeds {
                w.stop(k, false);
                w.bring(k, flooded);
            }
            for _ in 0..AGAIN {
                tick(&mut w);
            }
            let (late, idle) = (w.late(), w.standing());
            for _ in 0..LAST {
                tick(&mut w);
            }
            let all = (w.standing().len() as u64).max(1) * LAST;
            let lost = (w.late() - late).saturating_sub(LAST * w.spare.0 as u64 / w.spare.1 as u64);
            let dead = w.spare.0 == 0 && w.standing().iter().zip(&idle).any(|(a, b)| a - b >= LAST);
            let leak = w.leaked() > 0;
            if lost * 1000 > all || dead || leak {
                return Some(Stop { stopped, flooded, lost, dead, leak, arrivals });
            }
        }
    }
    None
}

/// Random lumps and pauses, each inlet by itself: the ticks in which each brings an item. Liquids keep coming. For `cases --lumpy`.
pub fn arrivals(start: &World, ticks: u64, seed: u64) -> Vec<Vec<u64>> {
    let mut w = start.clone();
    let feeds = w.tabs().len();
    let mut rng = Rng(seed);
    let (mut arrivals, mut before) = (vec![vec![]; feeds], w.brought());
    // For each inlet: whether it floods, whether it stops, and until when.
    let mut habit = vec![(false, false, 0u64); feeds];
    for t in 1..=ticks {
        for k in 0..feeds {
            if w.is_liquid(k) {
                continue;
            }
            if habit[k].2 < t {
                let long = [30, 200, 1500][rng.below(3)];
                let (flood, stop) = [(true, false), (false, true), (false, false)][rng.below(3)];
                habit[k] = (flood, stop, t + rng.below(long) as u64);
            }
            w.stop(k, habit[k].1);
            w.bring(k, habit[k].0);
        }
        w.tick();
        for (k, n) in w.brought().into_iter().enumerate() {
            if n > before[k] {
                arrivals[k].push(t);
                before[k] = n;
            }
        }
    }
    arrivals
}
