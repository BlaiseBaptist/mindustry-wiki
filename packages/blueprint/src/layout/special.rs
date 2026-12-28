//! `dedicated`, `splitRaw`, `unitShelf` and `isolatedItems` layouts (gen/blueprint.js layout
//! ~590–610 and ~1085–1271).

use std::rc::Rc;

use indexmap::IndexSet;

use crate::consts::{BUS_MAX_PHASE, PHASE, R, SIDES, U};
use crate::js;
use crate::plan::direct_ports;
use crate::shared::belt_for;
use crate::types::{Config, Rates, Stage};

use super::ctx::{dir, hi, lo, Ctx, Out, T};

fn unit_cfg(s: &Stage) -> Option<Config> {
    s.unit_config.as_ref().map(|u| Config {
        unit: Some(u.clone()),
        ..Default::default()
    })
}

impl Ctx<'_> {
    fn raw(&self, k: &str) -> f64 {
        self.a.fed.raw.get(k).copied().unwrap_or(f64::NAN)
    }

    pub(super) fn dedicated(&mut self) -> Result<(), String> {
        let d = self.a.dedicated.clone().unwrap();
        let s = self.stages[0].clone();
        let sz = self.lines[0].sz;
        let c = lo(sz);
        self.lines[0].top_y = sz;
        let count = d.count as i32;
        for i in 0..count {
            let ox = i * d.pitch;
            let t = self.put(&s.block, ox + c, c, 0, None, sz)?;
            let (tx, ty) = (self.ts[t].x, self.ts[t].y);
            let b = self.body(tx, ty, sz, t, Some(s.clone()), Some(0), 0);
            self.crafters.push(b);
            if s.power {
                self.consumers.push(b);
            }
            for (res, [x, y, dr]) in &d.inputs {
                let rate = self.raw(res) / d.count;
                let block = if self.erekir { "armored-duct" } else { belt_for(rate) };
                let t = self.put1(block, ox + x, *y, (dr + 2) % 4)?;
                self.reserve(t, -1);
                self.append_item(res, t, rate);
            }
            if let Some((res, [x, y, dr])) = &d.output {
                let block = if self.erekir {
                    "duct"
                } else {
                    belt_for(s.item_outputs.get(res).copied().unwrap_or(f64::NAN))
                };
                let t = self.put1(block, ox + x, *y, *dr)?;
                self.reserve(t, 1);
                self.outs.entry(res.clone()).or_insert(Out {
                    t,
                    mark: None,
                    side: None,
                });
                self.dedicated_outs.push(t);
            }
        }
        Ok(())
    }

    pub(super) fn split_raw(&mut self) -> Result<(), String> {
        self.lane_box = true;
        let n = self.lines[0].n;
        if self.a.fed.product_belt <= BUS_MAX_PHASE + 1e-9 {
            return self.split_row(n, 0, 0, 0);
        }
        // Leave a gap between the opposing underflow gates. Keep outlets on
        // the east edge, rounding the short row up to a complete gate pair.
        for first in (0..n).step_by(20) {
            let count = ((n - first).min(20) + 1) / 2 * 2;
            self.split_row(count, 2 * (20 - count), 8 * (first / 20), first)?;
        }
        Ok(())
    }

    pub(super) fn split_row(&mut self, n: i32, ox: i32, oy: i32, preceding: i32) -> Result<(), String> {
        let s = self.stages[0].clone();
        let width = ox + 2 * n;
        let made = s.item_outputs.keys().next().cloned();
        let gate = |i: i32| ox + 2 * i + 1 - i % 2;
        let output = made
            .as_ref()
            .and_then(|m| s.item_outputs.get(m))
            .copied()
            .unwrap_or(0.0);
        let out_rate = output * n as f64;
        let mut collector = Vec::new();
        for i in 0..n {
            let t = self.put(&s.block, ox + 2 * i, oy + 2, 0, None, 2)?;
            let (tx, ty) = (self.ts[t].x, self.ts[t].y);
            let b = self.body(tx, ty, 2, t, Some(s.clone()), Some(0), 0);
            self.crafters.push(b);
            if s.power {
                self.consumers.push(b);
            }
            let p = self.put1(PHASE, ox + 2 * i + i % 2, oy + 4, R)?;
            collector.push(self.tag(p, out_rate));
        }
        let out = self.put1(PHASE, width, oy + 4, R)?;
        self.reserve(out, 1);
        if self.a.fed.product_belt > BUS_MAX_PHASE + 1e-9 {
            self.tag(out, out_rate.min(self.a.fed.product_belt - preceding as f64 * output));
            self.dedicated_outs.push(out);
        } else {
            self.tag(out, out_rate);
        }
        collector.push(out);
        self.chain(&collector)?;
        // JS quirk: `outs[undefined]` when the recipe makes no item.
        self.outs
            .entry(made.clone().unwrap_or_else(|| "undefined".into()))
            .or_insert(Out {
                t: out,
                mark: None,
                side: None,
            });
        let raw_keys = self.raw_keys.clone();
        for (j, k) in raw_keys.iter().enumerate() {
            let y = oy + if j != 0 { 6 } else { 0 };
            let input = s.inputs.get(k).copied().unwrap_or(f64::NAN);
            let rate = (self.raw(k) - preceding as f64 * input).min(n as f64 * input);
            let cut = if rate > BUS_MAX_PHASE + 1e-9 {
                js::round(BUS_MAX_PHASE / input) as i32
            } else {
                n
            };
            let bank = |c: &mut Ctx, first: i32, stop: i32, step: i32, rate: f64| -> Result<(), String> {
                let d = if step == 1 { R } else { crate::consts::L };
                // On a short final row the first gate may be starved of the
                // other input. Size downstream links for the full remaining
                // machine load, not just the nominal inlet minus each tap.
                let mut rem = if preceding > 0 {
                    (input * (stop - first).abs() as f64).min(BUS_MAX_PHASE)
                } else {
                    rate
                };
                let t = c.put1(PHASE, if step == 1 { ox - 1 } else { width }, y, d)?;
                c.reserve(t, -1);
                let mut last = c.tag(t, rem);
                c.append_item(k, last, rate);
                let mut i = first;
                while i != stop {
                    let x = gate(i);
                    if i == first || gate(i - step) != x - step {
                        let t = c.put1(PHASE, x - step, y, d)?;
                        c.tag(t, rem);
                        c.link_b(last, t)?;
                    }
                    c.put1("underflow-gate", x, y, 0)?;
                    rem = js::max2(0.0, rem - s.inputs.get(k).copied().unwrap_or(0.0));
                    if i + step != stop && gate(i + step) != x + step {
                        let t = c.put1(PHASE, x + step, y, d)?;
                        last = c.tag(t, rem);
                    }
                    if j != 0 {
                        c.put1("titanium-conveyor", x, oy + 5, 3)?;
                    }
                    c.put1(
                        "titanium-conveyor",
                        x,
                        oy + if j != 0 { 4 } else { 1 },
                        if j != 0 { 3 } else { U },
                    )?;
                    i += step;
                }
                Ok(())
            };
            if cut == n {
                bank(self, n - 1, -1, -1, rate)?;
            } else {
                bank(self, 0, cut, 1, BUS_MAX_PHASE)?;
                let r = rate - BUS_MAX_PHASE;
                bank(self, n - 1, cut - 1, -1, r)?;
            }
        }
        Ok(())
    }

    /// unitShelf's `place(l, s, x, y, rot)`.
    fn shelf_place(&mut self, s: &Rc<Stage>, x: i32, y: i32, rot: i32) -> Result<T, String> {
        let t = self.put(&s.block, x, y, rot, unit_cfg(s), s.size)?;
        let top = y + hi(s.size) + 1;
        let b = self.body(x, y, s.size, t, Some(s.clone()), None, top);
        self.crafters.push(b);
        if s.power {
            self.consumers.push(b);
        }
        Ok(t)
    }

    pub(super) fn unit_shelf(&mut self) -> Result<(), String> {
        let a = self.a;
        let units: Vec<usize> = (0..self.lines.len())
            .filter(|&i| self.order[i].lane.is_some())
            .collect();
        let furnace = (0..self.lines.len()).find(|&i| self.order[i].block == "silicon-arc-furnace");
        let gases: Vec<usize> = (0..self.lines.len())
            .filter(|&i| self.order[i].block == "electrolyzer")
            .collect();
        let oxides: Vec<usize> = (0..self.lines.len())
            .filter(|&i| self.order[i].block == "oxidation-chamber")
            .collect();
        let raw_keys = self.raw_keys.clone();
        for (i, k) in raw_keys.iter().enumerate() {
            let y = -(i as i32);
            let t = self.put1("armored-duct", -2, y, R)?;
            self.reserve(t, -1);
            let r = self.raw(k);
            self.append_item(k, t, r);
            self.put1("armored-duct", -1, y, if i != 0 { U } else { R })?;
        }
        let furnace = furnace.expect("unitShelf furnace");
        let fs = self.stages[furnace].clone();
        self.shelf_place(&fs, 1, 2, R)?;
        for _i in 1..self.lines[furnace].n {
            self.shelf_place(&fs, 1, -2, R)?;
        }
        let ox_x0 = if self.lines[furnace].n == 1 && !oxides.is_empty() {
            2
        } else {
            4
        };
        if ox_x0 == 2 {
            let p = self.put1("duct", 0, 0, R)?;
            self.pickups.insert(p);
            self.put1("underflow-duct", 1, 0, R)?;
        } else {
            self.put1("underflow-duct", 0, 0, R)?;
            let p = self.put1("duct", 1, 0, R)?;
            self.pickups.insert(p);
        }
        let turn = a.unit_shelf == 2;
        let mut gates: IndexSet<i32> = IndexSet::new();
        for (i, &li) in units.iter().enumerate() {
            let tiers = self.order[li].lane.clone().unwrap();
            let mut left = 3;
            for (j, tier) in tiers.iter().enumerate() {
                let last = j == tiers.len() - 1;
                let corner = turn && j == 2;
                let x = if corner { 6 } else { left + (tier.size - 1) / 2 };
                let y = if corner {
                    6
                } else {
                    (if i != 0 { -1 } else { 1 }) * (tier.size + 1) / 2
                };
                let rot = if turn && j >= 1 { U } else { R };
                let t = self.shelf_place(&Rc::new(tier.clone()), x, y, rot)?;
                if !corner {
                    gates.insert(x);
                }
                if last {
                    let (dx, dy) = dir(rot);
                    let th = hi(self.ts[t].size);
                    let mark = (x + dx * th, y + dy * th);
                    self.outs.insert(
                        self.order[li].out.clone(),
                        Out {
                            t,
                            mark: Some(mark),
                            side: Some(SIDES[rot as usize].into()),
                        },
                    );
                    let radius = if tier.naval == Some(true) { 4 } else { th };
                    let nmax = if tier.naval == Some(true) { 5 } else { 4 };
                    for n in 1..=nmax {
                        for k in -radius..=radius {
                            self.reserved
                                .insert((mark.0 + dx * n - dy * k, mark.1 + dy * n + dx * k));
                        }
                    }
                }
                left += tier.size;
            }
        }
        for &ox in &oxides {
            let os = self.stages[ox].clone();
            let n = self.lines[ox].n;
            for i in 0..n {
                let x = ox_x0 + i * 4;
                self.shelf_place(&os, x, -2, R)?;
                gates.insert(x);
            }
            if n == 1 {
                let out = self.put1("duct", ox_x0, -4, 3)?;
                self.reserve(out, 1);
                self.pickups.insert(out);
                self.outs.insert(
                    os.out.clone(),
                    Out {
                        t: out,
                        mark: Some((ox_x0, -4)),
                        side: Some(SIDES[3].into()),
                    },
                );
            } else {
                let last_x = ox_x0 + (n - 1) * 4;
                for x in ox_x0..=last_x {
                    let p = self.put1("duct", x, -4, R)?;
                    self.pickups.insert(p);
                }
                let out = self.put1("duct", last_x + 1, -4, R)?;
                self.reserve(out, 1);
                self.outs.insert(
                    os.out.clone(),
                    Out {
                        t: out,
                        mark: Some((last_x + 1, -4)),
                        side: Some(SIDES[R as usize].into()),
                    },
                );
            }
        }
        let end = gates.iter().copied().max().unwrap_or(i32::MIN);
        for x in 2..=end {
            if gates.contains(&x) {
                self.put1("underflow-duct", x, 0, R)?;
            } else {
                self.put1("armored-duct", x, 0, R)?;
            }
        }
        if turn {
            self.put1("armored-duct", 8, 0, R)?;
            self.put1("duct-bridge", 9, 0, U)?;
            self.put1("duct-bridge", 9, 4, U)?;
            self.put1("underflow-duct", 9, 5, U)?;
            let ex = self.put1("armored-duct", 9, 6, U)?;
            self.excess = Some(self.reserve(ex, 1));
        } else if a.fed.products.get("silicon").is_some_and(|p| p.kind == "item") {
            self.sorter(end + 1, 0, R, "silicon")?;
            let o = self.put1("armored-duct", end + 2, 0, R)?;
            self.reserve(o, 1);
            self.outs.insert(
                "silicon".into(),
                Out {
                    t: o,
                    mark: None,
                    side: None,
                },
            );
            let ex = self.put1("armored-duct", end + 1, -1, 3)?;
            self.excess = Some(self.reserve(ex, 1));
        } else {
            let ex = self.put1("armored-duct", end + 1, 0, R)?;
            self.excess = Some(self.reserve(ex, 1));
        }
        let mut gi = 0usize;
        for &g in &gases {
            let gs = self.stages[g].clone();
            for _ in 0..self.lines[g].n {
                let spots: Vec<(i32, i32)> = if turn {
                    vec![(11, 4), (11, 8)]
                } else if units.len() > 1 {
                    vec![(-2, 4), (-2, 8)]
                } else if a.fed.liquids.contains_key("hydrogen") {
                    vec![(8, -6), (11, 7), (7, 6)]
                } else {
                    vec![(7, 6), (1, 7), (11, 7)]
                };
                let (x, y) = spots.get(gi).copied().unwrap_or((7 + gi as i32 * 4, 6));
                self.shelf_place(&gs, x, y, R)?;
                gi += 1;
            }
        }
        Ok(())
    }

    pub(super) fn isolated_items(&mut self) -> Result<(), String> {
        let a = self.a;
        let lim = a.isolated_items;
        let (mut shelf_x, mut shelf_y, mut shelf_h) = (0, 0, 0);
        for li in 0..self.lines.len() {
            let s = self.stages[li].clone();
            let (n, sz) = (self.lines[li].n, self.lines[li].sz);
            let ins: Vec<String> = s.inputs.keys().cloned().collect();
            let res = s.item_outputs.keys().next().cloned();
            let pitch = sz + if s.liquid_outputs.is_empty() { 0 } else { 1 };
            let direct = if n == 1 {
                let raw: Rates = ins.iter().map(|k| (k.clone(), self.raw(k))).collect();
                direct_ports(std::slice::from_ref(&*s), &raw, &a.fed.products, true, false)
            } else {
                None
            };
            let w = (n - 1) * pitch
                + sz
                + if direct.is_some() {
                    4
                } else if !ins.is_empty() || res.is_some() {
                    2
                } else {
                    0
                };
            let h = sz + if s.liquid_outputs.is_empty() { 3 } else { 4 };
            if shelf_x != 0 && shelf_x + w > lim {
                shelf_x = 0;
                shelf_y += shelf_h;
                shelf_h = 0;
            }
            let x = shelf_x + if direct.is_some() { 2 } else { 1 };
            let y = shelf_y + 1;
            let c = lo(sz);
            let span = (n - 1) * pitch + sz;
            shelf_x += w + 1;
            shelf_h = shelf_h.max(h + 1);
            self.lines[li].top_y = y + sz;
            for i in 0..n {
                let t = self.put(&s.block, x + i * pitch + c, y + c, 0, None, sz)?;
                let (tx, ty) = (self.ts[t].x, self.ts[t].y);
                let b = self.body(tx, ty, sz, t, Some(s.clone()), Some(li), 0);
                self.crafters.push(b);
                if s.power || s.generation.is_some_and(|g| g != 0.0 && !g.is_nan()) {
                    self.consumers.push(b);
                }
            }
            if let Some(direct) = &direct {
                for (item, [dx, dy, dr]) in &direct.inputs {
                    let t = self.put1("armored-duct", x + dx, y + dy, (dr + 2) % 4)?;
                    self.reserve(t, -1);
                    let r = self.raw(item);
                    self.append_item(item, t, r);
                }
                if let Some((item, [dx, dy, dr])) = &direct.output {
                    let t = self.put1("duct", x + dx, y + dy, *dr)?;
                    self.reserve(t, 1);
                    self.outs.insert(
                        item.clone(),
                        Out {
                            t,
                            mark: None,
                            side: None,
                        },
                    );
                }
                continue;
            }
            if !ins.is_empty() {
                let input = self.put1("armored-duct", x - 1, y - 1, R)?;
                self.reserve(input, -1);
                let r = self.raw(&ins[0]);
                self.append_item(&ins[0], input, r);
                for i in 0..span {
                    if i % pitch == c {
                        self.put1("underflow-duct", x + i, y - 1, R)?;
                    } else if i <= (n - 1) * pitch + c {
                        self.put1("duct", x + i, y - 1, R)?;
                    }
                }
            }
            if let Some(res) = &res {
                for i in 0..span {
                    let p = self.put1("duct", x + i, y + sz, R)?;
                    self.pickups.insert(p);
                }
                let t = self.put1("duct", x + span, y + sz, R)?;
                self.reserve(t, 1);
                self.outs.insert(
                    res.clone(),
                    Out {
                        t,
                        mark: None,
                        side: None,
                    },
                );
            }
        }
        Ok(())
    }
}
