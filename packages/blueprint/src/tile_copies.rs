//! `tileCopies(lay, copies, {...})`: one combined schematic of several copies
//! (gen/blueprint.js ~4195–4410).

use serde_json::Value;

use crate::fixtures::{arg, arg_or_default, encode, undefined};
use crate::registry::Outcome;
use crate::types::{Lay, TileCopiesOpts};

/// `tileCopies(lay, copies, { balancedEight, verticalClearance, pitches })`. Treats a copy's
/// rectangle as the repeat pitch; offers a combined schematic only if port clearances, transport
/// and a single grid survive the seam. Ends with `packInlets` + `minimizePhases(result, BUS_MAX)`.
/// `None` is `undefined`.
pub fn tile_copies(lay: &Lay, copies: f64, opts: &TileCopiesOpts) -> Option<Lay> {
    let _ = (lay, copies, opts);
    todo!("port tileCopies (gen/blueprint.js ~4197-4410)")
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_tile_copies(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    let copies: f64 = arg(args, 1)?;
    let opts: TileCopiesOpts = arg_or_default(args, 2)?;
    let out = tile_copies(&lay, copies, &opts);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
