//! Designs in the format of tests/fixtures/banks, and the blocks a test puts around them.
use crate::json::Json;
use crate::*;

#[derive(Clone, Debug)]
pub struct Inlet {
    pub item: u8,
    pub x: i32,
    pub y: i32,
    /// The side the supply stands on.
    pub from: usize,
    pub rate: f64,
}
#[derive(Clone, Debug)]
pub struct Outlet {
    pub x: i32,
    pub y: i32,
    pub side: usize,
}
#[derive(Clone, Debug, Default)]
pub struct Print {
    pub name: String,
    pub tiles: Vec<Place>,
    /// Tiles with "outside": true, such as supply belts. They don't count for size and cost, and are
    /// placed after the print's own.
    pub outside: Vec<Place>,
    pub inlets: Vec<Inlet>,
    pub outlets: Vec<Outlet>,
    /// The grid connects to the first.
    pub nodes: Vec<(i32, i32)>,
    pub want: f64,
    /// What it is there to make. Empty: what one of its crafters makes and none takes.
    pub product: Vec<u8>,
}

const SIDES: [&str; 4] = ["east", "north", "west", "south"];

pub fn item_id(name: &str) -> u8 {
    NAMES.iter().position(|n| *n == name).map_or(OTHER, |i| i as u8)
}
pub fn item_name(item: u8) -> &'static str {
    NAMES[item as usize]
}

impl Print {
    pub fn parse(text: &str) -> Result<Print, String> {
        let json = Json::parse(text)?;
        let list = |key: &str| json.get(key).and_then(Json::arr).unwrap_or(&[]);
        let int = |j: &Json, k: &str| j.get(k).and_then(Json::num).map(|n| n as i32).ok_or(format!("{k} is missing in {j:?}"));
        let side = |j: &Json, k: &str| {
            let name = j.get(k).and_then(Json::str).ok_or(format!("{k} is missing in {j:?}"))?;
            SIDES.iter().position(|s| *s == name).ok_or(format!("unknown side {name}"))
        };
        let mut p = Print { name: json.get("name").and_then(Json::str).unwrap_or("").into(), ..Print::default() };
        for t in list("tiles") {
            let name = t.get("block").and_then(Json::str).ok_or("a tile without a block")?;
            let block = Block::parse(name).filter(|b| !matches!(b, Block::Void | Block::Drain)).ok_or(format!("unsupported block {name}"))?;
            let points = |k: &str| t.get(k).and_then(Json::arr).map(|a| a.iter().filter_map(Json::point).collect());
            let outside = matches!(t.get("outside"), Some(Json::Bool(true)));
            (if outside { &mut p.outside } else { &mut p.tiles }).push(Place {
                block,
                x: int(t, "x")?,
                y: int(t, "y")?,
                rot: int(t, "rot").unwrap_or(0).rem_euclid(4) as usize,
                item: t.get("item").and_then(Json::str).map(item_id),
                to: t.get("to").and_then(Json::point),
                links: points("links"),
                unit: match t.get("unit").and_then(Json::str) {
                    Some(n) => Some(units::unit_id(n).ok_or(format!("unknown unit {n}"))?),
                    None => None,
                },
            });
        }
        for i in list("inlets") {
            let item = item_id(i.get("item").and_then(Json::str).ok_or("an inlet without an item")?);
            let rate = i.get("rate").and_then(Json::num).ok_or("an inlet without a rate")?;
            if !p.tiles.iter().any(|t| t.block.uses(item)) {
                return Err(format!("nothing in the print uses the {} of an inlet", item_name(item)));
            }
            p.inlets.push(Inlet { item, x: int(i, "x")?, y: int(i, "y")?, from: side(i, "from")?, rate });
        }
        for o in list("outlets") {
            p.outlets.push(Outlet { x: int(o, "x")?, y: int(o, "y")?, side: side(o, "side")? });
        }
        if let Some(name) = json.get("product").and_then(Json::str) {
            p.product = vec![item_id(name)];
        }
        p.nodes = list("nodes").iter().filter_map(Json::point).collect();
        if p.makes_units() && json.get("want").is_none() {
            return Err("a print that makes units needs \"want\": how many a second".into());
        }
        p.want = json.get("want").and_then(Json::num).unwrap_or_else(|| p.most());
        Ok(p)
    }

