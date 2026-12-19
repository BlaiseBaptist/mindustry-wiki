//! `plan`, `feed` and `directPorts` (gen/blueprint.js lines ~42–437).

use std::collections::{HashMap, HashSet};

use indexmap::{IndexMap, IndexSet};
use serde_json::Value;

use crate::consts::{BUS_MAX, DUCT_MAX, L, R, SCHEM_MAX, U};
use crate::fixtures::{arg, arg_or_default, arg_truthy, encode, undefined};
use crate::js::{self, Truthy};
use crate::registry::Outcome;
use crate::shared::{needs, output, payload_ticks, rate, unit_capacity};
use crate::types::{Dedicated, Distributed, Fed, FedProduct, FeedOpts, Plan, Rates, RawInlet, Stage, UnitLane};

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
    let erekir = opts.erekir;
    let targets = &plan.targets;
    let credits = &plan.credits;
    let source = &plan.source;
    let tail = &plan.tail;
    let nan = f64::NAN;
    let want = |k: &str| targets.get(k).copied().unwrap_or(0.0) / copies + opts.extra.get(k).copied().unwrap_or(0.0);
    let whole = |c: f64| js::max2(1.0, (c - 1e-9).ceil());
    let head = |s: &Stage, r: f64| {
        if !plan.unit_lanes.is_empty() && s.block == "cryofluid-mixer" {
            r + 0.25
        } else {
            r
        }
    };
    // Stage identity is the index into `st` (lines first, then each lane's chain).
    let mut st: Vec<Stage> = plan
        .lines
        .iter()
        .map(|s| {
            let run = if s.generation.truthy() {
                opts.generators
            } else {
                s.count / copies
            };
            let mut s = s.clone();
            s.run = Some(run);
            s.n = Some(whole(head(&s, run)));
            s
        })
        .collect();
    let mut lanes: Vec<Lane> = Vec::new();
    let mut lane_for: Vec<Option<usize>> = vec![None; st.len()];
    for (li, ul) in plan.unit_lanes.iter().enumerate() {
        let res = &ul.res;
        let mut chain = Vec::new();
        for s in &ul.chain {
            let mut s = s.clone();
            // One direct payload path per product per copy. The calculator increases
            // copies if any tier would require a second machine.
            s.run = Some(targets[res] / copies / s.unit_rate.unwrap_or(nan));
            s.n = Some(1.0);
            chain.push(st.len());
            lane_for.push(Some(li));
            st.push(s);
        }
        lanes.push(Lane {
            res: res.clone(),
            target: targets[res] / copies,
            max: js::min_of(ul.chain.iter().map(|s| s.unit_rate.unwrap_or(nan))),
            chain,
        });
    }
    let unit_fits = lanes
        .iter()
        .all(|l| l.chain.iter().all(|&s| l.target <= unit_capacity(&st[s]) + 1e-9));
    let mut cx = FeedCx {
        erekir,
        targets,
        source,
        lanes,
        lane_for,
        paced: HashSet::new(),
        paced_lanes: HashSet::new(),
    };
    let st_len = st.len();
    for i in 0..st_len {
        let s = &st[i];
        if s.unit {
            continue;
        }
        if needs(s).iter().any(|k| {
            if source.contains_key(k) {
                return false;
            }
            let u = cx.users(&st, k);
            // An exclusive raw supply (item or liquid) caps this stage's draw on
            // other inputs. Keep the existing pacing rule for multi-product stages.
            u.len() == 1
                || targets.len() > 1 && u.last() == Some(&i) && u[..u.len() - 1].iter().all(|c| cx.paced.contains(c))
        }) {
            cx.paced.insert(i);
        }
    }
    let mut paced_lanes: HashSet<usize> = HashSet::new();
    for (li, l) in cx.lanes.iter().enumerate() {
        let hit = l.chain.iter().flat_map(|&s| needs(&st[s])).any(|k| {
            if targets.contains_key(&k) || !cx.users(&st, &k).iter().all(|&s| cx.lane_for[s] == Some(li)) {
                return false;
            }
            if !source.contains_key(&k) {
                return true;
            }
            let Some(p) = st.iter().position(|s| s.key == source[&k].key) else {
                return false;
            };
            let ps = &st[p];
            cx.paced.contains(&p)
                && !ps.random
                && !credits.contains(&k)
                && ps.serve.as_ref().map_or(0, |v| v.len()) == 1
                && !st.iter().enumerate().any(|(j, s)| j != p && output(s, &k).truthy())
                && output(ps, &k).unwrap_or(nan) * ps.run.unwrap_or(nan)
                    <= js::sum(
                        cx.users(&st, &k)
                            .iter()
                            .map(|&j| rate(&st[j], &k).unwrap_or(nan) * run_of(&st[j]) * cx.intake_scale(&st[j], &k)),
                    ) + 1e-9
        });
        if hit {
            paced_lanes.insert(li);
        }
    }
    cx.paced_lanes = paced_lanes;

    // Iteration also handles dependencies whose pipe (or return bridge) goes backwards.
    // A non-productive loop must not turn into an arbitrarily huge blueprint.
    let mut stable = false;
    let mut pass = 0;
    while pass < 128 && !stable {
        stable = true;
        for pi in (0..st_len).rev() {
            if st[pi].unit {
                continue;
            }
            let p = &st[pi];
            let run = js::max_of(std::iter::once(run_of(p)).chain(p.serve.iter().flatten().map(|k| {
                (cx.demand(&st, k)
                    + if p.internal_liquid.as_deref() == Some(k) {
                        0.0
                    } else {
                        want(k)
                    }
                    - cx.supplemental(&st, credits, copies, pi, k))
                    / output(p, k).unwrap_or(nan)
            })));
            if run - run_of(p) > 1e-9 {
                stable = false;
            }
            let n = whole(head(p, run));
            st[pi].run = Some(run);
            st[pi].n = Some(n);
        }
        pass += 1;
    }
    if !stable {
        return Fed {
            why: Some("the material balance of the recipe loop cannot sustain the requested output".into()),
            ..Fed::default()
        };
    }

    let mut raw = Rates::new();
    for s in st.iter_mut() {
        s.item_feed = Some(Rates::new());
    }
    let input_keys: IndexSet<String> = st.iter().flat_map(|s| s.inputs.keys().cloned()).collect();
    for k in &input_keys {
        if source.contains_key(k) {
            continue;
        }
        let u = cx.users(&st, k);
        let last = u.last().copied();
        let mut total = 0.0;
        let mut feeds = Vec::new();
        for &j in &u {
            let r = cx.share(&st, j, k, last);
            feeds.push((j, r / n_of(&st[j])));
            total += r;
        }
        for (j, f) in feeds {
            st[j].item_feed.as_mut().unwrap().insert(k.clone(), f);
        }
        raw.insert(k.clone(), total);
    }
    let last_of = |st: &[Stage], i: usize| st[i].inputs.keys().any(|k| cx.users(st, k).last() == Some(&i));
    let item_total = |s: &Stage| js::sum(s.item_outputs.values().copied());
    let speed = |st: &[Stage], i: usize| {
        if last_of(st, i) && st[i].item_outputs.len() == 1 {
            run_of(&st[i])
        } else {
            n_of(&st[i])
        }
    };
    let item_out = |st: &[Stage], i: usize| {
        let s = &st[i];
        (if s.sort_output.truthy() {
            s.item_outputs
                .get(s.sort_output.as_deref().unwrap())
                .copied()
                .unwrap_or(nan)
        } else {
            item_total(s)
        }) * speed(st, i)
    };
    let last = st.len() - 1;
    let return_load = js::sum((0..st.len()).filter(|&i| st[i].return_items.truthy()).map(|i| {
        let s = &st[i];
        if i == last && s.sort_output.truthy() {
            item_total(s) * n_of(s) - item_out(&st, i)
        } else {
            item_out(&st, i)
        }
    }));
    // Upper bound on entering each line: remaining raw supplies plus earlier outputs
    // (some of those will already have been consumed). Returns enter at the start.
    let mut load = js::max_of((0..st.len()).map(|i| {
        return_load
            + js::sum((0..st.len()).map(|j| {
                let s = &st[j];
                if j >= i {
                    js::sum(
                        s.inputs
                            .keys()
                            .filter(|k| !source.contains_key(*k))
                            .map(|k| cx.share(&st, j, k, cx.users(&st, k).last().copied())),
                    )
                } else if s.return_items.truthy() || s.discard_items.truthy() {
                    0.0
                } else {
                    item_out(&st, j)
                }
            }))
    }));
    if tail.is_empty() && !st.iter().any(|s| !s.inputs.is_empty()) {
        load = 0.0;
    }
    let belt = js::max_of(std::iter::once(return_load).chain(st.iter().enumerate().map(|(i, s)| {
        if !s.liquid_outputs.is_empty()
            || s.sort_output.truthy()
            || s.return_items.truthy()
            || s.discard_items.truthy()
            || s.guard.truthy()
        {
            item_total(s) * n_of(s)
        } else {
            js::min2(
                item_out(&st, i),
                item_total(s) * (if erekir { n_of(s) } else { (n_of(s) / 2.0).ceil() }),
            )
        }
    })));
    let liquid_keys: IndexSet<String> = st
        .iter()
        .flat_map(|s| s.liquid_inputs.keys().chain(s.liquid_outputs.keys()).cloned())
        .collect();
    let lq = |s: &Stage, k: &str| s.liquid_outputs.get(k).copied().unwrap_or(0.0);
    let liquid_output_rates: Rates = liquid_keys
        .iter()
        .map(|k| {
            (
                k.clone(),
                js::max_of([false, true].map(|exported| {
                    js::sum(
                        st.iter()
                            .filter(|s| (s.export_liquid.as_deref() == Some(k.as_str())) == exported)
                            .map(|s| lq(s, k) * n_of(s)),
                    )
                })),
            )
        })
        .collect();
    let liquid_export_rates: Rates = liquid_keys
        .iter()
        .map(|k| {
            (
                k.clone(),
                if targets.contains_key(k) {
                    js::sum(
                        st.iter()
                            .filter(|s| {
                                lq(s, k) > 0.0
                                    && (s.export_liquid.as_deref() == Some(k.as_str()) || cx.users(&st, k).is_empty())
                            })
                            .map(|s| lq(s, k) * n_of(s)),
                    )
                } else {
                    0.0
                },
            )
        })
        .collect();
    let liquid_internal_rates: Rates = liquid_keys
        .iter()
        .map(|k| {
            (
                k.clone(),
                js::max2(
                    cx.demand(&st, k),
                    js::sum(
                        st.iter()
                            .filter(|s| s.export_liquid.as_deref() != Some(k.as_str()))
                            .map(|s| lq(s, k) * n_of(s)),
                    ),
                ),
            )
        })
        .collect();
    let liquid_max_producer: Rates = liquid_keys
        .iter()
        .map(|k| {
            (
                k.clone(),
                js::max_of(std::iter::once(0.0).chain(st.iter().map(|s| lq(s, k)))),
            )
        })
        .collect();
    let liquid_rates: Rates = liquid_keys
        .iter()
        .map(|k| {
            (
                k.clone(),
                js::max_of(
                    std::iter::once(cx.demand(&st, k))
                        .chain(
                            st.iter()
                                .filter(|s| s.unit)
                                .map(|s| s.liquid_inputs.get(k).copied().unwrap_or(0.0)),
                        )
                        .chain(std::iter::once(liquid_output_rates[k])),
                ),
            )
        })
        .collect();
    let liquids: Rates = liquid_keys
        .iter()
        .filter(|k| !source.contains_key(*k) && !cx.users(&st, k).is_empty())
        .map(|k| (k.clone(), cx.demand(&st, k)))
        .collect();
    for i in 0..st.len() {
        let feed: Rates = st[i]
            .liquid_inputs
            .keys()
            .map(|k| {
                (
                    k.clone(),
                    cx.share(&st, i, k, cx.users(&st, k).last().copied()) / n_of(&st[i]),
                )
            })
            .collect();
        st[i].liquid_feed = Some(feed);
    }
    // Include the last collection in the mixed tail's transport load.
    if !tail.is_empty() {
        load = js::max2(
            load,
            return_load
                + js::sum((0..st.len()).map(|i| {
                    if st[i].discard_items.truthy() || st[i].return_items.truthy() {
                        0.0
                    } else {
                        item_out(&st, i)
                    }
                })),
        );
    }
    // A late inlet keeps its raw supply off the earlier stretches of the bus.
    let mut staged_load = f64::INFINITY;
    let mut raw_at = Rates::new();
    let mut distributed: Vec<Distributed> = Vec::new();
    if credits.is_empty()
        && st
            .iter()
            .all(|s| !s.return_items.truthy() && !s.random && !s.cyclic.as_ref().is_some_and(|c| !c.is_empty()))
    {
        let mut stream = 0.0;
        staged_load = 0.0;
        let mut rows: Vec<Vec<usize>> = (0..plan.lines.len()).map(|i| vec![i]).collect();
        rows.extend(cx.lanes.iter().map(|l| l.chain.clone()));
        for (row, ss) in rows.iter().enumerate() {
            // Unit tiers are laid out on one row, so their raw inputs enter together.
            let ks: IndexSet<&String> = ss.iter().flat_map(|&s| st[s].inputs.keys()).collect();
            for k in ks {
                if raw.contains_key(k) && !raw_at.contains_key(k) {
                    raw_at.insert(k.clone(), row as f64);
                    stream += raw[k];
                }
            }
            staged_load = js::max2(staged_load, stream);
            for &si in ss {
                let s = &st[si];
                // Count a recipe's net item change, not both its unused ingredients
                // and the output those same ingredients could make.
                let produced = if s.discard_items.truthy() || s.direct.truthy() {
                    0.0
                } else if s.sort_output.truthy() {
                    s.item_outputs
                        .get(s.sort_output.as_deref().unwrap())
                        .copied()
                        .unwrap_or(nan)
                } else {
                    item_total(s)
                };
                let net = produced - js::sum(s.inputs.values().copied());
                stream += net
                    * (if s.unit || s.generation.truthy() {
                        run_of(s)
                    } else if net > 0.0 {
                        n_of(s)
                    } else {
                        s.count / copies
                    });
            }
            staged_load = js::max2(staged_load, stream);
        }
        // The early row only needs its share. If feeding the whole resource
        // there overloads a segment, add an inlet at a later consumer instead.
        if cx.lanes.is_empty() {
            let mut candidates: Vec<String> = raw.keys().filter(|k| cx.users(&st, k).len() > 1).cloned().collect();
            js::sort_by(&mut candidates, |a, b| raw[b] - raw[a]);
            let mut split: HashSet<String> = HashSet::new();
            for k in candidates {
                split.insert(k);
                let mut stream: IndexMap<String, f64> = IndexMap::new();
                let mut load = 0.0;
                let mut inlets_all: Vec<Vec<RawInlet>> = Vec::new();
                for (row, s) in st.iter().enumerate() {
                    let mut inlets: Vec<RawInlet> = Vec::new();
                    for res in raw.keys() {
                        let rate = if split.contains(res) {
                            if s.inputs.get(res).truthy() {
                                cx.share(&st, row, res, cx.users(&st, res).last().copied())
                            } else {
                                0.0
                            }
                        } else if raw_at.get(res) == Some(&(row as f64)) {
                            raw[res]
                        } else {
                            0.0
                        };
                        if rate > 0.0 {
                            inlets.push(RawInlet { res: res.clone(), rate });
                        }
                    }
                    for RawInlet { res, rate } in &inlets {
                        let v = stream.get(res).copied().unwrap_or(0.0) + rate;
                        stream.insert(res.clone(), v);
                    }
                    load = js::max2(load, js::sum(stream.values().copied()));
                    for (res, rate) in &s.inputs {
                        let run = if s.generation.truthy() {
                            run_of(s)
                        } else {
                            s.count / copies
                        };
                        let v = js::max2(0.0, stream.get(res).copied().unwrap_or(0.0) - rate * run);
                        stream.insert(res.clone(), v);
                    }
                    if !s.discard_items.truthy() && !s.direct.truthy() {
                        for (res, rate) in &s.item_outputs {
                            if !s.sort_output.truthy() || s.sort_output.as_deref() == Some(res.as_str()) {
                                let v = stream.get(res).copied().unwrap_or(0.0) + rate * n_of(s);
                                stream.insert(res.clone(), v);
                            }
                        }
                    }
                    load = js::max2(load, js::sum(stream.values().copied()));
                    inlets_all.push(inlets);
                }
                distributed.push(Distributed {
                    inlets: inlets_all,
                    load,
                });
            }
        }
    }
    // Report minimums where whole buildings or shared priority feeds can make
    // more than the requested rate.
    let at_least = |k: &str, asked: f64| -> bool {
        if let Some(li) = cx.lanes.iter().position(|l| l.res == k) {
            return !cx.paced_lanes.contains(&li) && asked + 1e-9 < cx.lanes[li].max;
        }
        let pi = st
            .iter()
            .position(|s| {
                s.export_liquid.as_deref() == Some(k)
                    || s.export_outputs.as_ref().is_some_and(|e| e.iter().any(|x| x == k))
            })
            .or_else(|| st.iter().position(|s| s.key == source[k].key))
            .expect("JS quirk: atLeast on a missing producer would throw");
        let p = &st[pi];
        let used = if p.export_liquid.truthy() {
            0.0
        } else {
            js::sum(
                cx.users(&st, k)
                    .iter()
                    .map(|&j| rate(&st[j], k).unwrap_or(nan) * run_of(&st[j])),
            )
        };
        let upper = output(p, k).unwrap_or(nan)
            * if cx.paced.contains(&pi) || cx.backed_up(&st, p) {
                run_of(p)
            } else {
                n_of(p)
            };
        credits.contains(k) || upper - used > asked + 1e-9
    };
    let mut stages: Vec<Stage> = st
        .iter()
        .filter(|s| !s.unit)
        .map(|s| {
            let mut s = s.clone();
            s.count = n_of(&s);
            s
        })
        .collect();
    for l in &cx.lanes {
        let mut s = st[*l.chain.last().unwrap()].clone();
        s.out = l.res.clone();
        s.count = 1.0;
        s.lane = Some(l.chain.iter().map(|&j| st[j].clone()).collect());
        stages.push(s);
    }
    let products: IndexMap<String, FedProduct> = targets
        .keys()
        .map(|k| {
            let src = &source[k];
            (
                k.clone(),
                FedProduct {
                    rate: targets[k] / copies,
                    at_least: at_least(k, targets[k] / copies),
                    kind: if src.unit {
                        "unit"
                    } else if src.liquid_outputs.get(k).copied().truthy() {
                        "liquid"
                    } else {
                        "item"
                    }
                    .to_string(),
                    naval: if src.naval.truthy() { Some(true) } else { None },
                },
            )
        })
        .collect();
    let product_belt = match st[last].direct.as_deref() {
        Some(d) if !d.is_empty() => st[last].item_outputs.get(d).copied().unwrap_or(nan) * speed(&st, last),
        _ => 0.0,
    };
    Fed {
        stages,
        raw,
        liquids,
        liquid_rates,
        liquid_output_rates,
        liquid_export_rates,
        liquid_internal_rates,
        liquid_max_producer,
        load,
        staged_load,
        raw_at,
        distributed,
        belt,
        unit_fits,
        tail: tail.clone(),
        products,
        product_belt,
        why: None,
        boosters: None,
        generators: None,
    }
}

