//! Copied from explore/pattern/src/layout.rs (branch claude/bend-pattern, commit b240741).
//! Layouts under the port rules P1-P7, their static checks, power links, and
//! compilation to the simulator.
//!
//! Text format, rows from the top: > ^ < v conveyors, r u l d titanium, S a
//! smelter's lower left tile with s its other tiles, N a node, . empty.
//! Inlets are listed separately as (x, y, item); `auto_inlets` picks them.
use super::sim::*;
use super::trace::{meet, touch};

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum T {
    Empty,
    /// A smelter tile: its index in `smelters`.
    Smelter(u16),
    Belt { rot: u8, ti: bool },
    Node,
}

#[derive(Clone, Debug)]
pub struct Layout {
    pub w: i32,
    pub h: i32,
    pub grid: Vec<T>,
    pub smelters: Vec<(i32, i32)>,
    pub inlets: Vec<(i32, i32, Item)>,
    /// Node links (both ends listed for node-node links), grid node index.
    pub links: Vec<(usize, Target)>,
    pub grid_node: usize,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Target {
    Smelter(usize),
    Node(usize),
}

pub const DX: [i32; 4] = [1, 0, -1, 0];
pub const DY: [i32; 4] = [0, 1, 0, -1];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Class {
    /// Ends in this smelter.
    Feed(usize),
    /// Ends out of the box.
    Out,
    Dead,
}

#[derive(Default, Debug, Clone)]
pub struct Check {
    pub dead: usize,
    pub contaminated: usize,
    pub unfed: usize,
    pub no_out: usize,
    pub unpowered: usize,
    pub bad_inlet: usize,
    pub overloaded_node: usize,
    pub notes: Vec<String>,
}

impl Check {
    pub fn violations(&self) -> usize {
        self.dead + self.contaminated + self.unfed + self.no_out + self.unpowered + self.bad_inlet + self.overloaded_node
    }
}

impl Layout {
    pub fn new(w: i32, h: i32) -> Layout {
        Layout { w, h, grid: vec![T::Empty; (w * h) as usize], smelters: vec![], inlets: vec![], links: vec![], grid_node: 0 }
    }
    pub fn inside(&self, x: i32, y: i32) -> bool {
        x >= 0 && y >= 0 && x < self.w && y < self.h
    }
    pub fn at(&self, x: i32, y: i32) -> T {
        if self.inside(x, y) { self.grid[(y * self.w + x) as usize] } else { T::Empty }
    }
    pub fn set(&mut self, x: i32, y: i32, t: T) {
        let w = self.w;
        self.grid[(y * w + x) as usize] = t;
    }
    pub fn add_smelter(&mut self, x: i32, y: i32) -> usize {
        let k = self.smelters.len();
        self.smelters.push((x, y));
        for dy in 0..2 {
            for dx in 0..2 {
                self.set(x + dx, y + dy, T::Smelter(k as u16));
            }
        }
        k
    }
    pub fn nodes(&self) -> Vec<(i32, i32)> {
        let mut v = vec![];
        for y in 0..self.h {
            for x in 0..self.w {
                if self.at(x, y) == T::Node {
                    v.push((x, y))
                }
            }
        }
        v
    }
    pub fn belt(&self, x: i32, y: i32) -> Option<(u8, bool)> {
        match self.at(x, y) {
            T::Belt { rot, ti } => Some((rot, ti)),
            _ => None,
        }
    }

