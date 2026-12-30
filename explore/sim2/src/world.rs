//! Placed buildings and the update of one tick. Each function names the game method it restates.
use crate::*;
use std::collections::VecDeque;

pub const NO: usize = usize::MAX;
const ITEMS: usize = KINDS + 1;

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
}
impl Place {
    pub fn new(block: Block, x: i32, y: i32, rot: usize) -> Place {
        Place { block, x, y, rot, item: None, to: None, links: None }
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
}

#[derive(Clone, Copy, Debug)]
struct Info {
    block: Block,
    rot: usize,
    /// Index into the state list of the block's kind.
    slot: usize,
    /// `nearby(dir)`, for 1x1 blocks.
    near: [usize; 4],
    powered: bool,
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
    items: [u32; ITEMS],
    progress: f32,
    cdump: usize,
    dumped: i64,
    crafts: u64,
    idle: u64,
    /// Progress when this craft began, and the steps since.
    root: f32,
    adds: u32,
}

#[derive(Clone, Debug)]
struct Hub {
    item: u8,
    from: usize,
    /// Eighths of a tick since the item came, up to 8.
    age: u32,
    cycles: [usize; ITEMS],
}

#[derive(Clone, Debug, Default)]
struct Cross {
    lanes: [VecDeque<(u8, i64)>; 4],
}

#[derive(Clone, Debug)]
struct Span {
    phase: bool,
    items: [u32; ITEMS],
    take: usize,
    /// The valid link's target.
    to: usize,
    to_side: usize,
    /// Sides that face an incoming link.
    incoming: [bool; 4],
    buffer: VecDeque<(u8, i64)>,
    accepted: i64,
    counter: u32,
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
    items: [u32; ITEMS],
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
    items: [u32; ITEMS],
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
    cdump: usize,
}

/// A bolt under way, or a shooter that leaves its receiver's queue.
#[derive(Clone, Debug)]
struct Bolt {
    at: i64,
    from: usize,
    to: usize,
    items: [u32; ITEMS],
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
    micro: u64,
    exact: u64,
    fed: u64,
    /// Of `FeedCount::Uneven`: how far behind the rate it may still fall, and what it is up to.
    debt: u64,
    came: bool,
    mood: Mood,
    left: u64,
    dice: u64,
}
/// How an uneven inlet brings its items for a while.
#[derive(Clone, Copy, Debug)]
enum Mood {
    /// As little as it may.
    Late,
    Flood,
    /// With this chance in 256 a tick.
    Some(u64),
    /// Never more waiting than this.
    Upto(u64),
}
impl Source {
    fn uneven(&mut self) {
        let mut rng = Rng(self.dice);
        if self.left == 0 {
            self.left = 1 + [20, 200, 2000][rng.below(3)] * (rng.below(256) as u64 + 1) / 64;
            self.mood = match rng.below(6) {
                0 | 1 => Mood::Late,
                2 | 3 => Mood::Flood,
                4 => Mood::Some(rng.below(256) as u64),
                _ => Mood::Upto(1 + rng.below(4) as u64),
            };
        }
        self.left -= 1;
        self.debt += self.micro;
        let due = self.debt >= WHOLE;
        self.came = due
            || match self.mood {
                Mood::Late => false,
                Mood::Flood => true,
                Mood::Some(p) => (rng.below(256) as u64) < p,
                Mood::Upto(n) => self.exact < n * WHOLE,
            };
        self.dice = rng.0;
        if self.came {
            self.debt = if due { self.debt - WHOLE } else { 0 };
            self.exact += WHOLE;
        }
    }
}
/// Exact feeds count in units of 1/60,000,000 item.
const WHOLE: u64 = 60_000_000;

#[derive(Clone, Debug)]
pub struct World {
    /// Ticks so far.
    pub now: i64,
    /// The first 20 pauses after tick `SETTLED`: the tick and which smelter stood still.
    pub pauses: Vec<(i64, usize)>,
    /// `Time.time`, always whole.
    clock: i64,
    base: i64,
    timing: Timing,
    feed: FeedCount,
    info: Vec<Info>,
    near: Vec<Vec<usize>>,
    belts: Vec<Belt>,
    ovens: Vec<Oven>,
    hubs: Vec<Hub>,
    crosses: Vec<Cross>,
    spans: Vec<Span>,
    gates: Vec<Gate>,
    lifters: Vec<Lifter>,
    trays: Vec<Tray>,
    drivers: Vec<Driver>,
    bolts: Vec<Bolt>,
    leaving: Vec<Bolt>,
    /// Items each void took, by item.
    voids: Vec<[u64; ITEMS]>,
    sources: Vec<Source>,
    /// Smelters whose craft took other than 40 steps in this tick.
    slips: Vec<usize>,
    exact_clock: bool,
    /// By building; empty if none are followed.
    shadows: Vec<Option<Box<Shadow>>>,
    order: Vec<usize>,
    cursor: isize,
    power_on: bool,
    unit: u32,
    unload: u32,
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

/// `linkValid` of a node: the target's edge is less than its range from the node's center.
fn laser(node: &Place, other: &Place) -> bool {
    let range = node.block.laser().0;
    // In half tiles, relative to the node's center.
    let (cx, cy) = (2 * node.x + node.block.size(), 2 * node.y + node.block.size());
    let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + other.block.size())).max(0);
    let (dx, dy) = (gap(cx, other.x), gap(cy, other.y));
    dx * dx + dy * dy < 4 * range * range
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

/// The game's item id order after `takeRotation`, and the next rotation.
fn take(items: &mut [u32; ITEMS], rotation: &mut usize) -> Option<u8> {
    for i in 0..KINDS {
        let k = (i + *rotation) % KINDS;
        if items[k] > 0 {
            items[k] -= 1;
            *rotation = (k + 1) % KINDS;
            return Some(k as u8);
        }
    }
    None
}
/// `Time.time >= since + wait` in floats
fn past(clock: i64, since: i64, wait: i64) -> bool {
    clock as f32 >= since as f32 + wait as f32
}

/// Ticks that a print gets to come up to speed before its pauses are noted.
pub const SETTLED: i64 = 6000;

/// `Integer.MAX_VALUE`, where the unloader's counters wrap.
pub const MAX: u32 = i32::MAX as u32;

fn total(items: &[u32; ITEMS]) -> u32 {
    items.iter().sum()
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
            info: vec![],
            near,
            belts: vec![],
            ovens: vec![],
            hubs: vec![],
            crosses: vec![],
            spans: vec![],
            gates: vec![],
            lifters: vec![],
            trays: vec![],
            drivers: vec![],
            bolts: vec![],
            leaving: vec![],
            voids: vec![],
            sources: vec![],
            slips: vec![],
            shadows: vec![],
            exact_clock: options.exact_clock,
            order: (0..n).filter(|&i| places[i].block.updates()).collect(),
            cursor: -1,
            power_on: options.power_first,
            unit,
            unload,
        };
        for (i, p) in places.iter().enumerate() {
            let mut sides = [NO; 4];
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
                Block::Smelter | Block::Mixer => {
                    w.ovens.push(Oven { items: [0; ITEMS], progress: 0.0, cdump: 0, dumped: 0, crafts: 0, idle: 0, root: 0.0, adds: 0 });
                    w.ovens.len() - 1
                }
                Block::Router | Block::Distributor => {
                    w.hubs.push(Hub { item: NO_ITEM, from: NO, age: 0, cycles: [0; ITEMS] });
                    w.hubs.len() - 1
                }
                Block::Junction => {
                    w.crosses.push(Cross::default());
                    w.crosses.len() - 1
                }
                Block::Bridge | Block::Phase => {
                    let link = |i: usize| -> Option<(usize, usize)> {
                        let a = &places[i];
                        let (x, y) = a.to?;
                        let range = if a.block == Block::Bridge { 4 } else { 12 };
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
                    w.spans.push(Span {
                        phase: p.block == Block::Phase,
                        items: [0; ITEMS],
                        take: 0,
                        to,
                        to_side,
                        incoming,
                        buffer: VecDeque::new(),
                        accepted: 0,
                        counter: 0,
                        had_link: false,
                        cdump: 0,
                    });
                    w.spans.len() - 1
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
                    w.lifters.push(Lifter { item: p.item, timer: 0, short: u32::MAX, over: u32::MAX, cut: false, last: PYRATITE, partners });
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
                        cdump: 0,
                    };
                    if let Some(j) = to {
                        let end = center(&places[j]);
                        let (x, y) = (at.0 - end.0, at.1 - end.1);
                        d.to = j;
                        d.range = x * x + y * y < driver::RANGE * driver::RANGE;
                        d.angle = driver::angle(at, end);
                        d.flight = driver::flight(at, end);
                        d.leaves = driver::leaves(at, end);
                    }
                    w.drivers.push(d);
                    w.drivers.len() - 1
                }
                Block::Node | Block::BigNode => 0,
                Block::Void => {
                    w.voids.push([0; ITEMS]);
                    w.voids.len() - 1
                }
            };
            w.info.push(Info { block: p.block, rot: p.rot, slot, near: sides, powered: on[i] });
        }
        for f in &site.feeds {
            let rate = options.rate(f.item, f.rate);
            w.sources.push(Source {
                entry: f.entry,
                back: f.back,
                item: f.item,
                want: rate as f32 * 1.0 / 60.0,
                acc: 0.0,
                micro: (rate * 1e6).round() as u64,
                exact: 0,
                fed: 0,
                debt: 0,
                came: false,
                mood: Mood::Late,
                left: 0,
                dice: if let FeedCount::Uneven(seed) = options.feed { Rng(seed.wrapping_mul(1000) + w.sources.len() as u64).next() } else { 0 },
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

    /// Sets the "last used" counters of an unloader, in the order of its neighbors.
    pub fn set_used(&mut self, unloader: usize, used: &[u32]) {
        assert_eq!(self.info[unloader].block, Block::Unloader);
        for (p, &u) in self.lifters[self.info[unloader].slot].partners.iter_mut().zip(used) {
            p.used = u;
        }
    }

    /// Puts items into a block with plain storage, as if it had them from the start.
    pub fn put(&mut self, b: usize, item: u8, n: u32) {
        let info = self.info[b];
        match info.block {
            Block::Smelter | Block::Mixer => self.ovens[info.slot].items[item as usize] += n,
            Block::Bridge | Block::Phase => self.spans[info.slot].items[item as usize] += n,
            Block::MassDriver => self.drivers[info.slot].items[item as usize] += n,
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
            Block::Node | Block::BigNode | Block::Unloader => false,
            Block::Smelter | Block::Mixer => !from.crafts(),
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let turn = ((self.side(me, src) + 2) % 4).abs_diff(info.rot);
                turn != 2
                    && !(from.rotates() && info.near[info.rot] == src)
                    && (info.block != Block::Armored || from.is_belt() || turn == 0)
            }
            Block::Junction => info.near[(self.side(me, src) + 2) % 4] != NO,
            Block::MassDriver => self.drivers[info.slot].range,
            _ => true,
        }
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
            Block::Smelter | Block::Mixer => info.block.recipe().takes(item) && self.ovens[info.slot].items[item as usize] < 10,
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
            Block::Unloader | Block::Node | Block::BigNode => false,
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
            Block::Smelter | Block::Mixer => self.ovens[info.slot].items[item as usize] += 1,
            Block::Router | Block::Distributor => {
                let h = &mut self.hubs[info.slot];
                (h.item, h.from, h.age) = (item, src, 0);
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
            Block::Unloader | Block::Node | Block::BigNode => unreachable!(),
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
    fn dump(&mut self, me: usize, cdump: usize, items: &[u32; ITEMS], only: u8, can: [bool; 4]) -> (usize, u8) {
        let n = self.near[me].len();
        if !self.shadows.is_empty() && self.shadows[me].is_some() {
            self.follow_dump(me, cdump, items, only, can);
        }
        let mut next = cdump;
        for i in 0..n {
            let to = self.near[me][(i + cdump) % n];
            next = (next + 1) % n;
            let open = can == [true; 4] || can[self.side(me, to)];
            for item in 0..ITEMS as u8 {
                if (only == NO_ITEM || only == item) && items[item as usize] > 0 && open && self.give(to, me, item) {
                    return (next, item);
                }
            }
        }
        (next, NO_ITEM)
    }

    /// What a building would hand to `to`, in `dump`.
    fn offer(&self, me: usize, to: usize, items: &[u32; ITEMS], only: u8, can: [bool; 4]) -> bool {
        (can == [true; 4] || can[self.side(me, to)])
            && (0..ITEMS as u8).any(|i| (only == NO_ITEM || only == i) && items[i as usize] > 0 && self.accepts(to, me, i))
    }
    fn follow_dump(&mut self, me: usize, cdump: usize, items: &[u32; ITEMS], only: u8, can: [bool; 4]) {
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
            match self.feed {
                FeedCount::Float => {
                    self.sources[k].acc += self.sources[k].want;
                    while self.sources[k].acc >= 1.0 && self.give(entry, back, item) {
                        self.sources[k].acc -= 1.0;
                        self.sources[k].fed += 1;
                    }
                    self.sources[k].acc = self.sources[k].acc.min(5.0);
                }
                FeedCount::Exact | FeedCount::Uneven(_) => {
                    if self.feed == FeedCount::Exact {
                        self.sources[k].exact += self.sources[k].micro;
                    } else {
                        self.sources[k].uneven();
                    }
                    while self.sources[k].exact >= WHOLE && self.give(entry, back, item) {
                        self.sources[k].exact -= WHOLE;
                        self.sources[k].fed += 1;
                    }
                    if self.sources[k].exact >= 5 * WHOLE {
                        self.sources[k].exact = 5 * WHOLE;
                        self.sources[k].debt = 0;
                    }
                }
            }
        }
        self.cursor = 0;
        while (self.cursor as usize) < self.order.len() {
            let me = self.order[self.cursor as usize];
            let slot = self.info[me].slot;
            match self.info[me].block {
                Block::Conveyor | Block::Titanium | Block::Armored => self.belt(me, slot),
                Block::Smelter | Block::Mixer => self.oven(me, slot),
                Block::Router | Block::Distributor => self.hub(me, slot),
                Block::Junction => self.cross(me, slot),
                Block::Bridge => self.bridge(me, slot),
                Block::Phase => self.phase(me, slot),
                Block::Unloader => self.lifter(me, slot),
                Block::Plastanium => self.tray(me, slot),
                Block::MassDriver => self.driver(me, slot),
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
        let b = &mut self.belts[s];
        b.minitem = 1.0;
        b.mid = 0;
        if b.len == 0 {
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
        let moved = b.speed;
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
        let r = self.info[me].block.recipe();
        let made = r.makes as usize;
        let o = &mut self.ovens[s];
        let runs = self.power_on
            && self.info[me].powered
            && r.uses.iter().zip(&o.items).all(|(n, held)| held >= n)
            && o.items[made] < 10;
        let whole = if self.timing == Timing::Float { 1.0 } else { r.ticks as f32 };
        if runs {
            o.progress += if self.timing == Timing::Float { 1f32 / r.ticks as f32 } else { 1.0 };
            o.adds += 1;
        } else {
            o.idle += 1;
            if self.now > SETTLED && self.pauses.len() < 20 {
                self.pauses.push((self.now, s));
            }
        }
        if o.progress >= whole {
            r.uses.iter().zip(&mut o.items).for_each(|(n, held)| *held -= n);
            o.crafts += 1;
            // offload
            let mut one = [0; ITEMS];
            one[made] = 1;
            let (next, gone) = self.dump(me, self.ovens[s].cdump, &one, r.makes, [true; 4]);
            let o = &mut self.ovens[s];
            o.cdump = next;
            if gone == NO_ITEM {
                o.items[made] += 1;
            }
            o.progress %= whole;
            if o.adds != r.ticks {
                self.slips.push(s);
            }
            (o.root, o.adds) = (o.progress, 0);
        }
        // dumpOutputs
        if self.clock - self.ovens[s].dumped >= 5 {
            self.ovens[s].dumped = self.clock;
            if self.ovens[s].items[made] > 0 {
                let items = self.ovens[s].items;
                let (next, gone) = self.dump(me, self.ovens[s].cdump, &items, r.makes, [true; 4]);
                self.ovens[s].cdump = next;
                if gone != NO_ITEM {
                    self.ovens[s].items[made] -= 1;
                }
            }
        }
    }

    /// `RouterBuild.updateTile`
    fn hub(&mut self, me: usize, s: usize) {
        let h = &mut self.hubs[s];
        if h.item == NO_ITEM {
            return;
        }
        h.age = (h.age + 1).min(8);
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
                    if age >= 8 || !slow {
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
            if age >= 8 || !slow {
                self.hubs[s].cycles[item as usize] = (start + i + 1) % n;
                self.hand(to, me, item);
                self.hubs[s].item = NO_ITEM;
            }
            return;
        }
    }

    /// `JunctionBuild.updateTile`
    fn cross(&mut self, me: usize, s: usize) {
        for dir in 0..4 {
            let Some(&(item, since)) = self.crosses[s].lanes[dir].front() else { continue };
            let to = self.info[me].near[dir];
            if past(self.clock, since, 26) && to != NO && self.give(to, me, item) {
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
        let (next, item) = self.dump(me, self.spans[s].cdump, &items, NO_ITEM, self.open(s));
        self.spans[s].cdump = next;
        if item != NO_ITEM {
            self.spans[s].items[item as usize] -= 1;
        }
    }

    /// `BufferedItemBridgeBuild`
    fn bridge(&mut self, me: usize, s: usize) {
        let now = self.clock;
        let b = &mut self.spans[s];
        if b.to == NO {
            return self.hand_out(me, s);
        }
        if b.buffer.len() < 14 {
            if let Some(item) = take(&mut b.items, &mut b.take) {
                b.buffer.push_back((item, now));
            }
        }
        let ready = b.buffer.front().filter(|x| past(now, x.1, 74)).map(|x| x.0);
        if now - b.accepted >= 4 {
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
        let b = &mut self.spans[s];
        b.had_link = b.to != NO;
        if !b.had_link {
            return self.hand_out(me, s);
        }
        b.counter += runs as u32;
        if b.counter >= 2 {
            b.counter -= 2;
            let to = b.to;
            if let Some(item) = take(&mut b.items, &mut b.take) {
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
            Block::Smelter | Block::Mixer => self.ovens[info.slot].items[item as usize],
            Block::Router | Block::Distributor => (self.hubs[info.slot].item == item) as u32,
            Block::Bridge | Block::Phase => self.spans[info.slot].items[item as usize],
            Block::Plastanium => self.trays[info.slot].items[item as usize],
            Block::MassDriver => self.drivers[info.slot].items[item as usize],
            _ => return 0.0,
        };
        have as f32 / info.block.capacity() as f32
    }

    /// `canUnload() && items.has(item)`
    fn gives(&self, b: usize, item: u8) -> bool {
        let info = &self.info[b];
        match info.block {
            Block::Smelter | Block::Mixer => self.ovens[info.slot].items[item as usize] > 0,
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
        // Lowest first: takers that can't give, then by load, then the longest unused.
        partners.sort_by(|a, b| {
            (a.gives && !a.takes)
                .cmp(&(b.gives && !b.takes))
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
        self.lifters[s].timer += self.unit;
        let t = self.lifters[s].timer;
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
                let (takes, gives) = (w.accepts(who, me, item), w.gives(who, item));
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
                let last = self.lifters[s].last;
                (1..=KINDS as u8).map(|i| (last + i) % KINDS as u8).find(|&item| possible(self, item))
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
        if moved {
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
            Block::Smelter | Block::Mixer => self.ovens[info.slot].items[item as usize] -= 1,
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
        let t = &mut self.trays[s];
        if t.cooldown > 0.0 {
            t.cooldown = (t.cooldown - 4f32 / 60f32).max(0.0).min(2.0);
        }
        if !t.full || t.cooldown > 0.0 {
            return;
        }
        if t.last == NO_ITEM || t.items[t.last as usize] == 0 {
            t.last = (0..ITEMS as u8).find(|&i| t.items[i as usize] > 0).unwrap_or(NO_ITEM);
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
            for i in 0..ITEMS {
                d.items[i] += b.items[i].min(240 - total(&d.items));
            }
            d.reload = 1.0;
        }
    }

    /// `MassDriverBuild.updateTile`
    fn driver(&mut self, me: usize, s: usize) {
        let works = self.power_on && self.info[me].powered;
        let d = &mut self.drivers[s];
        d.works = works;
        if d.reload > 0.0 {
            d.reload = (d.reload - works as u32 as f32 / 200.0).min(1.0).max(0.0);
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
        if d.aim != Aim::Shoot && total(&d.items) > 0 {
            let items = d.items;
            let (next, item) = self.dump(me, self.drivers[s].cdump, &items, NO_ITEM, [true; 4]);
            self.drivers[s].cdump = next;
            if item != NO_ITEM {
                self.drivers[s].items[item as usize] -= 1;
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
                for i in 0..ITEMS {
                    items[i] = d.items[i].min(120 - used);
                    used += items[i];
                    d.items[i] -= items[i];
                }
                d.aim = Aim::Idle;
                let (flight, leaves) = (d.flight, d.leaves);
                if let Some(flight) = flight {
                    self.bolts.push(Bolt { at: self.now + flight, from: me, to, items });
                }
                self.leaving.push(Bolt { at: self.now + leaves, from: me, to, items: [0; ITEMS] });
            }
        }
    }

    // ---- What tests and searches read ----

    /// Units of `item` that all voids together took.
    pub fn delivered(&self, item: u8) -> u64 {
        self.voids.iter().map(|v| v[item as usize]).sum()
    }
    /// The item the print makes, by its first crafter.
    pub fn makes(&self) -> usize {
        self.info.iter().find(|i| i.block.crafts()).map_or(SILICON as usize, |i| i.block.recipe().makes as usize)
    }
    pub(crate) fn recipe_ticks(&self) -> u64 {
        self.info.iter().find(|i| i.block.crafts()).map_or(40, |i| i.block.recipe().ticks as u64)
    }
    /// Products that left, and anything else that did.
    pub fn product(&self) -> u64 {
        self.delivered(self.makes() as u8)
    }
    pub fn leaked(&self) -> u64 {
        self.voids.iter().flatten().sum::<u64>() - self.product()
    }
    /// Whether feed `k` brought an item in the last tick, if it is uneven.
    pub fn came(&self, k: usize) -> bool {
        self.sources[k].came
    }
    /// Per void, in placement order, by item.
    pub fn voids(&self) -> &[[u64; ITEMS]] {
        &self.voids
    }
    /// Per feed, in the order they were given.
    pub fn fed(&self) -> Vec<u64> {
        self.sources.iter().map(|s| s.fed).collect()
    }
    /// Finished crafts per smelter, in placement order.
    pub fn crafts(&self) -> Vec<u64> {
        self.ovens.iter().map(|o| o.crafts).collect()
    }
    /// Whether each smelter has power, in placement order.
    /// Ticks each smelter has stood still, for want of items, room or power.
    pub fn idle(&self) -> Vec<u64> {
        self.ovens.iter().map(|o| o.idle).collect()
    }
    pub fn powered(&self) -> Vec<bool> {
        self.info.iter().filter(|i| i.block.crafts()).map(|i| i.powered).collect()
    }
    /// Counts of items by kind in a building.
    pub fn holds(&self, b: usize) -> [u32; ITEMS] {
        let info = &self.info[b];
        let mut out = [0; ITEMS];
        match info.block {
            Block::Conveyor | Block::Titanium | Block::Armored => {
                let b = &self.belts[info.slot];
                b.ids[..b.len].iter().for_each(|&i| out[i as usize] += 1);
            }
            Block::Smelter | Block::Mixer => out = self.ovens[info.slot].items,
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
        out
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
            (0..o.adds).for_each(|_| o.progress += 1f32 / 40f32);
        }
        self.lifters.iter_mut().zip(timers).for_each(|(l, &t)| l.timer = t);
    }

    fn write(&self, out: &mut Vec<u32>, how: Write, mut ends: Option<&mut Vec<usize>>) {
        out.clear();
        let (key, shape) = (how != Write::State, how == Write::Shape);
        let age = |t: i64, cap: i64| (self.clock - t).min(cap) as u32;
        let id = |i: usize| i as u32; // NO is -1
        for info in &self.info {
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
                Block::Smelter | Block::Mixer => {
                    let o = &self.ovens[s];
                    out.extend(&o.items[..KINDS]);
                    out.extend([if shape { o.adds } else { o.progress.to_bits() }, o.cdump as u32, age(o.dumped, 5)]);
                }
                Block::Router | Block::Distributor => {
                    let h = &self.hubs[s];
                    if h.item == NO_ITEM {
                        out.push(u32::MAX);
                    } else {
                        out.extend([h.item as u32, id(h.from), h.age]);
                    }
                    out.extend(h.cycles[..KINDS].iter().map(|&c| c as u32));
                }
                Block::Junction => {
                    for lane in &self.crosses[s].lanes {
                        out.push(lane.len() as u32);
                        lane.iter().for_each(|&(i, t)| out.extend([i as u32, age(t, 26)]));
                    }
                }
                Block::Bridge | Block::Phase => {
                    let b = &self.spans[s];
                    out.extend(&b.items[..KINDS]);
                    out.extend([b.take as u32, b.cdump as u32]);
                    if b.phase {
                        out.extend([b.counter, b.had_link as u32]);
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
                    out.push(if shape { (l.timer * 11 + (1 << 20)) >> 21 } else if key { l.timer } else { (l.timer as f32 / 2097152.0).to_bits() });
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
                    out.extend(&t.items[..KINDS]);
                    out.push(t.cdump as u32);
                }
                Block::MassDriver => {
                    let d = &self.drivers[s];
                    out.extend(&d.items[..KINDS]);
                    out.extend([d.aim as u32, d.turned.to_bits(), d.reload.to_bits()]);
                    out.extend([d.cdump as u32, d.queue.len() as u32]);
                    out.extend(d.queue.iter().map(|&q| id(q)));
                }
                Block::Void if !key => out.extend(self.voids[s][..KINDS].iter().map(|&n| n as u32)),
                _ => {}
            }
            if let Some(ends) = &mut ends {
                ends.push(out.len());
            }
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
                    out.extend(a.turns[..KINDS].iter().map(|&t| t as u32));
                    for p in &a.partners {
                        out.extend([id(p.who), a.partners.iter().filter(|q| q.used < p.used).count() as u32]);
                    }
                }
            }
            for b in self.bolts.iter().chain(&self.leaving) {
                out.extend([(b.at - self.now) as u32, id(b.from), id(b.to)]);
                out.extend(&b.items[..KINDS]);
            }
        }
        for s in &self.sources {
            match self.feed {
                FeedCount::Float => out.push(s.acc.to_bits()),
                FeedCount::Uneven(_) => out.push((s.exact / WHOLE) as u32),
                FeedCount::Exact => out.extend([(s.exact >> 32) as u32, s.exact as u32]),
            }
        }
    }
}
