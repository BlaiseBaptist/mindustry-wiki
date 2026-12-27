//! A transcription of model/Machine.bend (the v160.9 tick model of the direct
//! silicon trial) into Rust, generalised to THE PORT RULES: any number of
//! inlets (each one item, its own exact rate, fed from behind or from a side),
//! any number of outlets, and any number of power nodes.
//!
//! In `Legacy` mode `compile_legacy` builds exactly what Machine.bend's
//! `compile` builds (one coal port, one sand port, one exit, one node, link
//! toggling), so the two can be compared line by line (see `validate`).
//! Everything that moves items (belts, smelters, unloading, update order,
//! sleeping, waking, feeds, faults) is shared by both modes.

pub const ONE: u32 = 536870912; // 1.0 in units of 2^-29
pub const GAP: u32 = 214748368; // 0.4f
pub const SIDE_GAP: u32 = 375809632; // 0.7f
pub const MIDDLE: u32 = 268435456; // 0.5
pub const CONVEYOR: u32 = 18790482;
pub const TITANIUM: u32 = 43003360;

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Item {
    Coal,
    Sand,
    Silicon,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Timing {
    Float,
    Nominal,
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Block {
    Smelter,
    Conveyor,
    Titanium,
    Node,
}

/// East, North, West, South as in the game (0..3).
pub type Rot = u8;

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct Tile {
    pub block: Block,
    pub x: i32,
    pub y: i32,
    pub rot: Rot,
    pub links: Vec<(i32, i32)>,
}

pub fn size(b: Block) -> i32 {
    if b == Block::Smelter {
        2
    } else {
        1
    }
}

pub fn cost(b: Block) -> u32 {
    match b {
        Block::Smelter => 55,
        Block::Conveyor => 1,
        Block::Titanium => 3,
        Block::Node => 8,
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Exit {
    Wall,
    Sink,
    Into(usize, bool),
}

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub enum Part {
    Track { speed: u32, exit: Exit, aligned: bool },
    Oven { powered: bool, gain: u32, full: u32, outs: Vec<Exit> },
    Fixed,
}

/// Items on a belt, front first, at most three.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub enum Cell {
    Belt { load: [(Item, u32); 3], n: u8, low: u32, nap: u8 },
    Smelt { coal: u8, sand: u8, made: u8, progress: u32, turn: u8 },
    Still,
}

/// One external feed: the cell it fills, from the side or from behind, and
/// its exact rate num/den items per tick.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct Feed {
    pub port: Option<usize>,
    pub side: bool,
    pub item: Item,
    pub num: u64,
    pub den: u64,
}

#[derive(Clone, Debug)]
pub struct Machine {
    pub parts: Vec<Part>,
    pub feeds: Vec<Feed>,
}

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct State {
    pub cells: Vec<Cell>,
    pub order: Vec<usize>,
    pub levels: Vec<u64>,
    pub clock: u8,
    pub fault: bool,
}

#[derive(Clone, Debug, Default)]
pub struct Report {
    pub silicon: u64,
    pub fed: Vec<u64>,
    pub wrong: bool,
    pub impure: bool,
}

// ---- 32-bit float arithmetic in units of 2^-29 ----

fn nearest(s: u32, half: u32) -> u32 {
    let bit = half.wrapping_add(half);
    let tie = if s & bit == 0 { half.wrapping_sub(1) } else { half };
    s.wrapping_add(tie) & !(bit.wrapping_sub(1))
}

pub fn rounded(s: u32) -> u32 {
    if s < 16777216 {
        return s;
    }
    let mut n = 7;
    let mut half: u32 = 1;
    let mut fits = s < 33554432;
    loop {
        if n == 0 || fits {
            return nearest(s, half);
        }
        let nf = s < half.wrapping_mul(67108864);
        half = half.wrapping_add(half);
        fits = nf;
        n -= 1;
    }
}

fn lower(a: u32, b: u32) -> u32 {
    if b < a {
        b
    } else {
        a
    }
}
fn within(x: u32) -> u32 {
    lower(x, ONE)
}
fn above(a: u32, b: u32) -> u32 {
    if b < a {
        rounded(a.wrapping_sub(b))
    } else {
        0
    }
}

// ---- A tick in progress ----

struct Work<'a> {
    cells: &'a mut Vec<Cell>,
    done: Vec<usize>,
    todo: std::collections::VecDeque<usize>,
    sold: u64,
    wrong: bool,
    lost: bool,
}

fn asleep(c: &Cell) -> bool {
    matches!(c, Cell::Belt { nap: 60, .. })
}

fn open(low: u32, side: bool) -> bool {
    if side {
        SIDE_GAP < low
    } else {
        GAP <= low
    }
}

fn receive(c: &Cell, side: bool, item: Item) -> Option<Cell> {
    match c {
        Cell::Belt { load, n, low, .. } => {
            if !open(*low, side) || *n == 3 {
                return None;
            }
            let mut l = *load;
            l[*n as usize] = (item, if side { MIDDLE } else { 0 });
            Some(Cell::Belt { load: l, n: n + 1, low: *low, nap: 0 })
        }
        Cell::Smelt { coal, sand, made, progress, turn } => match item {
            Item::Coal if *coal < 10 => Some(Cell::Smelt { coal: coal + 1, sand: *sand, made: *made, progress: *progress, turn: *turn }),
            Item::Sand if *sand < 10 => Some(Cell::Smelt { coal: *coal, sand: sand + 1, made: *made, progress: *progress, turn: *turn }),
            _ => None,
        },
        Cell::Still => None,
    }
}

/// true: accepted (and stored).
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
        Exit::Into(i, side) => {
            let c = &w.cells[i];
            match receive(c, side, item) {
                None => false,
                Some(nc) => {
                    let woke = asleep(c);
                    w.cells[i] = nc;
                    if woke {
                        w.todo.push_back(i);
                    }
                    true
                }
            }
        }
    }
}

