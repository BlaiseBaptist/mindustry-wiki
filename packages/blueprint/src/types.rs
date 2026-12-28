//! Every data shape that crosses a function boundary in gen/blueprint.js.
//!
//! Field lists come from both the JS source and a scan of every key that appears at each path in
//! the recorded fixtures. Names keep the JS spelling on the wire (`#[serde(rename_all =
//! "camelCase")]`), so `serde_json` encodes a value exactly as the JS object would print.
//!
//! # Numbers
//! JS numbers are `f64`, except grid quantities that are always small integers: tile/port
//! coordinates, sizes, rotations, layout width/height and the like are `i32`. Cast to `f64`
//! before any `/` or mixed arithmetic the JS does (`copies > SCHEM_MAX * SCHEM_MAX / (w * h)` is a
//! float division), and use `js::floor_div` for `Math.floor(a / b)`.
//!
//! # undefined vs null
//! No field the JS passes between functions distinguishes `undefined` from `null` (checked:
//! every `=== null`/`=== undefined` in the JS is on a local), so both are `None`. Fields that are
//! sometimes absent in the JS are `Option` even when the JS treats absent as `false`
//! (`returnItems`, `foldedLanes`, ...): an encoded `false` where the JS has no key would not
//! match the fixtures. Read them with `js::Truthy` (`s.return_items.truthy()`).
//!
//! # Identity
//! Values here are plain owned data (`Clone`), not shared references:
//!
//! - **Stages** are copied with `{...s}` at every step that changes them (`plan` builds `lines`,
//!   `feed` builds `st`), and no stage or nested resource map is ever mutated after it is shared.
//!   Where a function compares stages by identity (`===`, `indexOf`, `Set`/`Map` keys), it does so
//!   among its own local list: use indices into that list (`usize`). `Plan.source` and
//!   `UnitLane.chain` hold copies of the input stages; after `plan`, no caller compares them by
//!   identity (only by `.key`).
//! - **Tiles** belong to their `Lay.tiles`. Inside a function, refer to a tile by its index in the
//!   working list and keep occupancy maps as `key -> index`. Mutating "through" a map
//!   (`occupied.get(k).block = ...`) becomes `tiles[i].block = ...`.
//! - **Lays** are values. A JS function that may return its own argument (`packInlets` returns
//!   `lay` when it is already packed; `attachInputVaults`, `consolidateHubPorts`) returns a clone.
//!   Callers that test `o.lay === best.lay` (factoryCore) must track that identity themselves
//!   (e.g. an index into their option list), see `factory.rs`.
//! - **`attempted`** (the `Set` of layout signatures shared by many `layout` calls) is the one
//!   shared mutable value: `Rc<RefCell<IndexSet<String>>>`.
//!
//! # Maps, Sets, objects
//! Every JS object, `Map` or `Set` that is iterated is an `IndexMap`/`IndexSet` (insertion
//! order; our keys are never integer-like, so JS object order is insertion order too).

use std::cell::RefCell;
use std::rc::Rc;

use indexmap::{IndexMap, IndexSet};
use serde::{Deserialize, Serialize};

use crate::fixtures::js_f64;

/// A resource → number object (`inputs`, `raw`, `targets`, `liquidRates`, ...).
pub type Rates = IndexMap<String, f64>;
/// A cell `[x, y]`.
pub type Pt = [i32; 2];

/// A bare `{x, y}` cell object (`Tile.feed`, link endpoints).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub struct Cell {
    pub x: i32,
    pub y: i32,
}

// ---------------------------------------------------------------------------------------------
// Stages and the plan
// ---------------------------------------------------------------------------------------------

