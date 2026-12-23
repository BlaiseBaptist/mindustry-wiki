//! Liquid networks (gen/blueprint.js layout ~2355–2726): one directed conduit network per
//! liquid (or per split group), routed by breadth-first search.

use std::collections::HashSet;

use indexmap::{IndexMap, IndexSet};

use crate::consts::{DIRS, L, PIPE_MAX, PIPE_MAX_EXTERNAL, R, U};
use crate::js::{self, Truthy};
use crate::shared::{append, external_pipes, rate};
use crate::types::{Config, Stage};

use super::ctx::{dir, hi, lo, Byp, Ctx, Feed, Out, SeedRec, K, T};

/// A route node (`{ x, y, r?, inlet?, source?, outlet?, faceOut?, jump?, incoming?, collector?,
/// bridge?, out?, prev, from }`).
#[derive(Clone, Debug, Default)]
struct PNode {
    x: i32,
    y: i32,
    r: Option<i32>,
    inlet: bool,
    source: bool,
    outlet: bool,
    face_out: bool,
    jump: Option<i32>,
    incoming: Option<i32>,
    collector: bool,
    bridge: bool,
    /// `p.out` (a Set; `None` while the node is not part of the network).
    out: Option<IndexSet<i32>>,
    prev: Option<usize>,
    from: Option<i32>,
}

/// A goal or start point `{ x, y, r, outlet?, ... }` (a fresh object, not in the arena yet).
#[derive(Clone, Debug, Default)]
struct Pt0 {
    x: i32,
    y: i32,
    r: i32,
    inlet: bool,
    source: bool,
    outlet: bool,
    face_out: bool,
    incoming: Option<i32>,
}

/// A start: a fresh point or an existing network node.
enum Start {
    Fresh(Pt0),
    Net(usize),
}

#[derive(Clone, Debug, Default)]
struct Group {
    sources: Vec<usize>,
    sinks: Vec<usize>,
    /// `undefined` (None) counts as not `false`.
    outlet: Option<bool>,
    rate: Option<f64>,
    need: f64,
    supply: f64,
}

/// `pipeBridges` value `{ x, y, rot, to }`.
#[derive(Clone, Debug)]
struct PipeBridge {
    x: i32,
    y: i32,
    rot: Option<i32>,
    to: Option<K>,
}

fn adj(x: i32, y: i32, r: i32) -> K {
    let (dx, dy) = dir(r);
    (x + dx, y + dy)
}

#[derive(Clone, Copy)]
enum GoalKind {
    Sink(usize),
    Outlet,
    /// Merge a later producer into the network.
    Merge,
}

#[derive(Clone, Copy)]
enum FromKind {
    /// `outputFace(sources[0])` (or of a later producer).
    Source(usize),
    Inlet,
    Collected(i32, i32, i32),
    Network,
}

struct Circuit<'r> {
    res: &'r str,
    sinks: Vec<usize>,
    foreign: IndexMap<T, Vec<Option<i32>>>,
    nodes: Vec<PNode>,
    network: IndexMap<K, usize>,
    n_goals: usize,
}

