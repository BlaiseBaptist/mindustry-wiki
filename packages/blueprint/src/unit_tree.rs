//! `unitTreePack(fed)` and its helper `wireUnitBanks` (gen/blueprint.js ~7132–7797).
//!
//! The JS closes over a pile of local state (`tiles`, `occ`, `powered`, `put`, ...); here that state
//! is the [`Pack`] struct and the closures are its methods. Tiles are referred to by index into
//! `Pack::tiles` (the JS holds tile objects in `powered`, `outlets`, job lists and the board).

mod dense;
mod domed;
mod domed_t4;
pub(crate) use domed::{domed_copies, domed_t5, open_copies, open_t5};
pub(crate) use domed_t4::{domed_t4_pack, MODULE_RATE};

use std::collections::{HashMap, HashSet};

use indexmap::{IndexMap, IndexSet};
use serde_json::Value;

use crate::pack_inlets::single_inlets;
use crate::consts::{BUS_MAX, DIRS, L, MAX_LINKS, PHASE, R, RANGE, SCHEM_MAX, SERPULO_BRIDGE, SIDES, U};
use crate::fixtures::{arg, encode, undefined};
use crate::js::{self, Truthy};
use crate::registry::Outcome;
use crate::shared::{append, belt_for, tag_rate, unit_capacity};
use crate::types::{Config, Fed, FedProduct, Lay, Port, Ports, ProductPort, Stage, Tile};

#[path = "unit_cooling.rs"]
mod cooling;

pub(crate) mod exponentials;

/// A power-tree search step: cell, first step of its chain, and the source tile.
type Step = (i32, i32, Option<(i32, i32, usize)>, usize);

/// A bridge job (`{from, to, item}` in banks/starters, `{to, item, speed}` in raws).
#[derive(Clone)]
struct Job {
    from: Option<Vec<usize>>,
    to: usize,
    item: String,
    speed: Option<f64>,
    /// Index of this job's port in `items[item]` (the JS shares the object with `items`).
    port: Option<usize>,
    belts: Vec<usize>,
    /// 0 = starters, 1 = banks, 2 = raws.
    list: u8,
}

/// unitTreePack's local state.
#[derive(Clone)]
struct Pack {
    chain: Vec<Stage>,
    product_rate: f64,
    product_kind: String,
    product_at_least: bool,
    product_naval: Option<bool>,
    tiles: Vec<Tile>,
    occ: HashSet<i32>,
    powered: Vec<usize>,
    outlets: Vec<ProductPort>,
    items: IndexMap<String, Vec<Port>>,
    liquids: IndexMap<String, Vec<Port>>,
    width: i32,
    height: i32,
    valid: bool,
    jobs: Vec<Job>,
    /// `jobs = starters` has been executed.
    to_starters: bool,
    /// Jobs to wire before all others, because an earlier try left them no path.
    rush: Vec<usize>,
    /// The job that found no path.
    stuck: Option<usize>,
    /// Y coordinate of the payload trunk (for `wire_unit_banks` side-edge limit).
    trunk_y: i32,
    /// Omit right-edge inlets (when an on-site block is placed to the right).
    no_right_edge: bool,
    /// Measure laser range to a block's edge, as the game does, not its center.
    edge_reach: bool,
}

fn cell(x: i32, y: i32) -> i32 {
    x + y * SCHEM_MAX
}

fn item_cfg(item: Option<&str>) -> Option<Config> {
    item.map(|i| Config {
        item: Some(i.to_string()),
        ..Default::default()
    })
}

/// `a > b` where `a` may be `undefined` (always false then).
fn gt(a: Option<f64>, b: f64) -> bool {
    a.is_some_and(|a| a > b)
}

impl Pack {
    fn new(chain: Vec<Stage>, product: &FedProduct) -> Pack {
        Pack {
            chain,
            product_rate: product.rate,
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
            rush: vec![],
            stuck: None,
            trunk_y: 0,
            no_right_edge: false,
            edge_reach: false,
        }
    }

    /// A shared T1–T3 spine supplies two half-rate T4 exits. Meter the
    /// branches separately: a payload router alone need not split evenly.
    fn twin_exponentials(&mut self) -> Option<()> {
        let rate = self.product_rate;
        let base = self.unit(0, 13, 14, U);
        let add = self.unit(1, 13, 17, U);
        let mul = self.unit(2, 12, 20, U);
        self.put("payload-router", 13, 25, 3, 0, None, false);
        self.to_starters = true;
        for (i, to) in [base, add, mul].into_iter().enumerate() {
            let stage = &self.chain[i];
            let batches = rate / stage.unit_rate?;
            for (item, amount) in stage.inputs.clone() {
                let speed = amount * batches;
                let source = match item.as_str() {
                    "silicon" => {
                        let sm = self.machine("silicon-smelter", 11, 3 + 5 * i as i32);
                        self.raw(sm, "coal", speed);
                        self.raw(sm, "sand", speed * 2.0);
                        sm
                    }
                    "graphite" => {
                        let press = self.machine("graphite-press", 16, 4);
                        self.raw(press, "coal", speed * 2.0);
                        press
                    }
                    "metaglass" => {
                        let kiln = self.machine("kiln", 15, 12);
                        self.raw(kiln, "lead", speed);
                        self.raw(kiln, "sand", speed);
                        kiln
                    }
                    _ => {
                        self.raw(to, &item, speed);
                        continue;
                    }
                };
                self.send(&[source], to, &item);
            }
        }
        self.to_starters = false;
        for right in [false, true] {
            let left = |dx, size| if right { 29 - dx - size } else { dx };
            let x = |dx| left(dx, 1);
            let pair = |dx| left(dx, 2);
            let dir = if right { R } else { L };
            let inward = if right { L } else { R };
            for dx in [7, 10] {
                self.put("payload-conveyor", left(dx, 3), 25, 3, dir, None, false);
            }
            let t4 = self.unit(3, left(0, 7), 23, dir);
            let branch = rate / 2.0;
            self.raw(t4, "titanium", branch * 750.0);
            let mut si = vec![];
            let mut plastic = vec![];
            for i in 0..4 {
                let dx = 2 * i;
                si.push(self.machine("silicon-smelter", pair(dx), 1));
                let silicon = branch * 850.0 / 4.0;
                self.inlet("coal", silicon, x(dx), 0, U);
                self.inlet("sand", silicon * 2.0, x(dx + 1), 0, U);
                let y = 5 + 3 * (i / 2);
                plastic.push(self.machine("plastanium-compressor", pair(1 + 3 * (i % 2)), y));
                if i % 2 == 0 {
                    self.inlet("titanium", branch * 650.0, x(0), y, inward);
                } else {
                    self.unload(x(3), y, Some("titanium"));
                }
            }
            self.cold(x(0), 7, inward, branch * 650.0 * 15.0, "oil");
            for dx in 1..=5 {
                self.p("liquid-router", x(dx), 7);
            }
            self.send(&si, t4, "silicon");
            self.send(&plastic, t4, "plastanium");

            // Two extractor rows feed the three mixers directly below each exit.
            for dx in [0, 3, 6] {
                self.machine("cryofluid-mixer", pair(dx), 21);
                for y in [15, 18] {
                    self.machine("water-extractor", pair(dx), y);
                }
            }
            // Store titanium between payloads: the mixers need 1.5/s during
            // a build but average only 1.25/s (30 cryofluid/s) per branch.
            let buffer = self.put("container", pair(9), 21, 2, 0, None, false);
            self.unload(x(8), 21, Some("titanium"));
            self.raw(buffer, "titanium", 1.25);
            for dx in [2, 5] {
                self.unload(x(dx), 21, Some("titanium"));
                for y in [18, 19] {
                    self.p("liquid-router", x(dx), y);
                }
            }
            for dx in 0..8 {
                for y in [17, 20] {
                    self.p("liquid-router", x(dx), y);
                }
            }
        }
        Some(())
    }

