//! Vault rings for silicon or graphite delivered in one input vault, compared with the winner of the normal
//! search once its own input vaults are attached.
use crate::consts::BUS_MAX;
use crate::minimize_phases::minimize_phases;
use crate::pack_inlets::inlets_packed;
use crate::tile_copies::tile_copies;
use crate::types::{Lay, TileCopiesOpts};

use super::{apply_options, area, fits_schem, placement_score, Core, FactoryOut};

fn can_tile(lay: &Lay, copies: f64) -> bool {
    let mut lay = lay.clone();
    minimize_phases(&mut lay, BUS_MAX / copies);
    tile_copies(&lay, copies, &TileCopiesOpts::default()).is_some()
}

impl Core {
    /// Replace the winner when a ring needs fewer tiles in all, places no worse, and keeps a
    /// combined export whenever it needs several copies.
    pub(super) fn prefer_vault_ring(&self, winner: FactoryOut) -> FactoryOut {
        let opts = &self.ctx.opts;
        let plan = &self.ctx.plan;
        if !self.serpulo_only
            || !opts.input_vault
            || self.fueled
            || self.overdrive.is_some()
            || opts.generation.is_some()
            || plan.lines.len() != 1
            || !matches!(plan.lines[0].block.as_str(), "silicon-smelter" | "graphite-press")
            || winner.copies > 64.0
        {
            return winner;
        }
        // The winner gets its input vaults only later; measure it as it will be exported.
        let Ok((_, Some(wrapped))) = apply_options(winner.lay.clone(), opts) else {
            return winner;
        };
        let (old_area, old_copies) = (area(&wrapped), winner.copies);
        let mut best: Option<FactoryOut> = None;
        for n in 1..=(winner.copies as i32 + 6).min(64) {
            let copies = f64::from(n);
            let Ok(fed) = self.sized(copies, 1.0, None) else {
                continue;
            };
            let Some(lay) = crate::layout::vault_ring(&fed).filter(|l| fits_schem(l) && inlets_packed(l)) else {
                continue;
            };
            if copies > 1.0 && !can_tile(&lay, copies) {
                continue;
            }
            let tiles = f64::from(area(&lay)) * copies;
            let score = placement_score(area(&lay), copies);
            if tiles >= f64::from(old_area) * old_copies || score > placement_score(old_area, old_copies) {
                continue;
            }
            if best
                .as_ref()
                .is_none_or(|b| tiles < f64::from(area(&b.lay)) * b.copies)
            {
                best = Some(FactoryOut::new(fed, lay, copies));
            }
        }
        best.unwrap_or(winner)
    }
}
