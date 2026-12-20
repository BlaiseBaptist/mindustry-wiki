//! The shared working state of one `layout` call: the JS function's local variables that its
//! nested closures capture (`tiles`, `occupied`, `consumers`, `crafters`, `reserved`, `items`,
//! `outs`, ...) and the small closures over them (`put`, `linkB`, `chain`, `reserve`, `sorter`).
//!
//! Identity: tiles live in the arena `ts` and are referred to by index (`T`); the JS Maps keyed
//! by cell (`tiles`, `occupied`) map a cell to that index and keep JS insertion order
//! (`IndexMap`, `shift_remove` for `delete`). Crafters, consumers and the other `{x, y, sz, t}`
//! records are `Body`s in their own arena (the JS shares one object between `crafters` and
//! `consumers`, and power placement moves it).

use std::rc::Rc;

use indexmap::{IndexMap, IndexSet};

use crate::consts::{DIRS, PHASE};
use crate::js;
use crate::types::{Config, LayoutArgs, RawInlet, Stage, Tile};

/// A cell `[x, y]` (the JS `key(x, y)` string).
pub type K = (i32, i32);
/// A tile: index into `Ctx::ts`.
pub type T = usize;

pub fn lo(size: i32) -> i32 {
    js::lo(size)
}
pub fn hi(size: i32) -> i32 {
    size - 1 - lo(size)
}

pub fn dir(r: i32) -> (i32, i32) {
    let d = DIRS[r.rem_euclid(4) as usize];
    (d[0], d[1])
}

/// `dirs.findIndex(([x, y]) => x === dx && y === dy)`.
pub fn dir_index(dx: i32, dy: i32) -> i32 {
    DIRS.iter()
        .position(|d| d[0] == dx && d[1] == dy)
        .map_or(-1, |i| i as i32)
}

pub fn sgn(v: i32) -> i32 {
    v.signum()
}

/// One machine row (`lines[k]`).
#[derive(Clone, Debug, Default)]
pub struct Line {
    pub k: usize,
    pub n: i32,
    pub sz: i32,
    pub p: i32,
    pub nt: i32,
    pub nb: i32,
    pub off: i32,
    pub span: i32,
    pub guard: bool,
    pub last: bool,
    pub mir: bool,
    pub here: Vec<RawInlet>,
    pub before_bus: bool,
    pub skip_bus: bool,
    pub dense: bool,
    pub ox: i32,
    pub mid: bool,
    pub low_row: bool,
    pub bus_y: i32,
    pub y0: i32,
    pub gap: i32,
    pub top_y: i32,
}

/// A `{ x, y, sz, l, t }` record (crafter or power consumer).
#[derive(Clone, Debug)]
pub struct Body {
    pub x: i32,
    pub y: i32,
    pub sz: i32,
    pub t: T,
    /// `c.l.s` (crafters only).
    pub s: Option<Rc<Stage>>,
    /// `c.l` is the live line object `lines[i]` (identity and live `topY`).
    pub line: Option<usize>,
    /// `c.l.topY` of a copied line object (`{ ...l, s: tier }`), fixed when copied.
    pub top_y: i32,
}

/// `{ t, rate }`: an item or liquid inlet.
#[derive(Clone, Debug)]
pub struct Feed {
    pub t: T,
    pub rate: f64,
}

/// `outs[res]`: `{ t, mark?, side? }`.
#[derive(Clone, Debug)]
pub struct Out {
    pub t: T,
    pub mark: Option<K>,
    pub side: Option<String>,
}

#[derive(Clone, Debug)]
pub struct Byp {
    pub t: T,
    pub res: Vec<String>,
    pub liquid: bool,
}

#[derive(Clone, Debug)]
pub struct SeedRec {
    pub t: T,
    pub res: String,
    pub amount: f64,
    pub liquid: bool,
    pub mark: Option<T>,
}

/// A booster's fuel feed: a placed tile or a planned spot (index into `Ctx::spots`).
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum FeedRef {
    Tile(T),
    Spot(usize),
}

#[derive(Clone, Debug)]
pub struct Booster {
    pub t: T,
    pub feeds: Vec<FeedRef>,
}

