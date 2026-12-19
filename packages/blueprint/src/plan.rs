//! `plan`, `feed` and `directPorts` (gen/blueprint.js lines ~42–437).

use std::collections::{HashMap, HashSet};

use indexmap::{IndexMap, IndexSet};
use serde_json::Value;

use crate::consts::{BUS_MAX, DUCT_MAX, L, R, SCHEM_MAX, U};
use crate::fixtures::{arg, arg_or_default, arg_truthy, encode, undefined};
use crate::js::{self, Truthy};
use crate::registry::Outcome;
use crate::shared::{needs, output, rate};
use crate::types::{Dedicated, Fed, FedProduct, FeedOpts, Plan, Rates, Stage, UnitLane};

/// `plan(stages, targets, primary, credits = new Set())`. `Err` is the JS `{ why }` result.
///
/// `primary` maps a resource to the key of the stage that makes it. Stage identity is by index
/// into `stages` (see `types.rs`).
pub fn plan(
    stages: &[Stage],
    targets: &Rates,
    primary: &IndexMap<String, String>,
    credits: &IndexSet<String>,
) -> Result<Plan, String> {
    let mut by_key: HashMap<&str, usize> = HashMap::new();
    for (i, s) in stages.iter().enumerate() {
        by_key.insert(&s.key, i);
    }
    // `source.has(k)` is true even where `byKey.get(id)` was undefined, so keep the Option.
    let source: IndexMap<String, Option<usize>> = primary
        .iter()
        .map(|(k, id)| (k.clone(), by_key.get(id.as_str()).copied()))
        .collect();
    let src = |k: &str| -> Option<usize> { source.get(k).copied().flatten() };

    let mut unit_lanes: Vec<(String, Vec<usize>)> = Vec::new();
    for res in targets.keys() {
        let Some(mut s) = src(res) else {
            return Err(format!("{res} has no in-factory producer"));
        };
        if !stages[s].unit {
            continue;
        }
        let mut chain: Vec<usize> = Vec::new();
        let mut seen: HashSet<usize> = HashSet::new();
        let mut cur = Some(s);
        while let Some(c) = cur {
            if !stages[c].unit || seen.contains(&c) {
                break;
            }
            s = c;
            seen.insert(s);
            chain.insert(0, s);
            if !stages[s].unit_input.truthy() {
                break;
            }
            cur = src(stages[s].unit_input.as_deref().unwrap());
        }
        if !chain.first().is_some_and(|&c| stages[c].unit_config.truthy()) {
            return Err(format!("no in-factory unit factory feeds the {res} upgrade lane"));
        }
        unit_lanes.push((res.clone(), chain));
    }
    // Prefer upstream lanes with an ingredient used only by that lane.
    let lane_needs: Vec<IndexSet<String>> = unit_lanes
        .iter()
        .map(|(_, chain)| chain.iter().flat_map(|&s| needs(&stages[s])).collect())
        .collect();
    let lane_score: Vec<usize> = (0..unit_lanes.len())
        .map(|i| {
            lane_needs[i]
                .iter()
                .filter(|k| {
                    !targets.contains_key(*k) && !lane_needs.iter().enumerate().any(|(j, ks)| i != j && ks.contains(*k))
                })
                .count()
        })
        .collect();
    // `laneNeeds` keeps the original lane order; only `unitLanes` is sorted.
    let mut lane_order: Vec<usize> = (0..unit_lanes.len()).collect();
    lane_order.sort_by(|&a, &b| lane_score[b].cmp(&lane_score[a]));
    let unit_lanes: Vec<(String, Vec<usize>)> = lane_order.iter().map(|&i| unit_lanes[i].clone()).collect();

    let target_keys: Vec<&String> = targets.keys().collect();
    let item_targets: Vec<&String> = target_keys
        .iter()
        .copied()
        .filter(|k| stages[src(k).unwrap()].item_outputs.get(*k).copied().truthy())
        .collect();
    let single = if target_keys.len() == 1 {
        Some(target_keys[0].as_str())
    } else {
        None
    };
    let direct: Option<&str> =
        single.filter(|single| single.truthy() && !stages.iter().any(|s| rate(s, single).is_some()));
    let terminal: Option<usize> = direct.and_then(src);
    let tail: Vec<String> = item_targets
        .iter()
        .filter(|k| Some(k.as_str()) != direct)
        .map(|k| (*k).clone())
        .collect();
    // `stages = stages.filter(s => !s.unit)`, as indices into the original list.
    let crafters: Vec<usize> = (0..stages.len()).filter(|&i| !stages[i].unit).collect();
    // A dedicated recipe can cover the rest of a partially credited ingredient.
    let producers = |k: &str| -> Vec<usize> {
        match src(k) {
            None => vec![],
            Some(p) if credits.contains(k) => std::iter::once(p)
                .chain(
                    crafters
                        .iter()
                        .copied()
                        .filter(|&s| s != p && output(&stages[s], k).truthy()),
                )
                .collect(),
            Some(p) => vec![p],
        }
    };
    let mut order: Vec<usize> = Vec::new();
    let mut seen: HashSet<usize> = HashSet::new();
    fn visit(
        s: usize,
        stages: &[Stage],
        terminal: Option<usize>,
        producers: &dyn Fn(&str) -> Vec<usize>,
        seen: &mut HashSet<usize>,
        order: &mut Vec<usize>,
    ) {
        if !seen.insert(s) {
            return;
        }
        for k in needs(&stages[s]) {
            for p in producers(&k) {
                if Some(p) != terminal {
                    visit(p, stages, terminal, producers, seen, order);
                }
            }
        }
        order.push(s);
    }
    let score = |s: usize| -> usize {
        needs(&stages[s])
            .iter()
            .filter(|k| {
                !source.contains_key(*k)
                    && !crafters.iter().any(|&t| t != s && rate(&stages[t], k).is_some())
                    && !lane_needs.iter().any(|ks| ks.contains(*k))
            })
            .count()
    };
    let mut roots: Vec<usize> = crafters.iter().copied().filter(|&s| Some(s) != terminal).collect();
    // Let independent inputs pace unrelated consumers before they compete for a shared raw item.
    if target_keys.len() > 1 {
        let scores: HashMap<usize, usize> = roots.iter().map(|&s| (s, score(s))).collect();
        roots.sort_by(|a, b| scores[b].cmp(&scores[a]));
    }
    for &r in &roots {
        visit(r, stages, terminal, &producers, &mut seen, &mut order);
    }
    if let Some(t) = terminal {
        if !stages[t].unit {
            visit(t, stages, terminal, &producers, &mut seen, &mut order);
        }
    }
    let deps = |s: usize| -> Vec<usize> { needs(&stages[s]).iter().filter_map(|k| src(k)).collect() };
    fn depends_on(s: usize, goal: usize, visited: &mut HashSet<usize>, deps: &dyn Fn(usize) -> Vec<usize>) -> bool {
        if s == goal {
            return true;
        }
        if !visited.insert(s) {
            return false;
        }
        deps(s).into_iter().any(|p| depends_on(p, goal, visited, deps))
    }
    let used: IndexSet<String> = target_keys
        .iter()
        .map(|k| (*k).clone())
        .chain(order.iter().flat_map(|&s| needs(&stages[s])))
        .chain(lane_needs.iter().flat_map(|ks| ks.iter().cloned()))
        .collect();
    let index_in_order = |s: Option<usize>| -> isize {
        s.and_then(|s| order.iter().position(|&o| o == s))
            .map_or(-1, |p| p as isize)
    };
    let mut back: IndexSet<usize> = IndexSet::new();
    let mut lines: Vec<Stage> = Vec::with_capacity(order.len());
    for (i, &s) in order.iter().enumerate() {
        let st = &stages[s];
        let serve: Vec<String> = used.iter().filter(|k| src(k) == Some(s)).cloned().collect();
        let cyclic: Vec<String> = needs(st)
            .into_iter()
            .filter(|k| {
                source.contains_key(k)
                    // JS quirk: `dependsOn(undefined, s)` would throw; calc.js never maps to a missing key.
                    && src(k).is_some_and(|p| depends_on(p, s, &mut HashSet::new(), &deps))
            })
            .collect();
        let seed: Vec<String> = cyclic
            .iter()
            .filter(|k| index_in_order(src(k)) >= i as isize)
            .cloned()
            .collect();
        for k in st.inputs.keys() {
            for p in producers(k) {
                if index_in_order(Some(p)) >= i as isize {
                    back.insert(p);
                }
            }
        }
        let mut line = st.clone();
        line.out = serve.first().cloned().unwrap_or_else(|| st.out.clone());
        line.direct = match (terminal, direct) {
            (Some(t), Some(d)) if t == s && st.item_outputs.get(d).copied().truthy() => Some(d.to_string()),
            _ => None,
        };
        line.serve = Some(serve);
        line.cyclic = Some(cyclic);
        line.seed = Some(seed);
        lines.push(line);
    }
    if back.len() > 1 {
        return Err("the item loop needs more than one return line".into());
    }
    for (i, &oi) in order.iter().enumerate() {
        let s = &mut lines[i];
        let items: Vec<String> = s.item_outputs.keys().cloned().collect();
        s.return_items = Some(back.contains(&oi));
        let ins: Vec<&String> = s.inputs.keys().collect();
        let guard = !ins.is_empty() && (items.len() > 1 && ins.len() > 1 || items.iter().any(|k| ins.contains(&k)));
        let carried: Vec<&String> = items
            .iter()
            .filter(|k| used.contains(*k) && producers(k).contains(&oi))
            .collect();
        s.guard = Some(guard);
        s.discard_items = Some(!items.is_empty() && carried.is_empty());
        // Single useful item: strip other outputs at the collection.
        s.sort_output = if items.len() > 1 {
            s.direct.clone().or_else(|| {
                if carried.len() == 1 && !s.return_items.truthy() {
                    Some(carried[0].clone())
                } else {
                    None
                }
            })
        } else {
            None
        };
    }
    // An open outlet can drain a consumer's pipe. On single-output recipes,
    // give exports their own producer row and let the internal circuit back up.
    let consumers: Vec<usize> = order
        .iter()
        .copied()
        .chain(unit_lanes.iter().flat_map(|(_, chain)| chain.iter().copied()))
        .collect();
    for k in targets.keys() {
        let sk = src(k).unwrap();
        if !(stages[sk].liquid_outputs.get(k).copied().truthy()
            && consumers
                .iter()
                .any(|&s| stages[s].liquid_inputs.get(k).copied().truthy()))
        {
            continue;
        }
        let li = usize::try_from(index_in_order(Some(sk))).expect("JS quirk: lines[-1] would throw");
        let s = &lines[li];
        let extras: Vec<String> = s.liquid_outputs.keys().filter(|res| *res != k).cloned().collect();
        let separate = extras.is_empty()
            || std::iter::once(k)
                .chain(extras.iter())
                .all(|res| s.liquid_dirs.contains_key(res))
                && extras.iter().all(|res| {
                    !consumers
                        .iter()
                        .any(|&c| stages[c].liquid_inputs.get(res).copied().truthy())
                        && (!targets.contains_key(res) || src(res) == src(k))
                });
        if !separate
            || !s.item_outputs.is_empty()
            || s.cyclic.as_ref().is_some_and(|c| !c.is_empty())
            || credits.contains(k)
                && order
                    .iter()
                    .any(|&c| Some(c) != src(k) && stages[c].liquid_outputs.get(k).copied().truthy())
        {
            return Err(format!(
                "requested liquid {k} needs separate circuits for its consumers and its outlet"
            ));
        }
        let export_outputs: Vec<String> = extras
            .iter()
            .filter(|res| targets.contains_key(*res))
            .cloned()
            .collect();
        let count = js::max_of(
            std::iter::once(k)
                .chain(export_outputs.iter())
                .map(|res| targets[res] / s.liquid_outputs.get(res).copied().unwrap_or(f64::NAN)),
        );
        let s = &mut lines[li];
        s.count = js::max2(0.0, s.count - count);
        s.internal_liquid = Some(k.clone());
        s.serve = Some(
            s.serve
                .take()
                .unwrap_or_default()
                .into_iter()
                .filter(|res| !export_outputs.contains(res))
                .collect(),
        );
        let mut export = s.clone();
        export.key = format!("{}:export-{k}", s.key);
        export.count = count;
        export.internal_liquid = None;
        export.export_liquid = Some(k.clone());
        export.export_outputs = Some(export_outputs);
        export.serve = Some(vec![]);
        lines.push(export);
    }
    Ok(Plan {
        lines,
        // JS quirk: a primary key whose stage is missing would stay in the Map as undefined;
        // calc.js always maps to an existing stage, so such keys are dropped here.
        source: source
            .iter()
            .filter_map(|(k, s)| s.map(|s| (k.clone(), stages[s].clone())))
            .collect(),
        credits: credits.clone(),
        targets: targets.clone(),
        tail,
        unit_lanes: unit_lanes
            .into_iter()
            .map(|(res, chain)| UnitLane {
                res,
                chain: chain.into_iter().map(|s| stages[s].clone()).collect(),
            })
            .collect(),
    })
}

