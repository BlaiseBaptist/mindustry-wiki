//! Spore fields without conduits: every extractor touches a cultivator and dumps water into it.
//!
//! Rows are two tiles high. `M` rows mix cultivators and extractors, `W` rows hold extractors
//! alone, shifted by one tile so that each touches two machines above and below. A one-tile `L`
//! line of bridges beside an `M` row collects its pods, and has room for power nodes.
use super::ctx::{Ctx, Out, T};
use crate::consts::{BUS_MAX, BUS_MAX_PHASE, L as WEST, PHASE, R, SCHEM_MAX};
use crate::types::{Fed, Lay, LayoutArgs, Stage};

/// Water in tenths per second.
const NEED: i32 = 180;
const PUMP: i32 = 66;
const PODS: f64 = 0.6;

#[derive(Clone, Copy, Debug, PartialEq)]
enum Kind {
    Pump,
    Plant,
}

/// Machine corners with a free line of cells beside every plant.
#[derive(Clone, Debug)]
pub(super) struct Field {
    machines: Vec<(Kind, i32, i32)>,
    /// `y` of each line, and the plant columns on it.
    lines: Vec<(i32, Vec<i32>)>,
    width: i32,
    height: i32,
}

fn is(s: &Stage, block: &str, water: f64, out: (&str, f64)) -> bool {
    let near = |rate: Option<&f64>, want: f64| rate.is_some_and(|r| (r - want).abs() < 1e-6);
    s.block == block
        && s.size == 2
        && s.power
        && s.lane.is_none()
        && s.inputs.is_empty()
        && s.liquid_inputs.len() == (water > 0.) as usize
        && (water == 0. || near(s.liquid_inputs.get("water"), water))
        && s.item_outputs.len() + s.liquid_outputs.len() == 1
        && near(s.item_outputs.get(out.0).or(s.liquid_outputs.get(out.0)), out.1)
}

/// The two stages of a pod field: extractors first.
pub(super) fn pod_stages(fed: &Fed) -> Option<(usize, usize)> {
    let find = |block: &str| fed.stages.iter().position(|s| s.block == block);
    let (w, c) = (find("water-extractor")?, find("cultivator")?);
    (is(&fed.stages[w], "water-extractor", 0., ("water", f64::from(PUMP) / 10.))
        && is(&fed.stages[c], "cultivator", f64::from(NEED) / 10., ("spore-pod", PODS)))
    .then_some((w, c))
}

/// Whether every plant can get `need` water, by augmenting paths over touching machines.
fn watered(machines: &[(Kind, i32, i32)], need: i32) -> bool {
    let of = |kind| (0..machines.len()).filter(|&i| machines[i].0 == kind).collect::<Vec<_>>();
    let (pumps, plants) = (of(Kind::Pump), of(Kind::Plant));
    let touch = |a: &(Kind, i32, i32), b: &(Kind, i32, i32)| {
        let (dx, dy) = ((a.1 - b.1).abs(), (a.2 - b.2).abs());
        dx == 2 && dy < 2 || dy == 2 && dx < 2
    };
    let near: Vec<Vec<usize>> = plants
        .iter()
        .map(|&p| (0..pumps.len()).filter(|&i| touch(&machines[p], &machines[pumps[i]])).collect())
        .collect();
    // sent[w]: plants served by pump w and their shares.
    let mut sent: Vec<Vec<(usize, i32)>> = vec![vec![]; pumps.len()];
    let mut spare = vec![PUMP; pumps.len()];
    for p in 0..plants.len() {
        let mut left = need;
        while left > 0 {
            // A pump with spare water, reached through pumps shared with other plants.
            // from[w]: the plant that would take from w; via[q]: the pump that would drop q.
            let mut from = vec![usize::MAX; pumps.len()];
            let mut via = vec![usize::MAX; plants.len()];
            let mut queue = vec![p];
            let mut found = None;
            let mut i = 0;
            'search: while i < queue.len() {
                let q = queue[i];
                i += 1;
                for &w in &near[q] {
                    if from[w] != usize::MAX {
                        continue;
                    }
                    from[w] = q;
                    if spare[w] > 0 {
                        found = Some(w);
                        break 'search;
                    }
                    for &(r, amount) in &sent[w] {
                        if amount > 0 && r != p && via[r] == usize::MAX {
                            via[r] = w;
                            queue.push(r);
                        }
                    }
                }
            }
            let Some(last) = found else { return false };
            let mut path = vec![(last, from[last])];
            while path.last().unwrap().1 != p {
                let w = via[path.last().unwrap().1];
                path.push((w, from[w]));
            }
            let share = |sent: &Vec<Vec<(usize, i32)>>, w: usize, q: usize| {
                sent[w].iter().find(|s| s.0 == q).map_or(0, |s| s.1)
            };
            let mut amount = left.min(spare[last]);
            for k in 1..path.len() {
                amount = amount.min(share(&sent, path[k].0, path[k - 1].1));
            }
            spare[last] -= amount;
            let mut give = |w: usize, q: usize, by: i32| match sent[w].iter_mut().find(|s| s.0 == q) {
                Some(s) => s.1 += by,
                None => sent[w].push((q, by)),
            };
            for (k, &(w, q)) in path.iter().enumerate() {
                give(w, q, amount);
                if k > 0 {
                    give(w, path[k - 1].1, -amount);
                }
            }
            left -= amount;
        }
    }
    true
}

