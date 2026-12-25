//! One four-tier Serpulo chain at up to 1.5 units/min around a fueled
//! overdrive dome.
//!
//! A bus cannot feed a boosted exponential reconstructor in little space, so
//! this module has none. Vaults cap every item separately and cannot jam;
//! crafters dump straight into a vault or the reconstructor they touch, and
//! boosted unloaders (27 items/s) do the rest:
//! - below the last tier: a vault with four smelters;
//! - below the multiplicative: a vault with three smelters and the kiln;
//! - above the last tier: a vault with six compressors, and a seventh fed
//!   from the reconstructor's own titanium stock;
//! - top left: water extractors, then a row of cryofluid mixers.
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
const BASE: i32 = 6;
/// Fill the buffers a little faster than the units drain them.
const SLACK: f64 = 1.08;

impl Pack {
    /// Place a linked transport chain. Only its last block discharges, and
    /// it accepts nothing but the link. Every earlier block takes whatever a
    /// touching crafter or unloader offers, so keep those clear of both.
    fn hop(&mut self, block: &str, rate: f64, rot: i32, points: &[[i32; 2]]) {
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
        self.hop(block, rate, rot, points);
        self.port(res, rate, points[0][0], points[0][1], from);
    }

    /// A raw feed on a belt. Belts discharge only forwards.
    fn belt(&mut self, block: &str, res: &str, rate: f64, from: &str, x: i32, y: i32, rot: i32) {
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
    fn oil(&mut self, block: &str, rate: f64, points: &[[i32; 2]]) {
        // The low top is open to the north, the full one only to the east.
        let (from, rot) = if points[0][1] == 13 && points.len() == 1 { ("north", 3) } else { ("east", L) };
        self.hop(block, 0.0, rot, points);
        let [x, y] = points[0];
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
    /// Seven compressors and five mixers. The seventh compressor works from
    /// the reconstructor's titanium.
    fn full_top(&mut self, titanium: f64, oil: f64, coolant: f64) {
        self.crafters(
            "plastanium-compressor",
            &[[11, 7], [16, 7], [11, 10], [16, 10], [12, 12], [15, 12], [9, 7]],
        );
        self.unloaders(None, &[[12, 9], [16, 9], [10, 6]]);
        // Unfiltered, this would drain the compressors' titanium as well.
        self.unloaders(Some("plastanium"), &[[13, 7]]);
        self.feed(
            "titanium",
            (titanium * 6.0 / 7.0).min(30.0),
            "east",
            &[[17, 14], [14, 14], [14, 11]],
        );
        // Unloaders never load a vault. These sorters pass the upper pair's
        // plastanium down into it, and titanium from the inlet to either side.
        for x in [13, 15] {
            self.put("sorter", x, 11 + BASE, 1, 0, item_cfg(Some("plastanium")), false);
        }
        self.oil("liquid-router", oil * 2.0 / 7.0, &[[17, 9]]);
        self.oil("bridge-conduit", oil * 2.0 / 7.0, &[[17, 13], [14, 13]]);
        self.oil("phase-conduit", oil * 3.0 / 7.0, &[[17, 12], [10, 12], [10, 9]]);
        self.routers([[14, 12], [11, 9]]);

        // Cryofluid.
        for y in [9, 12] {
            self.crafters("water-extractor", &[[0, y], [2, y], [5, y], [7, y]]);
        }
        self.crafters("water-extractor", &[[15, 15]]);
        self.routers((0..9).map(|x| [x, 11]));
        self.routers([[4, 12], [4, 13]]);
        self.routers((1..14).map(|x| [x, 14]));
        self.crafters("cryofluid-mixer", &[[1, 15], [4, 15], [7, 15], [10, 15], [13, 15]]);
        self.unloaders(Some("titanium"), &[[3, 16], [6, 16], [9, 16], [12, 16]]);
        self.belt("conveyor", "titanium", coolant, "west", 0, 16, R);
        self.routers((1..14).map(|x| [x, 17]));
        self.hop("phase-conduit", 0.0, U, &[[14, 17], [14, 7]]);
    }

    /// Six compressors and four mixers, in four rows less. Every extractor
    /// touches its mixer, so water needs no pipes.
    fn low_top(&mut self, titanium: f64, oil: f64, coolant: f64) {
        self.crafters(
            "plastanium-compressor",
            &[[11, 7], [16, 7], [11, 10], [16, 10], [12, 12], [15, 12]],
        );
        self.unloaders(None, &[[13, 7], [13, 11], [15, 11]]);
        self.unloaders(Some("titanium"), &[[15, 7]]);
        // Unloaders never load a vault: belt the upper pair's plastanium in.
        // The armored half keeps the unloaders' titanium off the belt.
        self.put("conveyor", 14, 12 + BASE, 1, 3, None, false);
        self.put("armored-conveyor", 14, 11 + BASE, 1, 3, None, false);
        for (x, router) in [(11, 12), (17, 16)] {
            self.oil("liquid-router", oil / 2.0, &[[x, 13]]);
            self.hop("bridge-conduit", 0.0, L, &[[x, 12], [x, 9]]);
            self.routers([[router, 9]]);
        }

        let rows = |y: i32| [[0, y], [3, y], [5, y], [8, y]];
        self.crafters("water-extractor", &rows(8));
        self.crafters("cryofluid-mixer", &rows(10));
        self.crafters("water-extractor", &rows(12));
        // A bridge refuses whatever lies the way it links: leave the first
        // gap downwards, clear of the mixers on both sides.
        self.hop("phase-conduit", 0.0, R, &[[7, 11], [10, 11], [10, 6]]);
        self.hop("phase-conduit", 0.0, R, &[[2, 11], [2, 6]]);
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
        let left = coolant * 1.35 + titanium * 0.35;
        self.feed("titanium", left, "north", &[[2, 13], [2, 10]]);
        self.hop(PHASE, left, R, &[[2, 9], [2, 7], [6, 7]]);
        self.p("router", 6, 6 + BASE);
        self.hop(SERPULO_BRIDGE, coolant, U, &[[7, 6], [7, 10]]);
        // This one also reaches the reconstructor, which returns the surplus
        // through the unloaders beside it.
        self.feed("titanium", 30.0, "north", &[[7, 13], [7, 7], [14, 7]]);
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
    };
    pk.unit(0, 0, 2 + BASE, R);
    pk.unit(1, 3, 2 + BASE, R);
    pk.unit(2, 6, 1 + BASE, R);
    pk.unit(3, 11, BASE, R);
    let f = r * SLACK;
    let bulk = |x: f64| x.min(30.0);

    // Silicon: four smelters below the last tier, three below the third.
    let si = f * (1..4).map(|i| cost(i, "silicon")).sum::<f64>() / 7.0;
    // The larger bank also covers what the smaller one cannot pass on.
    let right = (4.8 * si).min(15.0);
    let glass = r * (cost(0, "metaglass") + cost(2, "metaglass"));
    pk.put("vault", 13, -4 + BASE, 3, 0, None, false);
    pk.crafters("silicon-smelter", &[[11, -2], [16, -2], [11, -5], [16, -5]]);
    pk.unloaders(None, &[[12, -3], [16, -3], [15, -1]]);
    pk.unloaders(Some("silicon"), &[[13, -1]]);
    pk.feed("coal", right, "south", &[[13, -6], [13, -5]]);
    pk.feed("sand", 2.0 * right, "south", &[[15, -6], [15, -5]]);
    pk.feed(
        "titanium",
        bulk(f * (cost(3, "titanium") + cost(2, "titanium") + 2.0 * cost(3, "plastanium") / 7.0)),
        "south",
        &[[14, -6], [14, -1]],
    );
    pk.put("vault", 6, -3 + BASE, 3, 0, None, false);
    pk.crafters("silicon-smelter", &[[9, -1], [9, -4], [4, -4]]);
    pk.crafters("kiln", &[[4, -1]]);
    pk.unloaders(None, &[[5, -2], [9, -2], [6, 0], [5, 1]]);
    pk.unloaders(Some("silicon"), &[[7, 0]]);
    // The smelter beside this bridge tops up the larger vault with silicon.
    pk.hop(SERPULO_BRIDGE, 7.5, R, &[[10, -5], [14, -5]]);
    pk.feed("coal", 3.0 * si, "south", &[[6, -6], [6, -4]]);
    pk.feed("sand", 6.0 * si + SLACK * glass, "south", &[[8, -6], [8, -4]]);
    pk.belt("armored-conveyor", "lead", glass, "south", 7, -6, U);
    for y in [-5, -4] {
        pk.put("armored-conveyor", 7, y + BASE, 1, U, None, false);
    }

    // The starter has its own smelter; the press shares its coal.
    let base = f * cost(0, "silicon");
    pk.crafters("silicon-smelter", &[[0, 5]]);
    pk.crafters("graphite-press", &[[3, 5]]);
    // Armored: the smelter would dump silicon on a plain belt.
    pk.belt("armored-conveyor", "sand", 2.0 * base, "west", 0, 7, R);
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
            pk.belt("conveyor", item, rate, "west", 0, 1, R);
            // Armored, so the second item's bridge cannot spill into it.
            pk.put("armored-conveyor", 1, 1 + BASE, 1, U, None, false);
            second = true;
        }
    }

    // Vault, compressors and coolant above the chain.
    let titanium = f * cost(3, "plastanium") * 2.0;
    let oil = f * cost(3, "plastanium") * 15.0;
    let coolant = 6.75 * r * 40.0;
    pk.put("vault", 13, 8 + BASE, 3, 0, None, false);
    if r <= LOW_RATE + 1e-9 {
        pk.low_top(titanium, oil, coolant);
    } else {
        pk.full_top(titanium, oil, coolant);
    }

    // The dome and its external fuel.
    let dome = pk.put(&od.block, 1, -4 + BASE, 3, 0, None, true);
    let mut feeds = vec![];
    for (i, (item, rate)) in od.fuel.iter().enumerate() {
        let y = -4 + i as i32;
        pk.belt("conveyor", item, rate * 1.1, "west", 0, y, R);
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
