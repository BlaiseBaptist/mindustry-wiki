//! `hubAnnealPack(fed, {...})`: neural-guided simulated-annealing hub packer for Serpulo crafter
//! factories (gen/blueprint.js ~5304–7130). Randomness: `js::Mulberry32` (bit-exact); the
//! network weights are `consts::NN_FLOORPLAN`; use `js::tanh`/`js::exp`/`js::pow`.

use serde_json::Value;

use crate::fixtures::{arg, arg_or_default, encode, undefined};
use crate::registry::Outcome;
use crate::types::{Fed, HubOpts, Lay};

/// `hubAnnealPack(fed, { erekir, overdrive, noExcess, combine })`. `None` is `null`/`undefined`.
pub fn hub_anneal_pack(fed: &Fed, opts: &HubOpts) -> Option<Lay> {
    let _ = (fed, opts);
    todo!("port hubAnnealPack (gen/blueprint.js ~5313-7130)")
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_hub_anneal_pack(args: &[Value]) -> Result<Outcome, String> {
    let fed: Fed = arg(args, 0)?;
    let opts: HubOpts = arg_or_default(args, 1)?;
    let out = hub_anneal_pack(&fed, &opts);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
