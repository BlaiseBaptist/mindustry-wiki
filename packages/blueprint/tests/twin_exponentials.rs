use blueprint::{unit_tree::unit_tree_pack, Fed, FedProduct, Stage};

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
fn nominal_scepter_shares_the_starter_without_importing_intermediates() {
    let lay = unit_tree_pack(&scepter()).expect("combined T4");
    assert!(lay.width * lay.height <= 900);
    let count = |name: &str| lay.tiles.iter().filter(|t| t.block == name).count();
    for name in [
        "ground-factory",
        "additive-reconstructor",
        "multiplicative-reconstructor",
        "payload-router",
    ] {
        assert_eq!(count(name), 1);
    }
    assert_eq!(count("exponential-reconstructor"), 2);
    assert_eq!(count("cryofluid-mixer"), 6);
    assert_eq!(count("water-extractor"), 12);
    let exits = lay.ports.products["scepter"].outlets_or_self();
    assert_eq!(exits.len(), 2);
    for (exit, side, edge) in [(exits[0], "west", 0), (exits[1], "east", lay.width - 1)] {
        assert_eq!(exit.side, side);
        assert_eq!(exit.mark[0], edge);
        assert_eq!(exit.rate, 1.0 / 180.0);
    }
    // Per unit: 1030 silicon, 40 graphite, 40 glass, 650 plastic and
    // 5400 cryofluid. Add the starter's lead and the reconstructors' titanium.
    assert_eq!(lay.ports.items.len(), 4);
    for (item, cost) in [("coal", 1110.0), ("sand", 2100.0), ("lead", 50.0), ("titanium", 2355.0)] {
        let rate: f64 = lay.ports.items[item].iter().map(|p| p.rate).sum();
        assert!((rate * 90.0 - cost).abs() < 1e-8, "{item}: {rate}");
    }
    assert_eq!(lay.ports.liquids.len(), 1);
    let oil: f64 = lay.ports.liquids["oil"].iter().map(|p| p.rate).sum();
    assert!((oil * 90.0 - 9750.0).abs() < 1e-8);
    for port in lay.ports.items.values().flatten() {
        let [x, y] = port.at;
        assert!(y == 0 || x == 0 || x == lay.width - 1);
        // A raw bridge here can also pick up the adjacent compressor's output.
        assert!(!matches!(y, 6 | 9));
    }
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