    /// Coordinates here refer to the lower left, not the tile anchor.
    fn put(&mut self, block: &str, x: i32, y: i32, size: i32, rot: i32, config: Option<Config>, power: bool) -> usize {
        for i in x..x + size {
            for j in y..y + size {
                if self.occ.contains(&cell(i, j)) || i < 0 || j < 0 {
                    self.valid = false;
                }
                self.occ.insert(cell(i, j));
            }
        }
        self.width = self.width.max(x + size);
        self.height = self.height.max(y + size);
        let a = js::floor_div(size - 1, 2);
        let mut t = Tile::new(block, x + a, y + a, rot, size);
        t.config = config;
        self.tiles.push(t);
        let idx = self.tiles.len() - 1;
        if power {
            self.powered.push(idx);
        }
        idx
    }

    fn p(&mut self, block: &str, x: i32, y: i32) -> usize {
        self.put(block, x, y, 1, 0, None, false)
    }

    fn machine(&mut self, block: &str, x: i32, y: i32) -> usize {
        let size = if block == "surge-smelter" { 3 } else { 2 };
        self.put(block, x, y, size, 0, None, block != "graphite-press")
    }

    fn unload(&mut self, x: i32, y: i32, item: Option<&str>) -> usize {
        self.put("unloader", x, y, 1, 0, item_cfg(item), false)
    }

    fn unit(&mut self, i: usize, x: i32, y: i32, rot: i32) -> usize {
        let (block, size, unit_config) = {
            let s = &self.chain[i];
            (s.block.clone(), s.size, s.unit_config.clone())
        };
        let config = if unit_config.truthy() {
            Some(Config {
                unit: unit_config,
                ..Default::default()
            })
        } else {
            None
        };
        let t = self.put(&block, x, y, size, rot, config, true);
        if i == self.chain.len() - 1 {
            let a = (size as f64 - 1.0) / 2.0;
            let (tx, ty) = (self.tiles[t].x, self.tiles[t].y);
            let r = rot as usize;
            self.outlets.push(ProductPort {
                at: [tx, ty],
                mark: [
                    (tx as f64 + a * DIRS[r][0] as f64) as i32,
                    (ty as f64 + a * DIRS[r][1] as f64) as i32,
                ],
                side: SIDES[r].to_string(),
                kind: self.product_kind.clone(),
                rate: self.product_rate,
                at_least: Some(self.product_at_least),
                naval: self.product_naval,
                ..Default::default()
            });
        }
        t
    }

    fn inlet(&mut self, res: &str, rate: f64, x: i32, y: i32, rot: i32) {
        let t = self.put(belt_for(rate), x, y, 1, rot, None, false);
        let (tx, ty, block) = (self.tiles[t].x, self.tiles[t].y, self.tiles[t].block.clone());
        append(
            &mut self.items,
            res.to_string(),
            Port {
                at: [tx, ty],
                rate,
                from: SIDES[((rot + 2) % 4) as usize].to_string(),
                block,
            },
        );
    }

    fn route(&mut self, points: &[[i32; 2]], speed: f64, raw: Option<&str>) {
        let phase = speed > BUS_MAX
            || points
                .iter()
                .enumerate()
                .any(|(i, [x, y])| i > 0 && (x - points[i - 1][0]).abs() + (y - points[i - 1][1]).abs() > 4);
        for (i, &[x, y]) in points.iter().enumerate() {
            let config = points.get(i + 1).map(|p| Config {
                point: Some([p[0] - x, p[1] - y]),
                ..Default::default()
            });
            let t = self.put(if phase { PHASE } else { SERPULO_BRIDGE }, x, y, 1, U, config, phase);
            tag_rate(&mut self.tiles[t], Some(speed));
            if i == 0 {
                if let Some(raw) = raw {
                    let block = self.tiles[t].block.clone();
                    append(
                        &mut self.items,
                        raw.to_string(),
                        Port {
                            at: [x, y],
                            rate: speed,
                            from: "south".to_string(),
                            block,
                        },
                    );
                }
            }
        }
    }

    fn raw(&mut self, to: usize, item: &str, speed: f64) {
        self.jobs.push(Job {
            from: None,
            to,
            item: item.to_string(),
            speed: Some(speed),
            port: None,
            belts: vec![],
            list: 2,
        });
    }

    fn send(&mut self, from: &[usize], to: usize, item: &str) {
        let list = if self.to_starters { 0 } else { 1 };
        self.jobs.push(Job {
            from: Some(from.to_vec()),
            to,
            item: item.to_string(),
            speed: None,
            port: None,
            belts: vec![],
            list,
        });
    }

    fn cold(&mut self, x: i32, y: i32, rot: i32, rate: f64, liquid: &str) {
        self.put("pulse-conduit", x, y, 1, rot, None, false);
        append(
            &mut self.liquids,
            liquid.to_string(),
            Port {
                at: [x, y],
                from: SIDES[((rot + 2) % 4) as usize].to_string(),
                block: "pulse-conduit".to_string(),
                rate,
            },
        );
    }

    /// One oil manifold serves both sides. Each titanium inlet feeds
    /// the first compressor, then filtered unloaders balance its column.
    fn compressors(&mut self, x: i32, second: i32) -> Vec<Vec<usize>> {
        self.cold(x + 5, 0, U, 90.0, "oil");
        for y in 1..=7 {
            self.p("liquid-router", x + 5, y);
        }
        let mut out = vec![];
        for (i, n) in [3, second].into_iter().enumerate() {
            let dx = x + if i > 0 { 6 } else { 3 };
            self.inlet("titanium", n as f64 * 2.0, dx, 0, U);
            let mut col = vec![];
            for k in 0..n {
                let t = self.machine("plastanium-compressor", dx, 1 + k * 3);
                if k > 0 {
                    self.unload(dx, 3 * k, Some("titanium"));
                }
                col.push(t);
            }
            out.push(col);
        }
        out
    }

    fn trunk(&mut self, center: i32, y: i32, reach: i32, tap: &dyn Fn(i32) -> bool) {
        for i in -reach..=reach {
            let turn = i == 0 || i.abs() == reach;
            let block = if tap(i.abs()) {
                "payload-router"
            } else {
                "payload-conveyor"
            };
            self.put(
                block,
                center - 1 + 3 * i,
                y,
                3,
                if turn {
                    U
                } else if i < 0 {
                    L
                } else {
                    R
                },
                None,
                false,
            );
        }
    }
}

fn raw_rate(fed: &Fed, k: &str) -> f64 {
    // `fed.raw.lead` of a missing key is undefined: NaN in arithmetic.
    fed.raw.get(k).copied().unwrap_or(f64::NAN)
}

