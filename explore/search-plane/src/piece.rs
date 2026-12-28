//! Pieces of the plane pattern: 2x2 smelters at (x, y) with x + 3y = PHI + 3 (mod 5), single tiles at x + 3y = PHI
//! (mod 5), cut to a box of height H. A piece has the smelters that start in columns 0..w. On its left is another
//! piece or the edge of the box; on its right another piece (`last` = false) or the edge, in column w.
use crate::mini::Rng;

pub const PHI: i32 = 2;
pub const RANGE: i32 = 12;
pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Kind {
    Empty,
    /// Phase end that hands out sand (0) or coal (1).
    End(u8),
    /// Phase start in a lane of sand or coal.
    Relay(u8),
    /// Phase start that takes silicon.
    Out,
    /// Unloader: 0 unset, 1 sand, 2 coal.
    Lift(u8),
    Node,
    /// Phase start in the lowest row that hands sand or coal on to the piece above.
    Pass(u8),
}
use Kind::*;

/// The tile above the top row, in the lowest row of another piece.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Over {
    Smelter,
    /// A phase start of sand or coal.
    Relay,
    End,
    /// A silicon start; true if it links down.
    Out(bool),
    Lift,
    Inert,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Near {
    /// A smelter of this piece.
    Smelter(usize),
    /// A smelter of the piece to the left or right.
    Other,
    Cell(usize),
    Outside,
    /// The piece's own mirror image: every tile faces one like itself.
    Mirror,
    Over(Over),
}

#[derive(Clone, Copy, Debug)]
pub struct Cell {
    pub x: i32,
    pub y: i32,
    pub near: [Near; 4],
}

pub struct Shape {
    pub w: i32,
    pub h: i32,
    pub last: bool,
    pub smelters: Vec<(i32, i32)>,
    pub cells: Vec<Cell>,
    /// Straight lines of at most RANGE tiles: for each cell, the others and the direction.
    pub sight: Vec<Vec<(usize, usize)>>,
    pub edge: Vec<usize>,
    /// Smelters in the top row under something they must not touch.
    pub clash: usize,
    /// Silicon an outlet carries for the piece above, by column.
    pub extra: Vec<(i32, f64)>,
    pub outlets: usize,
}

impl Shape {
    /// `gone`: smelters left out.
    pub fn new(w: i32, h: i32, last: bool, gone: &[(i32, i32)]) -> Shape {
        Shape::with(w, h, last, gone, false, false)
    }
    /// `wrap`: the piece is its own neighbor, without a seam.
    pub fn with(w: i32, h: i32, last: bool, gone: &[(i32, i32)], wrap: bool, closed: bool) -> Shape {
        let starts = |x: i32, y: i32| (x + 3 * y - PHI - 3).rem_euclid(5) == 0;
        let mut smelters = vec![];
        for x in 0..w {
            for y in 0..h - 1 {
                if starts(x, y) && !gone.contains(&(x, y)) {
                    smelters.push((x, y));
                }
            }
        }
        // The start of the smelter that would cover a tile.
        let cover = |x: i32, y: i32| [(x, y), (x - 1, y), (x, y - 1), (x - 1, y - 1)].into_iter().find(|&(a, b)| starts(a, b));
        let right = if last { w + 1 } else { w };
        let mut at = vec![];
        for x in 0..right {
            for y in 0..h {
                let c = cover(x, y);
                let taken = c.is_some_and(|c| smelters.contains(&c) || !gone.contains(&(c.0.rem_euclid(w), c.1)) && ( c.0 < 0 && c.1 >= 0 && c.1 < h - 1 || !last && c.0 >= w && c.1 >= 0 && c.1 < h - 1));
                if !taken {
                    at.push((x, y));
                }
            }
        }
        let look = |mut x: i32, y: i32| {
            if wrap {
                if let Some(c) = cover(x, y) { if y >= 0 && y < h && c.1 >= 0 && c.1 < h - 1 {
                    if let Some(i) = smelters.iter().position(|&s| s == (c.0.rem_euclid(w), c.1)) { return Near::Smelter(i); }
                } }
                x = x.rem_euclid(w);
            }
            if closed && y >= h { return Near::Mirror; }
            if y < 0 || y >= h || last && x > w {
                return Near::Outside;
            }
            if let Some(i) = at.iter().position(|&p| p == (x, y)) {
                return Near::Cell(i);
            }
            match cover(x, y) {
                Some(c) => smelters.iter().position(|&s| s == c).map_or(Near::Other, Near::Smelter),
                None => Near::Other,
            }
        };
        let cells: Vec<Cell> = at.iter().map(|&(x, y)| Cell { x, y, near: D4.map(|(a, b)| look(x + a, y + b)) }).collect();
        let sight = cells.iter().map(|a| cells.iter().enumerate().filter_map(|(j, b)| {
            let (dx, dy) = (b.x - a.x, b.y - a.y);
            let ok = (dx == 0) != (dy == 0) && dx.abs() <= RANGE && dy.abs() <= RANGE;
            ok.then(|| (j, if dx > 0 { 0 } else if dy > 0 { 1 } else if dx < 0 { 2 } else { 3 }))
        }).collect()).collect();
        let edge = (0..cells.len()).filter(|&i| cells[i].near.contains(&Near::Outside)).collect();
        Shape { w, h, last, smelters, cells, sight, edge, clash: 0, extra: vec![], outlets: 99 }
    }
    /// A box with given smelters. `sides`: what lies east, north, west and south of it. `over`: what stands on it, by
    /// column, and after those w entries what lies west of it, by row.
    pub fn pack(w: i32, h: i32, smelters: Vec<(i32, i32)>, sides: [Near; 4], over: &[Over]) -> Shape {
        let mut at = vec![Near::Outside; (w * h) as usize];
        for (m, &(x, y)) in smelters.iter().enumerate() {
            for (a, b) in [(0, 0), (1, 0), (0, 1), (1, 1)] { at[((y + b) * w + x + a) as usize] = Near::Smelter(m); }
        }
        let mut free = vec![];
        for i in 0..w * h {
            if at[i as usize] == Near::Outside {
                at[i as usize] = Near::Cell(free.len());
                free.push((i % w, i / w));
            }
        }
        let look = |x: i32, y: i32| match () {
            _ if x >= w => sides[0],
            _ if y >= h => over.get(x as usize).map_or(sides[1], |&o| Near::Over(o)),
            _ if x < 0 => over.get((w + y) as usize).map_or(sides[2], |&o| Near::Over(o)),
            _ if y < 0 => sides[3],
            _ => at[(y * w + x) as usize],
        };
        let cells: Vec<Cell> = free.iter().map(|&(x, y)| Cell { x, y, near: D4.map(|(a, b)| look(x + a, y + b)) }).collect();
        let mut sight: Vec<Vec<(usize, usize)>> = cells.iter().map(|_| Vec::with_capacity(12)).collect();
        for i in 0..cells.len() { for j in 0..i {
            let (dx, dy) = (cells[j].x - cells[i].x, cells[j].y - cells[i].y);
            if dx.abs() > RANGE || dy.abs() > RANGE { continue; }
            // j is before i: below, or left in the same row.
            if dy == 0 { sight[i].push((j, 2)); sight[j].push((i, 0)); }
            if dx == 0 { sight[i].push((j, 3)); sight[j].push((i, 1)); }
        } }
        let edge = (0..cells.len()).filter(|&i| cells[i].near.contains(&Near::Outside)).collect();
        let clash = smelters.iter().filter(|q| q.1 == h - 2)
            .flat_map(|q| [q.0, q.0 + 1]).chain(smelters.iter().filter(|q| q.0 == 0).flat_map(|q| [w + q.1, w + q.1 + 1]))
            .filter(|&x| over.get(x as usize).is_some_and(|o| matches!(o, Over::Relay | Over::End | Over::Lift))).count();
        Shape { w: w - 1, h, last: true, smelters, cells, sight, edge, clash, extra: vec![], outlets: 99 }
    }
    /// Tiles that touch the piece on the left, or lie at the seam: every piece has the same there.
    pub fn seam(&self) -> Vec<usize> {
        (0..self.cells.len()).filter(|&i| self.cells[i].x <= 1 && self.cells[i].near.contains(&Near::Other)).collect()
    }
}

