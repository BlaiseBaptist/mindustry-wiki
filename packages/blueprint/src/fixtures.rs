//! Recorded JS calls (tests/port/capture.mjs) and the comparison rules of tests/port/PORT.md.
//!
//! Pipeline: each `.jsonl.gz` line is parsed, then [`normalize`]d into plain JSON that serde can
//! decode into `types.rs`:
//!
//! - `{"$id":N,"$v":body}` / `{"$ref":N}` → the body, copied (sharing is structural here; see
//!   `types.rs` on identity). Ids span all arguments of one call, so `layout`'s `args.stages` is
//!   a copy of `order`.
//! - `{"$map":[[k,v],..]}` → an object (all recorded Map keys are strings).
//! - `{"$set":[..]}` → an array.
//! - `{"$u":1}` (undefined) → `null`.
//! - `{"$n":"Infinity"}` stays: decode such fields with `#[serde(with = "js_f64")]`.
//! - `{"$fn":1}` stays: [`compare`] ignores it.
//! - `"$rate"` on a tile stays: it is `Tile.rate`.

use std::collections::HashMap;
use std::io::{BufRead, BufReader, Write};
use std::path::PathBuf;
use std::sync::OnceLock;

use serde::de::DeserializeOwned;
use serde::Serialize;
use serde_json::{Map, Value};

use crate::registry::adapter;
use crate::types::BlockPower;

/// `$PORT_FIXTURES`, default `~/.cache/mindustry-port-fixtures`.
pub fn fixtures_dir() -> PathBuf {
    if let Ok(d) = std::env::var("PORT_FIXTURES") {
        return PathBuf::from(d);
    }
    let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
    PathBuf::from(home).join(".cache/mindustry-port-fixtures")
}

/// One recorded call, normalized.
#[derive(Clone, Debug)]
pub struct Row {
    /// Fixture file stem (the calculator case).
    pub case: String,
    pub fn_name: String,
    /// Nesting depth of the call among recorded functions.
    pub depth: u64,
    /// The call's ordinal for this function within the case (1-based).
    pub n: u64,
    /// Arguments before the call.
    pub input: Vec<Value>,
    /// The same arguments after the call.
    pub after: Vec<Value>,
    /// Return value (`null` for undefined), unless the call threw.
    pub output: Option<Value>,
    /// Thrown message.
    pub error: Option<String>,
}

/// All rows for `fn_name` (in case-file order, then call order), optionally only cases whose
/// name contains `case_filter`.
pub fn load_rows(fn_name: &str, case_filter: Option<&str>) -> Result<Vec<Row>, String> {
    let dir = fixtures_dir();
    let mut files: Vec<PathBuf> = std::fs::read_dir(&dir)
        .map_err(|e| format!("cannot read fixtures in {}: {e}", dir.display()))?
        .filter_map(|e| e.ok().map(|e| e.path()))
        .filter(|p| p.to_string_lossy().ends_with(".jsonl.gz"))
        .collect();
    files.sort();
    let needle = format!("{{\"fn\":\"{fn_name}\",");
    let mut rows = Vec::new();
    for path in files {
        let case = path
            .file_name()
            .unwrap()
            .to_string_lossy()
            .trim_end_matches(".jsonl.gz")
            .to_string();
        if case_filter.is_some_and(|f| !case.contains(f)) {
            continue;
        }
        let file = std::fs::File::open(&path).map_err(|e| format!("{}: {e}", path.display()))?;
        let reader = BufReader::new(flate2::read::GzDecoder::new(file));
        for line in reader.lines() {
            let line = line.map_err(|e| format!("{}: {e}", path.display()))?;
            if !line.starts_with(&needle) {
                continue;
            }
            let raw: Value = serde_json::from_str(&line).map_err(|e| format!("{}: {e}", path.display()))?;
            rows.push(parse_row(&case, &raw)?);
        }
    }
    Ok(rows)
}

fn parse_row(case: &str, raw: &Value) -> Result<Row, String> {
    let list = |v: &Value| -> Result<Vec<Value>, String> {
        match normalize(v) {
            Value::Array(a) => Ok(a),
            other => Err(format!("{case}: argument list is not an array: {other}")),
        }
    };
    Ok(Row {
        case: case.to_string(),
        fn_name: raw["fn"].as_str().unwrap_or_default().to_string(),
        depth: raw["depth"].as_u64().unwrap_or(0),
        n: raw["n"].as_u64().unwrap_or(0),
        input: list(&raw["input"])?,
        after: list(&raw["after"])?,
        output: raw.get("output").map(normalize),
        error: raw.get("error").and_then(|e| e.as_str()).map(String::from),
    })
}

