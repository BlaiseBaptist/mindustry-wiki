//! Shared hub helpers (gen/blueprint.js ~4440–4925): orthogonal bridge routing, power
//! attachment, shifting, full-phase I/O consolidation, input vaults, and the nn_packer bridge
//! (called natively here instead of through WASM).

use indexmap::{IndexMap, IndexSet};
use serde_json::Value;

use crate::consts::SCHEM_MAX;
use crate::fixtures::{arg, arg_or_default, arg_truthy, encode, undefined};
use crate::js;
use crate::registry::Outcome;
use crate::types::{Fed, Lay, Ports, Pt, Tile};

/// `{x0, y0, x1, y1}` inclusive cell bounds.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Bounds {
    pub x0: i32,
    pub y0: i32,
    pub x1: i32,
    pub y1: i32,
}

/// `routeOrthogonalBridge(occ, reserved, start, goal, maxD, bounds, safeCell = null, maxHops = 5,
/// forbidFirstDirs = null, forbidLastDirs = null)`: BFS over straight bridge hops; the path of
/// cells from `start` to `goal`, or `None` (`null`). `occ` maps cell keys (`js::key`) to tile
/// indices; only membership matters.
pub fn route_orthogonal_bridge(
    occ: &IndexMap<String, usize>,
    reserved: &IndexSet<String>,
    start: Pt,
    goal: Pt,
    max_d: i32,
    bounds: &Bounds,
    safe_cell: Option<&dyn Fn(i32, i32) -> bool>,
    max_hops: i32,
    forbid_first_dirs: Option<&[Pt]>,
    forbid_last_dirs: Option<&[Pt]>,
) -> Option<Vec<Pt>> {
    let _ = (
        occ,
        reserved,
        start,
        goal,
        max_d,
        bounds,
        safe_cell,
        max_hops,
        forbid_first_dirs,
        forbid_last_dirs,
    );
    todo!("port routeOrthogonalBridge (gen/blueprint.js ~4460-4491)")
}

/// `attachPowerTiles(tiles, occ, extraTiles, bounds, reserved = new Set(), ports = null)`: link
/// every phase conveyor among `extra_tiles` (indices into `tiles`) to a power node, adding nodes
/// (to `tiles` and `occ`) as needed; may set `ports.node`. Mutates node `config.links` in place.
pub fn attach_power_tiles(
    tiles: &mut Vec<Tile>,
    occ: &mut IndexMap<String, usize>,
    extra_tiles: &[usize],
    bounds: &Bounds,
    reserved: &IndexSet<String>,
    ports: Option<&mut Ports>,
) -> bool {
    let _ = (tiles, occ, extra_tiles, bounds, reserved, ports);
    todo!("port attachPowerTiles (gen/blueprint.js ~4492-4527)")
}

/// `shiftLayoutAndPorts(lay, dx, dy)`: move every tile and port in place.
/// JS quirk: seeds' `craftAt` is not moved.
pub fn shift_layout_and_ports(lay: &mut Lay, dx: i32, dy: i32) {
    if dx == 0 && dy == 0 {
        return;
    }
    let sh = |p: Pt| -> Pt { [p[0] + dx, p[1] + dy] };
    for t in &mut lay.tiles {
        t.x += dx;
        t.y += dy;
    }
    let p = &mut lay.ports;
    for ps in p.items.values_mut().chain(p.liquids.values_mut()) {
        for q in ps {
            q.at = sh(q.at);
        }
    }
    for pr in p.products.values_mut() {
        pr.at = sh(pr.at);
        pr.mark = sh(pr.mark);
        if let Some(os) = &mut pr.outlets {
            for o in os {
                o.at = sh(o.at);
                o.mark = sh(o.mark);
            }
        }
    }
    for bp in &mut p.byproducts {
        bp.at = sh(bp.at);
    }
    for sd in &mut p.seeds {
        sd.at = sh(sd.at);
    }
    for iv in p.input_vaults.iter_mut().flatten() {
        iv.at = sh(iv.at);
    }
    p.excess = p.excess.map(sh);
    if let Some(e) = &mut p.excesses {
        *e = e.iter().map(|&q| sh(q)).collect();
    }
    p.node = p.node.map(sh);
    p.power_feed = p.power_feed.map(sh);
    p.powered = p.powered.iter().map(|&q| sh(q)).collect();
    if let Some(od) = &mut p.overdrive {
        od.at = od.at.iter().map(|&q| sh(q)).collect();
        od.targets = od.targets.iter().map(|&q| sh(q)).collect();
        od.feeds = od.feeds.iter().map(|fs| fs.iter().map(|&q| sh(q)).collect()).collect();
    }
}

