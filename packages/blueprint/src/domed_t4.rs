//! Prefers the purpose-built four-tier module, with or without a dome, over the generic bus.

use super::{area, minimize_phases, score, single_inlets, tile_copies, verified_version, Core, FactoryOut, TileCopiesOpts, TileFallback, TiledLay, BUS_MAX};
use crate::unit_tree::{t4_pack, MODULE_RATE, PLAIN_RATE};

/// Exactly what the module makes for itself.
const STOCK: [&str; 6] = [
    "cryofluid-mixer",
    "graphite-press",
    "kiln",
    "plastanium-compressor",
    "silicon-smelter",
    "water-extractor",
];

fn can_tile(o: &FactoryOut) -> bool {
    let mut lay = o.lay.clone();
    minimize_phases(&mut lay, BUS_MAX / o.copies);
    tile_copies(&lay, o.copies, &TileCopiesOpts::default()).is_some()
}

pub(super) fn prefer_module(core: &Core, winner: FactoryOut) -> FactoryOut {
    let plan = &core.ctx.plan;
    let opts = &core.ctx.opts;
    let [lane] = plan.unit_lanes.as_slice() else {
        return winner;
    };
    let dome = core.overdrive.as_ref();
    let mut stock: Vec<_> = plan.lines.iter().map(|s| s.block.as_str()).collect();
    stock.sort_unstable();
    if core.erekir
        || core.fueled
        || core.no_excess
        || !core.serpulo_only
        || opts.input_vault
        || opts.generation.is_some()
        || !opts.game_version.as_deref().is_some_and(verified_version)
        || !plan.credits.is_empty()
        || !plan.tail.is_empty()
        || plan.targets.len() != 1
        || lane.chain.len() != 4
        || stock != STOCK
    {
        return winner;
    }
    let Some(target) = plan.targets.get(&lane.res) else {
        return winner;
    };
    let least = (target / if dome.is_some() { MODULE_RATE } else { PLAIN_RATE } - 1e-9).ceil().max(1.0);
    let mut best: Option<FactoryOut> = None;
    for copies in [least, least + 1.0] {
        let Ok(fed) = core.sized(copies, 1.0, None) else { continue };
        let Some(lay) = t4_pack(&fed, dome).and_then(single_inlets) else { continue };
        let module = FactoryOut::new(fed, lay, copies);
        let old = best.as_ref().unwrap_or(&winner);
        if f64::from(area(&module.lay)) * copies < f64::from(area(&old.lay)) * old.copies && score(&module) <= score(old)
        {
            best = Some(module);
        }
    }
    let Some(mut module) = best else { return winner };
    // Tiling must merge each item's inlets into full feeds. The module's
    // separate ones may not merge; keep the older combined export then.
    if module.copies > 1.0 && !can_tile(&module) {
        module.tile_fallback = if winner.copies > 1.0 && can_tile(&winner) {
            let mut lay = winner.lay;
            minimize_phases(&mut lay, BUS_MAX / winner.copies);
            Some(TileFallback::Ready(TiledLay {
                lay,
                copies: winner.copies,
            }))
        } else {
            winner.tile_fallback
        };
    }
    module
}
