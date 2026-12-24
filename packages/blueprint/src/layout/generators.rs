//! Single-fuel Serpulo power plants. Keep the normal bus as a competing layout.
use super::ctx::{lo, Ctx, Feed};
use super::layout_inner;
use crate::consts::{BUS_MAX, L, PIPE_MAX, R, SCHEM_MAX, U};
use crate::types::{Fed, Lay, LayoutArgs, Stage};

#[derive(Clone, Copy)]
pub(super) struct Bank {
    generator: usize,
    pump: Option<usize>,
    gap: i32,
    paired: bool,
}

pub(crate) fn generator_bank(fed: &Fed) -> Option<Lay> {
    if !fed.unit_fits || fed.why.is_some() || !fed.products.is_empty() || !fed.tail.is_empty() || fed.raw.len() != 1 {
        return None;
    }
    let generator = fed.stages.iter().position(|s| s.generation.is_some())?;
    let g = &fed.stages[generator];
    let (fuel, &rate) = fed.raw.first()?;
    if g.inputs.len() != 1
        || !(rate > 0. && rate <= BUS_MAX)
        || (g.inputs.get(fuel)? * g.count - rate).abs() > 1e-9
        || !(1.0..=SCHEM_MAX as f64).contains(&g.count)
        || g.count.fract() != 0.0
        || !g.item_outputs.is_empty()
        || !g.liquid_outputs.is_empty()
        || g.lane.is_some()
    {
        return None;
    }
    let pump = match (g.block.as_str(), g.size, fed.stages.len()) {
        ("combustion-generator", 1, 1) if g.liquid_inputs.is_empty() && fed.liquids.is_empty() => None,
        // Up to five 4x3 direct modules beat a cooled bank on deployed area.
        ("differential-generator", 3, 1) if g.count < 6. => return None,
        ("steam-generator", 2, 1) | ("differential-generator", 3, 1)
            if g.liquid_inputs.len() == 1 && fed.liquids.len() == 1 =>
        {
            let (liquid, &flow) = fed.liquids.first()?;
            if !(flow > 0. && flow <= PIPE_MAX) || (g.liquid_inputs.get(liquid)? * g.count - flow).abs() > 1e-9 {
                return None;
            }
            None
        }
        ("steam-generator", 2, 2) if fed.liquids.is_empty() && g.liquid_inputs.len() == 1 => {
            // One independent extractor per generator, never round up a shared pump bank.
            let p = &fed.stages[1 - generator];
            if p.block != "water-extractor"
                || p.size != 2
                || p.count != g.count
                || !p.inputs.is_empty()
                || !p.liquid_inputs.is_empty()
                || !p.item_outputs.is_empty()
                || p.liquid_outputs.len() != 1
                || p.liquid_outputs.get("water")? < g.liquid_inputs.get("water")?
            {
                return None;
            }
            Some(1 - generator)
        }
        _ => return None,
    };
    let args = LayoutArgs::from_fed(fed);
    // Try a contiguous strip and a strip with slots for power-node relays.
    [SCHEM_MAX, 2]
        .into_iter()
        .filter(|&gap| g.size != 1 || gap == 2)
        .flat_map(|gap| {
            [true, false].into_iter().map(move |paired| Bank {
                generator,
                pump,
                gap,
                paired,
            })
        })
        .filter(|b| !b.paired || g.count > 1.0)
        .filter(|b| b.paired || g.size > 1 || g.count == 1.0)
        .filter_map(|b| {
            layout_inner(&fed.stages, &args, Some(super::Row::Generators(b)))
                .ok()
                .flatten()
        })
        .filter(|l| l.width <= SCHEM_MAX && l.height <= SCHEM_MAX)
        .min_by_key(|l| l.width * l.height)
}

fn machine(c: &mut Ctx, s: &Stage, left: i32, bottom: i32) -> Result<(), String> {
    let (x, y) = (left + lo(s.size), bottom + lo(s.size));
    let t = c.put(&s.block, x, y, 0, None, s.size)?;
    let b = c.body(x, y, s.size, t, None, None, 0);
    c.consumers.push(b);
    Ok(())
}

impl Bank {
    pub(super) fn place(self, c: &mut Ctx) -> Result<Lay, String> {
        let fed = &c.a.fed;
        let g = &fed.stages[self.generator];
        let (fuel, &rate) = fed.raw.first().unwrap();
        let n = g.count as i32;
        let size = g.size;
        let paired = self.paired;
        let columns = if paired { (n + 1) / 2 } else { n };
        // At most two consecutive instant gates; titanium belts reset the chain.
        let gap = self.gap;
        let mut taps = Vec::new();
        let mut starts = Vec::new();
        for i in 0..columns {
            let left = i * size + i / gap;
            starts.push(left);
            // Stop at the near edge of the last machine to leave a node slot.
            taps.push(if i > 0 && i == columns - 1 {
                left
            } else {
                left + size - 1
            });
            for side in [1, -1] {
                if side < 0 && (!paired || i + columns >= n) {
                    break;
                }
                let bottom = if side > 0 { 1 } else { -size };
                machine(c, g, left, bottom)?;
                if let Some(p) = self.pump {
                    machine(c, &fed.stages[p], left, bottom + side * size)?;
                }
            }
        }
        let end = *taps.last().unwrap();
        let start = if size == 1 { -1 } else { 0 };
        for x in start..=end {
            let take = taps.contains(&x);
            let t = c.put1(if take { "underflow-gate" } else { "titanium-conveyor" }, x, 0, R)?;
            if x == start {
                c.append_item(fuel, t, rate);
                c.reserved.insert((x - 1, 0));
            }
        }
        if let Some((liquid, &flow)) = fed.liquids.first() {
            // Feed from the opposite end. Split the coolant around both banks
            // without crossing the fuel lane or requiring a second inlet.
            let x = (columns - 1) / gap + columns * size;
            let y = size + 1;
            let inlet = if paired {
                for (sign, dir) in [(1, U), (-1, 3)] {
                    for j in 1..y {
                        c.put1(c.pipe, x, j * sign, dir)?;
                    }
                    for i in 0..=x {
                        c.put1(if starts.contains(&i) { c.router } else { c.pipe }, i, sign * y, L)?;
                    }
                }
                c.reserved.insert((x + 1, 0));
                c.put1(c.router, x, 0, L)?
            } else {
                for i in 1..=end {
                    c.put1(if taps.contains(&i) { c.router } else { c.pipe }, i, y, R)?;
                }
                c.reserved.insert((-1, y));
                c.put1(c.pipe, 0, y, R)?
            };
            c.liquid_ports
                .insert(liquid.clone(), vec![Feed { t: inlet, rate: flow }]);
        }
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }
}
