//! Liquids. Each function names the game method it restates; the floats are the game's. Amounts have no timer or
//! fraction of their own: a liquid moves as soon as its block is updated.
use crate::world::{World, NO};
use crate::*;

/// A building's `LiquidModule`, and what its class adds.
#[derive(Clone, Debug)]
pub(crate) struct Tank {
    pub amount: [f32; LIQUIDS],
    /// The liquid that came or went last; at the start the game's first, water.
    pub current: usize,
    pub cap: f32,
    /// `liquidPressure`
    pressure: f32,
    /// Of a conduit: `sleepTime`, and when it last moved something.
    pub nap: u32,
    sleeping: bool,
    moved: i64,
    /// Of a bridge: where its link goes, on which side that is, and the sides from
    /// which links come: each says so when it is first updated.
    pub to: usize,
    pub to_side: usize,
    pub incoming: [bool; 4],
    pub warmup: f32,
    pub had_link: bool,
}
impl Tank {
    pub fn new(cap: f32, pressure: f32) -> Tank {
        Tank { amount: [0.0; LIQUIDS], current: 0, cap, pressure, nap: 0, sleeping: false, moved: 0, to: NO, to_side: 4, incoming: [false; 4], warmup: 0.0, had_link: false }
    }
    /// `LiquidModule.add`
    pub fn add(&mut self, l: usize, amount: f32) {
        self.amount[l] += amount;
        self.current = l;
    }
    /// `LiquidModule.remove`
    pub fn remove(&mut self, l: usize, amount: f32) {
        self.add(l, (-amount).max(-self.amount[l]));
    }
    fn free_for(&self, l: usize) -> bool {
        self.current == l || self.amount[self.current] < 0.2
    }
}

/// `temperature` and `flammability` of water, slag, oil and cryofluid, from content/Liquids.java.
const HEAT: [f32; LIQUIDS] = [0.5, 1.0, 0.5, 0.25];
const BURNS: [f32; LIQUIDS] = [0.0, 0.0, 1.2, 0.0];

impl World {
    /// `relativeTo`: the way from `a` to `b`, which stand in one line, touching or not.
    fn bearing(&self, a: usize, b: usize) -> usize {
        let ((x, y, s), (u, v, t)) = (self.rects[a], self.rects[b]);
        // Twice the way from center to center.
        let (dx, dy) = (2 * u + t - 2 * x - s, 2 * v + t - 2 * y - s);
        if dx.abs() > dy.abs() { if dx > 0 { 0 } else { 2 } } else if dy > 0 { 1 } else { 3 }
    }

    /// `noSleep` of a conduit.
    fn stir(&mut self, me: usize) {
        let t = &mut self.tanks[self.info[me].tank];
        t.nap = 0;
        if std::mem::replace(&mut t.sleeping, false) {
            self.order.push(me);
        }
    }

