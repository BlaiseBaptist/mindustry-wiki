//! Pyratite (or metaglass from kilns) from raw items: two rows of mixers, mirrored across y = 0, in columns with one-tile
//! gaps. Each raw item enters one gap, and unset unloaders in the gaps and on y = 0 pass it from
//! mixer to mixer. Bridges on y = 0 touch both rows and collect the pyratite.
use super::ctx::{Ctx, Feed, Out};
use crate::consts::{BUS_MAX, BUS_MAX_PHASE, L, PHASE, U};
use crate::types::{Fed, Lay, LayoutArgs, Stage};

const DOWN: i32 = 3;
/// The longest row checked in the game. Longer ones take more tiles per item than two short rows.
const COLUMNS: i32 = 7;

impl Ctx<'_> {
    pub(super) fn pyratite_rows(&mut self, columns: i32) -> Result<Lay, String> {
        let product = self.a.fed.products.keys().next().cloned().ok_or("no product")?;
        let rate = self.a.fed.products[&product].rate;
        let bridge = if rate > BUS_MAX { PHASE } else { self.bridge };
        // Lead enters above and sand below one gap in the middle, and coal the gap beside it. A
        // gate facing an unloader sends its items to both sides, whatever brings them.
        let gap = |i: i32| 3 * i + 2;
        let middle = (columns - 2) / 2;
        for (item, x, y, rot) in [
            ("lead", gap(middle), 2, DOWN),
            ("sand", gap(middle), -2, U),
            ("coal", gap(middle + 1), 2, DOWN),
        ] {
            let Some(&flow) = self.a.fed.raw.get(item) else { continue };
            let t = self.put1("overflow-gate", x, y, rot)?;
            self.reserve(t, -1);
            self.items.insert(item.into(), vec![Feed { t, rate: flow }]);
        }
        let mut line = Vec::new();
        for i in (0..columns).rev() {
            for y in [1, -2] {
                self.wet_machine(0, 3 * i, y)?;
            }
            // A bridge refuses items from the side it links to, so the unloader left of each
            // collector can't push raw items into it.
            let take = self.put1(bridge, 3 * i + 1, 0, L)?;
            self.tag(take, rate);
            line.push(take);
            if i > 0 {
                self.put1("unloader", 3 * i, 0, 0)?;
            }
            if i < columns - 1 {
                for y in [2, 1, -1, -2] {
                    if !self.is_occ(gap(i), y) {
                        self.put1("unloader", gap(i), y, 0)?;
                    }
                }
            }
        }
        let out = self.put1(bridge, 0, 0, L)?;
        self.tag(out, rate);
        line.push(out);
        self.chain(&line)?;
        self.reserve(out, 1);
        self.outs.insert(
            product,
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

/// Whether `s` is a kiln at its base rates.
fn kiln(s: &Stage) -> bool {
    let near = |r: Option<&f64>| r.is_some_and(|r| (r - 2.).abs() < 1e-6);
    s.block == "kiln"
        && s.size == 2
        && s.power
        && s.inputs.len() == 2
        && near(s.inputs.get("lead"))
        && near(s.inputs.get("sand"))
        && s.item_outputs.len() == 1
        && near(s.item_outputs.get("metaglass"))
        && s.liquid_inputs.is_empty()
        && s.boost <= 1.
}

/// The module for this copy, if it only mixes pyratite or presses glass from raw items.
pub(crate) fn pyratite_module(fed: &Fed) -> Option<Lay> {
    let [stage] = fed.stages.as_slice() else { return None };
    let (product, raws, column) = if super::blast::mixes_pyratite(stage) {
        ("pyratite", 3, 1.5)
    } else if kiln(stage) {
        ("metaglass", 2, 4.)
    } else {
        return None;
    };
    if fed.why.is_some()
        || fed.raw.len() != raws
        || fed.raw.values().any(|&r| r > BUS_MAX_PHASE)
        || !fed.liquids.is_empty()
        || !fed.tail.is_empty()
        || fed.products.len() != 1
    {
        return None;
    }
    let rate = fed.products.get(product)?.rate;
    let columns = ((rate / column - 1e-9).ceil() as i32).max(3);
    if columns > COLUMNS {
        return None;
    }
    let mut args = LayoutArgs::from_fed(fed);
    args.optimize_grid = true;
    args.split_raw = true;
    args.flush_phase = true;
    super::layout_inner(&fed.stages, &args, Some(super::Row::Pyratite(columns)))
        .ok()
        .flatten()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::Stage;
    use crate::{feed, plan};
    use indexmap::indexmap;

    fn request(rate: f64) -> Fed {
        let mixer = Stage {
            block: "pyratite-mixer".into(),
            key: "pyratite-mixer".into(),
            out: "pyratite".into(),
            size: 2,
            count: rate / 0.75,
            power: true,
            inputs: [("coal", 0.75), ("lead", 1.5), ("sand", 1.5)].map(|(k, v)| (k.to_string(), v)).into(),
            item_outputs: indexmap! { "pyratite".to_string() => 0.75 },
            ..Default::default()
        };
        let targets = indexmap! { "pyratite".to_string() => rate };
        let primary = indexmap! { "pyratite".to_string() => "pyratite-mixer".to_string() };
        feed(&plan(&[mixer], &targets, &primary, &Default::default()).unwrap(), 1., &Default::default())
    }

    #[test]
    fn rows_run_at_full_speed_from_one_inlet_per_item() {
        for (rate, width) in [(4.5, 8), (6., 11), (10.5, 20)] {
            let lay = pyratite_module(&request(rate)).unwrap();
            assert_eq!((lay.width, lay.height), (width, 5));
            assert!(lay.ports.items.len() == 3 && lay.ports.items.values().all(|ps| ps.len() == 1));
        }
        assert!(pyratite_module(&request(10.6)).is_none());
    }
}