/// A supply line: an edge tile that something outside links to, and the tile it feeds, if it isn't an end itself.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Lane {
    pub item: u8,
    pub edge: usize,
    pub to: Option<(usize, usize)>,
    /// No inlet: an end of the same item beside it fills it.
    pub inner: bool,
}

#[derive(Clone)]
pub struct Piece {
    pub kind: Vec<Kind>,
    /// Which of its possible targets a silicon start takes.
    pub pick: Vec<u8>,
    pub lanes: Vec<Lane>,
}

/// What a piece comes to: links, power, faults.
pub struct Plan {
    pub faults: f64,
    /// Where each silicon start links to: a cell, or out over a side.
    pub out: Vec<Option<(Option<usize>, usize)>>,
    /// Links of each node, to smelters (true) or cells.
    pub links: Vec<Vec<(bool, usize)>>,
    /// The nodes that link to the pieces left and right.
    pub ends: Option<(usize, usize)>,
}

pub fn laser(ax: i32, ay: i32, bx: i32, by: i32, size: i32) -> bool {
    let (cx, cy) = (2 * ax + 1, 2 * ay + 1);
    let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + size)).max(0);
    let (dx, dy) = (gap(cx, bx), gap(cy, by));
    dx * dx + dy * dy < 144
}

impl Piece {
    pub fn plan(&self, s: &Shape) -> Plan {
        let n = s.cells.len();
        let mut faults = s.clash as f64;
        let outlets = s.edge.iter().filter(|&&e| self.kind[e] == Out).count();
        if outlets > s.outlets { faults += 0.4 * (outlets - s.outlets) as f64; }
        // Silicon: every start links to one that is nearer to an outlet.
        let mut level = vec![u32::MAX; n];
        let mut queue = std::collections::VecDeque::new();
        let mut out: Vec<Option<(Option<usize>, usize)>> = vec![None; n];
        for &e in &s.edge {
            if self.kind[e] == Out {
                level[e] = 0;
                queue.push_back(e);
                out[e] = Some((None, (0..4).rev().find(|&d| s.cells[e].near[d] == Near::Outside).unwrap()));
            }
        }
        while let Some(i) = queue.pop_front() {
            for &(j, _) in &s.sight[i] {
                if self.kind[j] == Out && level[j] == u32::MAX {
                    level[j] = level[i] + 1;
                    queue.push_back(j);
                }
            }
        }
        let mut order = vec![];
        for i in 0..n {
            if self.kind[i] != Out { continue; }
            if level[i] == u32::MAX { faults += 1.0; continue; }
            if level[i] > 0 {
                let v: Vec<_> = s.sight[i].iter().filter(|&&(j, _)| self.kind[j] == Out && level[j] < level[i]).collect();
                let &&(j, d) = &v[self.pick[i] as usize % v.len()];
                out[i] = Some((Some(j), d));
            }
            order.push(i);
        }
        let takes = |i: usize, d: usize| out[i].is_some_and(|(_, to)| to != d);
        let mut deg = vec![0; s.smelters.len()];
        for &i in &order {
            for d in 0..4 {
                if let (Near::Smelter(m), true) = (s.cells[i].near[d], takes(i, d)) { deg[m] += 1; }
            }
        }
        faults += deg.iter().filter(|&&d| d == 0).count() as f64;
        let mut load = vec![0f64; n];
        for &i in &order {
            for d in 0..4 {
                match s.cells[i].near[d] {
                    Near::Smelter(m) if takes(i, d) => load[i] += 1.5 / deg[m] as f64,
                    Near::Other if takes(i, d) => load[i] += 0.75,
                    _ => {}
                }
            }
        }
        order.sort_by_key(|&i| std::cmp::Reverse(level[i]));
        for &i in &order {
            if level[i] == 0 && s.cells[i].y == 0 {
                if let Some(e) = s.extra.iter().find(|e| e.0 == s.cells[i].x) { load[i] += e.1; }
            }
            if let Some((Some(j), _)) = out[i] { load[j] += load[i]; }
            if load[i] > 27.0 { faults += 0.2 + (load[i] - 27.0) / 10.0; }
        }
        // Who may stand beside whom.
        for i in 0..n {
            let lane = self.lanes.iter().find(|l| l.edge == i);
            for d in 0..4 {
                let near = s.cells[i].near[d];
                let other = match near { Near::Cell(j) => self.kind[j], _ => Empty };
                let back = (d + 2) % 4;
                if let Near::Over(o) = near {
                    let bad = match self.kind[i] {
                        End(_) | Lift(_) => matches!(o, Over::Smelter | Over::Relay | Over::Out(false)),
                        Out => takes(i, d) && matches!(o, Over::Lift | Over::End | Over::Smelter),
                        Relay(_) => lane.unwrap().to.unwrap().1 != d && matches!(o, Over::Smelter | Over::Lift | Over::End),
                        _ => false,
                    };
                    if bad { faults += 1.0; }
                    continue;
                }
                let bad = match self.kind[i] {
                    Pass(_) => d != 1 && matches!(near, Near::Smelter(_) | Near::Other),
                    Relay(_) => lane.unwrap().to.unwrap().1 != d && matches!(near, Near::Smelter(_) | Near::Other),
                    End(item) => near == Near::Other || match (near, other) {
                        (Near::Cell(j), Out) => takes(j, back),
                        (_, Pass(_)) => back != 1,
                        (Near::Cell(j), Relay(r)) => r != item && self.lanes.iter().find(|l| l.edge == j).unwrap().to.unwrap().1 != back,
                        _ => false,
                    },
                    Lift(_) => near == Near::Other || match (near, other) {
                        (Near::Cell(j), Out) => takes(j, back),
                        (_, Relay(_)) => true,
                        (_, Pass(_)) => back != 1,
                        _ => false,
                    },
                    _ => false,
                };
                if bad { faults += 1.0; }
            }
        }
        // Power.
        let nodes: Vec<usize> = (0..n).filter(|&i| self.kind[i] == Node).collect();
        let mut links = vec![vec![]; n];
        let mut ends = None;
        if nodes.is_empty() {
            return Plan { faults: faults + 10.0, out, links, ends };
        }
        let pos = |i: usize| (s.cells[i].x, s.cells[i].y);
        let mut room = vec![10i32; n];
        // Left and right neighbours: the pair of nodes that is nearest over the seam.
        if !s.last {
            let mut best = i32::MAX;
            for &a in &nodes { for &b in &nodes {
                let ((ax, ay), (bx, by)) = (pos(a), pos(b));
                let far = (bx + s.w - ax).pow(2) + (by - ay).pow(2);
                if laser(ax, ay, bx + s.w, by, 1) && far < best { best = far; ends = Some((b, a)); }
            } }
            match ends {
                Some((l, r)) => { room[l] -= 1; room[r] -= 1; }
                None => faults += 1.0,
            }
        } else {
            // The left piece's node links to the nearest: set at joining. Room for it, or for the grid.
            let l = *nodes.iter().min_by_key(|&&i| pos(i)).unwrap();
            ends = Some((l, l));
            // Two links to neighboring pieces.
            room[l] -= 1;
            let r = *nodes.iter().max_by_key(|&&i| pos(i)).unwrap();
            room[r] -= 1;
        }
        let mut inside = vec![nodes[0]];
        while inside.len() < nodes.len() {
            let mut best = None;
            for &a in &inside { for &b in &nodes {
                if inside.contains(&b) { continue; }
                let ((ax, ay), (bx, by)) = (pos(a), pos(b));
                if laser(ax, ay, bx, by, 1) {
                    let key = (10 - room[a]) * 1000 + (ax - bx).pow(2) + (ay - by).pow(2);
                    if best.is_none_or(|(k, _, _)| key < k) { best = Some((key, a, b)); }
                }
            } }
            let Some((_, a, b)) = best else { faults += 1.0; break };
            links[a].push((false, b));
            links[b].push((false, a));
            room[a] -= 1;
            room[b] -= 1;
            inside.push(b);
        }
        // Users that no node touches get a link: a matching with augmenting paths.
        let touched = |near: &[Near; 4]| near.iter().any(|x| matches!(x, Near::Cell(j) if self.kind[*j] == Node));
        let mut users: Vec<(bool, usize, i32, i32, i32)> = vec![];
        let mut warm = vec![false; s.smelters.len()];
        for &i in &nodes { for x in s.cells[i].near { if let Near::Smelter(m) = x { warm[m] = true; } } }
        for (m, &(x, y)) in s.smelters.iter().enumerate() { if !warm[m] { users.push((true, m, x, y, 2)); } }
        for i in 0..n {
            if matches!(self.kind[i], Relay(_) | Out | Pass(_)) && !touched(&s.cells[i].near) { users.push((false, i, pos(i).0, pos(i).1, 1)); }
        }
        let reach: Vec<Vec<usize>> = users.iter().map(|u| (0..nodes.len()).filter(|&k| laser(pos(nodes[k]).0, pos(nodes[k]).1, u.2, u.3, u.4)).collect()).collect();
        let mut of: Vec<Vec<usize>> = vec![vec![]; nodes.len()];
        fn grow(u: usize, reach: &[Vec<usize>], of: &mut [Vec<usize>], room: &[i32], seen: &mut [bool]) -> bool {
            for &k in &reach[u] {
                if seen[k] { continue; }
                seen[k] = true;
                if (of[k].len() as i32) < room[k] { of[k].push(u); return true; }
                for q in 0..of[k].len() {
                    let v = of[k][q];
                    if grow(v, reach, of, room, seen) { of[k][q] = u; return true; }
                }
            }
            false
        }
        let caps: Vec<i32> = nodes.iter().map(|&i| room[i]).collect();
        for u in 0..users.len() {
            if !grow(u, &reach, &mut of, &caps, &mut vec![false; nodes.len()]) { faults += 0.5; }
        }
        for (k, v) in of.iter().enumerate() { for &u in v { links[nodes[k]].push((users[u].0, users[u].1)); } }
        Plan { faults, out, links, ends }
    }

