//! Repeat a chamber–electrolyzer–chamber row along a single beryllium duct.
//! Water and both gases stay local to each group.
use super::ctx::{Byp, Ctx, Feed, Out};
use super::power::Node;
use crate::consts::{L, R, SCHEM_MAX, U};
use crate::types::{Cell, Lay};

impl Ctx<'_> {
    fn oxide_machine(&mut self, block: &str, x: i32) -> Result<(), String> {
        let i = self
            .stages
            .iter()
            .position(|s| s.block == block)
            .ok_or("missing oxide stage")?;
        let t = self.put(block, x, 2, 0, None, 3)?;
        let b = self.body(x, 2, 3, t, Some(self.stages[i].clone()), Some(i), 4);
        self.crafters.push(b);
        self.consumers.push(b);
        let node = self.put1("beam-node", x, 5, 0)?;
        if x == 4 {
            self.ts[node].feed = Some(Cell { x, y: 6 });
        }
        Ok(())
    }

    pub(super) fn oxide_row(&mut self) -> Result<Option<Lay>, String> {
        let fed = &self.a.fed;
        let mixed = fed.products.contains_key("silicon");
        let hydrogen = fed.products.contains_key("hydrogen");
        if fed.stages.len() != 2 + usize::from(mixed)
            || fed.raw.len() != if mixed { 3 } else { 1 }
            || !fed.raw.contains_key("beryllium")
            || mixed && !(fed.raw.contains_key("graphite") && fed.raw.contains_key("sand"))
            || fed.liquids.len() != 1
            || !fed.liquids.contains_key("water")
            || !fed.products.contains_key("oxide")
            || !fed
                .products
                .keys()
                .all(|k| matches!(k.as_str(), "hydrogen" | "silicon" | "oxide"))
        {
            return Ok(None);
        }
        let Some(gas) = self.stages.iter().find(|s| s.block == "electrolyzer") else {
            return Ok(None);
        };
        let Some(ox) = self.stages.iter().find(|s| s.block == "oxidation-chamber") else {
            return Ok(None);
        };
        let groups = gas.count as i32;
        let count = ox.count;
        // One router splits fractional feeds evenly. In a longer chain the
        // upstream chambers must saturate before the last gets its full share.
        if !(1..=SCHEM_MAX / 9).contains(&groups)
            || gas.count != groups as f64
            || !ox.inputs.contains_key("beryllium")
            || !(count == gas.count * 2.0 || count == gas.count * 2.0 - 1.0)
            || self.stages.iter().any(|s| s.size != 3)
            || mixed
                && !self
                    .stages
                    .iter()
                    .any(|s| s.block == "silicon-arc-furnace" && s.count == 1.0)
            || gas.liquid_dirs.get("ozone") != Some(&U)
            || gas.liquid_dirs.get("hydrogen") != Some(&3)
            || groups > 1 && (mixed || hydrogen || (fed.raw["beryllium"] - count * ox.inputs["beryllium"]).abs() > 1e-9)
        {
            return Ok(None);
        }
        let out = |t| Out {
            t,
            mark: None,
            side: None,
        };
        for g in 0..groups {
            let x = g * 9;
            let pair = 2 * g + 1 < count as i32;
            let chambers: &[i32] = if pair { &[1, 7] } else { &[1] };
            self.oxide_machine("electrolyzer", x + 4)?;
            let inlet = self.put1("armored-duct", x, 0, if count > 1.0 { R } else { U })?;
            if g == 0 {
                self.reserve(inlet, -1);
                self.append_item("beryllium", inlet, fed.raw["beryllium"]);
            }
            if pair {
                // Bridge only across the electrolyzer: a sender next to the
                // first chamber would also accept oxide and jam the line.
                self.put1("duct-router", x + 1, 0, R)?;
                self.put1("armored-duct", x + 2, 0, R)?;
                self.put1("duct-bridge", x + 3, 0, R)?;
                self.put1("duct-bridge", x + 6, 0, R)?;
                if g + 1 == groups {
                    self.put1("duct", x + 7, 0, U)?;
                } else {
                    self.put1("duct-router", x + 7, 0, R)?;
                    self.put1("armored-duct", x + 8, 0, R)?;
                }
            } else if g > 0 {
                self.put1("duct", x + 1, 0, U)?;
            }
            let water = self.put1(self.pipe, x + 5, 0, U)?;
            self.reserve(water, -1);
            self.liquid_ports.entry("water".into()).or_default().push(Feed {
                t: water,
                rate: fed.liquids["water"] * chambers.len() as f64 / count,
            });
            let h = self.put1(self.pipe, x + 4, 0, 3)?;
            self.reserve(h, 1);
            if hydrogen {
                self.outs.insert("hydrogen".into(), out(h));
            } else {
                self.byproducts.push(Byp {
                    t: h,
                    res: vec!["hydrogen".into()],
                    liquid: true,
                });
            }
            // The beam spine caps each ozone router against a tiled neighbour's drain.
            self.put1(self.router, x + 4, 4, U)?;
            for &offset in chambers {
                self.oxide_machine("oxidation-chamber", x + offset)?;
                let (d, step) = if offset < 4 { (L, -1) } else { (R, 1) };
                self.put1(self.pipe, x + 4 + step, 4, d)?;
                self.put1(self.pipe, x + 4 + 2 * step, 4, 3)?;
                let t = self.put1("duct", x + offset + step, 4, U)?;
                self.reserve(t, 1);
                self.dedicated_outs.push(t);
                self.outs.entry("oxide".into()).or_insert(out(t));
            }
        }
        if mixed {
            let furnace = if count == 2.0 { 10 } else { 7 };
            self.oxide_machine("silicon-arc-furnace", furnace)?;
            for (x, k) in [(furnace - 1, "graphite"), (furnace, "sand")] {
                let t = self.put1("armored-duct", x, 0, U)?;
                self.reserve(t, -1);
                self.append_item(k, t, fed.raw[k]);
            }
            let t = self.put1("duct", furnace + 1, 4, U)?;
            self.reserve(t, 1);
            self.outs.insert("silicon".into(), out(t));
        }
        Ok(Some(self.finish(&[Node {
            x: 4,
            y: 5,
            feed: Some((4, 6)),
        }])))
    }
}

