//! `fullInlet`, `inletsPacked` and `packInlets` (gen/blueprint.js ~3515–4195).

use serde_json::Value;

use crate::consts::{BUS_MAX_PHASE, DUCT_MAX};
use crate::fixtures::{arg, arg_or_default, arg_truthy, encode, undefined};
use crate::registry::Outcome;
use crate::types::{Lay, Port, Rates};

/// `fullInlet(p, capacity)`: a phase conveyor (or duct) inlet running at exactly its capacity.
pub fn full_inlet(p: &Port, capacity: f64) -> bool {
    (p.rate - capacity).abs() <= 1e-9
}

/// `inletsPacked(lay)`: every item group fits its inlets, with at most one partial inlet.
/// A phase conveyor can bring 30 items/s to an inlet, even when the factory fans that out over
/// several slower belts; never sum the labels unless the schematic also routes them.
pub fn inlets_packed(lay: &Lay) -> bool {
    let capacity = if lay.ports.erekir() { DUCT_MAX } else { BUS_MAX_PHASE };
    lay.ports.items.values().all(|ps| {
        ps.iter().all(|p| p.rate <= capacity + 1e-9) && ps.iter().filter(|p| !full_inlet(p, capacity)).count() <= 1
    })
}

/// `packInlets(lay, backpressure = false, raw = {})`: merge partial raw inlets through
/// splitters so each resource has full-capacity inlets plus at most one partial one.
/// Returns `lay` itself (a clone here) when it is already packed; `None` is `undefined`.
pub fn pack_inlets(lay: &Lay, backpressure: bool, raw: &Rates) -> Option<Lay> {
    if inlets_packed(lay) {
        return Some(lay.clone());
    }
    let _ = (backpressure, raw);
    todo!("port packInlets (gen/blueprint.js ~3525-4195)")
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_inlets_packed(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    Ok(Outcome::value(Value::Bool(inlets_packed(&lay))))
}

pub fn check_pack_inlets(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    let backpressure = arg_truthy(args, 1);
    let raw: Rates = arg_or_default(args, 2)?;
    let out = pack_inlets(&lay, backpressure, &raw);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