fn low_of(c: &Cell) -> u32 {
    match c {
        Cell::Belt { low, .. } => *low,
        _ => ONE,
    }
}

fn limit(aligned: bool, exit: Exit, cells: &[Cell]) -> u32 {
    if !aligned {
        return ONE;
    }
    let nl = match exit {
        Exit::Into(i, _) => low_of(&cells[i]),
        _ => ONE,
    };
    rounded(ONE.wrapping_sub(above(GAP, nl)))
}

fn lead(p: u32, speed: u32, limit: u32) -> u32 {
    within(lower(rounded(p.wrapping_add(speed)), limit))
}

fn follow(q: u32, ahead: u32, speed: u32, limit: u32) -> u32 {
    within(lower(rounded(q.wrapping_add(lower(above(above(ahead, GAP), q), speed))), limit))
}

fn leave(p: u32, exit: Exit, item: Item, w: &mut Work) -> bool {
    ONE <= p && offer(exit, item, w)
}

/// Belt update: the items after the front one already led.
fn roll(load: [(Item, u32); 3], n: u8, nap: u8, speed: u32, exit: Exit, limit: u32, w: &mut Work) -> Cell {
    if n == 0 {
        return Cell::Belt { load, n: 0, low: ONE, nap: if nap < 60 { nap + 1 } else { nap } };
    }
    // items in front-first order; the front one leads.
    let mut items: Vec<(Item, u32)> = load[..n as usize].to_vec();
    items[0].1 = lead(items[0].1, speed, limit);
    loop {
        let (a, p) = items[0];
        if leave(p, exit, a, w) {
            items.remove(0);
            if items.is_empty() {
                return Cell::Belt { load, n: 0, low: ONE, nap: 0 };
            }
            items[0].1 = lead(items[0].1, speed, limit);
            continue;
        }
        // nobody left this round: the rest follow
        for k in 1..items.len() {
            items[k].1 = follow(items[k].1, items[k - 1].1, speed, limit);
        }
        let mut l = load;
        let mut low = ONE;
        for (k, it) in items.iter().enumerate() {
            l[k] = *it;
            low = lower(low, it.1);
        }
        // Machine.bend: One -> low p; Two -> lower(p, q1); Three -> lower(lower(p,q1),r1)
        if items.len() == 1 {
            low = items[0].1;
        }
        for k in items.len()..3 {
            l[k] = load[k];
        }
        return Cell::Belt { load: canon(l, items.len() as u8), n: items.len() as u8, low, nap: 0 };
    }
}

/// Unused slots are zeroed so equal states compare equal.
fn canon(mut l: [(Item, u32); 3], n: u8) -> [(Item, u32); 3] {
    for k in n as usize..3 {
        l[k] = (Item::Coal, 0);
    }
    l
}