/// Resolve the capture encoding into plain JSON (see the module docs).
pub fn normalize(v: &Value) -> Value {
    let mut ids = HashMap::new();
    norm(v, &mut ids)
}

fn norm(v: &Value, ids: &mut HashMap<u64, Value>) -> Value {
    match v {
        Value::Array(a) => Value::Array(a.iter().map(|x| norm(x, ids)).collect()),
        Value::Object(o) => {
            if let (Some(id), Some(body)) = (o.get("$id").and_then(Value::as_u64), o.get("$v")) {
                let out = norm(body, ids);
                ids.insert(id, out.clone());
                return out;
            }
            if let Some(id) = o.get("$ref").and_then(Value::as_u64) {
                // A reference to an enclosing object (a cycle) cannot be inlined.
                return ids
                    .get(&id)
                    .cloned()
                    .unwrap_or_else(|| serde_json::json!({ "$cycle": id }));
            }
            if o.contains_key("$u") && o.len() == 1 {
                return Value::Null;
            }
            if let Some(Value::Array(pairs)) = o.get("$map") {
                let mut m = Map::new();
                for p in pairs {
                    let k = norm(&p[0], ids);
                    let k = match k {
                        Value::String(s) => s,
                        other => other.to_string(),
                    };
                    let v = norm(&p[1], ids);
                    m.insert(k, v);
                }
                return Value::Object(m);
            }
            if let Some(Value::Array(items)) = o.get("$set") {
                return Value::Array(items.iter().map(|x| norm(x, ids)).collect());
            }
            Value::Object(o.iter().map(|(k, x)| (k.clone(), norm(x, ids))).collect())
        }
        _ => v.clone(),
    }
}

/// One difference: JSON path, expected and actual (compact JSON, truncated).
#[derive(Clone, Debug)]
pub struct Diff {
    pub path: String,
    pub expected: String,
    pub actual: String,
}

fn short(v: Option<&Value>) -> String {
    let s = match v {
        None => "<missing>".to_string(),
        Some(v) => v.to_string(),
    };
    if s.len() > 160 {
        format!(
            "{}…",
            &s[..s
                .char_indices()
                .take_while(|(i, _)| *i < 160)
                .last()
                .map_or(0, |(i, c)| i + c.len_utf8())]
        )
    } else {
        s
    }
}

/// Floats equal within 1e-9 (absolute or relative).
pub fn close(a: f64, b: f64) -> bool {
    a == b || (a - b).abs() <= 1e-9 || (a - b).abs() <= 1e-9 * a.abs().max(b.abs())
}

fn nullish(v: Option<&Value>) -> bool {
    matches!(v, None | Some(Value::Null))
}

fn is_fn(v: Option<&Value>) -> bool {
    matches!(v, Some(Value::Object(o)) if o.len() == 1 && o.contains_key("$fn"))
}

/// Compare per PORT.md: floats within 1e-9; object key order ignored; missing ≡ undefined ≡ null;
/// arrays ordered; `$fn` values ignored. Collects at most `limit` diffs.
pub fn compare(expected: &Value, actual: &Value, root: &str, limit: usize) -> Vec<Diff> {
    let mut out = Vec::new();
    cmp(Some(expected), Some(actual), root, &mut out, limit, false);
    out
}

/// Like [`compare`], but extra keys in `actual` holding empty values (`null`, `[]`, `{}`, `0`,
/// `false`, `""`) are fine: for round-tripping JS objects that omit what our types default.
pub fn compare_lenient(expected: &Value, actual: &Value, root: &str, limit: usize) -> Vec<Diff> {
    let mut out = Vec::new();
    cmp(Some(expected), Some(actual), root, &mut out, limit, true);
    out
}

fn empty(v: Option<&Value>) -> bool {
    match v {
        None | Some(Value::Null) => true,
        Some(Value::Bool(b)) => !b,
        Some(Value::Number(n)) => n.as_f64() == Some(0.0),
        Some(Value::String(s)) => s.is_empty(),
        Some(Value::Array(a)) => a.is_empty(),
        Some(Value::Object(o)) => o.is_empty(),
    }
}

