//! The shared bus rows (gen/blueprint.js layout ~1272–1494): machines on both sides of a bus,
//! collections into the turn column, the tail filters and the return line.

use indexmap::{IndexMap, IndexSet};

use crate::consts::{L, R, U};
use crate::js::{self, Truthy};
use crate::types::Config;

use super::ctx::{dir, hi, lo, Byp, Ctx, Out, T};

impl Ctx<'_> {
    fn turn_x(&self, li: usize) -> i32 {
        let l = &self.lines[li];
        if l.mir {
            if self.phase {
                -2
            } else {
                -1
            }
        } else {
            self.w + if self.phase { 1 } else { 0 }
        }
    }

    pub(super) fn bus(&mut self) -> Result<(), String> {
        let a = self.a;
        let tail = &a.fed.tail;
        let erekir = self.erekir;
        let phase = self.phase;
        let has_bus = self.has_bus;
        let bridge = self.bridge;
        let bus_block = self.bus_block;
        let w = self.w;
        let skip_all = a.dedicated.is_some()
            || a.lanes
            || a.flush != 0
            || a.split_raw
            || a.unit_shelf != 0
            || a.isolated_items != 0;
        let mut bus_flow = if self.has_return { f64::INFINITY } else { 0.0 };
        let mut tail_entry: Option<T> = None;
        let mut tail_dir = 0;
        let mut incoming: Option<T> = None;
        let mut return_from: Option<T> = None;
        let mut return_to: Option<T> = None;
        let n_lines = if skip_all { 0 } else { self.lines.len() };
        for li in 0..n_lines {
            let s = self.stages[li].clone();
            let l = self.lines[li].clone();
            let (sz, p, mir) = (l.sz, l.p, l.mir);
            let e = if mir { L } else { R };
            let d_e = if mir { -1 } else { 1 };
            let gx = |x: i32, wd: i32| (if mir { w - l.ox - x - wd } else { l.ox + x }) + js::floor_div(wd - 1, 2);
            let end_x = gx(
                l.span
                    + if s.sort_output.truthy() || s.return_items.truthy() {
                        3
                    } else if l.guard {
                        2
                    } else {
                        0
                    },
                1,
            );
            let x_turn = if l.mid {
                gx(l.span, 1)
            } else if l.last && s.direct.truthy() && !phase {
                end_x
            } else {
                self.turn_x(li)
            };
            let mut feeds: IndexSet<i32> = IndexSet::new();
            let mut collections: Vec<(i32, Vec<T>)> = Vec::new();
            let item_ins: Vec<String> = s.inputs.keys().cloned().collect();
            let item_outs: Vec<String> = s.item_outputs.keys().cloned().collect();
            let make_product = s.direct.clone().filter(|d| !d.is_empty());
            let exit_x = x_turn + (if l.nb != 0 { 2 } else { 1 }) * d_e;
            let mut half = |c: &mut Ctx, cnt: i32, craft_y: i32, top: bool| -> Result<(), String> {
                if cnt == 0 {
                    return Ok(());
                }
                let d = if top { 1 } else { -1 };
                let collect = if top { c.lines[li].top_y } else { c.lines[li].y0 };
                let mut take = Vec::new();
                for i in 0..cnt {
                    let cx = l.off + i * p;
                    if !item_ins.is_empty() {
                        feeds.insert(cx);
                    }
                    if !item_ins.is_empty() && !erekir {
                        if l.guard {
                            c.put1("inverted-sorter", gx(cx, 1), l.bus_y + d, 0)?;
                        } else if item_outs.len() > 1 {
                            c.put(
                                "sorter",
                                gx(cx, 1),
                                l.bus_y + d,
                                0,
                                Some(Config {
                                    item: Some(item_ins[0].clone()),
                                    ..Default::default()
                                }),
                                1,
                            )?;
                        } else {
                            let cfg = item_outs.first().map(|o| Config {
                                item: Some(o.clone()),
                                ..Default::default()
                            });
                            c.put("inverted-sorter", gx(cx, 1), l.bus_y + d, 0, cfg, 1)?;
                        }
                    }
                    let (bx, by) = (gx(cx, sz), craft_y + lo(sz));
                    let t = c.put(&s.block, bx, by, 0, None, sz)?;
                    let b = c.body(bx, by, sz, t, Some(s.clone()), Some(li), 0);
                    c.crafters.push(b);
                    if s.power {
                        c.consumers.push(b);
                    }
                    if !item_outs.is_empty() {
                        let t = c.put1(bridge, gx(cx, 1), collect, 0)?;
                        take.push(t);
                        c.pickups.insert(t);
                    }
                }
                if !take.is_empty() {
                    collections.push((collect, take));
                }
                Ok(())
            };
            if let Some(lane) = &s.lane {
                let mut left = w - l.span - if !l.last || !tail.is_empty() { 4 } else { 0 };
                for (ti, tier) in lane.iter().enumerate() {
                    let x = gx(left, tier.size);
                    let cy = l.bus_y + self.gap + lo(tier.size);
                    let cx = if mir { w - x - 1 } else { x };
                    let cfg = tier.unit_config.as_ref().map(|u| Config {
                        unit: Some(u.clone()),
                        ..Default::default()
                    });
                    let t = self.put(&tier.block, x, cy, e, cfg, tier.size)?;
                    let top = self.lines[li].top_y;
                    let b = self.body(x, cy, tier.size, t, Some(std::rc::Rc::new(tier.clone())), None, top);
                    self.crafters.push(b);
                    if tier.power {
                        self.consumers.push(b);
                    }
                    if !tier.inputs.is_empty() {
                        feeds.insert(cx);
                        if !erekir {
                            self.put1("inverted-sorter", x, l.bus_y + 1, 0)?;
                        }
                    }
                    left += tier.size;
                    if ti == lane.len() - 1 {
                        let face_x = x + d_e * if mir { lo(tier.size) } else { hi(tier.size) };
                        self.outs.insert(
                            s.out.clone(),
                            Out {
                                t,
                                mark: Some((face_x, cy)),
                                side: Some(if mir { "west" } else { "east" }.into()),
                            },
                        );
                        for dx in 1..=4 {
                            for dy in -(3.min(lo(tier.size)))..=3.min(hi(tier.size)) {
                                self.reserved.insert((face_x + d_e * dx, cy + dy));
                            }
                        }
                    }
                }
            } else {
                let (nt, nb) = (l.nt, l.nb);
                half(self, nt, l.bus_y + l.gap, true)?;
                half(self, nb, l.bus_y - 1 - sz, false)?;
            }
            let here = l.here.clone();
            let skip_bus = l.skip_bus;
            if l.last && l.nb != 0 && has_bus && tail.is_empty() {
                self.reserved.insert((x_turn, l.bus_y));
            }
            let mut col_ys: Vec<i32> = Vec::new();
            let mut push_y = |v: i32| {
                if !col_ys.contains(&v) {
                    col_ys.push(v);
                }
            };
            if !s.discard_items.truthy() && (!s.return_items.truthy() || make_product.is_some()) {
                for (y, _) in &collections {
                    push_y(*y);
                }
            }
            if has_bus && (!l.last || !tail.is_empty()) && !skip_bus {
                push_y(l.bus_y);
            }
            if !l.last && has_bus && !l.before_bus {
                push_y(self.lines[li + 1].bus_y);
            }
            js::sort_by(&mut col_ys, |a, b| (a - b) as f64);
            let stage_out = js::sum(item_outs.iter().map(|k| s.item_outputs[k] * s.count));
            let row_in_flow = bus_flow + js::sum(here.iter().map(|h| h.rate));
            let stage_in = match &s.lane {
                Some(lane) => js::sum(lane.iter().flat_map(|t| {
                    t.inputs.iter().map(move |(k, v)| {
                        t.item_feed
                            .as_ref()
                            .and_then(|f| f.get(k))
                            .copied()
                            .unwrap_or_else(|| v * t.run.unwrap_or(1.0))
                    })
                })),
                None => js::sum(item_ins.iter().map(|k| {
                    s.item_feed
                        .as_ref()
                        .and_then(|f| f.get(k))
                        .copied()
                        .unwrap_or_else(|| s.inputs[k] * s.run.unwrap_or(s.count))
                })),
            };
            let after_gates_flow = js::max2(0.0, row_in_flow - stage_in);
            let col_flow = if make_product.is_some() && !col_ys.contains(&l.bus_y) {
                stage_out
            } else {
                after_gates_flow
                    + if s.discard_items.truthy() || s.return_items.truthy() || make_product.is_some() {
                        0.0
                    } else {
                        stage_out
                    }
            };
            let top_y = self.lines[li].top_y;
            let mut col: IndexMap<i32, T> = IndexMap::new();
            for &y in &col_ys {
                let r = if make_product.is_some() && !phase && y == top_y {
                    e
                } else {
                    R
                };
                let t = self.put1(bus_block, x_turn, y, r)?;
                self.tag(t, col_flow);
                col.insert(y, t);
            }
            if l.mid {
                let target = col.get(&l.bus_y).copied();
                for (&y, &t) in col.clone().iter() {
                    if y != l.bus_y {
                        self.link_b(t, target.expect("bus junction"))?;
                    }
                }
            } else {
                let pts: Vec<T> = col.values().copied().collect();
                self.chain(&pts)?;
            }
            let next_entry = if !l.last && has_bus {
                col.get(&self.lines[li + 1].bus_y).copied()
            } else {
                None
            };
            if let Some(mp) = &make_product {
                let t = if phase {
                    let t = self.put1(bus_block, x_turn + d_e, top_y, e)?;
                    self.tag(t, stage_out)
                } else {
                    col[&top_y]
                };
                if phase {
                    self.link_b(col[&top_y], t)?;
                }
                self.reserve(t, 1);
                self.outs.insert(
                    mp.clone(),
                    Out {
                        t,
                        mark: None,
                        side: None,
                    },
                );
            }
            for (y, mut take) in collections {
                if s.discard_items.truthy() {
                    let end = self.put1(bridge, x_turn + d_e, y, e)?;
                    self.reserve(end, 1);
                    take.push(end);
                    self.chain(&take)?;
                    self.byproducts.push(Byp {
                        t: end,
                        res: item_outs.clone(),
                        liquid: false,
                    });
                    continue;
                }
                if let Some(so) = s.sort_output.as_ref().filter(|x| !x.is_empty()) {
                    let sx = gx(l.span + 1, 1);
                    let t = self.put1(bridge, sx - d_e, y, 0)?;
                    take.push(t);
                    self.chain(&take)?;
                    self.sorter(sx, y, e, so)?;
                    take = vec![self.put1(bridge, sx + d_e, y, 0)?];
                    let reject = self.put1(bridge, sx, y + 1, 0)?;
                    let end = self.put1(bridge, sx, y + 2, U)?;
                    self.link_b(reject, end)?;
                    if s.return_items.truthy() {
                        return_from = Some(end);
                    } else {
                        self.reserve(end, 1);
                        self.byproducts.push(Byp {
                            t: end,
                            res: item_outs.iter().filter(|k| *k != so).cloned().collect(),
                            liquid: false,
                        });
                    }
                } else if s.return_items.truthy() {
                    let x = gx(l.span + 1, 1);
                    let end = self.put1(bridge, x, y + 2, 0)?;
                    let mid = self.put1(bridge, x, y, 0)?;
                    take.push(mid);
                    take.push(end);
                    self.chain(&take)?;
                    return_from = Some(end);
                    continue;
                }
                let t = if phase {
                    self.put1(bridge, x_turn - d_e, y, 0)?
                } else {
                    col[&y]
                };
                take.push(t);
                self.chain(&take)?;
            }
            if l.last && !tail.is_empty() {
                let end = *col.values().last().expect("tail column");
                let ey = self.ts[end].y;
                let te = self.put1(bus_block, exit_x, ey, e)?;
                self.tag(te, col_flow);
                self.link_b(end, te)?;
                tail_entry = Some(te);
                tail_dir = e;
            }
            if !has_bus || skip_bus {
                incoming = next_entry;
                bus_flow = col_flow;
                continue;
            }
            let pass = erekir && feeds.is_empty();
            if feeds.is_empty() {
                feeds.insert(0);
            }
            let mut g_list: Vec<i32> = feeds.iter().copied().collect();
            js::sort_by(&mut g_list, |a, b| (a - b) as f64);
            for &g in &g_list {
                let block = if pass {
                    bridge
                } else if erekir {
                    "underflow-duct"
                } else {
                    "underflow-gate"
                };
                self.put1(block, gx(g, 1), l.bus_y, e)?;
            }
            let fx = gx(g_list[0], 1) - d_e;
            let first = match incoming {
                Some(inc) if self.ts[inc].x == fx => self.tag(inc, row_in_flow),
                _ => {
                    let t = self.put1(bus_block, fx, l.bus_y, if erekir { e } else { R })?;
                    self.tag(t, row_in_flow)
                }
            };
            if erekir {
                self.ts[first].rot = e;
            }
            if let Some(inc) = incoming {
                if inc != first {
                    self.tag(inc, row_in_flow);
                    self.link_b(inc, first)?;
                }
            }
            if !here.is_empty() {
                let start_x = gx(-1, 1);
                let entry = match incoming {
                    Some(inc) => inc,
                    None => {
                        if s.lane.is_some() && fx != start_x {
                            let t = self.put1(bus_block, start_x, l.bus_y, e)?;
                            self.tag(t, row_in_flow)
                        } else {
                            first
                        }
                    }
                };
                if incoming.is_none() && entry != first {
                    self.link_b(entry, first)?;
                }
                let short = incoming.is_none()
                    && !self.has_return
                    && l.nb == 0
                    && !self.gas_collectors
                    && (!erekir || self.order.iter().filter(|s| s.lane.is_some()).count() < 2);
                let mut suffix_rate = js::sum(here.iter().map(|h| h.rate));
                let mut downstream = entry;
                for (i, h) in here.iter().enumerate() {
                    let is_entry = here.len() == 1 || short && i == 0;
                    let join = if is_entry {
                        entry
                    } else {
                        let (ex, ey) = (self.ts[entry].x, self.ts[entry].y);
                        let t = self.put1(bus_block, ex - if short { 0 } else { d_e }, ey - i as i32, 0)?;
                        self.tag(t, suffix_rate)
                    };
                    if join != downstream {
                        self.link_b(join, downstream)?;
                    }
                    let (jx, jy) = (self.ts[join].x, self.ts[join].y);
                    let port = self.put1(bus_block, jx - d_e, jy, e)?;
                    self.reserve(port, -1);
                    self.tag(port, h.rate);
                    self.link_b(port, join)?;
                    self.append_item(&h.res, port, h.rate);
                    downstream = join;
                    suffix_rate = js::max2(0.0, suffix_rate - h.rate);
                }
            }
            if l.k == 0 && self.has_return {
                return_to = Some(first);
            }
            if !erekir && l.guard {
                for &g in &g_list {
                    self.put1("inverted-sorter", gx(g, 1) + d_e, l.bus_y, 0)?;
                }
            }
            let step = (if !erekir && l.guard { 2 } else { 1 }) * d_e;
            let mut seg_flow = row_in_flow;
            let tiers_with_inputs: Vec<&crate::types::Stage> = match &s.lane {
                Some(lane) => lane.iter().filter(|t| !t.inputs.is_empty()).collect(),
                None => vec![],
            };
            let gate_take = |i: usize| -> f64 {
                if s.lane.is_some() {
                    return match tiers_with_inputs.get(i) {
                        Some(tier) => js::sum(tier.inputs.iter().map(|(k, v)| {
                            tier.item_feed
                                .as_ref()
                                .and_then(|f| f.get(k))
                                .copied()
                                .unwrap_or_else(|| v * tier.run.unwrap_or(1.0))
                        })),
                        None => 0.0,
                    };
                }
                let per_m = if s.count != 0.0 { stage_in / s.count } else { 0.0 };
                let cnt_at = (if (i as i32) < l.nt { 1 } else { 0 }) + (if (i as i32) < l.nb { 1 } else { 0 });
                per_m * cnt_at as f64
            };
            for i in 1..g_list.len() {
                seg_flow = js::max2(0.0, seg_flow - gate_take(i - 1));
                let a1 = self.put1(bus_block, gx(g_list[i - 1], 1) + step, l.bus_y, 0)?;
                self.tag(a1, seg_flow);
                let b1 = self.put1(bus_block, gx(g_list[i], 1) - d_e, l.bus_y, if erekir { e } else { R })?;
                self.tag(b1, seg_flow);
                self.link_b(a1, b1)?;
            }
            let gl = gx(*g_list.last().unwrap(), 1);
            let next = col.get(&l.bus_y).copied();
            if l.last && tail.is_empty() {
                let ex = self.put1(bus_block, exit_x, l.bus_y, e)?;
                self.reserve(ex, 1);
                self.tag(ex, after_gates_flow);
                self.excess = Some(ex);
                let t = self.put1(bus_block, gl + step, l.bus_y, 0)?;
                self.tag(t, after_gates_flow);
                self.link_b(t, ex)?;
            } else {
                let next = next.expect("bus column");
                if gl + step != self.ts[next].x {
                    let t = self.put1(bus_block, gl + step, l.bus_y, 0)?;
                    self.tag(t, after_gates_flow);
                    self.link_b(t, next)?;
                }
            }
            incoming = next_entry;
            bus_flow = col_flow;
        }
        if !skip_all && !tail.is_empty() {
            let across = tail_dir;
            let mut tail_flow = bus_flow;
            let mut te = tail_entry.expect("tail entry");
            for (i, res) in tail.iter().enumerate() {
                let sideways = if tail_dir == U { across } else { U };
                let (dx, dy) = dir(tail_dir);
                let (sx, sy) = dir(sideways);
                let (x, y) = (self.ts[te].x + dx, self.ts[te].y + dy);
                let prod_rate = a.fed.products.get(res).map_or(tail_flow, |p| p.rate);
                self.sorter(x, y, tail_dir, res)?;
                let straight = self.put1(bus_block, x + dx, y + dy, tail_dir)?;
                self.tag(straight, prod_rate);
                let out = self.put1(bus_block, x + 2 * dx, y + 2 * dy, tail_dir)?;
                self.reserve(out, 1);
                self.tag(out, prod_rate);
                self.link_b(straight, out)?;
                self.outs.insert(
                    res.clone(),
                    Out {
                        t: out,
                        mark: None,
                        side: None,
                    },
                );
                self.reserved.insert((x - sx, y - sy));
                tail_flow = js::max2(0.0, tail_flow - prod_rate);
                let reject = self.put1(bus_block, x + sx, y + sy, sideways)?;
                self.tag(reject, tail_flow);
                if i == tail.len() - 1 {
                    let ex = self.put1(bus_block, x + 2 * sx, y + 2 * sy, sideways)?;
                    self.reserve(ex, 1);
                    self.tag(ex, tail_flow);
                    self.excess = Some(ex);
                    self.link_b(reject, ex)?;
                } else {
                    let t = self.put1(bus_block, x + 3 * sx, y + 3 * sy, sideways)?;
                    self.tag(t, tail_flow);
                    te = t;
                    self.link_b(reject, te)?;
                    tail_dir = sideways;
                }
            }
        }
        if let Some(rf) = return_from {
            let rt = return_to.expect("return target");
            let x = -5;
            let dest = if self.phase {
                let (rx, ry) = (self.ts[rt].x, self.ts[rt].y);
                self.put1(bridge, rx, ry - 1, U)?
            } else {
                rt
            };
            let ry = self.ts[rf].y;
            let p1 = self.put1(bridge, x, ry, 0)?;
            let dy = self.ts[dest].y;
            let p2 = self.put1(bridge, x, dy, 0)?;
            self.chain(&[rf, p1, p2, dest])?;
        }
        Ok(())
    }
}
