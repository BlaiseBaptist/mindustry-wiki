//! Dense Serpulo spore strips. Cultivator wings grow inwards to a spine of presses.
//!
//! Machine rows alternate with one-tile lines. Even lines carry water, odd lines carry pods,
//! so every line serves the rows on both of its sides. A pod line ends at a gate between two
//! presses, and a press hands its oil to a touching compressor or to a conduit down the spine.
use super::ctx::{Ctx, Feed, Out, T};
use crate::consts::{BUS_MAX_PHASE, L, PHASE, PIPE_MAX, R, SCHEM_MAX, U};
use crate::types::{Fed, Lay, LayoutArgs, Stage};

const D: i32 = 3;

/// One spine with a wing on either side.
#[derive(Clone, Copy, Debug)]
struct Spine {
    rows: i32,
    /// Titanium supplied at the bottom and at the top.
    feeds: [f64; 2],
    /// Titanium lines served from the bottom.
    split: i32,
}

#[derive(Clone, Debug)]
pub(super) struct Strip {
    /// Cultivator pairs in each half row.
    wing: i32,
    compress: bool,
    spines: Vec<Spine>,
}

fn is(s: &Stage, block: &str, inputs: &[(&str, f64)], liquids: &[(&str, f64)], out: (&str, f64)) -> bool {
    let same = |rates: &crate::types::Rates, want: &[(&str, f64)]| {
        rates.len() == want.len()
            && want
                .iter()
                .all(|(k, v)| rates.get(*k).is_some_and(|r| (r - v).abs() < 1e-6))
    };
    let made = if s.item_outputs.is_empty() {
        &s.liquid_outputs
    } else {
        &s.item_outputs
    };
    s.block == block
        && s.size == 2
        && s.power
        && s.lane.is_none()
        && s.item_outputs.len() + s.liquid_outputs.len() == 1
        && same(&s.inputs, inputs)
        && same(&s.liquid_inputs, liquids)
        && same(made, &[out])
}

/// The smallest strip for this copy, if its recipes are the standard spore chain.
pub(crate) fn spore_strip(fed: &Fed) -> Option<Lay> {
    let compress = match fed.stages.as_slice() {
        [_, _] => false,
        [_, _, _] => true,
        _ => return None,
    };
    let product = if compress { "plastanium" } else { "oil" };
    if fed.why.is_some()
        || fed.products.len() != 1
        || fed.liquids.len() != 1
        || !fed.liquids.contains_key("water")
        || fed.raw.len() != compress as usize
        || !is(&fed.stages[0], "cultivator", &[], &[("water", 18.)], ("spore-pod", 0.6))
        || !is(&fed.stages[1], "spore-press", &[("spore-pod", 3.)], &[], ("oil", 18.))
        || compress
            && !is(
                &fed.stages[2],
                "plastanium-compressor",
                &[("titanium", 2.)],
                &[("oil", 15.)],
                ("plastanium", 1.),
            )
    {
        return None;
    }
    let rate = fed.products.get(product)?.rate;
    let mut best: Option<Lay> = None;
    for wing in 2..=5 {
        let Some(strip) = plan_strip(rate, wing, compress) else {
            continue;
        };
        let (w, h) = strip.size();
        if w > SCHEM_MAX || h > SCHEM_MAX || best.as_ref().is_some_and(|b| w * h >= b.width * b.height) {
            continue;
        }
        let mut order = fed.stages.clone();
        let rows: i32 = strip.spines.iter().map(|s| s.rows).sum();
        order[0].count = f64::from(2 * wing * rows);
        order[1].count = f64::from(2 * rows);
        if compress {
            order[2].count = f64::from(2 * rows);
        }
        let mut args = LayoutArgs::from_fed(fed);
        args.split_raw = true;
        args.flush_phase = compress;
        let lay = super::layout_inner(&order, &args, Some(super::Row::Strip(strip)))
            .ok()
            .flatten();
        if let Some(lay) = lay.filter(|l| l.width <= SCHEM_MAX && l.height <= SCHEM_MAX) {
            if best
                .as_ref()
                .is_none_or(|b| lay.width * lay.height < b.width * b.height)
            {
                best = Some(lay);
            }
        }
    }
    best
}

