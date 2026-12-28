//! Two pulverizer rows around one scrap row, fed from its middle, with sand columns between pairs.
use super::ctx::{Ctx, Out, T};
use crate::consts::{PHASE, R, U};
use crate::types::{Fed, Lay, LayoutArgs};

/// One phase bridge of sand, and junctions that stay within their throughput.
const PULVERIZERS_MAX: f64 = 20.;

pub(crate) fn pulverizer_bank(fed: &Fed) -> Option<Lay> {
    let [p] = fed.stages.as_slice() else { return None };
    if fed.why.is_some()
        || !fed.unit_fits
        || fed.products.len() != 1
        || !fed.products.contains_key("sand")
        || fed.raw.len() != 1
        || !fed.raw.contains_key("scrap")
        || !fed.liquids.is_empty()
        || p.block != "pulverizer"
        || p.size != 1
        || p.inputs.get("scrap") != Some(&1.5)
        || p.item_outputs.get("sand") != Some(&1.5)
        || !(1.0..=PULVERIZERS_MAX).contains(&p.count)
    {
        return None;
    }
    super::layout_inner(&fed.stages, &LayoutArgs::from_fed(fed), Some(super::Row::Pulverizers))
        .ok()
        .flatten()
}

impl Ctx<'_> {
    pub(super) fn pulverizer_rows(&mut self) -> Result<(), String> {
        let n = self.stages[0].count.ceil() as i32;
        let pairs = (n + 3) / 4;
        let west = (pairs + 1) / 2;
        // Pulverizers fill both rows a column at a time, so the halves stay even.
        for i in 0..n {
            let column = i / 2;
            let x = 3 * (column / 2) + 1 + column % 2;
            self.wet_machine(0, x, if i % 2 == 0 { 0 } else { 4 })?;
        }
        for i in 0..n {
            let column = i / 2;
            let x = 3 * (column / 2) + 1 + column % 2;
            let (y, d) = if i % 2 == 0 { (1, 3) } else { (3, U) };
            self.put1("armored-conveyor", x, y, d)?;
            if i % 2 == 0 {
                self.put1("underflow-gate", x, 2, 0)?;
            }
        }

        // The inlet bridges to the middle so each half carries half the scrap;
        // junctions take it over the sand columns.
        let rate = self.a.fed.raw["scrap"];
        let inlet = self.put1(PHASE, 0, 1, R)?;
        self.reserve(inlet, -1);
        self.append_item("scrap", inlet, rate);
        let turn = self.put1(PHASE, 3 * west, 1, U)?;
        let tap = self.put1(PHASE, 3 * west, 2, U)?;
        for t in [inlet, turn, tap] {
            self.tag(t, rate);
        }
        self.chain(&[inlet, turn, tap])?;
        for k in (1..pairs).filter(|&k| k != west) {
            self.put1("junction", 3 * k, 2, 0)?;
        }

        // A linked bridge refuses the side it sends to, so the columns link up and
        // out to a header, leaving both sides free for sand.
        let sand = self.a.fed.products["sand"].rate;
        let mut header: Option<T> = None;
        for k in 0..=pairs {
            let x = 3 * k;
            let mut chain = Vec::new();
            for y in [0, 4, 5] {
                let t = self.put1(PHASE, x, y, R)?;
                chain.push(self.tag(t, sand));
            }
            self.chain(&chain)?;
            if let Some(prev) = header {
                self.link_b(prev, chain[2])?;
            }
            header = Some(chain[2]);
        }
        let out = header.ok_or("no pulverizers")?;
        self.reserve(out, 1);
        self.outs.insert(
            "sand".into(),
            Out {
                t: out,
                mark: None,
                side: None,
            },
        );
        Ok(())
    }
}
