//! Narrow, directly fed Serpulo banks. Each lane carries only its own item;
//! the shared output belt never doubles as an input or excess line.
use crate::consts::{L, MAX_LINKS, R, U};
use crate::hub_ports::footprint;
use crate::types::{Config, Fed, Lay, Overdrive, OverdrivePorts, Port, ProductPort, Pt, Stage, Tile};

const DOWN: i32 = 3;
// Leave some room below the sustained capacity of the titanium merge belt.
const MERGE: f64 = 10.0;

use super::{
    area, better, fits_schem, minimize_phases, no_larger_tiles, single_inlets, tighten, tile_copies, Core, FactoryCtx,
    FactoryOpts, FactoryOut, Plan, Rc, TileCopiesOpts, TileFallback, TiledLay, BUS_MAX,
};

#[derive(Clone, Copy)]
enum Family {
    Phase,
    Surge,
    SurgeExternal,
    AlloyGlass,
    SiliconSurge,
    GlassPhase,
}

impl Core {
    fn strip_family(&self) -> Option<Family> {
        let plan = &self.ctx.plan;
        if !self.serpulo_only || !self.combine || self.ctx.opts.input_vault || self.generation().is_some()
            || !plan.credits.is_empty() || !plan.unit_lanes.is_empty()
        {
            return None;
        }
        let has = |block: &str| plan.lines.iter().any(|s| s.block == block);
        Some(match plan.lines.len() {
            1 if has("phase-weaver") => Family::Phase,
            1 if has("surge-smelter") && !self.fueled => Family::SurgeExternal,
            2 if has("phase-weaver") && has("silicon-smelter") && self.fueled => Family::Phase,
            2 if has("surge-smelter") && has("silicon-smelter") && !self.fueled => {
                if plan.targets.contains_key("silicon") { Family::SiliconSurge } else { Family::Surge }
            }
            2 if has("kiln") && has("phase-weaver") && self.overdrive.is_none() => Family::GlassPhase,
            3 if has("surge-smelter") && has("silicon-smelter") && has("phase-weaver") && self.fueled => Family::Surge,
            3 if has("surge-smelter") && has("silicon-smelter") && has("kiln") && self.overdrive.is_none() => Family::AlloyGlass,
            _ => return None,
        })
    }

    pub(super) fn prefer_direct_strips(&self, winner: FactoryOut) -> FactoryOut {
        let Some(family) = self.strip_family() else { return winner };
        if winner.copies > 64.0 { return winner; }
        let mut best: Option<FactoryOut> = None;
        let mut best_tiled: Option<FactoryOut> = None;
        for n in 1..=(winner.copies as i32 + 4).min(64) {
            let copies = f64::from(n);
            let Ok(fed) = self.sized(copies, 1.0, None) else { continue };
            if fed.why.is_some() || !fed.liquids.is_empty()
                || fed.stages.iter().any(|s|
                s.unit || s.random || !s.power || s.lane.is_some()
                || s.item_outputs.len() != 1 || !s.liquid_inputs.is_empty() || !s.liquid_outputs.is_empty())
            {
                continue;
            }
            let od = self.fuel_od(&fed);
            for double in [false, true] {
                let Some(lay) = build(family, &fed, od.as_ref(), double, false).and_then(single_inlets) else { continue };
                if !fits_schem(&lay) || f64::from(area(&lay)) * copies >= f64::from(area(&winner.lay)) * winner.copies {
                    continue;
                }
                let candidate = FactoryOut::new(fed.clone(), lay, copies);
                if better(&candidate, best.as_ref().unwrap_or(&winner)) {
                    best = Some(candidate.clone());
                }
                if winner.copies == 1.0 && copies > 1.0
                    && tile_copies(&candidate.lay, copies, &TileCopiesOpts::default()).is_some()
                    && better(&candidate, best_tiled.as_ref().unwrap_or(&winner))
                {
                    best_tiled = Some(candidate);
                }
            }
        }
        let Some(mut best) = best else { return winner };
        best.horizon_tile = winner.horizon_tile;
        best.tile_fallback = winner.tile_fallback;
        if winner.copies > 1.0 && best.copies > 1.0 {
            let mut single = winner.lay;
            minimize_phases(&mut single, BUS_MAX / winner.copies);
            if tile_copies(&single, winner.copies, &TileCopiesOpts::default()).is_some() {
                best.tile_fallback = Some(TileFallback::Ready(TiledLay { lay: single, copies: winner.copies }));
            }
        } else if winner.copies == 1.0 && best.copies > 1.0
            && tile_copies(&best.lay, best.copies, &TileCopiesOpts::default()).is_none()
        {
            if let Some(mut tiled) = best_tiled {
                tiled.horizon_tile = best.horizon_tile;
                tiled.tile_fallback = best.tile_fallback;
                return tiled;
            }
            // Preserve the incumbent's single-schematic export.
            return FactoryOut::new(winner.fed, winner.lay, winner.copies);
        }
        best
    }
}

