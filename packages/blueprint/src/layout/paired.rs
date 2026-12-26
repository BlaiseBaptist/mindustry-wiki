//! Mirrored dry rows sharing a central coal line. All rates here are per placement.
use super::ctx::{Ctx, Out};
use crate::consts::{BUS_MAX_PHASE, L, PHASE, R, U};
use crate::types::Fed;

pub(crate) fn eligible(f: &Fed) -> bool {
    let [s] = f.stages.as_slice() else { return false };
    let Some(&coal) = f.raw.get("coal") else { return false };
    if s.size != 2
        || s.lane.is_some()
        || s.random
        || s.guard == Some(true)
        || s.return_items == Some(true)
        || s.cyclic.as_ref().is_some_and(|v| !v.is_empty())
        || !s.liquid_inputs.is_empty()
        || !s.liquid_outputs.is_empty()
        || s.item_outputs.len() != 1
        || s.inputs.len() != f.raw.len()
        || f.products.len() != 1
    {
        return false;
    }
    let exact = |product: &str, rate: f64| {
        s.direct.as_deref() == Some(product)
            && (f.product_belt - rate).abs() < 1e-9
            && f.products.get(product).is_some_and(|p| (p.rate - rate).abs() < 1e-9)
    };
    // The 64-tile limit fits five 12-high smelter banks or four pairs
    // of press banks (15 tiles per pair).
    match s.block.as_str() {
        "silicon-smelter" => {
            (30.0..=150.0).contains(&coal)
                && s.inputs.len() == 2
                && s.inputs.get("coal") == Some(&1.5)
                && s.inputs.get("sand") == Some(&3.)
                && s.item_outputs.get("silicon") == Some(&1.5)
                && f.raw.get("sand").is_some_and(|sand| (*sand - 2. * coal).abs() < 1e-9)
                && exact("silicon", coal)
        }
        // Every press bank consumes a complete phase inlet. Do not pad a partial
        // bank to the full width or replace the smaller low-rate layouts.
        "graphite-press" => {
            (30.0..=240.0).contains(&coal)
                && coal % BUS_MAX_PHASE == 0.
                && s.inputs.len() == 1
                && s.inputs.get("coal") == Some(&(4. / 3.))
                && s.item_outputs.get("graphite") == Some(&(2. / 3.))
                && exact("graphite", coal / 2.)
        }
        _ => false,
    }
}

fn gate(i: i32) -> i32 {
    2 * i + 1 - i % 2
}

