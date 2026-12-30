//! The numbers of every block, from blocks.tsv, which game/Blocks.java writes from the game itself.
use std::collections::HashMap;
use std::sync::OnceLock;

pub const ITEMS: usize = 16;
pub const LIQUIDS: usize = 4;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Kind {
    Crafter, Extractor, Burner, Solar, Reactor, Impact, Battery, Node, Booster,
    Belt, Junction, Router, Sorter, Inverted, Overflow, Underflow, Unloader, Bridge, Phase,
    Conduit, LiquidRouter,
    /// The test's own: endless power, a load on the grid, an item sink.
    Mains, Load, Void,
}
use Kind::*;

#[derive(Clone, Debug)]
pub struct Def {
    pub name: String,
    pub kind: Kind,
    pub size: i32,
    pub cost: u32,
    pub item_cap: u32,
    pub liquid_cap: f32,
    pub boosted: bool,
    /// Has a power module; gives power; uses power (`outputsPower`, `consumesPower`).
    pub power: bool,
    pub gives: bool,
    pub uses: bool,
    /// Power a tick, or what it buffers.
    pub usage: Option<f32>,
    pub buffer: f32,
    pub input: Vec<(usize, u32)>,
    pub boost: Vec<(usize, u32)>,
    pub liquid: Option<(usize, f32)>,
    /// Which items it takes at all.
    pub takes: [bool; ITEMS],
    /// Of a burner without a fixed input: output with this fuel.
    pub fuel: Option<[f32; ITEMS]>,
    pub longer: [f32; ITEMS],
    pub has_longer: bool,
    pub out: Option<(usize, u32)>,
    pub pours: Option<(usize, f32)>,
    pub craft: f32,
    pub make: f32,
    pub burn: f32,
    pub speed: f32,
    pub range: f32,
    pub phase: f32,
    pub farther: f32,
    pub reload: f32,
    pub heating: f32,
    pub coolant: f32,
    pub hotter: f32,
    pub ambient: f32,
    pub warmup: f32,
    pub pressure: f32,
}
impl Def {
    /// How much of its power a burner makes with this item, and how long the item burns.
    pub fn worth(&self, item: usize) -> f32 { self.fuel.map_or(1.0, |f| f[item]) }
    pub fn burns(&self, item: usize) -> f32 { self.burn * if self.has_longer { self.longer[item] } else { 1.0 } }
    pub fn is_belt(&self) -> bool { self.kind == Belt }
    pub fn instant(&self) -> bool { matches!(self.kind, Sorter | Inverted | Overflow | Underflow) }
    pub fn rotates(&self) -> bool { matches!(self.kind, Belt | Conduit) }
    /// In the game's update list, even if it does nothing there: the list's order depends on it.
    pub fn updates(&self) -> bool { !self.instant() && !matches!(self.kind, Node | Mains | Battery) }
    /// A block of the distribution or liquid kind, which may stand at a port.
    pub fn carries(&self) -> bool {
        matches!(self.kind, Belt | Junction | Router | Sorter | Inverted | Overflow | Underflow | Unloader | Bridge | Phase | Conduit | LiquidRouter)
    }
}

pub struct Defs {
    pub all: Vec<Def>,
    names: HashMap<String, usize>,
    pub items: Vec<String>,
}

static DEFS: OnceLock<Defs> = OnceLock::new();
pub fn defs() -> &'static Defs { DEFS.get_or_init(Defs::load) }
pub fn def(i: usize) -> &'static Def { &defs().all[i] }
pub fn block(name: &str) -> usize { *defs().names.get(name).unwrap_or_else(|| panic!("unknown block {name}")) }
pub fn item(name: &str) -> usize { defs().items.iter().position(|i| i == name).unwrap_or_else(|| panic!("unknown item {name}")) }
/// v160.9 liquid ids: water 0, slag 1, oil 2, cryofluid 3 (blocks.tsv uses the ids)
pub const LIQUID_NAMES: [&str; LIQUIDS] = ["water", "slag", "oil", "cryofluid"];

