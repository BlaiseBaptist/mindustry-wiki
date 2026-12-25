//! One four-tier Serpulo chain at up to 1.5 units/min around a fueled
//! overdrive dome: 18x19 up to 1.3 units/min, 18x21 above.
//!
//! A bus cannot feed a boosted exponential reconstructor in little space, so
//! this module has none. A vault caps every item separately and cannot jam.
//! Crafters dump straight into the vault, belt or reconstructor they touch,
//! and boosted unloaders (27 items/s) take from vaults but never fill them.
//! - Below the last tier: a vault with four smelters.
//! - Below the third: a vault with three smelters and the kiln.
//! - Above the last tier: a vault with six compressors.
//! - Top left: mixers between the extractors they touch.
//! - The full module adds two rows with a fifth mixer and a compressor.
//!
//! The kiln's lead meters metaglass, and with it the finished units.

use super::*;
use crate::types::{Overdrive, OverdrivePorts};

/// Units per second one module sustains.
pub const MODULE_RATE: f64 = 1.5 / 60.0;
/// Up to here six compressors and four mixers suffice. Four mixers cool
/// 1.32 units/min at the dome's real uptime, so 4/3 would fall short.
const LOW_RATE: f64 = 1.3 / 60.0;
/// The floorplan is drawn with the reconstructor's lower edge on row 0.
const BASE: i32 = 5;
/// Fill the buffers a little faster than the units drain them.
const SLACK: f64 = 1.08;

impl Pack {
    /// Place a linked transport chain. Only its last block discharges, and
    /// it accepts nothing but the link. Every earlier block takes whatever a
    /// touching crafter or unloader offers, so keep those clear of both.
    fn boosted_hop(&mut self, block: &str, rate: f64, rot: i32, points: &[[i32; 2]]) {
        for (i, &[x, y]) in points.iter().enumerate() {
            let config = points.get(i + 1).map(|p| Config {
                point: Some([p[0] - x, p[1] - y]),
                ..Default::default()
            });
            let power = block.starts_with("phase");
            let t = self.put(block, x, y + BASE, 1, rot, config, power);
            tag_rate(&mut self.tiles[t], Some(rate));
        }
    }

    /// Label a placed transport block as an inlet.
    fn port(&mut self, res: &str, rate: f64, x: i32, y: i32, from: &str) {
        let block = self
            .tiles
            .iter()
            .find(|t| t.x == x && t.y == y + BASE && t.size == 1)
            .map(|t| t.block.clone())
            .unwrap_or_default();
        append(
            &mut self.items,
            res.to_string(),
            Port {
                at: [x, y + BASE],
                rate,
                from: from.to_string(),
                block,
            },
        );
    }

    /// A raw feed through linked bridges, entering at the first point.
    fn feed(&mut self, res: &str, rate: f64, from: &str, points: &[[i32; 2]]) {
        let far = points
            .windows(2)
            .any(|p| (p[0][0] - p[1][0]).abs() + (p[0][1] - p[1][1]).abs() > 4);
        let block = if rate > BUS_MAX || far { PHASE } else { SERPULO_BRIDGE };
        let rot = (SIDES.iter().position(|s| *s == from).unwrap_or(0) as i32 + 2) % 4;
        self.boosted_hop(block, rate, rot, points);
        self.port(res, rate, points[0][0], points[0][1], from);
    }

    /// A raw feed on a belt. Belts discharge only forwards.
    fn boosted_belt(&mut self, block: &str, res: &str, rate: f64, from: &str, x: i32, y: i32, rot: i32) {
        self.put(block, x, y + BASE, 1, rot, None, false);
        self.port(res, rate, x, y, from);
    }

    fn unloaders(&mut self, item: Option<&str>, at: &[[i32; 2]]) {
        for &[x, y] in at {
            self.unload(x, y + BASE, item);
        }
    }

    fn crafters(&mut self, block: &str, at: &[[i32; 2]]) {
        for &[x, y] in at {
            self.machine(block, x, y + BASE);
        }
    }

    /// Keep oil clear of the water and cryofluid routers: any of them takes
    /// whichever liquid reaches it first.
    fn oil(&mut self, rate: f64, x: i32, y: i32, from: &str) {
        let block = "liquid-router";
        let rot = if from == "north" { 3 } else { L };
        self.put(block, x, y + BASE, 1, rot, None, false);
        append(
            &mut self.liquids,
            "oil".to_string(),
            Port {
                at: [x, y + BASE],
                rate,
                from: from.to_string(),
                block: block.to_string(),
            },
        );
    }

    fn routers(&mut self, at: impl IntoIterator<Item = [i32; 2]>) {
        for [x, y] in at {
            self.p("liquid-router", x, y + BASE);
        }
    }
}

