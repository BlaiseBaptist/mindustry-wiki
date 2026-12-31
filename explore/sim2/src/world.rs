//! Placed buildings and the update of one tick. Each function names the game method it restates.
use crate::recipes::{self, Recipe};
use crate::*;
use std::collections::VecDeque;
use std::sync::Arc;

pub const NO: usize = usize::MAX;
/// So many of each item. The most is the 1000 of a vault.
pub(crate) type Items = [u16; ITEMS];

/// Items that can occur, in the game's order.
#[derive(Clone, Copy, Debug)]
struct Kinds {
    ids: [u8; ITEMS],
    len: usize,
}
impl Kinds {
    /// What an unloader has at the start: the game's item 0, copper. Without copper that is as after the last item.
    fn first(&self) -> u8 {
        match self.all() {
            [] => 0,
            [COPPER, ..] => COPPER,
            all => all[all.len() - 1],
        }
    }
    fn place(&self, item: u8) -> usize {
        self.all().iter().position(|&i| i == item).unwrap()
    }
    fn all(&self) -> &[u8] {
        &self.ids[..self.len]
    }
    fn of<'a>(&self, items: &'a Items) -> impl Iterator<Item = u32> + 'a {
        self.ids.into_iter().take(self.len).map(|i| items[i as usize] as u32)
    }
}

/// A building to place. `x`, `y` is the lower left tile.
#[derive(Clone, Debug, PartialEq)]
pub struct Place {
    pub block: Block,
    pub x: i32,
    pub y: i32,
    pub rot: usize,
    /// Setting of a sorter or unloader.
    pub item: Option<u8>,
    /// Lower left tile of a bridge's or driver's target.
    pub to: Option<(i32, i32)>,
    /// A node's configured links. `Some` of an empty list still clears earlier links.
    pub links: Option<Vec<(i32, i32)>>,
    /// What a unit factory makes, by `units::UNITS`; `None`: its first plan.
    pub unit: Option<u8>,
}
impl Place {
    pub fn new(block: Block, x: i32, y: i32, rot: usize) -> Place {
        Place { block, x, y, rot, item: None, to: None, links: None, unit: None }
    }
    /// The tile the game calls the building's own.
    pub fn origin(&self) -> (i32, i32) {
        let o = (self.block.size() - 1) / 2;
        (self.x + o, self.y + o)
    }
}

/// `entry` is handed items as if `back` had them, `rate` a second.
#[derive(Clone, Debug)]
pub struct Feed {
    pub entry: usize,
    pub back: usize,
    pub item: u8,
    pub rate: f64,
}

#[derive(Clone, Debug, Default)]
pub struct Site {
    pub places: Vec<Place>,
    pub feeds: Vec<Feed>,
    /// Buildings the outside grid connects to.
    pub grid: Vec<usize>,
    /// What it is there to make; empty: what one of its crafters makes and none takes.
    pub product: Vec<u8>,
}

#[derive(Clone, Copy, Debug)]
pub(crate) struct Info {
    pub block: Block,
    pub rot: usize,
    /// Index into the state list of the block's kind.
    pub slot: usize,
    /// Its liquids, or `NO`.
    pub tank: usize,
    /// `nearby(dir)`, for 1x1 blocks.
    pub near: [usize; 4],
    pub powered: bool,
}

#[derive(Clone, Debug)]
struct Belt {
    ids: [u8; 3],
    ys: [f32; 3],
    len: usize,
    mid: usize,
    minitem: f32,
    speed: f32,
    armored: bool,
    /// The belt in front if it faces the same way.
    aligned: usize,
    nap: u32,
    sleeping: bool,
}
impl Belt {
    fn add(&mut self, o: usize) {
        let mut i = (o + 1).max(self.len);
        while i > o {
            self.ids[i] = self.ids[i - 1];
            self.ys[i] = self.ys[i - 1];
            i -= 1;
        }
        self.len += 1;
    }
}

#[derive(Clone, Debug)]
struct Oven {
    recipe: &'static Recipe,
    /// Of a Separator: what the next draw goes by.
    seed: i32,
    /// Whether it makes what the print is there for.
    last: bool,
    items: Items,
    progress: f32,
    cdump: usize,
    dumped: i64,
    crafts: u64,
    idle: u64,
    /// The speed that projectors in reach give it, and for how many ticks it had less.
    due: f32,
    slow: u32,
    /// Progress when this craft began, and the steps since.
    root: f32,
    adds: u32,
}

#[derive(Clone, Debug)]
struct Hub {
    item: u8,
    from: usize,
    /// `time`: goes up by 1/8 a tick since the item came, and matters up to 1.
    age: f32,
    cycles: [usize; ITEMS],
}

#[derive(Clone, Debug, Default)]
struct Cross {
    lanes: [VecDeque<(u8, i64)>; 4],
}

#[derive(Clone, Debug)]
struct Span {
    phase: bool,
    items: Items,
    take: usize,
    /// The valid link's target.
    to: usize,
    to_side: usize,
    /// Sides that face an incoming link.
    incoming: [bool; 4],
    buffer: VecDeque<(u8, i64)>,
    accepted: i64,
    /// `transportCounter`
    counter: f32,
    /// `dumpAccum`
    due: f32,
    had_link: bool,
    cdump: usize,
}

#[derive(Clone, Debug)]
struct Gate {
    item: u8,
    flips: usize,
}

#[derive(Clone, Copy, Debug)]
struct Partner {
    who: usize,
    used: u32,
    load: f32,
    gives: bool,
    takes: bool,
}

#[derive(Clone, Debug)]
struct Lifter {
    item: Option<u8>,
    timer: u32,
    /// Since `probe`: the least the timer was short of acting, the least it was over, and whether it was cut.
    short: u32,
    over: u32,
    cut: bool,
    last: u8,
    partners: Vec<Partner>,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(crate) enum Dock {
    Move,
    Load,
    Unload,
}

#[derive(Clone, Debug)]
struct Tray {
    dock: Dock,
    items: Items,
    last: u8,
    /// `link != -1`
    full: bool,
    cooldown: f32,
    cdump: usize,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Aim {
    Idle,
    Accept,
    Shoot,
}

#[derive(Clone, Debug)]
struct Driver {
    items: Items,
    to: usize,
    /// Of the link: whether it is in range, its angle, the bolt's flight and the queue's delay.
    range: bool,
    angle: f32,
    flight: Option<i64>,
    leaves: i64,
    at: (f32, f32),
    turned: f32,
    reload: f32,
    aim: Aim,
    queue: Vec<usize>,
    works: bool,
    /// `dumpAccum`
    due: f32,
    cdump: usize,
}

/// A bolt under way, or a shooter that leaves its receiver's queue.
#[derive(Clone, Debug)]
struct Bolt {
    at: i64,
    from: usize,
    to: usize,
    items: Items,
}

/// Another neighbor order or counter start of one building, followed as long as it decides everything
/// as the real one does.
#[derive(Clone, Debug)]
pub(crate) struct Alt {
    pub way: usize,
    pub order: Vec<usize>,
    /// Whose turn it is: `cdump`, or a router's turn by item.
    turns: [usize; ITEMS],
    /// Of an unloader.
    partners: Vec<Partner>,
}
#[derive(Clone, Debug, Default)]
pub(crate) struct Shadow {
    pub alts: Vec<Alt>,
    /// Those that reached the same state as the real one.
    pub same: Vec<usize>,
}

#[derive(Clone, Copy, PartialEq, Eq)]
enum Write {
    State,
    Key,
    Shape,
}

#[derive(Clone, Debug)]
struct Source {
    entry: usize,
    back: usize,
    item: u8,
    want: f32,
    acc: f32,
    /// `FeedCount::Exact` counts `micro` a tick, and `whole` are an item.
    micro: u64,
    whole: u64,
    exact: u64,
    fed: u64,
    /// Of `FeedCount::Pattern`: the rate `num / den` a tick, the items waiting, how far the arrivals are behind
    /// the rate since the backlog was last full or an item came early (in 1 / den), and what comes next.
    num: u32,
    den: u32,
    stock: u32,
    debt: u32,
    bring: bool,
    /// Brings nothing, whatever the rate says.
    stopped: bool,
    /// Items brought so far, those a full backlog turned away included.
    brought: u64,
    /// Of a liquid: how much went in.
    poured: f64,
}
/// Exact feeds count in units of 1/60,000,000 item, but for rates such as 4/3.
/// Where Compare.java puts a print's tile 0,0.
pub(crate) const CORNER: i32 = 45;
const WHOLE: u64 = 60_000_000;

/// Items a tick at `rate` a second, as a fraction in lowest terms. A rate that is a fraction with a small denominator to 6
/// digits is meant to be that: 1.333333 is 4/3.
fn a_tick(rate: f64) -> (u64, u64) {
    let near = (1..=36u64).find(|&q| ((rate * q as f64).round() / q as f64 - rate).abs() < 1e-6);
    let (num, den) = near.map_or(((rate * 1e6).round() as u64, WHOLE), |q| ((rate * q as f64).round() as u64, 60 * q));
    let part = gcd(num, den);
    (num / part, den / part)
}

/// What an exact feed counts up a tick, and what it counts as an item.
pub fn exact_feed(rate: f64) -> (u64, u64) {
    let (num, den) = a_tick(rate);
    let whole = if WHOLE % den == 0 { WHOLE } else { den };
    (num * (whole / den), whole)
}

#[derive(Clone, Debug)]
pub struct World {
    /// Ticks so far.
    pub now: i64,
    /// The first 20 pauses after tick `SETTLED`: the tick and which smelter stood still.
    pub pauses: Vec<(i64, usize)>,
    /// `Time.time`, always whole.
    pub(crate) clock: i64,
    base: i64,
    timing: Timing,
    feed: FeedCount,
    pub(crate) info: Arc<Vec<Info>>,
    /// Lower left tile and size of each.
    pub(crate) rects: Arc<Vec<(i32, i32, i32)>>,
    pub(crate) tanks: Vec<fluid::Tank>,
    /// What each sink for liquids took.
    pub(crate) drained: Vec<[f64; LIQUIDS]>,
    pub(crate) spilled: [f64; LIQUIDS],
    pub(crate) burning: bool,
    kinds: Kinds,
    /// What the print is there to make.
    product: Kinds,
    pub(crate) near: Arc<Vec<Vec<usize>>>,
    belts: Vec<Belt>,
    ovens: Vec<Oven>,
    hubs: Vec<Hub>,
    crosses: Vec<Cross>,
    spans: Vec<Span>,
    gates: Vec<Gate>,
    lifters: Vec<Lifter>,
    trays: Vec<Tray>,
    drivers: Vec<Driver>,
    pub(crate) shops: Vec<units::Shop>,
    pub(crate) born: Vec<u64>,
    pub(crate) boosters: Vec<boost::Booster>,
    /// By building; empty in a print without projectors.
    pub(crate) paces: Vec<boost::Pace>,
    bolts: Vec<Bolt>,
    leaving: Vec<Bolt>,
    /// Items each void took, by item.
    voids: Vec<[u64; ITEMS]>,
    /// What containers and vaults hold.
    stores: Vec<Items>,
    sources: Vec<Source>,
    /// Smelters whose craft took other than 40 steps in this tick.
    slips: Vec<usize>,
    exact_clock: bool,
    /// By building; empty if none are followed.
    shadows: Vec<Option<Box<Shadow>>>,
    pub(crate) order: Vec<usize>,
    pub(crate) cursor: isize,
    pub(crate) power_on: bool,
    unit: u32,
    unload: u32,
    /// Only for `split::vent`: the smelters that finish a craft now, whatever they hold, and with which neighbor each
    /// begins to look for one that takes the silicon.
    vents: Option<Vec<(bool, [usize; 2])>>,
    /// Of the unloader there: whether it takes silicon now, and from the second of two with as much. Then whether it did or
    /// couldn't.
    haul: (bool, bool),
    hauled: bool,
    /// Of `adversary`: the smelter-ticks a tick that needn't be worked, as a fraction.
    pub spare: (u64, u64),
    /// Of `split`: where each end of a bridge begins to look for one that takes its item, in place of its turn.
    turns: Option<usize>,
}

/// The side of `p` that touches `q`: 0 east, 1 north, 2 west, 3 south.
fn touching(p: &Place, q: &Place) -> Option<usize> {
    let (s, t) = (p.block.size(), q.block.size());
    let (over_x, over_y) = (p.x < q.x + t && q.x < p.x + s, p.y < q.y + t && q.y < p.y + s);
    match () {
        _ if over_y && q.x == p.x + s => Some(0),
        _ if over_x && q.y == p.y + s => Some(1),
        _ if over_y && q.x + t == p.x => Some(2),
        _ if over_x && q.y + t == p.y => Some(3),
        _ => None,
    }
}

/// `linkValid` of a node: the target's edge is less than 6 tiles (a large node's 15) from the node's center.
fn laser(node: &Place, other: &Place) -> bool {
    // In half tiles, relative to the node's center.
    let (cx, cy) = (2 * node.x + node.block.size(), 2 * node.y + node.block.size());
    let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + other.block.size())).max(0);
    let (dx, dy) = (gap(cx, other.x), gap(cy, other.y));
    let range = 2 * node.block.laser().0;
    dx * dx + dy * dy < range * range
}