    /// How many smelters' worth of supply cannot reach its place if an unloader moves `lift` half items a second:
    /// a maximum flow for sand, then one for coal with what the unloaders have left.
    pub fn missing(&self, s: &Shape, lift: i32) -> f64 {
        let (n, k) = (s.cells.len(), s.smelters.len());
        // Nodes: smelters, cells in, cells out, source.
        let (cin, cout, source) = (k, k + n, k + 2 * n);
        let mut left = vec![lift; n];
        let mut lost = 0.0;
        for item in 0..2u8 {
            let need = [6, 3][item as usize];
            let mut adj: Vec<Vec<usize>> = vec![vec![]; k + 2 * n + 1];
            let mut arcs: Vec<(usize, i32)> = vec![];
            let mut join = |a: usize, b: usize, cap: i32| {
                adj[a].push(arcs.len());
                arcs.push((b, cap));
                adj[b].push(arcs.len());
                arcs.push((a, 0));
            };
            const BIG: i32 = 1 << 20;
            let mut through = vec![usize::MAX; n];
            let mut total = need * k as i32;
            for l in self.lanes.iter().filter(|l| l.item == item && !l.inner) {
                let r = total.min(60);
                total -= r;
                join(source, cin + l.edge, r);
            }
            for l in self.lanes.iter().filter(|l| l.item == item) {
                if let Some((t, _)) = l.to { join(cin + l.edge, cin + t, 60); }
            }
            let mut count = 0;
            for i in 0..n {
                match self.kind[i] {
                    End(x) if x == item => {
                        let fed = self.lanes.iter().find(|l| l.to.is_some_and(|t| t.0 == i)).map(|l| (l.to.unwrap().1 + 2) % 4);
                        for d in 0..4 {
                            if fed == Some(d) { continue; }
                            match s.cells[i].near[d] {
                                Near::Smelter(m) => join(cin + i, m, BIG),
                                Near::Cell(j) if self.kind[j] == Relay(item)
                                    && self.lanes.iter().find(|l| l.edge == j).unwrap().to.unwrap().1 != (d + 2) % 4 => join(cin + i, cin + j, BIG),
                                _ => {}
                            }
                        }
                    }
                    Lift(x) if x == 0 || x == item + 1 => {
                        through[i] = 1;
                        for d in 0..4 {
                            if let Near::Smelter(m) = s.cells[i].near[d] { join(m, cin + i, BIG); join(cout + i, m, BIG); }
                        }
                    }
                    _ => {}
                }
                count += 1;
            }
            let _ = count;
            for i in 0..n {
                if through[i] == 1 {
                    through[i] = arcs.len();
                    adj[cin + i].push(arcs.len());
                    arcs.push((cout + i, left[i]));
                    adj[cout + i].push(arcs.len());
                    arcs.push((cin + i, 0));
                }
            }
            let mut want = vec![need; k];
            let mut from = vec![usize::MAX; k + 2 * n + 1];
            let mut queue = Vec::with_capacity(k + 2 * n + 1);
            loop {
                from.iter_mut().for_each(|f| *f = usize::MAX);
                queue.clear();
                queue.push(source);
                from[source] = usize::MAX - 1;
                let (mut q, mut hit) = (0, None);
                'bfs: while q < queue.len() {
                    let u = queue[q];
                    q += 1;
                    for &a in &adj[u] {
                        let (v, c) = arcs[a];
                        if c > 0 && from[v] == usize::MAX {
                            from[v] = a;
                            if v < k && want[v] > 0 { hit = Some(v); break 'bfs; }
                            queue.push(v);
                        }
                    }
                }
                let Some(end) = hit else { break };
                let (mut amount, mut v) = (want[end], end);
                while v != source { let a = from[v]; amount = amount.min(arcs[a].1); v = arcs[a ^ 1].0; }
                v = end;
                while v != source { let a = from[v]; arcs[a].1 -= amount; arcs[a ^ 1].1 += amount; v = arcs[a ^ 1].0; }
                want[end] -= amount;
            }
            for i in 0..n { if through[i] != usize::MAX { left[i] = arcs[through[i]].1; } }
            lost += want.iter().sum::<i32>() as f64 / need as f64 * 0.5;
        }
        lost
    }

