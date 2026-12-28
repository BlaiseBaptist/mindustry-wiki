//! Copied unchanged from explore/pattern/src/sim.rs (branch claude/bend-pattern, commit
//! b240741), where `validate` matches it with the recorded game traces.
//! A transcription of `step` in model/Machine.bend (the tick model of the v160.9
//! silicon trial), generalised to many inlets and many sinks for the port rules.
//! Floats are real f32: every value the model keeps in units of 2^-29 is an f32,
//! and the model's `rounded` is f32 rounding (24 bits, ties to even).

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Item {
    Coal,
    Sand,
    Silicon,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Exit {
    Wall,
    Sink,
    Into { cell: usize, side: bool },
}

#[derive(Clone, Debug)]
pub enum Part {
    Track { speed: f32, exit: Exit, aligned: bool },
    Oven { powered: bool, outs: Vec<Exit> },
    Fixed,
}

#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Cell {
    Belt { items: [(Item, f32); 3], len: u8, low: f32, nap: u8 },
    Smelt { coal: u8, sand: u8, made: u8, progress: f32, turn: u8 },
    Still,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Timing {
    Float,
    Nominal,
}

/// An inlet: the belt it fills, the item, the rate num/den items per tick, and
/// whether it enters from the side (at 0.5, needs minitem > 0.7).
#[derive(Clone, Debug)]
pub struct Feed {
    pub port: usize,
    pub item: Item,
    pub num: u64,
    pub den: u64,
    pub side: bool,
}

pub fn units(u: u32) -> f32 {
    (u as f64 / 536870912.0) as f32
}
pub fn one() -> f32 {
    1.0
}
pub fn gap() -> f32 {
    units(214748368)
}
pub fn side_gap() -> f32 {
    units(375809632)
}
pub fn middle() -> f32 {
    0.5
}
pub fn conveyor_speed() -> f32 {
    units(18790482)
}
pub fn titanium_speed() -> f32 {
    units(43003360)
}

#[derive(Clone)]
pub struct Machine {
    pub parts: Vec<Part>,
    pub feeds: Vec<Feed>,
    pub timing: Timing,
}

#[derive(Clone, PartialEq)]
pub struct State {
    pub cells: Vec<Cell>,
    pub order: Vec<usize>,
    pub levels: Vec<u64>,
    pub clock: u8,
    pub fault: bool,
}

#[derive(Default, Clone, Copy, Debug)]
pub struct Report {
    pub silicon: u64,
    pub fed: [u64; 2],
}

struct Work<'a> {
    cells: &'a mut Vec<Cell>,
    todo: std::collections::VecDeque<usize>,
    sold: u64,
    wrong: bool,
}

fn asleep(c: &Cell) -> bool {
    matches!(c, Cell::Belt { nap: 60, .. })
}

fn lower(a: f32, b: f32) -> f32 {
    if b < a { b } else { a }
}
fn above(a: f32, b: f32) -> f32 {
    if b < a { a - b } else { 0.0 }
}
fn within(x: f32) -> f32 {
    lower(x, 1.0)
}

/// Offer an item through an exit. Returns true when taken.
fn offer(exit: Exit, item: Item, w: &mut Work) -> bool {
    match exit {
        Exit::Wall => false,
        Exit::Sink => {
            if item == Item::Silicon {
                w.sold += 1
            } else {
                w.wrong = true
            }
            true
        }
        Exit::Into { cell, side } => {
            let c = w.cells[cell];
            match c {
                Cell::Belt { mut items, len, low, .. } => {
                    let open = if side { side_gap() < low } else { gap() <= low };
                    if !open || len >= 3 {
                        return false;
                    }
                    items[len as usize] = (item, if side { middle() } else { 0.0 });
                    let woke = asleep(&c);
                    w.cells[cell] = Cell::Belt { items, len: len + 1, low, nap: 0 };
                    if woke {
                        w.todo.push_back(cell);
                    }
                    true
                }
                Cell::Smelt { coal, sand, made, progress, turn } => match item {
                    Item::Coal if coal < 10 => {
                        w.cells[cell] = Cell::Smelt { coal: coal + 1, sand, made, progress, turn };
                        true
                    }
                    Item::Sand if sand < 10 => {
                        w.cells[cell] = Cell::Smelt { coal, sand: sand + 1, made, progress, turn };
                        true
                    }
                    _ => false,
                },
                Cell::Still => false,
            }
        }
    }
}

