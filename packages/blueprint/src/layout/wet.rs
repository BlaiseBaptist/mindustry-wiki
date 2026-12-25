//! Small Serpulo liquid banks. Keep the regular layout as a competing candidate.
use super::ctx::{lo, Ctx, Feed, Out, T};
use crate::consts::{BUS_MAX, R, U};
use crate::types::{Fed, Lay, LayoutArgs};

#[derive(Clone, Copy)]
pub(super) enum Bank {
    Extractors,
    Mixers,
    CryoBank,
    Presses,
    SporeOil,
}

pub(crate) fn wet_layout(fed: &Fed) -> Option<Lay> {
    if fed.why.is_some()
        || !fed.unit_fits
        || fed.products.len() != 1
        || fed
            .stages
            .iter()
            .any(|s| s.lane.is_some() || s.unit || s.random || s.needs_erekir || !s.power || !s.liquid_dirs.is_empty())
    {
        return None;
    }
    let s = fed.stages.last()?;
    // These rates determine bridge capacity and whether the central feed
    // needs a phase link. Leave nonstandard recipes to the general router.
    let (item, liquid, product, size, input, flow, output) = match s.block.as_str() {
        "cryofluid-mixer" => ("titanium", "water", "cryofluid", 2, 0.5, 12., 12.),
        "multi-press" => ("coal", "water", "graphite", 3, 6., 6., 4.),
        "plastanium-compressor" => ("titanium", "oil", "plastanium", 2, 2., 15., 1.),
        _ => return None,
    };
    if !fed.products.contains_key(product)
        || !fed.raw.contains_key(item)
        || s.size != size
        || s.inputs.len() != 1
        || s.liquid_inputs.len() != 1
        || s.liquid_inputs.get(liquid) != Some(&flow)
        || s.inputs.get(item) != Some(&input)
        || s.item_outputs.len() + s.liquid_outputs.len() != 1
        || s.item_outputs.get(product).or_else(|| s.liquid_outputs.get(product)) != Some(&output)
    {
        return None;
    }
    let external = fed.raw.len() == 1 && fed.liquids.len() == 1 && fed.liquids.contains_key(liquid);
    let bank = match fed.stages.as_slice() {
        [e, _]
            if product == "cryofluid"
                && e.block == "water-extractor"
                && e.size == 2
                && e.liquid_outputs.get("water") == Some(&6.6)
                && e.count == 2.0
                && s.count == 1.0
                && fed.raw.len() == 1
                && fed.liquids.is_empty() =>
        {
            Bank::Extractors
        }
        [_] if external
            && product == "cryofluid"
            && (4.0..=33.0).contains(&s.count)
            && (s.count as i32 % 4 == 1 || ((s.count as i32 + 1) / 2) % 2 == 0)
            && (s.count as i32 != 8 || (fed.products[product].rate - 96.0).abs() < 1e-6)
            && f64::from((s.count as i32 + 1) / 2) * s.inputs[item] <= BUS_MAX
            && s.liquid_inputs[liquid] * s.count <= crate::consts::PIPE_MAX =>
        {
            Bank::CryoBank
        }
        [_] if external
            && product == "cryofluid"
            && (2.0..=20.0).contains(&s.count)
            && s.inputs[item] * s.count <= BUS_MAX =>
        {
            Bank::Mixers
        }
        [_] if external && product != "cryofluid" && s.count == 2.0 => Bank::Presses,
        [.., p, _]
            if product == "plastanium"
                && s.count == 1.0
                && p.block == "spore-press"
                && p.liquid_outputs.get("oil") == Some(&18.)
                && p.inputs.get("spore-pod") == Some(&3.)
                && p.count == 1.0
                && p.size == 2 =>
        {
            match fed.stages.as_slice() {
                [_, _] if fed.raw.len() == 2 && fed.raw.contains_key("spore-pod") && fed.liquids.is_empty() => {
                    Bank::SporeOil
                }
                [c, _, _]
                    if c.block == "cultivator"
                        && c.liquid_inputs.get("water") == Some(&18.)
                        && c.item_outputs.get("spore-pod") == Some(&0.6)
                        && c.size == 2
                        && (1.0..=5.0).contains(&c.count)
                        && fed.raw.len() == 1
                        && fed.liquids.len() == 1
                        && fed.liquids.contains_key("water") =>
                {
                    Bank::SporeOil
                }
                _ => return None,
            }
        }
        _ => return None,
    };
    let mut args = LayoutArgs::from_fed(fed);
    args.phase = s.inputs[item] * s.count > BUS_MAX;
    super::layout_inner(&fed.stages, &args, Some(super::Row::Wet(bank)))
        .ok()
        .flatten()
}