/// One machine type (calc.js `factoryStages`), later augmented by `plan` and `feed`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Stage {
    // --- from calc.js (always present) ---
    pub key: String,
    pub block: String,
    pub size: i32,
    pub out: String,
    /// Fractional machines from the calculator; `feed` sets it to the whole count `n`.
    /// `plan` lowers it on a liquid exporter's internal line.
    pub count: f64,
    pub power: bool,
    pub inputs: Rates,
    pub liquid_inputs: Rates,
    pub item_outputs: Rates,
    pub liquid_outputs: Rates,
    /// Liquid → required face direction (0..3).
    pub liquid_dirs: IndexMap<String, i32>,
    pub random: bool,
    pub boost: f64,
    pub craft_seconds: f64,
    pub liquid_capacity: f64,
    pub unit: bool,
    pub naval: Option<bool>,
    pub unit_rate: Option<f64>,
    pub unit_config: Option<String>,
    pub unit_input: Option<String>,
    pub needs_erekir: bool,
    /// Power per generator (generator stages only).
    pub generation: Option<f64>,

    // --- added by plan (on `lines`) ---
    pub serve: Option<Vec<String>>,
    pub cyclic: Option<Vec<String>>,
    pub seed: Option<Vec<String>>,
    pub direct: Option<String>,
    pub return_items: Option<bool>,
    pub guard: Option<bool>,
    pub discard_items: Option<bool>,
    pub sort_output: Option<String>,
    /// `null` on the export line, the liquid on the internal line, absent elsewhere.
    pub internal_liquid: Option<String>,
    pub export_liquid: Option<String>,
    pub export_outputs: Option<Vec<String>>,

    // --- added by feed ---
    pub run: Option<f64>,
    pub n: Option<f64>,
    /// Per-building raw item feed (set on every stage of `st`, including unit tiers).
    pub item_feed: Option<Rates>,
    pub liquid_feed: Option<Rates>,
    /// A unit lane's tiers (on the lane's last tier copy in `fed.stages`).
    pub lane: Option<Vec<Stage>>,
}

/// `{res, chain}`: a unit upgrade lane, `chain` from the first factory to the product's tier.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct UnitLane {
    pub res: String,
    pub chain: Vec<Stage>,
}

/// `Blueprint.plan(...)` result (`{why}` is `Err(why)`).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Plan {
    pub lines: Vec<Stage>,
    /// JS `Map` resource → producing stage (the *input* stage object, not its `lines` copy).
    pub source: IndexMap<String, Stage>,
    /// JS `Set` of partially credited resources.
    pub credits: IndexSet<String>,
    pub targets: Rates,
    pub tail: Vec<String>,
    pub unit_lanes: Vec<UnitLane>,
}

// ---------------------------------------------------------------------------------------------
// feed()
// ---------------------------------------------------------------------------------------------

/// `feed()` options `{ erekir, extra, generators }`.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct FeedOpts {
    pub erekir: bool,
    /// Per-copy demand for outputs the factory uses itself (overdrive fuel).
    pub extra: Rates,
    pub generators: f64,
}

impl Default for FeedOpts {
    fn default() -> Self {
        FeedOpts {
            erekir: false,
            extra: Rates::new(),
            generators: 1.0,
        }
    }
}

/// `fed.products[res]`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct FedProduct {
    pub rate: f64,
    pub at_least: bool,
    /// "item" | "liquid" | "unit".
    pub kind: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub naval: Option<bool>,
}

/// `{res, rate}`: one raw inlet of a distributed (staged) feed.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct RawInlet {
    pub res: String,
    pub rate: f64,
}

/// `fed.distributed[i]`: per-row raw inlets for one split choice, and its peak bus load.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Distributed {
    /// One list per row of `fed.stages`.
    pub inlets: Vec<Vec<RawInlet>>,
    pub load: f64,
}