/// Row orders: each line has a mixed row on one or both sides, with extractor rows between.
fn patterns() -> Vec<String> {
    let mut out = Vec::new();
    for lines in 1..=5 {
        for start in ["L", "ML", "WML"] {
            for end in ["", "M", "MW"] {
                if lines == 1 && start == "L" && end.is_empty() {
                    continue;
                }
                for joins in 0..2_usize.pow(lines - 1) {
                    let mut s = start.to_string();
                    let mut j = joins;
                    for _ in 1..lines {
                        s += ["MWML", "MWWML"][j % 2];
                        j /= 2;
                    }
                    s += end;
                    out.push(s);
                }
            }
        }
    }
    out
}

/// Row pattern and width of every field that could hold `plants` and their water, smallest first.
fn shapes(plants: i32, need: i32, max: (i32, i32)) -> Vec<(i32, i32, String)> {
    let mut out = Vec::new();
    for p in patterns() {
        let count = |k: char| p.chars().filter(|&c| c == k).count() as i32;
        let (l, m, w) = (count('L'), count('M'), count('W'));
        let height = l + 2 * (m + w);
        let load = f64::from(plants) * PODS / f64::from(l);
        if height > max.1 || plants < m || load > BUS_MAX + 1e-9 {
            continue;
        }
        for width in 4..=max.0 {
            let pumps = m * (width / 2) + w * (width / 2) - plants;
            if pumps * PUMP >= plants * need && m * (width / 2) >= plants {
                out.extend((width..width + 6).map(|w| (w * height, w, p.clone())));
                break;
            }
        }
    }
    out.sort();
    out.retain(|s| s.1 <= max.0);
    out
}

fn field(pattern: &str, plants: i32, width: i32, need: i32) -> Option<Field> {
    (0..STARTS).find_map(|start| spread(pattern, plants, width, need, start))
}

/// How far the plants of the `m`th mixed row are moved along it, in quarters of their spacing.
fn phase(start: i32, m: i32) -> i32 {
    match start / 2 {
        0 => 1,
        1 => 1 + 2 * (m % 2),
        2 => 0,
        3 => 3 * (m % 2),
        4 => 2,
        _ => 2 * (m % 3),
    }
}
const STARTS: i32 = 12;

fn spread(pattern: &str, plants: i32, width: i32, need: i32, start: i32) -> Option<Field> {
    // An even width leaves nothing to shift a mixed row by.
    let (wide, mix) = (1 - start % 2, start % 2 * (width % 2));
    let mixed = pattern.chars().filter(|&c| c == 'M').count() as i32;
    let slots = width / 2;
    let mut f = Field {
        machines: vec![],
        lines: vec![],
        width,
        height: 0,
    };
    let mut m = 0;
    for row in pattern.chars() {
        let y = f.height;
        f.height += if row == 'L' { 1 } else { 2 };
        match row {
            'L' => f.lines.push((y, vec![])),
            'W' => f
                .machines
                .extend((0..(width - wide) / 2).map(|k| (Kind::Pump, 2 * k + wide, y))),
            _ => {
                let n = (m + 1) * plants / mixed - m * plants / mixed;
                for k in 0..slots {
                    let at = |k: i32| (4 * k * n + slots * phase(start, m)) / (4 * slots);
                    let kind = if at(k + 1) > at(k) { Kind::Plant } else { Kind::Pump };
                    f.machines.push((kind, 2 * k + mix, y));
                }
                m += 1;
            }
        }
    }
    if !watered(&f.machines, need) {
        return None;
    }
    for (y, on) in &mut f.lines {
        let beside = |p: &&(Kind, i32, i32)| p.0 == Kind::Plant && (p.2 == *y + 1 || p.2 == *y - 2);
        let mut xs: Vec<i32> = f.machines.iter().filter(beside).map(|p| p.1).collect();
        if xs.is_empty() || xs.len() as f64 * PODS > BUS_MAX + 1e-9 {
            return None;
        }
        xs.sort_unstable();
        xs.dedup();
        *on = xs;
    }
    Some(f)
}

