//! Unit factories and reconstructors: world/blocks/units/UnitFactory.java and Reconstructor.java, world/blocks/payloads/
//! PayloadBlock.java. Numbers from content/Blocks.java 6302-6418.
use crate::driver::{sine, toward};
use crate::world::{Items, World, CORNER, NO};
use crate::*;

/// Seven kinds, each with its five steps.
pub const UNITS: [&str; 35] = [
    "dagger", "mace", "fortress", "scepter", "reign", "crawler", "atrax", "spiroct", "arkyid", "toxopid",
    "nova", "pulsar", "quasar", "vela", "corvus", "flare", "horizon", "zenith", "antumbra", "eclipse",
    "mono", "poly", "mega", "quad", "oct", "risso", "minke", "bryde", "sei", "omura",
    "retusa", "oxynoe", "cyerce", "aegires", "navanax",
];
pub const NO_UNIT: u8 = 255;
/// Whether it can't step onto a solid block: neither flies nor walks on legs.
fn stops(unit: u8) -> bool {
    !(15..25).contains(&unit) && !matches!(unit, 6..=9 | 14)
}
pub fn unit_id(name: &str) -> Option<u8> {
    UNITS.iter().position(|&n| n == name).map(|i| i as u8)
}

#[derive(Debug)]
pub struct Plan {
    pub unit: u8,
    pub time: f32,
    pub takes: &'static [(u8, u16)],
}
#[derive(Debug)]
pub struct Plant {
    /// A factory's plans. A reconstructor has one, without a unit.
    pub plans: &'static [Plan],
    /// Which step of a unit a reconstructor takes: 0 is the first; 255: a factory.
    pub step: u8,
    /// A tick.
    pub power: f32,
    pub drinks: Option<(u8, f32)>,
    pub tank: f32,
}
const fn plan(unit: u8, seconds: u32, takes: &'static [(u8, u16)]) -> Plan {
    Plan { unit, time: 60.0 * seconds as f32, takes }
}
pub static GROUND: Plant = Plant { step: 255, power: 1.2, drinks: None, tank: 0.0,
    plans: &[plan(0, 15, &[(SILICON, 10), (LEAD, 10)]), plan(5, 10, &[(SILICON, 8), (COAL, 10)]), plan(10, 40, &[(SILICON, 30), (LEAD, 20), (TITANIUM, 20)])] };
pub static AIR: Plant = Plant { step: 255, power: 1.2, drinks: None, tank: 0.0,
    plans: &[plan(15, 15, &[(SILICON, 15)]), plan(20, 35, &[(SILICON, 30), (LEAD, 15)])] };
pub static NAVAL: Plant = Plant { step: 255, power: 1.2, drinks: None, tank: 0.0,
    plans: &[plan(25, 45, &[(SILICON, 20), (METAGLASS, 35)]), plan(30, 35, &[(SILICON, 15), (TITANIUM, 20)])] };
pub static ADDITIVE: Plant = Plant { step: 0, power: 3.0, drinks: None, tank: 0.0, plans: &[plan(NO_UNIT, 10, &[(SILICON, 40), (GRAPHITE, 40)])] };
pub static MULTIPLICATIVE: Plant = Plant { step: 1, power: 6.0, drinks: None, tank: 0.0,
    plans: &[plan(NO_UNIT, 30, &[(SILICON, 130), (TITANIUM, 80), (METAGLASS, 40)])] };
pub static EXPONENTIAL: Plant = Plant { step: 2, power: 13.0, drinks: Some((CRYOFLUID, 1.0)), tank: 600.0,
    plans: &[plan(NO_UNIT, 90, &[(SILICON, 850), (TITANIUM, 750), (PLASTANIUM, 650)])] };
pub static TETRATIVE: Plant = Plant { step: 3, power: 25.0, drinks: Some((CRYOFLUID, 3.0)), tank: 1800.0,
    plans: &[plan(NO_UNIT, 240, &[(SILICON, 1000), (PLASTANIUM, 600), (SURGE, 500), (PHASE, 350)])] };

impl Plant {
    pub fn factory(&self) -> bool {
        self.step == 255
    }
    /// How many of an item it holds: twice the most that any plan takes.
    pub fn room(&self, item: u8) -> u16 {
        self.plans.iter().flat_map(|p| p.takes).filter(|t| t.0 == item).map(|t| 2 * t.1).max().unwrap_or(0)
    }
    pub fn plan(&self, unit: Option<u8>) -> Option<&'static Plan> {
        match unit {
            None => self.plans.first(),
            Some(u) => self.plans.iter().find(|p| p.unit == u),
        }
    }
}

