//! A 17×19 blast-compound module.
//!
//! Upper and lower halves mirror across y = 0. Four pyratite-mixer pairs sit at x = 0, 3, 5, 8,
//! with 1-tile gaps at x = 2 and x = 7 for coal, lead and sand, and one unloader per pair at
//! y = 0 to exchange lead/coal down and sand up. Blast mixers sit directly on top of the
//! pyratite mixers and dump into phase bridges in the same x = 2 and x = 7 gaps.
use super::ctx::{Ctx, Feed, Out, T};
use crate::consts::{L, MAX_LINKS, PHASE, R, U};
const DOWN: i32 = 3;
use crate::types::{Fed, Lay, LayoutArgs, Stage};

const MAX_RATE: f64 = 4.95;

const PYRATITE: usize = 0;
const EXTRACTOR: usize = 1;
const CULTIVATOR: usize = 2;
const BLAST: usize = 3;

#[derive(Clone, Copy)]
struct Bank {
    flip: bool,
}

impl Bank {
    fn at(self, x: i32, y: i32, size: i32) -> (i32, i32) {
        (x, if self.flip { 1 - size - y } else { y })
    }
}

fn is(s: &Stage, block: &str, inputs: &[(&str, f64)], water: f64, out: (&str, f64)) -> bool {
    let made = if s.item_outputs.is_empty() { &s.liquid_outputs } else { &s.item_outputs };
    let near = |rate: Option<&f64>, want: f64| rate.is_some_and(|r| (r - want).abs() < 1e-6);
    s.block == block
        && s.size == 2
        && s.power
        && s.lane.is_none()
        && s.inputs.len() == inputs.len()
        && inputs.iter().all(|(k, v)| near(s.inputs.get(*k), *v))
        && s.liquid_inputs.len() == (water > 0.) as usize
        && (water == 0. || near(s.liquid_inputs.get("water"), water))
        && s.item_outputs.len() + s.liquid_outputs.len() == 1
        && near(made.get(out.0), out.1)
}

pub(super) fn mixes_pyratite(s: &Stage) -> bool {
    let inputs = [("coal", 0.75), ("lead", 1.5), ("sand", 1.5)];
    is(s, "pyratite-mixer", &inputs, 0., ("pyratite", 0.75))
}

/// The standard chain from raw items: pyratite mixers, extractors, cultivators, blast mixers.
fn chain(fed: &Fed) -> Option<[Stage; 4]> {
    let find = |block: &str| fed.stages.iter().find(|s| s.block == block);
    let order = [
        find("pyratite-mixer")?.clone(),
        find("water-extractor")?.clone(),
        find("cultivator")?.clone(),
        find("blast-mixer")?.clone(),
    ];
    if fed.why.is_some()
        || fed.stages.len() != 4
        || fed.raw.len() != 3
        || !fed.liquids.is_empty()
        || !fed.tail.is_empty()
        || fed.products.len() != 1
        || !fed.products.contains_key("blast-compound")
        || !mixes_pyratite(&order[PYRATITE])
        || !is(&order[EXTRACTOR], "water-extractor", &[], 0., ("water", 6.6))
        || !is(&order[CULTIVATOR], "cultivator", &[], 18., ("spore-pod", 0.6))
        || !is(
            &order[BLAST],
            "blast-mixer",
            &[("pyratite", 0.75), ("spore-pod", 0.75)],
            0.,
            ("blast-compound", 0.75),
        )
    {
        return None;
    }
    Some(order)
}

pub(super) fn standard(fed: &Fed) -> bool {
    chain(fed).is_some()
}

/// The module for this copy, if its recipes are the standard chain from raw items.
pub(crate) fn blast_module(fed: &Fed) -> Option<Lay> {
    let order = chain(fed)?;
    if fed.products["blast-compound"].rate > MAX_RATE {
        return None;
    }
    let mut order = order.to_vec();
    for (s, n) in order.iter_mut().zip([8., 28., 10., 8.]) {
        s.count = n;
    }
    let mut args = LayoutArgs::from_fed(fed);
    args.flush_phase = true;
    super::layout_inner(&order, &args, Some(super::Row::Blast)).ok().flatten()
}

