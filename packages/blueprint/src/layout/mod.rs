//! `layout(order, {...})`: the main bus/row layout (gen/blueprint.js ~439–3513).
//!
//! The JS function is ~3,000 lines of nested closures. Their shared locals live in
//! [`ctx::Ctx`]; each stage of the JS body is a submodule:
//!
//! - this file: rows, bands, the `attempted` signature, row heights, the final ports/tiles;
//! - `flush`: the flush belt snake (`flush`); `special`: `splitRaw`, `unitShelf`,
//!   `isolatedItems` and `dedicated`; `bus`: the shared bus rows, tail and return line;
//!   `lanes`: jam-free lanes (also folded); `feeds`: item inlet clean-up and Erekir ducts;
//!   `liquids`: conduit networks; `overdrive`: projectors and fuel; `compact`: compaction;
//!   `power`: power nodes / beam nodes.

mod alloys;
pub(crate) use alloys::alloy_module;
mod blast;
pub(crate) use blast::blast_module;
mod boosted;
pub(crate) use boosted::{boosted_alloy, boosted_fabric};
mod bus;
mod compact;
mod ctx;
mod fabric;
pub(crate) use fabric::fabric_rows;
mod feeds;
mod field;
pub(crate) use field::item_field;
mod flush;
mod generators;
pub(crate) use generators::generator_bank;
mod lanes;
mod melters;
pub(crate) use melters::melter_bank;
mod liquids;
mod overdrive;
mod mixers;
pub(crate) use mixers::mixer_module;
mod oxide;
pub(crate) mod paired;
mod pods;
pub(crate) use pods::pod_module;
mod power;
mod pyratite;
pub(crate) use pyratite::pyratite_module;
mod pulverizers;
pub(crate) use pulverizers::pulverizer_bank;
mod pumps;
pub(crate) use pumps::{extractor_bank, pump_bank};
mod special;
mod spores;
mod strips;
pub(crate) use strips::spore_strip;
mod weavers;
mod wet;

pub(crate) use wet::wet_layout;

use std::rc::Rc;

use indexmap::{IndexMap, IndexSet};
use serde_json::Value;

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, PHASE, SERPULO_BRIDGE, SERPULO_PIPE, SIDES};
use crate::fixtures::{arg, encode, undefined};
use crate::js::{self, Truthy};
use crate::registry::Outcome;
use crate::shared::needs;
use crate::types::{
    Byproduct, Lay, LayRow, LayoutArgs, OverdrivePorts, Port, Ports, ProductPort, Pt, RawInlet, Seed, Stage,
};

use ctx::{Ctx, Line, T};

/// `layout(order, args)`.
///
/// - `Err(message)`: the JS `throw new Error(message)` (callers match message prefixes).
/// - `Ok(None)`: the JS returns `undefined` when `args.attempted` already holds this layout's
///   signature (it adds new signatures to that shared set).
/// - `Ok(Some(lay))`: the layout. It may recurse once with `preferBridge: true` and return that.
pub fn layout(order: &[Stage], args: &LayoutArgs) -> Result<Option<Lay>, String> {
    layout_inner(order, args, None)
}

pub(crate) fn compact_row(args: &LayoutArgs) -> Option<Lay> {
    layout_inner(&args.fed.stages, args, Some(Row::Compact)).ok().flatten()
}

/// Purpose-built rows that skip the generic transport search.
enum Row {
    Compact,
    Wet(wet::Bank),
    Generators(generators::Bank),
    Strip(strips::Strip),
    Field(field::Field),
    Blast,
    Pods(pods::Field),
    Mixers(mixers::Mixers),
    Alloys(alloys::Alloys),
    Fabric(fabric::Fabric),
    /// Columns of pyratite mixers.
    Pyratite(i32),
    Boosted(boosted::Boosted),
    Weavers(boosted::Weavers),
    Pumps,
    Extractors,
    Melters,
    Pulverizers,
}