    pub fn parse(rows: &[&str]) -> Layout {
        let h = rows.len() as i32;
        let w = rows.iter().map(|r| r.chars().count()).max().unwrap() as i32;
        let mut l = Layout::new(w, h);
        for (r, row) in rows.iter().enumerate() {
            let y = h - 1 - r as i32;
            for (x, c) in row.chars().enumerate() {
                let x = x as i32;
                let t = match c {
                    '>' => T::Belt { rot: 0, ti: false },
                    '^' => T::Belt { rot: 1, ti: false },
                    '<' => T::Belt { rot: 2, ti: false },
                    'v' => T::Belt { rot: 3, ti: false },
                    'r' => T::Belt { rot: 0, ti: true },
                    'u' => T::Belt { rot: 1, ti: true },
                    'l' => T::Belt { rot: 2, ti: true },
                    'd' | 'D' => T::Belt { rot: 3, ti: true },
                    'N' => T::Node,
                    _ => continue,
                };
                l.set(x, y, t);
            }
        }
        for (r, row) in rows.iter().enumerate() {
            let y = h - 1 - r as i32;
            for (x, c) in row.chars().enumerate() {
                if c == 'S' {
                    l.add_smelter(x as i32, y);
                }
            }
        }
        l
    }

    /// Rows from the top; inlets shown as c (coal) and a (sand) in a second picture.
    pub fn render(&self) -> Vec<String> {
        let mut out = vec![];
        for y in (0..self.h).rev() {
            let mut s = String::new();
            for x in 0..self.w {
                s.push(match self.at(x, y) {
                    T::Empty => '.',
                    T::Smelter(k) => {
                        if self.smelters[k as usize] == (x, y) { 'S' } else { 's' }
                    }
                    T::Belt { rot, ti } => {
                        if ti { ['r', 'u', 'l', 'd'][rot as usize] } else { ['>', '^', '<', 'v'][rot as usize] }
                    }
                    T::Node => 'N',
                });
            }
            out.push(s);
        }
        out
    }

    /// Ports picture: C coal inlet, A sand inlet, O outlet, N node, # smelter, - other belts.
    pub fn render_ports(&self) -> Vec<String> {
        let mut out = vec![];
        for y in (0..self.h).rev() {
            let mut s = String::new();
            for x in 0..self.w {
                let inlet = self.inlets.iter().find(|i| i.0 == x && i.1 == y);
                s.push(match (inlet, self.at(x, y)) {
                    (Some(i), _) => if i.2 == Item::Coal { 'C' } else { 'A' },
                    (_, T::Belt { rot, .. }) => {
                        if !self.inside(x + DX[rot as usize], y + DY[rot as usize]) { 'O' } else { '-' }
                    }
                    (_, T::Smelter(_)) => '#',
                    (_, T::Node) => 'N',
                    _ => '.',
                });
            }
            out.push(s);
        }
        out
    }

    /// Where each belt's items end up.
    pub fn classify(&self) -> Vec<Class> {
        let n = (self.w * self.h) as usize;
        let mut class = vec![Class::Dead; n];
        let mut known = vec![false; n];
        for start in 0..n {
            if known[start] || !matches!(self.grid[start], T::Belt { .. }) {
                continue;
            }
            let mut path = vec![];
            let mut seen = std::collections::HashSet::new();
            let (mut x, mut y) = (start as i32 % self.w, start as i32 / self.w);
            let result;
            loop {
                let i = (y * self.w + x) as usize;
                if known[i] {
                    result = class[i];
                    break;
                }
                if !seen.insert(i) {
                    result = Class::Dead;
                    break;
                }
                path.push(i);
                let (rot, _) = self.belt(x, y).unwrap();
                let (fx, fy) = (x + DX[rot as usize], y + DY[rot as usize]);
                if !self.inside(fx, fy) {
                    result = Class::Out;
                    break;
                }
                match self.at(fx, fy) {
                    T::Smelter(k) => {
                        result = Class::Feed(k as usize);
                        break;
                    }
                    T::Belt { rot: r2, .. } => {
                        if (rot as i32 - r2 as i32).abs() == 2 {
                            result = Class::Dead;
                            break;
                        }
                        x = fx;
                        y = fy;
                    }
                    _ => {
                        result = Class::Dead;
                        break;
                    }
                }
            }
            for i in path {
                class[i] = result;
                known[i] = true;
            }
        }
        class
    }

