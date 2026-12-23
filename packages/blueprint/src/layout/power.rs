//! Power placement (gen/blueprint.js layout ~2988–2994 and ~3292–3451): Serpulo power nodes
//! (laser links) or Erekir beam nodes.

use std::cmp::Reverse;
use std::collections::{BinaryHeap, HashMap, HashSet};

use indexmap::IndexMap;

use crate::consts::{DIRS, L, MAX_LINKS, PHASE, R, RANGE, U};
use crate::js;
use crate::types::{Cell, Config};

use super::ctx::{hi, lo, Ctx, K, T};

/// A placed power node (`{ x, y }`; the Erekir root beam node also has its `feed` cell).
#[derive(Clone, Debug)]
pub struct Node {
    pub x: i32,
    pub y: i32,
    pub feed: Option<K>,
}

/// `reach(n, b)`: a node laser at `n` overlaps building `b` (`{x, y, sz}`).
fn reach(nx: i32, ny: i32, bx: i32, by: i32, bsz: i32) -> bool {
    let o = (bsz as f64 - 1.0) / 2.0 - js::floor_div(bsz - 1, 2) as f64;
    let h = bsz as f64 / 2.0;
    let dx = js::max2(0.0, (nx as f64 - (bx as f64 + o)).abs() - h);
    let dy = js::max2(0.0, (ny as f64 - (by as f64 + o)).abs() - h);
    dx * dx + dy * dy <= (RANGE * RANGE) as f64
}

fn dist(ax: i32, ay: i32, bx: i32, by: i32) -> f64 {
    js::hypot2((ax - bx) as f64, (ay - by) as f64)
}

struct PNode {
    x: i32,
    y: i32,
    links: Vec<K>,
}

/// An Erekir ray target: a placed tile or a candidate beam node cell.
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
enum Ray {
    Tile(T),
    Cand(i32, i32),
}