impl Ctx<'_> {
    fn neighbours(&self, x: i32, y: i32) -> [Option<T>; 4] {
        let mut out = [None; 4];
        for (r, o) in out.iter_mut().enumerate() {
            let (a, b) = adj(x, y, r as i32);
            *o = self.occ(a, b);
        }
        out
    }

    pub(super) fn liquids(&mut self) -> Result<(), String> {
        let a = self.a;
        let liquids = &a.fed.liquids;
        let mut in_use: IndexSet<String> = IndexSet::new();
        for &c in &self.crafters {
            let s = self.stage(c);
            for k in s.liquid_inputs.keys().chain(s.liquid_outputs.keys()) {
                in_use.insert(k.clone());
            }
        }
        let liquid_outputs: Vec<usize> = self
            .crafters
            .iter()
            .copied()
            .filter(|&c| !self.stage(c).liquid_outputs.is_empty())
            .collect();
        for li in 0..self.lines.len() {
            let s = &self.order[li];
            let c = self.crafters.iter().copied().find(|&c| self.bodies[c].line == Some(li));
            for res in s.seed.iter().flatten() {
                let liquid = s.liquid_inputs.get(res).truthy();
                let r = rate(s, res).unwrap_or(f64::NAN);
                let amount = if liquid {
                    js::min2(r, s.liquid_capacity).ceil()
                } else {
                    js::max2(1.0, js::round(r * s.craft_seconds))
                };
                let t = self.bodies[c.expect("seed crafter")].t;
                self.seeds.push(SeedRec {
                    t,
                    res: res.clone(),
                    amount,
                    liquid,
                    mark: None,
                });
            }
        }
        let mut sorted: Vec<String> = in_use.into_iter().collect();
        js::sort_by(&mut sorted, |a, b| {
            (liquids.contains_key(a) as i32 - liquids.contains_key(b) as i32) as f64
        });
        let mut circuits: Vec<(String, Option<bool>, Option<Group>)> = Vec::new();
        for res in &sorted {
            circuits.extend(
                self.circuits_for(res, &liquid_outputs)
                    .into_iter()
                    .map(|(e, g)| (res.clone(), e, g)),
            );
        }
        let mut pipe_bridges: IndexMap<K, PipeBridge> = IndexMap::new();
        let mut isolated_pipes: IndexMap<T, String> = IndexMap::new();
        let mut conduit_res: IndexMap<T, String> = IndexMap::new();
        let mut unlinked: IndexMap<T, String> = IndexMap::new();
        for (res, export_only, group) in &circuits {
            self.circuit(
                res,
                *export_only,
                group.as_ref(),
                &liquid_outputs,
                &mut pipe_bridges,
                &mut isolated_pipes,
                &mut conduit_res,
                &mut unlinked,
            )?;
        }
        Ok(())
    }

    fn xy(&self, c: usize) -> (i32, i32) {
        (self.bodies[c].x, self.bodies[c].y)
    }

    fn sort_xy(&self, v: &mut [usize]) {
        let ctx = &*self;
        js::sort_by(v, |&a, &b| {
            let (ax, ay) = ctx.xy(a);
            let (bx, by) = ctx.xy(b);
            if ax - bx != 0 {
                (ax - bx) as f64
            } else {
                (ay - by) as f64
            }
        });
    }

    fn lo_of(&self, c: usize, res: &str) -> f64 {
        self.stage(c).liquid_outputs.get(res).copied().unwrap_or(f64::NAN)
    }

    /// The `circuits` entries for one liquid: `[res, exportOnly, group?]`.
    fn circuits_for(&self, res: &str, liquid_outputs: &[usize]) -> Vec<(Option<bool>, Option<Group>)> {
        let a = self.a;
        let erekir = self.erekir;
        let liquids = &a.fed.liquids;
        let has_liquid = liquids.contains_key(res);
        let mut users: Vec<usize> = self
            .crafters
            .iter()
            .copied()
            .filter(|&c| self.stage(c).liquid_inputs.get(res).truthy())
            .collect();
        let split_export = has_liquid
            && users.iter().any(|&c| self.stage(c).export_liquid.truthy())
            && users.iter().any(|&c| self.stage(c).internal_liquid.truthy());
        let waste: Vec<usize> = if has_liquid {
            liquid_outputs
                .iter()
                .copied()
                .filter(|&c| self.stage(c).liquid_outputs.get(res).truthy())
                .collect()
        } else {
            vec![]
        };
        let split_unit_stages = a.banked_lanes
            && has_liquid
            && (users.len() > 1 || a.fold != 0 && users.len() == 1)
            && users.iter().all(|&c| self.stage(c).unit);
        let split_generator = erekir && has_liquid && users.iter().any(|&c| self.stage(c).generation.truthy());
        if split_export
            || split_unit_stages
            || split_generator
            || !waste.is_empty()
            || liquids.get(res).is_some_and(|&v| v > PIPE_MAX_EXTERNAL + 1e-9)
            || has_liquid && users.iter().any(|&c| external_pipes(self.stage(c), res) > 1.0)
        {
            let mut groups: Vec<Group> = Vec::new();
            if !waste.is_empty() {
                groups.push(Group {
                    sources: waste,
                    outlet: Some(false),
                    ..Default::default()
                });
            }
            let shared: Vec<usize> = if split_generator {
                users
                    .iter()
                    .copied()
                    .filter(|&c| !self.stage(c).generation.truthy())
                    .collect()
            } else {
                users.clone()
            };
            let mut banks: Vec<Vec<usize>> = if split_export {
                vec![
                    shared
                        .iter()
                        .copied()
                        .filter(|&c| self.stage(c).export_liquid.truthy())
                        .collect(),
                    shared
                        .iter()
                        .copied()
                        .filter(|&c| !self.stage(c).export_liquid.truthy())
                        .collect(),
                ]
            } else {
                vec![shared]
            };
            if split_generator {
                for &c in users.iter().filter(|&&c| self.stage(c).generation.truthy()) {
                    banks.push(vec![c]);
                }
            }
            for mut bank in banks {
                self.sort_xy(&mut bank);
                let mut group: Option<usize> = None;
                for c in bank {
                    let s = self.stage(c);
                    let average = s
                        .liquid_feed
                        .as_ref()
                        .and_then(|f| f.get(res))
                        .copied()
                        .unwrap_or(f64::NAN);
                    let r = if split_unit_stages {
                        js::min2(s.liquid_inputs.get(res).copied().unwrap_or(f64::NAN), average * 1.12)
                    } else {
                        average
                    };
                    let pipes = external_pipes(s, res);
                    if pipes > 1.0 {
                        let mut i = 0.0;
                        while i < pipes {
                            groups.push(Group {
                                rate: Some(r / pipes),
                                sinks: vec![c],
                                ..Default::default()
                            });
                            i += 1.0;
                        }
                        continue;
                    }
                    let fresh = match group {
                        None => true,
                        Some(g) => split_unit_stages || groups[g].rate.unwrap() + r > PIPE_MAX_EXTERNAL + 1e-9,
                    };
                    if fresh {
                        groups.push(Group {
                            rate: Some(0.0),
                            ..Default::default()
                        });
                        group = Some(groups.len() - 1);
                    }
                    let g = &mut groups[group.unwrap()];
                    g.rate = Some(g.rate.unwrap() + r);
                    g.sinks.push(c);
                }
            }
            return groups.into_iter().map(|g| (None, Some(g))).collect();
        }
        let exported_byproducts: Vec<usize> = liquid_outputs
            .iter()
            .copied()
            .filter(|&c| {
                let s = self.stage(c);
                s.export_liquid.truthy()
                    && s.export_liquid.as_deref() != Some(res)
                    && s.liquid_outputs.get(res).truthy()
            })
            .collect();
        if !exported_byproducts.is_empty() {
            let rest: Vec<usize> = liquid_outputs
                .iter()
                .copied()
                .filter(|&c| self.stage(c).liquid_outputs.get(res).truthy() && !exported_byproducts.contains(&c))
                .collect();
            return [exported_byproducts, rest]
                .into_iter()
                .filter(|s| !s.is_empty())
                .map(|sources| {
                    let outlet = sources.iter().any(|&c| {
                        self.stage(c)
                            .export_outputs
                            .as_ref()
                            .is_some_and(|o| o.iter().any(|k| k == res))
                    });
                    (
                        None,
                        Some(Group {
                            sources,
                            outlet: Some(outlet),
                            ..Default::default()
                        }),
                    )
                })
                .collect();
        }
        if !erekir && !has_liquid && !users.is_empty() {
            let internal_sources: Vec<usize> = liquid_outputs
                .iter()
                .copied()
                .filter(|&c| {
                    let s = self.stage(c);
                    s.liquid_outputs.get(res).truthy() && s.export_liquid.as_deref() != Some(res)
                })
                .collect();
            let export_sources: Vec<usize> = liquid_outputs
                .iter()
                .copied()
                .filter(|&c| self.stage(c).export_liquid.as_deref() == Some(res))
                .collect();
            let total_prod = js::sum(internal_sources.iter().map(|&c| self.lo_of(c, res)));
            if internal_sources.len() > 1 && total_prod > PIPE_MAX + 1e-9 {
                let mut sorted_sources = internal_sources.clone();
                self.sort_xy(&mut sorted_sources);
                let mut sorted_sinks = users.clone();
                self.sort_xy(&mut sorted_sinks);
                let sink_need = |c: usize| -> f64 {
                    let s = self.stage(c);
                    s.liquid_feed
                        .as_ref()
                        .and_then(|f| f.get(res))
                        .copied()
                        .unwrap_or_else(|| {
                            s.liquid_inputs.get(res).copied().unwrap_or(f64::NAN)
                                * if s.unit { s.run.unwrap_or(f64::NAN) } else { 1.0 }
                        })
                };
                let mut groups: Vec<Group> = Vec::new();
                let has_big_sink = sorted_sinks.iter().any(|&c| sink_need(c) > PIPE_MAX + 1e-9);
                let count = (total_prod / PIPE_MAX - 1e-9).ceil();
                if !has_big_sink && sorted_sinks.len() as f64 >= count {
                    let mut sink_groups: Vec<Group> = Vec::new();
                    for &c in &sorted_sinks {
                        let need = sink_need(c);
                        if sink_groups.last().is_none_or(|g| g.need + need > PIPE_MAX + 1e-9) {
                            sink_groups.push(Group {
                                outlet: Some(false),
                                ..Default::default()
                            });
                        }
                        let g = sink_groups.last_mut().unwrap();
                        g.sinks.push(c);
                        g.need += need;
                    }
                    let mut remaining = sorted_sources.clone();
                    for gi in 0..sink_groups.len() {
                        let n = sink_groups[gi].sinks.len() as f64;
                        let cx = js::sum(sink_groups[gi].sinks.iter().map(|&s| self.bodies[s].x as f64)) / n;
                        let cy = js::sum(sink_groups[gi].sinks.iter().map(|&s| self.bodies[s].y as f64)) / n;
                        js::sort_by(&mut remaining, |&a, &b| {
                            let (ax, ay) = self.xy(a);
                            let (bx, by) = self.xy(b);
                            ((ax as f64 - cx).abs() + (ay as f64 - cy).abs())
                                - ((bx as f64 - cx).abs() + (by as f64 - cy).abs())
                        });
                        while !remaining.is_empty() && sink_groups[gi].supply + 1e-9 < sink_groups[gi].need {
                            let supply = sink_groups[gi].supply;
                            let idx = remaining
                                .iter()
                                .position(|&s| supply + self.lo_of(s, res) <= PIPE_MAX + 1e-9)
                                .unwrap_or(0);
                            let pick = remaining.remove(idx);
                            sink_groups[gi].sources.push(pick);
                            sink_groups[gi].supply += self.lo_of(pick, res);
                        }
                    }
                    for &s in &remaining {
                        let out = self.lo_of(s, res);
                        let mut fit: Vec<usize> = (0..sink_groups.len())
                            .filter(|&g| sink_groups[g].supply + out <= PIPE_MAX + 1e-9)
                            .collect();
                        js::sort_by(&mut fit, |&a, &b| sink_groups[a].supply - sink_groups[b].supply);
                        let target = match fit.first() {
                            Some(&g) => g,
                            None => {
                                // JS quirk: this sorts sinkGroups in place.
                                js::sort_by(&mut sink_groups, |a, b| a.supply - b.supply);
                                0
                            }
                        };
                        sink_groups[target].sources.push(s);
                        sink_groups[target].supply += out;
                    }
                    groups.extend(
                        sink_groups
                            .into_iter()
                            .filter(|g| !g.sources.is_empty() && !g.sinks.is_empty()),
                    );
                } else {
                    let count = count as usize;
                    let mut banks: Vec<Group> = (0..count)
                        .map(|_| Group {
                            outlet: Some(false),
                            ..Default::default()
                        })
                        .collect();
                    let mut bi = 0usize;
                    let target_per_bank = total_prod / count as f64;
                    for &s in &sorted_sources {
                        let out = self.lo_of(s, res);
                        if bi + 1 < count
                            && !banks[bi].sources.is_empty()
                            && (banks[bi].supply + out > PIPE_MAX + 1e-9 || banks[bi].supply >= target_per_bank - 1e-9)
                        {
                            bi += 1;
                        }
                        banks[bi].sources.push(s);
                        banks[bi].supply += out;
                    }
                    let mut active: Vec<Group> = banks.into_iter().filter(|b| !b.sources.is_empty()).collect();
                    let total_need = js::sum(sorted_sinks.iter().map(|&c| sink_need(c)));
                    let total_need = if total_need.truthy() { total_need } else { 1.0 };
                    let mut assigned = 0usize;
                    let na = active.len();
                    for &c in &sorted_sinks {
                        let frac = sink_need(c) / total_need;
                        let want = js::max2(1.0, js::min2(na as f64, (frac * na as f64 - 1e-9).ceil())) as usize;
                        for i in 0..want {
                            let bank = &mut active[(assigned + i) % na];
                            if !bank.sinks.contains(&c) {
                                bank.sinks.push(c);
                            }
                        }
                        assigned = (assigned + want) % na;
                    }
                    for mut b in active {
                        if b.sinks.is_empty() {
                            b.sinks.push(sorted_sinks[0]);
                        }
                        groups.push(b);
                    }
                }
                if !export_sources.is_empty() {
                    groups.push(Group {
                        sources: export_sources,
                        outlet: Some(true),
                        ..Default::default()
                    });
                }
                return groups.into_iter().map(|g| (None, Some(g))).collect();
            }
        }
        users.clear();
        if liquid_outputs
            .iter()
            .any(|&c| self.stage(c).export_liquid.as_deref() == Some(res))
        {
            vec![(Some(false), None), (Some(true), None)]
        } else {
            vec![(None, None)]
        }
    }

    // --- one circuit ---------------------------------------------------------------------------

    fn exposed(&self, cir: &Circuit, x: i32, y: i32, ignore: Option<T>) -> bool {
        self.neighbours(x, y).iter().enumerate().any(|(r, t)| {
            *t != ignore
                && t.and_then(|t| cir.foreign.get(&t))
                    .is_some_and(|ds| ds.iter().any(|d| d.is_none_or(|d| d == (r as i32 + 2) % 4)))
        })
    }

    fn face(&self, c: usize) -> Vec<Pt0> {
        let t = self.bodies[c].t;
        let (cx, cy) = self.xy(c);
        let (l, h) = (self.tlo(t), self.thi(t));
        let mut points = Vec::new();
        for x in cx - l - 1..=cx + h + 1 {
            for y in cy - l - 1..=cy + h + 1 {
                let r = (0..4).find(|&r| {
                    let (a, b) = adj(x, y, r);
                    self.occ(a, b) == Some(t)
                });
                if let Some(r) = r {
                    points.push(Pt0 {
                        x,
                        y,
                        r,
                        ..Default::default()
                    });
                }
            }
        }
        points
    }

    fn output_face(&self, c: usize, res: &str) -> Vec<Pt0> {
        let s = self.stage(c);
        let d = s.liquid_dirs.get(res).copied();
        let (cx, cy) = self.xy(c);
        let top = self.top_y(c);
        self.face(c)
            .into_iter()
            .filter(|p| {
                (!self.erekir || if p.r % 2 == 0 { p.y == cy } else { p.x == cx })
                    && match d {
                        None => s.liquid_inputs.is_empty() || p.y == top,
                        Some(d) => p.r == (d + 2) % 4,
                    }
            })
            .map(|p| {
                if self.erekir {
                    Pt0 {
                        r: (p.r + 2) % 4,
                        source: true,
                        ..p
                    }
                } else {
                    Pt0 { face_out: true, ..p }
                }
            })
            .collect()
    }

    fn bounds(&self, margin: i32) -> (i32, i32, i32, i32) {
        let (x0, x1, y0, y1) = self.extent();
        (x0 - margin, x1 + margin, y0 - margin, y1 + margin)
    }

    fn open(&self, x: i32, y: i32, res: &str, isolated: &IndexMap<T, String>, unlinked: &IndexMap<T, String>) -> bool {
        !self.is_occ(x, y)
            && !self.is_res(x, y)
            && self.neighbours(x, y).iter().all(|t| match t {
                None => true,
                Some(t) => {
                    self.ts[*t].block != self.router
                        && isolated.get(t).is_none_or(|r| r != res)
                        && unlinked.get(t).is_none_or(|r| r == res)
                }
            })
    }

    fn can_branch(&self, cir: &Circuit, p: usize, conduit_res: &IndexMap<T, String>) -> bool {
        let n = &cir.nodes[p];
        !n.outlet
            && !n.bridge
            && !n.collector
            && !self.exposed(cir, n.x, n.y, None)
            && self.neighbours(n.x, n.y).iter().all(|t| match t {
                None => true,
                Some(t) => self.ts[*t].block != self.pipe && conduit_res.get(t).is_none_or(|r| r == cir.res),
            })
            && (!self.erekir
                || !n.inlet
                    && !n.source
                    && n.out.as_ref().unwrap().iter().all(|&r| {
                        let k = adj(n.x, n.y, r);
                        match cir.network.get(&k) {
                            None => true,
                            Some(&ch) => {
                                let ch = &cir.nodes[ch];
                                ch.out.as_ref().unwrap().contains(&r) || ch.bridge
                            }
                        }
                    }))
    }

    #[allow(clippy::too_many_arguments)]
    fn circuit(
        &mut self,
        res: &str,
        export_only: Option<bool>,
        group: Option<&Group>,
        liquid_outputs: &[usize],
        pipe_bridges: &mut IndexMap<K, PipeBridge>,
        isolated: &mut IndexMap<T, String>,
        conduit_res: &mut IndexMap<T, String>,
        unlinked: &mut IndexMap<T, String>,
    ) -> Result<(), String> {
        let a = self.a;
        let erekir = self.erekir;
        let mut sources: Vec<usize> = match group {
            Some(g) => g.sources.clone(),
            None => liquid_outputs
                .iter()
                .copied()
                .filter(|&c| {
                    let s = self.stage(c);
                    s.liquid_outputs.get(res).truthy()
                        && export_only.is_none_or(|e| (s.export_liquid.as_deref() == Some(res)) == e)
                })
                .collect(),
        };
        let sinks_raw: Vec<usize> = match group {
            Some(g) => g.sinks.clone(),
            None => {
                if export_only == Some(true) {
                    vec![]
                } else {
                    self.crafters
                        .iter()
                        .copied()
                        .filter(|&c| self.stage(c).liquid_inputs.get(res).truthy())
                        .collect()
                }
            }
        };
        let sinks = if !erekir && sources.len() > 1 && sinks_raw.len() > 1 {
            let mut v = sinks_raw.clone();
            js::sort_by(&mut v, |&a, &b| {
                self.stage(b).liquid_inputs.get(res).copied().unwrap_or(0.0)
                    - self.stage(a).liquid_inputs.get(res).copied().unwrap_or(0.0)
            });
            v
        } else {
            sinks_raw
        };
        // In the turned T5 bay, start the trunk at the far end of the
        // extractor row. Otherwise a branch can tap one pump before the
        // other pumps merge, starving mixers despite full extractors.
        if a.deep_cooling() && a.unit_turn == 1 && res == "water" {
            sources.reverse();
        }
        let source_set: HashSet<usize> = sources.iter().copied().collect();
        let mut foreign: IndexMap<T, Vec<Option<i32>>> = IndexMap::new();
        for &c in liquid_outputs {
            let s = self.stage(c);
            let ds = s
                .liquid_outputs
                .keys()
                .filter(|k| *k != res || !source_set.contains(&c))
                .map(|k| s.liquid_dirs.get(k).copied())
                .collect();
            foreign.insert(self.bodies[c].t, ds);
        }
        let outlet = export_only != Some(false)
            && group.is_none_or(|g| g.outlet != Some(false))
            && a.fed.products.get(res).is_some_and(|p| p.kind == "liquid");
        let reject = !sources.is_empty() && !outlet && sinks.is_empty();
        let mut goals: Vec<GoalKind> = sinks.iter().map(|&c| GoalKind::Sink(c)).collect();
        if outlet || reject {
            goals.push(GoalKind::Outlet);
        }
        let mut cir = Circuit {
            res,
            sinks: sinks.clone(),
            foreign,
            nodes: Vec::new(),
            network: IndexMap::new(),
            n_goals: goals.len(),
        };
        let mut from = if !sources.is_empty() {
            FromKind::Source(sources[0])
        } else {
            FromKind::Inlet
        };
        let mut collected = false;
        if erekir && sources.len() > 1 {
            let faces: Vec<Option<Pt0>> = sources
                .iter()
                .map(|&c| self.output_face(c, res).into_iter().next())
                .collect();
            let f0 = faces[0].clone();
            if let Some(f0) = f0.filter(|f0| {
                faces
                    .iter()
                    .all(|p| p.as_ref().is_some_and(|p| p.y == f0.y && p.r == f0.r))
                    && f0.r % 2 == 1
            }) {
                let faces: Vec<Pt0> = faces.into_iter().map(|f| f.unwrap()).collect();
                let r = f0.r;
                let y = f0.y + dir(r).1;
                let min = faces.iter().map(|p| p.x).min().unwrap();
                let max = faces.iter().map(|p| p.x).max().unwrap();
                let across = if sinks.is_empty() || self.bodies[sinks[0]].x as f64 > (min + max) as f64 / 2.0 {
                    R
                } else {
                    L
                };
                let x = if across == R { max + 1 } else { min - 1 };
                let trunk: Vec<Pt0> = (0..=max - min)
                    .map(|i| Pt0 {
                        x: min + i,
                        y,
                        ..Default::default()
                    })
                    .collect();
                let fits = faces
                    .iter()
                    .chain(trunk.iter())
                    .map(|p| (p.x, p.y))
                    .chain([(x, y)])
                    .all(|(px, py)| self.open(px, py, res, isolated, unlinked) && !self.exposed(&cir, px, py, None));
                if fits {
                    for (points, d) in [(&faces, r), (&trunk, across)] {
                        for p in points {
                            let mut out = IndexSet::new();
                            out.insert(d);
                            cir.nodes.push(PNode {
                                x: p.x,
                                y: p.y,
                                r: if p.source || p.face_out { Some(p.r) } else { None },
                                source: p.source,
                                face_out: p.face_out,
                                collector: true,
                                out: Some(out),
                                ..Default::default()
                            });
                            let id = cir.nodes.len() - 1;
                            cir.network.insert((p.x, p.y), id);
                        }
                    }
                    from = FromKind::Collected(x, y, across);
                    collected = true;
                }
            }
        }
        if erekir && sources.len() > 1 && !sinks.is_empty() && !collected {
            return Err(format!("no conduit route for {res} before its branches"));
        }
        for (i, goal) in goals.iter().enumerate() {
            let faces = self.goal_points(&cir, *goal, self.bounds(0), conduit_res);
            if faces.iter().any(|p| {
                cir.network
                    .get(&(p.x, p.y))
                    .is_some_and(|&n| cir.nodes[n].out.as_ref().unwrap().contains(&p.r))
            }) {
                continue;
            }
            if let Some(&sink) = sinks.get(i) {
                if !erekir || self.stage(sink).unit {
                    let face = faces.iter().find(|p| {
                        cir.network
                            .get(&(p.x, p.y))
                            .is_some_and(|&n| self.can_branch(&cir, n, conduit_res))
                    });
                    if let Some(face) = face {
                        let n = cir.network[&(face.x, face.y)];
                        cir.nodes[n].out.as_mut().unwrap().insert(face.r);
                        continue;
                    }
                }
            }
            let starts = if !cir.network.is_empty() && !(collected && i == 0) {
                FromKind::Network
            } else {
                from
            };
            let branch_later = erekir && cir.network.is_empty() && sources.is_empty() && sinks.len() > 1;
            self.route(
                &mut cir,
                starts,
                *goal,
                branch_later,
                pipe_bridges,
                isolated,
                conduit_res,
                unlinked,
            )?;
            if i == 0 && !collected {
                for &c in sources.iter().skip(1) {
                    let skip = self
                        .output_face(c, res)
                        .iter()
                        .any(|p| match cir.network.get(&(p.x, p.y)) {
                            None => false,
                            Some(&t) => {
                                let t = &cir.nodes[t];
                                let out = t.out.as_ref().unwrap();
                                !t.bridge
                                    && if erekir {
                                        out.contains(&p.r) || out.len() > 1
                                    } else {
                                        !out.contains(&p.r)
                                    }
                            }
                        });
                    if skip {
                        continue;
                    }
                    self.route(
                        &mut cir,
                        FromKind::Source(c),
                        GoalKind::Merge,
                        false,
                        pipe_bridges,
                        isolated,
                        conduit_res,
                        unlinked,
                    )?;
                }
            }
        }
        let _ = cir.n_goals;
        let net: Vec<usize> = cir.network.values().copied().collect();
        for n in net {
            let p = cir.nodes[n].clone();
            let b_info = pipe_bridges.get(&(p.x, p.y));
            let b_cfg = if !erekir {
                b_info.and_then(|b| b.to).map(|to| Config {
                    point: Some([to.0 - p.x, to.1 - p.y]),
                    ..Default::default()
                })
            } else {
                None
            };
            let out = p.out.as_ref().unwrap();
            let block = if p.bridge {
                if erekir {
                    "reinforced-bridge-conduit"
                } else {
                    "bridge-conduit"
                }
            } else if out.len() > 1 {
                self.router
            } else {
                self.pipe
            };
            let has_cfg = b_cfg.is_some();
            let t = self.put(block, p.x, p.y, *out.first().unwrap(), b_cfg, 1)?;
            conduit_res.insert(t, res.to_string());
            if !erekir && (self.ts[t].block == self.router || (p.bridge && !has_cfg)) {
                unlinked.insert(t, res.to_string());
            }
            if group.is_some() {
                isolated.insert(t, res.to_string());
            }
            if p.inlet {
                self.reserve(t, -1);
                let rate = group
                    .and_then(|g| g.rate)
                    .or_else(|| a.fed.liquids.get(res).copied())
                    .unwrap_or(f64::NAN);
                append(&mut self.liquid_ports, res.to_string(), Feed { t, rate });
            }
            if p.outlet {
                self.reserve(t, 1);
                if outlet {
                    self.outs.insert(
                        res.to_string(),
                        Out {
                            t,
                            mark: None,
                            side: None,
                        },
                    );
                } else {
                    self.byproducts.push(Byp {
                        t,
                        res: vec![res.to_string()],
                        liquid: true,
                    });
                }
            }
            for si in 0..self.seeds.len() {
                let seed = &self.seeds[si];
                if seed.liquid
                    && seed.res == res
                    && out.iter().any(|&r| {
                        let (a, b) = adj(p.x, p.y, r);
                        self.occ(a, b) == Some(seed.t)
                    })
                {
                    self.seeds[si].mark = Some(t);
                }
            }
        }
        Ok(())
    }

    /// `goal(box)`: the end points for one goal.
    fn goal_points(
        &self,
        cir: &Circuit,
        goal: GoalKind,
        bx: (i32, i32, i32, i32),
        _conduit_res: &IndexMap<T, String>,
    ) -> Vec<Pt0> {
        match goal {
            GoalKind::Sink(c) => {
                let t = self.bodies[c].t;
                self.face(c)
                    .into_iter()
                    .filter(|p| !self.exposed(cir, p.x, p.y, Some(t)))
                    .collect()
            }
            GoalKind::Outlet => ports(bx)
                .into_iter()
                .filter(|p| !self.exposed(cir, p.x, p.y, None))
                .map(|p| Pt0 { outlet: true, ..p })
                .collect(),
            GoalKind::Merge => {
                let mut v = Vec::new();
                for &n in cir.network.values() {
                    let p = &cir.nodes[n];
                    if p.bridge {
                        continue;
                    }
                    let out = p.out.as_ref().unwrap();
                    for r in 0..4 {
                        if out.contains(&r) {
                            continue;
                        }
                        v.push(Pt0 {
                            x: p.x + DIRS[r as usize][0],
                            y: p.y + DIRS[r as usize][1],
                            r: (r + 2) % 4,
                            ..Default::default()
                        });
                    }
                }
                v
            }
        }
    }

    /// `starts(box)`.
    fn start_points(&self, cir: &Circuit, from: FromKind, bx: (i32, i32, i32, i32)) -> Vec<Start> {
        match from {
            FromKind::Network => cir.network.values().map(|&n| Start::Net(n)).collect(),
            FromKind::Source(c) => self
                .output_face(c, cir.res)
                .into_iter()
                .filter(|p| !self.exposed(cir, p.x, p.y, None))
                .map(Start::Fresh)
                .collect(),
            FromKind::Collected(x, y, across) => vec![Start::Fresh(Pt0 {
                x,
                y,
                incoming: Some(across),
                ..Default::default()
            })],
            FromKind::Inlet => {
                let single = cir.n_goals == 1;
                ports(bx)
                    .into_iter()
                    .filter(|p| {
                        !self.exposed(cir, p.x, p.y, None)
                            && (single
                                || self
                                    .neighbours(p.x, p.y)
                                    .iter()
                                    .all(|t| t.is_none_or(|t| self.ts[t].block != self.pipe)))
                    })
                    .map(|p| Pt0 {
                        r: (p.r + 2) % 4,
                        inlet: true,
                        ..p
                    })
                    .map(Start::Fresh)
                    .collect()
            }
        }
    }

    fn path_contains(cir: &Circuit, p: usize, x: i32, y: i32) -> bool {
        let mut q = Some(p);
        while let Some(i) = q {
            let n = &cir.nodes[i];
            if n.out.is_some() {
                break;
            }
            if n.x == x && n.y == y {
                return true;
            }
            q = n.prev;
        }
        false
    }

    #[allow(clippy::too_many_arguments)]
    fn route(
        &mut self,
        cir: &mut Circuit,
        starts: FromKind,
        goal: GoalKind,
        branch_later: bool,
        pipe_bridges: &mut IndexMap<K, PipeBridge>,
        isolated: &IndexMap<T, String>,
        conduit_res: &IndexMap<T, String>,
        unlinked: &IndexMap<T, String>,
    ) -> Result<(), String> {
        let erekir = self.erekir;
        let res = cir.res;
        let directed_bridges = self.a.deep_cooling();
        let attempts: &[(i32, bool)] = if erekir {
            &[(0, true), (1, true), (3, true), (3, false), (5, false)]
        } else {
            &[(0, false), (1, false), (3, false), (3, true)]
        };
        for &(margin, allow_jump) in attempts {
            let bx = self.bounds(margin);
            let (x0, x1, y0, y1) = bx;
            let ok = |c: &Ctx, cir: &Circuit, x: i32, y: i32| {
                x >= x0
                    && x <= x1
                    && y >= y0
                    && y <= y1
                    && c.open(x, y, res, isolated, unlinked)
                    && !cir.network.contains_key(&(x, y))
            };
            let mut queue: Vec<usize> = Vec::new();
            let mut seen_s: HashSet<(i32, i32, Option<i32>, i32, Option<i32>)> = HashSet::new();
            let base = cir.nodes.len();
            let mut add = |cir: &mut Circuit, node: PNode, queue: &mut Vec<usize>| {
                let k = if erekir || directed_bridges && node.jump.is_some() {
                    (
                        node.x,
                        node.y,
                        node.from,
                        node.jump.unwrap_or(0),
                        if node.inlet || node.source { node.r } else { None },
                    )
                } else {
                    (node.x, node.y, None, 0, None)
                };
                if !seen_s.insert(k) {
                    return;
                }
                cir.nodes.push(node);
                queue.push(cir.nodes.len() - 1);
            };
            for st in self.start_points(cir, starts, bx) {
                match st {
                    Start::Net(p) => {
                        if !self.can_branch(cir, p, conduit_res) {
                            continue;
                        }
                        let (px, py) = (cir.nodes[p].x, cir.nodes[p].y);
                        for r in 0..4 {
                            let (dx, dy) = dir(r);
                            if ok(self, cir, px + dx, py + dy) {
                                add(
                                    cir,
                                    PNode {
                                        x: px + dx,
                                        y: py + dy,
                                        prev: Some(p),
                                        from: Some(r),
                                        ..Default::default()
                                    },
                                    &mut queue,
                                );
                            }
                        }
                    }
                    Start::Fresh(p) => {
                        if ok(self, cir, p.x, p.y) {
                            add(
                                cir,
                                PNode {
                                    x: p.x,
                                    y: p.y,
                                    r: Some(p.r),
                                    inlet: p.inlet,
                                    source: p.source,
                                    outlet: p.outlet,
                                    face_out: p.face_out,
                                    incoming: p.incoming,
                                    ..Default::default()
                                },
                                &mut queue,
                            );
                        }
                    }
                }
            }
            let mut ends: IndexMap<K, Pt0> = IndexMap::new();
            for p in self.goal_points(cir, goal, bx, conduit_res) {
                if ok(self, cir, p.x, p.y) {
                    ends.insert((p.x, p.y), p);
                }
            }
            let n_sinks = cir.sinks.len();
            let mut i = 0;
            while i < queue.len() {
                let pi = queue[i];
                i += 1;
                let p = cir.nodes[pi].clone();
                let end = ends.get(&(p.x, p.y)).cloned();
                let forced = if p.inlet || p.source {
                    p.r
                } else if erekir && p.prev.is_some_and(|q| cir.nodes[q].out.is_some()) {
                    p.from
                } else {
                    None
                };
                if let Some(end) = end {
                    if (!erekir || !p.inlet || n_sinks == 1)
                        && (!end.outlet || p.jump.is_none())
                        && p.incoming.is_none_or(|inc| end.r != (inc + 2) % 4)
                        && p.from.is_none_or(|f| end.r != (f + 2) % 4)
                        && forced.is_none_or(|f| f == end.r)
                    {
                        let mut pairs: Vec<[PipeBridge; 2]> = Vec::new();
                        let mut direction = Some(end.r);
                        let mut branchable = false;
                        let mut q = Some(pi);
                        while let Some(qi) = q {
                            let qn = &cir.nodes[qi];
                            if qn.out.is_some() {
                                break;
                            }
                            if !qn.inlet
                                && !qn.source
                                && qn.jump.is_none()
                                && qn.from == direction
                                && !self.exposed(cir, qn.x, qn.y, None)
                                && self
                                    .neighbours(qn.x, qn.y)
                                    .iter()
                                    .all(|t| t.is_none_or(|t| self.ts[t].block != self.pipe))
                            {
                                branchable = true;
                            }
                            if allow_jump && qn.jump.is_some() {
                                let pr = &cir.nodes[qn.prev.unwrap()];
                                pairs.push([
                                    PipeBridge {
                                        x: pr.x,
                                        y: pr.y,
                                        rot: qn.from,
                                        to: Some((qn.x, qn.y)),
                                    },
                                    PipeBridge {
                                        x: qn.x,
                                        y: qn.y,
                                        rot: direction,
                                        to: None,
                                    },
                                ]);
                            }
                            direction = qn.from;
                            q = qn.prev;
                        }
                        if branch_later && !branchable
                            || erekir && !pairs.is_empty() && !bridge_fits(pipe_bridges, &pairs)
                        {
                            continue;
                        }
                        for pair in &pairs {
                            for b in pair {
                                pipe_bridges.insert((b.x, b.y), b.clone());
                            }
                        }
                        let mut rot = end.r;
                        if end.outlet {
                            cir.nodes[pi].outlet = true;
                        }
                        let mut cur = pi;
                        loop {
                            if let Some(out) = cir.nodes[cur].out.as_mut() {
                                out.insert(rot);
                                break;
                            }
                            let mut out = IndexSet::new();
                            out.insert(rot);
                            cir.nodes[cur].out = Some(out);
                            let (cx, cy) = (cir.nodes[cur].x, cir.nodes[cur].y);
                            cir.network.insert((cx, cy), cur);
                            if pipe_bridges.contains_key(&(cx, cy)) {
                                cir.nodes[cur].bridge = true;
                            }
                            if cir.nodes[cur].inlet {
                                self.reserved.insert(adj(cx, cy, (rot + 2) % 4));
                            }
                            if cir.nodes[cur].outlet {
                                self.reserved.insert(adj(cx, cy, rot));
                            }
                            let Some(prev) = cir.nodes[cur].prev else { break };
                            rot = cir.nodes[cur].from.unwrap();
                            cur = prev;
                        }
                        // Drop the search nodes that did not join the network.
                        let _ = base;
                        return Ok(());
                    }
                }
                if self.exposed(cir, p.x, p.y, None) {
                    continue;
                }
                for r in 0..4 {
                    if forced.is_some_and(|f| r != f) || p.incoming.is_some_and(|inc| r == (inc + 2) % 4) {
                        continue;
                    }
                    // A bridge receiver cannot dump back towards the sender.
                    // Likewise the sender cannot accept from its link side.
                    let reverses = directed_bridges && p.from == Some((r + 2) % 4);
                    if reverses && p.jump.is_some() {
                        continue;
                    }
                    let (dx, dy) = dir(r);
                    let (x, y) = (p.x + dx, p.y + dy);
                    if ok(self, cir, x, y) && (!(erekir || directed_bridges) || !Self::path_contains(cir, pi, x, y)) {
                        add(
                            cir,
                            PNode {
                                x,
                                y,
                                prev: Some(pi),
                                from: Some(r),
                                ..Default::default()
                            },
                            &mut queue,
                        );
                    }
                    if allow_jump
                        && !reverses
                        && p.jump.is_none()
                        && !p.inlet
                        && (!p.face_out || Some(r) != p.r)
                        && self.is_occ(x, y)
                    {
                        for n in 2..=4 {
                            let (bx2, by2) = (p.x + dx * n, p.y + dy * n);
                            if ok(self, cir, bx2, by2)
                                && !self.exposed(cir, bx2, by2, None)
                                && !Self::path_contains(cir, pi, bx2, by2)
                                && (erekir
                                    || !self
                                        .neighbours(bx2, by2)
                                        .iter()
                                        .any(|t| t.is_some_and(|t| conduit_res.get(&t).is_some_and(|r| r != res))))
                            {
                                add(
                                    cir,
                                    PNode {
                                        x: bx2,
                                        y: by2,
                                        jump: Some(n),
                                        prev: Some(pi),
                                        from: Some(r),
                                        ..Default::default()
                                    },
                                    &mut queue,
                                );
                            }
                        }
                    }
                }
            }
        }
        Err(format!("no conduit route for {res}"))
    }
}

