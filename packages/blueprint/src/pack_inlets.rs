//! `fullInlet`, `inletsPacked` and `packInlets` (gen/blueprint.js ~3515–4195).

use std::collections::{HashMap, HashSet};

use indexmap::IndexMap;
use serde_json::Value;

use crate::consts::{
    BUS_MAX, BUS_MAX_PHASE, DIRS, DUCT_MAX, L, MAX_LINKS, PHASE, R, RANGE, SCHEM_MAX, SERPULO_BRIDGE, SIDES, U,
};
use crate::fixtures::{arg, arg_or_default, arg_truthy, encode, undefined};
use crate::js::{self, Truthy};
use crate::registry::Outcome;
use crate::shared::belt_for;
use crate::types::{Config, Lay, Port, Pt, Rates, Tile};

/// `fullInlet(p, capacity)`: a phase conveyor (or duct) inlet running at exactly its capacity.
pub fn full_inlet(p: &Port, capacity: f64) -> bool {
    (p.rate - capacity).abs() <= 1e-9
}

/// `inletsPacked(lay)`: every item group fits its inlets, with at most one partial inlet.
/// A phase conveyor can bring 30 items/s to an inlet, even when the factory fans that out over
/// several slower belts; never sum the labels unless the schematic also routes them.
pub fn inlets_packed(lay: &Lay) -> bool {
    let capacity = if lay.ports.erekir() { DUCT_MAX } else { BUS_MAX_PHASE };
    lay.ports.items.values().all(|ps| {
        ps.iter().all(|p| p.rate <= capacity + 1e-9) && ps.iter().filter(|p| !full_inlet(p, capacity)).count() <= 1
    })
}

/// The layout with each item's part-full inlets merged into one, or nothing if they can't be.
/// Every purpose-built module goes through this: whoever builds it connects each inlet by hand.
pub fn single_inlets(lay: Lay) -> Option<Lay> {
    let merged = if inlets_packed(&lay) {
        lay
    } else {
        let raw = Rates::new();
        let merged = pack_inlets(&lay, false, &raw)
            .or_else(|| lay.ports.excess.is_none().then(|| pack_inlets(&lay, true, &raw)).flatten())?;
        (merged.width.max(merged.height) <= SCHEM_MAX).then_some(merged)?
    };
    feeds_reach_inlets(&merged).then_some(merged)
}

/// Whether the tile outside every inlet, where the supplier's last belt stands, is free. The
/// merger may route a bridge there, and then nobody can connect that inlet by hand.
fn feeds_reach_inlets(lay: &Lay) -> bool {
    if lay.ports.erekir() {
        return true;
    }
    let mut taken: HashSet<Pt> = HashSet::new();
    for t in &lay.tiles {
        let off = js::lo(t.size);
        for a in 0..t.size {
            for b in 0..t.size {
                taken.insert([t.x + a - off, t.y + b - off]);
            }
        }
    }
    lay.ports.items.values().flatten().all(|p| {
        let Some(d) = SIDES.iter().position(|s| *s == p.from) else { return true };
        !taken.contains(&step1(p.at, d as i32))
    })
}

/// `step([x, y], dir, d)`. A `dir` of -1 (an `angle` that found no direction) panics where the
/// JS would throw a TypeError on `dirs[-1][0]`.
fn step(p: Pt, dir: i32, d: i32) -> Pt {
    let v = DIRS[dir as usize];
    [p[0] + d * v[0], p[1] + d * v[1]]
}

fn step1(p: Pt, dir: i32) -> Pt {
    step(p, dir, 1)
}

/// `angle(p, q)`: the axis direction from `p` to `q`, or -1.
fn angle(p: Pt, q: Pt) -> i32 {
    let (sx, sy) = ((q[0] - p[0]).signum(), (q[1] - p[1]).signum());
    DIRS.iter()
        .position(|d| d[0] == sx && d[1] == sy)
        .map_or(-1, |i| i as i32)
}

fn manhattan(a: Pt, b: Pt) -> i32 {
    (a[0] - b[0]).abs() + (a[1] - b[1]).abs()
}

/// `near(p, f)`: does any orthogonal neighbour satisfy `f(q, side)`?
fn near(p: Pt, mut f: impl FnMut(Pt, i32) -> bool) -> bool {
    (0..4).any(|d| f(step1(p, d), d))
}

/// `cells(p, n)`: the `n × n` square with lower-left corner `p`.
fn cells(p: Pt, n: i32) -> Vec<Pt> {
    (0..n * n).map(|i| [p[0] + i % n, p[1] + i / n]).collect()
}

/// `bridgeLink(p, rot, map)`: the first of the next four cells along `rot` that `map` holds.
fn bridge_link<V>(p: Pt, rot: i32, map: &HashMap<Pt, V>) -> Option<Pt> {
    (1..=4).map(|d| step(p, rot, d)).find(|k| map.contains_key(k))
}

fn point_config(from: Pt, to: Pt) -> Config {
    Config {
        point: Some([to[0] - from[0], to[1] - from[1]]),
        ..Default::default()
    }
}

/// `{port, back}`: an inlet to feed and the cell its supply must reach.
#[derive(Clone, Debug)]
struct Child {
    port: Port,
    back: Pt,
}

/// A splitter face `{base, d, at}`.
#[derive(Clone, Copy, Debug)]
struct Face {
    base: Pt,
    d: i32,
    at: Pt,
}

/// A splitNativeFive arm `{at, out}`.
#[derive(Clone, Copy, Debug)]
struct Arm {
    at: Pt,
    out: i32,
}

/// The remainder tail of `split`.
struct Tail {
    f: usize,
    start: Pt,
    end: Option<Pt>,
    back: Pt,
}

type Groups = IndexMap<String, Vec<Port>>;

/// Serpulo's bridge search visits each cell at most once, independent of
/// approach direction. Out-of-bounds cells are never queued, so they don't
/// need marks. Keep the sparse search for native ducts and oversized bounds.
enum LegSeen {
    Dense { origin: Pt, width: usize, height: usize, marks: Vec<u8> },
    Sparse(HashSet<(Pt, i32)>),
}

impl LegSeen {
    fn new(bounds: [i32; 4], from: Pt, native: bool) -> Self {
        let [x0, y0, x1, y1] = bounds;
        let width = i64::from(x1) - i64::from(x0) + 1;
        let height = i64::from(y1) - i64::from(y0) + 1;
        if !native && (1..=128).contains(&width) && (1..=128).contains(&height) {
            let (width, height) = (width as usize, height as usize);
            let mut seen = Self::Dense { origin: [x0, y0], width, height, marks: vec![0; width * height] };
            seen.insert(from, -2);
            seen
        } else {
            Self::Sparse(HashSet::from([(from, -2)]))
        }
    }

    fn insert(&mut self, p: Pt, dir: i32) -> bool {
        match self {
            Self::Dense { origin, width, height, marks } => {
                let x = (p[0] as u32).wrapping_sub(origin[0] as u32) as usize;
                let y = (p[1] as u32).wrapping_sub(origin[1] as u32) as usize;
                x < *width && y < *height && std::mem::replace(&mut marks[x + y * *width], 1) == 0
            }
            Self::Sparse(seen) => seen.insert((p, dir)),
        }
    }
}

/// Most Serpulo queries are close to the schematic; keep those cells in a
/// flat grid and preserve sparse storage for any coordinates outside it.
#[derive(Clone)]
struct CellMap<T> {
    width: usize,
    height: usize,
    dense: Vec<Option<T>>,
    sparse: HashMap<Pt, T>,
}

impl<T> CellMap<T> {
    // The leg bounds already include a margin of nine. Include their neighbours.
    const PAD: i32 = 10;

    fn new(lay: &Lay, native: bool) -> Self {
        let (width, height) = if !native && (1..=128).contains(&lay.width) && (1..=128).contains(&lay.height) {
            ((lay.width + 2 * Self::PAD) as usize, (lay.height + 2 * Self::PAD) as usize)
        } else {
            (0, 0)
        };
        Self { width, height, dense: (0..width * height).map(|_| None).collect(), sparse: HashMap::new() }
    }

    fn index(&self, p: Pt) -> Option<usize> {
        let x = p[0].wrapping_add(Self::PAD) as usize;
        let y = p[1].wrapping_add(Self::PAD) as usize;
        (x < self.width && y < self.height).then(|| x + y * self.width)
    }

    fn get(&self, &p: &Pt) -> Option<&T> {
        match self.index(p) {
            Some(i) => self.dense[i].as_ref(),
            None => self.sparse.get(&p),
        }
    }

    fn contains(&self, p: &Pt) -> bool {
        self.get(p).is_some()
    }

    fn insert(&mut self, p: Pt, value: T) {
        match self.index(p) {
            Some(i) => self.dense[i] = Some(value),
            None => { self.sparse.insert(p, value); }
        }
    }

    fn remove(&mut self, &p: &Pt) {
        match self.index(p) {
            Some(i) => self.dense[i] = None,
            None => { self.sparse.remove(&p); }
        }
    }

