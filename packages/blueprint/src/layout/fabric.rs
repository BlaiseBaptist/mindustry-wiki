//! Phase fabric in two rows of weavers, back to back. Sand enters through the outer cells of the
//! gaps. Thorium enters at the end of the rows and splits evenly over both. Unloaders in the
//! gaps pass both along. The fabric leaves on a bridge line between the rows, and beside its
//! end one unloader levels the sand if the rows get unlike shares. Larger copies are two such halves,
//! mirrored around the outlet.
//!
//! ```text
//! WW U WW s WW U WW U WW .      s sand, t thorium, U unloader
//! WW . WW U WW U WW t WW <      = fabric line, u unloader set to phase fabric
//! <= = uU . =. . =. . =. T      T thorium inlet, < bridge from it to a t
//! WW . WW U WW U WW t WW <
//! WW U WW U WW s WW U WW .
//! ```
use super::ctx::{Ctx, Feed, Out, T};
use crate::consts::{BUS_MAX_PHASE, L, PHASE, R, U};
use crate::types::{Config, Fed, Lay, LayoutArgs};

const DOWN: i32 = 3;
const WEAVER: &str = "phase-weaver";
const FABRIC: &str = "phase-fabric";
/// Share of their full speed that weavers reach in rows with unlike sand inlets.
const UNLIKE_LOAD: f64 = 0.933;
/// Sand that half of a larger copy can even out between two unlike rows.
const UNLIKE_SAND: f64 = 52.5;

#[derive(Clone, Debug)]
pub(super) struct Fabric {
    right: Half,
    left: Option<Half>,
}

/// Both rows on one side of the outlet.
#[derive(Clone, Debug)]
struct Half {
    /// Weavers in each row.
    n: i32,
    /// Sand for the top and the bottom row.
    sand: [f64; 2],
    thorium: f64,
}

/// Rates of the inlets that bring `rate`: full ones, then one with the rest.
fn split(rate: f64) -> Vec<f64> {
    let full = (rate / BUS_MAX_PHASE + 1e-9).floor();
    let rest = rate - full * BUS_MAX_PHASE;
    let mut out = vec![BUS_MAX_PHASE; full as usize];
    if rest > 1e-6 {
        out.push(rest);
    }
    out
}

fn only(item: &str) -> Option<Config> {
    Some(Config { item: Some(item.into()), ..Default::default() })
}

impl Half {
    /// One phase inlet of sand feeds six weavers, three to either side.
    fn new(sand: &[f64], thorium: f64) -> Option<Half> {
        let &[a, b] = sand else { return None };
        let load = if (a - b).abs() > 1e-6 { UNLIKE_LOAD } else { 1. };
        // With fewer columns the leveller would have to pass on nearly all it can carry.
        let n = (((a + b) / 10. / load - 1e-9).ceil() as i32).max(5);
        (a + b > BUS_MAX_PHASE + 4.).then_some(Half { n, sand: [a, b], thorium })
    }

    /// `side` is 1 to the right of the outlet and -1 to the left. `u` counts away from it.
    fn place(&self, c: &mut Ctx, side: i32, outlet: T) -> Result<(), String> {
        let n = self.n;
        let at = |u: i32| if side > 0 { u } else { -2 - u };
        let back = if side > 0 { L } else { R };
        for i in 0..n {
            let x = at(3 * i + i32::from(side < 0));
            c.wet_machine(0, x, 0)?;
            c.wet_machine(0, x, 3)?;
        }
        // Rows with unlike sand inlets even it out beside the outlet.
        let level = (self.sand[0] - self.sand[1]).abs() > 1e-6;
        // Thorium: the inlet hands over to a bridge above and one below.
        let inlet = c.put1(PHASE, at(3 * n - 1), 2, back)?;
        c.tag(inlet, self.thorium.max(12.));
        c.reserve(inlet, -1);
        c.append_item("thorium", inlet, self.thorium);
        for (k, inner, outer, dir) in [(0, 3, 4, DOWN), (1, 1, 0, U)] {
            let start = c.put1(PHASE, at(3 * n - 1), inner, back)?;
            let end = c.put1(PHASE, at(3 * n - 4), inner, back)?;
            for t in [start, end] {
                c.tag(t, self.thorium.max(12.));
            }
            c.link_b(start, end)?;
            // A full inlet beside a part-full one stands next to the leveller.
            let g = if level && k == 0 { 2 } else { (n + 1) / 2 };
            let t = c.put1(PHASE, at(3 * g - 1), outer, dir)?;
            c.tag(t, self.sand[k].max(12.));
            c.reserve(t, -1);
            c.append_item("sand", t, self.sand[k]);
        }
        // An unset unloader wastes turns on an item that is already level, so each gap has one for
        // sand and one for thorium. A last bridge never unloads back towards its sender, so the
        // unloader beside the thorium brings the last weaver both.
        for g in 1..n {
            for (y, item) in [(0, "sand"), (1, "thorium"), (3, "thorium"), (4, "sand")] {
                if c.is_occ(at(3 * g - 1), y) {
                    continue;
                }
                if !(level && g == 1 || g == n - 1 && item == "sand") {
                    c.put("unloader", at(3 * g - 1), y, 0, only(item), 1)?;
                } else if item == "sand" {
                    c.put1("unloader", at(3 * g - 1), y, 0)?;
                }
            }
        }
        let first = i32::from(side > 0 && c.ts[outlet].x == 0);
        let mut stops: Vec<i32> = (1..n).rev().map(|i| 3 * i).chain([first]).collect();
        if level {
            // The leveller takes the second weavers' place at the line. Their fabric joins it in
            // the first gap, through an unloader that carries nothing else.
            c.put("unloader", at(3), 2, 0, only(FABRIC), 1)?;
            c.put("unloader", at(4), 2, 0, only("sand"), 1)?;
            stops = (3..n).rev().map(|i| 3 * i).chain([7, 2, first]).collect();
        }
        let mut line = Vec::new();
        for u in stops {
            let t = c.put1(PHASE, at(u), 2, back)?;
            line.push(c.tag(t, 12.));
        }
        line.push(outlet);
        c.chain(&line)?;
        Ok(())
    }
}