/// Compare against the finished, tightened incumbent rather than the looser
/// candidates in the general search. This also lets us keep its tiled export.
pub(super) fn prefer_surge_sandwich(plan: &Plan, opts: &FactoryOpts, winner: &mut FactoryOut) {
    if opts.input_vault || !opts.combine || winner.copies > 64.0
        || !plan.lines.iter().any(|s| s.block == "surge-smelter")
        || !plan.lines.iter().any(|s| s.block == "silicon-smelter")
    {
        return;
    }
    let core = Core::new(Rc::new(FactoryCtx { plan: plan.clone(), opts: opts.clone() }));
    let Some(family @ (Family::Surge | Family::AlloyGlass | Family::SiliconSurge)) = core.strip_family() else {
        return;
    };
    let Some(product) = plan.targets.get("surge-alloy") else { return };
    let first = (product / MERGE - 1e-9).ceil().max(1.0) as i32;
    let mut best = None;
    let inc_tiles = f64::from(area(&winner.lay)) * winner.copies;
    for n in first..=(winner.copies as i32 + 4).min(64) {
        let copies = f64::from(n);
        let Ok(fed) = core.sized(copies, 1.0, None) else { continue };
        if fed.why.is_some() || !fed.liquids.is_empty() || fed.stages.iter().any(|s|
            s.unit || s.random || !s.power || s.lane.is_some()
                || s.item_outputs.len() != 1 || !s.liquid_inputs.is_empty() || !s.liquid_outputs.is_empty())
        {
            continue;
        }
        let od = core.fuel_od(&fed);
        for double in [false, true] {
            let Some(lay) = build(family, &fed, od.as_ref(), double, true).and_then(single_inlets).filter(fits_schem) else { continue };
            let candidate = FactoryOut::new(fed.clone(), lay, copies);
            if f64::from(area(&candidate.lay)) * copies >= inc_tiles
                || !no_larger_tiles(&candidate, winner)
                || best.as_ref().is_some_and(|b| !better(&candidate, b))
                || winner.copies == 1.0 && copies > 1.0
                    && tile_copies(&candidate.lay, copies, &TileCopiesOpts::default()).is_none()
            {
                continue;
            }
            best = Some(candidate);
        }
    }
    let Some(mut best) = best else { return };
    minimize_phases(&mut best.lay, BUS_MAX / best.copies);
    tighten(&mut best, opts);
    best.horizon_tile = winner.horizon_tile.take();
    best.tile_fallback = winner.tile_fallback.take();
    if winner.copies > 1.0 && best.copies > 1.0
        && tile_copies(&winner.lay, winner.copies, &TileCopiesOpts::default()).is_some()
    {
        best.tile_fallback = Some(TileFallback::Ready(TiledLay {
            lay: std::mem::take(&mut winner.lay),
            copies: winner.copies,
        }));
    }
    *winner = best;
}

#[derive(Default)]
struct Strip {
    lay: Lay,
    nodes: Vec<Pt>,
}

impl Strip {
    fn put(&mut self, block: &str, [x, y]: Pt, d: i32, size: i32) {
        self.lay.tiles.push(Tile::new(block, x, y, d, size));
    }

    fn machine(&mut self, stage: &Stage, at: Pt) {
        self.put(&stage.block, at, R, stage.size);
        self.lay.ports.powered.push(at);
    }

    fn inlet(&mut self, res: &str, rate: f64, at: Pt, d: i32, armored: bool) -> Option<()> {
        if !(rate > 0.0 && rate <= 11.0 + 1e-9) {
            return None;
        }
        let block = if armored { "armored-conveyor" } else { crate::shared::belt_for(rate) };
        self.put(block, at, d, 1);
        let from = match d {
            L => "east",
            R => "west",
            DOWN => "north",
            U => "south",
            _ => return None,
        };
        self.lay.ports.items.entry(res.into()).or_default().push(Port {
            at, rate, block: block.into(), from: from.into(),
        });
        Some(())
    }

    fn collector(&mut self, fed: &Fed, res: &str, lo: i32, hi: i32, d: i32, fuel: f64) -> Option<()> {
        let product = fed.products.get(res)?;
        if product.kind != "item" || product.rate < 0.0 || product.rate + fuel > MERGE + 1e-9 {
            return None;
        }
        let block = crate::shared::belt_for(product.rate + fuel);
        for y in lo..hi {
            let b = if fuel > 0.0 && y == 2 {
                "underflow-gate"
            } else if fuel > 0.0 && (y == 3 || y == 4) {
                "armored-conveyor"
            } else {
                block
            };
            self.put(b, [0, y], d, 1);
        }
        let at = [0, if d == DOWN { lo } else { hi - 1 }];
        self.lay.ports.products.insert(res.into(), ProductPort {
            at, mark: at, side: if d == DOWN { "south" } else { "north" }.into(),
            medium: Some("conveyor".into()), kind: "item".into(), rate: product.rate,
            at_least: Some(product.at_least || fuel > 0.0), ..Default::default()
        });
        Some(())
    }