impl Ctx<'_> {
    fn hop(&mut self, block: &str, bank: Bank, x: i32, y: i32, rate: f64) -> Result<T, String> {
        let (x, y) = bank.at(x, y, 1);
        let t = self.put1(block, x, y, L)?;
        Ok(self.tag(t, rate))
    }

    fn blast_bank(&mut self, bank: Bank) -> Result<[T; 2], String> {
        for (stage, spots) in [
            (PYRATITE, &[(0, 1), (3, 1), (5, 1), (8, 1)][..]),
            (BLAST, &[(0, 3), (3, 3), (5, 3), (8, 3)]),
            (CULTIVATOR, &[(1, 7), (5, 7), (9, 7), (13, 7), (14, 3)]),
            (
                EXTRACTOR,
                &[(3, 7), (7, 7), (11, 7), (0, 9), (2, 9), (4, 9), (6, 9), (10, 9)],
            ),
            (EXTRACTOR, &[(12, 9), (14, 9), (13, 1), (15, 1)]),
        ] {
            for &(x, y) in spots {
                let (x, y) = bank.at(x, y, 2);
                self.wet_machine(stage, x, y)?;
            }
        }
        // Two pod lanes on y=6, dumping down into underflow-gates at (2, 5) and (7, 5).
        let pods = self.a.fed.products["blast-compound"].rate / 2.;
        for (block, xs) in [(PHASE, vec![14, 2]), (PHASE, vec![13, 7])] {
            let mut lane = Vec::new();
            for x in xs {
                lane.push(self.hop(block, bank, x, 6, pods)?);
            }
            self.chain(&lane)?;
        }
        for x in [2, 7] {
            let (xg, yg) = bank.at(x, 5, 1);
            self.put1("titanium-conveyor", xg, yg, R)?;
        }
        // Also pick up from C(14, 3) at y=5 via (14, 5)->(14, 6).
        let (x14, y14) = bank.at(14, 5, 1);
        self.put1("titanium-conveyor", x14, y14, if bank.flip { DOWN } else { U })?;
        for x in [0, 1, 3, 4, 5, 6, 8, 9] {
            let (x5, y5) = bank.at(x, 5, 1);
            self.put1("titanium-conveyor", x5, y5, if bank.flip { U } else { DOWN })?;
        }
        for x in [1, 3, 4, 6, 8] {
            let (x6, y6) = bank.at(x, 6, 1);
            self.put1("titanium-conveyor", x6, y6, if bank.flip { U } else { DOWN })?;
        }
        for x in [5, 9] {
            let (x6, y6) = bank.at(x, 6, 1);
            self.put1("titanium-conveyor", x6, y6, L)?;
        }
        let g2 = self.hop(PHASE, bank, 2, 4, pods)?;
        let g7 = self.hop(PHASE, bank, 7, 4, pods)?;
        Ok([g2, g7])
    }

    pub(super) fn blast_rows(&mut self) -> Result<Lay, String> {
        let upper = Bank { flip: false };
        let lower = Bank { flip: true };
        let [a2, a7] = self.blast_bank(upper)?;
        let [b2, b7] = self.blast_bank(lower)?;
        // One unloader per pyratite-mixer pair.
        for x in [0, 3, 6, 9] {
            self.put1("unloader", x, 0, 0)?;
        }
        // Lead (y=-10..-11 -> y=1): east edge (16, -10) -> (9, -10) -> (9, -11)->(7, -11)->(7, 1) and (8, -10)->(8, -11)->(3, -11)->(2, -11)->(2, 1).
        let lead_rate = self.a.fed.raw["lead"];
        let lead_in = self.put1(PHASE, 16, -10, L)?;
        let lead_hub = self.put1(PHASE, 9, -10, L)?;
        self.link_b(lead_in, lead_hub)?;
        let lead_s7a = self.put1(PHASE, 9, -11, L)?;
        let lead_s7 = self.put1(PHASE, 7, -11, U)?;
        let lead_e7 = self.put1(PHASE, 7, 1, U)?;
        self.link_b(lead_s7a, lead_s7)?;
        self.link_b(lead_s7, lead_e7)?;
        let lead_c8 = self.put1("conveyor", 8, -10, DOWN)?;
        let lead_s2a = self.put1(PHASE, 8, -11, L)?;
        let lead_r2 = self.put1(PHASE, 3, -11, L)?;
        self.link_b(lead_s2a, lead_r2)?;
        let lead_s2 = self.put1(PHASE, 2, -11, U)?;
        let lead_e2 = self.put1(PHASE, 2, 1, U)?;
        self.link_b(lead_s2, lead_e2)?;
        for t in [
            lead_in, lead_hub, lead_s7a, lead_s7, lead_e7, lead_c8, lead_s2a, lead_r2, lead_s2, lead_e2,
        ] {
            self.tag(t, lead_rate.max(12.0));
        }
        self.reserve(lead_in, -1);
        self.items.insert(
            "lead".into(),
            vec![Feed {
                t: lead_in,
                rate: lead_rate,
            }],
        );

        // Sand (lower y=-1 -> underflow-gate at y=-2): east edge -> (12, -5) -> (12, -3) -> (11, -1)->(7, -1) and (12, -1)->(2, -1).
        let sand_rate = self.a.fed.raw["sand"];
        let sand_in = self.put1(PHASE, 16, -5, L)?;
        let sand_mid = self.put1(PHASE, 12, -5, U)?;
        let sand_hub = self.put1(PHASE, 12, -3, U)?;
        self.link_b(sand_in, sand_mid)?;
        self.link_b(sand_mid, sand_hub)?;
        let sand_u = self.put1("conveyor", 11, -3, U)?;
        let sand_u2 = self.put1("conveyor", 11, -2, U)?;
        let sand_s7 = self.put1(PHASE, 11, -1, L)?;
        let sand_e7 = self.put1(PHASE, 7, -1, DOWN)?;
        self.link_b(sand_s7, sand_e7)?;
        let sand_c2 = self.put1("conveyor", 12, -2, U)?;
        let sand_s2 = self.put1(PHASE, 12, -1, L)?;
        let sand_e2 = self.put1(PHASE, 2, -1, DOWN)?;
        self.link_b(sand_s2, sand_e2)?;
        self.put1("underflow-gate", 2, -2, 0)?;
        self.put1("underflow-gate", 7, -2, 0)?;
        for t in [
            sand_in, sand_mid, sand_hub, sand_u, sand_u2, sand_s7, sand_e7, sand_c2, sand_s2, sand_e2,
        ] {
            self.tag(t, sand_rate.max(12.0));
        }
        self.reserve(sand_in, -1);
        self.items.insert(
            "sand".into(),
            vec![Feed {
                t: sand_in,
                rate: sand_rate,
            }],
        );

        // Coal (y=10..11 -> y=2): east edge (16, 10) -> (9, 10) -> (9, 11)->(7, 11)->(7, 2) and (8, 10)->(8, 11)->(3, 11)->(2, 11)->(2, 2).
        let coal_rate = self.a.fed.raw["coal"];
        let coal_in = self.put1(PHASE, 16, 10, L)?;
        let coal_hub = self.put1(PHASE, 9, 10, L)?;
        self.link_b(coal_in, coal_hub)?;
        let coal_s7a = self.put1(PHASE, 9, 11, L)?;
        let coal_s7 = self.put1(PHASE, 7, 11, DOWN)?;
        let coal_e7 = self.put1(PHASE, 7, 2, DOWN)?;
        self.link_b(coal_s7a, coal_s7)?;
        self.link_b(coal_s7, coal_e7)?;
        let coal_c8 = self.put1("conveyor", 8, 10, U)?;
        let coal_s2a = self.put1(PHASE, 8, 11, L)?;
        let coal_r2 = self.put1(PHASE, 3, 11, L)?;
        self.link_b(coal_s2a, coal_r2)?;
        let coal_s2 = self.put1(PHASE, 2, 11, DOWN)?;
        let coal_e2 = self.put1(PHASE, 2, 2, DOWN)?;
        self.link_b(coal_s2, coal_e2)?;
        for t in [
            coal_in, coal_hub, coal_s7a, coal_s7, coal_e7, coal_c8, coal_s2a, coal_r2, coal_s2, coal_e2,
        ] {
            self.tag(t, coal_rate.max(12.0));
        }
        self.reserve(coal_in, -1);
        self.items.insert(
            "coal".into(),
            vec![Feed {
                t: coal_in,
                rate: coal_rate,
            }],
        );

        let rate = self.a.fed.products["blast-compound"].rate;
        let m1_4 = self.put1(PHASE, -1, -4, U)?;
        let p1_4 = self.put1(PHASE, -1, 4, U)?;
        let p1_11 = self.put1(PHASE, -1, 11, R)?;
        let p4_11 = self.put1(PHASE, 4, 11, R)?;
        let p11_11 = self.put1(PHASE, 11, 11, DOWN)?;
        let p10_4 = self.put1(PHASE, 10, -4, R)?;
        let b11 = self.put1(PHASE, 11, -4, U)?;
        let a11_6 = self.put1(PHASE, 11, 6, R)?;
        let a16_6 = self.put1(PHASE, 16, 6, U)?;
        let end = self.put1(PHASE, 16, 8, R)?;
        self.chain(&[a2, b2, m1_4, p1_4, p1_11, p4_11, p11_11, a11_6, a16_6, end])?;
        self.link_b(a7, b7)?;
        self.link_b(b7, b11)?;
        self.link_b(p10_4, b11)?;
        self.link_b(b11, a11_6)?;
        for t in [
            a2, b2, m1_4, p1_4, p1_11, p4_11, p11_11, a7, b7, p10_4, b11, a11_6, a16_6, end,
        ] {
            self.tag(t, rate.max(12.0));
        }
        self.reserve(end, 1);
        self.outs.insert(
            "blast-compound".into(),
            Out {
                t: end,
                mark: None,
                side: None,
            },
        );
        let nodes = self.place_power(true)?;
        let mut lay = self.finish(&nodes);
        if let Some(n) = lay
            .tiles
            .iter()
            .find(|t| t.block == "power-node" && t.links().is_none_or(|l| l.len() < MAX_LINKS))
        {
            lay.ports.node = Some([n.x, n.y]);
        }
        Ok(lay)
    }
}

