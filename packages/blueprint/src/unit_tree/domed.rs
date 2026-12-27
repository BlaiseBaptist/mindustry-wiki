//! One dome over a complete T5 line: up to 0.5 units/min from a 32×27 block.
//!
//! ```text
//! y19–26  extractors and cryofluid mixers in face contact (water needs no pipes);
//!         with outside coolant, one row instead
//! y15–18  compressors on top of the last two reconstructors; the dome to the west
//! y8–16   the payload chain, left to right, all on one floor
//! y5–7    surge smelters under the last tier, smelters and the press under the others
//! y0–6    two vaults with smelters and the kiln around them; weavers in the west
//! ```
//!
//! Every item enters by full phase inlets and at most one part-full one. Unset unloaders between
//! neighbours pass it on, and crafters dump straight into the vault or reconstructor they touch.
//! A vault holds each item separately, so no item can block another.

use std::collections::{HashMap, HashSet, VecDeque};

use indexmap::IndexMap;

use super::{cell, power_tree, Pack};
use crate::consts::{BUS_MAX_PHASE, DIRS, L, PHASE, R, SERPULO_BRIDGE, SIDES, U};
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

    fn liquid(&mut self, res: &str, rate: f64, points: &[(i32, i32)], rot: i32) {
        self.hops("bridge-conduit", points, rot);
        append(
            &mut self.liquids,
            res.to_string(),
            port(points[0], rate, rot, "bridge-conduit"),
        );
    }

    /// Ten columns of extractors around a row of mixers. Six columns
    /// end in a second mixer, the others in an extractor that waters one of those across the gap.
    fn coolant(&mut self) -> Vec<usize> {
        let mut made = vec![];
        let second = |c: i32| [0, 1, 4, 5, 8, 9].contains(&c);
        for c in 0..10 {
            let x = 2 + 3 * c;
            for y in [19, 23] {
                made.push(self.machine("water-extractor", x, y));
            }
            made.push(self.machine("cryofluid-mixer", x, 21));
            let top = if second(c) {
                "cryofluid-mixer"
            } else {
                "water-extractor"
            };
            made.push(self.machine(top, x, 25));
        }
        for y in [21, 25] {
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
            self.put("bridge-conduit", x, 21, 1, R, next, false);
            match (second(c), second(c + 1)) {
                // Titanium from the edge; unloaders pass it along the row.
                (false, false) if x == 10 => {
                    self.hops(PHASE, &[(x, 26), (x, 22)], D);
                    append(
                        &mut self.items,
                        "titanium".to_string(),
                        port((x, 26), BUS_MAX_PHASE, D, PHASE),
                    );
                    continue;
                }
                (false, false) => {}
                // Two second mixers: titanium comes up from the row, coolant goes down to it.
                (true, true) => {
                    self.hops(SERPULO_BRIDGE, &[(x, 23), (x, 26)], U);
                    self.put("bridge-conduit", x, 25, 1, D, to(0, -4), false);
                }
                // Plated conduits only take water from behind, never coolant from the mixer ahead.
                (mixer_west, _) => {
                    self.put("pulse-conduit", x, 24, 1, U, None, false);
                    self.put("plated-conduit", x, 25, 1, if mixer_west { L } else { R }, None, false);
                }
            }
            self.unload(x, 22, Some("titanium"));
        }
        made
    }
}

/// A phase line to `to`, travelling `way` into it: from the edge, or from fixed collectors.
struct Run<'a> {
    res: &'a str,
    rate: Option<f64>,
    from: Vec<(i32, i32)>,
    to: (i32, i32),
    way: i32,
}

/// Range of a phase conveyor.
const HOP: i32 = 12;

impl Pack {
    /// Place each line with the fewest bridges. Bridges take anything their neighbours dump, so
    /// only fixed collectors may touch a crafter, an unloader or the end of another line.
    fn run_all(&mut self, runs: &[Run]) -> Option<()> {
        let mut hot = HashSet::new();
        for t in &self.tiles {
            let dumps = ["smelter", "weaver", "kiln", "press", "compressor", "unloader"];
            if !dumps.iter().any(|d| t.block.contains(d)) {
                continue;
            }
            let a = (t.size - 1) / 2;
            let (x, y) = (t.x - a, t.y - a);
            for i in 0..t.size {
                hot.extend([(x + i, y - 1), (x + i, y + t.size), (x - 1, y + i), (x + t.size, y + i)]);
            }
        }
        for r in runs {
            let ways = (0..4).filter(|&d| d != (r.way + 2) % 4);
            hot.extend(ways.map(|d| ahead(r.to, d, 1)));
        }
        let mut kept: HashSet<(i32, i32)> = runs.iter().flat_map(|r| r.from.iter().copied().chain([r.to])).collect();
        for r in runs {
            let path = self.run(r, &hot, &kept)?;
            kept.extend(&path);
            let rot = if r.rate.is_some() { self.inward(path[0]) } else { r.way };
            self.hops(PHASE, &path, rot);
            if let Some(rate) = r.rate {
                append(&mut self.items, r.res.to_string(), port(path[0], rate, rot, PHASE));
            }
        }
        Some(())
    }

