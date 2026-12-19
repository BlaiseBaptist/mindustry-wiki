//! `minimizePhases(lay, maxPortRate)`: downgrade phase conveyors that a bridge chain can carry
//! (gen/blueprint.js ~4925–5302).

use serde_json::Value;

use crate::fixtures::{arg, arg_or_default, encode};
use crate::registry::Outcome;
use crate::types::Lay;

/// `minimizePhases(lay, maxPortRate = BUS_MAX)`: mutates `lay` in place (tiles, ports, `phase`).
/// The JS also returns `lay`; callers here just keep using their `&mut Lay`.
pub fn minimize_phases(lay: &mut Lay, max_port_rate: f64) {
    let _ = (lay, max_port_rate);
    todo!("port minimizePhases (gen/blueprint.js ~4927-5302)")
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_minimize_phases(args: &[Value]) -> Result<Outcome, String> {
    let mut lay: Lay = arg(args, 0)?;
    let max: Option<f64> = arg_or_default(args, 1)?;
    minimize_phases(&mut lay, max.unwrap_or(crate::consts::BUS_MAX));
    let v = encode(&lay);
    Ok(Outcome::value(v.clone()).with_after(0, None, v))
}