/// Which buildings have power, after the nodes' configurations are applied in placement order.
fn power(site: &Site, near: &[Vec<usize>]) -> Vec<bool> {
    let places = &site.places;
    let has = |i: usize| places[i].block.uses_power() || places[i].block.is_node();
    let mut links: Vec<Vec<usize>> = vec![vec![]; places.len()];
    let toggle = |links: &mut Vec<Vec<usize>>, a: usize, b: Option<usize>, own: bool| {
        let Some(b) = b else { return };
        if own && links[a].contains(&b) {
            links[a].retain(|&x| x != b);
            links[b].retain(|&x| x != a);
        } else {
            let node = places[b].block.is_node();
            let reach = laser(&places[a], &places[b]) || node && laser(&places[b], &places[a]);
            let room = !node || links[b].len() < places[b].block.laser().1 || links[b].contains(&a);
            if a != b && has(b) && reach && room && links[a].len() < places[a].block.laser().1 {
                if !links[a].contains(&b) {
                    links[a].push(b);
                }
                if !links[b].contains(&a) {
                    links[b].push(a);
                }
            }
        }
    };
    for (i, p) in places.iter().enumerate() {
        let (true, Some(targets)) = (p.block.is_node(), &p.links) else { continue };
        for old in links[i].clone() {
            toggle(&mut links, i, Some(old), true);
        }
        for &(x, y) in targets {
            let hit = places.iter().position(|q| {
                let s = q.block.size();
                (q.x..q.x + s).contains(&x) && (q.y..q.y + s).contains(&y)
            });
            // Only the building's own tile names an existing link.
            let own = hit.is_some_and(|h| places[h].origin() == (x, y));
            toggle(&mut links, i, hit, own);
        }
    }
    let mut on = vec![false; places.len()];
    // The grid's own link needs a free slot on its node.
    let mut queue: Vec<usize> =
        site.grid.iter().copied().filter(|&g| !places[g].block.is_node() || links[g].len() < places[g].block.laser().1).collect();
    while let Some(i) = queue.pop() {
        if std::mem::replace(&mut on[i], true) {
            continue;
        }
        queue.extend(links[i].iter().filter(|&&j| !on[j]));
        let node = places[i].block.is_node();
        // Two users that touch don't share power; a node and anything it touches do.
        queue.extend(near[i].iter().filter(|&&j| !on[j] && has(j) && (node || places[j].block.is_node())));
    }
    on
}

/// `ItemModule.take`: the next item from `takeRotation` on, and the next rotation (its place among `kinds`).
fn take(items: &mut Items, rotation: &mut usize, kinds: &Kinds) -> Option<u8> {
    let n = kinds.len;
    for i in 0..n {
        let k = (i + *rotation) % n;
        let item = kinds.ids[k];
        if items[item as usize] > 0 {
            items[item as usize] -= 1;
            *rotation = (k + 1) % n;
            return Some(item);
        }
    }
    None
}
/// `Time.time >= since + wait` in floats
fn past(clock: i64, since: i64, wait: f32) -> bool {
    clock as f32 >= since as f32 + wait
}

/// Ticks that a print gets to come up to speed before its pauses are noted.
pub const SETTLED: i64 = 6000;

/// `Integer.MAX_VALUE`, where the unloader's counters wrap.
pub const MAX: u32 = i32::MAX as u32;

pub(crate) fn gcd(a: u64, b: u64) -> u64 {
    if b == 0 { a } else { gcd(b, a % b) }
}

fn total(items: &Items) -> u32 {
    items.iter().map(|&n| n as u32).sum()
}

impl World {
    pub fn new(site: &Site, options: &Options) -> Result<World, String> {
        let near = World::order_neighbors(site, options)?;
        World::with_neighbors(site, options, near)
    }

    fn order_neighbors(site: &Site, options: &Options) -> Result<Vec<Vec<usize>>, String> {
        let places = &site.places;
        let n = places.len();
        for (i, p) in places.iter().enumerate() {
            for q in &places[..i] {
                let (s, t) = (p.block.size(), q.block.size());
                if p.x < q.x + t && q.x < p.x + s && p.y < q.y + t && q.y < p.y + s {
                    return Err(format!("overlap at {},{}", p.x.max(q.x), p.y.max(q.y)));
                }
            }
        }
        let mut near: Vec<Vec<usize>> =
            (0..n).map(|i| (0..n).filter(|&j| j != i && touching(&places[i], &places[j]).is_some()).collect()).collect();
        let mut rng = Rng(match options.neighbors {
            Neighbors::Shuffled(seed) => seed,
            _ => 0,
        });
        near.iter_mut().for_each(|v| shuffle(v, options.neighbors, &mut rng));
        Ok(near)
    }

    /// With every building's neighbors given in the order the game would try them.
    pub fn with_neighbors(site: &Site, options: &Options, near: Vec<Vec<usize>>) -> Result<World, String> {
        let places = &site.places;
        let n = places.len();
        let on = power(site, &near);
        let docks = stack::docks(places, &near);
        // 60f / 11f and the tick are whole multiples of 2^-21.
        let (unit, unload) = match options.timing {
            Timing::Float => (1 << 21, ((60f32 / 11f32) * 2097152f32) as u32),
            Timing::Nominal => (11, 60),
        };
        let mut w = World {
            now: 0,
            pauses: vec![],
            clock: options.clock,
            base: options.clock,
            timing: options.timing,
            feed: options.feed,
            info: Arc::new(vec![]),
            rects: Arc::new(places.iter().map(|p| (p.x, p.y, p.block.size())).collect()),
            tanks: vec![],
            drained: vec![],
            spilled: [0.0; LIQUIDS],
            burning: false,
            kinds: Kinds { ids: ORDER, len: 0 },
            product: Kinds { ids: ORDER, len: 0 },
            near: Arc::new(near),
            belts: vec![],
            ovens: vec![],
            hubs: vec![],
            crosses: vec![],
            spans: vec![],
            gates: vec![],
            lifters: vec![],
            trays: vec![],
            drivers: vec![],
            shops: vec![],
            born: vec![],
            boosters: vec![],
            paces: vec![],
            bolts: vec![],
            leaving: vec![],
            voids: vec![],
            stores: vec![],
            sources: vec![],
            slips: vec![],
            shadows: vec![],
            exact_clock: options.exact_clock,
            order: (0..n).filter(|&i| places[i].block.updates()).collect(),
            cursor: -1,
            power_on: options.power_first,
            unit,
            unload,
            vents: None,
            haul: (false, false),
            hauled: false,
            spare: (0, 1),
            turns: None,
        };
        w.kinds = World::kinds(site);
        if places.iter().any(|p| p.block.booster().is_some()) {
            if options.timing == Timing::Nominal {
                return Err("projectors only work with the game's own timing (Float)".into());
            }
            w.paces = vec![boost::Pace { scale: 1.0, left: 0.0 }; n];
        }
        w.product = World::product(site);
        let units = places.iter().any(|p| p.block.plant().is_some());
        let mut info = vec![];
        for (i, p) in places.iter().enumerate() {
            let (mut sides, mut links) = ([NO; 4], None);
            if p.block.size() == 1 {
                for &j in &w.near[i] {
                    sides[touching(p, &places[j]).unwrap()] = j;
                }
            }
            let slot = match p.block {
                Block::Conveyor | Block::Titanium | Block::Armored => {
                    let front = sides[p.rot];
                    let aligned = front != NO && places[front].block.is_belt() && places[front].rot == p.rot;
                    w.belts.push(Belt {
                        ids: [0; 3],
                        ys: [0.0; 3],
                        len: 0,
                        mid: 0,
                        minitem: 1.0,
                        speed: if p.block == Block::Conveyor { 0.035 } else { 0.0801 },
                        armored: p.block == Block::Armored,
                        aligned: if aligned { front } else { NO },
                        nap: 0,
                        sleeping: false,
                    });
                    w.belts.len() - 1
                }
                crafter!() => {
                    let recipe = p.block.recipe().unwrap();
                    let last = !units && w.product.all().iter().any(|&i| recipe.gives_out(i) > 0.0);
                    let half = (p.block.size() - 1) / 2;
                    let (x, y) = (CORNER + p.x + half, CORNER + p.y + half);
                    let seed = match options.luck {
                        _ if recipe.draws.is_empty() => 0,
                        0 => recipes::draw(x << 16 | y & 0xFFFF, i32::MAX - 1),
                        luck => (Rng(luck ^ (i as u64) << 40).next() >> 33) as i32,
                    };
                    w.ovens.push(Oven { due: boost::due(places, i), slow: 0, recipe, seed, last, items: [0; ITEMS], progress: 0.0, cdump: 0, dumped: 0, crafts: 0, idle: 0, root: 0.0, adds: 0 });
                    w.ovens.len() - 1
                }
                Block::Router | Block::Distributor => {
                    w.hubs.push(Hub { item: NO_ITEM, from: NO, age: 0.0, cycles: [0; ITEMS] });
                    w.hubs.len() - 1
                }
                Block::Junction => {
                    w.crosses.push(Cross::default());
                    w.crosses.len() - 1
                }
                Block::Bridge | Block::Phase | Block::BridgeConduit | Block::PhaseConduit => {
                    let link = |i: usize| -> Option<(usize, usize)> {
                        let a = &places[i];
                        let (x, y) = a.to?;
                        let range = if matches!(a.block, Block::Bridge | Block::BridgeConduit) { 4 } else { 12 };
                        let (dx, dy) = (x - a.x, y - a.y);
                        if (dx != 0 && dy != 0) || dx.abs() > range || dy.abs() > range {
                            return None;
                        }
                        let j = places.iter().position(|b| (b.x, b.y) == (x, y) && b.block == a.block)?;
                        if places[j].to == Some((a.x, a.y)) {
                            return None;
                        }
                        Some((j, if dx > 0 { 0 } else if dy > 0 { 1 } else if dx < 0 { 2 } else { 3 }))
                    };
                    let mut incoming = [false; 4];
                    for j in 0..n {
                        if places[j].block == p.block {
                            if let Some((to, side)) = link(j) {
                                if to == i {
                                    incoming[(side + 2) % 4] = true;
                                }
                            }
                        }
                    }
                    let (to, to_side) = link(i).unwrap_or((NO, 4));
                    if p.block.is_pipe() {
                        links = Some((to, to_side));
                    } else {
                    w.spans.push(Span {
                        phase: p.block == Block::Phase,
                        items: [0; ITEMS],
                        take: 0,
                        to,
                        to_side,
                        incoming,
                        buffer: VecDeque::new(),
                        accepted: 0,
                        counter: 0.0,
                        due: 0.0,
                        had_link: false,
                        cdump: 0,
                    });
                    }
                    w.spans.len().wrapping_sub(1)
                }
                Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow => {
                    w.gates.push(Gate { item: p.item.unwrap_or(NO_ITEM), flips: p.rot });
                    w.gates.len() - 1
                }
                Block::Unloader => {
                    let partners = w.near[i]
                        .iter()
                        .map(|&who| Partner { who, used: 0, load: 0.0, gives: false, takes: false })
                        .collect();
                    w.lifters.push(Lifter { item: p.item, timer: 0, short: u32::MAX, over: u32::MAX, cut: false, last: w.kinds.first(), partners });
                    w.lifters.len() - 1
                }
                Block::Plastanium => {
                    w.trays.push(Tray {
                        dock: docks[i],
                        items: [0; ITEMS],
                        last: NO_ITEM,
                        full: false,
                        cooldown: 0.0,
                        cdump: 0,
                    });
                    w.trays.len() - 1
                }
                Block::MassDriver => {
                    let center = |p: &Place| {
                        let (x, y) = p.origin();
                        (((x + driver::BASE) * 8) as f32, ((y + driver::BASE) * 8) as f32)
                    };
                    let to = p.to.and_then(|(x, y)| {
                        places.iter().position(|q| {
                            q.block == p.block && (q.x..q.x + 3).contains(&(x + 1)) && (q.y..q.y + 3).contains(&(y + 1))
                        })
                    });
                    let at = center(p);
                    let mut d = Driver {
                        items: [0; ITEMS],
                        to: NO,
                        range: false,
                        angle: 0.0,
                        flight: None,
                        leaves: 0,
                        at,
                        turned: 90.0,
                        reload: 0.0,
                        aim: Aim::Idle,
                        queue: vec![],
                        works: false,
                        due: 0.0,
                        cdump: 0,
                    };
                    if let Some(j) = to {
                        let end = center(&places[j]);
                        let (x, y) = (at.0 - end.0, at.1 - end.1);
                        d.to = j;
                        d.range = x * x + y * y < driver::RANGE * driver::RANGE;
                        d.angle = driver::angle(at, end);
                        d.flight = driver::flight(at, end, 1.0);
                        d.leaves = driver::leaves(at, end, 1.0);
                    }
                    w.drivers.push(d);
                    w.drivers.len() - 1
                }
                Block::Container | Block::Vault => {
                    w.stores.push([0; ITEMS]);
                    w.stores.len() - 1
                }
                plant!() => {
                    w.born = vec![0; units::UNITS.len()];
                    w.shops.push(units::Shop::new(places, i)?);
                    w.shops.len() - 1
                }
                Block::Projector | Block::Dome => {
                    w.boosters.push(boost::Booster::new(places, i, options.luck));
                    w.boosters.len() - 1
                }
                Block::Void | Block::Drain => {
                    w.voids.push([0; ITEMS]);
                    w.drained.push([0.0; LIQUIDS]);
                    w.voids.len() - 1
                }
                _ => 0,
            };
            let mut tank = NO;
            if let Some((cap, pressure)) = p.block.tank() {
                let mut t = fluid::Tank::new(cap, pressure);
                if let Some(l) = links {
                    (t.to, t.to_side) = l;
                }
                tank = w.tanks.len();
                w.tanks.push(t);
            }
            info.push(Info { block: p.block, rot: p.rot, slot, tank, near: sides, powered: on[i] });
        }
        w.info = Arc::new(info);
        for f in &site.feeds {
            let rate = options.rate(f.item, f.rate);
            let (num, den) = a_tick(rate);
            let (micro, whole) = exact_feed(rate);
            w.sources.push(Source {
                entry: f.entry,
                back: f.back,
                item: f.item,
                want: rate as f32 * 1.0 / 60.0,
                acc: 0.0,
                micro,
                whole,
                exact: 0,
                fed: 0,
                num: if f.item < ITEMS as u8 { num as u32 } else { 0 },
                den: den as u32,
                poured: 0.0,
                stock: 0,
                debt: 0,
                stopped: false,
                bring: false,
                brought: 0,
            });
        }
        if let Counters::Random(seed) = options.counters {
            let mut rng = Rng(seed);
            for l in &mut w.lifters {
                for p in &mut l.partners {
                    p.used = match rng.below(10) {
                        0..=4 => rng.below(4) as u32,
                        5..=7 => rng.below(1000) as u32,
                        _ => MAX - 1 - rng.below(60) as u32,
                    };
                }
            }
        }
        Ok(w)
    }

