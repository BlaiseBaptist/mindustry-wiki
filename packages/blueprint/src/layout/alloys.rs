//! Surge alloy from raw items, each brought in once. Two rows of surge smelters stand back to
//! back; silicon smelters wrap around three sides of them and hand silicon straight over. Unset
//! unloaders in the gaps pass every raw item from machine to machine. They carry no product,
//! because nothing they touch takes one, and the alloy leaves on a bridge line between the rows.
//!
//! ```text
//! .. kk U SS U SS U SS U SS      S silicon, A surge, U unloader, k kiln or silicon
//! >. AAA U AAA > AAA U AAA SS
//! >- ... = U=. > .=U ..=.U >>    > last bridge of a raw item, = alloy line
//! <= ...   AAA U AAA U AAA SS
//! ```
use super::ctx::{Ctx, Feed, Out, T};
use crate::consts::{BUS_MAX_PHASE, L, PHASE, R};
use crate::types::{Config, Fed, Lay, LayoutArgs};

const DOWN: i32 = 3;
const SILICON: &str = "silicon-smelter";
const SURGE: &str = "surge-smelter";
const KILN: &str = "kiln";
/// Share of their full speed that the smelters are asked for.
const LOAD: f64 = 0.985;

#[derive(Clone, Debug)]
pub(super) struct Alloys {
    /// Columns of surge smelters, two to a column.
    columns: i32,
    /// Smelters along the top and bottom rows, counted from the right.
    top: i32,
    bottom: i32,
    /// A kiln takes the last place of the bottom row.
    kiln: bool,
    /// Whether the lower row has a smelter in the first column, where the ends of the bridge
    /// lines stand otherwise.
    full: bool,
}

impl Alloys {
    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let find = |block: &str| c.a.fed.stages.iter().position(|s| s.block == block).ok_or("no such machine");
        let (silicon, surge) = (find(SILICON)?, find(SURGE)?);
        let n = self.columns;
        let right = 4 * n - 1;
        // A last bridge never unloads back towards its sender, so each raw item ends in a gap
        // that also has unloaders. The coal line's relay stands beside nothing that hands on items.
        let relay = right > 11;
        // Three columns take lead and copper beside the middle one.
        let (near, far) = if relay { (7, 3) } else { (3, 7) };
        let low = if self.kiln { (7, 3) } else { (near, 2) };
        let ends = [("titanium", if self.kiln { 3 } else { far }, 7), (if self.kiln { "copper" } else { "lead" }, near, 8)];

        for i in 0..n {
            c.wet_machine(surge, 4 * i, 6)?;
            if i > 0 || self.full {
                c.wet_machine(surge, 4 * i, 2)?;
            }
        }
        for g in (1..n).map(|i| 4 * i - 1) {
            for y in [2, 3, 4, 6, 7, 8] {
                let taken = ends.iter().any(|&(_, x, ey)| (x, ey) == (g, y)) || (g, y) == low;
                if taken || g == 3 && (y < 5 && !self.full || relay && y == 6) {
                    continue;
                }
                // Set unloaders lift the alloy from four smelters onto one stop between them.
                let lift = !relay && g == 7 && (y == 4 || y == 6);
                let config = lift.then(|| Config { item: Some("surge-alloy".into()), ..Default::default() });
                c.put("unloader", g, y, 0, config, 1)?;
            }
        }
        for (item, x, y) in ends {
            self.feed(c, item, &[(-1, y), (x, y)])?;
        }
        if self.kiln {
            // Smelters take the lead first. The copper and titanium limit what they use, so the
            // kiln gets exactly what is left, and never makes more glass than was asked for.
            self.feed(c, "lead", &[(-1, 3), (1, 3)])?;
            c.put1("overflow-gate", 2, 3, 0)?;
            let ts = self.link(c, c.a.fed.raw["lead"], &[(3, 3), low])?;
            c.ts[ts[0]].rot = R;
            let x = right - 3 * self.bottom;
            // Nothing can hand glass or alloy back into an armored belt.
            c.put1("armored-conveyor", 2, 2, DOWN)?;
            if x > 2 {
                c.put1("armored-conveyor", 2, 1, R)?;
            }
            for bx in (-1..x).rev() {
                let t = c.put1("conveyor", bx, 0, L)?;
                if bx == -1 {
                    self.outlet(c, "metaglass", t);
                }
            }
        } else {
            self.feed(c, "copper", &[(-1, 2), low])?;
        }