impl Fabric {
    fn new(sand: f64, thorium: f64) -> Option<Fabric> {
        let (sand, thorium) = (split(sand), split(thorium));
        match (sand.len(), thorium.len()) {
            (2, 1) => Some(Fabric { right: Half::new(&sand, thorium[0])?, left: None }),
            (4, 2) if sand[3] == BUS_MAX_PHASE || sand[2] + sand[3] < UNLIKE_SAND + 1e-6 => Some(Fabric {
                right: Half::new(&sand[..2], thorium[0])?,
                left: Some(Half::new(&sand[2..], thorium[1])?),
            }),
            _ => None,
        }
    }

    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let rate = c.a.fed.products[FABRIC].rate.max(12.);
        let mut end = c.put1(PHASE, if self.left.is_some() { -1 } else { 0 }, 2, L)?;
        self.right.place(c, 1, end)?;
        if let Some(left) = &self.left {
            left.place(c, -1, end)?;
            // The halves share thorium; a bridge takes nothing from the side it links to.
            for y in [1, 4] {
                c.put("unloader", -1, y, 0, only("thorium"), 1)?;
            }
            let out = c.put1(PHASE, -1, 0, DOWN)?;
            c.link_b(end, out)?;
            c.tag(end, rate);
            end = out;
        }
        c.tag(end, rate);
        let t = c.reserve(end, 1);
        c.outs.insert(FABRIC.into(), Out { t, mark: None, side: None });
        for feeds in c.items.values_mut() {
            feeds.sort_by(|a: &Feed, b: &Feed| b.rate.total_cmp(&a.rate));
        }
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }
}

/// Two rows of weavers for this copy, if it makes nothing but phase fabric at normal speed.
pub(crate) fn fabric_rows(fed: &Fed) -> Option<Lay> {
    let near = |rate: Option<&f64>, want: f64| rate.is_some_and(|r| (r - want).abs() < 1e-6);
    let [s] = fed.stages.as_slice() else { return None };
    if s.block != WEAVER
        || s.size != 2
        || s.random
        || s.lane.is_some()
        || !s.liquid_inputs.is_empty()
        || s.inputs.len() != 2
        || !near(s.inputs.get("sand"), 5.)
        || !near(s.inputs.get("thorium"), 2.)
        || !near(s.item_outputs.get(FABRIC), 0.5)
        || fed.products.len() != 1
        || fed.raw.len() != 2
        || fed.why.is_some()
    {
        return None;
    }
    let fabric = Fabric::new(*fed.raw.get("sand")?, *fed.raw.get("thorium")?)?;
    let mut args = LayoutArgs::from_fed(fed);
    args.optimize_grid = true;
    args.split_raw = true;
    args.flush_phase = true;
    super::layout_inner(&fed.stages, &args, Some(super::Row::Fabric(fabric))).ok().flatten()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::Stage;
    use crate::{feed, plan};
    use indexmap::indexmap;

    fn request(rate: f64) -> Fed {
        let weaver = Stage {
            block: WEAVER.into(),
            key: WEAVER.into(),
            out: FABRIC.into(),
            size: 2,
            count: rate / 0.5,
            power: true,
            inputs: indexmap! { "thorium".into() => 2., "sand".into() => 5. },
            item_outputs: indexmap! { FABRIC.into() => 0.5 },
            ..Default::default()
        };
        let one = |v: f64| indexmap! { FABRIC.to_string() => v };
        let p = plan(&[weaver], &one(rate), &indexmap! { FABRIC.into() => WEAVER.into() }, &Default::default()).unwrap();
        feed(&p, 1., &Default::default())
    }

    #[test]
    fn every_inlet_is_on_the_edge_and_at_most_one_per_item_is_part_full() {
        for rate in [4.2, 5., 6., 10., 11.25, 12.] {
            let lay = fabric_rows(&request(rate)).unwrap();
            assert_eq!(lay.height, 5);
            assert!(f64::from(lay.width) <= 3. * rate + 4., "{rate}: {}", lay.width);
            assert!(crate::pack_inlets::inlets_packed(&lay));
            for (item, need) in [("sand", 10. * rate), ("thorium", 4. * rate)] {
                let ports = &lay.ports.items[item];
                assert!((ports.iter().map(|p| p.rate).sum::<f64>() - need).abs() < 1e-6);
                assert!(ports.iter().all(|p| p.at[1] == 0 || p.at[1] == 4 || p.at[0] == 0 || p.at[0] == lay.width - 1));
            }
        }
    }
}
