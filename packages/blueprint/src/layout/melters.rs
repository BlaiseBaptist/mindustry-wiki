//! Rows of five melters, one per scrap inlet, mirrored around shared conduit rows.
use super::ctx::{Ctx, Out};
use crate::consts::{PHASE, R, U};
use crate::types::{Fed, Lay, LayoutArgs};

/// One phase inlet carries 30 scrap/s.
const BANK: i32 = 5;
/// The merged conduit stays within the shared-circuit budget.
const MELTERS_MAX: f64 = 33.;
/// The inlet and linked bridges at x = 0 and 4 feed nothing.
const COLUMNS: [i32; BANK as usize] = [1, 2, 3, 5, 6];

pub(crate) fn melter_bank(fed: &Fed) -> Option<Lay> {
    let [m] = fed.stages.as_slice() else { return None };
    if fed.why.is_some()
        || !fed.unit_fits
        || fed.products.len() != 1
        || !fed.products.contains_key("slag")
        || fed.raw.len() != 1
        || !fed.raw.contains_key("scrap")
        || !fed.liquids.is_empty()
        || m.block != "melter"
        || m.size != 1
        || m.inputs.get("scrap") != Some(&6.)
        || m.liquid_outputs.get("slag") != Some(&12.)
        || !(1.0..=MELTERS_MAX).contains(&m.count)
    {
        return None;
    }
    // A lone melter with its own inlet and outlet takes four tiles.
    let limit = 4. * m.count.ceil();
    super::layout_inner(&fed.stages, &LayoutArgs::from_fed(fed), Some(super::Row::Melters))
        .ok()
        .flatten()
        .filter(|l| f64::from(l.width * l.height) <= limit)
}

impl Ctx<'_> {
    pub(super) fn melter_rows(&mut self) -> Result<(), String> {
        let n = self.stages[0].count.ceil() as i32;
        let banks = (n + BANK - 1) / BANK;
        // Two banks face each other across a conduit; a second pair needs a riser.
        let riser = (banks > 2).then_some(COLUMNS[BANK as usize - 1] + 1);
        let mut out = None;
        let mut rest = self.a.fed.raw["scrap"];
        for bank in 0..banks {
            let count = (n - bank * BANK).min(BANK);
            let base = bank / 2 * 5;
            let (feed, row) = if bank % 2 == 0 { (base, base + 1) } else { (base + 4, base + 3) };
            let rate = rest.min(6. * f64::from(BANK));
            rest -= rate;
            self.melter_bank_feed(feed, count, rate)?;
            for &x in &COLUMNS[..count as usize] {
                self.wet_machine(0, x, row)?;
            }
            if bank % 2 == 0 {
                // The lower bank of a pair is never the shorter one.
                let end = riser.map_or(COLUMNS[count as usize - 1], |x| x - 1);
                for x in 1..=end {
                    out = Some(self.put1(self.pipe, x, base + 2, R)?);
                }
                if let Some(x) = riser {
                    let top = bank + 2 >= banks;
                    out = Some(self.put1(self.pipe, x, base + 2, if top { R } else { U })?);
                    if !top {
                        for y in base + 3..base + 7 {
                            self.put1(self.pipe, x, y, U)?;
                        }
                    }
                }
            }
        }
        let out = out.ok_or("no melters")?;
        self.reserve(out, 1);
        self.outs.insert(
            "slag".into(),
            Out {
                t: out,
                mark: None,
                side: None,
            },
        );
        Ok(())
    }

    // The unlinked bridges and the gates between them hand scrap on to the melters.
    fn melter_bank_feed(&mut self, y: i32, count: i32, rate: f64) -> Result<(), String> {
        let inlet = self.put1(PHASE, 0, y, R)?;
        self.reserve(inlet, -1);
        self.append_item("scrap", inlet, rate);
        self.tag(inlet, rate);
        let mut last = inlet;
        let mut sender = None;
        for x in 1..=COLUMNS[count as usize - 1] {
            if x == 4 {
                sender = Some(self.put1(PHASE, x, y, R)?);
                continue;
            }
            if x == 1 || x == 5 {
                let t = self.put1(PHASE, x, y, R)?;
                self.tag(t, rate);
                self.link_b(sender.unwrap_or(last), t)?;
                last = t;
            } else {
                self.put1("underflow-gate", x, y, 0)?;
            }
        }
        Ok(())
    }
}
