// From a list of tiles to a Machine, under the current single-port rules (to
// replay the recorded traces) or the new multi-port rules.
use crate::sim::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash, PartialOrd, Ord)]
pub enum Block {
    Smelter,
    Conveyor,
    Titanium,
    Node,
}

impl Block {
    pub fn size(self) -> i32 {
        if self == Block::Smelter { 2 } else { 1 }
    }
    pub fn cost(self) -> u32 {
        match self {
            Block::Smelter => 55,
            Block::Conveyor => 1,
            Block::Titanium => 3,
            Block::Node => 8,
        }
    }
    pub fn is_belt(self) -> bool {
        matches!(self, Block::Conveyor | Block::Titanium)
    }
    pub fn name(self) -> &'static str {
        match self {
            Block::Smelter => "silicon-smelter",
            Block::Conveyor => "conveyor",
            Block::Titanium => "titanium-conveyor",
            Block::Node => "power-node",
        }
    }
}

#[derive(Clone, Debug)]
pub struct Tile {
    pub block: Block,
    pub x: i32,
    pub y: i32,
    pub rot: u8, // 0 E, 1 N, 2 W, 3 S
    pub links: Vec<(i32, i32)>,
}

pub const DX: [i32; 4] = [1, 0, -1, 0];
pub const DY: [i32; 4] = [0, 1, 0, -1];

pub fn find(tiles: &[Tile], x: i32, y: i32) -> Option<usize> {
    tiles.iter().position(|t| x >= t.x && x < t.x + t.block.size() && y >= t.y && y < t.y + t.block.size())
}

fn meet(k: usize, moving: u8, facing: u8) -> Exit {
    if moving == facing {
        Exit::Into(k as u16, false)
    } else if (moving + 2) % 4 == facing {
        Exit::Wall
    } else {
        Exit::Into(k as u16, true)
    }
}

// Direction from the smelter at x, y to the 1x1 tile at bx, by, if they touch.
pub fn touch(x: i32, y: i32, bx: i32, by: i32) -> Option<u8> {
    let iny = by >= y && by < y + 2;
    let inx = bx >= x && bx < x + 2;
    if bx == x + 2 && iny {
        Some(0)
    } else if by == y + 2 && inx {
        Some(1)
    } else if bx == x - 1 && iny {
        Some(2)
    } else if by == y - 1 && inx {
        Some(3)
    } else {
        None
    }
}

pub fn outs(tiles: &[Tile], x: i32, y: i32) -> Vec<Exit> {
    let mut v = vec![];
    for (k, t) in tiles.iter().enumerate() {
        if t.block.is_belt() {
            if let Some(d) = touch(x, y, t.x, t.y) {
                let e = meet(k, d, t.rot);
                if e != Exit::Wall {
                    v.push(e);
                }
            }
        }
    }
    v
}

pub fn track(tiles: &[Tile], k: usize, sink_outside: Option<(i32, i32, i32, i32)>) -> Part {
    let t = &tiles[k];
    let speed = if t.block == Block::Titanium { FAST } else { SLOW };
    let (fx, fy) = (t.x + DX[t.rot as usize], t.y + DY[t.rot as usize]);
    if let Some((l, b, r, tp)) = sink_outside {
        if fx < l || fx > r || fy < b || fy > tp {
            return Part::Track { speed, exit: Exit::Sink, aligned: false };
        }
    }
    match find(tiles, fx, fy) {
        None => Part::Track { speed, exit: Exit::Wall, aligned: false },
        Some(j) => match tiles[j].block {
            Block::Smelter => Part::Track { speed, exit: Exit::Into(j as u16, false), aligned: false },
            Block::Node => Part::Track { speed, exit: Exit::Wall, aligned: false },
            _ => {
                let e = meet(j, t.rot, tiles[j].rot);
                Part::Track { speed, exit: e, aligned: matches!(e, Exit::Into(_, false)) }
            }
        },
    }
}

pub fn bbox(tiles: &[Tile]) -> (i32, i32, i32, i32) {
    let l = tiles.iter().map(|t| t.x).min().unwrap();
    let b = tiles.iter().map(|t| t.y).min().unwrap();
    let r = tiles.iter().map(|t| t.x + t.block.size() - 1).max().unwrap();
    let tp = tiles.iter().map(|t| t.y + t.block.size() - 1).max().unwrap();
    (l, b, r, tp)
}

// Range test of the model: from a node's centre to the target's edge, < 6 tiles.
pub fn in_range(nx: i32, ny: i32, tx: i32, ty: i32, size: i32) -> bool {
    let reach = |n: i32, s: i32| -> i32 { (2 * s - (2 * n + 1)).max(0) + ((2 * n + 1) - (2 * s + 2 * size)).max(0) };
    let a = reach(nx, tx);
    let b = reach(ny, ty);
    a * a + b * b < 144
}

pub enum Timing {
    Float,
    Nominal,
}

