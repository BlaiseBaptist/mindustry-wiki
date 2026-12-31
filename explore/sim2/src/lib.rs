//! A tick simulator for prints of Serpulo's distribution blocks, crafters and power nodes.
//! It restates Mindustry v160.9 with a tick length of 1; model/BLOCKS.md has the rules and says
//! which of them were compared with the game. No dependencies.
//!
//! ```no_run
//! let print = sim2::print::Print::parse(&std::fs::read_to_string("print.json").unwrap()).unwrap();
//! let mut world = print.world(&sim2::Options::default()).unwrap();
//! for _ in 0..72000 { world.tick(); }
//! println!("{} silicon", world.delivered(sim2::SILICON));
//! ```
pub mod boost;
pub mod lumps;
pub mod units;
pub mod adversary;
pub mod drift;
mod driver;
pub mod json;
pub mod orders;
pub mod print;
pub mod recipes;
pub mod split;
mod stack;
mod fluid;
mod world;

pub use world::*;

/// Items. These numbers are the simulator's own; wherever the game goes through items by id, it is in `ORDER`.
pub const SAND: u8 = 0;
pub const COAL: u8 = 1;
pub const SILICON: u8 = 2;
pub const COPPER: u8 = 3;
pub const LEAD: u8 = 4;
pub const METAGLASS: u8 = 5;
pub const GRAPHITE: u8 = 6;
pub const TITANIUM: u8 = 7;
pub const THORIUM: u8 = 8;
pub const SCRAP: u8 = 9;
pub const PLASTANIUM: u8 = 10;
pub const PHASE: u8 = 11;
pub const SURGE: u8 = 12;
pub const SPORE: u8 = 13;
pub const BLAST: u8 = 14;
pub const PYRATITE: u8 = 15;
/// How many items there are.
pub const ITEMS: usize = 16;
/// Liquids have the numbers after the items, in the game's order.
pub const LIQUIDS: usize = 4;
pub const STUFF: usize = ITEMS + LIQUIDS;
pub const WATER: u8 = 16;
pub const SLAG: u8 = 17;
pub const OIL: u8 = 18;
pub const CRYOFLUID: u8 = 19;
/// An item that never occurs in a print of smelters alone.
pub const OTHER: u8 = COPPER;
pub const NO_ITEM: u8 = 255;
/// Items by the game's id (content/Items.java, 16 to 100).
pub const ORDER: [u8; ITEMS] = [COPPER, LEAD, METAGLASS, GRAPHITE, SAND, COAL, TITANIUM, THORIUM, SCRAP, SILICON, PLASTANIUM, PHASE, SURGE, SPORE, BLAST, PYRATITE];
/// Their names in the game, by our number.
pub const NAMES: [&str; STUFF] = ["sand", "coal", "silicon", "copper", "lead", "metaglass", "graphite", "titanium", "thorium", "scrap", "plastanium", "phase-fabric", "surge-alloy", "spore-pod", "blast-compound", "pyratite", "water", "slag", "oil", "cryofluid"];

/// East, north, west, south.
pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Block {
    Smelter,
    Press,
    Kiln,
    PyratiteMixer,
    BlastMixer,
    Pulverizer,
    Weaver,
    SurgeSmelter,
    Crucible,
    MultiPress,
    /// Plastanium compressor.
    Compressor,
    CryofluidMixer,
    Melter,
    SporePress,
    /// Coal centrifuge.
    Centrifuge,
    Cultivator,
    Separator,
    Disassembler,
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
    /// Container and vault, not joined to a core.
    Container,
    Vault,
    Node,
    LargeNode,
    Conduit,
    PulseConduit,
    PlatedConduit,
    LiquidRouter,
    LiquidContainer,
    LiquidTank,
    LiquidJunction,
    BridgeConduit,
    PhaseConduit,
    WaterExtractor,
    Projector,
    Dome,
    GroundFactory,
    AirFactory,
    NavalFactory,
    Additive,
    Multiplicative,
    Exponential,
    Tetrative,
    /// The test's own item sink, and the one for liquids. Not part of a print.
    Void,
    Drain,
}
use Block::*;

/// Every unit factory and reconstructor, as a pattern.
#[macro_export]
macro_rules! plant {
    () => {
        Block::GroundFactory | Block::AirFactory | Block::NavalFactory | Block::Additive | Block::Multiplicative | Block::Exponential | Block::Tetrative
    };
}