    /// Directions an inlet at (x, y) can be fed from: Some(side) with side=false
    /// for from behind. None if not on the edge or only the front faces out.
    pub fn feed_side(&self, x: i32, y: i32) -> Option<bool> {
        let (rot, _) = self.belt(x, y)?;
        let mut best = None;
        for d in 0..4 {
            if self.inside(x + DX[d], y + DY[d]) {
                continue;
            }
            // The item moves opposite to d.
            match meet(0, ((d + 2) % 4) as i32, rot as i32) {
                Exit::Into { side: false, .. } => return Some(false),
                Exit::Into { side: true, .. } => best = Some(true),
                _ => {}
            }
        }
        best
    }

    /// For each smelter, the feeding trees and the tiles on the edge that can be inlets.
    pub fn feed_trees(&self, class: &[Class]) -> Vec<Vec<Vec<(i32, i32)>>> {
        let mut trees: Vec<Vec<Vec<(i32, i32)>>> = vec![vec![]; self.smelters.len()];
        // Root of each feed belt: follow to the last belt before the smelter.
        let mut root_of = std::collections::HashMap::new();
        for y in 0..self.h {
            for x in 0..self.w {
                let i = (y * self.w + x) as usize;
                if let Class::Feed(k) = class[i] {
                    let (mut cx, mut cy) = (x, y);
                    loop {
                        let (rot, _) = self.belt(cx, cy).unwrap();
                        let (fx, fy) = (cx + DX[rot as usize], cy + DY[rot as usize]);
                        if matches!(self.at(fx, fy), T::Smelter(_)) {
                            break;
                        }
                        cx = fx;
                        cy = fy;
                    }
                    let key = (k, cx, cy);
                    let n = root_of.len();
                    let t = *root_of.entry(key).or_insert(n);
                    let _ = t;
                    if self.feed_side(x, y).is_some() {
                        trees[k].push(vec![]);
                        let last = trees[k].len() - 1;
                        trees[k][last].push((cx, cy));
                        trees[k][last].push((x, y));
                    }
                }
            }
        }
        // Merge per root: entries are [root, candidate].
        let mut out: Vec<Vec<Vec<(i32, i32)>>> = vec![vec![]; self.smelters.len()];
        for k in 0..self.smelters.len() {
            let mut roots: Vec<(i32, i32)> = vec![];
            for e in &trees[k] {
                let r = e[0];
                let idx = match roots.iter().position(|&q| q == r) {
                    Some(i) => i,
                    None => {
                        roots.push(r);
                        out[k].push(vec![]);
                        roots.len() - 1
                    }
                };
                out[k][idx].push(e[1]);
            }
        }
        out
    }

    /// Give each smelter a coal and a sand inlet: different trees when it has two
    /// or more, otherwise two tiles of one tree (a mixed belt).
    pub fn auto_inlets(&mut self) -> bool {
        let class = self.classify();
        let trees = self.feed_trees(&class);
        self.inlets.clear();
        let mut ok = true;
        for k in 0..self.smelters.len() {
            let t = &trees[k];
            if t.len() >= 2 {
                // Prefer inlets fed from behind; sand gets the first tree.
                let pick = |v: &Vec<(i32, i32)>| *v.iter().find(|p| self.feed_side(p.0, p.1) == Some(false)).unwrap_or(&v[0]);
                let (a, b) = (pick(&t[0]), pick(&t[1]));
                self.inlets.push((a.0, a.1, Item::Sand));
                self.inlets.push((b.0, b.1, Item::Coal));
            } else if t.len() == 1 && t[0].len() >= 2 {
                self.inlets.push((t[0][0].0, t[0][0].1, Item::Sand));
                self.inlets.push((t[0][1].0, t[0][1].1, Item::Coal));
            } else {
                ok = false;
            }
        }
        ok
    }

