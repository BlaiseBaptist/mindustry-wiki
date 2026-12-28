//! Blast compound beside a spore field. Pairs of pyratite and blast mixers stand in columns with
//! one-tile gaps, mirrored across y = 0. Each item enters one gap, and unset unloaders in the
//! gaps and on y = 0 pass it from mixer to mixer.
use super::ctx::{Ctx, Feed, Out, T};
use super::pods::{field, pod_stages, shapes, Field, NEED, PODS};
use crate::consts::{BUS_MAX, L, PHASE, R, SCHEM_MAX, U};
use crate::types::{Fed, Lay, LayoutArgs};

const DOWN: i32 = 3;
/// Blast compound per column of four mixers.
const COLUMN: f64 = 1.5;
/// Share of their full speed that the mixers are asked for.
const LOAD: f64 = 0.985;

#[derive(Clone, Debug)]
pub(super) struct Mixers {
    field: Field,
    /// Columns of four mixers.
    columns: i32,
    /// Silicon smelters beyond the last column.
    smelters: i32,
}

impl Mixers {
    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let find = |block: &str| c.a.fed.stages.iter().position(|s| s.block == block).ok_or("no mixers");
        let (pyratite, blast) = (find("pyratite-mixer")?, find("blast-mixer")?);
        let stages = pod_stages(&c.a.fed).ok_or("no pod field")?;
        let rate = c.a.fed.products["blast-compound"].rate;
        for i in 0..self.columns {
            for (stage, y) in [(blast, 3), (pyratite, 1), (pyratite, -2), (blast, -4)] {
                c.wet_machine(stage, 3 * i, y)?;
            }
            c.put1("unloader", 3 * i, 0, 0)?;
        }
        // Raw items arrive in the last gap. A bridge end never unloads back towards its sender,
        // so they reach the last column through an unloader and the others from their neighbour.
        let right = 3 * self.columns - 1;
        // One phase link can't cross three smelters, so lead then comes in from above.
        let far = self.smelters > 2;
        let edge = right + if self.smelters > 0 { 1 + 3 * self.smelters + i32::from(far) } else { 0 };
        let entry = right - 3;
        c.put1("unloader", entry - 1, 0, 0)?;
        let mut hubs = Vec::new();
        for x in (0..self.columns - 1).map(|g| 3 * g + 2) {
            if x == entry {
                for y in [4, -1, -4] {
                    c.put1("unloader", x, y, 0)?;
                }
                continue;
            }
            // Collectors link towards y = 0, away from the unloaders beside them.
            let hub = c.put1(PHASE, x, 0, R)?;
            for side in [1, -1] {
                let take = c.put1(PHASE, x, 4 * side, if side > 0 { DOWN } else { U })?;
                c.tag(take, rate.max(12.));
                c.link_b(take, hub)?;
                c.put1("unloader", x, 3 * side, 0)?;
                c.put1("unloader", x, 2 * side, 0)?;
            }
            hubs.push(hub);
        }
        let corner = c.put1(PHASE, right, 0, DOWN)?;
        let take = c.put1(PHASE, right, 4, DOWN)?;
        c.link_b(take, corner)?;
        hubs.extend([corner, c.put1(PHASE, right, -3, DOWN)?, c.put1(PHASE, right, -4, R)?]);
        if edge > right {
            hubs.push(c.put1(PHASE, edge, -4, R)?);
        }
        for &t in &hubs {
            c.tag(t, rate.max(12.));
        }
        c.chain(&hubs)?;
        self.outlet(c, "blast-compound", *hubs.last().unwrap());

        if far {
            let lead = self.link(c, "lead", &[(right + 1, 4), (right + 1, 1), (entry, 1)])?;
            c.ts[lead[0]].rot = DOWN;
            self.inlet(c, "lead", lead[0]);
        } else {
            self.feed(c, "lead", &[(edge, 1), (entry, 1)])?;
        }
        if self.smelters == 0 {
            self.feed(c, "coal", &[(edge, 2), (entry, 2)])?;
            self.feed(c, "sand", &[(edge, -2), (entry, -2)])?;
        } else {
            self.smelt(c, right, edge, entry)?;
        }

