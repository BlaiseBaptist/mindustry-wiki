//! One dome over a complete T5 line: up to 0.5 units/min from a 32×26 block.
//!
//! ```text
//! y18–25  extractors and cryofluid mixers in face contact (water needs no pipes);
//!         with outside coolant, one row of inlets instead
//! y14–17  compressors on top of the last two reconstructors; dome, kiln and press to the west
//! y7–15   the payload chain, left to right, all on one floor
//! y3–6    two vaults, the surge smelters and the unloaders between them and the chain
//! y0–2    smelters and weavers, each with its own inlets
//! x0–3    five more smelters
//! ```
//!
//! Unloaders cannot fill a vault, so smelters and weavers dump into bridges that end there. A
//! vault holds each item separately, so no item can block another. Copper and thorium enter at
//! the exact rate of the product; the other feeds have some slack to fill the buffers.

use indexmap::IndexMap;

use super::{power_tree, Pack};
use crate::consts::{L, PHASE, R, SERPULO_BRIDGE, SIDES, U};
use crate::shared::append;
use crate::types::{Config, Fed, Lay, Overdrive, OverdrivePorts, Port, Ports};

const D: i32 = 3;
/// 0.5 units/min: every bank has the crafters for it.
const MAX_RATE: f64 = 0.5 / 60.0;
/// Extra supply that fills buffers and hides whole-item jitter.
const SLACK: f64 = 1.05;

impl Pack {
    /// A straight belt from an edge to a machine; the first tile is the inlet.
    fn belt(&mut self, res: &str, rate: f64, path: &[(i32, i32, i32)]) {
        let (x, y, r) = path[0];
        self.inlet(res, rate, x, y, r);
        let block = self.tiles[self.tiles.len() - 1].block.clone();
        for &(x, y, r) in &path[1..] {
            self.put(&block, x, y, 1, r, None, false);
        }
    }

    /// Linked bridges. Only the last one unloads, and it accepts nothing from its neighbours.
    fn hops(&mut self, block: &str, points: &[(i32, i32)], rot: i32) {
        for (i, &(x, y)) in points.iter().enumerate() {
            let config = points.get(i + 1).map(|p| Config {
                point: Some([p.0 - x, p.1 - y]),
                ..Default::default()
            });
            self.put(block, x, y, 1, rot, config, block == PHASE);
        }
    }

    fn link(&mut self, a: (i32, i32), b: (i32, i32)) {
        if let Some(t) = self.tiles.iter_mut().find(|t| (t.x, t.y) == a) {
            t.config = Some(Config {
                point: Some([b.0 - a.0, b.1 - a.1]),
                ..Default::default()
            });
        }
    }

    fn bridged(&mut self, res: &str, rate: f64, points: &[(i32, i32)], rot: i32) {
        self.hops(SERPULO_BRIDGE, points, rot);
        append(
            &mut self.items,
            res.to_string(),
            port(points[0], rate, rot, SERPULO_BRIDGE),
        );
    }

    fn liquid(&mut self, res: &str, rate: f64, points: &[(i32, i32)], rot: i32) {
        self.hops("bridge-conduit", points, rot);
        append(
            &mut self.liquids,
            res.to_string(),
            port(points[0], rate, rot, "bridge-conduit"),
        );
    }

    /// Ten columns of extractors around a row of mixers, `cold` titanium/s in all. Six columns
    /// end in a second mixer, the others in an extractor that waters one of those across the gap.
    fn coolant(&mut self, cold: f64) -> Vec<usize> {
        let mut made = vec![];
        let second = |c: i32| [0, 1, 4, 5, 8, 9].contains(&c);
        for c in 0..10 {
            let x = 2 + 3 * c;
            for y in [18, 22] {
                made.push(self.machine("water-extractor", x, y));
            }
            made.push(self.machine("cryofluid-mixer", x, 20));
            let top = if second(c) {
                "cryofluid-mixer"
            } else {
                "water-extractor"
            };
            made.push(self.machine(top, x, 24));
        }
        for y in [20, 24] {
            made.push(self.machine("water-extractor", 0, y));
        }
        let to = |dx: i32, dy: i32| {
            Some(Config {
                point: Some([dx, dy]),
                ..Default::default()
            })
        };
        for c in 0..9 {
            let x = 4 + 3 * c;
            let next = match x {
                22 => to(0, -4),
                _ if x < 22 => to(3, 0),
                _ => to(-3, 0),
            };
            self.put("bridge-conduit", x, 20, 1, R, next, false);
            match (second(c), second(c + 1)) {
                // Titanium from the edge; unloaders pass it along the row.
                (false, false) => {
                    self.bridged("titanium", cold / 2.0 * SLACK, &[(x, 25), (x, 21)], D);
                    continue;
                }
                // Two second mixers: titanium comes up from the row, coolant goes down to it.
                (true, true) => {
                    self.hops(SERPULO_BRIDGE, &[(x, 22), (x, 25)], U);
                    self.put("bridge-conduit", x, 24, 1, D, to(0, -4), false);
                }
                // Plated conduits only take water from behind, never coolant from the mixer ahead.
                (mixer_west, _) => {
                    self.put("pulse-conduit", x, 23, 1, U, None, false);
                    self.put("plated-conduit", x, 24, 1, if mixer_west { L } else { R }, None, false);
                }
            }
            self.unload(x, 21, Some("titanium"));
        }
        made
    }
}