/// `unitTreePack(fed)`: a combined payload tree for one unit lane. `None` is `undefined`.
///
/// Stock Serpulo payload lanes. Build from the mouths back: all exits are
/// on an outside face, and every new branch starts with a full 3x3 throat.
pub fn unit_tree_pack(fed: &Fed) -> Option<Lay> {
    if fed.stages.last()?.lane.as_ref()?.len() == 5 {
        let mut best: Option<Lay> = None;
        for trunk in [35, 36, 37, 38, 39, 40] {
            if let Some(l) = dense::pack_12w_compact(fed, dense::Shelf { phase: 10, surge: 18, silicon: 23, trunk }).and_then(single_inlets) {
                if best.as_ref().is_none_or(|b| l.width * l.height < b.width * b.height) {
                    best = Some(l);
                }
                break;
            }
        }
        if let Some(l) = pack(fed, dense::Shelf { phase: 10, surge: 20, silicon: 26, trunk: 39 }).and_then(single_inlets) {
            if best.as_ref().is_none_or(|b| l.width * l.height < b.width * b.height) {
                best = Some(l);
            }
        }
        if best.is_some() {
            return best;
        }
    }
    pack(fed, dense::Shelf { phase: 13, surge: 23, silicon: 29, trunk: 44 }).and_then(single_inlets)
}
fn pack(fed: &Fed, shelf: dense::Shelf) -> Option<Lay> {
    if fed.why.truthy() || fed.products.len() != 1 {
        return None;
    }
    let (res, product) = fed.products.iter().next().map(|(k, v)| (k.clone(), v))?;
    let chain = fed.stages.last()?.lane.clone()?;
    if product.kind != "unit"
        || fed
            .stages
            .iter()
            .any(|s| s.needs_erekir || s.generation.truthy() || s.random)
    {
        return None;
    }
    // Match the entire stock chain, including the source of coolant.
    // Never substitute a bank for an imported intermediate.
    let upgrades = [
        "additive-reconstructor",
        "multiplicative-reconstructor",
        "exponential-reconstructor",
        "tetrative-reconstructor",
    ];
    if chain.is_empty()
        || !["ground-factory", "air-factory", "naval-factory"].contains(&chain[0].block.as_str())
        || chain
            .iter()
            .enumerate()
            .any(|(i, s)| s.needs_erekir || (i > 0 && upgrades.get(i - 1).is_none_or(|u| s.block != *u)))
    {
        return None;
    }
    let mut stock: Vec<String> = fed.stages[..fed.stages.len() - 1]
        .iter()
        .map(|s| s.block.clone())
        .collect();
    js::sort_strings(&mut stock);
    let stock = stock.join(",");
    let count = |s: &Stage| (product.rate / unit_capacity(s) - 1e-9).ceil();
    let n = count(&chain[0]);
    let clen = chain.len();
    let c0_unit = chain[0].unit_config.clone();

    let mut pk = Pack::new(chain.clone(), product);
    let stage_run = |out: &str| fed.stages.iter().find(|s| s.out == out).and_then(|s| s.run);

    if clen == 1 && c0_unit.as_deref() == Some("dagger") && stock == "silicon-smelter" && n <= 16.0 {
        // A single unloader between a pair compares the two inventories.
        // Independent unloaders would let the first factory take both feeds.
        let mut i = 0.0;
        while i < n {
            let ii = i as i32;
            let x = ii * 4;
            let share = js::min2(2.0, n - i) / n;
            pk.unit(0, x, 0, 3);
            if i + 1.0 < n {
                pk.unit(0, x + 4, 0, 3);
            }
            pk.unload(x + 3, 2, None);
            pk.put("container", x + 2, 3, 2, 0, None, false);
            pk.inlet("lead", raw_rate(fed, "lead") * share, x + 2, 5, 3);
            pk.machine("silicon-smelter", x + 4, 3);
            pk.inlet("sand", raw_rate(fed, "sand") * share, x + 4, 5, 3);
            pk.inlet("coal", raw_rate(fed, "coal") * share, x + 5, 5, 3);
            i += 2.0;
        }
    } else if clen == 2 && (res == "poly" || res == "horizon") && stock == "graphite-press,silicon-smelter" {
        // The graphite presses flank the output store. Short bridges take
        // coal past the silicon smelters without collecting their output.
        if res == "poly" {
            // Reserve a 45 s batch window for Mono plus the handoff to Poly.
            // Mirror a second shelf around a two-tile inlet aisle if necessary.
            let lanes_f = js::max2(n, (product.rate * 45.0 - 1e-9).ceil());
            if lanes_f > 20.0 || gt(stage_run("graphite"), 2.0 * lanes_f + 1e-9) {
                return None;
            }
            let lanes = lanes_f as i32;
            let columns = if lanes > 10 {
                (lanes_f / 2.0).ceil() as i32
            } else {
                lanes
            };
            for i in 0..lanes {
                let x = (i % columns) * 6;
                let flip = i >= columns;
                let y = |row: i32, size: i32| {
                    if flip {
                        13 - row - size
                    } else {
                        row + if lanes > columns { 15 } else { 0 }
                    }
                };
                let dir = if flip { 3 } else { U };
                pk.put("container", x + 2, y(1, 2), 2, 0, None, false);
                pk.inlet("coal", raw_rate(fed, "coal") / lanes_f, x + 2, y(0, 1), dir);
                pk.inlet("sand", raw_rate(fed, "sand") / lanes_f, x + 3, y(0, 1), dir);
                if lanes > columns {
                    for dx in [2, 3] {
                        pk.occ.insert(cell(x + dx, y(-1, 1)));
                    }
                }
                for dx in [0, 5] {
                    let left = dx == 0;
                    pk.unload(x + if left { 1 } else { 4 }, y(1, 1), Some("coal"));
                    pk.route(&[[x + dx, y(1, 1)], [x + dx, y(5, 1)]], 0.0, None);
                    pk.machine("graphite-press", x + if left { 0 } else { 4 }, y(6, 2));
                    pk.machine("silicon-smelter", x + if left { 1 } else { 3 }, y(4, 2));
                    pk.unload(x + if left { 2 } else { 3 }, y(3, 1), None);
                    pk.unload(x + if left { 2 } else { 3 }, y(8, 1), None);
                }
                pk.put("container", x + 2, y(6, 2), 2, 0, None, false);
                pk.unit(0, x, y(9, 3), R);
                pk.unit(1, x + 3, y(9, 3), dir);
                pk.inlet(
                    "lead",
                    raw_rate(fed, "lead") / lanes_f,
                    x,
                    y(12, 1),
                    if flip { U } else { 3 },
                );
            }
        } else {
            let lanes_f = js::max2(n, (stage_run("silicon").unwrap_or(f64::NAN) / 2.0 - 1e-9).ceil());
            if lanes_f > 8.0 || gt(stage_run("graphite"), 3.0 * lanes_f + 1e-9) {
                return None;
            }
            for i in 0..lanes_f as i32 {
                let x = 8 * i;
                pk.put("vault", x + 2, 1, 3, 0, None, false);
                pk.inlet("coal", raw_rate(fed, "coal") / lanes_f, x + 2, 0, U);
                pk.inlet("sand", raw_rate(fed, "sand") / lanes_f, x + 4, 0, U);

                pk.machine("silicon-smelter", x + 2, 5);
                pk.machine("silicon-smelter", x + 4, 5);
                pk.unload(x + 2, 4, None);
                pk.unload(x + 4, 4, None);
                pk.unload(x + 1, 2, Some("coal"));
                pk.unload(x + 5, 2, Some("coal"));
                pk.route(&[[x, 2], [x, 5]], 0.0, None);
                pk.machine("graphite-press", x, 6);
                pk.unload(x, 8, Some("coal"));
                pk.machine("graphite-press", x, 9);
                pk.route(&[[x + 6, 2], [x + 6, 6]], 0.0, None);
                pk.machine("graphite-press", x + 5, 7);
                pk.put("vault", x + 2, 7, 3, 0, None, false);
                pk.unload(x + 2, 10, None);
                pk.unload(x + 3, 10, None);
                pk.unit(0, x, 11, R);
                pk.unit(1, x + 3, 11, U);
            }
        }
    } else if clen == 3
        && res == "fortress"
        && count(&chain[2]) == 2.0
        && product.rate <= 1.0 / 30.0 + 1e-9
        && n == 1.0
        && stock == "graphite-press,kiln,silicon-smelter"
    {
        // One starter chain supplies two outward-facing T3s. Their separate
        // titanium feeds meter the branches; allow the starter a batch reserve.
        let r = product.rate;
        pk.unit(0, 7, 2, U);
        pk.unit(1, 7, 5, U);
        pk.put("payload-router", 7, 8, 3, 0, None, false);
        pk.put("vault", 3, 3, 3, 0, None, false);
        pk.unload(6, 4, None);
        pk.unload(6, 5, None);
        pk.inlet("lead", r * 12.0, 7, 1, U);
        for x in [2, 4] {
            pk.machine("silicon-smelter", x, 1);
            pk.inlet("coal", r * 40.0, x, 0, U);
            pk.inlet("sand", r * 80.0, x + 1, 0, U);
        }
        for y in [3, 5] {
            pk.machine("graphite-press", 1, y);
            pk.inlet("coal", r * 40.0, 0, y, R);
        }
        for right in [false, true] {
            pk.unit(2, if right { 10 } else { 2 }, 7, if right { R } else { L });
            let x = if right { 12 } else { 1 };
            let k = if right { 10 } else { 5 };
            pk.machine("kiln", k, 12);
            pk.inlet("sand", r * 20.0, k, 14, 3);
            pk.inlet("lead", r * 20.0, k + 1, 14, 3);
            pk.put("container", x + 1, 15, 2, 0, None, false);
            for i in [0, 1] {
                pk.machine("silicon-smelter", x + 2 * i, 12);
                pk.unload(x + 1 + i, 14, None);
            }
            pk.inlet("coal", r * 65.0, x + 1, 17, 3);
            pk.inlet("sand", r * 130.0, x + 2, 17, 3);
        }
        pk.inlet("titanium", r * 40.0, 10, 6, U);
        pk.route(&[[6, 0], [6, 6]], r * 40.0, Some("titanium"));
    } else {
        // Water extractors and mixers join the strip as one block on its right.
        let cools = stock == "cryofluid-mixer,graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter,water-extractor";
        // Size each bank for one T5 per 300 seconds, including transfer slack,
        // or 270 seconds beside a cooling block, with a third T5 compressor.
        // The centered starter strip needs at least three 12-tile banks.
        let cycle = if cools { 270.0 } else { 300.0 };
        let mut banks = (product.rate * cycle - 1e-9).ceil() as i32;
        if cools {
            // Slower banks still take less room than separate copies.
            banks = banks.max(3);
        }
        let cooled = cools && cooling::fits(banks, product.rate);
        // Other starters retain their existing full-size profile only.
        let supported = cooled || match res.as_str() {
            "reign" | "toxopid" => true,
            "corvus" | "eclipse" | "oct" | "omura" | "navanax" => (product.rate * 60.0 - 1.0).abs() < 1e-8,
            _ => false,
        };
        // Keep the narrow lower tiers separate from the wide banks:
        // route their pickups first, then the raw feeds, then the collectors.
        // Only these starters sustained both outlets at nominal rate in Sim.
        let twins = clen == 4
            && count(&chain[3]) == 2.0
            && ["scepter", "antumbra", "aegires"].contains(&res.as_str())
            && chain.iter().map(|s| s.size).eq([3, 3, 5, 7])
            && (product.rate * 90.0 - 1.0).abs() < 1e-9
            && stock == "cryofluid-mixer,graphite-press,kiln,plastanium-compressor,silicon-smelter,water-extractor";
        if twins {
            pk.twin_exponentials()?;
        } else if clen == 5
            && (3..=5).contains(&banks)
            && count(&chain[4]) <= banks as f64
            && supported
            && (cooled || stock == "graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter")
        {
            // Only these T4 payloads fit the router's three-tile limit. Pair
            // the outer banks symmetrically when there are at least four.
            // The three-bank strip has a direct T4 under each T5.
            let split = banks >= 4 && ["scepter", "arkyid", "vela"].contains(&chain[3].out.as_str());
            let bank_rate = product.rate / banks as f64;
            let fast = js::max2(1.0, bank_rate * 300.0);
            let cut = 44 - shelf.trunk;
            if cooled && cut != 0 {
                return None;
            }
            let mut branches: HashMap<i32, usize> = HashMap::new();
            for j in 0..banks {
                let x = 12 * j;
                let shared = split && (j < 2 || j >= banks - 2);
                let tx = if shared {
                    if j < 2 {
                        11
                    } else {
                        12 * (banks - 1) - 1
                    }
                } else {
                    x + 5
                };
                let t5 = pk.unit(4, x + 1, 54 - cut, U);
                if let std::collections::hash_map::Entry::Vacant(e) = branches.entry(tx) {
                    let t4 = pk.unit(3, tx - 3, 47 - cut, U);
                    e.insert(t4);
                    pk.raw(t4, "titanium", if shared { 7.0 } else { 5.0 });
                    if shared {
                        pk.put("payload-router", tx - 1, 54 - cut, 3, 0, None, false);
                    }
                }
                let t4 = branches[&tx];
                let short_riser = shared && (j == 0 || j == banks - 2);
                if !cooled {
                    pk.cold(
                        x + if shared { 11 } else { 10 },
                        62 - cut,
                        3,
                        if short_riser { 210.0 } else { 270.0 },
                        "cryofluid",
                    );
                }
                // Beside the cooling block, a phase conduit is the last riser.
                let hop = cooled && j == banks - 1;
                if shared && !hop {
                    pk.p("liquid-router", x + 10, 61 - cut);
                }
                let mut y = 61 - cut;
                while !hop && y >= if short_riser { 58 - cut } else { 53 - cut } {
                    pk.p("liquid-router", x + if shared { 11 } else { 10 }, y);
                    y -= 1;
                }
                if !short_riser {
                    let mut dx = if shared && !hop { 10 } else { 9 };
                    while dx >= if shared { 3 } else { 9 } {
                        pk.p("liquid-router", x + dx, 53 - cut);
                        dx -= 1;
                    }
                    if !shared {
                        pk.p("liquid-router", x + 9, 52 - cut);
                    }
                }
                if cooled {
                    let comp = pk.compressors(x, if fast > 1.0 + 1e-9 { 3 } else { 2 });
                    let (lower, upper) = (comp[0].clone(), comp[1].clone());
                    pk.send(&lower, t4, "plastanium");
                    pk.send(&upper, t5, "plastanium");
                    // Pair one surge bank and one phase-weaver bank per T5. Copper
                    // and thorium meter 500 alloy and 350 fabric per unit; the
                    // other feeds include capacity to fill the initial buffers.
                    let bank = pk.put("vault", x + 4, 13, 3, 0, None, false);
                    let surge = pk.put("vault", x + 4, 23, 3, 0, None, false);
                    let silicon = pk.put("vault", x + 4, 29, 3, 0, None, false);
                    let mut smelt = vec![];
                    let mut weave = vec![];
                    let mut alloy = vec![];
                    for d in [-1, 1] {
                        let a = x + if d < 0 { 1 } else { 8 };
                        let seam = x + 5 + d * 2;
                        let mut si = vec![];
                        for y in [12, 15] {
                            smelt.push(pk.machine("silicon-smelter", a, y));
                            pk.unload(seam, if y == 12 { 13 } else { 15 }, None);
                            si.push(pk.machine("silicon-smelter", a, y + 16));
                            pk.unload(seam, if y == 12 { 29 } else { 31 }, None);
                        }
                        let col = x + if d < 0 { 3 } else { 6 };
                        weave.push(pk.machine("phase-weaver", col, 10));
                        pk.unload(col + if d < 0 { 1 } else { 0 }, 12, None);
                        if d < 0 {
                            weave.push(pk.machine("phase-weaver", col, 17));
                            pk.unload(x + 4, 16, None);
                        }
                        si.push(pk.machine("silicon-smelter", col, if d < 0 { 26 } else { 33 }));
                        pk.unload(col + if d < 0 { 1 } else { 0 }, if d < 0 { 28 } else { 32 }, None);
                        pk.send(&si, if d < 0 { t4 } else { t5 }, "silicon");
                        alloy.push(pk.machine("surge-smelter", x + if d < 0 { 0 } else { 8 }, 23));
                        pk.unload(seam, 23, None);
                        pk.unload(seam, 25, None);
                    }
                    alloy.push(pk.machine("surge-smelter", x + 4, 19));
                    pk.unload(x + 4, 22, None);
                    pk.unload(x + 6, 22, None);
                    pk.send(&smelt, surge, "silicon");
                    pk.send(&weave, t5, "phase-fabric");
                    pk.send(&alloy, t5, "surge-alloy");
                    pk.raw(bank, "coal", 6.0);
                    pk.raw(bank, "thorium", bank_rate * 350.0 * 4.0);
                    pk.raw(bank, "sand", 71.0 / 3.0 * fast);
                    pk.raw(surge, "copper", bank_rate * 500.0 * 3.0);
                    pk.raw(surge, "lead", 7.0 * fast);
                    pk.raw(surge, "titanium", 3.5 * fast);
                    pk.raw(silicon, "coal", 9.0);
                    pk.raw(silicon, "sand", 18.0);
                } else {
                    shelf.place(&mut pk, x, t4, t5, bank_rate);
                }
            }
            if cooled {
                pk.join_risers(banks, split);
            }
            // A trunk with two lateral arms. Each tap has a conveyor between it
            // and the next router, so it cannot return a payload to its sender.
            pk.to_starters = true;
            // Center the original 60-wide starter strip between the banks.
            let shift = 6 * (banks - 5);
            let reach = 2 * (banks - if split { 2 } else { 1 });
            // The inner banks of an unsplit strip sit 2 or 4 trunk pieces from its center.
            let inner = if banks == 4 { 2 } else { 4 };
            pk.trunk(29 + shift, 44 - cut, reach, &|i| i == 0 || (!split && i == inner && i < reach));
            pk.unit(0, 20 + shift, 39 - cut, R);
            let u1 = pk.unit(1, 23 + shift, 39 - cut, R);
            let u2 = pk.unit(2, 26 + shift, 39 - cut, U);
            let lower = pk.put("vault", 16 + shift, 39 - cut, 3, 0, None, false);
            pk.unload(19 + shift, 40 - cut, None);
            let m0 = pk.machine("silicon-smelter", 16 + shift, 37 - cut);
            pk.raw(m0, "coal", 1.5);
            pk.raw(m0, "sand", 3.0);
            let nova = c0_unit.as_deref() == Some("nova");
            for k in chain[0].inputs.keys() {
                if k != "silicon" && k != "metaglass" {
                    pk.raw(lower, k, if nova { 2.0 } else { 1.0 });
                }
            }
            if nova {
                let sm = pk.machine("silicon-smelter", 14 + shift, 39 - cut);
                pk.raw(sm, "coal", 1.5);
                pk.raw(sm, "sand", 3.0);
            }
            let extra = pk.put("vault", 35 + shift, 39 - cut, 3, 0, None, false);
            pk.raw(extra, "coal", 9.0);
            pk.raw(extra, "sand", 13.0);
            pk.raw(extra, "lead", 2.0);
            let mut front = vec![];
            for dx in [32, 39] {
                for y in [38 - cut, 41 - cut] {
                    front.push(pk.machine("silicon-smelter", dx + shift, y));
                    pk.unload(
                        shift + if dx == 32 { 34 } else { 38 },
                        if y == 38 - cut { 39 - cut } else { 41 - cut },
                        None,
                    );
                }
            }
            let mut press = vec![];
            for k in 0..2 {
                press.push(pk.machine("graphite-press", 12 + shift + 2 * k, 36 - cut));
                pk.raw(press[k as usize], "coal", 4.0 / 3.0);
            }
            pk.send(&press, u1, "graphite");
            let last = front.pop()?;
            pk.send(&[last], u1, "silicon");
            pk.send(&front, u2, "silicon");
            let kiln = pk.machine("kiln", 35 + shift, 36 - cut);
            pk.unload(35 + shift, 38 - cut, None);
            pk.send(&[kiln], u2, "metaglass");
            pk.raw(u2, "titanium", 2.7);
            // Risso's 45 s build is too slow to prime both arms alone.
            if chain[0].inputs.get("metaglass").is_some_and(|v| v.truthy()) {
                let k = pk.machine("kiln", 14 + shift, 39 - cut);
                pk.raw(k, "sand", 2.0);
                pk.raw(k, "lead", 2.0);
                pk.unit(0, 23 + shift, 36 - cut, U);
                let more = pk.machine("silicon-smelter", 21 + shift, 36 - cut);
                // With four banks a silicon smelter already stands below the factory.
                let (gx, gy) = if banks == 4 { (26, 36) } else { (24, 34) };
                let glass = pk.machine("kiln", gx + shift, gy - cut);
                pk.raw(more, "sand", 3.0);
                pk.raw(more, "coal", 1.5);
                pk.raw(glass, "sand", 2.0);
                pk.raw(glass, "lead", 2.0);
            }
        } else if clen == 4
            && count(&chain[3]) == 5.0
            && (product.rate * 90.0 - 4.0).abs() < 1e-8
            && ["scepter", "arkyid", "antumbra", "quad", "vela", "aegires", "sei"].contains(&res.as_str())
            && stock == "graphite-press,kiln,plastanium-compressor,silicon-smelter"
        {
            for i in 0..5 {
                let x = i * 12;
                let t4 = pk.unit(3, x + 2, 32, U);
                pk.cold(x + 9, 38, 3, 68.0, "cryofluid");
                pk.p("liquid-router", x + 9, 37);
                pk.raw(t4, "titanium", (product.rate * 750.0) / 5.0);
                let comp: Vec<usize> = pk.compressors(x, 3).into_iter().flatten().collect();
                pk.send(&comp, t4, "plastanium");
                let mut si = vec![];
                let hub = pk.put("vault", x + 4, 12, 3, 0, None, false);
                for d in [-1, 1] {
                    for y in [11, 14] {
                        si.push(pk.machine("silicon-smelter", x + if d < 0 { 1 } else { 8 }, y));
                        pk.unload(x + 5 + 2 * d, if y == 11 { 12 } else { 14 }, None);
                    }
                    si.push(pk.machine(
                        "silicon-smelter",
                        x + if d < 0 { 3 } else { 6 },
                        if d < 0 { 9 } else { 16 },
                    ));
                    pk.unload(x + 5 + d, if d < 0 { 11 } else { 15 }, None);
                }
                pk.send(&si, t4, "silicon");
                pk.raw(hub, "coal", 9.0);
                pk.raw(hub, "sand", 18.0);
            }
            pk.to_starters = true;
            // Two multiplicatives flank the additive's router. Both arms of
            // the trunk can deliver into the middle exponential.
            pk.trunk(29, 29, 8, &|i| i == 4 || i == 1);
            // A single factory feeds the additive directly. Slower base units
            // need two or three faces of a common payload conveyor instead.
            fn silicon_for(pk: &mut Pack, x: i32, y: i32) {
                let sm = pk.machine("silicon-smelter", x, y);
                pk.raw(sm, "coal", 1.5);
                pk.raw(sm, "sand", 3.0);
            }
            fn glass_for(pk: &mut Pack, x: i32, y: i32) -> usize {
                let k = pk.machine("kiln", x, y);
                pk.raw(k, "lead", 2.0);
                pk.raw(k, "sand", 2.0);
                k
            }
            if n == 1.0 {
                pk.unit(0, 28, 19, U);
                let lower = pk.put("vault", 24, 19, 3, 0, None, false);
                pk.unload(27, 20, None);
                for k in chain[0].inputs.keys() {
                    if k != "silicon" {
                        pk.raw(lower, k, 1.0);
                    }
                }
                if res == "antumbra" {
                    silicon_for(&mut pk, 24, 22);
                }
                silicon_for(&mut pk, 22, 19);
            } else {
                pk.put("payload-conveyor", 28, 19, 3, U, None, false);
                if res == "vela" || res == "sei" {
                    let extra = pk.unit(0, 27, 16, U);
                    silicon_for(&mut pk, 25, 16);
                    if res == "sei" {
                        let g = glass_for(&mut pk, 3, 19);
                        pk.send(&[g], extra, "metaglass");
                    } else {
                        pk.raw(extra, "lead", 1.0);
                        pk.raw(extra, "titanium", 1.0);
                    }
                }
                for left in [true, false] {
                    pk.unit(0, if left { 25 } else { 31 }, 19, if left { R } else { L });
                    let hub = pk.put("container", if left { 22 } else { 35 }, 19, 2, 0, None, false);
                    pk.unload(if left { 24 } else { 34 }, 20, None);
                    if res == "sei" {
                        glass_for(&mut pk, if left { 22 } else { 35 }, 21);
                    } else {
                        for k in chain[0].inputs.keys() {
                            if k != "silicon" {
                                pk.raw(hub, k, 1.0);
                            }
                        }
                    }
                    silicon_for(&mut pk, if left { 20 } else { 37 }, 19);
                }
            }
            let u1 = pk.unit(1, 28, 22, U);
            pk.put("payload-router", 28, 25, 3, 0, None, false);
            let mut press = vec![];
            let presses = if res == "scepter" || res == "arkyid" { 3 } else { 4 };
            for k in 0..presses {
                press.push(pk.machine("graphite-press", (if n == 1.0 { 31 } else { 6 }) + 2 * k, 19));
                pk.raw(press[k as usize], "coal", 4.0 / 3.0);
            }
            pk.send(&press, u1, "graphite");
            let mut add_si = vec![];
            for side in [-1, 1] {
                let x = if side < 0 { 13 } else { 40 };
                let u2 = pk.unit(2, if side < 0 { 23 } else { 31 }, 24, U);
                let extra = pk.put("vault", x + 3, 23, 3, 0, None, false);
                pk.raw(extra, "coal", 8.0);
                pk.raw(extra, "sand", 16.0);
                pk.raw(extra, "lead", 2.0);
                let mut front = vec![];
                for dx in [0, 7] {
                    for y in [22, 25] {
                        front.push(pk.machine("silicon-smelter", x + dx, y));
                        pk.unload(x + if dx != 0 { 6 } else { 2 }, if y == 22 { 23 } else { 25 }, None);
                    }
                }
                add_si.push(front.pop()?);
                pk.send(&front, u2, "silicon");
                let kiln = pk.machine("kiln", x + 3, 20);
                pk.unload(x + 3, 22, None);
                pk.send(&[kiln], u2, "metaglass");
                pk.raw(u2, "titanium", 2.7);
            }
            pk.send(&add_si, u1, "silicon");
        } else {
            return None;
        }
        if !pk.valid {
            return None;
        }
        if cooled {
            // No raw feed can enter from the cooling block's side, so the usual order
            // may block a job. Try again with that job first.
            pk = loop {
                let mut wired = pk.clone();
                if wire_unit_banks(&mut wired, &chain, fed, twins, cooled) {
                    break wired;
                }
                let stuck = wired.stuck.filter(|j| pk.rush.len() < 8 && !pk.rush.contains(j))?;
                pk.rush.insert(0, stuck);
            };
            pk.cooling(banks)?;
        } else if !wire_unit_banks(&mut pk, &chain, fed, twins, cooled) {
            return None;
        }
    }
    finish_pack(pk, res, product.rate)
}

