//! A print under THE PORT RULES: tiles, inlets, outlets.
use crate::cycle::{decide, Verdict};
use crate::model::*;

#[derive(Clone, Debug)]
pub struct Design {
    pub tiles: Vec<Tile>,
    pub inlets: Vec<Inlet>,
    pub outlets: Vec<usize>,
}

/// Rates per tick for 1.5/s coal and 3/s sand per smelter, in units of 1/120.
pub const DEN: u64 = 120;
pub const COAL_PER_SMELTER: u64 = 3; // 3/120 per tick = 1.5/s
pub const SAND_PER_SMELTER: u64 = 6;

/// Which edges of the tight box a tile lies on, as directions (0 E, 1 N, 2 W, 3 S).
pub fn edges(tiles: &[Tile], x: i32, y: i32) -> Vec<Rot> {
    let (l, b, r, t) = bbox(tiles);
    let mut v = vec![];
    if x == r {
        v.push(0)
    }
    if y == t {
        v.push(1)
    }
    if x == l {
        v.push(2)
    }
    if y == b {
        v.push(3)
    }
    v
}

/// P2: how an inlet belt can be fed from outside: None if it can't, else
/// Some(side). Behind is preferred when both are possible.
pub fn feed_side(tiles: &[Tile], k: usize) -> Option<bool> {
    let t = &tiles[k];
    if t.block != Block::Conveyor && t.block != Block::Titanium {
        return None;
    }
    let e = edges(tiles, t.x, t.y);
    // the feeder stands beyond edge d and pushes in direction d+2
    let mut best = None;
    for d in e {
        if d == t.rot {
            continue; // the belt's front
        }
        if (d + 2) % 4 == t.rot {
            return Some(false);
        }
        best = Some(true);
    }
    best
}

/// P2: an outlet points out of the box.
pub fn points_out(tiles: &[Tile], k: usize) -> bool {
    let t = &tiles[k];
    (t.block == Block::Conveyor || t.block == Block::Titanium) && edges(tiles, t.x, t.y).contains(&t.rot)
}

/// P5 as checked here: every smelter is touched by a node or within laser
/// range of one; nodes form one group by range; links fit in ten per node
/// counting the grid's (smelters are assigned greedily to nodes).
pub fn power(tiles: &[Tile]) -> Option<Vec<bool>> {
    let nodes: Vec<&Tile> = tiles.iter().filter(|t| t.block == Block::Node).collect();
    if nodes.is_empty() {
        return None;
    }
    // nodes connected by range (each link uses a slot on both ends)
    let n = nodes.len();
    let mut seen = vec![false; n];
    let mut stack = vec![0];
    seen[0] = true;
    let mut slots = vec![10i32; n];
    slots[0] -= 1; // the grid
    while let Some(a) = stack.pop() {
        for b in 0..n {
            if !seen[b] && nodes_in_range(nodes[a].x, nodes[a].y, nodes[b].x, nodes[b].y) {
                seen[b] = true;
                slots[a] -= 1;
                slots[b] -= 1;
                stack.push(b);
            }
        }
    }
    if seen.iter().any(|s| !s) {
        return None;
    }
    let mut powered = vec![false; tiles.len()];
    for (k, t) in tiles.iter().enumerate() {
        if t.block != Block::Smelter {
            continue;
        }
        if nodes.iter().any(|nd| touch(t.x, t.y, nd.x, nd.y).is_some()) {
            powered[k] = true;
            continue;
        }
        let j = (0..n).find(|&j| slots[j] > 0 && in_range(nodes[j].x, nodes[j].y, t.x, t.y))?;
        slots[j] -= 1;
        powered[k] = true;
    }
    if slots.iter().any(|s| *s < 0) {
        return None;
    }
    Some(powered)
}

impl Design {
    /// Inlets as (x, y, item, rate in 1/120 per tick); outlets as (x, y).
    pub fn new(tiles: Vec<Tile>, inlets: &[(i32, i32, Item, u64)], outlets: &[(i32, i32)]) -> Design {
        let at = |x, y| find(&tiles, x, y).expect("no tile there");
        let ins = inlets
            .iter()
            .map(|&(x, y, item, num)| {
                let k = at(x, y);
                let side = feed_side(&tiles, k).unwrap_or_else(|| panic!("({x},{y}) can't be an inlet"));
                Inlet { tile: k, side, item, num, den: DEN }
            })
            .collect();
        let outs = outlets
            .iter()
            .map(|&(x, y)| {
                let k = at(x, y);
                assert!(points_out(&tiles, k), "({x},{y}) doesn't point out");
                k
            })
            .collect();
        Design { tiles, inlets: ins, outlets: outs }
    }

    /// Inlets as (x, y, item, num, den) per tick.
    pub fn with_rates(tiles: Vec<Tile>, inlets: &[(i32, i32, Item, u64, u64)], outlets: &[(i32, i32)]) -> Design {
        let mut d = Design::new(tiles, &inlets.iter().map(|&(x, y, i, n, _)| (x, y, i, n)).collect::<Vec<_>>(), outlets);
        for (i, &(_, _, _, _, den)) in d.inlets.iter_mut().zip(inlets) {
            i.den = den;
        }
        d
    }

    pub fn smelters(&self) -> usize {
        self.tiles.iter().filter(|t| t.block == Block::Smelter).count()
    }

    pub fn cost(&self) -> u32 {
        self.tiles.iter().map(|t| cost(t.block)).sum()
    }

    pub fn area(&self) -> i32 {
        let (l, b, r, t) = bbox(&self.tiles);
        (r - l + 1) * (t - b + 1)
    }

    /// Reorders the tiles by a permutation (tile indices in inlets/outlets follow).
    pub fn permuted(&self, perm: &[usize]) -> Design {
        let tiles: Vec<Tile> = perm.iter().map(|&i| self.tiles[i].clone()).collect();
        let pos = |old: usize| perm.iter().position(|&p| p == old).unwrap();
        Design {
            tiles,
            inlets: self.inlets.iter().map(|i| Inlet { tile: pos(i.tile), ..i.clone() }).collect(),
            outlets: self.outlets.iter().map(|&o| pos(o)).collect(),
        }
    }

    pub fn machine(&self, timing: Timing) -> Option<(Machine, State)> {
        let p = power(&self.tiles)?;
        Some(compile_ports(&self.tiles, timing, &self.inlets, &self.outlets, &p))
    }

    /// Nominal timing, decided by the repeat of the full state.
    pub fn decide(&self, limit: u64) -> Option<Verdict> {
        let (m, s) = self.machine(Timing::Nominal)?;
        decide(&m, &s, limit)
    }

    /// P3 totals per item equal the request for k smelters.
    pub fn rates_ok(&self, k: u64) -> bool {
        let sum = |it| self.inlets.iter().filter(|i| i.item == it).map(|i| i.num).sum::<u64>();
        sum(Item::Coal) == k * COAL_PER_SMELTER && sum(Item::Sand) == k * SAND_PER_SMELTER
    }
}