/// `ports(box)`: every edge cell of the box, facing out.
fn ports((x0, x1, y0, y1): (i32, i32, i32, i32)) -> Vec<Pt0> {
    let mut pp = Vec::new();
    let pt = |x, y, r| Pt0 {
        x,
        y,
        r,
        ..Default::default()
    };
    for x in x0..=x1 {
        pp.push(pt(x, y0, 3));
        pp.push(pt(x, y1, U));
    }
    for y in y0..=y1 {
        pp.push(pt(x0, y, L));
        pp.push(pt(x1, y, R));
    }
    pp
}

/// `bridgeFits(pairs)`.
fn bridge_fits(pipe_bridges: &IndexMap<K, PipeBridge>, pairs: &[[PipeBridge; 2]]) -> bool {
    let mut candidate = pipe_bridges.clone();
    for pair in pairs {
        for end in pair {
            candidate.insert((end.x, end.y), end.clone());
        }
    }
    candidate.values().all(|b| {
        let Some(rot) = b.rot else {
            // `dirs[null]` is undefined: destructuring it throws in the JS.
            return false;
        };
        let (dx, dy) = dir(rot);
        for i in 1..=4 {
            if let Some(other) = candidate.get(&(b.x + dx * i, b.y + dy * i)) {
                return b.to.is_some_and(|to| other.x == to.0 && other.y == to.1);
            }
        }
        b.to.is_none()
    })
}

#[allow(dead_code)]
fn unused(_: &Stage, _: (i32, i32)) -> i32 {
    lo(1) + hi(1)
}

impl crate::types::LayoutArgs {
    fn deep_cooling(&self) -> bool {
        self.optimize_grid
            && self.banked_lanes
            && self.fold != 0
            && self.overdrive.is_none()
            && self
                .fed
                .stages
                .iter()
                .any(|s| s.lane.as_ref().is_some_and(|l| l.len() == 5))
            && self.fed.stages.iter().any(|s| s.block == "water-extractor")
    }
}