impl Ctx<'_> {
    pub(super) fn place_power(&mut self, compacted: bool) -> Result<Vec<Node>, String> {
        if !self.consumers.is_empty() && !self.erekir {
            return self.serpulo_power(compacted);
        }
        if !self.consumers.is_empty() && self.erekir {
            return self.erekir_power();
        }
        Ok(vec![])
    }

    fn serpulo_power(&mut self, compacted: bool) -> Result<Vec<Node>, String> {
        let a = self.a;
        let phase = self.phase;
        let w = self.w;
        let mut nodes: Vec<PNode> = Vec::new();
        let mut free: IndexMap<K, ()> = IndexMap::new();
        let preferred: HashSet<i32> = if compacted {
            HashSet::new()
        } else {
            self.lines.iter().flat_map(|l| [l.bus_y - 1, l.bus_y + 1]).collect()
        };
        let extra: Vec<T> = if !a.fed.tail.is_empty() {
            self.tiles
                .values()
                .copied()
                .filter(|&t| self.ts[t].block == PHASE)
                .collect()
        } else {
            vec![]
        };
        let left = extra
            .iter()
            .map(|&t| self.ts[t].x - 1)
            .fold(if phase { -2 } else { -1 }, i32::min);
        let right = extra
            .iter()
            .map(|&t| self.ts[t].x + 1)
            .fold(w + if phase { 1 } else { 0 }, i32::max);
        let top = self
            .lines
            .iter()
            .map(|l| l.top_y)
            .chain(extra.iter().map(|&t| self.ts[t].y + 1))
            .max()
            .unwrap();
        let (min_x, max_x, min_y, max_y) = self.extent();
        let wide = !self.boosters.is_empty() || self.lane_box || compacted;
        let px0 = if wide {
            (if compacted { min_x - 1 } else { left }).min(min_x - 1)
        } else {
            left
        };
        let px1 = if wide {
            (if compacted { max_x + 1 } else { right }).max(max_x + 1)
        } else {
            right
        };
        let py0 = if wide {
            (if compacted { min_y - 1 } else { 0 }).min(min_y - 1)
        } else {
            0
        };
        let py1 = if wide {
            (if compacted { max_y + 1 } else { top }).max(max_y + 1)
        } else {
            top
        };
        for y in py0..=py1 {
            for x in px0..=px1 {
                if (a.split_raw || a.fold != 0) && (x < min_x || x > max_x || y < min_y || y > max_y) {
                    continue;
                }
                if !self.is_occ(x, y) && !self.is_res(x, y) {
                    free.insert((x, y), ());
                }
            }
        }
        let (mut bx0, mut bx1, mut by0, mut by1) = (min_x, max_x, min_y, max_y);
        let consumers: Vec<(i32, i32, i32, T)> = self
            .consumers
            .iter()
            .map(|&c| {
                let b = &self.bodies[c];
                (b.x, b.y, b.sz, b.t)
            })
            .collect();
        let cap = MAX_LINKS as i32 - 3;
        for (i, &(cx, cy, csz, ct)) in consumers.iter().enumerate() {
            let mut nd: Option<usize> = None;
            let mut min = f64::INFINITY;
            for (ni, n) in nodes.iter().enumerate() {
                if (n.links.len() as i32) < cap && reach(n.x, n.y, cx, cy, csz) {
                    let s = dist(n.x, n.y, cx, cy);
                    if s < min {
                        min = s;
                        nd = Some(ni);
                    }
                }
            }
            if nd.is_none() {
                let remaining = &consumers[i..];
                let mut win: Option<K> = None;
                let mut min = f64::INFINITY;
                for &(x, y) in free.keys() {
                    if !reach(x, y, cx, cy, csz) {
                        continue;
                    }
                    let mut cover = 0;
                    for &(rx, ry, rsz, _) in remaining {
                        if reach(x, y, rx, ry, rsz) {
                            cover += 1;
                            if cover == cap {
                                break;
                            }
                        }
                    }
                    let outside = x < min_x || x > max_x || y < min_y || y > max_y;
                    let added = if compacted {
                        (bx1.max(x) - bx0.min(x) + 1) * (by1.max(y) - by0.min(y) + 1)
                            - (bx1 - bx0 + 1) * (by1 - by0 + 1)
                    } else {
                        0
                    };
                    let score = -16.0 * cover as f64
                        + dist(x, y, cx, cy)
                        + if outside {
                            if compacted {
                                24.0 + added as f64 * 2.0
                            } else {
                                4.0
                            }
                        } else {
                            0.0
                        }
                        + if preferred.contains(&y) && x >= 0 && x < w {
                            0.0
                        } else {
                            2.0
                        };
                    if score < min {
                        min = score;
                        win = Some((x, y));
                    }
                }
                if a.optimize_grid && win.is_none() {
                    let mut min_fb = f64::INFINITY;
                    for (ni, n) in nodes.iter().enumerate() {
                        let lim = MAX_LINKS as i32 - if a.banked_lanes && ni == 0 { 2 } else { 1 };
                        if (n.links.len() as i32) < lim && reach(n.x, n.y, cx, cy, csz) {
                            let s = dist(n.x, n.y, cx, cy);
                            if s < min_fb {
                                min_fb = s;
                                nd = Some(ni);
                            }
                        }
                    }
                }
                if nd.is_none() {
                    let Some((px, py)) = win else {
                        return Err(format!("a power node cannot reach {}", self.ts[ct].block));
                    };
                    bx0 = bx0.min(px);
                    bx1 = bx1.max(px);
                    by0 = by0.min(py);
                    by1 = by1.max(py);
                    free.shift_remove(&(px, py));
                    nodes.push(PNode {
                        x: px,
                        y: py,
                        links: vec![],
                    });
                    nd = Some(nodes.len() - 1);
                }
            }
            nodes[nd.unwrap()].links.push((cx, cy));
        }
        // Join into one grid (nearest-component first, preferring interior relays).
        let n0 = nodes.len();
        let mut connected: Vec<usize> = vec![0];
        let mut in_grid = vec![false; n0];
        in_grid[0] = true;
        let lim_of = |n: usize| MAX_LINKS as i32 - if a.banked_lanes && n == 0 { 1 } else { 0 };
        for next in 1..n0 {
            // Legacy layouts connect one node at a time, in insertion
            // order. Factory search may start from any unconnected node.
            let roots = if a.optimize_grid { 0..n0 } else { next..next + 1 };
            let mut best_direct: Option<(usize, usize, f64)> = None;
            for nd in roots.clone() {
                if in_grid[nd] || (nodes[nd].links.len() as i32) >= lim_of(nd) {
                    continue;
                }
                for &n in &connected {
                    if (nodes[n].links.len() as i32) < lim_of(n)
                        && reach(nodes[n].x, nodes[n].y, nodes[nd].x, nodes[nd].y, 1)
                    {
                        let s = dist(nodes[n].x, nodes[n].y, nodes[nd].x, nodes[nd].y);
                        if best_direct.is_none_or(|b| s < b.2) {
                            best_direct = Some((nd, n, s));
                        }
                    }
                }
            }
            if let Some((nd, other, _)) = best_direct {
                let (ox, oy) = (nodes[other].x, nodes[other].y);
                let (dx, dy) = (nodes[nd].x, nodes[nd].y);
                nodes[other].links.push((dx, dy));
                nodes[nd].links.push((ox, oy));
                in_grid[nd] = true;
                connected.push(nd);
                continue;
            }
            // path: (x, y, prev, root_nd)
            let mut path: Vec<(i32, i32, Option<usize>, usize)> = Vec::new();
            let mut heap: BinaryHeap<(Reverse<i32>, usize)> = BinaryHeap::new();
            let mut best_cost: HashMap<K, i32> = HashMap::new();
            // Unit costs and FIFO ties reproduce breadth-first traversal
            // for standalone layouts. Prefer interior paths in factories.
            let priority = |i: usize| if a.optimize_grid { i } else { usize::MAX - i };
            for nd in roots {
                if !in_grid[nd] && (nodes[nd].links.len() as i32) < lim_of(nd) {
                    let idx = path.len();
                    path.push((nodes[nd].x, nodes[nd].y, None, nd));
                    heap.push((Reverse(0), priority(idx)));
                }
            }
            let mut joined = false;
            while let Some((Reverse(cost), key)) = heap.pop() {
                let i = priority(key);
                let (px, py, prev, root_nd) = path[i];
                if prev.is_some() && best_cost.get(&(px, py)).is_some_and(|&c| cost > c) {
                    continue;
                }
                if prev.is_some() {
                    let mut other: Option<usize> = None;
                    let mut min = f64::INFINITY;
                    for &n in &connected {
                        if (nodes[n].links.len() as i32) < lim_of(n) && reach(nodes[n].x, nodes[n].y, px, py, 1) {
                            let s = dist(nodes[n].x, nodes[n].y, px, py);
                            if s < min {
                                min = s;
                                other = Some(n);
                            }
                        }
                    }
                    if let Some(mut other) = other {
                        let mut r = i;
                        while let Some(prev_idx) = path[r].2 {
                            let (rx, ry, _, _) = path[r];
                            bx0 = bx0.min(rx);
                            bx1 = bx1.max(rx);
                            by0 = by0.min(ry);
                            by1 = by1.max(ry);
                            free.shift_remove(&(rx, ry));
                            nodes.push(PNode {
                                x: rx,
                                y: ry,
                                links: vec![],
                            });
                            let relay = nodes.len() - 1;
                            let (ox, oy) = (nodes[other].x, nodes[other].y);
                            nodes[other].links.push((rx, ry));
                            nodes[relay].links.push((ox, oy));
                            connected.push(relay);
                            other = relay;
                            r = prev_idx;
                        }
                        let (ox, oy) = (nodes[other].x, nodes[other].y);
                        let (dx, dy) = (nodes[root_nd].x, nodes[root_nd].y);
                        nodes[other].links.push((dx, dy));
                        nodes[root_nd].links.push((ox, oy));
                        in_grid[root_nd] = true;
                        connected.push(root_nd);
                        joined = true;
                        break;
                    }
                }
                for dx in -RANGE..=RANGE {
                    for dy in -RANGE..=RANGE {
                        let k = (px + dx, py + dy);
                        if free.contains_key(&k) && reach(px, py, k.0, k.1, 1) {
                            let outside =
                                a.optimize_grid && compacted && (k.0 < bx0 || k.0 > bx1 || k.1 < by0 || k.1 > by1);
                            let next_cost = cost + if outside { 1000 } else { 1 };
                            if next_cost < *best_cost.get(&k).unwrap_or(&i32::MAX) {
                                best_cost.insert(k, next_cost);
                                let ni = path.len();
                                path.push((k.0, k.1, Some(i), root_nd));
                                heap.push((Reverse(next_cost), priority(ni)));
                            }
                        }
                    }
                }
            }
            if !joined {
                return Err("power nodes could not be joined".into());
            }
        }
        for n in &nodes {
            let links = n.links.iter().map(|&(x, y)| [x - n.x, y - n.y]).collect();
            self.put(
                "power-node",
                n.x,
                n.y,
                0,
                Some(Config {
                    links: Some(links),
                    ..Default::default()
                }),
                1,
            )?;
        }
        Ok(nodes
            .iter()
            .map(|n| Node {
                x: n.x,
                y: n.y,
                feed: None,
            })
            .collect())
    }

    fn erekir_power(&mut self) -> Result<Vec<Node>, String> {
        const REACH: i32 = 10;
        let (ax0, ax1, ay0, ay1) = self.extent();
        let (x0, x1, y0, y1) = (ax0 - 1, ax1 + 1, ay0 - 1, ay1 + 1);
        let mut powered: HashSet<T> = self.consumers.iter().map(|&c| self.bodies[c].t).collect();
        let mut feed_point: Option<K> = None;
        let vacant =
            |c: &Ctx, x: i32, y: i32| x >= x0 && x <= x1 && y >= y0 && y <= y1 && !c.is_occ(x, y) && !c.is_res(x, y);
        let ray_xy = |c: &Ctx, r: Ray| -> (i32, i32, i32, bool) {
            match r {
                Ray::Tile(t) => (c.ts[t].x, c.ts[t].y, c.ts[t].size, c.ts[t].block == "beam-node"),
                Ray::Cand(x, y) => (x, y, 1, true),
            }
        };
        // `rays(t, visit)`, collecting the visits in order.
        let rays = |c: &Ctx, powered: &HashSet<T>, feed_point: Option<K>, t: Ray| -> Vec<Ray> {
            let (tx, ty, ts, t_beam) = ray_xy(c, t);
            let (l, h) = (lo(ts), hi(ts));
            let mut cells: Vec<(i32, i32, [i32; 2])> = Vec::new();
            for x in tx - l..=tx + h {
                cells.push((x, ty - l, DIRS[3]));
                cells.push((x, ty + h, DIRS[U as usize]));
            }
            for y in ty - l..=ty + h {
                cells.push((tx - l, y, DIRS[L as usize]));
                cells.push((tx + h, y, DIRS[R as usize]));
            }
            let mut out = Vec::new();
            for (x, y, [dx, dy]) in cells {
                for i in 1..=REACH {
                    let (nx, ny) = (x + dx * i, y + dy * i);
                    let b = c.occ(nx, ny);
                    if feed_point == Some((nx, ny)) {
                        break;
                    }
                    if let Some(b) = b.filter(|b| powered.contains(b)) {
                        if t_beam || c.ts[b].block == "beam-node" {
                            out.push(Ray::Tile(b));
                        }
                        break;
                    }
                    if vacant(c, nx, ny) {
                        out.push(Ray::Cand(nx, ny));
                    }
                }
            }
            out
        };
        let first = self.bodies[self.consumers[0]].t;
        let mut root_choices: Vec<(Ray, (i32, i32))> = Vec::new();
        for r in rays(self, &powered, feed_point, Ray::Tile(first)) {
            if let Ray::Tile(t) = r {
                if powered.contains(&t) {
                    continue;
                }
            }
            let (x, y, _, _) = ray_xy(self, r);
            if let Some(d) = DIRS.iter().find(|d| vacant(self, x + d[0], y + d[1])) {
                root_choices.push((r, (d[0], d[1])));
            }
        }
        if root_choices.is_empty() {
            return Err("no room for an Erekir beam power inlet".into());
        }
        let inset = if self.a.dedicated.is_some() {
            root_choices.iter().find(|(r, _)| {
                let (x, y, _, _) = ray_xy(self, *r);
                x > x0 && x < x1 && y > y0 && y < y1
            })
        } else {
            None
        };
        let (anchor, (dx, dy)) = *inset.unwrap_or(&root_choices[0]);
        let (axx, ayy, _, _) = ray_xy(self, anchor);
        let root = self.put1("beam-node", axx, ayy, 0)?;
        powered.insert(root);
        let fp = (axx + dx, ayy + dy);
        feed_point = Some(fp);
        self.reserved.insert(fp);
        let connect = |c: &Ctx, powered: &HashSet<T>, attached: &mut HashSet<Ray>| {
            let mut stack = vec![Ray::Tile(root)];
            // Recursive DFS in the JS; the set of attached nodes is order-independent.
            while let Some(t) = stack.pop() {
                if !attached.insert(t) {
                    continue;
                }
                for b in rays(c, powered, feed_point, t) {
                    if let Ray::Tile(bt) = b {
                        if powered.contains(&bt) && !attached.contains(&b) {
                            stack.push(b);
                        }
                    }
                }
            }
        };
        let mut attached: HashSet<Ray> = HashSet::new();
        connect(self, &powered, &mut attached);
        let consumers: Vec<T> = self.consumers.iter().map(|&c| self.bodies[c].t).collect();
        for t in consumers {
            if attached.contains(&Ray::Tile(t)) {
                continue;
            }
            let mut queue: Vec<(Ray, Option<usize>)> = vec![(Ray::Tile(t), None)];
            let mut seen: HashSet<K> = HashSet::new();
            seen.insert((self.ts[t].x, self.ts[t].y));
            let mut end: Option<usize> = None;
            let mut i = 0;
            while i < queue.len() && end.is_none() {
                let p = queue[i].0;
                for b in rays(self, &powered, feed_point, p) {
                    if end.is_some() {
                        break;
                    }
                    if attached.contains(&b) {
                        end = Some(i);
                        break;
                    }
                    let (bx, by, _, _) = ray_xy(self, b);
                    if seen.insert((bx, by)) {
                        queue.push((b, Some(i)));
                    }
                }
                i += 1;
            }
            let Some(end) = end else {
                return Err(format!("no Erekir beam route to {}", self.ts[t].block));
            };
            let mut p = Some(end);
            while let Some(pi) = p {
                let r = queue[pi].0;
                let is_powered = matches!(r, Ray::Tile(bt) if powered.contains(&bt));
                if !is_powered {
                    let (x, y, _, _) = ray_xy(self, r);
                    let n = self.put1("beam-node", x, y, 0)?;
                    powered.insert(n);
                }
                p = queue[pi].1;
            }
            attached.clear();
            connect(self, &powered, &mut attached);
            if !attached.contains(&Ray::Tile(t)) {
                return Err(format!("no Erekir beam route to {}", self.ts[t].block));
            }
        }
        self.ts[root].feed = Some(Cell { x: fp.0, y: fp.1 });
        Ok(vec![Node {
            x: self.ts[root].x,
            y: self.ts[root].y,
            feed: Some(fp),
        }])
    }
}