    /// `acceptLiquid(source, liquid)`. Asking a conduit wakes it.
    pub(crate) fn drinks(&mut self, me: usize, src: usize, l: usize) -> bool {
        let info = self.info[me];
        if info.tank == NO {
            return false;
        }
        match info.block {
            Block::Conduit | Block::PulseConduit | Block::PlatedConduit => {
                self.stir(me);
                let way = self.bearing(src, me);
                self.tanks[info.tank].free_for(l) && (way + 2) % 4 != info.rot
                    && (info.block != Block::PlatedConduit || self.info[src].block.is_conduit() || self.info[src].block == Block::LiquidJunction
                        || way == info.rot || !self.near[src].contains(&me))
            }
            Block::LiquidRouter | Block::LiquidContainer | Block::LiquidTank => self.tanks[info.tank].free_for(l),
            Block::BridgeConduit | Block::PhaseConduit => {
                let t = &self.tanks[info.tank];
                let linked = self.info[src].block == info.block && self.tanks[self.info[src].tank].to == me;
                t.free_for(l) && (linked || t.to != NO && self.bearing(me, src) != t.to_side)
            }
            Block::Drain => true,
            _ => info.block.recipe().is_some_and(|r| r.drinks.is_some_and(|d| d.0 as usize - ITEMS == l)),
        }
    }
    /// Whether `me` could ever take a liquid from `src`, which touches it.
    pub(crate) fn may_drink(&self, me: usize, src: usize) -> bool {
        let info = &self.info[me];
        let way = self.bearing(src, me);
        match info.block {
            Block::Conduit | Block::PulseConduit | Block::PlatedConduit => (way + 2) % 4 != info.rot
                && (info.block != Block::PlatedConduit || self.info[src].block.is_conduit() || self.info[src].block == Block::LiquidJunction || way == info.rot),
            Block::LiquidRouter | Block::LiquidContainer | Block::LiquidTank | Block::Drain => true,
            Block::LiquidJunction => info.near[way] != NO,
            Block::BridgeConduit | Block::PhaseConduit => {
                let t = &self.tanks[info.tank];
                self.info[src].block == info.block && self.tanks[self.info[src].tank].to == me || t.to != NO && self.bearing(me, src) != t.to_side
            }
            _ => info.block.recipe().is_some_and(|r| r.drinks.is_some()),
        }
    }
    /// Whether this building hands a liquid round its neighbors.
    pub(crate) fn pours(&self, b: usize) -> bool {
        match self.info[b].block {
            Block::LiquidRouter | Block::LiquidContainer | Block::LiquidTank | Block::WaterExtractor => true,
            Block::BridgeConduit | Block::PhaseConduit => self.tanks[self.info[b].tank].to == NO,
            block => block.recipe().is_some_and(|r| r.pours.is_some()),
        }
    }

    /// `getLiquidDestination`: through junctions to what stands behind them, if it takes the liquid.
    fn behind(&mut self, mut b: usize, mut from: usize, l: usize) -> Option<usize> {
        while self.info[b].block == Block::LiquidJunction {
            let next = self.info[b].near[self.bearing(from, b)];
            if next == NO || self.info[next].block != Block::LiquidJunction && !self.drinks(next, b, l) {
                return None;
            }
            (from, b) = (b, next);
        }
        (self.info[b].tank != NO).then_some(b)
    }
    /// `handleLiquid`
    pub(crate) fn pour(&mut self, b: usize, l: usize, flow: f32) {
        let info = self.info[b];
        if info.block == Block::Drain {
            self.drained[info.slot][l] += flow as f64;
        } else {
            self.tanks[info.tank].add(l, flow);
        }
    }

    /// `dumpLiquid(liquid, scaling)`. The turn goes round once and so stays where it is.
    pub(crate) fn dump_liquid(&mut self, me: usize, l: usize, scaling: f32) {
        let mine = self.info[me].tank;
        if self.tanks[mine].amount[l] <= 0.0001 {
            return;
        }
        let bridge = matches!(self.info[me].block, Block::BridgeConduit | Block::PhaseConduit);
        for i in 0..self.near[me].len() {
            let Some(to) = self.behind(self.near[me][i], me, l) else { continue };
            if bridge && self.tanks[mine].incoming[self.bearing(me, to)] {
                continue;
            }
            let (t, u) = (&self.tanks[mine], &self.tanks[self.info[to].tank]);
            let (there, here) = (u.amount[l] / u.cap, t.amount[l] / t.cap);
            if there < here {
                // transferLiquid
                let flow = (u.cap - u.amount[l]).min((here - there) * t.cap / scaling);
                if self.drinks(to, me, l) {
                    self.pour(to, l, flow);
                    self.tanks[mine].remove(l, flow);
                }
            }
        }
    }

    /// `moveLiquid`
    fn move_liquid(&mut self, me: usize, next: usize, l: usize) {
        let Some(to) = self.behind(next, me, l) else { return };
        let mine = self.info[me].tank;
        let (t, u) = (&self.tanks[mine], &self.tanks[self.info[to].tank]);
        if t.amount[l] <= 0.0 {
            return;
        }
        let (there, here) = (u.amount[l] / u.cap, t.amount[l] / t.cap * t.pressure);
        let flow = ((here - there).max(0.0).min(1.0) * t.cap).min(t.amount[l]).min(u.cap - u.amount[l]);
        let (other, much) = (u.current, u.amount[u.current] / u.cap > 0.1);
        if flow > 0.0 && there <= here && self.drinks(to, me, l) {
            self.pour(to, l, flow);
            self.tanks[mine].remove(l, flow);
        } else if much && here > 0.1 && self.info[to].block.recipe().is_none_or(|r| r.drinks.is_none_or(|d| d.0 as usize - ITEMS != l)) {
            if BURNS[other] > 0.3 && HEAT[l] > 0.7 || BURNS[l] > 0.3 && HEAT[other] > 0.7 {
                // The game damages both blocks until one is gone.
                self.burning = true;
            } else if HEAT[l] > 0.7 && HEAT[other] < 0.55 || HEAT[other] > 0.7 && HEAT[l] < 0.55 {
                let t = &mut self.tanks[mine];
                t.remove(l, t.amount[l].min(0.7));
            }
        }
    }

