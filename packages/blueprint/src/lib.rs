//! Faithful Rust port of gen/blueprint.js, the calculator's factory-schematic generator.
//! See tests/port/PORT.md for the porting rules and `types.rs` for the shared data model.

// `!(a <= b)` is how the JS treats NaN (true when either side is NaN); keep it verbatim.
#![allow(clippy::neg_cmp_op_on_partial_ord)]
// Ported closures take the JS function's parameter list.
#![allow(clippy::too_many_arguments)]

pub mod consts;
mod contacts;
pub mod encode;
pub mod factory;
pub mod fixtures;
pub mod hub_anneal;
mod hub_flow;
pub mod hub_ports;
pub mod js;
pub mod layout;
pub mod links;
pub mod minimize_phases;
pub mod pack_inlets;
pub mod plan;
pub mod registry;
pub mod shared;
pub mod shrink;
pub mod tile_copies;
pub mod types;
pub mod unit_modules;
pub mod unit_tree;
pub mod wasm;

pub use factory::{factory, factory_core, FactoryOut, FactoryResult};
pub use layout::layout;
pub use pack_inlets::{inlets_packed, pack_inlets};
pub use plan::{direct_ports, feed, plan};
pub use tile_copies::tile_copies;
pub use types::*;
