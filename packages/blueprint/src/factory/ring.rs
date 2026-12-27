//! Vault rings for silicon or graphite, compared with the winner of the normal search (as it is
//! exported, input vaults included).
use crate::consts::{BUS_MAX, BUS_MAX_PHASE};
use crate::minimize_phases::minimize_phases;
use crate::pack_inlets::{inlets_packed, single_inlets};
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
        if !self.ring_applies(&winner) {
            return winner;
        }
        let opts = &self.ctx.opts;
        // The winner gets its input vaults only later; measure it as it will be exported.
        let old_area = if opts.input_vault {
            let Ok((_, Some(wrapped))) = apply_options(winner.lay.clone(), opts) else {
                // `factory` then exports a vaulted module instead; it compares with that one.
                return winner;
            };
            area(&wrapped)
        } else {
            area(&winner.lay)
        };
        self.ring_below(old_area, winner.copies).unwrap_or(winner)
    }

    /// `prefer_vault_ring` for a module that already has its input vaults.
    pub(super) fn prefer_vault_ring_exported(&self, module: FactoryOut) -> FactoryOut {
        if !self.ring_applies(&module) {
            return module;
        }
        self.ring_below(area(&module.lay), module.copies).unwrap_or(module)
    }

    fn ring_applies(&self, winner: &FactoryOut) -> bool {
        let opts = &self.ctx.opts;
        let plan = &self.ctx.plan;
        self.serpulo_only
            && !self.fueled
            && self.overdrive.is_none()
            && opts.generation.is_none()
            && plan.lines.len() == 1
            && matches!(plan.lines[0].block.as_str(), "silicon-smelter" | "graphite-press")
            && winner.copies <= 64.0
    }

    /// The ring with the fewest tiles that needs fewer than `old_area` × `old_copies` and places
    /// no worse.
    fn ring_below(&self, old_area: i32, old_copies: f64) -> Option<FactoryOut> {
        let opts = &self.ctx.opts;
        let one = self.sized(1.0, 1.0, None).ok()?;
        let count = one.stages.first()?.count;
        let raw: Vec<f64> = one.raw.values().copied().collect();
        // Cheap bounds first: each copy count's template area, smallest total first.
        let mut order: Vec<(f64, f64)> = (1..=(old_copies as i32 + 6).min(64))
            .filter_map(|n| {
                let copies = f64::from(n);
                let need = if opts.input_vault {
                    0
                } else {
                    raw.iter().map(|r| (r / copies / BUS_MAX_PHASE - 1e-9).ceil() as usize).sum()
                };
                let a = crate::layout::ring_area(count / copies, opts.input_vault, need)?;
                let tiles = f64::from(a) * copies;
                (tiles < f64::from(old_area) * old_copies && placement_score(a, copies) <= placement_score(old_area, old_copies))
                    .then_some((tiles, copies))
            })
            .collect();
        order.sort_by(|a, b| a.0.total_cmp(&b.0).then(a.1.total_cmp(&b.1)));
        let mut best: Option<FactoryOut> = None;
        for (bound, copies) in order {
            if best.as_ref().is_some_and(|b| f64::from(area(&b.lay)) * b.copies <= bound) {
                break;
            }
            let Ok(fed) = self.sized(copies, 1.0, None) else {
                continue;
            };
            let Some(lay) = crate::layout::vault_ring(&fed, opts.input_vault)
                .and_then(single_inlets)
                .filter(|l| fits_schem(l) && inlets_packed(l))
            else {
                continue;
            };
            let tiles = f64::from(area(&lay)) * copies;
            let score = placement_score(area(&lay), copies);
            if tiles >= f64::from(old_area) * old_copies
                || score > placement_score(old_area, old_copies)
                || best.as_ref().is_some_and(|b| tiles >= f64::from(area(&b.lay)) * b.copies)
                || copies > 1.0 && !can_tile(&lay, copies)
            {
                continue;
            }
            best = Some(FactoryOut::new(fed, lay, copies));
        }
        best
    }
}
