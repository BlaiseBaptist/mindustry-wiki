use blueprint::{inlets_packed, unit_tree::{t4_pack, unit_tree_pack}, Fed, FedProduct, Stage};

fn scepter() -> Fed {
    let tier = |block: &str, size, seconds: f64, costs: &[(&str, f64)]| Stage {
        block: block.into(),
        size,
        unit: true,
        unit_rate: Some(1.0 / seconds),
        inputs: costs.iter().map(|&(k, v)| (k.to_string(), v / seconds)).collect(),
        ..Default::default()
    };
    let mut base = tier("ground-factory", 3, 15.0, &[("silicon", 10.0), ("lead", 10.0)]);
    base.unit_config = Some("dagger".into());
    let mut last = tier(
        "exponential-reconstructor",
        7,
        90.0,
        &[("silicon", 850.0), ("titanium", 750.0), ("plastanium", 650.0)],
    );
    last.lane = Some(vec![
        base,
        tier(
            "additive-reconstructor",
            3,
            10.0,
            &[("silicon", 40.0), ("graphite", 40.0)],
        ),
        tier(
            "multiplicative-reconstructor",
            5,
            30.0,
            &[("silicon", 130.0), ("titanium", 80.0), ("metaglass", 40.0)],
        ),
        last.clone(),
    ]);
    let mut fed = Fed::default();
    for block in [
        "silicon-smelter",
        "graphite-press",
        "kiln",
        "plastanium-compressor",
        "water-extractor",
        "cryofluid-mixer",
    ] {
        fed.stages.push(Stage {
            block: block.into(),
            ..Default::default()
        });
    }
    fed.stages.push(last);
    fed.products.insert(
        "scepter".into(),
        FedProduct {
            kind: "unit".into(),
            rate: 1.0 / 90.0,
            ..Default::default()
        },
    );
    fed
}

#[test]
fn nominal_scepter_brings_each_raw_item_in_once() {
    // One exponential reconstructor works at 0.63 units/min here; the nominal rate takes two copies.
    assert!(t4_pack(&scepter(), None).is_none());
    let mut fed = scepter();
    fed.products["scepter"].rate = 1.0 / 180.0;
    let lay = t4_pack(&fed, None).expect("T4 module");
    assert_eq!([lay.width, lay.height], [18, 19]);
    let count = |name: &str| lay.tiles.iter().filter(|t| t.block == name).count();
    for name in [
        "ground-factory",
        "additive-reconstructor",
        "multiplicative-reconstructor",
        "exponential-reconstructor",
        "graphite-press",
        "kiln",
    ] {
        assert_eq!(count(name), 1, "{name}");
    }
    let exits = lay.ports.products["scepter"].outlets_or_self();
    assert_eq!(exits.len(), 1);
    assert_eq!((exits[0].side.as_str(), exits[0].mark[0]), ("east", lay.width - 1));
    assert_eq!(exits[0].rate, 1.0 / 180.0);

    // Whoever builds this connects every inlet by hand.
    assert!(inlets_packed(&lay));
    assert_eq!(lay.ports.items.len(), 4);
    // Per unit: 1030 silicon and 40 graphite. Their coal meters the output, so it is exact.
    // Sand and titanium have 8% to fill the buffers. The mixers' titanium allows for
    // 20% more cryofluid than the average. The dagger's lead comes on top of the most a
    // kiln can take, 2/s, or the kiln would starve the ground factory.
    for (item, cost) in [
        ("coal", 1110.0),
        ("sand", 2.0 * 1030.0 * 1.08 + 40.0 * 1.08),
        ("lead", 10.0 + 2.0 * 180.0),
        ("titanium", (750.0 + 80.0 + 1300.0) * 1.08 + 225.0 * 1.2),
    ] {
        let ports = &lay.ports.items[item];
        assert_eq!(ports.len(), 1, "{item}");
        let [x, y] = ports[0].at;
        assert!(x == 0 || y == 0 || x == lay.width - 1 || y == lay.height - 1, "{item}");
        let per_unit = ports[0].rate * 180.0;
        assert!((per_unit - cost).abs() < 1e-6, "{item}: {per_unit}");
    }
    assert_eq!(lay.ports.liquids.len(), 1);
    let oil: f64 = lay.ports.liquids["oil"].iter().map(|p| p.rate).sum();
    assert!(oil * 180.0 >= 9750.0 - 1e-6);
}

#[test]
fn other_rates_and_imported_coolant_keep_their_fallbacks() {
    let mut fed = scepter();
    fed.products["scepter"].rate = 1.0 / 60.0;
    assert!(unit_tree_pack(&fed).is_none());
    let mut fed = scepter();
    fed.stages
        .retain(|s| !matches!(s.block.as_str(), "water-extractor" | "cryofluid-mixer"));
    fed.liquids.insert("cryofluid".into(), 60.0);
    assert!(unit_tree_pack(&fed).is_none());
}
