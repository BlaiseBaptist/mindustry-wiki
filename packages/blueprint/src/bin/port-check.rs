//! Check a Rust port against the recorded JS calls.
//!
//!   port-check <fn> [--case <substr>] [--show N]   run the port on every recorded call
//!   port-check --accept <fn>                       expect the port's current results from now on
//!   port-check --roundtrip <fn|all> [--case ..]    decode + re-encode recorded values through types.rs
//!
//! Exits non-zero if any call fails.

use std::process::ExitCode;

use blueprint::fixtures::{accept, check, compare_lenient, load_rows, Diff};
use serde_json::Value;

const USAGE: &str = "usage: port-check <fn> [--case <substr>] [--show N]\n       port-check --accept <fn>\n       port-check --roundtrip <fn|all> [--case <substr>] [--show N]";

fn main() -> ExitCode {
    let mut args = std::env::args().skip(1);
    let (mut name, mut case, mut show, mut roundtrip) = (None, None, 3usize, false);
    let mut accepting = false;
    while let Some(a) = args.next() {
        match a.as_str() {
            "--case" => case = args.next(),
            "--show" => show = args.next().and_then(|n| n.parse().ok()).unwrap_or(3),
            "--roundtrip" => roundtrip = true,
            "--accept" => accepting = true,
            "-h" | "--help" => {
                println!("{USAGE}");
                return ExitCode::SUCCESS;
            }
            _ if name.is_none() => name = Some(a),
            _ => {
                eprintln!("{USAGE}");
                return ExitCode::from(2);
            }
        }
    }
    let Some(name) = name else {
        eprintln!("{USAGE}");
        return ExitCode::from(2);
    };
    if accepting {
        return match accept(&name) {
            Ok(n) => {
                println!("{name}: {n} changed results recorded");
                ExitCode::SUCCESS
            }
            Err(e) => {
                eprintln!("port-check: {e}");
                ExitCode::from(2)
            }
        };
    }
    if roundtrip {
        return run_roundtrip(&name, case.as_deref(), show);
    }
    let report = match check(&name, case.as_deref()) {
        Ok(r) => r,
        Err(e) => {
            eprintln!("port-check: {e}");
            return ExitCode::from(2);
        }
    };
    if report.total == 0 {
        println!("{name}: no recorded calls");
        return ExitCode::SUCCESS;
    }
    let (total, failed, panics) = (report.total, &report.failed, report.panics);
    let pass = total - failed.len();
    for (row, diffs) in failed.iter().take(show) {
        println!("FAIL {} #{} (depth {}):", row.case, row.n, row.depth);
        for d in diffs.iter().take(10) {
            println!("  {}\n    expected: {}\n    actual:   {}", d.path, d.expected, d.actual);
        }
        if diffs.len() > 10 {
            println!("  … {} more", diffs.len() - 10);
        }
    }
    let note = if panics > 0 {
        format!(" ({panics} panicked)")
    } else {
        String::new()
    };
    println!("{name}: {pass}/{total} pass{note}");
    if failed.is_empty() {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}

/// How each recorded function's arguments and result decode: one entry per argument (and the
/// output last), naming the types.rs type to round-trip through.
fn shapes(name: &str) -> Option<(Vec<&'static str>, Option<&'static str>)> {
    Some(match name {
        "plan" => (vec!["Vec<Stage>", "Rates", "Map<String>", "Set"], Some("Plan|why")),
        "feed" => (vec!["Plan", "f64", "FeedOpts"], Some("Fed")),
        "directPorts" => (
            vec!["Vec<Stage>", "Rates", "Map<FedProduct>", "bool", "bool"],
            Some("Option<Dedicated>"),
        ),
        "layout" => (vec!["Vec<Stage>", "LayoutArgs"], Some("Option<Lay>")),
        "inletsPacked" => (vec!["Lay"], None),
        "packInlets" => (vec!["Lay", "bool", "Rates"], Some("Option<Lay>")),
        "tileCopies" => (vec!["Lay", "f64", "TileCopiesOpts"], Some("Option<Lay>")),
        "minimizePhases" => (vec!["Lay", "f64"], Some("Option<Lay>")),
        "attachInputVaults" => (vec!["Lay"], Some("Option<Lay>")),
        "consolidateHubPorts" => (vec!["Lay"], Some("Option<Lay>")),
        "runNnPacker" => (vec!["Fed", "bool", "f64"], Some("Option<Lay>")),
        "hubAnnealPack" => (vec!["Fed", "HubOpts"], Some("Option<Lay>")),
        "unitTreePack" => (vec!["Fed"], Some("Option<Lay>")),
        "factory" | "factoryCore" => (vec!["Plan", "FactoryOpts"], Some("FactoryOut|why")),
        _ => return None,
    })
}

fn roundtrip_one(ty: &str, v: &Value) -> Result<Value, String> {
    use blueprint::fixtures::{decode, encode};
    use blueprint::types::*;
    use indexmap::{IndexMap, IndexSet};
    let opt = |v: &Value| v.is_null();
    Ok(match ty {
        "Vec<Stage>" => encode(&decode::<Vec<Stage>>(v)?),
        "Rates" => encode(&decode::<Option<Rates>>(v)?),
        "Map<String>" => encode(&decode::<IndexMap<String, String>>(v)?),
        "Map<FedProduct>" => encode(&decode::<IndexMap<String, FedProduct>>(v)?),
        "Set" => encode(&decode::<Option<IndexSet<String>>>(v)?),
        "Plan" => encode(&decode::<Plan>(v)?),
        "Plan|why" if v.get("why").is_some() => v.clone(),
        "Plan|why" => encode(&decode::<Plan>(v)?),
        "f64" => encode(&decode::<Option<f64>>(v)?),
        "bool" if v.is_number() => v.clone(), // a JS flag computed as a number (truthiness)
        "bool" => encode(&decode::<Option<bool>>(v)?),
        "FeedOpts" if opt(v) => Value::Null,
        "FeedOpts" => encode(&decode::<FeedOpts>(v)?),
        "Fed" => encode(&decode::<Fed>(v)?),
        "Option<Dedicated>" => encode(&decode::<Option<Dedicated>>(v)?),
        "LayoutArgs" => strip_defaults(encode(&decode::<LayoutArgs>(v)?), v, encode(&LayoutArgs::default())),
        "Lay" => encode(&decode::<Lay>(v)?),
        "Option<Lay>" => encode(&decode::<Option<Lay>>(v)?),
        "TileCopiesOpts" if opt(v) => Value::Null,
        "TileCopiesOpts" => encode(&decode::<TileCopiesOpts>(v)?),
        "HubOpts" if opt(v) => Value::Null,
        "HubOpts" => encode(&decode::<HubOpts>(v)?),
        "FactoryOpts" => encode(&decode::<FactoryOpts>(v)?),
        "FactoryOut|why" if v.get("why").is_some() => v.clone(),
        "FactoryOut|why" => {
            // FactoryOut only serializes; check its data parts.
            let mut out = v.clone();
            out["fed"] = encode(&decode::<Fed>(&v["fed"])?);
            out["lay"] = encode(&decode::<Lay>(&v["lay"])?);
            if let Some(tf) = v.get("tileFallback").filter(|t| t.get("lay").is_some()) {
                out["tileFallback"]["lay"] = encode(&decode::<Lay>(&tf["lay"])?);
            }
            out
        }
        other => return Err(format!("unknown shape {other}")),
    })
}

/// Drop keys the recorded object lacks where our value is just the JS default parameter.
fn strip_defaults(mut back: Value, recorded: &Value, defaults: Value) -> Value {
    if let (Some(b), Some(r)) = (back.as_object_mut(), recorded.as_object()) {
        b.retain(|k, v| r.contains_key(k) || defaults.get(k) != Some(v));
    }
    back
}

/// Decode every recorded argument and result into its type and encode it back: anything the
/// types drop or misname shows up as a diff. Extra keys holding empty defaults are allowed
/// (e.g. `Fed` fields on a layout call that did not spread `fed`).
fn run_roundtrip(name: &str, case: Option<&str>, show: usize) -> ExitCode {
    let names: Vec<&str> = if name == "all" {
        vec![
            "attachInputVaults",
            "consolidateHubPorts",
            "directPorts",
            "factory",
            "factoryCore",
            "feed",
            "hubAnnealPack",
            "inletsPacked",
            "layout",
            "minimizePhases",
            "packInlets",
            "plan",
            "runNnPacker",
            "tileCopies",
            "unitTreePack",
        ]
    } else {
        vec![name]
    };
    let mut ok = true;
    for name in names {
        let Some((ins, out)) = shapes(name) else {
            eprintln!("port-check: no shapes for `{name}`");
            return ExitCode::from(2);
        };
        let rows = match load_rows(name, case) {
            Ok(r) => r,
            Err(e) => {
                eprintln!("port-check: {e}");
                return ExitCode::from(2);
            }
        };
        let (mut bad, mut shown) = (0, 0);
        for row in &rows {
            let mut diffs = Vec::new();
            let mut check = |ty: &str, v: &Value, path: String| match roundtrip_one(ty, v) {
                Ok(back) => diffs.extend(compare_lenient(v, &back, &path, 10)),
                Err(e) => diffs.push(Diff {
                    path,
                    expected: format!("decodes as {ty}"),
                    actual: e,
                }),
            };
            for (i, ty) in ins.iter().enumerate() {
                if let Some(v) = row.input.get(i) {
                    check(ty, v, format!("input[{i}]"));
                }
            }
            if let (Some(ty), Some(v)) = (out, &row.output) {
                check(ty, v, "output".into());
            }
            if !diffs.is_empty() {
                bad += 1;
                if shown < show {
                    shown += 1;
                    println!("ROUNDTRIP {} {} #{}:", name, row.case, row.n);
                    for d in diffs.iter().take(10) {
                        println!("  {}\n    recorded: {}\n    types:    {}", d.path, d.expected, d.actual);
                    }
                }
            }
        }
        println!("{name}: {}/{} round-trip", rows.len() - bad, rows.len());
        ok &= bad == 0;
    }
    if ok {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}