fn cmp(e: Option<&Value>, a: Option<&Value>, path: &str, out: &mut Vec<Diff>, limit: usize, lenient: bool) {
    if out.len() >= limit || is_fn(e) {
        return;
    }
    if nullish(e) && (nullish(a) || lenient && empty(a)) {
        return;
    }
    let mut push = || {
        out.push(Diff {
            path: path.to_string(),
            expected: short(e),
            actual: short(a),
        })
    };
    match (e, a) {
        (Some(Value::Number(x)), Some(Value::Number(y))) => {
            if !close(x.as_f64().unwrap(), y.as_f64().unwrap()) {
                push();
            }
        }
        (Some(Value::Array(x)), Some(Value::Array(y))) => {
            if x.len() != y.len() {
                out.push(Diff {
                    path: format!("{path}.length"),
                    expected: x.len().to_string(),
                    actual: y.len().to_string(),
                });
            }
            for (i, (p, q)) in x.iter().zip(y).enumerate() {
                cmp(Some(p), Some(q), &format!("{path}[{i}]"), out, limit, lenient);
            }
        }
        (Some(Value::Object(x)), Some(Value::Object(y))) => {
            for (k, v) in x {
                cmp(Some(v), y.get(k), &format!("{path}.{k}"), out, limit, lenient);
            }
            for (k, v) in y {
                if !x.contains_key(k) {
                    cmp(None, Some(v), &format!("{path}.{k}"), out, limit, lenient);
                }
            }
        }
        (Some(x), Some(y)) if x == y => {}
        _ => push(),
    }
}

/// Decode a normalized JSON value into a Rust type.
pub fn decode<T: DeserializeOwned>(v: &Value) -> Result<T, String> {
    serde_json::from_value(v.clone()).map_err(|e| format!("{e} (decoding {})", std::any::type_name::<T>()))
}

/// Decode argument `i` (missing ⇒ `null`, i.e. the JS default parameter).
pub fn arg<T: DeserializeOwned>(args: &[Value], i: usize) -> Result<T, String> {
    decode(args.get(i).unwrap_or(&Value::Null)).map_err(|e| format!("argument {i}: {e}"))
}

/// Decode argument `i`, or `T::default()` when it is missing or `undefined` (a JS default
/// parameter such as `credits = new Set()` or `{ erekir = false, ... } = {}`).
pub fn arg_or_default<T: DeserializeOwned + Default>(args: &[Value], i: usize) -> Result<T, String> {
    match args.get(i) {
        None | Some(Value::Null) => Ok(T::default()),
        Some(v) => decode(v).map_err(|e| format!("argument {i}: {e}")),
    }
}

/// JS truthiness of argument `i` (`undefined`, `null`, `false`, `0`, `NaN` and `""` are false).
/// For flags the JS computes with `&&`/`||` on numbers, e.g. factoryCore's
/// `jamFree = noExcess && hasBus` where `hasBus` can be `plan.tail.length`.
pub fn arg_truthy(args: &[Value], i: usize) -> bool {
    match args.get(i) {
        None | Some(Value::Null) => false,
        Some(Value::Bool(b)) => *b,
        Some(Value::Number(n)) => n.as_f64().is_some_and(|x| x != 0.0 && !x.is_nan()),
        Some(Value::String(s)) => !s.is_empty(),
        Some(_) => true,
    }
}

/// Encode a Rust value the way the fixtures print the JS value.
pub fn encode<T: Serialize + ?Sized>(v: &T) -> Value {
    serde_json::to_value(v).expect("encode")
}

/// The JS `undefined` (and `null`): both compare as missing.
pub fn undefined() -> Value {
    Value::Null
}

/// `B[block].power` from the calculator data (`$SITE/calc/data.json`, default
/// `build/site`, as tests/port/capture.mjs). Empty if the file is missing.
pub fn block_power() -> &'static BlockPower {
    static POWER: OnceLock<BlockPower> = OnceLock::new();
    POWER.get_or_init(|| {
        let site = std::env::var("SITE").unwrap_or_else(|_| format!("{}/../../build/site", env!("CARGO_MANIFEST_DIR")));
        let Ok(text) = std::fs::read_to_string(format!("{site}/calc/data.json")) else {
            eprintln!("warning: {site}/calc/data.json not found; generation.draw is 0 for every block");
            return BlockPower::new();
        };
        let data: Value = serde_json::from_str(&text).unwrap_or(Value::Null);
        let mut out = BlockPower::new();
        if let Some(blocks) = data["blocks"].as_object() {
            for (k, b) in blocks {
                out.insert(k.clone(), b["power"].as_f64().unwrap_or(0.0));
            }
        }
        out
    })
}

/// The result of checking one function against its recorded calls.
pub struct Report {
    pub total: usize,
    /// Failing rows with their diffs (a panic or decode failure is a one-entry diff).
    pub failed: Vec<(Row, Vec<Diff>)>,
    /// Rows whose port panicked.
    pub panics: usize,
}

