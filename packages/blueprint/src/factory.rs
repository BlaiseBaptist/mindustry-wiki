//! `factory` and `factoryCore` (gen/blueprint.js ~7799–8588): choose copies and the best layout.
//!
//! # Identity
//! factoryCore compares layouts by identity (`o.lay !== best.lay`, `o.lay === bestLay`) and
//! packInlets may return its own argument, so every [`FactoryOut`] carries a `lay_id` naming the
//! JS lay object it holds: a fresh id for each new layout, the same id where the JS reuses the
//! object (spreads, `packInlets` on an already packed layout, `squeeze` keeping the original).
//!
//! # Shared power-node links
//! packInlets builds its result from `cloneTile` copies, which share their `config` objects with
//! the input layout's tiles (unless new phase links made it clone the power nodes). `factory`'s
//! `minimizePhases` then reassigns `config.links` on the winner's nodes, which also changes them
//! on the layout option the winner was packed from. The deferred `tileFallback` closure later packs
//! that option again and sees the changed links. `FactoryOut.shares` records the option a packed
//! layout shares configs with, and `factory` copies the changed links back into the closure's
//! copy of that option (see [`DeferredTileFallback::shares`]).

mod dense;
mod memo;
mod mixed;
mod strips;

use std::cell::{Cell as StdCell, RefCell};
use std::collections::{HashMap, HashSet};
use std::rc::Rc;

use indexmap::IndexSet;
use serde::ser::{SerializeMap, Serializer};
use serde::Serialize;
use serde_json::Value;

use crate::consts::{
    BUS_MAX, BUS_MAX_PHASE, DIRS, DUCT_MAX, PHASE, PIPE_MAX, PIPE_MAX_EXTERNAL, SCHEM_IMPORT_MAX, SCHEM_MAX, SERPULO_BRIDGE,
    SIDES,
};
use crate::contacts::{feeder_touches_crafter, raw_reaches_outlet};
use crate::fixtures::{arg, arg_or_default, block_power, encode};
use crate::hub_flow::{contested, starves};
use crate::hub_ports::{attach_input_vaults, STRICT};
use crate::js::{self, Truthy};
use crate::minimize_phases::minimize_phases;
use crate::pack_inlets::{inlets_packed, pack_inlets, single_inlets};
use crate::plan::{direct_ports, feed};
use crate::registry::Outcome;
use crate::shrink::shrink;
use crate::tile_copies::tile_copies;
use crate::types::{
    FactoryOpts, Fed, FedProduct, FeedOpts, HubOpts, Lay, LayoutArgs, Overdrive, Plan, Rates, Stage, TileCopiesOpts,
    TiledLay, Tile,
};
use crate::unit_modules::{lay_row, modules, row_size, rows, single_rows, Row};
use crate::unit_tree::{domed_copies, domed_t5, unit_tree_pack};
use memo::Memo;

/// `factory`/`factoryCore` result: `Err(why)` is the JS `{ why }`.
///
/// The functions themselves return `Result<FactoryResult, String>`: the outer `Err` is an
/// exception the JS would throw (a layout error no catch accepts).
pub type FactoryResult = Result<FactoryOut, String>;

/// A chosen (or candidate) layout: `{ fed, lay, phase, copies, ... }`. factoryCore's layout
/// options (`options`, `best`, `winner`) have this shape too.
#[derive(Clone, Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct FactoryOut {
    pub fed: Fed,
    pub lay: Lay,
    pub phase: bool,
    pub copies: f64,
    /// The layout arguments that produced `lay` (tryDirect/runFlush options keep them).
    #[serde(skip_serializing_if = "Option::is_none")]
    pub args: Option<Box<LayoutArgs>>,
    /// tryVerifiedFolded's verified fast profile.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub folded_fast: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub tile_fallback: Option<TileFallback>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub horizon_tile: Option<HorizonTile>,
    /// Which JS lay object `lay` is (see the module docs).
    #[serde(skip)]
    pub lay_id: u64,
    /// The lay object whose tiles share `config` objects with `lay`'s (packInlets output).
    #[serde(skip)]
    pub shares: Option<u64>,
}

thread_local! {
    static NEXT_LAY_ID: StdCell<u64> = const { StdCell::new(1) };
}

/// A new lay object identity.
fn fresh_id() -> u64 {
    NEXT_LAY_ID.with(|n| {
        let id = n.get();
        n.set(id + 1);
        id
    })
}

impl FactoryOut {
    /// `{ fed, lay, phase: lay.phase, copies }`.
    pub fn new(fed: Fed, lay: Lay, copies: f64) -> Self {
        let phase = lay.phase;
        Self::with_phase(fed, lay, phase, copies)
    }

    /// `{ fed, lay, phase, copies }`.
    pub fn with_phase(fed: Fed, lay: Lay, phase: bool, copies: f64) -> Self {
        FactoryOut {
            fed,
            lay,
            phase,
            copies,
            args: None,
            folded_fast: None,
            tile_fallback: None,
            horizon_tile: None,
            lay_id: fresh_id(),
            shares: None,
        }
    }

    /// `{ ..., args }`.
    fn with_args(mut self, args: LayoutArgs) -> Self {
        self.args = Some(Box::new(args));
        self
    }
}

/// What factoryCore captures for its deferred closures (`plan` and the options).
#[derive(Clone, Debug)]
pub struct FactoryCtx {
    pub plan: Plan,
    pub opts: FactoryOpts,
}

/// JS `tileFallback`: either an object `{ lay, copies }` or a closure `() => ({ lay, copies }) |
/// undefined` that calc.js calls only if it needs it. The closure is represented as data:
/// [`DeferredTileFallback`], evaluated by [`eval_tile_fallback`]. Fixtures record closures as
/// `$fn`, which port-check ignores.
#[derive(Clone, Debug)]
#[allow(clippy::large_enum_variant)]
pub enum TileFallback {
    Ready(TiledLay),
    Deferred(Box<DeferredTileFallback>),
}

/// The state the `tileFallback` closure in tryLayout (~line 8409) closes over: the layout
/// options of that copy count (sorted), the winner's lay (`bestLay`), the copy count, and what
/// `packed` needs (the factory context).
#[derive(Clone, Debug)]
pub struct DeferredTileFallback {
    pub options: Vec<FactoryOut>,
    /// `bestLay`'s identity: options holding the same object are skipped.
    pub best_lay: u64,
    /// The option whose tiles share `config` objects with `bestLay` (it was packed from it).
    /// `factory` mirrors its `minimizePhases` link changes on the winner into this option.
    pub shares: Option<usize>,
    pub copies: f64,
    pub ctx: Rc<FactoryCtx>,
}

/// JS `horizonTile`: always a closure (factoryCore's `horizonTile`, wrapped by `factory` so its
/// result's `lay` also gets `applyOptions`).
#[derive(Clone, Debug)]
pub struct HorizonTile {
    pub ctx: Rc<FactoryCtx>,
    /// Set by `factory`: run `applyOptions` (minimizePhases, input vaults) on the result.
    pub apply_options: bool,
}

impl Serialize for TileFallback {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        match self {
            TileFallback::Ready(t) => t.serialize(s),
            TileFallback::Deferred(_) => fn_marker(s),
        }
    }
}

impl Serialize for HorizonTile {
    fn serialize<S: Serializer>(&self, s: S) -> Result<S::Ok, S::Error> {
        fn_marker(s)
    }
}

/// `{"$fn":1}`, the fixtures' encoding of a function value.
fn fn_marker<S: Serializer>(s: S) -> Result<S::Ok, S::Error> {
    let mut m = s.serialize_map(Some(1))?;
    m.serialize_entry("$fn", &1)?;
    m.end()
}

// --- small helpers -----------------------------------------------------------------------------

/// `/^(a|b|...)/.test(m)`.
fn starts_any(m: &str, prefixes: &[&str]) -> bool {
    prefixes.iter().any(|p| m.starts_with(p))
}

/// `/a|b|.../.test(m)`.
fn contains_any(m: &str, parts: &[&str]) -> bool {
    parts.iter().any(|p| m.contains(p))
}

/// factoryCore's `foldCatch`.
const FOLD_CATCH: &[&str] = &[
    "no jam-free ",
    "no conduit route for ",
    "no room for ",
    "a power node cannot reach",
    "power nodes could not be joined",
    "invalid item bridge link",
    "overdrive",
    "adjacent gates would narrow",
];
const OD_RANGE: &[&str] = &["within overdrive range", "overdrive fuel"];

/// A layout call made without `attempted` always returns a layout; reading `.width` of
/// `undefined` would throw this TypeError.
fn lay_of(r: Result<Option<Lay>, String>) -> Result<Lay, String> {
    r?.ok_or_else(|| "Cannot read properties of undefined (reading 'width')".to_string())
}

/// Releases whose recipes and transport the hand-checked layouts were simulated on.
fn verified_version(version: &str) -> bool {
    ["160.8", "160.9"].contains(&version)
}

fn area(l: &Lay) -> i32 {
    l.width * l.height
}

/// Even a layout with no transport must house the machines. A payload
/// lane is represented by its last stage, but occupies all of its tiers.
fn machine_area(fed: &Fed) -> f64 {
    fed.stages
        .iter()
        .map(|s| match &s.lane {
            Some(chain) => chain.iter().map(|t| (t.size * t.size) as f64).sum(),
            None => s.count * (s.size * s.size) as f64,
        })
        .sum()
}

fn fits_schem(l: &Lay) -> bool {
    l.width.max(l.height) <= SCHEM_MAX
}

/// Count the full footprint, then charge 20% per additional placement.
/// Only the bounded search (at most 64 copies) compares scores.
fn placement_score(area: i32, copies: f64) -> f64 {
    area as f64 * copies * 1.2_f64.powi(copies as i32 - 1)
}

fn score(f: &FactoryOut) -> f64 {
    placement_score(area(&f.lay), f.copies)
}

fn better(a: &FactoryOut, b: &FactoryOut) -> bool {
    let (x, y) = (score(a), score(b));
    x < y || (x == y && a.copies < b.copies)
}

/// An armored inlet feeding a hub sustains 10 items/s, not the 11/s of a
/// bridge chain. Reject overloaded candidates before comparing placements.
fn hub_inputs_fit(lay: &Lay, fed: &Fed) -> bool {
    lay.ports
        .items
        .values()
        .flatten()
        .all(|port| port.block != "armored-conveyor" || port.rate <= 10.0 + 1e-9)
        && (!STRICT.get() || !contested(fed) && {
            // Judge what is exported: minimizing rewrites some of the packer's bridges.
            let mut lay = lay.clone();
            minimize_phases(&mut lay, BUS_MAX);
            hub_ends_deliver(&lay) && !feeder_touches_crafter(&lay)
        })
}

/// A chain's last bridge only unloads into a neighbor that takes items, never back toward a sender.
fn hub_ends_deliver(lay: &Lay) -> bool {
    let bridge = |t: &Tile| t.block == PHASE || t.block == SERPULO_BRIDGE;
    let mut at = HashMap::new();
    for t in &lay.tiles {
        let lo = js::lo(t.size);
        for x in 0..t.size {
            for y in 0..t.size {
                at.insert([t.x - lo + x, t.y - lo + y], t);
            }
        }
    }
    let mut senders: HashMap<[i32; 2], Vec<[i32; 2]>> = HashMap::new();
    for t in lay.tiles.iter().filter(|t| bridge(t)) {
        if let Some([dx, dy]) = t.point() {
            let side = [-dx.signum(), -dy.signum()];
            senders.entry([t.x + dx, t.y + dy]).or_default().push(side);
        }
    }
    // An OUT on the side a link arrives from never gets an item.
    let faces_sender = |p: &crate::types::ProductPort| {
        let side = SIDES.iter().position(|s| *s == p.side).map(|d| DIRS[d]);
        at.get(&p.at).is_some_and(|t| bridge(t) && t.point().is_none())
            && senders.get(&p.at).is_some_and(|from| from.iter().any(|d| Some(*d) == side))
    };
    if lay.ports.products.values().flat_map(|p| p.outlets_or_self()).any(faces_sender) {
        return false;
    }
    let exits: Vec<[i32; 2]> = lay
        .ports
        .products
        .values()
        .flat_map(|p| p.outlets_or_self())
        .map(|p| p.at)
        .chain(lay.ports.excess)
        .chain(lay.ports.byproducts.iter().map(|b| b.at))
        .collect();
    lay.tiles.iter().filter(|t| bridge(t) && t.point().is_none()).all(|end| {
        let pos = [end.x, end.y];
        let Some(from) = senders.get(&pos).filter(|_| !exits.contains(&pos)) else {
            return true;
        };
        DIRS.iter().filter(|d| !from.iter().any(|f| f == *d)).any(|&[dx, dy]| {
            at.get(&[end.x + dx, end.y + dy]).is_some_and(|n| {
                if n.block.starts_with("power-node") || n.block == "unloader" {
                    false
                } else if bridge(n) {
                    n.point().is_some_and(|[x, y]| [x.signum(), y.signum()] != [-dx, -dy])
                } else if n.block.ends_with("conveyor") {
                    DIRS[n.rot as usize] != [-dx, -dy]
                } else {
                    true
                }
            })
        })
    })
}

/// `x?.length` truthy.
fn has_len(v: &Option<Vec<String>>) -> bool {
    v.as_ref().is_some_and(|v| !v.is_empty())
}

/// `fed.products[res]`, which the JS dereferences without a check.
fn product<'a>(fed: &'a Fed, res: &str, field: &str) -> Result<&'a FedProduct, String> {
    fed.products
        .get(res)
        .ok_or_else(|| format!("Cannot read properties of undefined (reading '{field}')"))
}

/// `fed.stages.find(s => s.lane)?.lane?.length ?? 0`.
fn lane_tiers(fed: &Fed) -> usize {
    fed.stages.iter().find_map(|s| s.lane.as_ref()).map_or(0, Vec::len)
}

/// `fed.stages.every(s => s.count <= (s.block === 'water-extractor' ? 24 : 12))`.
fn counts_small(fed: &Fed) -> bool {
    fed.stages
        .iter()
        .all(|s| s.count <= if s.block == "water-extractor" { 24.0 } else { 12.0 })
}

/// The extra layout options factoryCore spreads in (`{ bankedLanes, fold, ... }`). Only truthy
/// fields are set: every base they are spread over has the layout defaults for the others.
#[derive(Clone, Copy, Default)]
struct Profile {
    inset_routes: bool,
    banked_lanes: bool,
    compact: bool,
    fold: i32,
    unit_turn: i32,
    compact_across: bool,
    fold_order: i32,
    bay_first: bool,
    split_banks: bool,
    allow_shared_fuel: bool,
}

impl Profile {
    fn fold(fold: i32) -> Self {
        Profile {
            fold,
            ..Default::default()
        }
    }
    fn turn(mut self) -> Self {
        self.unit_turn = 1;
        self
    }
    fn across(mut self) -> Self {
        self.compact_across = true;
        self
    }
    fn order(mut self, o: i32) -> Self {
        self.fold_order = o;
        self
    }
    fn bay(mut self) -> Self {
        self.bay_first = true;
        self
    }
    fn split(mut self) -> Self {
        self.split_banks = true;
        self
    }
    fn banked(mut self) -> Self {
        self.banked_lanes = true;
        self.compact = true;
        self
    }
    fn shared_fuel(mut self) -> Self {
        self.allow_shared_fuel = true;
        self
    }