impl Ctx<'_> {
    pub(super) fn wet_machine(&mut self, i: usize, x: i32, y: i32) -> Result<(), String> {
        let s = self.stages[i].clone();
        let (x, y) = (x + lo(s.size), y + lo(s.size));
        let t = self.put(&s.block, x, y, 0, None, s.size)?;
        let b = self.body(x, y, s.size, t, Some(s), Some(i), 0);
        self.crafters.push(b);
        self.consumers.push(b);
        Ok(())
    }

    fn wet_inlet(&mut self, t: T) {
        let (liquid, &rate) = self.a.fed.liquids.first().unwrap();
        self.liquid_ports.insert(liquid.clone(), vec![Feed { t, rate }]);
        self.reserve(t, -1);
    }

    fn top_belt(&mut self, item: &str, x: i32, y: i32) -> Result<(), String> {
        let t = self.put1("conveyor", x, y, 3)?;
        self.reserve(t, -1);
        self.append_item(item, t, self.a.fed.raw[item]);
        Ok(())
    }

    pub(super) fn wet_row(&mut self, bank: Bank) -> Result<(), String> {
        let t = match bank {
            Bank::Extractors => {
                // Both extractors dump straight into the mixer.
                self.wet_machine(0, 0, 0)?;
                self.wet_machine(1, 2, 0)?;
                self.wet_machine(0, 4, 0)?;
                self.top_belt("titanium", 2, 2)?;
                self.put1(self.pipe, 3, 2, U)?
            }
            Bank::Mixers => self.mixers()?,
            Bank::CryoBank => self.cryo_bank()?,
            Bank::Presses => self.presses()?,
            Bank::SporeOil => self.spore_oil()?,
        };
        self.reserve(t, 1);
        let product = self.a.fed.products.keys().next().unwrap();
        self.outs.insert(
            product.clone(),
            Out {
                t,
                mark: None,
                side: None,
            },
        );
        Ok(())
    }

    // Keep the presses touching for oil transfer. When making pods, the
    // collector runs above the cultivators and drops directly into the press.
    fn spore_oil(&mut self) -> Result<T, String> {
        let press = self.stages.len() - 2;
        let (x, y) = if press == 0 {
            self.top_belt("spore-pod", 0, 2)?;
            (0, 0)
        } else {
            let width = 2 * self.stages[0].count as i32;
            let mut pickups = Vec::new();
            for x in (0..width).step_by(2) {
                self.wet_machine(0, x, 1)?;
                let t = self.put1(self.pipe, x, 0, R)?;
                if x == 0 {
                    self.wet_inlet(t);
                }
                self.put1(self.router, x + 1, 0, R)?;
                pickups.push(self.put1(self.bridge, x, 3, R)?);
            }
            pickups.push(self.put1(self.bridge, width, 3, 3)?);
            self.chain(&pickups)?;
            (width, 1)
        };
        self.wet_machine(press, x, y)?;
        self.wet_machine(press + 1, x + 2, y)?;
        self.top_belt("titanium", x + 2, y + 2)?;
        self.put1("conveyor", x + 3, y + 2, U)
    }

    // The two machines share a liquid router and a side-feeding gate.
    fn presses(&mut self) -> Result<T, String> {
        let sz = self.stages[0].size;
        let (item, &rate) = self.a.fed.raw.first().unwrap();
        self.wet_machine(0, 0, 0)?;
        self.wet_machine(0, sz + 1, 0)?;
        let tap = self.put1(self.router, sz, 0, U)?;
        self.wet_inlet(tap);
        self.put1("underflow-gate", sz, 1, R)?;
        let t = if self.phase {
            let a = self.put1(self.bus_block, sz, sz, 3)?;
            let b = self.put1(self.bus_block, sz, sz - 1, 3)?;
            self.link_b(a, b)?;
            self.tag(b, rate);
            self.tag(a, rate)
        } else {
            self.put1("titanium-conveyor", sz, sz, 3)?
        };
        self.reserve(t, -1);
        self.append_item(item, t, rate);
        // A receiving bridge alone cannot collect from the second machine:
        // give each press a linked pickup before the terminal bridge.
        let a = self.put1(self.bridge, sz - 1, sz, R)?;
        let b = self.put1(self.bridge, sz + 1, sz, R)?;
        let end = self.put1(self.bridge, 2 * sz, sz, R)?;
        self.chain(&[a, b, end])?;
        Ok(end)
    }

    // A six-column pair: titanium bridges over a shared water riser.
    // The top row carries only cryofluid, including from an odd last mixer.
    fn mixers(&mut self) -> Result<T, String> {
        let n = self.stages[0].count as i32;
        let mut end = 0;
        for i in 0..(n + 1) / 2 {
            let x = i * 6;
            self.wet_machine(0, x + 1, 2)?;
            let t = self.put1("titanium-conveyor", x, 1, R)?;
            if x == 0 {
                self.reserve(t, -1);
                self.append_item("titanium", t, self.a.fed.raw["titanium"]);
            }
            self.put1("underflow-gate", x + 1, 1, R)?;
            end = x + 3;
            if 2 * i + 1 < n {
                self.wet_machine(0, x + 4, 2)?;
                let a = self.put1(self.bridge, x + 2, 1, R)?;
                let b = self.put1(self.bridge, x + 4, 1, R)?;
                self.link_b(a, b)?;
                self.put1("underflow-gate", x + 5, 1, R)?;
                end = x + 5;
            }
            for j in 0..if 2 * i + 2 < n { 6 } else { 4 } {
                let t = self.put1(if j == 3 { self.router } else { self.pipe }, x + j, 0, R)?;
                if x + j == 0 {
                    self.wet_inlet(t);
                }
            }
            self.put1(self.pipe, x + 3, 1, U)?;
            self.put1(self.router, x + 3, 2, U)?;
        }
        for x in 1..end {
            self.put1(self.pipe, x, 4, R)?;
        }
        self.put1(self.pipe, end, 4, R)
    }

    /// Two-row 5-wide-pitch cryofluid mixer bank.
    fn cryo_bank(&mut self) -> Result<T, String> {
        let n = self.stages[0].count as i32;
        let top = (n + 1) / 2;
        let bot = n - top;
        let mx = |i: i32| 5 * (i / 2) + if i % 2 == 0 { 0 } else { 3 };
        let bot_w = if bot > 0 { mx(bot - 1) + 2 } else { 0 };
        let top_w = mx(top - 1) + 2;
        let w = bot_w.max(top_w);
        let pairs = (bot / 2).max(top / 2).max(1);

        // Mixers on y=1..2 (bot) and y=4..5 (top).
        for i in 0..bot {
            self.wet_machine(0, mx(i), 1)?;
        }
        for i in 0..top {
            self.wet_machine(0, mx(i), 4)?;
        }

        // Water manifold along y=3: routers at each mixer's left column, liquid-junctions at
        // each mixer's right column so mixers cannot push cryofluid into an empty water pipe.
        let mut water_block = vec![self.pipe; w as usize];
        for i in 0..top {
            let x = mx(i) as usize;
            water_block[x] = self.router;
            if x + 1 < w as usize {
                water_block[x + 1] = "liquid-junction";
            }
        }
        let total_water = self.a.fed.liquids["water"];
        let tail_mixers = if top % 2 == 1 {
            1
        } else if n == 8 || n == 12 {
            1 + i32::from(bot == top)
        } else {
            0
        };
        let tail_water = total_water * f64::from(tail_mixers) / f64::from(n);
        if tail_mixers > 0 {
            water_block[(w - 1) as usize] = self.pipe;
        }
        for x in 0..w {
            let rot = if tail_mixers > 0 && x == w - 1 { crate::consts::L } else { R };
            let t = self.put1(water_block[x as usize], x, 3, rot)?;
            if x == 0 {
                self.reserve(t, -1);
                self.liquid_ports.entry("water".into()).or_default().push(Feed {
                    t,
                    rate: total_water - tail_water,
                });
            } else if tail_mixers > 0 && x == w - 1 {
                self.reserve(t, 1);
                self.liquid_ports
                    .entry("water".into())
                    .or_default()
                    .push(Feed { t, rate: tail_water });
            }
        }

        // Bottom titanium belt along y=0.
        let bot_ti = f64::from(bot) * 0.5;
        let mut is_gate = vec![false; bot_w as usize];
        for i in 0..bot {
            is_gate[(mx(i) + 1) as usize] = true;
        }
        for x in 0..bot_w {
            let t = self.put1(if is_gate[x as usize] { "underflow-gate" } else { "titanium-conveyor" }, x, 0, R)?;
            if x == 0 {
                self.reserve(t, -1);
                self.append_item("titanium", t, bot_ti);
            }
        }

        // Top titanium belt along y=6, hopping over cryofluid outlets at gx = 5*p + 2.
        let top_ti = f64::from(top) * 0.5;
        let mut x = 0;
        let mut first_top = None;
        for p in 0..=(top - 1) / 2 {
            let gx = 5 * p + 2;
            let has_second = 2 * p + 1 < top;
            let t = self.put1("underflow-gate", x, 6, R)?;
            if first_top.is_none() {
                first_top = Some(t);
                self.reserve(t, -1);
                self.append_item("titanium", t, top_ti);
            }
            if has_second {
                let a = self.put1("bridge-conveyor", x + 1, 6, R)?;
                let b = self.put1("bridge-conveyor", gx + 1, 6, R)?;
                self.link_b(a, b)?;
                if 2 * p + 2 < top {
                    self.put1("titanium-conveyor", gx + 2, 6, R)?;
                }
            }
            x = gx + 3;
        }

        // Cryofluid collection via phase-conduits at gx = 5*p + 2, leaving (gx, 1) and (gx, 5)
        // empty for power nodes.
        let mut exits = Vec::new();
        for p in 0..pairs {
            let gx = 5 * p + 2;
            let a = self.phase_conduit(gx, 2)?;
            let b = self.phase_conduit(gx, 4)?;
            let c = self.phase_conduit(gx, 6)?;
            self.chain(&[a, b, c])?;
            exits.push(c);
        }
        if exits.len() > 1 {
            self.chain(&exits)?;
        }
        let out = *exits.last().unwrap();
        if top % 2 == 1 {
            let last = self.phase_conduit(top_w - 1, 6)?;
            self.link_b(last, out)?;
        }
        Ok(out)
    }

    fn phase_conduit(&mut self, x: i32, y: i32) -> Result<T, String> {
        let t = self.put1("phase-conduit", x, y, U)?;
        let b = self.body(x, y, 1, t, None, None, 0);
        self.consumers.push(b);
        Ok(t)
    }
}
