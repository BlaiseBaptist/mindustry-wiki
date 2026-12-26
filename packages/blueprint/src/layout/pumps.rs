//! Cryofluid mixers with an extractor above and below each, so no water is piped.
use super::ctx::{Ctx, Out, T};
use crate::consts::{R, SCHEM_MAX, U};
use crate::types::{Fed, Lay, LayoutArgs};

pub(crate) fn pump_bank(fed: &Fed) -> Option<Lay> {
    let [e, m] = fed.stages.as_slice() else { return None };
    if fed.why.is_some()
        || !fed.unit_fits
        || fed.products.len() != 1
        || !fed.products.contains_key("cryofluid")
        || fed.raw.len() != 1
        || !fed.raw.contains_key("titanium")
        || !fed.liquids.is_empty()
        || e.block != "water-extractor"
        || e.size != 2
        || e.liquid_outputs.get("water") != Some(&6.6)
        || m.block != "cryofluid-mixer"
        || m.size != 2
        || m.inputs.get("titanium") != Some(&0.5)
        || m.liquid_inputs.get("water") != Some(&12.)
        || m.liquid_outputs.get("cryofluid") != Some(&12.)
        || !(1.0..=f64::from((SCHEM_MAX - 1) / 3)).contains(&m.count)
    {
        return None;
    }
    super::layout_inner(&fed.stages, &LayoutArgs::from_fed(fed), Some(super::Row::Pumps))
        .ok()
        .flatten()
}

impl Ctx<'_> {
    /// Gap columns alternate between titanium (even) and cryofluid (odd).
    pub(super) fn pump_row(&mut self) -> Result<(), String> {
        let n = self.stages[1].count as i32;
        let width = 3 * n + 1;
        for i in 0..n {
            self.wet_machine(0, 3 * i + 1, 0)?;
            self.wet_machine(1, 3 * i + 1, 2)?;
            self.wet_machine(0, 3 * i + 1, 4)?;
        }

        // A belt along the top drops titanium down each even column.
        let rate = self.a.fed.raw["titanium"];
        for x in 0..=3 * (n - n % 2) {
            let gate = x % 6 == 0;
            let t = self.put1(if gate { "underflow-gate" } else { "titanium-conveyor" }, x, 6, R)?;
            if x == 0 {
                self.reserve(t, -1);
                self.append_item("titanium", t, rate);
            }
            if gate {
                let a = self.put1("bridge-conveyor", x, 5, U)?;
                let b = self.put1("bridge-conveyor", x, 3, U)?;
                self.link_b(a, b)?;
            }
        }

        // A phase conduit takes nothing from the side it links toward or is fed from,
        // so each column has two: one for each mixer, chained vertically.
        let columns = (n + 1) / 2;
        let mut prev: Option<T> = None;
        for k in 0..columns {
            let x = 6 * k + 3;
            let row = 2 + (columns - 1 - k) % 2;
            let receive = self.drain(x, 5 - row, U)?;
            // With an odd count the last column is the east edge and the outlet.
            let collect = self.drain(x, row, if x == width - 1 { R } else { U })?;
            if let Some(prev) = prev {
                self.link_b(prev, receive)?;
            }
            self.link_b(receive, collect)?;
            prev = Some(collect);
        }
        let mut out = prev.ok_or("no cryofluid mixers")?;
        if n % 2 == 0 {
            let end = self.drain(width - 1, 2, R)?;
            self.link_b(out, end)?;
            out = end;
        }
        self.reserve(out, 1);
        self.outs.insert(
            "cryofluid".into(),
            Out {
                t: out,
                mark: None,
                side: None,
            },
        );
        Ok(())
    }

    fn drain(&mut self, x: i32, y: i32, rot: i32) -> Result<T, String> {
        let t = self.put1("phase-conduit", x, y, rot)?;
        let b = self.body(x, y, 1, t, None, None, 0);
        self.consumers.push(b);
        Ok(t)
    }
}
