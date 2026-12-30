//! What each crafter takes and makes. Numbers from Mindustry v160.9, core/src/mindustry/content/Blocks.java; the lines
//! are given with each. What isn't set there comes from world/Block.java (itemCapacity 10) and
//! world/blocks/production/GenericCrafter.java (craftTime 80).
use crate::*;

/// A block of the class GenericCrafter, or a Separator.
#[derive(Debug, PartialEq)]
pub struct Recipe {
    /// Items and how many a craft uses.
    pub takes: &'static [(u8, u16)],
    pub makes: &'static [(u8, u16)],
    /// `results` of a Separator: each craft makes one item, drawn with these weights.
    pub draws: &'static [(u8, u16)],
    /// `craftTime`, in ticks.
    pub time: u32,
    /// `itemCapacity`: how many of each item it holds.
    pub capacity: u16,
    /// `consumePower`, a tick; 0 needs none.
    pub power: f32,
    /// A liquid it uses or makes all the time while it works, and how much a tick.
    pub drinks: Option<(u8, f32)>,
    pub pours: Option<(u8, f32)>,
    /// `liquidCapacity`; 0 without liquids.
    pub tank: f32,
}

const fn recipe(takes: &'static [(u8, u16)], makes: &'static [(u8, u16)], time: u32, capacity: u16, power: f32) -> Recipe {
    Recipe { takes, makes, draws: &[], time, capacity, power, drinks: None, pours: None, tank: 0.0 }
}

pub static SMELTER: Recipe = recipe(&[(SAND, 2), (COAL, 1)], &[(SILICON, 1)], 40, 10, 0.5); // 1070
pub static PRESS: Recipe = recipe(&[(COAL, 2)], &[(GRAPHITE, 1)], 90, 10, 0.0); // 1041
pub static KILN: Recipe = recipe(&[(LEAD, 1), (SAND, 1)], &[(METAGLASS, 1)], 30, 10, 0.6); // 1105
pub static PYRATITE_MIXER: Recipe = recipe(&[(COAL, 1), (LEAD, 2), (SAND, 2)], &[(PYRATITE, 1)], 80, 10, 0.2); // 1191
pub static BLAST_MIXER: Recipe = recipe(&[(PYRATITE, 1), (SPORE, 1)], &[(BLAST, 1)], 80, 10, 0.4); // 1206
pub static PULVERIZER: Recipe = recipe(&[(SCRAP, 1)], &[(SAND, 1)], 40, 10, 0.5); // 1295
pub static WEAVER: Recipe = recipe(&[(THORIUM, 4), (SAND, 10)], &[(PHASE, 1)], 120, 30, 5.0); // 1138
pub static SURGE_SMELTER: Recipe = recipe(&[(COPPER, 3), (LEAD, 4), (TITANIUM, 2), (SILICON, 3)], &[(SURGE, 1)], 75, 20, 4.0); // 1156
/// An AttributeCrafter: on heat vents and hot rock it is faster and makes more. This is one on cold ground.
pub static CRUCIBLE: Recipe = recipe(&[(COAL, 4), (SAND, 6), (PYRATITE, 1)], &[(SILICON, 8)], 90, 30, 4.0); // 1086

pub static MULTI_PRESS: Recipe = Recipe { drinks: Some((WATER, 0.1)), tank: 60.0, ..recipe(&[(COAL, 3)], &[(GRAPHITE, 2)], 30, 20, 1.8) }; // 1053
pub static COMPRESSOR: Recipe = Recipe { drinks: Some((OIL, 0.25)), tank: 60.0, ..recipe(&[(TITANIUM, 2)], &[(PLASTANIUM, 1)], 60, 10, 3.0) }; // 1120
pub static CRYOFLUID_MIXER: Recipe = Recipe { drinks: Some((WATER, 12.0 / 60.0)), pours: Some((CRYOFLUID, 12.0 / 60.0)), tank: 36.0, ..recipe(&[(TITANIUM, 1)], &[], 120, 10, 1.0) }; // 1170
pub static MELTER: Recipe = Recipe { pours: Some((SLAG, 12.0 / 60.0)), tank: 10.0, ..recipe(&[(SCRAP, 1)], &[], 10, 10, 1.0) }; // 1220
pub static SPORE_PRESS: Recipe = Recipe { pours: Some((OIL, 18.0 / 60.0)), tank: 60.0, ..recipe(&[(SPORE, 1)], &[], 20, 10, 0.7) }; // 1271
pub static CENTRIFUGE: Recipe = Recipe { drinks: Some((OIL, 0.1)), tank: 60.0, ..recipe(&[], &[(COAL, 1)], 30, 10, 0.7) }; // 1313
/// Faster on moss and the like; this is one on plain ground.
pub static CULTIVATOR: Recipe = Recipe { drinks: Some((WATER, 18.0 / 60.0)), tank: 80.0, ..recipe(&[], &[(SPORE, 1)], 100, 10, 80.0 / 60.0) }; // 2952

