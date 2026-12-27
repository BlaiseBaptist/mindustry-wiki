//! One four-tier Serpulo chain at up to 1.5 units/min around a fueled
//! overdrive dome: 18x19 up to 1.3 units/min, 18x21 above.
//!
//! A bus cannot feed a boosted exponential reconstructor in little space, so
//! this module has none. A vault caps every item separately and cannot jam.
//! Crafters dump straight into the vault, belt or reconstructor they touch,
//! and boosted unloaders (27 items/s) take from vaults but never fill them.
//! - Below the last tier: a vault with four smelters.
//! - Below the third: a vault with two smelters, the kiln and the starter. Two more
//!   smelters stand in a row beside them, and unloaders pass their feeds along it.
//! - Above the last tier: a vault with six compressors.
//! - Top left: mixers between the extractors they touch.
//! - The full module adds two rows with a fifth mixer and a compressor.
//!
//! Whoever builds this connects every inlet by hand, so each item has at most one
//! part-full inlet and is shared inside.
//!
//! Without a dome the same plan sustains 0.63 units/min. Each feed then fits one
//! inlet, and the press, the fifth mixer and its extractor stand in the dome's place.
//!
//! With a dome the kiln's lead meters metaglass, and with it the finished units.
//! Without one coal does.

use super::*;
use crate::types::{Overdrive, OverdrivePorts};

