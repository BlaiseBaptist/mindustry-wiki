//! One game tick at a time, as model/Machine.bend does it. Positions and progress are u32
//! counts of 2^-29, rounded to 24 significant bits like the game's floats.
use crate::layout::*;

pub const ONE: u32 = 536870912;
pub const GAP: u32 = 214748368; // itemSpace 0.4f
pub const SIDE_GAP: u32 = 375809632; // 0.7f
pub const MIDDLE: u32 = 268435456; // 0.5f
pub const SPEED_CONVEYOR: u32 = 18790482;
pub const SPEED_TITANIUM: u32 = 43003360;

fn nearest(s: u32, half: u32) -> u32 {
    let bit = half.wrapping_add(half);
    let tie = if s & bit == 0 { half - 1 } else { half };
    s.wrapping_add(tie) & !(bit.wrapping_sub(1))
}

/// Round an exact sum to 24 significant bits, ties to even.
pub fn rounded(s: u32) -> u32 {
    if s < 16777216 { return s; }
    let mut half: u32 = 1;
    let mut fits = s < 33554432;
    let mut n = 7;
    while n > 0 && !fits {
        fits = s < half.wrapping_mul(67108864);
        half = half.wrapping_add(half);
        n -= 1;
    }
    nearest(s, half)
}

fn above(a: u32, b: u32) -> u32 { if b < a { rounded(a - b) } else { 0 } }
fn lead(p: u32, speed: u32, limit: u32) -> u32 { rounded(p + speed).min(limit).min(ONE) }
fn follow(q: u32, ahead: u32, speed: u32, limit: u32) -> u32 {
    rounded(q + above(above(ahead, GAP), q).min(speed)).min(limit).min(ONE)
}

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Timing { Float, Nominal }

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Exit { Wall, Sink, Into(u32, bool) }

#[derive(Clone, Debug)]
pub enum Part {
    Track { speed: u32, exit: Exit, aligned: bool },
    Oven { powered: bool, gain: u32, full: u32, outs: Vec<Exit> },
    Fixed,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Cell {
    Belt { n: u8, it: [u8; 3], pos: [u32; 3], low: u32, nap: u8 },
    Smelt { coal: u8, sand: u8, made: u8, progress: u32, turn: u8 },
    Still,
}

#[derive(Clone, Debug)]
pub struct Feed { pub port: Option<u32>, pub side: bool, pub item: u8, pub num: u64, pub den: u64 }

#[derive(Clone, Debug)]
pub struct Machine {
    pub parts: Vec<Part>,
    pub feeds: Vec<Feed>,
    /// Legacy only: a wrong item on an inlet belt is a fault (the trial's rule).
    pub pure_ports: bool,
}

#[derive(Clone, PartialEq, Eq, Debug, Hash)]
pub struct State {
    pub cells: Vec<Cell>,
    pub order: Vec<u32>,
    pub levels: Vec<u64>,
    pub clock: u8,
    pub fault: bool,
}

#[derive(Clone, Debug, Default)]
pub struct Report { pub silicon: u32, pub taken: Vec<u32> }

struct Acc { sold: u32, wrong: bool }

fn offer(st: &mut State, exit: Exit, item: u8, acc: &mut Acc) -> bool {
    match exit {
        Exit::Wall => false,
        Exit::Sink => { if item == 2 { acc.sold += 1; } else { acc.wrong = true; } true }
        Exit::Into(i, side) => {
            let i = i as usize;
            match st.cells[i] {
                Cell::Belt { n, mut it, mut pos, low, nap } => {
                    let open = if side { SIDE_GAP < low } else { GAP <= low };
                    if !open || n >= 3 { return false; }
                    it[n as usize] = item;
                    pos[n as usize] = if side { MIDDLE } else { 0 };
                    st.cells[i] = Cell::Belt { n: n + 1, it, pos, low, nap: 0 };
                    if nap == 60 { st.order.push(i as u32); }
                    true
                }
                Cell::Smelt { coal, sand, made, progress, turn } => match item {
                    0 if coal < 10 => { st.cells[i] = Cell::Smelt { coal: coal + 1, sand, made, progress, turn }; true }
                    1 if sand < 10 => { st.cells[i] = Cell::Smelt { coal, sand: sand + 1, made, progress, turn }; true }
                    _ => false,
                },
                Cell::Still => false,
            }
        }
    }
}

fn unload(st: &mut State, outs: &[Exit], turn: u8, acc: &mut Acc) -> Option<u8> {
    let n = outs.len();
    let t = (turn as usize).min(n);
    for k in (t..n).chain(0..t) {
        if offer(st, outs[k], 2, acc) { return Some(if k < 7 { k as u8 + 1 } else { 0 }); }
    }
    None
}

impl Machine {
    pub fn start(&self, order: Vec<u32>) -> State {
        let cells = self.parts.iter().map(|p| match p {
            Part::Track { .. } => Cell::Belt { n: 0, it: [0; 3], pos: [0; 3], low: ONE, nap: 0 },
            Part::Oven { .. } => Cell::Smelt { coal: 0, sand: 0, made: 0, progress: 0, turn: 0 },
            Part::Fixed => Cell::Still,
        }).collect();
        State { cells, order, levels: vec![0; self.feeds.len()], clock: 0, fault: false }
    }

