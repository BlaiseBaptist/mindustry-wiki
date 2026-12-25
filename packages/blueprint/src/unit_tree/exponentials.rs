//! Serpulo T4 units: one T1–T3 chain in the middle feeds one or two T4s that exit at the top.
//!
//! ```text
//! top     T4s on both sides of a payload router; mixers and extractors outside them
//! middle  T1 → T2 → T3 → payload conveyor, with the presses and the kiln in face contact
//! sides   two rows of plastanium compressors around one oil line
//! y0–3    silicon smelters, each with its own inlets, and a collector per side
//! ```
//!
//! The T4s double as the item store. Unloaders pass their silicon and titanium to the mixers
//! and the T3, and from the T3 on to the lower tiers. The raw feeds arrive at the exact rate
//! of the product, which meters the output.
use super::*;

const STOCK: &str = "cryofluid-mixer,graphite-press,kiln,plastanium-compressor,silicon-smelter,water-extractor";
/// Units per second that each width sustains: 31 tiles house 15 smelters and 14
/// compressors, 29 tiles 14 and 14, and 27 tiles 12 and 12.
const MAX_RATE: f64 = 1.25 / 60.0;
const MIDDLE_RATE: f64 = 1.2 / 60.0;
const NARROW_RATE: f64 = 1.0 / 60.0;
/// The narrow layout without its right half.
const SINGLE_RATE: f64 = 0.5 / 60.0;

pub(crate) fn supported(res: &str) -> bool {
    matches!(res, "scepter" | "quad" | "vela" | "sei" | "antumbra" | "arkyid" | "aegires")
}