        let x0 = -1 - self.field.width;
        c.pod_machines(&self.field, x0, -4, stages)?;
        let (line, xs) = &self.field.lines[0];
        let mut pods = c.pod_line(xs, x0, line - 4, 0)?;
        pods.push(c.put1(c.bridge, -1, 0, R)?);
        c.chain(&pods)?;
        for side in [1, -1] {
            // Mixers can't unload into armored belts.
            for y in [1, 2] {
                c.put1("armored-conveyor", -1, y * side, if side > 0 { U } else { DOWN })?;
            }
            let from = c.put1(PHASE, -1, 3 * side, R)?;
            let to = c.put1(PHASE, entry, 3 * side, R)?;
            c.link_b(from, to)?;
        }
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }

    fn outlet(&self, c: &mut Ctx, item: &str, t: T) {
        c.reserve(t, 1);
        c.outs.insert(
            item.into(),
            Out {
                t,
                mark: None,
                side: None,
            },
        );
    }

    fn inlet(&self, c: &mut Ctx, item: &str, t: T) {
        let rate = c.a.fed.raw[item];
        c.reserve(t, -1);
        c.items.insert(item.into(), vec![Feed { t, rate }]);
    }

    /// Phase bridges from the edge through every point.
    fn feed(&self, c: &mut Ctx, item: &str, points: &[(i32, i32)]) -> Result<(), String> {
        let ts = self.link(c, item, points)?;
        self.inlet(c, item, ts[0]);
        Ok(())
    }

    fn link(&self, c: &mut Ctx, item: &str, points: &[(i32, i32)]) -> Result<Vec<T>, String> {
        let rate = c.a.fed.raw[item].max(12.);
        let mut ts = Vec::new();
        for &(x, y) in points {
            let t = c.put1(PHASE, x, y, L)?;
            ts.push(c.tag(t, rate));
        }
        c.chain(&ts)?;
        Ok(ts)
    }

    /// Smelters in a row, with coal arriving above and sand below. Gates serve the mixers first:
    /// lead limits the mixers, so the smelters get exactly what is left.
    fn smelt(&self, c: &mut Ctx, right: i32, edge: i32, entry: i32) -> Result<(), String> {
        let stage = c.a.fed.stages.iter().position(|s| s.block == SMELTER).ok_or("no smelter")?;
        let gate = edge + 1 - 3 * self.smelters;
        for i in 0..self.smelters {
            let x = gate + 3 * i;
            c.wet_machine(stage, x, 0)?;
            if i > 0 {
                for y in [0, 1] {
                    c.put1("unloader", x - 1, y, 0)?;
                }
            }
        }
        for x in gate + 1..=edge {
            // Unloaders can't push into the armored tiles.
            let gap = x < edge && (x - gate) % 3 == 2;
            let t = c.put1(if gap { "armored-conveyor" } else { "titanium-conveyor" }, x, 2, R)?;
            if x == edge {
                self.outlet(c, "silicon", t);
            }
            let t = c.put1("titanium-conveyor", x, 3, L)?;
            if x == edge {
                self.inlet(c, "coal", t);
            }
        }
        c.put1("overflow-gate", gate, 3, 0)?;
        c.put1("titanium-conveyor", gate, 2, DOWN)?;
        if gate > right + 2 {
            c.put1("titanium-conveyor", right + 2, 3, L)?;
        }
        c.put1("titanium-conveyor", right + 1, 3, DOWN)?;
        self.link(c, "coal", &[(right + 1, 2), (entry, 2)])?;

        self.feed(c, "sand", &[(edge, -2), (gate + 1, -2)])?;
        c.put1("overflow-gate", gate, -2, 0)?;
        c.put1("titanium-conveyor", gate, -1, U)?;
        self.link(c, "sand", &[(gate - 1, -2), (entry, -2)])?;
        Ok(())
    }
}

const SMELTER: &str = "silicon-smelter";

/// `fed` without its silicon smelters, and how many there are.
fn without_smelters(fed: &Fed) -> Option<(Fed, i32)> {
    let mut rest = fed.clone();
    let Some(i) = fed.stages.iter().position(|s| s.block == SMELTER) else {
        return Some((rest, 0));
    };
    let s = rest.stages.remove(i);
    let near = |rate: Option<&f64>, want: f64| rate.is_some_and(|r| (r - want).abs() < 1e-6);
    rest.products.shift_remove("silicon")?;
    // Two products leave by outlets of their own here, not on a shared belt.
    rest.tail.clear();
    (s.size == 2
        && s.lane.is_none()
        && s.inputs.len() == 2
        && near(s.inputs.get("coal"), 1.5)
        && near(s.inputs.get("sand"), 3.)
        && s.liquid_inputs.is_empty()
        && s.item_outputs.len() == 1
        && near(s.item_outputs.get("silicon"), 1.5))
    .then_some((rest, s.count as i32))
}

/// The smallest such module for this copy, if its recipes are the standard chain from raw items.
pub(crate) fn mixer_module(fed: &Fed) -> Option<Lay> {
    let (mixing, smelters) = without_smelters(fed)?;
    if !super::blast::standard(&mixing) {
        return None;
    }
    let (_, c) = pod_stages(fed)?;
    let rate = fed.products["blast-compound"].rate;
    let columns = ((rate / COLUMN / LOAD - 1e-9).ceil() as i32).max(3);
    // The pods reach the last gap in one phase link, and a belt brings the coal.
    if columns > 5 || smelters > 0 && fed.raw["coal"] > BUS_MAX {
        return None;
    }
    let plants = fed.stages[c].count as i32;
    let need = ((f64::from(NEED) * rate / PODS / f64::from(plants) * 1.01).ceil() as i32).min(NEED);
    let f = shapes(plants, need, (SCHEM_MAX, 9))
        .into_iter()
        .filter(|s| s.2 == "WMLMW")
        .find_map(|(_, width, pattern)| field(&pattern, plants, width, need))?;
    let mut args = LayoutArgs::from_fed(fed);
    args.optimize_grid = true;
    args.split_raw = true;
    args.flush_phase = true;
    let row = super::Row::Mixers(Mixers {
        field: f,
        columns,
        smelters,
    });
    super::layout_inner(&fed.stages, &args, Some(row)).ok().flatten()
}

#[cfg(test)]
mod tests {
    use super::super::blast::tests::request;
    use super::*;

    #[test]
    fn each_raw_item_arrives_once_beside_mixers_that_need_it() {
        for rate in [4., 5., 5.9, 7.] {
            let lay = mixer_module(&request(rate, 1.)).unwrap();
            assert!(lay.height == 9 && f64::from(lay.width) < 6.5 * rate + 6., "{}x{}", lay.width, lay.height);
            assert!(lay.ports.items.len() == 3 && lay.ports.items.values().all(|ps| ps.len() == 1));
        }
        assert!(mixer_module(&request(8., 1.)).is_none());
    }
}