fn seek(outs: &[Exit], turn: u8, late: bool, w: &mut Work) -> Option<u8> {
    for (k, e) in outs.iter().enumerate() {
        let now = !((turn as usize <= k) ^ late);
        if now && offer(*e, Item::Silicon, w) {
            return Some(if k < 7 { k as u8 + 1 } else { 0 });
        }
    }
    None
}

fn unload(outs: &[Exit], turn: u8, w: &mut Work) -> Option<u8> {
    seek(outs, turn, true, w).or_else(|| seek(outs, turn, false, w))
}

fn update(part: &Part, c: Cell, fire: bool, w: &mut Work) -> Cell {
    match (part, c) {
        (Part::Track { speed, exit, aligned }, Cell::Belt { load, n, nap, .. }) => {
            let lim = limit(*aligned, *exit, w.cells);
            roll(load, n, nap, *speed, *exit, lim, w)
        }
        (Part::Oven { powered, gain, full, outs }, Cell::Smelt { coal, sand, made, progress, turn }) => {
            // cook
            let ready = *powered && made < 10;
            let (mut coal, mut sand, mut made, mut progress, mut turn) = (coal, sand, made, progress, turn);
            if ready && coal >= 1 && sand >= 2 {
                let p = rounded(progress.wrapping_add(*gain));
                if p < *full {
                    progress = within(p);
                } else {
                    coal -= 1;
                    sand -= 2;
                    progress = within(p.wrapping_sub(*full));
                    match unload(outs, turn, w) {
                        Some(t) => turn = t,
                        None => made += 1,
                    }
                }
            }
            // dump
            if fire && made >= 1 {
                match unload(outs, turn, w) {
                    Some(t) => {
                        made -= 1;
                        turn = t
                    }
                    None => {}
                }
            }
            Cell::Smelt { coal, sand, made, progress, turn }
        }
        (_, c) => c,
    }
}

impl Machine {
    pub fn fresh(&self, order: Vec<usize>) -> State {
        let cells = self
            .parts
            .iter()
            .map(|p| match p {
                Part::Track { .. } => Cell::Belt { load: [(Item::Coal, 0); 3], n: 0, low: ONE, nap: 0 },
                Part::Oven { .. } => Cell::Smelt { coal: 0, sand: 0, made: 0, progress: 0, turn: 0 },
                Part::Fixed => Cell::Still,
            })
            .collect();
        State { cells, order, levels: vec![0; self.feeds.len()], clock: 0, fault: false }
    }

    /// One tick, in place.
    pub fn tick(&self, s: &mut State) -> Report {
        s.clock = if s.clock >= 4 { 0 } else { s.clock + 1 };
        let fire = s.clock == 0;
        let order = std::mem::take(&mut s.order);
        let mut w = Work { cells: &mut s.cells, done: Vec::with_capacity(order.len()), todo: order.into(), sold: 0, wrong: false, lost: false };
        let mut fed = vec![0u64; self.feeds.len()];
        for (j, f) in self.feeds.iter().enumerate() {
            let mut level = s.levels[j] + f.num;
            if let Some(port) = f.port {
                for _ in 0..3 {
                    if f.den <= level && offer(Exit::Into(port, f.side), f.item, &mut w) {
                        level -= f.den;
                        fed[j] += 1;
                    }
                }
            }
            s.levels[j] = level.min(5 * f.den);
        }
        let mut fuel = 4 * self.parts.len();
        while let Some(i) = w.todo.pop_front() {
            if fuel == 0 {
                w.lost = true;
                w.todo.push_front(i);
                break;
            }
            fuel -= 1;
            let c = w.cells[i].clone();
            let nc = update(&self.parts[i], c, fire, &mut w);
            let gone = asleep(&nc);
            w.cells[i] = nc;
            if gone {
                // the last entry moves into the sleeper's place
                if let Some(last) = w.todo.pop_back() {
                    w.todo.push_front(last);
                }
            } else {
                w.done.push(i);
            }
        }
        let mut impure = false;
        for f in &self.feeds {
            if let Some(p) = f.port {
                if let Cell::Belt { load, n, .. } = &w.cells[p] {
                    if load[..*n as usize].iter().any(|(it, _)| *it != f.item) {
                        impure = true;
                    }
                }
            }
        }
        let mut order: Vec<usize> = w.done;
        order.extend(w.todo.iter());
        let (sold, wrong, lost) = (w.sold, w.wrong, w.lost);
        s.order = order;
        s.fault = s.fault || lost || wrong || impure;
        Report { silicon: if s.fault { 0 } else { sold }, fed, wrong, impure }
    }
}

