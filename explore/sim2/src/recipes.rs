//! What each crafter takes and makes. Numbers from Mindustry v160.9, core/src/mindustry/content/Blocks.java; the lines
//! are given with each. What isn't set there comes from world/Block.java (itemCapacity 10) and
//! world/blocks/production/GenericCrafter.java (craftTime 80).
use crate::*;

/// A block of the class GenericCrafter.
#[derive(Debug, PartialEq)]
pub struct Recipe {
    /// Items and how many a craft uses.
    pub takes: &'static [(u8, u16)],
    pub makes: &'static [(u8, u16)],
    /// `craftTime`, in ticks.
    pub time: u32,
    /// `itemCapacity`: how many of each item it holds.
    pub capacity: u16,
    /// `consumePower`, a tick; 0 needs none.
    pub power: f32,
}

const fn recipe(takes: &'static [(u8, u16)], makes: &'static [(u8, u16)], time: u32, capacity: u16, power: f32) -> Recipe {
    Recipe { takes, makes, time, capacity, power }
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

impl Recipe {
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
}

/// What a set of crafters is there for: what one makes and none takes. All they make if they take all of it.
pub fn products(blocks: impl Iterator<Item = Block> + Clone) -> Vec<u8> {
    let all = blocks.filter_map(|b| b.recipe());
    let made = ORDER.iter().copied().filter(|&i| all.clone().any(|r| r.gives(i) > 0)).collect::<Vec<u8>>();
    let ends: Vec<u8> = made.iter().copied().filter(|&i| all.clone().all(|r| r.needs(i) == 0)).collect();
    if ends.is_empty() { made } else { ends }
}
