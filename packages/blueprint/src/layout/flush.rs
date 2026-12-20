//! The flush belt snake (gen/blueprint.js layout ~611–1084): crafters packed flush on both
//! sides of one belt, underflow gates under each crafter, inverted sorters at the end.

use std::collections::HashMap;
use std::rc::Rc;

use indexmap::{IndexMap, IndexSet};

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, L, PHASE, R, SIDES, U};
use crate::js::{self, Truthy};
use crate::types::{Config, Stage};

use super::ctx::{dir, hi, lo, Ctx, Out, T};
use super::json_num;

/// One entry of `allUnits`: a stage, or a lane tier copy `{ ...t, count: 1, laneOut, laneLast }`.
struct Unit {
    s: Rc<Stage>,
    lane_out: Option<String>,
    lane_last: bool,
}

#[derive(Clone, Copy, Debug)]
struct Item {
    top: bool,
    start: i32,
    /// Index into `all_units`.
    s: usize,
}

#[derive(Clone, Debug, Default)]
struct Band {
    items: Vec<Item>,
    top: i32,
    bottom: i32,
    lane: bool,
    h: i32,
    below: i32,
    width: i32,
}

impl Band {
    fn set_side(&mut self, top: bool, v: i32) {
        if top {
            self.top = v;
        } else {
            self.bottom = v;
        }
    }
}

fn sorted_items(items: &[Item]) -> Vec<Item> {
    let mut v = items.to_vec();
    js::sort_by(&mut v, |a, b| (a.start - b.start) as f64);
    v
}

struct Plan<'u> {
    units: &'u [Unit],
    raw_keys: &'u [String],
    raw: &'u IndexMap<String, f64>,
    share_of: HashMap<(String, String), f64>,
    unused: Vec<String>,
    flush_cap: f64,
    flush_phase: bool,
    flush_mode: i32,
    flush: i32,
}

impl Plan<'_> {
    fn s(&self, u: usize) -> &Stage {
        &self.units[u].s
    }

    fn share(&self, s: &Stage, k: &str) -> f64 {
        self.share_of
            .get(&(s.key.clone(), k.to_string()))
            .copied()
            .unwrap_or(f64::NAN)
    }

    fn raw_of(&self, u: usize) -> IndexMap<String, f64> {
        let s = self.s(u);
        self.raw_keys
            .iter()
            .filter(|k| s.inputs.contains_key(*k))
            .map(|k| (k.clone(), self.share(s, k) / s.count))
            .collect()
    }

    fn fractions(&self, s: &Stage) -> Vec<f64> {
        self.raw_keys
            .iter()
            .filter(|k| s.inputs.contains_key(*k))
            .map(|k| self.share(s, k) / (s.inputs[k] * s.count))
            .collect()
    }

    fn speed(&self, s: &Stage) -> f64 {
        let f = self.fractions(s);
        js::min2(1.0, if f.is_empty() { 1.0 } else { js::max_of(f) })
    }

    fn drawn(&self, s: &Stage) -> f64 {
        let f = self.fractions(s);
        let made_here = s.inputs.keys().any(|k| !self.raw_keys.contains(k)) || !s.liquid_inputs.is_empty();
        let mut xs = vec![1.0];
        let empty = f.is_empty();
        xs.extend(f);
        if made_here || empty {
            xs.push(s.run.unwrap_or(s.count) / s.count);
        }
        js::min_of(xs)
    }

    /// `rowLoad(band)` with the global `bands.length` and `carry`.
    fn row_load(&self, items: &[Item], n_bands: usize, carry: f64) -> (f64, f64) {
        let raws = js::sum(
            items
                .iter()
                .flat_map(|m| self.raw_of(m.s).into_values().collect::<Vec<_>>()),
        ) + if n_bands == 1 {
            js::sum(self.unused.iter().map(|k| self.raw[k]))
        } else {
            0.0
        };
        let mut stream = carry + raws;
        let mut peak = stream;
        for m in sorted_items(items) {
            let s = self.s(m.s);
            stream += js::sum(s.item_outputs.values().copied()) * self.speed(s);
            peak = js::max2(peak, stream);
            stream = js::max2(0.0, stream - js::sum(s.inputs.values().copied()) * self.drawn(s));
        }
        (peak, stream)
    }

    /// `tryPlace(band, s)`; `first` is `bands[0] === band`.
    fn try_place(&self, band: &Band, u: usize, first: bool, assumed: i32, n_bands: usize, carry: f64) -> Option<Item> {
        let s = self.s(u);
        let lead = if first {
            if self.flush_phase {
                assumed + 1
            } else if assumed > 1 {
                2 * assumed
            } else {
                1
            }
        } else {
            0
        };
        let after = band
            .items
            .iter()
            .filter(|m| {
                let ms = self.s(m.s);
                ms.item_outputs.keys().any(|k| s.inputs.contains_key(k))
                    || m.s != u && ms.inputs.keys().any(|k| s.inputs.contains_key(k))
            })
            .map(|m| m.start + self.s(m.s).size)
            .fold(lead, i32::max);
        let sides: &[bool] = if s.unit {
            &[true]
        } else if band.lane {
            &[false]
        } else if self.flush_mode & 1 != 0 {
            &[true, false]
        } else {
            &[false, true]
        };
        if self.flush_mode & 2 != 0 && s.unit && band.items.iter().any(|m| !self.s(m.s).unit) {
            return None;
        }
        let mut best: Option<Item> = None;
        for &top in sides {
            let start = after.max(if top { band.top } else { band.bottom });
            if s.unit && band.items.iter().any(|m| self.s(m.s).unit) && start != band.top {
                continue;
            }
            if !s.unit && start + s.size > self.flush {
                continue;
            }
            if best.is_none_or(|b| start < b.start) {
                best = Some(Item { top, start, s: u });
            }
        }
        let best = best?;
        let mut items = band.items.clone();
        items.push(best);
        let load = self.row_load(&items, n_bands, carry).0;
        (load <= self.flush_cap + 1e-9).then_some(best)
    }
}