fn layout_inner(order: &[Stage], args: &LayoutArgs, row: Option<Row>) -> Result<Option<Lay>, String> {
    let mut a = args.clone();
    // `lanes ||= bankedLanes`
    a.lanes = a.lanes || a.banked_lanes;
    let a = &a;
    let fed = &a.fed;
    let erekir = a.erekir;
    let phase = a.phase;
    let bridge = if erekir { "duct" } else { SERPULO_BRIDGE };
    let pipe = if erekir { "reinforced-conduit" } else { SERPULO_PIPE };
    let router = if erekir {
        "reinforced-liquid-router"
    } else {
        "liquid-router"
    };
    let bus_block = if phase { PHASE } else { bridge };
    let gap = if erekir { 1 } else { 2 };
    let tail = &fed.tail;
    let has_bus = !tail.is_empty()
        || order.iter().any(|s| match &s.lane {
            Some(l) => l.iter().any(|t| !t.inputs.is_empty()),
            None => !s.inputs.is_empty(),
        });
    let has_return = order.iter().any(|s| s.return_items.truthy());
    let raw = &fed.raw;
    let raw_keys: Vec<String> = raw.keys().cloned().collect();
    let n_order = order.len();
    let mut lines: Vec<Line> = order
        .iter()
        .enumerate()
        .map(|(k, s)| {
            if let Some(lane) = &s.lane {
                let sz = lane.iter().map(|t| t.size).max().unwrap_or(i32::MIN);
                let span = lane.iter().map(|t| t.size).sum();
                return Line {
                    k,
                    n: 1,
                    sz,
                    span,
                    last: k == n_order - 1,
                    mir: k % 2 == 1,
                    ..Default::default()
                };
            }
            let n = s.count as i32;
            let sz = s.size;
            let lin = s.liquid_inputs.len();
            let lout = s.liquid_outputs.len();
            let guard = s.guard.truthy();
            let nt = if erekir
                || lout > 0
                || s.sort_output.truthy()
                || s.return_items.truthy()
                || s.discard_items.truthy()
                || guard
            {
                n
            } else {
                (s.count / 2.0).ceil() as i32
            };
            let nb = n - nt;
            let p = (if guard {
                4
            } else if has_bus {
                3
            } else {
                1
            })
            .max(
                sz + if lin > 1 || lout > 1 || lin > 0 && (erekir || lout > 0) {
                    2
                } else if lin > 0 || lout > 0 {
                    1
                } else {
                    0
                },
            );
            let off = if !phase && k > 0 && nb > 0 { 1 } else { 0 };
            let span = off + (nt - 1) * p + sz;
            Line {
                k,
                n,
                sz,
                p,
                nt,
                nb,
                off,
                span,
                guard,
                last: k == n_order - 1,
                mir: k % 2 == 1,
                ..Default::default()
            }
        })
        .collect();
    let extra = |l: &Line| -> i32 {
        let s = &order[l.k];
        if s.lane.is_some() && (!l.last || !tail.is_empty()) {
            4
        } else if s.sort_output.truthy() || s.return_items.truthy() {
            3
        } else if l.guard {
            2
        } else {
            0
        }
    };
    let gas_collectors = erekir && order.iter().any(|s| s.count > 1.0 && !s.liquid_dirs.is_empty());
    let first_bus: i32 = if has_return || gas_collectors {
        0
    } else {
        order
            .iter()
            .position(|s| {
                let ins = match &s.lane {
                    Some(l) => l.iter().any(|t| !t.inputs.is_empty()),
                    None => !s.inputs.is_empty(),
                };
                ins || !s.discard_items.truthy() && !s.item_outputs.is_empty()
            })
            .map_or(-1, |i| i as i32)
    };
    for l in lines.iter_mut() {
        let s = &order[l.k];
        l.here = match &a.inlets_by_row {
            Some(rows) => rows.get(l.k).cloned().unwrap_or_default(),
            None => raw_keys
                .iter()
                .filter(|k| js::max2(first_bus as f64, a.inlet_rows.get(*k).copied().unwrap_or(0.0)) == l.k as f64)
                .map(|res| RawInlet {
                    res: res.clone(),
                    rate: raw[res],
                })
                .collect(),
        };
        l.before_bus = (l.k as i32) < first_bus;
        let lane_ins = match &s.lane {
            Some(ln) => ln.iter().any(|t| !t.inputs.is_empty()),
            None => !s.inputs.is_empty(),
        };
        l.skip_bus = l.before_bus || l.k as i32 == first_bus && l.here.is_empty() && !has_return && !lane_ins;
        if a.pack != 0
            && !erekir
            && l.skip_bus
            && s.lane.is_none()
            && l.n > 1
            && s.inputs.is_empty()
            && s.item_outputs.is_empty()
            && s.liquid_inputs.is_empty()
            && s.liquid_outputs.len() == 1
            && s.liquid_dirs.is_empty()
        {
            l.dense = true;
            l.nt = (l.n as f64 / 2.0).ceil() as i32;
            l.nb = js::floor_div(l.n, 2);
            l.p = l.sz;
            l.off = 0;
            l.span = (l.nt - 1) * l.p + l.sz;
        }
    }
    let packable = |l: &Line| -> bool {
        let s = &order[l.k];
        has_bus
            && !l.skip_bus
            && s.lane.is_none()
            && !s.sort_output.truthy()
            && !s.return_items.truthy()
            && !s.discard_items.truthy()
            && !l.guard
            && s.liquid_inputs.is_empty()
            && s.liquid_outputs.is_empty()
    };
    let mut bands: Vec<Vec<usize>> = Vec::new();
    let mut early = 0.0;
    for i in 0..lines.len() {
        let moved = js::sum(lines[i].here.iter().map(|p| p.rate));
        let join = match bands.last() {
            Some(band) => {
                a.pack != 0
                    && !erekir
                    && !has_return
                    && packable(&lines[i])
                    && packable(&lines[*band.last().unwrap()])
                    && fed.load + early + moved <= a.bus_max + 1e-9
                    && (band.iter().map(|&m| lines[m].span + 2).sum::<i32>() + lines[i].span + extra(&lines[i])) as f64
                        <= a.pack as f64
            }
            None => false,
        };
        if join {
            let band = bands.last_mut().unwrap();
            band.push(i);
            early += moved;
            let first = band[0];
            let here = std::mem::take(&mut lines[i].here);
            lines[first].here.extend(here);
        } else {
            bands.push(vec![i]);
            early = 0.0;
        }
    }
    for (i, band) in bands.iter().enumerate() {
        let mut ox = 0;
        for (j, &l) in band.iter().enumerate() {
            lines[l].ox = ox;
            lines[l].mir = i % 2 == 1;
            lines[l].mid = j < band.len() - 1;
            ox += lines[l].span + 2;
        }
    }
    if let Some(att) = &a.attempted {
        if a.flush == 0 {
            let sig = signature(&bands, &lines);
            if att.borrow().contains(&sig) {
                return Ok(None);
            }
            att.borrow_mut().insert(sig);
        }
    }
    let w: i32 = match a.dedicated.as_ref().and_then(|d| d.width) {
        Some(w) => w as i32,
        None => {
            let mut w = 2;
            for b in &bands {
                let l = &lines[*b.last().unwrap()];
                w = w.max(l.ox + l.span + extra(l));
            }
            w
        }
    };
    let mut y = 0;
    for band in &bands {
        for &l in band {
            lines[l].low_row = lines[l].nb > 0 || lines[l].k > 0;
        }
        let bus_y = y + band
            .iter()
            .map(|&l| {
                let l = &lines[l];
                if l.dense {
                    l.sz + 1
                } else if l.nb > 0 {
                    l.sz + 2
                } else if l.low_row {
                    1
                } else {
                    0
                }
            })
            .max()
            .unwrap();
        let mut next = 0;
        for &li in band {
            let s = &order[li];
            let l = &mut lines[li];
            l.bus_y = bus_y;
            l.y0 = if band.len() > 1 {
                bus_y
                    - if l.nb > 0 {
                        l.sz + 2
                    } else if l.low_row {
                        1
                    } else {
                        0
                    }
            } else {
                y
            };
            let south_clearance = l.k > 0 || l.n > 1 || has_bus && !l.skip_bus;
            l.gap = if l.dense {
                0
            } else if erekir && south_clearance && s.liquid_dirs.values().any(|&d| d == 3) {
                3
            } else {
                gap
            };
            l.top_y = l.bus_y + l.sz + l.gap;
            next = next.max(
                l.top_y
                    + if s.sort_output.truthy() || s.return_items.truthy() {
                        4
                    } else if !s.liquid_inputs.is_empty() || !s.liquid_outputs.is_empty() {
                        2
                    } else {
                        1
                    },
            );
        }
        y = next;
    }

    let mut c = Ctx {
        order,
        a,
        erekir,
        phase,
        bridge,
        pipe,
        router,
        bus_block,
        gap,
        has_bus,
        has_return,
        raw_keys,
        w,
        lines,
        stages: order.iter().map(|s| Rc::new(s.clone())).collect(),
        ts: Vec::new(),
        tiles: IndexMap::new(),
        occupied: IndexMap::new(),
        bodies: Vec::new(),
        consumers: Vec::new(),
        crafters: Vec::new(),
        reserved: IndexSet::new(),
        native_links: Vec::new(),
        native_ports: IndexSet::new(),
        pickups: IndexSet::new(),
        relay_block: false,
        no_relay: IndexSet::new(),
        lane_box: false,
        excess: None,
        items: IndexMap::new(),
        outs: IndexMap::new(),
        dedicated_outs: Vec::new(),
        byproducts: Vec::new(),
        liquid_ports: IndexMap::new(),
        seeds: Vec::new(),
        boosters: Vec::new(),
        boost_targets: Vec::new(),
        internal: IndexSet::new(),
        fuel_spot_count: IndexMap::new(),
        gas_collectors,
        spots: Vec::new(),
    };

    match row {
        Some(Row::Compact) => {
            return match (erekir, order.len()) {
                (false, 1) => c.weaver_bank(),
                (false, _) => c.spore_row(),
                (true, 1) => c.electrolysis_row(),
                (true, _) => c.oxide_row(),
            };
        }
        Some(Row::Wet(bank)) => {
            c.wet_row(bank)?;
            let nodes = c.place_power(true)?;
            return Ok(Some(c.finish(&nodes)));
        }
        Some(Row::Generators(bank)) => return bank.place(&mut c).map(Some),
        Some(Row::Strip(strip)) => return strip.place(&mut c).map(Some),
        Some(Row::Field(field)) => return field.place(&mut c).map(Some),
        Some(Row::Blast) => return c.blast_rows().map(Some),
        Some(Row::Pods(field)) => return c.pod_field(&field).map(Some),
        Some(Row::Pyratite(columns)) => return c.pyratite_rows(columns).map(Some),
        Some(Row::Mixers(mixers)) => return mixers.place(&mut c).map(Some),
        Some(Row::Alloys(alloys)) => return alloys.place(&mut c).map(Some),
        Some(Row::Weavers(block)) => return block.place(&mut c).map(Some),
        Some(Row::Boosted(block)) => return block.place(&mut c).map(Some),
        Some(Row::Fabric(fabric)) => return fabric.place(&mut c).map(Some),
        Some(Row::Pumps) => {
            c.pump_row()?;
            let nodes = c.place_power(true)?;
            return Ok(Some(c.finish(&nodes)));
        }
        Some(Row::Extractors) => {
            c.extractor_row()?;
            let nodes = c.place_power(true)?;
            return Ok(Some(c.finish(&nodes)));
        }
        Some(Row::Melters) => {
            c.melter_rows()?;
            let nodes = c.place_power(true)?;
            return Ok(Some(c.finish(&nodes)));
        }
        Some(Row::Pulverizers) => {
            c.pulverizer_rows()?;
            let nodes = c.place_power(true)?;
            return Ok(Some(c.finish(&nodes)));
        }
        None => {}
    }
    if a.dedicated.is_some() {
        c.dedicated()?;
    }
    if a.flush != 0 && !c.flush()? {
        return Ok(None);
    }
    if a.split_raw {
        if a.paired_rows {
            c.paired_rows()?;
        } else {
            c.split_raw()?;
        }
    }
    if a.unit_shelf != 0 {
        c.unit_shelf()?;
    }
    if a.isolated_items != 0 {
        c.isolated_items()?;
    }
    c.bus()?;
    if a.lanes {
        match c.lanes() {
            Err(e) if e == lanes::MIXED_PANELS && !a.panel_gap => {
                let mut apart = args.clone();
                apart.panel_gap = true;
                apart.attempted = None;
                return layout(order, &apart);
            }
            laid => laid?,
        }
    }
    c.item_feeds()?;
    if erekir && a.dedicated.is_none() {
        c.erekir_ducts()?;
    }
    c.liquids()?;
    c.overdrive()?;
    if a.banked_lanes
        && !a.allow_shared_fuel
        && c.items
            .values()
            .any(|ps| ps.iter().filter(|p| p.rate < BUS_MAX_PHASE - 1e-9).count() > 1)
    {
        return Err("no jam-free lanes: projector fuel and raw banks share an external resource".into());
    }
    let nodes = c.run_power()?;
    let out_lay = c.finish(&nodes);

    if a.fold != 0 && a.banked_lanes && !a.prefer_bridge && !erekir && out_lay.tiles.iter().any(|t| t.block == PHASE) {
        let mut alt_args = args.clone();
        alt_args.lanes = a.lanes;
        alt_args.prefer_bridge = true;
        if let Ok(Some(alt)) = layout(order, &alt_args) {
            if alt.width * alt.height <= out_lay.width * out_lay.height {
                let count_ph = |l: &Lay| l.tiles.iter().filter(|t| t.block == PHASE).count();
                let long_low = |l: &Lay| {
                    l.tiles
                        .iter()
                        .filter(|t| {
                            t.block == PHASE
                                && t.rate.unwrap_or(BUS_MAX_PHASE) <= BUS_MAX + 1e-9
                                && t.point().is_some_and(|p| p[0].abs() + p[1].abs() > 4)
                        })
                        .count()
                };
                if long_low(&alt) < long_low(&out_lay)
                    || (long_low(&alt) == long_low(&out_lay) && count_ph(&alt) < count_ph(&out_lay))
                {
                    return Ok(Some(alt));
                }
            }
        }
    }
    Ok(Some(out_lay))
}