    pub fn json(&self) -> String {
        let tiles: Vec<String> = self.all().enumerate().map(|(i, t)| {
            let mut s = format!("{{\"block\":\"{}\",\"x\":{},\"y\":{},\"rot\":{}", t.block.name(), t.x, t.y, t.rot);
            if let Some(i) = t.item { s += &format!(",\"item\":\"{}\"", item_name(i)); }
            if let Some((x, y)) = t.to { s += &format!(",\"to\":[{x},{y}]"); }
            if let Some(u) = t.unit { s += &format!(",\"unit\":\"{}\"", units::UNITS[u as usize]); }
            if let Some(l) = &t.links {
                s += &format!(",\"links\":[{}]", l.iter().map(|(x, y)| format!("[{x},{y}]")).collect::<Vec<_>>().join(","));
            }
            s + if i < self.tiles.len() { "}" } else { ",\"outside\":true}" }
        }).collect();
        let inlets: Vec<String> = self.inlets.iter().map(|i| format!(
            "{{\"item\":\"{}\",\"x\":{},\"y\":{},\"from\":\"{}\",\"rate\":{}}}", item_name(i.item), i.x, i.y, SIDES[i.from], i.rate)).collect();
        let outlets: Vec<String> = self.outlets.iter().map(|o| format!("{{\"x\":{},\"y\":{},\"side\":\"{}\"}}", o.x, o.y, SIDES[o.side])).collect();
        let nodes: Vec<String> = self.nodes.iter().map(|(x, y)| format!("[{x},{y}]")).collect();
        format!("{{\n  \"name\": \"{}\",\n  \"tiles\": [\n    {}\n  ],\n  \"inlets\": [{}],\n  \"outlets\": [{}],\n  \"nodes\": [{}],\n  \"want\": {}\n}}\n",
            self.name, tiles.join(",\n    "), inlets.join(", "), outlets.join(", "), nodes.join(", "), self.want)
    }

    /// What it is there to make.
    pub fn products(&self) -> Vec<u8> {
        if self.product.is_empty() { recipes::products(self.tiles.iter().map(|t| t.block)) } else { self.product.clone() }
    }
    /// How much of that a second all its crafters can make.
    pub fn most(&self) -> f64 {
        let items = self.products();
        let rate = |b: Block| b.recipe().map_or(0.0, |r| items.iter().map(|&i| r.gives_out(i)).sum());
        self.tiles.iter().map(|t| rate(t.block)).sum()
    }
    /// Whether it is there for units: `want` and the measured rate are units a second then.
    pub fn makes_units(&self) -> bool {
        self.tiles.iter().any(|t| t.block.plant().is_some())
    }
    pub fn crafters(&self) -> usize {
        self.tiles.iter().filter(|t| t.block.crafts()).count()
    }
    /// Width and height of the tight box.
    pub fn size(&self) -> (i32, i32) {
        let t = &self.tiles;
        let w = t.iter().map(|t| t.x + t.block.size()).max().unwrap_or(0) - t.iter().map(|t| t.x).min().unwrap_or(0);
        let h = t.iter().map(|t| t.y + t.block.size()).max().unwrap_or(0) - t.iter().map(|t| t.y).min().unwrap_or(0);
        (w, h)
    }
    pub fn cost(&self) -> u32 {
        self.tiles.iter().map(|t| t.block.cost()).sum()
    }
    /// The print's tiles, then those outside.
    fn all(&self) -> impl Iterator<Item = &Place> {
        self.tiles.iter().chain(&self.outside)
    }
    fn at(&self, x: i32, y: i32) -> Option<usize> {
        self.all().position(|t| {
            let s = t.block.size();
            (t.x..t.x + s).contains(&x) && (t.y..t.y + s).contains(&y)
        })
    }

