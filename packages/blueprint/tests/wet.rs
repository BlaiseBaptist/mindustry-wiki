//! Exercise the factory search, including the competing neural hub and copy scores.
use blueprint::{factory, plan, FactoryOpts, FactoryOut, Lay, Stage};

fn machine(block: &str, out: &str, count: f64) -> Stage {
    Stage {
        key: block.into(),
        block: block.into(),
        out: out.into(),
        count,
        size: if block == "multi-press" { 3 } else { 2 },
        power: true,
        boost: 1.0,
        craft_seconds: 1.0,
        liquid_capacity: 60.0,
        ..Default::default()
    }
}

fn search(stages: &[Stage], rate: f64) -> FactoryOut {
    let product = &stages.last().unwrap().out;
    let primary = stages.iter().map(|s| (s.out.clone(), s.key.clone())).collect();
    let p = plan(stages, &[(product.clone(), rate)].into(), &primary, &Default::default()).unwrap();
    let f = factory(
        &p,
        &FactoryOpts {
            combine: true,
            ..Default::default()
        },
    )
    .unwrap()
    .unwrap();
    assert_eq!(f.lay.ports.products[product].rate * f.copies, rate);
    assert!(f.lay.ports.node.is_some());
    f
}

fn build(stages: &[Stage], rate: f64) -> Lay {
    let f = search(stages, rate);
    assert_eq!(f.copies, 1.0);
    f.lay
}

fn mixer(n: f64) -> Stage {
    let mut s = machine("cryofluid-mixer", "cryofluid", n);
    s.inputs.insert("titanium".into(), 0.5);
    s.liquid_inputs.insert("water".into(), 12.);
    s.liquid_outputs.insert("cryofluid".into(), 12.);
    s
}

#[test]
fn mixers_share_water_without_losing_the_odd_last_machine() {
    for n in [9, 10, 20] {
        let rate = 12.0 * n as f64;
        let lay = build(&[mixer(n as f64)], rate);
        assert!(lay.width * lay.height <= 15 * n + 5);
        assert_eq!(lay.ports.liquids["water"].iter().map(|f| f.rate).sum::<f64>(), rate);
        assert_eq!(lay.ports.items["titanium"].iter().map(|f| f.rate).sum::<f64>(), n as f64 / 2.);
        assert_eq!(
            lay.tiles.iter().filter(|t| t.block == "cryofluid-mixer").count(),
            n as usize
        );
    }
}

#[test]
fn extractors_feed_both_sides_without_importing_water() {
    let mut pump = machine("water-extractor", "water", 12. / 6.6);
    pump.liquid_outputs.insert("water".into(), 6.6);
    let lay = build(&[pump, mixer(1.)], 12.);
    assert!(lay.width * lay.height <= 18);
    assert!(lay.ports.liquids.is_empty());
    assert_eq!(lay.ports.powered.len(), 3);
}

#[test]
fn paired_presses_keep_both_feeds_and_collect_from_both_machines() {
    for (block, item, liquid, out, input, flow, rate, area) in [
        (
            "plastanium-compressor",
            "titanium",
            "oil",
            "plastanium",
            2.,
            15.,
            1.,
            15,
        ),
        ("multi-press", "coal", "water", "graphite", 6., 6., 4., 28),
    ] {
        let mut s = machine(block, out, 2.);
        s.inputs.insert(item.into(), input);
        s.liquid_inputs.insert(liquid.into(), flow);
        s.item_outputs.insert(out.into(), rate);
        let lay = build(&[s], 2. * rate);
        assert!(lay.width * lay.height <= area);
        assert_eq!(lay.ports.items[item][0].rate, 2. * input);
        assert_eq!(lay.ports.liquids[liquid][0].rate, 2. * flow);
        assert_eq!(
            lay.tiles
                .iter()
                .filter(|t| t.block == "bridge-conveyor" && t.point().is_some())
                .count(),
            2
        );
    }
}

#[test]
fn three_presses_cannot_fall_back_to_a_dry_hub() {
    let mut press = machine("multi-press", "graphite", 3.);
    press.inputs.insert("coal".into(), 6.);
    press.liquid_inputs.insert("water".into(), 6.);
    press.item_outputs.insert("graphite".into(), 4.);
    let f = search(&[press], 12.);
    assert_eq!(f.lay.ports.liquids["water"][0].rate * f.copies, 18.);
    assert_eq!(f.lay.ports.items["coal"][0].rate * f.copies, 18.);
}

#[test]
fn spore_oil_does_not_require_imported_oil() {
    let mut press = machine("spore-press", "oil", 15. / 18.);
    press.inputs.insert("spore-pod".into(), 3.);
    press.liquid_outputs.insert("oil".into(), 18.);
    let mut comp = machine("plastanium-compressor", "plastanium", 1.);
    comp.inputs.insert("titanium".into(), 2.);
    comp.liquid_inputs.insert("oil".into(), 15.);
    comp.item_outputs.insert("plastanium".into(), 1.);
    let lay = build(&[press.clone(), comp.clone()], 1.);
    assert!(lay.width * lay.height <= 12);
    assert_eq!(lay.ports.items["spore-pod"][0].rate, 2.5);
    assert!(lay.ports.liquids.is_empty());

    let mut grow = machine("cultivator", "spore-pod", 2.5 / 0.6);
    grow.liquid_inputs.insert("water".into(), 18.);
    grow.item_outputs.insert("spore-pod".into(), 0.6);
    let lay = build(&[grow, press, comp], 1.);
    assert!(lay.width * lay.height <= 56);
    assert_eq!(lay.ports.items.len(), 1);
    assert_eq!(lay.ports.liquids["water"][0].rate, 75.);
}