/// `JSON.stringify(bands.map(b => b.map(l => [l.k, !!l.dense, l.here])))`.
fn signature(bands: &[Vec<usize>], lines: &[Line]) -> String {
    let mut s = String::from("[");
    for (i, b) in bands.iter().enumerate() {
        if i > 0 {
            s.push(',');
        }
        s.push('[');
        for (j, &l) in b.iter().enumerate() {
            if j > 0 {
                s.push(',');
            }
            let l = &lines[l];
            s.push_str(&format!("[{},{},[", l.k, l.dense));
            for (h, p) in l.here.iter().enumerate() {
                if h > 0 {
                    s.push(',');
                }
                s.push_str(&format!(
                    "{{\"res\":{},\"rate\":{}}}",
                    serde_json::to_string(&p.res).unwrap(),
                    json_num(p.rate)
                ));
            }
            s.push_str("]]");
        }
        s.push(']');
    }
    s.push(']');
    s
}

/// A number as `JSON.stringify` prints it.
pub(crate) fn json_num(x: f64) -> String {
    if x.is_finite() {
        js::num_str(x)
    } else {
        "null".into()
    }
}

impl Ctx<'_> {
    /// The final `ports`, tile shift and `outLay`.
    fn finish(&mut self, nodes: &[power::Node]) -> Lay {
        self.finish_with_outlets(nodes, &IndexMap::new())
    }

    fn finish_with_outlets(&mut self, nodes: &[power::Node], groups: &IndexMap<String, Vec<T>>) -> Lay {
        let a = self.a;
        let all = self.all_tiles();
        let min_x = all.iter().map(|&t| self.ts[t].x - self.tlo(t)).min().unwrap();
        let min_y = all.iter().map(|&t| self.ts[t].y - self.tlo(t)).min().unwrap();
        let at = |x: i32, y: i32| -> Pt { [x - min_x, y - min_y] };
        let at_t = |c: &Ctx, t: T| -> Pt { at(c.ts[t].x, c.ts[t].y) };
        let inlets = |c: &Ctx, grouped: &IndexMap<String, Vec<ctx::Feed>>| -> IndexMap<String, Vec<Port>> {
            grouped
                .iter()
                .map(|(res, ps)| {
                    (
                        res.clone(),
                        ps.iter()
                            .map(|f| Port {
                                at: at_t(c, f.t),
                                rate: f.rate,
                                from: SIDES[((c.ts[f.t].rot + 2) % 4) as usize].to_string(),
                                block: c.ts[f.t].block.clone(),
                            })
                            .collect(),
                    )
                })
                .collect()
        };
        let outlet = |c: &Ctx, o: &ctx::Out, p: &ProductPort| -> ProductPort {
            let t = &c.ts[o.t];
            let mark = o.mark.map_or(at(t.x, t.y), |m| at(m.0, m.1));
            let medium = if t.block == "conveyor" || t.block == "titanium-conveyor" {
                Some("conveyor".to_string())
            } else {
                p.medium.clone()
            };
            ProductPort {
                at: at(t.x, t.y),
                mark,
                side: o
                    .side
                    .clone()
                    .unwrap_or_else(|| SIDES[t.rot.rem_euclid(4) as usize].to_string()),
                medium,
                ..p.clone()
            }
        };
        let fed = &a.fed;
        let mut products: IndexMap<String, ProductPort> = IndexMap::new();
        for (res, fp) in &fed.products {
            let mut p = ProductPort {
                rate: fp.rate,
                at_least: Some(fp.at_least),
                kind: fp.kind.clone(),
                naval: fp.naval,
                ..Default::default()
            };
            if self.internal.contains(res) {
                let od = a.overdrive.as_ref().unwrap();
                let internal = od
                    .internal
                    .as_ref()
                    .and_then(|m| m.get(res))
                    .copied()
                    .unwrap_or(f64::NAN);
                let fuel = od.fuel.get(res).copied().unwrap_or(f64::NAN);
                let n = self.fuel_spot_count.get(res).copied().unwrap_or(0) as f64;
                let surplus = js::max2(0.0, internal - n * fuel);
                p.at_least = Some(true);
                p.surplus = Some(surplus);
                if !(p.rate > 0.0) {
                    p.spare = Some(true);
                }
            }
            let o = self.outs.get(res).expect("product outlet").clone();
            let mut port = outlet(self, &o, &p);
            let outlets = groups.get(res).unwrap_or(&self.dedicated_outs);
            if outlets.len() > 1
                && (a.split_raw
                    || a.erekir && outlets.contains(&o.t)
                    || a.dedicated
                        .as_ref()
                        .and_then(|d| d.output.as_ref())
                        .is_some_and(|o| &o.0 == res))
            {
                let n = outlets.len() as f64;
                port.outlets = Some(
                    outlets
                        .iter()
                        .map(|&t| {
                            let q = ProductPort {
                                rate: if a.split_raw {
                                    self.ts[t].rate.unwrap()
                                } else {
                                    p.rate / n
                                },
                                ..p.clone()
                            };
                            outlet(
                                self,
                                &ctx::Out {
                                    t,
                                    mark: None,
                                    side: None,
                                },
                                &q,
                            )
                        })
                        .collect(),
                );
            }
            products.insert(res.clone(), port);
        }
        let erekir = self.erekir;
        let ports = Ports {
            items: inlets(self, &self.items),
            products,
            excess: self.excess.map(|t| at_t(self, t)),
            excess_side: self
                .excess
                .map(|t| SIDES[self.ts[t].rot.rem_euclid(4) as usize].to_string()),
            node: nodes.first().map(|n| at(n.x, n.y)),
            powered: self.consumers.iter().map(|&c| at_t(self, self.bodies[c].t)).collect(),
            overdrive: if self.boosters.is_empty() {
                None
            } else {
                let od = a.overdrive.as_ref().unwrap();
                Some(OverdrivePorts {
                    at: self.boosters.iter().map(|b| at_t(self, b.t)).collect(),
                    feeds: self
                        .boosters
                        .iter()
                        .map(|b| {
                            b.feeds
                                .iter()
                                .map(|f| match f {
                                    ctx::FeedRef::Tile(t) => at_t(self, *t),
                                    ctx::FeedRef::Spot(s) => {
                                        let (x, y) = self.spot_xy(*s);
                                        at(x, y)
                                    }
                                })
                                .collect()
                        })
                        .collect(),
                    targets: self
                        .boost_targets
                        .iter()
                        .map(|&c| at_t(self, self.bodies[c].t))
                        .collect(),
                    mult: od.mult,
                    range: od.range,
                    internal: if self.internal.is_empty() {
                        None
                    } else {
                        Some(self.internal.iter().cloned().collect())
                    },
                })
            },
            planet: erekir.then(|| "erekir".to_string()),
            power_feed: if erekir {
                nodes.first().and_then(|n| n.feed).map(|f| at(f.0, f.1))
            } else {
                None
            },
            liquids: inlets(self, &self.liquid_ports),
            byproducts: self
                .byproducts
                .iter()
                .map(|p| Byproduct {
                    at: at_t(self, p.t),
                    resources: p.res.clone(),
                    liquid: p.liquid,
                })
                .collect(),
            seeds: self
                .seeds
                .iter()
                .map(|p| Seed {
                    at: at_t(self, p.mark.unwrap_or(p.t)),
                    craft_at: at_t(self, p.t),
                    res: p.res.clone(),
                    amount: p.amount,
                    liquid: p.liquid,
                })
                .collect(),
            ..Default::default()
        };
        for &t in &all {
            self.ts[t].x -= min_x;
            self.ts[t].y -= min_y;
        }
        let width = all.iter().map(|&t| self.ts[t].x + self.thi(t) + 1).max().unwrap();
        let height = all.iter().map(|&t| self.ts[t].y + self.thi(t) + 1).max().unwrap();
        let rows = self
            .lines
            .iter()
            .flat_map(|l| {
                let s = &self.order[l.k];
                let list: Vec<&Stage> = match &s.lane {
                    Some(ln) => ln.iter().collect(),
                    None => vec![s],
                };
                list.into_iter()
                    .map(|s| LayRow {
                        block: s.block.clone(),
                        out: s.out.clone(),
                        n: if s.unit { 1.0 } else { s.count },
                        inputs: needs(s),
                    })
                    .collect::<Vec<_>>()
            })
            .collect();
        Lay {
            tiles: all.iter().map(|&t| self.ts[t].clone()).collect(),
            width,
            height,
            ports,
            phase: a.phase || a.banked_lanes || a.flush_phase,
            rows: Some(rows),
            banked_lanes: a.banked_lanes.then_some(true),
            folded_lanes: (a.fold != 0).then_some(true),
            ..Default::default()
        }
    }
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_layout(args: &[Value]) -> Result<Outcome, String> {
    let order: Vec<Stage> = arg(args, 0)?;
    let opts: LayoutArgs = arg(args, 1)?;
    let out = match layout(&order, &opts) {
        Ok(lay) => Outcome::value(lay.as_ref().map_or_else(undefined, encode)),
        Err(msg) => Outcome::thrown(msg),
    };
    // `attempted` is the only argument layout mutates.
    let attempted = opts.attempted.as_ref().map_or_else(undefined, |a| encode(&*a.borrow()));
    Ok(out.with_after(1, Some("attempted"), attempted))
}