    /// A port is a distribution block of the print, and what it trades with stands outside the box.
    fn port(&self, what: &str, x: i32, y: i32, side: usize) -> Result<usize, String> {
        let t = self.at(x, y).ok_or(format!("no block at {what} {x},{y}"))?;
        if t >= self.tiles.len() {
            return Ok(t);
        }
        if self.tiles[t].block.crafts() || self.tiles[t].block.is_node() {
            return Err(format!("{what} {x},{y} is a {}, not a distribution block", self.tiles[t].block.name()));
        }
        let (left, low) = (self.tiles.iter().map(|t| t.x).min().unwrap(), self.tiles.iter().map(|t| t.y).min().unwrap());
        let (w, h) = self.size();
        let (u, v) = (x + D4[side].0, y + D4[side].1);
        if (left..left + w).contains(&u) && (low..low + h).contains(&v) {
            return Err(format!("{what} {x},{y} does not face out of the print to the {}", SIDES[side]));
        }
        Ok(t)
    }

    /// The design with its supply and sinks, in the order tests/model-banks.mjs and Sim.java place
    /// them, and what could spoil the counts.
    pub fn site(&self, options: &Options) -> Result<(Site, Vec<String>), String> {
        let mut site = Site { places: self.all().cloned().collect(), product: self.products(), ..Site::default() };
        let (left, low) = (self.tiles.iter().map(|t| t.x).min().unwrap_or(0), self.tiles.iter().map(|t| t.y).min().unwrap_or(0));
        let (w, h) = self.size();
        for t in &self.outside {
            let s = t.block.size();
            if t.x < left + w && left < t.x + s && t.y < low + h && low < t.y + s {
                return Err(format!("the {} at {},{} is marked outside but stands in the print", t.block.name(), t.x, t.y));
            }
        }
        let mut notes = vec![];
        let step = |(x, y): (i32, i32), d: usize, n: i32| (x + D4[d].0 * n, y + D4[d].1 * n);
        // The feeds come after all other blocks, grouped by item.
        let mut feeds: Vec<(u8, usize, (i32, i32), usize, f64)> = vec![];
        for i in &self.inlets {
            let t = self.port("inlet", i.x, i.y, i.from)?;
            let (tile, back) = (&site.places[t].clone(), (i.from + 2) % 4);
            let liquid = i.item >= ITEMS as u8;
            if liquid != tile.block.is_pipe() {
                return Err(format!("inlet {},{} brings {} to a {}", i.x, i.y, item_name(i.item), tile.block.name()));
            }
            let belt = tile.block.is_belt() || tile.block.is_conduit();
            if belt && tile.rot == i.from {
                return Err(format!("inlet {},{} is fed head-on", i.x, i.y));
            }
            let mut end = (i.x, i.y);
            let mut entry = t;
            let push = |site: &mut Site, p: Place| {
                site.places.push(p);
                site.places.len() - 1
            };
            let bare = tile.to.is_none();
            if matches!(tile.block, Block::Bridge | Block::BridgeConduit | Block::PhaseConduit) && bare || tile.block == Block::Phase && (bare || options.via == Via::Belt || options.rate(i.item, i.rate) > 11.0) {
                // An outside end two tiles away, with power of its own, as in Blocks.entry_of: an end without a link takes
                // items from a linked end only, at any rate.
                end = step(end, i.from, 2);
                let mut p = Place::new(tile.block, end.0, end.1, back);
                p.to = Some((i.x, i.y));
                entry = push(&mut site, p);
                site.grid.push(entry);
            } else {
                if !belt || tile.rot != back {
                    end = step(end, i.from, 1);
                    let block = if liquid { Block::PulseConduit } else if belt && options.via == Via::Direct { tile.block } else { Block::Titanium };
                    entry = push(&mut site, Place::new(block, end.0, end.1, back));
                }
                if options.via == Via::Belt {
                    // Two more, as far as there is room for them and the feed behind.
                    let free = |site: &Site, (x, y): (i32, i32)| !site.places.iter().any(|q| {
                        let s = q.block.size();
                        (q.x..q.x + s).contains(&x) && (q.y..q.y + s).contains(&y)
                    });
                    for _ in 0..2 {
                        if !free(&site, step(end, i.from, 1)) || !free(&site, step(end, i.from, 2)) {
                            break;
                        }
                        end = step(end, i.from, 1);
                        entry = push(&mut site, Place::new(if liquid { Block::PulseConduit } else { Block::Titanium }, end.0, end.1, back));
                    }
                }
            }
            feeds.push((i.item, entry, step(end, i.from, 1), back, i.rate));
        }
        let mut voids = vec![];
        for o in &self.outlets {
            let t = self.port("outlet", o.x, o.y, o.side)?;
            let (mut from, mut p) = (t, step((o.x, o.y), o.side, 1));
            let block = site.places[t].block;
            let liquid = block.is_pipe();
            let belt = block.is_belt() || block.is_conduit();
            if !(belt && site.places[t].rot == o.side) {
                if belt {
                    return Err(format!("outlet {},{} does not face {}", o.x, o.y, SIDES[o.side]));
                }
                site.places.push(Place::new(if liquid { Block::PulseConduit } else { Block::Conveyor }, p.0, p.1, o.side));
                from = site.places.len() - 1;
                p = step(p, o.side, 1);
            }
            voids.push((from, p, o.side, liquid));
        }
        let mut items: Vec<u8> = vec![];
        for f in &feeds {
            if !items.contains(&f.0) {
                items.push(f.0);
            }
        }
        for &item in &items {
            for &(_, entry, (x, y), rot, rate) in feeds.iter().filter(|f| f.0 == item) {
                site.places.push(Place::new(if item >= ITEMS as u8 { Block::Conduit } else { Block::Conveyor }, x, y, rot));
                site.feeds.push(Feed { entry, back: site.places.len() - 1, item, rate });
            }
        }
        for &(from, (x, y), rot, liquid) in &voids {
            for (i, q) in site.places.iter().enumerate() {
                let near = (0..4).any(|d| {
                    let (u, v) = step((x, y), d, 1);
                    let s = q.block.size();
                    (q.x..q.x + s).contains(&u) && (q.y..q.y + s).contains(&v)
                });
                let faces = step((q.x, q.y), q.rot, 1) == (x, y);
                let gives = if liquid { q.block.is_pipe() || q.block == Block::WaterExtractor || q.block.recipe().is_some_and(|r| r.pours.is_some()) } else { !q.block.is_node() && !q.block.is_pipe() && q.block != Block::WaterExtractor };
                if near && i != from && gives && !matches!(q.block, Block::Void | Block::Drain) && (faces || !q.block.rotates()) {
                    notes.push(format!("{} at {},{} also delivers into the outlet sink at {x},{y}", q.block.name(), q.x, q.y));
                }
            }
            site.places.push(Place::new(if liquid { Block::Drain } else { Block::Void }, x, y, rot));
        }
        // A node outside doesn't count.
        if self.tiles.iter().any(|t| t.block.uses_power()) && !self.tiles.iter().any(|t| t.block.is_node()) {
            return Err("needs power but has no power node of its own".into());
        }
        let node = match self.nodes.first() {
            Some(&(x, y)) => self.at(x, y).filter(|&t| site.places[t].block.is_node()),
            None => self.tiles.iter().position(|t| t.block.is_node()),
        };
        match node {
            Some(n) => site.grid.insert(0, n),
            None if self.tiles.iter().any(|t| t.block.uses_power()) => return Err("no power node for the grid".into()),
            None => {}
        }
        Ok((site, notes))
    }