        // The smelters on the right join both rows into one chain, fed in its middle.
        for y in [0, 3, 6, 9] {
            c.wet_machine(silicon, right, y)?;
        }
        for y in [2, 8] {
            for x in [right, right + 1] {
                c.put1("unloader", x, y, 0)?;
            }
        }
        let sand = c.put1(PHASE, right + 1, 5, L)?;
        self.inlet(c, "sand", sand);
        // Past one full link the rest comes in from above, two smelters along.
        let more = c.a.fed.raw["sand"] - BUS_MAX_PHASE;
        let second = (more > 1e-9).then_some((right - 4, 10));
        if let Some((x, y)) = second {
            c.items["sand"][0].rate = BUS_MAX_PHASE;
            let t = c.put1(PHASE, x, y, DOWN)?;
            c.tag(t, 12.);
            c.reserve(t, -1);
            c.append_item("sand", t, more);
        }
        let coal: &[(i32, i32)] = if relay { &[(-1, 5), (3, 5), (right, 5)] } else { &[(-1, 5), (right, 5)] };
        self.feed(c, "coal", coal)?;
        for (count, y) in [(self.top, 9), (self.bottom, 0)] {
            for i in 0..count {
                let x = right - 3 - 3 * i;
                // Beside the kiln only the unloader that reaches no surge smelter, or it passes lead.
                let kiln = self.kiln && y == 0 && i == count - 1;
                for dy in 0..if kiln { 1 } else { 2 } {
                    if second != Some((x + 2, y + dy)) {
                        c.put1("unloader", x + 2, y + dy, 0)?;
                    }
                }
                c.wet_machine(if kiln { find(KILN)? } else { silicon }, x, y)?;
            }
        }

        // Alloy: a smelter above and one below each stop, and no unset unloader beside it.
        let mut line = vec![(2, 5)];
        if relay {
            for x in (1..n).map(|i| 4 * i) {
                line.insert(0, (x, 5));
                c.put1("unloader", x + 2, 5, 0)?;
            }
        } else {
            line.insert(0, (7, 5));
            for x in [4, 5, 9, 10] {
                // Lead enters below and most of it is used above. Whatever waits goes to the kiln.
                let lead = self.kiln && (x == 5 || x == 9);
                let config = lead.then(|| Config { item: Some("lead".into()), ..Default::default() });
                c.put("unloader", x, 5, 0, config, 1)?;
            }
        }
        // A bridge takes nothing from the side it links to, so the line turns past the last stop.
        let last = if self.full || self.kiln { 0 } else { 2 };
        if last == 0 {
            line.push((last, 5));
        }
        line.push((last, if self.kiln { 2 } else { 0 }));
        let ts = self.link(c, c.a.fed.products["surge-alloy"].rate, &line)?;
        let mut end = *ts.last().unwrap();
        if self.kiln {
            end = c.put1("titanium-conveyor", -1, 2, L)?;
        }
        self.outlet(c, "surge-alloy", end);
        for &t in &ts {
            c.ts[t].rot = if c.ts[t].x == last { DOWN } else { L };
        }
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }

    fn outlet(&self, c: &mut Ctx, item: &str, t: T) {
        c.reserve(t, 1);
        c.outs.insert(item.into(), Out { t, mark: None, side: None });
    }

    fn inlet(&self, c: &mut Ctx, item: &str, t: T) {
        let rate = c.a.fed.raw[item];
        c.tag(t, rate.max(12.));
        c.reserve(t, -1);
        c.items.insert(item.into(), vec![Feed { t, rate }]);
    }

    fn feed(&self, c: &mut Ctx, item: &str, points: &[(i32, i32)]) -> Result<(), String> {
        let ts = self.link(c, c.a.fed.raw[item], points)?;
        for &t in &ts {
            c.ts[t].rot = R;
        }
        self.inlet(c, item, ts[0]);
        Ok(())
    }

    fn link(&self, c: &mut Ctx, rate: f64, points: &[(i32, i32)]) -> Result<Vec<T>, String> {
        let mut ts = Vec::new();
        for &(x, y) in points {
            let t = c.put1(PHASE, x, y, L)?;
            ts.push(c.tag(t, rate.max(12.)));
        }
        c.chain(&ts)?;
        Ok(ts)
    }
}

