//! A tick simulator for prints of Serpulo's distribution blocks, silicon smelters and power nodes.
//! It restates Mindustry v160.9 with a tick length of 1; model/BLOCKS.md has the rules and says
//! which of them were compared with the game. No dependencies.
//!
//! ```no_run
//! let print = sim2::print::Print::parse(&std::fs::read_to_string("print.json").unwrap()).unwrap();
//! let mut world = print.world(&sim2::Options::default()).unwrap();
//! for _ in 0..72000 { world.tick(); }
//! println!("{} silicon", world.delivered(sim2::SILICON));
//! ```
pub mod drift;
mod driver;
pub mod json;
pub mod orders;
pub mod print;
mod stack;
mod world;

pub use world::*;

/// Items, in the game's id order. `OTHER` is any item that never occurs in a print.
pub const LEAD: u8 = 0;
pub const SAND: u8 = 1;
pub const COAL: u8 = 2;
pub const SILICON: u8 = 3;
pub const PYRATITE: u8 = 4;
pub const OTHER: u8 = 5;
/// How many items the game may move here, without `OTHER`.
pub const KINDS: usize = 5;
pub const NO_ITEM: u8 = 255;

/// East, north, west, south.
pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Block {
    Smelter,
    Mixer,
    Conveyor,
    Titanium,
    Armored,
    Plastanium,
    Junction,
    Bridge,
    Phase,
    Sorter,
    InvertedSorter,
    Router,
    Distributor,
    Overflow,
    Underflow,
    Unloader,
    MassDriver,
    Node,
    BigNode,
    /// The test's own item sink. Not part of a print.
    Void,
}
use Block::*;

impl Block {
    pub const ALL: [Block; 20] = [
        Smelter, Mixer, BigNode, Conveyor, Titanium, Armored, Plastanium, Junction, Bridge, Phase, Sorter, InvertedSorter, Router,
        Distributor, Overflow, Underflow, Unloader, MassDriver, Node, Void,
    ];
    pub fn name(self) -> &'static str {
        match self {
            Smelter => "silicon-smelter",
            Mixer => "pyratite-mixer",
            BigNode => "power-node-large",
            Conveyor => "conveyor",
            Titanium => "titanium-conveyor",
            Armored => "armored-conveyor",
            Plastanium => "plastanium-conveyor",
            Junction => "junction",
            Bridge => "bridge-conveyor",
            Phase => "phase-conveyor",
            Sorter => "sorter",
            InvertedSorter => "inverted-sorter",
            Router => "router",
            Distributor => "distributor",
            Overflow => "overflow-gate",
            Underflow => "underflow-gate",
            Unloader => "unloader",
            MassDriver => "mass-driver",
            Node => "power-node",
            Void => "item-void",
        }
    }
    pub fn parse(name: &str) -> Option<Block> {
        Block::ALL.into_iter().find(|b| b.name() == name)
    }
    pub fn size(self) -> i32 {
        match self {
            Smelter | Mixer | Distributor | BigNode => 2,
            MassDriver => 3,
            _ => 1,
        }
    }
    /// Sum of the build items, from Blocks.java.
    pub fn cost(self) -> u32 {
        match self {
            Smelter => 55,
            Mixer => 75,
            BigNode => 18,
            Conveyor => 1,
            Titanium | Armored | Plastanium | Junction | Router => 3,
            Bridge => 12,
            Phase => 32,
            Sorter | InvertedSorter => 4,
            Distributor => 8,
            Overflow | Underflow => 6,
            Unloader => 55,
            MassDriver => 375, // 125 titanium, 75 silicon, 125 lead, 50 thorium
            Node => 8,
            Void => 0,
        }
    }
    /// A `GenericCrafter`; `recipe` says what it makes.
    pub fn crafts(self) -> bool {
        matches!(self, Smelter | Mixer)
    }
    pub fn recipe(self) -> &'static Recipe {
        match self {
            Smelter => &SILICON_SMELTER,
            Mixer => &PYRATITE_MIXER,
            _ => panic!("{} makes nothing", self.name()),
        }
    }
    pub fn is_node(self) -> bool {
        matches!(self, Node | BigNode)
    }
    /// A power node's range in tiles, and its most links.
    pub fn laser(self) -> (i32, usize) {
        if self == BigNode { (15, 15) } else { (6, 10) }
    }
    /// `instanceof Conveyor`: plastanium is not one.
    pub fn is_belt(self) -> bool {
        matches!(self, Conveyor | Titanium | Armored)
    }
    /// `block.rotate`
    pub fn rotates(self) -> bool {
        self.is_belt() || self == Plastanium
    }
    /// `block.instantTransfer`: passes items on within the call, holds none.
    pub fn instant(self) -> bool {
        matches!(self, Sorter | InvertedSorter | Overflow | Underflow)
    }
    pub fn uses_power(self) -> bool {
        self.crafts() || matches!(self, Phase | MassDriver)
    }
    /// Whether the block has a place in the game's update list. The others only react.
    pub fn updates(self) -> bool {
        !self.instant() && !self.is_node()
    }
    /// `block.outputsItems()`, which only decides how plastanium conveyors connect.
    pub fn outputs_items(self) -> bool {
        !matches!(self, Node | BigNode | Void)
    }
    /// `block.itemCapacity`
    pub fn capacity(self) -> u32 {
        match self {
            Conveyor | Titanium | Armored => 3,
            Router | Distributor => 1,
            MassDriver => 120,
            Overflow | Underflow | Unloader => 0,
            _ => 10,
        }
    }
}