pub struct Ctx<'a> {
    pub order: &'a [Stage],
    pub a: &'a LayoutArgs,
    pub erekir: bool,
    pub phase: bool,
    pub bridge: &'static str,
    pub pipe: &'static str,
    pub router: &'static str,
    pub bus_block: &'static str,
    pub gap: i32,
    pub has_bus: bool,
    pub has_return: bool,
    pub raw_keys: Vec<String>,
    pub w: i32,
    pub lines: Vec<Line>,
    /// `order[k]` as shared stage handles.
    pub stages: Vec<Rc<Stage>>,

    pub ts: Vec<Tile>,
    pub tiles: IndexMap<K, T>,
    pub occupied: IndexMap<K, T>,
    pub bodies: Vec<Body>,
    pub consumers: Vec<usize>,
    pub crafters: Vec<usize>,
    pub reserved: IndexSet<K>,
    pub native_links: Vec<(T, T, i32)>,
    pub native_ports: IndexSet<T>,
    pub pickups: IndexSet<T>,
    /// `relayBlock = noRelay` (the lanes' set, which keeps growing after assignment).
    pub relay_block: bool,
    pub no_relay: IndexSet<K>,
    pub lane_box: bool,
    pub excess: Option<T>,
    pub items: IndexMap<String, Vec<Feed>>,
    pub outs: IndexMap<String, Out>,
    pub dedicated_outs: Vec<T>,
    pub byproducts: Vec<Byp>,
    pub liquid_ports: IndexMap<String, Vec<Feed>>,
    pub seeds: Vec<SeedRec>,
    pub boosters: Vec<Booster>,
    pub boost_targets: Vec<usize>,
    pub internal: IndexSet<String>,
    pub fuel_spot_count: IndexMap<String, usize>,
    pub gas_collectors: bool,
    /// Planned fuel spots (overdrive): `{ x, y, dir, booster, entry, sides }`.
    pub spots: Vec<Spot>,
}

#[derive(Clone, Debug)]
pub struct Spot {
    pub x: i32,
    pub y: i32,
    pub dir: i32,
    pub booster: usize,
    pub entry: K,
    pub sides: [K; 2],
}

impl<'a> Ctx<'a> {
    pub fn key(x: i32, y: i32) -> K {
        (x, y)
    }

    pub fn tile(&self, t: T) -> &Tile {
        &self.ts[t]
    }

    /// `occupied.get(key(x, y))`.
    pub fn occ(&self, x: i32, y: i32) -> Option<T> {
        self.occupied.get(&(x, y)).copied()
    }

    pub fn is_occ(&self, x: i32, y: i32) -> bool {
        self.occupied.contains_key(&(x, y))
    }

    pub fn is_res(&self, x: i32, y: i32) -> bool {
        self.reserved.contains(&(x, y))
    }

    /// `tiles.get(key(x, y))`.
    pub fn at_tile(&self, x: i32, y: i32) -> Option<T> {
        self.tiles.get(&(x, y)).copied()
    }

    pub fn block(&self, t: T) -> &str {
        &self.ts[t].block
    }

    pub fn tlo(&self, t: T) -> i32 {
        lo(self.ts[t].size)
    }
    pub fn thi(&self, t: T) -> i32 {
        hi(self.ts[t].size)
    }

    /// `put(block, x, y, rot, config, size)`.
    pub fn put(
        &mut self,
        block: &str,
        x: i32,
        y: i32,
        rot: i32,
        config: Option<Config>,
        size: i32,
    ) -> Result<T, String> {
        let id = self.ts.len();
        let (l, h) = (lo(size), hi(size));
        for a in x - l..=x + h {
            for b in y - l..=y + h {
                if self.occupied.contains_key(&(a, b)) {
                    return Err(format!("no room for {block} at {a},{b}"));
                }
                self.occupied.insert((a, b), id);
            }
        }
        self.ts.push(Tile {
            block: block.to_string(),
            x,
            y,
            rot,
            size,
            config,
            ..Default::default()
        });
        self.tiles.insert((x, y), id);
        if block == PHASE {
            self.consumers.push(self.bodies.len());
            self.bodies.push(Body {
                x,
                y,
                sz: 1,
                t: id,
                s: None,
                line: None,
                top_y: 0,
            });
        }
        Ok(id)
    }

    /// `put(block, x, y, rot)` (no config, size 1).
    pub fn put1(&mut self, block: &str, x: i32, y: i32, rot: i32) -> Result<T, String> {
        self.put(block, x, y, rot, None, 1)
    }

    /// A `{ x, y, sz, t }` body.
    pub fn body(
        &mut self,
        x: i32,
        y: i32,
        sz: i32,
        t: T,
        s: Option<Rc<Stage>>,
        line: Option<usize>,
        top_y: i32,
    ) -> usize {
        self.bodies.push(Body {
            x,
            y,
            sz,
            t,
            s,
            line,
            top_y,
        });
        self.bodies.len() - 1
    }

    /// `c.l.topY`.
    pub fn top_y(&self, b: usize) -> i32 {
        let c = &self.bodies[b];
        match c.line {
            Some(i) => self.lines[i].top_y,
            None => c.top_y,
        }
    }

    /// `c.l.s`.
    pub fn stage(&self, b: usize) -> &Stage {
        self.bodies[b].s.as_ref().expect("crafter stage")
    }

    /// `tagRate(t, r)`.
    pub fn tag(&mut self, t: T, r: f64) -> T {
        let cur = self.ts[t].rate.unwrap_or(0.0);
        self.ts[t].rate = Some(js::max2(cur, r));
        t
    }

