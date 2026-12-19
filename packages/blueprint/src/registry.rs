//! port-check's function registry: JS function name → adapter.
//!
//! An adapter (`check_<name>` next to the function in its module) decodes a recorded argument
//! list into `types.rs` values, calls the Rust port and encodes what the JS would have returned.
//! Every recorded function already has its line below; a module agent only fills in function
//! bodies. To check another function, add ONE line in alphabetical order (so parallel branches
//! merge cleanly) and record it in tests/port/capture.mjs `WRAP`.

use serde_json::Value;

/// What a call produced.
pub struct Outcome {
    /// The return value (encoded like the fixtures; `null` for undefined), or the thrown message.
    pub result: Result<Value, String>,
    /// Arguments as they are after the call, for functions that mutate them.
    pub after: Vec<After>,
}

/// An argument after the call, compared with the row's `after[arg]` (or `after[arg][key]`).
pub struct After {
    pub arg: usize,
    /// Compare only this key of the argument (e.g. `layout`'s shared `attempted` set).
    pub key: Option<&'static str>,
    pub value: Value,
}

impl Outcome {
    /// A plain return value.
    pub fn value(v: Value) -> Self {
        Outcome {
            result: Ok(v),
            after: vec![],
        }
    }
    /// A thrown `Error(message)`.
    pub fn thrown(msg: String) -> Self {
        Outcome {
            result: Err(msg),
            after: vec![],
        }
    }
    pub fn with_after(mut self, arg: usize, key: Option<&'static str>, value: Value) -> Self {
        self.after.push(After { arg, key, value });
        self
    }
}

/// Decodes the recorded arguments, runs the port; `Err` means the arguments did not decode.
pub type Adapter = fn(&[Value]) -> Result<Outcome, String>;

/// The adapter for a JS function name.
pub fn adapter(name: &str) -> Option<Adapter> {
    Some(match name {
        "attachInputVaults" => crate::hub_ports::check_attach_input_vaults,
        "consolidateHubPorts" => crate::hub_ports::check_consolidate_hub_ports,
        "directPorts" => crate::plan::check_direct_ports,
        "factory" => crate::factory::check_factory,
        "factoryCore" => crate::factory::check_factory_core,
        "feed" => crate::plan::check_feed,
        "hubAnnealPack" => crate::hub_anneal::check_hub_anneal_pack,
        "inletsPacked" => crate::pack_inlets::check_inlets_packed,
        "layout" => crate::layout::check_layout,
        "minimizePhases" => crate::minimize_phases::check_minimize_phases,
        "packInlets" => crate::pack_inlets::check_pack_inlets,
        "plan" => crate::plan::check_plan,
        "runNnPacker" => crate::hub_ports::check_run_nn_packer,
        "tileCopies" => crate::tile_copies::check_tile_copies,
        "unitTreePack" => crate::unit_tree::check_unit_tree_pack,
        _ => return None,
    })
}