/// Power the placed machines and describe the ports.
fn finish_pack(mut pk: Pack, res: String, product_rate: f64) -> Option<Lay> {
    if pk.outlets.is_empty() || !pk.valid || pk.width > SCHEM_MAX || pk.height > SCHEM_MAX {
        return None;
    }
    let olen = pk.outlets.len() as f64;
    for p in pk.outlets.iter_mut() {
        p.rate /= olen;
    }

    let root = power_tree(&mut pk)?;
    let phase = pk.tiles.iter().any(|t| t.block == PHASE);
    let node = Some([pk.tiles[root].x, pk.tiles[root].y]);
    let powered = pk.powered.iter().map(|&t| [pk.tiles[t].x, pk.tiles[t].y]).collect();
    let mut outlet0 = pk.outlets[0].clone();
    outlet0.rate = product_rate;
    outlet0.outlets = Some(pk.outlets.clone());
    let mut products = IndexMap::new();
    products.insert(res, outlet0);
    Some(Lay {
        tiles: pk.tiles,
        width: pk.width,
        height: pk.height,
        phase,
        ports: Ports {
            items: pk.items,
            liquids: pk.liquids,
            products,
            node,
            powered,
            excess: None,
            byproducts: vec![],
            seeds: vec![],
            ..Default::default()
        },
        ..Default::default()
    })
}