/// `feed(plan, copies, { erekir, extra, generators })`: size whole buildings for one copy.
/// A `{ why }` result is a `Fed` with `why` set (see `types::Fed`).
pub fn feed(plan: &Plan, copies: f64, opts: &FeedOpts) -> Fed {
    let _ = (plan, copies, opts);
    todo!("port feed (gen/blueprint.js ~150-374)")
}

/// `directPorts(order, raw, products, erekir, parallel = false)`: feeds straight into a single
/// machine type, with no bus. `None` is `undefined`.
pub fn direct_ports(
    order: &[Stage],
    raw: &Rates,
    products: &IndexMap<String, FedProduct>,
    erekir: bool,
    parallel: bool,
) -> Option<Dedicated> {
    let s = order.first()?;
    if order.len() != 1
        || s.lane.is_some()
        || (if parallel { s.count < 2.0 } else { s.count != 1.0 })
        || s.random
        || s.return_items.truthy()
        || s.cyclic.as_ref().is_some_and(|c| !c.is_empty())
        || s.guard.truthy()
        || s.discard_items.truthy()
    {
        return None;
    }
    let inputs: Vec<&String> = s.inputs.keys().collect();
    let outputs: Vec<&String> = s.item_outputs.keys().collect();
    let cap = if erekir { DUCT_MAX } else { BUS_MAX };
    if inputs.is_empty()
        || inputs.len() != raw.len()
        || outputs.len() > 1
        || !outputs.is_empty() && !products.contains_key(outputs[0])
        || inputs
            .iter()
            .any(|k| !(raw.get(*k).copied().unwrap_or(f64::NAN) / s.count <= cap))
        || outputs.iter().any(|k| s.item_outputs[*k] > cap)
    {
        return None;
    }
    // Every feed goes straight into the crafter. Use the whole machine face first so parallel
    // input belts stay separate; keep the other two faces for liquids and power.
    let sz = s.size;
    let c = js::lo(sz);
    if parallel {
        // A row of small independent feeds, feeds and pickups on opposite outer edges.
        let width = s.count * (sz as f64 + 1.0) - 1.0;
        if inputs.len() > sz as usize || width > SCHEM_MAX as f64 {
            return None;
        }
        return Some(Dedicated {
            width: Some(width),
            count: s.count,
            pitch: sz + 1,
            inputs: inputs
                .iter()
                .enumerate()
                .map(|(i, k)| ((*k).clone(), [i as i32, -1, 3]))
                .collect(),
            output: outputs.first().map(|k| ((*k).clone(), [c, sz, U])),
        });
    }
    let faces: [[i32; 3]; 4] = [[sz, c, R], [c, sz, U], [-1, c, L], [c, -1, 3]];
    let out = if outputs.is_empty() {
        None
    } else {
        Some(faces[R as usize])
    };
    let mut ports: Vec<[i32; 3]> = Vec::new();
    for dir in [L, R, U, 3] {
        for i in 0..sz {
            let [x, y, _] = faces[dir as usize];
            if out.is_some() && dir == R && i == c {
                continue;
            }
            ports.push(if dir % 2 == 0 { [x, i, dir] } else { [i, y, dir] });
        }
    }
    if ports.len() >= inputs.len() {
        return Some(Dedicated {
            width: None,
            count: 1.0,
            pitch: 0,
            inputs: inputs
                .iter()
                .enumerate()
                .map(|(i, k)| ((*k).clone(), ports[i]))
                .collect(),
            output: out.map(|o| (outputs[0].clone(), o)),
        });
    }
    None
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_plan(args: &[Value]) -> Result<Outcome, String> {
    let stages: Vec<Stage> = arg(args, 0)?;
    let targets: Rates = arg(args, 1)?;
    let primary: IndexMap<String, String> = arg(args, 2)?;
    let credits: IndexSet<String> = arg_or_default(args, 3)?;
    let result = plan(&stages, &targets, &primary, &credits);
    Ok(Outcome::value(match result {
        Ok(p) => encode(&p),
        Err(why) => serde_json::json!({ "why": why }),
    }))
}

pub fn check_feed(args: &[Value]) -> Result<Outcome, String> {
    let plan: Plan = arg(args, 0)?;
    let copies: f64 = arg(args, 1)?;
    let opts: FeedOpts = arg_or_default(args, 2)?;
    let fed = feed(&plan, copies, &opts);
    Ok(Outcome::value(match &fed.why {
        Some(why) => serde_json::json!({ "why": why }),
        None => encode(&fed),
    }))
}

pub fn check_direct_ports(args: &[Value]) -> Result<Outcome, String> {
    let order: Vec<Stage> = arg(args, 0)?;
    let raw: Rates = arg(args, 1)?;
    let products: IndexMap<String, FedProduct> = arg(args, 2)?;
    let erekir = arg_truthy(args, 3);
    let parallel = arg_truthy(args, 4);
    let out = direct_ports(&order, &raw, &products, erekir, parallel);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