fn run_of(s: &Stage) -> f64 {
    s.run.unwrap_or(f64::NAN)
}

fn n_of(s: &Stage) -> f64 {
    s.n.unwrap_or(f64::NAN)
}

/// One unit upgrade lane inside `feed`; `chain` indexes `st`.
struct Lane {
    res: String,
    target: f64,
    max: f64,
    chain: Vec<usize>,
}

/// The closures of `feed` that read the (mutating) stage list, which is passed in explicitly.
struct FeedCx<'a> {
    erekir: bool,
    targets: &'a Rates,
    source: &'a IndexMap<String, Stage>,
    lanes: Vec<Lane>,
    /// `laneFor.get(s)`: the lane index of each `st` entry.
    lane_for: Vec<Option<usize>>,
    paced: HashSet<usize>,
    paced_lanes: HashSet<usize>,
}

impl FeedCx<'_> {
    fn users(&self, st: &[Stage], k: &str) -> Vec<usize> {
        (0..st.len()).filter(|&i| rate(&st[i], k).is_some()).collect()
    }

    fn intake_scale(&self, s: &Stage, k: &str) -> f64 {
        if self.erekir && s.unit_input.truthy() && s.liquid_inputs.get(k).copied().truthy() {
            1.0 + payload_ticks(s) * s.unit_rate.unwrap_or(f64::NAN) / 60.0
        } else {
            1.0
        }
    }

    fn unit_share(&self, st: &[Stage], s: usize, k: &str, last: Option<usize>) -> f64 {
        let li = self.lane_for[s].expect("JS quirk: unitShare on a non-lane stage would throw");
        let l = &self.lanes[li];
        if self.paced_lanes.contains(&li) {
            return l.target;
        }
        let shared = self.erekir
            && self
                .users(st, k)
                .iter()
                .any(|&u| self.lane_for[u].is_some() && self.lane_for[u] != Some(li));
        if !shared && Some(li) == last.and_then(|x| self.lane_for[x]) && !self.targets.contains_key(k) {
            return l.target;
        }
        // A shared duct can spill items past a full tier instead of holding them
        // for its next batch. Budget for each unpaced tier's own recipe rate.
        if shared && st[s].inputs.get(k).copied().truthy() {
            return st[s].unit_rate.unwrap_or(f64::NAN);
        }
        // Payloads eventually back up within a lane. Use the nominal bottleneck
        // as a safe upper bound, not its derated sizing rate.
        l.max
    }

    fn liquid_consumers(&self, st: &[Stage], c: &Stage) -> Vec<usize> {
        if c.export_liquid.truthy() {
            return vec![];
        }
        c.liquid_outputs.keys().flat_map(|k| self.users(st, k)).collect()
    }

    fn backed_up(&self, st: &[Stage], c: &Stage) -> bool {
        c.internal_liquid.truthy()
            && self
                .liquid_consumers(st, c)
                .iter()
                .all(|&s| self.paced.contains(&s) || self.lane_for[s].is_some_and(|l| self.paced_lanes.contains(&l)))
    }

    fn share(&self, st: &[Stage], ci: usize, k: &str, last: Option<usize>) -> f64 {
        let c = &st[ci];
        let nan = f64::NAN;
        if c.unit {
            return rate(c, k).unwrap_or(nan) * self.unit_share(st, ci, k, last) / c.unit_rate.unwrap_or(nan)
                * self.intake_scale(c, k);
        }
        let liquid_users = self.liquid_consumers(st, c);
        let linked = c.inputs.contains_key(k)
            && !liquid_users.is_empty()
            && liquid_users.iter().all(|&s| st[s].inputs.contains_key(k));
        // A loop's liquid draw can be metered by one of this crafter's raw item feeds.
        let metered = c.liquid_inputs.get(k).copied().truthy()
            && c.cyclic.as_ref().is_some_and(|v| v.iter().any(|x| x == k))
            && c.inputs
                .keys()
                .any(|i| !self.source.contains_key(i) && self.users(st, i).last() == Some(&ci));
        // A pipe-linked producer runs as fast as its consumers' whole buildings can drink.
        let drunk = || {
            js::max_of(c.liquid_outputs.iter().map(|(l, out)| {
                js::sum(
                    self.users(st, l)
                        .iter()
                        .map(|&u| rate(&st[u], l).unwrap_or(nan) * n_of(&st[u])),
                ) / out
            }))
        };
        let has_priority = c.inputs.contains_key(k) && self.targets.contains_key(k);
        rate(c, k).unwrap_or(nan)
            * if self.backed_up(st, c) || self.paced.contains(&ci) || last == Some(ci) && !has_priority || metered {
                run_of(c)
            } else if linked {
                js::min2(n_of(c), js::max2(run_of(c), drunk()))
            } else {
                n_of(c)
            }
    }

    fn demand(&self, st: &[Stage], k: &str) -> f64 {
        let u = self.users(st, k);
        let last = u.last().copied();
        js::sum(u.iter().map(|&c| self.share(st, c, k, last)))
    }

    /// Credit the tree's planned co-production when it lands upstream of every consumer.
    fn supplemental(&self, st: &[Stage], credits: &IndexSet<String>, copies: f64, p: usize, k: &str) -> f64 {
        if !credits.contains(k) {
            return 0.0;
        }
        let first_user = st.iter().position(|s| rate(s, k).is_some());
        js::sum(
            st[..first_user.unwrap_or(st.len())]
                .iter()
                .enumerate()
                .filter(|(i, _)| *i != p)
                .map(|(_, s)| output(s, k).unwrap_or(0.0) * s.count / copies),
        )
    }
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
