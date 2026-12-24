//! Serpulo T4 strip: two outward-facing banks directly flank the
//! payload router and share the three lower tiers.
use super::*;

const STOCK: &str = "cryofluid-mixer,graphite-press,kiln,plastanium-compressor,silicon-smelter,water-extractor";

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
        || !product.at_least
        || !chain.iter().map(|s| s.size).eq([3, 3, 5, 7])
        || !chain.iter().skip(1).map(|s| s.block.as_str()).eq([
            "additive-reconstructor", "multiplicative-reconstructor", "exponential-reconstructor",
        ])
        || chain.iter().any(|s| s.needs_erekir)
        || stock.join(",") != STOCK
        || fed.liquids.len() != 1
        || !fed.liquids.contains_key("oil")
    {
        return None;
    }
    let rate = product.rate;
    let per_minute = rate * 60.0;
    if !(0.42..=0.88 + 1e-9).contains(&per_minute) {
        return None;
    }
    let extra = per_minute > 0.70 + 1e-9;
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
        to_starters: true,
    };
    let starters = [pk.unit(0, 7, 7, U), pk.unit(1, 7, 10, U), pk.unit(2, 6, 13, U)];
    pk.put("payload-conveyor", 7, 18, 3, U, None, false);
    pk.put("payload-router", 7, 21, 3, 0, None, false);
    for (i, to) in starters.into_iter().enumerate() {
        let stage = &chain[i];
        for (item, amount) in &stage.inputs {
            let speed = amount * rate / stage.unit_rate?;
            let source = match (i, item.as_str()) {
                (_, "silicon") => {
                    let (x, y) = [(8, 3), (12, 4), (1, 16)][i];
                    let sm = pk.machine("silicon-smelter", x, y);
                    pk.raw(sm, "coal", speed);
                    pk.raw(sm, "sand", speed * 2.0);
                    sm
                }
                (_, "graphite") => {
                    let press = pk.machine("graphite-press", 1, 4);
                    pk.raw(press, "coal", speed * 2.0);
                    press
                }
                (_, "metaglass") => {
                    let (x, y) = if i == 0 { (12, 16) } else { (4, 4) };
                    let kiln = pk.machine("kiln", x, y);
                    pk.raw(kiln, "lead", speed);
                    pk.raw(kiln, "sand", speed);
                    kiln
                }
                _ => {
                    pk.raw(to, item, speed);
                    continue;
                }
            };
            pk.send(&[source], to, item);
        }
    }
    pk.to_starters = false;
    let branch = rate / 2.0;
    for right in [false, true] {
        let left = |dx, size| if right { 17 - dx - size } else { dx };
        let x = |dx| left(dx, 1);
        let pair = |dx| left(dx, 2);
        let dir = if right { R } else { L };
        let inward = if right { L } else { R };
        let t4 = pk.unit(3, left(0, 7), 19, dir);
        pk.raw(t4, "titanium", branch * 750.0);
        let mut silicon = vec![];
        let mut plastic = vec![];
        let count = if extra { 5 } else { 4 };
        let silicon_share = branch * 850.0 / count as f64;
        let plastic_share = branch * 650.0 / count as f64;
        for i in 0..4 {
            let dx = 2 * i;
            silicon.push(pk.machine("silicon-smelter", pair(dx), 1));
            pk.inlet("coal", silicon_share, x(dx), 0, U);
            pk.inlet("sand", silicon_share * 2.0, x(dx + 1), 0, U);

            let y = 7 + 3 * (i / 2);
            plastic.push(pk.machine("plastanium-compressor", pair(1 + 3 * (i % 2)), y));
            if i % 2 == 0 {
                pk.inlet("titanium", plastic_share * 4.0, x(0), y, inward);
            } else {
                pk.unload(x(3), y, Some("titanium"));
            }
        }
        pk.cold(x(0), 9, inward, plastic_share * 60.0, "oil");
        for dx in 1..=5 {
            pk.p("liquid-router", x(dx), 9);
        }
        if extra {
            plastic.push(pk.machine("plastanium-compressor", pair(1), 13));
            pk.inlet("titanium", plastic_share * 2.0, x(0), 13, inward);
            pk.cold(x(0), 14, inward, plastic_share * 15.0, "oil");
            let sm = pk.machine("silicon-smelter", pair(4), 13);
            pk.raw(sm, "coal", silicon_share);
            pk.raw(sm, "sand", silicon_share * 2.0);
            silicon.push(sm);
        }
        pk.send(&silicon, t4, "silicon");
        pk.send(&plastic, t4, "plastanium");

        // Three adjacent mixer columns pass water across a manifold while
        // the filtered unloaders distribute the titanium to the ends.
        for dx in [0, 3, 6] {
            pk.machine("cryofluid-mixer", pair(dx), 26);
            for y in [29, 32] {
                pk.machine("water-extractor", pair(dx), y);
            }
        }
        for dx in [2, 5] {
            pk.unload(x(dx), 26, Some("titanium"));
            for y in [29, 30] {
                pk.p("liquid-router", x(dx), y);
            }
        }
        for dx in 0..8 {
            for y in [28, 31] {
                pk.p("liquid-router", x(dx), y);
            }
        }
    }
    pk.route(&[[8, 34], [8, 26]], branch * 450.0, None);
    append(
        &mut pk.items,
        "titanium".into(),
        Port { at: [8, 34], rate: branch * 450.0, from: "north".into(), block: PHASE.into() },
    );
    eprintln!("pre-route {}", pk.valid);
    if !pk.valid || !wire_unit_banks_on(&mut pk, fed, (17, 35, 19), Some(&[8, 11, 12, 14])) {
        return None;
    }
    finish(pk, res.clone(), product.rate)
}
#[cfg(test)] mod probe {
use super::*; use crate::types::FedProduct;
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

#[test] fn native() {
    for per_min in [0.5,0.667,0.85] {
        let mut fed = scepter();
        fed.products["scepter"].rate = per_min / 60.0;
        fed.products["scepter"].at_least = true;
        fed.liquids.insert("oil".into(), 9750.0 * per_min / 60.0);
        eprintln!("{per_min}: {:?}", pack(&fed).map(|l| (l.width,l.height)));
    }
}
}
