//! Jam-free lanes, plain and folded (gen/blueprint.js layout ~1495–2283): every item travels on
//! its own bridge lane; rows snake (plain) or pack as panels inside a fold width (folded).

use std::collections::HashMap;
use std::rc::Rc;

use indexmap::{IndexMap, IndexSet};

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, DIRS, L, PHASE, R, SERPULO_BRIDGE, SIDES, U};
use crate::js::{self, Truthy};
use crate::types::{Config, Stage};

use super::ctx::{dir, lo, Ctx, Out, T};

/// A machine of a lane row (`{ s, sz, share, u, c }`).
#[derive(Clone, Debug)]
struct M {
    s: Rc<Stage>,
    sz: i32,
    share: f64,
    u: i32,
    /// Its crafter body.
    c: Option<usize>,
}

/// A feed group `{ k, res, fed, rate }` (`fed` are machine indices in the row).
#[derive(Clone, Debug)]
struct Group {
    k: String,
    res: String,
    fed: Vec<usize>,
    rate: f64,
}

#[derive(Clone, Debug)]
struct Bank {
    id: String,
    k: String,
    rate: f64,
    first: usize,
    last: usize,
}

#[derive(Clone, Copy, Debug, PartialEq)]
enum Mode {
    None,
    UnitTurn,
    UnitStraight,
    Pumps,
    Dual,
    SplitFace,
    TightWet,
    Tight,
    Plain,
}

#[derive(Clone, Debug)]
struct Row {
    li: usize,
    s: Rc<Stage>,
    machines: Vec<M>,
    width: i32,
    consumed: Vec<Group>,
    side: bool,
    mir: bool,
    wet: bool,
    pass: Vec<String>,
    // --- fold panels ---
    mode: Mode,
    w: i32,
    height: i32,
    boxes: Vec<[i32; 4]>,
    places: Vec<[i32; 3]>,
    floor: i32,
    nt: i32,
    nb: i32,
    belt_feed: bool,
    x: i32,
    y: i32,
}

/// A route endpoint `{ t, ban, rate? }`.
#[derive(Clone, Debug)]
struct Ep {
    t: T,
    ban: Vec<i32>,
    rate: Option<f64>,
}

/// A `routes` entry `{ t, ban, rate?, out? }`.
#[derive(Clone, Debug)]
struct RouteTo {
    t: T,
    ban: Vec<i32>,
    rate: Option<f64>,
    out: Option<Ep>,
}

#[derive(Clone)]
struct Job {
    from: Option<Ep>,
    to: Option<RouteTo>,
    bank: Option<usize>,
    export_res: Option<String>,
    route_rate: f64,
}

/// A BFS node of `linkRoute`.
#[derive(Clone, Debug)]
struct Q {
    x: i32,
    y: i32,
    rot: i32,
    external: bool,
    prev: Option<usize>,
}

struct Edge {
    from: usize,
    to: usize,
    col: usize,
}

fn fixed2(x: f64) -> String {
    js::num_str(js::to_fixed_num(x, 2))
}

/// Shared lane bookkeeping (`producer`, `uses`, banks).
struct Book<'p> {
    producer: IndexMap<String, usize>,
    uses: IndexMap<String, Vec<usize>>,
    banks: IndexMap<String, Vec<usize>>,
    bank_list: Vec<Bank>,
    assigned: IndexMap<String, usize>,
    products: &'p IndexMap<String, crate::types::FedProduct>,
    lane_cap: f64,
}

impl Book<'_> {
    fn last_use(&self, k: &str) -> Option<usize> {
        if let Some(&b) = self.assigned.get(k) {
            return Some(self.bank_list[b].last);
        }
        if let Some(u) = self.uses.get(k) {
            return u.iter().copied().max();
        }
        self.producer.get(k).copied()
    }
    fn first_use(&self, k: &str) -> Option<usize> {
        if let Some(&b) = self.assigned.get(k) {
            return Some(self.bank_list[b].first);
        }
        self.producer.get(k).copied()
    }
    fn continues(&self, k: &str, r: usize) -> bool {
        self.first_use(k).is_some_and(|f| f <= r) && self.last_use(k).is_some_and(|l| r < l)
    }
    fn exits_at(&self, k: &str, r: usize) -> bool {
        self.products.get(k).is_some_and(|p| p.kind == "item") && self.last_use(k) == Some(r)
    }
    fn grants(&mut self, m: &M, k: &str, r: usize, split: bool) -> Result<Vec<String>, String> {
        if self.producer.contains_key(k) {
            return Ok(vec![k.to_string()]);
        }
        let cap = self.lane_cap;
        let mut left =
            m.s.item_feed
                .as_ref()
                .and_then(|f| f.get(k))
                .copied()
                .unwrap_or_else(|| m.s.inputs.get(k).copied().unwrap_or(f64::NAN) * m.share);
        if !split && left > cap + 1e-9 {
            return Err(format!(
                "no jam-free lanes: {k} needs {} items/s on one lane",
                fixed2(left)
            ));
        }
        let mut out = Vec::new();
        while left > 1e-9 {
            let mut bank = self.banks.get(k).and_then(|b| b.last().copied());
            let fresh = match bank {
                None => true,
                Some(b) => {
                    let b = &self.bank_list[b];
                    if split {
                        b.rate >= cap - 1e-9
                    } else {
                        b.rate + left > cap + 1e-9
                    }
                }
            };
            if fresh {
                let n = self.banks.get(k).map_or(0, |b| b.len());
                let id = format!("raw:{k}:{n}");
                self.bank_list.push(Bank {
                    id: id.clone(),
                    k: k.to_string(),
                    rate: 0.0,
                    first: r,
                    last: r,
                });
                let bi = self.bank_list.len() - 1;
                self.banks.entry(k.to_string()).or_default().push(bi);
                self.assigned.insert(id, bi);
                bank = Some(bi);
            }
            let b = &mut self.bank_list[bank.unwrap()];
            let take = js::min2(left, cap - b.rate);
            b.rate += take;
            b.last = r;
            left -= take;
            out.push(b.id.clone());
        }
        Ok(out)
    }
}

/// Two touching panels would mix their items; a free column between them helps.
pub(super) const MIXED_PANELS: &str = "no jam-free lanes: touching panels would mix two lanes";

fn fail(why: impl std::fmt::Display) -> String {
    format!("no jam-free lanes: {why}")
}

fn unit_cfg(s: &Stage) -> Option<Config> {
    s.unit_config.as_ref().map(|u| Config {
        unit: Some(u.clone()),
        ..Default::default()
    })
}