    fn list(items: impl Fn(u8) -> bool) -> Kinds {
        let mut k = Kinds { ids: ORDER, len: 0 };
        for i in ORDER.into_iter().filter(|&i| items(i)) {
            k.ids[k.len] = i;
            k.len += 1;
        }
        k
    }
    /// The items that can occur: what the feeds bring, and what the crafters use and make.
    fn kinds(site: &Site) -> Kinds {
        let all: Vec<&Recipe> = site.places.iter().filter_map(|p| p.block.recipe()).collect();
        let old = all.iter().all(|&r| *r == recipes::SMELTER);
        World::list(|i| old && i <= SILICON || site.feeds.iter().any(|f| f.item == i) || all.iter().any(|r| r.needs(i) > 0 || r.share(i) > 0.0) || site.places.iter().any(|p| (p.block.booster().is_some() || p.block.plant().is_some()) && p.block.uses(i)))
    }
    fn product(site: &Site) -> Kinds {
        let mut all = site.product.clone();
        if all.is_empty() {
            all = recipes::products(site.places.iter().map(|p| p.block));
        }
        if all.is_empty() {
            all.push(SILICON);
        }
        let mut k = World::list(|i| all.contains(&i));
        for i in all.into_iter().filter(|&i| i >= ITEMS as u8) {
            k.ids[k.len] = i;
            k.len += 1;
        }
        k
    }
    /// The items that can occur, in the game's order: `state` and `key` list these.
    pub fn items(&self) -> &[u8] {
        self.kinds.all()
    }
    /// What the print is there to make.
    pub fn products(&self) -> &[u8] {
        self.product.all()
    }

    /// Sets the "last used" counters of an unloader, in the order of its neighbors.
    pub fn set_used(&mut self, unloader: usize, used: &[u32]) {
        assert_eq!(self.info[unloader].block, Block::Unloader);
        for (p, &u) in self.lifters[self.info[unloader].slot].partners.iter_mut().zip(used) {
            p.used = u;
        }
    }

    /// Puts items into a block with plain storage, as if it had them from the start.
    pub fn put(&mut self, b: usize, item: u8, n: u32) {
        assert!(self.kinds.all().contains(&item), "{} can't occur in this print", NAMES[item as usize]);
        let (info, n) = (self.info[b], n as u16);
        match info.block {
            crafter!() => self.ovens[info.slot].items[item as usize] += n,
            Block::Bridge | Block::Phase => self.spans[info.slot].items[item as usize] += n,
            Block::MassDriver => self.drivers[info.slot].items[item as usize] += n,
            plant!() => self.shops[info.slot].items[item as usize] += n,
            Block::Projector | Block::Dome => self.boosters[info.slot].items[item as usize] += n,
            Block::Container | Block::Vault => self.stores[info.slot][item as usize] += n,
            _ => panic!("{} has no plain storage", info.block.name()),
        }
    }

    /// An unloader's partners in their sorted order: building, last used, takes, gives, load.
    pub fn partners(&self, unloader: usize) -> Vec<(usize, u32, bool, bool, f32)> {
        let l = &self.lifters[self.info[unloader].slot];
        l.partners.iter().map(|p| (p.who, p.used, p.takes, p.gives, p.load)).collect()
    }