/// `feed()` output, plus the `boosters`/`generators` factoryCore's `sized` assigns onto it.
///
/// `feed` can also return `{why}`; then `why` is set and the other fields keep their defaults
/// (factoryCore reads `fed.why` and still attaches `boosters`/`generators`).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct Fed {
    pub stages: Vec<Stage>,
    pub raw: Rates,
    pub liquids: Rates,
    pub liquid_rates: Rates,
    pub liquid_output_rates: Rates,
    pub liquid_export_rates: Rates,
    pub liquid_internal_rates: Rates,
    pub liquid_max_producer: Rates,
    #[serde(with = "js_f64")]
    pub load: f64,
    /// `Infinity` when the staged estimate does not apply.
    #[serde(with = "js_f64")]
    pub staged_load: f64,
    /// Raw resource → row of its first use.
    pub raw_at: Rates,
    pub distributed: Vec<Distributed>,
    #[serde(with = "js_f64")]
    pub belt: f64,
    pub unit_fits: bool,
    pub tail: Vec<String>,
    pub products: IndexMap<String, FedProduct>,
    #[serde(with = "js_f64")]
    pub product_belt: f64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub why: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub boosters: Option<f64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub generators: Option<f64>,
}

// ---------------------------------------------------------------------------------------------
// Overdrive, generation, factory options
// ---------------------------------------------------------------------------------------------

/// The overdrive option (calc.js `odInfo()` plus `internal`).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Overdrive {
    pub key: String,
    pub block: String,
    pub name: String,
    pub size: i32,
    pub mult: f64,
    pub effective: f64,
    pub power: f64,
    /// Fuel burned per projector (resource → items/s).
    pub fuel: Rates,
    pub range: f64,
    pub planets: Vec<String>,
    pub icon: String,
    pub phase: Option<bool>,
    /// Fuels made inside, by burn rate (resource → items/s per projector, or the scaled totals
    /// after factoryCore's `fuelOd`).
    pub internal: Option<Rates>,
}

/// Block → power draw, standing in for the JS `generation.draw` closure
/// (`block => B[block]?.power ?? 0`). The fixtures record the closure as `$fn`; the harness fills
/// this from `calc/data.json` (see `fixtures::block_power`).
pub type BlockPower = IndexMap<String, f64>;

/// `generation: { target, net, draw }`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Generation {
    pub target: f64,
    pub net: bool,
    #[serde(skip)]
    pub draw: BlockPower,
}

impl Generation {
    /// `generation.draw(block)`.
    pub fn draw(&self, block: &str) -> f64 {
        self.draw.get(block).copied().unwrap_or(0.0)
    }
}

/// `factory(plan, {...})` / `factoryCore(plan, {...})` options.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct FactoryOpts {
    pub erekir: bool,
    pub overdrive: Option<Overdrive>,
    pub no_excess: bool,
    pub generation: Option<Generation>,
    pub game_version: Option<String>,
    pub combine: bool,
    /// `factory` only.
    pub input_vault: bool,
    pub wasm_seed: f64,
}

/// `hubAnnealPack(fed, {...})` options.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct HubOpts {
    pub erekir: bool,
    pub overdrive: Option<Overdrive>,
    pub no_excess: bool,
    pub combine: bool,
}

/// `tileCopies(lay, copies, {...})` options.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct TileCopiesOpts {
    pub balanced_eight: bool,
    pub vertical_clearance: i32,
    pub pitches: Vec<i32>,
    /// No belt a player brings to one copy may touch another copy.
    #[serde(skip)]
    pub clear_ports: bool,
}

impl Default for TileCopiesOpts {
    fn default() -> Self {
        TileCopiesOpts {
            balanced_eight: false,
            vertical_clearance: 0,
            pitches: vec![0, 1, 2, 3, 5, 7],
            clear_ports: false,
        }
    }
}

// ---------------------------------------------------------------------------------------------
// directPorts and layout arguments
// ---------------------------------------------------------------------------------------------

/// A port spec `[x, y, dir]` relative to the machine.
pub type PortSpec = [i32; 3];

/// `directPorts(...)` result: feeds straight into one machine type (the layout's `dedicated`).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Dedicated {
    /// Parallel rows only: `count * (size + 1) - 1`.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub width: Option<f64>,
    pub count: f64,
    pub pitch: i32,
    pub inputs: Vec<(String, PortSpec)>,
    pub output: Option<(String, PortSpec)>,
}