    pub fn world(&self, options: &Options) -> Result<World, String> {
        World::new(&self.site(options)?.0, options)
    }
}

/// What tests/model-banks.mjs reports, plus the crafts of each smelter.
#[derive(Clone, Debug)]
pub struct Report {
    /// ok, short, jammed, unpowered, leak or wrong item
    pub status: &'static str,
    /// Silicon a second in the second half.
    pub rate: f64,
    pub outlets: Vec<f64>,
    /// Per inlet in the feeds' order (grouped by item): item, asked, taken a second.
    pub inlets: Vec<(u8, f64, f64)>,
    /// Crafts a second of each smelter, in tile order, in the second half.
    pub smelters: Vec<f64>,
    /// Ticks each smelter stood still in the second half. All 0 is full speed.
    pub idle: Vec<u64>,
    /// The first 20 pauses after tick 6000: the tick and which smelter stood still. The status
    /// overlooks a few, but a print that runs at full speed for ever has none.
    pub pauses: Vec<(i64, usize)>,
    pub problems: Vec<String>,
}

impl Print {
    /// Runs `seconds`, measures the second half.
    pub fn measure(&self, options: &Options, seconds: u64) -> Result<Report, String> {
        let (site, notes) = self.site(options)?;
        let w = World::new(&site, options)?;
        Ok(self.measure_world(&site, &notes, w, options, seconds))
    }