// ---- From a layout to a machine ----

pub fn find(tiles: &[Tile], x: i32, y: i32) -> Option<usize> {
    tiles.iter().position(|t| {
        let s = size(t.block);
        t.x <= x && x < t.x + s && t.y <= y && y < t.y + s
    })
}

pub fn front(rot: Rot, x: i32, y: i32) -> (i32, i32) {
    match rot {
        0 => (x + 1, y),
        1 => (x, y + 1),
        2 => (x - 1, y),
        _ => (x, y - 1),
    }
}

/// How an item moving one way meets a belt facing another. Head-on is refused.
pub fn meet(k: usize, moving: Rot, facing: Rot) -> Exit {
    if moving == facing {
        Exit::Into(k, false)
    } else if (moving + 2) % 4 == facing {
        Exit::Wall
    } else {
        Exit::Into(k, true)
    }
}

fn track(speed: u32, rot: Rot, tiles: &[Tile], x: i32, y: i32) -> Part {
    let (fx, fy) = front(rot, x, y);
    match find(tiles, fx, fy) {
        None => Part::Track { speed, exit: Exit::Wall, aligned: false },
        Some(k) => match tiles[k].block {
            Block::Smelter => Part::Track { speed, exit: Exit::Into(k, false), aligned: false },
            Block::Node => Part::Track { speed, exit: Exit::Wall, aligned: false },
            _ => {
                let e = meet(k, rot, tiles[k].rot);
                Part::Track { speed, exit: e, aligned: matches!(e, Exit::Into(_, false)) }
            }
        },
    }
}

/// The direction from the smelter at x, y to a 1x1 block touching it.
pub fn touch(x: i32, y: i32, bx: i32, by: i32) -> Option<Rot> {
    let inside = |a: i32, from: i32| from <= a && a < from + 2;
    if bx == x + 2 && inside(by, y) {
        Some(0)
    } else if by == y + 2 && inside(bx, x) {
        Some(1)
    } else if bx + 1 == x && inside(by, y) {
        Some(2)
    } else if by + 1 == y && inside(bx, x) {
        Some(3)
    } else {
        None
    }
}

/// Belts that can take silicon from the smelter at x, y, in tile order.
pub fn outs(tiles: &[Tile], x: i32, y: i32) -> Vec<Exit> {
    let mut v = vec![];
    for (k, t) in tiles.iter().enumerate() {
        if t.block == Block::Smelter || t.block == Block::Node {
            continue;
        }
        if let Some(r) = touch(x, y, t.x, t.y) {
            let e = meet(k, r, t.rot);
            if e != Exit::Wall {
                v.push(e);
            }
        }
    }
    v
}

/// Machine.bend `in_range`: laserRange 6, from the node's centre to the smelter's edge.
pub fn in_range(nx: i32, ny: i32, sx: i32, sy: i32) -> bool {
    let reach = |n: i32, s: i32| -> i64 {
        let a = (2 * s - (1 + 2 * n)).max(0);
        let b = ((1 + 2 * n) - (4 + 2 * s)).max(0);
        (a + b) as i64
    };
    let (a, b) = (reach(nx, sx), reach(ny, sy));
    a * a + b * b < 144
}

/// Node to node: the game's PowerNode.overlaps for two 1x1 nodes is a
/// distance test between centres, at most laserRange (6 tiles).
pub fn nodes_in_range(ax: i32, ay: i32, bx: i32, by: i32) -> bool {
    let (dx, dy) = ((ax - bx) as i64, (ay - by) as i64);
    dx * dx + dy * dy <= 36
}