/// What a crafter uses and makes, from explore/facts/facts.json.
pub struct Recipe {
    pub uses: [u32; KINDS],
    pub makes: u8,
    /// `craftTime` in ticks.
    pub ticks: u32,
}
const SILICON_SMELTER: Recipe = Recipe { uses: [0, 2, 1, 0, 0], makes: SILICON, ticks: 40 };
const PYRATITE_MIXER: Recipe = Recipe { uses: [2, 2, 1, 0, 0], makes: PYRATITE, ticks: 80 };
impl Recipe {
    pub fn takes(&self, item: u8) -> bool {
        self.uses.get(item as usize).is_some_and(|&n| n > 0)
    }
    /// Crafts a second.
    pub fn rate(&self) -> f64 {
        60.0 / self.ticks as f64
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Timing {
    /// The game's float rounding: 1/40 per craft tick, 60/11 per unloader step.
    Float,
    /// Exactly `craftTime` ticks a craft and 11 unloader steps in 60 ticks. States repeat, so `forever` works.
    Nominal,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum FeedCount {
    /// Sim.java's float counter.
    Float,
    /// The exact rate, to 1e-6 items/s.
    Exact,
    /// Any arrivals the law of model/AnySupply.bend allows, chosen at random: an inlet brings one item
    /// or none in a tick, late, early, in floods or in between, but in every stretch in which its
    /// backlog (5 items at most) isn't full at least the rate, rounded down.
    Uneven(u64),
}

/// The order of each building's neighbors. The game orders those placed before it by identity
/// hash, so a print should work with every order.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Neighbors {
    Placed,
    Reversed,
    Shuffled(u64),
}

/// What each unloader's "last used" counters start with. The game reuses pooled entries without
/// clearing them, so a print should work with any.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Counters {
    Zero,
    /// Small, equal, large and nearly wrapping ones.
    Random(u64),
}

/// How the test supplies an inlet.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Via {
    /// Sim.java's way: the feed puts items straight on the inlet belt.
    Direct,
    /// Through two more titanium conveyors outside if they fit, or an outside phase conveyor for a phase inlet.
    Belt,
}

#[derive(Clone, Debug)]
pub struct Options {
    pub timing: Timing,
    pub feed: FeedCount,
    pub neighbors: Neighbors,
    pub via: Via,
    /// Multiplies every inlet rate.
    pub supply: f64,
    /// The same for each item alone.
    pub extra: [f64; KINDS],
    pub counters: Counters,
    /// `Time.time` before the first tick. It is a 32-bit float: from 2^24 ticks (78 hours) on it only
    /// counts in twos, from 2^25 in fours, and timers get coarser. `Nominal` has an exact clock.
    pub clock: i64,
    /// Power is on in the first tick already, as in the running game (Sim.java starts one tick later).
    pub power_first: bool,
    /// A clock that never gets coarser, also with `Float`.
    pub exact_clock: bool,
}
impl Options {
    /// The rate of a feed, with `supply` and `extra`.
    pub fn rate(&self, item: u8, rate: f64) -> f64 {
        rate * self.supply * self.extra.get(item as usize).unwrap_or(&1.0)
    }
}
impl Default for Options {
    fn default() -> Self {
        Options {
            timing: Timing::Float,
            feed: FeedCount::Exact,
            neighbors: Neighbors::Placed,
            via: Via::Direct,
            supply: 1.0,
            extra: [1.0; KINDS],
            counters: Counters::Zero,
            clock: 0,
            power_first: false,
            exact_clock: false,
        }
    }
}

pub(crate) struct Rng(pub u64);
impl Rng {
    pub fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    pub fn below(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }
}

pub(crate) fn shuffle<T>(v: &mut [T], order: Neighbors, rng: &mut Rng) {
    match order {
        Neighbors::Placed => {}
        Neighbors::Reversed => v.reverse(),
        Neighbors::Shuffled(_) => (1..v.len()).rev().for_each(|i| v.swap(i, rng.below(i + 1))),
    }
}
