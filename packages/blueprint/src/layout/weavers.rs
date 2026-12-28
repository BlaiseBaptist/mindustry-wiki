//! Feed one or two weavers from each face of a common vault.
use super::ctx::{Ctx, Out};
use crate::consts::{BUS_MAX, BUS_MAX_PHASE, L, PHASE, R, U};
use crate::types::Lay;

impl Ctx<'_> {
    pub(super) fn weaver_bank(&mut self) -> Result<Option<Lay>, String> {
        let fed = &self.a.fed;
        let stage = self.stages[0].clone();
        if stage.block != "phase-weaver"
            || stage.size != 2
            || !(2.0..=8.0).contains(&stage.count)
            || fed.raw.len() != 2
            || !fed.raw.contains_key("sand")
            || !fed.raw.contains_key("thorium")
            || fed.products.len() != 1
            || !fed.products.contains_key("phase-fabric")
            || !fed.liquids.is_empty()
            || !fed.tail.is_empty()
            || stage.inputs.values().sum::<f64>() > 2.0 * BUS_MAX
            || stage
                .item_outputs
                .get("phase-fabric")
                .is_none_or(|r| r * stage.count > BUS_MAX)
        {
            return Ok(None);
        }
        // A boosted weaver can exceed one unloader’s sustained throughput.
        // Pair the two slots on a face instead of sharing them across machines.
        self.put("vault", 0, 0, 0, None, 3)?;
        let paired = stage.inputs.values().sum::<f64>() > BUS_MAX;
        if paired && stage.count > 4.0 {
            return Ok(None);
        }
        let faces: &[(i32, i32, &[super::ctx::K])] = if paired {
            &[
                (-1, 3, &[(-1, 2), (0, 2)]),
                (-4, -1, &[(-2, -1), (-2, 0)]),
                (0, -4, &[(0, -2), (1, -2)]),
                (3, 0, &[(2, 0), (2, 1)]),
            ]
        } else {
            &[
                (-2, 3, &[(-1, 2)]),
                (-4, 1, &[(-2, 1)]),
                (-4, -2, &[(-2, -1)]),
                (-2, -4, &[(-1, -2)]),
                (1, -4, &[(1, -2)]),
                (3, -2, &[(2, -1)]),
                (3, 1, &[(2, 1)]),
                (1, 3, &[(1, 2)]),
            ]
        };
        for &(x, y, slots) in faces.iter().take(stage.count as usize) {
            let t = self.put(&stage.block, x, y, 0, None, 2)?;
            let b = self.body(x, y, 2, t, Some(stage.clone()), Some(0), y + 1);
            self.crafters.push(b);
            self.consumers.push(b);
            for &(a, b) in slots {
                self.put1("unloader", a, b, 0)?;
            }
        }
        // The third cell on each vault face is a landing. Start the hop
        // beyond the machines, so a weaver cannot dump into a raw inlet.
        let offset = i32::from(paired);
        let mut slots = [(offset, 2, 3), (-2, offset, R), (-offset, -2, U), (2, -offset, L)].into_iter();
        for (res, &rate) in &fed.raw {
            let mut left = rate;
            while left > 1e-9 {
                let Some((x, y, d)) = slots.next() else { return Ok(None) };
                let take = left.min(BUS_MAX_PHASE);
                let block = if take > BUS_MAX { PHASE } else { self.bridge };
                let [dx, dy] = crate::consts::DIRS[d as usize];
                let src = self.put1(block, x - 3 * dx, y - 3 * dy, d)?;
                let dst = self.put1(block, x, y, d)?;
                self.link_b(src, dst)?;
                self.reserve(src, -1);
                self.append_item(res, src, take);
                left -= take;
            }
        }
        // A bridge rejects items on its outgoing side. At shared corners
        // send outward first, then cross the gap over the inlet with phase.
        let mut last = None;
        let route: &[(i32, i32)] = if paired {
            &[
                (-2, 3),
                (-3, 3),
                (-3, 2),
                (-3, -2),
                (-3, -3),
                (-2, -3),
                (2, -3),
                (3, -3),
                (3, -2),
                (3, 2),
                (5, 2),
            ]
        } else {
            &[
                (-3, 3),
                (-4, 3),
                (-4, -3),
                (-3, -3),
                (-3, -4),
                (3, -4),
                (3, -3),
                (4, -3),
                (4, 3),
                (3, 3),
                (3, 5),
            ]
        };
        for &(x, y) in route {
            let t = self.put1(
                if paired { self.bridge } else { PHASE },
                x,
                y,
                if paired { R } else { U },
            )?;
            if let Some(p) = last {
                self.link_b(p, t)?;
            }
            last = Some(t);
        }
        let t = self.reserve(last.unwrap(), 1);
        self.outs.insert(
            "phase-fabric".into(),
            Out {
                t,
                mark: None,
                side: None,
            },
        );
        self.overdrive()?;
        let nodes = self.place_power(true)?;
        Ok(Some(self.finish(&nodes)))
    }
}
