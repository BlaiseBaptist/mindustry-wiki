//! Blast compound beside a spore field. Pairs of pyratite and blast mixers stand in columns with
//! one-tile gaps, mirrored across y = 0. Each item enters one gap, and unset unloaders in the
//! gaps and on y = 0 pass it from mixer to mixer.
use super::ctx::{Ctx, Feed, Out};
use super::pods::{field, pod_stages, shapes, Field, NEED, PODS};
use crate::consts::{PHASE, R, SCHEM_MAX, U};
use crate::types::{Fed, Lay, LayoutArgs};

const DOWN: i32 = 3;
/// Blast compound per column of four mixers.
const COLUMN: f64 = 1.5;
/// Share of their full speed that the mixers are asked for.
const LOAD: f64 = 0.985;

#[derive(Clone, Debug)]
pub(super) struct Mixers {
    field: Field,
    columns: i32,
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
        let entry = right - 3;
        c.put1("unloader", entry - 1, 0, 0)?;
        let mut hubs = Vec::new();
        for x in (0..self.columns - 1).map(|g| 3 * g + 2) {
            if x == entry {
                for y in [4, -2, -4] {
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
            c.tag(hub, rate.max(12.));
            hubs.push(hub);
        }
        let corner = c.put1(PHASE, right, 0, DOWN)?;
        let take = c.put1(PHASE, right, 4, DOWN)?;
        c.link_b(take, corner)?;
        hubs.extend([corner, c.put1(PHASE, right, -3, DOWN)?]);
        hubs.push(c.put1(PHASE, right, -4, R)?);
        for &t in &hubs {
            c.tag(t, rate.max(12.));
        }
        c.chain(&hubs)?;
        let out = *hubs.last().unwrap();
        c.reserve(out, 1);
        c.outs.insert(
            "blast-compound".into(),
            Out {
                t: out,
                mark: None,
                side: None,
            },
        );
        for (item, y) in [("coal", 2), ("lead", 1), ("sand", -1)] {
            let flow = c.a.fed.raw[item];
            let inlet = c.put1(PHASE, right, y, 2)?;
            let end = c.put1(PHASE, entry, y, 2)?;
            c.tag(inlet, flow.max(12.));
            c.tag(end, flow.max(12.));
            c.link_b(inlet, end)?;
            c.reserve(inlet, -1);
            c.items.insert(item.into(), vec![Feed { t: inlet, rate: flow }]);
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
}

/// The smallest such module for this copy, if its recipes are the standard chain from raw items.
pub(crate) fn mixer_module(fed: &Fed) -> Option<Lay> {
    if !super::blast::standard(fed) {
        return None;
    }
    let (_, c) = pod_stages(fed)?;
    let rate = fed.products["blast-compound"].rate;
    let columns = ((rate / COLUMN / LOAD - 1e-9).ceil() as i32).max(4);
    if columns > 6 {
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
    let row = super::Row::Mixers(Mixers { field: f, columns });
    super::layout_inner(&fed.stages, &args, Some(row)).ok().flatten()
}