fn oven(t: &Timing, on: bool, outs: Vec<Exit>) -> Part {
    match t {
        Timing::Float => Part::Oven { powered: on, gain: 13421773, full: ONE, outs },
        Timing::Nominal => Part::Oven { powered: on, gain: 1, full: 40, outs },
    }
}

fn order(tiles: &[Tile], extra: usize) -> Vec<u16> {
    let mut o: Vec<u16> = (0..tiles.len()).filter(|&i| tiles[i].block != Block::Node).map(|i| i as u16).collect();
    for e in 0..extra {
        o.push((tiles.len() + e) as u16);
    }
    o
}

// ---- The current model's rules (one node, ports at fixed places) ----
pub fn old_machine(tiles: &[Tile], timing: Timing) -> (Machine, State) {
    let (l, b, r, _) = bbox(tiles);
    let mut hubs: Vec<(i32, i32)> = vec![];
    let node = tiles.iter().find(|t| t.block == Block::Node);
    let mut power: Option<(i32, i32)> = None;
    if let Some(n) = node {
        for &(x, y) in &n.links {
            if let Some(p) = hubs.iter().position(|h| *h == (x, y)) {
                hubs.remove(p);
            } else if let Some(j) = find(tiles, x, y) {
                let s = &tiles[j];
                if s.block == Block::Smelter && in_range(n.x, n.y, s.x, s.y, 2) && hubs.len() < 10 && !hubs.contains(&(s.x, s.y)) {
                    hubs.insert(0, (s.x, s.y));
                }
            }
        }
        if hubs.len() < 10 {
            power = Some((n.x, n.y));
        }
    }
    let mut parts = vec![];
    for (k, t) in tiles.iter().enumerate() {
        parts.push(match t.block {
            Block::Smelter => {
                let on = match power {
                    None => false,
                    Some((nx, ny)) => touch(t.x, t.y, nx, ny).is_some() || hubs.contains(&(t.x, t.y)),
                };
                oven(&timing, on, outs(tiles, t.x, t.y))
            }
            Block::Node => Part::Fixed,
            _ => {
                if t.rot == 0 && t.x == r && t.y == b {
                    Part::Track { speed: if t.block == Block::Titanium { FAST } else { SLOW }, exit: Exit::Sink, aligned: false }
                } else {
                    track(tiles, k, None)
                }
            }
        });
    }
    parts.push(Part::Track { speed: SLOW, exit: Exit::Wall, aligned: false });
    parts.push(Part::Track { speed: SLOW, exit: Exit::Wall, aligned: false });
    parts.push(Part::Fixed);
    let port = |x: i32, y: i32| -> Option<usize> {
        find(tiles, x, y).filter(|&j| tiles[j].block.is_belt() && tiles[j].rot == 0)
    };
    let cp = port(l, b);
    let sp = port(l, b + 1);
    let feeds = vec![
        Feed { port: cp, num: 3, den: 120, item: Item::Coal, side: false },
        Feed { port: sp, num: 3, den: 60, item: Item::Sand, side: false },
    ];
    let nodes = tiles.iter().filter(|t| t.block == Block::Node).count();
    let smelters = tiles.iter().filter(|t| t.block == Block::Smelter).count();
    let ok = nodes == 1 && smelters > 0 && l < r && cp.is_some() && sp.is_some() && port(r, b).is_some();
    let m = Machine { parts, feeds };
    let st = fresh(&m, order(tiles, 3), !ok);
    (m, st)
}

// ---- The new rules ----
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Inlet {
    pub tile: usize,
    pub item: Item,
    pub side: bool, // fed across a side, not from behind
}

// powered[k] for each tile index of a smelter.
pub fn new_machine(tiles: &[Tile], inlets: &[Inlet], powered: &[bool], timing: Timing) -> (Machine, State) {
    let bx = bbox(tiles);
    let mut parts = vec![];
    for (k, t) in tiles.iter().enumerate() {
        parts.push(match t.block {
            Block::Smelter => oven(&timing, powered[k], outs(tiles, t.x, t.y)),
            Block::Node => Part::Fixed,
            _ => track(tiles, k, Some(bx)),
        });
    }
    parts.push(Part::Track { speed: SLOW, exit: Exit::Wall, aligned: false });
    parts.push(Part::Track { speed: SLOW, exit: Exit::Wall, aligned: false });
    parts.push(Part::Fixed);
    let mut feeds = vec![];
    for it in [Item::Coal, Item::Sand] {
        for i in inlets.iter().filter(|i| i.item == it) {
            // One smelter's worth: coal 1.5/s, sand 3/s, per tick (/60).
            let (num, den) = if it == Item::Coal { (3, 120) } else { (3, 60) };
            feeds.push(Feed { port: Some(i.tile), num, den, item: it, side: i.side });
        }
    }
    let m = Machine { parts, feeds };
    let st = fresh(&m, order(tiles, 3), false);
    (m, st)
}

