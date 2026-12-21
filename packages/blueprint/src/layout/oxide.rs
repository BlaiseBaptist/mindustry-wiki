//! One electrolyzer between up to two oxidation chambers, with an optional
//! silicon furnace at the east end. All gas and item ports face out of the row.
use super::ctx::{Byp, Ctx, Feed, Out};
use super::power::Node;
use crate::consts::{L, R, U};
use crate::types::{Cell, Lay};

impl Ctx<'_> {
    pub(super) fn oxide_row(&mut self) -> Result<Option<Lay>, String> {
        let fed = &self.a.fed;
        let mixed = fed.products.contains_key("silicon");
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
        let pair = fed
            .stages
            .iter()
            .any(|s| s.block == "oxidation-chamber" && s.count == 2.0);
        let furnace = if pair { 10 } else { 7 };
        let chambers: &[i32] = if pair { &[1, 7] } else { &[1] };
        for (block, xs) in [
            ("electrolyzer", &[4][..]),
            ("oxidation-chamber", chambers),
            ("silicon-arc-furnace", &[furnace]),
        ] {
            if block == "silicon-arc-furnace" && !mixed {
                continue;
            }
            let Some(i) = self.stages.iter().position(|s| s.block == block) else {
                return Ok(None);
            };
            let s = self.stages[i].clone();
            if s.size != 3
                || s.count != xs.len() as f64
                || block == "electrolyzer"
                    && (s.liquid_dirs.get("ozone") != Some(&U) || s.liquid_dirs.get("hydrogen") != Some(&3))
            {
                return Ok(None);
            }
            for &x in xs {
                let t = self.put(block, x, 2, 0, None, 3)?;
                let b = self.body(x, 2, 3, t, Some(s.clone()), Some(i), 4);
                self.crafters.push(b);
                self.consumers.push(b);
            }
        }
        let inlet = self.put1("armored-duct", 0, 0, if pair { R } else { U })?;
        self.reserve(inlet, -1);
        self.append_item("beryllium", inlet, fed.raw["beryllium"]);
        if pair {
            // Split evenly even at fractional rates. Start the bridge beyond the
            // first chamber: otherwise it accepts oxide and jams the second feed.
            self.put1("duct-router", 1, 0, R)?;
            self.put1("armored-duct", 2, 0, R)?;
            self.put1("duct-bridge", 3, 0, R)?;
            self.put1("duct-bridge", 6, 0, R)?;
            self.put1("duct", 7, 0, U)?;
        }
        let water = self.put1(self.pipe, 5, 0, U)?;
        self.reserve(water, -1);
        self.liquid_ports.insert(
            "water".into(),
            vec![Feed {
                t: water,
                rate: fed.liquids["water"],
            }],
        );
        let h = self.put1(self.pipe, 4, 0, 3)?;
        self.reserve(h, 1);
        let out = |t| Out {
            t,
            mark: None,
            side: None,
        };
        if fed.products.contains_key("hydrogen") {
            self.outs.insert("hydrogen".into(), out(h));
        } else {
            self.byproducts.push(Byp {
                t: h,
                res: vec!["hydrogen".into()],
                liquid: true,
            });
        }
        self.put1(self.router, 4, 4, U)?;
        for &x in chambers {
            let (d, step) = if x < 4 { (L, -1) } else { (R, 1) };
            self.put1(self.pipe, 4 + step, 4, d)?;
            self.put1(self.pipe, 4 + 2 * step, 4, 3)?;
            let t = self.put1("duct", x + step, 4, U)?;
            self.reserve(t, 1);
            self.dedicated_outs.push(t);
            self.outs.entry("oxide".into()).or_insert(out(t));
        }
        if mixed {
            for (x, k) in [(furnace - 1, "graphite"), (furnace, "sand")] {
                let t = self.put1("armored-duct", x, 0, U)?;
                self.reserve(t, -1);
                self.append_item(k, t, fed.raw[k]);
            }
            let t = self.put1("duct", furnace + 1, 4, U)?;
            self.reserve(t, 1);
            self.outs.insert("silicon".into(), out(t));
        }
        // The beam spine caps the ozone router so a tiled neighbour's hydrogen
        // drain cannot draw ozone. Each beam points through to one machine.
        for i in 0..self.consumers.len() {
            let x = self.bodies[self.consumers[i]].x;
            let t = self.put1("beam-node", x, 5, 0)?;
            if x == 4 {
                self.ts[t].feed = Some(Cell { x, y: 6 });
            }
        }
        Ok(Some(self.finish(&[Node {
            x: 4,
            y: 5,
            feed: Some((4, 6)),
        }])))
    }
}
