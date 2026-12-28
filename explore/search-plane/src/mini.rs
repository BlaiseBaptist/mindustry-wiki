//! A small, fast simulator for smelters that touch only single tiles ("holes"), used to search. Nothing
//! here is evidence: finished prints are judged by sim2.
//! A hole is a phase end that receives one item type, an unloader, or something that takes no part (node, silicon
//! start, which is taken to accept always).

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Hole {
    Sand,
    Coal,
    /// Unloader: 0 unset, 1 sand, 2 coal
    Lift(u8),
    Out,
    Node,
}

pub struct Rng(pub u64);
impl Rng {
    pub fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    pub fn below(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }
}

/// Crafts of every smelter between `warm` and `ticks`. `near[h]`: the smelters hole h touches.
/// `rate`: items a tick each sand and coal end receives.
pub fn run(n: usize, holes: &[Hole], near: &[Vec<usize>], rate: [f64; 2], ticks: u32, warm: u32, seed: u64) -> Vec<u32> {
    let mut rng = Rng(seed);
    let mut held = vec![[0u8; 2]; n];
    let mut progress: Vec<u8> = vec![0; n];
    let mut crafts = vec![0u32; n];
    // The holes that act, in random update order and with random neighbour order.
    struct Act {
        hole: Hole,
        near: Vec<usize>,
        turn: usize,
        store: u8,
        due: f64,
        timer: f64,
        last: u8,
        used: Vec<u32>,
    }
    let mut acts: Vec<Act> = vec![];
    for (h, &hole) in holes.iter().enumerate() {
        if matches!(hole, Hole::Out | Hole::Node) {
            continue;
        }
        let mut v = near[h].clone();
        for i in (1..v.len()).rev() {
            v.swap(i, rng.below(i + 1));
        }
        let used = v.iter().map(|_| rng.below(4) as u32).collect();
        acts.push(Act { hole, near: v, turn: 0, store: 0, due: 0.0, timer: 0.0, last: 1, used });
    }
    for i in (1..acts.len()).rev() {
        let j = rng.below(i + 1);
        acts.swap(i, j);
    }
    const STEP: f64 = 60.0 / 11.0;
    for t in 0..ticks {
        for a in &mut acts {
            match a.hole {
                Hole::Sand | Hole::Coal => {
                    let i = (a.hole == Hole::Coal) as usize;
                    a.due = (a.due + rate[i]).min(3.0);
                    if a.due >= 1.0 && a.store < 10 {
                        a.store += 1;
                        a.due -= 1.0;
                    }
                    if a.store > 0 {
                        let k = a.near.len();
                        for j in 0..k {
                            let s = a.near[(a.turn + j) % k];
                            if held[s][i] < 10 {
                                held[s][i] += 1;
                                a.store -= 1;
                                a.turn = (a.turn + j + 1) % k;
                                break;
                            }
                        }
                    }
                }
                Hole::Lift(set) => {
                    a.timer += 1.0;
                    if a.timer < STEP || a.near.len() < 2 {
                        continue;
                    }
                    let ok = |i: usize| {
                        let gives = a.near.iter().filter(|&&s| held[s][i] > 0).count();
                        let takes = a.near.iter().filter(|&&s| held[s][i] < 10).count();
                        gives > 0 && takes > 0 && (gives > 1 || takes > 1 || !a.near.iter().any(|&s| held[s][i] > 0 && held[s][i] < 10))
                    };
                    let item = match set {
                        1 => ok(0).then_some(0),
                        2 => ok(1).then_some(1),
                        _ => {
                            let first = 1 - (a.last as usize & 1);
                            if ok(first) { Some(first) } else if ok(1 - first) { Some(1 - first) } else { None }
                        }
                    };
                    let Some(i) = item else {
                        a.timer = a.timer.min(STEP);
                        continue;
                    };
                    a.last = i as u8;
                    a.used.iter_mut().for_each(|u| *u += 1);
                    // Target: accepts, least load, longest unused. Source: gives, most load.
                    let k = a.near.len();
                    let (mut to, mut from) = (usize::MAX, usize::MAX);
                    let rank = |j: usize| {
                        let h = held[a.near[j]][i];
                        // takes only, both, gives only
                        let c = if h == 0 { 0 } else if h < 10 { 1 } else { 2 };
                        (c, h, u32::MAX - a.used[j])
                    };
                    for j in 0..k {
                        let h = held[a.near[j]][i];
                        if h < 10 && (to == usize::MAX || rank(j) < rank(to)) { to = j; }
                        if h > 0 && (from == usize::MAX || rank(j) >= rank(from)) { from = j; }
                    }
                    if to != from && (held[a.near[to]][i] != held[a.near[from]][i]) {
                        held[a.near[to]][i] += 1;
                        held[a.near[from]][i] -= 1;
                        a.used[to] = 0;
                        a.used[from] = 0;
                        a.timer -= STEP;
                    } else {
                        a.timer = a.timer.min(STEP);
                    }
                }
                _ => {}
            }
        }
        for s in 0..n {
            if held[s][0] >= 2 && held[s][1] >= 1 {
                progress[s] += 1;
                if progress[s] == 40 {
                    progress[s] = 0;
                    held[s][0] -= 2;
                    held[s][1] -= 1;
                    if t >= warm {
                        crafts[s] += 1;
                    }
                }
            }
        }
    }
    crafts
}