    fn finish(mut self, fed: &Fed) -> Option<Lay> {
        // The exact per-copy recipe balance must be preserved, including
        // resources shared by different strips and the projector's fuels.
        for (res, rate) in &fed.raw {
            if (self.lay.ports.items.get(res)?.iter().map(|p| p.rate).sum::<f64>() - rate).abs() > 1e-7 {
                return None;
            }
        }
        if self.lay.ports.items.keys().any(|r| !fed.raw.contains_key(r)
            && !self.lay.ports.overdrive.as_ref().is_some_and(|od|
                self.lay.ports.items[r].iter().all(|p| od.feeds.iter().flatten().any(|at| *at == p.at))))
        {
            return None;
        }
        if self.lay.ports.products.len() != fed.products.len() { return None }
        // Wire adjacent row nodes and attach each consumer to the nearest
        // reachable node. Leave one link at the head for the player's grid.
        let mut links: Vec<Vec<Pt>> = vec![Vec::new(); self.nodes.len()];
        let dist = |[x, y]: Pt, [a, b]: Pt| (x-a).pow(2) + (y-b).pow(2);
        let mut reached = vec![false; self.nodes.len()];
        *reached.first_mut()? = true;
        for _ in 1..self.nodes.len() {
            let (i, j) = (0..self.nodes.len()).filter(|&i| reached[i])
                .flat_map(|i| (0..self.nodes.len()).map(move |j| (i, j)))
                .filter(|&(i, j)| !reached[j] && dist(self.nodes[i], self.nodes[j]) <= 36)
                .min_by_key(|&(i, j)| dist(self.nodes[i], self.nodes[j]))?;
            links[i].push(self.nodes[j]);
            links[j].push(self.nodes[i]);
            reached[j] = true;
        }
        for &at in &self.lay.ports.powered {
            let i = (0..self.nodes.len())
                .filter(|&i| links[i].len() + usize::from(i == 0) < MAX_LINKS && dist(self.nodes[i], at) <= 32)
                .min_by_key(|&i| dist(self.nodes[i], at))?;
            links[i].push(at);
        }
        if links.iter().any(|l| l.len() > MAX_LINKS) { return None }
        self.lay.ports.node = self.nodes.first().copied();
        for ([x, y], targets) in self.nodes.into_iter().zip(links) {
            let mut node = Tile::new("power-node", x, y, R, 1);
            node.config = Some(Config {
                links: Some(targets.into_iter().map(|[a, b]| [a - x, b - y]).collect()),
                ..Default::default()
            });
            self.lay.tiles.push(node);
        }
        let mut occupied = std::collections::HashSet::new();
        for t in &self.lay.tiles {
            for (x, y) in footprint(t) {
                if !occupied.insert((x, y)) { return None }
            }
        }
        for p in self.lay.ports.items.values().flatten() {
            let [x, y] = p.at;
            let (dx, dy) = match p.from.as_str() {
                "east" => (1, 0),
                "west" => (-1, 0),
                "north" => (0, 1),
                "south" => (0, -1),
                _ => return None,
            };
            if occupied.contains(&(x + dx, y + dy)) { return None }
        }
        let x_min = occupied.iter().map(|&(x, _)| x).min()?;
        let x_max = occupied.iter().map(|&(x, _)| x).max()?;
        let y_max = occupied.iter().map(|&(_, y)| y).max()?;
        self.lay.width = x_max - x_min + 1;
        self.lay.height = y_max + 1;
        for t in &mut self.lay.tiles { t.x -= x_min; }
        let shift = |p: &mut Pt| p[0] -= x_min;
        for p in self.lay.ports.items.values_mut().flatten() { shift(&mut p.at); }
        for p in self.lay.ports.products.values_mut() { shift(&mut p.at); shift(&mut p.mark); }
        self.lay.ports.powered.iter_mut().chain(self.lay.ports.node.iter_mut()).for_each(shift);
        if let Some(od) = &mut self.lay.ports.overdrive {
            od.at.iter_mut().chain(od.targets.iter_mut()).chain(od.feeds.iter_mut().flatten()).for_each(shift);
        }
        Some(self.lay)
    }
}

fn close(a: f64, b: f64) -> bool { (a - b).abs() < 1e-8 }

fn standard(stage: &Stage, output: &str, speed: f64, inputs: &[(&str, f64)], size: i32) -> Option<()> {
    let boost = stage.boost.max(1.0);
    (stage.size == size && stage.inputs.len() == inputs.len()
        && close(*stage.item_outputs.get(output)?, speed * boost)
        && inputs.iter().all(|&(res, r)| stage.inputs.get(res).is_some_and(|&s| close(s, r * boost))))
        .then_some(())
}

const SI_INPUTS: &[(&str, f64)] = &[("coal", 1.5), ("sand", 3.0)];
const PHASE_INPUTS: &[(&str, f64)] = &[("thorium", 2.0), ("sand", 5.0)];
const KILN_INPUTS: &[(&str, f64)] = &[("lead", 2.0), ("sand", 2.0)];
const SURGE_INPUTS: &[(&str, f64)] = &[("titanium", 1.6), ("copper", 2.4), ("lead", 3.2), ("silicon", 2.4)];

/// Direct-fed 2×2 machines, one or two columns beside the collector.
fn small_row(strip: &mut Strip, stage: &Stage, inputs: &[(&str, f64)], count: i32, runs: f64, start: i32, double: bool) -> Option<i32> {
    if !(1..=24).contains(&count) { return None }
    let columns = if double { 2 } else { 1 };
    let mut end = start;
    for i in 0..count {
        let row = i / columns;
        let side = if i % columns == 0 { 1 } else { -1 };
        let y = start + 1 + 2 * row + row / 2;
        if i % (2 * columns) == 0 { strip.nodes.push([1, y - 1]); }
        strip.machine(stage, [if side == 1 { 1 } else { -2 }, y]);
        for (j, &(res, r)) in inputs.iter().enumerate() {
            strip.inlet(res, r * runs, [side * 3, y + j as i32], if side == 1 { L } else { R }, false)?;
        }
        end = y + 2;
    }
    Some(end)
}

