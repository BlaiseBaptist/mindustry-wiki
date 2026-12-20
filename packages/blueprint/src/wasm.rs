//! The browser API: what gen/calc.js uses of `window.Blueprint` (`plan`, `factory`, `tileCopies`,
//! `encode`, `links`, the constants, plus `feed` and `layout` from the JS `api`), exported from
//! the WASM build with the raw memory + JSON convention nn_packer uses (no wasm-bindgen).
//!
//! # ABI
//! - `bp_alloc(len) -> ptr` / `bp_dealloc(ptr, len)`: buffers for inputs.
//! - `bp_call(name_ptr, name_len, in_ptr, in_len) -> i32`: run the operation `name` on the UTF-8
//!   JSON input. Returns 1 on success, 0 when the JS would have thrown; either way the output
//!   (the result, or the error message) is at `bp_out_ptr()`, `bp_out_len()` bytes, valid until
//!   the next call.
//!
//! The names start with `bp_` because the linked nn_packer crate already exports `alloc`,
//! `dealloc`, `last_out_ptr` and `last_out_len` from the same module.
//!
//! # Operations
//! Input and output are JSON unless noted. JS `Map`s and `Set`s cross as objects and arrays.
//!
//! | name | input | output |
//! |---|---|---|
//! | `plan` | `{stages, targets, primary: {res: key}, credits: [res]}` | plan or `{why}` (`source` is an object, `credits` an array) |
//! | `feed` | `{plan, copies, opts}` | fed |
//! | `layout` | `{order, args}` | lay or `null`; throws |
//! | `factory` | `{plan, opts}`; `opts.generation.draw` is a `{block: power}` table instead of a function | result or `{why}`; throws |
//! | `callHandle` | `{handle}` | `{lay, copies}` or `null`; throws |
//! | `releaseHandle` | `{handle}` | `null` |
//! | `tileCopies` | `{lay, copies, opts}` | lay or `null` |
//! | `encode` | `{lay, meta: {name, description}, ids}` | raw `.msch` bytes (not JSON; zlib via flate2) |
//! | `encodeRaw` | same | the uncompressed body (for a JS-side `deflate`) |
//! | `links` | `{lay, powered: [block]}` | `[[kind, from, to]]`, ends are tiles or `{x, y}` cells |
//! | `constants` | anything | `{BUS_MAX, BUS_MAX_PHASE, DUCT_MAX, PIPE_MAX, PIPE_MAX_EXTERNAL, SCHEM_MAX}` |
//!
//! `factory`'s `tileFallback` and `horizonTile` closures come back as `{"$handle": n}`:
//! `callHandle` runs one; `releaseHandle` frees it (a closure stays callable until released).
//! A ready `tileFallback` object comes back as plain `{lay, copies}`.

use std::cell::RefCell;
use std::collections::HashMap;
use std::io::Write;

use indexmap::{IndexMap, IndexSet};
use serde::de::DeserializeOwned;
use serde::Deserialize;
use serde_json::{json, Value};

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, DUCT_MAX, PIPE_MAX, PIPE_MAX_EXTERNAL, SCHEM_MAX};
use crate::encode::{encode, encode_raw, Meta};
use crate::factory::{eval_horizon_tile, eval_tile_fallback, factory, DeferredTileFallback, HorizonTile, TileFallback};
use crate::links::{links, LinkEnd};
use crate::types::{BlockPower, FactoryOpts, FeedOpts, Lay, LayoutArgs, Plan, Rates, Stage, TileCopiesOpts};

/// A factory closure kept for `callHandle`.
enum Handle {
    TileFallback(Box<DeferredTileFallback>),
    Horizon(HorizonTile),
}

thread_local! {
    static HANDLES: RefCell<HashMap<u32, Handle>> = RefCell::new(HashMap::new());
    static NEXT_HANDLE: RefCell<u32> = const { RefCell::new(1) };
    static OUT: RefCell<Vec<u8>> = const { RefCell::new(Vec::new()) };
}

fn keep(h: Handle) -> Value {
    let id = NEXT_HANDLE.with(|n| {
        let mut n = n.borrow_mut();
        let id = *n;
        *n += 1;
        id
    });
    HANDLES.with(|hs| hs.borrow_mut().insert(id, h));
    json!({ "$handle": id })
}

fn field<T: DeserializeOwned>(v: &Value, key: &str) -> Result<T, String> {
    serde_json::from_value(v.get(key).cloned().unwrap_or(Value::Null)).map_err(|e| format!("{key}: {e}"))
}

fn to_json<T: serde::Serialize>(v: &T) -> Result<Vec<u8>, String> {
    serde_json::to_vec(v).map_err(|e| e.to_string())
}

