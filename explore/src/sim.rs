// A transcription of model/Machine.bend's tick, generalised to any number of
// feeds (inlets) and sinks (outlets). Positions and progress are u32 in units
// of 2^-29, exactly as in the model.
use std::collections::VecDeque;

pub const ONE: u32 = 536870912;
pub const GAP: u32 = 214748368;
pub const SIDE_GAP: u32 = 375809632;
pub const MIDDLE: u32 = 268435456;
pub const SLOW: u32 = 18790482;
pub const FAST: u32 = 43003360;

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Item {
    Coal,
    Sand,
    Silicon,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Exit {
    Wall,
    Sink,
    Into(u16, bool),
}

#[derive(Clone, Debug)]
pub enum Part {
    Track { speed: u32, exit: Exit, aligned: bool },
    Oven { powered: bool, gain: u32, full: u32, outs: Vec<Exit> },
    Fixed,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Cell {
    Belt { n: u8, items: [(Item, u32); 3], low: u32, nap: u8 },
    Smelt { coal: u8, sand: u8, made: u8, progress: u32, turn: u8 },
    Still,
}

#[derive(Clone, Debug)]
pub struct Feed {
    pub port: Option<usize>,
    pub num: u64,
    pub den: u64,
    pub item: Item,
    pub side: bool,
}

#[derive(Clone, Debug)]
pub struct Machine {
    pub parts: Vec<Part>,
    pub feeds: Vec<Feed>,
}

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct State {
    pub cells: Vec<Cell>,
    pub order: Vec<u16>,
    pub levels: Vec<u64>,
    pub clock: u8,
    pub fault: bool,
}

pub struct Report {
    pub silicon: u32,
    pub fed: Vec<u32>,
}

fn nearest(s: u32, half: u32) -> u32 {
    let bit = half.wrapping_add(half);
    let tie = if s & bit == 0 { half - 1 } else { half };
    s.wrapping_add(tie) & !(bit - 1)
}

// Round an exact sum below 2^32 to 24 significant bits, ties to even.
pub fn rounded(s: u32) -> u32 {
    if s < 16777216 {
        return s;
    }
    let bits = 32 - s.leading_zeros();
    let shift = bits - 24;
    let r = nearest(s, 1u32 << (shift - 1));
    r
}

fn above(a: u32, b: u32) -> u32 {
    if b < a { rounded(a - b) } else { 0 }
}

fn lead(p: u32, speed: u32, limit: u32) -> u32 {
    rounded(p + speed).min(limit).min(ONE)
}

fn follow(q: u32, ahead: u32, speed: u32, limit: u32) -> u32 {
    rounded(q + above(above(ahead, GAP), q).min(speed)).min(limit).min(ONE)
}

const NOITEM: (Item, u32) = (Item::Coal, 0);

pub fn empty_belt(nap: u8) -> Cell {
    Cell::Belt { n: 0, items: [NOITEM; 3], low: ONE, nap }
}

struct Work<'a> {
    cells: &'a mut Vec<Cell>,
    todo: VecDeque<u16>,
    sold: u32,
    wrong: bool,
}

fn asleep(c: &Cell) -> bool {
    matches!(c, Cell::Belt { nap: 60, .. })
}

fn receive(c: &Cell, side: bool, item: Item) -> Option<Cell> {
    match *c {
        Cell::Belt { n, mut items, low, .. } => {
            let open = if side { SIDE_GAP < low } else { GAP <= low };
            if !open || n == 3 {
                return None;
            }
            items[n as usize] = (item, if side { MIDDLE } else { 0 });
            Some(Cell::Belt { n: n + 1, items, low, nap: 0 })
        }
        Cell::Smelt { coal, sand, made, progress, turn } => match item {
            Item::Coal if coal < 10 => Some(Cell::Smelt { coal: coal + 1, sand, made, progress, turn }),
            Item::Sand if sand < 10 => Some(Cell::Smelt { coal, sand: sand + 1, made, progress, turn }),
            _ => None,
        },
        Cell::Still => None,
    }
}

// true: accepted (and w changed); false: refused, nothing changed.
fn offer(exit: Exit, item: Item, w: &mut Work) -> bool {
    match exit {
        Exit::Wall => false,
        Exit::Sink => {
            if item == Item::Silicon { w.sold += 1 } else { w.wrong = true }
            true
        }
        Exit::Into(i, side) => {
            let i = i as usize;
            let old = w.cells[i];
            match receive(&old, side, item) {
                None => false,
                Some(c) => {
                    w.cells[i] = c;
                    if asleep(&old) {
                        w.todo.push_back(i as u16);
                    }
                    true
                }
            }
        }
    }
}

fn roll(c: Cell, speed: u32, exit: Exit, limit: u32, w: &mut Work) -> Cell {
    let (n, it, nap) = match c {
        Cell::Belt { n, items, nap, .. } => (n, items, nap),
        _ => unreachable!(),
    };
    let leave = |p: u32, a: Item, w: &mut Work| p >= ONE && offer(exit, a, w);
    // Generic: items front first.
    let mut items: Vec<(Item, u32)> = it[..n as usize].to_vec();
    if items.is_empty() {
        return Cell::Belt { n: 0, items: [NOITEM; 3], low: ONE, nap: if nap < 60 { nap + 1 } else { nap } };
    }
    // The front item leads; while the front leaves, the next becomes front with lead().
    let mut p = lead(items[0].1, speed, limit);
    loop {
        if leave(p, items[0].0, w) {
            items.remove(0);
            if items.is_empty() {
                return empty_belt(0);
            }
            p = lead(items[0].1, speed, limit);
        } else {
            break;
        }
    }
    items[0].1 = p;
    let mut low = p;
    for j in 1..items.len() {
        let q1 = follow(items[j].1, items[j - 1].1, speed, limit);
        items[j].1 = q1;
        low = low.min(q1);
    }
    let mut arr = [NOITEM; 3];
    for (j, x) in items.iter().enumerate() {
        arr[j] = *x;
    }
    Cell::Belt { n: items.len() as u8, items: arr, low, nap: 0 }
}

// Returns Some(new turn) if an exit took the silicon.
fn unload(outs: &[Exit], turn: u8, w: &mut Work) -> Option<u8> {
    for late in [true, false] {
        for (k, e) in outs.iter().enumerate() {
            let k = k as u8;
            if (turn <= k) == late && offer(*e, Item::Silicon, w) {
                return Some(if k < 7 { k + 1 } else { 0 });
            }
        }
    }
    None
}

fn update(part: &Part, c: Cell, fire: bool, w: &mut Work) -> Cell {
    match part {
        Part::Track { speed, exit, aligned } => match c {
            Cell::Belt { .. } => {
                let limit = if *aligned {
                    let nl = match exit {
                        Exit::Into(i, _) => match w.cells[*i as usize] {
                            Cell::Belt { low, .. } => low,
                            _ => ONE,
                        },
                        _ => ONE,
                    };
                    rounded(ONE - above(GAP, nl))
                } else {
                    ONE
                };
                roll(c, *speed, *exit, limit, w)
            }
            o => o,
        },
        Part::Oven { powered, gain, full, outs } => match c {
            Cell::Smelt { coal, sand, made, progress, turn } => {
                let mut r = Cell::Smelt { coal, sand, made, progress, turn };
                if *powered && made < 10 && coal >= 1 && sand >= 2 {
                    let p = rounded(progress + gain);
                    if p < *full {
                        r = Cell::Smelt { coal, sand, made, progress: p.min(ONE), turn };
                    } else {
                        let np = (p - full).min(ONE);
                        r = match unload(outs, turn, w) {
                            Some(t) => Cell::Smelt { coal: coal - 1, sand: sand - 2, made, progress: np, turn: t },
                            None => Cell::Smelt { coal: coal - 1, sand: sand - 2, made: made + 1, progress: np, turn },
                        };
                    }
                }
                if fire {
                    if let Cell::Smelt { coal, sand, made, progress, turn } = r {
                        if made >= 1 {
                            r = match unload(outs, turn, w) {
                                Some(t) => Cell::Smelt { coal, sand, made: made - 1, progress, turn: t },
                                None => r,
                            };
                        }
                    }
                }
                r
            }
            o => o,
        },
        Part::Fixed => c,
    }
}

fn pure(c: &Cell, item: Item) -> bool {
    match c {
        Cell::Belt { n, items, .. } => items[..*n as usize].iter().all(|x| x.0 == item),
        _ => true,
    }
}

pub fn tick(m: &Machine, s: &mut State) -> Report {
    s.clock = if s.clock >= 4 { 0 } else { s.clock + 1 };
    let fire = s.clock == 0;
    let order = std::mem::take(&mut s.order);
    let mut w = Work { cells: &mut s.cells, todo: order.into_iter().collect(), sold: 0, wrong: false };
    let mut fed = Vec::with_capacity(m.feeds.len());
    for (fi, f) in m.feeds.iter().enumerate() {
        let mut level = s.levels[fi] + f.num;
        let mut count = 0;
        if let Some(port) = f.port {
            for _ in 0..3 {
                if f.den <= level && offer(Exit::Into(port as u16, f.side), f.item, &mut w) {
                    level -= f.den;
                    count += 1;
                }
            }
        }
        s.levels[fi] = level.min(5 * f.den);
        fed.push(count);
    }
    let mut done: Vec<u16> = Vec::new();
    while let Some(i) = w.todo.pop_front() {
        let iu = i as usize;
        let c = w.cells[iu];
        let nc = update(&m.parts[iu], c, fire, &mut w);
        w.cells[iu] = nc;
        if asleep(&nc) {
            if let Some(x) = w.todo.pop_back() {
                w.todo.push_front(x);
            }
        } else {
            done.push(i);
        }
    }
    let mut fault = s.fault || w.wrong;
    for f in &m.feeds {
        if let Some(p) = f.port {
            if !pure(&w.cells[p], f.item) {
                fault = true;
            }
        }
    }
    let sold = w.sold;
    s.order = done;
    s.fault = fault;
    Report { silicon: if fault { 0 } else { sold }, fed }
}

pub fn fresh(m: &Machine, order: Vec<u16>, fault: bool) -> State {
    let cells = m
        .parts
        .iter()
        .map(|p| match p {
            Part::Track { .. } => empty_belt(0),
            Part::Oven { .. } => Cell::Smelt { coal: 0, sand: 0, made: 0, progress: 0, turn: 0 },
            Part::Fixed => Cell::Still,
        })
        .collect();
    State { cells, order, levels: vec![0; m.feeds.len()], clock: 0, fault }
}

// The raw line tests/model-traces.mjs reads from the Bend side.
pub fn raw_line(m: &Machine, s: &State, r: &Report) -> String {
    let mut out = format!("{} {} {} ", r.silicon, r.fed.get(0).copied().unwrap_or(0), r.fed.get(1).copied().unwrap_or(0));
    for (p, c) in m.parts.iter().zip(s.cells.iter()) {
        match (p, c) {
            (_, Cell::Belt { n, items, low, nap }) => {
                out.push('B');
                let v: Vec<String> = items[..*n as usize]
                    .iter()
                    .map(|(it, y)| format!("{}{}", match it { Item::Coal => 'c', Item::Sand => 'a', Item::Silicon => 's' }, y))
                    .collect();
                out.push_str(&v.join(","));
                out.push_str(&format!("/{}/{};", low, nap));
            }
            (Part::Oven { outs, .. }, Cell::Smelt { coal, sand, made, progress, turn }) => {
                out.push_str(&format!("S{}/{}/{}/{}/{}/{}/", coal, sand, made, progress, turn, s.clock));
                for e in outs {
                    if let Exit::Into(i, _) = e {
                        out.push_str(&format!("{},", i));
                    }
                }
                out.push(';');
            }
            _ => out.push_str("-;"),
        }
    }
    out.push(' ');
    for i in &s.order {
        out.push_str(&format!("{},", i));
    }
    out.push_str(if s.fault { " 1" } else { " 0" });
    out
}