fn phase_row(strip: &mut Strip, fed: &Fed, od: Option<&Overdrive>, double: bool) -> Option<()> {
    let weaver = fed.stages.iter().find(|s| s.block == "phase-weaver")?;
    standard(weaver, "phase-fabric", 0.5, PHASE_INPUTS, 2)?;
    let fuel = od.and_then(|o| o.internal.as_ref()).and_then(|r| r.get("phase-fabric")).copied().unwrap_or(0.0);
    let si_fuel = od.and_then(|o| o.internal.as_ref()).and_then(|r| r.get("silicon")).copied().unwrap_or(0.0);
    let rate = fed.products.get("phase-fabric")?.rate + fuel;
    let cap = (0.5 * weaver.boost.max(1.0)).min(1.09);
    let count = (rate / cap - 1e-9).ceil() as i32;
    let start = match od {
        None => 0,
        Some(o) if o.block == "overdrive-dome" && o.size == 3 => if si_fuel > 0.0 { 6 } else { 3 },
        Some(o) if o.block == "overdrive-projector" && o.size == 2 && fuel == 0.0 => 2,
        _ => return None,
    };
    let end = small_row(strip, weaver, PHASE_INPUTS, count, 2.0 * rate / f64::from(count), start, double)?;
    strip.collector(fed, "phase-fabric", 0, end, DOWN, fuel)?;
    if let Some(od) = od {
        let at = if od.size == 3 { [2, 1] } else { [1, 0] };
        let mut feeds = Vec::new();
        let mut internal_res = Vec::new();
        if si_fuel > 0.0 {
            let si = fed.stages.iter().find(|s| s.block == "silicon-smelter")?;
            standard(si, "silicon", 1.5, SI_INPUTS, 2)?;
            strip.machine(si, [1, 3]);
            strip.inlet("coal", si_fuel, [3, 3], L, false)?;
            strip.inlet("sand", 2.0 * si_fuel, [3, 4], L, false)?;
            if let Some(sp) = fed.products.get("silicon") {
                if sp.rate > 1e-9 {
                    return None;
                }
                strip.put("conveyor", [2, 5], R, 1);
                strip.put("conveyor", [3, 5], R, 1);
                strip.lay.ports.products.insert("silicon".into(), ProductPort {
                    at: [3, 5], mark: [3, 5], side: "east".into(),
                    medium: Some("conveyor".into()), kind: "item".into(), rate: 0.0,
                    at_least: Some(true), surplus: Some((1.5 * si.boost.max(1.0) - si_fuel).max(0.0)),
                    spare: Some(true), ..Default::default()
                });
            }
        }
        for (i, (res, &burn)) in od.fuel.iter().enumerate() {
            if fuel > 0.0 && res == "phase-fabric" {
                feeds.push([0, 2]);
                internal_res.push(res.clone());
            } else if si_fuel > 0.0 && res == "silicon" {
                feeds.push([1, 3]);
                internal_res.push(res.clone());
            } else {
                let feed = [od.size + 1, at[1] + if od.size == 3 { 2 * i as i32 - 1 } else { i as i32 }];
                strip.inlet(res, burn * 1.1, feed, L, false)?;
                feeds.push(feed);
            }
        }
        if fuel > 0.0 {
            let p = strip.lay.ports.products.get_mut("phase-fabric")?;
            p.surplus = Some((fuel - od.fuel.get("phase-fabric")? * od.mult).max(0.0));
        }
        booster(strip, od, at, feeds, (!internal_res.is_empty()).then_some(internal_res))?;
    }
    Some(())
}

fn booster(strip: &mut Strip, od: &Overdrive, at: Pt, feeds: Vec<Pt>, internal: Option<Vec<String>>) -> Option<()> {
    let targets = strip.lay.ports.powered.clone();
    for t in strip.lay.tiles.iter().filter(|t| targets.contains(&[t.x, t.y])) {
        let offset = |s: i32| if s % 2 == 0 { 0.5 } else { 0.0 };
        let dx = f64::from(t.x - at[0]) + offset(t.size) - offset(od.size);
        let dy = f64::from(t.y - at[1]) + offset(t.size) - offset(od.size);
        if dx.hypot(dy) > od.range - 0.25 { return None }
    }
    strip.put(&od.block, at, R, od.size);
    strip.lay.ports.powered.push(at);
    strip.lay.ports.overdrive = Some(OverdrivePorts {
        at: vec![at], feeds: vec![feeds], targets, mult: od.mult, range: od.range, internal,
    });
    Some(())
}