    /// `measure` with a world made from `site`, such as one of `Orders`.
    pub fn measure_world(&self, site: &Site, notes: &[String], mut w: World, options: &Options, seconds: u64) -> Report {
        let (ticks, half) = (seconds * 60, seconds * 60 / 2);
        let window = (ticks - half) as f64 / 60.0;
        let mut problems = notes.to_vec();
        let (mut at, mut wrong) = (None, false);
        for t in 0..ticks {
            if t == half {
                at = Some((w.voids(), w.fed(), w.crafts(), w.idle(), w.units().iter().sum::<u64>()));
            }
            w.tick();
            if !wrong {
                for (f, feed) in site.feeds.iter().enumerate().filter(|f| f.1.item < ITEMS as u8) {
                    let held = w.holds(feed.entry);
                    if (0..ITEMS).any(|i| i != feed.item as usize && held[i] > 0) {
                        problems.push(format!("another item on the belt of feed {f} at tick {}", w.now));
                        wrong = true;
                    }
                }
                if w.leaked() > 0 {
                    problems.push(format!("an outlet carried {} at tick {}", (0..STUFF as u8).find(|i| !w.products().contains(i) && w.delivered(*i) > 0).map_or("nothing", item_name), w.now));
                    wrong = true;
                }
                if w.spilled() != [0.0; LIQUIDS] {
                    problems.push(format!("liquid runs out of an open conduit at tick {}", w.now));
                    wrong = true;
                }
                if w.burning() {
                    problems.push(format!("slag meets oil at tick {}: the blocks burn", w.now));
                    wrong = true;
                }
            }
        }
        let (voids, fed, crafts, idle, units) = at.unwrap();
        let idle = w.idle().iter().zip(&idle).map(|(a, b)| a - b).collect();
        let outlets: Vec<f64> = w.voids().iter().zip(&voids).map(|(a, b)| w.products().iter().map(|&i| a[i as usize] - b[i as usize]).sum::<u64>() as f64 / window).collect();
        let rate: f64 = if self.makes_units() { (w.units().iter().sum::<u64>() - units) as f64 / window } else { outlets.iter().sum() };
        let inlets: Vec<_> = (0..fed.len())
            .map(|i| (site.feeds[i].item, options.rate(site.feeds[i].item, site.feeds[i].rate), (w.fed()[i] - fed[i]) as f64 / window))
            .collect();
        let smelters = w.crafts().iter().zip(&crafts).map(|(a, b)| (a - b) as f64 / window).collect();
        for (i, on) in w.powered().iter().enumerate() {
            if !on {
                problems.push(format!("{} {i} has no power", if self.tiles.iter().all(|t| !t.block.crafts() || t.block == Block::Smelter) { "smelter" } else { "crafter" }));
            }
        }
        let jam = outlets.iter().any(|&o| o == 0.0) || inlets.iter().any(|i| i.2 == 0.0);
        let status = if wrong {
            "wrong item"
        } else if !notes.is_empty() {
            "leak"
        } else if !w.powered().iter().all(|&x| x) {
            "unpowered"
        } else if jam {
            "jammed"
        } else if rate < self.want * (1.0 - 7e-7) - 2.0 / window {
            // Even a crafter that never stops loses a tick in some 1.6 million to rounding (a smelter in 2.8).
            "short"
        } else {
            "ok"
        };
        Report { status, rate, outlets, inlets, smelters, idle, pauses: w.pauses, problems }
    }

