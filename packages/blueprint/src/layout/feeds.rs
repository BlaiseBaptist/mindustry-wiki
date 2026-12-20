//! Item inlet clean-up and Erekir duct resolution (gen/blueprint.js layout ~2284–2354).

use indexmap::{IndexMap, IndexSet};

use crate::consts::{BUS_MAX, DIRS, PHASE};
use crate::shared::belt_for;

use super::ctx::{dir, Ctx, T};

impl Ctx<'_> {
    pub(super) fn item_feeds(&mut self) -> Result<(), String> {
        let feeds: Vec<(T, f64)> = self.items.values().flatten().map(|f| (f.t, f.rate)).collect();
        let ports: IndexSet<T> = feeds.iter().map(|f| f.0).collect();
        for &(t, rate) in &feeds {
            let (dx, dy) = dir(self.ts[t].rot);
            let (tx, ty) = (self.ts[t].x, self.ts[t].y);
            if self.is_occ(tx - dx, ty - dy) {
                return Err("no room for an item inlet feed".into());
            }
            if self.erekir && self.a.dedicated.is_none() {
                self.ts[t].block = "armored-duct".into();
            }
            let next = self.occ(tx + dx, ty + dy);
            let rot = self.ts[t].rot;
            let clear = |c: &Ctx, side: Option<T>| match side {
                None => true,
                Some(s) => ports.contains(&s) && rot == c.ts[s].rot,
            };
            let ok = !self.a.banked_lanes
                && self.ts[t].block == PHASE
                && rate <= BUS_MAX
                && next.is_some_and(|n| {
                    let n = &self.ts[n];
                    n.block == PHASE && n.point().is_some_and(|p| dx * p[0] + dy * p[1] >= 0)
                })
                && clear(self, self.occ(tx - dy, ty + dx))
                && clear(self, self.occ(tx + dy, ty - dx));
            if ok {
                self.ts[t].block = belt_for(rate).into();
                self.ts[t].config = None;
                self.drop_consumer(t);
            }
        }
        Ok(())
    }

    pub(super) fn erekir_ducts(&mut self) -> Result<(), String> {
        let bridge = self.bridge;
        let mut arrivals: IndexMap<T, i32> = IndexMap::new();
        let links = self.native_links.clone();
        for &(a, b, r) in &links {
            *arrivals.entry(b).or_insert(0) += 1;
            self.ts[a].rot = r;
            let (dx, dy) = dir(r);
            let length = (self.ts[b].x - self.ts[a].x).abs() + (self.ts[b].y - self.ts[a].y).abs();
            for i in 1..length {
                let (x, y) = (self.ts[a].x + dx * i, self.ts[a].y + dy * i);
                if self.is_res(x, y) {
                    return Err("no room for a duct across a port".into());
                }
                self.put1(bridge, x, y, r)?;
            }
        }
        const BRIDGE_RANGE: i32 = 4;
        // tile → target (None = a terminal).
        let mut bridges: IndexMap<T, Option<T>> = IndexMap::new();
        let beside_crafter = |c: &Ctx, t: T| {
            DIRS.iter().any(|d| {
                c.occ(c.ts[t].x + d[0], c.ts[t].y + d[1])
                    .is_some_and(|o| c.ts[o].size > 1)
            })
        };
        let unambiguous = |c: &Ctx, bridges: &IndexMap<T, Option<T>>| {
            bridges.iter().all(|(&a, &b)| {
                let (dx, dy) = dir(c.ts[a].rot);
                for i in 1..=BRIDGE_RANGE {
                    if let Some(t) = c.at_tile(c.ts[a].x + dx * i, c.ts[a].y + dy * i) {
                        if bridges.contains_key(&t) {
                            return Some(t) == b;
                        }
                    }
                }
                b.is_none()
            })
        };
        for &(from, to, r) in &links {
            let (dx, dy) = dir(r);
            let (fx, fy) = (self.ts[from].x, self.ts[from].y);
            let length = (self.ts[to].x - fx).abs() + (self.ts[to].y - fy).abs();
            let along = |c: &Ctx, i: i32| c.at_tile(fx + dx * i, fy + dy * i);
            let mut i = 0;
            while i + 3 <= length {
                let a = along(self, i);
                let n = BRIDGE_RANGE.min(length - i);
                let b = along(self, i + n);
                let skip = match (a, b) {
                    (Some(a), Some(b)) => {
                        beside_crafter(self, a)
                            || self.ts[b].rot == (r + 2) % 4
                            || arrivals.get(&b).copied().unwrap_or(0) > 1
                            || [a, b].iter().any(|t| {
                                self.native_ports.contains(t) || self.pickups.contains(t) || bridges.contains_key(t)
                            })
                    }
                    _ => true,
                };
                if skip {
                    i += 1;
                    continue;
                }
                let (a, b) = (a.unwrap(), b.unwrap());
                bridges.insert(a, Some(b));
                bridges.insert(b, None);
                if !unambiguous(self, &bridges) {
                    bridges.shift_remove(&a);
                    bridges.shift_remove(&b);
                    i += 1;
                    continue;
                }
                self.ts[a].block = "duct-bridge".into();
                self.ts[b].block = "duct-bridge".into();
                for j in i + 1..i + n {
                    let k = (fx + dx * j, fy + dy * j);
                    self.occupied.shift_remove(&k);
                    self.tiles.shift_remove(&k);
                }
                i += n; // never delete a terminal in a second jump
                i += 1;
            }
        }
        let all = self.all_tiles();
        for &t in &all {
            if self.ts[t].block == bridge && !self.pickups.contains(&t) {
                self.ts[t].block = "armored-duct".into();
            }
        }
        for &t in &all {
            if self.ts[t].block != "armored-duct" || self.native_ports.contains(&t) {
                continue;
            }
            let (dx, dy) = dir(self.ts[t].rot);
            let (x, y) = (self.ts[t].x, self.ts[t].y);
            let back = self.occ(x - dx, y - dy);
            if let Some(b) = back {
                let bb = &self.ts[b].block;
                if (bb == bridge || bb == "armored-duct")
                    && self.ts[b].rot == self.ts[t].rot
                    && !self.is_occ(x - dy, y + dx)
                    && !self.is_occ(x + dy, y - dx)
                {
                    self.ts[t].block = bridge.into();
                }
            }
        }
        Ok(())
    }
}
