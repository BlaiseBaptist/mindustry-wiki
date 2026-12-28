//! Float timing over billions of ticks, exactly.
//!
//! A craft takes 40 ticks, but its float progress falls behind by a step once in 69,905 crafts: then it
//! takes 41. Unloaders act every 60f/11f ticks, a little more than 60/11. Between such slips a print
//! repeats a short pattern. This finds the pattern, checks one round of it, works out how many more
//! rounds must be the same, skips them, and simulates on through the slip. Nothing is rounded: a
//! smelter's progress is looked up in the orbit of its remainders, and timers are whole numbers.
//! The clock stays exact with `Options::exact_clock`. Without it a run stays as coarse as the clock is at
//! `Options::clock`, since skipped ticks don't move it: start just above a power of two.
use crate::*;
use std::collections::HashMap;

/// The remainders with which crafts begin, from 0 on. After the last comes number 1 again.
struct Orbit {
    roots: Vec<f32>,
    number: HashMap<u32, usize>,
    /// The one craft of 41 steps, besides the first.
    long: usize,
}

fn orbit() -> &'static Orbit {
    static O: std::sync::OnceLock<Orbit> = std::sync::OnceLock::new();
    O.get_or_init(|| {
        let mut o = Orbit { roots: vec![], number: HashMap::new(), long: 0 };
        let mut r = 0f32;
        while !o.number.contains_key(&r.to_bits()) {
            o.number.insert(r.to_bits(), o.roots.len());
            o.roots.push(r);
            let (mut p, mut n) = (r, 0);
            while p < 1.0 {
                p += 1f32 / 40f32;
                n += 1;
            }
            match n {
                40 => {}
                41 if o.roots.len() == 1 => {}
                41 if o.long == 0 => o.long = o.roots.len() - 1,
                _ => panic!("a craft of {n} steps"),
            }
            r = p % 1.0;
        }
        assert_eq!(o.number[&r.to_bits()], 1);
        o
    })
}
impl Orbit {
    /// How many crafts from number `i` on take 40 steps.
    fn regular(&self, i: usize) -> u64 {
        match i {
            0 => 0,
            _ if i <= self.long => (self.long - i) as u64,
            _ => (self.roots.len() - i + self.long - 1) as u64,
        }
    }
    fn later(&self, i: usize, crafts: u64) -> usize {
        1 + (i - 1 + (crafts % (self.roots.len() as u64 - 1)) as usize) % (self.roots.len() - 1)
    }
}

/// A state that came again, exactly: from `start` on, every `ticks` ticks are the same for ever.
#[derive(Clone, Debug)]
pub struct Repeat {
    pub start: u64,
    pub ticks: u64,
    /// Ticks each smelter stands still in a round.
    pub idle: Vec<u64>,
    /// Coal and sand, and silicon, that leave in a round.
    pub leaked: u64,
    pub silicon: u64,
}

#[derive(Clone, Debug)]
pub struct Drift {
    /// How far it got, and how many ticks of that were simulated.
    pub ticks: u64,
    pub simulated: u64,
    /// Ticks each smelter stood still.
    pub idle: Vec<u64>,
    /// When (to 120 ticks), which smelter, for how many ticks. A pause in every round of a pattern is one entry.
    pub pauses: Vec<(u64, usize, u64)>,
    /// The part of `pauses` that came with every round of a pattern.
    pub steady: u64,
    /// When the first coal or sand got out.
    pub leak: Option<u64>,
    pub repeat: Option<Repeat>,
    /// The world at the end. Its own tick count leaves out what was skipped.
    pub end: Option<World>,
}
impl Drift {
    /// Ticks stood still after `from`.
    pub fn idle_after(&self, from: u64) -> u64 {
        self.pauses.iter().filter(|p| p.0 > from).map(|p| p.2).sum()
    }
}

fn hash(v: &[u32]) -> u128 {
    let (mut a, mut b) = (0x9E3779B97F4A7C15u64, 0xC2B2AE3D27D4EB4Fu64);
    for &x in v {
        a = (a ^ x as u64).wrapping_mul(0xBF58476D1CE4E5B9);
        a ^= a >> 29;
        b = (b.rotate_left(23) ^ x as u64).wrapping_mul(0x94D049BB133111EB);
        b ^= b >> 31;
    }
    (a as u128) << 64 | b as u128
}