fn surge_row(strip: &mut Strip, fed: &Fed, od: Option<&Overdrive>, double: bool, sandwich: bool) -> Option<i32> {
    let source = fed.stages.iter().find(|s| s.block == "silicon-smelter")?;
    let sink = fed.stages.iter().find(|s| s.block == "surge-smelter")?;
    standard(source, "silicon", 1.5, SI_INPUTS, 2)?;
    standard(sink, "surge-alloy", 0.8, SURGE_INPUTS, 3)?;
    let rate = fed.products.get("surge-alloy")?.rate;
    if !(rate > 0.0 && rate <= MERGE) { return None }
    let boost = sink.boost.max(1.0);
    let cap = if sandwich { 0.8 * boost } else { (0.8 * boost).min(11.0 / 6.0) };
    let count = (rate / cap - 1e-9).ceil() as i32;
    let per = rate / f64::from(count);
    let paired = 2.0 * per > source.boost.max(1.0) + 1e-9;
    // A lone silicon smelter sits above its own surge smelter. Leave a
    // gap before the next row so it cannot also feed the next surge smelter.
    let row_gap = i32::from(sandwich && !paired);
    let stride = if sandwich && paired { 7 } else if paired { 9 } else { 6 };
    let fuel_pf = od.and_then(|o| o.internal.as_ref()).and_then(|r| r.get("phase-fabric")).copied().unwrap_or(0.0);
    if od.and_then(|o| o.internal.as_ref()).is_some_and(|r| r.keys().any(|k| k != "phase-fabric")) {
        return None;
    }
    let columns = if double { 2 } else { 1 };
    let rows = (count + columns - 1) / columns;
    let mid = match od {
        Some(o) if o.block == "overdrive-projector" && o.size == 2 && rows >= 2 => Some(rows / 2),
        _ => None,
    };
    let start = match od {
        None => 0,
        Some(o) if o.block == "overdrive-projector" && o.size == 2 && fuel_pf == 0.0 => if mid.is_some() { 0 } else { 2 },
        Some(o) if o.block == "overdrive-dome" && o.size == 3 => if fuel_pf > 0.0 { 6 + i32::from(sandwich) } else { 3 },
        _ => return None,
    };
    let end = start + stride * rows - row_gap + if mid.is_some() { 2 } else { 0 };
    if end > 64 { return None }
    for i in 0..count {
        let side = if i % columns == 0 { 1 } else { -1 };
        let row = i / columns;
        let y = start + stride * row + if mid.is_some_and(|m| row >= m) { 2 } else { 0 };
        if sandwich {
            surge_sandwich(strip, source, sink, side, y, per, paired)?;
            continue;
        }
        let at = |x, dy, size: i32| [(x + 2) * side - i32::from(side < 0 && size % 2 == 0), y + dy];
        let d = if side == 1 { L } else { R };
        strip.machine(sink, at(1, 2, 3));
        strip.put("conveyor", [side, y + 2], d, 1);
        strip.machine(source, at(0, 4, 2));
        if paired {
            strip.machine(source, at(2, 4, 2));
            strip.put("container", at(1, 7, 2), R, 2);
            for x in 1..=2 { strip.put("unloader", at(x, 6, 1), R, 1); }
        }
        let (x, yy) = if paired { (3, 7) } else { (2, 4) };
        strip.inlet("sand", 6.0 * per, at(x, yy + 1, 1), d, false)?;
        strip.inlet("coal", 3.0 * per, at(x, yy, 1), d, !paired)?;
        for (j, &(res, r)) in SURGE_INPUTS[..3].iter().enumerate() {
            strip.inlet(res, r * 1.25 * per, at(3, 1 + j as i32, 1), d, paired && res == "lead")?;
        }
        strip.nodes.push([side, y]);
        strip.nodes.push([side, y + if paired { 6 } else { 5 }]);
    }
    strip.collector(fed, "surge-alloy", 0, end, DOWN, 0.0)?;
    if fuel_pf > 0.0 {
        for y in [3, 4] {
            let block = crate::shared::belt_for(rate);
            if let Some(t) = strip.lay.tiles.iter_mut().find(|t| t.x == 0 && t.y == y && t.block == block) {
                t.block = "armored-conveyor".into();
            }
        }
    }
    if let Some(od) = od {
        let at = if let Some(m) = mid {
            [1, m * stride]
        } else {
            [if od.size == 3 { 2 } else { 1 }, if od.size == 3 { 1 } else { 0 }]
        };
        let mut feeds = Vec::new();
        let mut internal_res = Vec::new();
        if fuel_pf > 0.0 {
            let weaver = fed.stages.iter().find(|s| s.block == "phase-weaver")?;
            standard(weaver, "phase-fabric", 0.5, PHASE_INPUTS, 2)?;
            strip.machine(weaver, [1, 3]);
            strip.inlet("thorium", 4.0 * fuel_pf, [3, 3], L, false)?;
            strip.inlet("sand", 10.0 * fuel_pf, [3, 4], L, false)?;
            strip.nodes.push([1, 5]);
            if let Some(sp) = fed.products.get("phase-fabric") {
                if sp.rate > 1e-9 {
                    return None;
                }
                strip.put("conveyor", [2, 5], R, 1);
                strip.put("conveyor", [3, 5], R, 1);
                strip.lay.ports.products.insert("phase-fabric".into(), ProductPort {
                    at: [3, 5], mark: [3, 5], side: "east".into(),
                    medium: Some("conveyor".into()), kind: "item".into(), rate: 0.0,
                    at_least: Some(true), surplus: Some((0.5 * weaver.boost.max(1.0) - fuel_pf).max(0.0)),
                    spare: Some(true), ..Default::default()
                });
            }
        }
        for (i, (res, burn)) in od.fuel.iter().enumerate() {
            if fuel_pf > 0.0 && res == "phase-fabric" {
                feeds.push([1, 3]);
                internal_res.push(res.clone());
            } else {
                let feed = [od.size + 1, at[1] + i as i32];
                // On a sandwiched projector bank the upper silicon smelter
                // can touch the fuel inlet from the side, never from behind.
                strip.inlet(res, burn * 1.1, feed, L, sandwich && mid.is_some())?;
                feeds.push(feed);
            }
        }
        booster(strip, od, at, feeds, (!internal_res.is_empty()).then_some(internal_res))?;
    }
    Some(end)
}

