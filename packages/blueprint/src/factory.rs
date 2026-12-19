//! `factory` and `factoryCore` (gen/blueprint.js ~7799–8588): choose copies and the best layout.

use std::rc::Rc;

use serde::ser::{SerializeMap, Serializer};
use serde::Serialize;
use serde_json::Value;

use crate::fixtures::{arg, arg_or_default, block_power, encode};
use crate::registry::Outcome;
use crate::types::{FactoryOpts, Fed, Lay, LayoutArgs, Plan, TiledLay};

/// `factory`/`factoryCore` result: `Err(why)` is the JS `{ why }`.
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
}

impl FactoryOut {
    /// `{ fed, lay, phase: lay.phase, copies }`.
    pub fn new(fed: Fed, lay: Lay, copies: f64) -> Self {
        let phase = lay.phase;
        FactoryOut {
            fed,
            lay,
            phase,
            copies,
            args: None,
            folded_fast: None,
            tile_fallback: None,
            horizon_tile: None,
        }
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

/// The state the `tileFallback` closure in tryLayout (~line 8508) closes over: the layout
/// options of that copy count, which of them was the winner (`o.lay === bestLay`; `None` if the
/// winner came from `packed()` and matches no option), and the copy count.
///
/// Gotcha: in the JS the closure runs after `factory` has applied `minimizePhases` to the
/// winning layout, and option layouts can share tile objects with it. Mirror any such sharing
/// deliberately if the fixtures (or calc.js behavior) show it matters.
#[derive(Clone, Debug)]
pub struct DeferredTileFallback {
    pub options: Vec<FactoryOut>,
    pub best: Option<usize>,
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

/// `factory(plan, { erekir, overdrive, noExcess, generation, gameVersion, combine, inputVault,
/// wasmSeed })`: factoryCore plus minimizePhases / input vaults on the result.
pub fn factory(plan: &Plan, opts: &FactoryOpts) -> FactoryResult {
    let _ = (plan, opts);
    todo!("port factory (gen/blueprint.js ~7799-7834)")
}

/// `factoryCore(plan, {...})`.
pub fn factory_core(plan: &Plan, opts: &FactoryOpts) -> FactoryResult {
    let _ = (plan, opts);
    todo!("port factoryCore (gen/blueprint.js ~7836-8588)")
}

/// Call a deferred `tileFallback()`.
pub fn eval_tile_fallback(d: &DeferredTileFallback) -> Option<TiledLay> {
    let _ = d;
    todo!("port the tileFallback closure (gen/blueprint.js ~8508-8524)")
}

/// Call `horizonTile()`.
pub fn eval_horizon_tile(h: &HorizonTile) -> Option<TiledLay> {
    let _ = h;
    todo!("port horizonTile (gen/blueprint.js ~8463-8488) and factory's wrapper")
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

fn encode_result(r: FactoryResult) -> Value {
    match r {
        Ok(out) => encode(&out),
        Err(why) => serde_json::json!({ "why": why }),
    }
}

pub fn check_factory(args: &[Value]) -> Result<Outcome, String> {
    let (plan, opts) = decode_args(args)?;
    Ok(Outcome::value(encode_result(factory(&plan, &opts))))
}

pub fn check_factory_core(args: &[Value]) -> Result<Outcome, String> {
    let (plan, opts) = decode_args(args)?;
    Ok(Outcome::value(encode_result(factory_core(&plan, &opts))))
}