/// Exactly Machine.bend's power: the first node, its links applied in order
/// and toggling, at most ten minus the grid's.
pub fn legacy_power(tiles: &[Tile]) -> Vec<bool> {
    let node = tiles.iter().find(|t| t.block == Block::Node);
    let mut powered = vec![false; tiles.len()];
    let Some(n) = node else { return powered };
    let mut hubs: Vec<(i32, i32)> = vec![];
    for &(x, y) in &n.links {
        if let Some(pos) = hubs.iter().position(|&h| h == (x, y)) {
            hubs.remove(pos);
        } else if let Some(k) = find(tiles, x, y) {
            let t = &tiles[k];
            if t.block == Block::Smelter && in_range(n.x, n.y, t.x, t.y) && hubs.len() < 10 && !hubs.contains(&(t.x, t.y)) {
                hubs.insert(0, (t.x, t.y));
            }
        }
    }
    if hubs.len() >= 10 {
        return powered;
    }
    for (k, t) in tiles.iter().enumerate() {
        if t.block == Block::Smelter {
            powered[k] = touch(t.x, t.y, n.x, n.y).is_some() || hubs.contains(&(t.x, t.y));
        }
    }
    powered
}

/// Update order: tiles but nodes, then the extra parts.
pub fn base_order(tiles: &[Tile], extra: usize) -> Vec<usize> {
    let mut o: Vec<usize> = (0..tiles.len()).filter(|&k| tiles[k].block != Block::Node).collect();
    o.extend(tiles.len()..tiles.len() + extra);
    o
}

pub fn bbox(tiles: &[Tile]) -> (i32, i32, i32, i32) {
    let (mut l, mut b, mut r, mut t) = (i32::MAX, i32::MAX, i32::MIN, i32::MIN);
    for x in tiles {
        let s = size(x.block);
        l = l.min(x.x);
        b = b.min(x.y);
        r = r.max(x.x + s - 1);
        t = t.max(x.y + s - 1);
    }
    (l, b, r, t)
}

pub fn speed_of(b: Block) -> u32 {
    if b == Block::Titanium {
        TITANIUM
    } else {
        CONVEYOR
    }
}

fn oven(t: Timing, on: bool, outs: Vec<Exit>) -> Part {
    match t {
        Timing::Float => Part::Oven { powered: on, gain: 13421773, full: ONE, outs },
        Timing::Nominal => Part::Oven { powered: on, gain: 1, full: 40, outs },
    }
}

/// Machine.bend's compile: coal and sand rates per tick (num/den), the
/// legacy ports. Returns the machine and its initial state.
pub fn compile_legacy(tiles: &[Tile], timing: Timing, coal: (u64, u64), sand: (u64, u64)) -> (Machine, State) {
    let (l, b, r, _) = bbox(tiles);
    let power = legacy_power(tiles);
    let is_belt = |t: &Tile| t.block == Block::Conveyor || t.block == Block::Titanium;
    let mut parts = vec![];
    for (k, t) in tiles.iter().enumerate() {
        parts.push(match t.block {
            Block::Smelter => oven(timing, power[k], outs(tiles, t.x, t.y)),
            Block::Node => Part::Fixed,
            _ => {
                if t.rot == 0 && t.x == r && t.y == b {
                    Part::Track { speed: speed_of(t.block), exit: Exit::Sink, aligned: false }
                } else {
                    track(speed_of(t.block), t.rot, tiles, t.x, t.y)
                }
            }
        });
    }
    let n = tiles.len();
    parts.push(Part::Track { speed: CONVEYOR, exit: Exit::Wall, aligned: false });
    parts.push(Part::Track { speed: CONVEYOR, exit: Exit::Wall, aligned: false });
    parts.push(Part::Fixed);
    let port = |x: i32, y: i32| find(tiles, x, y).filter(|&k| is_belt(&tiles[k]) && tiles[k].rot == 0);
    let feeds = vec![
        Feed { port: port(l, b), side: false, item: Item::Coal, num: coal.0, den: coal.1 },
        Feed { port: port(l, b + 1), side: false, item: Item::Sand, num: sand.0, den: sand.1 },
    ];
    let trial = tiles.iter().filter(|t| t.block == Block::Node).count() == 1
        && tiles.iter().any(|t| t.block == Block::Smelter)
        && l < r
        && port(l, b).is_some()
        && port(l, b + 1).is_some()
        && port(r, b).is_some();
    let m = Machine { parts, feeds };
    let mut s = m.fresh(base_order(tiles, 3));
    let _ = n;
    s.fault = !trial;
    (m, s)
}