    fn apply(&self, a: &mut LayoutArgs) {
        a.inset_routes = self.inset_routes;
        if self.banked_lanes {
            a.banked_lanes = true;
        }
        if self.compact {
            a.compact = true;
        }
        if self.fold != 0 {
            a.fold = self.fold;
        }
        if self.unit_turn != 0 {
            a.unit_turn = self.unit_turn;
        }
        if self.compact_across {
            a.compact_across = true;
        }
        if self.fold_order != 0 {
            a.fold_order = self.fold_order;
        }
        if self.bay_first {
            a.bay_first = true;
        }
        if self.split_banks {
            a.split_banks = true;
        }
        if self.allow_shared_fuel {
            a.allow_shared_fuel = true;
        }
    }
}

// --- factoryCore -------------------------------------------------------------------------------
#[path = "domed_t4.rs"]
mod domed_t4;


/// factoryCore's closure state.
struct Core {
    ctx: Rc<FactoryCtx>,
    /// Whether the paired-row, wet-bank and generator-bank layouts may replace others.
    banks: bool,
    /// One of them did, so this search may differ from one without them.
    banked: bool,
    erekir: bool,
    /// Serpulo logistics alone don't imply Serpulo-only recipes.
    serpulo_only: bool,
    overdrive: Option<Overdrive>,
    no_excess: bool,
    combine: bool,
    has_bus: bool,
    fuel_burn: Rates,
    fueled: bool,
    /// `plan.lines.find(s => s.generation)`.
    generator: Option<Stage>,
    /// `noExcess && hasBus` (a number when `hasBus` is `plan.tail.length`; only its truthiness
    /// is ever used, and runNnPacker gets `!!noExcess`).
    jam_free: bool,
    item_cap: f64,
    deep_bank: Vec<String>,
    deep_bank_tries: u32,
    why: Option<String>,
    memo: Rc<Memo>,
}

impl Core {
    fn layout_args(&self, fed: &Fed) -> LayoutArgs {
        LayoutArgs {
            optimize_grid: self.serpulo_only,
            ..LayoutArgs::from_fed(fed)
        }
    }

    // Compare against the completed search: introducing a feasible smaller
    // copy count earlier would also move the search window for other layouts.
    fn prefer_compact_exponentials(&mut self, winner: FactoryOut) -> Result<FactoryOut, String> {
        use crate::unit_tree::exponentials;

        let plan = &self.ctx.plan;
        let opts = &self.ctx.opts;
        let [lane] = plan.unit_lanes.as_slice() else { return Ok(winner) };
        if !self.serpulo_only
            || !self.combine
            || self.overdrive.is_some()
            || self.generation().is_some()
            || opts.input_vault
            || !plan.tail.is_empty()
            || !plan.credits.is_empty()
            || plan.targets.len() != 1
            || !exponentials::supported(&lane.res)
            || !opts.game_version.as_deref().is_some_and(verified_version)
        {
            return Ok(winner);
        }

        let mut best = None;
        let old_area = area(&winner.lay) as f64 * winner.copies;
        for n in 1..=(winner.copies as i32 + 1).min(64) {
            let copies = f64::from(n);
            let fed = self.sized(copies, 1.0, None)?;
            let Some(lay) = exponentials::pack(&fed).and_then(single_inlets) else { continue };
            let candidate = FactoryOut::with_phase(fed, lay.clone(), lay.phase, copies);
            if area(&lay) as f64 * copies < old_area
                && better(&candidate, best.as_ref().unwrap_or(&winner))
            {
                best = Some(candidate);
            }
        }
        let Some(mut candidate) = best else { return Ok(winner) };
        if winner.copies == 1.0 && candidate.copies > 1.0 {
            return Ok(winner);
        }
        candidate.horizon_tile = winner.horizon_tile;
        candidate.tile_fallback = if candidate.copies > 1.0 && winner.copies > 1.0 {
            let mut old_lay = winner.lay;
            minimize_phases(&mut old_lay, BUS_MAX / winner.copies);
            if tile_copies(&old_lay, winner.copies, &TileCopiesOpts::default()).is_some() {
                Some(TileFallback::Ready(TiledLay { lay: old_lay, copies: winner.copies }))
            } else {
                winner.tile_fallback
            }
        } else {
            None
        };
        Ok(candidate)
    }

    // Like the T4 module above, this runs after the search.
    fn prefer_weaver_bank(&self, winner: FactoryOut) -> FactoryOut {
        let FactoryCtx { plan, opts } = self.ctx.as_ref();
        if !self.combine
            || self.erekir
            || self.fueled
            || opts.input_vault
            || opts.generation.is_some()
            || plan.lines.len() != 1
            || plan.lines[0].block != "phase-weaver"
            || !plan.credits.is_empty()
            || winner.copies > 64.0
        {
            return winner;
        }
        let mut best = None;
        for n in 1..=(winner.copies as i32 + 6).min(64) {
            let copies = n as f64;
            let Ok(fed) = self.sized(copies, 1.0, None) else {
                continue;
            };
            if fed.why.is_some() || fed.stages.len() != 1 || fed.stages[0].count > 8.0 {
                continue;
            }
            if fed.stages[0].count < 2.0 {
                break;
            }
            let mut args = LayoutArgs::from_fed(&fed);
            args.overdrive = self.overdrive.clone();
            args.phase = true;
            let Some(lay) = crate::layout::compact_row(&args).and_then(single_inlets).filter(fits_schem) else {
                continue;
            };
            let candidate = FactoryOut::new(fed, lay, copies);
            if area(&candidate.lay) as f64 * copies <= area(&winner.lay) as f64 * winner.copies
                && better(&candidate, best.as_ref().unwrap_or(&winner))
            {
                best = Some(candidate);
            }
        }
        let Some(mut bank) = best else { return winner };
        // Keep an existing one-schematic export if the new copies cannot join.
        if winner.copies == 1.0 && bank.copies > 1.0 {
            let mut single = bank.lay.clone();
            minimize_phases(&mut single, BUS_MAX / bank.copies);
            if tile_copies(&single, bank.copies, &TileCopiesOpts::default()).is_none() {
                return winner;
            }
        }
        // An older bank may itself need its alternate wiring to tile.
        // Do not replace that fallback with an untileable primary layout.
        if winner.copies > 1.0 {
            let mut original = winner.lay.clone();
            minimize_phases(&mut original, BUS_MAX / winner.copies);
            bank.tile_fallback = if tile_copies(&original, winner.copies, &TileCopiesOpts::default()).is_some() {
                // A single placement needs no tiled alternative. Retain the
                // existing export rather than changing its copy semantics.
                if bank.copies == 1.0 {
                    return winner;
                }
                Some(TileFallback::Ready(TiledLay {
                    lay: original,
                    copies: winner.copies,
                }))
            } else {
                winner.tile_fallback
            };
        }
        bank
    }

    /// Replace the winner with a checked hand-off module when that saves tiles without a worse
    /// placement score. Like the weaver bank, this runs after the search so it cannot move it.
    fn prefer_unit_module(&self, winner: FactoryOut) -> FactoryOut {
        let FactoryCtx { plan, opts } = self.ctx.as_ref();
        if !self.combine
            || !self.serpulo_only
            || self.no_excess
            || self.overdrive.is_some()
            || opts.input_vault
            || opts.generation.is_some()
            || !opts.game_version.as_deref().is_some_and(verified_version)
            || plan.unit_lanes.len() != 1
            || plan.targets.len() != 1
            || !plan.tail.is_empty()
            || !plan.credits.is_empty()
            || plan
                .lines
                .iter()
                .any(|s| !["silicon-smelter", "graphite-press", "kiln"].contains(&s.block.as_str()))
        {
            return winner;
        }
        let res = &plan.unit_lanes[0].res;
        let Some(&rate) = plan.targets.get(res) else {
            return winner;
        };
        let tiles = |f: &FactoryOut| area(&f.lay) as f64 * f.copies;
        let mut best: Option<FactoryOut> = None;
        let modules = modules(res);
        // `extra` rows are single big modules; they only count when no inlet needs merging.
        let mut all: Vec<(f64, Row, bool)> = rows(&modules, rate).into_iter().map(|(c, r)| (c, r, false)).collect();
        all.extend(single_rows(&modules, rate).into_iter().map(|(c, r)| (c, r, true)));
        let size = |(c, r, _): &(f64, Row, bool)| {
            let (w, h) = row_size(r);
            f64::from(w * h) * c
        };
        all.sort_by(|a, b| size(a).total_cmp(&size(b)).then(a.0.total_cmp(&b.0)));
        for (copies, row, extra) in all {
            let (w, h) = row_size(&row);
            let total = f64::from(w * h) * copies;
            // Rows come least tiles first, so nothing later can save any. Past 64 copies the
            // search itself stops comparing placement scores.
            if total > tiles(best.as_ref().unwrap_or(&winner)) {
                break;
            }
            if copies > 64.0 && copies > winner.copies {
                continue;
            }
            let Some(candidate) = self.sized(copies, 1.0, None).ok().and_then(|fed| {
                let raw = lay_row(&row, &fed)?;
                if extra && !inlets_packed(&raw) {
                    return None;
                }
                let lay = single_inlets(raw)?;
                Some(FactoryOut::new(fed, lay, copies))
            }) else {
                continue;
            };
            let fits = copies > 64.0 || !better(&winner, &candidate);
            // Among rows the incumbent's score allows, the fewest tiles wins.
            let smaller = |b: &FactoryOut| {
                if !extra {
                    return better(&candidate, b);
                }
                (tiles(&candidate), candidate.copies) < (tiles(b), b.copies) || tiles(&candidate) == tiles(b) && better(&candidate, b)
            };
            if fits && best.as_ref().is_none_or(smaller) {
                best = Some(candidate);
            }
        }
        let Some(mut module) = best.filter(|b| tiles(b) < tiles(&winner) || better(b, &winner)) else {
            return winner;
        };
        // One schematic already is the combined export. Otherwise keep the old one as a
        // fallback in case the new copies cannot stand together.
        if module.copies > 1.0 && winner.copies > 1.0 {
            let mut original = winner.lay.clone();
            minimize_phases(&mut original, BUS_MAX / winner.copies);
            module.tile_fallback = if tile_copies(&original, winner.copies, &TileCopiesOpts::default()).is_some() {
                Some(TileFallback::Ready(TiledLay {
                    lay: original,
                    copies: winner.copies,
                }))
            } else {
                winner.tile_fallback
            };
            module.horizon_tile = winner.horizon_tile;
        }
        module
    }

    fn search(&mut self) -> Result<FactoryResult, String> {
        let result = match self.run()? {
            Ok(winner) => {
                let winner = self.prefer_compact_exponentials(winner)?;
                let winner = domed_t4::prefer_module(self, self.prefer_weaver_bank(winner));
                let winner = self.prefer_unit_module(winner);
                Ok(self.prefer_dense(winner))
            }
            Err(why) => Err(why),
        };
        let opts = &self.ctx.opts;
        // Compact the chosen module, not the copy search: a cheaper repeated
        // module must not displace a single factory with shared raw inlets.
        if opts.erekir || opts.overdrive.is_some() || opts.generation.is_some() || opts.input_vault {
            return Ok(result.map(|winner| self.prefer_direct_strips(winner)));
        }
        Ok(result.map(mixed::compact_surge).map(|winner| self.prefer_direct_strips(winner)))
    }

    /// The first copy count above `from` whose module still fits with input vaults around it.
    fn vaulted_module(&mut self, from: f64) -> Result<Option<FactoryOut>, String> {
        if !self.serpulo_only || !self.ctx.opts.input_vault {
            return Ok(None);
        }
        for copies in (from as i32 + 1)..=64 {
            let copies = f64::from(copies);
            let fed = self.sized(copies, 1.0, None)?;
            let Some(mut module) = self.try_fueled(fed, copies)? else {
                continue;
            };
            let (_, wrapped) = apply_options(module.lay, &self.ctx.opts)?;
            if let Some(wrapped) = wrapped {
                module.lay = wrapped;
                module.phase = module.lay.phase;
                module.tile_fallback = None;
                return Ok(Some(module));
            }
        }
        Ok(None)
    }

    fn new(ctx: Rc<FactoryCtx>) -> Core {
        let plan = &ctx.plan;
        let o = &ctx.opts;
        let has_bus = !plan.tail.is_empty()
            || plan.lines.iter().any(|s| !s.inputs.is_empty())
            || plan
                .unit_lanes
                .iter()
                .any(|l| l.chain.iter().any(|s| !s.inputs.is_empty()));
        let fuel_burn = o
            .overdrive
            .as_ref()
            .and_then(|od| od.internal.clone())
            .unwrap_or_default();
        let fueled = !fuel_burn.is_empty();
        let generator = plan.lines.iter().find(|s| s.generation.truthy()).cloned();
        let deep_bank = plan
            .unit_lanes
            .iter()
            .filter(|l| l.chain.len() >= 5)
            .map(|l| l.res.clone())
            .collect();
        Core {
            banks: true,
            banked: false,
            erekir: o.erekir,
            serpulo_only: !o.erekir
                && !plan
                    .lines
                    .iter()
                    .chain(plan.unit_lanes.iter().flat_map(|l| &l.chain))
                    .any(|s| s.needs_erekir),
            overdrive: o.overdrive.clone(),
            no_excess: o.no_excess,
            combine: o.combine,
            has_bus,
            fuel_burn,
            fueled,
            generator,
            jam_free: o.no_excess && has_bus,
            item_cap: if o.erekir { DUCT_MAX } else { BUS_MAX },
            deep_bank,
            deep_bank_tries: 0,
            why: None,
            memo: Rc::default(),
            ctx,
        }
    }

    fn generation(&self) -> Option<&crate::types::Generation> {
        self.ctx.opts.generation.as_ref()
    }

    fn fuel_for(&self, boosters: f64) -> Rates {
        let mult = self.overdrive.as_ref().map_or(1.0, |od| od.mult);
        self.fuel_burn
            .iter()
            .map(|(res, burn)| (res.clone(), burn * 1.1 * mult * boosters))
            .collect()
    }

    /// `generatorsFor(copies, draw)`.
    fn generators_for(&self, copies: f64, draw: f64) -> Result<f64, String> {
        let g = self
            .generation()
            .ok_or("Cannot read properties of undefined (reading 'target')")?;
        let per = self.generator.as_ref().and_then(|s| s.generation).unwrap_or(f64::NAN);
        Ok(js::max2(1.0, ((g.target / copies + draw) / per - 1e-9).ceil()))
    }