    pub fn check(&self) -> Check {
        let mut c = Check::default();
        let class = self.classify();
        let idx = |x: i32, y: i32| (y * self.w + x) as usize;
        for y in 0..self.h {
            for x in 0..self.w {
                if let T::Belt { .. } = self.at(x, y) {
                    if class[idx(x, y)] == Class::Dead {
                        c.dead += 1;
                    }
                }
            }
        }
        let mut has_out = vec![false; self.smelters.len()];
        for (k, &(sx, sy)) in self.smelters.iter().enumerate() {
            for (bx, by) in ring(sx, sy) {
                if let Some((rot, _)) = self.belt(bx, by) {
                    let r = touch(sx, sy, bx, by).unwrap();
                    if meet(0, r, rot as i32) != Exit::Wall {
                        if class[idx(bx, by)] == Class::Out {
                            has_out[k] = true;
                        } else {
                            c.contaminated += 1;
                        }
                    }
                }
            }
        }
        c.no_out = has_out.iter().filter(|h| !**h).count();
        let mut coal = vec![0; self.smelters.len()];
        let mut sand = vec![0; self.smelters.len()];
        for &(x, y, it) in &self.inlets {
            if !self.inside(x, y) || self.feed_side(x, y).is_none() {
                c.bad_inlet += 1;
                continue;
            }
            match class[idx(x, y)] {
                Class::Feed(k) => {
                    if it == Item::Coal { coal[k] += 1 } else { sand[k] += 1 }
                }
                _ => c.bad_inlet += 1,
            }
        }
        c.unfed = (0..self.smelters.len()).filter(|&k| coal[k] == 0 || sand[k] == 0).count();
        let (powered, over) = self.power();
        c.unpowered = powered.iter().filter(|p| !**p).count();
        c.overloaded_node = over;
        c
    }

    /// P5 as a graph: vertices are nodes and smelters. Edges: node-node links listed
    /// on both sides, node-smelter links, and touching (node-node, node-smelter;
    /// two smelters do not connect). The grid takes one of the grid node's 10 links.
    /// Returns which smelters are in the grid's component, and nodes over 10 links.
    pub fn power(&self) -> (Vec<bool>, usize) {
        let nodes = self.nodes();
        let ns = nodes.len();
        let mut powered = vec![false; self.smelters.len()];
        if ns == 0 {
            return (powered, 0);
        }
        let g = self.grid_node.min(ns - 1);
        let mut count = vec![0usize; ns];
        count[g] += 1;
        let mut listed = std::collections::HashSet::new();
        for &(n, t) in &self.links {
            count[n] += 1;
            if let Target::Node(m) = t {
                listed.insert((n, m));
            }
        }
        let over = count.iter().filter(|&&c| c > 10).count();
        let mut adj: Vec<Vec<usize>> = vec![vec![]; ns + self.smelters.len()];
        let mut edge = |a: usize, b: usize, adj: &mut Vec<Vec<usize>>| {
            adj[a].push(b);
            adj[b].push(a);
        };
        for &(n, t) in &self.links {
            match t {
                Target::Node(m) => {
                    if listed.contains(&(m, n)) && node_range(nodes[n], nodes[m]) {
                        edge(n, m, &mut adj)
                    }
                }
                Target::Smelter(k) => {
                    if smelter_range(nodes[n], self.smelters[k]) {
                        edge(n, ns + k, &mut adj)
                    }
                }
            }
        }
        for n in 0..ns {
            for m in 0..ns {
                if n < m && (nodes[n].0 - nodes[m].0).abs() + (nodes[n].1 - nodes[m].1).abs() == 1 {
                    edge(n, m, &mut adj)
                }
            }
            for (k, &(sx, sy)) in self.smelters.iter().enumerate() {
                if touch(sx, sy, nodes[n].0, nodes[n].1).is_some() {
                    edge(n, ns + k, &mut adj)
                }
            }
        }
        if count[g] > 10 {
            return (powered, over);
        }
        let mut on = vec![false; adj.len()];
        on[g] = true;
        let mut stack = vec![g];
        while let Some(v) = stack.pop() {
            for &u in &adj[v] {
                if !on[u] {
                    on[u] = true;
                    stack.push(u);
                }
            }
        }
        for k in 0..self.smelters.len() {
            powered[k] = on[ns + k];
        }
        // A node over its limit is a violation even if not needed.
        (powered, over)
    }