/// The top half.
impl Pack {
    /// Six compressors and four mixers, in four rows less. Every extractor
    /// touches its mixer, so water needs no pipes.
    fn top(&mut self, titanium: f64, oil: f64, coolant: f64, full: bool) {
        self.crafters(
            "plastanium-compressor",
            &[[11, 7], [16, 7], [11, 10], [16, 10], [12, 12], [15, 12]],
        );
        self.unloaders(None, &[[13, 7], [13, 11], [15, 11]]);
        self.unloaders(Some("titanium"), &[[15, 7]]);
        // Unloaders never load a vault: belt the upper pair's plastanium in.
        // The armored half keeps the unloaders' titanium off the belt.
        self.put("titanium-conveyor", 14, 12 + BASE, 1, 3, None, false);
        self.put("armored-conveyor", 14, 11 + BASE, 1, 3, None, false);
        for (x, router) in [(11, 12), (17, 16)] {
            self.boosted_hop("bridge-conduit", 0.0, L, &[[x, 12], [x, 9]]);
            self.routers([[router, 9]]);
        }
        if full {
            self.extra_rows(oil, coolant);
        } else {
            self.oil(oil / 2.0, 11, 13, "north");
            self.oil(oil / 2.0, 17, 13, "north");
        }

        let rows = |y: i32| [[0, y], [3, y], [5, y], [8, y]];
        self.crafters("water-extractor", &rows(8));
        self.crafters("cryofluid-mixer", &rows(10));
        self.crafters("water-extractor", &rows(12));
        // A bridge refuses whatever lies the way it links: leave the first
        // gap downwards, clear of the mixers on both sides.
        self.boosted_hop("phase-conduit", 0.0, R, &[[7, 11], [10, 11], [10, 6]]);
        self.boosted_hop("phase-conduit", 0.0, R, &[[2, 11], [2, 6]]);
        // Both chains end at the same block.
        if let Some(t) = self.tiles.last_mut() {
            t.config = Some(Config {
                point: Some([8, 0]),
                ..Default::default()
            });
        }
        // The left inlet ends between the first mixers. The next bridge
        // passes the rest on to the third tier and the right mixers.
        // Whatever they leave joins the vault's own inlet.
        let left = (titanium + coolant - 30.0).clamp(BUS_MAX, 30.0);
        let inlet: &[_] = if full {
            &[[10, 15], [10, 13], [2, 13], [2, 10]]
        } else {
            &[[2, 13], [2, 10]]
        };
        self.feed("titanium", left, "north", inlet);
        self.boosted_hop(PHASE, left, R, &[[2, 9], [2, 7], [6, 7]]);
        self.p("router", 6, 6 + BASE);
        self.boosted_hop(SERPULO_BRIDGE, coolant, U, &[[7, 6], [7, 10]]);
        // This one also reaches the reconstructor, which returns the surplus
        // through the unloaders beside it.
        let y = if full { 15 } else { 13 };
        self.feed("titanium", 30.0, "north", &[[7, y], [7, 7], [14, 7]]);
    }

    /// Two more rows hold a fifth mixer and a seventh compressor.
    fn extra_rows(&mut self, oil: f64, coolant: f64) {
        // Its plastanium joins the belt; the one below shares titanium.
        self.crafters("plastanium-compressor", &[[14, 14]]);
        self.put("titanium-conveyor", 14, 13 + BASE, 1, 3, None, false);
        self.unloaders(Some("titanium"), &[[16, 14]]);
        self.routers([[11, 13], [11, 14], [12, 14], [13, 14]]);
        self.oil(oil * 4.0 / 7.0, 11, 15, "north");
        self.oil(oil * 3.0 / 7.0, 17, 13, "east");
        // The extractor under the mixer serves two.
        self.crafters("cryofluid-mixer", &[[3, 14]]);
        self.crafters("water-extractor", &[[5, 14]]);
        self.boosted_hop("phase-conduit", 0.0, R, &[[2, 14]]);
        if let Some(t) = self.tiles.last_mut() {
            t.config = Some(Config {
                point: Some([0, -3]),
                ..Default::default()
            });
        }
        self.boosted_belt("conveyor", "titanium", coolant / 5.0, "west", 0, 15, R);
        for x in [1, 2] {
            self.put("conveyor", x, 15 + BASE, 1, R, None, false);
        }
    }
}