    /// `sized(copies, boosters = 1, generators = generator ? generatorsFor(copies) : 0)`.
    fn sized(&self, copies: f64, boosters: f64, generators: Option<f64>) -> Result<Fed, String> {
        let generators = match generators {
            Some(g) => g,
            None if self.generator.is_some() => self.generators_for(copies, 0.0)?,
            None => 0.0,
        };
        let opts = FeedOpts {
            erekir: self.erekir,
            extra: self.fuel_for(boosters),
            generators,
        };
        let mut fed = feed(&self.ctx.plan, copies, &opts);
        fed.boosters = Some(boosters);
        fed.generators = Some(generators);
        Ok(fed)
    }

    fn fuel_od(&self, fed: &Fed) -> Option<Overdrive> {
        if self.fueled {
            let mut od = self.overdrive.clone().unwrap_or_default();
            od.internal = Some(self.fuel_for(fed.boosters.unwrap_or(f64::NAN)));
            Some(od)
        } else {
            self.overdrive.clone()
        }
    }

    /// `overdrive && /within overdrive range|overdrive fuel/.test(m)`.
    fn od_catch(&self, m: &str) -> bool {
        self.overdrive.is_some() && contains_any(m, OD_RANGE)
    }

    /// `internalLiquids(f)`; `undefined` rates are NaN (every comparison false).
    fn internal_liquids(&self, f: &Fed) -> Vec<(String, f64)> {
        f.liquid_rates
            .keys()
            .map(|k| {
                let r = if f.liquids.contains_key(k) {
                    f.liquid_output_rates.get(k).copied().unwrap_or(f64::NAN)
                } else if self.erekir {
                    f.liquid_internal_rates.get(k).copied().unwrap_or(f64::NAN)
                } else {
                    js::max2(
                        f.liquid_export_rates.get(k).copied().unwrap_or(0.0),
                        f.liquid_max_producer.get(k).copied().unwrap_or(0.0),
                    )
                };
                (k.clone(), r)
            })
            .collect()
    }

    fn pipes_fit(&self, f: &Fed) -> bool {
        self.internal_liquids(f).iter().all(|(_, r)| *r <= PIPE_MAX + 1e-9)
    }

    /// `fits(f, max, load, raw)`.
    fn fits(&self, f: &Fed, max: f64, load: f64, raw: Option<Vec<f64>>) -> bool {
        let raw = raw.unwrap_or_else(|| js::values(&f.raw).collect());
        !f.why.truthy()
            && f.unit_fits
            && js::max_of([load, f.product_belt].into_iter().chain(raw)) <= max + 1e-9
            && f.belt <= self.item_cap + 1e-9
            && self.pipes_fit(f)
    }

    /// `failure(f)`: the `{ why }` message.
    fn failure(&self, f: &Fed) -> String {
        if self.why.truthy() || f.why.truthy() {
            return self.why.clone().or_else(|| f.why.clone()).unwrap_or_default();
        }
        let max = if self.has_bus && !self.erekir {
            BUS_MAX_PHASE
        } else {
            self.item_cap
        };
        let n2 = |x: f64| js::num_str(js::to_fixed_num(x, 2));
        let ms = js::num_str(max);
        if !f.unit_fits {
            return "the requested unit rate exceeds the payload lane capacity at the supported copy count".into();
        }
        if let Some((res, rate)) = f.raw.iter().find(|(_, r)| **r > max + 1e-9) {
            return format!(
                "{res} needs {} items/s on a remaining shared route limited to {ms} items/s",
                n2(*rate)
            );
        }
        if let Some((res, rate)) = self.internal_liquids(f).into_iter().find(|(_, r)| *r > PIPE_MAX + 1e-9) {
            return format!(
                "{res} needs {} units/s in a shared internal circuit limited to {} units/s",
                n2(rate),
                js::num_str(PIPE_MAX)
            );
        }
        if f.belt > self.item_cap + 1e-9 {
            return format!(
                "a remaining crafter pickup needs {} items/s but carries at most {} items/s",
                n2(f.belt),
                js::num_str(self.item_cap)
            );
        }
        if f.product_belt > max + 1e-9 {
            return format!(
                "the shared product outlet needs {} items/s (limit {ms} items/s)",
                n2(f.product_belt)
            );
        }
        format!(
            "the remaining shared item circuit needs {} items/s (limit {ms} items/s)",
            n2(js::min2(f.load, f.staged_load))
        )
    }

    /// `canFold(fed)`.
    fn can_fold(&self, fed: &Fed) -> bool {
        let plan = &self.ctx.plan;
        !self.erekir
            && (plan.tail.is_empty()
                || plan
                    .tail
                    .iter()
                    .all(|k| !fed.stages.iter().any(|s| s.inputs.contains_key(k))))
            && (fed.stages.len() >= 2 || self.serpulo_only && lane_tiers(fed) >= 3)
            && fed.unit_fits
            && self.pipes_fit(fed)
            && plan.credits.is_empty()
            && !fed.stages.iter().any(|s| {
                s.return_items.truthy()
                    || has_len(&s.cyclic)
                    || s.random
                    || s.item_outputs.len() > 1
                    || s.discard_items.truthy()
                    || s.item_outputs.keys().any(|k| s.inputs.contains_key(k))
                    || s.lane.is_none() && s.inputs.len() as i32 > s.size + 1
            })
    }

    // The dual silicon bank and split-face surge bank are equally tall. Try routing
    // inlets through free cells on the bottom row, keeping the upper outlet clear.
    fn inset_surge(&self, fed: &Fed) -> Option<Profile> {
        let [si, surge] = fed.stages.as_slice() else {
            return None;
        };
        if si.block != "silicon-smelter"
            || surge.block != "surge-smelter"
            || self.ctx.opts.input_vault
            || fed.raw.values().any(|&rate| rate > BUS_MAX_PHASE + 1e-9)
            || si.count < 4.0
            || surge.count < 4.0
            || self.overdrive.is_some()
            || self.generator.is_some()
            || fed.products.len() != 1
            || !fed.products.contains_key("surge-alloy")
        {
            return None;
        }
        Some(Profile {
            inset_routes: true,
            ..Profile::fold(SCHEM_MAX).banked()
        })
    }

    /// `foldWidths(fed)`.
    fn fold_widths(fed: &Fed) -> Vec<i32> {
        // With no crafting panels to arrange, the turned payload lane
        // occupies the same footprint for every sufficiently wide shelf.
        if fed.stages.len() == 1 {
            return vec![32];
        }
        let mut widths = match lane_tiers(fed) {
            t if t >= 5 => vec![21, 24, 28, 32],
            4 => vec![19, 22, 26],
            3 => vec![12, 16, 20, 25, 28],
            _ => vec![10, 12, 16, 20, 24, 26, 28, 30],
        };
        // A wider shelf can remove a whole row of machines and their return lanes.
        widths.extend([34, 38]);
        widths
    }

    fn credits(&self) -> Option<IndexSet<String>> {
        Some(self.ctx.plan.credits.clone())
    }

    /// `squeeze(option)`: compact only the chosen wiring (option has `args`).
    fn squeeze(&self, option: &FactoryOut) -> FactoryOut {
        let mut rest = option.clone();
        let Some(args) = rest.args.take() else {
            return rest;
        };
        let mut a = *args;
        a.compact = true;
        // Collapsing a row can prevent a column from moving and vice
        // versa. Retry complex layouts in the opposite order.
        for retry in [false, true] {
            if retry && (!self.serpulo_only || a.dedicated.is_some() || rest.fed.stages.len() < 3) {
                break;
            }
            if retry {
                a.compact_across = !a.compact_across;
            }
            let Ok(Some(lay)) = self.memo.layout(&rest.fed.stages, &a) else {
                continue;
            };
            if fits_schem(&lay) && (area(&lay) < area(&rest.lay) || !retry && area(&lay) == area(&rest.lay)) {
                rest.lay = lay;
                rest.lay_id = fresh_id();
                rest.shares = None;
            }
        }
        rest
    }

    fn paired_lay(&mut self, fed: &Fed) -> Option<Lay> {
        if self.erekir
            || self.overdrive.is_some()
            || self.generator.is_some()
            || !self.banks
            || !crate::layout::paired::eligible(fed)
        {
            return None;
        }
        let mut args = LayoutArgs::from_fed(fed);
        args.split_raw = true;
        args.paired_rows = true;
        args.flush_phase = true;
        let lay = self.memo.layout(&fed.stages, &args).ok().flatten()?;
        (fits_schem(&lay) && inlets_packed(&lay)).then_some(lay)
    }

    /// `packed(option)`.
    fn packed(&mut self, option: Option<FactoryOut>) -> Option<FactoryOut> {
        let option = option?;
        let fitting = if option.args.is_some() {
            self.squeeze(&option)
        } else {
            option.clone()
        };
        let backpressure =
            self.jam_free && fitting.lay.ports.excess.is_none() && !fitting.fed.stages.iter().any(|s| s.random);
        let products = &fitting.lay.ports.products;
        let minimum =
            backpressure && products.len() > 1 && products.values().all(|p| p.kind == "item" && p.at_least.truthy());
        let raw = if minimum { fitting.fed.raw.clone() } else { Rates::new() };
        let try_pack = |src: &FactoryOut| {
            let same = inlets_packed(&src.lay);
            pack_inlets(&src.lay, backpressure, &raw).map(|result| {
                if same {
                    (result, src.lay_id, src.shares)
                } else {
                    // Without new phase links (`extraPower`), every original tile's config
                    // object is shared with the result.
                    let extra_power = result.tiles[src.lay.tiles.len().min(result.tiles.len())..]
                        .iter()
                        .any(|t| t.block == PHASE);
                    (result, fresh_id(), if extra_power { None } else { Some(src.lay_id) })
                }
            })
        };
        let result = try_pack(&fitting).or_else(|| {
            if fitting.lay_id != option.lay_id {
                try_pack(&option)
            } else {
                None
            }
        });
        if let Some((lay, id, shares)) = result {
            let mut out = fitting;
            out.phase = lay.phase;
            out.lay = lay;
            out.lay_id = id;
            out.shares = shares;
            return Some(out);
        }
        self.why = Some("the item inlets could not be combined into full feeds and one remainder per item".into());
        None
    }

    /// `tryVerifiedFolded()`.
    fn try_verified_folded(&mut self) -> Result<Option<FactoryOut>, String> {
        let ctx = Rc::clone(&self.ctx);
        let plan = &ctx.plan;
        if !ctx.opts.game_version.as_deref().is_some_and(verified_version)
            || self.erekir
            || self.no_excess
            || self.overdrive.is_some()
            || !plan.tail.is_empty()
            || plan.unit_lanes.len() != 1
            || plan.targets.len() != 1
            || !plan.credits.is_empty()
            || !["ground-factory", "air-factory", "naval-factory"].contains(&plan.unit_lanes[0].chain[0].block.as_str())
            || plan.unit_lanes[0].chain.iter().any(|s| s.needs_erekir)
        {
            return Ok(None);
        }
        let lane = &plan.unit_lanes[0];
        let tiers = lane.chain[1..]
            .iter()
            .map(|s| s.block.as_str())
            .collect::<Vec<_>>()
            .join(",");
        let four = "additive-reconstructor,multiplicative-reconstructor,exponential-reconstructor";
        let mut stock: Vec<String> = plan.lines.iter().map(|s| s.block.clone()).collect();
        js::sort_strings(&mut stock);
        let stock = stock.join(",");
        let mixed = stock == "kiln,plastanium-compressor,silicon-arc-furnace";
        let last_rate = lane.chain.last().and_then(|s| s.unit_rate).unwrap_or(f64::NAN);
        let ratio = plan.targets.get(&lane.res).copied().unwrap_or(f64::NAN) / last_rate;
        let p = Profile::fold;
        let mut copies = 0.0;
        let mut profiles: Option<Vec<Profile>> = None;
        if tiers == format!("{four},tetrative-reconstructor")
            && stock == "graphite-press,kiln,phase-weaver,plastanium-compressor,silicon-smelter,surge-smelter"
            && ["reign", "toxopid", "eclipse", "corvus", "oct", "omura", "navanax"].contains(&lane.res.as_str())
        {
            if (ratio - 1.0).abs() < 1e-9 {
                copies = 2.0;
                profiles = Some(vec![
                    p(21).turn().across(),
                    p(24).turn().across(),
                    p(26).turn().order(1),
                    p(28).turn().order(2),
                    p(35),
                ]);
            } else if (ratio - 4.0).abs() < 1e-9 {
                copies = 5.0;
                profiles = Some(vec![
                    p(21).turn().across(),
                    p(24).turn().across(),
                    p(25).turn().across(),
                    p(26).turn().order(1).across(),
                    p(27).turn().order(1).across(),
                    p(28).turn().across(),
                    p(30).turn().order(1).across(),
                    p(33).turn().across(),
                    p(33).across(),
                ]);
            }
        } else if tiers == four
            && ((ratio - 4.0).abs() < 1e-9 || (ratio - if mixed { 1.5 } else { 1.0 }).abs() < 1e-9)
            && ["scepter", "quad", "vela", "sei", "antumbra", "arkyid", "aegires"].contains(&lane.res.as_str())
            && (mixed || stock == "graphite-press,kiln,plastanium-compressor,silicon-smelter")
        {
            copies = if ratio < 2.0 { 2.0 } else { 5.0 };
            let width = if mixed { 24 } else { 27 };
            profiles = Some(vec![
                p(width).turn().order(2).across(),
                p(19).turn().across(),
                p(20).turn().across(),
                p(22).turn().order(1).across(),
                p(24).turn().order(1).across(),
                p(27).turn(),
                p(25),
                p(31),
            ]);
        }
        let Some(mut profiles) = profiles else {
            return Ok(None);
        };
        if tiers != four {
            let bay = p(33).turn().across().bay();
            profiles.splice(0..0, [bay.split(), bay]);
        }
        let fed = self.sized(copies, 1.0, None)?;
        let mut liquid_keys: Vec<String> = fed.liquids.keys().cloned().collect();
        js::sort_strings(&mut liquid_keys);
        if fed.why.truthy()
            || !fed.unit_fits
            || !self.pipes_fit(&fed)
            || product(&fed, &lane.res, "atLeast")?.at_least
            || liquid_keys.join(",") != "cryofluid,oil"
        {
            return Ok(None);
        }
        // At lower mixed-rule rates keep an already viable two-copy bus:
        // its aligned west bank supports the shared, tiled export.
        if mixed && copies == 2.0 && fed.staged_load <= BUS_MAX_PHASE + 1e-9 {
            return Ok(None);
        }
        let mut lay: Option<Lay> = None;
        let mut others: Vec<Lay> = Vec::new();
        for profile in &profiles {
            let mut args = self.layout_args(&fed);
            args.banked_lanes = true;
            args.compact = true;
            profile.apply(&mut args);
            args.credits = self.credits();
            let candidate = match lay_of(self.memo.layout(&fed.stages, &args)) {
                Ok(l) => l,
                Err(e) => {
                    if !starts_any(
                        &e,
                        &[
                            "no jam-free ",
                            "no conduit route for ",
                            "no room for ",
                            "a power node cannot reach",
                            "power nodes could not be joined",
                            "invalid item bridge link",
                        ],
                    ) {
                        return Err(e);
                    }
                    continue;
                }
            };
            if !fits_schem(&candidate) || !inlets_packed(&candidate) {
                continue;
            }
            if lay.as_ref().is_none_or(|l| area(&candidate) < area(l)) {
                others.extend(lay.replace(candidate));
            } else {
                others.push(candidate);
            }
            if profile.bay_first && profile.split_banks && copies == 5.0 {
                break;
            }
            let a = area(lay.as_ref().unwrap());
            if tiers == four && copies == 5.0 && a <= if mixed { 575 } else { 675 } {
                break;
            }
        }
        let Some(lay) = lay else {
            return Ok(None);
        };
        let at: HashMap<String, usize> = lay
            .tiles
            .iter()
            .enumerate()
            .map(|(i, t)| (js::key(t.x, t.y), i))
            .collect();
        let block_at = |x: i32, y: i32| at.get(&js::key(x, y)).map(|&i| lay.tiles[i].block.as_str());
        let (items, liquids) = (&lay.ports.items, &lay.ports.liquids);
        if items.len() != fed.raw.len() || liquids.len() != fed.liquids.len() {
            return Ok(None);
        }
        for (res, needed) in &fed.raw {
            let ports = items.get(res).map_or(&[][..], Vec::as_slice);
            if (js::sum(ports.iter().map(|p| p.rate)) - needed).abs() > 1e-9 {
                return Ok(None);
            }
            for p in ports {
                let t = at.get(&js::key(p.at[0], p.at[1])).map(|&i| &lay.tiles[i]);
                let hop = t.and_then(|t| t.point());
                let ok = p.rate > 0.0
                    && p.rate <= BUS_MAX_PHASE + 1e-9
                    && t.is_some_and(|t| t.block == PHASE)
                    && hop.is_some_and(|h| {
                        let t = t.unwrap();
                        block_at(t.x + h[0], t.y + h[1]) == Some(PHASE)
                    });
                if !ok {
                    return Ok(None);
                }
            }
        }
        for (res, needed) in &fed.liquids {
            let ports = liquids.get(res).map_or(&[][..], Vec::as_slice);
            if js::sum(ports.iter().map(|p| p.rate)) + 1e-9 < *needed
                || ports
                    .iter()
                    .any(|p| !(p.rate > 0.0 && p.rate <= PIPE_MAX_EXTERNAL + 1e-9))
            {
                return Ok(None);
            }
        }
        let folded_fast =
            tiers != four || copies == 5.0 && (mixed || !["antumbra", "aegires"].contains(&lane.res.as_str()));
        let mut out = FactoryOut::with_phase(fed, lay, true, copies);
        out.folded_fast = Some(folded_fast);
        // Keep a profile whose copies join for the tiled export, if the smallest one's don't.
        let joins = |l: &Lay| {
            let mut l = l.clone();
            minimize_phases(&mut l, BUS_MAX / copies);
            tile_copies(&l, copies, &TileCopiesOpts::default()).is_some()
        };
        if copies > 1.0 && !joins(&out.lay) {
            others.sort_by_key(area);
            let mut spare = others.into_iter().find(joins);
            for fold in [24, 28, 32, 36, 40] {
                for turn in [false, true] {
                    if spare.is_some() {
                        break;
                    }
                    let mut args = self.layout_args(&out.fed);
                    args.banked_lanes = true;
                    args.compact = true;
                    let profile = Profile::fold(fold);
                    if turn { profile.turn() } else { profile }.apply(&mut args);
                    args.credits = self.credits();
                    // Any layout error only means this width doesn't work.
                    spare = lay_of(self.memo.layout(&out.fed.stages, &args))
                        .ok()
                        .filter(|l| fits_schem(l) && inlets_packed(l) && joins(l));
                }
            }
            out.tile_fallback = spare.map(|lay| TileFallback::Ready(TiledLay { lay, copies }));
        }
        Ok(Some(out))
    }