fn next_low(exit: Exit, cells: &[Cell]) -> f32 {
    match exit {
        Exit::Into { cell, .. } => match cells[cell] {
            Cell::Belt { low, .. } => low,
            _ => 1.0,
        },
        _ => 1.0,
    }
}

fn roll(items: [(Item, f32); 3], len: u8, nap: u8, speed: f32, exit: Exit, aligned: bool, w: &mut Work) -> Cell {
    let limit = if aligned { 1.0 - above(gap(), next_low(exit, w.cells)) } else { 1.0 };
    let lead = |p: f32| within(lower(p + speed, limit));
    let follow = |q: f32, ahead: f32| within(lower(q + lower(above(above(ahead, gap()), q), speed), limit));
    if len == 0 {
        return Cell::Belt { items, len: 0, low: 1.0, nap: if nap < 60 { nap + 1 } else { nap } };
    }
    // Items front first. Each item that reaches 1 is offered; while the front
    // leaves, the next one moves as a leader.
    let mut it: Vec<(Item, f32)> = items[..len as usize].to_vec();
    let mut first = true;
    loop {
        let (a, p0) = it[0];
        let p = lead(p0);
        if one() <= p && offer(exit, a, w) {
            it.remove(0);
            first = false;
            if it.is_empty() {
                return Cell::Belt { items, len: 0, low: 1.0, nap: 0 };
            }
            continue;
        }
        let _ = first;
        it[0].1 = p;
        for k in 1..it.len() {
            let ahead = it[k - 1].1;
            it[k].1 = follow(it[k].1, ahead);
        }
        let mut low = it[0].1;
        for k in 1..it.len() {
            low = lower(low, it[k].1);
        }
        let mut out = items;
        for (k, v) in it.iter().enumerate() {
            out[k] = *v;
        }
        return Cell::Belt { items: out, len: it.len() as u8, low, nap: 0 };
    }
}

/// Model's `unload`: exits from turn on, then the ones before it.
fn unload(outs: &[Exit], turn: u8, w: &mut Work) -> Option<u8> {
    for late in [true, false] {
        for (k, e) in outs.iter().enumerate() {
            let now = if late { turn as usize <= k } else { k < turn as usize };
            if now && offer(*e, Item::Silicon, w) {
                return Some(if k < 7 { k as u8 + 1 } else { 0 });
            }
        }
    }
    None
}

fn update(part: &Part, c: Cell, fire: bool, timing: Timing, w: &mut Work) -> Cell {
    match (part, c) {
        (Part::Track { speed, exit, aligned }, Cell::Belt { items, len, nap, .. }) => {
            roll(items, len, nap, *speed, *exit, *aligned, w)
        }
        (Part::Oven { powered, outs }, Cell::Smelt { mut coal, mut sand, mut made, mut progress, mut turn }) => {
            let (gain, full) = match timing {
                Timing::Float => (units(13421773), 1.0f32),
                Timing::Nominal => (1.0f32, 40.0f32),
            };
            if *powered && made < 10 && coal >= 1 && sand >= 2 {
                let p = progress + gain;
                let clamp = |x: f32| if timing == Timing::Float { within(x) } else { x };
                if p < full {
                    progress = clamp(p);
                } else {
                    coal -= 1;
                    sand -= 2;
                    progress = clamp(p - full);
                    match unload(outs, turn, w) {
                        Some(t) => turn = t,
                        None => made += 1,
                    }
                }
            }
            if fire && made >= 1 {
                if let Some(t) = unload(outs, turn, w) {
                    turn = t;
                    made -= 1;
                }
            }
            Cell::Smelt { coal, sand, made, progress, turn }
        }
        (_, c) => c,
    }
}

