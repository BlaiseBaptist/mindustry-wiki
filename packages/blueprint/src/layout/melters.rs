//! Machines that turn one item into liquid, in rows of one full inlet each, mirrored
//! around shared conduit rows. They make no items, so nothing can foul the feed line.
use super::ctx::{Ctx, Out};
use crate::consts::{BUS_MAX_PHASE, PHASE, R, U};
use crate::types::{Fed, Lay, LayoutArgs};

/// The merged conduit stays within the shared-circuit budget.
const OUTPUT_MAX: f64 = 400.;

struct Recipe {
    block: &'static str,
    size: i32,
    item: &'static str,
    input: f64,
    liquid: &'static str,
    output: f64,
}

const RECIPES: [Recipe; 2] = [
    Recipe { block: "melter", size: 1, item: "scrap", input: 6., liquid: "slag", output: 12. },
    Recipe { block: "spore-press", size: 2, item: "spore-pod", input: 3., liquid: "oil", output: 18. },
];

fn recipe(block: &str) -> Option<&'static Recipe> {
    RECIPES.iter().find(|r| r.block == block)
}

pub(crate) fn melter_bank(fed: &Fed) -> Option<Lay> {
    let [m] = fed.stages.as_slice() else { return None };
    let r = recipe(&m.block)?;
    if fed.why.is_some()
        || !fed.unit_fits
        || fed.products.len() != 1
        || !fed.products.contains_key(r.liquid)
        || fed.raw.len() != 1
        || !fed.raw.contains_key(r.item)
        || !fed.liquids.is_empty()
        || m.size != r.size
        || m.inputs.get(r.item) != Some(&r.input)
        || m.liquid_outputs.get(r.liquid) != Some(&r.output)
        || m.count < 0.5
        || m.count.ceil() * r.output > OUTPUT_MAX
    {
        return None;
    }
    // A lone machine with its own inlet and outlet takes four tiles per cell of its side.
    let limit = 4. * f64::from(r.size * r.size) * m.count.ceil();
    super::layout_inner(&fed.stages, &LayoutArgs::from_fed(fed), Some(super::Row::Melters))
        .ok()
        .flatten()
        .filter(|l| f64::from(l.width * l.height) <= limit)
}

impl Ctx<'_> {
    pub(super) fn melter_rows(&mut self) -> Result<(), String> {
        let r = recipe(&self.stages[0].block).ok_or("no liquid bank recipe")?;
        let per_bank = (BUS_MAX_PHASE / r.input) as i32;
        let n = self.stages[0].count.ceil() as i32;
        let banks = (n + per_bank - 1) / per_bank;
        // Columns 4, 8 and so on of the feed hold linked bridges, which feed nothing.
        // Wider machines always touch another column, and need a gap for a node.
        let column = |i: i32| if r.size == 1 { 1 + i + i / 3 } else { 1 + 2 * i + i32::from(i >= 5) };
        // Two banks face each other across a conduit; a second pair needs a riser.
        let riser = (banks > 2).then(|| column(per_bank - 1) + r.size);
        let pitch = 2 * r.size + 3;
        let mut out = None;
        let mut rest = self.a.fed.raw[r.item];
        for bank in 0..banks {
            let count = (n - bank * per_bank).min(per_bank);
            let base = bank / 2 * pitch;
            let lower = bank % 2 == 0;
            let (feed, row) = if lower { (base, base + 1) } else { (base + pitch - 1, base + r.size + 2) };
            let rate = rest.min(r.input * f64::from(per_bank));
            rest -= rate;
            // A sending bridge feeds nothing, so a last machine over one needs the next column.
            let last = column(count - 1);
            self.melter_bank_feed(r.item, feed, last + i32::from(last % 4 == 0), rate)?;
            for i in 0..count {
                self.wet_machine(0, column(i), row)?;
            }
            if lower {
                // The lower bank of a pair is never the shorter one.
                let y = base + r.size + 1;
                let end = riser.map_or(column(count - 1) + r.size - 1, |x| x - 1);
                for x in 1..=end {
                    out = Some(self.put1(self.pipe, x, y, R)?);
                }
                if let Some(x) = riser {
                    let top = bank + 2 >= banks;
                    out = Some(self.put1(self.pipe, x, y, if top { R } else { U })?);
                    if !top {
                        for y in y + 1..y + pitch {
                            self.put1(self.pipe, x, y, U)?;
                        }
                    }
                }
            }
        }
        let out = out.ok_or("no machines")?;
        self.reserve(out, 1);
        self.outs.insert(
            r.liquid.into(),
            Out {
                t: out,
                mark: None,
                side: None,
            },
        );
        Ok(())
    }

    // The unlinked bridges and the gates between them hand the item on to the machines.
    fn melter_bank_feed(&mut self, item: &str, y: i32, last_x: i32, rate: f64) -> Result<(), String> {
        let inlet = self.put1(PHASE, 0, y, R)?;
        self.reserve(inlet, -1);
        self.append_item(item, inlet, rate);
        self.tag(inlet, rate);
        let mut last = inlet;
        let mut sender = None;
        for x in 1..=last_x {
            match x % 4 {
                0 => sender = Some(self.put1(PHASE, x, y, R)?),
                1 => {
                    let t = self.put1(PHASE, x, y, R)?;
                    self.tag(t, rate);
                    self.link_b(sender.unwrap_or(last), t)?;
                    last = t;
                }
                _ => {
                    self.put1("underflow-gate", x, y, 0)?;
                }
            }
        }
        Ok(())
    }
}