    /// `tryVerifiedBanked()`.
    fn try_verified_banked(&mut self) -> Result<Option<FactoryOut>, String> {
        let ctx = Rc::clone(&self.ctx);
        let plan = &ctx.plan;
        let stock = "silicon-smelter,graphite-press,kiln,plastanium-compressor,surge-smelter,phase-weaver";
        if !ctx.opts.game_version.as_deref().is_some_and(verified_version)
            || self.erekir
            || self.no_excess
            || self.fueled
            || self.overdrive.as_ref().map(|o| o.block.as_str()) != Some("overdrive-dome")
            || plan.unit_lanes.len() != 1
            || plan.unit_lanes[0].chain.len() != 5
            || plan.unit_lanes[0].chain[0].block != "ground-factory"
            || plan.unit_lanes[0]
                .chain
                .iter()
                .any(|s| s.naval.truthy() || s.needs_erekir)
            || plan.targets.len() != 1
            || !plan.tail.is_empty()
            || !plan.credits.is_empty()
            || plan
                .lines
                .iter()
                .map(|s| s.block.as_str())
                .collect::<Vec<_>>()
                .join(",")
                != stock
        {
            return Ok(None);
        }
        let lane = &plan.unit_lanes[0];
        let copies = 2.0;
        let fed = self.sized(copies, 1.0, None)?;
        let mut liquid_keys: Vec<String> = fed.liquids.keys().cloned().collect();
        js::sort_strings(&mut liquid_keys);
        if fed.why.truthy()
            || !fed.unit_fits
            || !self.pipes_fit(&fed)
            || product(&fed, &lane.res, "atLeast")?.at_least
            || liquid_keys.join(",") != "cryofluid,oil"
        {
            return Ok(None);
        }
        let last_rate = lane.chain.last().and_then(|s| s.unit_rate).unwrap_or(f64::NAN);
        let utilization = product(&fed, &lane.res, "rate")?.rate / last_rate;
        if utilization < 0.726 || utilization > 0.809 {
            return Ok(None);
        }
        let p = Profile::fold;
        let profiles = [
            p(33).turn().across().bay().split(),
            p(33).turn().across().bay(),
            p(36).turn().across().bay().split(),
            p(38).turn().across().bay().split(),
            p(38).turn().order(3).across().bay().split(),
            p(40).turn().across().bay().split(),
            p(30).turn().across().bay().split(),
            p(28).turn().across().bay().split(),
            p(26).turn().order(1).across(),
            p(22).turn().across(),
            p(25).turn().across(),
            p(28).turn().order(1).across(),
            p(32).turn().across(),
            p(36).turn().across(),
            Profile::default(),
        ];
        let mut lay: Option<Lay> = None;
        for profile in &profiles {
            let mut args = self.layout_args(&fed);
            args.overdrive = self.overdrive.clone();
            args.banked_lanes = true;
            args.compact = true;
            profile.apply(&mut args);
            args.credits = self.credits();
            let candidate = match lay_of(self.memo.layout(&fed.stages, &args)) {
                Ok(l) => l,
                Err(e) => {
                    if !starts_any(
                        &e,
                        &[
                            "no jam-free ",
                            "no conduit route for ",
                            "no room for ",
                            "a power node cannot reach",
                            "power nodes could not be joined",
                            "invalid item bridge link",
                            "overdrive",
                        ],
                    ) && !(self.overdrive.is_some() && e.contains("within overdrive range"))
                    {
                        return Err(e);
                    }
                    continue;
                }
            };
            if candidate.width.max(candidate.height) > SCHEM_IMPORT_MAX {
                continue;
            }
            let (items, liquids) = (&candidate.ports.items, &candidate.ports.liquids);
            let at: HashMap<String, usize> = candidate
                .tiles
                .iter()
                .enumerate()
                .map(|(i, t)| (js::key(t.x, t.y), i))
                .collect();
            let block_at = |x: i32, y: i32| at.get(&js::key(x, y)).map(|&i| candidate.tiles[i].block.as_str());
            let mut ok = !fed.raw.keys().any(|res| !items.contains_key(res));
            for (res, ps) in items {
                if !ok {
                    break;
                }
                if js::sum(ps.iter().map(|p| p.rate)) + 1e-9 < fed.raw.get(res).copied().unwrap_or(0.0)
                    || ps.iter().filter(|p| p.rate < BUS_MAX_PHASE - 1e-9).count() > 1
                {
                    ok = false;
                    break;
                }
                for p in ps {
                    if !(p.rate > 0.0 && p.rate <= BUS_MAX_PHASE + 1e-9) {
                        ok = false;
                        break;
                    }
                    if p.rate < BUS_MAX_PHASE - 1e-9 {
                        continue;
                    }
                    let t = at.get(&js::key(p.at[0], p.at[1])).map(|&i| &candidate.tiles[i]);
                    let hop = t.and_then(|t| t.point());
                    let linked = t.is_some_and(|t| t.block == PHASE)
                        && hop.is_some_and(|h| {
                            let t = t.unwrap();
                            block_at(t.x + h[0], t.y + h[1]) == Some(PHASE)
                        });
                    if !linked {
                        ok = false;
                        break;
                    }
                }
            }
            for (res, needed) in &fed.liquids {
                if !ok {
                    break;
                }
                let ps = liquids.get(res).map_or(&[][..], Vec::as_slice);
                if js::sum(ps.iter().map(|p| p.rate)) + 1e-9 < *needed
                    || ps.iter().any(|p| !(p.rate > 0.0 && p.rate <= PIPE_MAX_EXTERNAL + 1e-9))
                {
                    ok = false;
                }
            }
            if ok && lay.as_ref().is_none_or(|l| area(&candidate) < area(l)) {
                lay = Some(candidate);
            }
        }
        Ok(lay.map(|lay| FactoryOut::with_phase(fed, lay, true, copies)))
    }

    /// A complete T5 line under one dome.
    fn try_domed_t5(&self) -> Result<Option<FactoryOut>, String> {
        let FactoryCtx { plan, opts } = self.ctx.as_ref();
        let Some(od) = &self.overdrive else { return Ok(None) };
        if !self.combine
            || !self.serpulo_only
            || !opts.game_version.as_deref().is_some_and(verified_version)
            || self.no_excess
            || self.fueled
            || opts.input_vault
            || opts.generation.is_some()
            || plan.unit_lanes.len() != 1
            || plan.targets.len() != 1
            || !plan.tail.is_empty()
            || !plan.credits.is_empty()
        {
            return Ok(None);
        }
        let copies = domed_copies(plan.targets.first().map_or(0.0, |(_, &rate)| rate));
        let fed = self.sized(copies, 1.0, None)?;
        Ok(domed_t5(&fed, od).and_then(single_inlets).map(|lay| FactoryOut::new(fed, lay, copies)))
    }

    /// tryLayout's `tryDirect(parallel)`.
    fn try_direct(
        &self,
        fed: &Fed,
        copies: f64,
        fuel_near: bool,
        parallel: bool,
    ) -> Result<Option<FactoryOut>, String> {
        let dedicated = if self.pipes_fit(fed) {
            direct_ports(&fed.stages, &fed.raw, &fed.products, self.erekir, parallel)
        } else {
            None
        };
        if let Some(dedicated) = dedicated {
            let mut args = self.layout_args(fed);
            args.erekir = self.erekir;
            args.dedicated = Some(dedicated);
            args.overdrive = self.fuel_od(fed);
            args.fuel_near = fuel_near;
            match lay_of(self.memo.layout(&fed.stages, &args)) {
                Ok(lay) => {
                    if fits_schem(&lay) {
                        return Ok(Some(
                            FactoryOut::with_phase(fed.clone(), lay, false, copies).with_args(args),
                        ));
                    }
                }
                Err(e) => {
                    // If close-packed ports leave no room for pipes or beam power,
                    // retain the normal wiring at this copy count.
                    if !starts_any(
                        &e,
                        &[
                            "no conduit route for ",
                            "no room for",
                            "no Erekir beam route",
                            "a power node cannot reach",
                            "power nodes could not be joined",
                        ],
                    ) {
                        return Err(e);
                    }
                }
            }
        }
        Ok(None)
    }