/// Units per second one module sustains.
pub const MODULE_RATE: f64 = 1.5 / 60.0;
/// Up to here six compressors and four mixers suffice. Four mixers cool
/// 1.32 units/min at the dome's real uptime, so 4/3 would fall short.
const LOW_RATE: f64 = 1.3 / 60.0;
/// The same limits without a dome: seven compressors and five mixers, or six compressors.
pub const PLAIN_RATE: f64 = 0.63 / 60.0;
const PLAIN_LOW_RATE: f64 = 0.55 / 60.0;
/// The most lead one kiln takes. It does so until its vault is full of metaglass.
const KILN_LEAD: f64 = 2.0;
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

    /// Link the last placed bridge to one that another chain already placed.
    fn link_last(&mut self, to: [i32; 2]) {
        if let Some(t) = self.tiles.last_mut() {
            t.config = Some(Config {
                point: Some(to),
                ..Default::default()
            });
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
    fn top(&mut self, titanium: f64, oil: f64, coolant: f64, full: bool, domed: bool) {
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
            self.extra_rows(oil, domed);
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
        self.link_last([8, 0]);
        // The left inlet ends between the first mixers. The next bridge
        // passes the rest on to the third tier and the right mixers.
        // Whatever they leave joins the vault's own inlet.
        let left = if domed { (titanium + coolant - 30.0).clamp(BUS_MAX, 30.0) } else { titanium + coolant };
        self.feed("titanium", left, "north", &[[2, if full { 15 } else { 13 }], [2, 10]]);
        self.boosted_hop(PHASE, left, R, &[[2, 9], [2, 7], [6, 7]]);
        self.p("router", 6, 6 + BASE);
        self.boosted_hop(SERPULO_BRIDGE, coolant, U, &[[7, 6], [7, 10]]);
        // This one also reaches the reconstructor, which returns the surplus
        // through the unloaders beside it.
        if !domed {
            self.boosted_hop(PHASE, left, R, &[[7, 7], [14, 7]]);
        } else if full {
            // A belt takes the fifth mixer's share, and the next bridge the rest.
            // No bridge discharges back the way it came, so this one comes from the right.
            self.feed("titanium", 30.0, "north", &[[10, 15], [8, 15]]);
            self.put("conveyor", 7, 15 + BASE, 1, L, None, false);
            self.boosted_hop(PHASE, 30.0, R, &[[8, 14], [8, 7], [14, 7]]);
            // What the left inlet has left over joins it here.
            self.boosted_hop(PHASE, left, R, &[[7, 7]]);
            self.link_last([1, 0]);
        } else {
            self.feed("titanium", 30.0, "north", &[[7, 13], [7, 7], [14, 7]]);
        }
    }

    /// Two more rows hold a fifth mixer and a seventh compressor.
    fn extra_rows(&mut self, oil: f64, domed: bool) {
        // Its plastanium joins the belt; the one below shares titanium.
        self.crafters("plastanium-compressor", &[[14, 14]]);
        self.put("titanium-conveyor", 14, 13 + BASE, 1, 3, None, false);
        self.unloaders(Some("titanium"), &[[16, 14]]);
        self.routers([[11, 13], [11, 14], [12, 14], [13, 14]]);
        self.oil(oil * 4.0 / 7.0, 11, 15, "north");
        self.oil(oil * 3.0 / 7.0, 17, 13, "east");
        if !domed {
            return;
        }
        // The extractor under the mixer serves two.
        self.crafters("cryofluid-mixer", &[[5, 14]]);
        self.crafters("water-extractor", &[[3, 14]]);
        self.boosted_hop("phase-conduit", 0.0, R, &[[7, 14]]);
        self.link_last([0, -3]);
    }
}

/// `None` when the chain, its stock or its rate is not the module's.
pub fn t4_pack(fed: &Fed, dome: Option<&Overdrive>) -> Option<Lay> {
    if fed.why.truthy() || fed.products.len() != 1 || dome.is_some_and(|od| od.block != "overdrive-dome" || od.size != 3) {
        return None;
    }
    let (res, product) = fed.products.iter().next().map(|(k, v)| (k.clone(), v.clone()))?;
    let chain = fed.stages.last()?.lane.clone()?;
    let r = product.rate;
    if product.kind != "unit"
        || product.at_least
        || r > if dome.is_some() { MODULE_RATE } else { PLAIN_RATE } + 1e-9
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
    pk.unit(0, 3, -1 + BASE, U);
    pk.unit(1, 3, 2 + BASE, R);
    pk.unit(2, 6, 1 + BASE, R);
    pk.unit(3, 11, BASE, R);
    let f = r * SLACK;

    // Silicon: four smelters below the last tier. The vault below the third
    // takes everything else, and feeds the kiln, the starter and four more.
    let total = |item: &str| (0..4).map(|i| cost(i, item)).sum::<f64>();
    let glass = r * total("metaglass");
    pk.put("vault", 13, -4 + BASE, 3, 0, None, false);
    pk.crafters("silicon-smelter", &[[11, -2], [16, -2], [11, -5], [16, -5]]);
    pk.unloaders(None, &[[12, -3], [16, -3], [15, -1]]);
    pk.unloaders(Some("silicon"), &[[13, -1]]);
    pk.put("vault", 6, -3 + BASE, 3, 0, None, false);
    pk.crafters("kiln", &[[9, -1]]);
    // The last two have no vault: unloaders pass them what the one before has.
    pk.crafters("silicon-smelter", &[[9, -4], [4, -4], [2, -3], [0, -1]]);
    pk.unloaders(None, &[[9, -2], [5, -2], [4, -2], [2, -1], [6, 0]]);
    pk.unloaders(Some("silicon"), &[[7, 0]]);

    // Coal ends below the middle smelter of the row, which passes it to both others.
    // One bridge beside that end leads to each vault: a full one leaves the rest to the
    // other. A bridge never discharges back the way it came.
    // Without a dome coal meters the units: a stock of metaglass would take hours to
    // settle at these rates. The starter then needs its lead on top of all the kiln can
    // take: while it waits, the stocks fill and the module refuses coal it never gets back.
    let metered = if dome.is_some() { f } else { r };
    let coal = (metered * (total("silicon") + 2.0 * total("graphite") + total("coal"))).min(30.0);
    pk.boosted_hop(PHASE, coal, R, &[[0, -4], [2, -4]]);
    pk.port("coal", coal, 0, -4, "west");
    pk.boosted_hop(PHASE, coal, R, &[[2, -5], [7, -5], [7, -4]]);
    pk.boosted_hop(PHASE, coal, R, &[[3, -4], [3, -5], [13, -5]]);
    // The row's silicon needs its own way to the larger vault: when that is full of
    // silicon, a shared bridge would hold back the coal, and coal may meter the units.
    pk.boosted_hop(PHASE, 7.5, R, &[[1, -2], [1, -5], [5, -5], [14, -5]]);
    let sand = (2.0 * f * total("silicon") + SLACK * glass).min(30.0);
    if dome.is_none() {
        // One inlet ends between the smaller vault and the bridge to the larger one.
        pk.feed("sand", sand, "west", &[[0, 6], [1, 6], [1, -4], [8, -4]]);
        pk.boosted_hop(PHASE, sand, R, &[[8, -5], [15, -5]]);
    } else {
        // Each vault has its own sand inlet. The smaller vault's smelters also send
        // silicon to the larger one, so their inlet may have to carry nearly all of it.
        pk.feed("sand", 30.0, "south", &[[15, -5]]);
        pk.feed("sand", sand, "south", &[[8, -5], [8, -4]]);
    }
    let lead = r * total("lead") + if dome.is_some() { glass } else { KILN_LEAD };
    // Armored: the coal beside it would enter a plain belt.
    pk.boosted_belt("armored-conveyor", "lead", lead, "south", 6, -5, U);
    pk.put("armored-conveyor", 6, -4 + BASE, 1, U, None, false);

    // The press takes its coal from the last smelter in the row. The second
    // tier takes silicon from the third.
    pk.unloaders(None, &[[5, 5]]);
    pk.unloaders(Some("coal"), &[[2, 0]]);
    if dome.is_some() {
        pk.crafters("graphite-press", &[[3, 5]]);
        pk.boosted_hop(SERPULO_BRIDGE, 2.0 * f * total("graphite"), U, &[[2, 1], [2, 5]]);
    } else {
        pk.crafters("graphite-press", &[[1, 2]]);
        pk.put("conveyor", 2, 1 + BASE, 1, U, None, false);
        // The unloader beside the fifth mixer brings it the third tier's titanium. Conduits
        // bring it water, also from two extractors above, and take no cryofluid back.
        pk.crafters("cryofluid-mixer", &[[3, 5]]);
        pk.crafters("water-extractor", &[[0, 4]]);
        for (x, y, rot) in [(2, 5, R), (3, 7, 3), (4, 7, 3), (5, 7, L)] {
            pk.put("conduit", x, y + BASE, 1, rot, None, false);
        }
        pk.boosted_hop("phase-conduit", 0.0, R, &[[5, 6]]);
        pk.link_last([5, 0]);
    }

    // Vault, compressors and coolant above the chain.
    let titanium = f * (cost(3, "titanium") + cost(2, "titanium") + 2.0 * cost(3, "plastanium"));
    let oil = f * cost(3, "plastanium") * 15.0;
    let coolant = 6.75 * r * 40.0;
    pk.put("vault", 13, 8 + BASE, 3, 0, None, false);
    let low = if dome.is_some() { LOW_RATE } else { PLAIN_LOW_RATE };
    pk.top(titanium, oil, coolant, r > low + 1e-9, dome.is_some());
    let Some(od) = dome else {
        return finish_pack(pk, res, r);
    };

    // The dome and its external fuel, clear of the smelters. Armored: the coal
    // that ends beside it would enter a plain belt.
    let dome = pk.put(&od.block, 0, 2 + BASE, 3, 0, None, true);
    let mut feeds = vec![];
    for ((item, rate), (y, rot)) in od.fuel.iter().zip([(5, 3), (6, R)]) {
        pk.boosted_belt("armored-conveyor", item, rate * 1.1, "west", 0, y, rot);
        feeds.push([0, y + BASE]);
    }
    for y in [5, 6] {
        pk.put("armored-conveyor", 1, y + BASE, 1, 3, None, false);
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::pack_inlets::inlets_packed;
    use crate::types::FedProduct;

    fn module(starter: &[(&str, f64)], per_minute: f64, domed: bool) -> Option<Lay> {
        let tier = |block: &str, size, seconds: f64, costs: &[(&str, f64)]| Stage {
            block: block.into(),
            size,
            unit: true,
            unit_rate: Some(1.0 / seconds),
            inputs: costs.iter().map(|&(k, v)| (k.to_string(), v / seconds)).collect(),
            ..Default::default()
        };
        let mut fed = Fed::default();
        let mut last = tier("exponential-reconstructor", 7, 36.0, &[]);
        last.lane = Some(vec![
            tier("ground-factory", 3, 6.0, starter),
            tier("additive-reconstructor", 3, 4.0, &[("silicon", 40.0), ("graphite", 40.0)]),
            tier("multiplicative-reconstructor", 5, 12.0, &[("silicon", 130.0), ("titanium", 80.0), ("metaglass", 40.0)]),
            tier("exponential-reconstructor", 7, 36.0, &[("silicon", 850.0), ("titanium", 750.0), ("plastanium", 650.0)]),
        ]);
        fed.stages.push(last);
        let product = FedProduct { kind: "unit".into(), rate: per_minute / 60.0, ..Default::default() };
        fed.products.insert("unit".into(), product);
        let dome = Overdrive {
            block: "overdrive-dome".into(),
            size: 3,
            fuel: [("phase-fabric".to_string(), 0.2), ("silicon".to_string(), 0.2)].into_iter().collect(),
            ..Default::default()
        };
        t4_pack(&fed, domed.then_some(&dome))
    }

    #[test]
    fn every_item_enters_once() {
        let starters: [&[(&str, f64)]; 4] = [
            &[("silicon", 10.0), ("lead", 10.0)],
            &[("silicon", 8.0), ("coal", 10.0)],
            &[("silicon", 30.0), ("lead", 20.0), ("titanium", 20.0)],
            &[("silicon", 20.0), ("metaglass", 35.0)],
        ];
        for starter in starters {
            for (rate, size, domed) in [
                (0.75, [18, 19], true),
                (1.25, [18, 19], true),
                (1.5, [18, 21], true),
                (0.375, [18, 19], false),
                (0.5, [18, 19], false),
                (0.625, [18, 21], false),
            ] {
                let lay = module(starter, rate, domed).expect("layout");
                assert_eq!([lay.width, lay.height], size);
                assert!(inlets_packed(&lay), "{:?}", lay.ports.items);
            }
        }
    }
}