    fn update(&self, st: &mut State, i: usize, fire: bool, acc: &mut Acc) {
        match &self.parts[i] {
            Part::Track { speed, exit, aligned } => {
                let (mut n, mut it, mut pos, nap) = match st.cells[i] {
                    Cell::Belt { n, it, pos, nap, .. } => (n as usize, it, pos, nap),
                    _ => return,
                };
                if n == 0 {
                    st.cells[i] = Cell::Belt { n: 0, it, pos, low: ONE, nap: (nap + 1).min(60) };
                    return;
                }
                let limit = if *aligned {
                    let nl = match exit { Exit::Into(j, _) => match st.cells[*j as usize] { Cell::Belt { low, .. } => low, _ => ONE }, _ => ONE };
                    rounded(ONE - above(GAP, nl))
                } else { ONE };
                pos[0] = lead(pos[0], *speed, limit);
                while pos[0] >= ONE && offer(st, *exit, it[0], acc) {
                    it[0] = it[1]; it[1] = it[2]; pos[0] = pos[1]; pos[1] = pos[2];
                    n -= 1;
                    if n == 0 {
                        st.cells[i] = Cell::Belt { n: 0, it: [0; 3], pos: [0; 3], low: ONE, nap: 0 };
                        return;
                    }
                    pos[0] = lead(pos[0], *speed, limit);
                }
                let mut low = pos[0];
                for j in 1..n { pos[j] = follow(pos[j], pos[j - 1], *speed, limit); low = low.min(pos[j]); }
                for j in n..3 { it[j] = 0; pos[j] = 0; }
                st.cells[i] = Cell::Belt { n: n as u8, it, pos, low, nap: 0 };
            }
            Part::Oven { powered, gain, full, outs } => {
                let (mut coal, mut sand, mut made, mut progress, mut turn) = match st.cells[i] {
                    Cell::Smelt { coal, sand, made, progress, turn } => (coal, sand, made, progress, turn),
                    _ => return,
                };
                if *powered && made < 10 && coal >= 1 && sand >= 2 {
                    let p = rounded(progress + gain);
                    if p < *full { progress = p.min(ONE); } else {
                        coal -= 1; sand -= 2; progress = (p - full).min(ONE);
                        match unload(st, outs, turn, acc) { Some(t) => turn = t, None => made += 1 }
                    }
                }
                if fire && made >= 1 {
                    if let Some(t) = unload(st, outs, turn, acc) { made -= 1; turn = t; }
                }
                st.cells[i] = Cell::Smelt { coal, sand, made, progress, turn };
            }
            Part::Fixed => {}
        }
    }