impl Machine {
    pub fn fresh(&self) -> Vec<Cell> {
        self.parts
            .iter()
            .map(|p| match p {
                Part::Track { .. } => Cell::Belt { items: [(Item::Coal, 0.0); 3], len: 0, low: 1.0, nap: 0 },
                Part::Oven { .. } => Cell::Smelt { coal: 0, sand: 0, made: 0, progress: 0.0, turn: 0 },
                Part::Fixed => Cell::Still,
            })
            .collect()
    }

    pub fn start(&self, order: Vec<usize>) -> State {
        State { cells: self.fresh(), order, levels: vec![0; self.feeds.len()], clock: 0, fault: false }
    }

    /// One tick. Returns what it delivered and fed.
    pub fn step(&self, s: &mut State) -> Report {
        let mut fed = [0u64; 2];
        let clock = if s.clock >= 4 { 0 } else { s.clock + 1 };
        let order = std::mem::take(&mut s.order);
        let mut w = Work { cells: &mut s.cells, todo: order.into(), sold: 0, wrong: false };
        for (j, f) in self.feeds.iter().enumerate() {
            let mut level = s.levels[j] + f.num;
            for _ in 0..3 {
                if f.den <= level && offer(Exit::Into { cell: f.port, side: f.side }, f.item, &mut w) {
                    level -= f.den;
                    match f.item {
                        Item::Coal => fed[0] += 1,
                        Item::Sand => fed[1] += 1,
                        _ => {}
                    }
                }
            }
            s.levels[j] = level.min(5 * f.den);
        }
        let fire = clock == 0;
        let mut done = Vec::with_capacity(w.todo.len());
        while let Some(i) = w.todo.pop_front() {
            let c = w.cells[i];
            let n = update(&self.parts[i], c, fire, self.timing, &mut w);
            w.cells[i] = n;
            if asleep(&n) {
                // The last entry of the order takes the sleeping belt's place.
                if let Some(last) = w.todo.pop_back() {
                    w.todo.push_front(last);
                }
            } else {
                done.push(i);
            }
        }
        let sold = w.sold;
        let wrong = w.wrong;
        s.order = done;
        s.clock = clock;
        let mut impure = false;
        for f in &self.feeds {
            if let Cell::Belt { items, len, .. } = s.cells[f.port] {
                for k in 0..len as usize {
                    if items[k].0 != f.item {
                        impure = true
                    }
                }
            }
        }
        s.fault = s.fault || wrong || impure;
        Report { silicon: if s.fault { 0 } else { sold }, fed }
    }
}

/// A 64-bit hash of everything the next tick depends on (for cycle finding).
pub fn state_key(s: &State) -> Vec<u32> {
    let mut v = Vec::with_capacity(s.cells.len() * 4 + s.order.len() + 8);
    for c in &s.cells {
        match c {
            Cell::Belt { items, len, low, nap } => {
                v.push(0x1000_0000 | (*len as u32) << 8 | *nap as u32);
                for k in 0..*len as usize {
                    v.push(items[k].0 as u32);
                    v.push(items[k].1.to_bits());
                }
                v.push(low.to_bits());
            }
            Cell::Smelt { coal, sand, made, progress, turn } => {
                v.push(0x2000_0000 | (*coal as u32) << 16 | (*sand as u32) << 8 | *made as u32);
                v.push(progress.to_bits());
                v.push(*turn as u32);
            }
            Cell::Still => v.push(3),
        }
    }
    v.push(0xffff_ffff);
    for o in &s.order {
        v.push(*o as u32);
    }
    v.push(0xffff_fffe);
    for l in &s.levels {
        v.push(*l as u32);
    }
    v.push(s.clock as u32);
    v.push(s.fault as u32);
    v
}