/// Whether this copy runs the standard recipes and makes its own silicon.
fn standard(fed: &Fed) -> bool {
    let near = |rate: Option<&f64>, want: f64| rate.is_some_and(|r| (r - want).abs() < 1e-6);
    let stage = |block: &str, size: i32, out: &str, made: f64, inputs: &[(&str, f64)]| {
        fed.stages.iter().any(|s| {
            s.block == block
                && s.size == size
                && !s.random
                && s.lane.is_none()
                && s.liquid_inputs.is_empty()
                && s.item_outputs.len() == 1
                && near(s.item_outputs.get(out), made)
                && s.inputs.len() == inputs.len()
                && inputs.iter().all(|(k, v)| near(s.inputs.get(*k), *v))
        })
    };
    fed.liquids.is_empty()
        && fed.why.is_none()
        && fed.products.contains_key("surge-alloy")
        && fed.products.values().all(|p| p.kind == "item")
        && fed.raw.len() == 5
        && stage(SILICON, 2, "silicon", 1.5, &[("coal", 1.5), ("sand", 3.)])
        && stage(SURGE, 3, "surge-alloy", 0.8, &[("copper", 2.4), ("lead", 3.2), ("titanium", 1.6), ("silicon", 2.4)])
        && match fed.stages.len() {
            2 => fed.products.len() == 1,
            3 => fed.products.len() == 2
                && fed.products.contains_key("metaglass")
                && stage(KILN, 2, "metaglass", 2., &[("lead", 2.), ("sand", 2.)]),
            _ => false,
        }
}