/// Recorded calls whose Rust result was changed on purpose since the capture: one
/// `{fn, case, n, was, output}` per line, `was` hashing the JS result it replaces.
fn changes_path() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/ported-changes.jsonl.gz")
}

fn load_changes() -> Result<Vec<Value>, String> {
    let path = changes_path();
    let file = match std::fs::File::open(&path) {
        Ok(f) => f,
        Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(Vec::new()),
        Err(e) => return Err(format!("{}: {e}", path.display())),
    };
    BufReader::new(flate2::read::GzDecoder::new(file))
        .lines()
        .map(|line| {
            let line = line.map_err(|e| format!("{}: {e}", path.display()))?;
            serde_json::from_str(&line).map_err(|e| format!("{}: {e}", path.display()))
        })
        .collect()
}

/// FNV-1a, stable across toolchains.
fn digest(v: &Value) -> String {
    let hash = v.to_string().bytes().fold(0xcbf29ce484222325u64, |h, b| {
        (h ^ u64::from(b)).wrapping_mul(0x100000001b3)
    });
    format!("{hash:016x}")
}

/// Replace the expected output of every row with a change recorded against that same JS result.
fn apply_changes(fn_name: &str, rows: &mut [Row]) -> Result<(), String> {
    let changes: HashMap<(String, u64), Value> = load_changes()?
        .into_iter()
        .filter(|c| c["fn"] == fn_name)
        .map(|c| {
            (
                (
                    c["case"].as_str().unwrap_or_default().to_string(),
                    c["n"].as_u64().unwrap_or(0),
                ),
                c,
            )
        })
        .collect();
    for row in rows {
        let Some(change) = changes.get(&(row.case.clone(), row.n)) else {
            continue;
        };
        if row.output.as_ref().is_some_and(|o| change["was"] == digest(o)) {
            row.output = Some(change["output"].clone());
        }
    }
    Ok(())
}

/// Rewrite `fn_name`'s changes from what the port returns now; returns how many there are.
/// Differences in mutated arguments or thrown errors are not accepted this way.
pub fn accept(fn_name: &str) -> Result<usize, String> {
    let run = adapter(fn_name).ok_or_else(|| format!("no adapter registered for `{fn_name}` (src/registry.rs)"))?;
    let mut changes = load_changes()?;
    changes.retain(|c| c["fn"] != fn_name);
    let mut count = 0;
    for row in load_rows(fn_name, None)? {
        let (Some(was), Ok(outcome)) = (&row.output, run(&row.input)) else {
            continue;
        };
        let Ok(got) = outcome.result else { continue };
        if !compare(was, &got, "output", 1).is_empty() {
            count += 1;
            changes.push(serde_json::json!({
                "fn": fn_name, "case": row.case, "n": row.n, "was": digest(was), "output": got,
            }));
        }
    }
    // Equal outputs side by side compress far better.
    changes.sort_by_cached_key(|c| {
        (
            c["output"].to_string(),
            c["fn"].to_string(),
            c["case"].to_string(),
            c["n"].as_u64(),
        )
    });
    let path = changes_path();
    let write = || -> std::io::Result<()> {
        let file = std::fs::File::create(&path)?;
        let mut out = flate2::write::GzEncoder::new(file, flate2::Compression::best());
        for c in &changes {
            writeln!(out, "{c}")?;
        }
        out.finish()?;
        Ok(())
    };
    write().map_err(|e| format!("{}: {e}", path.display()))?;
    Ok(count)
}

