//! Overdrive projectors and domes: they set `timeScale` of the buildings in reach, which makes each work that much faster.
//! world/blocks/defense/OverdriveProjector.java, and `applyBoost` and `update` in entities/comp/BuildingComp.java.
use crate::world::{Items, World, NO};
use crate::*;

/// The numbers of a booster, from content/Blocks.java (1946, 1954) and OverdriveProjector.java.
#[derive(Debug)]
pub struct Boost {
    /// What it uses up every `time` ticks.
    pub takes: &'static [(u8, u16)],
    /// Whether it works without those, only less.
    pub optional: bool,
    pub time: f32,
    /// World units; a tile is 8.
    pub range: f32,
    pub speed: f32,
    /// What the items add to range and speed.
    pub farther: f32,
    pub faster: f32,
}
pub static PROJECTOR: Boost = Boost { takes: &[(PHASE, 1)], optional: true, time: 400.0, range: 80.0, speed: 1.5, farther: 20.0, faster: 0.75 };
pub static DOME: Boost = Boost { takes: &[(PHASE, 1), (SILICON, 1)], optional: false, time: 300.0, range: 200.0, speed: 2.5, farther: 0.0, faster: 0.0 };
/// `reload`
const RELOAD: f32 = 60.0;

#[derive(Clone, Debug)]
pub(crate) struct Booster {
    pub kind: &'static Boost,
    pub items: Items,
    heat: f32,
    charge: f32,
    phase: f32,
    used: f32,
    /// What could be in reach: building, square of the distance between the centers, half its size.
    near: Vec<(usize, f32, f32)>,
}
/// Of one building: `timeScale` and `timeScaleDuration`.
#[derive(Clone, Copy, Debug)]
pub(crate) struct Pace {
    pub scale: f32,
    pub left: f32,
}

/// How fast this building works with all projectors and domes in reach at work, without phase fabric in projectors.
pub(crate) fn due(places: &[Place], me: usize) -> f32 {
    let mut speed = 1f32;
    for b in (0..places.len()).filter(|&b| places[b].block.booster().is_some()) {
        let b = Booster::new(places, b, 0);
        if b.near.iter().any(|&(i, far, half)| i == me && far < (b.kind.range + half) * (b.kind.range + half)) {
            speed = speed.max(b.kind.speed);
        }
    }
    speed
}

fn lerp(from: f32, to: f32, by: f32) -> f32 {
    from + (to - from) * by
}

impl Booster {
    pub fn new(places: &[Place], me: usize, luck: u64) -> Booster {
        let kind = places[me].block.booster().unwrap();
        let center = |p: &Place| {
            let half = p.block.size() as f32 * 4.0;
            ((p.x * 8) as f32 + half, (p.y * 8) as f32 + half)
        };
        let (x, y) = center(&places[me]);
        let far = |q: &Place| {
            let (u, v) = center(q);
            ((u - x) * (u - x) + (v - y) * (v - y), q.block.size() as f32 * 4.0)
        };
        let near = places.iter().enumerate().filter(|(_, q)| q.block.boosted()).map(|(i, q)| (i, far(q).0, far(q).1));
        // The game begins with a random charge.
        let charge = if luck == 0 { 0.0 } else { Rng(luck ^ (me as u64) << 40).below(60 << 8) as f32 / 256.0 };
        Booster { kind, items: [0; ITEMS], heat: 0.0, charge, phase: 0.0, used: 0.0, near: near.collect() }
    }
    pub fn takes(&self, item: u8) -> bool {
        self.kind.takes.iter().any(|t| t.0 == item) && self.items[item as usize] < 10
    }
    pub fn state(&self) -> [u32; 4] {
        [self.heat, self.charge, self.phase, self.used].map(f32::to_bits)
    }
}

impl World {
    /// `timeScale`
    pub(crate) fn pace(&self, me: usize) -> f32 {
        self.paces.get(me).map_or(1.0, |p| p.scale)
    }
    /// The first lines of `BuildingComp.update`.
    pub(crate) fn slow_down(&mut self, me: usize) {
        let p = &mut self.paces[me];
        p.left = (p.left - 1.0).max(0.0);
        if p.left <= 0.0 {
            p.scale = 1.0;
        }
    }
    /// `OverdriveBuild.updateTile`
    pub(crate) fn booster(&mut self, me: usize, s: usize) {
        let on = self.power_on && self.info[me].powered;
        let b = &mut self.boosters[s];
        let full = b.kind.takes.iter().all(|&(i, n)| b.items[i as usize] >= n);
        let works = on && (full || b.kind.optional);
        b.heat = lerp(b.heat, works as u32 as f32, 0.08);
        b.charge += b.heat;
        if b.kind.optional {
            b.phase = lerp(b.phase, (works && full) as u32 as f32, 0.1);
        }
        if b.charge >= RELOAD {
            b.charge = 0.0;
            let range = b.kind.range + b.phase * b.kind.farther;
            let boost = (b.kind.speed + b.phase * b.kind.faster) * works as u32 as f32;
            for &(i, far, half) in b.near.iter().filter(|n| n.1 < (range + n.2) * (range + n.2)) {
                let _ = (far, half);
                let p = &mut self.paces[i];
                if boost >= p.scale - 0.001 {
                    p.left = p.left.max(RELOAD + 1.0);
                }
                p.scale = p.scale.max(boost);
            }
        }
        if works {
            b.used += 1.0;
        }
        if b.used >= b.kind.time {
            b.kind.takes.iter().for_each(|&(i, n)| b.items[i as usize] -= n.min(b.items[i as usize]));
            b.used %= b.kind.time;
        }
    }
    /// The charge that each projector and dome begins with.
    pub fn charges(&self) -> Vec<(usize, f32)> {
        self.info.iter().enumerate().filter(|(_, i)| i.block.booster().is_some()).map(|(b, i)| (b, self.boosters[i.slot].charge)).collect()
    }
    pub fn recharge(&mut self, b: usize, charge: f32) {
        self.boosters[self.info[b].slot].charge = charge;
    }
    /// How fast a building works now: 1 without a boost.
    pub fn speed(&self, b: usize) -> f32 {
        if b == NO { 1.0 } else { self.pace(b) }
    }
}