    /// Whether `me` could ever take an item from `src`: `false` only if it never does.
    pub fn may_take(&self, me: usize, src: usize) -> bool {
        let info = &self.info[me];
        let from = self.info[src].block;
        match info.block {
            Block::Node | Block::LargeNode | Block::Unloader | Block::WaterExtractor | Block::Drain => false,
            block if block.is_pipe() => false,
            // Another crafter only gives what it makes; everything else may bring anything.
            crafter!() => from.recipe().is_none_or(|r| r.makes.iter().chain(r.draws).any(|m| info.block.recipe().unwrap().needs(m.0) > 0)),
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let turn = ((self.side(me, src) + 2) % 4).abs_diff(info.rot);
                turn != 2
                    && !(from.rotates() && info.near[info.rot] == src)
                    && (info.block != Block::Armored || from.is_belt() || turn == 0)
            }
            Block::Junction => info.near[(self.side(me, src) + 2) % 4] != NO,
            Block::MassDriver => self.drivers[info.slot].range,
            Block::Bridge | Block::Phase => {
                let s = &self.spans[info.slot];
                from == info.block && self.spans[self.info[src].slot].to == me || s.to != NO && self.side(me, src) != s.to_side
            }
            _ => true,
        }
    }
    /// What each separator draws next goes by this number.
    pub fn seeds(&self) -> Vec<(usize, i32)> {
        let of = |i: &Info| i.block.recipe().is_some_and(|r| !r.draws.is_empty());
        self.info.iter().enumerate().filter(|(_, i)| of(i)).map(|(b, i)| (b, self.ovens[i.slot].seed)).collect()
    }
    pub fn reseed(&mut self, b: usize, seed: i32) {
        self.ovens[self.info[b].slot].seed = seed;
    }
    pub fn block(&self, b: usize) -> Block {
        self.info[b].block
    }
    /// Whether this bridge or phase conveyor sends to another, and so never dumps.
    pub fn sends(&self, b: usize) -> bool {
        matches!(self.info[b].block, Block::Bridge | Block::Phase) && self.spans[self.info[b].slot].to != NO
    }

    /// The side of 1x1 building `me` where `src` stands, or 4.
    fn side(&self, me: usize, src: usize) -> usize {
        self.info[me].near.iter().position(|&n| n == src).unwrap_or(4)
    }

    /// `acceptItem(source, item)`
    fn accepts(&self, me: usize, src: usize, item: u8) -> bool {
        let info = &self.info[me];
        match info.block {
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let b = &self.belts[info.slot];
                if b.len >= 3 {
                    return false;
                }
                let into = (self.side(me, src) + 2) % 4;
                let turn = into.abs_diff(info.rot);
                let from = self.info[src].block;
                (turn == 0 && b.minitem >= 0.4 || turn % 2 == 1 && b.minitem > 0.7)
                    && !(from.rotates() && info.near[info.rot] == src)
                    && (!b.armored || from.is_belt() || turn == 0)
            }
            crafter!() => {
                let o = &self.ovens[info.slot];
                o.items[item as usize] < o.recipe.capacity && o.recipe.needs(item) > 0
            }
            plant!() => self.shops[info.slot].takes(item),
            Block::Projector | Block::Dome => self.boosters[info.slot].takes(item),
            Block::Container | Block::Vault => (self.stores[info.slot][item as usize] as u32) < info.block.capacity(),
            Block::Router | Block::Distributor => self.hubs[info.slot].item == NO_ITEM,
            Block::Junction => {
                let dir = (self.side(me, src) + 2) % 4;
                self.crosses[info.slot].lanes[dir].len() < 6 && info.near[dir] != NO
            }
            Block::Bridge | Block::Phase => {
                let s = &self.spans[info.slot];
                if total(&s.items) >= 10 {
                    return false;
                }
                let from = &self.info[src];
                if from.block == info.block && self.spans[from.slot].to == me {
                    return true;
                }
                s.to != NO && self.side(me, src) != s.to_side
            }
            Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow => {
                self.target(me, src, item).is_some_and(|(to, _)| self.accepts(to, me, item))
            }
            Block::Plastanium => {
                let t = &self.trays[info.slot];
                !(t.cooldown > 1.0
                    || t.dock != Dock::Load
                    || total(&t.items) > 0 && t.items[item as usize] == 0
                    || total(&t.items) >= 10
                    || info.near[info.rot] == src)
            }
            Block::MassDriver => {
                let d = &self.drivers[info.slot];
                total(&d.items) < 120 && d.range
            }
            Block::Void => true,
            _ => false,
        }
    }

    /// `getTileTarget` of sorters and gates: the receiver and the flip bit to toggle.
    fn target(&self, me: usize, src: usize, item: u8) -> Option<(usize, usize)> {
        let info = &self.info[me];
        let g = &self.gates[info.slot];
        let side = self.side(me, src);
        let front = info.near[(side + 2) % 4];
        let chained = self.info[src].block.instant();
        let blocked = |b: usize| b == NO || chained && self.info[b].block.instant();
        let split = |first: usize, second: usize, bit: usize| {
            let ok = |b: usize| !blocked(b) && self.accepts(b, me, item);
            match (ok(first), ok(second)) {
                (true, false) => Some((first, 0)),
                (false, true) => Some((second, 0)),
                (false, false) => None,
                _ => Some((if g.flips & bit == 0 { first } else { second }, bit)),
            }
        };
        if matches!(info.block, Block::Sorter | Block::InvertedSorter) {
            // The game counts directions of travel here and sides in gates.
            let dir = (side + 2) % 4;
            if (item == g.item) != (info.block == Block::InvertedSorter) {
                return if blocked(front) { None } else { Some((front, 0)) };
            }
            split(info.near[(dir + 3) % 4], info.near[(dir + 1) % 4], 1 << dir)
        } else {
            let forward = !blocked(front) && self.accepts(front, me, item);
            let under = info.block == Block::Underflow;
            if forward && !under {
                return Some((front, 0));
            }
            split(info.near[(side + 3) % 4], info.near[(side + 1) % 4], 1 << side)
                .or(if forward { Some((front, 0)) } else { None })
        }
    }

    /// `noSleep` of a belt.
    fn wake(&mut self, me: usize) {
        let b = &mut self.belts[self.info[me].slot];
        b.nap = 0;
        if std::mem::replace(&mut b.sleeping, false) {
            self.order.push(me);
        }
    }

    /// `handleItem(source, item)`, after `accepts` said yes.
    fn hand(&mut self, me: usize, src: usize, item: u8) {
        let info = self.info[me];
        match info.block {
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let behind = (self.side(me, src) + 2) % 4 == info.rot;
                self.wake(me);
                let b = &mut self.belts[info.slot];
                if b.len >= 3 {
                    return;
                }
                let at = if behind { 0 } else { b.mid };
                b.add(at);
                b.ids[at] = item;
                b.ys[at] = if behind { 0.0 } else { 0.5 };
            }
            crafter!() => self.ovens[info.slot].items[item as usize] += 1,
            plant!() => self.shops[info.slot].items[item as usize] += 1,
            Block::Projector | Block::Dome => self.boosters[info.slot].items[item as usize] += 1,
            Block::Container | Block::Vault => self.stores[info.slot][item as usize] += 1,
            Block::Router | Block::Distributor => {
                let h = &mut self.hubs[info.slot];
                (h.item, h.from, h.age) = (item, src, 0.0);
            }
            Block::Junction => {
                let dir = (self.side(me, src) + 2) % 4;
                self.crosses[info.slot].lanes[dir].push_back((item, self.clock));
            }
            Block::Bridge | Block::Phase => self.spans[info.slot].items[item as usize] += 1,
            Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow => {
                if let Some((to, bit)) = self.target(me, src, item) {
                    self.gates[info.slot].flips ^= bit;
                    self.hand(to, me, item);
                }
            }
            Block::Plastanium => {
                let t = &mut self.trays[info.slot];
                t.full = true;
                t.items[item as usize] += 1;
                t.last = item;
            }
            Block::MassDriver => self.drivers[info.slot].items[item as usize] += 1,
            Block::Void => self.voids[info.slot][item as usize] += 1,
            _ => unreachable!(),
        }
    }

    /// `acceptItem` then `handleItem`.
    fn give(&mut self, to: usize, src: usize, item: u8) -> bool {
        let ok = self.accepts(to, src, item);
        if ok {
            self.hand(to, src, item);
        }
        ok
    }

    /// One pass of `dump`/`offload` over the neighbors from `cdump` on; returns the item taken.
    /// `can` is `canDump` by side of a 1x1 building.
    fn dump(&mut self, me: usize, cdump: usize, items: &Items, only: u8, can: [bool; 4]) -> (usize, u8) {
        let n = self.near[me].len();
        if !self.shadows.is_empty() && self.shadows[me].is_some() {
            self.follow_dump(me, cdump, items, only, can);
        }
        let mut next = cdump;
        for i in 0..n {
            let to = self.near[me][(i + cdump) % n];
            next = (next + 1) % n;
            let open = can == [true; 4] || can[self.side(me, to)];
            if !open {
                continue;
            }
            if only != NO_ITEM {
                if items[only as usize] > 0 && self.give(to, me, only) {
                    return (next, only);
                }
                continue;
            }
            for k in 0..self.kinds.len {
                let item = self.kinds.ids[k];
                if items[item as usize] > 0 && self.give(to, me, item) {
                    return (next, item);
                }
            }
        }
        (next, NO_ITEM)
    }

    /// What a building would hand to `to`, in `dump`.
    fn offer(&self, me: usize, to: usize, items: &Items, only: u8, can: [bool; 4]) -> bool {
        (can == [true; 4] || can[self.side(me, to)])
            && (0..ITEMS as u8).any(|i| (only == NO_ITEM || only == i) && items[i as usize] > 0 && self.accepts(to, me, i))
    }
    fn follow_dump(&mut self, me: usize, cdump: usize, items: &Items, only: u8, can: [bool; 4]) {
        let mut s = self.shadows[me].take().unwrap();
        let near = &self.near[me];
        let n = near.len();
        let takers: Vec<usize> = near.iter().copied().filter(|&to| self.offer(me, to, items, only, can)).collect();
        if !takers.is_empty() {
            let first = |order: &[usize], from: usize| (0..n).map(|i| (i + from) % n).find(|&i| takers.contains(&order[i])).unwrap();
            let real = near[first(near, cdump)];
            s.alts.retain_mut(|a| {
                let i = first(&a.order, a.turns[0]);
                a.turns[0] = (i + 1) % n;
                a.order[i] == real
            });
        }
        self.shadows[me] = Some(s);
    }

    /// Follows other orders: the building, and for each way its order and counters.
    pub(crate) fn follow(&mut self, me: usize, ways: Vec<(usize, Vec<usize>, Option<Vec<u32>>)>) {
        self.shadows.resize(self.info.len(), None);
        let alts = ways.into_iter().map(|(way, order, used)| Alt {
            way,
            partners: used.map_or(vec![], |u| {
                order.iter().zip(u).map(|(&who, used)| Partner { who, used, load: 0.0, gives: false, takes: false }).collect()
            }),
            order,
            turns: [0; ITEMS],
        });
        self.shadows[me] = Some(Box::new(Shadow { alts: alts.collect(), same: vec![] }));
    }
    /// The ways of a building that went the same way as the real one so far.
    pub(crate) fn followed(&self, me: usize) -> Vec<usize> {
        self.shadows[me].as_ref().map_or(vec![], |s| s.alts.iter().map(|a| a.way).chain(s.same.iter().copied()).collect())
    }

    pub fn tick(&mut self) {
        self.now += 1;
        self.clock = self.base + self.now;
        if self.clock >= 1 << 24 && self.timing == Timing::Float && !self.exact_clock {
            self.clock = self.clock as f64 as f32 as i64;
        }
        self.slips.clear();
        if !self.leaving.is_empty() {
            self.leave();
        }
        for k in 0..self.sources.len() {
            let (entry, back, item) = (self.sources[k].entry, self.sources[k].back, self.sources[k].item);
            let stopped = self.sources[k].stopped;
            if stopped && item >= ITEMS as u8 {
                continue;
            }
            if item >= ITEMS as u8 {
                // As if a conduit behind it were always full, but for the rate.
                let l = item as usize - ITEMS;
                let t = &self.tanks[self.info[entry].tank];
                let flow = self.sources[k].want.min(t.cap - t.amount[l]);
                if flow > 0.0 && self.drinks(entry, back, l) {
                    self.pour(entry, l, flow);
                    self.sources[k].poured += flow as f64;
                }
                continue;
            }
            match self.feed {
                FeedCount::Float => {
                    self.sources[k].acc += self.sources[k].want;
                    while self.sources[k].acc >= 1.0 && self.give(entry, back, item) {
                        self.sources[k].acc -= 1.0;
                        self.sources[k].fed += 1;
                    }
                    self.sources[k].acc = self.sources[k].acc.min(5.0);
                }
                FeedCount::Exact => {
                    self.sources[k].exact += self.sources[k].micro;
                    while self.sources[k].exact >= self.sources[k].whole && self.give(entry, back, item) {
                        self.sources[k].exact -= self.sources[k].whole;
                        self.sources[k].fed += 1;
                    }
                    self.sources[k].exact = self.sources[k].exact.min(5 * self.sources[k].whole);
                }
                FeedCount::Pattern => {
                    let s = &mut self.sources[k];
                    let must = !stopped && s.debt + s.num >= s.den;
                    s.debt += if stopped { 0 } else { s.num };
                    if must {
                        s.debt -= s.den;
                        s.stock += 1;
                        s.brought += 1;
                    } else if s.bring && !stopped {
                        s.debt = 0;
                        s.stock += 1;
                        s.brought += 1;
                    }
                    while self.sources[k].stock >= 1 && self.give(entry, back, item) {
                        self.sources[k].stock -= 1;
                        self.sources[k].fed += 1;
                    }
                    let s = &mut self.sources[k];
                    if s.stock >= 5 {
                        (s.stock, s.debt) = (5, 0);
                    }
                }
            }
        }
        self.cursor = 0;
        while (self.cursor as usize) < self.order.len() {
            let me = self.order[self.cursor as usize];
            let slot = self.info[me].slot;
            if !self.paces.is_empty() {
                self.slow_down(me);
            }
            match self.info[me].block {
                Block::Conveyor | Block::Titanium | Block::Armored => self.belt(me, slot),
                crafter!() => self.oven(me, slot),
                Block::Router | Block::Distributor => self.hub(me, slot),
                Block::Junction => self.cross(me, slot),
                Block::Bridge => self.bridge(me, slot),
                Block::Phase => self.phase(me, slot),
                Block::Unloader if self.vents.is_some() => self.vent_pull(me, slot),
                Block::Unloader => self.lifter(me, slot),
                Block::Plastanium => self.tray(me, slot),
                Block::MassDriver => self.driver(me, slot),
                Block::Conduit | Block::PulseConduit | Block::PlatedConduit => self.conduit(me),
                Block::LiquidRouter | Block::LiquidContainer | Block::LiquidTank => self.dump_liquid(me, self.tanks[self.info[me].tank].current, 2.0),
                Block::BridgeConduit | Block::PhaseConduit => self.liquid_bridge(me),
                Block::WaterExtractor => self.extractor(me),
                Block::Projector | Block::Dome => self.booster(me, slot),
                plant!() => self.shop(me, slot),
                _ => {}
            }
            self.cursor += 1;
        }
        if !self.bolts.is_empty() {
            self.arrive();
        }
        self.power_on = true;
    }

    /// `ConveyorBuild.updateTile`
    fn belt(&mut self, me: usize, s: usize) {
        let ahead = self.belts[s].aligned;
        let ahead = if ahead == NO { 1.0 } else { self.belts[self.info[ahead].slot].minitem };
        let next = self.info[me].near[self.info[me].rot];
        let pace = self.pace(me);
        let b = &mut self.belts[s];
        b.minitem = 1.0;
        b.mid = 0;
        if b.len == 0 && (pace - 1.0).abs() <= 1e-6 {
            b.nap += 1;
            if b.nap >= 60 {
                b.sleeping = true;
                // The last building takes this one's place in the order, and is updated next.
                self.order.swap_remove(self.cursor as usize);
                self.cursor -= 1;
            }
            return;
        }
        let limit = if b.aligned == NO { 1.0 } else { 1.0 - (0.4f32 - ahead).max(0.0) };
        let moved = b.speed * pace;
        for i in (0..b.len).rev() {
            let b = &mut self.belts[s];
            let room = (if i == b.len - 1 { 100.0 } else { b.ys[i + 1] }) - 0.4f32;
            b.ys[i] += (room - b.ys[i]).min(moved).max(0.0);
            if b.ys[i] > limit {
                b.ys[i] = limit;
            }
            if b.ys[i] > 0.5 && i > 0 {
                b.mid = i - 1;
            }
            let (y, item) = (b.ys[i], b.ids[i]);
            if y >= 1.0 && next != NO && self.give(next, me, item) {
                let b = &mut self.belts[s];
                b.len = b.len.min(i);
            } else {
                let b = &mut self.belts[s];
                if y < b.minitem {
                    b.minitem = y;
                }
            }
        }
        self.belts[s].nap = 0;
    }

    /// `GenericCrafterBuild.update`
    fn oven(&mut self, me: usize, s: usize) {
        if self.vents.is_some() {
            return self.vent(me, s);
        }
        let pace = self.pace(me);
        let o = &mut self.ovens[s];
        let r = o.recipe;
        let runs = (r.power == 0.0 || self.power_on && self.info[me].powered)
            && r.takes.iter().all(|&(i, n)| o.items[i as usize] >= n)
            && r.makes.iter().all(|&(i, n)| o.items[i as usize] + n <= r.capacity)
            && (r.draws.is_empty() || total(&o.items) - r.takes.iter().map(|t| o.items[t.0 as usize] as u32).sum::<u32>() < r.capacity as u32);
        let float = self.timing == Timing::Float;
        let whole = if float { 1.0 } else { r.time as f32 };
        let (mut work, mut room) = (runs as u32 as f32, 1f32);
        if runs && self.info[me].tank != NO {
            (work, room) = World::flow(r, pace, &mut self.tanks[self.info[me].tank]);
        }
        if work > 0.0 {
            o.progress += if float { 1f32 / r.time as f32 * (work * pace) * room } else { work * room };
            o.adds += 1;
        }
        o.slow = if pace < o.due { o.slow + 1 } else { 0 };
        // A boost can be away for one tick in 61 by the order of updates, which is no fault of the supply.
        if work * room < 1.0 || o.slow > 1 {
            o.idle += 1;
            if o.last && self.now > SETTLED && self.pauses.len() < 20 {
                self.pauses.push((self.now, s));
            }
        }
        if o.progress >= whole {
            r.takes.iter().for_each(|&(i, n)| o.items[i as usize] -= n);
            o.crafts += 1;
            // offload, one by one
            let mut drawn = [(NO_ITEM, 0)];
            if !r.draws.is_empty() {
                let item = r.drawn(o.seed);
                o.seed = o.seed.wrapping_add(1);
                // It throws away what it is full of.
                drawn = [(item, (o.items[item as usize] < r.capacity) as u16)];
            }
            for &(item, n) in if r.draws.is_empty() { r.makes } else { &drawn } {
                let mut one = [0; ITEMS];
                one[item as usize] = 1;
                for _ in 0..n {
                    let (next, gone) = self.dump(me, self.ovens[s].cdump, &one, item, [true; 4]);
                    let o = &mut self.ovens[s];
                    o.cdump = next;
                    if gone == NO_ITEM {
                        o.items[item as usize] += 1;
                    }
                }
            }
            let o = &mut self.ovens[s];
            o.progress %= whole;
            if o.adds != r.time {
                self.slips.push(s);
            }
            (o.root, o.adds) = (o.progress, 0);
        }
        // dumpOutputs
        if (self.clock - self.ovens[s].dumped) as f32 >= 5.0 / pace {
            self.ovens[s].dumped = self.clock;
            if !r.draws.is_empty() && total(&self.ovens[s].items) > 0 {
                // Whatever it made, but not what it takes.
                let mut items = self.ovens[s].items;
                r.takes.iter().for_each(|t| items[t.0 as usize] = 0);
                let (next, gone) = self.dump(me, self.ovens[s].cdump, &items, NO_ITEM, [true; 4]);
                self.ovens[s].cdump = next;
                if gone != NO_ITEM {
                    self.ovens[s].items[gone as usize] -= 1;
                }
            }
            for &(item, n) in r.makes {
                for _ in 0..n {
                    if self.ovens[s].items[item as usize] == 0 {
                        break;
                    }
                    let items = self.ovens[s].items;
                    let (next, gone) = self.dump(me, self.ovens[s].cdump, &items, item, [true; 4]);
                    self.ovens[s].cdump = next;
                    if gone == NO_ITEM {
                        break;
                    }
                    self.ovens[s].items[item as usize] -= 1;
                }
            }
        }
        if let Some((l, _)) = r.pours {
            self.dump_liquid(me, l as usize - ITEMS, 2.0);
        }
    }

    /// The liquids of a crafter that has items and power: uses and makes them, and says how fast it works: its
    /// efficiency, and what is left of that for want of room.
    /// `updateConsumption` and `updateTile`.
    fn flow(r: &Recipe, pace: f32, t: &mut fluid::Tank) -> (f32, f32) {
        if r.pours.is_some_and(|(l, _)| t.amount[l as usize - ITEMS] >= t.cap - 0.001) {
            return (0.0, 1.0);
        }
        let (mut work, mut part) = (1f32, 1f32);
        if let Some((l, n)) = r.drinks {
            let l = l as usize - ITEMS;
            work = (t.amount[l] / (n * pace)).min(1.0);
            if work <= 0.0 {
                return (0.0, 1.0);
            }
            t.remove(l, n * (work * pace));
        }
        if let Some((l, n)) = r.pours {
            let l = l as usize - ITEMS;
            let room = t.cap - t.amount[l];
            part = (room / (n * (work * pace))).max(0.0).min(1.0);
            t.add(l, (n * (work * pace * part)).min(room));
        }
        (work, part)
    }

    /// A crafter as `split::vent` has it: it makes things when told to, and offers them as the game does.
    fn vent(&mut self, me: usize, s: usize) {
        let (made, begin) = self.vents.as_ref().unwrap()[s];
        let (item, r) = (self.product.ids[0], self.ovens[s].recipe);
        let (n, mut one) = (r.gives(item), [0; ITEMS]);
        one[item as usize] = 1;
        if made && self.ovens[s].items[item as usize] + n <= r.capacity {
            let mut from = begin[0];
            for _ in 0..n {
                let (next, gone) = self.dump(me, from, &one, item, [true; 4]);
                from = next;
                self.ovens[s].items[item as usize] += (gone == NO_ITEM) as u16;
            }
        }
        if self.now % 5 == 0 {
            let mut from = begin[1];
            for _ in 0..n {
                let items = self.ovens[s].items;
                if items[item as usize] == 0 {
                    break;
                }
                let (next, gone) = self.dump(me, from, &items, item, [true; 4]);
                if gone == NO_ITEM {
                    break;
                }
                from = next;
                self.ovens[s].items[item as usize] -= 1;
            }
        }
    }

    /// `RouterBuild.updateTile`
    fn hub(&mut self, me: usize, s: usize) {
        let pace = self.pace(me);
        let h = &mut self.hubs[s];
        if h.item == NO_ITEM {
            return;
        }
        h.age += 1f32 / 8f32 * pace;
        let (item, from, age, start) = (h.item, h.from, h.age, h.cycles[h.item as usize]);
        let n = self.near[me].len();
        let gate = from != NO && self.info[from].block == Block::Overflow;
        if !self.shadows.is_empty() && self.shadows[me].is_some() {
            let mut s = self.shadows[me].take().unwrap();
            let near = &self.near[me];
            let takers: Vec<usize> = near.iter().copied().filter(|&to| !(to == from && gate) && self.accepts(to, me, item)).collect();
            if !takers.is_empty() {
                let first = |order: &[usize], from: usize| (0..n).map(|i| (i + from) % n).find(|&i| takers.contains(&order[i])).unwrap();
                let real = near[first(near, start)];
                let slow = matches!(self.info[real].block, Block::Router | Block::Distributor) || self.info[real].block.instant();
                s.alts.retain_mut(|a| {
                    let i = first(&a.order, a.turns[item as usize]);
                    if age >= 1.0 || !slow {
                        a.turns[item as usize] = (i + 1) % n;
                    }
                    a.order[i] == real
                });
            }
            self.shadows[me] = Some(s);
        }
        for i in 0..n {
            let to = self.near[me][(i + start) % n];
            if to == from && gate || !self.accepts(to, me, item) {
                continue;
            }
            let slow = matches!(self.info[to].block, Block::Router | Block::Distributor) || self.info[to].block.instant();
            if age >= 1.0 || !slow {
                self.hubs[s].cycles[item as usize] = (start + i + 1) % n;
                self.hand(to, me, item);
                self.hubs[s].item = NO_ITEM;
            }
            return;
        }
    }

    /// `JunctionBuild.updateTile`
    fn cross(&mut self, me: usize, s: usize) {
        let wait = 26f32 / self.pace(me);
        for dir in 0..4 {
            let Some(&(item, since)) = self.crosses[s].lanes[dir].front() else { continue };
            let to = self.info[me].near[dir];
            if past(self.clock, since, wait) && to != NO && self.give(to, me, item) {
                self.crosses[s].lanes[dir].pop_front();
            }
        }
    }

    /// `canDump` of a bridge end, by side.
    fn open(&self, s: usize) -> [bool; 4] {
        self.spans[s].incoming.map(|x| !x)
    }

    /// `dump()` of a bridge end.
    fn hand_out(&mut self, me: usize, s: usize) {
        let items = self.spans[s].items;
        if total(&items) == 0 || self.near[me].is_empty() {
            return;
        }
        let from = self.turns.map_or(self.spans[s].cdump, |t| t % self.near[me].len());
        let (next, item) = self.dump(me, from, &items, NO_ITEM, self.open(s));
        self.spans[s].cdump = next;
        if item != NO_ITEM {
            self.spans[s].items[item as usize] -= 1;
        }
    }

    /// `BufferedItemBridgeBuild`
    fn bridge(&mut self, me: usize, s: usize) {
        let (now, pace) = (self.clock, self.pace(me));
        let b = &mut self.spans[s];
        if b.to == NO {
            return self.hand_out(me, s);
        }
        if b.buffer.len() < 14 {
            if let Some(item) = take(&mut b.items, &mut b.take, &self.kinds) {
                b.buffer.push_back((item, now));
            }
        }
        let ready = b.buffer.front().filter(|x| past(now, x.1, 74f32 / pace)).map(|x| x.0);
        if (now - b.accepted) as f32 >= 4f32 / pace {
            b.accepted = now;
            let to = b.to;
            if let Some(item) = ready {
                if self.give(to, me, item) {
                    self.spans[s].buffer.pop_front();
                }
            }
        }
    }

    /// `ItemBridgeBuild` with power
    fn phase(&mut self, me: usize, s: usize) {
        let runs = self.power_on && self.info[me].powered && self.spans[s].had_link;
        let pace = self.pace(me);
        let b = &mut self.spans[s];
        b.had_link = b.to != NO;
        if !b.had_link {
            // dumpAccumulate
            b.due += pace;
            while self.spans[s].due >= 1.0 {
                self.hand_out(me, s);
                self.spans[s].due -= 1.0;
            }
            return;
        }
        b.counter += runs as u32 as f32 * pace;
        while self.spans[s].counter >= 2.0 {
            let b = &mut self.spans[s];
            b.counter -= 2.0;
            let to = b.to;
            if let Some(item) = take(&mut b.items, &mut b.take, &self.kinds) {
                if !self.give(to, me, item) {
                    self.spans[s].items[item as usize] += 1;
                }
            }
        }
    }

    /// `items.get(item) / getMaximumAccepted(item)`
    fn load(&self, b: usize, item: u8) -> f32 {
        let info = &self.info[b];
        let have = match info.block {
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let b = &self.belts[info.slot];
                b.ids[..b.len].iter().filter(|&&i| i == item).count() as u32
            }
            crafter!() => self.ovens[info.slot].items[item as usize] as u32,
            plant!() => {
                let m = &self.shops[info.slot];
                let room = m.kind.room(item);
                return if room == 0 { 0.0 } else { m.items[item as usize] as f32 / room as f32 };
            }
            Block::Projector | Block::Dome => self.boosters[info.slot].items[item as usize] as u32,
            Block::Container | Block::Vault => self.stores[info.slot][item as usize] as u32,
            Block::Router | Block::Distributor => (self.hubs[info.slot].item == item) as u32,
            Block::Bridge | Block::Phase => self.spans[info.slot].items[item as usize] as u32,
            Block::Plastanium => self.trays[info.slot].items[item as usize] as u32,
            Block::MassDriver => self.drivers[info.slot].items[item as usize] as u32,
            _ => return 0.0,
        };
        have as f32 / info.block.capacity() as f32
    }

    /// `canUnload() && items.has(item)`
    fn gives(&self, b: usize, item: u8) -> bool {
        let info = &self.info[b];
        match info.block {
            crafter!() => self.ovens[info.slot].items[item as usize] > 0,
            plant!() => self.shops[info.slot].items[item as usize] > 0,
            Block::Projector | Block::Dome => self.boosters[info.slot].items[item as usize] > 0,
            Block::Container | Block::Vault => self.stores[info.slot][item as usize] > 0,
            Block::Plastanium => {
                let t = &self.trays[info.slot];
                t.dock != Dock::Load && t.items[item as usize] > 0
            }
            Block::MassDriver => self.drivers[info.slot].items[item as usize] > 0,
            _ => false,
        }
    }

    /// Sorts an unloader's partners for `item`, and says which gets it from which, if it moves.
    fn choose(&self, partners: &mut [Partner], item: u8) -> Option<(usize, usize)> {
        for p in partners.iter_mut() {
            p.load = self.load(p.who, item);
            p.used = (p.used + 1) % MAX;
        }
        // Lowest first, and containers after all others: takers that can't give, then by load, then the longest unused.
        partners.sort_by(|a, b| {
            self.info[a.who].block.stores()
                .cmp(&self.info[b.who].block.stores())
                .then((a.gives && !a.takes).cmp(&(b.gives && !b.takes)))
                .then((a.gives || !a.takes).cmp(&(b.gives || !b.takes)))
                .then(a.load.partial_cmp(&b.load).unwrap())
                .then(b.used.cmp(&a.used))
        });
        let to = partners.iter().position(|p| p.takes)?;
        let from = partners.iter().rposition(|p| p.gives)?;
        if partners[from].load == partners[to].load && partners[from].takes {
            return None;
        }
        partners[to].used = 0;
        partners[from].used = 0;
        Some((partners[to].who, partners[from].who))
    }

    /// `UnloaderBuild.updateTile`
    fn lifter(&mut self, me: usize, s: usize) {
        if self.lifters[s].partners.len() < 2 {
            return;
        }
        let boosted = !self.paces.is_empty();
        if boosted {
            // The timer is the bits of the game's float then, not a count.
            const SPEED: f32 = 60f32 / 11f32;
            let t = f32::from_bits(self.lifters[s].timer) + self.pace(me);
            self.lifters[s].timer = t.to_bits();
            if t < SPEED {
                return;
            }
        } else {
            self.lifters[s].timer += self.unit;
        }
        let t = if boosted { self.unload } else { self.lifters[s].timer };
        if t < self.unload {
            self.lifters[s].short = self.lifters[s].short.min(self.unload - t);
            return;
        }
        self.lifters[s].over = self.lifters[s].over.min(t - self.unload);
        // isPossibleItem: one neighbor gives and another takes.
        let possible = |w: &mut World, item: u8| {
            let (mut giver, mut taker, mut distinct) = (false, false, false);
            for k in 0..w.lifters[s].partners.len() {
                let who = w.lifters[s].partners[k].who;
                let (takes, gives) = (!w.info[who].block.stores() && w.accepts(who, me, item), w.gives(who, item));
                distinct |= giver && takes || taker && gives;
                giver |= gives;
                taker |= takes;
                (w.lifters[s].partners[k].takes, w.lifters[s].partners[k].gives) = (takes, gives);
            }
            distinct
        };
        let item = match self.lifters[s].item {
            Some(item) => possible(self, item).then_some(item),
            None => {
                let kinds = self.kinds;
                let last = kinds.place(self.lifters[s].last);
                (1..=kinds.len).map(|i| kinds.ids[(last + i) % kinds.len]).find(|&item| possible(self, item))
            }
        };
        let mut moved = false;
        if let Some(item) = item {
            self.lifters[s].last = item;
            let mut partners = std::mem::take(&mut self.lifters[s].partners);
            let swap = self.choose(&mut partners, item);
            if !self.shadows.is_empty() && self.shadows[me].is_some() {
                let mut shadow = self.shadows[me].take().unwrap();
                let Shadow { alts, same } = &mut *shadow;
                alts.retain_mut(|a| {
                    for p in &mut a.partners {
                        let q = partners.iter().find(|q| q.who == p.who).unwrap();
                        (p.takes, p.gives) = (q.takes, q.gives);
                    }
                    if self.choose(&mut a.partners, item) != swap {
                        return false;
                    }
                    let equal = a.partners.iter().zip(&partners).all(|(p, q)| (p.who, p.used) == (q.who, q.used));
                    if equal {
                        same.push(a.way);
                    }
                    !equal
                });
                self.shadows[me] = Some(shadow);
            }
            if let Some((to, from)) = swap {
                self.hand(to, me, item);
                self.lift(from, item);
                moved = true;
            }
            self.lifters[s].partners = partners;
        }
        let l = &mut self.lifters[s];
        if boosted {
            let (t, speed) = (f32::from_bits(l.timer), 60f32 / 11f32);
            l.timer = if moved { t - speed } else { t.min(speed) }.to_bits();
        } else if moved {
            l.timer -= self.unload;
        } else {
            l.timer = l.timer.min(self.unload);
            l.cut = true;
        }
    }

    /// `removeStack(item, 1)`
    fn lift(&mut self, b: usize, item: u8) {
        let info = self.info[b];
        match info.block {
            crafter!() => self.ovens[info.slot].items[item as usize] -= 1,
            plant!() => self.shops[info.slot].items[item as usize] -= 1,
            Block::Projector | Block::Dome => self.boosters[info.slot].items[item as usize] -= 1,
            Block::Container | Block::Vault => self.stores[info.slot][item as usize] -= 1,
            Block::Plastanium => {
                let t = &mut self.trays[info.slot];
                t.items[item as usize] -= 1;
                t.full = total(&t.items) > 0;
            }
            Block::MassDriver => self.drivers[info.slot].items[item as usize] -= 1,
            _ => unreachable!(),
        }
    }

    /// `StackConveyorBuild.updateTile`
    fn tray(&mut self, me: usize, s: usize) {
        let pace = self.pace(me);
        let t = &mut self.trays[s];
        if t.cooldown > 0.0 {
            t.cooldown = (t.cooldown - 4f32 / 60f32 * pace).max(0.0).min(2.0);
        }
        if !t.full || t.cooldown > 0.0 {
            return;
        }
        if t.last == NO_ITEM || t.items[t.last as usize] == 0 {
            t.last = self.kinds.all().iter().copied().find(|&i| t.items[i as usize] > 0).unwrap_or(NO_ITEM);
        }
        if t.dock == Dock::Unload {
            loop {
                let (items, last) = (self.trays[s].items, self.trays[s].last);
                let (next, item) = self.dump(me, self.trays[s].cdump, &items, last, [true; 4]);
                let t = &mut self.trays[s];
                t.cdump = next;
                if item == NO_ITEM {
                    return;
                }
                t.items[item as usize] -= 1;
                if t.items[item as usize] == 0 {
                    t.full = false;
                    t.last = NO_ITEM;
                    return;
                }
            }
        }
        if t.dock != Dock::Load || total(&t.items) >= 10 {
            let next = self.info[me].near[self.info[me].rot];
            if next == NO || self.info[next].block != Block::Plastanium {
                return;
            }
            let to = self.info[next].slot;
            if !self.trays[to].full {
                let (items, last) = (self.trays[s].items, self.trays[s].last);
                for i in 0..ITEMS {
                    self.trays[to].items[i] += items[i];
                }
                (self.trays[to].last, self.trays[to].full) = (last, true);
                self.trays[to].cooldown = 1.0;
                let t = &mut self.trays[s];
                (t.full, t.items, t.cooldown) = (false, [0; ITEMS], 2.0);
            }
        }
    }

    /// Shooters whose bolts have landed leave the queue: the `Time.run` of `updateTile`.
    fn leave(&mut self) {
        for b in std::mem::take(&mut self.leaving) {
            if b.at > self.now {
                self.leaving.push(b);
                continue;
            }
            let d = &mut self.drivers[self.info[b.to].slot];
            d.queue.retain(|&q| q != b.from);
            d.aim = Aim::Idle;
        }
    }

    /// `handlePayload`
    fn arrive(&mut self) {
        for b in std::mem::take(&mut self.bolts) {
            if b.at > self.now {
                self.bolts.push(b);
                continue;
            }
            let d = &mut self.drivers[self.info[b.to].slot];
            for i in self.kinds.all().iter().map(|&i| i as usize) {
                d.items[i] += b.items[i].min(240 - total(&d.items) as u16);
            }
            d.reload = 1.0;
        }
    }

    /// `MassDriverBuild.updateTile`
    fn driver(&mut self, me: usize, s: usize) {
        let works = self.power_on && self.info[me].powered;
        let pace = self.pace(me);
        let d = &mut self.drivers[s];
        d.works = works;
        if d.reload > 0.0 {
            d.reload = (d.reload - works as u32 as f32 * pace / 200.0).min(1.0).max(0.0);
        }
        if let Some(&q) = d.queue.first() {
            let from = &self.drivers[self.info[q].slot];
            if !(from.works && from.to == me && from.range) {
                self.drivers[s].queue.remove(0);
            }
        }
        let d = &mut self.drivers[s];
        let room = 120 - total(&d.items) as i32 >= 10;
        if d.aim == Aim::Idle {
            if !d.queue.is_empty() && room {
                d.aim = Aim::Accept;
            } else if d.range {
                d.aim = Aim::Shoot;
            }
        }
        if d.aim != Aim::Shoot {
            d.due += pace;
            while self.drivers[s].due >= 1.0 {
                self.drivers[s].due -= 1.0;
                let items = self.drivers[s].items;
                if total(&items) == 0 {
                    continue;
                }
                let (next, item) = self.dump(me, self.drivers[s].cdump, &items, NO_ITEM, [true; 4]);
                self.drivers[s].cdump = next;
                if item != NO_ITEM {
                    self.drivers[s].items[item as usize] -= 1;
                }
            }
        }
        if !works {
            return;
        }
        let d = &mut self.drivers[s];
        let room = 120 - total(&d.items) as i32 >= 10;
        if d.aim == Aim::Accept {
            if d.queue.is_empty() || !room {
                d.aim = Aim::Idle;
                return;
            }
            let first = d.queue[0];
            let shooter = self.drivers[self.info[first].slot].at;
            let d = &mut self.drivers[s];
            d.turned = driver::toward(d.turned, driver::angle(d.at, shooter), 5.0);
        } else if d.aim == Aim::Shoot {
            if !d.range || !d.queue.is_empty() && room {
                d.aim = Aim::Idle;
                return;
            }
            let (to, angle) = (d.to, d.angle);
            let t = self.info[to].slot;
            if total(&self.drivers[s].items) < 10 || 120 - (total(&self.drivers[t].items) as i32) < 10 {
                return;
            }
            if !self.drivers[t].queue.contains(&me) {
                self.drivers[t].queue.push(me);
            }
            if self.drivers[s].reload > 0.0001 {
                return;
            }
            let d = &mut self.drivers[s];
            d.turned = driver::toward(d.turned, angle, 5.0);
            let (turned, other) = (d.turned, &self.drivers[t]);
            if other.queue[0] == me
                && other.aim == Aim::Accept
                && driver::near(turned, angle, 2.0)
                && driver::near(other.turned, angle + 180.0, 2.0)
            {
                let d = &mut self.drivers[s];
                d.reload = 1.0;
                let (mut items, mut used) = ([0; ITEMS], 0);
                for i in self.kinds.all().iter().map(|&i| i as usize) {
                    items[i] = d.items[i].min(120 - used);
                    used += items[i];
                    d.items[i] -= items[i];
                }
                d.aim = Aim::Idle;
                let (mut flight, mut leaves) = (d.flight, d.leaves);
                if pace != 1.0 {
                    let from = d.at;
                    let end = self.drivers[t].at;
                    (flight, leaves) = (driver::flight(from, end, pace), driver::leaves(from, end, pace));
                }
                if let Some(flight) = flight {
                    self.bolts.push(Bolt { at: self.now + flight, from: me, to, items });
                }
                self.leaving.push(Bolt { at: self.now + leaves, from: me, to, items: [0; ITEMS] });
            }
        }
    }

    // ---- What tests and searches read ----

    /// Units of an item or liquid that all sinks together took, whole ones.
    pub fn delivered(&self, item: u8) -> u64 {
        if item >= ITEMS as u8 {
            return self.drained.iter().map(|v| v[item as usize - ITEMS]).sum::<f64>() as u64;
        }
        self.voids.iter().map(|v| v[item as usize]).sum()
    }
    /// How much of what it is there to make has left.
    pub fn made(&self) -> u64 {
        self.product.all().iter().map(|&i| self.delivered(i)).sum()
    }
    /// How much of anything else has left.
    pub fn leaked(&self) -> u64 {
        (0..STUFF as u8).filter(|i| !self.product.all().contains(i)).map(|i| self.delivered(i)).sum()
    }
    /// Per sink, in placement order, by item and liquid.
    pub fn voids(&self) -> Vec<[u64; STUFF]> {
        self.voids.iter().zip(&self.drained).map(|(v, d)| std::array::from_fn(|i| if i < ITEMS { v[i] } else { d[i - ITEMS] as u64 })).collect()
    }
    /// Another update order from now on.
    pub fn shuffle(&mut self, seed: u64) {
        let mut rng = Rng(seed);
        (1..self.order.len()).rev().for_each(|i| self.order.swap(i, rng.below(i + 1)));
    }
    /// `FeedCount::Pattern`: whether feed `k` brings an item in the next ticks. If the rule wants one it comes anyway.
    pub fn bring(&mut self, k: usize, item: bool) {
        self.sources[k].bring = item;
    }
    /// Stops feed `k` altogether, against the rule (`FeedCount::Pattern`, and liquids), or lets it go on.
    pub fn stop(&mut self, k: usize, stopped: bool) {
        self.sources[k].stopped = stopped;
    }
    /// An item now or none, whatever the rate says. A liquid keeps its rate.
    pub fn replay(&mut self, k: usize, item: bool) {
        let s = &mut self.sources[k];
        (s.bring, s.stopped) = (item, !item && s.item < ITEMS as u8);
    }
    /// Of each crafter and unit machine that `late` counts: the ticks it stood still.
    pub(crate) fn standing(&self) -> Vec<u64> {
        self.ovens.iter().filter(|o| o.last).map(|o| o.idle).chain(self.shops.iter().map(|m| m.starved)).collect()
    }
    /// Of each feed: the items waiting, the debt, and the rate's numerator and denominator.
    pub fn tabs(&self) -> Vec<(u32, u32, u32, u32)> {
        self.sources.iter().map(|s| (s.stock, s.debt, s.num, s.den)).collect()
    }
    pub(crate) fn is_liquid(&self, k: usize) -> bool {
        self.sources[k].item >= ITEMS as u8
    }
    pub(crate) fn brought(&self) -> Vec<u64> {
        self.sources.iter().map(|s| s.brought).collect()
    }
    pub(crate) fn stock(&self, k: usize) -> u32 {
        self.sources[k].stock
    }
    // For `split`, which follows only the belts, and the smelters as counters.

    /// Belts and other blocks that hold items and move, without smelters and sinks.
    pub(crate) fn movers(&self) -> Vec<usize> {
        (0..self.info.len()).filter(|&b| self.info[b].block.updates() && !matches!(self.info[b].block, crafter!() | Block::Void | Block::Unloader | Block::Drain | Block::WaterExtractor) && !self.info[b].block.is_pipe()).collect()
    }
    /// Empties the smelters, and forgets what only the update order would use.
    pub(crate) fn still(&mut self) {
        self.belts.iter_mut().for_each(|b| (b.nap, b.sleeping) = (0, false));
        self.ovens.iter_mut().for_each(|o| (o.items, o.dumped) = ([0; ITEMS], self.clock));
        self.spans.iter_mut().for_each(|s| s.cdump = 0);
        // Nothing with a link moves in the first tick anyway (`Span::had_link`).
        self.power_on = true;
        self.order.clear();
    }
    /// How many ways there are for the ends of bridges to begin their round, and which one is next.
    pub(crate) fn ends(&self) -> usize {
        (0..self.info.len()).filter(|&b| matches!(self.info[b].block, Block::Bridge | Block::Phase) && !self.sends(b)).map(|b| self.near[b].len()).max().unwrap_or(1).max(1)
    }
    pub(crate) fn turn_to(&mut self, turn: usize) {
        self.turns = Some(turn);
    }
    /// Only these blocks are updated next, and only smelters in `room` take the item. How much they hold.
    pub(crate) fn still_with(&mut self, order: &[usize], item: u8, room: usize) -> Vec<u32> {
        self.order = order.to_vec();
        self.ovens.iter_mut().enumerate().for_each(|(s, o)| o.items[item as usize] = if room >> s & 1 == 1 { 0 } else { o.recipe.capacity });
        self.stores(item)
    }
    pub(crate) fn stores(&self, item: u8) -> Vec<u32> {
        self.ovens.iter().map(|o| o.items[item as usize] as u32).collect()
    }
    /// The belts and feeds of one item, whatever else is about, and all flip bits.
    pub(crate) fn traces(&self, item: u8, belts: &[usize]) -> (Vec<u32>, Vec<u32>) {
        let mut out = vec![];
        for &b in belts {
            if let Block::Bridge | Block::Phase = self.info[b].block {
                let s = &self.spans[self.info[b].slot];
                out.extend([s.items[item as usize] as u32, s.counter as u32, s.had_link as u32]);
                if !s.phase {
                    out.push((self.clock - s.accepted).min(4) as u32);
                    out.extend(s.buffer.iter().map(|x| (self.clock - x.1).min(74) as u32));
                }
                continue;
            }
            let b = &self.belts[self.info[b].slot];
            out.push(b.len as u32);
            (0..b.len).for_each(|i| out.extend([b.ids[i] as u32, b.ys[i].to_bits()]));
            out.extend([b.minitem.to_bits(), b.mid as u32]);
        }
        self.sources.iter().filter(|s| s.item == item).for_each(|s| out.extend([s.stock, s.debt]));
        (out, self.gates.iter().map(|g| g.flips as u32).collect())
    }
    /// Whether anything but the item is about, or the item got out.
    pub(crate) fn stray(&self, item: u8) -> bool {
        self.voids.iter().any(|v| v.iter().any(|&n| n > 0))
            || self.movers().iter().any(|&b| self.holds(b).iter().enumerate().any(|(i, &n)| i != item as usize && n > 0))
    }

    pub(crate) fn vented(&mut self, order: &[usize], vents: Vec<(bool, [usize; 2])>, now: i64) {
        self.sources.clear();
        self.order = order.to_vec();
        self.vents = Some(vents);
        self.now = now;
    }
    /// Like `still`, but what the crafters made stays.
    pub(crate) fn still_vented(&mut self) {
        self.belts.iter_mut().for_each(|b| (b.nap, b.sleeping) = (0, false));
        self.ovens.iter_mut().for_each(|o| (o.cdump, o.dumped) = (0, self.clock));
        self.order.clear();
    }
    /// An unloader that moves what crafters use between two of them, straight or through a sorter that both touch, and
    /// nowhere else. `flows` comes from `apart`.
    pub fn pull(&self, flows: &[(usize, usize, u8)]) -> Result<Option<split::Pull>, String> {
        let product = self.product.ids[0];
        let all: Vec<usize> = flows.iter().filter(|f| f.2 != product && self.info[f.0].block == Block::Unloader).map(|f| f.0).collect();
        let Some(&u) = all.first() else { return Ok(None) };
        let l = &self.lifters[self.info[u].slot];
        let (ends, ways): (Vec<usize>, Vec<usize>) = l.partners.iter().map(|p| p.who).partition(|&b| self.info[b].block.crafts());
        let near = |g: usize| ends.iter().all(|b| self.near[g].contains(b));
        // With a sorter for a taker, which holds nothing, each turn moves an item: it never finds equal loads.
        let good = all.iter().all(|&b| b == u) && l.item.is_none() && ends.len() == 2 && ways.len() == 1
            && self.info[ways[0]].block == Block::Sorter && self.gates[self.info[ways[0]].slot].item == product && near(ways[0])
            && flows.iter().filter(|f| f.1 == ways[0] && f.2 != product).all(|f| ends.contains(&f.0));
        if !good {
            return Err(format!("the unloader {u} is not one between two crafters and a sorter of what they make"));
        }
        let ends = [ends[0], ends[1]].map(|b| self.info[b].slot);
        let r = split::one(ends.iter().map(|&s| self.ovens[s].recipe)).ok_or("an unloader between different crafters")?;
        // Its turns come at most 6 ticks apart and go round these items.
        let round = 6 * (r.takes.len() + r.makes.len());
        let within = (round..=r.time as usize).find(|n| r.time as usize % n == 0).ok_or("an unloader too slow for so short a craft")?;
        Ok(Some(split::Pull { ends, within }))
    }
    /// The unloader's turn in `split::vent`.
    fn vent_pull(&mut self, me: usize, s: usize) {
        let (turn, second) = self.haul;
        let ends: Vec<usize> = self.lifters[s].partners.iter().map(|p| p.who).filter(|&b| self.info[b].block.crafts()).collect();
        let product = self.product.ids[0];
        let has = |w: &World, b: usize| w.ovens[w.info[b].slot].items[product as usize];
        let most = ends.iter().map(|&b| has(self, b)).max().unwrap_or(0);
        let from: Vec<usize> = ends.into_iter().filter(|&b| has(self, b) == most).collect();
        let to = self.lifters[s].partners.iter().map(|p| p.who).find(|&b| !self.info[b].block.crafts() && self.accepts(b, me, product));
        self.hauled = turn || most == 0 || to.is_none();
        if let (true, true, Some(to)) = (turn, most > 0, to) {
            self.hand(to, me, product);
            self.lift(from[second as usize % from.len()], product);
        }
    }
    pub(crate) fn haul(&mut self, turn: bool, second: bool) {
        (self.haul, self.hauled) = ((turn, second), true);
    }
    pub(crate) fn hauled(&self) -> bool {
        self.hauled
    }
    pub(crate) fn smelters(&self) -> Vec<usize> {
        (0..self.info.len()).filter(|&b| self.info[b].block.crafts()).collect()
    }

    pub(crate) fn recipes(&self) -> Vec<&'static Recipe> {
        self.ovens.iter().map(|o| o.recipe).collect()
    }

    /// Checks that all crafters make the same item, that every belt and every side of a gate or sorter serves one item, that
    /// nothing but what they make can leave, and that only crafters, belts, sorters and gates touch items. Update order and neighbor orders play no part in it.
    /// What can go where: block, from where, item.
    pub fn apart(&self) -> Result<Vec<(usize, usize, u8)>, String> {
        let all = self.recipes();
        if !self.shops.is_empty() {
            return Err("`split` leaves unit factories out: use `run`, `forever`, `adversary` or `drift`".into());
        }
        if !self.paces.is_empty() {
            return Err("`split` leaves projectors out: use `run`, `adversary` or `drift`".into());
        }
        if all.iter().any(|r| !r.draws.is_empty()) {
            return Err("what a separator makes is random: only `run`, `adversary` and `drift` know it".into());
        }
        // Liquids are left out: they are taken to be there all the time.
        let product = split::one(all.iter().map(|r| (r.makes.first().map_or(NO_ITEM, |m| m.0), r.makes.len()))).filter(|p| p.1 == 0 || p.1 == 1 && self.product.all() == [p.0]);
        let Some((product, _)) = product.filter(|p| all.iter().all(|r| r.needs(p.0) == 0)) else {
            return Err("only for crafters that all make the same item, and use none of it".into());
        };
        let mut flows: Vec<(usize, usize, u8)> = self.sources.iter().filter(|s| s.item < ITEMS as u8).map(|s| (s.entry, s.back, s.item)).collect();
        for (b, info) in self.info.iter().enumerate().filter(|(_, i)| i.block.crafts()) {
            debug_assert!(info.powered || !info.block.uses_power());
            flows.extend(self.near[b].iter().filter(|&&n| !self.info[n].block.crafts() && self.may_take(n, b)).filter(|_| product != NO_ITEM).map(|&n| (n, b, product)));
        }
        for (b, info) in self.info.iter().enumerate().filter(|(_, i)| i.block == Block::Unloader) {
            let l = &self.lifters[info.slot];
            for p in l.partners.iter().filter(|p| self.info[p.who].block.crafts()) {
                flows.extend(self.kinds.all().iter().copied().filter(|&i| l.item.is_none_or(|x| x == i)).map(|i| (b, p.who, i)));
            }
        }
        let mut on = vec![];
        let mut at = 0;
        while at < flows.len() {
            let (b, src, item) = flows[at];
            at += 1;
            let info = &self.info[b];
            let to: Vec<usize> = match info.block {
                crafter!() => vec![],
                Block::Void if item == product => vec![],
                Block::Unloader => self.near[b].clone(),
                Block::Conveyor | Block::Titanium | Block::Armored => vec![info.near[info.rot]],
                Block::Bridge | Block::Phase => {
                    let s = &self.spans[info.slot];
                    if s.to != NO { vec![s.to] } else { (0..4).filter(|&d| !s.incoming[d]).map(|d| info.near[d]).collect() }
                }
                Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow => {
                    let side = self.side(b, src);
                    let (front, sides) = (info.near[(side + 2) % 4], [info.near[(side + 1) % 4], info.near[(side + 3) % 4]]);
                    let g = &self.gates[info.slot];
                    let ends = match info.block {
                        Block::Overflow | Block::Underflow => vec![front, sides[0], sides[1]],
                        kind if (item == g.item) != (kind == Block::InvertedSorter) => vec![front],
                        _ => sides.to_vec(),
                    };
                    ends.into_iter().filter(|&n| n == NO || !(self.info[src].block.instant() && self.info[n].block.instant())).collect()
                }
                kind => return Err(format!("{} at {b} may get {}", kind.name(), NAMES[item as usize])),
            };
            for n in to {
                if n != NO && self.may_take(n, b) && self.info[n].block.recipe().is_none_or(|r| r.needs(item) > 0) {
                    on.push(((b, src, item), (n, b, item)));
                    if !flows.contains(&(n, b, item)) {
                        flows.push((n, b, item));
                    }
                }
            }
        }
        // A gate or sorter refuses what no block behind it could take, and stays as it is.
        let mut taken: Vec<_> = flows.iter().copied().filter(|f| !self.info[f.0].block.instant()).collect();
        while let Some((f, _)) = on.iter().find(|(f, n)| taken.contains(n) && !taken.contains(f)) {
            taken.push(*f);
        }
        let flows = taken;
        // A sorter passes the items it doesn't turn aside straight on, without a flip bit.
        let flips = |b: usize, item: u8| {
            let (kind, g) = (self.info[b].block, &self.gates[self.info[b].slot]);
            matches!(kind, Block::Overflow | Block::Underflow) || (item == g.item) == (kind == Block::InvertedSorter)
        };
        for &(b, src, item) in &flows {
            let block = self.info[b].block;
            for &(c, other, thing) in &flows {
                if b == c && item != thing && (block.is_belt() || matches!(block, Block::Bridge | Block::Phase) || block.instant() && src == other && self.info[src].block != Block::Unloader && flips(b, item) && flips(b, thing)) {
                    return Err(format!("the {} {b} carries both {} and {}", block.name(), NAMES[item as usize], NAMES[thing as usize]));
                }
            }
        }
        Ok(flows)
    }
    /// The feeds with a choice in the next tick.
    pub fn free(&self) -> u32 {
        self.sources.iter().enumerate().filter(|(_, s)| s.item < ITEMS as u8 && s.debt + s.num < s.den).map(|(k, _)| 1 << k).sum()
    }
    /// Per feed, in the order they were given.
    pub fn fed(&self) -> Vec<u64> {
        self.sources.iter().map(|s| if s.item < ITEMS as u8 { s.fed } else { s.poured as u64 }).collect()
    }
    /// Finished crafts per smelter, in placement order.
    pub fn crafts(&self) -> Vec<u64> {
        self.ovens.iter().map(|o| o.crafts).collect()
    }
    /// The part of the work, in crafter-ticks a tick, that can be left out if only `rate` a second is asked for.
    pub fn spare_at(&self, rate: f64) -> Result<(u64, u64), String> {
        if !self.paces.is_empty() {
            return Err("with projectors only full speed can be asked for".into());
        }
        let last: Vec<&'static Recipe> = self.ovens.iter().filter(|o| o.last).map(|o| o.recipe).collect();
        let Some(r) = last.first().filter(|r| last.iter().all(|x| x == *r)) else {
            return Err("only for a print with one kind of crafter at the end".into());
        };
        let gives: u64 = self.product.all().iter().map(|&i| r.gives(i) as u64).sum();
        if gives == 0 {
            return Err("only for a print that makes items".into());
        }
        let (ask, of) = a_tick(rate);
        let den = gives * of;
        let num = (last.len() as u64 * den).checked_sub(ask * r.time as u64).ok_or("more than it can make")?;
        let part = gcd(num, den);
        Ok((num / part, den / part))
    }
    /// Ticks that the crafters at the end have stood still, all together.
    pub fn late(&self) -> u64 {
        self.ovens.iter().filter(|o| o.last).map(|o| o.idle).chain(self.shops.iter().map(|m| m.starved)).sum()
    }
    /// Of each crafter: the ticks of a craft, and how much of what the print is there for it makes.
    pub fn times(&self) -> (Vec<u32>, Vec<u64>) {
        let gives = |r: &Recipe| self.product.all().iter().map(|&i| r.gives(i) as u64).sum::<u64>();
        self.ovens.iter().map(|o| (o.recipe.time, gives(o.recipe))).unzip()
    }
    /// Whether each smelter has power, in placement order.
    /// Ticks each smelter has stood still, for want of items, room or power.
    pub fn idle(&self) -> Vec<u64> {
        self.ovens.iter().map(|o| o.idle).collect()
    }
    pub fn powered(&self) -> Vec<bool> {
        self.info.iter().filter(|i| i.block.crafts()).map(|i| i.powered || !i.block.uses_power()).collect()
    }
    /// Counts of items by kind in a building.
    pub fn holds(&self, b: usize) -> [u32; ITEMS] {
        let info = &self.info[b];
        let mut out: Items = [0; ITEMS];
        match info.block {
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let b = &self.belts[info.slot];
                b.ids[..b.len].iter().for_each(|&i| out[i as usize] += 1);
            }
            crafter!() => out = self.ovens[info.slot].items,
            plant!() => out = self.shops[info.slot].items,
            Block::Projector | Block::Dome => out = self.boosters[info.slot].items,
            Block::Container | Block::Vault => out = self.stores[info.slot],
            Block::Router | Block::Distributor if self.hubs[info.slot].item != NO_ITEM => {
                out[self.hubs[info.slot].item as usize] = 1
            }
            Block::Junction => self.crosses[info.slot].lanes.iter().flatten().for_each(|x| out[x.0 as usize] += 1),
            Block::Bridge | Block::Phase => {
                out = self.spans[info.slot].items;
                self.spans[info.slot].buffer.iter().for_each(|x| out[x.0 as usize] += 1);
            }
            Block::Plastanium => out = self.trays[info.slot].items,
            Block::MassDriver => out = self.drivers[info.slot].items,
            _ => {}
        }
        out.map(|n| n as u32)
    }
    /// Each building's neighbors, in the order the game would try them.
    pub fn neighbors(&self) -> &[Vec<usize>] {
        &self.near
    }

    /// The full state as numbers, the same as game/Compare.java writes.
    pub fn state(&self, out: &mut Vec<u32>) {
        self.write(out, Write::State, None)
    }
    /// `state`, one list per building in placement order, then the update order and the feeds.
    pub fn state_groups(&self) -> Vec<Vec<u32>> {
        let (mut out, mut ends) = (vec![], vec![]);
        self.write(&mut out, Write::State, Some(&mut ends));
        ends.push(out.len());
        let mut start = 0;
        ends.iter().map(|&e| out[std::mem::replace(&mut start, e)..e].to_vec()).collect()
    }
    /// Equal keys have equal futures: totals are left out, and ages past their use are capped.
    pub fn key(&self, out: &mut Vec<u32>) {
        self.write(out, Write::Key, None)
    }
    /// `key` without the small change: crafts by their steps, unloader timers to 1/11 tick.
    pub(crate) fn shape(&self, out: &mut Vec<u32>) {
        self.write(out, Write::Shape, None)
    }

    /// Starts to watch how near the unloaders' timers come to acting at another tick.
    pub(crate) fn probe(&mut self) {
        for l in &mut self.lifters {
            (l.short, l.over, l.cut) = (u32::MAX, u32::MAX, false);
        }
    }
    /// Timer, short, over, cut of each unloader.
    pub(crate) fn timers(&self) -> Vec<(u32, u32, u32, bool)> {
        self.lifters.iter().map(|l| (l.timer, l.short, l.over, l.cut)).collect()
    }
    pub(crate) fn slips(&self) -> &[usize] {
        &self.slips
    }
    pub(crate) fn roots(&self) -> Vec<f32> {
        self.ovens.iter().map(|o| o.root).collect()
    }
    /// The same place in the pattern, with other fractions.
    pub(crate) fn refit(&mut self, roots: &[f32], timers: &[u32]) {
        for (o, &r) in self.ovens.iter_mut().zip(roots) {
            (o.root, o.progress) = (r, r);
            (0..o.adds).for_each(|_| o.progress += 1f32 / o.recipe.time as f32);
        }
        self.lifters.iter_mut().zip(timers).for_each(|(l, &t)| l.timer = t);
    }

    fn write(&self, out: &mut Vec<u32>, how: Write, mut ends: Option<&mut Vec<usize>>) {
        out.clear();
        let (key, shape) = (how != Write::State, how == Write::Shape);
        let age = |t: i64, cap: i64| (self.clock - t).min(cap) as u32;
        let id = |i: usize| i as u32; // NO is -1
        let kinds = &self.kinds;
        let boosted = !self.paces.is_empty();
        for (me, info) in self.info.iter().enumerate() {
            let s = info.slot;
            match info.block {
                Block::Conveyor | Block::Titanium | Block::Armored => {
                    let b = &self.belts[s];
                    out.push(b.len as u32);
                    for i in 0..b.len {
                        out.extend([b.ids[i] as u32, b.ys[i].to_bits()]);
                    }
                    out.extend([b.minitem.to_bits(), b.mid as u32, b.nap]);
                }
                crafter!() => {
                    let o = &self.ovens[s];
                    out.extend(kinds.of(&o.items));
                    out.extend([if shape { o.adds } else { o.progress.to_bits() }, o.cdump as u32, if o.recipe.outputs_items() { age(o.dumped, 5) } else { 0 }]);
                    if !o.recipe.draws.is_empty() {
                        out.push(o.seed as u32);
                    }
                }
                Block::Router | Block::Distributor => {
                    let h = &self.hubs[s];
                    if h.item == NO_ITEM {
                        out.push(u32::MAX);
                    } else {
                        let age = h.age.min(1.0);
                        out.extend([h.item as u32, id(h.from), if boosted { age.to_bits() } else { (age * 8.0) as u32 }]);
                    }
                    out.extend(kinds.all().iter().map(|&i| h.cycles[i as usize] as u32));
                }
                Block::Junction => {
                    for lane in &self.crosses[s].lanes {
                        out.push(lane.len() as u32);
                        lane.iter().for_each(|&(i, t)| out.extend([i as u32, age(t, 26)]));
                    }
                }
                Block::Bridge | Block::Phase => {
                    let b = &self.spans[s];
                    out.extend(kinds.of(&b.items));
                    out.extend([b.take as u32, b.cdump as u32]);
                    if b.phase {
                        out.extend([if boosted { b.counter.to_bits() } else { b.counter as u32 }, b.had_link as u32]);
                        if boosted {
                            out.push(b.due.to_bits());
                        }
                    } else {
                        out.extend([age(b.accepted, 4), b.buffer.len() as u32]);
                        b.buffer.iter().for_each(|&(i, t)| out.extend([i as u32, age(t, 74)]));
                    }
                }
                Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow => {
                    out.push(self.gates[s].flips as u32)
                }
                Block::Unloader => {
                    let l = &self.lifters[s];
                    out.push(if boosted { l.timer } else if shape { (l.timer * 11 + (1 << 20)) >> 21 } else if key { l.timer } else { (l.timer as f32 / 2097152.0).to_bits() });
                    if l.item.is_none() {
                        out.push(l.last as u32);
                    }
                    for p in &l.partners {
                        // Only the order of the uses matters.
                        let used = if key { l.partners.iter().filter(|q| q.used < p.used).count() as u32 } else { p.used };
                        out.extend([id(p.who), used]);
                    }
                }
                Block::Plastanium => {
                    let t = &self.trays[s];
                    out.extend([t.dock as u32, t.full as u32, t.cooldown.to_bits(), t.last as i8 as u32]);
                    out.extend(kinds.of(&t.items));
                    out.push(t.cdump as u32);
                }
                Block::MassDriver => {
                    let d = &self.drivers[s];
                    out.extend(kinds.of(&d.items));
                    out.extend([d.aim as u32, d.turned.to_bits(), d.reload.to_bits()]);
                    out.extend([d.cdump as u32, d.queue.len() as u32]);
                    out.extend(d.queue.iter().map(|&q| id(q)));
                    if boosted {
                        out.push(d.due.to_bits());
                    }
                }
                plant!() => {
                    out.extend(kinds.of(&self.shops[s].items));
                    self.shops[s].state(key, out);
                }
                Block::Projector | Block::Dome => {
                    let b = &self.boosters[s];
                    out.extend(kinds.of(&b.items));
                    out.extend(b.state());
                }
                Block::Container | Block::Vault => out.extend(kinds.of(&self.stores[s])),
                Block::Drain | Block::Node | Block::LargeNode | Block::LiquidJunction => {}
                Block::Void if !key => out.extend(kinds.all().iter().map(|&i| self.voids[s][i as usize] as u32)),
                _ => {}
            }
            if info.tank != NO && info.block != Block::Drain {
                let t = &self.tanks[info.tank];
                out.extend(t.amount.iter().map(|a| a.to_bits()));
                out.push(t.current as u32);
                if info.block.is_conduit() {
                    out.push(t.nap);
                } else if matches!(info.block, Block::BridgeConduit | Block::PhaseConduit) && !key {
                    out.push(t.warmup.to_bits());
                } else if matches!(info.block, Block::BridgeConduit | Block::PhaseConduit) {
                    out.extend([t.warmup.to_bits(), t.had_link as u32]);
                }
            }
            if boosted && info.block.boosted() {
                let p = &self.paces[me];
                out.extend([p.scale.to_bits(), p.left.to_bits()]);
            }
            if let Some(ends) = &mut ends {
                ends.push(out.len());
            }
        }
        if !key && !self.born.is_empty() {
            let count = self.born.iter().enumerate().map(|(i, &n)| (i as u64 + 1) * n).sum::<u64>();
            out.extend([self.born.iter().sum::<u64>() as u32, count as u32]);
        }
        out.push(self.order.len() as u32);
        out.extend(self.order.iter().map(|&i| id(i)));
        if key {
            // Where the coarse clock stands between two of its steps.
            let time = self.base + self.now;
            if time >= 1 << 24 && self.timing == Timing::Float && !self.exact_clock {
                let step = 1i64 << (time.ilog2() - 23);
                out.push((time % (2 * step)) as u32);
            }
            for s in self.shadows.iter().flatten() {
                for a in &s.alts {
                    out.push(a.way as u32);
                    out.extend(kinds.all().iter().map(|&i| a.turns[i as usize] as u32));
                    for p in &a.partners {
                        out.extend([id(p.who), a.partners.iter().filter(|q| q.used < p.used).count() as u32]);
                    }
                }
            }
            for b in self.bolts.iter().chain(&self.leaving) {
                out.extend([(b.at - self.now) as u32, id(b.from), id(b.to)]);
                out.extend(kinds.of(&b.items));
            }
        }
        for s in self.sources.iter().filter(|s| s.item < ITEMS as u8) {
            match self.feed {
                FeedCount::Float => out.push(s.acc.to_bits()),
                FeedCount::Exact => out.extend([(s.exact >> 32) as u32, s.exact as u32]),
                // The game knows no debt.
                FeedCount::Pattern if !key => out.push(s.stock),
                FeedCount::Pattern => out.extend([s.stock, s.debt]),
            }
        }
    }
}