/// One inlet under THE PORT RULES.
#[derive(Clone, Debug, PartialEq, Eq, Hash)]
pub struct Inlet {
    pub tile: usize,
    pub side: bool,
    pub item: Item,
    pub num: u64,
    pub den: u64,
}

/// Builds the machine under THE PORT RULES. inlets name belt tiles; outlets
/// name belt tiles that point out of the box (their exit becomes the sink).
/// Power: every smelter that a node touches or that is in laser range of a
/// node (all nodes in one linked group) counts as powered; `power_ok`
/// checks the link budget separately. The trial's extra buildings are one
/// feeder belt per inlet and one counter per outlet, after the tiles.
pub fn compile_ports(tiles: &[Tile], timing: Timing, inlets: &[Inlet], outlets: &[usize], powered: &[bool]) -> (Machine, State) {
    let mut parts = vec![];
    for (k, t) in tiles.iter().enumerate() {
        parts.push(match t.block {
            Block::Smelter => oven(timing, powered[k], outs(tiles, t.x, t.y)),
            Block::Node => Part::Fixed,
            _ => {
                if outlets.contains(&k) {
                    Part::Track { speed: speed_of(t.block), exit: Exit::Sink, aligned: false }
                } else {
                    track(speed_of(t.block), t.rot, tiles, t.x, t.y)
                }
            }
        });
    }
    for _ in inlets {
        parts.push(Part::Track { speed: CONVEYOR, exit: Exit::Wall, aligned: false });
    }
    for _ in outlets {
        parts.push(Part::Fixed);
    }
    let feeds = inlets
        .iter()
        .map(|i| Feed { port: Some(i.tile), side: i.side, item: i.item, num: i.num, den: i.den })
        .collect();
    let m = Machine { parts, feeds };
    let s = m.fresh(base_order(tiles, inlets.len() + outlets.len()));
    (m, s)
}

/// Parses the rows notation of tests/model-traces.mjs (top row first):
/// > ^ < v conveyors, r u l D titanium, S a smelter's lower left, s its
/// other tiles, N a node. Tiles are listed bottom row first, west to east.
pub fn parse(rows: &[&str]) -> Vec<Tile> {
    let h = rows.len();
    let mut tiles = vec![];
    for y in 0..h {
        for (x, c) in rows[h - 1 - y].chars().enumerate() {
            let (x, y) = (x as i32, y as i32);
            if let Some(r) = ">^<v".find(c) {
                tiles.push(Tile { block: Block::Conveyor, x, y, rot: r as u8, links: vec![] });
            } else if let Some(r) = "rulD".find(c) {
                tiles.push(Tile { block: Block::Titanium, x, y, rot: r as u8, links: vec![] });
            } else if c == 'S' {
                tiles.push(Tile { block: Block::Smelter, x, y, rot: 0, links: vec![] });
            } else if c == 'N' {
                tiles.push(Tile { block: Block::Node, x, y, rot: 0, links: vec![] });
            }
        }
    }
    tiles
}

/// The shuffle of tests/model-traces.mjs `print` for `order: n`.
pub fn shuffle(tiles: &mut [Tile], order: u32) {
    if order == 0 {
        return;
    }
    let mut seed: u32 = order;
    for i in (1..tiles.len()).rev() {
        seed = seed.wrapping_mul(1103515245).wrapping_add(12345);
        let j = ((seed >> 8) as usize) % (i + 1);
        tiles.swap(i, j);
    }
}

/// Renders a layout in the rows notation.
pub fn render(tiles: &[Tile]) -> Vec<String> {
    let (l, b, r, t) = bbox(tiles);
    let (w, h) = ((r - l + 1) as usize, (t - b + 1) as usize);
    let mut g = vec![vec!['.'; w]; h];
    for x in tiles {
        let (cx, cy) = ((x.x - l) as usize, (x.y - b) as usize);
        match x.block {
            Block::Smelter => {
                for dx in 0..2 {
                    for dy in 0..2 {
                        g[cy + dy][cx + dx] = 's';
                    }
                }
                g[cy][cx] = 'S';
            }
            Block::Node => g[cy][cx] = 'N',
            Block::Conveyor => g[cy][cx] = ">^<v".chars().nth(x.rot as usize).unwrap(),
            Block::Titanium => g[cy][cx] = "rulD".chars().nth(x.rot as usize).unwrap(),
        }
    }
    g.iter().rev().map(|r| r.iter().collect()).collect()
}