/// `consolidateHubPorts(cand)`: merge partial inlets/outlets of a hub candidate into full-phase
/// ports. May mutate `cand`; returns either `cand` itself (cloned here) or a new layout.
pub fn consolidate_hub_ports(cand: &mut Lay) -> Lay {
    let _ = cand;
    todo!("port consolidateHubPorts (gen/blueprint.js ~4553-4765)")
}

/// `attachInputVaults(lay)`: wrap raw inlets in vault + unloader inputs. Returns `lay` itself
/// (cloned) when there is nothing to do, `None` (`null`) when no placement fits.
pub fn attach_input_vaults(lay: &Lay) -> Option<Lay> {
    let _ = lay;
    todo!("port attachInputVaults (gen/blueprint.js ~4766-4899)")
}

/// `runNnPacker(fed, noExcess = false, seed = 0)`: the nn_packer floorplan, then
/// `consolidateHubPorts`. The JS calls the WASM build; this calls the crate natively.
///
/// Native floats can differ from the WASM build where nn_packer calls `exp`/`tanh`/`powf`/
/// `hypot` (platform libm vs Rust's wasm libm); compare with the `runNnPacker` fixtures.
pub fn run_nn_packer(fed: &Fed, no_excess: bool, seed: f64) -> Option<Lay> {
    let stages: Vec<Value> = fed
        .stages
        .iter()
        .map(|s| {
            serde_json::json!({
                "block": s.block, "size": s.size, "count": s.count, "run": s.run.unwrap_or(s.count),
                "inputs": s.inputs, "itemOutputs": s.item_outputs,
                "liquidInputs": s.liquid_inputs, "liquidOutputs": s.liquid_outputs,
                // `power: s.power !== false`
                "power": s.power,
            })
        })
        .collect();
    let payload =
        serde_json::json!({ "stages": stages, "raw": fed.raw, "products": fed.products, "noExcess": no_excess });
    let lo = js::to_uint32(seed) as u64;
    let hi = js::to_uint32((seed / 4294967296.0).floor()) as u64;
    let out = nn_packer::pack_factory_json(&payload.to_string(), (hi << 32) | lo).ok()?;
    let res: Value = serde_json::from_str(&out).ok()?;
    let tiles = res.get("tiles").and_then(Value::as_array).map_or(0, Vec::len);
    let (w, h) = (
        res["width"].as_f64().unwrap_or(f64::NAN),
        res["height"].as_f64().unwrap_or(f64::NAN),
    );
    // `Math.max(w, h) > SCHEM_MAX` is false for NaN.
    if tiles == 0 || js::max2(w, h) > SCHEM_MAX as f64 {
        return None;
    }
    // JS: any exception inside the try (including a malformed result) returns null.
    let mut lay: Lay = serde_json::from_value(res).ok()?;
    Some(consolidate_hub_ports(&mut lay))
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_consolidate_hub_ports(args: &[Value]) -> Result<Outcome, String> {
    let mut cand: Lay = arg(args, 0)?;
    let out = consolidate_hub_ports(&mut cand);
    Ok(Outcome::value(encode(&out)).with_after(0, None, encode(&cand)))
}

pub fn check_attach_input_vaults(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    let out = attach_input_vaults(&lay);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}

pub fn check_run_nn_packer(args: &[Value]) -> Result<Outcome, String> {
    let fed: Fed = arg(args, 0)?;
    let no_excess = arg_truthy(args, 1);
    let seed: Option<f64> = arg_or_default(args, 2)?;
    let out = run_nn_packer(&fed, no_excess, seed.unwrap_or(0.0));
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