/// Connect every powered tile through one tree of power nodes and return its root.
fn power_tree(pk: &mut Pack) -> Option<usize> {
    // Grow a single laser tree. Reserve two links on each node for neighbours.
    let mut nodes: Vec<usize> = vec![];
    let mut left: IndexSet<usize> = pk.powered.iter().copied().collect();
    let dist = |a: (i32, i32), b: (i32, i32)| (a.0 - b.0).pow(2) + (a.1 - b.1).pow(2);
    let r2 = RANGE.pow(2);
    let extra = if pk.edge_reach { 3 } else { 0 };
    let in_reach = |pk: &Pack, u: usize, (x, y): (i32, i32)| {
        let t = &pk.tiles[u];
        if !pk.edge_reach {
            return dist((t.x, t.y), (x, y)) <= r2;
        }
        let (h, off) = (f64::from(t.size) / 2.0, f64::from((t.size - 1) % 2) / 2.0);
        let gap = |a: i32, b: i32| ((f64::from(a - b) - off).abs() - h).max(0.0);
        gap(x, t.x).powi(2) + gap(y, t.y).powi(2) <= f64::from(r2)
    };
    while let Some(&t) = left.iter().next() {
        let tp = (pk.tiles[t].x, pk.tiles[t].y);
        let mut best: Option<(i32, i32, Vec<usize>)> = None;
        let mut score = 0.0;
        for x in 0.max(tp.0 - RANGE - extra)..=(pk.width - 1).min(tp.0 + RANGE + extra) {
            for y in 0.max(tp.1 - RANGE - extra)..=(pk.height - 1).min(tp.1 + RANGE + extra) {
                if pk.occ.contains(&cell(x, y)) || !in_reach(&pk, t, (x, y)) {
                    continue;
                }
                let hits: Vec<usize> = left
                    .iter()
                    .copied()
                    .filter(|&u| in_reach(&pk, u, (x, y)))
                    .take(MAX_LINKS - 2)
                    .collect();
                let s = hits.len() as f64 + 1.0 / (2.0 + dist((x, y), tp) as f64);
                if s > score {
                    score = s;
                    best = Some((x, y, hits));
                }
            }
        }
        let (x, y, hits) = best?;
        let links = hits
            .iter()
            .map(|&u| [pk.tiles[u].x - x, pk.tiles[u].y - y])
            .collect::<Vec<_>>();
        let cfg = Config {
            links: Some(links),
            ..Default::default()
        };
        nodes.push(pk.put("power-node", x, y, 1, 0, Some(cfg), false));
        for u in hits {
            left.shift_remove(&u);
        }
    }
    let pos = |pk: &Pack, t: usize| (pk.tiles[t].x, pk.tiles[t].y);
    js::sort_by(&mut nodes, |&a, &b| (pk.tiles[a].y - pk.tiles[b].y) as f64);
    let mut group = vec![nodes.remove(0)];
    while !nodes.is_empty() {
        let has_room = |pk: &Pack, group: &[usize], t: usize| {
            let len = pk.tiles[t].links().map_or(0, |l| l.len());
            len < MAX_LINKS - usize::from(t == group[0])
        };
        let mut best = i32::MAX;
        let mut ab: Option<(usize, usize)> = None;
        for &u in &group {
            if has_room(pk, &group, u) {
                for &v in &nodes {
                    let d = dist(pos(pk, u), pos(pk, v));
                    if d < best {
                        ab = Some((u, v));
                        best = d;
                    }
                }
            }
        }
        let (a, mut b) = ab?;
        let a = if best > r2 {
            let mut queue: Vec<Step> = group
                .iter()
                .copied()
                .filter(|&t| has_room(pk, &group, t))
                .map(|t| (pk.tiles[t].x, pk.tiles[t].y, None, t))
                .collect();
            let mut seen: HashSet<i32> = HashSet::new();
            let mut mid: Option<(i32, i32, usize)> = None;
            let mut i = 0;
            'outer: while i < queue.len() {
                let (tx, ty, tfirst, tidx) = queue[i];
                i += 1;
                for x in 0.max(tx - RANGE)..=(pk.width - 1).min(tx + RANGE) {
                    for y in 0.max(ty - RANGE)..=(pk.height - 1).min(ty + RANGE) {
                        if pk.occ.contains(&cell(x, y)) || seen.contains(&cell(x, y)) || dist((tx, ty), (x, y)) > r2 {
                            continue;
                        }
                        seen.insert(cell(x, y));
                        // A queue entry that is a real tile has no `first`: its steps start there.
                        let first = tfirst.unwrap_or((x, y, tidx));
                        if nodes.iter().any(|&nn| dist(pos(pk, nn), (x, y)) <= r2) {
                            mid = Some(first);
                            break 'outer;
                        }
                        queue.push((x, y, Some(first), tidx));
                    }
                }
            }
            let (mx, my, source) = mid?;
            b = pk.put(
                "power-node",
                mx,
                my,
                1,
                0,
                Some(Config {
                    links: Some(vec![]),
                    ..Default::default()
                }),
                false,
            );
            source
        } else {
            if let Some(i) = nodes.iter().position(|&v| v == b) {
                nodes.remove(i);
            }
            a
        };
        let (ax, ay, bx, by) = (pk.tiles[a].x, pk.tiles[a].y, pk.tiles[b].x, pk.tiles[b].y);
        if let Some(l) = pk.tiles[a].config.as_mut().and_then(|c| c.links.as_mut()) {
            l.push([bx - ax, by - ay]);
        }
        if let Some(l) = pk.tiles[b].config.as_mut().and_then(|c| c.links.as_mut()) {
            l.push([ax - bx, ay - by]);
        }
        group.push(b);
    }
    Some(group[0])
}