    /// Greedy links: grow the grid's component from the grid node, each step adding
    /// the in-range link (node-node, both sides listed, or node-smelter, from either a
    /// powered node or an unpowered node to a powered smelter) that powers the most
    /// new smelters. At most 10 links a node, the grid's included.
    pub fn auto_power(&mut self) -> bool {
        self.links.clear();
        let nodes = self.nodes();
        let ns = nodes.len();
        if ns == 0 {
            return self.smelters.is_empty();
        }
        let reach = |n: (i32, i32)| self.smelters.iter().filter(|&&s| smelter_range(n, s)).count();
        let g = (0..ns).max_by_key(|&i| (reach(nodes[i]), usize::MAX - i)).unwrap();
        self.grid_node = g;
        let mut count = vec![0usize; ns];
        count[g] = 1;
        // Phase 1: a tree over the nodes from the grid node (touching or linked).
        let mut on = vec![false; ns];
        on[g] = true;
        let mut queue = std::collections::VecDeque::from([g]);
        while let Some(n) = queue.pop_front() {
            for m in 0..ns {
                if on[m] {
                    continue;
                }
                let touching = (nodes[n].0 - nodes[m].0).abs() + (nodes[n].1 - nodes[m].1).abs() == 1;
                if touching {
                    on[m] = true;
                    queue.push_back(m);
                } else if node_range(nodes[n], nodes[m]) && count[n] < 9 && count[m] < 9 {
                    on[m] = true;
                    count[n] += 1;
                    count[m] += 1;
                    self.links.push((n, Target::Node(m)));
                    self.links.push((m, Target::Node(n)));
                    queue.push_back(m);
                }
            }
        }
        // Phase 2: each smelter not yet powered to the in-range node with most room.
        let (powered, _) = self.power();
        for k in 0..self.smelters.len() {
            if powered[k] {
                continue;
            }
            let best = (0..ns).filter(|&n| on[n] && count[n] < 10 && smelter_range(nodes[n], self.smelters[k])).min_by_key(|&n| count[n]);
            if let Some(n) = best {
                count[n] += 1;
                self.links.push((n, Target::Smelter(k)));
            }
        }
        // Phase 3: greedy, for what is left (bridges through smelters).
        loop {
            let (powered, _) = self.power();
            if powered.iter().all(|p| *p) {
                return true;
            }
            let base = powered.iter().filter(|p| **p).count();
            // Which nodes are on: probe by the component through power() on a copy.
            let mut best: Option<(usize, Vec<(usize, Target)>)> = None;
            let mut candidates: Vec<Vec<(usize, Target)>> = vec![];
            for n in 0..ns {
                if count[n] >= 10 {
                    continue;
                }
                for k in 0..self.smelters.len() {
                    if smelter_range(nodes[n], self.smelters[k]) && !self.links.contains(&(n, Target::Smelter(k))) {
                        candidates.push(vec![(n, Target::Smelter(k))]);
                    }
                }
                for m in 0..ns {
                    if m != n && count[m] < 10 && node_range(nodes[n], nodes[m]) && !self.links.contains(&(n, Target::Node(m))) {
                        candidates.push(vec![(n, Target::Node(m)), (m, Target::Node(n))]);
                    }
                }
            }
            for c in candidates {
                let len = self.links.len();
                self.links.extend(c.iter().copied());
                let (p, _) = self.power();
                let gain = p.iter().filter(|x| **x).count();
                self.links.truncate(len);
                if gain > base && best.as_ref().map_or(true, |b| gain > b.0) {
                    best = Some((gain, c));
                }
            }
            match best {
                Some((_, c)) => {
                    for &(n, _) in &c {
                        count[n] += 1;
                    }
                    self.links.extend(c);
                }
                None => {
                    // Try two-step bridges: link a node-node pair that gains nothing yet.
                    return false;
                }
            }
        }
    }