/// Every block of the classes GenericCrafter and Separator, as a pattern.
#[macro_export]
macro_rules! crafter {
    () => {
        Block::Smelter | Block::Press | Block::Kiln | Block::PyratiteMixer | Block::BlastMixer | Block::Pulverizer | Block::Weaver | Block::SurgeSmelter | Block::Crucible
        | Block::MultiPress | Block::Compressor | Block::CryofluidMixer | Block::Melter | Block::SporePress | Block::Centrifuge | Block::Cultivator
        | Block::Separator | Block::Disassembler
    };
}

impl Block {
    pub const ALL: [Block; 58] = [
        Smelter, Press, Kiln, PyratiteMixer, BlastMixer, Pulverizer, Weaver, SurgeSmelter, Crucible,
        MultiPress, Compressor, CryofluidMixer, Melter, SporePress, Centrifuge, Cultivator, Separator, Disassembler,
        Conveyor, Titanium, Armored, Plastanium, Junction, Bridge, Phase, Sorter, InvertedSorter, Router,
        Distributor, Overflow, Underflow, Unloader, MassDriver, Container, Vault, Node, LargeNode,
        Conduit, PulseConduit, PlatedConduit, LiquidRouter, LiquidContainer, LiquidTank, LiquidJunction, BridgeConduit, PhaseConduit, WaterExtractor, Projector, Dome,
        GroundFactory, AirFactory, NavalFactory, Additive, Multiplicative, Exponential, Tetrative,
        Void, Drain,
    ];
    pub fn name(self) -> &'static str {
        match self {
            Smelter => "silicon-smelter",
            Press => "graphite-press",
            Kiln => "kiln",
            PyratiteMixer => "pyratite-mixer",
            BlastMixer => "blast-mixer",
            Pulverizer => "pulverizer",
            Weaver => "phase-weaver",
            SurgeSmelter => "surge-smelter",
            Crucible => "silicon-crucible",
            MultiPress => "multi-press",
            Compressor => "plastanium-compressor",
            CryofluidMixer => "cryofluid-mixer",
            Melter => "melter",
            SporePress => "spore-press",
            Centrifuge => "coal-centrifuge",
            Cultivator => "cultivator",
            Separator => "separator",
            Disassembler => "disassembler",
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
            Container => "container",
            Vault => "vault",
            Node => "power-node",
            LargeNode => "power-node-large",
            Conduit => "conduit",
            PulseConduit => "pulse-conduit",
            PlatedConduit => "plated-conduit",
            LiquidRouter => "liquid-router",
            LiquidContainer => "liquid-container",
            LiquidTank => "liquid-tank",
            LiquidJunction => "liquid-junction",
            BridgeConduit => "bridge-conduit",
            PhaseConduit => "phase-conduit",
            WaterExtractor => "water-extractor",
            Projector => "overdrive-projector",
            Dome => "overdrive-dome",
            GroundFactory => "ground-factory",
            AirFactory => "air-factory",
            NavalFactory => "naval-factory",
            Additive => "additive-reconstructor",
            Multiplicative => "multiplicative-reconstructor",
            Exponential => "exponential-reconstructor",
            Tetrative => "tetrative-reconstructor",
            Void => "item-void",
            Drain => "liquid-void",
        }
    }
    pub fn parse(name: &str) -> Option<Block> {
        Block::ALL.into_iter().find(|b| b.name() == name)
    }
    pub fn size(self) -> i32 {
        match self {
            Smelter | Press | Kiln | PyratiteMixer | BlastMixer | Weaver | Distributor | Container | LargeNode => 2,
            Compressor | CryofluidMixer | SporePress | Centrifuge | Cultivator | Separator | LiquidContainer | WaterExtractor | Projector => 2,
            MultiPress | Disassembler | Dome | GroundFactory | AirFactory | NavalFactory | Additive | LiquidTank | SurgeSmelter | Crucible | MassDriver | Vault => 3,
            Multiplicative => 5,
            Exponential => 7,
            Tetrative => 9,
            _ => 1,
        }
    }
    /// Sum of the build items, from Blocks.java.
    pub fn cost(self) -> u32 {
        match self {
            Smelter => 55,
            Press => 105,
            Kiln => 120,
            PyratiteMixer => 75,
            BlastMixer => 50,
            Pulverizer => 55,
            Weaver => 325,
            SurgeSmelter => 230,
            Crucible => 295,
            MultiPress => 275,
            Compressor => 335,
            CryofluidMixer => 165,
            Melter => 110,
            SporePress => 65,
            Centrifuge => 90,
            Cultivator => 60,
            Separator => 55,
            Disassembler => 370,
            Conveyor => 1,
            Titanium | Armored | Plastanium | Junction | Router => 3,
            Bridge => 12,
            Phase => 32,
            Sorter | InvertedSorter => 4,
            Distributor => 8,
            Overflow | Underflow => 6,
            Unloader => 55,
            MassDriver => 375, // 125 titanium, 75 silicon, 125 lead, 50 thorium
            Container => 100,
            Vault => 375, // 250 titanium, 125 thorium
            Node => 8,
            LargeNode => 18,
            Conduit => 1,
            PulseConduit => 3,
            PlatedConduit => 4,
            LiquidRouter => 6,
            LiquidContainer => 25,
            LiquidTank => 70,
            LiquidJunction | BridgeConduit => 12,
            PhaseConduit => 42,
            WaterExtractor => 120,
            Projector => 280,
            Dome => 660,
            GroundFactory => 250,
            AirFactory => 190,
            NavalFactory => 400,
            Additive => 410,
            Multiplicative => 2100,
            Exponential => 6800,
            Tetrative => 10000,
            Void | Drain => 0,
        }
    }
    /// `instanceof Conveyor`: plastanium is not one.
    pub fn is_belt(self) -> bool {
        matches!(self, Conveyor | Titanium | Armored)
    }
    /// `block.rotate`
    pub fn rotates(self) -> bool {
        self.is_belt() || self == Plastanium || self.is_conduit()
    }
    /// `block.instantTransfer`: passes items on within the call, holds none.
    pub fn instant(self) -> bool {
        matches!(self, Sorter | InvertedSorter | Overflow | Underflow)
    }
    pub fn uses_power(self) -> bool {
        matches!(self, Phase | MassDriver | PhaseConduit | WaterExtractor | Projector | Dome) || self.plant().is_some() || self.recipe().is_some_and(|r| r.power > 0.0)
    }
    pub fn recipe(self) -> Option<&'static recipes::Recipe> {
        Some(match self {
            Smelter => &recipes::SMELTER,
            Press => &recipes::PRESS,
            Kiln => &recipes::KILN,
            PyratiteMixer => &recipes::PYRATITE_MIXER,
            BlastMixer => &recipes::BLAST_MIXER,
            Pulverizer => &recipes::PULVERIZER,
            Weaver => &recipes::WEAVER,
            SurgeSmelter => &recipes::SURGE_SMELTER,
            Crucible => &recipes::CRUCIBLE,
            MultiPress => &recipes::MULTI_PRESS,
            Compressor => &recipes::COMPRESSOR,
            CryofluidMixer => &recipes::CRYOFLUID_MIXER,
            Melter => &recipes::MELTER,
            SporePress => &recipes::SPORE_PRESS,
            Centrifuge => &recipes::CENTRIFUGE,
            Cultivator => &recipes::CULTIVATOR,
            Separator => &recipes::SEPARATOR,
            Disassembler => &recipes::DISASSEMBLER,
            _ => return None,
        })
    }
    pub fn booster(self) -> Option<&'static boost::Boost> {
        match self {
            Projector => Some(&boost::PROJECTOR),
            Dome => Some(&boost::DOME),
            _ => None,
        }
    }
    pub fn plant(self) -> Option<&'static units::Plant> {
        Some(match self {
            GroundFactory => &units::GROUND,
            AirFactory => &units::AIR,
            NavalFactory => &units::NAVAL,
            Additive => &units::ADDITIVE,
            Multiplicative => &units::MULTIPLICATIVE,
            Exponential => &units::EXPONENTIAL,
            Tetrative => &units::TETRATIVE,
            _ => return None,
        })
    }
    /// The liquid it uses, and how much a tick.
    pub fn drinks(self) -> Option<(u8, f32)> {
        self.recipe().and_then(|r| r.drinks).or(self.plant().and_then(|p| p.drinks))
    }
    /// `block.solid`
    pub fn solid(self) -> bool {
        !self.is_belt() && !self.instant() && !self.is_conduit() && !matches!(self, Plastanium | Junction | Router | Distributor | LiquidRouter | LiquidJunction)
    }
    /// Whether a projector changes anything about it: `canOverdrive`, for a block that has updates.
    pub fn boosted(self) -> bool {
        self.updates() && !self.is_pipe() && !matches!(self, Projector | Dome | Drain)
    }
    /// Whether it uses this item or liquid.
    pub fn uses(self, x: u8) -> bool {
        self.recipe().is_some_and(|r| r.takes_in(x) > 0.0) || self.booster().is_some_and(|b| b.takes.iter().any(|t| t.0 == x))
            || self.plant().is_some_and(|p| p.room(x) > 0 || p.drinks.is_some_and(|d| d.0 == x))
    }
    pub fn crafts(self) -> bool {
        matches!(self, crafter!())
    }
    /// Container and vault: they take part only when others give or take.
    pub fn stores(self) -> bool {
        matches!(self, Container | Vault)
    }
    pub fn is_node(self) -> bool {
        matches!(self, Node | LargeNode)
    }
    /// `laserRange` in tiles and `maxNodes`.
    pub fn laser(self) -> (i32, usize) {
        if self == LargeNode { (15, 15) } else { (6, 10) }
    }
    /// Whether the block has a place in the game's update list. The others only react.
    pub fn updates(self) -> bool {
        !self.instant() && !self.is_node() && !self.stores() && self != LiquidJunction
    }
    /// `instanceof Conduit`
    pub fn is_conduit(self) -> bool {
        matches!(self, Conduit | PulseConduit | PlatedConduit)
    }
    /// Blocks that carry liquids and no items.
    pub fn is_pipe(self) -> bool {
        self.is_conduit() || matches!(self, LiquidRouter | LiquidContainer | LiquidTank | LiquidJunction | BridgeConduit | PhaseConduit)
    }
    /// `liquidCapacity` and `liquidPressure`, if it holds any.
    pub fn tank(self) -> Option<(f32, f32)> {
        Some(match self {
            Conduit => (20.0, 1.0),
            PulseConduit => (40.0, 1.025),
            PlatedConduit => (50.0, 1.025),
            LiquidRouter => (120.0, 1.0),
            LiquidContainer => (700.0, 1.0),
            LiquidTank => (1800.0, 1.0),
            BridgeConduit | PhaseConduit => (100.0, 1.0),
            WaterExtractor => (40.0, 1.0),
            Drain => (10000.0, 1.0),
            Exponential | Tetrative => (self.plant().unwrap().tank, 1.0),
            _ => return self.recipe().filter(|r| r.tank > 0.0).map(|r| (r.tank, 1.0)),
        })
    }
    /// `block.outputsItems()`, which only decides how plastanium conveyors connect.
    pub fn outputs_items(self) -> bool {
        !matches!(self, Node | LargeNode | Container | Vault | Void | WaterExtractor | Projector | Dome | GroundFactory | AirFactory | NavalFactory | Drain) && !self.is_pipe() && self.recipe().is_none_or(|r| r.outputs_items())
    }
    /// `block.itemCapacity`
    pub fn capacity(self) -> u32 {
        match self {
            Conveyor | Titanium | Armored => 3,
            Router | Distributor => 1,
            MassDriver => 120,
            Overflow | Underflow | Unloader => 0,
            Container => 300,
            Vault => 1000,
            _ => self.recipe().map_or(10, |r| r.capacity as u32),
        }
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Timing {
    /// The game's float rounding: 1/40 per craft tick, 60/11 per unloader step.
    Float,
    /// Exactly 40 ticks a craft and 11 unloader steps in 60 ticks. States repeat, so `forever` works.
    Nominal,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum FeedCount {
    /// Sim.java's float counter.
    Float,
    /// The exact rate, to 1e-6 items/s.
    Exact,
    /// 0 or 1 item a tick, as `World::bring` says, but at least floor(rate t) in every stretch of t ticks
    /// in which the backlog (at most 5 items) isn't full. See `adversary`.
    Pattern,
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
    /// The same for single items.
    pub extra: [f64; STUFF],
    pub counters: Counters,
    /// `Time.time` before the first tick. It is a 32-bit float: from 2^24 ticks (78 hours) on it only
    /// counts in twos, from 2^25 in fours, and timers get coarser. `Nominal` has an exact clock.
    pub clock: i64,
    /// Power is on in the first tick already, as in the running game (Sim.java starts one tick later).
    pub power_first: bool,
    /// A clock that never gets coarser, also with `Float`.
    pub exact_clock: bool,
    /// What separators draw: 0 is as in the game with the print's corner at tile 45,45 (it goes by the place on
    /// the map) and with empty projectors, any other number is another luck.
    pub luck: u64,
}
impl Options {
    /// The rate of a feed, with `supply` and `extra`.
    pub fn rate(&self, item: u8, rate: f64) -> f64 {
        rate * self.supply * self.extra[item as usize]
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
            extra: [1.0; STUFF],
            counters: Counters::Zero,
            clock: 0,
            power_first: false,
            exact_clock: false,
            luck: 0,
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