type Point = (f32, f32);
#[derive(Clone, Debug)]
pub(crate) struct Shop {
    pub kind: &'static Plant,
    pub plan: &'static Plan,
    pub items: Items,
    progress: f32,
    /// The unit inside.
    unit: u8,
    /// `payVector`, `payRotation`, and where the unit itself was last put.
    at: Point,
    turned: f32,
    put: Point,
    faces: f32,
    constructing: bool,
    /// Its middle on the map, and the building before the middle of its exit side.
    middle: Point,
    half: f32,
    angle: f32,
    front: usize,
    /// Ticks in which it stood still for want of items, liquid or power.
    pub starved: u64,
}

fn trns(angle: f32, by: f32) -> Point {
    const PI: f32 = 3.1415927;
    let (r, index) = (angle * (PI / 180.0), 16384.0 / (PI * 2.0));
    (by * sine(((r + PI / 2.0) * index) as i32), by * sine((r * index) as i32))
}
/// `Vec2.approach`
fn approach(v: Point, to: Point, by: f32) -> Point {
    let (dx, dy) = (v.0 - to.0, v.1 - to.1);
    let far = dx * dx + dy * dy;
    if far <= by * by {
        return to;
    }
    let s = ((by * by / far) as f64).sqrt() as f32;
    (v.0 - dx * s, v.1 - dy * s)
}

impl Shop {
    pub fn new(places: &[Place], me: usize) -> Result<Shop, String> {
        let p = &places[me];
        let kind = p.block.plant().unwrap();
        let plan = kind.plan(p.unit).ok_or_else(|| format!("a {} doesn't make that unit", p.block.name()))?;
        let (x, y) = p.origin();
        let out = p.block.size() / 2 + 1;
        let (fx, fy) = (x + D4[p.rot].0 * out, y + D4[p.rot].1 * out);
        let covers = |q: &Place| (q.x..q.x + q.block.size()).contains(&fx) && (q.y..q.y + q.block.size()).contains(&fy);
        Ok(Shop {
            kind, plan, items: [0; ITEMS], progress: 0.0, unit: NO_UNIT, at: (0.0, 0.0), turned: 0.0, put: (0.0, 0.0), faces: 0.0, constructing: false,
            middle: (((CORNER + x) * 8) as f32, ((CORNER + y) * 8) as f32),
            half: p.block.size() as f32 * 8.0 / 2.0,
            angle: p.rot as f32 * 90.0,
            front: places.iter().position(covers).unwrap_or(NO),
            starved: 0,
        })
    }
    pub fn takes(&self, item: u8) -> bool {
        self.plan.takes.iter().any(|t| t.0 == item) && self.items[item as usize] < self.kind.room(item)
    }
    /// `hasUpgrade`
    fn upgrades(&self, unit: u8) -> bool {
        unit != NO_UNIT && !self.kind.factory() && unit % 5 == self.kind.step
    }
    /// `updatePayload`
    fn place(&mut self) {
        self.put = (self.middle.0 + self.at.0, self.middle.1 + self.at.1);
        self.faces = self.turned;
    }
    pub fn state(&self, key: bool, out: &mut Vec<u32>) {
        out.extend([self.progress.to_bits(), self.unit as i8 as u32, self.constructing as u32]);
        if self.unit != NO_UNIT || !key {
            out.extend([self.at.0, self.at.1].map(f32::to_bits));
        }
        out.push(self.turned.to_bits());
        if self.unit != NO_UNIT && (key || self.put != (0.0, 0.0)) {
            out.extend([self.put.0, self.put.1, self.faces].map(f32::to_bits));
        }
    }
}

impl World {
    /// `update` of a UnitFactoryBuild or ReconstructorBuild
    pub(crate) fn shop(&mut self, me: usize, s: usize) {
        let pace = self.pace(me);
        let on = self.power_on && self.info[me].powered;
        let m = &mut self.shops[s];
        // updateConsumption
        let should = if m.kind.factory() { m.unit == NO_UNIT } else { m.constructing };
        let full = m.plan.takes.iter().all(|&(i, n)| m.items[i as usize] >= n);
        let mut works = (should && on && full) as u32 as f32;
        if let (Some((l, n)), true) = (m.kind.drinks, works > 0.0) {
            let (t, l) = (&mut self.tanks[self.info[me].tank], l as usize - ITEMS);
            works = (t.amount[l] / (n * pace)).min(1.0);
            if works > 0.0 {
                t.remove(l, n * (works * pace));
            }
        }
        if should && works < 1.0 {
            m.starved += 1;
        }
        let gain = works * pace;
        if m.kind.factory() {
            if works > 0.0 {
                m.progress += gain;
            }
            self.move_out(me, s, pace);
            let m = &mut self.shops[s];
            if m.unit != NO_UNIT {
                m.progress = 0.0;
                return;
            }
            if m.progress >= m.plan.time {
                m.progress %= 1.0;
                m.unit = m.plan.unit;
                m.at = (0.0, 0.0);
                (m.put, m.faces) = ((0.0, 0.0), 0.0);
                m.plan.takes.iter().for_each(|&(i, n)| m.items[i as usize] -= n);
            }
            m.progress = m.progress.max(0.0).min(m.plan.time);
            return;
        }
        m.constructing = m.upgrades(m.unit);
        if m.unit == NO_UNIT {
            return;
        }
        if !m.constructing {
            return self.move_out(me, s, pace);
        }
        // moveInPayload
        m.place();
        m.turned = toward(m.turned, m.angle, 3.0 * pace);
        m.at = approach(m.at, (0.0, 0.0), 0.7 * pace);
        if m.at.0 * m.at.0 + m.at.1 * m.at.1 < 0.01 {
            if works > 0.0 {
                m.progress += gain;
            }
            if m.progress >= m.plan.time {
                m.unit += 1;
                (m.put, m.faces) = ((0.0, 0.0), 0.0);
                m.progress %= 1.0;
                m.plan.takes.iter().for_each(|&(i, n)| m.items[i as usize] -= n.min(m.items[i as usize]));
            }
        }
    }