    /// `tryLayout(fed, copies, fuelNear = false)`.
    fn try_layout(&mut self, fed: &Fed, copies: f64, fuel_near: bool) -> Result<Option<FactoryOut>, String> {
        let ctx = Rc::clone(&self.ctx);
        let plan = &ctx.plan;
        let erekir = self.erekir;
        if fed.why.truthy() || !fed.unit_fits {
            return Ok(None);
        }
        if let Some(g) = &self.generator {
            if fed.generators.unwrap_or(f64::NAN) * (g.size * g.size) as f64 > (SCHEM_MAX * SCHEM_MAX) as f64 {
                self.why = Some(format!(
                    "the generators alone exceed the game's {SCHEM_MAX}-tile schematic size limit"
                ));
                return Ok(None);
            }
        }
        if erekir
            && self.generator.is_none()
            && self.overdrive.is_none()
            && fed.stages.len() == 1
            && fed.stages[0].block == "electrolyzer"
        {
            let mut args = LayoutArgs::from_fed(fed);
            args.erekir = true;
            if let Some(lay) = crate::layout::compact_row(&args).filter(fits_schem) {
                return Ok(Some(FactoryOut::with_phase(fed.clone(), lay, false, copies)));
            }
        }
        let direct = self.try_direct(fed, copies, fuel_near, false)?;
        if let Some(direct) = self.packed(direct) {
            return Ok(Some(direct));
        }
        let opt = |lay: Lay, phase: bool| FactoryOut::with_phase(fed.clone(), lay, phase, copies);
        if self.jam_free {
            let mut banked: Option<FactoryOut> = None;
            let mut eligible = !erekir
                && !self.fueled
                && self.overdrive.is_none()
                && fed.unit_fits
                && self.pipes_fit(fed)
                && (copies <= 10.0 && fed.stages.len() <= 10 && counts_small(fed));
            // `(!deepBank.length || deepBankTries < 10 && deepBank.every(...))`, evaluated only
            // when the rest holds (a missing product throws).
            if eligible && !self.deep_bank.is_empty() {
                eligible = self.deep_bank_tries < 10;
                if eligible {
                    for res in &self.deep_bank {
                        if !(product(fed, res, "rate")?.rate <= 1.0 / 300.0 + 1e-9) {
                            eligible = false;
                            break;
                        }
                    }
                }
            }
            if eligible {
                if !self.deep_bank.is_empty() {
                    self.deep_bank_tries += 1;
                }
                let tiers = lane_tiers(fed);
                let mut variants: Vec<Profile> = Vec::new();
                if tiers >= 4 {
                    let bay = Profile::fold(33).banked().turn().across().bay();
                    variants.extend([bay, bay.split()]);
                }
                variants.push(Profile::default().banked());
                if self.can_fold(fed) {
                    variants.extend(
                        Self::fold_widths(fed)
                            .into_iter()
                            .map(|f| Profile::fold(f).banked().turn()),
                    );
                    variants.extend(self.inset_surge(fed));
                }
                for extra in &variants {
                    let mut args = self.layout_args(fed);
                    args.overdrive = self.overdrive.clone();
                    extra.apply(&mut args);
                    args.credits = self.credits();
                    match lay_of(self.memo.layout(&fed.stages, &args)) {
                        Ok(lay) => {
                            if fits_schem(&lay)
                                && lay.ports.excess.is_none()
                                && inlets_packed(&lay)
                                && banked.as_ref().is_none_or(|b| area(&lay) < area(&b.lay))
                            {
                                banked = Some(opt(lay, true));
                            }
                        }
                        Err(e) => {
                            if !starts_any(&e, FOLD_CATCH) {
                                return Err(e);
                            }
                        }
                    }
                }
            }
            // Below two banks the separate lanes over several copies use fewer tiles.
            let two_banks = fed.raw.get("coal").is_some_and(|&c| c >= 2. * crate::consts::BUS_MAX_PHASE);
            if let Some(lay) = two_banks.then(|| self.paired_lay(fed)).flatten() {
                if lay.ports.excess.is_none() && banked.as_ref().is_none_or(|b| area(&lay) < area(&b.lay)) {
                    self.banked = true;
                    banked = Some(opt(lay, true));
                }
            }
            // Only layouts with a separate path for every item: nothing needs an EXCESS exit.
            if !erekir && fed.unit_fits {
                let mut lane_opt: Option<FactoryOut> = None;
                for lane_pitch in [2, 3] {
                    let mut args = self.layout_args(fed);
                    args.overdrive = self.fuel_od(fed);
                    args.lanes = true;
                    args.lane_pitch = lane_pitch;
                    args.credits = self.credits();
                    args.fuel_near = fuel_near;
                    match lay_of(self.memo.layout(&fed.stages, &args)) {
                        Ok(lay) => {
                            if fits_schem(&lay) {
                                let option = self.packed(Some(opt(lay, false).with_args(args)));
                                if option.is_some() {
                                    lane_opt = option;
                                }
                            } else {
                                self.why = Some(format!(
                                    "the jam-free wiring exceeds the game's {SCHEM_MAX}-tile schematic size limit"
                                ));
                            }
                            break;
                        }
                        Err(e) => {
                            if !starts_any(
                                &e,
                                &[
                                    "no jam-free ",
                                    "no conduit route for ",
                                    "no room for a bridge-conveyor relay",
                                    "no room for a power-node relay",
                                    "a power node cannot reach",
                                    "power nodes could not",
                                ],
                            ) && !self.od_catch(&e)
                            {
                                return Err(e);
                            }
                            let relay = e.ends_with("relay");
                            self.why = Some(e);
                            if !relay {
                                break;
                            }
                        }
                    }
                }
                if self.can_fold(fed) && fed.belt <= BUS_MAX + 1e-9 {
                    for fold in Self::fold_widths(fed) {
                        let mut args = self.layout_args(fed);
                        args.lanes = true;
                        args.lane_pitch = 2;
                        args.fold = fold;
                        args.unit_turn = 1;
                        args.compact = true;
                        args.credits = self.credits();
                        match lay_of(self.memo.layout(&fed.stages, &args)) {
                            Ok(lay) => {
                                if fits_schem(&lay) && inlets_packed(&lay) {
                                    let option = opt(lay, false);
                                    if lane_opt.as_ref().is_none_or(|l| area(&option.lay) < area(&l.lay)) {
                                        lane_opt = Some(option);
                                    }
                                }
                            }
                            Err(e) => {
                                if !starts_any(&e, FOLD_CATCH) {
                                    return Err(e);
                                }
                            }
                        }
                    }
                }
                if let Some(lane_opt) = lane_opt {
                    return Ok(match banked {
                        Some(b) if area(&b.lay) < area(&lane_opt.lay) => Some(b),
                        _ => Some(lane_opt),
                    });
                }
                if banked.is_none() && self.pipes_fit(fed) {
                    // Fall back to phase-banked jam-free lanes (30 items/s per lane) whenever
                    // 11/s bridge lanes cannot carry a stage (e.g. overdriven silicon crucibles)
                    // or exceed the 64-tile limit (e.g. overdriven deep unit chains).
                    let tiers = lane_tiers(fed);
                    let mut variants: Vec<Profile> = Vec::new();
                    if tiers >= 4 {
                        let bay = Profile::fold(33).banked().turn().across().bay().shared_fuel();
                        variants.extend([bay, bay.split()]);
                    }
                    variants.push(Profile::default().banked().shared_fuel());
                    if self.can_fold(fed) {
                        variants.extend(
                            Self::fold_widths(fed)
                                .into_iter()
                                .map(|f| Profile::fold(f).banked().turn().across().shared_fuel()),
                        );
                    }
                    for extra in &variants {
                        let mut args = self.layout_args(fed);
                        args.overdrive = self.fuel_od(fed);
                        extra.apply(&mut args);
                        args.credits = self.credits();
                        args.fuel_near = fuel_near;
                        match lay_of(self.memo.layout(&fed.stages, &args)) {
                            Ok(lay) => {
                                if fits_schem(&lay) && lay.ports.excess.is_none() {
                                    let o = if inlets_packed(&lay) {
                                        Some(opt(lay, true))
                                    } else {
                                        self.packed(Some(opt(lay, true).with_args(args)))
                                    };
                                    if let Some(o) = o {
                                        if banked.as_ref().is_none_or(|b| area(&o.lay) < area(&b.lay)) {
                                            banked = Some(o);
                                        }
                                    }
                                } else if !fits_schem(&lay) {
                                    self.why = Some(format!(
                                        "the jam-free wiring exceeds the game's {SCHEM_MAX}-tile schematic size limit"
                                    ));
                                }
                            }
                            Err(e) => {
                                if !starts_any(&e, FOLD_CATCH) && !self.od_catch(&e) {
                                    return Err(e);
                                }
                                self.why = Some(e);
                            }
                        }
                    }
                }
            }
            // Parallel outlets would split the fuel tap's surplus unevenly.
            if banked.is_some() {
                return Ok(banked);
            }
            if self.fueled {
                return Ok(None);
            }
            let separate = self.try_direct(fed, copies, fuel_near, true)?;
            return Ok(self.packed(separate));
        }
        // Several wirings can work. Keep the one with the smallest footprint
        // (the first of equal ones, in the order below).
        let mut options: Vec<FactoryOut> = Vec::new();
        if !erekir
            && self.generator.is_none()
            && self.overdrive.is_none()
            && fed.stages.len() == 2
            && self.fits(fed, BUS_MAX, fed.load, None)
            && fed.products.contains_key("spore-pod")
        {
            if let Some(lay) = crate::layout::compact_row(&LayoutArgs::from_fed(fed)).filter(fits_schem) {
                options.push(opt(lay, false));
            }
        }
        let raw_len = fed.raw.len();
        if let Some(lay) = self.paired_lay(fed) {
            self.banked = true;
            options.push(opt(lay, true));
        }
        if !erekir && self.overdrive.is_none() && self.generator.is_none() && fed.stages.len() == 1 && {
            let single = &fed.stages[0];
            // A full row of twenty smelters consumes exactly two phase belts of sand
            // and one of coal, and fills one output. Allow a partial final row.
            let stacked = single.block == "silicon-smelter"
                && single.count > 20.0
                && single.count <= 20.0 * (SCHEM_MAX / 8) as f64
                && single.inputs.get("coal") == Some(&1.5)
                && single.inputs.get("sand") == Some(&3.0)
                && single.item_outputs.get("silicon") == Some(&1.5);
            single.lane.is_none()
                && single.size == 2
                && single.liquid_inputs.is_empty()
                && single.liquid_outputs.is_empty()
                && !single.random
                && !single.return_items.truthy()
                && !has_len(&single.cyclic)
                && !single.guard.truthy()
                && single.item_outputs.len() == 1
                && single.direct.truthy()
                && raw_len == 2
                && single.inputs.len() == 2
                && fed.load > BUS_MAX_PHASE
                && (stacked
                    || single.count % 2.0 == 0.0
                        && single.count <= 30.0
                        && fed.product_belt <= BUS_MAX_PHASE + 1e-9
                        && fed.raw.iter().all(|(k, &r)| {
                            let input = single.inputs.get(k).copied().unwrap_or(f64::NAN);
                            input <= BUS_MAX
                                && (r <= BUS_MAX_PHASE
                                    || r <= 2.0 * BUS_MAX_PHASE && BUS_MAX_PHASE % (2.0 * input) == 0.0)
                        }))
        } {
            let mut args = self.layout_args(fed);
            args.split_raw = true;
            args.flush_phase = true;
            match lay_of(self.memo.layout(&fed.stages, &args)) {
                Ok(lay) => options.push(opt(lay, true)),
                Err(e) => {
                    if !starts_any(&e, FOLD_CATCH) {
                        return Err(e);
                    }
                }
            }
        }
        let shelves: Vec<usize> = (0..fed.stages.len())
            .filter(|&i| fed.stages[i].lane.is_some())
            .collect();
        let shelf_lane = |j: usize| fed.stages[shelves[j]].lane.as_ref().unwrap();
        let furnace = fed.stages.iter().position(|s| s.block == "silicon-arc-furnace");
        let ox_stages: Vec<usize> = (0..fed.stages.len())
            .filter(|&i| fed.stages[i].block == "oxidation-chamber")
            .collect();
        let gas_count = js::sum(fed.stages.iter().filter(|s| s.block == "electrolyzer").map(|s| s.count));
        if erekir
            && self.overdrive.is_none()
            && furnace.is_some_and(|f| fed.stages[f].size == 3)
            && fed.stages[furnace.unwrap()].count <= 2.0
            && plan.tail.iter().all(|k| {
                k == "oxide" && !ox_stages.is_empty()
                    || k == "silicon" && shelves.len() == 1 && shelf_lane(0).len() <= 2
            })
            && !shelves.is_empty()
            && shelves.len() <= 2
            && self.fits(fed, DUCT_MAX, fed.load, None)
            && gas_count <= 3.0
            && (ox_stages.is_empty()
                || shelves.len() == 1
                    && fed.stages[furnace.unwrap()].count == 1.0
                    && ox_stages.len() == 1
                    && fed.stages[ox_stages[0]].count <= 2.0)
            && fed.stages.iter().enumerate().all(|(i, s)| match &s.lane {
                Some(lane) => {
                    let sizes = lane.iter().map(|t| t.size.to_string()).collect::<Vec<_>>().join(",");
                    ["3", "3,3", "3,3,5"].contains(&sizes.as_str())
                        && !lane.iter().any(|t| t.naval.truthy())
                        && (shelves.len() == 1 || lane.len() == 2)
                }
                None => {
                    Some(i) == furnace
                        || s.block == "electrolyzer" && s.size == 3 && s.inputs.is_empty()
                        || s.block == "oxidation-chamber" && s.size == 3
                }
            })
            && fed.products.iter().all(|(k, p)| {
                p.kind == "unit"
                    || p.kind == "liquid"
                    || k == "oxide" && !ox_stages.is_empty()
                    || k == "silicon" && shelf_lane(0).len() <= 2
            })
        {
            let shelf_modes: &[i32] = if shelf_lane(0).len() == 3 { &[1, 2] } else { &[1] };
            for &unit_shelf in shelf_modes {
                let mut args = self.layout_args(fed);
                args.erekir = erekir;
                args.unit_shelf = unit_shelf;
                match lay_of(self.memo.layout(&fed.stages, &args)) {
                    Ok(lay) => {
                        if fits_schem(&lay) {
                            options.push(opt(lay, false).with_args(args));
                        }
                    }
                    Err(e) => {
                        if !starts_any(&e, &["no conduit route for ", "no room for ", "no Erekir beam route"]) {
                            return Err(e);
                        }
                    }
                }
            }
        }
        if erekir
            && fed.stages.len() > 1
            && self.pipes_fit(fed)
            && fed.stages.iter().all(|s| {
                s.lane.is_none()
                    && !s.random
                    && !s.guard.truthy()
                    && !s.sort_output.truthy()
                    && !s.discard_items.truthy()
                    && !s.return_items.truthy()
                    && !has_len(&s.cyclic)
                    && (s.inputs.is_empty() || (s.count == 1.0 || s.inputs.len() == 1))
                    && s.inputs.keys().all(|k| {
                        fed.raw.get(k).is_some_and(|&r| r <= DUCT_MAX)
                            && fed.stages.iter().filter(|o| o.inputs.contains_key(k)).count() == 1
                    })
                    && s.item_outputs.len() <= 1
                    && s.item_outputs
                        .iter()
                        .all(|(k, &r)| fed.products.contains_key(k) && r * s.count <= DUCT_MAX)
            })
        {
            if self.generator.is_none() && self.overdrive.is_none() && !ox_stages.is_empty() {
                let mut args = LayoutArgs::from_fed(fed);
                args.erekir = true;
                if let Some(lay) = crate::layout::compact_row(&args).filter(fits_schem) {
                    options.push(opt(lay, false));
                }
            }
            for isolated_items in [7, 11, 16, 22, 32] {
                let mut args = self.layout_args(fed);
                args.erekir = erekir;
                args.isolated_items = isolated_items;
                match lay_of(self.memo.layout(&fed.stages, &args)) {
                    Ok(lay) => {
                        if fits_schem(&lay) {
                            options.push(opt(lay, false).with_args(args));
                        }
                    }
                    Err(e) => {
                        if !starts_any(&e, &["no conduit route for ", "no room for ", "no Erekir beam route"]) {
                            return Err(e);
                        }
                    }
                }
            }
        }
        let bus_phases: &[bool] = if self.has_bus && !erekir {
            &[false, true]
        } else {
            &[false]
        };
        for &phase in bus_phases {
            // Phase conveyors cost phase fabric: only use them when needed.
            if phase && !options.is_empty() && options.iter().any(|o| inlets_packed(&o.lay)) {
                break;
            }
            let max = if phase { BUS_MAX_PHASE } else { self.item_cap };
            let attempted = Rc::new(RefCell::new(IndexSet::new()));
            let packs: &[i32] = if erekir { &[0] } else { &[0, 16, 24, 32, 48, 64] };
            for staged in [false, true] {
                for &pack in packs {
                    if !self.fits(fed, max, if staged { fed.staged_load } else { fed.load }, None)
                        || staged && !fed.raw_at.values().any(|&row| row > 0.0)
                    {
                        continue;
                    }
                    let mut args = self.layout_args(fed);
                    args.phase = phase;
                    args.erekir = erekir;
                    args.overdrive = self.fuel_od(fed);
                    args.pack = pack;
                    args.fuel_near = fuel_near;
                    args.inlet_rows = if staged { fed.raw_at.clone() } else { Rates::new() };
                    args.fed.load = if staged { fed.staged_load } else { fed.load };
                    args.bus_max = max;
                    let mut with = args.clone();
                    with.attempted = Some(Rc::clone(&attempted));
                    match self.memo.layout(&fed.stages, &with) {
                        Ok(None) => continue,
                        Ok(Some(lay)) => {
                            if fits_schem(&lay) {
                                options.push(opt(lay, phase).with_args(args));
                                continue;
                            }
                            self.why = Some(format!(
                                "the wiring exceeds the game's {SCHEM_MAX}-tile schematic size limit"
                            ));
                        }
                        Err(e) => {
                            if !(pack != 0
                                && starts_any(
                                    &e,
                                    &[
                                        "no room for",
                                        "a power node cannot reach",
                                        "power nodes could not be joined",
                                        "invalid item bridge link",
                                    ],
                                ))
                                && !e.starts_with("no conduit route for ")
                                && !self.od_catch(&e)
                                && !(erekir && starts_any(&e, &["no room for", "no Erekir beam route"]))
                                && !(staged
                                    && starts_any(
                                        &e,
                                        &[
                                            "no room for an item inlet feed",
                                            "no room for a phase-conveyor",
                                            "no room for a bridge-conveyor",
                                            "no room for phase-conveyor",
                                            "no room for bridge-conveyor",
                                        ],
                                    ))
                            {
                                return Err(e);
                            }
                            self.why = Some(e);
                        }
                    }
                }
            }
            for dist in &fed.distributed {
                let rates: Vec<f64> = dist.inlets.iter().flatten().map(|p| p.rate).collect();
                if !self.fits(fed, max, dist.load, Some(rates)) {
                    continue;
                }
                for &pack in packs {
                    let mut args = self.layout_args(fed);
                    args.phase = phase;
                    args.erekir = erekir;
                    args.overdrive = self.fuel_od(fed);
                    args.inlets_by_row = Some(dist.inlets.clone());
                    args.pack = pack;
                    args.fed.load = dist.load;
                    args.bus_max = max;
                    args.fuel_near = fuel_near;
                    let mut with = args.clone();
                    with.attempted = Some(Rc::clone(&attempted));
                    match self.memo.layout(&fed.stages, &with) {
                        Ok(None) => continue,
                        Ok(Some(lay)) => {
                            if fits_schem(&lay) {
                                options.push(opt(lay, phase).with_args(args));
                            }
                        }
                        Err(e) => {
                            if !starts_any(&e, &["no room for ", "no conduit route for ", "no Erekir beam route"])
                                && !(pack != 0
                                    && starts_any(
                                        &e,
                                        &[
                                            "a power node cannot reach",
                                            "power nodes could not be joined",
                                            "invalid item bridge link",
                                        ],
                                    ))
                            {
                                return Err(e);
                            }
                            self.why = Some(e);
                        }
                    }
                }
            }
        }
        // The flush belt snake, for item-only Serpulo chains (it checks its own belt load).
        // A shared early-tier ingredient can be swept to EXCESS before
        // the last tier starts accepting its next batch on a mixed chain.
        let mixed_flush = shelves.len() == 1
            && shelf_lane(0).len() <= 3
            && (shelf_lane(0).len() < 3 || {
                let shelf = &fed.stages[shelves[0]];
                !shelf_lane(0)[0]
                    .inputs
                    .keys()
                    .any(|k| k != "silicon" && shelf.inputs.contains_key(k))
            });
        let flush_eligible = !erekir
            && !fed.stages.iter().any(|s| {
                s.return_items.truthy()
                    || has_len(&s.cyclic)
                    || s.guard.truthy()
                    // Packed pipes haven't kept up with made-here liquids (spore pods
                    // from extractor water ran 20% short), so liquids must come from outside.
                    || s.lane.as_deref().unwrap_or(std::slice::from_ref(s)).iter().any(|t| {
                        t.needs_erekir && !(mixed_flush && t.block == "silicon-arc-furnace")
                            || !t.liquid_outputs.is_empty()
                    })
                    // A crafter that waits for two made-here items lets the one that
                    // arrives first pass by to EXCESS (seen in game for blast compound).
                    || s.lane.is_none() && s.inputs.keys().filter(|k| !fed.raw.contains_key(*k)).count() > 1
                    || !s.liquid_dirs.is_empty()
            })
            && shelves.len() <= 1
            && !fed.raw.is_empty();
        if self.has_bus {
            self.fold_options(fed, copies, fuel_near, &mut options)?;
        }
        self.run_flush(
            fed,
            copies,
            fuel_near,
            false,
            BUS_MAX,
            flush_eligible,
            &shelves,
            &mut options,
        )?;
        if self.fueled
            || fed.stages.iter().any(|s| s.lane.is_some())
            || !options.iter().any(|o| inlets_packed(&o.lay))
            || fed.stages.len() == 1 && !options.iter().any(|o| !o.phase && inlets_packed(&o.lay))
        {
            self.run_flush(
                fed,
                copies,
                fuel_near,
                true,
                BUS_MAX_PHASE,
                flush_eligible,
                &shelves,
                &mut options,
            )?;
        }
        // Stable, like the JS sort.
        options.sort_by_key(|o| area(&o.lay));
        let mut best: Option<FactoryOut> = None;
        // Skip equivalent broken guesses quickly: the route search is
        // optional, but any layout we return must have valid inlets.
        let mut joins = 0;
        for o in &options {
            let packed_already = inlets_packed(&o.lay);
            if !packed_already {
                let j = joins;
                joins += 1;
                if j >= 6 {
                    continue;
                }
            }
            let candidate = self.packed(Some(o.clone()));
            if let Some(c) = candidate {
                if best.as_ref().is_none_or(|b| area(&c.lay) < area(&b.lay)) {
                    best = Some(c);
                }
            }
            if best.is_some() && packed_already {
                break;
            }
        }
        // Choose parallel feeds only if the packed result is actually smaller
        // or no shared wiring works.
        // Parallel outlets would split the fuel tap's surplus unevenly.
        let separate = if self.fueled {
            None
        } else {
            self.try_direct(fed, copies, fuel_near, true)?
        };
        let parallel = match separate {
            Some(s) if best.as_ref().is_none_or(|b| area(&s.lay) < area(&b.lay)) => self.packed(Some(s)),
            _ => None,
        };
        if let Some(p) = parallel {
            if best.as_ref().is_none_or(|b| area(&p.lay) < area(&b.lay)) {
                best = Some(p);
            }
        }
        let tiles_max = (SCHEM_MAX * SCHEM_MAX) as f64;
        let flush_mode4 = |o: &FactoryOut| o.args.as_ref().is_some_and(|a| a.flush_mode & 4 != 0);
        if let Some(b) = &mut best {
            if copies > 1.0
                && !self.fueled
                && !self.no_excess
                // JS quirk: `best` comes from `packed`, which drops `args`, so `best.args?.flush`
                // is always undefined.
                && (b.args.as_ref().is_some_and(|a| a.flush != 0) || b.phase || b.lay.folded_lanes.truthy())
                && options
                    .iter()
                    .any(|o| o.lay_id != b.lay_id && !flush_mode4(o) && area(&o.lay) as f64 * copies <= tiles_max)
            {
                let shares = b.shares.and_then(|id| options.iter().position(|o| o.lay_id == id));
                b.tile_fallback = Some(TileFallback::Deferred(Box::new(DeferredTileFallback {
                    best_lay: b.lay_id,
                    shares,
                    copies,
                    ctx: Rc::clone(&self.ctx),
                    options,
                })));
            }
        }
        Ok(best)
    }

