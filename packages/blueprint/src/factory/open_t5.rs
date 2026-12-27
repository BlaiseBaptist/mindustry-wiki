//! Prefers the purpose-built T5 line without a dome over the general search's layout.

use super::{
    area, fits_schem, minimize_phases, score, single_inlets, tile_copies, verified_version, Core, FactoryOut,
    TileCopiesOpts, TileFallback, TiledLay, BUS_MAX,
};
use crate::unit_tree::{open_copies, open_t5};

fn can_tile(o: &FactoryOut) -> bool {
    let mut lay = o.lay.clone();
    minimize_phases(&mut lay, BUS_MAX / o.copies);
    tile_copies(&lay, o.copies, &TileCopiesOpts::default()).is_some()
}

/// The module in place of `winner` where it needs fewer tiles and places no worse.
pub(super) fn prefer_open(core: &Core, winner: FactoryOut) -> FactoryOut {
    let (plan, opts) = (&core.ctx.plan, &core.ctx.opts);
    let [unit] = plan.unit_lanes.as_slice() else {
        return winner;
    };
    if core.erekir
        || core.fueled
        || core.no_excess
        || core.overdrive.is_some()
        || !core.combine
        || !core.serpulo_only
        || opts.input_vault
        || opts.generation.is_some()
        || !opts.game_version.as_deref().is_some_and(verified_version)
        || !plan.credits.is_empty()
        || !plan.tail.is_empty()
        || plan.targets.len() != 1
        || unit.chain.len() != 5
    {
        return winner;
    }
    let Some(&target) = plan.targets.get(&unit.res) else {
        return winner;
    };
    let copies = open_copies(target);
    let Some(mut module) = core
        .sized(copies, 1.0, None)
        .ok()
        .and_then(|fed| open_t5(&fed).and_then(single_inlets).filter(fits_schem).map(|lay| FactoryOut::new(fed, lay, copies)))
        .filter(|m| f64::from(area(&m.lay)) * copies < f64::from(area(&winner.lay)) * winner.copies && score(m) <= score(&winner))
    else {
        return winner;
    };
    // Keep the older combined export if these copies cannot be joined.
    if copies > 1.0 && !can_tile(&module) {
        module.tile_fallback = if winner.copies > 1.0 && can_tile(&winner) {
            let mut lay = winner.lay;
            minimize_phases(&mut lay, BUS_MAX / winner.copies);
            Some(TileFallback::Ready(TiledLay { lay, copies: winner.copies }))
        } else {
            winner.tile_fallback
        };
        module.horizon_tile = winner.horizon_tile;
    }
    module
}
