//! Serpulo T4 strip: one T1–T3 chain feeds two exponential reconstructors.
//!
//! The T4s double as the item store. Unloaders pass their silicon and titanium
//! to the mixers and the T3, and from the T3 on to the lower tiers, so the
//! chain needs no feed lines of its own besides graphite, metaglass and at
//! most one raw item for the T1.
use super::*;

const STOCK: &str = "cryofluid-mixer,graphite-press,kiln,plastanium-compressor,silicon-smelter,water-extractor";
const WIDTH: i32 = 31;
/// Units per second that the 15 smelters and 14 compressors sustain.
const MAX_RATE: f64 = 1.25 / 60.0;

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
    };

    // The T1 enters the T2 from the side, which leaves one cell at each inner
    // corner of the T3 that touches two tiers.
    pk.unit(0, 17, 7, L);
    pk.unit(1, 14, 7, U);
    pk.unit(2, 13, 10, U);
    pk.put("payload-conveyor", 14, 15, 3, U, None, false);
    pk.put("payload-router", 14, 18, 3, 0, None, false);
    pk.unload(13, 9, Some("silicon"));
    pk.unload(18, 10, None);

    // Graphite goes straight into the T2, metaglass straight into the T3.
    let coal = total("graphite") * 2.0;
    pk.machine("graphite-press", 13, 5);
    pk.machine("graphite-press", 16, 5);
    pk.unload(15, 6, Some("coal"));
    // Crawler coal ends beside the right press, which takes what it can.
    // Send that press's share the same way so the T1 never runs short.
    let shared = if need(0, "coal") > 0.0 { coal / 2.0 } else { 0.0 };
    armored_inlet(&mut pk, "coal", coal - shared, 16, 0);
    for y in 1..=4 {
        pk.put("armored-conveyor", 16, y, 1, U, None, false);
    }
    let glass = total("metaglass");
    pk.machine("kiln", 11, 13);
    hop(&mut pk, "lead", glass, &[[0, 12], [12, 12]], "west");
    hop(&mut pk, "sand", glass, &[[0, 11], [11, 11], [11, 12]], "west");
    // Silicon, titanium and metaglass reach the T1 through the T3.
    for item in chain[0].inputs.keys() {
        if !["silicon", "titanium", "metaglass"].contains(&item.as_str()) {
            let rate = need(0, item) + if item == "coal" { shared } else { 0.0 };
            hop(&mut pk, item, rate, &[[WIDTH - 1, 6], [18, 6]], "east");
        }
    }

    let silicon = total("silicon") / 15.0;
    let plastic = need(3, "plastanium") / 14.0;
    let cryo = need(3, "titanium") / 750.0 * 90.0 * 60.0 / 2.0;
    let mixer = cryo / 12.0 / 5.0 * 0.5;
    let smelter = |pk: &mut Pack, x: i32| {
        pk.machine("silicon-smelter", x, 1);
        pk.inlet("coal", silicon, x, 0, U);
        pk.inlet("sand", silicon * 2.0, x + 1, 0, U);
    };
    for right in [false, true] {
        let at = |x: i32, size: i32| if right { WIDTH - x - size } else { x };
        let x = |x: i32| at(x, 1);
        let pair = |x: i32| at(x, 2);
        let (inward, outward) = if right { (L, R) } else { (R, L) };

        pk.unit(3, at(7, 7), 16, U);
        pk.unload(x(13), 15, None);
        pk.inlet("titanium", total("titanium") / 2.0 + 4.0 * mixer, x(14), 22, 3);
        pk.put("titanium-conveyor", x(14), 21, 1, outward, None, false);

        // Silicon: a row of smelters on the bottom edge.
        for i in 0..7 {
            smelter(&mut pk, pair(2 * i));
        }
        for dx in 0..12 {
            pk.put("titanium-conveyor", x(dx), 3, 1, inward, None, false);
        }
        pk.route(&[[x(12), 3], [x(12), 15]], 11.0, None);

        // Plastanium: two rows of compressors around one oil manifold. The
        // collectors run outside, away from the unloaders in the seams.
        for (y, seam, out, n) in [(5, 6, 4, 4), (8, 8, 10, 3)] {
            for i in 0..n {
                pk.machine("plastanium-compressor", pair(1 + 3 * i), y);
                if i > 0 {
                    pk.unload(x(3 * i), seam, Some("titanium"));
                }
            }
            pk.inlet("titanium", plastic * 2.0 * n as f64, x(0), y, inward);
            for dx in 1..=3 * n - 2 + n % 2 * 2 {
                pk.put("titanium-conveyor", x(dx), out, 1, inward, None, false);
            }
        }
        pk.cold(x(0), 7, inward, plastic * 15.0 * 7.0, "oil");
        for dx in 1..=10 {
            pk.p("liquid-router", x(dx), 7);
        }
        // The right branch joins higher up, clear of the unloader at the T1.
        let join = if right { 12 } else { 10 };
        pk.route(&[[x(11), 4], [x(11), join], [x(11), 15]], 11.0, None);
        for y in 10..join {
            pk.put("titanium-conveyor", x(10), y, 1, U, None, false);
        }
        pk.put("titanium-conveyor", x(10), join, 1, inward, None, false);

        // Cryofluid: the mixers take titanium back out of the T4 they cool.
        for (dx, y) in [(5, 16), (5, 19), (5, 21), (7, 14), (9, 13)] {
            pk.machine("cryofluid-mixer", pair(dx), y);
        }
        pk.unload(x(6), 18, Some("titanium"));
        pk.unload(x(9), 15, Some("titanium"));
        pk.p("liquid-router", x(10), 15);
        // The top mixer touches neither unloader.
        let t = pk.p("router", x(4), 22);
        let port = Port { at: [pk.tiles[t].x, 22], rate: mixer, from: "north".into(), block: "router".into() };
        append(&mut pk.items, "titanium".into(), port);
        for (dx, y) in [(2, 13), (2, 15), (2, 17), (2, 19), (2, 21), (5, 14), (4, 11), (6, 11), (8, 11)] {
            pk.machine("water-extractor", pair(dx), y);
        }
        for y in 13..22 {
            pk.p("liquid-router", x(4), y);
        }
        for dx in 5..=8 {
            pk.p("liquid-router", x(dx), 13);
        }
    }
    // The fifteenth smelter joins the left row.
    smelter(&mut pk, 14);
    for dx in 13..=15 {
        pk.put("titanium-conveyor", dx, 3, 1, L, None, false);
    }
    #[cfg(test)]
    if !pk.valid {
        tests::draw(&pk.tiles);
    }
    finish(pk, res.clone(), rate)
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

    pub(super) fn draw(tiles: &[Tile]) {
        let mut g = vec![vec!['.'; 64]; 40];
        for t in tiles {
            let a = js::floor_div(t.size - 1, 2);
            let c = match t.block.as_str() {
                "power-node" => 'n', "liquid-router" => '~', "unloader" => 'u', "phase-conveyor" => 'p',
                "bridge-conveyor" => 'b', "pulse-conduit" => '%', "silicon-smelter" => 'S', "kiln" => 'K',
                "plastanium-compressor" => 'P', "cryofluid-mixer" => 'C', "water-extractor" => 'W', "graphite-press" => 'G',
                "router" => 'o', "exponential-reconstructor" => '4', "multiplicative-reconstructor" => '3',
                "additive-reconstructor" => '2', "ground-factory" => '1', "payload-router" => 'R', "payload-conveyor" => 'Y',
                _ => ['>', '^', '<', 'v'][t.rot as usize % 4],
            };
            for i in 0..t.size { for j in 0..t.size {
                let (x, y) = (t.x - a + i, t.y - a + j);
                if x < 0 || y < 0 { continue; }
                let old = &mut g[y as usize][x as usize];
                *old = if *old == '.' { c } else { '#' };
            } }
        }
        for (y, r) in g.iter().enumerate().rev() {
            let s: String = r.iter().collect();
            if s.contains(|c| c != '.') { eprintln!("{y:2} {}", s.trim_end_matches('.')); }
        }
    }

    #[test]
    fn one_chain_serves_two_exits() {
        for rate in [0.75, 1.0, 1.25] {
            let lay = pack(&fed(rate)).expect("layout");
            draw(&lay.tiles);
            let exits = lay.ports.products["scepter"].outlets.as_ref().unwrap();
            assert_eq!(exits.len(), 2);
            assert!(lay.width * lay.height <= 900);
        }
        assert!(pack(&fed(1.3)).is_none());
    }
}
