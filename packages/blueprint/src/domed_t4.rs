//! Folded, independently fed banks for externally fueled Serpulo T4 chains.
//! The shared bus can saturate before the exponential reconstructor does:
//! a single chain at 1.5 units/min needs nearly 60 titanium/s, before dome fuel.

use super::{
    area, fits_schem, inlets_packed, layout, minimize_phases, product, score, tile_copies, verified_version,
    Core, FactoryOut, Lay, Profile, TileCopiesOpts, BUS_MAX,
};

pub(super) fn prefer_banked(core: &Core, winner: FactoryOut) -> FactoryOut {
    let plan = &core.ctx.plan;
    let opts = &core.ctx.opts;
    let [lane] = plan.unit_lanes.as_slice() else { return winner };
    let Some(dome) = &core.overdrive else { return winner };
    if dome.block != "overdrive-dome"
        || core.erekir
        || core.fueled
        || core.no_excess
        || opts.input_vault
        || opts.generation.is_some()
        || !opts.game_version.as_deref().is_some_and(verified_version)
        || !plan.credits.is_empty()
        || !plan.tail.is_empty()
        || plan.targets.len() != 1
        || lane.chain.len() != 4
        || lane.chain.iter().any(|s| s.needs_erekir)
        || lane.chain.last().is_none_or(|s| s.block != "exponential-reconstructor")
        || winner.copies > 18.0
    {
        return winner;
    }
    let mut stock: Vec<_> = plan.lines.iter().map(|s| s.block.as_str()).collect();
    stock.sort_unstable();
    if stock != ["cryofluid-mixer", "graphite-press", "kiln", "plastanium-compressor", "silicon-smelter", "water-extractor"]
        || winner.fed.liquids.len() != 1
        || !winner.fed.liquids.contains_key("oil")
    {
        return winner;
    }

    let can_tile = |candidate: &FactoryOut| {
        if candidate.copies == 1.0 {
            return true;
        }
        let mut lay = candidate.lay.clone();
        minimize_phases(&mut lay, BUS_MAX / candidate.copies);
        tile_copies(&lay, candidate.copies, &TileCopiesOpts::default()).is_some()
    };
    let needs_tile = winner.tile_fallback.is_some() || can_tile(&winner);

    let mut best = winner;
    let min = (plan.targets[&lane.res] / lane.chain.last().unwrap().unit_rate.unwrap_or(f64::NAN) - 1e-9).ceil() as i32;
    for n in min.max(1)..=(min.max(1) + 1).min(best.copies as i32) {
        let copies = f64::from(n);
        let Ok(fed) = core.sized(copies, 1.0, None) else { continue };
        if fed.why.is_some()
            || !core.can_fold(&fed)
            || product(&fed, &lane.res, "atLeast").map_or(true, |p| p.at_least)
        {
            continue;
        }
        let p = Profile::fold;
        let profiles = [
            p(27).banked().bay().split(),
            p(27).banked().split(),
            p(29).banked().bay().split(),
            p(20).banked().turn().split(),
            p(32).banked().turn().bay().split(),

            p(24).banked().turn().order(1).across(),
            p(25).banked().turn().across(),
            p(28).banked().turn().order(1).across(),
            p(28).banked().bay(),

        ];
        let mut lay: Option<Lay> = None;
        for profile in profiles {
            let mut args = core.layout_args(&fed);
            profile.shared_fuel().apply(&mut args);
            args.overdrive = Some(dome.clone());
            let Ok(Some(candidate)) = layout(&fed.stages, &args) else { continue };
            if fits_schem(&candidate)
                && candidate.ports.overdrive.as_ref().is_some_and(|od| od.at.len() == 1)
                && inlets_packed(&candidate)
                && lay.as_ref().is_none_or(|old| area(&candidate) < area(old))
            {
                lay = Some(candidate);
            }
        }
        if let Some(lay) = lay {
            let candidate = FactoryOut::with_phase(fed, lay, true, copies);
            if area(&candidate.lay) as f64 * copies < area(&best.lay) as f64 * best.copies
                && score(&candidate) <= score(&best)
                && (!needs_tile || can_tile(&candidate))
            {
                best = candidate;
            }
        }
    }
    best
}