    /// The tight box of the tiles.
    pub fn tight(&self) -> (i32, i32, i32, i32) {
        let (mut x0, mut y0, mut x1, mut y1) = (i32::MAX, i32::MAX, -1, -1);
        for y in 0..self.h {
            for x in 0..self.w {
                if self.at(x, y) != T::Empty {
                    x0 = x0.min(x);
                    y0 = y0.min(y);
                    x1 = x1.max(x);
                    y1 = y1.max(y);
                }
            }
        }
        (x0, y0, x1, y1)
    }

    pub fn cost(&self) -> usize {
        let mut c = 55 * self.smelters.len();
        for t in &self.grid {
            c += match t {
                T::Belt { ti: false, .. } => 1,
                T::Belt { ti: true, .. } => 3,
                T::Node => 8,
                _ => 0,
            }
        }
        c
    }

    /// Cell order: smelters, then belts row by row, then nodes. `shuffle` permutes
    /// the belts and smelters (to test that the order does not matter).
    pub fn compile(&self, timing: Timing, shuffle: u64) -> (Machine, Vec<usize>) {
        let mut tiles: Vec<(i32, i32)> = self.smelters.clone();
        for y in 0..self.h {
            for x in 0..self.w {
                if let T::Belt { .. } = self.at(x, y) {
                    tiles.push((x, y));
                }
            }
        }
        if shuffle != 0 {
            let mut seed = shuffle;
            for i in (1..tiles.len()).rev() {
                seed = seed.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
                let j = ((seed >> 33) % (i as u64 + 1)) as usize;
                tiles.swap(i, j);
            }
        }
        let mut index = std::collections::HashMap::new();
        for (i, &(x, y)) in tiles.iter().enumerate() {
            match self.at(x, y) {
                T::Smelter(k) => {
                    let (sx, sy) = self.smelters[k as usize];
                    for dy in 0..2 {
                        for dx in 0..2 {
                            index.insert((sx + dx, sy + dy), i);
                        }
                    }
                }
                _ => {
                    index.insert((x, y), i);
                }
            }
        }
        let (powered, _) = self.power();
        let mut parts = vec![];
        for &(x, y) in &tiles {
            match self.at(x, y) {
                T::Smelter(k) => {
                    let (sx, sy) = self.smelters[k as usize];
                    let mut outs = vec![];
                    for &(bx, by) in &tiles {
                        if let Some((rot, _)) = self.belt(bx, by) {
                            if let Some(r) = touch(sx, sy, bx, by) {
                                let e = meet(index[&(bx, by)], r, rot as i32);
                                if e != Exit::Wall {
                                    outs.push(e)
                                }
                            }
                        }
                    }
                    parts.push(Part::Oven { powered: powered[k as usize], outs });
                }
                T::Belt { rot, ti } => {
                    let speed = if ti { titanium_speed() } else { conveyor_speed() };
                    let (fx, fy) = (x + DX[rot as usize], y + DY[rot as usize]);
                    let p = if !self.inside(fx, fy) {
                        Part::Track { speed, exit: Exit::Sink, aligned: false }
                    } else {
                        match self.at(fx, fy) {
                            T::Smelter(_) => Part::Track { speed, exit: Exit::Into { cell: index[&(fx, fy)], side: false }, aligned: false },
                            T::Belt { rot: r2, .. } => {
                                let e = meet(index[&(fx, fy)], rot as i32, r2 as i32);
                                Part::Track { speed, exit: e, aligned: matches!(e, Exit::Into { side: false, .. }) }
                            }
                            _ => Part::Track { speed, exit: Exit::Wall, aligned: false },
                        }
                    };
                    parts.push(p);
                }
                _ => unreachable!(),
            }
        }
        // Rates: each smelter needs 1 coal / 40 ticks and 1 sand / 20 ticks, split
        // evenly among its inlets of that item.
        let class = self.classify();
        let mut feeds = vec![];
        for &(x, y, item) in &self.inlets {
            let Class::Feed(k) = class[(y * self.w + x) as usize] else { continue };
            let n = self
                .inlets
                .iter()
                .filter(|i| i.2 == item && class[(i.1 * self.w + i.0) as usize] == Class::Feed(k))
                .count() as u64;
            let den = if item == Item::Coal { 40 } else { 20 } * n;
            feeds.push(Feed { port: index[&(x, y)], item, num: 1, den, side: self.feed_side(x, y).unwrap_or(false) });
        }
        let order = (0..tiles.len()).collect();
        (Machine { parts, feeds, timing }, order)
    }
}

/// The eight tiles around a smelter.
pub fn ring(sx: i32, sy: i32) -> Vec<(i32, i32)> {
    vec![(sx + 2, sy), (sx + 2, sy + 1), (sx, sy + 2), (sx + 1, sy + 2), (sx - 1, sy), (sx - 1, sy + 1), (sx, sy - 1), (sx + 1, sy - 1)]
}

/// Distance in half tiles from a point at 2n+1 to a block spanning [2s, 2s+2size].
fn reach(n: i32, s: i32, size: i32) -> i32 {
    let c = 2 * n + 1;
    (2 * s - c).max(0) + (c - (2 * s + 2 * size)).max(0)
}
/// Laser range 6 tiles from the node's centre to the target's edge, exclusive.
pub fn smelter_range(n: (i32, i32), s: (i32, i32)) -> bool {
    let (a, b) = (reach(n.0, s.0, 2), reach(n.1, s.1, 2));
    a * a + b * b < 144
}
pub fn node_range(n: (i32, i32), m: (i32, i32)) -> bool {
    let (a, b) = (reach(n.0, m.0, 1), reach(n.1, m.1, 1));
    a * a + b * b < 144
}

pub struct Verdict {
    pub ok: bool,
    pub start: u64,
    pub period: u64,
    pub silicon: u64,
    pub coal: u64,
    pub sand: u64,
    pub fault: bool,
    pub ticks: u64,
}

/// Runs until the whole state repeats (Brent), then measures one period.
/// ok: no fault, and per period k crafts per 40 ticks with matching feeds.
pub fn verify(l: &Layout, timing: Timing, shuffle: u64, max_ticks: u64) -> Verdict {
    let (m, order) = l.compile(timing, shuffle);
    let k = l.smelters.len() as u64;
    let mut tort = m.start(order);
    let mut hare = tort.clone();
    m.step(&mut hare);
    let (mut power, mut lam, mut t) = (1u64, 1u64, 1u64);
    while tort != hare {
        if power == lam {
            tort = hare.clone();
            power *= 2;
            lam = 0;
        }
        m.step(&mut hare);
        lam += 1;
        t += 1;
        if t > max_ticks || hare.fault {
            return Verdict { ok: false, start: t, period: 0, silicon: 0, coal: 0, sand: 0, fault: hare.fault, ticks: t };
        }
    }
    let (mut si, mut co, mut sa) = (0, 0, 0);
    let mut s = hare.clone();
    for _ in 0..lam {
        let r = m.step(&mut s);
        si += r.silicon;
        co += r.fed[0];
        sa += r.fed[1];
    }
    let ok = !s.fault && si * 40 == k * lam && co * 40 == k * lam && sa * 20 == k * lam;
    Verdict { ok, start: t, period: lam, silicon: si, coal: co, sand: sa, fault: s.fault, ticks: t + lam }
}