    /// tryLayout's `foldOptions()`.
    fn fold_options(
        &mut self,
        fed: &Fed,
        copies: f64,
        fuel_near: bool,
        options: &mut Vec<FactoryOut>,
    ) -> Result<(), String> {
        if !self.can_fold(fed) {
            return Ok(());
        }
        let od = self.fuel_od(fed);
        let opt = |lay: Lay, phase: bool| FactoryOut::with_phase(fed.clone(), lay, phase, copies);
        if self.fits(fed, BUS_MAX, 0.0, None) {
            for fold in Self::fold_widths(fed) {
                let mut args = self.layout_args(fed);
                args.overdrive = od.clone();
                args.fuel_near = fuel_near;
                args.banked_lanes = false;
                args.lanes = true;
                args.lane_pitch = 2;
                args.fold = fold;
                args.unit_turn = 1;
                args.compact = true;
                args.compact_across = true;
                args.credits = self.credits();
                match lay_of(self.memo.layout(&fed.stages, &args)) {
                    Ok(lay) => {
                        if fits_schem(&lay) && lay.ports.excess.is_none() {
                            options.push(opt(lay, false));
                        }
                    }
                    Err(e) => {
                        if !starts_any(&e, FOLD_CATCH) && !self.od_catch(&e) {
                            return Err(e);
                        }
                    }
                }
            }
        }
        let allow_banked_fold = self.combine
            || self.overdrive.is_some()
            || fed
                .stages
                .iter()
                .any(|s| s.lane.is_some() || !s.liquid_inputs.is_empty() || !s.liquid_outputs.is_empty());
        let deep = self.serpulo_only && lane_tiers(fed) == 5 && self.ctx.plan.unit_lanes.len() == 1;
        // Folded lanes divide external material demand across banks before
        // routing. The phase cap applies to each bank, not their sum.
        let split_raw = deep
            && od.is_some()
            && fed.raw.values().all(|&r| r <= 2.0 * BUS_MAX_PHASE)
            && fed.products.values().all(|p| p.rate <= 1.0 / 300.0 + 1e-9);
        if allow_banked_fold
            && self.fits(fed, BUS_MAX_PHASE, 0.0, split_raw.then(Vec::new))
            && fed.stages.len() <= 10
            && counts_small(fed)
        {
            let crafters = fed.stages.iter().filter(|s| s.lane.is_none()).count();
            let can_split = fed
                .stages
                .iter()
                .any(|s| s.lane.is_none() && s.inputs.len() > s.size as usize);
            let mut profiles = Vec::new();
            for width in Self::fold_widths(fed) {
                let base = Profile::fold(width).turn().across();
                profiles.push(base);
                if !self.serpulo_only || crafters > 1 {
                    profiles.push(base.order(1));
                }
                if !self.serpulo_only || can_split {
                    profiles.push(base.split());
                }
            }
            if deep {
                // A full bank of extractors needs the short panels beside
                // the payload bay so the mixers can share a supply trunk.
                let pumps = fed.stages.iter().find(|s| s.block == "water-extractor");
                let stacked: &[(i32, i32)] = if let Some(pumps) = pumps.filter(|_| od.is_none()) {
                    // With at most eight pairs, the turned bay leaves the last
                    // mixers short of water under sustained load. Use the
                    // stacked bay even if the turned rectangle is smaller.
                    if pumps.count <= 16.0 {
                        profiles.clear();
                    }
                    &[(40, 3), (38, 3), (34, 3), (32, 3)]
                } else {
                    &[
                        (34, 0),
                        (34, 1),
                        (32, 3),
                        (36, 0),
                        (38, 1),
                        (30, 1),
                        (28, 2),
                        (33, 2),
                        (35, 0),
                        (40, 1),
                        (25, 0),
                        (35, 1),
                    ]
                };
                for &(width, order) in stacked {
                    profiles.push(Profile {
                        unit_turn: 2,
                        ..Profile::fold(width).across().order(order)
                    });
                }
            }
            profiles.extend(self.inset_surge(fed));
            for profile in profiles {
                let mut args = self.layout_args(fed);
                args.overdrive = od.clone();
                args.fuel_near = fuel_near;
                args.banked_lanes = true;
                args.allow_shared_fuel = true;
                args.compact = true;
                profile.apply(&mut args);
                args.credits = self.credits();
                match lay_of(self.memo.layout(&fed.stages, &args)) {
                    Ok(lay) => {
                        if fits_schem(&lay) && lay.ports.excess.is_none() && inlets_packed(&lay) {
                            options.push(opt(lay, true));
                        }
                    }
                    Err(e) => {
                        if !starts_any(&e, FOLD_CATCH) && !self.od_catch(&e) {
                            return Err(e);
                        }
                    }
                }
            }
        }
        Ok(())
    }

    /// tryLayout's `runFlush(flushPhase, cap)`.
    fn run_flush(
        &mut self,
        fed: &Fed,
        copies: f64,
        fuel_near: bool,
        flush_phase: bool,
        cap: f64,
        flush_eligible: bool,
        shelves: &[usize],
        options: &mut Vec<FactoryOut>,
    ) -> Result<(), String> {
        let raw_cap = if flush_phase { 2.0 * cap } else { cap };
        let can_fit = !fed.why.truthy()
            && fed.unit_fits
            && fed.belt <= self.item_cap + 1e-9
            && self.pipes_fit(fed)
            && fed.product_belt <= cap + 1e-9
            && fed.raw.values().all(|&r| r <= raw_cap + 1e-9);
        if !flush_eligible || !can_fit {
            return Ok(());
        }
        let attempted = Rc::new(RefCell::new(IndexSet::new()));
        let unit_lane = shelves.first().map(|&i| fed.stages[i].lane.as_ref().unwrap());
        let shared_non_si = unit_lane.is_some_and(|lane| {
            lane[..lane.len().saturating_sub(1)].iter().enumerate().any(|(i, t)| {
                t.inputs
                    .keys()
                    .any(|k| k != "silicon" && lane[i + 1..].iter().any(|u| u.inputs.contains_key(k)))
            })
        });
        let turnable = flush_phase
            && !fed.stages.iter().all(|s| s.lane.is_some())
            && !fed.products.values().any(|p| p.kind == "item")
            && unit_lane.is_some_and(|lane| {
                let sizes = lane.iter().map(|t| t.size.to_string()).collect::<Vec<_>>().join(",");
                ["3,3,5", "3,3,5,7", "3,3,5,7,9"].contains(&sizes.as_str())
            })
            && !shared_non_si;
        let widths: &[i32] = if flush_phase {
            &[8, 12, 16, 20, 24]
        } else {
            &[6, 8, 10, 12, 16, 20, 24, 32]
        };
        let modes: &[i32] = if turnable { &[0, 1, 2, 3, 4, 5] } else { &[0, 1, 2, 3] };
        for &flush in widths {
            for &flush_mode in modes {
                if flush_mode & 2 != 0 && unit_lane.is_none() {
                    continue;
                }
                if flush_mode & 4 != 0 {
                    let n = unit_lane.unwrap().len();
                    if flush
                        < if n == 5 {
                            21
                        } else if n == 4 {
                            19
                        } else {
                            12
                        }
                    {
                        continue;
                    }
                }
                let mut args = self.layout_args(fed);
                args.erekir = self.erekir;
                args.overdrive = self.fuel_od(fed);
                args.flush = flush;
                args.flush_mode = flush_mode;
                args.flush_phase = flush_phase;
                args.fuel_near = fuel_near;
                let mut with = args.clone();
                with.attempted = Some(Rc::clone(&attempted));
                match self.memo.layout(&fed.stages, &with) {
                    Ok(Some(lay)) => {
                        if fits_schem(&lay) {
                            options.push(FactoryOut::with_phase(fed.clone(), lay, flush_phase, copies).with_args(args));
                        }
                    }
                    Ok(None) => {}
                    Err(e) => {
                        // An optional wiring: any failure leaves the other options.
                        if !starts_any(
                            &e,
                            &[
                                "no room for",
                                "no conduit route",
                                "flush ",
                                "no flush ",
                                "missing flush ",
                                "a power node cannot reach",
                                "power nodes could not be joined",
                                "overdrive is not buildable",
                            ],
                        ) && !self.od_catch(&e)
                        {
                            return Err(e);
                        }
                    }
                }
            }
        }
        Ok(())
    }