/// The options object of `layout(order, {...})`.
///
/// Callers spread the fed object into it (`{ ...fed, erekir, dedicated, ... }`), so it carries
/// every `Fed` field; the ones layout destructures (`raw`, `liquids`, `products`, `tail`, `load`)
/// are read from `fed`. Layout's defaults (`raw = {}`, `load = 0`, ...) equal `Fed::default()`.
#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct LayoutArgs {
    #[serde(flatten)]
    pub fed: Fed,
    /// Factory search can optimize relay placement. Standalone layout
    /// callers retain the original deterministic node and path ordering.
    pub optimize_grid: bool,
    pub phase: bool,
    pub erekir: bool,
    /// Raw resource → first bus row (`fed.rawAt` for staged inlets).
    pub inlet_rows: Rates,
    pub dedicated: Option<Dedicated>,
    /// `fed.distributed[i].inlets`: explicit raw inlets per row.
    pub inlets_by_row: Option<Vec<Vec<RawInlet>>>,
    pub overdrive: Option<Overdrive>,
    pub lanes: bool,
    pub lane_pitch: i32,
    pub credits: Option<IndexSet<String>>,
    pub pack: i32,
    #[serde(with = "js_f64")]
    pub bus_max: f64,
    /// Shared across calls: layout returns `Ok(None)` when its signature was already tried.
    pub attempted: Option<Rc<RefCell<IndexSet<String>>>>,
    /// `compact: squeeze` in the JS destructuring.
    pub compact: bool,
    pub flush: i32,
    pub flush_mode: i32,
    pub flush_phase: bool,
    pub fuel_near: bool,
    pub banked_lanes: bool,
    pub allow_shared_fuel: bool,
    pub isolated_items: i32,
    pub unit_shelf: i32,
    pub split_raw: bool,
    #[serde(skip)]
    pub paired_rows: bool,
    pub fold: i32,
    pub fold_order: i32,
    pub inset_routes: bool,
    pub bay_first: bool,
    pub split_banks: bool,
    pub compact_across: bool,
    pub unit_turn: i32,
    pub prefer_bridge: bool,
    /// Keep a free column between folded panels.
    #[serde(skip)]
    pub panel_gap: bool,
}

impl Default for LayoutArgs {
    fn default() -> Self {
        LayoutArgs {
            fed: Fed::default(),
            optimize_grid: false,
            phase: false,
            erekir: false,
            inlet_rows: Rates::new(),
            dedicated: None,
            inlets_by_row: None,
            overdrive: None,
            lanes: false,
            lane_pitch: 2,
            credits: None,
            pack: 0,
            bus_max: f64::INFINITY,
            attempted: None,
            compact: false,
            flush: 0,
            flush_mode: 0,
            flush_phase: false,
            fuel_near: false,
            banked_lanes: false,
            allow_shared_fuel: false,
            isolated_items: 0,
            unit_shelf: 0,
            split_raw: false,
            paired_rows: false,
            fold: 0,
            fold_order: 0,
            inset_routes: false,
            bay_first: false,
            split_banks: false,
            compact_across: false,
            unit_turn: 0,
            prefer_bridge: false,
            panel_gap: false,
        }
    }
}

