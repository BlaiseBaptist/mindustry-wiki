//! Purpose-built dense banks, compared with the winner of the normal search.
use crate::consts::BUS_MAX;
use crate::minimize_phases::minimize_phases;
use crate::pack_inlets::inlets_packed;
use crate::tile_copies::tile_copies;
use crate::types::{Fed, Lay, TileCopiesOpts, TiledLay};

use super::{area, fits_schem, score, Core, FactoryOut, TileFallback};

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
        [
            crate::layout::spore_strip(fed),
            crate::layout::blast_module(fed),
            crate::layout::item_field(fed),
            crate::layout::pod_module(fed),
            crate::layout::mixer_module(fed),
        ]
            .into_iter()
            .flatten()
            .filter(|l| fits_schem(l) && inlets_packed(l))
            .min_by_key(area)
    }

    /// Replace the winner only when a bank saves tiles overall without a worse placement
    /// score, and keep any combined export the winner had.
    pub(super) fn prefer_dense(&self, winner: FactoryOut) -> FactoryOut {
        let opts = &self.ctx.opts;
        if !self.serpulo_only
            || self.overdrive.is_some()
            || opts.generation.is_some()
            || opts.input_vault
            || winner.copies > 64.0
        {
            return winner;
        }
        let mut best: Option<FactoryOut> = None;
        for n in 1..=(winner.copies as i32 + 6).min(64) {
            let copies = f64::from(n);
            let Ok(fed) = self.sized(copies, 1.0, None) else {
                continue;
            };
            let Some(lay) = self.dense_lay(&fed) else { continue };
            let next = FactoryOut::new(fed, lay, copies);
            if score(&next) <= score(&winner) && tiles(&next) < best.as_ref().map_or(tiles(&winner), tiles) {
                best = Some(next);
            }
        }
        let Some(mut bank) = best else { return winner };
        if bank.copies == 1.0 {
            return bank;
        }
        if winner.copies == 1.0 {
            return if can_tile(&bank.lay, bank.copies) { bank } else { winner };
        }
        bank.tile_fallback = if can_tile(&winner.lay, winner.copies) {
            Some(TileFallback::Ready(TiledLay {
                lay: winner.lay,
                copies: winner.copies,
            }))
        } else {
            winner.tile_fallback
        };
        bank
    }
}
