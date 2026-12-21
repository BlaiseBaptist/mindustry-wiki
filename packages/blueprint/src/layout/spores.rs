//! Mirror pairs of cultivators and their extractors around one rising pipe.
use super::ctx::{Ctx, Out};
use super::power::Node;
use crate::consts::{BUS_MAX, R, U};
use crate::types::{Config, Lay};

impl Ctx<'_> {
    pub(super) fn spore_row(&mut self) -> Result<Option<Lay>, String> {
        let fed = &self.a.fed;
        let Some(w) = self.stages.iter().position(|s| s.block == "water-extractor") else {
            return Ok(None);
        };
        let Some(c) = self.stages.iter().position(|s| s.block == "cultivator") else {
            return Ok(None);
        };
        let plants = self.stages[c].count as i32;
        let pumps = self.stages[w].count as i32;
        if self.stages.len() != 2
            || self.stages.iter().any(|s| s.size != 2)
            || !fed.raw.is_empty()
            || !fed.liquids.is_empty()
            || fed.products.len() != 1
            || !fed.products.contains_key("spore-pod")
            || !fed.tail.is_empty()
            || plants < 2
            || self.stages[c]
                .item_outputs
                .get("spore-pod")
                .is_none_or(|rate| rate * plants as f64 > BUS_MAX)
            || pumps < plants
            || pumps > 3 * plants
        {
            return Ok(None);
        }

        // A partial bank can have fewer pumps than its neighbours. Share
        // water across the whole row rather than stranding their surplus.
        let width = plants * 2 + (plants + 1) / 2;
        // Leave the outer header cell open for a power relay between stacked rows.
        for x in 1..width {
            self.put1(self.router, x, 6, U)?;
        }
        let mut prev = None;
        let mut nodes = Vec::new();
        for start in (0..plants).step_by(2) {
            let mid = start / 2 * 5 + 2;
            let mut links = Vec::new();
            let mut depth = 0;
            for i in start..(start + 2).min(plants) {
                let x = mid - 2 + i % 2 * 3;
                // Spread the rounded-up extractor count evenly along the header.
                let n = (i + 1) * pumps / plants - i * pumps / plants;
                depth = depth.max(n);
                for j in 0..=n {
                    let (k, y) = if j == 0 { (c, 7) } else { (w, 6 - 2 * j) };
                    let stage = self.stages[k].clone();
                    let t = self.put(&stage.block, x, y, 0, None, 2)?;
                    let b = self.body(x, y, 2, t, Some(stage), Some(k), y + 1);
                    self.crafters.push(b);
                    self.consumers.push(b);
                    links.push([x - mid, y - 7]);
                }
                let t = self.put1(self.bridge, x, 9, R)?;
                if let Some(p) = prev {
                    self.link_b(p, t)?;
                }
                prev = Some(t);
            }
            for y in 7 - 2 * depth..6 {
                self.put1(self.pipe, mid, y, U)?;
            }
            // Even the lowest extractor's near edge is within six tiles.
            // At most eight machines plus two neighbouring nodes; the first
            // node always has a spare link for the external supply.
            if start > 0 {
                links.push([-5, 0]);
            }
            if start + 2 < plants {
                links.push([5, 0]);
            }
            self.put(
                "power-node",
                mid,
                7,
                0,
                Some(Config {
                    links: Some(links),
                    ..Default::default()
                }),
                1,
            )?;
            nodes.push(Node {
                x: mid,
                y: 7,
                feed: None,
            });
        }
        let t = self.put1(self.bridge, width - 1, 9, R)?;
        self.link_b(prev.unwrap(), t)?;
        self.reserve(t, 1);
        self.outs.insert(
            "spore-pod".into(),
            Out {
                t,
                mark: None,
                side: None,
            },
        );
        Ok(Some(self.finish(&nodes)))
    }
}
