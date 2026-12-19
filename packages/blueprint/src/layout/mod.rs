//! `layout(order, {...})`: the main bus/row layout (gen/blueprint.js ~439–3513).
//!
//! The JS function is ~3,000 lines of nested closures; split it into submodules of this
//! directory as convenient, keeping `layout` the entry point.

use serde_json::Value;

use crate::fixtures::{arg, encode, undefined};
use crate::registry::Outcome;
use crate::types::{Lay, LayoutArgs, Stage};

/// `layout(order, args)`.
///
/// - `Err(message)`: the JS `throw new Error(message)` (callers match message prefixes).
/// - `Ok(None)`: the JS returns `undefined` when `args.attempted` already holds this layout's
///   signature (it adds new signatures to that shared set).
/// - `Ok(Some(lay))`: the layout. It may recurse once with `preferBridge: true` and return that.
pub fn layout(order: &[Stage], args: &LayoutArgs) -> Result<Option<Lay>, String> {
    let _ = (order, args);
    todo!("port layout (gen/blueprint.js ~439-3513)")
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