pub(crate) fn pack(fed: &Fed) -> Option<Lay> {
    if fed.why.truthy() || fed.products.len() != 1 {
        return None;
    }
    let (res, product) = fed.products.first()?;
    let (last, ingredients) = fed.stages.split_last()?;
    let chain = last.lane.as_ref()?;
    let mut stock: Vec<_> = ingredients.iter().map(|s| s.block.as_str()).collect();
    stock.sort_unstable();
    if !supported(res)
        || product.kind != "unit"
        || product.rate > MAX_RATE + 1e-9
        || !chain.iter().map(|s| s.size).eq([3, 3, 5, 7])
        || !chain.iter().skip(1).map(|s| s.block.as_str()).eq([
            "additive-reconstructor",
            "multiplicative-reconstructor",
            "exponential-reconstructor",
        ])
        || chain.iter().any(|s| s.needs_erekir)
        || stock.join(",") != STOCK
        || fed.liquids.len() != 1
        || !fed.liquids.contains_key("oil")
    {
        return None;
    }
    let rate = product.rate;
    // Items per second across the chain, by tier.
    let need = |tier: usize, item: &str| {
        let s = &chain[tier];
        s.inputs.get(item).copied().unwrap_or(0.0) / s.unit_rate.unwrap_or(f64::NAN) * rate
    };
    let total = |item: &str| (0..4).map(|i| need(i, item)).sum::<f64>();

    let mut pk = Pack {
        chain: chain.clone(),
        product_rate: rate,
        product_kind: product.kind.clone(),
        product_at_least: product.at_least,
        product_naval: product.naval,
        tiles: vec![],
        occ: HashSet::new(),
        powered: vec![],
        outlets: vec![],
        items: IndexMap::new(),
        liquids: IndexMap::new(),
        width: 0,
        height: 0,
        valid: true,
        jobs: vec![],
        to_starters: false,
        trunk_y: 0,
        no_right_edge: false,
        rush: vec![],
        stuck: None,
        edge_reach: false,
    };

    // Narrower layouts drop outer smelters and compressors, so the middle and
    // everything above moves in by `s`. The narrowest one also needs fewer
    // extractors, which leaves room to lower the whole payload chain by `d`.
    let s = match rate {
        r if r <= NARROW_RATE + 1e-9 => 2,
        r if r <= MIDDLE_RATE + 1e-9 => 1,
        _ => 0,
    };
    let d = s / 2;
    let exits = if rate <= SINGLE_RATE + 1e-9 { 1 } else { 2 };
    let width = if exits == 1 { 18 } else { 31 - 2 * s };
    let smelters = 7 - d;

    // The T1 enters the T2 from the side, which leaves one cell at each inner
    // corner of the T3 that touches two tiers.
    pk.unit(0, 17 - s, 7 - d, L);
    pk.unit(1, 14 - s, 7 - d, U);
    pk.unit(2, 13 - s, 10 - d, U);
    pk.put("payload-conveyor", 14 - s, 15 - d, 3, U, None, false);
    pk.put("payload-router", 14 - s, 18 - d, 3, 0, None, false);
    pk.unload(13 - s, 9 - d, Some("silicon"));
    pk.unload(18 - s, 10 - d, None);

    // Graphite goes straight into the T2, metaglass straight into the T3.
    let coal = total("graphite") * 2.0;
    pk.machine("graphite-press", 13 - s, 5 - d);
    if exits == 2 {
        pk.machine("graphite-press", 16 - s, 5 - d);
        pk.unload(15 - s, 6 - d, Some("coal"));
    }
    // Crawler coal ends beside the right press, which takes what it can.
    // Send that press's share the same way so the T1 never runs short.
    let shared = if d == 0 && need(0, "coal") > 0.0 { coal / 2.0 } else { 0.0 };
    if s == 1 {
        // The smelter rows leave only the column between the presses.
        armored_inlet(&mut pk, "coal", coal - shared, 14, 0);
        for (x, y, dir) in [(14, 1, U), (14, 2, U), (14, 3, U), (14, 4, R), (15, 4, U)] {
            pk.put("armored-conveyor", x, y, 1, dir, None, false);
        }
    } else if exits == 1 {
        armored_inlet(&mut pk, "coal", coal, 14, 0);
        for (x, y, dir) in [(14, 1, U), (14, 2, U), (14, 3, U), (14, 4, L), (13, 4, L)] {
            pk.put("armored-conveyor", x, y, 1, dir, None, false);
        }
    } else {
        armored_inlet(&mut pk, "coal", coal - shared, 16 - s, 0);
        for y in 1..=4 - d {
            pk.put("armored-conveyor", 16 - s, y, 1, U, None, false);
        }
    }
    let glass = total("metaglass");
    pk.machine("kiln", 11 - s, 13 - d);
    if d > 0 {
        hop(&mut pk, "lead", glass, &[[0, 11], [9, 11]], "west");
        hop(&mut pk, "sand", glass, &[[0, 9], [10, 9], [10, 11]], "west");
    } else {
        hop(&mut pk, "lead", glass, &[[0, 12], [12 - s, 12]], "west");
        hop(&mut pk, "sand", glass, &[[0, 11], [11 - s, 11], [11 - s, 12]], "west");
    }
    // Silicon, titanium and metaglass reach the T1 through the T3.
    for item in chain[0].inputs.keys() {
        if !["silicon", "titanium", "metaglass"].contains(&item.as_str()) {
            if exits == 1 {
                pk.inlet(item, need(0, item), 17, 5, L);
                pk.put("conveyor", 16, 5, 1, U, None, false);
                continue;
            }
            let rate = need(0, item) + if item == "coal" { shared } else { 0.0 };
            hop(&mut pk, item, rate, &(if d > 0 { [[width - 1, 5], [17, 5]] } else { [[width - 1, 6], [18 - s, 6]] }), "east");
        }
    }

    // The middle layout's borrowed compressor is last in its row and gets less
    // than an even share of scarce titanium. Leave metering to the T4s' own
    // titanium there and give the other feeds some slack.
    let slack = if s == 1 { 1.03 } else { 1.0 };
    let silicon = slack * total("silicon") / if exits == 1 { 6.0 } else { [15.0, 14.0, 12.0][s as usize] };
    let plastic = slack * need(3, "plastanium");
    // Compressors in the lower and upper row, and their individual rate. The T1
    // costs the middle layout a column on the right, so the last compressor in
    // its left lower row works for the right exit.
    let presses = |right: bool| match (s, right) {
        (0, _) => (4, 3, plastic / 14.0),
        (1, false) => (4, 4, plastic / 14.0),
        (1, true) => (3, 3, plastic / 14.0),
        _ => (3, 3, plastic / (6 * exits) as f64),
    };
    let cryo = need(3, "titanium") / 750.0 * 90.0 * 60.0 / exits as f64;
    let mixers = (5 - d) as f64;
    let mixer = cryo / 12.0 / mixers * 0.5;
    let smelter = |pk: &mut Pack, x: i32| {
        pk.machine("silicon-smelter", x, 1);
        pk.inlet("coal", silicon, x, 0, U);
        pk.inlet("sand", silicon * 2.0, x + 1, 0, U);
    };
    for right in [false, true].into_iter().take(exits) {
        let at = |x: i32, size: i32| if right { width - x - size } else { x };
        let x = |x: i32| at(x, 1);
        let pair = |x: i32| at(x, 2);
        let (inward, outward) = if right { (L, R) } else { (R, L) };

        let (lower, upper, plastic) = presses(right);
        let lends = s == 1 && !right;
        pk.unit(3, at(7 - s, 7), 16 - d, U);
        pk.unload(x(13 - s), 15 - d, None);
        pk.inlet("titanium", total("titanium") / exits as f64 + (mixers - 1.0) * mixer, x(14 - s), 22 - d, 3);
        pk.put("titanium-conveyor", x(14 - s), 21 - d, 1, outward, None, false);

        // Silicon: a row of smelters on the bottom edge.
        for i in 0..smelters {
            smelter(&mut pk, pair(2 * i));
        }
        for dx in 0..12 - s {
            pk.put("titanium-conveyor", x(dx), 3, 1, inward, None, false);
        }
        pk.route(&[[x(12 - s), 3], [x(12 - s), 15 - d]], 11.0, None);

        if s == 1 {
            for dx in 12..14 {
                pk.put("titanium-conveyor", x(dx), 3, 1, outward, None, false);
            }
        }

        // Plastanium: two rows of compressors around one oil manifold. The
        // collectors run outside, away from the unloaders in the seams.
        for (y, seam, out, n) in [(5, 6, 4, lower), (8, 8, 10, upper)] {
            for i in 0..n {
                pk.machine("plastanium-compressor", pair(1 + 3 * i), y);
                if i > 0 {
                    pk.unload(x(3 * i), seam, Some("titanium"));
                }
            }
            pk.inlet("titanium", plastic * 2.0 * n as f64, x(0), if y == 5 { y + d } else { y }, inward);
            let end = if y == 5 && !lends { 10 } else { 9 } - s;
            for dx in 1..=end {
                pk.put("titanium-conveyor", x(dx), out, 1, inward, None, false);
            }
        }
        pk.cold(x(0), 7, inward, plastic * 15.0 * (lower + upper) as f64, "oil");
        for dx in 1..=if lower == 4 { 10 } else { 10 - s } {
            pk.p("liquid-router", x(dx), 7);
        }
        // The right branch joins higher up, clear of the unloader at the T1.
        let join = if right { 12 - d } else { 10 };
        if lends {
            pk.route(&[[9, 4], [9, 10], [10, 10], [10, 15]], 11.0, None);
        } else {
            pk.route(&[[x(11 - s), 4], [x(11 - s), join], [x(11 - s), 15 - d]], 11.0, None);
            for y in 10..join {
                pk.put("titanium-conveyor", x(10 - s), y, 1, U, None, false);
            }
            pk.put("titanium-conveyor", x(10 - s), join, 1, inward, None, false);
        }

        // Cryofluid: the mixers take titanium back out of the T4 they cool.
        let places = [(5, 16), (5, 19), (5, 21), (7, 14), (9, 13)];
        for &(dx, y) in &places[..5 - d as usize] {
            pk.machine("cryofluid-mixer", pair(dx - s), y - d);
        }
        pk.unload(x(6 - s), 18 - d, Some("titanium"));
        pk.unload(x(9 - s), 15 - d, Some("titanium"));
        // The top mixer touches neither unloader.
        let t = pk.p("router", x(4 - s), 22 - d);
        let at = [pk.tiles[t].x, 22 - d];
        append(&mut pk.items, "titanium".into(), Port { at, rate: mixer, from: "north".into(), block: "router".into() });
        for (dx, y) in [(2, 13), (2, 15), (2, 17), (2, 19), (2, 21), (5, 14)] {
            pk.machine("water-extractor", pair(dx - s), y - d);
        }
        if d > 0 {
            // This one waters the mixer beside it directly.
            pk.machine("water-extractor", pair(7), 12);
        } else {
            pk.p("liquid-router", x(10 - s), 15);
            for dx in [4, 6, 8] {
                pk.machine("water-extractor", pair(dx - s), 11);
            }
        }
        for y in 13..22 {
            pk.p("liquid-router", x(4 - s), y - d);
        }
        for dx in 5..=8 {
            pk.p("liquid-router", x(dx - s), 13 - d);
        }
    }
    match s {
        0 => {
            // The odd smelter joins the left row.
            smelter(&mut pk, 14);
            for dx in 13..=15 {
                pk.put("titanium-conveyor", dx, 3, 1, L, None, false);
            }
        }
        1 => {
            // Lands on the bridge that collects the right lower row.
            let to = Config { point: Some([7, 0]), ..Default::default() };
            let t = pk.put(PHASE, 11, 4, 1, U, Some(to), true);
            tag_rate(&mut pk.tiles[t], Some(1.0));
        }
        _ => {}
    }
    // Few cells stay free, so link the machines with the fewest choices first.
    let choices = |t: usize| {
        let (tx, ty) = (pk.tiles[t].x, pk.tiles[t].y);
        let near = |x: i32, y: i32| (x - tx).pow(2) + (y - ty).pow(2) <= RANGE.pow(2);
        let cells = (0..pk.height).flat_map(|y| (0..pk.width).map(move |x| (x, y)));
        cells.filter(|&(x, y)| near(x, y) && !pk.occ.contains(&cell(x, y))).count()
    };
    let mut powered = pk.powered.clone();
    powered.sort_by_cached_key(|&t| choices(t));
    pk.powered = powered;
    finish_pack(pk, res.clone(), rate)
}

