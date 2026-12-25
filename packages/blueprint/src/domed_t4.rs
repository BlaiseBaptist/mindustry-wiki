//! Prefers the purpose-built domed four-tier module over the generic bus.

use super::{area, minimize_phases, score, tile_copies, verified_version, Core, FactoryOut, TileCopiesOpts, BUS_MAX};
use crate::unit_tree::{domed_t4_pack, MODULE_RATE};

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
    let ([lane], Some(dome)) = (plan.unit_lanes.as_slice(), &core.overdrive) else {
        return winner;
    };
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
    let least = (target / MODULE_RATE - 1e-9).ceil().max(1.0);
    let tiled = winner.copies > 1.0 && (winner.tile_fallback.is_some() || can_tile(&winner));
    let mut best = winner;
    for copies in [least, least + 1.0] {
        let Ok(fed) = core.sized(copies, 1.0, None) else { continue };
        let Some(lay) = domed_t4_pack(&fed, dome) else { continue };
        let module = FactoryOut::new(fed, lay, copies);
        if f64::from(area(&module.lay)) * copies < f64::from(area(&best.lay)) * best.copies
            && score(&module) <= score(&best)
            && (!tiled || copies == 1.0 || can_tile(&module))
        {
            best = module;
        }
    }
    best
}

#[cfg(test)]
mod probe {
    use super::*;
    use crate::factory::{FactoryCtx, FactoryOpts};
    use crate::types::Plan;
    use std::rc::Rc;
    #[test]
    #[ignore]
    fn draw() {
        for file in std::env::var("PLANS").unwrap().split(',') {
            let v: Vec<serde_json::Value> =
                serde_json::from_str(&std::fs::read_to_string(format!("../../build/plans/{file}.json")).unwrap()).unwrap();
            let plan: Plan = serde_json::from_value(v[0].clone()).unwrap();
            let opts: FactoryOpts = serde_json::from_value(v[1].clone()).unwrap();
            let core = Core::new(Rc::new(FactoryCtx { plan, opts }));
            let t = core.ctx.plan.targets.values().next().copied().unwrap();
            let copies = (t / MODULE_RATE - 1e-9).ceil();
            let fed = core.sized(copies, 1.0, None).unwrap();
            let Some(lay) = domed_t4_pack(&fed, core.overdrive.as_ref().unwrap()) else {
                println!("{file}: none");
                continue;
            };
            let m = FactoryOut::new(fed, lay, copies);
            let lay = &m.lay;
            let mut g = vec![vec!['.'; lay.width as usize]; lay.height as usize];
            for t in &lay.tiles {
                let c = match t.block.as_str() {
                    "silicon-smelter" => 's', "plastanium-compressor" => 'c', "cryofluid-mixer" => 'm',
                    "water-extractor" => 'w', "vault" => 'V', "container" => 'C', "unloader" => 'u', "liquid-router" => 'o',
                    "power-node" => '+', "phase-conveyor" => 'P', "bridge-conveyor" => 'B', "phase-conduit" => 'Q',
                    "bridge-conduit" => 'q', "kiln" => 'k', "graphite-press" => 'g', "overdrive-dome" => 'D',
                    "pulse-conduit" => '=', b if b.contains("conveyor") => '>', "exponential-reconstructor" => '4',
                    "multiplicative-reconstructor" => '3', "additive-reconstructor" => '2', _ => '1',
                };
                let a = (t.size - 1) / 2;
                for i in 0..t.size { for j in 0..t.size { g[(t.y - a + j) as usize][(t.x - a + i) as usize] = c; } }
            }
            println!("{file}: {copies}x {}x{} = {} tile={}", lay.width, lay.height, area(lay), copies == 1.0 || can_tile(&m));
            for row in g.iter().rev() { println!("  {}", row.iter().collect::<String>()); }
        }
    }
}