// Standalone electrolysis needs no shared liquid circuits. Each machine has
// the same duty cycle, so divide both the budget and the labels evenly.
impl Ctx<'_> {
    pub(super) fn electrolysis_row(&mut self) -> Result<Option<Lay>, String> {
        let fed = &self.a.fed;
        let gas = &self.stages[0];
        let n = gas.count as i32;
        if !(1..=SCHEM_MAX / 3).contains(&n)
            || gas.count != n as f64
            || gas.block != "electrolyzer"
            || gas.size != 3
            || !fed.raw.is_empty()
            || fed.liquids.len() != 1
            || !fed.liquids.contains_key("water")
            || !fed.products.keys().all(|k| matches!(k.as_str(), "hydrogen" | "ozone"))
            || gas.liquid_dirs.get("ozone") != Some(&U)
            || gas.liquid_dirs.get("hydrogen") != Some(&3)
        {
            return Ok(None);
        }

        let mut groups = indexmap::IndexMap::<String, Vec<super::T>>::new();
        for i in 0..n {
            let x = 3 * i;
            let t = self.put("electrolyzer", x + 1, 2, 0, None, 3)?;
            let b = self.body(x + 1, 2, 3, t, Some(self.stages[0].clone()), Some(0), 4);
            self.crafters.push(b);
            self.consumers.push(b);
            let node = self.put1("beam-node", x, 4, 0)?;
            if i == 0 {
                self.ts[node].feed = Some(Cell { x: -1, y: 4 });
            }
            // Align water with ozone so tiled rows require two clearance
            // cells. Offset hydrogen so the external gas drains never face.
            let water = self.put1(self.pipe, x + 1, 0, U)?;
            self.reserve(water, -1);
            self.liquid_ports.entry("water".into()).or_default().push(Feed {
                t: water,
                rate: fed.liquids["water"] / n as f64,
            });
            for (res, col, y, dir) in [("ozone", x + 1, 4, U), ("hydrogen", x, 0, 3)] {
                let t = self.put1(self.pipe, col, y, dir)?;
                self.reserve(t, 1);
                if fed.products.contains_key(res) {
                    groups.entry(res.into()).or_default().push(t);
                    self.outs.entry(res.into()).or_insert(Out {
                        t,
                        mark: None,
                        side: None,
                    });
                } else {
                    self.byproducts.push(Byp {
                        t,
                        res: vec![res.into()],
                        liquid: true,
                    });
                }
            }
        }
        Ok(Some(self.finish_with_outlets(
            &[Node {
                x: 0,
                y: 4,
                feed: Some((-1, 4)),
            }],
            &groups,
        )))
    }
}