/// The smallest such module for this copy.
pub(crate) fn alloy_module(fed: &Fed) -> Option<Lay> {
    if !standard(fed) || fed.raw.iter().any(|(k, &r)| k != "sand" && r > BUS_MAX_PHASE + 1e-9) {
        return None;
    }
    let rate = fed.products["surge-alloy"].rate;
    let count = |made: f64, each: f64| (made / each / LOAD - 1e-9).ceil() as i32;
    let glass = fed.products.get("metaglass").map_or(0., |p| p.rate);
    let kiln = glass > 0.;
    let smelters = count(rate, 0.8);
    // Unloaders carry raw items for at most this much alloy between three columns.
    let full = !kiln && rate <= 4.5 + 1e-9;
    let columns = if full || smelters <= 5 { 3 } else { 4 };
    // A kiln at exactly full speed can't outrun its label, however much lead waits.
    // Surge smelters without slack keep the glass from settling on its label.
    if kiln && rate > 3.9 {
        return None;
    }
    if smelters > if kiln { 5 } else { 7 } || glass > 2. + 1e-9 {
        return None;
    }
    // Four smelters stand on the right; the others share the two rows, a kiln's place included.
    let rest = (count(3. * rate, 1.5) - 4 + i32::from(kiln)).max(match fed.raw["sand"] {
        // The last smelters in line need slack once sand comes in at two places.
        sand if sand > BUS_MAX_PHASE + 1e-9 => 8,
        _ if full => 6,
        _ => 2,
    });
    let row = (4 * columns - 1) / 3;
    // The kiln's place is the third from the right, or the fourth with another column.
    let bottom = if kiln { columns } else { rest / 2 };
    let top = rest - bottom;
    if top > row {
        return None;
    }
    if fed.raw["sand"] > BUS_MAX_PHASE + 1e-9 && (kiln || columns < 4 || top < 2) {
        return None;
    }
    let mut args = LayoutArgs::from_fed(fed);
    args.optimize_grid = true;
    args.split_raw = true;
    args.flush_phase = true;
    let row = super::Row::Alloys(Alloys { columns, top, bottom, kiln, full });
    super::layout_inner(&fed.stages, &args, Some(row)).ok().flatten()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{Stage, Tile};
    use crate::{feed, plan};
    use indexmap::indexmap;

    fn request(rate: f64, glass: f64) -> Fed {
        let stage = |block: &str, out: &str, size: i32, count: f64, made: f64, inputs: &[(&str, f64)]| Stage {
            block: block.into(),
            key: block.into(),
            out: out.into(),
            size,
            count,
            power: true,
            inputs: inputs.iter().map(|(k, v)| (k.to_string(), *v)).collect(),
            item_outputs: indexmap! { out.to_string() => made },
            ..Default::default()
        };
        let mut stages = vec![
            stage(SILICON, "silicon", 2, rate * 2., 1.5, &[("coal", 1.5), ("sand", 3.)]),
            stage(SURGE, "surge-alloy", 3, rate / 0.8, 0.8, &[("titanium", 1.6), ("copper", 2.4), ("lead", 3.2), ("silicon", 2.4)]),
        ];
        let mut targets = indexmap! { "surge-alloy".to_string() => rate };
        if glass > 0. {
            stages.push(stage(KILN, "metaglass", 2, glass / 2., 2., &[("lead", 2.), ("sand", 2.)]));
            targets.insert("metaglass".into(), glass);
        }
        let primary = stages.iter().map(|s| (s.out.clone(), s.key.clone())).collect();
        let p = plan(&stages, &targets, &primary, &Default::default()).unwrap();
        feed(&p, 1., &Default::default())
    }

    /// No unset unloader may reach a linked bridge, which would take any item from it, and only
    /// surge smelters may touch the alloy line.
    fn no_stray_handoff(lay: &Lay) {
        let at = |x: i32, y: i32| {
            lay.tiles.iter().find(|t| crate::hub_ports::footprint(t).contains(&(x, y)))
        };
        let linked = |t: &Tile| t.point().is_some();
        for t in lay.tiles.iter().filter(|t| linked(t)) {
            let [px, py] = t.point().unwrap();
            for (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)] {
                if (dx, dy) == (px.signum(), py.signum()) {
                    continue;
                }
                let Some(n) = at(t.x + dx, t.y + dy) else { continue };
                let unset = n.block == "unloader" && n.config.is_none();
                assert!(!unset && n.block != SILICON && n.block != KILN, "{t:?} beside {n:?}");
            }
        }
    }

    #[test]
    fn each_raw_item_arrives_once_and_stays_off_the_alloy_line() {
        for (rate, glass, most) in [(4.5, 0., 154), (5., 0., 198), (3.75, 1.5, 154), (2.5, 2., 154)] {
            let lay = alloy_module(&request(rate, glass)).unwrap();
            assert!(lay.width * lay.height <= most, "{rate}: {}x{}", lay.width, lay.height);
            assert!(lay.ports.items.len() == 5 && lay.ports.items.values().all(|ps| ps.len() == 1));
            no_stray_handoff(&lay);
        }
        let sand = &alloy_module(&request(5.4, 0.)).unwrap().ports.items["sand"];
        assert!(sand.len() == 2 && sand[0].rate == 30.);
        assert!(alloy_module(&request(5.6, 0.)).is_none());
        assert!(alloy_module(&request(4.8, 0.48)).is_none());
    }
}
