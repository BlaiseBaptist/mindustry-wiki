//! The domed block without its dome: the same crafters at their own speed, one unit in about
//! five minutes.
//!
//! At this pace a copy needs little more than one full phase inlet of sand and less than one of
//! anything else, so the lines that enter separately under the dome are branches of one here. The
//! end of a line hands its item to the machines it touches and to the first bridge of the next
//! line, which passes on whatever those leave.

use super::*;

/// 0.18 units/min, what the block sustains in the game.
const MAX_RATE: f64 = 0.18 / 60.0;

/// Copies needed for `rate` units/s.
pub(crate) fn open_copies(rate: f64) -> f64 {
    (rate / MAX_RATE - 1e-9).ceil().max(1.0)
}

/// The block for one copy, or `None` for anything but a stock T5 line made from raw items and oil.
pub(crate) fn open_t5(fed: &Fed) -> Option<Lay> {
    if fed.why.is_some() || !fed.unit_fits || fed.products.len() != 1 || fed.liquids.contains_key("cryofluid") {
        return None;
    }
    let (res, product) = fed.products.first()?;
    let u = product.rate;
    let chain = fed.stages.last()?.lane.clone()?;
    if !(u > 0.0 && u <= MAX_RATE * (1.0 + 1e-9)) || !stock(fed, &chain, 1.0, true) {
        return None;
    }
    let mut pk = Pack::new(chain.clone(), product);
    for (block, at) in CRAFTERS {
        for &(x, y) in at {
            // One tile west, the smelter between the vaults takes its feed from the west one and hands
            // its silicon to the surge smelter above, so less has to cross to the east vault.
            let x = if (x, y) == (18, 3) { 17 } else { x };
            pk.machine(block, x, y);
        }
    }
    for (x, y) in [(12, 4), (20, 1)] {
        pk.put("vault", x, y, 3, 0, None, false);
    }
    for (i, x) in [2, 5, 8, 13, 20].into_iter().enumerate() {
        pk.unit(i, x, 8, R);
    }
    for (x, y) in BALANCERS {
        pk.unload(x, y, None);
    }
    for (x, y, k) in SORTED {
        pk.unload(x, y, Some(k));
    }
    pk.put("conveyor", 4, 11, 1, D, None, false);

    let total = |k: &str| (0..5).map(|i| cost(&chain, i, k)).sum::<f64>();
    let plastic = total("plastanium");
    let silicon = total("silicon") + total("surge-alloy") * 3.0;
    let cold = [3, 4].iter().map(|&i| chain[i].liquid_inputs.get("cryofluid").copied().unwrap_or(f64::NAN) / chain[i].unit_rate.unwrap_or(f64::NAN)).sum::<f64>();
    let mut titanium = total("titanium") + plastic * 2.0 + total("surge-alloy") * 2.0 + cold / 24.0;
    let mut coal = silicon + cost(&chain, 1, "graphite") * 2.0 + cost(&chain, 0, "coal");
    let mut sand = silicon * 2.0 + total("phase-fabric") * 10.0 + total("metaglass");
    let mut lead = total("surge-alloy") * 4.0 + total("metaglass") + cost(&chain, 0, "lead");
    for k in [&mut titanium, &mut coal, &mut sand, &mut lead] {
        *k *= u * SLACK;
    }

    // Titanium splits at (3, 16): north to the compressors and the mixers, south to the floor.
    pk.hops(PHASE, &[(0, 16), (3, 16)], R);
    append(&mut pk.items, "titanium".to_string(), port((0, 16), titanium, R, PHASE));
    pk.hops(PHASE, &[(3, 17), (3, 18), (10, 18)], R);
    pk.hops(PHASE, &[(11, 18), (13, 18)], R);
    pk.put("titanium-conveyor", 13, 17, 1, D, None, false);
    pk.hops(PHASE, &[(13, 19), (22, 19), (22, 18)], R);
    pk.press_oil(plastic * u, &[(0, 17), (2, 17), (6, 17), (10, 17), (14, 17)]);

    // Whatever the starter needs besides silicon comes from a neighbour that has it.
    let lead_from = pk.starter(&chain[0], lead)?;
    let inlet = |res, rate, to, way| Run { res, rate: Some(rate), from: vec![], to, way };
    let branch = |res, from: &[(i32, i32)], to, way| Run { res, rate: None, from: from.to_vec(), to, way };
    let mut runs = vec![
        inlet("coal", coal, (12, 3), R),
        branch("coal", &[(12, 2)], (19, 2), U),
        // Past the weavers the sand splits between the two vaults.
        branch("sand", &[(2, 4)], (6, 4), R),
        branch("sand", &[(6, 5)], (11, 5), R),
        branch("sand", &[(7, 4), (7, 0)], (21, 0), R),
        branch("phase-fabric", &[(3, 0), (6, 0), (9, 0), (12, 0)], (25, 7), U),
        // The way in is fixed: it leaves the corner to the lines that cross to the east.
        Run {
            res: "sand",
            rate: Some(sand.min(BUS_MAX_PHASE)),
            from: vec![(0, 4), (1, 4), (1, 3)],
            to: (2, 3),
            way: R,
        },
        inlet("thorium", total("phase-fabric") * 4.0 * u, (10, 1), U),
        Run {
            res: "lead",
            rate: lead_from.is_empty().then_some(lead),
            from: lead_from,
            to: (17, 5),
            way: U,
        },
        branch("titanium", &[(3, 15), (0, 15), (0, 5)], (17, 6), U),
        inlet("copper", total("surge-alloy") * 3.0 * u, (28, 4), U),
    ];
    if sand > BUS_MAX_PHASE + 1e-9 {
        // The rest helps the weavers, which can always use it.
        runs.push(Run {
            res: "sand",
            rate: Some(sand - BUS_MAX_PHASE),
            from: vec![(0, 2)],
            to: (1, 2),
            way: R,
        });
    }
    pk.run_all(&runs)?;

    pk.coolant(Some((10, 19)));
    pk.put("bridge-conduit", 19, 17, 1, D, None, false);
    pk.p("liquid-router", 19, 16);
    for y in [16, 15] {
        pk.put("pulse-conduit", 18, y, 1, D, None, false);
    }
    if !pk.valid || (pk.width, pk.height) != (29, 27) {
        return None;
    }
    let node = power_tree(&mut pk)?;
    let at = |t: usize| [pk.tiles[t].x, pk.tiles[t].y];
    Some(Lay {
        phase: true,
        ports: Ports {
            products: IndexMap::from([(res.clone(), pk.outlets[0].clone())]),
            node: Some(at(node)),
            powered: pk.powered.iter().map(|&t| at(t)).collect(),
            items: pk.items,
            liquids: pk.liquids,
            ..Default::default()
        },
        tiles: pk.tiles,
        width: pk.width,
        height: pk.height,
        ..Default::default()
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::pack_inlets::inlets_packed;
    use crate::types::FedProduct;

    /// A line whose first tier takes `own` per unit.
    fn fed(factory: &str, own: &[(&str, f64)], rate: f64) -> Fed {
        let map = |v: &[(&str, f64)]| v.iter().map(|&(k, n)| (k.to_string(), n)).collect::<IndexMap<_, _>>();
        let maker = |block: &str, items: &[(&str, f64)], liquids: &[(&str, f64)]| Stage {
            block: block.into(),
            item_outputs: map(items),
            liquid_outputs: map(liquids),
            ..Default::default()
        };
        let tier = |block: &str, size, seconds: f64, inputs: &[(&str, f64)], cold: f64| Stage {
            block: block.into(),
            size,
            unit: true,
            unit_rate: Some(1.0 / seconds),
            inputs: inputs.iter().map(|&(k, n)| (k.to_string(), n / seconds)).collect(),
            liquid_inputs: map(if cold > 0.0 { &[("cryofluid", 1.0)][..] } else { &[] }).into_iter().map(|(k, _)| (k, cold)).collect(),
            ..Default::default()
        };
        let lane = vec![
            tier(factory, 3, 35.0, own, 0.0),
            tier("additive-reconstructor", 3, 10.0, &[("silicon", 40.0), ("graphite", 40.0)], 0.0),
            tier("multiplicative-reconstructor", 5, 30.0, &[("silicon", 130.0), ("titanium", 80.0), ("metaglass", 40.0)], 0.0),
            tier("exponential-reconstructor", 7, 90.0, &[("silicon", 850.0), ("titanium", 750.0), ("plastanium", 650.0)], 60.0),
            tier(
                "tetrative-reconstructor",
                9,
                240.0,
                &[("silicon", 1000.0), ("plastanium", 600.0), ("surge-alloy", 500.0), ("phase-fabric", 350.0)],
                180.0,
            ),
        ];
        Fed {
            unit_fits: true,
            products: IndexMap::from([("unit".into(), FedProduct { kind: "unit".into(), rate, ..Default::default() })]),
            stages: vec![
                maker("graphite-press", &[("graphite", 2.0 / 3.0)], &[]),
                maker("kiln", &[("metaglass", 2.0)], &[]),
                maker("phase-weaver", &[("phase-fabric", 0.5)], &[]),
                maker("plastanium-compressor", &[("plastanium", 1.0)], &[]),
                maker("silicon-smelter", &[("silicon", 1.5)], &[]),
                maker("surge-smelter", &[("surge-alloy", 0.8)], &[]),
                maker("cryofluid-mixer", &[], &[("cryofluid", 12.0)]),
                maker("water-extractor", &[], &[("water", 6.6)]),
                Stage { lane: Some(lane), ..Default::default() },
            ],
            ..Default::default()
        }
    }

    #[test]
    fn every_item_enters_once_and_covers_the_unit() {
        for (factory, own) in [
            ("ground-factory", &[("silicon", 10.0), ("lead", 10.0)][..]),
            ("ground-factory", &[("silicon", 30.0), ("lead", 20.0), ("titanium", 20.0)]),
            ("ground-factory", &[("silicon", 8.0), ("coal", 10.0)]),
            ("air-factory", &[("silicon", 15.0)]),
            ("naval-factory", &[("silicon", 20.0), ("metaglass", 35.0)]),
            ("naval-factory", &[("silicon", 15.0), ("titanium", 20.0)]),
        ] {
            for rate in [MAX_RATE, MAX_RATE * 0.7] {
                let lay = open_t5(&fed(factory, own, rate)).unwrap_or_else(|| panic!("{factory} {own:?} at {rate}"));
                assert!(inlets_packed(&lay), "{factory} {own:?}");
                let own = |k: &str| own.iter().find(|i| i.0 == k).map_or(0.0, |i| i.1);
                let silicon = 40.0 + 130.0 + 850.0 + 1000.0 + 1500.0 + own("silicon");
                let glass = 40.0 + own("metaglass");
                for (k, need, most) in [
                    ("sand", silicon * 2.0 + 3500.0 + glass, 2),
                    ("coal", silicon + 80.0 + own("coal"), 1),
                    ("titanium", 80.0 + 750.0 + 2500.0 + 1000.0 + 48600.0 / 24.0 + own("titanium"), 1),
                    ("lead", 2000.0 + glass + own("lead"), 1),
                    ("copper", 1500.0, 1),
                    ("thorium", 1400.0, 1),
                ] {
                    let ports = &lay.ports.items[k];
                    let feed = ports.iter().map(|p| p.rate).sum::<f64>() / rate;
                    assert!(ports.len() <= most, "{k}: {} inlets", ports.len());
                    assert!(feed >= need - 1e-6 && feed < need * 1.06, "{k}: {feed} of {need}");
                }
            }
        }
        assert!(open_t5(&fed("air-factory", &[("silicon", 15.0)], MAX_RATE * 1.01)).is_none());
    }
}