impl Ctx<'_> {
    pub(super) fn lanes(&mut self) -> Result<(), String> {
        let a = self.a;
        if self.erekir || self.phase {
            return Err("no jam-free lanes on Erekir yet".into());
        }
        if a.credits.as_ref().is_some_and(|c| !c.is_empty()) {
            return Err("no jam-free lanes for shared byproduct credits".into());
        }
        let banked = a.banked_lanes;
        let lane_cap = if banked { BUS_MAX_PHASE } else { BUS_MAX };
        let products = &a.fed.products;
        let mut book = Book {
            producer: IndexMap::new(),
            uses: IndexMap::new(),
            banks: IndexMap::new(),
            bank_list: Vec::new(),
            assigned: IndexMap::new(),
            products,
            lane_cap,
        };
        for li in 0..self.lines.len() {
            let s = &self.order[li];
            let outs: Vec<&String> = s.item_outputs.keys().collect();
            if s.return_items.truthy() || s.cyclic.as_ref().is_some_and(|c| !c.is_empty()) {
                return Err(fail("recipe loops need the shared bus"));
            }
            if s.random {
                return Err(fail("random outputs need byproduct exits"));
            }
            if outs.len() > 1 || s.discard_items.truthy() {
                return Err(fail(format!("{} makes several items", s.block)));
            }
            if outs.iter().any(|k| s.inputs.contains_key(*k)) {
                return Err(fail(format!("{} outputs one of its inputs", s.block)));
            }
            if s.lane.is_none() && s.inputs.len() as i32 > s.size + 1 {
                return Err(fail(format!(
                    "{} has more item inputs than its feeders can reach",
                    s.block
                )));
            }
            for k in outs {
                book.producer.insert(k.clone(), li);
            }
            let tiers: Vec<&Stage> = match &s.lane {
                Some(l) => l.iter().collect(),
                None => vec![s],
            };
            for t in tiers {
                for k in t.inputs.keys() {
                    if !book.uses.get(k).is_some_and(|u| u.contains(&li)) {
                        book.uses.entry(k.clone()).or_default().push(li);
                    }
                }
            }
        }
        let mut rows: Vec<Row> = Vec::new();
        for li in 0..self.lines.len() {
            let s = self.stages[li].clone();
            let tiers: Vec<Rc<Stage>> = match &s.lane {
                Some(l) => l.iter().map(|t| Rc::new(t.clone())).collect(),
                None => vec![s.clone()],
            };
            let lin = tiers.iter().map(|t| t.liquid_inputs.len()).max().unwrap();
            let lout = tiers.iter().map(|t| t.liquid_outputs.len()).max().unwrap();
            let mut consumed_keys: IndexSet<String> = IndexSet::new();
            for t in &tiers {
                consumed_keys.extend(t.inputs.keys().cloned());
            }
            let mut machines: Vec<M> = if s.lane.is_some() {
                tiers
                    .iter()
                    .map(|t| M {
                        s: t.clone(),
                        sz: t.size,
                        share: t.run.unwrap_or(1.0),
                        u: 0,
                        c: None,
                    })
                    .collect()
            } else {
                (0..s.count as usize)
                    .map(|_| M {
                        s: s.clone(),
                        sz: s.size,
                        share: s.run.unwrap_or(s.count) / s.count,
                        u: 0,
                        c: None,
                    })
                    .collect()
            };
            let mut feeds: Vec<Group> = Vec::new();
            for k in &consumed_keys {
                let users: Vec<usize> = (0..machines.len())
                    .filter(|&i| machines[i].s.inputs.contains_key(k))
                    .collect();
                if banked || a.fold != 0 {
                    let mut groups: IndexMap<String, Group> = IndexMap::new();
                    for &m in &users {
                        for id in book.grants(&machines[m], k, li, banked)? {
                            groups
                                .entry(id.clone())
                                .or_insert_with(|| Group {
                                    k: id.clone(),
                                    res: k.clone(),
                                    fed: vec![],
                                    rate: 0.0,
                                })
                                .fed
                                .push(m);
                        }
                    }
                    feeds.extend(groups.into_values());
                    continue;
                }
                let mut groups: Vec<Group> = Vec::new();
                for &m in &users {
                    let rate = machines[m].s.inputs[k] * machines[m].share;
                    if groups.is_empty()
                        || !book.producer.contains_key(k) && groups.last().unwrap().rate + rate > lane_cap + 1e-9
                    {
                        groups.push(Group {
                            k: k.clone(),
                            res: k.clone(),
                            fed: vec![],
                            rate: 0.0,
                        });
                    }
                    let g = groups.last_mut().unwrap();
                    g.fed.push(m);
                    g.rate += rate;
                }
                feeds.extend(groups);
            }
            let feeds_of = |m: usize| feeds.iter().filter(|f| f.fed.contains(&m)).count() as i32;
            let side = s.lane.is_none() && (0..machines.len()).any(|m| feeds_of(m) > s.size);
            let width;
            if s.lane.is_some() {
                let mut u = 1;
                for m in 0..machines.len() {
                    machines[m].u = u;
                    if feeds_of(m) > machines[m].sz {
                        return Err(fail(format!(
                            "{} has more item inputs than tiles on one face",
                            machines[m].s.block
                        )));
                    }
                    u += machines[m].sz;
                }
                width = u + 5;
            } else {
                let wide_row = !banked && side;
                let p = 3.max(
                    s.size
                        + if wide_row { 3 } else { 1 }
                        + if lin > 1 || lout > 1 || lin > 0 && lout > 0 {
                            2
                        } else if lin > 0 || lout > 0 {
                            1
                        } else {
                            0
                        },
                );
                let mut u = if wide_row { 3 } else { 1 };
                for m in 0..machines.len() {
                    if banked && side && feeds_of(m) > s.size {
                        u += 2;
                    }
                    machines[m].u = u;
                    u += p;
                }
                width = machines.last().unwrap().u + s.size + 1;
            }
            rows.push(Row {
                li,
                s: s.clone(),
                machines,
                width,
                consumed: feeds,
                side,
                mir: li % 2 == 1,
                wet: lin + lout > 0,
                pass: vec![],
                mode: Mode::None,
                w: 0,
                height: 0,
                boxes: vec![],
                places: vec![],
                floor: 0,
                nt: 0,
                nb: 0,
                belt_feed: false,
                x: 0,
                y: 0,
            });
        }
        for (k, rs) in &book.uses {
            if let Some(&p) = book.producer.get(k) {
                if rs.iter().any(|&r| r <= p) {
                    return Err(fail("recipe loops need the shared bus"));
                }
            }
        }
        for k in book.producer.keys() {
            if !book.uses.contains_key(k) && !products.get(k).is_some_and(|p| p.kind == "item") {
                return Err(fail(format!("{k} has no consumer or outlet")));
            }
        }
        let carry: Vec<String> = book.producer.keys().chain(book.assigned.keys()).cloned().collect();
        if a.fold != 0 {
            self.fold_lanes(&mut rows, &book, &carry)
        } else {
            self.plain_lanes(&mut rows, &book, &carry)
        }
    }

    fn lane_rate(&self, book: &Book, k: &str, fallback: f64) -> f64 {
        if let Some(&p) = book.producer.get(k) {
            let s = &self.order[p];
            return s.item_outputs.get(k).copied().unwrap_or(f64::NAN) * s.count;
        }
        if let Some(&b) = book.assigned.get(k) {
            return book.bank_list[b].rate;
        }
        book.products.get(k).map_or(fallback, |p| p.rate)
    }

    fn lane_tile(&mut self, block: &str, x: i32, y: i32, r: i32, rate: Option<f64>) -> Result<T, String> {
        let t = self.put1(block, x, y, r)?;
        if let Some(rate) = rate {
            self.tag(t, rate);
        }
        Ok(t)
    }

    // --- plain (snaking) lanes --------------------------------------------------------------------

    fn plain_lanes(&mut self, rows: &mut [Row], book: &Book, carry: &[String]) -> Result<(), String> {
        let a = self.a;
        let banked = a.banked_lanes;
        let lane_bridge = if banked { PHASE } else { SERPULO_BRIDGE };
        let lane_cap = book.lane_cap;
        let n_lines = self.lines.len();
        let crossings: Vec<Vec<String>> = (0..n_lines)
            .map(|k| {
                if k + 1 < n_lines {
                    carry.iter().filter(|c| book.continues(c, k)).cloned().collect()
                } else {
                    vec![]
                }
            })
            .collect();
        let mut outgoing: Vec<IndexMap<String, usize>> = rows.iter().map(|_| IndexMap::new()).collect();
        let mut edges: Vec<Edge> = Vec::new();
        let mut legs: [Vec<usize>; 2] = [vec![], vec![]];
        for w in rows.iter_mut() {
            w.pass = if banked {
                vec![]
            } else {
                carry
                    .iter()
                    .filter(|k| {
                        book.first_use(k).is_some_and(|f| f < w.li)
                            && book.last_use(k).is_some_and(|l| w.li < l)
                            && !w.consumed.iter().any(|f| &f.k == *k)
                    })
                    .cloned()
                    .collect()
            };
        }
        if banked {
            for k in carry {
                let stops: Vec<usize> = rows
                    .iter()
                    .filter(|w| w.consumed.iter().any(|f| &f.k == k) || book.producer.get(k) == Some(&w.li))
                    .map(|w| w.li)
                    .collect();
                let mut leg = |from: usize, to: usize, edges: &mut Vec<Edge>| {
                    edges.push(Edge { from, to, col: 0 });
                    let e = edges.len() - 1;
                    legs[from % 2].push(e);
                    outgoing[from].insert(k.clone(), e);
                };
                for i in 0..stops.len().saturating_sub(1) {
                    let (from, to) = (stops[i], stops[i + 1]);
                    if (to - from) % 2 == 0 {
                        rows[from + 1].pass.push(k.clone());
                        leg(from, from + 1, &mut edges);
                        leg(from + 1, to, &mut edges);
                    } else {
                        leg(from, to, &mut edges);
                    }
                }
            }
        }
        let mut turns_on = |side_l: bool, edges: &mut Vec<Edge>| -> i32 {
            if !banked {
                return crossings
                    .iter()
                    .enumerate()
                    .filter(|(r, _)| (r % 2 == 1) == side_l)
                    .map(|(_, c)| c.len() as i32)
                    .fold(0, i32::max);
            }
            let list = &mut legs[if side_l { 1 } else { 0 }];
            js::sort_by(list, |&a, &b| {
                let (ea, eb) = (&edges[a], &edges[b]);
                if ea.from != eb.from {
                    ea.from as f64 - eb.from as f64
                } else {
                    ea.to as f64 - eb.to as f64
                }
            });
            let mut end: Vec<usize> = Vec::new();
            for &e in list.iter() {
                let col = end.iter().position(|&to| to < edges[e].from).unwrap_or(end.len());
                if col == end.len() {
                    end.push(edges[e].to);
                } else {
                    end[col] = edges[e].to;
                }
                edges[e].col = col;
            }
            end.len() as i32
        };
        let lw = rows.iter().map(|w| w.width).fold(2, i32::max);
        let east = lw + turns_on(false, &mut edges);
        let west = -1 - turns_on(true, &mut edges);
        self.relay_block = true;
        let mut base = 0;
        let mut chains: Vec<Vec<Option<T>>> = Vec::new();
        let mut arriving: IndexMap<String, T> = IndexMap::new();
        for wi in 0..rows.len() {
            let li = rows[wi].li;
            let s = rows[wi].s.clone();
            let mir = rows[wi].mir;
            let side = rows[wi].side;
            let e = if mir { L } else { R };
            let xf = |u: i32| if mir { lw - 1 - u } else { u };
            let start_x = if mir { east } else { west };
            let end_x = if mir { west } else { east };
            let turn_x = |t: usize| if mir { -1 - t as i32 } else { lw + t as i32 };
            let pass = rows[wi].pass.clone();
            let consumed = rows[wi].consumed.clone();
            let l0 = base + if pass.is_empty() { 0 } else { pass.len() as i32 + 1 };
            let yc = if consumed.is_empty() {
                l0
            } else {
                l0 + 3 + a.lane_pitch * (consumed.len() as i32 - 1)
            };
            let lane_y = |j: usize| yc - 3 - a.lane_pitch * j as i32;
            let top_y = yc + rows[wi].machines.iter().map(|m| m.sz).max().unwrap();
            self.lines[li].y0 = base;
            self.lines[li].bus_y = top_y + 2;
            self.lines[li].top_y = top_y;
            let keep = |c: &mut Ctx, u: i32, y: i32| {
                c.no_relay.insert((xf(u), y));
            };
            for mi in 0..rows[wi].machines.len() {
                let m = rows[wi].machines[mi].clone();
                let (u, sz) = (m.u, m.sz);
                let cx = xf(u) - if mir { sz - 1 } else { 0 } + lo(sz);
                let cy = yc + lo(sz);
                let t = self.put(
                    &m.s.block,
                    cx,
                    cy,
                    if s.lane.is_some() { e } else { 0 },
                    unit_cfg(&m.s),
                    sz,
                )?;
                let body = if s.lane.is_some() {
                    self.body(cx, cy, sz, t, Some(m.s.clone()), None, top_y)
                } else {
                    self.body(cx, cy, sz, t, Some(m.s.clone()), Some(li), 0)
                };
                self.crafters.push(body);
                rows[wi].machines[mi].c = Some(body);
                if m.s.power {
                    self.consumers.push(body);
                }
                for u2 in u - 1..=u + sz {
                    keep(self, u2, yc - 1);
                }
            }
            if s.lane.is_some() {
                let m = rows[wi].machines.last().unwrap().clone();
                let c = self.bodies[m.c.unwrap()].clone();
                let d_e = if mir { -1 } else { 1 };
                let face_x = c.x + d_e * if mir { self.tlo(c.t) } else { self.thi(c.t) };
                self.outs.insert(
                    s.out.clone(),
                    Out {
                        t: c.t,
                        mark: Some((face_x, c.y)),
                        side: Some(if mir { "west" } else { "east" }.into()),
                    },
                );
                for dx in 1..=4 {
                    for dy in -(3.min(self.tlo(c.t)))..=3.min(self.thi(c.t)) {
                        self.reserved.insert((face_x + d_e * dx, c.y + dy));
                    }
                }
                if m.u + m.sz + 4 > lw {
                    return Err(fail("no room for the payload exit"));
                }
            }
            let destination =
                |c: &mut Ctx, arriving: &mut IndexMap<String, T>, k: &str, y: i32| -> Result<Option<T>, String> {
                    let kr = c.lane_rate(book, k, BUS_MAX_PHASE);
                    if book.continues(k, li) {
                        let col = if banked {
                            edges[outgoing[li][k]].col
                        } else {
                            crossings[li].iter().position(|x| x == k).map_or(usize::MAX, |p| p)
                        };
                        let corner = c.lane_tile(lane_bridge, turn_x(col), y, U, Some(kr))?;
                        arriving.insert(k.to_string(), corner);
                        return Ok(Some(corner));
                    }
                    if book.exits_at(k, li) {
                        let out = c.put1(lane_bridge, end_x, y, e)?;
                        c.reserve(out, 1);
                        c.tag(out, kr);
                        c.no_relay.insert((end_x, y - 1));
                        c.no_relay.insert((end_x, y + 1));
                        c.outs.insert(
                            k.to_string(),
                            Out {
                                t: out,
                                mark: None,
                                side: None,
                            },
                        );
                        return Ok(Some(out));
                    }
                    Ok(None)
                };
            let source = |c: &mut Ctx,
                          arriving: &mut IndexMap<String, T>,
                          chains: &mut Vec<Vec<Option<T>>>,
                          k: &str,
                          y: i32,
                          rate: f64|
             -> Result<T, String> {
                let kr = c.lane_rate(book, k, rate);
                if let Some(from) = arriving.shift_remove(k) {
                    let fx = c.ts[from].x;
                    let corner = c.lane_tile(lane_bridge, fx, y, e, Some(kr))?;
                    chains.push(vec![Some(from), Some(corner)]);
                    return Ok(corner);
                }
                if rate > lane_cap + 1e-9 {
                    return Err(fail(format!("{k} needs {} items/s on one lane", fixed2(rate))));
                }
                let port = c.put1(lane_bridge, start_x, y, e)?;
                c.reserve(port, -1);
                let bank = book.assigned.get(k).map(|&b| &book.bank_list[b]);
                let r = bank.map_or(rate, |b| b.rate);
                c.tag(port, r);
                let res = bank.map_or(k.to_string(), |b| b.k.clone());
                c.append_item(&res, port, r);
                Ok(port)
            };
            for (i, k) in pass.iter().enumerate() {
                let src = source(self, &mut arriving, &mut chains, k, base + i as i32, 0.0)?;
                let dst = destination(self, &mut arriving, k, base + i as i32)?;
                chains.push(vec![Some(src), dst]);
            }
            let mut gate_at: HashMap<(i32, usize), i32> = HashMap::new();
            let mut last_gate: HashMap<usize, i32> = HashMap::new();
            for mi in 0..rows[wi].machines.len() {
                let m = &rows[wi].machines[mi];
                let mut off = -1;
                for (j, f) in consumed.iter().enumerate() {
                    if !f.fed.contains(&mi) {
                        continue;
                    }
                    off = (off + 1).max(last_gate.get(&j).map_or(0, |&g| g + 2 - m.u));
                    if side && off == m.sz {
                        gate_at.insert((m.u, j), m.u - 2);
                        continue;
                    }
                    if off >= m.sz {
                        return Err(fail(format!(
                            "{} has no free face tile for its {} feeder",
                            m.s.block, f.k
                        )));
                    }
                    last_gate.insert(j, m.u + off);
                    gate_at.insert((m.u, j), m.u + off);
                }
            }
            for (j, f) in consumed.iter().enumerate() {
                let (k, rate) = (&f.k, f.rate);
                let y = lane_y(j);
                let mut points: Vec<Option<T>> = vec![Some(source(self, &mut arriving, &mut chains, k, y, rate)?)];
                for (i, &mi) in f.fed.iter().enumerate() {
                    let u = rows[wi].machines[mi].u;
                    let g = gate_at[&(u, j)];
                    let sideways = g < u;
                    let prev = points.last().copied().flatten();
                    if i > 0 && prev.is_some_and(|p| (xf(g) - self.ts[p].x).abs() < 2) {
                        if banked {
                            return Err(fail("adjacent gates would narrow a phase bank"));
                        }
                        let p = prev.unwrap();
                        points.pop();
                        let pk = (self.ts[p].x, self.ts[p].y);
                        self.occupied.shift_remove(&pk);
                        self.tiles.shift_remove(&pk);
                        if self.ts[p].block == PHASE {
                            self.drop_consumer(p);
                        }
                        self.put1("titanium-conveyor", xf(g - 1), y, e)?;
                    } else {
                        let kr = self.lane_rate(book, k, rate);
                        points.push(Some(self.lane_tile(lane_bridge, xf(g - 1), y, e, Some(kr))?));
                    }
                    self.put1("underflow-gate", xf(g), y, 0)?;
                    keep(self, g, y - 1);
                    keep(self, g - 1, y - 1);
                    keep(self, g - 1, y + 1);
                    let in_each = s.inputs.get(k).copied().unwrap_or(BUS_MAX);
                    if sideways {
                        for dy in [-1, 1] {
                            keep(self, u - 1, yc + dy);
                        }
                        let a1 = self.lane_tile(lane_bridge, xf(g), y + 1, U, Some(in_each))?;
                        let a2 = self.lane_tile(lane_bridge, xf(g), yc, e, Some(in_each))?;
                        let a3 = self.lane_tile(lane_bridge, xf(u - 1), yc, e, Some(in_each))?;
                        chains.push(vec![Some(a1), Some(a2), Some(a3)]);
                    } else {
                        let a1 = self.lane_tile(lane_bridge, xf(g), y + 1, U, Some(in_each))?;
                        let a2 = self.lane_tile(lane_bridge, xf(g), yc - 1, U, Some(in_each))?;
                        chains.push(vec![Some(a1), Some(a2)]);
                    }
                    let last = i == f.fed.len() - 1;
                    // `after`: the destination (last gate) or `true`.
                    let after: Option<Option<T>> = if last {
                        destination(self, &mut arriving, k, y)?.map(Some)
                    } else {
                        Some(None)
                    };
                    if after.is_some() {
                        let kr = self.lane_rate(book, k, rate);
                        points.push(Some(self.lane_tile(lane_bridge, xf(g + 1), y, e, Some(kr))?));
                    } else {
                        keep(self, g + 1, y);
                    }
                    if last {
                        if let Some(Some(d)) = after {
                            points.push(Some(d));
                        }
                    }
                }
                let mut i = 0;
                while i < points.len() {
                    chains.push(vec![points[i], points.get(i + 1).copied().flatten()]);
                    i += 2;
                }
            }
            if let Some(made) = s.item_outputs.keys().next().filter(|_| s.lane.is_none()) {
                let rate = s.item_outputs[made] * s.count;
                if rate > lane_cap + 1e-9 {
                    return Err(fail(format!("{made} collection needs {} items/s", fixed2(rate))));
                }
                let mut take: Vec<Option<T>> = Vec::new();
                for mi in 0..rows[wi].machines.len() {
                    let u = rows[wi].machines[mi].u;
                    take.push(Some(self.lane_tile(lane_bridge, xf(u), top_y, e, Some(rate))?));
                }
                let end = destination(self, &mut arriving, made, top_y)?;
                let Some(end) = end else {
                    return Err(fail(format!("{made} has no destination")));
                };
                take.push(Some(end));
                chains.push(take);
            }
            base = top_y
                + 2
                + if rows[wi].wet || rows.get(li + 1).is_some_and(|r| r.wet) {
                    1
                } else {
                    0
                };
        }
        for points in &chains {
            let pts: Vec<T> = points.iter().map(|p| p.expect("lane chain end")).collect();
            self.chain(&pts)?;
        }
        self.lane_box = true;
        Ok(())
    }

    // --- folded lanes ---------------------------------------------------------------------------

    fn fold_lanes(&mut self, rows: &mut [Row], book: &Book, carry: &[String]) -> Result<(), String> {
        let a = self.a;
        let banked = a.banked_lanes;
        let fold = a.fold;
        let lane_bridge = if banked { PHASE } else { SERPULO_BRIDGE };
        let lane_cap = book.lane_cap;
        let products = book.products;
        let mut routes: IndexMap<String, Vec<RouteTo>> = IndexMap::new();
        let mut roots: IndexMap<String, Ep> = IndexMap::new();
        let mut rem_rate: IndexMap<String, f64> = IndexMap::new();
        let mut local_links: Vec<Vec<T>> = Vec::new();
        let take_of = |m: &M, res: &str| {
            m.s.item_feed
                .as_ref()
                .and_then(|f| f.get(res))
                .copied()
                .unwrap_or_else(|| m.s.inputs.get(res).copied().unwrap_or(0.0) * m.share)
        };
        self.relay_block = true;
        let gate_col = |col: i32, j: i32, sz: i32| {
            1 + sz * col
                + if sz == 2 {
                    if j == 0 {
                        col % 2
                    } else {
                        1 - col % 2
                    }
                } else {
                    j
                }
        };
        for r in rows.iter_mut() {
            Self::panel(a, r)?;
        }
        let unit_rows: Vec<usize> = (0..rows.len()).filter(|&i| rows[i].s.lane.is_some()).collect();
        let mut crafter_rows: Vec<usize> = (0..rows.len()).filter(|&i| rows[i].s.lane.is_none()).collect();
        {
            let rs = &*rows;
            if a.fold_order == 3 {
                // Fit short panels into the stepped payload bay before placing taller rows.
                crafter_rows.sort_by_key(|&i| (rs[i].height, -rs[i].w));
            } else if a.fold_order == 1 {
                js::sort_by(&mut crafter_rows, |&x, &y| {
                    let (a, b) = (&rs[x], &rs[y]);
                    if b.height - a.height != 0 {
                        (b.height - a.height) as f64
                    } else {
                        (b.w - a.w) as f64
                    }
                });
            } else if a.fold_order == 2 {
                js::sort_by(&mut crafter_rows, |&x, &y| {
                    let (a, b) = (&rs[x], &rs[y]);
                    if b.w - a.w != 0 {
                        (b.w - a.w) as f64
                    } else {
                        (b.height - a.height) as f64
                    }
                });
            } else {
                js::sort_by(&mut crafter_rows, |&x, &y| {
                    let (a, b) = (&rs[x], &rs[y]);
                    let d = b.w * b.height - a.w * a.height;
                    if d != 0 {
                        d as f64
                    } else {
                        (b.height - a.height) as f64
                    }
                });
            }
            if a.bay_first && unit_rows.first().is_some_and(|&u| rs[u].machines.len() == 5) {
                let priority = |r: &Row| -> i32 {
                    if r.w <= 12 && r.height <= 6 && r.wet {
                        0
                    } else if r.mode == Mode::SplitFace && r.s.size == 3 {
                        1
                    } else if r.mode == Mode::Dual {
                        2
                    } else if r.w == 4 {
                        3
                    } else {
                        4
                    }
                };
                js::sort_by(&mut crafter_rows, |&x, &y| (priority(&rs[x]) - priority(&rs[y])) as f64);
            }
        }
        let mut placed: Vec<[i32; 4]> = Vec::new();
        let collides = |placed: &[[i32; 4]], boxes: &[[i32; 4]], px: i32, py: i32, gx: i32, gy: i32| {
            boxes.iter().any(|&[x0, y0, x1, y1]| {
                placed.iter().any(|&[ax0, ay0, ax1, ay1]| {
                    px + x0 < ax1 + gx && px + x1 + gx > ax0 && py + y0 < ay1 + gy && py + y1 + gy > ay0
                })
            })
        };
        let commit = |placed: &mut Vec<[i32; 4]>, r: &mut Row, px: i32, py: i32| {
            r.x = px;
            r.y = py;
            for &[x0, y0, x1, y1] in &r.boxes {
                placed.push([px + x0, py + y0, px + x1, py + y1]);
            }
        };
        if a.unit_turn != 0 && !unit_rows.is_empty() {
            for &u in &unit_rows {
                let mut done = false;
                let mut py = 0;
                while !done {
                    let mut px = 0;
                    while px + rows[u].w <= fold {
                        if !collides(&placed, &rows[u].boxes, px, py, 1, 1) {
                            commit(&mut placed, &mut rows[u], px, py);
                            done = true;
                            break;
                        }
                        px += 1;
                    }
                    py += 1;
                }
            }
            for &r in &crafter_rows {
                let mut done = false;
                let mut py = 0;
                while !done {
                    let mut px = 0;
                    while px + rows[r].w <= fold {
                        let g = if a.bay_first && px == 22 && py == 0 { 0 } else { 1 };
                        if !collides(&placed, &rows[r].boxes, px, py, g, g) {
                            commit(&mut placed, &mut rows[r], px, py);
                            done = true;
                            break;
                        }
                        px += 1;
                    }
                    py += 1;
                }
            }
        } else {
            let gx = if unit_rows.is_empty() && !a.panel_gap { 0 } else { 1 };
            for &r in &crafter_rows {
                let mut done = false;
                let mut py = 0;
                while !done {
                    let mut px = 0;
                    while px + rows[r].w <= fold {
                        if !collides(&placed, &rows[r].boxes, px, py, gx, 1) {
                            commit(&mut placed, &mut rows[r], px, py);
                            done = true;
                            break;
                        }
                        px += 1;
                    }
                    py += 1;
                }
            }
            let mut sy = if crafter_rows.is_empty() {
                0
            } else {
                crafter_rows.iter().map(|&r| rows[r].y + rows[r].height).max().unwrap() + 1
            };
            for &u in &unit_rows {
                rows[u].x = js::floor_div(fold - rows[u].w, 2).min(2);
                rows[u].y = sy;
                sy += rows[u].height + 1;
            }
        }
        let y_top = rows.iter().map(|r| r.y + r.height).fold(0, i32::max);
        for ri in 0..rows.len() {
            let li = rows[ri].li;
            let s = rows[ri].s.clone();
            let (rx, ry) = (rows[ri].x, rows[ri].y);
            let mode = rows[ri].mode;
            if mode == Mode::UnitTurn {
                self.lines[li].y0 = ry;
                self.lines[li].bus_y = ry;
                self.lines[li].top_y = ry + rows[ri].height;
                let top = self.lines[li].top_y;
                for i in 0..rows[ri].machines.len() {
                    let m = rows[ri].machines[i].clone();
                    let aa = lo(m.sz);
                    let [px, py, rot] = rows[ri].places[i];
                    let (cx, cy) = (rx + px + aa, ry + py + aa);
                    let t = self.put(&m.s.block, cx, cy, rot, unit_cfg(&m.s), m.sz)?;
                    let body = self.body(cx, cy, m.sz, t, Some(m.s.clone()), None, top);
                    rows[ri].machines[i].c = Some(body);
                    self.crafters.push(body);
                    if m.s.power {
                        self.consumers.push(body);
                    }
                }
            } else if mode == Mode::Pumps {
                let sz = s.size;
                let aa = lo(sz);
                self.lines[li].top_y = ry + sz;
                for i in 0..rows[ri].machines.len() {
                    let (x, y) = (rx + (i as i32 / 2) * sz + aa, ry + (i as i32 % 2) * (sz + 1) + aa);
                    let t = self.put(&s.block, x, y, 0, None, sz)?;
                    let body = self.body(x, y, sz, t, Some(s.clone()), Some(li), 0);
                    rows[ri].machines[i].c = Some(body);
                    self.crafters.push(body);
                    if s.power {
                        self.consumers.push(body);
                    }
                }
                continue;
            } else if mode == Mode::Dual {
                let sz = s.size;
                let k = rows[ri].consumed.len() as i32;
                let (nt, nb) = (rows[ri].nt, rows[ri].nb);
                let bot_out = ry;
                let yc_bot = ry + 1;
                let bot_in = yc_bot + sz;
                let yc_top = bot_in + 3 + 2 * k;
                let top_in = yc_top - 1;
                let top_out = yc_top + sz;
                self.lines[li].y0 = ry;
                self.lines[li].bus_y = yc_top;
                self.lines[li].top_y = top_out;
                let n = rows[ri].machines.len();
                let top_ms: Vec<usize> = (0..(nt as usize).min(n)).collect();
                let bot_ms: Vec<usize> = (nt as usize..n).collect();
                for (half, list, yc) in [(0, &top_ms, yc_top), (1, &bot_ms, yc_bot)] {
                    let _ = half;
                    for (i, &mi) in list.iter().enumerate() {
                        let aa = lo(sz);
                        rows[ri].machines[mi].u = 1 + i as i32 * sz;
                        let u = rows[ri].machines[mi].u;
                        let (cx, cy) = (rx + u + aa, yc + aa);
                        let t = self.put(&s.block, cx, cy, 0, None, sz)?;
                        let body = self.body(cx, cy, sz, t, Some(s.clone()), Some(li), 0);
                        rows[ri].machines[mi].c = Some(body);
                        self.crafters.push(body);
                        if s.power {
                            self.consumers.push(body);
                        }
                    }
                }
                let made = s.item_outputs.keys().next().cloned();
                let made_rate = made.as_ref().map_or(f64::NAN, |m| s.item_outputs[m] * s.count);
                let Some(made) = made.filter(|_| !(made_rate > lane_cap + 1e-9)) else {
                    return Err(fail("cannot collect folded output"));
                };
                let mut p_top = Vec::new();
                for &mi in &top_ms {
                    let u = rows[ri].machines[mi].u;
                    p_top.push(self.lane_tile(lane_bridge, rx + u, top_out, R, Some(made_rate))?);
                }
                let mut p_bot = Vec::new();
                for &mi in &bot_ms {
                    let u = rows[ri].machines[mi].u;
                    p_bot.push(self.lane_tile(lane_bridge, rx + u, bot_out, R, Some(made_rate))?);
                }
                let collector = self.lane_tile(lane_bridge, rx + nt * sz + 2, top_out, R, Some(made_rate))?;
                let bot_end = self.lane_tile(lane_bridge, rx + nt * sz + 2, bot_out, U, Some(made_rate))?;
                p_top.push(collector);
                p_bot.push(bot_end);
                local_links.push(p_top);
                local_links.push(p_bot);
                local_links.push(vec![bot_end, collector]);
                roots.insert(
                    made.clone(),
                    Ep {
                        t: collector,
                        ban: vec![L, 3],
                        rate: None,
                    },
                );
                let consumed = rows[ri].consumed.clone();
                for (j, f) in consumed.iter().enumerate() {
                    let j = j as i32;
                    let mut rem = rem_rate
                        .get(&f.k)
                        .copied()
                        .unwrap_or_else(|| self.lane_rate(book, &f.k, BUS_MAX_PHASE));
                    let in_each = s.inputs.get(&f.res).copied().unwrap_or(BUS_MAX);
                    let lane_y = bot_in + 2 + 2 * j;
                    let mut cols: Vec<i32> = Vec::new();
                    for &m in &f.fed {
                        let c = m as i32 % nt;
                        if !cols.contains(&c) {
                            cols.push(c);
                        }
                    }
                    js::sort_by(&mut cols, |a, b| (a - b) as f64);
                    let mut last: Option<T> = None;
                    for (ci, &col) in cols.iter().enumerate() {
                        let g = gate_col(col, j, sz);
                        let gx = rx + g;
                        let adj_prev = ci > 0 && g == gate_col(cols[ci - 1], j, sz) + 1;
                        let adj_next = ci + 1 < cols.len() && gate_col(cols[ci + 1], j, sz) == g + 1;
                        if !adj_prev {
                            let before = self.lane_tile(lane_bridge, gx - 1, lane_y, R, Some(rem))?;
                            self.no_relay.insert((gx - 1, lane_y - 1));
                            self.no_relay.insert((gx - 1, lane_y + 1));
                            if ci != 0 {
                                local_links.push(vec![last.expect("lane link"), before]);
                            } else {
                                routes.entry(f.k.clone()).or_default().push(RouteTo {
                                    t: before,
                                    ban: vec![R],
                                    rate: Some(rem),
                                    out: None,
                                });
                            }
                        }
                        self.put1("underflow-gate", gx, lane_y, 0)?;
                        self.no_relay.insert((gx, lane_y - 1));
                        self.no_relay.insert((gx, lane_y + 1));
                        let need_top = top_ms.get(col as usize).is_some_and(|m| f.fed.contains(m));
                        let need_bot = col < nb && bot_ms.get(col as usize).is_some_and(|m| f.fed.contains(m));
                        if need_top {
                            let elbow = self.lane_tile(lane_bridge, gx, lane_y + 1, U, Some(in_each))?;
                            self.no_relay.insert((gx - 1, top_in));
                            self.no_relay.insert((gx + 1, top_in));
                            let t2 = self.lane_tile(lane_bridge, gx, top_in, U, Some(in_each))?;
                            local_links.push(vec![elbow, t2]);
                            rem = js::max2(0.0, rem - take_of(&rows[ri].machines[top_ms[col as usize]], &f.res));
                        }
                        if need_bot {
                            let elbow = self.lane_tile(lane_bridge, gx, lane_y - 1, 3, Some(in_each))?;
                            self.no_relay.insert((gx - 1, bot_in));
                            self.no_relay.insert((gx + 1, bot_in));
                            let t2 = self.lane_tile(lane_bridge, gx, bot_in, 3, Some(in_each))?;
                            local_links.push(vec![elbow, t2]);
                            rem = js::max2(0.0, rem - take_of(&rows[ri].machines[bot_ms[col as usize]], &f.res));
                        }
                        if !adj_next {
                            if ci < cols.len() - 1 || book.continues(&f.k, li) {
                                last = Some(self.lane_tile(lane_bridge, gx + 1, lane_y, R, Some(rem))?);
                                self.no_relay.insert((gx + 1, lane_y - 1));
                                self.no_relay.insert((gx + 1, lane_y + 1));
                            } else {
                                self.no_relay.insert((gx + 1, lane_y));
                            }
                        }
                    }
                    rem_rate.insert(f.k.clone(), rem);
                    if book.continues(&f.k, li) {
                        routes.get_mut(&f.k).unwrap().last_mut().unwrap().out = Some(Ep {
                            t: last.expect("lane out"),
                            ban: vec![L],
                            rate: Some(rem),
                        });
                    }
                }
                continue;
            } else {
                let yc = ry + rows[ri].floor;
                self.lines[li].y0 = ry;
                self.lines[li].bus_y = yc;
                self.lines[li].top_y = yc + rows[ri].machines.iter().map(|m| m.sz).max().unwrap();
                let top = self.lines[li].top_y;
                for i in 0..rows[ri].machines.len() {
                    let m = rows[ri].machines[i].clone();
                    let aa = lo(m.sz);
                    if matches!(mode, Mode::Tight | Mode::TightWet | Mode::SplitFace) {
                        rows[ri].machines[i].u = 1 + i as i32 * m.sz;
                    }
                    let u = rows[ri].machines[i].u;
                    let (cx, cy) = (rx + u + aa, if s.lane.is_some() { yc } else { yc + aa });
                    let t = self.put(
                        &m.s.block,
                        cx,
                        cy,
                        if s.lane.is_some() { R } else { 0 },
                        unit_cfg(&m.s),
                        m.sz,
                    )?;
                    let body = if s.lane.is_some() {
                        self.body(cx, cy, m.sz, t, Some(m.s.clone()), None, top)
                    } else {
                        self.body(cx, cy, m.sz, t, Some(m.s.clone()), Some(li), 0)
                    };
                    rows[ri].machines[i].c = Some(body);
                    self.crafters.push(body);
                    if m.s.power {
                        self.consumers.push(body);
                    }
                }
            }
            let top_y = self.lines[li].top_y;
            if s.lane.is_some() {
                let lm = rows[ri].machines.last().unwrap().clone();
                let c = self.bodies[lm.c.unwrap()].clone();
                let rot = self.ts[c.t].rot;
                let (de, dn) = dir(rot);
                let face_x = c.x
                    + if de > 0 {
                        self.thi(c.t)
                    } else if de < 0 {
                        -self.tlo(c.t)
                    } else {
                        0
                    };
                let face_y = c.y
                    + if dn > 0 {
                        self.thi(c.t)
                    } else if dn < 0 {
                        -self.tlo(c.t)
                    } else {
                        0
                    };
                self.outs.insert(
                    s.out.clone(),
                    Out {
                        t: c.t,
                        mark: Some((face_x, face_y)),
                        side: Some(SIDES[rot.rem_euclid(4) as usize].into()),
                    },
                );
                let naval = lm.s.naval.truthy();
                let dx_max = if self.ts[c.t].block == "naval-factory" || naval {
                    5
                } else {
                    4
                };
                let dy_lo = if naval { 4 } else { 3.min(self.tlo(c.t)) };
                let dy_hi = if naval { 4 } else { 3.min(self.thi(c.t)) };
                for dx in 1..=dx_max {
                    for dy in -dy_lo..=dy_hi {
                        self.reserved
                            .insert((face_x + de * dx - dn * dy, face_y + dn * dx + de * dy));
                    }
                }
            } else if let Some(made) = s.item_outputs.keys().next() {
                let made_rate = s.item_outputs[made] * s.count;
                if made_rate > lane_cap + 1e-9 {
                    return Err(fail("cannot collect folded output"));
                }
                let mut p = Vec::new();
                for i in 0..rows[ri].machines.len() {
                    let u = rows[ri].machines[i].u;
                    let x = if mode == Mode::SplitFace {
                        rx + u + if i % 2 == 0 { 0 } else { s.size - 1 }
                    } else {
                        rx + u
                    };
                    p.push(self.lane_tile(lane_bridge, x, top_y, R, Some(made_rate))?);
                }
                if mode == Mode::TightWet {
                    for m in &rows[ri].machines {
                        self.no_relay.insert((rx + m.u + 1, top_y));
                        self.no_relay.insert((rx + m.u + 1, top_y + 1));
                    }
                }
                let root = *p.last().unwrap();
                local_links.push(p);
                let ban = if mode == Mode::SplitFace || rows[ri].machines.len() > 1 {
                    vec![L, 3]
                } else {
                    vec![3]
                };
                roots.insert(
                    made.clone(),
                    Ep {
                        t: root,
                        ban,
                        rate: None,
                    },
                );
            }
            if s.lane.is_some() {
                self.fold_unit_gates(&rows[ri], book, &mut routes)?;
                continue;
            }
            let yc = ry + rows[ri].floor;
            let feeds = rows[ri].consumed.clone();
            let mut gates: HashMap<(i32, usize), i32> = HashMap::new();
            if matches!(mode, Mode::Tight | Mode::TightWet | Mode::SplitFace) {
                for (i, m) in rows[ri].machines.iter().enumerate() {
                    for (j, f) in feeds.iter().enumerate() {
                        if f.fed.contains(&i) {
                            let col = if mode == Mode::SplitFace && j as i32 == s.size {
                                m.u + if i % 2 == 0 { s.size - 1 } else { 0 }
                            } else {
                                gate_col(i as i32, j as i32, s.size)
                            };
                            gates.insert((m.u, j), col);
                        }
                    }
                }
            } else {
                let mut previous: HashMap<usize, i32> = HashMap::new();
                for (mi, m) in rows[ri].machines.iter().enumerate() {
                    let mut off = -1;
                    for (j, f) in feeds.iter().enumerate() {
                        if !f.fed.contains(&mi) {
                            continue;
                        }
                        off = (off + 1).max(previous.get(&j).copied().unwrap_or(-100) + 2 - m.u);
                        if off == m.sz && rows[ri].side {
                            gates.insert((m.u, j), m.u - 2);
                            continue;
                        }
                        if off >= m.sz {
                            return Err(fail("folded feed ran out of face tiles"));
                        }
                        previous.insert(j, m.u + off);
                        gates.insert((m.u, j), m.u + off);
                    }
                }
            }
            let belt_feed = rows[ri].belt_feed;
            for (j, f) in feeds.iter().enumerate() {
                let mut rem = rem_rate
                    .get(&f.k)
                    .copied()
                    .unwrap_or_else(|| self.lane_rate(book, &f.k, BUS_MAX_PHASE));
                let in_each = s.inputs.get(&f.res).copied().unwrap_or(BUS_MAX);
                let top_feed = mode == Mode::SplitFace && j as i32 == s.size;
                let drop = belt_feed
                    || top_feed
                        && a.split_banks
                        && f.fed.iter().all(|&m| {
                            rows[ri].machines[m].s.inputs.get(&f.res).copied().unwrap_or(f64::NAN) <= BUS_MAX
                        });
                let lane_y = if top_feed {
                    top_y + 2
                } else {
                    yc - if belt_feed { 2 } else { 3 } - 2 * j as i32
                };
                let mut last: Option<T> = None;
                for (i, &mi) in f.fed.iter().enumerate() {
                    let m = rows[ri].machines[mi].clone();
                    let g = gates[&(m.u, j)];
                    let gx = rx + g;
                    let face_x = rx + m.u;
                    let adj_prev = i > 0
                        && gates
                            .get(&(rows[ri].machines[f.fed[i - 1]].u, j))
                            .is_some_and(|&p| g == p + 1);
                    let adj_next = i + 1 < f.fed.len()
                        && gates
                            .get(&(rows[ri].machines[f.fed[i + 1]].u, j))
                            .is_some_and(|&n| n == g + 1);
                    if !adj_prev {
                        let before = self.lane_tile(lane_bridge, gx - 1, lane_y, R, Some(rem))?;
                        self.no_relay.insert((gx - 1, lane_y - 1));
                        self.no_relay.insert((gx - 1, lane_y + 1));
                        if i != 0 {
                            local_links.push(vec![last.expect("lane link"), before]);
                        } else {
                            routes.entry(f.k.clone()).or_default().push(RouteTo {
                                t: before,
                                ban: vec![R],
                                rate: Some(rem),
                                out: None,
                            });
                        }
                    }
                    self.put1("underflow-gate", gx, lane_y, 0)?;
                    self.no_relay.insert((gx, lane_y - 1));
                    self.no_relay.insert((gx, lane_y + 1));
                    let face_y = if top_feed { top_y } else { yc - 1 };
                    if drop {
                        self.no_relay.insert((gx - 1, face_y));
                        self.no_relay.insert((gx + 1, face_y));
                        if top_feed {
                            self.put1("titanium-conveyor", gx, face_y + 1, 3)?;
                        }
                        self.put1("titanium-conveyor", gx, face_y, if top_feed { 3 } else { U })?;
                    } else {
                        let elbow = self.lane_tile(
                            lane_bridge,
                            gx,
                            if top_feed { lane_y - 1 } else { lane_y + 1 },
                            if top_feed { 3 } else { U },
                            Some(in_each),
                        )?;
                        if g < m.u {
                            self.no_relay.insert((face_x - 1, yc - 1));
                            self.no_relay.insert((face_x - 1, yc + 1));
                            let t2 = self.lane_tile(lane_bridge, gx, yc, R, Some(in_each))?;
                            let t3 = self.lane_tile(lane_bridge, face_x - 1, yc, R, Some(in_each))?;
                            local_links.push(vec![elbow, t2, t3]);
                        } else {
                            self.no_relay.insert((gx - 1, face_y));
                            self.no_relay.insert((gx + 1, face_y));
                            let t2 =
                                self.lane_tile(lane_bridge, gx, face_y, if top_feed { 3 } else { U }, Some(in_each))?;
                            local_links.push(vec![elbow, t2]);
                        }
                    }
                    rem = js::max2(0.0, rem - take_of(&m, &f.res));
                    if !adj_next {
                        if i < f.fed.len() - 1 || book.continues(&f.k, li) {
                            last = Some(self.lane_tile(lane_bridge, gx + 1, lane_y, R, Some(rem))?);
                            self.no_relay.insert((gx + 1, lane_y - 1));
                            self.no_relay.insert((gx + 1, lane_y + 1));
                        } else {
                            self.no_relay.insert((gx + 1, lane_y));
                        }
                    }
                }
                rem_rate.insert(f.k.clone(), rem);
                if book.continues(&f.k, li) {
                    routes.get_mut(&f.k).unwrap().last_mut().unwrap().out = Some(Ep {
                        t: last.expect("lane out"),
                        ban: vec![L],
                        rate: Some(rem),
                    });
                }
            }
        }
        for points in &local_links {
            self.chain(points)?;
        }
        let bx: [i32; 4] = if a.inset_routes {
            // Leave room for the intermediate to turn past the rightmost collector.
            let right = rows.iter().map(|r| r.x + r.w).max().unwrap_or(0);
            [-1, right + 1, 0, y_top]
        } else if a.bay_first {
            [0, fold - 1, -2, y_top - 1]
        } else if a.compact_across && a.fold_order == 2 && rows.iter().any(|r| r.s.block == "silicon-arc-furnace") {
            [-1, fold - 1, -1, y_top - 1]
        } else {
            [-1, fold, -1, y_top]
        };
        let max_jump = if lane_bridge == PHASE { 12 } else { 4 };
        let mut jobs: Vec<Job> = Vec::new();
        for k in carry {
            let mut from = roots.get(k).cloned();
            let kr = self.lane_rate(book, k, BUS_MAX_PHASE);
            for to in routes.get(k).cloned().unwrap_or_default() {
                let leg_rate = from.as_ref().and_then(|f| f.rate).or(to.rate).unwrap_or(kr);
                let next = to.out.clone();
                jobs.push(Job {
                    from,
                    to: Some(to),
                    bank: book.assigned.get(k).copied(),
                    export_res: None,
                    route_rate: leg_rate,
                });
                from = next;
            }
            if book.producer.contains_key(k) && products.get(k).is_some_and(|p| p.kind == "item") {
                let rr = from
                    .as_ref()
                    .and_then(|f| f.rate)
                    .or_else(|| products.get(k).map(|p| p.rate))
                    .unwrap_or(kr);
                jobs.push(Job {
                    from,
                    to: None,
                    bank: None,
                    export_res: Some(k.clone()),
                    route_rate: rr,
                });
            }
        }
        let prefer = a.prefer_bridge;
        js::sort_by(&mut jobs, |x, y| {
            let p = if prefer {
                ((x.route_rate <= BUS_MAX + 1e-9) as i32 - (y.route_rate <= BUS_MAX + 1e-9) as i32) as f64
            } else {
                0.0
            };
            if p != 0.0 {
                return p;
            }
            let f = (x.from.is_none() as i32 - y.from.is_none() as i32) as f64;
            if f != 0.0 {
                return f;
            }
            (x.to.is_none() as i32 - y.to.is_none() as i32) as f64
        });
        for job in &jobs {
            let bank = job.bank.map(|b| &book.bank_list[b]);
            if prefer
                && job.route_rate <= BUS_MAX + 1e-9
                && max_jump > 4
                && self.try_route(job, bank, bx, 4, lane_bridge)?
            {
                continue;
            }
            if self.try_route(job, bank, bx, max_jump, lane_bridge)? {
                continue;
            }
            let what = job
                .export_res
                .clone()
                .or_else(|| bank.map(|b| b.k.clone()))
                .unwrap_or_else(|| "intermediate".into());
            let into = match &job.to {
                Some(to) => format!("{},{}", self.ts[to.t].x, self.ts[to.t].y),
                None => "outlet".into(),
            };
            return Err(fail(format!("no folded route for {what} into {into}")));
        }
        if routes.values().flatten().any(|to| self.spills_into_lane(to.t)) {
            return Err(MIXED_PANELS.into());
        }
        self.lane_box = true;
        Ok(())
    }

    /// A lane's last bridge unloads on every side but the one it was linked from, so a bridge of
    /// another lane beside it takes those items unless it links back towards it.
    fn spills_into_lane(&self, end: T) -> bool {
        let e = &self.ts[end];
        e.point().is_none()
            && DIRS.iter().any(|d| {
                self.at_tile(e.x + d[0], e.y + d[1]).is_some_and(|n| {
                    let n = &self.ts[n];
                    (n.block == PHASE || n.block == SERPULO_BRIDGE)
                        && n.point()
                            .is_some_and(|p| [p[0].signum(), p[1].signum()] != [-d[0], -d[1]] && [n.x + p[0], n.y + p[1]] != [e.x, e.y])
                })
            })
    }

    /// `panel(r)`: pick a folded row's shape.
    fn panel(a: &crate::types::LayoutArgs, r: &mut Row) -> Result<(), String> {
        let fold = a.fold;
        let banked = a.banked_lanes;
        if r.s.lane.is_some() {
            if let Some((w, height, boxes, places)) = Self::unit_shape(a, r) {
                r.mode = Mode::UnitTurn;
                r.w = w;
                r.height = height;
                r.boxes = boxes;
                r.places = places;
            } else {
                r.mode = Mode::UnitStraight;
                let max_sz = r.machines.iter().map(|m| m.sz).max().unwrap();
                r.floor = if max_sz <= 3 { 3 } else { 5 };
                r.height = r.floor + max_sz + 1;
                r.w = r.width - 1;
                r.boxes = vec![[0, 0, r.w, r.height]];
            }
            if r.w > fold {
                return Err(fail("panel wider than fold"));
            }
            return Ok(());
        }
        let s = r.s.clone();
        let sz = s.size;
        let n = r.machines.len() as i32;
        let k = r.consumed.len();
        let max_dual_k = if banked { 3 } else { 2 };
        let all_cols = r.consumed.iter().all(|f| !f.fed.is_empty());
        let fed_ok = |r: &Row| {
            let f = &r.consumed[0];
            f.fed.iter().all(|&m| {
                let m = &r.machines[m];
                m.s.item_feed
                    .as_ref()
                    .and_then(|x| x.get(&f.res))
                    .copied()
                    .unwrap_or_else(|| m.s.inputs.get(&f.res).copied().unwrap_or(f64::NAN) * m.share)
                    <= BUS_MAX + 1e-9
            })
        };
        let belt_drop = k == 1 && !r.wet && sz <= 3 && fed_ok(r);
        let lin = s.liquid_inputs.len();
        let lout = s.liquid_outputs.len();
        let tight_wet = r.wet
            && !r.side
            && (sz == 2 && k <= 1 && lin + lout == 1 && (k == 0 || fed_ok(r))
                || sz == 3 && k == 1 && s.item_outputs.is_empty() && lin + lout <= 2 && fed_ok(r));
        if k == 0 && n >= 2 && lin == 0 && s.item_outputs.is_empty() && lout == 1 && s.liquid_dirs.is_empty() {
            r.mode = Mode::Pumps;
            r.w = ((n as f64 / 2.0).ceil() as i32) * sz;
            r.height = 2 * sz + 1;
        } else if !r.wet
            && n >= 4
            && all_cols
            && (sz == 2 && k <= 2 || sz == 3 && k <= max_dual_k || banked && sz == 4 && k <= 4)
        {
            let nt = (n as f64 / 2.0).ceil() as i32;
            r.mode = Mode::Dual;
            r.nt = nt;
            r.nb = js::floor_div(n, 2);
            r.w = nt * sz + 3;
            r.height = 5 + 2 * sz + 2 * k as i32;
        } else if !r.wet && (sz == 3 && k == 4 || a.split_banks && sz == 2 && k == 3) {
            r.mode = Mode::SplitFace;
            r.floor = 1 + 2 * sz;
            r.w = n * sz + 2;
            r.height = r.floor + sz + 3;
        } else if tight_wet {
            r.mode = Mode::TightWet;
            r.belt_feed = k == 1;
            r.floor = if k != 0 { 2 } else { 0 };
            r.w = n * sz + 2;
            r.height = r.floor + sz + 1;
        } else if !r.wet && (sz == 2 && k <= 2 || sz == 3 && k <= 3 || sz == 4 && k <= 4) {
            r.mode = Mode::Tight;
            r.belt_feed = belt_drop;
            r.floor = if k != 0 {
                if belt_drop {
                    2
                } else {
                    3 + 2 * (k as i32 - 1)
                }
            } else {
                0
            };
            r.w = n * sz + 2;
            r.height = r.floor + sz + 1;
        } else {
            r.mode = Mode::Plain;
            if r.wet && !r.side && banked {
                let p = sz + 1;
                for (i, m) in r.machines.iter_mut().enumerate() {
                    m.u = 1 + i as i32 * p;
                }
                r.width = r.machines.last().unwrap().u + sz + 1;
            }
            r.floor = if k != 0 { 3 + 2 * (k as i32 - 1) } else { 0 };
            r.height = r.floor + sz + 1;
            r.w = r.width + if r.side { 1 } else { 0 };
        }
        r.boxes = vec![[0, 0, r.w, r.height]];
        if r.w > fold {
            return Err(fail("panel wider than fold"));
        }
        Ok(())
    }

    #[allow(clippy::type_complexity)]
    fn unit_shape(a: &crate::types::LayoutArgs, r: &Row) -> Option<(i32, i32, Vec<[i32; 4]>, Vec<[i32; 3]>)> {
        let ms = &r.machines;
        if a.unit_turn == 0 || ms.len() < 3 {
            return None;
        }
        let szs: Vec<i32> = ms.iter().map(|m| m.sz).collect();
        if ms.len() == 5 && szs == [3, 3, 5, 7, 9] {
            // Stack the two small machines to give the starter three free faces
            // without crowding the multiplicative reconstructor's metaglass inlet.
            if a.unit_turn == 2 {
                return Some((
                    21,
                    21,
                    vec![[0, 0, 10, 12], [0, 10, 21, 21]],
                    vec![[4, 1, U], [4, 4, U], [3, 7, U], [1, 12, R], [8, 11, R]],
                ));
            }
            return Some((
                21,
                18,
                vec![[0, 0, 9, 9], [0, 7, 21, 18]],
                vec![[1, 1, R], [4, 1, U], [3, 4, U], [1, 9, R], [8, 8, R]],
            ));
        }
        if ms.len() == 4 && szs == [3, 3, 5, 7] {
            return Some((
                19,
                11,
                vec![[0, 0, 19, 11]],
                vec![[1, 1, R], [4, 1, U], [3, 4, R], [8, 3, R]],
            ));
        }
        if ms.len() == 3 && szs == [3, 3, 5] {
            return Some((12, 10, vec![[0, 0, 12, 10]], vec![[1, 1, R], [4, 1, U], [3, 4, R]]));
        }
        None
    }

    /// The payload gates and terminals of a folded unit row.
    fn fold_unit_gates(
        &mut self,
        r: &Row,
        book: &Book,
        routes: &mut IndexMap<String, Vec<RouteTo>>,
    ) -> Result<(), String> {
        let lane_bridge = if self.a.banked_lanes { PHASE } else { SERPULO_BRIDGE };
        let bridge = self.bridge;
        let li = r.li;
        let mut record = |k: &str, t: T, ban: i32, out: Option<Ep>| {
            routes.entry(k.to_string()).or_default().push(RouteTo {
                t,
                ban: vec![ban],
                rate: None,
                out,
            });
        };
        let mut seen: IndexMap<String, usize> = IndexMap::new();
        for mi in 0..r.machines.len() {
            for f in &r.consumed {
                if f.fed.contains(&mi) {
                    seen.insert(f.k.clone(), mi);
                }
            }
        }
        for mi in 0..r.machines.len() {
            let m = &r.machines[mi];
            let at: Vec<&Group> = r.consumed.iter().filter(|f| f.fed.contains(&mi)).collect();
            let c = self.bodies[m.c.unwrap()].clone();
            let ct = c.t;
            let lo_x = c.x - self.tlo(ct);
            let hi_x = c.x + self.thi(ct);
            let by = c.y - self.tlo(ct) - 1;
            let ty = c.y + self.thi(ct) + 1;
            let pos = |cx: &Ctx, x: i32, y: i32| !cx.is_occ(x, y) && !cx.is_res(x, y) && !cx.no_relay.contains(&(x, y));
            let keep_going = |k: &str| book.continues(k, li) || book.exits_at(k, li);
            let gates: Vec<&&Group> = at
                .iter()
                .filter(|f| keep_going(&f.k) || seen.get(&f.k) != Some(&mi))
                .collect();
            for f in gates {
                let k = &f.k;
                let mut options: Vec<(i32, i32, i32, i32)> = Vec::new();
                for y in [by, ty] {
                    for i in 0..m.sz - 2 {
                        options.push((lo_x + 1 + i, y, R, if y == by { U } else { 3 }));
                    }
                }
                for x in [lo_x - 1, hi_x + 1] {
                    for i in 0..m.sz - 2 {
                        options.push((x, by + 2 + i, U, if x < lo_x { R } else { L }));
                    }
                }
                if mi == 0 {
                    options.insert(0, (lo_x - 1, c.y, U, R));
                }
                let spot = options.into_iter().find(|&(x, y, r, d)| {
                    let (dx, dy) = dir(r);
                    let (sx, sy) = dir(d);
                    pos(self, x - dx, y - dy)
                        && pos(self, x, y)
                        && pos(self, x + dx, y + dy)
                        && pos(self, x - sx, y - sy)
                        && self.occ(x + sx, y + sy) == Some(ct)
                });
                let Some((x, y, rr, d)) = spot else {
                    return Err(fail(format!("no face for folded payload gate {k} of {}", m.s.block)));
                };
                let (dx, dy) = dir(rr);
                let (sx, sy) = dir(d);
                let kr = self.lane_rate(book, k, BUS_MAX_PHASE);
                let ta = self.lane_tile(lane_bridge, x - dx, y - dy, rr, Some(kr))?;
                let tb = self.lane_tile(lane_bridge, x + dx, y + dy, rr, Some(kr))?;
                self.put1("underflow-gate", x, y, 0)?;
                for off in [-1, 0, 1] {
                    self.no_relay.insert((x + off * dx - sx, y + off * dy - sy));
                }
                self.no_relay.insert((x - 2 * dx, y - 2 * dy));
                self.no_relay.insert((x + 2 * dx, y + 2 * dy));
                record(
                    k,
                    ta,
                    rr,
                    Some(Ep {
                        t: tb,
                        ban: vec![(rr + 2) % 4],
                        rate: None,
                    }),
                );
            }
            let terminals: Vec<&&Group> = at
                .iter()
                .filter(|f| !keep_going(&f.k) && seen.get(&f.k) == Some(&mi))
                .collect();
            for f in terminals {
                let k = &f.k;
                let mut faces: Vec<(i32, i32, i32)> = Vec::new();
                for y in [by, ty] {
                    for x in lo_x..lo_x + m.sz {
                        faces.push((x, y, if y == by { U } else { 3 }));
                    }
                }
                for y in by + 1..ty {
                    faces.push((lo_x - 1, y, R));
                    faces.push((hi_x + 1, y, L));
                }
                let face = faces.into_iter().find(|&(x, y, d)| {
                    let (ddx, ddy) = dir(d);
                    pos(self, x, y)
                        && self.occ(x + ddx, y + ddy) == Some(ct)
                        && DIRS.iter().enumerate().all(|(i, e)| {
                            if i as i32 == d {
                                return true;
                            }
                            match self.occ(x + e[0], y + e[1]) {
                                None => true,
                                Some(b) => {
                                    let bb = &self.ts[b].block;
                                    bb != PHASE
                                        && bb != bridge
                                        && bb != "underflow-gate"
                                        && !self
                                            .crafters
                                            .iter()
                                            .any(|&cr| self.bodies[cr].t == b && self.stage(cr).inputs.contains_key(k))
                                }
                            }
                        })
                });
                let Some((x, y, d)) = face else {
                    return Err(fail(format!("no face for folded payload terminal {k}")));
                };
                for (i, e) in DIRS.iter().enumerate() {
                    if i as i32 != d {
                        self.no_relay.insert((x + e[0], y + e[1]));
                    }
                }
                let rate = m.s.inputs.get(k).copied().unwrap_or(BUS_MAX);
                let t = self.lane_tile(lane_bridge, x, y, d, Some(rate))?;
                record(k, t, d, None);
            }
        }
        Ok(())
    }

    /// `canPlace(x, y, allow)`.
    fn can_place(&self, bx: [i32; 4], x: i32, y: i32, allow: Option<T>) -> bool {
        x >= bx[0]
            && x <= bx[1]
            && y >= bx[2]
            && y <= bx[3]
            && !self.is_occ(x, y)
            && !self.no_relay.contains(&(x, y))
            && !self.is_res(x, y)
            && !DIRS.iter().any(|e| match self.occ(x + e[0], y + e[1]) {
                None => false,
                Some(n) => {
                    let t = &self.ts[n];
                    (t.block == PHASE || t.block == self.bridge) && t.config.is_none() && Some(n) != allow
                        || t.block == "underflow-gate"
                        || t.size > 1
                        || self.is_crafter_tile(n)
                }
            })
    }

    /// `tryWithJump(jumpLimit)` of `linkRoute(start, end, bank, exportRes, routeRate)`.
    fn try_route(
        &mut self,
        job: &Job,
        bank: Option<&Bank>,
        bx: [i32; 4],
        jump_limit: i32,
        lane_bridge: &str,
    ) -> Result<bool, String> {
        let start = job.from.as_ref();
        let end = job.to.as_ref();
        let target = end.map(|e| e.t);
        let route_rate = job.route_rate;
        let mut queue: Vec<Q> = Vec::new();
        if let Some(st) = start {
            let t = &self.ts[st.t];
            queue.push(Q {
                x: t.x,
                y: t.y,
                rot: t.rot,
                external: false,
                prev: None,
            });
        } else {
            let offer = |c: &Ctx, x: i32, y: i32, rot: i32, q: &mut Vec<Q>| {
                if c.can_place(bx, x, y, target) {
                    q.push(Q {
                        x,
                        y,
                        rot,
                        external: true,
                        prev: None,
                    });
                }
            };
            for x in bx[0] + 1..bx[1] {
                offer(self, x, bx[2], U, &mut queue);
                offer(self, x, bx[3], 3, &mut queue);
            }
            for y in bx[2] + 1..bx[3] {
                offer(self, bx[0], y, R, &mut queue);
                offer(self, bx[1], y, L, &mut queue);
            }
        }
        let is_edge = |x: i32, y: i32| x == bx[0] || x == bx[1] || y == bx[2] || y == bx[3];
        let edge_dir = |x: i32, y: i32| {
            if x == bx[0] {
                L
            } else if x == bx[1] {
                R
            } else if y == bx[2] {
                3
            } else {
                U
            }
        };
        let mut seen: IndexSet<(i32, i32)> = queue.iter().map(|p| (p.x, p.y)).collect();
        let mut i = 0;
        while i < queue.len() {
            let p = queue[i].clone();
            if target.is_none()
                && is_edge(p.x, p.y)
                && p.prev.is_some()
                && !DIRS.iter().any(|e| {
                    self.occ(p.x + e[0], p.y + e[1])
                        .is_some_and(|n| self.ts[n].block == PHASE || self.ts[n].block == self.bridge)
                })
            {
                let d = edge_dir(p.x, p.y);
                let (dx, dy) = dir(d);
                if !self.is_occ(p.x + dx, p.y + dy) && !self.is_res(p.x + dx, p.y + dy) {
                    let mut points: Vec<T> = Vec::new();
                    let mut q = Some(i);
                    while let Some(qi) = q {
                        let qn = queue[qi].clone();
                        if qn.prev.is_some() {
                            let t =
                                self.lane_tile(lane_bridge, qn.x, qn.y, if qi == i { d } else { 0 }, Some(route_rate))?;
                            points.push(t);
                        } else {
                            let st = start.expect("route start").t;
                            points.push(self.tag(st, route_rate));
                        }
                        q = qn.prev;
                    }
                    let out_tile = points[0];
                    self.reserve(out_tile, 1);
                    self.outs.insert(
                        job.export_res.clone().unwrap_or_else(|| "null".into()),
                        Out {
                            t: out_tile,
                            mark: None,
                            side: None,
                        },
                    );
                    points.reverse();
                    self.chain(&points)?;
                    return Ok(true);
                }
            }
            for r in 0..4 {
                if p.prev.is_none() && (start.is_some_and(|s| s.ban.contains(&r)) || p.external && (r + 2) % 4 == p.rot)
                {
                    continue;
                }
                let (dx, dy) = dir(r);
                let mut n = jump_limit;
                while n >= 1 {
                    let (x, y) = (p.x + dx * n, p.y + dy * n);
                    if let (Some(tg), Some(e)) = (target, end) {
                        let (tx, ty) = (self.ts[tg].x, self.ts[tg].y);
                        if x == tx && y == ty && !(e.ban.len() == 1 && (r + 2) % 4 == e.ban[0]) {
                            let mut points: Vec<T> = vec![self.tag(tg, route_rate)];
                            let mut q = Some(i);
                            while let Some(qi) = q {
                                let qn = queue[qi].clone();
                                if qn.prev.is_some() {
                                    points.push(self.lane_tile(lane_bridge, qn.x, qn.y, 0, Some(route_rate))?);
                                } else if let Some(st) = start {
                                    points.push(self.tag(st.t, route_rate));
                                } else {
                                    let bank = bank.expect("raw bank");
                                    let inlet = self.lane_tile(lane_bridge, qn.x, qn.y, qn.rot, Some(bank.rate))?;
                                    self.reserve(inlet, -1);
                                    self.append_item(&bank.k, inlet, bank.rate);
                                    points.push(inlet);
                                }
                                q = qn.prev;
                            }
                            points.reverse();
                            self.chain(&points)?;
                            return Ok(true);
                        }
                    }
                    let k = (x, y);
                    if seen.contains(&k) || !self.can_place(bx, x, y, None) {
                        n -= 1;
                        continue;
                    }
                    seen.insert(k);
                    queue.push(Q {
                        x,
                        y,
                        rot: 0,
                        external: false,
                        prev: Some(i),
                    });
                    n -= 1;
                }
            }
            i += 1;
        }
        Ok(false)
    }
}