    fn move_out(&mut self, me: usize, s: usize, pace: f32) {
        let m = &mut self.shops[s];
        if m.unit == NO_UNIT {
            return;
        }
        m.place();
        let end = trns(m.angle, m.half);
        m.turned = toward(m.turned, m.angle, 3.0 * pace);
        m.at = approach(m.at, end, 0.7 * pace);
        let (dx, dy) = (m.at.0 - end.0, m.at.1 - end.1);
        if dx * dx + dy * dy >= 0.001 * 0.001 {
            return;
        }
        m.at = (m.at.0.max(-m.half).min(m.half), m.at.1.max(-m.half).min(m.half));
        let (unit, front, put, faces, from) = (m.unit, m.front, m.put, m.faces, m.middle);
        let plant = front != NO && self.info[front].block.plant().is_some();
        if plant {
            // acceptPayload, handlePayload
            let slot = self.info[front].slot;
            let to = &mut self.shops[slot];
            let (dx, dy) = (from.0 - to.middle.0, from.1 - to.middle.1);
            let side = if dx.abs() > dy.abs() { if dx > 0.0 { 0 } else { 2 } } else if dy > 0.0 { 1 } else { 3 };
            if front == me || to.unit != NO_UNIT || side == self.info[front].rot || !to.upgrades(unit) {
                return;
            }
            to.unit = unit;
            to.at = (put.0 - to.middle.0, put.1 - to.middle.1);
            to.turned = faces;
            to.place();
            self.shops[s].unit = NO_UNIT;
        } else if front == NO || !self.info[front].block.solid() {
            // dumpPayload: a little forward. UnitPayload.dump: not while it looks at a solid block
            let (small, ahead) = (trns(faces, 0.1), trns(faces, 1.0));
            let moved = (put.0 + small.0, put.1 + small.1);
            let tile = |x: f32| (x / 8.0 + 0.5).floor() as i32 - CORNER;
            let (x, y) = (tile(moved.0 + ahead.0), tile(moved.1 + ahead.1));
            let hit = |r: &(i32, i32, i32)| (r.0..r.0 + r.2).contains(&x) && (r.1..r.1 + r.2).contains(&y);
            if stops(unit) && self.rects.iter().position(hit).is_some_and(|b| self.info[b].block.solid()) {
                self.shops[s].put = (moved.0 - small.0, moved.1 - small.1);
                return;
            }
            let m = &mut self.shops[s];
            (m.unit, m.progress) = (NO_UNIT, 0.0);
            self.born[unit as usize] += 1;
        }
    }

    /// How many units of each kind have left the print, in the order of `UNITS`.
    pub fn units(&self) -> &[u64] {
        &self.born
    }
    /// Ticks that each factory and reconstructor stood still for want of items, liquid or power.
    pub fn starved(&self) -> Vec<u64> {
        self.shops.iter().map(|m| m.starved).collect()
    }
    /// Starts a machine in the middle of a unit.
    pub fn advance(&mut self, b: usize, progress: f32) {
        self.shops[self.info[b].slot].progress = progress;
    }
    /// Puts a new unit into an empty machine.
    pub fn insert(&mut self, b: usize, unit: u8) {
        self.shops[self.info[b].slot].unit = unit;
    }
    pub fn inside(&self, b: usize) -> Option<u8> {
        self.info[b].block.plant().map(|_| self.shops[self.info[b].slot].unit).filter(|&u| u != NO_UNIT)
    }
    pub fn progress(&self, b: usize) -> Option<f32> {
        self.info[b].block.plant().map(|_| self.shops[self.info[b].slot].progress)
    }
}