/// Put silicon above and below the alloy smelter and ores on its outer
/// face. Both silicon producers take their own edge feeds, and both sit
/// one tile back from the alloy collector.
fn surge_sandwich(
    strip: &mut Strip,
    source: &Stage,
    sink: &Stage,
    side: i32,
    y: i32,
    rate: f64,
    paired: bool,
) -> Option<()> {
    let surge_y = y + if paired { 2 } else { 0 };
    let dir = if side == 1 { L } else { R };
    strip.machine(sink, [side * 2, surge_y + 1]);
    for (j, &(res, input)) in SURGE_INPUTS[..3].iter().enumerate() {
        strip.inlet(res, input * 1.25 * rate, [4 * side, surge_y + j as i32], dir, false)?;
    }
    let si_x = if side == 1 { 2 } else { -3 };
    let si_runs = if paired { rate } else { 2.0 * rate };
    let upper = surge_y + 3;
    for si_y in [paired.then_some(y), Some(upper)].into_iter().flatten() {
        strip.machine(source, [si_x, si_y]);
        for (j, &(res, input)) in SI_INPUTS.iter().enumerate() {
            strip.inlet(res, input * si_runs, [4 * side, si_y + j as i32], dir, false)?;
        }
        strip.nodes.push([side, si_y]);
    }
    Some(())
}

fn surge_external_row(strip: &mut Strip, fed: &Fed, od: Option<&Overdrive>, double: bool) -> Option<()> {
    let [sink] = fed.stages.as_slice() else { return None };
    standard(sink, "surge-alloy", 0.8, SURGE_INPUTS, 3)?;
    let rate = fed.products.get("surge-alloy")?.rate;
    if !(rate > 0.0 && rate <= MERGE) { return None }
    let cap = (0.8 * sink.boost.max(1.0)).min(11.0 / 6.0);
    let count = (rate / cap - 1e-9).ceil() as i32;
    let per = rate / f64::from(count);
    let columns = if double { 2 } else { 1 };
    let rows = (count + columns - 1) / columns;
    let stride = 5;
    let start = match od {
        None => 0,
        Some(o) if o.block == "overdrive-projector" && o.size == 2 => 2,
        Some(o) if o.block == "overdrive-dome" && o.size == 3 => 3,
        _ => return None,
    };
    let end = start + stride * rows;
    if end > 64 { return None }
    for i in 0..count {
        let side = if i % columns == 0 { 1 } else { -1 };
        let y = start + stride * (i / columns);
        let d = if side == 1 { L } else { R };
        strip.machine(sink, [3 * side, y + 1]);
        strip.put("conveyor", [side, y + 1], d, 1);
        for (j, &(res, r)) in SURGE_INPUTS[..3].iter().enumerate() {
            strip.inlet(res, r * 1.25 * per, [5 * side, y + j as i32], d, false)?;
        }
        strip.put("armored-conveyor", [4 * side, y + 3], d, 1);
        strip.put("conveyor", [3 * side, y + 3], DOWN, 1);
        strip.inlet(SURGE_INPUTS[3].0, SURGE_INPUTS[3].1 * 1.25 * per, [5 * side, y + 3], d, false)?;
        strip.nodes.push([side, y]);
    }
    strip.collector(fed, "surge-alloy", 0, end, DOWN, 0.0)?;
    if let Some(od) = od {
        let at = [if od.size == 3 { 2 } else { 1 }, if od.size == 3 { 1 } else { 0 }];
        let mut feeds = Vec::new();
        for (i, (res, burn)) in od.fuel.iter().enumerate() {
            let feed = [od.size + 1, i as i32];
            strip.inlet(res, burn * 1.1, feed, L, false)?;
            feeds.push(feed);
        }
        booster(strip, od, at, feeds, None)?;
    }
    Some(())
}