    /// Share of full speed in a quick run without silicon.
    pub fn speed(&self, s: &Shape, ticks: u32, warm: u32, seed: u64) -> f64 {
        let k = s.smelters.len();
        let c = self.crafts(s, ticks, warm, seed);
        c.iter().sum::<u32>() as f64 / (k as f64 * ((ticks - warm) / 40) as f64)
    }

    pub fn crafts(&self, s: &Shape, ticks: u32, warm: u32, seed: u64) -> Vec<u32> {
        struct Act { what: u8, near: Vec<(bool, usize)>, turn: usize, store: u8, rate: f64, due: f64, timer: f64, set: u8, last: u8, used: Vec<u32>, count: u8 }
        let mut rng = Rng(seed);
        let k = s.smelters.len();
        let mut acts: Vec<Act> = vec![];
        let mut act_of = vec![usize::MAX; s.cells.len()];
        for (i, kind) in self.kind.iter().enumerate() {
            let (what, set) = match kind { End(i) => (0, *i), Relay(i) => (1, *i), Lift(i) => (2, *i), _ => continue };
            act_of[i] = acts.len();
            let mut near: Vec<(bool, usize)> = vec![];
            let fed = self.lanes.iter().find(|l| l.to.is_some_and(|t| t.0 == i)).map(|l| (l.to.unwrap().1 + 2) % 4);
            for d in 0..4 {
                match s.cells[i].near[d] {
                    Near::Smelter(m) if what != 1 && fed != Some(d) => near.push((true, m)),
                    Near::Cell(j) if what == 0 && fed != Some(d) && self.kind[j] == Relay(set)
                        && self.lanes.iter().find(|l| l.edge == j).unwrap().to.unwrap().1 != (d + 2) % 4 => near.push((false, j)),
                    _ => {}
                }
            }
            near.sort();
            near.dedup();
            for i in (1..near.len()).rev() { near.swap(i, rng.below(i + 1)); }
            let used = near.iter().map(|_| rng.below(4) as u32).collect();
            acts.push(Act { what, near, turn: 0, store: 0, rate: 0.0, due: 0.0, timer: 0.0, set, last: 1, used, count: 0 });
        }
        for l in &self.lanes {
            if let Some((t, _)) = l.to { acts[act_of[l.edge]].near = vec![(false, t)]; }
        }
        for a in &mut acts { for q in &mut a.near { if !q.0 { q.1 = act_of[q.1]; } } }
        for item in 0..2u8 {
            let mut left = k as f64 * [3.0, 1.5][item as usize] / 60.0;
            for l in self.lanes.iter().filter(|l| l.item == item && !l.inner) {
                let r = left.min(0.5);
                acts[act_of[l.edge]].rate = r;
                left -= r;
            }
        }
        let mut order: Vec<usize> = (0..acts.len()).collect();
        for i in (1..order.len()).rev() { order.swap(i, rng.below(i + 1)); }
        let mut held = vec![if warm < 5000 { [6u8, 4u8] } else { [0; 2] }; k];
        let mut progress = vec![0u8; k];
        let mut crafts = vec![0u32; k];
        const STEP: f64 = 60.0 / 11.0;
        for t in 0..ticks {
            for &q in &order {
                if acts[q].rate > 0.0 {
                    let a = &mut acts[q];
                    a.due = (a.due + a.rate).min(3.0);
                    if a.due >= 1.0 && a.store < 10 { a.store += 1; a.due -= 1.0; }
                }
                match acts[q].what {
                    0 => {
                        if acts[q].store == 0 { continue; }
                        let (len, turn, i) = (acts[q].near.len(), acts[q].turn, acts[q].set as usize);
                        for j in 0..len {
                            let (smelter, m) = acts[q].near[(turn + j) % len];
                            let ok = if smelter { held[m][i] < 10 } else { acts[m].store < 10 };
                            if ok {
                                if smelter { held[m][i] += 1 } else { acts[m].store += 1 }
                                acts[q].store -= 1;
                                acts[q].turn = (turn + j + 1) % len;
                                break;
                            }
                        }
                    }
                    1 => {
                        acts[q].count += 1;
                        if acts[q].count >= 2 {
                            acts[q].count = 0;
                            let m = acts[q].near[0].1;
                            if acts[q].store > 0 && acts[m].store < 10 { acts[q].store -= 1; acts[m].store += 1; }
                        }
                    }
                    _ => {
                        let a = &mut acts[q];
                        a.timer += 1.0;
                        if a.timer < STEP || a.near.len() < 2 { continue; }
                        let ok = |i: usize| {
                            let gives = a.near.iter().filter(|s| held[s.1][i] > 0).count();
                            let takes = a.near.iter().filter(|s| held[s.1][i] < 10).count();
                            gives > 0 && takes > 0 && (gives > 1 || takes > 1 || !a.near.iter().any(|s| held[s.1][i] > 0 && held[s.1][i] < 10))
                        };
                        let item = match a.set {
                            1 => ok(0).then_some(0),
                            2 => ok(1).then_some(1),
                            _ => { let f = 1 - (a.last as usize & 1); if ok(f) { Some(f) } else if ok(1 - f) { Some(1 - f) } else { None } }
                        };
                        let Some(i) = item else { a.timer = a.timer.min(STEP); continue };
                        a.last = i as u8;
                        a.used.iter_mut().for_each(|u| *u += 1);
                        let rank = |j: usize| {
                            let h = held[a.near[j].1][i];
                            (if h == 0 { 0 } else if h < 10 { 1 } else { 2 }, h, u32::MAX - a.used[j])
                        };
                        let (mut to, mut from) = (usize::MAX, usize::MAX);
                        for j in 0..a.near.len() {
                            let h = held[a.near[j].1][i];
                            if h < 10 && (to == usize::MAX || rank(j) < rank(to)) { to = j; }
                            if h > 0 && (from == usize::MAX || rank(j) >= rank(from)) { from = j; }
                        }
                        let (x, y) = (a.near[to].1, a.near[from].1);
                        if to != from && held[x][i] != held[y][i] {
                            held[x][i] += 1;
                            held[y][i] -= 1;
                            a.used[to] = 0;
                            a.used[from] = 0;
                            a.timer -= STEP;
                        } else {
                            a.timer = a.timer.min(STEP);
                        }
                    }
                }
            }
            for m in 0..k {
                if held[m][0] >= 2 && held[m][1] >= 1 {
                    progress[m] += 1;
                    if progress[m] == 40 {
                        progress[m] = 0;
                        held[m][0] -= 2;
                        held[m][1] -= 1;
                        if t >= warm { crafts[m] += 1; }
                    }
                }
            }
        }
        crafts
    }