fn plan_strip(rate: f64, wing: i32, compress: bool) -> Option<Strip> {
    // Pods from `wing` cultivators reach each press.
    let pods = f64::from(wing) * 0.6;
    if !compress {
        let each = 18. * (pods / 3.).min(1.);
        let rows = (rate / each / 2. - 1e-9).ceil() as i32;
        return (rate <= PIPE_MAX && rows <= 21).then(|| Strip {
            wing,
            compress,
            spines: vec![Spine {
                rows,
                feeds: [0.; 2],
                split: rows,
            }],
        });
    }
    let each = (pods * 6. / 15.).min(1.);
    let mut left = 2. * rate;
    let mut feeds = Vec::new();
    while left > 1e-9 {
        feeds.push(left.min(BUS_MAX_PHASE));
        left -= feeds.last().unwrap();
    }
    if feeds.len() > 4 {
        return None;
    }
    // A feed that visits m + 1 lines from an edge reaches 2m + 1 compressors.
    let visits = |feed: f64| ((feed / 2. / each - 1. - 1e-9) / 2.).ceil().max(0.) as i32;
    let spines = feeds
        .chunks(2)
        .map(|f| match f {
            [a] => {
                let rows = (a / 4. / each - 1e-9).ceil() as i32;
                Spine {
                    rows,
                    feeds: [*a, 0.],
                    split: rows,
                }
            }
            [a, b] => Spine {
                rows: visits(*a) + visits(*b) + 1,
                feeds: [*a, *b],
                split: visits(*a),
            },
            _ => unreachable!(),
        })
        .collect();
    Some(Strip { wing, compress, spines })
}

/// A column that can be mirrored: `k` counts tiles from its outer edge.
#[derive(Clone, Copy)]
struct Half {
    x: i32,
    flip: bool,
}

impl Half {
    fn at(self, k: i32, size: i32) -> i32 {
        if self.flip {
            self.x - k - size + 1
        } else {
            self.x + k
        }
    }
    fn dir(self, d: i32) -> i32 {
        if self.flip && d % 2 == 0 {
            2 - d
        } else {
            d
        }
    }
}

impl Strip {
    fn width(&self) -> i32 {
        4 * self.wing + if self.compress { 12 } else { 7 }
    }