#[cfg(test)]
pub(super) mod tests {
    use super::*;
    use crate::{feed, plan};
    use indexmap::indexmap;

    pub(in crate::layout) fn request(rate: f64, copies: f64) -> Fed {
        let stage = |block: &str, out: &str, made: f64, inputs: &[(&str, f64)]| Stage {
            block: block.into(),
            key: block.into(),
            out: out.into(),
            size: 2,
            count: rate / made,
            power: true,
            inputs: inputs.iter().map(|(k, v)| (k.to_string(), *v)).collect(),
            item_outputs: indexmap! { out.to_string() => made },
            ..Default::default()
        };
        let pyratite = stage(
            "pyratite-mixer",
            "pyratite",
            0.75,
            &[("coal", 0.75), ("lead", 1.5), ("sand", 1.5)],
        );
        let mut plants = stage("cultivator", "spore-pod", 0.6, &[]);
        plants.liquid_inputs.insert("water".into(), 18.);
        let mut water = stage("water-extractor", "water", 6.6, &[]);
        water.liquid_outputs = std::mem::take(&mut water.item_outputs);
        water.count = rate / 0.6 * 18. / 6.6;
        let blast = stage(
            "blast-mixer",
            "blast-compound",
            0.75,
            &[("pyratite", 0.75), ("spore-pod", 0.75)],
        );
        let stages = [pyratite, water, plants, blast];
        let primary = stages.iter().map(|s| (s.out.clone(), s.key.clone())).collect();
        let targets = indexmap! { "blast-compound".to_string() => rate };
        let p = plan(&stages, &targets, &primary, &Default::default()).unwrap();
        feed(&p, copies, &Default::default())
    }

    #[test]
    fn one_module_serves_the_whole_chain() {
        let fed = request(4.9, 1.);
        let lay = blast_module(&fed).unwrap();
        assert!(lay.width <= 19 && lay.height <= 23, "{}x{}", lay.width, lay.height);
        assert!(crate::pack_inlets::inlets_packed(&lay));
        assert!(blast_module(&request(5.0, 1.)).is_none());
    }
}