// --- wireUnitBanks -----------------------------------------------------------------------------

/// wireUnitBanks' board state.
struct Board {
    w: i64,
    h: i64,
    n: usize,
    stride: [i64; 4],
    /// Cell id → tile index (`Array(N)`; it grows like a JS array when a tile sticks out).
    board: Vec<Option<usize>>,
    locked: HashSet<i64>,
    faces: IndexMap<usize, Vec<i64>>,
    sinks: HashSet<usize>,
    edge: Vec<(i64, i32)>,
    hazard: HashSet<String>,
}

impl Board {
    fn id(&self, x: i64, y: i64) -> i64 {
        x + y * self.w
    }

    fn at(&self, p: i64) -> Option<usize> {
        if p < 0 {
            None
        } else {
            self.board.get(p as usize).copied().flatten()
        }
    }

    fn set(&mut self, p: i64, v: Option<usize>) {
        let p = p as usize;
        if p >= self.board.len() {
            self.board.resize(p + 1, None);
        }
        self.board[p] = v;
    }

    fn adjacent(&self, p: i64) -> Vec<usize> {
        self.stride.iter().filter_map(|&d| self.at(p + d)).collect()
    }

    fn border(&self, t: &Tile) -> Vec<i64> {
        let mut list = vec![];
        let a = js::floor_div(t.size - 1, 2);
        let (x, y) = ((t.x - a) as i64, (t.y - a) as i64);
        let size = t.size as i64;
        for i in 0..size {
            if x > 0 {
                list.push(self.id(x - 1, y + i));
            }
            if y > 0 {
                list.push(self.id(x + i, y - 1));
            }
            if x + size < self.w {
                list.push(self.id(x + size, y + i));
            }
            if y + size < self.h {
                list.push(self.id(x + i, y + size));
            }
        }
        list
    }