fn port((x, y): (i32, i32), rate: f64, rot: i32, block: &str) -> Port {
    Port {
        at: [x, y],
        rate,
        from: SIDES[((rot + 2) % 4) as usize].to_string(),
        block: block.to_string(),
    }
}

/// Copies needed for `rate` units/s.
pub(crate) fn domed_copies(rate: f64) -> f64 {
    (rate / MAX_RATE - 1e-9).ceil().max(1.0)
}

fn close(a: Option<&f64>, b: f64) -> bool {
    a.is_some_and(|a| (a - b).abs() < 1e-6 * b)
}

/// The block for one copy, or `None` for anything but a stock T5 line made from raw items and oil.
pub(crate) fn domed_t5(fed: &Fed, od: &Overdrive) -> Option<Lay> {
    if fed.why.is_some() || !fed.unit_fits || fed.products.len() != 1 || od.block != "overdrive-dome" || od.size != 3 {
        return None;
    }
    let (res, product) = fed.products.first()?;
    let u = product.rate;
    let chain = fed.stages.last()?.lane.clone()?;
    if !(u > 0.0 && u <= MAX_RATE + 1e-9)
        || !chain.iter().map(|s| s.size).eq([3, 3, 5, 7, 9])
        || fed.stages.iter().chain(&chain).any(|s| s.needs_erekir)
    {
        return None;
    }
    // Every bank is sized for these recipes under this dome.
    let made = [
        ("graphite-press", "graphite", 2.0 / 3.0),
        ("kiln", "metaglass", 2.0),
        ("phase-weaver", "phase-fabric", 0.5),
        ("plastanium-compressor", "plastanium", 1.0),
        ("silicon-smelter", "silicon", 1.5),
        ("surge-smelter", "surge-alloy", 0.8),
        ("cryofluid-mixer", "cryofluid", 12.0),
        ("water-extractor", "water", 6.6),
    ];
    // With outside coolant the block ends below the extractors.
    let cooled = fed.liquids.contains_key("cryofluid");
    let made = if cooled { &made[..6] } else { &made[..] };
    if fed.stages.len() != made.len() + 1 || (od.effective - 2.475).abs() > 0.01 {
        return None;
    }
    for &(block, out, rate) in made {
        let s = fed.stages.iter().find(|s| s.block == block)?;
        let got = s.item_outputs.get(out).or_else(|| s.liquid_outputs.get(out));
        if !close(got, rate * od.effective) {
            return None;
        }
    }
    // Items for one unit at each tier.
    let cost = |i: usize, k: &str| {
        let s = &chain[i];
        s.inputs.get(k).copied().unwrap_or(0.0) / s.unit_rate.unwrap_or(f64::NAN)
    };
    let total = |k: &str| (0..5).map(|i| cost(i, k)).sum::<f64>();
    let stock = [
        (1, "silicon", 40.0),
        (1, "graphite", 40.0),
        (2, "silicon", 130.0),
        (2, "titanium", 80.0),
        (2, "metaglass", 40.0),
        (3, "silicon", 850.0),
        (3, "titanium", 750.0),
        (3, "plastanium", 650.0),
        (4, "silicon", 1000.0),
        (4, "plastanium", 600.0),
        (4, "surge-alloy", 500.0),
        (4, "phase-fabric", 350.0),
    ];
    if stock.iter().any(|&(i, k, n)| !close(Some(&cost(i, k)), n))
        || chain[0]
            .inputs
            .keys()
            .any(|k| !["silicon", "lead", "titanium", "coal", "metaglass"].contains(&k.as_str()))
        || cost(0, "silicon") > 40.0
    {
        return None;
    }
    let base = |k: &str| cost(0, k) * u;

    let mut pk = Pack::new(chain.clone(), product);
    let mut boosted = vec![];
    // Ten smelters in three groups: five on the west edge supply the east vault, three supply the
    // exponential reconstructor and the first two tiers, two supply the west vault.
    let silicon = ((total("silicon") + total("surge-alloy") * 3.0) * u * 0.12).min(1.5 * od.effective);
    for y in [0, 2, 4, 6, 8] {
        boosted.push(pk.machine("silicon-smelter", 1, y));
        pk.inlet("coal", silicon, 0, y, R);
        pk.inlet("sand", silicon * 2.0, 0, y + 1, R);
    }
    for x in [4, 6, 8, 13, 15] {
        boosted.push(pk.machine("silicon-smelter", x, 1));
        pk.inlet("coal", silicon, x, 0, U);
        pk.inlet("sand", silicon * 2.0, x + 1, 0, U);
    }
    let fabric = total("phase-fabric") * u / 3.0;
    for x in [10, 24, 26] {
        boosted.push(pk.machine("phase-weaver", x, 1));
        pk.inlet("thorium", fabric * 4.0, x, 0, U);
        pk.inlet("sand", fabric * 10.0 * SLACK, x + 1, 0, U);
    }
    let alloy = total("surge-alloy") * u / 3.0;
    for x in [17, 21, 29] {
        boosted.push(pk.machine("surge-smelter", x, 3));
        for (dx, k, n) in [
            (0, "copper", 3.0),
            (1, "lead", 4.0 * SLACK),
            (2, "titanium", 2.0 * SLACK),
        ] {
            // Armored belts refuse what the machines beside them make.
            pk.inlet(k, alloy * n, x + dx, 0, U);
            for y in [1, 2] {
                pk.put("armored-conveyor", x + dx, y, 1, U, None, false);
            }
        }
    }
    // Unloaders cannot fill a vault, so everything dumps or is carried into these two.
    for x in [13, 25] {
        pk.put("vault", x, 3, 3, 0, None, false);
    }
    // Silicon to the east vault, and to the surge smelter beside the outlet.
    pk.hops(PHASE, &[(3, 1), (3, 3), (3, 5), (3, 6), (12, 6), (24, 6), (24, 3)], U);
    pk.hops(PHASE, &[(3, 9), (3, 7)], U);
    pk.link((3, 7), (3, 6));
    // Silicon to the exponential reconstructor, with taps for the first two tiers.
    pk.hops(PHASE, &[(5, 3), (7, 3), (9, 3), (9, 6), (17, 6)], U);
    for x in [6, 8] {
        pk.unload(x, 3, Some("silicon"));
        for y in 4..7 {
            pk.put("conveyor", x, y, 1, U, None, false);
        }
    }
    // Fabric of the west weaver joins the alloy of the middle smelters.
    pk.hops(PHASE, &[(11, 3), (20, 3)], U);
    pk.put("titanium-conveyor", 20, 4, 1, U, None, false);
    pk.hops(SERPULO_BRIDGE, &[(20, 5), (24, 5)], R);
    pk.put("titanium-conveyor", 24, 4, 1, R, None, false);
    pk.put("titanium-conveyor", 28, 3, 1, L, None, false);
    pk.unload(28, 5, Some("silicon"));
    pk.unload(16, 4, Some("silicon"));
    // Titanium for the third and fourth tier shares the west vault.
    pk.bridged(
        "titanium",
        (cost(2, "titanium") + cost(3, "titanium")) * u * SLACK,
        &[(12, 0), (12, 4)],
        U,
    );
    pk.unload(15, 6, Some("titanium"));
    pk.put("titanium-conveyor", 16, 6, 1, U, None, false);

    // The chain and its unloaders.
    for (i, x) in [5, 8, 11, 16, 23].into_iter().enumerate() {
        boosted.push(pk.unit(i, x, 7, R));
    }
    for x in [13, 26, 27] {
        pk.unload(x, 6, None);
    }

    let row = |y: i32, to: i32| (0..to).map(move |x| (x, y, R)).collect::<Vec<_>>();
    // The starter's own raw items land on its top face. Bridges pass the smelter below them.
    let own = chain[0]
        .inputs
        .keys()
        .filter(|k| !["silicon", "metaglass"].contains(&k.as_str()));
    let paths: [&[(i32, i32)]; 2] = [&[(0, 10), (4, 10), (5, 10)], &[(0, 11), (4, 11), (6, 11), (6, 10)]];
    for (k, path) in own.zip(paths) {
        pk.bridged(k, base(k) * 1.5, path, R);
    }
    // Graphite and metaglass are made on top of the tier that needs them.
    boosted.push(pk.machine("graphite-press", 8, 10));
    let mut coal = row(12, 8);
    coal.push((8, 12, D));
    pk.belt("coal", cost(1, "graphite") * u * 2.0 * 1.5, &coal);
    boosted.push(pk.machine("kiln", 11, 12));
    let glass = total("metaglass") * u * 1.5;
    pk.belt("lead", glass, &row(13, 11));
    let mut sand = row(14, 11);
    sand.push((11, 14, D));
    pk.belt("sand", glass, &sand);
    if base("metaglass") > 0.0 {
        pk.hops(SERPULO_BRIDGE, &[(10, 12), (10, 10), (6, 10)], L);
    }

    // The dome and its two outside fuels.
    let dome = pk.put("overdrive-dome", 13, 12, 3, 0, None, true);
    let mut feeds = vec![];
    for (k, y, x) in [("silicon", 15, 13), ("phase-fabric", 17, 14)] {
        let mut path = row(y, x);
        path.extend((15..=y).rev().map(|y| (x, y, D)));
        pk.belt(k, od.fuel.get(k)? * 1.1, &path);
        feeds.push([x, 15]);
    }

    // Compressors dump straight into the reconstructors; the hub evens out the two.
    let plastic = total("plastanium") * u / 5.0;
    for (x, y) in [(16, 14), (19, 14), (23, 16), (26, 16), (29, 16)] {
        boosted.push(pk.machine("plastanium-compressor", x, y));
    }
    // The west pair shares an inlet. Their unloader stays clear of the reconstructor below, which
    // it would otherwise drain.
    let west = if cooled { 18 } else { 19 };
    pk.hops(PHASE, &[(0, west), (4, west), (16, west), (16, 16)], R);
    let inlet = port((0, west), plastic * 4.0 * SLACK, R, PHASE);
    append(&mut pk.items, "titanium".to_string(), inlet);
    pk.unload(18, 15, Some("titanium"));
    // The other three: two from a bridge down their gap, the last from the edge.
    let gap: &[(i32, i32)] = if cooled {
        &[(25, 18), (25, 17)]
    } else {
        &[(25, 25), (25, 22), (25, 18), (25, 17)]
    };
    pk.bridged("titanium", plastic * 4.0 * SLACK, gap, D);
    pk.belt("titanium", plastic * 2.0 * SLACK, &[(31, 16, L)]);
    // A bridge conduit never unloads towards its source, so it takes a conduit to serve both
    // sides. The plated run passes the extractors without taking their water.
    pk.liquid(
        "oil",
        plastic * 3.0 * 15.0 * SLACK,
        &[(0, 16), (1, 16), (5, 16), (9, 16), (13, 16), (17, 16)],
        R,
    );
    for x in [18, 19] {
        pk.p("liquid-router", x, 16);
    }
    pk.put("pulse-conduit", 20, 16, 1, U, None, false);
    for x in 20..23 {
        pk.put("plated-conduit", x, 17, 1, R, None, false);
    }
    pk.liquid("oil", plastic * 2.0 * 15.0 * SLACK, &[(31, 17), (28, 17)], L);
    pk.put("pulse-conduit", 28, 16, 1, R, None, false);

    let cold = [3, 4]
        .iter()
        .map(|&i| {
            let s = &chain[i];
            s.liquid_inputs.get("cryofluid").copied().unwrap_or(f64::NAN) / s.unit_rate.unwrap_or(f64::NAN)
        })
        .sum::<f64>()
        * u
        / 24.0;
    // 26 extractors make 425 water/s.
    if !cooled && !(cold * 24.0 <= 412.0) {
        return None;
    }
    if cooled {
        pk.liquid("cryofluid", cold * 24.0, &[(22, 18), (22, 16)], D);
    } else {
        boosted.extend(pk.coolant(cold));
        pk.put("bridge-conduit", 22, 16, 1, D, None, false);
    }
    pk.p("liquid-router", 22, 15);
    for y in [15, 14] {
        pk.put("pulse-conduit", 21, y, 1, D, None, false);
    }
    // Two compressors fall just short of the exponential reconstructor's need.
    pk.unload(22, 14, Some("plastanium"));
    if !pk.valid {
        return None;
    }
    let node = power_tree(&mut pk)?;
    if (pk.width, pk.height) != (32, if cooled { 19 } else { 26 }) {
        return None;
    }
    let at = |t: usize| [pk.tiles[t].x, pk.tiles[t].y];
    let ports = Ports {
        products: IndexMap::from([(res.clone(), pk.outlets[0].clone())]),
        node: Some(at(node)),
        powered: pk.powered.iter().map(|&t| at(t)).collect(),
        overdrive: Some(OverdrivePorts {
            at: vec![at(dome)],
            feeds: vec![feeds],
            targets: boosted.iter().map(|&t| at(t)).collect(),
            mult: od.mult,
            range: od.range,
            internal: None,
        }),
        items: pk.items,
        liquids: pk.liquids,
        ..Default::default()
    };
    Some(Lay {
        tiles: pk.tiles,
        width: pk.width,
        height: pk.height,
        ports,
        ..Default::default()
    })
}