impl Defs {
    fn load() -> Defs {
        let mut d = Defs { all: vec![], names: HashMap::new(), items: vec![] };
        let (mut flam, mut radio) = ([0f32; ITEMS], [0f32; ITEMS]);
        for line in include_str!("../blocks.tsv").lines() {
            let f: Vec<&str> = line.split('\t').collect();
            if f[0] == "item" {
                let i: usize = f[1].parse().unwrap();
                d.items.push(f[2].into());
                (flam[i], radio[i]) = (f[3].parse().unwrap(), f[4].parse().unwrap());
            }
            if f[0] != "block" { continue }
            let kv: HashMap<&str, &str> = f[2..].iter().filter_map(|p| p.split_once('=')).collect();
            let num = |k: &str| kv.get(k).map_or(0f32, |v| v.parse().unwrap());
            let pairs = |k: &str| -> Vec<(usize, f32)> {
                kv.get(k).map_or(vec![], |v| v.split(',').map(|p| { let (a, b) = p.split_once(':').unwrap(); (a.parse().unwrap(), b.parse().unwrap()) }).collect())
            };
            let ints = |k: &str| pairs(k).into_iter().map(|(a, b)| (a, b as u32)).collect::<Vec<_>>();
            let kind = match kv["kind"] {
                "Crafter" => Crafter, "Extractor" => Extractor, "Burner" => Burner, "Solar" => Solar, "Reactor" => Reactor, "Impact" => Impact,
                "Battery" => Battery, "Node" => Node, "Booster" => Booster, "Belt" => Belt, "Junction" => Junction, "Router" => Router,
                "Sorter" => Sorter, "Inverted" => Inverted, "Overflow" => Overflow, "Underflow" => Underflow, "Unloader" => Unloader,
                "Bridge" => Bridge, "Phase" => Phase, "Conduit" => Conduit, "LiquidRouter" => LiquidRouter,
                _ => continue,
            };
            let fuel = match kv.get("burns") { Some(&"flammable") => Some(flam), Some(_) => Some(radio), None => None }
                .map(|t| t.map(|x| if x >= 0.2 { x } else { 0.0 }));
            let mut takes = [false; ITEMS];
            for (i, _) in ints("in").iter().chain(&ints("boost")) { takes[*i] = true }
            if let Some(f) = fuel { (0..ITEMS).for_each(|i| takes[i] |= f[i] > 0.0) }
            let mut longer = [1f32; ITEMS];
            for (i, m) in pairs("longer") { longer[i] = m }
            d.names.insert(f[1].into(), d.all.len());
            d.all.push(Def {
                name: f[1].into(), kind, size: num("size") as i32, cost: num("cost") as u32,
                item_cap: num("items") as u32, liquid_cap: num("liquids"), boosted: num("boosted") > 0.0,
                power: num("power") > 0.0, gives: num("gives") > 0.0, uses: num("uses") > 0.0,
                usage: kv.get("use").map(|v| v.parse().unwrap()), buffer: num("buffer"),
                input: ints("in"), boost: ints("boost"), liquid: pairs("liquid").first().copied(),
                takes, fuel, has_longer: kv.contains_key("longer"), longer,
                out: ints("out").first().copied(), pours: pairs("pours").first().copied(),
                craft: num("craft"), make: num("make"), burn: num("burn"), speed: num("speed"), range: num("range"),
                phase: num("phase"), farther: num("farther"), reload: num("reload"), heating: num("heating"), coolant: num("coolant"),
                hotter: num("hotter"), ambient: num("ambient"), warmup: num("warmup"), pressure: num("pressure"),
            });
        }
        for (name, kind) in [("power-source", Mains), ("test-load", Load), ("item-void", Void)] {
            let mut x = d.all[d.names["sorter"]].clone();
            (x.name, x.kind, x.cost, x.boosted) = (name.into(), kind, 0, false);
            (x.power, x.gives, x.uses) = (kind != Void, kind == Mains, kind == Load);
            // PowerSource.powerProduction, set in Blocks.java
            if kind == Mains { x.make = 1000000f32 / 60f32 }
            d.names.insert(name.into(), d.all.len());
            d.all.push(x);
        }
        d
    }
}