    pub fn draw(&self, s: &Shape) -> String {
        let plan = self.plan(s);
        let right = if s.last { s.w + 1 } else { s.w };
        let mut g = vec![vec!['#'; right as usize]; s.h as usize];
        for (i, c) in s.cells.iter().enumerate() {
            g[c.y as usize][c.x as usize] = match self.kind[i] {
                Empty => '.', End(0) => 'S', End(_) => 'C', Relay(0) => 's', Relay(_) => 'c',
                Out => plan.out[i].map_or('?', |(_, d)| ['>', '^', '<', 'v'][d]), Lift(i) => ['U', 'A', 'B'][i as usize], Node => 'N', Pass(i) => ['p', 'q'][i as usize],
            };
        }
        for (i, &(x, y)) in s.smelters.iter().enumerate() {
            let _ = i;
            for (a, b) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                if x + a < right { g[(y + b) as usize][(x + a) as usize] = ['_', '=', '-'][((x * 7 + y * 3) % 3) as usize]; }
            }
        }
        g.iter().rev().map(|r| r.iter().collect::<String>() + "\n").collect()
    }
}

pub struct Search<'a> {
    pub shape: &'a Shape,
    /// Tiles that must stay as they are.
    pub fixed: Vec<Option<Kind>>,
    pub rng: Rng,
}