impl Ctx<'_> {
    // Each bridge feeds two adjacent gates. Coal enters from the west; sand
    // enters from the east, leaving the east edge free to join the power grid.
    fn paired_feed(&mut self, k: &str, y: i32, n: i32, rate: f64) -> Result<(), String> {
        let (start, step, d) = if k == "sand" { (20, -1, L) } else { (-1, 1, R) };
        let t = self.put1(PHASE, start, y, d)?;
        self.reserve(t, -1);
        self.append_item(k, t, rate);
        let mut last = self.tag(t, rate);
        for i in 0..n {
            let x = gate(if step == 1 { i } else { n - 1 - i });
            if i % 2 == 0 {
                let t = self.put1(PHASE, x - step, y, d)?;
                self.tag(t, rate);
                self.link_b(last, t)?;
            }
            self.put1("underflow-gate", x, y, 0)?;
            if i % 2 == 1 && i + 1 < n {
                let t = self.put1(PHASE, x + step, y, d)?;
                last = self.tag(t, rate);
            }
        }
        Ok(())
    }

    // One row of gates serves the bank below and the bank above: each half
    // takes a whole inlet and supplies five smelter columns in both.
    fn shared_sand(&mut self, y: i32) -> Result<(), String> {
        for (start, step, d, first) in [(-1, 1, R, 0), (20, -1, L, 5)] {
            let mut xs: Vec<i32> = (first..first + 5).map(gate).collect();
            if step < 0 {
                xs.reverse();
            }
            let t = self.put1(PHASE, start, y, d)?;
            self.reserve(t, -1);
            self.append_item("sand", t, BUS_MAX_PHASE);
            let mut last = self.tag(t, BUS_MAX_PHASE);
            for (i, &x) in xs.iter().enumerate() {
                if i == 0 || xs[i - 1] != x - step {
                    let t = self.put1(PHASE, x - step, y, d)?;
                    self.tag(t, BUS_MAX_PHASE);
                    self.link_b(last, t)?;
                }
                self.put1("underflow-gate", x, y, 0)?;
                if i + 1 < xs.len() && xs[i + 1] != x + step {
                    let t = self.put1(PHASE, x + step, y, d)?;
                    last = self.tag(t, BUS_MAX_PHASE);
                }
            }
        }
        Ok(())
    }

    pub(super) fn paired_rows(&mut self) -> Result<(), String> {
        self.lane_box = true;
        let s = self.stages[0].clone();
        let silicon = s.block == "silicon-smelter";
        let product = if silicon { "silicon" } else { "graphite" };
        let mut coal = self.a.fed.raw["coal"];
        let mut y = 0;
        let mut bank = 0;
        let mut below_fed = false;
        while coal > 1e-9 {
            // Up to ten remaining smelters fit one conventional row with
            // just one sand port. Align its three ports on the east edge.
            if silicon && coal <= 15. {
                let n = ((coal / 3.).ceil() as i32) * 2;
                return self.split_row(n, 20 - 2 * n, y - 5, bank * 20);
            }
            let feed = coal.min(BUS_MAX_PHASE);
            let share = silicon && coal >= 2. * BUS_MAX_PHASE;
            self.paired_feed("coal", y, if silicon { 10 } else { 12 }, feed)?;
            let mut ends = vec![];
            for side in [1, -1] {
                let cy = y + side;
                let d = if side == 1 { U } else { 3 };
                // 30 coal/s supplies 22.5 presses, split 12 + 11. For silicon,
                // fill one sand inlet before assigning the remainder in pairs.
                let n = match (silicon, side) {
                    (true, 1) => 10,
                    (true, _) => ((feed - 15.) / 3.).ceil() as i32 * 2,
                    (false, 1) => 12,
                    (false, _) => 11,
                };
                let mut collector = vec![];
                for i in 0..n {
                    let t = self.put(&s.block, 2 * i, y + if side == 1 { 2 } else { -3 }, 0, None, 2)?;
                    let b = self.body(self.ts[t].x, self.ts[t].y, 2, t, Some(s.clone()), Some(0), 0);
                    self.crafters.push(b);
                    if s.power {
                        self.consumers.push(b);
                    }
                    // Receivers can dump sideways. A sorter passes coal to the
                    // machine but turns product west into a linked collector.
                    // Armor keeps that product out of the neighboring feed.
                    self.put1("armored-conveyor", gate(i), cy, d)?;
                    if i % 2 == 0 {
                        self.sorter(2 * i, cy, d, "coal")?;
                    } else {
                        collector.push(self.put1(PHASE, 2 * i + 1, cy, L)?);
                    }
                    if silicon {
                        self.put1("titanium-conveyor", gate(i), y + 4 * side, (d + 2) % 4)?;
                    }
                }
                if silicon && side == 1 && share {
                    self.shared_sand(y + 5)?;
                } else if silicon && (side == 1 || !below_fed) {
                    self.paired_feed("sand", y + 5 * side, n, if side == 1 { 30. } else { 2. * feed - 30. })?;
                }
                collector.reverse();
                let end = self.put1(PHASE, -1, cy, L)?;
                collector.push(end);
                for &t in &collector {
                    self.tag(t, feed);
                }
                self.chain(&collector)?;
                ends.push(end);
            }
            // Merge before labeling: the two sides need not produce equally.
            // A lone press bank needs an outside row for its power nodes.
            let lone = !silicon && self.a.fed.raw["coal"] == BUS_MAX_PHASE;
            let out = self.put1(PHASE, -1, y - if lone { 4 } else { 2 }, L)?;
            ends.push(out);
            self.chain(&ends)?;
            self.tag(out, if silicon { feed } else { feed / 2. });
            self.reserve(out, 1);
            self.dedicated_outs.push(out);
            self.outs.entry(product.into()).or_insert(Out {
                t: out,
                mark: None,
                side: None,
            });
            coal -= feed;
            // Keep opposing sand gates apart. Two adjacent press banks can
            // share a power strip; only their machine backs touch the next pair.
            below_fed = share;
            y += if share {
                10
            } else if silicon {
                12
            } else if bank % 2 == 1 && coal > 30. {
                7
            } else {
                8
            };
            bank += 1;
        }
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{FedProduct, LayoutArgs, Stage};

    fn request(product: &str, rate: f64) -> Fed {
        let silicon = product == "silicon";
        let output = if silicon { 1.5 } else { 2. / 3. };
        let mut s = Stage {
            block: if silicon { "silicon-smelter" } else { "graphite-press" }.into(),
            size: 2,
            power: silicon,
            count: (rate / output).ceil(),
            direct: Some(product.into()),
            ..Default::default()
        };
        let mut f = Fed {
            product_belt: rate,
            ..Default::default()
        };
        s.item_outputs.insert(product.into(), output);
        s.inputs.insert("coal".into(), if silicon { 1.5 } else { 4. / 3. });
        f.raw.insert("coal".into(), if silicon { rate } else { 2. * rate });
        if silicon {
            s.inputs.insert("sand".into(), 3.);
            f.raw.insert("sand".into(), 2. * rate);
        }
        f.stages.push(s);
        f.products.insert(
            product.into(),
            FedProduct {
                rate,
                kind: "item".into(),
                ..Default::default()
            },
        );
        f
    }

    #[test]
    fn paired_banks_preserve_packed_inputs_and_each_outlet() {
        for (product, outputs, max_area) in [
            ("silicon", vec![30.], 242),
            ("silicon", vec![30., 15.], 418),
            ("silicon", vec![30., 16.], 506),
            ("silicon", vec![30., 30., 30., 30., 3.75], 1210),
            ("graphite", vec![15.], 200),
            ("graphite", vec![15.; 2], 375),
            ("graphite", vec![15.; 4], 750),
        ] {
            let f = request(product, outputs.iter().sum());
            assert!(eligible(&f));
            let mut args = LayoutArgs::from_fed(&f);
            args.split_raw = true;
            args.paired_rows = true;
            args.flush_phase = true;
            let lay = super::super::layout(&f.stages, &args).unwrap().unwrap();
            assert!(lay.width * lay.height <= max_area);
            assert!(crate::pack_inlets::inlets_packed(&lay));
            assert!(lay.ports.excess.is_none());
            for (k, rate) in &f.raw {
                assert_eq!(lay.ports.items[k].iter().map(|p| p.rate).sum::<f64>(), *rate);
            }
            let outlets = lay.ports.products[product].outlets_or_self();
            assert_eq!(outlets.iter().map(|p| p.rate).collect::<Vec<_>>(), outputs);
            assert!(outlets
                .iter()
                .all(|p| (p.side == "west" && p.at[0] == 0) || (p.side == "east" && p.at[0] == lay.width - 1)));
        }
    }

    #[test]
    fn other_recipes_and_incomplete_press_banks_keep_the_normal_search() {
        assert!(!eligible(&request("graphite", 20.)));
        let mut f = request("silicon", 60.);
        f.raw.insert("sand".into(), 110.);
        assert!(!eligible(&f));
        let mut f = request("graphite", 30.);
        f.stages[0].liquid_inputs.insert("water".into(), 1.);
        assert!(!eligible(&f));
    }
}
