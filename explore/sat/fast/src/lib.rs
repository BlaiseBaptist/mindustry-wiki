//! Fast tick simulator for prints under the port rules, transcribed from model/Machine.bend and
//! generalised as model/Ports.bend is (one feed per inlet, any number of outlets, one idle
//! feeder belt per inlet and one fixed sink per outlet at the end of the update order).
//! Positions and progress are u32 counts of 2^-29 rounded to 24 significant bits.
pub mod print;

pub const ONE: u32 = 536870912;
pub const GAP: u32 = 214748368;
pub const SIDE_GAP: u32 = 375809632;
pub const MIDDLE: u32 = 268435456;
pub const SPEED: [u32; 2] = [18790482, 43003360]; // conveyor, titanium
pub const DX: [i32; 4] = [1, 0, -1, 0];
pub const DY: [i32; 4] = [0, 1, 0, -1];
pub const COAL: u8 = 0;
pub const SAND: u8 = 1;
pub const SIL: u8 = 2;

#[inline(always)]
pub fn rounded(s: u32) -> u32 {
    let bits = 32 - s.leading_zeros();
    if bits <= 24 { return s; }
    let sh = bits - 24;
    let half = 1u32 << (sh - 1);
    let mut q = s >> sh;
    let r = s & ((1 << sh) - 1);
    if r > half || (r == half && q & 1 == 1) { q += 1; }
    ((q as u64) << sh) as u32
}
#[inline(always)]
fn above(a: u32, b: u32) -> u32 { if b < a { rounded(a - b) } else { 0 } }
#[inline(always)]
fn lead(p: u32, v: u32, lim: u32) -> u32 { rounded(p + v).min(lim).min(ONE) }
#[inline(always)]
fn follow(q: u32, ahead: u32, v: u32, lim: u32) -> u32 {
    rounded(q + above(above(ahead, GAP), q).min(v)).min(lim).min(ONE)
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Timing {
    Float,
    Nominal,
    /// Stress test, not the game: one craft in 50 takes 41 ticks, so the crafts drift against
    /// the feeds 1400 times faster than under Float.
    Drift,
}
impl Timing {
    fn gain(self) -> (u32, u32) {
        match self { Timing::Float => (13421773, ONE), Timing::Nominal => (1, 40), Timing::Drift => (1000, 40020) }
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Exit { Wall, Sink, Rear(u8), Side(u8) }

#[derive(Clone, Debug)]
pub enum Part {
    /// `clean`: a belt on the way from an inlet to a smelter; silicon on it is fatal.
    Track { v: u32, exit: Exit, aligned: bool, clean: bool },
    Oven { on: bool, outs: Vec<Exit> },
    Fixed,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Cell {
    Belt { n: u8, it: [u8; 3], pos: [u32; 3], low: u32, nap: u8 },
    Smelt { coal: u8, sand: u8, made: u8, prog: u32, turn: u8 },
    Still,
}

#[derive(Clone, Debug)]
pub struct Feed { pub port: u8, pub side: bool, pub item: u8, pub num: u64, pub den: u64 }

#[derive(Clone, Debug)]
pub struct Machine { pub parts: Vec<Part>, pub feeds: Vec<Feed>, pub order: Vec<u8>, pub gain: u32, pub full: u32 }

#[derive(Clone, PartialEq, Eq, Debug)]
pub struct State { pub cells: Vec<Cell>, pub order: Vec<u8>, pub levels: Vec<u64>, pub clock: u8 }

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash, PartialOrd, Ord)]
pub enum Fail { SiliconOnFeed, WrongItemOut, Short }

#[derive(Default, Clone, Debug)]
pub struct Tally { pub sold: u64, pub taken: Vec<u64>, pub on_feed: bool, pub wrong: bool }

#[inline(always)]
fn offer(st: &mut State, parts: &[Part], ex: Exit, item: u8, t: &mut Tally) -> bool {
    let (i, side) = match ex {
        Exit::Wall => return false,
        Exit::Sink => { if item == SIL { t.sold += 1 } else { t.wrong = true } return true; }
        Exit::Rear(i) => (i, false),
        Exit::Side(i) => (i, true),
    };
    match &mut st.cells[i as usize] {
        Cell::Belt { n, it, pos, low, nap } => {
            let open = if side { SIDE_GAP < *low } else { GAP <= *low };
            if !open || *n >= 3 { return false; }
            it[*n as usize] = item;
            pos[*n as usize] = if side { MIDDLE } else { 0 };
            *n += 1;
            let asleep = *nap == 60;
            *nap = 0;
            if asleep { st.order.push(i); }
            if item == SIL { if let Part::Track { clean: true, .. } = parts[i as usize] { t.on_feed = true; } }
            true
        }
        Cell::Smelt { coal, sand, .. } => match item {
            COAL if *coal < 10 => { *coal += 1; true }
            SAND if *sand < 10 => { *sand += 1; true }
            _ => false,
        },
        Cell::Still => false,
    }
}

#[inline(always)]
fn unload(st: &mut State, parts: &[Part], outs: &[Exit], turn: u8, t: &mut Tally) -> Option<u8> {
    let n = outs.len();
    let s = (turn as usize).min(n);
    for k in (s..n).chain(0..s) {
        if offer(st, parts, outs[k], SIL, t) { return Some(if k < 7 { k as u8 + 1 } else { 0 }); }
    }
    None
}

impl Machine {
    pub fn start(&self) -> State {
        let cells = self.parts.iter().map(|p| match p {
            Part::Track { .. } => Cell::Belt { n: 0, it: [0; 3], pos: [0; 3], low: ONE, nap: 0 },
            Part::Oven { .. } => Cell::Smelt { coal: 0, sand: 0, made: 0, prog: 0, turn: 0 },
            Part::Fixed => Cell::Still,
        }).collect();
        State { cells, order: self.order.clone(), levels: vec![0; self.feeds.len()], clock: 0 }
    }

    pub fn tally(&self) -> Tally { Tally { taken: vec![0; self.feeds.len()], ..Default::default() } }

    #[inline(always)]
    fn update(&self, st: &mut State, i: usize, fire: bool, t: &mut Tally) -> bool {
        match &self.parts[i] {
            Part::Track { v, exit, aligned, .. } => {
                let Cell::Belt { n, mut it, mut pos, nap, .. } = st.cells[i] else { return false };
                let mut n = n as usize;
                if n == 0 {
                    let nap = (nap + 1).min(60);
                    st.cells[i] = Cell::Belt { n: 0, it: [0; 3], pos: [0; 3], low: ONE, nap };
                    return nap == 60;
                }
                let lim = if *aligned {
                    let (Exit::Rear(j) | Exit::Side(j)) = *exit else { unreachable!() };
                    let nl = if let Cell::Belt { low, .. } = st.cells[j as usize] { low } else { ONE };
                    rounded(ONE - above(GAP, nl))
                } else { ONE };
                pos[0] = lead(pos[0], *v, lim);
                while pos[0] >= ONE && offer(st, &self.parts, *exit, it[0], t) {
                    it = [it[1], it[2], 0];
                    pos = [pos[1], pos[2], 0];
                    n -= 1;
                    if n == 0 {
                        st.cells[i] = Cell::Belt { n: 0, it: [0; 3], pos: [0; 3], low: ONE, nap: 0 };
                        return false;
                    }
                    pos[0] = lead(pos[0], *v, lim);
                }
                let mut low = pos[0];
                for j in 1..n { pos[j] = follow(pos[j], pos[j - 1], *v, lim); low = low.min(pos[j]); }
                st.cells[i] = Cell::Belt { n: n as u8, it, pos, low, nap: 0 };
            }
            Part::Oven { on, outs } => {
                let Cell::Smelt { coal, sand, made, prog, turn } = st.cells[i] else { return false };
                let (mut coal, mut sand, mut made, mut prog, mut turn) = (coal, sand, made, prog, turn);
                if *on && made < 10 && coal >= 1 && sand >= 2 {
                    let p = rounded(prog + self.gain);
                    if p < self.full { prog = p } else {
                        prog = (p - self.full).min(ONE);
                        coal -= 1; sand -= 2;
                        match unload(st, &self.parts, outs, turn, t) { Some(k) => turn = k, None => made += 1 }
                    }
                }
                if fire && made >= 1 {
                    if let Some(k) = unload(st, &self.parts, outs, turn, t) { made -= 1; turn = k; }
                }
                st.cells[i] = Cell::Smelt { coal, sand, made, prog, turn };
            }
            Part::Fixed => {}
        }
        false
    }

    #[inline(always)]
    pub fn tick(&self, st: &mut State, t: &mut Tally) {
        for (j, f) in self.feeds.iter().enumerate() {
            let mut lv = st.levels[j] + f.num;
            let ex = if f.side { Exit::Side(f.port) } else { Exit::Rear(f.port) };
            for _ in 0..3 {
                if f.den <= lv && offer(st, &self.parts, ex, f.item, t) { lv -= f.den; t.taken[j] += 1; }
            }
            st.levels[j] = lv.min(5 * f.den);
        }
        st.clock = if st.clock == 4 { 0 } else { st.clock + 1 };
        let fire = st.clock == 0;
        let mut at = 0;
        while at < st.order.len() {
            let i = st.order[at] as usize;
            if self.update(st, i, fire, t) { st.order.swap_remove(at); } else { at += 1; }
        }
    }

    pub fn ovens(&self) -> u64 { self.parts.iter().filter(|p| matches!(p, Part::Oven { on: true, .. })).count() as u64 }

    /// Runs `ticks` ticks from `st`. Fails at the first silicon on a feed belt, at the first wrong
    /// item out, or when a window of `win` ticks (after the first) sells less than k ovens craft.
    /// The slack is 2 items per oven and window, for items under way.
    pub fn run(&self, st: &mut State, ticks: u64, win: u64, k: u64) -> Result<Tally, (Fail, u64)> {
        let mut t = self.tally();
        let mut last = 0;
        let mut done = 0;
        while done < ticks {
            self.tick(st, &mut t);
            done += 1;
            if t.on_feed { return Err((Fail::SiliconOnFeed, done)); }
            if t.wrong { return Err((Fail::WrongItemOut, done)); }
            if done % win == 0 {
                // Drift crafts take 40.02 ticks on average, the others at most 40.00002.
                let per = if self.full == 40020 { 4002 } else { 4001 };
                if done > win && (t.sold - last + 2 * k) * per < k * win * 100 { return Err((Fail::Short, done)); }
                last = t.sold;
            }
        }
        Ok(t)
    }

    /// Runs to a repeated state (Brent). Returns (start bound, period, silicon, taken) or a failure.
    pub fn cycle(&self, limit: u64) -> Result<Option<(u64, u64, Tally)>, (Fail, u64)> {
        let mut st = self.start();
        let mut saved = st.clone();
        let (mut power, mut lam, mut t) = (1u64, 0u64, 0u64);
        let mut ta = self.tally();
        loop {
            self.tick(&mut st, &mut ta);
            t += 1; lam += 1;
            if ta.on_feed { return Err((Fail::SiliconOnFeed, t)); }
            if ta.wrong { return Err((Fail::WrongItemOut, t)); }
            if st == saved { return Ok(Some((t - lam, lam, ta))); }
            if lam == power { saved = st.clone(); power *= 2; lam = 0; ta = self.tally(); }
            if t > limit { return Ok(None); }
        }
    }
}