    /// `tryFueled(fed, copies)`: size the fuel for the projectors a layout actually places,
    /// then lay it out again.
    fn try_fueled(&mut self, fed: Fed, copies: f64) -> Result<Option<FactoryOut>, String> {
        let mut fed = fed;
        let rounds = if self.generator.is_some() { 12 } else { 4 };
        for _ in 0..rounds {
            let mut f = self.try_layout(&fed, copies, false)?;
            if self.banks && !self.erekir && self.overdrive.is_none() && self.generation().is_none() {
                if let Some(lay) = crate::layout::wet_layout(&fed) {
                    if fits_schem(&lay)
                        && (copies == 1.0 || inlets_packed(&lay))
                        && f.as_ref().is_none_or(|o| area(&lay) < area(&o.lay))
                    {
                        let phase = lay.phase;
                        f = Some(FactoryOut::with_phase(fed.clone(), lay, phase, copies));
                        self.banked = true;
                    }
                }
            }
            if self.banks && self.generator.is_some() && !self.erekir && self.overdrive.is_none() {
                if let Some(lay) = crate::layout::generator_bank(&fed) {
                    if f.as_ref().is_none_or(|old| area(&lay) < area(&old.lay)) {
                        f = Some(FactoryOut::with_phase(fed.clone(), lay, false, copies));
                        self.banked = true;
                    }
                }
            }
            if self.fueled {
                let near = self.try_layout(&fed, copies, true)?;
                if let Some(near) = near {
                    if f.as_ref().is_none_or(|f| area(&near.lay) < area(&f.lay)) {
                        f = Some(near);
                    }
                }
            }
            if copies >= 2.0
                && self.combine
                && !self.erekir
                && self.generation().is_none()
                && self.has_bus
                && !fed.stages.is_empty()
                && fed.stages.iter().all(|s| s.lane.is_none() && !s.generation.truthy())
                && fed.liquids.is_empty()
            {
                let opts = HubOpts {
                    erekir: self.erekir,
                    overdrive: self.fuel_od(&fed),
                    no_excess: self.no_excess,
                    combine: self.combine,
                };
                if let Some(h) = self.memo.hub_anneal_pack(&fed, &opts).filter(|h| hub_inputs_fit(h, &fed)) {
                    if f.as_ref().is_none_or(|f| area(&h) < area(&f.lay)) {
                        let phase = h.phase;
                        f = Some(FactoryOut::with_phase(fed.clone(), h, phase, copies));
                    }
                }
            }
            let Some(f) = f else {
                return Ok(None);
            };
            if self.generator.is_some() {
                let Some(generation) = self.generation() else {
                    return Err("Cannot read properties of undefined (reading 'net')".into());
                };
                if generation.net {
                    // Rounding up machines and adding powered transport changes the
                    // budget. Size fuel for the whole generators and lay it out again.
                    let draw = js::sum(f.lay.tiles.iter().map(|t| generation.draw(&t.block)));
                    let n = self.generators_for(copies, draw)?;
                    if n > fed.generators.unwrap_or(f64::NAN) {
                        self.why = Some("this layout cannot sustain its rated load and requested net power with the selected generator and fuel chain".into());
                        fed = self.sized(copies, fed.boosters.unwrap_or(1.0), Some(n))?;
                        continue;
                    }
                }
            }
            let placed = f.lay.ports.overdrive.as_ref().map_or(0, |o| o.at.len()) as f64;
            if !self.fueled || placed <= fed.boosters.unwrap_or(f64::NAN) {
                return Ok(Some(f));
            }
            fed = self.sized(copies, placed, fed.generators)?;
        }
        Ok(None)
    }

    /// factoryCore's `horizonTile()`: the normal Horizon layout is smaller per request. A whole
    /// tiled export at this verified rate needs separate lanes so uneven delivery during startup
    /// cannot clog the mixed bus.
    fn horizon_tile(&self) -> Result<Option<TiledLay>, String> {
        let ctx = Rc::clone(&self.ctx);
        let plan = &ctx.plan;
        let lines = {
            let mut k: Vec<String> = plan.lines.iter().map(|s| s.key.clone()).collect();
            js::sort_strings(&mut k);
            k.join(",")
        };
        if self.erekir
            || self.overdrive.is_some()
            || !ctx.opts.game_version.as_deref().is_some_and(verified_version)
            || !plan.tail.is_empty()
            || !plan.credits.is_empty()
            || plan.targets.len() != 1
            || (plan.targets.get("horizon").copied().unwrap_or(0.0) - 0.4).abs() > 1e-9
            || plan.unit_lanes.len() != 1
            || plan.unit_lanes[0]
                .chain
                .iter()
                .map(|s| s.key.as_str())
                .collect::<Vec<_>>()
                .join(",")
                != "air-factory:flare,additive-reconstructor:horizon"
            || lines != "graphite-press,silicon-smelter"
        {
            return Ok(None);
        }
        let copies = 8.0;
        let fed = self.sized(copies, 1.0, None)?;
        if fed.why.truthy()
            || !fed.unit_fits
            || !self.pipes_fit(&fed)
            || fed.raw.len() != 2
            || (fed.raw.get("coal").copied().unwrap_or(0.0) - 6.75).abs() > 1e-9
            || (fed.raw.get("sand").copied().unwrap_or(0.0) - 5.5).abs() > 1e-9
        {
            return Ok(None);
        }
        // Keep the normal individual copies if the optional tile cannot route (any error).
        let attempt = || -> Result<Option<TiledLay>, String> {
            let mut layout_args = self.layout_args(&fed);
            layout_args.lanes = true;
            layout_args.lane_pitch = 2;
            layout_args.compact = true;
            layout_args.credits = self.credits();
            let mut banked = layout_args.clone();
            banked.banked_lanes = true;
            let bank = lay_of(self.memo.layout(&fed.stages, &banked))?;
            if bank.width == 13 && bank.height == 24 && inlets_packed(&bank) {
                let opts = TileCopiesOpts {
                    balanced_eight: true,
                    pitches: vec![2],
                    ..Default::default()
                };
                if let Some(tile) = tile_copies(&bank, copies, &opts) {
                    return Ok(Some(TiledLay { lay: tile, copies }));
                }
            }
            let lay = pack_inlets(&lay_of(self.memo.layout(&fed.stages, &layout_args))?, true, &Rates::new());
            let Some(lay) = lay.filter(|l| l.width == 15 && l.height == 25) else {
                return Ok(None);
            };
            let opts = TileCopiesOpts {
                balanced_eight: true,
                vertical_clearance: 7,
                ..Default::default()
            };
            Ok(tile_copies(&lay, copies, &opts).map(|tile| TiledLay { lay: tile, copies }))
        };
        Ok(attempt().unwrap_or(None))
    }

    /// The body of `factoryCore`.
    fn run(&mut self) -> Result<FactoryResult, String> {
        let ctx = Rc::clone(&self.ctx);
        let plan = &ctx.plan;
        let opts = &ctx.opts;
        let first = self.sized(1.0, 1.0, None)?;
        self.why = first.why.clone();
        // Whole buildings make transport load nonmonotonic. Check each copy
        // count for normal requests; use a bounded search for very large rates.
        let scan = 64.0;
        // The stock folded profiles need fewer copies and fit in the editor's
        // normal size. Their mixed-bus counterparts cannot export as one tiled
        // schematic, so there is no older combined layout to retain here.
        let tree_eligible = self.combine
            && !self.erekir
            && self.overdrive.is_none()
            && self.generation().is_none()
            && opts
                .game_version
                .as_deref()
                .is_none_or(|v| v.is_empty() || verified_version(v))
            && plan.unit_lanes.len() == 1
            && plan.credits.is_empty();
        let tree = if tree_eligible { unit_tree_pack(&first) } else { None };
        let combined_units = tree.map(|t| {
            let phase = t.phase;
            FactoryOut::with_phase(first.clone(), t, phase, 1.0)
        });
        // For short chains a tree must save tiles too: fewer placements alone is not enough.
        let short = plan.unit_lanes.iter().all(|l| l.chain.len() <= 3);
        let tree_wins = |tree: &FactoryOut, f: &FactoryOut| {
            better(tree, f) && (!short || area(&tree.lay) as f64 * tree.copies <= area(&f.lay) as f64 * f.copies)
        };
        let prefer_tree = |f: &FactoryOut| combined_units.as_ref().is_some_and(|cu| tree_wins(cu, f));
        let folded = self.try_verified_folded()?;
        if let Some(folded) = &folded {
            if folded.folded_fast.truthy() {
                return Ok(Ok(if prefer_tree(folded) {
                    combined_units.unwrap()
                } else {
                    folded.clone()
                }));
            }
        }
        let banked = match folded {
            Some(f) => Some(f),
            None => self.try_verified_banked()?,
        };
        let hub_eligible = self.combine && !self.erekir && self.generation().is_none() && self.has_bus;
        // The neural packer gets raw items, not external liquids. Its dry hub can
        // otherwise win on area with no water/oil inlet (or no liquid outlet).
        let wet_production = plan.unit_lanes.is_empty()
            && (!first.liquids.is_empty() || first.products.values().any(|p| p.kind == "liquid"));
        let nn_combined = if hub_eligible && self.overdrive.is_none() && !wet_production {
            self.memo.run_nn_packer(&first, self.jam_free, opts.wasm_seed).filter(|h| hub_inputs_fit(h, &first))
        } else {
            None
        };
        let js_hub = if hub_eligible {
            let hub_opts = HubOpts {
                erekir: self.erekir,
                overdrive: self.fuel_od(&first),
                no_excess: self.no_excess,
                combine: self.combine,
            };
            self.memo.hub_anneal_pack(&first, &hub_opts).filter(|h| hub_inputs_fit(h, &first))
        } else {
            None
        };
        if let Some(b) = &banked {
            if self.overdrive.is_some()
                && b.lay.folded_lanes.truthy()
                && js_hub.as_ref().is_none_or(|h| score(b) < area(h) as f64)
            {
                return Ok(Ok(b.clone()));
            }
        }
        let hub_combined = match (nn_combined, js_hub) {
            (None, j) => j,
            (Some(n), None) => Some(n),
            (Some(n), Some(j)) => {
                let pc = |l: &Lay| {
                    l.ports.items.values().map(Vec::len).sum::<usize>()
                        + l.ports
                            .products
                            .values()
                            .map(|p| p.outlets_or_self().len())
                            .sum::<usize>()
                };
                let sc = |l: &Lay| {
                    if self.serpulo_only {
                        (area(l) as usize, pc(l))
                    } else {
                        (area(l) as usize + 35 * pc(l), 0)
                    }
                };
                if sc(&n) <= sc(&j) {
                    Some(n)
                } else {
                    Some(j)
                }
            }
        };
        // `{ lay: hubCombined, phase: hubCombined.phase, fed: first, copies: 1 }`: each literal
        // is a new object holding the same lay.
        let hub_out = hub_combined.map(|h| {
            let phase = h.phase;
            FactoryOut::with_phase(first.clone(), h, phase, 1.0)
        });
        // A payload tree that cannot fit the full demand may still serve
        // each copy with fewer starters than independent straight lanes.
        let try_module = |core: &mut Self, fed: Fed, copies: f64| -> Result<Option<FactoryOut>, String> {
            let tree = if core.serpulo_only && tree_eligible && copies > 1.0 && combined_units.is_none() {
                unit_tree_pack(&fed).map(|lay| {
                    let phase = lay.phase;
                    FactoryOut::with_phase(fed.clone(), lay, phase, copies)
                })
            } else {
                None
            };
            let normal = core.try_fueled(fed, copies)?;
            Ok(match tree {
                Some(t) if normal.as_ref().is_none_or(|o| tree_wins(&t, o)) => Some(t),
                _ => normal,
            })
        };
        let mut copies = 1.0;
        while copies <= scan {
            let fed = if copies == 1.0 {
                first.clone()
            } else {
                self.sized(copies, 1.0, None)?
            };
            let mut f = try_module(self, fed, copies)?;
            if let Some(h) = &hub_out {
                if copies == 1.0 && f.as_ref().is_none_or(|f| area(&h.lay) <= area(&f.lay)) {
                    f = Some(h.clone());
                }
            }
            let Some(f) = f else {
                copies += 1.0;
                continue;
            };
            // Smaller modules must save enough space to justify every extra placement.
            let mut g_best: Option<FactoryOut> = None;
            let end = js::min2(scan, copies + 6.0);
            for more in ((copies as i32 + 1)..=end as i32).map(f64::from) {
                let fed = self.sized(more, 1.0, None)?;
                let incumbent = g_best.as_ref().unwrap_or(&f);
                if self.serpulo_only && placement_score(machine_area(&fed) as i32, more) >= score(incumbent) {
                    // Rounding machines up can make the next count cheaper
                    // again, so prune this count only.
                    continue;
                }
                if let Some(g) = try_module(self, fed, more)? {
                    if better(&g, incumbent) {
                        g_best = Some(g);
                    }
                }
            }
            // `best` is `f` unless a later count won.
            let best_is_f = g_best.is_none();
            let best = g_best.unwrap_or_else(|| f.clone());
            enum Winner {
                Banked,
                Best,
                Hub,
            }
            let mut which = Winner::Best;
            let mut incumbent = &best;
            if let Some(b) = &banked {
                if better(b, &best) {
                    which = Winner::Banked;
                    incumbent = b;
                }
            }
            if let Some(h) = &hub_out {
                if better(h, incumbent) {
                    which = Winner::Hub;
                }
            }
            let winner = match which {
                Winner::Banked => banked.clone().unwrap(),
                Winner::Best => best.clone(),
                Winner::Hub => hub_out.clone().unwrap(),
            };
            if prefer_tree(&winner) {
                return Ok(Ok(combined_units.unwrap()));
            }
            let winner_is_f = matches!(which, Winner::Best) && best_is_f;
            let ready = |o: &FactoryOut| {
                TileFallback::Ready(TiledLay {
                    lay: o.lay.clone(),
                    copies: o.copies,
                })
            };
            let tile_fallback = if !winner_is_f && f.copies > 1.0 {
                Some(ready(&f))
            } else if matches!(which, Winner::Best) {
                best.tile_fallback.clone()
            } else {
                best.tile_fallback
                    .clone()
                    .or_else(|| (best.copies > 1.0).then(|| ready(&best)))
            };
            let horizon = plan.targets.get("horizon").copied().unwrap_or(0.0);
            if tile_fallback.is_some() || horizon.truthy() && winner.copies > 1.0 {
                let mut out = winner;
                out.tile_fallback = tile_fallback;
                out.horizon_tile = Some(HorizonTile {
                    ctx: Rc::clone(&self.ctx),
                    apply_options: false,
                });
                return Ok(Ok(out));
            }
            return Ok(Ok(winner));
        }
        if let Some(h) = hub_out {
            return Ok(Ok(h));
        }
        if let Some(b) = banked {
            return Ok(Ok(b));
        }
        if self.jam_free {
            // Very large rates: double the copies until one fits, then look back
            // for fewer. Whole buildings make fits nonmonotonic, so scan every
            // count past 64 up to a bound of 1024 and bisect only above that.
            let mut lo = scan;
            let mut found = None;
            let mut hi = scan * 2.0;
            while hi <= (1 << 20) as f64 {
                let fed = self.sized(hi, 1.0, None)?;
                found = self.try_fueled(fed, hi)?;
                if found.is_some() {
                    break;
                }
                lo = hi;
                hi *= 2.0;
            }
            if let Some(mut found) = found {
                let mut hi = found.copies;
                if hi <= 1024.0 {
                    // A failed doubling probe doesn't rule out smaller counts.
                    let mut copies = scan + 1.0;
                    while copies < hi {
                        let fed = self.sized(copies, 1.0, None)?;
                        if let Some(f) = self.try_fueled(fed, copies)? {
                            return Ok(Ok(f));
                        }
                        copies += 1.0;
                    }
                } else {
                    while hi - lo > 1.0 {
                        let mid = ((lo + hi) / 2.0).floor();
                        let fed = self.sized(mid, 1.0, None)?;
                        match self.try_fueled(fed, mid)? {
                            Some(f) => {
                                found = f;
                                hi = mid;
                            }
                            None => lo = mid,
                        }
                    }
                }
                return Ok(Ok(found));
            }
            return Ok(Err(self.why.clone().or_else(|| first.why.clone()).unwrap_or_else(
                || {
                    if self.erekir {
                        "no jam-free layout: on Erekir only a single machine type fed directly avoids the shared bus"
                            .into()
                    } else {
                        "no jam-free layout fits within the game's schematic size limit".into()
                    }
                },
            )));
        }
        let cap = if self.has_bus && !self.erekir {
            BUS_MAX_PHASE
        } else {
            self.item_cap
        };
        let can_fit = |me: &Self, f: &Fed| me.fits(f, cap, js::min2(f.load, f.staged_load), None);
        let mut lo = scan;
        let mut hi = scan * 2.0;
        loop {
            let f = self.sized(hi, 1.0, None)?;
            if can_fit(self, &f) {
                break;
            }
            if hi >= 1e9 {
                return Ok(Err(self.failure(&f)));
            }
            lo = hi;
            hi *= 2.0;
        }
        while hi - lo > 1.0 {
            let mid = ((lo + hi) / 2.0).floor();
            if can_fit(self, &self.sized(mid, 1.0, None)?) {
                hi = mid;
            } else {
                lo = mid;
            }
        }
        for _ in 0..4 {
            let fed = self.sized(hi, 1.0, None)?;
            if let Some(f) = self.try_fueled(fed, hi)? {
                return Ok(Ok(f));
            }
            hi *= 2.0;
        }
        let f = self.sized(hi, 1.0, None)?;
        Ok(Err(self.failure(&f)))
    }
}

