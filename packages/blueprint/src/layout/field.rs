//! Brick fields for one 2x2 crafter with one item input.
//!
//! Columns are two tiles wide and leave a one-tile line between machines. Odd columns sit one
//! tile higher, so each line cell also touches a machine in the next column:
//!
//! ```text
//!   u u B B      u  unloader: evens out the input between the three machines it touches
//!   A A B B      =  bridge: takes the product of the machine above it and of the A column
//!   A A = *      *  spare cell, usually a power node
//!   u u B B
//!   A A B B
//!   A A = *
//!   E . = S      S, E  bridges that carry the input along the bottom edge
//! ```
//!
//! Unloaders move only the configured item, so nothing can clog the machines.
use super::ctx::{Ctx, Feed, Out, T};
use crate::consts::{BUS_MAX, BUS_MAX_PHASE, L, PHASE, SCHEM_MAX, U};
use crate::types::{Fed, Lay, LayoutArgs};

const D: i32 = 3;
/// Items per second through the first pair of unloaders of a column pair.
const LINE_MAX: f64 = 21.5;
/// Phase conveyors that also pick up along the way stall near 25 items/s.
const PICKUP_MAX: f64 = 22.;

/// Column pairs fed by one inlet.
#[derive(Clone, Copy, Debug)]
struct Run {
    pairs: i32,
    feed: f64,
    /// Machines to place.
    machines: i32,
}

#[derive(Clone, Debug)]
pub(super) struct Field {
    levels: i32,
    /// Leave the top machine out of every raised column.
    short: bool,
    /// Runs along the south edge, then along the north edge.
    edges: Vec<Vec<Run>>,
    /// A liquid column on both sides of every pair.
    wet: bool,
}

pub(crate) fn item_field(fed: &Fed) -> Option<Lay> {
    let [s] = fed.stages.as_slice() else { return None };
    let (input, &need) = s.inputs.first()?;
    let (product, &made) = s.item_outputs.first()?;
    let wet = !s.liquid_inputs.is_empty();
    if fed.why.is_some()
        || s.size != 2
        || s.lane.is_some()
        || s.unit
        || s.random
        || s.needs_erekir
        || !s.power && wet
        || s.guard == Some(true)
        || s.return_items == Some(true)
        || s.cyclic.as_ref().is_some_and(|v| !v.is_empty())
        || s.inputs.len() != 1
        || s.item_outputs.len() != 1
        || !s.liquid_outputs.is_empty()
        || input == product
        || fed.products.len() != 1
        || fed.raw.len() != 1
        || fed.liquids.len() != wet as usize
        || s.liquid_inputs.len() != wet as usize
        || !fed.tail.is_empty()
    {
        return None;
    }
    let rate = fed.products.get(product)?.rate;
    if (rate * need / made - fed.raw.get(input)?).abs() > 1e-6 {
        return None;
    }
    let mut feeds = Vec::new();
    let mut left = fed.raw[input];
    while left > 1e-9 {
        feeds.push(left.min(BUS_MAX_PHASE));
        left -= feeds.last().unwrap();
    }
    if feeds.len() > 16 {
        return None;
    }
    let mut plans = Vec::new();
    for levels in 1..=21 {
        for short in [false, true] {
            let pair = 2 * levels - short as i32;
            if f64::from(pair - 1) * need > LINE_MAX || levels == 1 && short {
                continue;
            }
            let runs: Vec<Run> = feeds
                .iter()
                .map(|&feed| {
                    let machines = (feed / need - 1e-9).ceil() as i32;
                    Run {
                        pairs: (machines + pair - 1) / pair,
                        feed,
                        machines,
                    }
                })
                .collect();
            for edges in [vec![runs.clone()], split(&runs)] {
                if edges.len() > 1 && (wet || edges[1].is_empty()) {
                    continue;
                }
                let f = Field {
                    levels,
                    short,
                    edges,
                    wet,
                };
                let (w, h) = f.size();
                if w <= SCHEM_MAX && h <= SCHEM_MAX {
                    plans.push((w * h, f));
                }
            }
        }
    }
    plans.sort_by_key(|p| p.0);
    let mut best: Option<Lay> = None;
    for (size, f) in plans.into_iter().take(6) {
        if best.as_ref().is_some_and(|b| b.width * b.height <= size) {
            break;
        }
        let mut order = fed.stages.clone();
        order[0].count = f.edges.iter().flatten().map(|r| f64::from(r.machines)).sum();
        let mut args = LayoutArgs::from_fed(fed);
        args.split_raw = true;
        args.flush_phase = feeds[0] > BUS_MAX || rate > BUS_MAX;
        let lay = super::layout_inner(&order, &args, Some(super::Row::Field(f)))
            .ok()
            .flatten();
        if let Some(lay) = lay {
            if best.as_ref().is_none_or(|b| lay.width * lay.height < b.width * b.height) {
                best = Some(lay);
            }
        }
    }
    best
}