/// What `marks` keeps of a state: when, ticks stood still, coal and sand out, silicon out.
type Mark = (u64, Vec<u64>, [u64; 2]);

/// Patterns are looked for every so many ticks: 3 crafts, 22 turns of an unloader.
const GRID: u64 = 120;

struct Run {
    w: World,
    skipped: u64,
    out: Drift,
    /// Exact states at slips (any smelter's: some may be jammed).
    marks: HashMap<u128, Mark>,
    key: Vec<u32>,
    slipped: bool,
    /// What left in the skipped ticks, like `left`.
    left: [u64; 2],
    /// Stop at the first coal or sand that gets out, in the same tick.
    strict: bool,
    stopped: bool,
}

impl Run {
    /// Coal and sand, and silicon, that have left.
    fn left(&self) -> [u64; 2] {
        [self.left[0] + self.w.delivered(SAND) + self.w.delivered(COAL), self.left[1] + self.w.delivered(SILICON)]
    }
    fn time(&self) -> u64 {
        self.w.now as u64 + self.skipped
    }
    fn idle(&self) -> Vec<u64> {
        self.w.idle().iter().zip(&self.out.idle).map(|(a, b)| a + b).collect()
    }
    /// Simulates, and notes pauses, slips and exact repeats.
    fn go(&mut self, ticks: u64) {
        for part in 0..ticks.div_ceil(GRID) {
            let before = self.w.idle();
            for _ in 0..GRID.min(ticks - part * GRID) {
                self.w.tick();
                if self.w.trap().is_some() || self.strict && self.w.delivered(SAND) + self.w.delivered(COAL) > 0 {
                    self.stopped = true;
                    if self.w.trap().is_none() {
                        self.out.leak = Some(self.time());
                    }
                    return;
                }
                if !self.w.slips().is_empty() {
                    self.slipped = true;
                    if self.out.repeat.is_none() {
                        self.w.key(&mut self.key);
                        let (now, idle, left) = (self.time(), self.idle(), self.left());
                        if let Some((start, was, had)) = self.marks.insert(hash(&self.key), (now, idle.clone(), left)) {
                            let idle = idle.iter().zip(&was).map(|(a, b)| a - b).collect();
                            self.out.repeat = Some(Repeat { start, ticks: now - start, idle, leaked: left[0] - had[0], silicon: left[1] - had[1] });
                        }
                    }
                }
            }
            let time = self.time();
            for (s, (a, b)) in self.w.idle().iter().zip(&before).enumerate() {
                if a > b {
                    self.out.pauses.push((time, s, a - b));
                }
            }
            if self.out.leak.is_none() && self.w.delivered(SAND) + self.w.delivered(COAL) > 0 {
                self.out.leak = Some(time);
            }
        }
    }
}

/// Runs `w`, made with Float timing, up to tick `limit`, until it repeats exactly or (without `past_leaks`)
/// leaks, or until `budget` ticks were really simulated.
pub fn drift(w: World, limit: u64, budget: u64, past_leaks: bool) -> Drift {
    drift_to(w, limit, budget, past_leaks, false)
}