/// factory's `applyOptions(lay)` on an owned layout: minimizePhases in place, then input vaults.
/// Returns the mutated original (`lay` after the in-place changes) and the result (`None` is the
/// JS `null`).
fn apply_options(mut lay: Lay, opts: &FactoryOpts) -> Result<(Lay, Option<Lay>), String> {
    minimize_phases(&mut lay, BUS_MAX);
    if opts.input_vault && !opts.erekir {
        let wrapped = attach_input_vaults(&mut lay)?;
        return Ok((lay, wrapped));
    }
    let next = lay.clone();
    Ok((lay, Some(next)))
}

/// `factory_once`, repeated with strict hub merging only when its layout cannot deliver.
/// Working layouts keep their first result, whatever candidates the strict pass would drop.
pub fn factory(plan: &Plan, opts: &FactoryOpts) -> Result<FactoryResult, String> {
    let first = factory_once(plan, opts)?;
    let broken = !opts.erekir
        && first.as_ref().is_ok_and(|r| {
            r.lay.stuck_merge
                || !hub_ends_deliver(&r.lay)
                || feeder_touches_crafter(&r.lay)
                || raw_reaches_outlet(&r.lay)
                || starves(&r.lay, &r.fed)
        });
    if !broken {
        return Ok(first);
    }
    STRICT.set(true);
    let again = factory_once(plan, opts);
    STRICT.set(false);
    Ok(match again? {
        Ok(res) => Ok(res),
        Err(_) => first,
    })
}

/// `factory(plan, { erekir, overdrive, noExcess, generation, gameVersion, combine, inputVault,
/// wasmSeed })`: factoryCore plus minimizePhases / input vaults on the result.
///
/// `Err` is an exception the JS would throw; `Ok(Err(why))` is `{ why }`.
fn factory_once(plan: &Plan, opts: &FactoryOpts) -> Result<FactoryResult, String> {
    let mut res = match factory_core(plan, opts)? {
        Ok(res) => res,
        Err(why) => return Ok(Err(why)),
    };
    let lay = std::mem::take(&mut res.lay);
    let original = if res.copies == 1.0 || opts.input_vault {
        let (original, next) = apply_options(lay, opts)?;
        let Some(next) = next else {
            // Vaults and unloaders occupy space outside the bare factory.
            // If they don't fit, retry smaller modules at the same total
            // demand. Never substitute the unwrapped schematic.
            let ctx = Rc::new(FactoryCtx {
                plan: plan.clone(),
                opts: opts.clone(),
            });
            let mut core = Core::new(Rc::clone(&ctx));
            let mut module = core.vaulted_module(res.copies)?;
            if core.banked {
                let mut plain = Core::new(ctx);
                plain.banks = false;
                plain.memo = Rc::clone(&core.memo);
                if let Some(plain) = plain.vaulted_module(res.copies)? {
                    if module.as_ref().is_none_or(|m| !no_larger_tiles(m, &plain)) {
                        module = Some(plain);
                    }
                }
            }
            if let Some(module) = module {
                return Ok(Ok(module));
            }
            return Ok(Err(
                "input vault could not fit within the game's schematic size limit".into()
            ));
        };
        res.lay = next;
        original
    } else {
        let mut lay = lay;
        minimize_phases(&mut lay, BUS_MAX / res.copies);
        res.lay = lay.clone();
        lay
    };
    res.phase = res.lay.phase;
    // The deferred tileFallback's option that shares config objects with this (the winner's)
    // layout sees the link changes minimizePhases (and attachInputVaults) made in place.
    if let Some(TileFallback::Deferred(d)) = &mut res.tile_fallback {
        if d.best_lay == res.lay_id {
            if let Some(k) = d.shares {
                for (t, src) in d.options[k].lay.tiles.iter_mut().zip(&original.tiles) {
                    if let (Some(c), Some(links)) = (t.config.as_mut(), src.links()) {
                        if c.links.is_some() {
                            c.links = Some(links.clone());
                        }
                    }
                }
            }
        }
    }
    if let Some(TileFallback::Ready(tf)) = &mut res.tile_fallback {
        let lay = std::mem::take(&mut tf.lay);
        let (original, next) = apply_options(lay, opts)?;
        tf.lay = next.unwrap_or(original);
    }
    if let Some(h) = &mut res.horizon_tile {
        h.apply_options = true;
    }
    if !opts.erekir {
        tighten(&mut res, opts);
        strips::prefer_surge_sandwich(plan, opts, &mut res);
    }
    Ok(Ok(res))
}

/// Work limit of the last shrinking pass (cells visited), about a second in WASM.
const SHRINK_EFFORT: u64 = 10_000_000;

/// Shrink the chosen layout, whatever built it. Tiled exports keep using the layout as it was
/// (see [`Lay::tile_from`]).
fn tighten(res: &mut FactoryOut, opts: &FactoryOpts) {
    if res.lay.fixed {
        return;
    }
    let Some(small) = shrink(&res.lay, &res.fed, opts.overdrive.as_ref(), SHRINK_EFFORT) else {
        return;
    };
    let loose = std::mem::replace(&mut res.lay, small);
    res.lay.tile_from = Some(Box::new(loose));
    res.phase = res.lay.phase;
}

/// `factoryCore(plan, {...})`. `Err` is an exception the JS would throw; `Ok(Err(why))` is
/// `{ why }`.
pub fn factory_core(plan: &Plan, opts: &FactoryOpts) -> Result<FactoryResult, String> {
    let ctx = Rc::new(FactoryCtx {
        plan: plan.clone(),
        opts: opts.clone(),
    });
    let mut core = Core::new(Rc::clone(&ctx));
    let domed = core.try_domed_t5()?;
    // Only a trickle leaves the general search so few crafters that it can win.
    let domed = match domed {
        Some(d) if plan.targets.values().any(|&rate| rate > 0.15 / 60.0) => return Ok(Ok(d)),
        d => d,
    };
    let result = core.search()?;
    if let Some(d) = domed {
        return Ok(Ok(match result {
            Ok(winner) if !better(&d, &winner) => winner,
            _ => d,
        }));
    }
    if !core.banked {
        return Ok(result);
    }
    // The banks can also move the copy search, so compare whole searches.
    let mut plain = Core::new(ctx);
    plain.banks = false;
    plain.memo = Rc::clone(&core.memo);
    Ok(match (result, plain.search()?) {
        (Ok(banked), Ok(plain)) if !no_larger(&banked, &plain, opts)? => Ok(plain),
        (Err(_), plain) => plain,
        (banked, _) => banked,
    })
}

/// Whether `a` needs no more tiles than `b` and places no worse, as exported.
fn no_larger(a: &FactoryOut, b: &FactoryOut, opts: &FactoryOpts) -> Result<bool, String> {
    // `factory` adds input vaults around the chosen layout; one too big for them loses.
    let footprint = |f: &FactoryOut| -> Result<i32, String> {
        if !opts.input_vault || opts.erekir {
            return Ok(area(&f.lay));
        }
        let (_, wrapped) = apply_options(f.lay.clone(), opts)?;
        Ok(wrapped.as_ref().map_or(i32::MAX, area))
    };
    let (x, y) = (footprint(a)?, footprint(b)?);
    Ok(x != i32::MAX && no_larger_at(x, a.copies, y, b.copies))
}

fn no_larger_at(a: i32, a_copies: f64, b: i32, b_copies: f64) -> bool {
    f64::from(a) * a_copies <= f64::from(b) * b_copies && placement_score(a, a_copies) <= placement_score(b, b_copies)
}

fn no_larger_tiles(a: &FactoryOut, b: &FactoryOut) -> bool {
    no_larger_at(area(&a.lay), a.copies, area(&b.lay), b.copies)
}

/// Call a deferred `tileFallback()`.
pub fn eval_tile_fallback(d: &DeferredTileFallback) -> Option<TiledLay> {
    let mut core = Core::new(Rc::clone(&d.ctx));
    let copies = d.copies;
    let tiles_max = (SCHEM_MAX * SCHEM_MAX) as f64;
    let mut seen_kind: HashSet<String> = HashSet::new();
    for o in &d.options {
        let flush = o.args.as_ref().is_some_and(|a| a.flush != 0);
        if o.lay_id == d.best_lay
            || o.args.as_ref().is_some_and(|a| a.flush_mode & 4 != 0)
            || area(&o.lay) as f64 * copies > tiles_max
        {
            continue;
        }
        let kind = format!("{}|{}|{}", o.phase, flush, o.lay.folded_lanes.truthy());
        if flush && seen_kind.contains(&kind) {
            continue;
        }
        seen_kind.insert(kind);
        if let Some(alt) = core.packed(Some(o.clone())) {
            if area(&alt.lay) as f64 * copies <= tiles_max
                && tile_copies(&alt.lay, copies, &TileCopiesOpts::default()).is_some()
            {
                return Some(TiledLay { lay: alt.lay, copies });
            }
        }
    }
    None
}

/// Call `horizonTile()` (with factory's `applyOptions` wrapper when `apply_options`). `Err` is
/// an exception the JS would throw (attachInputVaults' TypeErrors).
pub fn eval_horizon_tile(h: &HorizonTile) -> Result<Option<TiledLay>, String> {
    let core = Core::new(Rc::clone(&h.ctx));
    let Some(mut r) = core.horizon_tile()? else {
        return Ok(None);
    };
    if h.apply_options {
        let lay = std::mem::take(&mut r.lay);
        let (original, next) = apply_options(lay, &h.ctx.opts)?;
        r.lay = next.unwrap_or(original);
    }
    Ok(Some(r))
}

// --- port-check adapters -----------------------------------------------------------------------

fn decode_args(args: &[Value]) -> Result<(Plan, FactoryOpts), String> {
    let plan: Plan = arg(args, 0)?;
    let mut opts: FactoryOpts = arg_or_default(args, 1)?;
    if let Some(g) = &mut opts.generation {
        g.draw = block_power().clone();
    }
    Ok((plan, opts))
}

fn outcome(r: Result<FactoryResult, String>) -> Outcome {
    match r {
        Ok(Ok(out)) => Outcome::value(encode(&out)),
        Ok(Err(why)) => Outcome::value(serde_json::json!({ "why": why })),
        Err(e) => Outcome::thrown(e),
    }
}

pub fn check_factory(args: &[Value]) -> Result<Outcome, String> {
    let (plan, opts) = decode_args(args)?;
    Ok(outcome(factory(&plan, &opts)))
}

pub fn check_factory_core(args: &[Value]) -> Result<Outcome, String> {
    let (plan, opts) = decode_args(args)?;
    // factory passes factoryCore no `inputVault`.
    Ok(outcome(factory_core(&plan, &opts)))
}

#[cfg(test)]
mod tests {
    use super::{machine_area, placement_score, Core, FactoryCtx, FactoryOpts, Fed, Plan, Rc, Stage};
    use crate::types::UnitLane;

    #[test]
    fn restrict_search_to_pure_serpulo_plans() {
        let enabled = |plan, erekir| {
            Core::new(Rc::new(FactoryCtx {
                plan,
                opts: FactoryOpts {
                    erekir,
                    ..Default::default()
                },
            }))
            .serpulo_only
        };
        let mut plan = Plan::default();
        assert!(enabled(plan.clone(), false));
        assert!(!enabled(plan.clone(), true));
        let mixed = Stage {
            needs_erekir: true,
            ..Default::default()
        };
        plan.lines.push(mixed.clone());
        assert!(!enabled(plan.clone(), false));
        plan.lines.clear();
        plan.unit_lanes.push(UnitLane {
            chain: vec![mixed, Stage::default()],
            ..Default::default()
        });
        assert!(!enabled(plan, false));
    }

    #[test]
    fn footprint_bound_counts_each_payload_stage_once() {
        let machine = |size, count| Stage {
            size,
            count,
            ..Default::default()
        };
        let mut payload = machine(5, 1.0);
        payload.lane = Some(vec![machine(3, 1.0), machine(5, 1.0)]);
        let fed = Fed {
            stages: vec![machine(2, 3.0), payload],
            ..Default::default()
        };
        assert_eq!(machine_area(&fed), 46.0);
    }

    #[test]
    fn charge_each_placement_after_the_first() {
        assert_eq!(placement_score(100, 1.0), 100.0);
        assert_eq!(placement_score(50, 2.0), 120.0);
        assert_eq!(placement_score(25, 3.0), 108.0);
        assert!(placement_score(40, 2.0) < placement_score(100, 1.0));
        assert!(placement_score(8, 83.0) > placement_score(210, 6.0));
    }
}