impl Search<'_> {
    /// Smelters beside a seam that only one tile inside the piece can feed need an unset unloader there.
    pub fn force(&mut self) {
        let s = self.shape;
        for m in 0..s.smelters.len() {
            let v: Vec<usize> = (0..s.cells.len()).filter(|&i| s.cells[i].near.contains(&Near::Smelter(m)) && !s.cells[i].near.contains(&Near::Other)).collect();
            if v.len() == 1 { self.fixed[v[0]] = Some(Lift(0)); }
        }
    }
    fn free(&mut self, p: &Piece) -> Option<usize> {
        let i = self.rng.below(p.kind.len());
        (self.fixed[i].is_none() && !matches!(p.kind[i], End(_) | Relay(_))).then_some(i)
    }
    fn random_kind(&mut self, i: usize) -> Kind {
        let wall = self.shape.cells[i].near.contains(&Near::Other);
        match self.rng.below(if wall { 4 } else { 12 }) {
            0..=2 => Out,
            3 => Node,
            4..=7 => Lift(0),
            8 | 9 => Lift(1),
            10 => Lift(2),
            _ => Node,
        }
    }
    fn filler(&mut self, i: usize) -> Kind {
        self.random_kind(i)
    }
    fn place(&mut self, p: &mut Piece, item: u8) -> bool {
        if self.shape.edge.is_empty() { return false; }
        for _ in 0..200 {
            let e = self.shape.edge[self.rng.below(self.shape.edge.len())];
            if self.fixed[e].is_some() || matches!(p.kind[e], End(_) | Relay(_)) || self.shape.cells[e].near.contains(&Near::Other) { continue; }
            if self.rng.below(60) == 0 {
                p.kind[e] = End(item);
                p.lanes.push(Lane { item, edge: e, to: None, inner: false });
                return true;
            }
            if self.shape.sight[e].is_empty() { continue; }
            let to = self.shape.sight[e][self.rng.below(self.shape.sight[e].len())];
            if self.fixed[to.0].is_some() || self.shape.cells[to.0].near.contains(&Near::Other) || matches!(p.kind[to.0], End(_) | Relay(_)) { continue; }
            if (0..4).any(|d| d != to.1 && matches!(self.shape.cells[e].near[d], Near::Smelter(_) | Near::Other)) { continue; }
            p.kind[e] = Relay(item);
            p.kind[to.0] = End(item);
            p.lanes.push(Lane { item, edge: e, to: Some(to), inner: false });
            return true;
        }
        false
    }
    fn lift_lane(&mut self, p: &mut Piece, l: usize) -> u8 {
        let lane = p.lanes.remove(l);
        for c in [Some(lane.edge), lane.to.map(|t| t.0)].into_iter().flatten() { p.kind[c] = self.filler(c); }
        lane.item
    }
    pub fn start(&mut self) -> Piece {
        let s = self.shape;
        let k = s.smelters.len();
        loop {
            let mut p = Piece { kind: vec![Empty; s.cells.len()], pick: vec![0; s.cells.len()], lanes: vec![] };
            for i in 0..s.cells.len() { p.kind[i] = self.fixed[i].unwrap_or_else(|| self.random_kind(i)); }
            if (0..k.div_ceil(10)).all(|_| self.place(&mut p, 0)) && (0..k.div_ceil(20)).all(|_| self.place(&mut p, 1)) { return p; }
        }
    }
    fn step(&mut self, p: &Piece) -> Option<Piece> {
        let mut q = p.clone();
        match self.rng.below(10) {
            0..=4 => {
                let i = self.free(p)?;
                let k = self.random_kind(i);
                if k == q.kind[i] { q.pick[i] = self.rng.below(60) as u8; } else { q.kind[i] = k; }
            }
            5 | 6 => {
                let (i, j) = (self.free(p)?, self.free(p)?);
                let wall = |i: usize| self.shape.cells[i].near.contains(&Near::Other);
                if q.kind[i] == q.kind[j] || wall(i) != wall(j) { return None; }
                q.kind.swap(i, j);
            }
            7 => {
                let i = self.free(p)?;
                q.pick[i] = self.rng.below(60) as u8;
            }
            8 if self.rng.below(2) == 0 => {
                let v: Vec<usize> = (0..q.lanes.len()).filter(|&l| q.lanes[l].inner).collect();
                if !v.is_empty() && self.rng.below(2) == 0 {
                    let l = v[self.rng.below(v.len())];
                    self.lift_lane(&mut q, l);
                } else {
                    // A relay beside an end.
                    let ends: Vec<usize> = (0..q.kind.len()).filter(|&i| matches!(q.kind[i], End(_))).collect();
                    let e = ends[self.rng.below(ends.len())];
                    let End(item) = q.kind[e] else { return None };
                    let Near::Cell(r) = self.shape.cells[e].near[self.rng.below(4)] else { return None };
                    if self.fixed[r].is_some() || matches!(q.kind[r], End(_) | Relay(_)) || self.shape.sight[r].is_empty() { return None; }
                    let to = self.shape.sight[r][self.rng.below(self.shape.sight[r].len())];
                    let c = &self.shape.cells;
                    if to.0 == e || self.fixed[to.0].is_some() || c[to.0].near.contains(&Near::Other) || matches!(q.kind[to.0], End(_) | Relay(_)) { return None; }
                    if (0..4).any(|d| d != to.1 && matches!(c[r].near[d], Near::Smelter(_) | Near::Other)) { return None; }
                    q.kind[r] = Relay(item);
                    q.kind[to.0] = End(item);
                    q.lanes.push(Lane { item, edge: r, to: Some(to), inner: true });
                }
            }
            _ => {
                let l = self.rng.below(q.lanes.len());
                if q.lanes[l].inner { return None; }
                let item = self.lift_lane(&mut q, l);
                if !self.place(&mut q, item) { return None; }
            }
        }
        Some(q)
    }
    /// Anneals until a piece without faults keeps full speed, or the time is up.
    pub fn run(&mut self, steps: usize, stop: &dyn Fn() -> bool) -> (Piece, f64) {
        let mut p = self.start();
        let s = self.shape;
        let mut fault = p.plan(s).faults;
        let mut speed = 0.0;
        let mut e = f64::MAX;
        let get = |k: &str, d: f64| std::env::var(k).ok().and_then(|x| x.parse().ok()).unwrap_or(d);
        let mul = get("MUL", 0.7);
        let (hot, cold, lift) = (get("HOT", 0.5), get("COLD", 0.01), get("LIFT", 19.0) as i32);
        let mut best = p.clone();
        for k in 0..steps {
            if k % 64 == 0 && stop() { break; }
            let done = k as f64 / steps as f64;
            let Some(q) = self.step(&p) else { continue };
            let f = q.plan(s).faults;
            let temp = hot * (cold / hot).powf(done);
            let bar = e - temp * ((self.rng.next() % 1_000_000 + 1) as f64 / 1e6).ln();
            if f > bar { continue; }
            let g = f + mul * q.missing(s, lift);
            if g <= bar {
                (p, fault, e) = (q, f, g);
                if g == 0.0 {
                    let l = (0..4).map(|i| p.speed(s, 16000, 6000, i + 77)).fold(1.0, f64::min);
                    if l > speed { speed = l; best = p.clone(); }
                    if l > 0.9995 { return (p, l); }
                }
            }
        }
        if speed > 0.0 { return (best, speed - 1.0); }
        (p, -e - 1.0)
    }
}