/// The same, but it also stops when an `Unknown` tile matters (`end.trap()`), and with `strict` in the tick of the first leak.
pub fn drift_to(w: World, limit: u64, budget: u64, past_leaks: bool, strict: bool) -> Drift {
    let o = orbit();
    let n = w.idle().len();
    let out = Drift { ticks: 0, simulated: 0, idle: vec![0; n], pauses: vec![], steady: 0, leak: None, repeat: None, end: None };
    let mut r = Run { w, skipped: 0, out, marks: HashMap::new(), key: vec![], slipped: false, left: [0; 2], strict, stopped: false };
    let mut seen: HashMap<u128, u64> = HashMap::new();
    let (mut shape, mut again, mut exact) = (vec![], vec![], vec![]);
    while r.time() < limit && (r.w.now as u64) < budget && r.out.repeat.is_none() && (past_leaks || r.out.leak.is_none()) {
        r.go(GRID);
        if r.stopped {
            break;
        }
        r.w.shape(&mut shape);
        let Some(t) = seen.insert(hash(&shape), r.w.now as u64) else { continue };
        // One round of the pattern, watched.
        let round = r.w.now as u64 - t;
        let (crafts, idle, timers, start, had) = (r.w.crafts(), r.w.idle(), r.w.timers(), r.time(), r.left());
        r.w.key(&mut exact);
        r.w.probe();
        r.slipped = false;
        r.go(round);
        if r.stopped {
            break;
        }
        r.w.shape(&mut again);
        if again != shape || r.slipped {
            seen.clear();
            continue;
        }
        let extra: Vec<u64> = r.w.idle().iter().zip(&idle).map(|(a, b)| a - b).collect();
        let left = [0, 1].map(|i| r.left()[i] - had[i]);
        r.w.key(&mut again);
        if again == exact {
            r.out.repeat = Some(Repeat { start, ticks: round, idle: extra, leaked: left[0], silicon: left[1] });
            break;
        }
        // How many more rounds go the same way.
        let mut rounds = (limit.saturating_sub(r.time())) / round;
        let roots: Vec<usize> = r.w.roots().iter().map(|x| o.number[&x.to_bits()]).collect();
        let crafts: Vec<u64> = r.w.crafts().iter().zip(&crafts).map(|(a, b)| a - b).collect();
        for (&i, &c) in roots.iter().zip(&crafts) {
            if c > 0 {
                rounds = rounds.min(o.regular(i) / c);
            }
        }
        let mut ends = vec![];
        for (now, was) in r.w.timers().iter().zip(&timers) {
            let gain = now.0 as i64 - was.0 as i64;
            if gain != 0 {
                let room = if now.3 { 0 } else if gain < 0 { now.2 as i64 / -gain } else { (now.1 as i64 - 1) / gain };
                rounds = rounds.min(room as u64);
            }
            ends.push((now.0 as i64, gain));
        }
        if rounds > 0 {
            let time = r.time();
            for (s, &e) in extra.iter().enumerate() {
                if e > 0 {
                    r.out.idle[s] += e * rounds;
                    r.out.steady += e * rounds;
                    r.out.pauses.push((time + rounds * round, s, e * rounds));
                }
            }
            let roots: Vec<f32> = roots.iter().zip(&crafts).map(|(&i, &c)| if c == 0 { o.roots[i] } else { o.roots[o.later(i, c * rounds)] }).collect();
            let timers: Vec<u32> = ends.iter().map(|(t, g)| (t + g * rounds as i64) as u32).collect();
            r.w.refit(&roots, &timers);
            r.skipped += rounds * round;
            r.left = [0, 1].map(|i| r.left[i] + left[i] * rounds);
        }
        seen.clear();
    }
    r.out.idle = r.idle();
    r.out.ticks = r.time();
    r.out.simulated = r.w.now as u64;
    r.out.end = Some(r.w);
    r.out
}

/// `drift` for every order, by parts that behave the same, on all processors. Stops after `runs` runs;
/// the second list is what they left open.
pub fn sweep(all: &orders::Orders, limit: u64, budget: u64, runs: usize, past_leaks: bool) -> Result<(Vec<(orders::Part, Drift)>, Vec<orders::Part>), String> {
    use std::sync::Mutex;
    // Open parts, runs begun, runs under way.
    let state = Mutex::new((vec![all.whole()?], 0, 0));
    let out = Mutex::new(vec![]);
    std::thread::scope(|s| {
        for _ in 0..std::thread::available_parallelism().map_or(1, |n| n.get()) {
            s.spawn(|| loop {
                let part = {
                    let mut st = state.lock().unwrap();
                    if st.1 >= runs || st.0.is_empty() && st.2 == 0 {
                        break;
                    }
                    let Some(i) = (0..st.0.len()).max_by_key(|&i| st.0[i].count()) else {
                        drop(st);
                        std::thread::yield_now();
                        continue;
                    };
                    (st.1, st.2) = (st.1 + 1, st.2 + 1);
                    st.0.swap_remove(i)
                };
                let mut d = drift(all.first(&part), limit, budget, past_leaks);
                let covered = all.covered(&part, &d.end.take().unwrap());
                let rest = part.without(&covered);
                let mut st = state.lock().unwrap();
                st.0.extend(rest);
                st.2 -= 1;
                out.lock().unwrap().push((covered, d));
            });
        }
    });
    Ok((out.into_inner().unwrap(), state.into_inner().unwrap().0))
}
