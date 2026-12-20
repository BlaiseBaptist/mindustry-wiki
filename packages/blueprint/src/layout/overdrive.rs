//! Overdrive projectors and their fuel lines (gen/blueprint.js layout ~2727–2987).

use indexmap::{IndexMap, IndexSet};

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, DIRS, L, PHASE, R, SERPULO_BRIDGE, U};
use crate::js::{self, Truthy};
use crate::shared::{append, belt_for};
use crate::types::Config;

use super::ctx::{dir, dir_index, hi, lo, Booster, Ctx, FeedRef, Out, Spot, K, T};

struct FuelRoute {
    from: K,
    starts: Vec<K>,
}

#[derive(Clone, Debug)]
struct Via {
    at: K,
    hop: Option<K>,
    d: i32,
}

impl Ctx<'_> {
    fn dumps_items(&self, t: Option<T>, share_fuel: bool) -> bool {
        let Some(t) = t else { return false };
        let b = &self.ts[t].block;
        ((b == SERPULO_BRIDGE || b == PHASE) && self.ts[t].point().is_none())
            || (b == "overflow-gate" || b == "underflow-gate") && (!self.internal.is_empty() || share_fuel)
            || self
                .crafters
                .iter()
                .any(|&c| self.bodies[c].t == t && !self.stage(c).item_outputs.is_empty())
    }

    fn pushes_into(&self, k: K, x: i32, y: i32, planned: &IndexSet<K>, share_fuel: bool) -> bool {
        if planned.contains(&k) {
            return true;
        }
        let Some(q) = self.occupied.get(&k).copied() else {
            return false;
        };
        let b = self.ts[q].block.as_str();
        if matches!(
            b,
            "sorter" | "inverted-sorter" | "overflow-gate" | "underflow-gate" | "router" | "distributor" | "unloader"
        ) {
            return true;
        }
        if b == "conveyor" || b == "titanium-conveyor" {
            let (dx, dy) = dir(self.ts[q].rot);
            return self.ts[q].x + dx == x && self.ts[q].y + dy == y;
        }
        self.dumps_items(Some(q), share_fuel)
    }

    fn quiet(&self, x: i32, y: i32, except: &[K], planned: &IndexSet<K>, share_fuel: bool) -> bool {
        DIRS.iter().all(|d| {
            let k = (x + d[0], y + d[1]);
            except.contains(&k) || !self.pushes_into(k, x, y, planned, share_fuel)
        })
    }

    fn clear(&self, x: i32, y: i32) -> bool {
        !self.is_occ(x, y) && !self.is_res(x, y)
    }

    pub(super) fn overdrive(&mut self) -> Result<(), String> {
        let a = self.a;
        let products = &a.fed.products;
        self.boost_targets = self
            .crafters
            .iter()
            .copied()
            .filter(|&c| self.stage(c).boost > 1.0)
            .collect();
        if let Some(od) = &a.overdrive {
            if let Some(internal) = &od.internal {
                for res in internal.keys() {
                    if od.fuel.get(res).truthy() && self.outs.contains_key(res) {
                        self.internal.insert(res.clone());
                    }
                }
            }
        }
        let share_fuel = a.banked_lanes;
        let mut planned: IndexSet<K> = IndexSet::new();
        let mut fuel_spots: IndexMap<String, Vec<usize>> = IndexMap::new();
        let mut fuel_routes: IndexMap<String, FuelRoute> = IndexMap::new();
        if self.boost_targets.is_empty() {
            return Ok(());
        }
        let od = match &a.overdrive {
            Some(od) if !self.erekir => od,
            _ => return Err("overdrive is not buildable with this layout".into()),
        };
        let (block, size, range) = (od.block.as_str(), od.size, od.range);
        let fuels: Vec<(String, f64)> = od.fuel.iter().map(|(k, v)| (k.clone(), *v)).collect();
        let offset = |s: i32| (s as f64 - 1.0) / 2.0 - lo(s) as f64;
        let distance = |ax: i32, ay: i32, asz: i32, bx: i32, by: i32, bsz: i32| {
            js::hypot2(
                ax as f64 + offset(asz) - bx as f64 - offset(bsz),
                ay as f64 + offset(asz) - by as f64 - offset(bsz),
            )
        };
        let mut uncovered: IndexSet<T> = self.boost_targets.iter().map(|&c| self.bodies[c].t).collect();
        let mut accepted: Vec<String> = od.fuel.keys().cloned().collect();
        accepted.push("phase-fabric".into());
        if block == "overdrive-dome" {
            accepted.push("silicon".into());
        }
        let accepted: IndexSet<String> = accepted.into_iter().collect();
        let spills_fuel = |c: &Ctx, t: Option<T>, d: i32| -> bool {
            let Some(t) = t else { return false };
            let b = c.ts[t].block.as_str();
            if (b == SERPULO_BRIDGE || b == PHASE) && c.ts[t].point().is_none() {
                return true;
            }
            if b.ends_with("gate") || b.ends_with("sorter") {
                return true;
            }
            if b.ends_with("conveyor") && c.ts[t].rot == (d + 2) % 4 {
                return true;
            }
            c.crafters
                .iter()
                .any(|&cr| c.bodies[cr].t == t && accepted.iter().any(|res| c.stage(cr).item_outputs.get(res).truthy()))
        };
        let internal: Vec<String> = self.internal.iter().cloned().collect();
        for res in &internal {
            let o = self.outs[res].t;
            let orot = self.ts[o].rot;
            let (dx, dy) = dir(orot);
            let (sx, sy) = (self.ts[o].x + dx, self.ts[o].y + dy);
            let sk = (sx, sy);
            let ir = od.internal.as_ref().unwrap()[res];
            let rate = products.get(res).map_or(0.0, |p| p.rate) + ir;
            let fast_tap = self.ts[o].block == PHASE && rate > BUS_MAX + 1e-9 && rate <= BUS_MAX_PHASE + 1e-9;
            let sides: Vec<K> = [orot + 1, orot + 3]
                .iter()
                .map(|&r| {
                    let (ex, ey) = dir(r % 4);
                    (sx + ex, sy + ey)
                })
                .collect();
            let mut ds = vec![1, 2, 3];
            if fast_tap {
                ds.push(4);
            }
            if (!fast_tap && rate > BUS_MAX + 1e-9)
                || rate > BUS_MAX_PHASE + 1e-9
                || self.occupied.contains_key(&sk)
                || ds.iter().any(|d| !self.clear(sx + d * dx, sy + d * dy))
                || sides.iter().any(|s| self.occupied.contains_key(s))
                || !self.quiet(sx + dx, sy + dy, &[sk], &planned, share_fuel)
            {
                return Err(format!("no room for the {res} overdrive fuel tap"));
            }
            self.put1("underflow-gate", sx, sy, 0)?;
            let out;
            if fast_tap {
                self.put(
                    PHASE,
                    sx + dx,
                    sy + dy,
                    orot,
                    Some(Config {
                        point: Some([dx, dy]),
                        ..Default::default()
                    }),
                    1,
                )?;
                let t = self.put1(PHASE, sx + 2 * dx, sy + 2 * dy, orot)?;
                out = self.reserve(t, 1);
                self.reserved.insert((sx + 4 * dx, sy + 4 * dy));
            } else {
                let t = self.put1(belt_for(rate), sx + dx, sy + dy, orot)?;
                out = self.reserve(t, 1);
                self.reserved.insert((sx + 3 * dx, sy + 3 * dy));
            }
            for s in &sides {
                self.reserved.insert(*s);
            }
            for d in self.dedicated_outs.iter_mut() {
                if *d == o {
                    *d = out;
                }
            }
            self.outs.insert(
                res.clone(),
                Out {
                    t: out,
                    mark: None,
                    side: None,
                },
            );
            fuel_routes.insert(
                res.clone(),
                FuelRoute {
                    from: sk,
                    starts: sides,
                },
            );
        }
        while !uncovered.is_empty() {
            let (x0, x1, y0, y1) = self.extent();
            let margin = size + 1;
            struct Best {
                x: i32,
                y: i32,
                cover: Vec<T>,
                area: i32,
                ports: Vec<(i32, i32, i32)>,
                dist: f64,
                fuel_dist: f64,
            }
            let mut best: Option<Best> = None;
            for y in y0 - margin..=y1 + margin {
                for x in x0 - margin..=x1 + margin {
                    let (xl, xr, yb, yt) = (x - lo(size), x + hi(size), y - lo(size), y + hi(size));
                    let area = (x1.max(xr) - x0.min(xl) + 1) * (y1.max(yt) - y0.min(yb) + 1);
                    let cover: Vec<T> = uncovered
                        .iter()
                        .copied()
                        .filter(|&c| distance(x, y, size, self.ts[c].x, self.ts[c].y, self.ts[c].size) <= range - 0.25)
                        .collect();
                    if cover.is_empty()
                        || best.as_ref().is_some_and(|b| {
                            cover.len() < b.cover.len() || cover.len() == b.cover.len() && area > b.area
                        })
                    {
                        continue;
                    }
                    let mut fits = true;
                    for i in xl..=xr {
                        for j in yb..=yt {
                            if !self.clear(i, j) {
                                fits = false;
                            }
                        }
                    }
                    if !fits {
                        continue;
                    }
                    let mut faces: Vec<(i32, i32, i32)> = Vec::new();
                    for i in xl..=xr {
                        faces.push((i, yb - 1, 3));
                        faces.push((i, yt + 1, U));
                    }
                    for j in yb..=yt {
                        faces.push((xl - 1, j, L));
                        faces.push((xr + 1, j, R));
                    }
                    if faces.iter().any(|&(i, j, d)| spills_fuel(self, self.occ(i, j), d)) {
                        continue;
                    }
                    let mut ports: Vec<(i32, i32, i32)> = faces
                        .into_iter()
                        .filter(|&(i, j, d)| {
                            let (dx, dy) = dir(d);
                            self.clear(i, j)
                                && self.clear(i + dx, j + dy)
                                && !self.is_occ(i - dy, j + dx)
                                && !self.is_occ(i + dy, j - dx)
                                && ![(i, j), (i + dx, j + dy)].iter().any(|&(a, b)| {
                                    DIRS.iter()
                                        .any(|e| self.dumps_items(self.occ(a + e[0], b + e[1]), share_fuel))
                                })
                        })
                        .collect();
                    let outside = |a: i32, b: i32| -> f64 { (a < x0 || a > x1 || b < y0 || b > y1) as i32 as f64 };
                    js::sort_by(&mut ports, |p, q| outside(p.0, p.1) - outside(q.0, q.1));
                    let mut picked: Vec<usize> = Vec::new();
                    for (res, _) in &fuels {
                        let tap = fuel_routes.get(res).map(|r| r.starts[0]);
                        let mut near: Vec<usize> = (0..ports.len()).collect();
                        if let Some(tap) = tap {
                            js::sort_by(&mut near, |&a, &b| {
                                let (pa, pb) = (ports[a], ports[b]);
                                ((pa.0 - tap.0).abs() + (pa.1 - tap.1).abs()
                                    - (pb.0 - tap.0).abs()
                                    - (pb.1 - tap.1).abs()) as f64
                            });
                        }
                        let p = near.into_iter().find(|&q| {
                            let (i, j, d) = ports[q];
                            !picked.contains(&q)
                                && (self.internal.is_empty() && !share_fuel
                                    || picked.iter().all(|&pq| {
                                        let (a, b, _) = ports[pq];
                                        (a - i).abs().max((b - j).abs()) >= 3
                                    }))
                                && (!self.internal.contains(res) && !share_fuel || {
                                    let (dx, dy) = dir(d);
                                    self.quiet(i, j, &[], &planned, share_fuel)
                                        && self.quiet(i + dx, j + dy, &[], &planned, share_fuel)
                                        && [(i - dy, j + dx), (i + dy, j - dx)].iter().any(|&(a, b)| {
                                            self.clear(a, b) && self.quiet(a, b, &[(i, j)], &planned, share_fuel)
                                        })
                                })
                        });
                        let Some(p) = p else { break };
                        picked.push(p);
                    }
                    if picked.len() < fuels.len() {
                        continue;
                    }
                    let dist = js::sum(
                        cover
                            .iter()
                            .map(|&c| distance(x, y, size, self.ts[c].x, self.ts[c].y, self.ts[c].size)),
                    );
                    let fuel_dist = js::sum(picked.iter().enumerate().map(|(i, &q)| {
                        let (px, py, _) = ports[q];
                        match fuel_routes.get(&fuels[i].0) {
                            Some(r) => {
                                js::min_of(r.starts.iter().map(|&(a, b)| ((px - a).abs() + (py - b).abs()) as f64))
                            }
                            None => 0.0,
                        }
                    }));
                    let better = match &best {
                        None => true,
                        Some(b) => {
                            cover.len() > b.cover.len()
                                || area < b.area
                                || area == b.area
                                    && if a.fuel_near {
                                        fuel_dist < b.fuel_dist || fuel_dist == b.fuel_dist && dist < b.dist
                                    } else {
                                        dist < b.dist
                                    }
                        }
                    };
                    if better {
                        best = Some(Best {
                            x,
                            y,
                            cover,
                            area,
                            ports: picked.iter().map(|&q| ports[q]).collect(),
                            dist,
                            fuel_dist,
                        });
                    }
                }
            }
            let Some(best) = best else {
                return Err(format!("no room for {block} and its fuel feeds within overdrive range"));
            };
            let (x, y) = (best.x, best.y);
            let t = self.put(block, x, y, 0, None, size)?;
            let booster = self.boosters.len();
            self.boosters.push(Booster { t, feeds: vec![] });
            let b = self.body(x, y, size, t, None, None, 0);
            self.consumers.push(b);
            for c in &best.cover {
                uncovered.shift_remove(c);
            }
            for (i, (res, burn)) in fuels.iter().enumerate() {
                let (x, y, d) = best.ports[i];
                if self.internal.contains(res) || share_fuel {
                    let (dx, dy) = dir(d);
                    let spot = Spot {
                        x,
                        y,
                        dir: d,
                        booster,
                        entry: (x + dx, y + dy),
                        sides: [(x - dy, y + dx), (x + dy, y - dx)],
                    };
                    for p in [(x, y), spot.entry, spot.sides[0], spot.sides[1]] {
                        self.reserved.insert(p);
                    }
                    planned.insert((x, y));
                    self.spots.push(spot);
                    let sid = self.spots.len() - 1;
                    append(&mut fuel_spots, res.clone(), sid);
                    self.boosters[booster].feeds.push(FeedRef::Spot(sid));
                    continue;
                }
                let rate = burn * 1.1;
                let f = self.put1(belt_for(rate), x, y, (d + 2) % 4)?;
                self.reserve(f, -1);
                self.append_item(res, f, rate);
                self.boosters[booster].feeds.push(FeedRef::Tile(f));
            }
        }
        if share_fuel {
            for (res, burn) in &fuels {
                if self.internal.contains(res) {
                    continue;
                }
                let spots = fuel_spots.get_mut(res).expect("fuel spots");
                let source = spots.remove(0);
                let gate = !spots.is_empty();
                let n_left = spots.len();
                let sp = self.spots[source].clone();
                let t = self.put1(
                    if gate { "overflow-gate" } else { "conveyor" },
                    sp.x,
                    sp.y,
                    (sp.dir + 2) % 4,
                )?;
                planned.shift_remove(&(sp.x, sp.y));
                let feeds = &mut self.boosters[sp.booster].feeds;
                if let Some(i) = feeds.iter().position(|f| *f == FeedRef::Spot(source)) {
                    feeds[i] = FeedRef::Tile(t);
                }
                self.append_item(res, t, burn * 1.1 * (n_left + 1) as f64);
                if gate {
                    fuel_routes.insert(
                        res.clone(),
                        FuelRoute {
                            from: (sp.x, sp.y),
                            starts: sp.sides.to_vec(),
                        },
                    );
                }
            }
        }
        let (ox0, ox1, oy0, oy1) = self.extent();
        let bounds = (ox0 - 8, ox1 + 8, oy0 - 8, oy1 + 8);
        let out_pen = |x: i32, y: i32| -> i32 {
            (if x < ox0 {
                ox0 - x
            } else if x > ox1 {
                x - ox1
            } else {
                0
            }) * 18
                + (if y < oy0 {
                    oy0 - y
                } else if y > oy1 {
                    y - oy1
                } else {
                    0
                }) * 18
        };
        let mut lanes: IndexSet<K> = IndexSet::new();
        let mut lane = |c: &Ctx, t: T, d: i32| {
            let (dx, dy) = dir(d);
            for k in 1..=2 {
                lanes.insert((c.ts[t].x + k * dx, c.ts[t].y + k * dy));
            }
        };
        for f in self.items.values().chain(self.liquid_ports.values()).flatten() {
            lane(self, f.t, (self.ts[f.t].rot + 2) % 4);
        }
        let mut outs_t: Vec<Option<T>> = self.outs.values().map(|o| Some(o.t)).collect();
        outs_t.extend(self.dedicated_outs.iter().map(|&t| Some(t)));
        outs_t.push(self.excess);
        outs_t.extend(self.byproducts.iter().map(|b| Some(b.t)));
        for t in outs_t.into_iter().flatten() {
            if self.ts[t].size == 1 {
                lane(self, t, self.ts[t].rot);
            }
        }
        let fuel_order: Vec<String> = fuel_routes.keys().cloned().collect();
        let orders: Vec<Vec<String>> = if fuel_order.len() > 1 {
            vec![fuel_order.clone(), fuel_order.iter().rev().cloned().collect()]
        } else {
            vec![fuel_order]
        };
        let n_orders = orders.len();
        for (i, order) in orders.into_iter().enumerate() {
            let saved = (
                self.tiles.clone(),
                self.occupied.clone(),
                planned.clone(),
                self.boosters.iter().map(|b| b.feeds.clone()).collect::<Vec<_>>(),
                self.reserved.clone(),
            );
            let mut result = Ok(());
            for res in &order {
                result = self.route_fuel(
                    res,
                    &fuel_routes,
                    &fuel_spots,
                    &mut planned,
                    &lanes,
                    bounds,
                    &out_pen,
                    share_fuel,
                );
                if result.is_err() {
                    break;
                }
            }
            match result {
                Ok(()) => break,
                Err(err) => {
                    if i == n_orders - 1 || !err.contains("overdrive fuel route") {
                        return Err(err);
                    }
                    self.tiles = saved.0;
                    self.occupied = saved.1;
                    planned = saved.2;
                    self.reserved = saved.4;
                    for (j, f) in saved.3.into_iter().enumerate() {
                        self.boosters[j].feeds = f;
                    }
                }
            }
        }
        self.fuel_spot_count = fuel_spots.iter().map(|(k, v)| (k.clone(), v.len())).collect();
        Ok(())
    }

    #[allow(clippy::too_many_arguments)]
    fn route_fuel(
        &mut self,
        res: &str,
        fuel_routes: &IndexMap<String, FuelRoute>,
        fuel_spots: &IndexMap<String, Vec<usize>>,
        planned: &mut IndexSet<K>,
        lanes: &IndexSet<K>,
        (bx0, bx1, by0, by1): (i32, i32, i32, i32),
        out_pen: &dyn Fn(i32, i32) -> i32,
        share_fuel: bool,
    ) -> Result<(), String> {
        let route = &fuel_routes[res];
        let mut from = route.from;
        let mut starts = route.starts.clone();
        let mut left: Vec<usize> = fuel_spots.get(res).cloned().unwrap_or_default();
        let fail = || format!("no room for the {res} overdrive fuel route");
        while !left.is_empty() {
            let mut goals: IndexMap<K, usize> = IndexMap::new();
            for &s in &left {
                goals.insert(self.spots[s].entry, s);
            }
            let ok = |c: &Ctx, planned: &IndexSet<K>, x: i32, y: i32, first: bool| -> bool {
                let k = (x, y);
                if x < bx0 || x > bx1 || y < by0 || y > by1 || c.occupied.contains_key(&k) || lanes.contains(&k) {
                    return false;
                }
                if c.reserved.contains(&k) && !goals.contains_key(&k) && !first {
                    return false;
                }
                let mut except = Vec::new();
                if first {
                    except.push(from);
                }
                if let Some(&g) = goals.get(&k) {
                    except.push(c.spot_xy(g));
                }
                c.quiet(x, y, &except, planned, share_fuel)
            };
            let empty = |c: &Ctx, planned: &IndexSet<K>, x: i32, y: i32| {
                let k = (x, y);
                !c.occupied.contains_key(&k) && !c.reserved.contains(&k) && !lanes.contains(&k) && !planned.contains(&k)
            };
            let mut prev: IndexMap<K, Option<Via>> = IndexMap::new();
            let mut cost: IndexMap<K, i32> = IndexMap::new();
            let mut queue: Vec<(i32, i32, i32)> = Vec::new();
            let push = |prev: &mut IndexMap<K, Option<Via>>,
                        cost: &mut IndexMap<K, i32>,
                        queue: &mut Vec<(i32, i32, i32)>,
                        x: i32,
                        y: i32,
                        c: i32,
                        via: Option<Via>| {
                let k = (x, y);
                if cost.get(&k).is_some_and(|&v| v <= c) {
                    return;
                }
                cost.insert(k, c);
                prev.insert(k, via);
                queue.push((c, x, y));
            };
            for &(x, y) in &starts {
                if ok(self, planned, x, y, true) {
                    push(&mut prev, &mut cost, &mut queue, x, y, 0, None);
                }
            }
            let mut end: Option<K> = None;
            while !queue.is_empty() {
                js::sort_by(&mut queue, |a, b| (b.0 - a.0) as f64);
                let (c, x, y) = queue.pop().unwrap();
                if c > cost[&(x, y)] {
                    continue;
                }
                if goals.contains_key(&(x, y)) {
                    end = Some((x, y));
                    break;
                }
                for (d, dd) in DIRS.iter().enumerate() {
                    let (dx, dy) = (dd[0], dd[1]);
                    if ok(self, planned, x + dx, y + dy, false) {
                        let nc = c + 1 + out_pen(x + dx, y + dy);
                        push(
                            &mut prev,
                            &mut cost,
                            &mut queue,
                            x + dx,
                            y + dy,
                            nc,
                            Some(Via {
                                at: (x, y),
                                hop: None,
                                d: 0,
                            }),
                        );
                    }
                    for k in 2..=4 {
                        let (bx, by) = (x + k * dx, y + k * dy);
                        if !empty(self, planned, bx, by)
                            || !empty(self, planned, bx - dy, by + dx)
                            || !empty(self, planned, bx + dy, by - dx)
                            || !ok(self, planned, bx + dx, by + dy, false)
                        {
                            continue;
                        }
                        let nc = c + 4 + k + out_pen(bx, by) + out_pen(bx + dx, by + dy);
                        push(
                            &mut prev,
                            &mut cost,
                            &mut queue,
                            bx + dx,
                            by + dy,
                            nc,
                            Some(Via {
                                at: (x, y),
                                hop: Some((bx, by)),
                                d: d as i32,
                            }),
                        );
                    }
                }
            }
            let Some(end) = end else { return Err(fail()) };
            let spot = goals[&end];
            let idx = left.iter().position(|&s| s == spot).unwrap();
            left.remove(idx);
            let mut path: Vec<(K, Option<Via>)> = Vec::new();
            let mut p = Some(end);
            while let Some(pk) = p {
                let via = prev.get(&pk).cloned().flatten();
                path.insert(0, (pk, via.clone()));
                p = via.map(|v| v.at);
            }
            let mut claimed: Vec<K> = Vec::new();
            for (at, via) in &path {
                claimed.push(*at);
                if let Some(v) = via {
                    if let Some(h) = v.hop {
                        let (ddx, ddy) = dir(v.d);
                        claimed.push(h);
                        claimed.push((h.0 - ddy, h.1 + ddx));
                        claimed.push((h.0 + ddy, h.1 - ddx));
                    }
                }
            }
            let uniq: IndexSet<K> = claimed.iter().copied().collect();
            if uniq.len() < claimed.len() {
                return Err(fail());
            }
            let sp = self.spots[spot].clone();
            for i in 0..path.len() {
                let (x, y) = path[i].0;
                let next_step = path.get(i + 1);
                if let Some((_, Some(via))) = next_step {
                    if let Some((bx, by)) = via.hop {
                        let d = via.d;
                        let hb = SERPULO_BRIDGE;
                        self.put(
                            hb,
                            x,
                            y,
                            d,
                            Some(Config {
                                point: Some([bx - x, by - y]),
                                ..Default::default()
                            }),
                            1,
                        )?;
                        self.put1(hb, bx, by, d)?;
                        let (ddx, ddy) = dir(d);
                        self.reserved.insert((bx - ddy, by + ddx));
                        self.reserved.insert((bx + ddy, by - ddx));
                        continue;
                    }
                }
                let next = next_step.map_or((sp.x, sp.y), |s| s.0);
                self.put1("conveyor", x, y, dir_index(next.0 - x, next.1 - y))?;
            }
            let gate = !left.is_empty();
            let t = self.put1(
                if gate { "overflow-gate" } else { "conveyor" },
                sp.x,
                sp.y,
                if gate { 0 } else { (sp.dir + 2) % 4 },
            )?;
            planned.shift_remove(&(sp.x, sp.y));
            let feeds = &mut self.boosters[sp.booster].feeds;
            match feeds.iter().position(|f| *f == FeedRef::Spot(spot)) {
                Some(i) => feeds[i] = FeedRef::Tile(t),
                None => {
                    // JS quirk: `feeds[-1] = t` adds a "-1" property the ports never read.
                }
            }
            from = (sp.x, sp.y);
            starts = sp.sides.to_vec();
        }
        Ok(())
    }
}