    fn iter(&self) -> impl Iterator<Item = (Pt, &T)> {
        self.sparse.iter().map(|(&p, v)| (p, v)).chain(
            self.dense.iter().enumerate().filter_map(|(i, v)| {
                let v = v.as_ref()?;
                Some(([(i % self.width) as i32 - Self::PAD, (i / self.width) as i32 - Self::PAD], v))
            }),
        )
    }
}

/// The closure state of `packInlets`.
///
/// `tiles` holds `lay.tiles` (indices `0..base`) followed by `additions`, so an addition's index
/// is `base + i` and `rollback(n)` truncates. `occupied` maps a cell to a tile index. Mutating a
/// tile "through the map" (`t.rot = ...`, `crossing.block = 'junction'`) edits `tiles[i]`, which
/// may be one of the copied `lay.tiles`: the JS mutates its argument's tile there, and the output
/// includes that tile, so editing our copy gives the same result.
struct Packer<'a> {
    lay: &'a Lay,
    raw: &'a Rates,
    native: bool,
    cap: f64,
    search_budget: f64,
    base: usize,
    tiles: Vec<Tile>,
    occupied: CellMap<usize>,
    reserved: CellMap<()>,
    native_hops: bool,
    long_spur: bool,
    cur_res: Option<String>,
}