/// Divide the runs between two facing edges as evenly as possible.
fn split(runs: &[Run]) -> Vec<Vec<Run>> {
    let mut edges = vec![Vec::new(), Vec::new()];
    let mut width = [0, 0];
    for r in runs {
        let e = (width[1] < width[0]) as usize;
        edges[e].push(*r);
        width[e] += r.pairs;
    }
    edges
}

/// Maps a run's own coordinates, mirrored for the north edge or sideways.
#[derive(Clone, Copy)]
struct Face {
    top: Option<i32>,
    side: Option<i32>,
}

impl Face {
    fn x(self, x: i32, size: i32) -> i32 {
        self.side.map_or(x, |s| s - x - size + 1)
    }
    fn y(self, y: i32, size: i32) -> i32 {
        self.top.map_or(y, |t| t - y - size + 1)
    }
    fn dir(self, d: i32) -> i32 {
        if self.top.is_some() && d % 2 == 1 {
            4 - d
        } else if self.side.is_some() && d % 2 == 0 {
            2 - d
        } else {
            d
        }
    }
}

impl Field {
    fn pitch(&self) -> i32 {
        4 + self.wet as i32
    }

    fn rows(&self) -> i32 {
        3 * self.levels + !self.short as i32
    }

    fn size(&self) -> (i32, i32) {
        let pairs = |e: &Vec<Run>| e.iter().map(|r| r.pairs).sum::<i32>();
        (
            self.edges.iter().map(pairs).max().unwrap() * self.pitch() + self.wet as i32,
            self.rows() * self.edges.len() as i32,
        )
    }

    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let s = c.a.fed.stages[0].clone();
        let input = s.inputs.keys().next().unwrap().clone();
        let product = s.item_outputs.keys().next().unwrap().clone();
        let total = c.a.fed.raw[&input];
        let rate = c.a.fed.products[&product].rate;
        for (i, runs) in self.edges.iter().enumerate() {
            let mut x = self.wet as i32;
            // Join the product of neighbouring runs until an outlet is full.
            let mut group: Vec<(Vec<(Face, i32)>, f64)> = Vec::new();
            for (k, r) in runs.iter().enumerate() {
                // Dry runs face each other in turn. Unmirrored neighbours would share input
                // through an unloader and miss their exact outlet rates.
                let f = Face {
                    top: (i == 1).then(|| 2 * self.rows() - 1),
                    side: (!self.wet && k % 2 == 1).then(|| 2 * x + r.pairs * self.pitch() - 1),
                };
                let made = rate * r.feed / total;
                let mut pairs = Vec::new();
                let mut left = r.machines;
                for k in 0..r.pairs {
                    pairs.push((f, x + k * self.pitch()));
                    self.pair(c, f, x + k * self.pitch(), &input, &mut left)?;
                }
                self.feed(c, &pairs, &input, r.feed)?;
                x += r.pairs * self.pitch();
                match group.last_mut() {
                    Some(g) if g.1 + made <= PICKUP_MAX => {
                        g.0.extend(pairs);
                        g.1 += made;
                    }
                    _ => group.push((pairs, made)),
                }
            }
            for (pairs, made) in group {
                let t = self.collect(c, &pairs, made)?;
                c.reserve(t, 1);
                c.dedicated_outs.push(t);
            }
        }
        if self.wet {
            self.liquid(c)?;
        }
        c.outs.insert(
            product,
            Out {
                t: c.dedicated_outs[0],
                mark: None,
                side: None,
            },
        );
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }

    /// Machines and unloaders of one pair of columns. Surplus machines are left out from the top.
    fn pair(&self, c: &mut Ctx, f: Face, x: i32, input: &str, left: &mut i32) -> Result<(), String> {
        let mut top = [0, 0];
        for j in 0..self.levels {
            for (k, dx) in [(0, 0), (1, 2)] {
                if *left > 0 && !(k == 1 && self.short && j == self.levels - 1) {
                    self.machine(c, f.x(x + dx, 2), f.y(3 * j + 1 + k, 2))?;
                    top[k as usize] = j + 1;
                    *left -= 1;
                }
            }
        }
        for j in 1..=self.levels {
            // Every line joins two A machines; the right cell also reaches a B machine.
            for (dx, used) in [(0, j < top[0]), (1, j < top[0] || j == top[1])] {
                if used {
                    let t = c.sorter(f.x(x + dx, 1), f.y(3 * j, 1), 0, input)?;
                    c.ts[t].block = "unloader".into();
                }
            }
        }
        Ok(())
    }

    fn machine(&self, c: &mut Ctx, x: i32, y: i32) -> Result<(), String> {
        let s = c.stages[0].clone();
        let t = c.put(&s.block, x, y, 0, None, 2)?;
        let power = s.power;
        let b = c.body(x, y, 2, t, Some(s), Some(0), 0);
        c.crafters.push(b);
        if power {
            c.consumers.push(b);
        }
        Ok(())
    }

    /// Bridges run right to left. Each arrival fills the machine above it and the next bridge.
    fn feed(&self, c: &mut Ctx, pairs: &[(Face, i32)], input: &str, rate: f64) -> Result<(), String> {
        let f = pairs[0].0;
        let y = f.y(0, 1);
        if let ([(_, x)], true) = (pairs, rate <= BUS_MAX) {
            let t = c.put1("titanium-conveyor", f.x(*x, 1), y, f.dir(U))?;
            c.reserve(t, -1);
            c.append_item(input, t, rate);
            return Ok(());
        }
        let block = if rate > BUS_MAX { PHASE } else { c.bridge };
        for (i, &(_, x)) in pairs.iter().rev().enumerate() {
            let s = c.put1(block, f.x(x + self.pitch() - 1, 1), y, f.dir(if i == 0 { U } else { L }))?;
            if i == 0 {
                c.reserve(s, -1);
                c.append_item(input, s, rate);
            }
            // The last arrival must not touch the next run's inlet and spill into it.
            let e = c.put1(block, f.x(x + (i == pairs.len() - 1) as i32, 1), y, f.dir(L))?;
            c.tag(s, rate);
            c.tag(e, rate);
            c.link_b(s, e)?;
        }
        Ok(())
    }

    /// Product bridges down every raised column, joined along the edge to one outlet.
    fn collect(&self, c: &mut Ctx, pairs: &[(Face, i32)], rate: f64) -> Result<T, String> {
        let block = if rate > BUS_MAX || pairs.len() > 1 && self.pitch() > 4 {
            PHASE
        } else {
            c.bridge
        };
        let mut next: Option<T> = None;
        for &(f, x) in pairs {
            let mut chain = Vec::new();
            for j in (0..self.levels).rev() {
                // Skip lines that touch no machine.
                if c.is_occ(f.x(x, 1), f.y(3 * j + 1, 1)) || c.is_occ(f.x(x + 2, 1), f.y(3 * j + 2, 1)) {
                    chain.push(c.put1(block, f.x(x + 2, 1), f.y(3 * j + 1, 1), f.dir(D))?);
                }
            }
            let end = c.put1(block, f.x(x + 2, 1), f.y(0, 1), f.dir(D))?;
            chain.push(end);
            for &t in &chain {
                c.tag(t, rate);
            }
            c.chain(&chain)?;
            if let Some(n) = next {
                c.link_b(end, n)?;
            }
            next = Some(end);
        }
        // Every pair hands over to the one on its left, so the first one holds the outlet.
        let (f, x) = pairs[0];
        Ok(c.at_tile(f.x(x + 2, 1), f.y(0, 1)).unwrap())
    }

    /// Conduits down the columns between pairs, one inlet each.
    fn liquid(&self, c: &mut Ctx) -> Result<(), String> {
        let (liquid, &total) = c.a.fed.liquids.first().unwrap();
        let liquid = liquid.clone();
        let pairs: i32 = self.edges[0].iter().map(|r| r.pairs).sum();
        let machine = |c: &Ctx, x: i32, y: i32| c.occ(x, y).is_some_and(|t| c.is_crafter_tile(t));
        let all = c.crafters.len() as f64;
        for i in 0..=pairs {
            let x = i * self.pitch();
            let rows: Vec<i32> = (0..self.levels).map(|j| 3 * j + 2).collect();
            let touch = |c: &Ctx, y: i32| [x - 1, x + 1].into_iter().filter(|&x| machine(c, x, y)).count();
            let served: usize = rows.iter().map(|&y| touch(c, y)).sum();
            if served == 0 {
                continue;
            }
            let low = *rows.iter().find(|&&y| touch(c, y) > 0).unwrap();
            let top = self.rows() - 1;
            let mut first = None;
            for y in (low..=top).rev() {
                let tap = y % 3 == 2 && touch(c, y) > 0;
                let t = c.put1(if tap { c.router } else { c.pipe }, x, y, D)?;
                first.get_or_insert(t);
            }
            let t = first.unwrap();
            c.reserve(t, -1);
            c.liquid_ports.entry(liquid.clone()).or_default().push(Feed {
                t,
                rate: total * served as f64 / all,
            });
        }
        Ok(())
    }
}