impl Ctx<'_> {
    /// `Ok(false)`: the signature was already attempted (layout returns undefined).
    pub(super) fn flush(&mut self) -> Result<bool, String> {
        let a = self.a;
        let order = self.order;
        let raw = &a.fed.raw;
        let products = &a.fed.products;
        let flush = a.flush;
        let flush_mode = a.flush_mode;
        let flush_phase = a.flush_phase;
        let flush_turn = flush_mode & 4 != 0;
        let turn_lane = if flush_turn {
            order.iter().position(|s| s.lane.is_some())
        } else {
            None
        };
        let mut all_units: Vec<Unit> = Vec::new();
        let mut units: Vec<usize> = Vec::new();
        for (k, s) in order.iter().enumerate() {
            match &s.lane {
                Some(lane) => {
                    for (i, t) in lane.iter().enumerate() {
                        let mut c = t.clone();
                        c.count = 1.0;
                        all_units.push(Unit {
                            s: Rc::new(c),
                            lane_out: Some(s.out.clone()),
                            lane_last: i == lane.len() - 1,
                        });
                        if !flush_turn {
                            units.push(all_units.len() - 1);
                        }
                    }
                }
                None => {
                    all_units.push(Unit {
                        s: self.stages[k].clone(),
                        lane_out: None,
                        lane_last: false,
                    });
                    units.push(all_units.len() - 1);
                }
            }
        }
        let mut machines: Vec<usize> = Vec::new();
        for &u in &units {
            let s = &all_units[u].s;
            let n = if s.unit { 1 } else { s.count as i32 };
            for _ in 0..n {
                machines.push(u);
            }
        }
        if flush_turn && machines.is_empty() {
            return Err("no room for flush crafters".into());
        }
        let liquid_gap = if all_units
            .iter()
            .any(|u| !u.s.liquid_inputs.is_empty() || !u.s.liquid_outputs.is_empty())
        {
            2
        } else {
            1
        };
        let raw_keys = self.raw_keys.clone();
        let mut share_of: HashMap<(String, String), f64> = HashMap::new();
        for res in &raw_keys {
            let users: Vec<&Unit> = all_units.iter().filter(|u| u.s.inputs.contains_key(res)).collect();
            let mut left = raw[res];
            for (i, u) in users.iter().enumerate() {
                let r = if i < users.len() - 1 {
                    js::min2(left, u.s.inputs[res] * u.s.count)
                } else {
                    left
                };
                left -= r;
                share_of.insert((u.s.key.clone(), res.clone()), r);
            }
        }
        let unused: Vec<String> = raw_keys
            .iter()
            .filter(|k| !units.iter().any(|&u| all_units[u].s.inputs.contains_key(*k)))
            .cloned()
            .collect();
        let flush_cap = if flush_phase { BUS_MAX_PHASE } else { BUS_MAX };
        let flush_block = if flush_phase { PHASE } else { "titanium-conveyor" };
        let plan = Plan {
            units: &all_units,
            raw_keys: &raw_keys,
            raw,
            share_of,
            unused: unused.clone(),
            flush_cap,
            flush_phase,
            flush_mode,
            flush,
        };
        let mut assumed = 1;
        let mut bands: Vec<Band>;
        loop {
            bands = Vec::new();
            let mut carry = 0.0;
            for idx in 0..machines.len() {
                let s = machines[idx];
                let nb = bands.len();
                let mut spot = match bands.last() {
                    Some(band) => plan.try_place(band, s, nb == 1, assumed, nb, carry),
                    None => None,
                };
                if flush_phase && spot.is_some() {
                    let band = bands.last().unwrap();
                    if !band.items.is_empty() && !band.items.iter().any(|m| m.s == s) {
                        let group: Vec<usize> = machines[idx..].iter().copied().filter(|&m| m == s).collect();
                        if group.len() > 1 {
                            let mut sim = band.clone();
                            let mut fits_here = true;
                            for &m in &group {
                                match plan.try_place(&sim, m, false, assumed, nb, carry) {
                                    Some(sp) => {
                                        sim.items.push(sp);
                                        sim.set_side(sp.top, sp.start + all_units[m].s.size);
                                    }
                                    None => {
                                        fits_here = false;
                                        break;
                                    }
                                }
                            }
                            if !fits_here
                                && plan
                                    .raw_of(s)
                                    .values()
                                    .all(|r| r * group.len() as f64 <= flush_cap + 1e-9)
                            {
                                let mut fresh = Band::default();
                                let mut fits_fresh = true;
                                for &m in &group {
                                    match plan.try_place(&fresh, m, false, assumed, nb, carry) {
                                        Some(sp) => {
                                            fresh.items.push(sp);
                                            fresh.set_side(sp.top, sp.start + all_units[m].s.size);
                                        }
                                        None => {
                                            fits_fresh = false;
                                            break;
                                        }
                                    }
                                }
                                if fits_fresh {
                                    spot = None;
                                }
                            }
                        }
                    }
                }
                let spot = match spot {
                    Some(sp) => sp,
                    None => {
                        if bands.last().is_some_and(|b| b.lane) {
                            return Err("no room for flush machines after a unit lane".into());
                        }
                        if let Some(last) = bands.last() {
                            carry = plan.row_load(&last.items, bands.len(), carry).1;
                        }
                        bands.push(Band::default());
                        let nb = bands.len();
                        match plan.try_place(bands.last().unwrap(), s, nb == 1, assumed, nb, carry) {
                            Some(sp) => sp,
                            None => return Err("no room for a flush crafter row".into()),
                        }
                    }
                };
                let band = bands.last_mut().unwrap();
                band.items.push(spot);
                band.set_side(spot.top, spot.start + all_units[s].s.size);
                if all_units[s].s.unit {
                    band.lane = true;
                }
            }
            let mut used: IndexSet<String> = IndexSet::new();
            for m in &bands[0].items {
                used.extend(plan.raw_of(m.s).into_keys());
            }
            used.extend(unused.iter().cloned());
            if used.len() as i32 <= assumed {
                break;
            }
            assumed = used.len() as i32;
        }
        for band in bands.iter_mut() {
            band.h = band
                .items
                .iter()
                .filter(|m| m.top)
                .map(|m| all_units[m.s].s.size)
                .fold(1, i32::max);
            band.below = band
                .items
                .iter()
                .filter(|m| !m.top)
                .map(|m| all_units[m.s].s.size)
                .fold(0, i32::max);
            band.width = flush.max(band.top).max(band.bottom);
        }
        let width = bands[..bands.len() - 1].iter().map(|b| b.width).fold(flush, i32::max);
        if let Some(att) = &a.attempted {
            let mut sig = format!("[{},{},[", flush_turn, if bands.len() > 1 { width } else { 0 });
            for (bi, b) in bands.iter().enumerate() {
                if bi > 0 {
                    sig.push(',');
                }
                sig.push('[');
                for (mi, m) in b.items.iter().enumerate() {
                    if mi > 0 {
                        sig.push(',');
                    }
                    sig.push_str(&format!(
                        "[\"{}\",{}]",
                        if m.top { "top" } else { "bottom" },
                        json_num(m.start as f64)
                    ));
                }
                sig.push(']');
            }
            sig.push_str("]]");
            if att.borrow().contains(&sig) {
                return Ok(false);
            }
            att.borrow_mut().insert(sig);
        }
        let mut portion: Vec<IndexMap<String, f64>> = bands
            .iter()
            .map(|band| {
                let mut p: IndexMap<String, f64> = IndexMap::new();
                for m in &band.items {
                    for (k, r) in plan.raw_of(m.s) {
                        *p.entry(k).or_insert(0.0) += r;
                    }
                }
                p
            })
            .collect();
        let nb = bands.len();
        for k in &raw_keys {
            let rest = raw[k] - js::sum(portion.iter().map(|p| p.get(k).copied().unwrap_or(0.0)));
            if rest <= 1e-9 {
                continue;
            }
            let idx = (0..nb).position(|bi| {
                bi != nb - 1
                    && portion[bi].get(k).copied().unwrap_or(0.0) > 1e-9
                    && portion[bi][k] + rest <= flush_cap + 1e-9
            });
            let target = idx.unwrap_or(nb - 1);
            let v = portion[target].get(k).copied().unwrap_or(0.0) + rest;
            portion[target].insert(k.clone(), v);
            if v > flush_cap + 1e-9 {
                return Err("no flush raw capacity".into());
            }
        }
        {
            let mut check = 0.0;
            for (bi, band) in bands.iter().enumerate() {
                check += js::sum(portion[bi].values().copied());
                if check > flush_cap + 1e-9 {
                    return Err("no flush belt capacity".into());
                }
                for m in sorted_items(&band.items) {
                    let s = plan.s(m.s);
                    check += js::sum(s.item_outputs.values().copied()) * plan.speed(s);
                    if check > flush_cap + 1e-9 {
                        return Err("no flush belt capacity".into());
                    }
                    check = js::max2(0.0, check - js::sum(s.inputs.values().copied()) * plan.drawn(s));
                }
            }
        }
        let late_inlets = |b: usize| -> Vec<String> {
            portion[b]
                .iter()
                .filter(|(_, &v)| v > 1e-9)
                .map(|(k, _)| k.clone())
                .collect()
        };
        let inputs = late_inlets(0);
        let mut bus_y = 0;
        let mut prev: (i32, i32) = (0, 0);
        let mut path_runs: Vec<Vec<T>> = Vec::new();
        let mut cur_run: Option<Vec<T>> = None;
        let push_run =
            |t: Option<T>, cur_run: &mut Option<Vec<T>>, path_runs: &mut Vec<Vec<T>>| -> Result<(), String> {
                match t {
                    None => {
                        if flush_phase && cur_run.as_ref().is_some_and(|r| r.len() == 1) {
                            return Err("no room for flush phase link".into());
                        }
                        if let Some(r) = cur_run.take() {
                            if r.len() > 1 {
                                path_runs.push(r);
                            }
                        }
                    }
                    Some(t) => cur_run.get_or_insert_with(Vec::new).push(t),
                }
                Ok(())
            };
        let mut flow = 0.0;
        for (b, band) in bands.iter().enumerate() {
            let east = b % 2 == 0;
            let d = if east { R } else { L };
            let step = if east { 1 } else { -1 };
            let below = (if b != 0 { 0 } else { 1 }).max(band.below);
            let gap_rows = liquid_gap.max(
                (if flush_phase { 1 } else { 2 }) * (if b != 0 { late_inlets(b).len() as i32 } else { 0 })
                    - if flush_phase { 0 } else { 1 },
            );
            bus_y = if b != 0 {
                bus_y + bands[b - 1].h + 1 + gap_rows + below
            } else {
                below
            };
            let col = |i: i32| if east { i } else { width - 1 - i };
            let mut merge_gates: IndexSet<i32> = IndexSet::new();
            // First band, phase: (input index, res, x, rate).
            let mut merge_joins0: Vec<(i32, String, i32, f64)> = Vec::new();
            if b != 0 {
                let tx = if east { -1 } else { width };
                let late = late_inlets(b);
                let gap_top = prev.1 + bands[b - 1].h + gap_rows;
                let joins: IndexMap<i32, String> = late
                    .iter()
                    .enumerate()
                    .map(|(i, res)| (gap_top - (if flush_phase { 1 } else { 2 }) * i as i32, res.clone()))
                    .collect();
                let mut merge_joins: Vec<(T, i32, i32, f64, String)> = Vec::new();
                for y in prev.1..bus_y {
                    if let Some(res) = joins.get(&y) {
                        flow += portion[b][res];
                        if flush_phase {
                            let t = self.put1(flush_block, tx, y, U)?;
                            let trunk = self.tag(t, flow);
                            push_run(Some(trunk), &mut cur_run, &mut path_runs)?;
                            merge_joins.push((trunk, tx - step, y, portion[b][res], res.clone()));
                        } else {
                            self.put1("overflow-gate", tx, y, 0)?;
                            push_run(None, &mut cur_run, &mut path_runs)?;
                        }
                    } else {
                        let t = self.put1(flush_block, tx, y, U)?;
                        self.tag(t, flow);
                        push_run(Some(t), &mut cur_run, &mut path_runs)?;
                    }
                }
                let t = self.put1(flush_block, tx, bus_y, d)?;
                self.tag(t, flow);
                push_run(Some(t), &mut cur_run, &mut path_runs)?;
                if flush_phase {
                    for (trunk, px, py, rate, res) in merge_joins {
                        let port = self.put1(PHASE, px, py, d)?;
                        self.tag(port, rate);
                        self.link_b(port, trunk)?;
                        self.reserve(port, -1);
                        self.append_item(&res, port, rate);
                    }
                } else {
                    for (&y, res) in &joins {
                        let port = self.put1("titanium-conveyor", tx - step, y, d)?;
                        self.reserve(port, -1);
                        self.append_item(res, port, portion[b][res]);
                    }
                }
                if prev.0 != tx {
                    return Err("flush rows do not meet".into());
                }
            } else {
                for (i, res) in inputs.iter().enumerate() {
                    let i = i as i32;
                    let x = col(if flush_phase {
                        i
                    } else if i != 0 {
                        2 * i
                    } else {
                        0
                    });
                    let rate = portion[0][res];
                    if i == 0 {
                        flow += rate;
                        let t = self.put1(flush_block, x - step, bus_y, d)?;
                        let port = self.tag(t, flow);
                        if flush_phase {
                            push_run(Some(port), &mut cur_run, &mut path_runs)?;
                        }
                        self.reserve(port, -1);
                        self.append_item(res, port, rate);
                    } else if flush_phase {
                        merge_joins0.push((i, res.clone(), x, rate));
                    } else {
                        merge_gates.insert(2 * i);
                        let port = self.put1("titanium-conveyor", x, bus_y - 1, U)?;
                        self.reserve(port, -1);
                        self.append_item(res, port, rate);
                    }
                }
            }
            let mut gates: IndexSet<i32> = IndexSet::new();
            let crowded = |gates: &IndexSet<i32>, g: i32| -> bool {
                let h = |v: i32| gates.contains(&v);
                if flush_phase {
                    if h(g - 1) {
                        h(g - 2) || h(g + 1) || h(g + 2)
                    } else if h(g + 1) {
                        h(g + 2) || h(g - 1) || h(g - 2)
                    } else {
                        h(g - 2) || h(g + 2) || merge_gates.contains(&(g - 1)) || merge_gates.contains(&(g - 2))
                    }
                } else {
                    h(g - 1) && (h(g - 2) || h(g + 1)) || h(g + 1) && h(g + 2)
                }
            };
            for m in sorted_items(&band.items) {
                let s = plan.s(m.s);
                if s.inputs.is_empty() {
                    continue;
                }
                let size = s.size;
                if flush_phase {
                    if gates.iter().any(|&x| x >= m.start && x < m.start + size) {
                        continue;
                    }
                    let limit_x = if b < nb - 1 { Some(width - 1) } else { None };
                    let cols: Vec<i32> = (0..size)
                        .map(|i| m.start + i)
                        .filter(|&x| limit_x.is_none_or(|l| x < l))
                        .collect();
                    let g = cols
                        .iter()
                        .copied()
                        .find(|&x| gates.contains(&(x - 1)) && !crowded(&gates, x))
                        .or_else(|| cols.iter().copied().find(|&x| x == m.start + 1 && !crowded(&gates, x)))
                        .or_else(|| cols.iter().copied().find(|&x| !crowded(&gates, x)))
                        .unwrap_or(-1);
                    if g < 0 || gates.contains(&g) {
                        return Err("no room for a flush gate".into());
                    }
                    gates.insert(g);
                } else {
                    let mut g = m.start;
                    while g < m.start + size && (gates.contains(&(g - 1)) || gates.contains(&(g + 1))) {
                        g += 1;
                    }
                    if g >= m.start + size {
                        g = m.start;
                        while g < m.start + size && crowded(&gates, g) {
                            g += 1;
                        }
                    }
                    if gates.contains(&g) {
                        continue;
                    }
                    if g >= m.start + size {
                        if gates.iter().any(|&x| x >= m.start && x < m.start + size) {
                            continue;
                        }
                        return Err("no room for a flush gate".into());
                    }
                    gates.insert(g);
                }
            }
            let mut end = if b < nb - 1 { width } else { band.top.max(band.bottom) };
            if flush_phase && b == nb - 1 && (gates.contains(&(end - 1)) || gates.contains(&(end - 2))) {
                end += 1;
            }
            let mut fed_done: IndexSet<usize> = IndexSet::new();
            for i in 0..end {
                for m in &band.items {
                    if m.start == i {
                        let s = plan.s(m.s);
                        flow += js::sum(s.item_outputs.values().copied());
                    }
                }
                if merge_gates.contains(&i) {
                    let mi = (i / 2) as usize;
                    if let Some(res) = inputs.get(mi) {
                        flow += portion[0].get(res).copied().unwrap_or(0.0);
                    }
                    self.put1("overflow-gate", col(i), bus_y, 0)?;
                    push_run(None, &mut cur_run, &mut path_runs)?;
                } else if gates.contains(&i) {
                    for (mi, m) in band.items.iter().enumerate() {
                        let s = plan.s(m.s);
                        if !fed_done.contains(&mi) && i >= m.start && i < m.start + s.size && !s.inputs.is_empty() {
                            fed_done.insert(mi);
                            let cnt = if s.unit {
                                1.0
                            } else if s.count.truthy() {
                                s.count
                            } else {
                                1.0
                            };
                            let m_in = js::sum(s.inputs.iter().map(|(k, v)| {
                                s.item_feed
                                    .as_ref()
                                    .and_then(|f| f.get(k))
                                    .copied()
                                    .unwrap_or_else(|| v * s.run.unwrap_or(cnt))
                                    / cnt
                            }));
                            flow = js::max2(0.0, flow - m_in);
                        }
                    }
                    self.put1("underflow-gate", col(i), bus_y, 0)?;
                    push_run(None, &mut cur_run, &mut path_runs)?;
                } else {
                    let join = if b == 0 && flush_phase {
                        merge_joins0.iter().find(|j| j.0 == i).cloned()
                    } else {
                        None
                    };
                    if let Some(j) = &join {
                        flow += j.3;
                    }
                    let t = self.put1(flush_block, col(i), bus_y, d)?;
                    let trunk = self.tag(t, flow);
                    push_run(Some(trunk), &mut cur_run, &mut path_runs)?;
                    if let Some((_, res, x, rate)) = join {
                        let port = self.put1(PHASE, x, bus_y - 1, U)?;
                        self.tag(port, rate);
                        self.link_b(port, trunk)?;
                        self.reserve(port, -1);
                        self.append_item(&res, port, rate);
                    }
                }
            }
            for m in &band.items {
                let unit = &all_units[m.s];
                let s = unit.s.clone();
                let sz = s.size;
                let lo0 = lo(sz);
                let left = if east { m.start } else { width - m.start - sz };
                let y0 = if m.top { bus_y + 1 } else { bus_y - sz };
                let (cx, cy) = (left + lo0, y0 + lo0);
                let cfg = s.unit_config.as_ref().map(|u| Config {
                    unit: Some(u.clone()),
                    ..Default::default()
                });
                let t = self.put(&s.block, cx, cy, if s.unit { d } else { 0 }, cfg, sz)?;
                let body = self.body(cx, cy, sz, t, Some(s.clone()), None, bus_y + 1);
                self.crafters.push(body);
                if s.power {
                    self.consumers.push(body);
                }
                if unit.lane_last {
                    let face_x = if east { left + sz - 1 } else { left };
                    self.outs.insert(
                        unit.lane_out.clone().unwrap(),
                        Out {
                            t,
                            mark: Some((face_x, cy)),
                            side: Some(if east { "east" } else { "west" }.into()),
                        },
                    );
                    let naval = s.naval.truthy();
                    let dx_max = if naval { 5 } else { 4 };
                    let dy_lo = if naval { 4 } else { 3.min(lo0) };
                    let dy_hi = if naval { 4 } else { 3.min(sz - 1 - lo0) };
                    for dx in 1..=dx_max {
                        for dy in -dy_lo..=dy_hi {
                            self.reserved.insert((face_x + step * dx, cy + dy));
                        }
                    }
                }
            }
            prev = (if east { width } else { -1 }, bus_y);
        }
        let x_last_of = |c: &Ctx, east: bool| -> i32 {
            c.tiles
                .values()
                .filter(|&&t| c.ts[t].y == bus_y && c.ts[t].size == 1)
                .map(|&t| c.ts[t].x)
                .fold(if east { i32::MIN } else { i32::MAX }, |m, x| {
                    if east {
                        m.max(x)
                    } else {
                        m.min(x)
                    }
                })
        };
        if let (true, Some(tl)) = (flush_turn, turn_lane) {
            let max_y = self
                .tiles
                .values()
                .map(|&t| self.ts[t].y + self.thi(t))
                .fold(0, i32::max);
            let uy = max_y + liquid_gap + 1;
            let lane = order[tl].lane.clone().unwrap();
            let n_tiers = lane.len();
            type Step = (char, i32, i32, i32);
            let (places, entry, path): (Vec<[i32; 3]>, (i32, i32), Vec<Step>) = if n_tiers == 5 {
                (
                    vec![[1, 1, R], [4, 1, U], [3, 4, U], [1, 9, R], [8, 8, R]],
                    (-1, 13),
                    vec![
                        ('P', 0, 13, R),
                        ('u', 0, 12, R),
                        ('P', 0, 11, R),
                        ('P', 0, 0, R),
                        ('P', 1, 0, R),
                        ('u', 2, 0, R),
                        ('P', 3, 0, R),
                        ('P', 4, 0, R),
                        ('u', 5, 0, R),
                        ('P', 6, 0, R),
                        ('P', 8, 0, R),
                        ('P', 8, 4, R),
                        ('u', 8, 5, R),
                        ('P', 8, 6, R),
                        ('P', 10, 6, R),
                        ('P', 10, 7, R),
                        ('u', 11, 7, R),
                        ('P', 12, 7, R),
                        ('E', 13, 7, R),
                    ],
                )
            } else if n_tiers == 4 {
                (
                    vec![[1, 1, R], [4, 1, U], [3, 4, R], [8, 3, R]],
                    (-1, 7),
                    vec![
                        ('P', 2, 7, R),
                        ('u', 2, 6, R),
                        ('P', 2, 5, R),
                        ('P', 0, 5, R),
                        ('P', 0, 0, R),
                        ('P', 1, 0, R),
                        ('u', 2, 0, R),
                        ('P', 3, 0, R),
                        ('P', 4, 0, R),
                        ('u', 5, 0, R),
                        ('P', 6, 0, R),
                        ('P', 9, 0, R),
                        ('P', 9, 2, R),
                        ('u', 10, 2, R),
                        ('P', 11, 2, R),
                        ('E', 12, 2, R),
                    ],
                )
            } else {
                (
                    vec![[1, 1, R], [4, 1, U], [3, 4, R]],
                    (-1, 7),
                    vec![
                        ('P', 2, 7, R),
                        ('u', 2, 6, R),
                        ('P', 2, 5, R),
                        ('P', 0, 5, R),
                        ('P', 0, 0, R),
                        ('P', 1, 0, R),
                        ('u', 2, 0, R),
                        ('P', 3, 0, R),
                        ('P', 4, 0, R),
                        ('u', 5, 0, R),
                        ('P', 6, 0, R),
                        ('E', 7, 0, R),
                    ],
                )
            };
            for (i, tier) in lane.iter().enumerate() {
                let sz = tier.size;
                let aa = lo(sz);
                let [px, py, rot] = places[i];
                let cfg = tier.unit_config.as_ref().map(|u| Config {
                    unit: Some(u.clone()),
                    ..Default::default()
                });
                let t = self.put(&tier.block, px + aa, uy + py + aa, rot, cfg, sz)?;
                let (tx, ty) = (self.ts[t].x, self.ts[t].y);
                let body = self.body(tx, ty, sz, t, Some(Rc::new(tier.clone())), None, uy + py + sz);
                self.crafters.push(body);
                if tier.power {
                    self.consumers.push(body);
                }
                if i == n_tiers - 1 {
                    let (de, dn) = dir(rot);
                    let face_x = tx
                        + if de > 0 {
                            hi(sz)
                        } else if de < 0 {
                            -lo(sz)
                        } else {
                            0
                        };
                    let face_y = ty
                        + if dn > 0 {
                            hi(sz)
                        } else if dn < 0 {
                            -lo(sz)
                        } else {
                            0
                        };
                    self.outs.insert(
                        order[tl].out.clone(),
                        Out {
                            t,
                            mark: Some((face_x, face_y)),
                            side: Some(SIDES[rot as usize].into()),
                        },
                    );
                    let naval = tier.naval.truthy();
                    let dx_max = if naval { 5 } else { 4 };
                    let dy_lo = if naval { 4 } else { 3.min(lo(sz)) };
                    let dy_hi = if naval { 4 } else { 3.min(hi(sz)) };
                    for dx in 1..=dx_max {
                        for dy in -dy_lo..=dy_hi {
                            self.reserved
                                .insert((face_x + de * dx - dn * dy, face_y + dn * dx + de * dy));
                        }
                    }
                }
            }
            let last = nb - 1;
            let east = last % 2 == 0;
            let step = if east { 1 } else { -1 };
            let d = if east { R } else { L };
            let x_last = x_last_of(self, east);
            let mut put_run = |c: &mut Ctx,
                               x: i32,
                               y: i32,
                               r: i32,
                               flow: f64,
                               cur_run: &mut Option<Vec<T>>,
                               path_runs: &mut Vec<Vec<T>>|
             -> Result<T, String> {
                let t = c.put1(PHASE, x, y, r)?;
                c.tag(t, flow);
                push_run(Some(t), cur_run, path_runs)?;
                Ok(t)
            };
            put_run(self, x_last + step, bus_y, d, flow, &mut cur_run, &mut path_runs)?;
            put_run(self, x_last + step, uy - 1, L, flow, &mut cur_run, &mut path_runs)?;
            if x_last + step != -1 {
                put_run(self, -1, uy - 1, U, flow, &mut cur_run, &mut path_runs)?;
            }
            put_run(self, entry.0, uy + entry.1, R, flow, &mut cur_run, &mut path_runs)?;
            let mut u_idx = 0;
            let turn_tiers: Vec<&Stage> = lane.iter().filter(|t| !t.inputs.is_empty()).collect();
            for (kind, px, py, rot) in path {
                match kind {
                    'u' => {
                        self.put1("underflow-gate", px, uy + py, 0)?;
                        push_run(None, &mut cur_run, &mut path_runs)?;
                        let t = turn_tiers.get(u_idx);
                        u_idx += 1;
                        if let Some(t) = t {
                            flow = js::max2(
                                0.0,
                                flow - js::sum(t.inputs.iter().map(|(k, v)| {
                                    t.item_feed
                                        .as_ref()
                                        .and_then(|f| f.get(k))
                                        .copied()
                                        .unwrap_or_else(|| v * t.run.unwrap_or(1.0))
                                })),
                            );
                        }
                    }
                    'E' => {
                        let t = self.put1(PHASE, px, uy + py, rot)?;
                        self.reserve(t, 1);
                        self.tag(t, flow);
                        self.excess = Some(t);
                        push_run(Some(t), &mut cur_run, &mut path_runs)?;
                        push_run(None, &mut cur_run, &mut path_runs)?;
                    }
                    _ => {
                        put_run(self, px, uy + py, rot, flow, &mut cur_run, &mut path_runs)?;
                    }
                }
            }
            for run in &path_runs {
                self.chain(run)?;
            }
        } else {
            let last = nb - 1;
            let east = last % 2 == 0;
            let step = if east { 1 } else { -1 };
            let d = if east { R } else { L };
            let mut x = x_last_of(self, east) + step;
            let internal_of = |res: &str| -> Option<f64> {
                a.overdrive
                    .as_ref()
                    .and_then(|o| o.internal.as_ref())
                    .and_then(|m| m.get(res))
                    .copied()
            };
            let item_products: Vec<String> = products
                .iter()
                .filter(|(_, p)| p.kind == "item")
                .map(|(k, _)| k.clone())
                .collect();
            if !item_products.is_empty() && bands.last().unwrap().lane {
                return Err("no room for flush outlets beside a unit exit".into());
            }
            for res in &item_products {
                if flush_phase || internal_of(res).truthy() {
                    let t = self.put1(flush_block, x, bus_y, d)?;
                    self.tag(t, flow);
                    push_run(Some(t), &mut cur_run, &mut path_runs)?;
                    x += step;
                }
                let t = self.put1(flush_block, x, bus_y, d)?;
                self.tag(t, flow);
                push_run(Some(t), &mut cur_run, &mut path_runs)?;
                x += step;
                self.put(
                    "inverted-sorter",
                    x,
                    bus_y,
                    0,
                    Some(Config {
                        item: Some(res.clone()),
                        ..Default::default()
                    }),
                    1,
                )?;
                push_run(None, &mut cur_run, &mut path_runs)?;
                self.reserved.insert((x, bus_y - 1));
                let out_rate = products[res].rate + internal_of(res).unwrap_or(0.0);
                let out;
                if flush_phase && out_rate > BUS_MAX + 1e-9 {
                    let p0 = self.put1(PHASE, x, bus_y + 1, U)?;
                    self.tag(p0, out_rate);
                    let p1 = self.put1(PHASE, x, bus_y + 2, U)?;
                    self.tag(p1, out_rate);
                    self.chain(&[p0, p1])?;
                    out = self.reserve(p1, 1);
                } else {
                    let t = self.put1("titanium-conveyor", x, bus_y + 1, U)?;
                    out = self.reserve(t, 1);
                }
                flow = js::max2(0.0, flow - out_rate);
                self.outs.insert(
                    res.clone(),
                    Out {
                        t: out,
                        mark: None,
                        side: None,
                    },
                );
                x += step;
            }
            let prev_tile = self.at_tile(x - step, bus_y);
            if (self.is_res(x, bus_y) || self.is_res(x + step, bus_y))
                && prev_tile.is_some_and(|p| self.ts[p].block == flush_block)
                && !self.is_occ(x - step, bus_y - 1)
                && !self.is_res(x - step, bus_y - 1)
                && !self.is_res(x - step, bus_y - 2)
                && !self.is_occ(x - step, bus_y - 2)
            {
                self.ts[prev_tile.unwrap()].rot = 3;
                let t = self.put1(flush_block, x - step, bus_y - 1, 3)?;
                self.reserve(t, 1);
                self.tag(t, flow);
                self.excess = Some(t);
                push_run(Some(t), &mut cur_run, &mut path_runs)?;
                push_run(None, &mut cur_run, &mut path_runs)?;
            } else {
                let t = self.put1(flush_block, x, bus_y, d)?;
                self.tag(t, flow);
                push_run(Some(t), &mut cur_run, &mut path_runs)?;
                x += step;
                let t = self.put1(flush_block, x, bus_y, d)?;
                self.reserve(t, 1);
                self.tag(t, flow);
                self.excess = Some(t);
                push_run(Some(t), &mut cur_run, &mut path_runs)?;
                push_run(None, &mut cur_run, &mut path_runs)?;
            }
            if flush_phase {
                for run in &path_runs {
                    self.chain(run)?;
                }
            }
        }
        if self.reserved.iter().any(|k| self.occupied.contains_key(k)) {
            return Err("flush blocked reserved clearance".into());
        }
        for k in &raw_keys {
            let got = js::sum(
                self.items
                    .get(k)
                    .map(|v| v.iter().map(|p| p.rate).collect())
                    .unwrap_or_else(Vec::new),
            );
            if (got - raw[k]).abs() > 1e-6 {
                return Err("missing flush raw inlet".into());
            }
        }
        Ok(true)
    }
}