impl LayoutArgs {
    /// `{ ...fed }` with layout's defaults for everything else.
    pub fn from_fed(fed: &Fed) -> Self {
        LayoutArgs {
            fed: fed.clone(),
            ..Default::default()
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Tiles
// ---------------------------------------------------------------------------------------------

/// `tile.config`: at most one of these is meaningful per block (encode checks item, unit, point,
/// links in that order), but the JS merges with spreads (`{ ...t.config, point }`), so all four
/// are kept.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Config {
    /// Bridge link offset.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub point: Option<Pt>,
    /// Power node laser offsets. Mutated in place (`config.links.push`); the JS copies the array
    /// whenever it clones a node, so owning it per tile is faithful.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub links: Option<Vec<Pt>>,
    /// Sorter/router/unloader item.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub item: Option<String>,
    /// Unit factory plan.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub unit: Option<String>,
}

/// One placed block. `x, y` is the origin tile (centre, rounded down for even sizes):
/// the footprint is `x - lo(size) ..= x - lo(size) + size - 1`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Tile {
    pub block: String,
    pub x: i32,
    pub y: i32,
    pub rot: i32,
    pub size: i32,
    pub config: Option<Config>,
    /// Packing bookkeeping (packInlets/tileCopies).
    #[serde(skip_serializing_if = "Option::is_none")]
    pub id: Option<i32>,
    /// Which copy a tiled tile came from.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub copy: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub res: Option<String>,
    /// The Erekir root beam node's feed cell.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub feed: Option<Cell>,
    /// `_itemTag`: an ordinary enumerable property, so a plain spread keeps it.
    #[serde(rename = "_itemTag", skip_serializing_if = "Option::is_none")]
    pub item_tag: Option<String>,
    /// The hidden belt rate the JS keeps in the `bridgeRate` WeakMap (fixture key `$rate`).
    /// `tag_rate` raises it; `clone_tile` keeps it; `spread` drops it.
    #[serde(rename = "$rate", skip_serializing_if = "Option::is_none")]
    pub rate: Option<f64>,
}

impl Tile {
    /// `{ block, x, y, rot, size, config: null }`.
    pub fn new(block: impl Into<String>, x: i32, y: i32, rot: i32, size: i32) -> Self {
        Tile {
            block: block.into(),
            x,
            y,
            rot,
            size,
            ..Default::default()
        }
    }

    /// `cloneTile(t, patch)`: a copy that keeps the hidden belt rate. Apply the patch to the result.
    pub fn clone_tile(&self) -> Tile {
        self.clone()
    }

    /// `{ ...t }`: a copy WITHOUT the hidden belt rate (the WeakMap is keyed by object).
    pub fn spread(&self) -> Tile {
        Tile {
            rate: None,
            ..self.clone()
        }
    }

    /// `bridgeRate.get(t)`.
    pub fn bridge_rate(&self) -> Option<f64> {
        self.rate
    }

    /// `t.config?.point`.
    pub fn point(&self) -> Option<Pt> {
        self.config.as_ref().and_then(|c| c.point)
    }

    /// `t.config?.links`.
    pub fn links(&self) -> Option<&Vec<Pt>> {
        self.config.as_ref().and_then(|c| c.links.as_ref())
    }

    /// `t.config?.item`.
    pub fn item(&self) -> Option<&str> {
        self.config.as_ref().and_then(|c| c.item.as_deref())
    }
}

// ---------------------------------------------------------------------------------------------
// Ports
// ---------------------------------------------------------------------------------------------

/// An item or liquid inlet `{at, rate, from, block}`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Port {
    pub at: Pt,
    pub rate: f64,
    /// Side the supply comes from ("east", "north", "west", "south").
    pub from: String,
    pub block: String,
}

/// `ports.products[res]`, also each of its `outlets` (an outlet has no `outlets`).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct ProductPort {
    pub at: Pt,
    pub mark: Pt,
    pub side: String,
    pub kind: String,
    pub rate: f64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub at_least: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub naval: Option<bool>,
    /// "conveyor" when the outlet is a plain belt.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub medium: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub outlets: Option<Vec<ProductPort>>,
    /// Internal overdrive fuel: what reaches OUT after the projectors.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub surplus: Option<f64>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub spare: Option<bool>,
}

impl ProductPort {
    /// `p.outlets ?? [p]`.
    pub fn outlets_or_self(&self) -> Vec<&ProductPort> {
        match &self.outlets {
            Some(os) => os.iter().collect(),
            None => vec![self],
        }
    }
}

/// `ports.byproducts[i]`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct Byproduct {
    pub at: Pt,
    pub resources: Vec<String>,
    pub liquid: bool,
}

/// `ports.seeds[i]`: a loop's starting charge.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Seed {
    pub at: Pt,
    pub craft_at: Pt,
    pub res: String,
    pub amount: f64,
    pub liquid: bool,
}