    fn mark(&mut self, t: &Tile, idx: usize) {
        let a = js::floor_div(t.size - 1, 2);
        for i in 0..t.size {
            for j in 0..t.size {
                let p = self.id((t.x - a + i) as i64, (t.y - a + j) as i64);
                self.set(p, Some(idx));
            }
        }
    }
}

fn wire_unit_banks(pk: &mut Pack, chain: &[Stage], fed: &Fed, twins: bool, cooled: bool) -> bool {
    // Flat cell IDs keep the searches bounded by the board, independent
    // of recipe rate. Enumerate each receiver's perimeter only once.
    let (w, h, top): (i64, i64, i64) = if twins {
        (29, 31, 23)
    } else if chain.len() == 5 {
        if cooled {
            (pk.outlets.len() as i64 * 12 - 1, 63, 44)
        } else {
            let top = if pk.trunk_y > 0 { pk.trunk_y as i64 } else { pk.height as i64 - 19 };
            (pk.width as i64, pk.height as i64, top)
        }
    } else {
        (60, 39, 29)
    };
    let mut bd = Board {
        w,
        h,
        n: (w * h) as usize,
        stride: [1, w, -1, -w],
        board: vec![None; (w * h) as usize],
        locked: HashSet::new(),
        faces: IndexMap::new(),
        sinks: HashSet::new(),
        edge: vec![],
        hazard: HashSet::new(),
    };
    for i in 0..pk.tiles.len() {
        let t = pk.tiles[i].clone();
        bd.mark(&t, i);
    }
    for x in 0..w {
        bd.edge.push((x, U));
    }
    for y in 1..top {
        // A bridge beside the end compressor could collect plastanium into a raw feed.
        if twins && (y == 6 || y == 9) {
            continue;
        }
        bd.edge.push((y * w, R));
        if !cooled && !pk.no_right_edge {
            bd.edge.push((y * w + w - 1, L));
        }
    }
    bd.hazard.insert("unloader".to_string());
    for s in fed.stages.iter().filter(|s| !s.unit) {
        bd.hazard.insert(s.block.clone());
    }
    // order = [...starters, ...banks, ...raws]
    let mut order: Vec<usize> = vec![];
    for list in 0..3u8 {
        for (i, j) in pk.jobs.iter().enumerate() {
            if j.list == list {
                order.push(i);
            }
        }
    }
    let mut sinks_order: IndexSet<usize> = IndexSet::new();
    for &j in &order {
        sinks_order.insert(pk.jobs[j].to);
    }
    bd.sinks = sinks_order.iter().copied().collect();
    // Keep at least one clear discharge face per demand before running
    // the first wire. A relay beside it could collect an unrelated item.
    for &t in &sinks_order {
        let b = bd.border(&pk.tiles[t]);
        bd.faces.insert(t, b);
    }
    for &ji in &order {
        let j = &pk.jobs[ji];
        let mut cands: Vec<i64> = bd.faces[&j.to]
            .iter()
            .copied()
            .filter(|&p| {
                bd.at(p).is_none()
                    && !bd.locked.contains(&p)
                    && bd.adjacent(p).iter().all(|t| !bd.sinks.contains(t) || *t == j.to)
            })
            .collect();
        let has_from = j.from.is_some();
        js::sort_by(&mut cands, |&a, &b| {
            let d = bd.adjacent(a).len() as f64 - bd.adjacent(b).len() as f64;
            if d != 0.0 {
                d
            } else if has_from {
                (b - a) as f64
            } else {
                (a - b) as f64
            }
        });
        let Some(&end) = cands.first() else {
            #[cfg(test)]
            eprintln!("cands empty for job {ji} item={} to={} ({:?})", j.item, j.to, pk.tiles[j.to].block);
            return false;
        };
        bd.locked.insert(end);
    }
    // Each job is a directed bridge tree. Later sources may join an
    // existing segment but may not approach the outlet from its dump
    // side. Senders reject side-loads only on the face they point at.
    let mut seq: Vec<usize> = pk.rush.clone();
    for list in [0u8, 2, 1] {
        for (i, j) in pk.jobs.iter().enumerate() {
            if j.list == list && !pk.rush.contains(&i) {
                seq.push(i);
            }
        }
    }
    for &ji in &seq {
        if !wire(pk, &mut bd, ji, false) {
            pk.stuck = Some(ji);
            return false;
        }
    }

    // Re-route whole low-rate trees with the shorter unpowered bridges.
    // Keep the first route unless every producer still reaches the sink.
    let mut removed: HashSet<usize> = HashSet::new();
    for &ji in &order {
        // JS quirk: a job without a speed (`undefined > BUS_MAX`) is never skipped.
        if gt(pk.jobs[ji].speed, BUS_MAX) {
            continue;
        }
        let before = pk.jobs[ji].belts.clone();
        let start = pk.tiles.len();
        let clear = |pk: &mut Pack, bd: &mut Board, t: usize| {
            let (tx, ty) = (pk.tiles[t].x, pk.tiles[t].y);
            let p = bd.id(tx as i64, ty as i64);
            bd.set(p, None);
            pk.occ.remove(&cell(tx, ty));
        };
        for &t in &before {
            clear(pk, &mut bd, t);
        }
        if wire(pk, &mut bd, ji, true) {
            removed.extend(before.iter().copied());
        } else {
            let spliced: Vec<usize> = (start..pk.tiles.len()).collect();
            for &t in &spliced {
                clear(pk, &mut bd, t);
            }
            pk.tiles.truncate(start);
            for &t in &before {
                let (tx, ty) = (pk.tiles[t].x, pk.tiles[t].y);
                let p = bd.id(tx as i64, ty as i64);
                bd.set(p, Some(t));
                pk.occ.insert(cell(tx, ty));
            }
        }
    }
    // Drop the replaced tiles from `tiles` and `powered`, keeping the survivors' order.
    let mut remap: Vec<Option<usize>> = vec![None; pk.tiles.len()];
    let mut kept = vec![];
    for (i, t) in std::mem::take(&mut pk.tiles).into_iter().enumerate() {
        if !removed.contains(&i) {
            remap[i] = Some(kept.len());
            kept.push(t);
        }
    }
    pk.tiles = kept;
    pk.powered = pk.powered.iter().filter_map(|&t| remap[t]).collect();
    let _ = bd.n;
    true
}