#[derive(Deserialize)]
struct EncodeIn {
    lay: Lay,
    meta: MetaIn,
    #[serde(default)]
    ids: IndexMap<String, i32>,
}

#[derive(Deserialize)]
struct MetaIn {
    #[serde(default)]
    name: String,
    #[serde(default)]
    description: String,
}

fn zlib(body: &[u8]) -> Vec<u8> {
    let mut z = flate2::write::ZlibEncoder::new(Vec::new(), flate2::Compression::default());
    z.write_all(body).expect("in-memory write");
    z.finish().expect("in-memory write")
}

/// Run one API operation. `Err` is what the JS would throw (or a malformed input).
pub fn call(name: &str, input: &[u8]) -> Result<Vec<u8>, String> {
    let v: Value = if input.is_empty() {
        Value::Null
    } else {
        serde_json::from_slice(input).map_err(|e| format!("bad JSON input: {e}"))?
    };
    match name {
        "plan" => {
            let stages: Vec<Stage> = field(&v, "stages")?;
            let targets: Rates = field(&v, "targets")?;
            let primary: IndexMap<String, String> = field(&v, "primary")?;
            let credits: Option<IndexSet<String>> = field(&v, "credits")?;
            match crate::plan::plan(&stages, &targets, &primary, &credits.unwrap_or_default()) {
                Ok(p) => to_json(&p),
                Err(why) => to_json(&json!({ "why": why })),
            }
        }
        "feed" => {
            let plan: Plan = field(&v, "plan")?;
            let copies: f64 = field(&v, "copies")?;
            let opts: Option<FeedOpts> = field(&v, "opts")?;
            to_json(&crate::plan::feed(&plan, copies, &opts.unwrap_or_default()))
        }
        "layout" => {
            let order: Vec<Stage> = field(&v, "order")?;
            let args: Option<LayoutArgs> = field(&v, "args")?;
            to_json(&crate::layout::layout(&order, &args.unwrap_or_default())?)
        }
        "factory" => {
            let plan: Plan = field(&v, "plan")?;
            let opts_v = v.get("opts").cloned().unwrap_or(Value::Null);
            let mut opts: FactoryOpts = if opts_v.is_null() {
                FactoryOpts::default()
            } else {
                serde_json::from_value(opts_v.clone()).map_err(|e| format!("opts: {e}"))?
            };
            // `generation.draw` crosses as a table (`Generation.draw` is not deserialized).
            if let Some(g) = &mut opts.generation {
                g.draw = field::<Option<BlockPower>>(&opts_v["generation"], "draw")?.unwrap_or_default();
            }
            match factory(&plan, &opts)? {
                Err(why) => to_json(&json!({ "why": why })),
                Ok(mut out) => {
                    let tile_fallback = out.tile_fallback.take();
                    let horizon = out.horizon_tile.take();
                    let mut res = serde_json::to_value(&out).map_err(|e| e.to_string())?;
                    match tile_fallback {
                        Some(TileFallback::Deferred(d)) => res["tileFallback"] = keep(Handle::TileFallback(d)),
                        Some(TileFallback::Ready(t)) => {
                            res["tileFallback"] = serde_json::to_value(&t).map_err(|e| e.to_string())?
                        }
                        None => {}
                    }
                    if let Some(h) = horizon {
                        res["horizonTile"] = keep(Handle::Horizon(h));
                    }
                    to_json(&res)
                }
            }
        }
        "callHandle" => {
            let id: u32 = field(&v, "handle")?;
            let out = HANDLES.with(|hs| {
                let hs = hs.borrow();
                match hs.get(&id) {
                    None => Err(format!("unknown or released handle {id}")),
                    Some(Handle::TileFallback(d)) => Ok(eval_tile_fallback(d)),
                    Some(Handle::Horizon(h)) => eval_horizon_tile(h),
                }
            })?;
            to_json(&out)
        }
        "releaseHandle" => {
            let id: u32 = field(&v, "handle")?;
            HANDLES.with(|hs| hs.borrow_mut().remove(&id));
            to_json(&Value::Null)
        }
        "tileCopies" => {
            let lay: Lay = field(&v, "lay")?;
            let copies: f64 = field(&v, "copies")?;
            let opts: Option<TileCopiesOpts> = field(&v, "opts")?;
            to_json(&crate::tile_copies::tile_copies(
                &lay,
                copies,
                &opts.unwrap_or_default(),
            ))
        }
        "encode" | "encodeRaw" => {
            let e: EncodeIn = serde_json::from_value(v).map_err(|e| e.to_string())?;
            let meta = Meta {
                name: e.meta.name,
                description: e.meta.description,
            };
            Ok(if name == "encode" {
                encode(&e.lay, &meta, &e.ids, zlib)
            } else {
                encode_raw(&e.lay, &meta, &e.ids)
            })
        }
        "links" => {
            let lay: Lay = field(&v, "lay")?;
            let powered: IndexSet<String> = field::<Option<IndexSet<String>>>(&v, "powered")?.unwrap_or_default();
            let end = |e: &LinkEnd| match e {
                LinkEnd::Tile(i) => serde_json::to_value(&lay.tiles[*i]).unwrap_or(Value::Null),
                LinkEnd::Cell(c) => json!({ "x": c.x, "y": c.y }),
            };
            let out: Vec<Value> = links(&lay, |b| powered.contains(b))
                .iter()
                .map(|l| json!([l.kind, end(&l.from), end(&l.to)]))
                .collect();
            to_json(&out)
        }
        "constants" => to_json(&json!({
            "BUS_MAX": BUS_MAX,
            "BUS_MAX_PHASE": BUS_MAX_PHASE,
            "DUCT_MAX": DUCT_MAX,
            "PIPE_MAX": PIPE_MAX,
            "PIPE_MAX_EXTERNAL": PIPE_MAX_EXTERNAL,
            "SCHEM_MAX": SCHEM_MAX,
        })),
        other => Err(format!("unknown operation {other}")),
    }
}