impl Ctx<'_> {
    pub(super) fn pod_machines(&mut self, f: &Field, x0: i32, y0: i32, stages: (usize, usize)) -> Result<(), String> {
        for &(kind, x, y) in &f.machines {
            let stage = if kind == Kind::Pump { stages.0 } else { stages.1 };
            self.wet_machine(stage, x0 + x, y0 + y)?;
        }
        Ok(())
    }

    /// Bridges along one line towards column `to`, over every plant of the line.
    pub(super) fn pod_line(&mut self, xs: &[i32], x0: i32, y: i32, to: i32) -> Result<Vec<T>, String> {
        let mut xs: Vec<i32> = xs.iter().map(|x| x0 + x).collect();
        let (first, last) = (xs[0], *xs.last().unwrap());
        if to < first {
            // Reach every plant from its nearer tile.
            xs.reverse();
        }
        let mut chain = Vec::new();
        for x in xs {
            chain.push(self.put1(self.bridge, x, y, if to < last { WEST } else { R })?);
        }
        Ok(chain)
    }

    fn pod_field(&mut self, f: &Field) -> Result<Lay, String> {
        let stages = pod_stages(&self.a.fed).ok_or("no pod field")?;
        self.pod_machines(f, 0, 0, stages)?;
        let rate = self.a.fed.products["spore-pod"].rate;
        let edge = f.width - 1;
        let n = f.lines.len();
        let mut collected: Vec<T> = Vec::new();
        for (i, (y, xs)) in f.lines.iter().enumerate() {
            let mut line = self.pod_line(xs, 0, *y, edge)?;
            if n == 1 {
                if self.ts[*line.last().unwrap()].x < edge {
                    line.push(self.put1(self.bridge, edge, *y, R)?);
                }
                self.chain(&line)?;
                collected.push(*line.last().unwrap());
                continue;
            }
            let last = i == n - 1;
            let post = self.put1(PHASE, edge, *y, R)?;
            self.tag(post, rate);
            collected.push(post);
            let stop = if last { edge - 1 } else { edge };
            line.retain(|&t| self.ts[t].x < stop);
            if last {
                let hand = self.put1(PHASE, edge - 1, *y, R)?;
                self.tag(hand, rate);
                self.link_b(hand, post)?;
            }
            if self.ts[*line.last().unwrap()].x < stop - 1 {
                line.push(self.put1(self.bridge, stop - 1, *y, R)?);
            }
            self.chain(&line)?;
        }
        self.chain(&collected)?;
        let out = *collected.last().unwrap();
        self.reserve(out, 1);
        self.outs.insert(
            "spore-pod".into(),
            Out {
                t: out,
                mark: None,
                side: None,
            },
        );
        let nodes = self.place_power(true)?;
        Ok(self.finish(&nodes))
    }
}

#[derive(Clone, Debug)]
pub(super) enum Pods {
    Field(Field),
}

impl Pods {
    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        match self {
            Pods::Field(f) => c.pod_field(f),
        }
    }
}

/// The smallest pod field for this copy.
pub(crate) fn pod_module(fed: &Fed) -> Option<Lay> {
    let stages = pod_stages(fed)?;
    if fed.why.is_some()
        || fed.stages.len() != 2
        || !fed.raw.is_empty()
        || !fed.liquids.is_empty()
        || !fed.tail.is_empty()
        || fed.products.len() != 1
        || fed.products.get("spore-pod")?.rate > BUS_MAX_PHASE
    {
        return None;
    }
    let plants = fed.stages[stages.1].count as i32;
    // Rounding the plants up leaves some of them with spare capacity.
    let load = fed.products["spore-pod"].rate / PODS / f64::from(plants);
    let need = ((f64::from(NEED) * load * 1.01).ceil() as i32).min(NEED);
    let mut best: Option<Lay> = None;
    for (area, width, pattern) in shapes(plants, need, (SCHEM_MAX, SCHEM_MAX)).into_iter() {
        if best.as_ref().is_some_and(|b| b.width * b.height <= area) {
            break;
        }
        let Some(f) = field(&pattern, plants, width, need) else { continue };
        let mut args = LayoutArgs::from_fed(fed);
        args.optimize_grid = true;
        args.split_raw = true;
        let lay = super::layout_inner(&fed.stages, &args, Some(super::Row::Pods(Pods::Field(f)))).ok().flatten();
        if let Some(lay) = lay {
            if best.as_ref().is_none_or(|b| lay.width * lay.height < b.width * b.height) {
                best = Some(lay);
            }
        }
    }
    best
}


#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_plant_in_a_field_is_watered_and_collected() {
        for plants in [2, 5, 10, 21, 50] {
            let f = shapes(plants, NEED, (SCHEM_MAX, SCHEM_MAX))
                .into_iter()
                .find_map(|(_, width, pattern)| field(&pattern, plants, width, NEED))
                .unwrap();
            assert!(watered(&f.machines, NEED));
            let grown: Vec<_> = f.machines.iter().filter(|m| m.0 == Kind::Plant).collect();
            assert_eq!(grown.len() as i32, plants);
            for (_, x, y) in grown {
                assert!(f.lines.iter().any(|(l, xs)| (*l == y + 2 || *l == y - 1) && xs.contains(x)));
            }
            if plants >= 10 {
                assert!(f.width * f.height <= 20 * plants, "{}x{} for {plants}", f.width, f.height);
            }
        }
    }
}