/// Anneals a closed box in which the smelters move too.
/// `fixed`: tiles given in advance, `over` and `extra`: see `Shape`.
#[allow(clippy::too_many_arguments)]
pub fn pack(w: i32, h: i32, k: usize, sides: [Near; 4], over: &[Over], fixed: &[((i32, i32), Kind)], extra: &[(i32, f64)], outlets: usize, rng: &mut Rng, steps: usize, stop: &dyn Fn() -> bool) -> (Shape, Piece, f64) {
    let get = |k: &str, d: f64| std::env::var(k).ok().and_then(|x| x.parse().ok()).unwrap_or(d);
    let (hot, cold, lift, mul) = (get("HOT", 0.5), get("COLD", 0.02), get("LIFT", 19.0) as i32, get("MUL", 0.7));
    let moves = get("MOVES", 0.25);
    let mut at = vec![];
    // Rows of smelters, the free rows spread at random.
    let per = (w / 2) as usize;
    let mut gaps = h - 2 * k.div_ceil(per) as i32;
    let mut y = 1;
    gaps -= 1;
    while at.len() < k {
        while gaps > 0 && rng.below(2) == 0 { y += 1; gaps -= 1; }
        let shift = rng.below((w % 2) as usize + 1) as i32;
        for i in 0..per { if at.len() < k { at.push((2 * i as i32 + shift, y)); } }
        y += 2;
    }
    let make = |at: Vec<(i32, i32)>| {
        let mut s = Shape::pack(w, h, at, sides, over);
        s.extra = extra.to_vec();
        s.outlets = outlets;
        s
    };
    let fix = |s: &Shape| -> Vec<Option<Kind>> { s.cells.iter().map(|c| fixed.iter().find(|f| f.0 == (c.x, c.y)).map(|f| f.1)).collect() };
    let mut s = make(at);
    assert!(fixed.iter().all(|f| s.cells.iter().any(|c| (c.x, c.y) == f.0)));
    let mut p = Search { shape: &s, fixed: fix(&s), rng: Rng(rng.next()) }.start();
    let mut e = f64::MAX;
    let mut best: Option<(Shape, Piece, f64)> = None;
    for step in 0..steps {
        if step % 64 == 0 && stop() { break; }
        let temp = hot * (cold / hot).powf(step as f64 / steps as f64);
        let bar = e - temp * ((rng.next() % 1_000_000 + 1) as f64 / 1e6).ln();
        let (mut shape, piece): (Option<Shape>, Piece);
        if (rng.next() % 1000) as f64 / 1000.0 < moves {
            // A smelter moves by a tile or two, or a pair swaps sides; what stood there takes its old place.
            let m = rng.below(k);
            let (x, y) = s.smelters[m];
            let d = D4[rng.below(4)];
            let n = 1 + (rng.below(3) == 0) as i32;
            let (u, v) = (x + d.0 * n, y + d.1 * n);
            if u < 0 || v < 0 || u + 2 > w || v + 2 > h { continue; }
            let inside = |a: i32, b: i32, x: i32, y: i32| a >= x && a < x + 2 && b >= y && b < y + 2;
            let mut taken = vec![];
            for (a, b) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
                let (a, b) = (u + a, v + b);
                if inside(a, b, x, y) { continue; }
                if fixed.iter().any(|f| f.0 == (a, b)) { break; }
                match s.cells.iter().position(|c| (c.x, c.y) == (a, b)) { Some(i) => taken.push(i), None => break }
            }
            if taken.len() != 2 * n as usize { continue; }
            let mut at = s.smelters.clone();
            at[m] = (u, v);
            let t = make(at);
            let mut old = taken.into_iter();
            let source: Vec<usize> = t.cells.iter().map(|c| s.cells.iter().position(|q| (q.x, q.y) == (c.x, c.y)).unwrap_or_else(|| old.next().unwrap())).collect();
            let mut to = vec![0; s.cells.len()];
            for (i, &j) in source.iter().enumerate() { to[j] = i; }
            let mut lanes = p.lanes.clone();
            let mut ok = true;
            for l in &mut lanes {
                l.edge = to[l.edge];
                if !l.inner && !t.edge.contains(&l.edge) { ok = false; }
                if let Some((c, _)) = l.to { match t.sight[l.edge].iter().find(|q| q.0 == to[c]) { Some(&q) => l.to = Some(q), None => ok = false } }
            }
            if !ok { continue; }
            piece = Piece { kind: source.iter().map(|&j| p.kind[j]).collect(), pick: source.iter().map(|&j| p.pick[j]).collect(), lanes };
            shape = Some(t);
        } else {
            let mut q = Search { shape: &s, fixed: fix(&s), rng: Rng(rng.next()) };
            let Some(x) = q.step(&p) else { continue };
            piece = x;
            shape = None;
        }
        let g = {
            let t = shape.as_ref().unwrap_or(&s);
            let f = piece.plan(t).faults;
            if f > bar { continue; }
            f + mul * piece.missing(t, lift)
        };
        if g > bar { continue; }
        if let Some(t) = shape.take() { s = t; }
        p = piece;
        e = g;
        if g == 0.0 {
            let l = (0..4).map(|i| p.speed(&s, 16000, 6000, i + 77)).fold(1.0, f64::min);
            if best.as_ref().is_none_or(|b| l - 1.0 > b.2) {
                let t = make(s.smelters.clone());
                best = Some((t, p.clone(), if l > 0.9995 { l } else { l - 1.0 }));
            }
            if l > 0.9995 { break; }
        }
    }
    best.unwrap_or((s, p, -e - 1.0))
}
