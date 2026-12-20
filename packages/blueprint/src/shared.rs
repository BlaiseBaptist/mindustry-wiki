//! The small helpers gen/blueprint.js shares across modules (its lines ~27–40 and ~376–403).

use indexmap::IndexMap;

use crate::consts::{BELT_MAX, PIPE_MAX_EXTERNAL};
use crate::js::{self, Truthy};
use crate::types::{Stage, Tile};

/// `needs(s)`: item inputs then liquid inputs, in key order.
pub fn needs(s: &Stage) -> Vec<String> {
    s.inputs.keys().chain(s.liquid_inputs.keys()).cloned().collect()
}

/// `rate(s, k)` = `s.inputs[k] ?? s.liquidInputs[k]` (`None` is `undefined`).
pub fn rate(s: &Stage, k: &str) -> Option<f64> {
    s.inputs.get(k).or_else(|| s.liquid_inputs.get(k)).copied()
}

/// `output(s, k)` = `s.itemOutputs[k] ?? s.liquidOutputs[k]`.
pub fn output(s: &Stage, k: &str) -> Option<f64> {
    s.item_outputs.get(k).or_else(|| s.liquid_outputs.get(k)).copied()
}

/// `payloadTicks(s)`: payloads move at 0.7 world units/tick across half a block.
pub fn payload_ticks(s: &Stage) -> f64 {
    (4.0 * s.size as f64 / 0.7).ceil()
}

/// `externalPipes(s, k)`: separate external pipes a machine needs for one liquid.
pub fn external_pipes(s: &Stage, k: &str) -> f64 {
    let feed = s.liquid_feed.as_ref().and_then(|f| f.get(k)).copied().unwrap_or(0.0);
    let unit = if s.unit {
        s.liquid_inputs.get(k).copied().unwrap_or(0.0)
    } else {
        0.0
    };
    js::max2(1.0, ((js::max2(feed, unit) - 1e-9) / PIPE_MAX_EXTERNAL).ceil())
}

/// `unitCapacity(s)`: units/s one payload lane tier can pass.
/// (`60 / null` is Infinity in JS, as `60 / 0.0` is here.)
pub fn unit_capacity(s: &Stage) -> f64 {
    let unit_rate = s.unit_rate.unwrap_or(0.0);
    60.0 / (60.0 / unit_rate + payload_ticks(s) * if s.unit_input.truthy() { 2.0 } else { 1.0 } + 1.0)
}

/// `append(o, k, value)` for objects and Maps: push onto the list at `k`, creating it.
/// Returns the new length, like `Array.prototype.push`.
pub fn append<K: std::hash::Hash + Eq, V>(o: &mut IndexMap<K, Vec<V>>, k: K, value: V) -> usize {
    let list = o.entry(k).or_default();
    list.push(value);
    list.len()
}

/// `tagRate(t, r)`: keep the largest belt rate seen for this tile (`r == null` does nothing).
pub fn tag_rate(t: &mut Tile, r: Option<f64>) {
    if let Some(r) = r {
        t.rate = Some(js::max2(t.rate.unwrap_or(0.0), r));
    }
}

/// `beltFor(speed)`.
pub fn belt_for(speed: f64) -> &'static str {
    if speed <= BELT_MAX {
        "conveyor"
    } else {
        "titanium-conveyor"
    }
}

/// `Object.keys(o)` as owned strings (handy when the loop body mutates `o`).
pub fn keys<V>(o: &IndexMap<String, V>) -> Vec<String> {
    o.keys().cloned().collect()
}