    /// Runs with Nominal timing and exact feeds until a state repeats.
    pub fn forever(&self, options: &Options, limit: u64) -> Result<Forever, String> {
        let options = Options { timing: Timing::Nominal, feed: FeedCount::Exact, ..options.clone() };
        cycle(self.world(&options)?, limit)
    }

    /// Titanium conveyors for the plain ones outside.
    pub fn fast_outlets(&mut self) {
        self.outside.iter_mut().filter(|t| t.block == Block::Conveyor).for_each(|t| t.block = Block::Titanium);
    }

    /// The same print placed in another order, which changes the update order.
    pub fn reordered(&self, order: Neighbors) -> Print {
        let mut p = self.clone();
        // Without a named node the grid would join another one.
        if p.nodes.is_empty() {
            p.nodes = self.tiles.iter().filter(|t| t.block.is_node()).map(|t| (t.x, t.y)).take(1).collect();
        }
        shuffle(&mut p.tiles, order, &mut Rng(match order {
            Neighbors::Shuffled(seed) => seed,
            _ => 0,
        }));
        p
    }
}

/// Runs a world with `Nominal` timing and exact feeds until a state repeats.
pub fn cycle(mut w: World, limit: u64) -> Result<Forever, String> {
    // Brent: compare with a saved state, which moves on at powers of two.
    let (mut saved, mut key, mut next) = (vec![], vec![], 1u64);
    let (times, gives) = w.times();
    let mut totals = (0, w.crafts(), w.fed(), 0);
    for t in 0..limit {
        w.tick();
        w.key(&mut key);
        if key == saved {
            let ticks = t + 1 - totals.0;
            return Ok(Forever {
                start: totals.0,
                ticks,
                full: w.crafts().iter().zip(&totals.1).zip(&times).all(|((a, b), t)| (a - b) * *t as u64 == ticks),
                crafts: w.crafts().iter().zip(&totals.1).map(|(a, b)| a - b).collect(),
                fed: w.fed().iter().zip(&totals.2).map(|(a, b)| a - b).collect(),
                made: if w.products().iter().all(|&i| i >= ITEMS as u8) { w.made() - totals.3 } else { w.crafts().iter().zip(&totals.1).zip(&gives).map(|((a, b), g)| (a - b) * g).sum() },
                silicon: w.made() - totals.3,
                foreign: w.leaked() > 0,
            });
        }
        if t + 1 == next {
            std::mem::swap(&mut saved, &mut key);
            totals = (t + 1, w.crafts(), w.fed(), w.made());
            next *= 2;
        }
    }
    Err(format!("no state repeats within {limit} ticks"))
}

/// A cycle: from tick `start` on, every `ticks` ticks repeat with these totals.
#[derive(Clone, Debug)]
pub struct Forever {
    pub start: u64,
    pub ticks: u64,
    pub crafts: Vec<u64>,
    pub fed: Vec<u64>,
    pub silicon: u64,
    /// What the crafts of this time made of it.
    pub made: u64,
    /// Whether no crafter stood still.
    pub full: bool,
    /// Another item reached a sink at some time.
    pub foreign: bool,
}
impl Forever {
    /// Every crafter crafts without a pause for ever, all its silicon leaves, and nothing else does.
    pub fn full(&self) -> bool {
        !self.foreign && self.full && self.silicon == self.made
    }
}