/// Run the registered adapter for `fn_name` on every recorded call and compare per PORT.md:
/// the return value with `output` (or the thrown message with `error`), and the arguments the
/// adapter reports as mutated with `after`.
pub fn check(fn_name: &str, case_filter: Option<&str>) -> Result<Report, String> {
    use std::panic::{catch_unwind, AssertUnwindSafe};
    let run = adapter(fn_name).ok_or_else(|| format!("no adapter registered for `{fn_name}` (src/registry.rs)"))?;
    let mut rows = load_rows(fn_name, case_filter)?;
    apply_changes(fn_name, &mut rows)?;
    // Report panics per row rather than aborting the whole comparison.
    let hook = std::panic::take_hook();
    std::panic::set_hook(Box::new(|_| {}));
    let mut failed = Vec::new();
    let mut panics = 0;
    let total = rows.len();
    for row in rows {
        let diffs = match catch_unwind(AssertUnwindSafe(|| run(&row.input))) {
            Err(p) => {
                panics += 1;
                let msg = p
                    .downcast_ref::<String>()
                    .cloned()
                    .or_else(|| p.downcast_ref::<&str>().map(|s| s.to_string()))
                    .unwrap_or_default();
                vec![Diff {
                    path: "panic".into(),
                    expected: "no panic".into(),
                    actual: msg,
                }]
            }
            Ok(Err(e)) => vec![Diff {
                path: "decode".into(),
                expected: "decodable input".into(),
                actual: e,
            }],
            Ok(Ok(outcome)) => {
                let mut d = match (&row.error, &row.output, &outcome.result) {
                    (Some(want), _, Err(got)) if want == got => vec![],
                    (Some(want), _, got) => {
                        vec![Diff {
                            path: "error".into(),
                            expected: want.clone(),
                            actual: format!("{got:?}"),
                        }]
                    }
                    (None, Some(want), Ok(got)) => compare(want, got, "output", 20),
                    (None, _, got) => vec![Diff {
                        path: "output".into(),
                        expected: short(row.output.as_ref()),
                        actual: format!("{got:?}"),
                    }],
                };
                for a in &outcome.after {
                    let recorded = row.after.get(a.arg).unwrap_or(&Value::Null);
                    let (recorded, path) = match a.key {
                        Some(k) => (recorded.get(k).unwrap_or(&Value::Null), format!("after[{}].{k}", a.arg)),
                        None => (recorded, format!("after[{}]", a.arg)),
                    };
                    d.extend(compare(recorded, &a.value, &path, 20));
                }
                d
            }
        };
        if !diffs.is_empty() {
            failed.push((row, diffs));
        }
    }
    std::panic::set_hook(hook);
    Ok(Report { total, failed, panics })
}

/// Serde helpers for numbers that may be non-finite (`Infinity` prints as `{"$n":"Infinity"}`).
pub mod js_f64 {
    use serde::de::Error;
    use serde::{Deserialize, Deserializer, Serialize, Serializer};

    #[derive(Serialize, Deserialize)]
    #[serde(untagged)]
    enum Repr {
        Num(f64),
        NonFinite {
            #[serde(rename = "$n")]
            n: String,
        },
    }

    pub fn serialize<S: Serializer>(x: &f64, s: S) -> Result<S::Ok, S::Error> {
        if x.is_finite() {
            s.serialize_f64(*x)
        } else {
            let n = if x.is_nan() {
                "NaN"
            } else if *x > 0.0 {
                "Infinity"
            } else {
                "-Infinity"
            };
            Repr::NonFinite { n: n.into() }.serialize(s)
        }
    }

    pub fn deserialize<'de, D: Deserializer<'de>>(d: D) -> Result<f64, D::Error> {
        match Repr::deserialize(d)? {
            Repr::Num(x) => Ok(x),
            Repr::NonFinite { n } => match n.as_str() {
                "Infinity" => Ok(f64::INFINITY),
                "-Infinity" => Ok(f64::NEG_INFINITY),
                "NaN" => Ok(f64::NAN),
                other => Err(D::Error::custom(format!("bad $n {other}"))),
            },
        }
    }
}

/// [`js_f64`] for `Option<f64>`.
pub mod opt_js_f64 {
    use serde::{Deserialize, Deserializer, Serializer};

    #[derive(Deserialize)]
    struct W(#[serde(with = "super::js_f64")] f64);

    pub fn serialize<S: Serializer>(x: &Option<f64>, s: S) -> Result<S::Ok, S::Error> {
        match x {
            Some(x) => super::js_f64::serialize(x, s),
            None => s.serialize_none(),
        }
    }

    pub fn deserialize<'de, D: Deserializer<'de>>(d: D) -> Result<Option<f64>, D::Error> {
        Ok(Option::<W>::deserialize(d)?.map(|w| w.0))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn normalizes_capture_encoding() {
        let v = json!([{"$id": 1, "$v": [{"a": {"$u": 1}}]}, {"$ref": 1}, {"$map": [["k", {"$set": ["x"]}]]}]);
        assert_eq!(normalize(&v), json!([[{"a": null}], [{"a": null}], {"k": ["x"]}]));
    }

    #[test]
    fn compares_per_port_rules() {
        let e = json!({"a": 1.0, "b": null, "c": [1, 2], "f": {"$fn": 1}});
        assert!(compare(&e, &json!({"c": [1, 2.0000000001], "a": 1}), "x", 10).is_empty());
        let d = compare(&e, &json!({"a": 2, "c": [1]}), "x", 10);
        assert_eq!(d.len(), 2);
        assert_eq!(d[0].path, "x.a");
        assert_eq!(d[1].path, "x.c.length");
    }
}
