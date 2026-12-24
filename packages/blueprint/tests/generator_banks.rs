use blueprint::{factory, plan, FactoryOpts, FactoryOut, Generation, Stage};
use indexmap::indexmap;

fn plant(block: &str, target: f64, pump: bool) -> FactoryOut {
    let (size, power, fuel, burn, coolant) = match block {
        "steam-generator" => (2, 330., "coal", 2. / 3., Some("water")),
        "differential-generator" => (3, 1080., "pyratite", 3. / 11., Some("cryofluid")),
        "combustion-generator" => (1, 60., "coal", 0.5, None),
        _ => unreachable!(),
    };
    let mut stages = vec![Stage {
        key: block.into(),
        block: block.into(),
        out: "power".into(),
        size,
        generation: Some(power),
        power: true,
        boost: 1.,
        inputs: indexmap! { fuel.into() => burn },
        liquid_inputs: coolant.into_iter().map(|k| (k.into(), 6.)).collect(),
        ..Default::default()
    }];
    let mut primary = indexmap! {};
    if pump {
        primary.insert("water".into(), "water-extractor".into());
        stages.push(Stage {
            key: "water-extractor".into(),
            block: "water-extractor".into(),
            out: "water".into(),
            size: 2,
            power: true,
            boost: 1.,
            liquid_outputs: indexmap! {"water".into() => 6.6},
            ..Default::default()
        });
    }
    let plan = plan(&stages, &Default::default(), &primary, &Default::default()).unwrap();
    let opts = FactoryOpts {
        combine: true,
        generation: Some(Generation {
            target,
            net: pump,
            draw: indexmap! { "water-extractor".into() => 90., "phase-conveyor".into() => 18. },
        }),
        ..Default::default()
    };
    factory(&plan, &opts).unwrap().unwrap()
}

#[test]
fn combustion_uses_one_lane_and_one_placement() {
    let f = plant("combustion-generator", 1200., false);
    assert_eq!(f.copies, 1.);
    assert!(f.lay.width * f.lay.height <= 45);
    assert_eq!(f.lay.ports.powered.len(), 20);
    assert_eq!(f.lay.ports.items["coal"].len(), 1);
    assert_eq!(f.lay.ports.items["coal"][0].rate, 10.);
    assert!(f.lay.ports.excess.is_none());
}

#[test]
fn supplied_banks_keep_one_full_rate_coolant_inlet() {
    for (block, target, fuel, burn, liquid, area) in [
        ("steam-generator", 2640., "coal", 16. / 3., "water", 70),
        ("differential-generator", 8640., "pyratite", 24. / 11., "cryofluid", 126),
    ] {
        let f = plant(block, target, false);
        assert_eq!(f.copies, 1.);
        assert!(f.lay.width * f.lay.height <= area);
        let ports = &f.lay.ports;
        assert_eq!(ports.powered.len(), 8);
        assert_eq!(ports.items[fuel].len(), 1);
        assert!((ports.items[fuel][0].rate - burn).abs() < 1e-9);
        assert_eq!(ports.liquids[liquid].len(), 1);
        assert_eq!(ports.liquids[liquid][0].rate, 48.);
        assert!(ports.node.is_some());
    }
}

#[test]
fn net_steam_sizes_pumps_and_fuel_after_rounding() {
    let f = plant("steam-generator", 1900., true);
    assert_eq!(f.copies, 1.);
    assert!(f.lay.width * f.lay.height <= 81);
    for block in ["steam-generator", "water-extractor"] {
        assert_eq!(f.lay.tiles.iter().filter(|t| t.block == block).count(), 8);
    }
    assert!(f.lay.ports.liquids.is_empty());
    assert_eq!(f.lay.ports.powered.len(), 16);
    assert!((f.lay.ports.items["coal"][0].rate - 16. / 3.).abs() < 1e-9);
}

#[test]
fn small_differential_plants_keep_the_direct_footprint() {
    let f = plant("differential-generator", 5400., false);
    assert!(f64::from(f.lay.width * f.lay.height) * f.copies <= 60.);
    assert_eq!(f.lay.ports.liquids["cryofluid"][0].rate * f.copies, 30.);
}

#[test]
fn large_combustion_requests_never_overload_the_fuel_lane() {
    let f = plant("combustion-generator", 2400., false);
    assert_eq!(f.copies, 2.);
    assert_eq!(f.lay.ports.items["coal"][0].rate, 10.);
    assert_eq!(f.lay.ports.powered.len(), 20);
}
