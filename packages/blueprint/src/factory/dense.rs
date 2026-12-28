//! Purpose-built dense banks, compared with the winner of the normal search.
use crate::consts::BUS_MAX;
use crate::minimize_phases::minimize_phases;
use crate::pack_inlets::inlets_packed;
use crate::shrink::shrink;
use crate::tile_copies::tile_copies;
use crate::types::{Fed, Lay, LayoutArgs, TileCopiesOpts, TiledLay};

use super::{area, fits_schem, score, Core, FactoryOut, TileFallback, SHRINK_EFFORT};

fn tiles(f: &FactoryOut) -> f64 {
    f64::from(area(&f.lay)) * f.copies
}

fn can_tile(lay: &Lay, copies: f64) -> bool {
    let mut lay = lay.clone();
    minimize_phases(&mut lay, BUS_MAX / copies);
    tile_copies(&lay, copies, &TileCopiesOpts::default()).is_some()
}

impl Core {
    fn dense_lay(&self, fed: &Fed) -> Option<Lay> {
        if let Some(od) = self.fuel_od(fed) {
            return crate::layout::boosted_alloy(fed, &od).or_else(|| crate::layout::boosted_fabric(fed, &od)).filter(|l| fits_schem(l) && inlets_packed(l));
        }
        [
            crate::layout::spore_strip(fed),
            crate::layout::blast_module(fed),
            crate::layout::item_field(fed),
            crate::layout::pod_module(fed),
            crate::layout::mixer_module(fed),
            crate::layout::alloy_module(fed),
            crate::layout::fabric_rows(fed),
            crate::layout::pyratite_module(fed),
            crate::layout::pump_bank(fed),
            crate::layout::extractor_bank(fed),
            crate::layout::melter_bank(fed),
            crate::layout::pulverizer_bank(fed),
            crate::layout::paired::kiln_bank(fed),
        ]
            .into_iter()
            .flatten()
            .filter(|l| fits_schem(l) && inlets_packed(l))
            .min_by_key(area)
    }

    /// Weavers around vaults, in the fewest copies that join in one schematic.
    fn tiled_weavers(&self) -> Option<TileFallback> {
        (1..=16).map(f64::from).find_map(|copies| {
            let fed = self.sized(copies, 1.0, None).ok()?;
            if fed.why.is_some() || fed.stages.len() != 1 || !(2.0..=8.0).contains(&fed.stages[0].count) {
                return None;
            }
            let mut args = LayoutArgs::from_fed(&fed);
            args.phase = true;
            let lay = crate::layout::compact_row(&args).filter(|l| fits_schem(l) && inlets_packed(l))?;
            let mut slim = lay.clone();
            minimize_phases(&mut slim, BUS_MAX / copies);
            let tiled = tile_copies(&slim, copies, &TileCopiesOpts::default())?;
            inlets_packed(&tiled).then_some(TileFallback::Ready(TiledLay { lay, copies }))
        })
    }

    /// Replace the winner only when a bank saves tiles overall without a worse placement
    /// score, and keep any combined export the winner had.
    pub(super) fn prefer_dense(&self, winner: FactoryOut) -> FactoryOut {
        let opts = &self.ctx.opts;
        if !self.serpulo_only
            || opts.generation.is_some()
            || opts.input_vault
            || winner.copies > 64.0
            // Single-machine copies only get smaller once shrunk, after this comparison.
            || area(&winner.lay) <= 9
        {
            return winner;
        }
        // Every inlet is connected by hand, so any bank beats a winner that breaks the inlet rule.
        let packed = inlets_packed(&winner.lay);
        let mut banks: Vec<FactoryOut> = Vec::new();
        for n in 1..=(winner.copies as i32 + 6).min(64) {
            let copies = f64::from(n);
            let Ok(fed) = self.sized(copies, 1.0, None) else {
                continue;
            };
            let Some(lay) = self.dense_lay(&fed) else { continue };
            let next = FactoryOut::new(fed, lay, copies);
            if !packed || score(&next) <= score(&winner) && tiles(&next) < tiles(&winner) {
                banks.push(next);
            }
        }
        // Fewer copies first among equals.
        banks.sort_by(|a, b| tiles(a).total_cmp(&tiles(b)));
        if !packed {
            banks.sort_by(|a, b| score(a).total_cmp(&score(b)));
        }
        if banks.is_empty() {
            return winner;
        }
        let mut bank = banks.remove(0);
        // The chosen layout is shrunk later, which can turn a close call around.
        let grown = |f: &FactoryOut| f.fed.stages.iter().any(|s| s.block == "cultivator");
        let alloy = winner.copies == 1.0 && winner.fed.stages.iter().any(|s| s.block == "surge-smelter");
        if packed && (alloy || grown(&winner) && tiles(&bank) > 0.8 * tiles(&winner)) {
            let small = |f: &FactoryOut| {
                let lay = shrink(&f.lay, &f.fed, opts.overdrive.as_ref(), SHRINK_EFFORT);
                f64::from(area(lay.as_ref().unwrap_or(&f.lay))) * f.copies
            };
            if small(&winner) < small(&bank) {
                return winner;
            }
        }
        if bank.copies == 1.0 {
            return bank;
        }
        if winner.copies == 1.0 {
            if can_tile(&bank.lay, bank.copies) {
                return bank;
            }
            if inlets_packed(&winner.lay) {
                return winner;
            }
            // One schematic that breaks the inlet rule is no loss, but keep a combined export.
            bank.tile_fallback = self.tiled_weavers();
            return bank;
        }
        let ready = |f: FactoryOut| {
            Some(TileFallback::Ready(TiledLay {
                lay: f.lay,
                copies: f.copies,
            }))
        };
        bank.tile_fallback = if can_tile(&winner.lay, winner.copies) {
            ready(winner)
        } else if winner.tile_fallback.is_none() && !can_tile(&bank.lay, bank.copies) {
            banks.into_iter().find(|b| can_tile(&b.lay, b.copies)).and_then(ready)
        } else {
            winner.tile_fallback
        };
        bank
    }
}