    /// The direction that leads in from the edge.
    fn inward(&self, (x, y): (i32, i32)) -> i32 {
        match (x, y) {
            (_, 0) => U,
            (0, _) => R,
            _ if x == self.width - 1 => L,
            _ => D,
        }
    }

    /// Breadth-first from the end back to an edge or the last collector.
    fn run(&self, r: &Run, hot: &HashSet<(i32, i32)>, kept: &HashSet<(i32, i32)>) -> Option<Vec<(i32, i32)>> {
        let mut next: HashMap<(i32, i32), (i32, i32)> = HashMap::new();
        let mut queue = VecDeque::from([r.to]);
        while let Some(p) = queue.pop_front() {
            for d in 0..4 {
                if p == r.to && d != (r.way + 2) % 4 {
                    continue;
                }
                for n in 1..=HOP {
                    let q = ahead(p, d, n);
                    if q.0 < 0 || q.1 < 0 || q.0 >= self.width || q.1 > 7 {
                        break;
                    }
                    let source = r.from.last() == Some(&q);
                    let free = !hot.contains(&q) && !kept.contains(&q) && !self.occ.contains(&cell(q.0, q.1));
                    if q == r.to || next.contains_key(&q) || !(source || free) {
                        continue;
                    }
                    next.insert(q, p);
                    let edge = q.0 == 0 || q.1 == 0 || q.0 == self.width - 1;
                    // An inlet never links back out through the side it is fed from.
                    if source || r.from.is_empty() && edge && d != self.inward(q) {
                        let mut path = r.from[..r.from.len().saturating_sub(1)].to_vec();
                        path.push(q);
                        while let Some(&p) = next.get(path.last()?) {
                            path.push(p);
                        }
                        return Some(path);
                    }
                    queue.push_back(q);
                }
            }
        }
        None
    }
}