fn build(family: Family, fed: &Fed, od: Option<&Overdrive>, double: bool, sandwich: bool) -> Option<Lay> {
    let mut strip = Strip::default();
    match family {
        Family::Phase => phase_row(&mut strip, fed, od, double)?,
        Family::Surge => { surge_row(&mut strip, fed, od, double, sandwich)?; }
        Family::SurgeExternal => surge_external_row(&mut strip, fed, od, double)?,
        Family::AlloyGlass => {
            let end = surge_row(&mut strip, fed, None, double, sandwich)?;
            let kiln = fed.stages.iter().find(|s| s.block == "kiln")?;
            standard(kiln, "metaglass", 2.0, KILN_INPUTS, 2)?;
            let rate = fed.products.get("metaglass")?.rate;
            let count = (rate / 2.0 - 1e-9).ceil() as i32;
            let kiln_end = small_row(&mut strip, kiln, KILN_INPUTS, count, rate / (2.0 * f64::from(count)), end, double)?;
            strip.collector(fed, "metaglass", end, kiln_end, U, 0.0)?;
        }
        Family::SiliconSurge => {
            let si = fed.stages.iter().find(|s| s.block == "silicon-smelter")?;
            let surge = fed.stages.iter().find(|s| s.block == "surge-smelter")?;
            standard(si, "silicon", 1.5, SI_INPUTS, 2)?;
            standard(surge, "surge-alloy", 0.8, SURGE_INPUTS, 3)?;
            // silicon-smelter is shared; export silicon up and surge down using surge_external_row + small_row.
            let surge_rate = fed.products.get("surge-alloy")?.rate;
            let si_rate = fed.products.get("silicon")?.rate;
            if !(surge_rate > 0.0 && surge_rate <= MERGE && si_rate > 0.0 && si_rate <= MERGE) {
                return None;
            }
            // Build surge-only via surge_row? No, surge_row consumes silicon internally,
            // so fed.raw has coal/sand for BOTH silicon product and surge's silicon.
            // Use surge_row for surge-alloy (its silicon-smelters consume coal/sand for surge)
            // and small_row for the exported silicon!
            let end = surge_row(&mut strip, fed, od, double, sandwich)?;
            let count = (si_rate / 1.5 - 1e-9).ceil() as i32;
            let si_end = small_row(&mut strip, si, SI_INPUTS, count, si_rate / (1.5 * f64::from(count)), end, double)?;
            strip.collector(fed, "silicon", end, si_end, U, 0.0)?;
        }
        Family::GlassPhase => {
            let weaver = fed.stages.iter().find(|s| s.block == "phase-weaver")?;
            let kiln = fed.stages.iter().find(|s| s.block == "kiln")?;
            standard(weaver, "phase-fabric", 0.5, PHASE_INPUTS, 2)?;
            standard(kiln, "metaglass", 2.0, KILN_INPUTS, 2)?;
            let pf_rate = fed.products.get("phase-fabric")?.rate;
            let mg_rate = fed.products.get("metaglass")?.rate;
            if !(pf_rate > 0.0 && pf_rate <= MERGE && mg_rate > 0.0 && mg_rate <= MERGE) {
                return None;
            }
            let pf_count = (pf_rate / 0.5 - 1e-9).ceil() as i32;
            let end = small_row(&mut strip, weaver, PHASE_INPUTS, pf_count, 2.0 * pf_rate / f64::from(pf_count), 0, double)?;
            strip.collector(fed, "phase-fabric", 0, end, DOWN, 0.0)?;
            let mg_count = (mg_rate / 2.0 - 1e-9).ceil() as i32;
            let mg_end = small_row(&mut strip, kiln, KILN_INPUTS, mg_count, mg_rate / (2.0 * f64::from(mg_count)), end, double)?;
            strip.collector(fed, "metaglass", end, mg_end, U, 0.0)?;
        }
    }
    strip.finish(fed)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::{feed, plan, Overdrive};
    use indexmap::indexmap;

    fn stage(block: &str, out: &str, size: i32, boost: f64, inputs: &[(&str, f64)], rate: f64) -> Stage {
        Stage {
            block: block.into(),
            key: block.into(),
            out: out.into(),
            size,
            count: 1.0,
            power: true,
            boost,
            inputs: inputs.iter().map(|&(k, v)| (k.into(), v * boost)).collect(),
            item_outputs: indexmap! { out.into() => rate * boost },
            ..Default::default()
        }
    }

    #[test]
    fn surge_sandwich_has_one_edge_inlet_per_ingredient_per_consumer() {
        let si = stage("silicon-smelter", "silicon", 2, 1.0, SI_INPUTS, 1.5);
        let surge = stage("surge-smelter", "surge-alloy", 3, 1.0, SURGE_INPUTS, 0.8);
        let p = plan(
            &[si, surge],
            &indexmap! { "surge-alloy".into() => 9.6 },
            &indexmap! { "silicon".into() => "silicon-smelter".into(), "surge-alloy".into() => "surge-smelter".into() },
            &Default::default(),
        ).unwrap();
        let fed = feed(&p, 1.0, &Default::default());
        let lay = build(Family::Surge, &fed, None, true, true).unwrap();
        assert_eq!((lay.width, lay.height), (9, 42));
        assert_eq!(lay.ports.items["sand"].len(), 24);
        assert_eq!(lay.ports.items["lead"].len(), 12);
        for port in lay.ports.items.values().flatten() {
            assert!(port.at[0] == 0 && port.from == "west" || port.at[0] == 8 && port.from == "east");
        }
        assert_eq!(lay.ports.products["surge-alloy"].rate, 9.6);
        assert!(lay.ports.excess.is_none());

        // Two single-producer cells in a column must not let a producer
        // offer silicon to the neighboring cell's surge smelter.
        let low_feed = feed(&p, 9.6, &Default::default());
        let cols = [false, true].map(|double| build(Family::Surge, &low_feed, None, double, true).unwrap());
        assert_eq!((cols[0].width, cols[0].height), (5, 11));
        assert_eq!((cols[1].width, cols[1].height), (9, 5));
    }

    #[test]
    fn direct_strips_build_and_balance_all_families() {
        // 1. Plain & fueled Phase
        let pw = stage("phase-weaver", "phase-fabric", 2, 1.0, PHASE_INPUTS, 0.5);
        let p = plan(&[pw], &indexmap! { "phase-fabric".into() => 120.0 }, &indexmap! { "phase-fabric".into() => "phase-weaver".into() }, &Default::default()).unwrap();
        let fed = feed(&p, 12.0, &Default::default());
        let lay = build(Family::Phase, &fed, None, true, false).unwrap();
        assert_eq!((lay.width, lay.height), (7, 25));

        let pw_od = stage("phase-weaver", "phase-fabric", 2, 2.5, PHASE_INPUTS, 0.5);
        let si_od = stage("silicon-smelter", "silicon", 2, 2.5, SI_INPUTS, 1.5);
        let od_dome = Overdrive {
            block: "overdrive-dome".into(),
            size: 3,
            mult: 2.5,
            range: 25.0,
            fuel: indexmap! { "phase-fabric".into() => 0.2, "silicon".into() => 0.2 },
            internal: Some(indexmap! { "phase-fabric".into() => 0.55, "silicon".into() => 0.55 }),
            ..Default::default()
        };
        let p_fuel = plan(
            &[pw_od, si_od],
            &indexmap! { "phase-fabric".into() => 120.0, "silicon".into() => 0.0 },
            &indexmap! { "phase-fabric".into() => "phase-weaver".into(), "silicon".into() => "silicon-smelter".into() },
            &Default::default(),
        ).unwrap();
        let mut fed_fuel = feed(&p_fuel, 13.0, &crate::types::FeedOpts { extra: od_dome.internal.clone().unwrap(), ..Default::default() });
        fed_fuel.raw.insert("coal".into(), 0.55);
        fed_fuel.raw.insert("sand".into(), 10.0 * (120.0 / 13.0 + 0.55) + 1.1);
        fed_fuel.raw.insert("thorium".into(), 4.0 * (120.0 / 13.0 + 0.55));
        let lay_fuel = build(Family::Phase, &fed_fuel, Some(&od_dome), true, false).unwrap();
        assert_eq!((lay_fuel.width, lay_fuel.height), (7, 19));
        assert!(lay_fuel.ports.products.contains_key("silicon"));

        // 2. Surge with centered overdrive-projector
        let si_proj = stage("silicon-smelter", "silicon", 2, 2.25, SI_INPUTS, 1.5);
        let su_proj = stage("surge-smelter", "surge-alloy", 3, 2.25, SURGE_INPUTS, 0.8);
        let od_proj = Overdrive {
            block: "overdrive-projector".into(),
            size: 2,
            mult: 2.25,
            range: 12.5,
            fuel: indexmap! { "phase-fabric".into() => 0.15 },
            ..Default::default()
        };
        let p_proj = plan(
            &[si_proj, su_proj],
            &indexmap! { "surge-alloy".into() => 120.0 },
            &indexmap! { "silicon".into() => "silicon-smelter".into(), "surge-alloy".into() => "surge-smelter".into() },
            &Default::default(),
        ).unwrap();
        let fed_proj = feed(&p_proj, 17.0, &Default::default());
        let lay_proj = build(Family::Surge, &fed_proj, Some(&od_proj), true, false).unwrap();
        assert_eq!((lay_proj.width, lay_proj.height), (11, 20));

        let compact = build(Family::Surge, &fed_proj, Some(&od_proj), true, true).unwrap();
        assert_eq!((compact.width, compact.height), (9, 16));
        assert_eq!(compact.tiles.iter().filter(|t| t.block == "silicon-smelter").count(), 8);
        assert!(!compact.tiles.iter().any(|t| t.block == "container" || t.block == "unloader"));
        assert_eq!(compact.ports.items["phase-fabric"][0].block, "armored-conveyor");
        assert!(!compact.ports.items.contains_key("silicon"));

        // 3. SurgeExternal & AlloyGlass & GlassPhase
        let su_ext = stage("surge-smelter", "surge-alloy", 3, 1.0, SURGE_INPUTS, 0.8);
        let p_ext = plan(&[su_ext], &indexmap! { "surge-alloy".into() => 24.0 }, &indexmap! { "surge-alloy".into() => "surge-smelter".into() }, &Default::default()).unwrap();
        let fed_ext = feed(&p_ext, 3.0, &Default::default());
        let lay_ext = build(Family::SurgeExternal, &fed_ext, None, true, false).unwrap();
        assert_eq!((lay_ext.width, lay_ext.height), (11, 25));

        let si = stage("silicon-smelter", "silicon", 2, 1.0, SI_INPUTS, 1.5);
        let su = stage("surge-smelter", "surge-alloy", 3, 1.0, SURGE_INPUTS, 0.8);
        let ki = stage("kiln", "metaglass", 2, 1.0, KILN_INPUTS, 2.0);
        let p_ag = plan(
            &[si, su, ki],
            &indexmap! { "surge-alloy".into() => 120.0, "metaglass".into() => 12.0 },
            &indexmap! { "silicon".into() => "silicon-smelter".into(), "surge-alloy".into() => "surge-smelter".into(), "metaglass".into() => "kiln".into() },
            &Default::default(),
        ).unwrap();
        let fed_ag = feed(&p_ag, 13.0, &Default::default());
        let lay_ag = build(Family::AlloyGlass, &fed_ag, None, true, false).unwrap();
        assert_eq!((lay_ag.width, lay_ag.height), (11, 57));

        let pw_gp = stage("phase-weaver", "phase-fabric", 2, 1.0, PHASE_INPUTS, 0.5);
        let ki_gp = stage("kiln", "metaglass", 2, 1.0, KILN_INPUTS, 2.0);
        let p_gp = plan(
            &[pw_gp, ki_gp],
            &indexmap! { "metaglass".into() => 24.0, "phase-fabric".into() => 1.0 },
            &indexmap! { "phase-fabric".into() => "phase-weaver".into(), "metaglass".into() => "kiln".into() },
            &Default::default(),
        ).unwrap();
        let fed_gp = feed(&p_gp, 3.0, &Default::default());
        let lay_gp = build(Family::GlassPhase, &fed_gp, None, false, false).unwrap();
        assert_eq!((lay_gp.width, lay_gp.height), (4, 13));
    }
}