    pub fn set_point(&mut self, t: T, p: [i32; 2]) {
        self.ts[t].config = Some(Config {
            point: Some(p),
            ..Default::default()
        });
    }

    /// `linkB(a, b)`.
    pub fn link_b(&mut self, a: T, b: T) -> Result<(), String> {
        let (bx, by) = (self.ts[b].x, self.ts[b].y);
        let mut a = a;
        let dx = sgn(bx - self.ts[a].x);
        let dy = sgn(by - self.ts[a].y);
        let range = if self.ts[a].block == PHASE { 12 } else { 4 };
        if self.ts[a].block != self.ts[b].block || (dx != 0 && dy != 0) || a == b {
            return Err("invalid item bridge link".into());
        }
        if self.erekir {
            self.native_links.push((a, b, dir_index(dx, dy)));
            return Ok(());
        }
        let distance = |ts: &Vec<Tile>, p: T| (bx - ts[p].x).abs() + (by - ts[p].y).abs();
        while distance(&self.ts, a) > range {
            let (ax, ay) = (self.ts[a].x, self.ts[a].y);
            let mut k = range;
            while k != 0 {
                let c = (ax + dx * k, ay + dy * k);
                if self.occupied.contains_key(&c)
                    || self.reserved.contains(&c)
                    || (self.relay_block && self.no_relay.contains(&c))
                {
                    k -= 1;
                } else {
                    break;
                }
            }
            if k == 0 {
                return Err(format!("no room for a {} relay", self.ts[a].block));
            }
            let block = self.ts[a].block.clone();
            let r = self.put1(&block, ax + dx * k, ay + dy * k, 0)?;
            let p = [self.ts[r].x - ax, self.ts[r].y - ay];
            self.set_point(a, p);
            a = r;
        }
        let p = [bx - self.ts[a].x, by - self.ts[a].y];
        self.set_point(a, p);
        Ok(())
    }

    /// `chain(points)`.
    pub fn chain(&mut self, points: &[T]) -> Result<(), String> {
        for i in 1..points.len() {
            self.link_b(points[i - 1], points[i])?;
        }
        Ok(())
    }

    /// `reserve(t, sign)`.
    pub fn reserve(&mut self, t: T, sign: i32) -> T {
        if self.erekir && self.ts[t].block == self.bridge {
            self.native_ports.insert(t);
        }
        let (dx, dy) = dir(self.ts[t].rot);
        self.reserved
            .insert((self.ts[t].x + sign * dx, self.ts[t].y + sign * dy));
        t
    }

    /// `sorter(x, y, dir, item)`.
    pub fn sorter(&mut self, x: i32, y: i32, d: i32, item: &str) -> Result<T, String> {
        let cfg = Some(Config {
            item: Some(item.to_string()),
            ..Default::default()
        });
        if self.erekir {
            self.put("duct-router", x, y, d, cfg, 1)
        } else {
            self.put("sorter", x, y, 0, cfg, 1)
        }
    }

    pub fn append_item(&mut self, res: &str, t: T, rate: f64) {
        crate::shared::append(&mut self.items, res.to_string(), Feed { t, rate });
    }

    /// `consumers.splice(consumers.findIndex(c => c.t === t), 1)` (-1 removes the last one).
    pub fn drop_consumer(&mut self, t: T) {
        let i = self.consumers.iter().position(|&c| self.bodies[c].t == t);
        match i {
            Some(i) => {
                self.consumers.remove(i);
            }
            None => {
                // JS quirk: splice(-1, 1) removes the last consumer.
                self.consumers.pop();
            }
        }
    }

    /// `[...tiles.values()]`.
    pub fn all_tiles(&self) -> Vec<T> {
        self.tiles.values().copied().collect()
    }

    /// `[minX, maxX, minY, maxY]` of every tile footprint.
    pub fn extent(&self) -> (i32, i32, i32, i32) {
        let (mut x0, mut x1, mut y0, mut y1) = (i32::MAX, i32::MIN, i32::MAX, i32::MIN);
        for &t in self.tiles.values() {
            let s = &self.ts[t];
            x0 = x0.min(s.x - lo(s.size));
            x1 = x1.max(s.x + hi(s.size));
            y0 = y0.min(s.y - lo(s.size));
            y1 = y1.max(s.y + hi(s.size));
        }
        (x0, x1, y0, y1)
    }

    pub fn is_bridge_block(&self, t: T) -> bool {
        let b = &self.ts[t].block;
        b == PHASE || b == self.bridge
    }

    pub fn spot_xy(&self, s: usize) -> K {
        (self.spots[s].x, self.spots[s].y)
    }

    pub fn crafter_of(&self, t: T) -> Option<usize> {
        self.crafters.iter().copied().find(|&c| self.bodies[c].t == t)
    }

    pub fn is_crafter_tile(&self, t: T) -> bool {
        self.crafters.iter().any(|&c| self.bodies[c].t == t)
    }
}