// --- raw exports -------------------------------------------------------------------------------

/// A buffer of `len` bytes for an input (null for 0).
#[no_mangle]
pub extern "C" fn bp_alloc(len: usize) -> *mut u8 {
    if len == 0 {
        return std::ptr::null_mut();
    }
    let mut buf = Vec::<u8>::with_capacity(len);
    let ptr = buf.as_mut_ptr();
    std::mem::forget(buf);
    ptr
}

/// Free a buffer from [`bp_alloc`].
///
/// # Safety
/// `ptr` and `len` must come from one `bp_alloc(len)` call and not be freed twice.
#[no_mangle]
pub unsafe extern "C" fn bp_dealloc(ptr: *mut u8, len: usize) {
    if !ptr.is_null() && len != 0 {
        drop(Vec::from_raw_parts(ptr, 0, len));
    }
}

/// Run operation `name` on the JSON input; 1 on success, 0 on error (see the module docs).
///
/// # Safety
/// Each pointer must address that many readable bytes (or be null with length 0).
#[no_mangle]
pub unsafe extern "C" fn bp_call(name_ptr: *const u8, name_len: usize, in_ptr: *const u8, in_len: usize) -> i32 {
    let bytes = |p: *const u8, n: usize| {
        if n == 0 {
            &[][..]
        } else {
            std::slice::from_raw_parts(p, n)
        }
    };
    let name = String::from_utf8_lossy(bytes(name_ptr, name_len)).into_owned();
    let input = bytes(in_ptr, in_len);
    let result =
        std::panic::catch_unwind(|| call(&name, input)).unwrap_or_else(|_| Err(format!("blueprint: {name} panicked")));
    let (ok, out) = match result {
        Ok(out) => (1, out),
        Err(e) => (0, e.into_bytes()),
    };
    OUT.with(|o| *o.borrow_mut() = out);
    ok
}

/// The last output's address.
#[no_mangle]
pub extern "C" fn bp_out_ptr() -> *const u8 {
    OUT.with(|o| o.borrow().as_ptr())
}

/// The last output's length.
#[no_mangle]
pub extern "C" fn bp_out_len() -> usize {
    OUT.with(|o| o.borrow().len())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn constants_and_errors() {
        let c: Value = serde_json::from_slice(&call("constants", b"").unwrap()).unwrap();
        assert_eq!(c["SCHEM_MAX"], 64);
        assert_eq!(c["BUS_MAX_PHASE"], 30.0);
        assert!(call("nope", b"{}").is_err());
        assert!(call("callHandle", br#"{"handle": 99}"#).is_err());
    }

    #[test]
    fn plan_why_and_encode() {
        let p: Value =
            serde_json::from_slice(&call("plan", br#"{"stages":[],"targets":{},"primary":{},"credits":[]}"#).unwrap())
                .unwrap();
        assert!(p.is_object());
        let lay = r#"{"lay":{"tiles":[],"width":1,"height":1,"ports":{"excess":null,"node":null},"phase":false},
            "meta":{"name":"N","description":""},"ids":{}}"#;
        let msch = call("encode", lay.as_bytes()).unwrap();
        assert_eq!(&msch[..5], b"msch\x01");
        let raw = call("encodeRaw", lay.as_bytes()).unwrap();
        let mut d = flate2::read::ZlibDecoder::new(&msch[5..]);
        let mut back = Vec::new();
        std::io::Read::read_to_end(&mut d, &mut back).unwrap();
        assert_eq!(back, raw);
    }
}