    fn size(&self) -> (i32, i32) {
        let h = |s: &Spine| 3 * s.rows + 1 + if self.compress { 1 + (s.feeds[1] > 0.) as i32 } else { 0 };
        (
            self.width() * self.spines.len() as i32,
            self.spines.iter().map(h).max().unwrap(),
        )
    }

    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let mut outs = Vec::new();
        for (i, s) in self.spines.iter().enumerate() {
            outs.push(self.spine(c, i as i32 * self.width(), *s)?);
        }
        let product = c.a.fed.products.keys().next().unwrap().clone();
        c.outs.insert(
            product,
            Out {
                t: outs[0],
                mark: None,
                side: None,
            },
        );
        c.dedicated_outs = outs;
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }

    fn spine(&self, c: &mut Ctx, x0: i32, s: Spine) -> Result<T, String> {
        let y0 = self.compress as i32;
        let line = |j: i32| y0 + 3 * j;
        let halves = [
            Half { x: x0, flip: false },
            Half {
                x: x0 + self.width() - 1,
                flip: true,
            },
        ];
        for h in halves {
            self.wing(c, h, s, y0)?;
        }
        if !self.compress {
            let x = x0 + self.width() / 2;
            let mut out = 0;
            for y in (0..=3 * s.rows).rev() {
                out = c.put1(c.pipe, x, y, D)?;
            }
            c.tag(out, c.a.fed.products["oil"].rate);
            c.reserve(out, 1);
            return Ok(out);
        }
        // The titanium trunk zigzags between two columns. Each arrival is a bridge end, which
        // spills into the next bridge on one side and into a splitter on the other. Sorters set
        // to plastanium split titanium between both compressors but take nothing back from them.
        let trunk = 2 * self.wing + 5;
        for (feed, from, to, step, edge, rot) in [
            (s.feeds[0], 0, s.split, 1, 0, U),
            (s.feeds[1], s.rows, s.split + 1, -1, line(s.rows) + 1, D),
        ] {
            if feed == 0. {
                continue;
            }
            let side = |j: i32| halves[(j % 2) as usize];
            let mut prev = c.put1(PHASE, side(from).at(trunk, 1), edge, rot)?;
            c.reserve(prev, -1);
            c.append_item("titanium", prev, feed);
            c.tag(prev, feed);
            let mut j = from;
            loop {
                let end = c.put1(PHASE, side(j).at(trunk, 1), line(j), rot)?;
                c.tag(end, feed);
                c.link_b(prev, end)?;
                c.sorter(side(j).at(trunk - 1, 1), line(j), 0, "plastanium")?;
                if j == to {
                    break;
                }
                prev = c.put1(PHASE, side(j + 1).at(trunk, 1), line(j), rot)?;
                c.tag(prev, feed);
                j += step;
            }
        }
        // Each compressor touches one titanium line and one pickup line.
        let total = (s.feeds[0] + s.feeds[1]) / 2.;
        let mut ends = Vec::new();
        for (i, h) in halves.iter().enumerate() {
            let x = h.at(trunk - 2, 1);
            let mut chain = Vec::new();
            for j in (0..=s.rows).rev().filter(|j| j % 2 != i as i32) {
                chain.push(c.put1(PHASE, x, line(j), D)?);
                // A bridge refuses items from the side it links to, so the compressor
                // below reaches it through this stub.
                c.put1("conveyor", h.at(trunk - 1, 1), line(j), h.dir(L))?;
            }
            let end = c.put1(PHASE, x, 0, D)?;
            chain.push(end);
            c.chain(&chain)?;
            for t in chain {
                c.tag(t, total);
            }
            ends.push(end);
        }
        c.link_b(ends[1], ends[0])?;
        c.reserve(ends[0], 1);
        Ok(ends[0])
    }

    /// Water manifold, cultivators, pod lines, presses and compressors on one side.
    fn wing(&self, c: &mut Ctx, h: Half, s: Spine, y0: i32) -> Result<(), String> {
        let w = self.wing;
        for i in 0..s.rows {
            let y = y0 + 3 * i + 1;
            for k in 0..w {
                c.wet_machine(0, h.at(2 * k + 1, 2), y)?;
            }
            c.wet_machine(1, h.at(2 * w + 1, 2), y)?;
            if self.compress {
                c.wet_machine(2, h.at(2 * w + 3, 2), y)?;
            }
        }
        for j in 0..=s.rows {
            let y = y0 + 3 * j;
            for k in 0..2 * w {
                if j % 2 == 1 {
                    c.put1("titanium-conveyor", h.at(k + 1, 1), y, h.dir(R))?;
                } else if k < 2 * w - 1 {
                    if w == 5 && k == 3 {
                        let a = c.put1("bridge-conduit", h.at(k + 1, 1), y, h.dir(R))?;
                        let b = c.put1("bridge-conduit", h.at(k + 3, 1), y, h.dir(R))?;
                        c.link_b(a, b)?;
                    } else if w == 5 && (k == 4 || k == 5) {
                        continue;
                    } else {
                        c.put1(if k % 2 == 0 { c.router } else { c.pipe }, h.at(k + 1, 1), y, h.dir(R))?;
                    }
                }
            }
            if j % 2 == 1 {
                c.put1("underflow-gate", h.at(2 * w + 1, 1), y, 0)?;
            }
        }
        let rows = f64::from(2 * self.spines.iter().map(|s| s.rows).sum::<i32>());
        // One manifold up the outer edge, fed at both ends once a single inlet is too small.
        let flow = 18. * f64::from(w * s.rows);
        let last = s.rows / 2 * 2;
        let top = y0 + 3 * s.rows + (s.feeds[1] > 0.) as i32;
        let mut runs = vec![(0, last, U, 0)];
        if flow > PIPE_MAX {
            let mid = s.rows / 4 * 2;
            runs = vec![(0, mid, U, 0), (last, mid + 2, D, top)];
        }
        for (from, to, rot, edge) in runs {
            let step = if rot == U { 1 } else { -1 };
            let (a, b) = (y0 + 3 * from, y0 + 3 * to);
            let mut y = edge;
            let mut first = None;
            loop {
                let water = (y - y0).rem_euclid(6) == 0 && (y - a) * step >= 0;
                let t = c.put1(if water { c.router } else { c.pipe }, h.at(0, 1), y, rot)?;
                first.get_or_insert(t);
                if y == b {
                    break;
                }
                y += step;
            }
            // Rows of cultivators beside the lines this run feeds.
            let served: i32 = (0..=s.rows)
                .filter(|j| j % 2 == 0 && (j - from) * step >= 0 && (to - j) * step >= 0)
                .map(|j| (j > 0) as i32 + (j < s.rows) as i32)
                .sum();
            let t = first.unwrap();
            c.reserve(t, -1);
            c.liquid_ports.entry("water".into()).or_default().push(Feed {
                t,
                rate: c.a.fed.liquids["water"] * f64::from(served) / rows,
            });
        }
        Ok(())
    }
}