pub static SEPARATOR: Recipe = Recipe { draws: &[(COPPER, 5), (LEAD, 3), (GRAPHITE, 2), (TITANIUM, 2)], drinks: Some((SLAG, 4.0 / 60.0)), tank: 40.0, ..recipe(&[], &[], 35, 10, 1.1) }; // 1233
pub static DISASSEMBLER: Recipe = Recipe { draws: &[(SAND, 2), (GRAPHITE, 1), (TITANIUM, 1), (THORIUM, 1)], drinks: Some((SLAG, 0.12)), tank: 72.0, ..recipe(&[(SCRAP, 1)], &[], 15, 20, 4.0) }; // 1251

/// `Mathf.randomSeed(seed, 0, max)` with arc's Rand.
pub fn draw(seed: i32, max: i32) -> i32 {
    fn murmur(mut x: u64) -> u64 {
        x ^= x >> 33;
        x = x.wrapping_mul(-49064778989728563i64 as u64);
        x ^= x >> 33;
        x = x.wrapping_mul(-4265267296055464877i64 as u64);
        x ^ x >> 33
    }
    let mut a = murmur(if seed == 0 { i64::MIN as u64 } else { seed as i64 as u64 });
    let mut b = murmur(a);
    let mut next = || {
        let (mut s, t) = (a, b);
        a = t;
        s ^= s << 23;
        b = s ^ t ^ s >> 17 ^ t >> 26;
        b.wrapping_add(t)
    };
    if max > 0 && max & (max - 1) == 0 {
        next();
    }
    let n = max as i64 + 1;
    loop {
        let bits = (next() >> 1) as i64;
        let value = bits % n;
        if bits.wrapping_sub(value).wrapping_add(n - 1) >= 0 {
            return value as i32;
        }
    }
}

impl Recipe {
    /// The item a Separator makes with this seed.
    pub fn drawn(&self, seed: i32) -> u8 {
        let mut i = draw(seed, self.draws.iter().map(|d| d.1 as i32).sum::<i32>() - 1);
        self.draws.iter().find(|d| { i -= d.1 as i32; i < 0 }).unwrap().0
    }
    /// How many of `item` a craft makes, on average.
    pub fn share(&self, item: u8) -> f64 {
        let all: u16 = self.draws.iter().map(|d| d.1).sum();
        self.draws.iter().find(|d| d.0 == item).map_or(self.gives(item) as f64, |d| d.1 as f64 / all as f64)
    }

    /// Crafts a second at full speed.
    pub fn speed(&self) -> f64 {
        60.0 / self.time as f64
    }
    /// How many of `item` a craft uses.
    pub fn needs(&self, item: u8) -> u16 {
        self.takes.iter().find(|t| t.0 == item).map_or(0, |t| t.1)
    }
    pub fn gives(&self, item: u8) -> u16 {
        self.makes.iter().find(|t| t.0 == item).map_or(0, |t| t.1)
    }
    /// How much of an item or liquid it uses and makes a second.
    pub fn takes_in(&self, x: u8) -> f64 {
        self.needs(x) as f64 * self.speed() + self.drinks.filter(|d| d.0 == x).map_or(0.0, |d| a_second(d.1))
    }
    pub fn gives_out(&self, x: u8) -> f64 {
        self.share(x) * self.speed() + self.pours.filter(|d| d.0 == x).map_or(0.0, |d| a_second(d.1))
    }
    /// `outputsItems()`
    pub fn outputs_items(&self) -> bool {
        !self.makes.is_empty() || !self.draws.is_empty()
    }
}

/// Without the float's rounding.
fn a_second(tick: f32) -> f64 {
    (tick as f64 * 60e4).round() / 1e4
}

/// What a set of crafters is there for: what one makes and none takes. All they make if they take all of it.
pub fn products(blocks: impl Iterator<Item = Block> + Clone) -> Vec<u8> {
    let all = blocks.filter_map(|b| b.recipe());
    let made = ORDER.into_iter().chain(WATER..STUFF as u8).filter(|&i| all.clone().any(|r| r.gives_out(i) > 0.0)).collect::<Vec<u8>>();
    let ends: Vec<u8> = made.iter().copied().filter(|&i| all.clone().all(|r| r.takes_in(i) == 0.0)).collect();
    if ends.is_empty() { made } else { ends }
}