    /// `ConduitBuild.updateTile`
    pub(crate) fn conduit(&mut self, me: usize) {
        let info = self.info[me];
        let t = &mut self.tanks[info.tank];
        if t.amount[t.current] > 0.0001 && self.clock - t.moved >= 1 {
            t.moved = self.clock;
            let (l, next) = (t.current, info.near[info.rot]);
            if next != NO {
                self.move_liquid(me, next, l);
            } else if info.block != Block::PlatedConduit {
                let gone = t.amount[l] / 1.5;
                t.remove(l, gone);
                self.spilled[l] += gone as f64;
            }
            self.stir(me);
        } else {
            t.nap += 1;
            if t.nap >= 60 {
                t.sleeping = true;
                self.order.swap_remove(self.cursor as usize);
                self.cursor -= 1;
            }
        }
    }

    /// `ItemBridgeBuild.updateTile` of a `LiquidBridgeBuild`
    pub(crate) fn liquid_bridge(&mut self, me: usize) {
        let info = self.info[me];
        let on = info.block == Block::BridgeConduit || self.power_on && info.powered;
        let t = &mut self.tanks[info.tank];
        let works = on && t.had_link;
        t.had_link = t.to != NO;
        let l = t.current;
        if !t.had_link {
            self.dump_liquid(me, l, 1.0);
            self.tanks[info.tank].warmup = 0.0;
            return;
        }
        let (to, side) = (t.to, t.to_side);
        let t = &mut self.tanks[self.info[to].tank];
        t.incoming[(side + 2) % 4] = true;
        let t = &mut self.tanks[info.tank];
        let goal = works as u32 as f32;
        t.warmup += (goal - t.warmup).max(-(1f32 / 30f32)).min(1f32 / 30f32);
        if t.warmup >= 0.25 {
            self.move_liquid(me, to, l);
        }
    }

    /// `SolidPumpBuild.updateTile` of a water extractor on plain ground.
    pub(crate) fn extractor(&mut self, me: usize) {
        let info = self.info[me];
        let pace = self.pace(me);
        let t = &mut self.tanks[info.tank];
        if self.power_on && info.powered && t.amount[0] < t.cap - 0.01 {
            let flow = (t.cap - t.amount[0]).min(0.11 * pace);
            t.add(0, flow);
        }
        self.dump_liquid(me, 0, 2.0);
    }

    // ---- What tests and searches read ----

    /// How much of each liquid a building holds: water, slag, oil, cryofluid.
    pub fn liquids(&self, b: usize) -> [f32; LIQUIDS] {
        let t = self.info[b].tank;
        if t == NO { [0.0; LIQUIDS] } else { self.tanks[t].amount }
    }
    /// The liquid that a building got or gave last.
    pub fn current(&self, b: usize) -> usize {
        let t = self.info[b].tank;
        if t == NO { 0 } else { self.tanks[t].current }
    }
    /// Fills a building as if it had the liquid from the start.
    pub fn fill(&mut self, b: usize, liquid: u8, amount: f32) {
        self.tanks[self.info[b].tank].add(liquid as usize - ITEMS, amount);
    }
    /// How much of each liquid ran out of open conduits. Puddles of slag set blocks on fire.
    pub fn spilled(&self) -> [f64; LIQUIDS] {
        self.spilled
    }
    /// Whether slag met oil: in the game that destroys blocks, here nothing more is right.
    pub fn burning(&self) -> bool {
        self.burning
    }
}