fn wire(pk: &mut Pack, bd: &mut Board, ji: usize, cheap: bool) -> bool {
    let (from, to, item, speed) = {
        let j = &pk.jobs[ji];
        (j.from.clone(), j.to, j.item.clone(), j.speed)
    };
    let mut belts: Vec<usize> = vec![];
    let sources: HashSet<usize> = from.iter().flatten().copied().collect();
    let mut goals: HashSet<i64> = HashSet::new();
    let terminals: Vec<i64> = bd.faces[&to]
        .iter()
        .copied()
        .filter(|&p| {
            bd.at(p).is_none()
                && bd
                    .adjacent(p)
                    .iter()
                    .all(|&t| pk.tiles[t].point().is_none() && (!bd.sinks.contains(&t) || t == to))
        })
        .collect();
    if terminals.is_empty() {
        return false;
    }
    let entry: IndexMap<i64, i32> = bd.edge.iter().copied().filter(|&(p, _)| bd.at(p).is_none()).collect();
    let srcs: Vec<Option<usize>> = match &from {
        Some(f) => f.iter().map(|&s| Some(s)).collect(),
        None => vec![None],
    };
    let (w, h) = (bd.w, bd.h);
    for src in srcs {
        let mut prev = vec![-1i64; bd.n];
        let mut q: Vec<i64> = vec![];
        let starts: Vec<i64> = match src {
            Some(s) => bd.border(&pk.tiles[s]),
            None => entry.keys().copied().collect(),
        };
        let (finish, end) = {
            let bdr = &*bd;
            let tiles = &pk.tiles;
            let risky = |p: i64| {
                bdr.locked.contains(&p)
                    || terminals.contains(&p)
                    || bdr
                        .at(p)
                        .is_some_and(|t| bdr.hazard.contains(&tiles[t].block) && !sources.contains(&t))
            };
            let can = |p: i64| {
                !terminals.contains(&p)
                    && !bdr.locked.contains(&p)
                    && bdr.stride.iter().filter(|&&k| risky(p + k)).count() <= 1
            };
            for &p in &starts {
                if bdr.at(p).is_none() && can(p) {
                    prev[p as usize] = p;
                    q.push(p);
                }
            }
            let mut finish = -1i64;
            let mut end = -1i64;
            'search: for i in 0.. {
                if i >= q.len() {
                    break;
                }
                let p = q[i];
                for &d in &bdr.stride {
                    let max = if d == 1 {
                        w - 1 - (p % w)
                    } else if d == -1 {
                        p % w
                    } else if d == w {
                        h - 1 - p / w
                    } else {
                        p / w
                    };
                    if bdr.stride.iter().any(|&k| d != k && risky(p + k)) {
                        continue;
                    }
                    if let Some(s) = src {
                        if bdr.at(p + d) == Some(s) && prev[p as usize] == p {
                            continue;
                        }
                    }
                    let mut j = (if cheap { 4 } else { 12 }).min(max);
                    while j >= 1 {
                        let next = p + d * j;
                        if (goals.contains(&next)
                            && (bdr.at(next).is_some_and(|t| tiles[t].point().is_some())
                                || bdr.at(next - d) != Some(to)))
                            || (goals.is_empty() && terminals.contains(&next) && bdr.at(next - d) != Some(to))
                        {
                            finish = p;
                            end = next;
                            break 'search;
                        }
                        if bdr.at(next).is_some() || prev[next as usize] >= 0 || !can(next) {
                            j -= 1;
                            continue;
                        }
                        prev[next as usize] = p;
                        q.push(next);
                        j -= 1;
                    }
                }
            }
            (finish, end)
        };
        if finish < 0 {
            #[cfg(test)]
            eprintln!("wire finish<0 ji={ji} item={item} terminals={:?} starts={} q={}", terminals.iter().map(|&p| (p%w, p/w)).collect::<Vec<_>>(), starts.len(), q.len());
            return false;
        }
        let mut path = vec![end];
        let mut p = finish;
        loop {
            path.push(p);
            if prev[p as usize] == p {
                break;
            }
            p = prev[p as usize];
        }
        path.reverse();
        for i in 0..path.len() {
            let p = path[i];
            if bd.at(p).is_some() {
                break;
            }
            let (x, y) = ((p % w) as i32, (p / w) as i32);
            let cfg = path.get(i + 1).map(|&r| Config {
                point: Some([(r % w) as i32 - x, (r / w) as i32 - y]),
                ..Default::default()
            });
            let has_cfg = cfg.is_some();
            let rot = entry.get(&p).copied().unwrap_or(U);
            let t = pk.put(if cheap { SERPULO_BRIDGE } else { PHASE }, x, y, 1, rot, cfg, !cheap);
            tag_rate(&mut pk.tiles[t], Some(speed.unwrap_or(BUS_MAX)));
            bd.set(p, Some(t));
            if !has_cfg {
                bd.locked.insert(p);
            }
            if src.is_none() && i == 0 {
                // JS quirk: `entry.get(p)` is always defined here (the path starts on an entry cell).
                let port = Port {
                    rate: speed.unwrap_or(f64::NAN),
                    block: pk.tiles[t].block.clone(),
                    at: [x, y],
                    from: SIDES[((rot + 2) % 4) as usize].to_string(),
                };
                if cheap {
                    // Object.assign onto the port the first wire put into `items`.
                    if let Some(k) = pk.jobs[ji].port {
                        pk.items.get_mut(&item).unwrap()[k] = port;
                    }
                } else {
                    let len = append(&mut pk.items, item.clone(), port);
                    pk.jobs[ji].port = Some(len - 1);
                }
            }
            goals.insert(p);
            belts.push(t);
        }
    }
    pk.jobs[ji].belts = belts;
    true
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_unit_tree_pack(args: &[Value]) -> Result<Outcome, String> {
    let fed: Fed = arg(args, 0)?;
    let out = unit_tree_pack(&fed);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