/// `None` when the chain, its stock or its rate is not the module's.
pub fn domed_t4_pack(fed: &Fed, od: &Overdrive) -> Option<Lay> {
    if fed.why.truthy() || fed.products.len() != 1 || od.block != "overdrive-dome" || od.size != 3 {
        return None;
    }
    let (res, product) = fed.products.iter().next().map(|(k, v)| (k.clone(), v.clone()))?;
    let chain = fed.stages.last()?.lane.clone()?;
    let r = product.rate;
    if product.kind != "unit"
        || product.at_least
        || r > MODULE_RATE + 1e-9
        || !chain.iter().map(|s| s.size).eq([3, 3, 5, 7])
    {
        return None;
    }
    // Items one unit costs at a tier.
    let cost = |tier: usize, item: &str| {
        let s = &chain[tier];
        s.inputs.get(item).copied().unwrap_or(0.0) / s.unit_rate.unwrap_or(f64::NAN)
    };
    let mut pk = Pack {
        chain: chain.clone(),
        product_rate: r,
        product_kind: product.kind.clone(),
        product_at_least: false,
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
        edge_reach: true,
        trunk_y: 0,
        no_right_edge: false,
        rush: vec![],
        stuck: None,
    };
    pk.unit(0, 0, 2 + BASE, R);
    pk.unit(1, 3, 2 + BASE, R);
    pk.unit(2, 6, 1 + BASE, R);
    pk.unit(3, 11, BASE, R);
    let f = r * SLACK;

    // Silicon: four smelters below the last tier, three below the third.
    let si = f * (1..4).map(|i| cost(i, "silicon")).sum::<f64>() / 7.0;
    // The larger bank also covers what the smaller one cannot pass on.
    let right = (4.8 * si).min(15.0);
    let glass = r * (cost(0, "metaglass") + cost(2, "metaglass"));
    pk.put("vault", 13, -4 + BASE, 3, 0, None, false);
    pk.crafters("silicon-smelter", &[[11, -2], [16, -2], [11, -5], [16, -5]]);
    pk.unloaders(None, &[[12, -3], [16, -3], [15, -1]]);
    pk.unloaders(Some("silicon"), &[[13, -1]]);
    pk.feed("coal", right, "south", &[[1, -5], [13, -5]]);
    pk.feed("sand", 2.0 * right, "south", &[[3, -5], [15, -5]]);
    pk.put("vault", 6, -3 + BASE, 3, 0, None, false);
    pk.crafters("silicon-smelter", &[[9, -1], [9, -4], [4, -4]]);
    pk.crafters("kiln", &[[4, -1]]);
    pk.unloaders(None, &[[5, -2], [9, -2], [6, 0], [5, 1]]);
    pk.unloaders(Some("silicon"), &[[7, 0]]);
    // The smelters beside these bridges top up the larger vault with silicon.
    pk.boosted_hop(SERPULO_BRIDGE, 7.5, R, &[[5, -5], [9, -5], [10, -5], [14, -5]]);
    pk.feed("coal", 3.0 * si, "south", &[[6, -5], [6, -4]]);
    pk.feed("sand", 6.0 * si + SLACK * glass, "south", &[[8, -5], [8, -4]]);
    pk.boosted_belt("armored-conveyor", "lead", glass, "south", 7, -5, U);
    pk.put("armored-conveyor", 7, -4 + BASE, 1, U, None, false);

    // The starter has its own smelter; the press shares its coal.
    let base = f * cost(0, "silicon");
    pk.crafters("silicon-smelter", &[[0, 5]]);
    pk.crafters("graphite-press", &[[3, 5]]);
    // Armored: the smelter would dump silicon on a plain belt.
    pk.boosted_belt("armored-conveyor", "sand", 2.0 * base, "west", 0, 7, R);
    pk.put("armored-conveyor", 1, 7 + BASE, 1, 3, None, false);
    pk.feed(
        "coal",
        base + 2.0 * f * cost(1, "graphite"),
        "west",
        &[[0, -1], [2, -1], [2, 5]],
    );
    let mut second = false;
    for item in chain[0].inputs.keys().filter(|k| *k != "silicon") {
        let rate = f * cost(0, item);
        if item == "metaglass" {
            for (x, y, rot) in [(3, 0, L), (2, 0, U), (2, 1, U)] {
                pk.put("conveyor", x, y + BASE, 1, rot, None, false);
            }
        } else if second {
            pk.feed(item, rate, "west", &[[0, 0], [2, 0], [2, 1]]);
        } else {
            pk.boosted_belt("conveyor", item, rate, "west", 0, 1, R);
            // Armored, so the second item's bridge cannot spill into it.
            pk.put("armored-conveyor", 1, 1 + BASE, 1, U, None, false);
            second = true;
        }
    }

    // Vault, compressors and coolant above the chain.
    let titanium = f * (cost(3, "titanium") + cost(2, "titanium") + 2.0 * cost(3, "plastanium"));
    let oil = f * cost(3, "plastanium") * 15.0;
    let coolant = 6.75 * r * 40.0;
    pk.put("vault", 13, 8 + BASE, 3, 0, None, false);
    pk.top(titanium, oil, coolant, r > LOW_RATE + 1e-9);

    // The dome and its external fuel.
    let dome = pk.put(&od.block, 1, -4 + BASE, 3, 0, None, true);
    let mut feeds = vec![];
    for (i, (item, rate)) in od.fuel.iter().enumerate() {
        let y = -4 + i as i32;
        pk.boosted_belt("conveyor", item, rate * 1.1, "west", 0, y, R);
        feeds.push([0, y + BASE]);
    }
    let boosted: Vec<_> = pk
        .powered
        .iter()
        .copied()
        .filter(|&t| t != dome && !pk.tiles[t].block.starts_with("phase"))
        .map(|t| [pk.tiles[t].x, pk.tiles[t].y])
        .collect();
    let at = [pk.tiles[dome].x, pk.tiles[dome].y];
    let mut lay = finish_pack(pk, res, r)?;
    lay.ports.overdrive = Some(OverdrivePorts {
        at: vec![at],
        feeds: vec![feeds],
        targets: boosted,
        mult: od.mult,
        range: od.range,
        internal: None,
    });
    Some(lay)
}
