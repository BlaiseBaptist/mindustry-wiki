//! Compaction (gen/blueprint.js layout ~2995–3291): remove empty rows/columns and slide blocks
//! towards the origin, then place power, keeping as many removals as power placement allows.

use std::collections::{HashMap, HashSet};

use indexmap::{IndexMap, IndexSet};

use crate::consts::{DIRS, PHASE, R, SERPULO_BRIDGE, SERPULO_PIPE, U};
use crate::js;
use crate::types::{Config, Stage};

use super::ctx::{dir, hi, lo, Ctx, FeedRef, K, T};
use super::power::Node;

fn bridge_range(block: &str) -> Option<i32> {
    match block {
        SERPULO_BRIDGE | "bridge-conduit" => Some(4),
        PHASE => Some(12),
        _ => None,
    }
}

fn straight(block: &str) -> bool {
    matches!(
        block,
        "conveyor" | "titanium-conveyor" | "duct" | "armored-duct" | SERPULO_PIPE | "reinforced-conduit"
    )
}

fn scanned(block: &str) -> bool {
    block == "duct-bridge" || block == "reinforced-bridge-conduit"
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Kind {
    Port,
    Unit,
    Crafter,
    LinkedLiquid,
    Linked,
    Liquid,
    Other,
}

/// A compaction element: a real tile or a reserved cell (`{ pseudo: true }`).
#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
enum El {
    Real(T),
    Pseudo(K),
}

/// A tile id in removeLine's pair keys: a number, or `r${key}` for a reserved cell.
#[derive(Clone, PartialEq, Eq, Hash, Debug)]
enum Id {
    Num(i32),
    Pseudo(K),
}

impl Id {
    fn text(&self) -> String {
        match self {
            Id::Num(n) => n.to_string(),
            Id::Pseudo((x, y)) => format!("r{x},{y}"),
        }
    }
    /// JS `a < b` on ids (numbers compare numerically, strings by code units, mixed is NaN).
    fn lt(&self, other: &Id) -> bool {
        match (self, other) {
            (Id::Num(a), Id::Num(b)) => a < b,
            (Id::Pseudo(_), Id::Pseudo(_)) => self.text().encode_utf16().lt(other.text().encode_utf16()),
            _ => false,
        }
    }
}

fn pair_key(a: &Id, b: &Id) -> (Id, Id) {
    if a.lt(b) {
        (a.clone(), b.clone())
    } else {
        (b.clone(), a.clone())
    }
}

pub(super) struct Snapshot {
    tiles: Vec<(T, i32, i32, Option<Config>)>,
    reserved: Vec<K>,
    marks: Vec<(usize, K)>,
    consumers: Vec<usize>,
}

/// Compaction state that the JS keeps in the layout closure.
pub(super) struct Compactor {
    fixed: HashSet<T>,
    recipe_of: HashMap<T, Stage>,
    ids: i32,
}

impl Ctx<'_> {
    fn liquid_block(&self, b: &str) -> bool {
        b == SERPULO_PIPE
            || b == "bridge-conduit"
            || b == "reinforced-conduit"
            || b == self.router
            || b == "reinforced-bridge-conduit"
    }

    fn kind(&self, cp: &Compactor, e: Option<El>) -> Kind {
        match e {
            None | Some(El::Pseudo(_)) => Kind::Port,
            Some(El::Real(t)) => {
                if let Some(s) = cp.recipe_of.get(&t) {
                    return if s.unit { Kind::Unit } else { Kind::Crafter };
                }
                let b = &self.ts[t].block;
                if bridge_range(b).is_some() && self.ts[t].point().is_some() {
                    if self.liquid_block(b) {
                        Kind::LinkedLiquid
                    } else {
                        Kind::Linked
                    }
                } else if self.liquid_block(b) {
                    Kind::Liquid
                } else {
                    Kind::Other
                }
            }
        }
    }

    fn pushes(&self, cp: &Compactor, a: Option<El>, b: Option<El>) -> bool {
        let (ka, kb) = (self.kind(cp, a), self.kind(cp, b));
        if ka == Kind::Linked || ka == Kind::LinkedLiquid || kb == Kind::Unit && ka == Kind::Liquid {
            return false;
        }
        if ka == Kind::Port {
            return kb != Kind::Linked && kb != Kind::LinkedLiquid && kb != Kind::Port;
        }
        if ka == Kind::Liquid {
            let b_liquid = match b {
                Some(El::Real(t)) => self.liquid_block(&self.ts[t].block),
                _ => false,
            };
            return kb == Kind::LinkedLiquid
                || kb != Kind::Linked && kb != Kind::Other
                || kb == Kind::Other && b_liquid;
        }
        if ka == Kind::Crafter {
            let Some(El::Real(at)) = a else { unreachable!() };
            let r = &cp.recipe_of[&at];
            if kb == Kind::Crafter {
                let Some(El::Real(bt)) = b else { unreachable!() };
                let rb = &cp.recipe_of[&bt];
                return r.item_outputs.keys().any(|k| rb.inputs.contains_key(k))
                    || r.liquid_outputs.keys().any(|k| rb.liquid_inputs.contains_key(k));
            }
            if kb == Kind::Liquid || kb == Kind::LinkedLiquid {
                return !r.liquid_outputs.is_empty();
            }
            if kb == Kind::Linked {
                return !r.item_outputs.is_empty();
            }
            return true;
        }
        kb != Kind::Liquid && kb != Kind::LinkedLiquid
    }

    fn inert(&self, cp: &Compactor, a: Option<El>, b: Option<El>) -> bool {
        self.kind(cp, a) != Kind::Unit
            && self.kind(cp, b) != Kind::Unit
            && !self.pushes(cp, a, b)
            && !self.pushes(cp, b, a)
    }

    /// `Object.values(outs).map(o => o.mark).filter(Boolean)` as out indices.
    fn marks(&self) -> Vec<usize> {
        (0..self.outs.len()).filter(|&i| self.outs[i].mark.is_some()).collect()
    }

    pub(super) fn snapshot(&self) -> Snapshot {
        Snapshot {
            tiles: self
                .tiles
                .values()
                .map(|&t| (t, self.ts[t].x, self.ts[t].y, self.ts[t].config.clone()))
                .collect(),
            reserved: self.reserved.iter().copied().collect(),
            marks: self
                .marks()
                .into_iter()
                .map(|i| (i, self.outs[i].mark.unwrap()))
                .collect(),
            consumers: self.consumers.clone(),
        }
    }

    fn rebuild(&mut self, list: &[T]) {
        self.tiles.clear();
        self.occupied.clear();
        for &t in list {
            let (x, y, s) = (self.ts[t].x, self.ts[t].y, self.ts[t].size);
            self.tiles.insert((x, y), t);
            for a in x - lo(s)..=x + hi(s) {
                for b in y - lo(s)..=y + hi(s) {
                    self.occupied.insert((a, b), t);
                }
            }
        }
    }

    pub(super) fn restore(&mut self, snap: &Snapshot) {
        for (t, x, y, config) in &snap.tiles {
            self.ts[*t].x = *x;
            self.ts[*t].y = *y;
            self.ts[*t].config = config.clone();
        }
        let list: Vec<T> = snap.tiles.iter().map(|s| s.0).collect();
        self.rebuild(&list);
        self.reserved = snap.reserved.iter().copied().collect();
        for (m, p) in &snap.marks {
            self.outs[*m].mark = Some(*p);
        }
        self.consumers = snap.consumers.clone();
    }

    fn compactor(&self) -> Compactor {
        let mut fixed: HashSet<T> = HashSet::new();
        for f in self
            .items
            .values()
            .flatten()
            .chain(self.liquid_ports.values().flatten())
        {
            fixed.insert(f.t);
        }
        for o in self.outs.values() {
            fixed.insert(o.t);
        }
        fixed.extend(self.dedicated_outs.iter().copied());
        fixed.extend(self.byproducts.iter().map(|b| b.t));
        fixed.extend(self.seeds.iter().map(|s| s.t));
        if let Some(e) = self.excess {
            fixed.insert(e);
        }
        for b in &self.boosters {
            for f in &b.feeds {
                if let FeedRef::Tile(t) = f {
                    fixed.insert(*t);
                }
            }
        }
        let mut recipe_of = HashMap::new();
        for &c in &self.crafters {
            recipe_of.insert(self.bodies[c].t, self.stage(c).clone());
        }
        Compactor {
            fixed,
            recipe_of,
            ids: 0,
        }
    }

    fn ensure_ids(&mut self, cp: &mut Compactor, list: &[T]) {
        for &t in list {
            if self.ts[t].id.is_none() {
                cp.ids += 1;
                self.ts[t].id = Some(cp.ids);
            }
        }
    }

    fn id_of(&self, t: T) -> Id {
        Id::Num(self.ts[t].id.unwrap())
    }

    fn pairs_of(&self, cells: &IndexMap<K, El>) -> IndexSet<(Id, Id)> {
        let mut pairs = IndexSet::new();
        for (&(x, y), &a) in cells {
            for d in [DIRS[R as usize], DIRS[U as usize]] {
                if let Some(&b) = cells.get(&(x + d[0], y + d[1])) {
                    if b != a {
                        pairs.insert(pair_key(&self.el_id(a), &self.el_id(b)));
                    }
                }
            }
        }
        pairs
    }

    fn el_id(&self, e: El) -> Id {
        match e {
            El::Real(t) => self.id_of(t),
            El::Pseudo(k) => Id::Pseudo(k),
        }
    }

    fn remove_line(&mut self, cp: &mut Compactor, axis_y: bool, line: i32) -> bool {
        let along = axis_y;
        let pos = |c: &Ctx, t: T| if along { c.ts[t].y } else { c.ts[t].x };
        let all = self.all_tiles();
        self.ensure_ids(cp, &all);
        let mut removed: HashSet<T> = HashSet::new();
        let mut allowed: HashSet<(Id, Id)> = HashSet::new();
        let mut relink: HashMap<T, T> = HashMap::new();
        let mut incoming: HashMap<T, Vec<T>> = HashMap::new();
        for &t in &all {
            if let Some(p) = self.ts[t].point() {
                if let Some(to) = self.at_tile(self.ts[t].x + p[0], self.ts[t].y + p[1]) {
                    incoming.entry(to).or_default().push(t);
                }
            }
        }
        for &(x, y) in &self.reserved {
            if (if along { y } else { x }) == line {
                return false;
            }
        }
        for &t in &all {
            let tile = &self.ts[t];
            if pos(self, t) - lo(tile.size) > line || pos(self, t) + hi(tile.size) < line {
                continue;
            }
            if tile.size > 1 || cp.fixed.contains(&t) {
                return false;
            }
            let (dx, dy) = dir(tile.rot);
            if straight(&tile.block) && (if along { dy } else { dx }) != 0 {
                let behind = self.occ(tile.x - dx, tile.y - dy);
                let front = self.occ(tile.x + dx, tile.y + dy);
                let (Some(behind), Some(front)) = (behind, front) else {
                    return false;
                };
                if straight(&self.ts[behind].block) && self.ts[behind].rot != tile.rot {
                    return false;
                }
                removed.insert(t);
                allowed.insert(pair_key(&self.id_of(behind), &self.id_of(front)));
                continue;
            }
            let range = bridge_range(&tile.block);
            let from = incoming.get(&t);
            if let (Some(range), Some(p), Some(from)) = (range, tile.point(), from) {
                let from_ok = from.len() == 1 && {
                    let fp = self.ts[from[0]].point().unwrap();
                    if along {
                        fp[0] == 0
                    } else {
                        fp[1] == 0
                    }
                };
                if (if along { p[0] == 0 } else { p[1] == 0 }) && from_ok {
                    let next = self.at_tile(tile.x + p[0], tile.y + p[1]);
                    let prev = from[0];
                    let Some(next) = next else { return false };
                    if (pos(self, next) - pos(self, t)).signum() != (pos(self, t) - pos(self, prev)).signum()
                        || (pos(self, next) - pos(self, prev)).abs() - 1 > range
                    {
                        return false;
                    }
                    if DIRS.iter().any(|e| {
                        self.occ(tile.x + e[0], tile.y + e[1])
                            .is_some_and(|n| n != prev && n != next)
                    }) {
                        return false;
                    }
                    removed.insert(t);
                    relink.insert(prev, next);
                    if (pos(self, next) - pos(self, prev)).abs() == 2 {
                        allowed.insert(pair_key(&self.id_of(prev), &self.id_of(next)));
                    }
                    continue;
                }
            }
            return false;
        }
        let shift = |v: i32| if v > line { v - 1 } else { v };
        let moved = |x: i32, y: i32| -> K {
            if along {
                (x, shift(y))
            } else {
                (shift(x), y)
            }
        };
        let mut cells_before: IndexMap<K, El> = IndexMap::new();
        let mut cells_after: IndexMap<K, El> = IndexMap::new();
        for &k in &self.reserved {
            let cell = El::Pseudo(k);
            cells_before.insert(k, cell);
            cells_after.insert(moved(k.0, k.1), cell);
        }
        for (&k, &t) in &self.occupied {
            if removed.contains(&t) {
                continue;
            }
            cells_before.insert(k, El::Real(t));
            cells_after.insert(moved(k.0, k.1), El::Real(t));
        }
        let before = self.pairs_of(&cells_before);
        let by_id: HashMap<i32, T> = all.iter().map(|&t| (self.ts[t].id.unwrap(), t)).collect();
        for p in self.pairs_of(&cells_after) {
            if before.contains(&p) || allowed.contains(&p) {
                continue;
            }
            let el = |id: &Id| -> Option<El> {
                match id {
                    Id::Num(n) => by_id.get(n).map(|&t| El::Real(t)),
                    Id::Pseudo(k) => Some(El::Pseudo(*k)),
                }
            };
            let (ta, tb) = (el(&p.0), el(&p.1));
            if ta.is_none() || tb.is_none() || !self.inert(cp, ta, tb) {
                return false;
            }
        }
        let after: IndexMap<T, K> = all
            .iter()
            .copied()
            .filter(|t| !removed.contains(t))
            .map(|t| (t, moved(self.ts[t].x, self.ts[t].y)))
            .collect();
        for (&t, &(x, y)) in &after {
            if let Some(p) = self.ts[t].point() {
                let mut to = self.at_tile(self.ts[t].x + p[0], self.ts[t].y + p[1]);
                if let Some(&r) = relink.get(&t) {
                    to = Some(r);
                }
                let Some(&(tx, ty)) = to.and_then(|to| after.get(&to)) else {
                    return false;
                };
                let d = (tx - x).abs() + (ty - y).abs();
                if tx != x && ty != y || d < 1 || bridge_range(&self.ts[t].block).is_some_and(|r| d > r) {
                    return false;
                }
            }
        }
        let by_cell: IndexMap<K, T> = after.iter().map(|(&t, &p)| (p, t)).collect();
        let target = |c: &Ctx, t: T, (x, y): K, cells: &dyn Fn(K) -> Option<T>| -> Option<T> {
            let (dx, dy) = dir(c.ts[t].rot);
            for i in 1..=4 {
                if let Some(o) = cells((x + dx * i, y + dy * i)) {
                    if c.ts[o].block == c.ts[t].block {
                        return Some(o);
                    }
                }
            }
            None
        };
        for (&t, &p) in &after {
            if scanned(&self.ts[t].block) {
                let a1 = target(self, t, p, &|k| by_cell.get(&k).copied());
                let a2 = target(self, t, (self.ts[t].x, self.ts[t].y), &|k| self.tiles.get(&k).copied());
                if a1 != a2 {
                    return false;
                }
            }
        }
        let targets: Vec<(T, T)> = after
            .keys()
            .copied()
            .filter_map(|t| {
                let p = self.ts[t].point()?;
                let to = relink
                    .get(&t)
                    .copied()
                    .or_else(|| self.at_tile(self.ts[t].x + p[0], self.ts[t].y + p[1]))
                    .expect("bridge target");
                Some((t, to))
            })
            .collect();
        for (&t, &(x, y)) in &after {
            self.ts[t].x = x;
            self.ts[t].y = y;
        }
        for (t, to) in targets {
            let p = [self.ts[to].x - self.ts[t].x, self.ts[to].y - self.ts[t].y];
            let cfg = self.ts[t].config.clone().unwrap_or_default();
            self.ts[t].config = Some(Config { point: Some(p), ..cfg });
        }
        for m in self.marks() {
            let (x, y) = self.outs[m].mark.unwrap();
            self.outs[m].mark = Some(moved(x, y));
        }
        let kept: IndexSet<K> = self.reserved.iter().map(|&(x, y)| moved(x, y)).collect();
        self.reserved = kept;
        let list: Vec<T> = after.keys().copied().collect();
        self.rebuild(&list);
        let mut i = self.consumers.len();
        while i > 0 {
            i -= 1;
            if removed.contains(&self.bodies[self.consumers[i]].t) {
                self.consumers.remove(i);
            }
        }
        true
    }

    fn direction_target(&self, t: T) -> Option<T> {
        let (dx, dy) = dir(self.ts[t].rot);
        for i in 1..=4 {
            if let Some(o) = self.at_tile(self.ts[t].x + dx * i, self.ts[t].y + dy * i) {
                if self.ts[o].block == self.ts[t].block {
                    return Some(o);
                }
            }
        }
        None
    }

    fn compact_axis(&mut self, cp: &mut Compactor, ax: bool) -> Result<bool, String> {
        let real = self.all_tiles();
        self.ensure_ids(cp, &real);
        let pseudo: Vec<K> = self
            .reserved
            .iter()
            .copied()
            .filter(|k| !self.occupied.contains_key(k))
            .collect();
        let all: Vec<El> = real
            .iter()
            .map(|&t| El::Real(t))
            .chain(pseudo.iter().map(|&k| El::Pseudo(k)))
            .collect();
        let index: HashMap<El, usize> = all.iter().enumerate().map(|(i, &e)| (e, i)).collect();
        let xy = |c: &Ctx, e: El| -> (i32, i32, i32) {
            match e {
                El::Real(t) => (c.ts[t].x, c.ts[t].y, c.ts[t].size),
                El::Pseudo((x, y)) => (x, y, 1),
            }
        };
        let pos = |c: &Ctx, e: El| {
            let (x, y, _) = xy(c, e);
            if ax {
                y
            } else {
                x
            }
        };
        let cross = |c: &Ctx, e: El| {
            let (x, y, _) = xy(c, e);
            if ax {
                x
            } else {
                y
            }
        };
        let elo = |c: &Ctx, e: El| lo(xy(c, e).2);
        let ehi = |c: &Ctx, e: El| hi(xy(c, e).2);
        let mut grid: IndexMap<K, El> = IndexMap::new();
        for &e in &all {
            let (x, y, s) = xy(self, e);
            for a in x - lo(s)..=x + hi(s) {
                for b in y - lo(s)..=y + hi(s) {
                    grid.insert((a, b), e);
                }
            }
        }
        // (i, j, c): v[j] - v[i] >= c. `None` index or NaN bound: a no-op edge in the JS.
        let mut edges: Vec<(usize, usize, i32)> = Vec::new();
        let mut ge = |a: Option<El>, b: Option<El>, c: Option<i32>, edges: &mut Vec<(usize, usize, i32)>| {
            if let (Some(a), Some(b), Some(c)) = (a, b, c) {
                edges.push((index[&a], index[&b], c));
            }
        };
        let same =
            |c: &Ctx,
             a: El,
             b: El,
             edges: &mut Vec<(usize, usize, i32)>,
             ge: &mut dyn FnMut(Option<El>, Option<El>, Option<i32>, &mut Vec<(usize, usize, i32)>)| {
                let d = pos(c, b) - pos(c, a);
                ge(Some(a), Some(b), Some(d), edges);
                ge(Some(b), Some(a), Some(-d), edges);
            };
        let pair = |a: El, b: El| {
            let (i, j) = (index[&a], index[&b]);
            if i < j {
                (i, j)
            } else {
                (j, i)
            }
        };
        let mut rigid: HashSet<(usize, usize)> = HashSet::new();
        let is_pseudo = |e: El| matches!(e, El::Pseudo(_));
        for (&(x, y), &a) in &grid {
            for d in [DIRS[R as usize], DIRS[U as usize]] {
                let Some(&b) = grid.get(&(x + d[0], y + d[1])) else {
                    continue;
                };
                if b == a || rigid.contains(&pair(a, b)) {
                    continue;
                }
                if is_pseudo(a) || is_pseudo(b) || !self.inert(cp, Some(a), Some(b)) {
                    rigid.insert(pair(a, b));
                    same(self, a, b, &mut edges, &mut ge);
                }
            }
        }
        for &t in &real {
            if scanned(&self.ts[t].block) {
                if let Some(to) = self.direction_target(t) {
                    rigid.insert(pair(El::Real(t), El::Real(to)));
                    same(self, El::Real(t), El::Real(to), &mut edges, &mut ge);
                }
            }
        }
        for i in 0..all.len() {
            for j in i + 1..all.len() {
                let (a, b) = (all[i], all[j]);
                if rigid.contains(&(i, j)) {
                    continue;
                }
                let apart = (cross(self, b) - elo(self, b) - cross(self, a) - ehi(self, a))
                    .max(cross(self, a) - elo(self, a) - cross(self, b) - ehi(self, b));
                if apart > 1 {
                    continue;
                }
                let (l, r) = if pos(self, a) < pos(self, b) { (a, b) } else { (b, a) };
                if pos(self, r) - elo(self, r) <= pos(self, l) + ehi(self, l) {
                    continue;
                }
                let loose = (!is_pseudo(a) && !is_pseudo(b) && self.inert(cp, Some(a), Some(b)))
                    || (is_pseudo(a) || is_pseudo(b))
                        && self.kind(cp, Some(if is_pseudo(a) { b } else { a })) == Kind::Linked
                        && !(is_pseudo(a) && is_pseudo(b));
                if apart == 1 && loose {
                    continue;
                }
                let c = ehi(self, l) + elo(self, r) + 1 + if apart <= 0 && !loose { 1 } else { 0 };
                ge(Some(l), Some(r), Some(c), &mut edges);
            }
        }
        for &t in &real {
            if let Some(p) = self.ts[t].point() {
                let to = self.at_tile(self.ts[t].x + p[0], self.ts[t].y + p[1]).map(El::Real);
                let d = if ax { p[1] } else { p[0] };
                let range = bridge_range(&self.ts[t].block);
                if d == 0 {
                    same(self, El::Real(t), to.expect("bridge target"), &mut edges, &mut ge);
                } else if d > 0 {
                    ge(Some(El::Real(t)), to, Some(1), &mut edges);
                    ge(to, Some(El::Real(t)), range.map(|r| -r), &mut edges);
                } else {
                    ge(to, Some(El::Real(t)), Some(1), &mut edges);
                    ge(Some(El::Real(t)), to, range.map(|r| -r), &mut edges);
                }
            }
        }
        if !self.boosters.is_empty() {
            if let Some(od) = self.a.overdrive.as_ref().filter(|_| self.a.optimize_grid) {
                let r_eff = od.range - 0.25;
                let offset = |s: i32| (s as f64 - 1.0) / 2.0 - lo(s) as f64;
                for &c in &self.boost_targets {
                    let ct = self.bodies[c].t;
                    let (cx, cy, csz) = (self.ts[ct].x, self.ts[ct].y, self.ts[ct].size);
                    let best_b = self
                        .boosters
                        .iter()
                        .filter_map(|b| {
                            let (bx, by, bsz) = (self.ts[b.t].x, self.ts[b.t].y, self.ts[b.t].size);
                            let dx = cx as f64 + offset(csz) - bx as f64 - offset(bsz);
                            let dy = cy as f64 + offset(csz) - by as f64 - offset(bsz);
                            let d2 = dx * dx + dy * dy;
                            (d2 <= r_eff * r_eff).then_some((d2, b.t))
                        })
                        .min_by(|a, b| a.0.total_cmp(&b.0))
                        .map(|(_, bt)| bt);
                    if let Some(bt) = best_b {
                        let bsz = self.ts[bt].size;
                        let off_diff = offset(csz) - offset(bsz);
                        let dc = (cross(self, El::Real(ct)) - cross(self, El::Real(bt))) as f64 + off_diff;
                        let max_abs = (r_eff * r_eff - dc * dc).max(0.0).sqrt();
                        let cur_dp = pos(self, El::Real(ct)) - pos(self, El::Real(bt));
                        let max_dp = ((max_abs - off_diff).floor() as i32).max(cur_dp);
                        let min_dp = ((-max_abs - off_diff).ceil() as i32).min(cur_dp);
                        ge(Some(El::Real(bt)), Some(El::Real(ct)), Some(min_dp), &mut edges);
                        ge(Some(El::Real(ct)), Some(El::Real(bt)), Some(-max_dp), &mut edges);
                    } else {
                        for b in &self.boosters {
                            let d = (pos(self, El::Real(ct)) - pos(self, El::Real(b.t))).abs();
                            ge(Some(El::Real(b.t)), Some(El::Real(ct)), Some(-d), &mut edges);
                            ge(Some(El::Real(ct)), Some(El::Real(b.t)), Some(-d), &mut edges);
                        }
                    }
                }
            } else {
                for b in &self.boosters {
                    for &c in &self.boost_targets {
                        let ct = self.bodies[c].t;
                        let d = (pos(self, El::Real(ct)) - pos(self, El::Real(b.t))).abs();
                        ge(Some(El::Real(b.t)), Some(El::Real(ct)), Some(-d), &mut edges);
                        ge(Some(El::Real(ct)), Some(El::Real(b.t)), Some(-d), &mut edges);
                    }
                }
            }
        }
        let base = real
            .iter()
            .map(|&t| pos(self, El::Real(t)) - elo(self, El::Real(t)))
            .min()
            .unwrap();
        let mut v: Vec<i32> = all
            .iter()
            .map(|&e| {
                if is_pseudo(e) {
                    pos(self, e).min(base - 1)
                } else {
                    base + elo(self, e)
                }
            })
            .collect();
        let mut pass = 0;
        let mut changed = true;
        while changed {
            if pass > all.len() + 2 {
                return Err("compaction constraints are inconsistent".into());
            }
            changed = false;
            for &(i, j, c) in &edges {
                if v[i] + c > v[j] {
                    v[j] = v[i] + c;
                    changed = true;
                }
            }
            pass += 1;
        }
        if all.iter().enumerate().all(|(i, &e)| v[i] == pos(self, e)) {
            return Ok(false);
        }
        let targets: Vec<(T, T)> = real
            .iter()
            .filter_map(|&t| {
                let p = self.ts[t].point()?;
                Some((
                    t,
                    self.at_tile(self.ts[t].x + p[0], self.ts[t].y + p[1])
                        .expect("bridge target"),
                ))
            })
            .collect();
        let partners: Vec<(T, Option<T>)> = real
            .iter()
            .filter(|&&t| scanned(&self.ts[t].block))
            .map(|&t| (t, self.direction_target(t)))
            .collect();
        let marked: Vec<(usize, T, i32, i32)> = self
            .marks()
            .into_iter()
            .map(|m| {
                let o = &self.outs[m];
                let (mx, my) = o.mark.unwrap();
                (m, o.t, mx - self.ts[o.t].x, my - self.ts[o.t].y)
            })
            .collect();
        let before = self.snapshot();
        let mut new_reserved: IndexSet<K> = IndexSet::new();
        for (i, &e) in all.iter().enumerate() {
            match e {
                El::Real(t) => {
                    if ax {
                        self.ts[t].y = v[i];
                    } else {
                        self.ts[t].x = v[i];
                    }
                }
                El::Pseudo((x, y)) => {
                    new_reserved.insert(if ax { (x, v[i]) } else { (v[i], y) });
                }
            }
        }
        for (t, to) in targets {
            let p = [self.ts[to].x - self.ts[t].x, self.ts[to].y - self.ts[t].y];
            let cfg = self.ts[t].config.clone().unwrap_or_default();
            self.ts[t].config = Some(Config { point: Some(p), ..cfg });
        }
        for (m, t, dx, dy) in marked {
            self.outs[m].mark = Some((self.ts[t].x + dx, self.ts[t].y + dy));
        }
        self.reserved = new_reserved;
        self.rebuild(&real);
        if partners.iter().any(|&(t, to)| self.direction_target(t) != to) {
            self.restore(&before);
            return Ok(false);
        }
        Ok(true)
    }

    fn compact(&mut self, cp: &mut Compactor, limit: f64) -> Result<f64, String> {
        let mut count = 0.0;
        let across = self.a.compact_across;
        let mut changed = true;
        while changed && count < limit {
            changed = false;
            for ax in if across { [false, true] } else { [true, false] } {
                if count < limit && self.compact_axis(cp, ax)? {
                    count += 1.0;
                    changed = true;
                }
            }
            for axis_y in if across { [false, true] } else { [true, false] } {
                let all = self.all_tiles();
                let along = |t: T| if axis_y { self.ts[t].y } else { self.ts[t].x };
                let min = all.iter().map(|&t| along(t) - self.tlo(t)).min().unwrap_or(i32::MAX);
                let max = all.iter().map(|&t| along(t) + self.thi(t)).max().unwrap_or(i32::MIN);
                let mut line = max;
                while line >= min && count < limit {
                    if self.remove_line(cp, axis_y, line) {
                        count += 1.0;
                        changed = true;
                    }
                    line -= 1;
                }
            }
        }
        Ok(count)
    }

    fn try_place_power(&mut self, compacted: bool) -> Result<Option<Vec<Node>>, String> {
        for i in 0..self.consumers.len() {
            let b = self.consumers[i];
            let t = self.bodies[b].t;
            self.bodies[b].x = self.ts[t].x;
            self.bodies[b].y = self.ts[t].y;
        }
        match self.place_power(compacted) {
            Ok(nodes) => Ok(Some(nodes)),
            Err(e) => {
                if e.starts_with("a power node cannot reach")
                    || e.starts_with("power nodes could not be joined")
                    || e.starts_with("no room for an Erekir beam power inlet")
                    || e.starts_with("no Erekir beam route")
                {
                    Ok(None)
                } else {
                    Err(e)
                }
            }
        }
    }

    /// `runPower()` (with the compaction that precedes it).
    pub(super) fn run_power(&mut self) -> Result<Vec<Node>, String> {
        let a = self.a;
        let mut cp = self.compactor();
        let original = self.snapshot();
        let removed = if a.compact {
            self.compact(&mut cp, f64::INFINITY)?
        } else {
            0.0
        };
        let flush = a.flush != 0;
        if removed == 0.0 {
            return self.place_power(flush || a.split_raw);
        }
        let attempt = |c: &mut Ctx, cp: &mut Compactor, n: f64| -> Result<Option<Vec<Node>>, String> {
            c.restore(&original);
            c.compact(cp, n)?;
            c.try_place_power(n > 0.0 || flush)
        };
        if let Some(nodes) = attempt(self, &mut cp, removed)? {
            return Ok(nodes);
        }
        let (mut good, mut bad) = (0.0, removed);
        while bad - good > 1.0 {
            let mid = ((good + bad) / 2.0f64).floor();
            self.restore(&original);
            if attempt(self, &mut cp, mid)?.is_some() {
                good = mid;
            } else {
                bad = mid;
            }
        }
        if a.optimize_grid && !self.erekir {
            // A single bad cut can disconnect the grid, but later cuts
            // on the other axis may still work. Keep only powered steps.
            self.restore(&original);
            self.compact(&mut cp, good)?;
            let mut any_compacted = good > 0.0;
            let across = a.compact_across;
            for _ in 0..2 {
                let mut progress = false;
                for ax in if across { [false, true] } else { [true, false] } {
                    let snap = self.snapshot();
                    if self.compact_axis(&mut cp, ax)? {
                        let after_step = self.snapshot();
                        if self.try_place_power(true)?.is_some() {
                            self.restore(&after_step);
                            progress = true;
                            any_compacted = true;
                        } else {
                            self.restore(&snap);
                        }
                    }
                }
                for axis_y in if across { [false, true] } else { [true, false] } {
                    let all = self.all_tiles();
                    let along = |t: T| if axis_y { self.ts[t].y } else { self.ts[t].x };
                    let min = all.iter().map(|&t| along(t) - self.tlo(t)).min().unwrap_or(i32::MAX);
                    let max = all.iter().map(|&t| along(t) + self.thi(t)).max().unwrap_or(i32::MIN);
                    let mut line = max;
                    while line >= min {
                        let snap = self.snapshot();
                        if self.remove_line(&mut cp, axis_y, line) {
                            let after_step = self.snapshot();
                            if self.try_place_power(true)?.is_some() {
                                self.restore(&after_step);
                                progress = true;
                                any_compacted = true;
                            } else {
                                self.restore(&snap);
                            }
                        }
                        line -= 1;
                    }
                }
                if !progress {
                    break;
                }
            }
            for i in 0..self.consumers.len() {
                let b = self.consumers[i];
                let t = self.bodies[b].t;
                self.bodies[b].x = self.ts[t].x;
                self.bodies[b].y = self.ts[t].y;
            }
            return self.place_power(any_compacted || flush || a.split_raw);
        }
        match attempt(self, &mut cp, good)? {
            Some(nodes) => Ok(nodes),
            None => {
                self.restore(&original);
                self.place_power(flush || a.split_raw)
            }
        }
    }
}

#[allow(dead_code)]
fn _unused() -> f64 {
    js::sum([])
}