impl Packer<'_> {
    fn placed_at(&self, p: Pt) -> Option<usize> {
        self.occupied.get(&p).copied()
    }

    fn clear(&self, p: Pt) -> bool {
        !self.reserved.contains(&p) && self.placed_at(p).is_none()
    }

    fn is_node(&self, t: usize) -> bool {
        let b = &self.tiles[t].block;
        b == "power-node" || b == "power-node-large" || b == "beam-node"
    }

    fn additions_len(&self) -> usize {
        self.tiles.len() - self.base
    }

    fn add(&mut self, p: Pt, block: &str, rot: i32, config: Option<Config>, size: i32) {
        let t = Tile {
            block: block.into(),
            x: p[0],
            y: p[1],
            rot,
            size,
            config,
            res: self.cur_res.clone(),
            ..Default::default()
        };
        let i = self.tiles.len();
        for q in cells(p, size) {
            self.occupied.insert(q, i);
        }
        self.tiles.push(t);
    }

    fn rollback(&mut self, n: usize) {
        while self.additions_len() > n {
            let t = self.tiles.pop().unwrap();
            for q in cells([t.x, t.y], t.size) {
                self.occupied.remove(&q);
            }
        }
    }

    fn back(&self, p: &Port) -> Pt {
        let t = &self.tiles[self.placed_at(p.at).expect("JS: occupied.get(key(p.at)) is undefined")];
        step1(p.at, (t.rot + 2) % 4)
    }

    fn can_spill(&self, t: Option<usize>, side: i32) -> bool {
        let Some(i) = t else { return false };
        let t = &self.tiles[i];
        let b = t.block.as_str();
        if self.is_node(i) || b.contains("conduit") || b.contains("liquid-router") || b.starts_with("overdrive-") {
            return false;
        }
        if b == SERPULO_BRIDGE {
            return t.point().is_none()
                || t.res.is_some() && self.cur_res.is_some() && t.res.as_deref() != self.cur_res.as_deref();
        }
        if b == PHASE {
            return t.point().is_none();
        }
        if matches!(b, "conveyor" | "titanium-conveyor" | "duct" | "armored-duct") {
            return t.rot == (side + 2) % 4;
        }
        true
    }

    /// `[...occupied].filter(([, t]) => t.block === 'duct-bridge')` as cell → (tile xy, rot).
    fn existing_bridges(&self) -> HashMap<Pt, (Pt, i32)> {
        self.occupied
            .iter()
            .filter(|(_, &i)| self.tiles[i].block == "duct-bridge")
            .map(|(k, &i)| (k, ([self.tiles[i].x, self.tiles[i].y], self.tiles[i].rot)))
            .collect()
    }

    /// `nativeBridgePlan(path, end)`: the duct bridges a native hop route needs (cell → rot), or
    /// `None` when a new or existing bridge would link to the wrong partner.
    fn native_bridge_plan(&self, path: &[Pt], end: Pt) -> Option<HashMap<Pt, i32>> {
        let existing = self.existing_bridges();
        let mut expected: HashMap<Pt, Option<Pt>> = existing
            .iter()
            .map(|(k, &(p, rot))| (*k, bridge_link(p, rot, &existing)))
            .collect();
        let mut new_bridges: HashMap<Pt, (Pt, i32)> = HashMap::new();
        let mut i = 0;
        while i + 1 < path.len() {
            let (p, q) = (path[i], path[i + 1]);
            let dir = angle(p, q);
            if step1(p, dir) == q {
                i += 1;
                continue;
            }
            new_bridges.insert(p, (p, dir));
            new_bridges.insert(q, (q, angle(q, path.get(i + 2).copied().unwrap_or(end))));
            expected.insert(p, Some(q));
            expected.insert(q, None);
            i += 1;
        }
        let mut all = existing;
        all.extend(new_bridges.iter().map(|(k, v)| (*k, *v)));
        for (k, &(p, rot)) in &all {
            if bridge_link(p, rot, &all) != expected.get(k).copied().flatten() {
                return None;
            }
        }
        Some(new_bridges.into_iter().map(|(k, (_, rot))| (k, rot)).collect())
    }

    /// `ok(p, start, end)` inside `leg`.
    #[allow(clippy::too_many_arguments)]
    fn leg_ok(&self, p: Pt, start: bool, end: bool, source: Pt, receive: Pt, bounds: [i32; 4]) -> bool {
        let [x0, y0, x1, y1] = bounds;
        p[0] >= x0
            && p[0] <= x1
            && p[1] >= y0
            && p[1] <= y1
            && self.placed_at(p).is_none()
            && (end || !self.reserved.contains(&p))
            && !near(p, |q, side| {
                !(start && self.placed_at(q) == self.placed_at(source) || end && q == receive)
                    && if end && !self.native {
                        self.reserved.contains(&q) || self.placed_at(q).is_some_and(|t| !self.is_node(t))
                    } else {
                        self.can_spill(self.placed_at(q), side)
                    }
            })
    }

    /// `leg(source, from, goal, receive, bounds, fast, linkToPort, continuous)`: a bridge leg
    /// never visits another inlet or uses a tile that could accept unrelated factory items. The
    /// open end may only dump into the receiver.
    #[allow(clippy::too_many_arguments)]
    fn leg(
        &mut self,
        source: Pt,
        from: Pt,
        goal: Pt,
        receive: Pt,
        bounds: [i32; 4],
        fast: bool,
        link_to_port: bool,
        continuous: bool,
    ) -> Option<Vec<Pt>> {
        let native = self.native;
        if from == goal {
            return (native
                && self.leg_ok(from, true, false, source, receive, bounds)
                && self.leg_ok(goal, false, true, source, receive, bounds))
            .then(|| vec![goal]);
        }
        if !self.leg_ok(from, true, false, source, receive, bounds)
            || !link_to_port && !self.leg_ok(goal, false, true, source, receive, bounds)
        {
            return None;
        }
        // (p, prev, hop)
        let mut queue: Vec<(Pt, Option<usize>, bool)> = vec![(from, None, false)];
        // JS quirk: `seen` starts with the plain key of `from`, but with nativeHops every later
        // state is `key:dir` or `key:-`, so `from` can be visited again. -2 marks a plain key.
        let mut seen = LegSeen::new(bounds, from, native);
        let to = angle(goal, receive);
        let back_dir = angle(from, source);
        let mut qi = 0;
        while qi < queue.len() {
            self.search_budget -= 1.0;
            if self.search_budget < 0.0 {
                return None;
            }
            let (vp, vprev, vhop) = queue[qi];
            for dir in 0..4 {
                let nmax = if native {
                    if self.native_hops && (continuous || !vhop) {
                        4
                    } else {
                        1
                    }
                } else if fast {
                    12
                } else {
                    4
                };
                for n in (1..=nmax).rev() {
                    if vprev.is_none() && dir == back_dir
                        || native
                            && n > 1
                            && (self.placed_at(step1(vp, dir)).is_none()
                                || vprev.is_some_and(|pi| dir == angle(vp, queue[pi].0)))
                    {
                        continue;
                    }
                    let q = step(vp, dir, n);
                    if q == goal {
                        if !link_to_port && to == (dir + 2) % 4 {
                            continue;
                        }
                        let mut route = vec![goal];
                        let mut s = Some(qi);
                        while let Some(si) = s {
                            route.insert(0, queue[si].0);
                            s = queue[si].1;
                        }
                        let unique: HashSet<Pt> = route.iter().copied().collect();
                        if unique.len() != route.len()
                            || !link_to_port
                                && route[..route.len().saturating_sub(2)]
                                    .iter()
                                    .any(|&p| manhattan(p, goal) == 1)
                        {
                            continue;
                        }
                        if self.native_hops && self.native_bridge_plan(&route, receive).is_none() {
                            continue;
                        }
                        return Some(route);
                    }
                    // Do not run the bridge past the router on its input side.
                    let approach = if self.native_hops {
                        if n > 1 { dir } else { -1 }
                    } else {
                        -2
                    };
                    if !seen.insert(q, approach) {
                        continue;
                    }
                    if !self.leg_ok(q, false, false, source, receive, bounds) {
                        continue;
                    }
                    queue.push((q, Some(qi), native && n > 1));
                }
            }
            qi += 1;
        }
        None
    }

    /// `faces(p)` of an `n × n` splitter at lower-left `p`.
    fn faces(p: Pt, n: i32) -> Vec<Face> {
        let mut out = Vec::with_capacity(4 * n as usize);
        for i in 0..n {
            for (base, d) in [
                ([p[0] + n - 1, p[1] + i], R),
                ([p[0] + i, p[1] + n - 1], U),
                ([p[0], p[1] + i], L),
                ([p[0] + i, p[1]], 3),
            ] {
                out.push(Face {
                    base,
                    d,
                    at: step1(base, d),
                });
            }
        }
        out
    }

    /// `entryRayClear(entry)` inside `split`.
    fn entry_ray_clear(&self, entry: &Face, rate: f64) -> i32 {
        let [dx, dy] = DIRS[entry.d as usize];
        let [mut x, mut y] = entry.at;
        if !self.native && js::min2(rate, BUS_MAX_PHASE) > 11.0 {
            let mut clear_dist = 0;
            for dist in 2..=12 {
                let (cx, cy) = (x + dx * dist, y + dy * dist);
                let (fx, fy) = (cx + dx, cy + dy);
                if self.clear([cx, cy])
                    && self.clear([fx, fy])
                    && !near([cx, cy], |q, _| {
                        self.placed_at(q).is_some() || self.reserved.contains(&q)
                    })
                    && !near([fx, fy], |q, _| {
                        self.placed_at(q).is_some_and(|t| self.tiles[t].size > 1)
                    })
                {
                    clear_dist = dist;
                    break;
                }
            }
            if clear_dist == 0 {
                return 0;
            }
        }
        for d in 1..=12 {
            x += dx;
            y += dy;
            if x < 0 || x >= self.lay.width || y < 0 || y >= self.lay.height {
                return d;
            }
            let t = self.placed_at([x, y]);
            if t.is_some_and(|t| !self.is_node(t))
                || self.reserved.contains(&[x, y])
                || near([x, y], |q, _| {
                    (q[0] != x - dx || q[1] != y - dy) && self.placed_at(q).is_some_and(|t| self.tiles[t].size > 1)
                })
            {
                return 0;
            }
        }
        12
    }

    /// The remainder tail for face `fi` (the `ns.filter(...).map(...)` callback in `split`).
    fn tail_for(&self, ns: &[Face], fi: usize, p: Pt, entry_key: Pt, fast: bool) -> Option<Tail> {
        let f = ns[fi];
        let router = self.placed_at(p);
        let front = step1(f.at, f.d);
        if !fast {
            if !self.clear(front)
                || front == entry_key
                || near(f.at, |q, d| {
                    self.placed_at(q) != router && self.can_spill(self.placed_at(q), d)
                })
            {
                return None;
            }
            return Some(Tail {
                f: fi,
                start: f.at,
                end: None,
                back: front,
            });
        }
        // Faster remainder: an actual phase hop, not a 21/s label
        // attached to a titanium conveyor.
        if near(f.at, |q, _| {
            self.placed_at(q) != router
                && (self.reserved.contains(&q) || self.placed_at(q).is_some_and(|t| !self.is_node(t)))
        }) {
            return None;
        }
        for d in 2..=4 {
            let start = step(f.at, f.d, d);
            let back = step1(start, f.d);
            if self.clear(start)
                && self.clear(back)
                && back != entry_key
                && !near(start, |q, side| self.can_spill(self.placed_at(q), side))
                && !near(back, |q, side| self.can_spill(self.placed_at(q), side))
            {
                return Some(Tail {
                    f: fi,
                    start,
                    end: Some(f.at),
                    back,
                });
            }
        }
        None
    }

    /// `split(children, rate, n)`: one router (n = 1), distributor (n = 2) or duct router
    /// feeding every child.
    fn split(&mut self, children: &[Child], rate: f64, n: i32) -> Option<Vec<Child>> {
        if self.search_budget < 0.0 {
            return None;
        }
        let native = self.native;
        let points: Vec<Pt> = children.iter().map(|c| c.back).collect();
        let margin = 9;
        let bounds = [
            (-margin).max(points.iter().map(|p| p[0]).min().unwrap() - margin),
            (-margin).max(points.iter().map(|p| p[1]).min().unwrap() - margin),
            (self.lay.width + margin - 1).min(points.iter().map(|p| p[0]).max().unwrap() + margin),
            (self.lay.height + margin - 1).min(points.iter().map(|p| p[1]).max().unwrap() + margin),
        ];
        let [x0, y0, x1, y1] = bounds;
        let mut choices: Vec<(Pt, i32)> = Vec::new();
        for x in x0..=x1 {
            for y in y0..=y1 {
                let p = [x, y];
                if cells(p, n).into_iter().any(|q| !self.clear(q))
                    || Self::faces(p, n).iter().any(|q| !self.clear(q.at))
                {
                    continue;
                }
                let extra = 0.max(-x).max(x + n - self.lay.width) + 0.max(-y).max(y + n - self.lay.height);
                let distance: i32 = points.iter().map(|&[a, b]| (a - x).abs() + (b - y).abs()).sum();
                choices.push((p, distance + 2 * extra));
            }
        }
        choices.sort_by_key(|c| c.1);
        for &(p, _) in choices.iter().take(32) {
            if self.search_budget < 0.0 {
                return None;
            }
            let ns = Self::faces(p, n);
            let saved = self.additions_len();
            let mut used: Vec<usize> = Vec::new();
            let block = if native {
                "duct-router"
            } else if n == 1 {
                "router"
            } else {
                "distributor"
            };
            self.add(p, block, 0, None, n);
            let rays: Vec<i32> = ns.iter().map(|e| self.entry_ray_clear(e, rate)).collect();
            let mut ordered: Vec<usize> = (0..ns.len()).collect();
            ordered.sort_by_key(|&i| (rays[i] == 0, rays[i]));
            for &ei in &ordered {
                let entry = ns[ei];
                let router = self.placed_at(p);
                if entry.base != p
                    || near(entry.at, |q, _| {
                        self.placed_at(q).is_some() && self.placed_at(q) != router
                    })
                {
                    continue;
                }
                let entry_key = entry.at;
                let mut before = self.reserved.clone();
                self.reserved.insert(entry_key, ());
                let remainder = rate - BUS_MAX_PHASE;
                // A distributor has room for two supplies and three or more
                // branches. Both supplies feed the same pool, so 30 and the
                // remainder do not become two differently paced banks.
                let mut extra: Option<Child> = None;
                if remainder > 1e-9 {
                    let fast = remainder > BUS_MAX;
                    let tail = (0..ns.len())
                        .filter(|&fi| fi != ei)
                        .find_map(|fi| self.tail_for(&ns, fi, p, entry_key, fast));
                    let Some(tail) = tail else {
                        self.reserved.remove(&entry_key);
                        continue;
                    };
                    let tf = ns[tail.f];
                    let dir = (tf.d + 2) % 4;
                    let block = if fast { PHASE } else { belt_for(remainder) };
                    self.add(tail.start, block, dir, tail.end.map(|e| point_config(tail.start, e)), 1);
                    if let Some(e) = tail.end {
                        self.add(e, PHASE, dir, None, 1);
                    }
                    self.reserved.insert(tail.back, ());
                    before.insert(tail.back, ());
                    used.push(tail.f);
                    extra = Some(Child {
                        back: tail.back,
                        port: Port {
                            at: tail.start,
                            rate: remainder,
                            block: block.into(),
                            from: SIDES[tf.d as usize].into(),
                        },
                    });
                }
                let mut order = children.to_vec();
                js::sort_by(&mut order, |a, b| (manhattan(b.back, p) - manhattan(a.back, p)) as f64);
                for child in &order {
                    let (port, goal) = (&child.port, child.back);
                    let mut options: Vec<usize> = (0..ns.len()).filter(|f| !used.contains(f) && *f != ei).collect();
                    options.sort_by_key(|&f| manhattan(ns[f].at, goal));
                    let mut routed = false;
                    for &f in &options {
                        let face = ns[f];
                        // A leg cannot consume another free splitter face.
                        for &g in &options {
                            if g != f {
                                self.reserved.insert(ns[g].at, ());
                            }
                        }
                        let fast = !native && port.rate > BUS_MAX + 1e-9;
                        let bridge = if fast { PHASE } else { SERPULO_BRIDGE };
                        let inherited = if !native
                            && self
                                .placed_at(port.at)
                                .is_some_and(|t| self.tiles[t].block == bridge && self.tiles[t].point().is_some())
                        {
                            self.leg(face.base, face.at, port.at, port.at, bounds, fast, true, false)
                        } else {
                            None
                        };
                        let mut path = match &inherited {
                            Some(r) => Some(r.clone()),
                            None => self.leg(face.base, face.at, goal, port.at, bounds, fast, false, false),
                        };
                        let mut end = port.at;
                        if !native
                            && !fast
                            && path.is_none()
                            && self.placed_at(goal).is_none()
                            && !near(goal, |q, d| q != port.at && self.can_spill(self.placed_at(q), d))
                        {
                            // At a crowded factory edge a directed belt can approach the
                            // old inlet without letting a bridge dump into its neighbours.
                            let i = self.additions_len();
                            self.add(goal, "titanium-conveyor", angle(goal, port.at), None, 1);
                            let mut d = 0;
                            while d < 4 && path.is_none() {
                                let relay = step1(goal, d);
                                d += 1;
                                if relay == port.at || !self.clear(relay) {
                                    continue;
                                }
                                path = self.leg(face.base, face.at, relay, goal, bounds, false, false, false);
                            }
                            if path.is_some() {
                                end = goal;
                            } else if self.long_spur {
                                let mut d = 0;
                                while d < 4 && path.is_none() {
                                    let spur = step1(goal, d);
                                    let sd = d;
                                    d += 1;
                                    if spur == port.at
                                        || !self.clear(spur)
                                        || near(spur, |q, side| q != goal && self.can_spill(self.placed_at(q), side))
                                    {
                                        continue;
                                    }
                                    self.add(spur, "titanium-conveyor", (sd + 2) % 4, None, 1);
                                    let mut r = 0;
                                    while r < 4 && path.is_none() {
                                        let relay = step1(spur, r);
                                        r += 1;
                                        if !self.clear(relay) {
                                            continue;
                                        }
                                        path = self.leg(face.base, face.at, relay, spur, bounds, false, false, false);
                                    }
                                    if path.is_some() {
                                        end = spur;
                                    } else {
                                        self.rollback(i + 1);
                                    }
                                }
                                if path.is_none() {
                                    self.rollback(i);
                                }
                            } else {
                                self.rollback(i);
                            }
                        }
                        for &g in &options {
                            if g != f && !before.contains(&ns[g].at) {
                                self.reserved.remove(&ns[g].at);
                            }
                        }
                        let Some(path) = path else { continue };
                        let bridge_tiles = if self.native_hops {
                            self.native_bridge_plan(&path, end)
                        } else {
                            None
                        };
                        let count = path.len() - usize::from(inherited.is_some());
                        for j in 0..count {
                            let cur = path[j];
                            let next = path.get(j + 1).copied();
                            if let Some(&rot) = bridge_tiles.as_ref().and_then(|b| b.get(&cur)) {
                                self.add(cur, "duct-bridge", rot, None, 1);
                                continue;
                            }
                            let block = if native {
                                if j > 0 {
                                    "armored-duct"
                                } else {
                                    "duct"
                                }
                            } else {
                                bridge
                            };
                            let config = match next {
                                Some(nx) if !native => Some(point_config(cur, nx)),
                                _ => None,
                            };
                            self.add(cur, block, angle(cur, next.unwrap_or(end)), config, 1);
                        }
                        used.push(f);
                        routed = true;
                        break;
                    }
                    if !routed {
                        break;
                    }
                }
                self.reserved.remove(&entry_key);
                if used.len() == children.len() + usize::from(extra.is_some()) {
                    let t = self.placed_at(p).unwrap();
                    self.tiles[t].rot = (entry.d + 2) % 4;
                    let mut out = vec![Child {
                        back: entry.at,
                        port: Port {
                            at: p,
                            rate: js::min2(rate, BUS_MAX_PHASE),
                            block: self.tiles[t].block.clone(),
                            from: SIDES[entry.d as usize].into(),
                        },
                    }];
                    out.extend(extra);
                    return Some(out);
                }
                if let Some(e) = &extra {
                    self.reserved.remove(&e.back);
                }
                used.clear();
                self.rollback(saved + 1);
            }
            self.rollback(saved);
        }
        None
    }

    /// `westBank()`: for two aligned west-fed copies, the lower router splits equally between
    /// its own row and the upper row. Cross the other vertical ducts with isolated eastbound
    /// bridge pairs on Erekir, or junctions on Serpulo. A cascade of routers is not an equal
    /// splitter for three or more copies.
    fn west_bank(&mut self) -> Option<Groups> {
        let native = self.native;
        let cap = self.cap;
        let belt = if native { "armored-duct" } else { "armored-conveyor" };
        let router = if native { "duct-router" } else { "router" };
        let entries: Vec<(String, Vec<Port>)> = self
            .lay
            .ports
            .items
            .iter()
            .map(|(k, v)| (k.clone(), v.clone()))
            .collect();
        let other: Vec<(String, Vec<Port>)> = entries
            .iter()
            .filter(|(_, ps)| ps.iter().any(|p| p.from != "west"))
            .cloned()
            .collect();
        if other.len() > 1 || native && !other.is_empty() {
            return None;
        }
        #[derive(Clone)]
        struct Row {
            res: String,
            ps: Vec<Port>,
            rate: f64,
        }
        let mut rows: Vec<Row> = entries
            .iter()
            .filter(|(res, _)| other.first().map(|o| &o.0) != Some(res))
            .map(|(res, ps)| {
                // `rate` sums the unsorted `ps` (float addition order matters).
                let rate = js::sum(ps.iter().map(|p| p.rate));
                let mut ps = ps.clone();
                js::sort_by(&mut ps, |a, b| (a.at[1] - b.at[1]) as f64);
                Row {
                    res: res.clone(),
                    ps,
                    rate,
                }
            })
            .collect();
        js::sort_by(&mut rows, |a, b| (a.ps[0].at[1] - b.ps[0].at[1]) as f64);
        let edge = rows.first().and_then(|r| r.ps.first()).map(|p| p.at[0]);
        let edge = edge.filter(|&e| e == 0 || !native && e == 1)?;
        if rows
            .iter()
            .any(|r| r.ps.len() != 2 || r.rate > cap || r.ps.iter().any(|p| p.at[0] != edge || p.from != "west"))
        {
            return None;
        }
        // Long armored runs saturate at 10/s in the game. A faster leg
        // needs phase hops all the way to an existing live phase link.
        let fast = |r: &Row| !native && r.ps.iter().any(|p| p.rate > 10.0 + 1e-9);
        let phase_port = |p: &Port| if p.block == PHASE { p.at } else { step1(p.at, R) };
        if rows.iter().any(|r| {
            fast(r)
                && r.ps.iter().any(|p| {
                    let t = self.placed_at(phase_port(p));
                    !t.is_some_and(|t| self.tiles[t].block == PHASE && self.tiles[t].point().is_some())
                })
        }) {
            return None;
        }

        // Native endpoints straddle the vertical duct by one tile. The
        // receiving bridge must not see the next sender in its four-tile scan.
        let nrows = rows.len() as i32;
        let x = |i: usize| edge - (if native { 7 } else { 3 }) * (nrows - i as i32);
        if self.lay.width - x(0) > SCHEM_MAX {
            return None;
        }
        let mut existing = self.existing_bridges();
        let mut expected: HashMap<Pt, Option<Pt>> = existing
            .iter()
            .map(|(k, &(p, rot))| (*k, bridge_link(p, rot, &existing)))
            .collect();
        let mut grouped: Groups = IndexMap::new();
        for (i, r) in rows.iter().enumerate() {
            let (low, high) = (r.ps[0].at[1], r.ps[1].at[1]);
            if low == high || !self.wb_put([x(i), low], router, R, false) {
                return None;
            }
            // A junction is not a conveyor: the last Serpulo bend must accept
            // its output from the side, which an armored conveyor won't do.
            if fast(r) {
                let mut upper = vec![[x(i), low + 1]];
                let lanes: Vec<i32> = rows[..i].iter().flat_map(|r| r.ps.iter().map(|p| p.at[1])).collect();
                let mut y = low + 1;
                while high - y > 12 {
                    let mut to = high.min(y + 12);
                    while lanes.contains(&to) || !self.clear([x(i), to]) {
                        to -= 1;
                    }
                    if to <= y {
                        return None;
                    }
                    upper.push([x(i), to]);
                    y = to;
                }
                upper.push([x(i), high]);
                if !self.wb_phase(&[[x(i) + 1, low]], phase_port(&r.ps[0]))
                    || !self.wb_phase(&upper, phase_port(&r.ps[1]))
                {
                    return None;
                }
            } else {
                for y in low + 1..=high {
                    let turn = y == high;
                    let b = if !native && turn { "titanium-conveyor" } else { belt };
                    if !self.wb_put([x(i), y], b, if turn { R } else { U }, false) {
                        return None;
                    }
                }
            }
            grouped.insert(
                r.res.clone(),
                vec![Port {
                    at: [x(i), low],
                    rate: r.rate,
                    from: "west".into(),
                    block: router.into(),
                }],
            );
        }
        for (i, r) in rows.iter().enumerate() {
            for p in &r.ps {
                let y = p.at[1];
                if fast(r) {
                    continue;
                }
                let mut bridges: HashMap<i32, i32> = HashMap::new();
                for (j, rj) in rows.iter().enumerate().skip(i + 1) {
                    if fast(rj) {
                        continue;
                    }
                    let (low, high) = (rj.ps[0].at[1], rj.ps.last().unwrap().at[1]);
                    if y < low || y > high {
                        continue;
                    }
                    if y == low || y == high {
                        return None;
                    }
                    if !native {
                        bridges.insert(x(j), x(j));
                        continue;
                    }
                    bridges.insert(x(j) - 1, x(j) + 1);
                    existing.insert([x(j) - 1, y], ([x(j) - 1, y], R));
                    existing.insert([x(j) + 1, y], ([x(j) + 1, y], R));
                    expected.insert([x(j) - 1, y], Some([x(j) + 1, y]));
                    expected.insert([x(j) + 1, y], None);
                }
                let mut xx = x(i) + 1;
                while xx < edge {
                    // JS quirk: `if (far)` treats a far end at x = 0 as absent (x(j) < 0 here).
                    match bridges.get(&xx).copied().filter(|&f| f != 0) {
                        Some(far) => {
                            if native {
                                if !self.wb_put([xx, y], "duct-bridge", R, false)
                                    || !self.wb_put([far, y], "duct-bridge", R, false)
                                {
                                    return None;
                                }
                            } else {
                                let crossing = self.placed_at([xx, y]);
                                match crossing {
                                    Some(c) if self.tiles[c].block == belt && self.tiles[c].rot == U => {
                                        self.tiles[c].block = "junction".into();
                                    }
                                    _ => return None,
                                }
                            }
                            xx = far;
                        }
                        None => {
                            if !self.wb_put([xx, y], belt, R, xx == edge - 1) {
                                return None;
                            }
                        }
                    }
                    xx += 1;
                }
            }
        }
        if existing
            .iter()
            .any(|(k, &(p, rot))| bridge_link(p, rot, &existing) != expected.get(k).copied().flatten())
        {
            return None;
        }
        let firsts: Vec<Pt> = grouped.values().map(|ps| ps[0].at).collect();
        for at in firsts {
            let back = step1(at, L);
            if !self.clear(back) {
                return None;
            }
            self.reserved.insert(back, ());
        }
        // One opposite-side supply (e.g. high-rate titanium) can use
        // the normal splitter while the aligned feeds share the west bank.
        if other.is_empty() {
            Some(grouped)
        } else {
            self.route_all(&other, grouped)
        }
    }

    /// westBank's `put(p, b, d, goal)`.
    fn wb_put(&mut self, p: Pt, b: &str, d: i32, goal: bool) -> bool {
        if self.placed_at(p).is_some() || !goal && self.reserved.contains(&p) {
            return false;
        }
        self.add(p, b, d, None, 1);
        true
    }

    /// westBank's `phase(points, goal)`: every added phase block has an onward link; there is no
    /// open receiver that can dump sideways into another resource's circuit.
    fn wb_phase(&mut self, points: &[Pt], goal: Pt) -> bool {
        for (i, &p) in points.iter().enumerate() {
            let q = points.get(i + 1).copied().unwrap_or(goal);
            if !self.clear(p) || manhattan(p, q) > 12 || p[0] != q[0] && p[1] != q[1] {
                return false;
            }
            self.add(p, PHASE, angle(p, q), Some(point_config(p, q)), 1);
        }
        true
    }

    /// `splitNativeFive(children, rate)`: four duct routers divide a feed into six equal
    /// branches. Five feed copies; the sixth goes into the inlet duct, which also takes the
    /// external supply. The shared duct therefore carries 6/5 of the feed.
    fn split_native_five(&mut self, children: &[Child], rate: f64) -> Option<Port> {
        let goal_x = children[0].back[0];
        let bounds = [
            (self.lay.width - SCHEM_MAX).max(goal_x - 7),
            -5,
            goal_x + 2,
            self.lay.height + 4,
        ];
        let [left, bottom, right, top] = bounds;
        let body: [(i32, i32, &str, i32); 6] = [
            (-1, 0, "duct", R),
            (0, 0, "duct-router", R),
            (1, 0, "duct-router", R),
            (0, 1, "duct-router", U),
            (0, -1, "duct-router", 3),
            (-1, -1, "duct", U),
        ];
        let arms: [(i32, i32, i32); 5] = [(1, 0, R), (1, 0, U), (0, 1, U), (0, 1, L), (0, -1, 3)];
        #[derive(Clone)]
        struct Choice {
            origin: Pt,
            entry: Pt,
            rot: i32,
            faces: Vec<Arm>,
            tiles: Vec<(Pt, &'static str, i32)>,
            spare: Vec<Pt>,
            score: f64,
        }
        let mut choices: Vec<Choice> = Vec::new();
        for x in left + 3..right - 2 {
            for y in bottom + 3..top - 2 {
                for rot in 0..4 {
                    let at = |a: i32, b: i32| step(step([x, y], rot, a), (rot + 1) % 4, b);
                    let (origin, entry) = (at(-1, 0), at(-2, 0));
                    let tiles: Vec<(Pt, &'static str, i32)> = body
                        .iter()
                        .map(|&(a, b, block, dir)| (at(a, b), block, (dir + rot) % 4))
                        .collect();
                    let faces: Vec<Arm> = arms
                        .iter()
                        .map(|&(a, b, dir)| {
                            let out = (dir + rot) % 4;
                            Arm {
                                at: step1(at(a, b), out),
                                out,
                            }
                        })
                        .collect();
                    let own_list: Vec<Pt> = tiles
                        .iter()
                        .map(|t| t.0)
                        .chain(faces.iter().map(|f| f.at))
                        .chain(std::iter::once(entry))
                        .collect();
                    if !own_list.iter().all(|&p| self.clear(p)) || near(entry, |p, _| self.placed_at(p).is_some()) {
                        continue;
                    }
                    // Keep all otherwise unused splitter faces blocked to the route
                    // search. An adjacent duct could create a seventh branch.
                    let own: HashSet<Pt> = own_list.into_iter().collect();
                    let spare: Vec<Pt> = tiles
                        .iter()
                        .filter(|t| t.1 == "duct-router")
                        .flat_map(|t| (0..4).map(move |d| step1(t.0, d)))
                        .filter(|p| !own.contains(p))
                        .collect();
                    if spare.iter().any(|&p| !self.clear(p)) {
                        continue;
                    }
                    let distance: i32 = children
                        .iter()
                        .map(|c| (c.back[0] - x).abs() + (c.back[1] - y).abs())
                        .sum();
                    choices.push(Choice {
                        origin,
                        entry,
                        rot,
                        faces,
                        tiles,
                        spare,
                        score: distance as f64 + 1.5 * 0.max(-x) as f64,
                    });
                }
            }
        }
        js::sort_by(&mut choices[..], |a, b| a.score - b.score);
        for c in choices.iter().take(32) {
            let saved = self.additions_len();
            for &(at, block, rot) in &c.tiles {
                self.add(at, block, rot, None, 1);
            }
            let mut free: Vec<usize> = (0..c.faces.len()).collect();
            let mut keep: Vec<Pt> = Vec::new();
            for p in std::iter::once(c.entry).chain(c.spare.iter().copied()) {
                if !keep.contains(&p) {
                    keep.push(p);
                }
            }
            for &k in &keep {
                self.reserved.insert(k, ());
            }
            let mut order = children.to_vec();
            js::sort_by(&mut order, |a, b| {
                ((b.back[1] - c.origin[1]).abs() - (a.back[1] - c.origin[1]).abs()) as f64
            });
            for child in &order {
                let (port, goal) = (&child.port, child.back);
                let mut fchoices = free.clone();
                fchoices.sort_by_key(|&f| manhattan(c.faces[f].at, goal));
                let mut found = false;
                for &f in &fchoices {
                    let face = c.faces[f];
                    for &g in &fchoices {
                        if g != f {
                            self.reserved.insert(c.faces[g].at, ());
                        }
                    }
                    let branch = self.additions_len();
                    self.add(face.at, "armored-duct", face.out, None, 1);
                    let path = self.leg(
                        face.at,
                        step1(face.at, face.out),
                        goal,
                        port.at,
                        bounds,
                        false,
                        false,
                        true,
                    );
                    // JS quirk: deletes the other faces' reservations even if they were
                    // reserved before.
                    for &g in &fchoices {
                        if g != f {
                            self.reserved.remove(&c.faces[g].at);
                        }
                    }
                    let Some(path) = path else {
                        self.rollback(branch);
                        continue;
                    };
                    // JS: `bridges.get` throws when the plan is undefined.
                    let bridges = self
                        .native_bridge_plan(&path, port.at)
                        .expect("JS: nativeBridgePlan undefined");
                    for (i, &p) in path.iter().enumerate() {
                        match bridges.get(&p) {
                            Some(&rot) => self.add(p, "duct-bridge", rot, None, 1),
                            None => {
                                let next = path.get(i + 1).copied().unwrap_or(port.at);
                                self.add(p, "armored-duct", angle(p, next), None, 1)
                            }
                        }
                    }
                    free.retain(|&x| x != f);
                    found = true;
                    break;
                }
                if !found {
                    break;
                }
            }
            if free.is_empty() {
                return Some(Port {
                    at: c.origin,
                    rate,
                    block: "duct".into(),
                    from: SIDES[((c.rot + 2) % 4) as usize].into(),
                });
            }
            for k in &keep {
                self.reserved.remove(k);
            }
            self.rollback(saved);
        }
        None
    }

    /// `nativeFiveBank()`.
    fn native_five_bank(&mut self) -> Option<Groups> {
        let mut rows: Vec<(String, Vec<Port>)> = self
            .lay
            .ports
            .items
            .iter()
            .map(|(k, v)| (k.clone(), v.clone()))
            .collect();
        js::sort_by(&mut rows, |a, b| (a.1[0].at[1] - b.1[0].at[1]) as f64);
        let (copies, spacing) = (5usize, 6);
        if rows.is_empty()
            || rows.len() > 3
            || rows.iter().any(|(_, ps)| {
                ps.len() != copies
                    || ps[0].rate * (copies as f64 + 1.0) > DUCT_MAX + 1e-9
                    || ps
                        .iter()
                        .any(|p| p.at[0] != 0 || p.from != "west" || (p.rate - ps[0].rate).abs() > 1e-9)
            })
        {
            return None;
        }
        // Fan the crowded west-edge inputs into separate strips. Each old
        // inlet gets one directed route; only the left ends can branch.
        let nrows = rows.len() as i32;
        let mut groups: Vec<Option<(String, Vec<Child>, f64)>> = Vec::new();
        // `rows.map` runs every row even after one fails.
        for (i, (res, ps)) in rows.iter().enumerate() {
            let i = i as i32;
            let offset = nrows - 1 - i;
            let corner = -2 - 2 * offset;
            let x = corner - 3 - spacing * offset;
            let mut children = Vec::new();
            let mut ok = true;
            'ports: for port in ps {
                let y = port.at[1];
                let high = y + 2 * i;
                let mut u = -1;
                while u >= corner {
                    if !self.nf_put([u, y], R, u == -1) {
                        ok = false;
                        break 'ports;
                    }
                    u -= 1;
                }
                for v in y + 1..=high {
                    if !self.nf_put([corner, v], 3, false) {
                        ok = false;
                        break 'ports;
                    }
                }
                let mut u = corner - 1;
                while u >= x {
                    if !self.nf_put([u, high], R, false) {
                        ok = false;
                        break 'ports;
                    }
                    u -= 1;
                }
                let back = [x - 1, high];
                if !self.clear(back) {
                    ok = false;
                    break 'ports;
                }
                self.reserved.insert(back, ());
                children.push(Child {
                    port: Port {
                        at: [x, high],
                        ..Default::default()
                    },
                    back,
                });
            }
            groups.push(ok.then(|| (res.clone(), children, js::sum(ps.iter().map(|p| p.rate)))));
        }
        if groups.iter().any(|g| g.is_none()) {
            return None;
        }
        let mut grouped: Groups = IndexMap::new();
        for (res, children, rate) in groups.into_iter().rev().flatten() {
            let inlet = self.split_native_five(&children, rate)?;
            grouped.insert(res, vec![inlet]);
        }
        self.cur_res = None;
        Some(grouped)
    }

    /// nativeFiveBank's `put(p, rot, oldInlet)`.
    fn nf_put(&mut self, p: Pt, rot: i32, old_inlet: bool) -> bool {
        if self.placed_at(p).is_some() || !old_inlet && self.reserved.contains(&p) {
            return false;
        }
        self.add(p, "armored-duct", rot, None, 1);
        true
    }

    /// `routeAll(order, grouped = {})`.
    fn route_all(&mut self, order: &[(String, Vec<Port>)], mut grouped: Groups) -> Option<Groups> {
        let (native, cap) = (self.native, self.cap);
        let balanced_eight = self.lay.balanced_eight.truthy();
        self.cur_res = None;
        for (res, ps) in order {
            self.cur_res = Some(res.clone());
            if ps.iter().any(|p| p.rate > cap + 1e-9) {
                return None;
            }
            let full: Vec<Port> = ps.iter().filter(|p| full_inlet(p, cap)).cloned().collect();
            let partial: Vec<Port> = ps.iter().filter(|p| !full_inlet(p, cap)).cloned().collect();
            if partial.len() <= 1 {
                grouped.insert(res.clone(), ps.clone());
                continue;
            }
            let total = js::max2(
                js::sum(partial.iter().map(|p| p.rate)),
                self.raw.get(res).copied().unwrap_or(0.0) - full.len() as f64 * cap,
            );
            let limit = if total > cap + 1e-9 {
                if balanced_eight {
                    8
                } else {
                    6
                }
            } else {
                7
            };
            if native && (partial.len() > 3 || total > cap + 1e-9)
                || !native && (partial.len() > limit || total > cap * 2.0 + 1e-9)
            {
                return None;
            }
            let entries: Vec<Child> = partial
                .iter()
                .map(|port| Child {
                    port: port.clone(),
                    back: self.back(port),
                })
                .collect();
            let mut result: Option<Vec<Child>> = None;
            if balanced_eight && entries.len() == 8 && total > cap {
                // Each of four branches gets the same share from the distributor,
                // then splits again. Unequal groups underfeed one of the copies.
                let mut attempt = 0;
                while attempt < 32 && result.is_none() {
                    let saved = self.additions_len();
                    let before = self.reserved.clone();
                    let mut sorted = entries.clone();
                    if attempt % 2 == 1 {
                        sorted.sort_by_key(|e| (e.back[0], e.back[1]));
                    } else {
                        sorted.sort_by_key(|e| (e.back[1], e.back[0]));
                    }
                    let shift = (attempt / 2) % entries.len();
                    let rotated: Vec<Child> = sorted[shift..].iter().chain(&sorted[..shift]).cloned().collect();
                    let pairs: Vec<Vec<Child>> = (0..4)
                        .map(|i| {
                            if attempt >= 16 {
                                vec![rotated[i].clone(), rotated[7 - i].clone()]
                            } else {
                                rotated[2 * i..2 * i + 2].to_vec()
                            }
                        })
                        .collect();
                    let mut branches = Vec::new();
                    for pair in &pairs {
                        let branch = self.split(pair, js::sum(pair.iter().map(|e| e.port.rate)), 1);
                        match branch {
                            Some(b) if b.len() == 1 => {
                                self.reserved.insert(b[0].back, ());
                                branches.push(b.into_iter().next().unwrap());
                            }
                            _ => break,
                        }
                    }
                    if branches.len() == 4 {
                        result = self.split(&branches, total, 2);
                    }
                    if result.is_none() {
                        self.rollback(saved);
                        self.reserved = before;
                    }
                    attempt += 1;
                }
            } else {
                if entries.len() < 4 && total <= cap + 1e-9 {
                    result = self.split(&entries, total, 1);
                }
                if result.is_none() && !native {
                    result = self.split(&entries, total, 2);
                }
            }
            let result = result?;
            for c in &result {
                self.reserved.insert(c.back, ());
            }
            let mut ports = full;
            ports.extend(result.into_iter().map(|c| c.port));
            grouped.insert(res.clone(), ports);
        }
        self.cur_res = None;
        Some(grouped)
    }

    /// Restore the state every retry of the main search starts from.
    fn restart(&mut self, initial: &CellMap<()>) {
        self.rollback(0);
        self.reserved = initial.clone();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dense_marks_match_sparse_marks_inside_bounds() {
        let bounds = [-9, -7, 8, 12];
        let start = [-9, 12];
        let mut dense = LegSeen::new(bounds, start, false);
        let mut sparse = LegSeen::new(bounds, start, true);
        for p in [start, [8, -7], [-8, -6], [8, -7], [8, 12], [-9, -7]] {
            assert_eq!(dense.insert(p, -2), sparse.insert(p, -2));
        }
        for p in [[-10, -7], [9, -7], [8, -8], [8, 13]] {
            assert!(!dense.insert(p, -2));
        }
        assert!(sparse.insert(start, 0)); // Native hops distinguish approaches.
    }

    #[test]
    fn cell_map_preserves_entries_across_the_dense_boundary() {
        let lay = Lay { width: 12, height: 8, ..Default::default() };
        let mut grid = CellMap::new(&lay, false);
        let points = [[-11, 0], [-10, 0], [21, 17], [22, 17], [i32::MAX, i32::MIN]];
        for (i, p) in points.into_iter().enumerate() {
            grid.insert(p, i);
        }
        let copy = grid.clone();
        let collected: HashMap<_, _> = copy.iter().map(|(p, &i)| (p, i)).collect();
        for (i, p) in points.into_iter().enumerate() {
            assert_eq!(collected[&p], i);
            assert_eq!(grid.get(&p), Some(&i));
            grid.remove(&p);
            assert!(!grid.contains(&p));
            assert_eq!(copy.get(&p), Some(&i));
        }
    }
}

/// `packInlets(lay, backpressure = false, raw = {})`: merge partial raw inlets through
/// splitters so each resource has full-capacity inlets plus at most one partial one.
/// Returns `lay` itself (a clone here) when it is already packed; `None` is `undefined`.
pub fn pack_inlets(lay: &Lay, backpressure: bool, raw: &Rates) -> Option<Lay> {
    if inlets_packed(lay) {
        return Some(lay.clone());
    }
    let ports = &lay.ports;
    let native = ports.erekir();
    let cap = if native { DUCT_MAX } else { BUS_MAX_PHASE };
    let balanced_eight = lay.balanced_eight.truthy();
    // These constraints are independent of splitter position and route
    // order. Reject an impossible group before searching the others.
    for ps in ports.items.values() {
        let partial: Vec<&Port> = ps.iter().filter(|p| !full_inlet(p, cap)).collect();
        if ps.iter().any(|p| p.rate > cap + 1e-9)
            || !backpressure && partial.iter().any(|p| (p.rate - partial[0].rate).abs() > 1e-9)
            || !native
                && (partial.len() > if balanced_eight { 8 } else { 7 }
                    || js::sum(partial.iter().map(|p| p.rate)) > 2.0 * cap + 1e-9)
        {
            return None;
        }
    }
    // A failed optional tiling can otherwise search every face of every
    // distributor for each pitch, even on a nearly solid mixed bus.
    let cols = lay.cols.unwrap_or(0);
    let per_try_budget = if cols != 0 && !native && ports.overdrive.is_none() && !balanced_eight {
        12000.0
    } else {
        f64::INFINITY
    };
    let mut pk = Packer {
        lay,
        raw,
        native,
        cap,
        search_budget: per_try_budget,
        base: lay.tiles.len(),
        tiles: lay.tiles.clone(),
        occupied: CellMap::new(lay, native),
        reserved: CellMap::new(lay, native),
        native_hops: false,
        long_spur: false,
        cur_res: None,
    };
    for (i, t) in lay.tiles.iter().enumerate() {
        let off = js::lo(t.size);
        for a in 0..t.size {
            for b in 0..t.size {
                pk.occupied.insert([t.x + a - off, t.y + b - off], i);
            }
        }
    }
    for ps in ports.items.values().chain(ports.liquids.values()) {
        for p in ps {
            let b = pk.back(p);
            pk.reserved.insert(b, ());
        }
    }
    // byproducts, excesses, product outlets: (at, unit (side, mark))
    let mut outs: Vec<(Pt, Option<(&str, Pt)>)> = Vec::new();
    outs.extend(ports.byproducts.iter().map(|p| (p.at, None)));
    outs.extend(ports.excess_list().into_iter().map(|at| (at, None)));
    for p in ports.products.values() {
        for o in p.outlets_or_self() {
            outs.push((o.at, (o.kind == "unit").then_some((o.side.as_str(), o.mark))));
        }
    }
    for (at, unit) in outs {
        let t = pk.placed_at(at).expect("JS: occupied.get(key(p.at)) is undefined");
        match unit {
            Some((side, mark)) => {
                let dir = SIDES.iter().position(|s| *s == side).map_or(-1, |i| i as i32);
                let sz = pk.tiles[t].size;
                for i in 1..=4 {
                    let lo = -(3.min(js::floor_div(sz - 1, 2)));
                    let hi = 3.min(js::floor_div(sz, 2));
                    for w in lo..=hi {
                        pk.reserved.insert(step(step(mark, dir, i), (dir + 1) % 4, w), ());
                    }
                }
            }
            None => {
                let r = step1(at, pk.tiles[t].rot);
                pk.reserved.insert(r, ());
            }
        }
    }
    if let Some(pf) = ports.power_feed {
        pk.reserved.insert(pf, ());
    }

    let initial = pk.reserved.clone();
    let mut order: Vec<(String, Vec<Port>)> = ports.items.iter().map(|(k, v)| (k.clone(), v.clone())).collect();
    js::sort_by(&mut order, |a, b| {
        let d = b.1.len() as f64 - a.1.len() as f64;
        if d != 0.0 {
            d
        } else {
            b.1[0].rate - a.1[0].rate
        }
    });
    let mut grouped = pk.route_all(&order, IndexMap::new());
    if grouped.is_none() {
        pk.restart(&initial);
        pk.search_budget = js::min2(per_try_budget, 6000.0);
        // JS quirk: `order.reverse()` reverses `order` in place, so the retries below see it reversed.
        order.reverse();
        grouped = pk.route_all(&order, IndexMap::new());
    }
    if grouped.is_none() && native {
        pk.native_hops = true;
        pk.restart(&initial);
        pk.search_budget = per_try_budget;
        grouped = pk.route_all(&order, IndexMap::new());
        if grouped.is_none() {
            pk.restart(&initial);
            pk.search_budget = per_try_budget;
            order.reverse();
            grouped = pk.route_all(&order, IndexMap::new());
        }
    }
    if grouped.is_none() && !native && cols != 0 && order.len() <= 5 {
        pk.long_spur = true;
        let mut shift = 0;
        while shift < order.len() && grouped.is_none() {
            pk.restart(&initial);
            pk.search_budget = js::min2(per_try_budget, if order.len() <= 3 { 12000.0 } else { 4000.0 });
            let rotated: Vec<(String, Vec<Port>)> = order[shift..].iter().chain(&order[..shift]).cloned().collect();
            grouped = pk.route_all(&rotated, IndexMap::new());
            shift += 1;
        }
    }
    if grouped.is_none() && lay.cols == Some(1) && lay.stacks == Some(2) {
        pk.restart(&initial);
        pk.search_budget = f64::INFINITY; // the aligned bank has just one remaining splitter
        grouped = pk.west_bank();
    }
    if grouped.is_none() && native && lay.cols == Some(1) && lay.stacks == Some(5) {
        pk.restart(&initial);
        grouped = pk.native_five_bank();
    }
    let grouped = grouped?;

    // Fast branches may use phase links. Connect those new consumers to
    // the existing grid without changing any of its established links.
    let extra_power: Vec<usize> = (pk.base..pk.tiles.len())
        .filter(|&i| pk.tiles[i].block == PHASE)
        .collect();
    let mut nodes: Vec<usize> = Vec::new();
    if !extra_power.is_empty() {
        for i in 0..pk.base {
            if pk.is_node(i) {
                // `{ ...t, config: { links: [...t.config.links] } }`: a spread drops the hidden rate.
                let t = &pk.tiles[i];
                let links = t.links().cloned().expect("JS: t.config.links is undefined");
                let copy = Tile {
                    config: Some(Config {
                        links: Some(links),
                        ..Default::default()
                    }),
                    ..t.spread()
                };
                pk.tiles[i] = copy;
                nodes.push(i);
            }
        }
    }
    let xy = |t: &Tile| (t.x as f64, t.y as f64);
    let reaches = |a: (f64, f64), b: (f64, f64)| js::hypot2(a.0 - b.0, a.1 - b.1) <= RANGE as f64;
    let node_max_links = |pk: &Packer, a: usize| {
        let t = &pk.tiles[a];
        let max = if t.block == "power-node-large" { 15 } else { MAX_LINKS };
        // The player's power source links to `ports.node`, so it keeps one link free.
        max - usize::from(ports.node == Some([t.x, t.y]))
    };
    let node_reaches = |n: &Tile, bx: i32, by: i32, bsize: i32| -> bool {
        let range = if n.block == "power-node-large" {
            14.5
        } else {
            RANGE as f64
        };
        let no = (n.size - 1) as f64 / 2.0 - crate::js::floor_div(n.size - 1, 2) as f64;
        let bo = (bsize - 1) as f64 / 2.0 - crate::js::floor_div(bsize - 1, 2) as f64;
        let bh = bsize as f64 / 2.0;
        let dx = js::max2(0.0, ((n.x as f64 + no) - (bx as f64 + bo)).abs() - bh);
        let dy = js::max2(0.0, ((n.y as f64 + no) - (by as f64 + bo)).abs() - bh);
        dx * dx + dy * dy <= range * range
    };
    let n_links = |pk: &Packer, a: usize| pk.tiles[a].links().map_or(0, |l| l.len());
    let link = |pk: &mut Packer, a: usize, b: usize| {
        let (bx, by) = (pk.tiles[b].x, pk.tiles[b].y);
        let ta = &mut pk.tiles[a];
        let (ax, ay) = (ta.x, ta.y);
        ta.config
            .get_or_insert_with(Default::default)
            .links
            .get_or_insert_with(Vec::new)
            .push([bx - ax, by - ay]);
    };
    let mut node = ports.node;
    let (width0, height0) = (lay.width, lay.height);
    for &t in &extra_power {
        let (tx, ty) = (pk.tiles[t].x, pk.tiles[t].y);
        let tsize = pk.tiles[t].size;
        let mut n = nodes
            .iter()
            .copied()
            .find(|&a| n_links(&pk, a) < node_max_links(&pk, a) && node_reaches(&pk.tiles[a], tx, ty, tsize));
        if n.is_none() {
            let mut score = f64::INFINITY;
            // (x, y, other)
            let mut best: Option<(i32, i32, Option<usize>)> = None;
            for x in tx - RANGE..=tx + RANGE {
                for y in ty - RANGE..=ty + RANGE {
                    let c = (x as f64, y as f64);
                    if !pk.clear([x, y]) || !reaches(c, (tx as f64, ty as f64)) {
                        continue;
                    }
                    let other = nodes.iter().copied().find(|&a| {
                        n_links(&pk, a) < node_max_links(&pk, a)
                            && (node_reaches(&pk.tiles[a], x, y, 1) || {
                                let ot = &pk.tiles[a];
                                let oo = (ot.size - 1) as f64 / 2.0 - crate::js::floor_div(ot.size - 1, 2) as f64;
                                let oh = ot.size as f64 / 2.0;
                                let dx = js::max2(0.0, (x as f64 - (ot.x as f64 + oo)).abs() - oh);
                                let dy = js::max2(0.0, (y as f64 - (ot.y as f64 + oo)).abs() - oh);
                                dx * dx + dy * dy <= (RANGE as f64) * (RANGE as f64)
                            })
                    });
                    if !nodes.is_empty() && other.is_none() {
                        continue;
                    }
                    let d = 0.max(-x).max(x - width0 + 1) + 0.max(-y).max(y - height0 + 1);
                    let cost = d as f64 * 10.0 + js::hypot2((x - tx) as f64, (y - ty) as f64);
                    if cost < score {
                        score = cost;
                        best = Some((x, y, other));
                    }
                }
            }
            // A west bank can be farther from its original grid than one
            // relay can reach. Add a second hop if both legal spots are free.
            if best.is_none() && lay.cols == Some(1) && lay.stacks == Some(2) && !native {
                let mut relay: Option<(i32, i32, usize)> = None;
                for x in tx - RANGE..=tx + RANGE {
                    for y in ty - RANGE..=ty + RANGE {
                        let c = (x as f64, y as f64);
                        if !pk.clear([x, y]) || !reaches(c, (tx as f64, ty as f64)) {
                            continue;
                        }
                        for u in x - RANGE..=x + RANGE {
                            for v in y - RANGE..=y + RANGE {
                                let uv = (u as f64, v as f64);
                                if x == u && y == v || !pk.clear([u, v]) || !reaches(c, uv) {
                                    continue;
                                }
                                let Some(other) = nodes.iter().copied().find(|&a| {
                                    n_links(&pk, a) < node_max_links(&pk, a)
                                        && (node_reaches(&pk.tiles[a], u, v, 1) || reaches(xy(&pk.tiles[a]), uv))
                                }) else {
                                    continue;
                                };
                                let h = js::hypot2((x - tx) as f64, (y - ty) as f64);
                                let cost = if x < 0 { -10.0 * x as f64 + h } else { h };
                                if cost < score {
                                    score = cost;
                                    best = Some((x, y, None));
                                    relay = Some((u, v, other));
                                }
                            }
                        }
                    }
                }
                if let Some((u, v, other)) = relay {
                    pk.add(
                        [u, v],
                        "power-node",
                        0,
                        Some(Config {
                            links: Some(vec![]),
                            ..Default::default()
                        }),
                        1,
                    );
                    let rn = pk.tiles.len() - 1;
                    nodes.push(rn);
                    link(&mut pk, rn, other);
                    link(&mut pk, other, rn);
                    if let Some(b) = best.as_mut() {
                        b.2 = Some(rn);
                    }
                }
            }
            let (bx, by, bother) = best?;
            pk.add(
                [bx, by],
                "power-node",
                0,
                Some(Config {
                    links: Some(vec![]),
                    ..Default::default()
                }),
                1,
            );
            let nn = pk.tiles.len() - 1;
            nodes.push(nn);
            if let Some(o) = bother {
                link(&mut pk, o, nn);
                link(&mut pk, nn, o);
            }
            node.get_or_insert([pk.tiles[nn].x, pk.tiles[nn].y]);
            n = Some(nn);
        }
        link(&mut pk, n.unwrap(), t);
    }
    let additions = &pk.tiles[pk.base..];
    let x0 = js::min_of(std::iter::once(0.0).chain(additions.iter().map(|t| t.x as f64))) as i32;
    let y0 = js::min_of(std::iter::once(0.0).chain(additions.iter().map(|t| t.y as f64))) as i32;
    let width = additions.iter().map(|t| t.x + t.size).fold(lay.width, i32::max) - x0;
    let height = additions.iter().map(|t| t.y + t.size).fold(lay.height, i32::max) - y0;
    if width.max(height) > SCHEM_MAX {
        return None;
    }
    let mv = |p: Pt| [p[0] - x0, p[1] - y0];
    let move_port = |p: &Port| Port {
        at: mv(p.at),
        ..p.clone()
    };
    let move_groups = |g: &Groups| -> Groups {
        g.iter()
            .map(|(k, ps)| (k.clone(), ps.iter().map(move_port).collect()))
            .collect()
    };
    let mut out = lay.clone();
    out.phase = lay.phase || !extra_power.is_empty();
    out.width = width;
    out.height = height;
    out.tiles = pk
        .tiles
        .iter()
        .map(|t| {
            let mut c = t.clone_tile();
            c.x -= x0;
            c.y -= y0;
            c
        })
        .collect();
    let op = &mut out.ports;
    op.items = move_groups(&grouped);
    op.liquids = move_groups(&ports.liquids);
    for p in op.products.values_mut() {
        p.at = mv(p.at);
        p.mark = mv(p.mark);
        if let Some(os) = p.outlets.as_mut() {
            for o in os {
                o.at = mv(o.at);
                o.mark = mv(o.mark);
            }
        }
    }
    for b in op.byproducts.iter_mut() {
        b.at = mv(b.at);
    }
    for s in op.seeds.iter_mut() {
        s.at = mv(s.at);
        s.craft_at = mv(s.craft_at);
    }
    op.powered = ports
        .powered
        .iter()
        .copied()
        .chain(extra_power.iter().map(|&i| [pk.tiles[i].x, pk.tiles[i].y]))
        .map(mv)
        .collect();
    op.node = node.map(mv);
    op.excess = ports.excess.map(mv);
    op.power_feed = ports.power_feed.map(mv);
    op.excesses = ports.excesses.as_ref().map(|e| e.iter().copied().map(mv).collect());
    if let Some(od) = op.overdrive.as_mut() {
        od.at = od.at.iter().copied().map(mv).collect();
        od.targets = od.targets.iter().copied().map(mv).collect();
        od.feeds = od.feeds.iter().map(|ps| ps.iter().copied().map(mv).collect()).collect();
    }
    link_dead_feeds(&mut out);
    Some(out)
}

/// A new feed can end beside the old, unlinked inlet bridge, which refuses a neighbour that
/// merely dumps. Where nothing else can take its items, link the two.
fn link_dead_feeds(lay: &mut Lay) {
    let mut at = HashMap::new();
    for (i, t) in lay.tiles.iter().enumerate() {
        let lo = js::lo(t.size);
        for x in 0..t.size {
            for y in 0..t.size {
                at.insert([t.x - lo + x, t.y - lo + y], i);
            }
        }
    }
    let fed: Vec<(Pt, Pt)> = lay
        .tiles
        .iter()
        .filter(|t| t.block == PHASE)
        .filter_map(|t| t.point().map(|[dx, dy]| ([t.x + dx, t.y + dy], [-dx.signum(), -dy.signum()])))
        .collect();
    let mut links = Vec::new();
    for (i, t) in lay.tiles.iter().enumerate() {
        let pos = [t.x, t.y];
        let senders: Vec<Pt> = fed.iter().filter(|f| f.0 == pos).map(|f| f.1).collect();
        if t.block != PHASE || t.point().is_some() || senders.is_empty() {
            continue;
        }
        if lay.ports.products.values().flat_map(|p| p.outlets_or_self()).any(|p| p.at == pos) {
            continue;
        }
        let near: Vec<(Pt, &Tile)> = DIRS
            .iter()
            .filter(|d| !senders.contains(d))
            .filter_map(|&d| at.get(&[t.x + d[0], t.y + d[1]]).map(|&n| (d, &lay.tiles[n])))
            .collect();
        let dead = near.iter().all(|(_, n)| {
            n.block.starts_with("power-node") || n.block == "unloader" || n.block == PHASE && n.point().is_none()
        });
        if let Some((d, _)) = near.iter().find(|(_, n)| dead && n.block == PHASE) {
            links.push((i, *d));
        }
    }
    for (i, d) in links {
        lay.tiles[i].config = Some(Config {
            point: Some(d),
            ..Default::default()
        });
    }
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_inlets_packed(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    Ok(Outcome::value(Value::Bool(inlets_packed(&lay))))
}

pub fn check_pack_inlets(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    let backpressure = arg_truthy(args, 1);
    let raw: Rates = arg_or_default(args, 2)?;
    let out = pack_inlets(&lay, backpressure, &raw);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