    pub fn tick(&self, st: &mut State) -> Report {
        st.clock = if st.clock >= 4 { 0 } else { st.clock + 1 };
        let fire = st.clock == 0;
        let mut acc = Acc { sold: 0, wrong: false };
        let mut taken = vec![0u32; self.feeds.len()];
        for (fi, f) in self.feeds.iter().enumerate() {
            let mut level = st.levels[fi] + f.num;
            if let Some(port) = f.port {
                for _ in 0..3 {
                    if level >= f.den && offer(st, Exit::Into(port, f.side), f.item, &mut acc) { level -= f.den; taken[fi] += 1; }
                }
            }
            st.levels[fi] = level.min(5 * f.den);
        }
        let mut at = 0;
        while at < st.order.len() {
            let i = st.order[at] as usize;
            self.update(st, i, fire, &mut acc);
            let asleep = matches!(st.cells[i], Cell::Belt { nap: 60, .. });
            if asleep {
                let last = st.order.pop().unwrap();
                if at < st.order.len() { st.order[at] = last; }
            } else { at += 1; }
        }
        let mut impure = false;
        if self.pure_ports {
            for f in &self.feeds {
                if let Some(p) = f.port {
                    if let Cell::Belt { n, it, .. } = st.cells[p as usize] {
                        for j in 0..n as usize { if it[j] != f.item { impure = true; } }
                    }
                }
            }
        }
        st.fault = st.fault || acc.wrong || impure;
        Report { silicon: if st.fault { 0 } else { acc.sold }, taken }
    }
}

fn touch_wrap(x: i32, y: i32, bx: i32, by: i32, wrap: Option<i32>) -> Option<Dir> {
    match wrap {
        None => touch(x, y, bx, by),
        Some(w) => touch(x, y, bx, by).or(touch(x, y, bx + w, by)).or(touch(x, y, bx - w, by)),
    }
}

fn touch(x: i32, y: i32, bx: i32, by: i32) -> Option<Dir> {
    let inside = |a: i32, from: i32| from <= a && a < from + 2;
    if bx == x + 2 && inside(by, y) { Some(0) }
    else if by == y + 2 && inside(bx, x) { Some(1) }
    else if bx + 1 == x && inside(by, y) { Some(2) }
    else if by + 1 == y && inside(bx, x) { Some(3) }
    else { None }
}

fn meet(k: usize, moving: Dir, facing: Dir) -> Exit {
    if moving == facing { Exit::Into(k as u32, false) }
    else if (moving + 2) % 4 == facing { Exit::Wall }
    else { Exit::Into(k as u32, true) }
}

fn speed_of(b: Block) -> u32 { if b == Block::Titanium { SPEED_TITANIUM } else { SPEED_CONVEYOR } }

fn oven(t: Timing, powered: bool, outs: Vec<Exit>) -> Part {
    match t {
        Timing::Float => Part::Oven { powered, gain: 13421773, full: ONE, outs },
        Timing::Nominal => Part::Oven { powered, gain: 1, full: 40, outs },
    }
}

/// Parts for the tiles. `sink(i)` says whether belt i delivers to the outside.
fn parts(tiles: &[Tile], t: Timing, powered: &[bool], sink: &dyn Fn(usize) -> bool, wrap: Option<i32>) -> Vec<Part> {
    let mut map = std::collections::HashMap::new();
    for (i, q) in tiles.iter().enumerate() { for dx in 0..q.block.size() { for dy in 0..q.block.size() {
        let x = match wrap { Some(w) => (q.x + dx).rem_euclid(w), None => q.x + dx };
        map.insert((x, q.y + dy), i);
    } } }
    let find = |x: i32, y: i32| map.get(&(match wrap { Some(w) => x.rem_euclid(w), None => x }, y)).copied();
    // Belts that touch each smelter, in tile order.
    let mut near: Vec<Vec<usize>> = vec![vec![]; tiles.len()];
    for (i, q) in tiles.iter().enumerate() {
        if q.block != Block::Smelter { continue; }
        let mut v = vec![];
        for (dx, dy) in [(2, 0), (2, 1), (0, 2), (1, 2), (-1, 0), (-1, 1), (0, -1), (1, -1)] { if let Some(k) = find(q.x + dx, q.y + dy) { if tiles[k].block.is_belt() { v.push(k); } } }
        v.sort(); v.dedup();
        near[i] = v;
    }
    tiles.iter().enumerate().map(|(i, q)| match q.block {
        Block::Smelter => {
            let mut outs = vec![];
            for &k in &near[i] {
                let b = &tiles[k];
                if let Some(r) = touch_wrap(q.x, q.y, b.x, b.y, wrap) {
                    let e = meet(k, r, b.rot);
                    if e != Exit::Wall { outs.push(e); }
                }
            }
            oven(t, powered[i], outs)
        }
        Block::Node => Part::Fixed,
        b => {
            let speed = speed_of(b);
            if sink(i) { return Part::Track { speed, exit: Exit::Sink, aligned: false }; }
            match find(q.x + DX[q.rot as usize], q.y + DY[q.rot as usize]) {
                None => Part::Track { speed, exit: Exit::Wall, aligned: false },
                Some(k) => match tiles[k].block {
                    Block::Smelter => Part::Track { speed, exit: Exit::Into(k as u32, false), aligned: false },
                    Block::Node => Part::Track { speed, exit: Exit::Wall, aligned: false },
                    _ => { let e = meet(k, q.rot, tiles[k].rot); Part::Track { speed, exit: e, aligned: matches!(e, Exit::Into(_, false)) } }
                },
            }
        }
    }).collect()
}

/// The trial's machine: coal enters the lowest row and sand the row above at the west edge,
/// silicon leaves the lowest row at the east edge; then its two feeder belts and its sink.
/// Rates are items per tick. `powered` is per tile (only read for smelters).
pub fn compile_legacy(tiles: &[Tile], t: Timing, powered: &[bool], coal: (u64, u64), sand: (u64, u64)) -> (Machine, Vec<u32>) {
    let l = Layout { tiles: tiles.to_vec(), ..Default::default() };
    let (left, bottom, right, _) = l.bbox();
    let sink = |i: usize| tiles[i].rot == 0 && tiles[i].x == right && tiles[i].y == bottom;
    let mut ps = parts(tiles, t, powered, &sink, None);
    ps.push(Part::Track { speed: SPEED_CONVEYOR, exit: Exit::Wall, aligned: false });
    ps.push(Part::Track { speed: SPEED_CONVEYOR, exit: Exit::Wall, aligned: false });
    ps.push(Part::Fixed);
    let port = |x: i32, y: i32| tiles.iter().position(|q| q.block.is_belt() && q.x == x && q.y == y && q.rot == 0).map(|k| k as u32);
    let feeds = vec![
        Feed { port: port(left, bottom), side: false, item: 0, num: coal.0, den: coal.1 },
        Feed { port: port(left, bottom + 1), side: false, item: 1, num: sand.0, den: sand.1 },
    ];
    let k = tiles.len() as u32;
    let mut order: Vec<u32> = (0..k).filter(|&i| tiles[i as usize].block != Block::Node).collect();
    order.extend([k, k + 1, k + 2]);
    (Machine { parts: ps, feeds, pure_ports: true }, order)
}

#[derive(Debug)]
pub enum Reject { Overlap, TooBig, BadInlet(usize), Power(String) }

/// Port rules P1-P7. Outlets are the ring belts that point out of the tight box. An inlet with
/// rate 0/1 gets the rate its smelter needs, shared equally with the smelter's other inlets
/// of that item.
pub fn compile_ports(l: &Layout, t: Timing) -> Result<(Machine, Vec<u32>), Reject> {
    let map = l.grid_map().ok_or(Reject::Overlap)?;
    let (left, bottom, right, top) = l.bbox();
    if right - left + 1 > 128 || top - bottom + 1 > 128 { return Err(Reject::TooBig); }
    let outside = |x: i32, y: i32| (l.wrap.is_none() && (x < left || x > right)) || y < bottom || y > top;
    let tiles = &l.tiles;
    let sink = |i: usize| outside(tiles[i].x + DX[tiles[i].rot as usize], tiles[i].y + DY[tiles[i].rot as usize]);
    let powered = crate::power::powered(l).map_err(Reject::Power)?;
    let ps = parts(tiles, t, &powered, &sink, l.wrap);
    // The smelter each belt's chain ends at, if any.
    let dest = |mut i: usize| -> Option<usize> {
        for _ in 0..=tiles.len() {
            match &ps[i] { Part::Track { exit: Exit::Into(j, _), .. } => { i = *j as usize; if tiles[i].block == Block::Smelter { return Some(i); } } _ => return None }
        }
        None
    };
    let mut feeds = vec![];
    for (n, f) in l.inlets.iter().enumerate() {
        let q = &tiles[f.tile];
        if !q.block.is_belt() || f.from == q.rot || !outside(q.x + DX[f.from as usize], q.y + DY[f.from as usize]) { return Err(Reject::BadInlet(n)); }
        let (mut num, mut den) = (f.num, f.den);
        if num == 0 {
            let d = dest(f.tile);
            let share = l.inlets.iter().filter(|g| g.item == f.item && d.is_some() && dest(g.tile) == d).count().max(1) as u64;
            num = 1; den = share * if f.item == Item::Coal { 40 } else { 20 };
        }
        feeds.push(Feed { port: Some(f.tile as u32), side: f.from != (q.rot + 2) % 4, item: f.item as u8, num, den });
    }
    let _ = map;
    let order: Vec<u32> = (0..tiles.len() as u32).filter(|&i| tiles[i as usize].block != Block::Node).collect();
    Ok((Machine { parts: ps, feeds, pure_ports: false }, order))
}

#[derive(Debug, Clone)]
pub struct Verdict {
    pub smelters: usize,
    /// First tick of the repeating part and its length.
    pub start: u64,
    pub period: u64,
    pub silicon: u64,
    pub coal: u64,
    pub sand: u64,
    pub fault: bool,
    /// Every smelter keeps up: silicon per period = smelters * period / 40.
    pub full: bool,
}

/// Runs Nominal timing until a state repeats (Brent), then counts one period.
pub fn judge(l: &Layout, limit: u64) -> Result<Option<Verdict>, Reject> {
    let (m, order) = compile_ports(l, Timing::Nominal)?;
    let mut st = m.start(order);
    let (mut power, mut lam) = (1u64, 0u64);
    let mut saved = st.clone();
    let mut t = 0u64;
    loop {
        m.tick(&mut st); t += 1; lam += 1;
        if st == saved { break; }
        if lam == power { saved = st.clone(); power *= 2; lam = 0; }
        if t > limit { return Ok(None); }
    }
    let (mut silicon, mut coal, mut sand) = (0u64, 0u64, 0u64);
    for _ in 0..lam {
        let r = m.tick(&mut st);
        silicon += r.silicon as u64;
        for (i, f) in m.feeds.iter().enumerate() { if f.item == 0 { coal += r.taken[i] as u64 } else { sand += r.taken[i] as u64 } }
    }
    let k = l.smelters();
    Ok(Some(Verdict { smelters: k, start: t - lam, period: lam, silicon, coal, sand, fault: st.fault, full: !st.fault && silicon * 40 == k as u64 * lam }))
}

/// Rule P8: Float timing (the game's), for ever. With `rich` every inlet is offered 25% more than
/// its smelter uses, so the feed belts fill and stay full; otherwise the exact nominal rates.
/// Runs until the whole state repeats (Brent) and then requires every smelter to craft at full
/// Float speed over one period: 69905 crafts every 2796201 ticks. None: no repeat within `limit`.
pub fn judge_float(l: &Layout, rich: bool, limit: u64) -> Result<Option<Verdict>, Reject> { judge_float_x(l, if rich { (5, 4) } else { (1, 1) }, limit) }

/// As judge_float, with every inlet offered `mult` times what its smelter uses.
pub fn judge_float_x(l: &Layout, mult: (u32, u32), limit: u64) -> Result<Option<Verdict>, Reject> {
    let mut l2 = l.clone();
    for i in l2.inlets.iter_mut() { i.num = 0; i.den = 1; }
    let (mut m, order) = compile_ports(&l2, Timing::Float)?;
    for f in m.feeds.iter_mut() { f.num *= mult.0 as u64; f.den *= mult.1 as u64; }
    let mut st = m.start(order);
    let (mut power, mut lam) = (1u64, 0u64);
    let mut saved = st.clone();
    let mut t = 0u64;
    loop {
        m.tick(&mut st); t += 1; lam += 1;
        if st == saved { break; }
        if lam == power { saved = st.clone(); power *= 2; lam = 0; }
        if t > limit { return Ok(None); }
    }
    let (mut silicon, mut coal, mut sand) = (0u64, 0u64, 0u64);
    for _ in 0..lam {
        let r = m.tick(&mut st);
        silicon += r.silicon as u64;
        for (i, f) in m.feeds.iter().enumerate() { if f.item == 0 { coal += r.taken[i] as u64 } else { sand += r.taken[i] as u64 } }
    }
    let k = l.smelters() as u64;
    let full = !st.fault && (silicon as u128) * 2796201 == (k as u128) * 69905 * (lam as u128);
    Ok(Some(Verdict { smelters: k as usize, start: t - lam, period: lam, silicon, coal, sand, fault: st.fault, full }))
}

/// Float timing from an empty start with every inlet offered `mult` times its smelter's use:
/// silicon delivered during the last `window` of `ticks` ticks, and whether anything faulted.
pub fn probe_float(l: &Layout, mult: (u32, u32), ticks: u64, window: u64) -> Result<(u64, bool), Reject> {
    let mut l2 = l.clone();
    for i in l2.inlets.iter_mut() { i.num = 0; i.den = 1; }
    let (mut m, order) = compile_ports(&l2, Timing::Float)?;
    for f in m.feeds.iter_mut() { f.num *= mult.0 as u64; f.den *= mult.1 as u64; }
    let mut st = m.start(order);
    let mut sold = 0u64;
    for t in 0..ticks { let r = m.tick(&mut st); if t >= ticks - window { sold += r.silicon as u64; } }
    Ok((sold, st.fault))
}