/// A raw item that hops from the edge over the machines to its only consumer.
fn hop(pk: &mut Pack, item: &str, rate: f64, points: &[[i32; 2]], side: &str) {
    pk.route(points, rate, None);
    append(&mut pk.items, item.into(), Port { at: points[0], rate, from: side.into(), block: PHASE.into() });
}

/// Smelters beside a plain conveyor would drop silicon on it.
fn armored_inlet(pk: &mut Pack, item: &str, rate: f64, x: i32, y: i32) {
    pk.put("armored-conveyor", x, y, 1, U, None, false);
    let port = Port { at: [x, y], rate, from: "south".into(), block: "armored-conveyor".into() };
    append(&mut pk.items, item.into(), port);
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::FedProduct;

    fn fed(per_minute: f64) -> Fed {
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
        let costs = [("silicon", 850.0), ("titanium", 750.0), ("plastanium", 650.0)];
        let mut last = tier("exponential-reconstructor", 7, 90.0, &costs);
        last.lane = Some(vec![
            base,
            tier("additive-reconstructor", 3, 10.0, &[("silicon", 40.0), ("graphite", 40.0)]),
            tier("multiplicative-reconstructor", 5, 30.0, &[("silicon", 130.0), ("titanium", 80.0), ("metaglass", 40.0)]),
            last.clone(),
        ]);
        let mut fed = Fed::default();
        for block in STOCK.split(',') {
            fed.stages.push(Stage { block: block.into(), ..Default::default() });
        }
        fed.stages.push(last);
        fed.liquids.insert("oil".into(), 9750.0 * per_minute / 60.0);
        let product = FedProduct { kind: "unit".into(), rate: per_minute / 60.0, ..Default::default() };
        fed.products.insert("scepter".into(), product);
        fed
    }

    #[test]
    fn one_chain_serves_two_exits() {
        for (rate, size) in [(0.1, 396), (0.5, 396), (0.75, 594), (1.0, 594), (1.2, 667), (1.25, 713)] {
            let lay = pack(&fed(rate)).expect("layout");
            let exits = lay.ports.products["scepter"].outlets.as_ref().unwrap();
            assert_eq!(exits.len(), if rate > 0.5 { 2 } else { 1 });
            assert_eq!(lay.width * lay.height, size);
        }
        assert!(pack(&fed(1.3)).is_none());
    }
}
