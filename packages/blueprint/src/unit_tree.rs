//! `unitTreePack(fed)` and its helper `wireUnitBanks` (gen/blueprint.js ~7132–7797).
//!
//! `wireUnitBanks({ chain, fed, tiles, put, occ, cell, items, powered, starters, banks, raws })`
//! takes unitTreePack's local state and its `put` closure; define it here with whatever state
//! struct suits the port (it is not called from anywhere else).

use serde_json::Value;

use crate::fixtures::{arg, encode, undefined};
use crate::registry::Outcome;
use crate::types::{Fed, Lay};

/// `unitTreePack(fed)`: a combined payload tree for one unit lane. `None` is `undefined`.
pub fn unit_tree_pack(fed: &Fed) -> Option<Lay> {
    let _ = fed;
    todo!("port unitTreePack (gen/blueprint.js ~7132-7654)")
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_unit_tree_pack(args: &[Value]) -> Result<Outcome, String> {
    let fed: Fed = arg(args, 0)?;
    let out = unit_tree_pack(&fed);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