/// `ports.overdrive`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct OverdrivePorts {
    pub at: Vec<Pt>,
    pub feeds: Vec<Vec<Pt>>,
    pub targets: Vec<Pt>,
    pub mult: f64,
    pub range: f64,
    /// Fuels made inside (a JS `Set` spread to an array).
    #[serde(skip_serializing_if = "Option::is_none")]
    pub internal: Option<Vec<String>>,
}

/// `ports.inputVaults[i]` (attachInputVaults).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct InputVault {
    pub at: Pt,
    pub items: Rates,
}

/// `lay.ports`.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Ports {
    #[serde(default)]
    pub items: IndexMap<String, Vec<Port>>,
    #[serde(default)]
    pub liquids: IndexMap<String, Vec<Port>>,
    #[serde(default)]
    pub products: IndexMap<String, ProductPort>,
    pub excess: Option<Pt>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub excess_side: Option<String>,
    /// Tiled copies: one EXCESS per copy.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub excesses: Option<Vec<Pt>>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub excess_sides: Option<Vec<String>>,
    pub node: Option<Pt>,
    #[serde(default)]
    pub powered: Vec<Pt>,
    #[serde(default)]
    pub byproducts: Vec<Byproduct>,
    #[serde(default)]
    pub seeds: Vec<Seed>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub overdrive: Option<OverdrivePorts>,
    /// "erekir" on Erekir layouts.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub planet: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub power_feed: Option<Pt>,
    /// Generator power budget (`{gross, draw, net}`), scaled by tileCopies.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub generation: Option<Rates>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub input_vaults: Option<Vec<InputVault>>,
}

impl Ports {
    /// `ports.planet === 'erekir'`.
    pub fn erekir(&self) -> bool {
        self.planet.as_deref() == Some("erekir")
    }

    /// `ports.excesses ?? (ports.excess ? [ports.excess] : [])`.
    pub fn excess_list(&self) -> Vec<Pt> {
        match &self.excesses {
            Some(e) => e.clone(),
            None => self.excess.into_iter().collect(),
        }
    }
}

// ---------------------------------------------------------------------------------------------
// The layout result
// ---------------------------------------------------------------------------------------------

/// `lay.rows[i]`: one machine row as built (`{block, out, n, inputs}`).
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
pub struct LayRow {
    pub block: String,
    pub out: String,
    pub n: f64,
    pub inputs: Vec<String>,
}

/// A layout (`lay`): what layout/packInlets/tileCopies/hub packers return and encode writes.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Lay {
    pub tiles: Vec<Tile>,
    pub width: i32,
    pub height: i32,
    pub ports: Ports,
    /// Whether the layout needs phase conveyors (and so power for them).
    pub phase: bool,
    /// A merged port whose bank cannot hand its items on to the collector.
    #[serde(skip)]
    pub stuck_merge: bool,
    /// Hand-made layout whose relays the shrinker would misread.
    #[serde(skip)]
    pub fixed: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub rows: Option<Vec<LayRow>>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub banked_lanes: Option<bool>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub folded_lanes: Option<bool>,
    // --- tileCopies ---
    #[serde(skip_serializing_if = "Option::is_none")]
    pub cols: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub stacks: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub gap: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub balanced_eight: Option<bool>,
    // --- hub packers ---
    #[serde(skip_serializing_if = "Option::is_none")]
    pub area: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub phase_count: Option<i32>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub port_count: Option<i32>,
    /// The layout as it was before the last shrinking pass. Copies are joined from this one: a
    /// shrunk layout is only sound on its own, not with another copy against its edges, so it is
    /// used only if this one can't join, and then with every port clear of the other copies.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub tile_from: Option<Box<Lay>>,
}

/// `{lay, copies}`: a tiled alternative (`tileFallback` / `horizonTile()` results).
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct TiledLay {
    pub lay: Lay,
    pub copies: f64,
}