fn ahead((x, y): (i32, i32), dir: i32, n: i32) -> (i32, i32) {
    let [dx, dy] = DIRS[dir as usize];
    (x + dx * n, y + dy * n)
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
    let mut pk = Pack::new(chain.clone(), product);
    let mut boosted = vec![];
    for (block, at) in [
        // Around the west vault, the east vault, and one that feeds the second and third tier.
        (
            "silicon-smelter",
            &[
                (13, 6),
                (13, 3),
                (18, 6),
                (17, 2),
                (21, 3),
                (26, 3),
                (26, 0),
                (29, 3),
                (10, 6),
            ][..],
        ),
        ("surge-smelter", &[(21, 5), (25, 5), (29, 5)]),
        ("phase-weaver", &[(3, 1), (6, 1), (9, 1)]),
        ("kiln", &[(18, 4)]),
        ("graphite-press", &[(7, 6)]),
        (
            "plastanium-compressor",
            &[(16, 15), (19, 15), (23, 17), (26, 17), (29, 17)],
        ),
    ] {
        for &(x, y) in at {
            boosted.push(pk.machine(block, x, y));
        }
    }
    for (x, y) in [(15, 4), (23, 1)] {
        pk.put("vault", x, y, 3, 0, None, false);
    }
    for (i, x) in [5, 8, 11, 16, 23].into_iter().enumerate() {
        boosted.push(pk.unit(i, x, 8, R));
    }
    // Unset unloaders even out whatever both sides take, so one inlet serves a whole bank.
    for (x, y) in [
        (15, 7),
        (16, 7),
        (17, 7),
        (16, 3),
        (19, 3),
        (20, 7),
        (12, 6),
        (12, 7),
        (23, 4),
        (25, 4),
        (25, 0),
        (28, 4),
        (24, 5),
        (24, 6),
        (24, 7),
        (28, 5),
        (28, 6),
    ] {
        pk.unload(x, y, None);
    }
    for (x, y, k) in [
        (5, 1, "sand"),
        (5, 2, "thorium"),
        (8, 1, "sand"),
        (8, 2, "thorium"),
        (9, 7, "coal"),
        (15, 13, "titanium"),
        (8, 11, "silicon"),
        (18, 16, "titanium"),
        (28, 17, "titanium"),
        // Two compressors fall just short of the exponential reconstructor's need.
        (22, 15, "plastanium"),
    ] {
        pk.unload(x, y, Some(k));
    }
    pk.put("conveyor", 7, 11, 1, D, None, false);

    // The dome and its two outside fuels.
    let dome = pk.put("overdrive-dome", 12, 13, 3, 0, None, true);
    let row = |y: i32, to: i32| (0..to).map(move |x| (x, y, R)).collect::<Vec<_>>();
    pk.belt("silicon", od.fuel.get("silicon")? * 1.1, &row(15, 12));
    let mut fabric = row(16, 12);
    fabric.push((12, 16, D));
    pk.belt("phase-fabric", od.fuel.get("phase-fabric")? * 1.1, &fabric);
    let feeds = vec![[11, 15], [12, 16]];

    // One titanium inlet for all compressors: the first end hands on to two more lines.
    let plastic = total("plastanium") * u;
    pk.hops(PHASE, &[(0, 18), (1, 18), (13, 18)], R);
    append(
        &mut pk.items,
        "titanium".to_string(),
        port((0, 18), plastic * 2.0 * SLACK, R, PHASE),
    );
    pk.hops(PHASE, &[(14, 18), (16, 18), (16, 17)], R);
    pk.hops(PHASE, &[(13, 19), (25, 19), (25, 18)], R);
    // A bridge conduit never unloads towards its source, so it takes a conduit to serve both
    // sides. The plated run passes the extractors without taking their water.
    pk.liquid(
        "oil",
        plastic * 0.6 * 15.0 * SLACK,
        &[(0, 17), (1, 17), (5, 17), (9, 17), (13, 17), (17, 17)],
        R,
    );
    for x in [18, 19] {
        pk.p("liquid-router", x, 17);
    }
    pk.put("pulse-conduit", 20, 17, 1, U, None, false);
    for x in 20..23 {
        pk.put("plated-conduit", x, 18, 1, R, None, false);
    }
    pk.put("liquid-router", 31, 17, 1, L, None, false);
    append(
        &mut pk.liquids,
        "oil".to_string(),
        port((31, 17), plastic * 0.4 * 15.0 * SLACK, L, "liquid-router"),
    );
    pk.hops("bridge-conduit", &[(31, 18), (28, 18)], L);

    // Whatever the starter needs besides silicon comes from a neighbour that has it.
    let mut lead_from = vec![];
    let mut top = vec![(11, 13, 5)];
    for k in chain[0].inputs.keys().filter(|k| *k != "silicon") {
        match k.as_str() {
            "coal" => {
                pk.unload(6, 7, Some(k));
            }
            "lead" => lead_from = vec![(5, 6)],
            _ => {
                let (x, y, end) = top.pop()?;
                pk.unload(x, y, Some(k));
                pk.hops(SERPULO_BRIDGE, &[(x - 1, y), (x - 4, y), (end, y), (end, y - 2)], D);
            }
        }
    }
    let silicon = total("silicon") + total("surge-alloy") * 3.0;
    let coal = (silicon + cost(1, "graphite") * 2.0 + cost(0, "coal")) * u;
    let lead = (total("surge-alloy") * 4.0 + total("metaglass") + cost(0, "lead")) * u;
    let copper = total("surge-alloy") * 3.0 * u;
    let thorium = total("phase-fabric") * 4.0 * u;
    let inlet = |res, rate, to, way| Run {
        res,
        rate: Some(rate),
        from: vec![],
        to,
        way,
    };
    if !lead_from.is_empty() {
        // The lead line drops what the starter takes and goes on from there.
        pk.hops(PHASE, &[(0, 7), (5, 7)], R);
        append(&mut pk.items, "lead".to_string(), port((0, 7), lead * SLACK, R, PHASE));
    }
    // The most confined line goes first.
    let runs = [
        Run {
            res: "phase-fabric",
            rate: None,
            from: vec![(4, 0), (7, 0), (10, 0), (12, 0), (12, 2)],
            to: (28, 7),
            way: U,
        },
        Run {
            res: "lead",
            rate: lead_from.is_empty().then_some(lead * SLACK),
            from: lead_from,
            to: (20, 5),
            way: U,
        },
        inlet("titanium", BUS_MAX_PHASE, (20, 6), U),
        inlet("coal", BUS_MAX_PHASE, (22, 2), U),
        inlet("sand", BUS_MAX_PHASE, (26, 2), L),
        inlet("copper", copper, (31, 4), U),
        inlet("sand", BUS_MAX_PHASE, (2, 1), R),
        inlet("thorium", thorium, (2, 2), R),
        inlet("sand", BUS_MAX_PHASE, (14, 5), R),
        inlet("coal", coal * 0.6, (15, 3), U),
        inlet("sand", silicon * u * 0.2, (11, 5), U),
    ];
    pk.run_all(&runs)?;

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
        pk.liquid("cryofluid", cold * 24.0, &[(22, 19), (22, 17)], D);
    } else {
        boosted.extend(pk.coolant());
        pk.put("bridge-conduit", 22, 17, 1, D, None, false);
    }
    pk.p("liquid-router", 22, 16);
    for y in [16, 15] {
        pk.put("pulse-conduit", 21, y, 1, D, None, false);
    }
    if !pk.valid {
        return None;
    }
    let node = power_tree(&mut pk)?;
    if (pk.width, pk.height) != (32, if cooled { 20 } else { 27 }) {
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
