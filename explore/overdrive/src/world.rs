//! One tick of the game for a print, with speed boosts and power. Every float is the game's 32-bit
//! float, and each function names the method it restates; model/POWER.md has the rules.
use crate::defs::{Kind::*, *};
use std::collections::VecDeque;

pub const NO: usize = usize::MAX;
pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

/// A building to place; `x`, `y` is the lower left tile.
#[derive(Clone, Debug, PartialEq, Default)]
pub struct Place {
    pub def: usize,
    pub x: i32,
    pub y: i32,
    pub rot: usize,
    /// Setting of a sorter or unloader.
    pub item: Option<usize>,
    /// A bridge's target.
    pub to: Option<(i32, i32)>,
    /// Buildings a node is linked to, by a tile of theirs.
    pub links: Vec<(i32, i32)>,
    /// Power a tick, of a test load.
    pub load: f32,
}
impl Place {
    pub fn new(name: &str, x: i32, y: i32, rot: usize) -> Place { Place { def: block(name), x, y, rot, ..Place::default() } }
    pub fn covers(&self, x: i32, y: i32) -> bool {
        let s = def(self.def).size;
        (self.x..self.x + s).contains(&x) && (self.y..self.y + s).contains(&y)
    }
}

/// Outside supply: items or a liquid, handed to `entry` as if `back` had them, `rate` a second.
#[derive(Clone, Debug)]
pub struct Feed {
    pub entry: usize,
    pub back: usize,
    pub item: usize,
    pub liquid: bool,
    pub rate: f64,
    /// Whether the outside keeps what isn't taken (up to 5 items), or a schedule sets the arrivals.
    pub plan: Option<Vec<u32>>,
}

#[derive(Clone, Debug, Default)]
pub struct Site {
    pub places: Vec<Place>,
    pub feeds: Vec<Feed>,
    /// Buildings the endless outside grid is joined to.
    pub grid: Vec<usize>,
    /// Pairs joined by a far away link.
    pub joined: Vec<(usize, usize)>,
    /// What each booster's charge starts with (random in the game).
    pub charge: f32,
}

#[derive(Clone, Debug)]
pub struct B {
    pub def: usize,
    pub kind: usize,
    x: i32,
    y: i32,
    pub rot: usize,
    pub near: Vec<usize>,
    side: Vec<usize>,
    sides: [usize; 4],
    set: Option<usize>,
    pub items: [u32; ITEMS],
    pub total: u32,
    pub liquids: [f32; LIQUIDS],
    current: usize,
    pub scale: f32,
    left: f32,
    pub status: f32,
    pub eff: f32,
    opt: f32,
    wants: bool,
    cdump: usize,
    /// Progress of a crafter, generateTime, heat of a reactor or booster, warmup of an impact reactor.
    pub a: f32,
    /// productionEfficiency; charge of a booster.
    pub b: f32,
    /// itemDurationMultiplier; phaseHeat.
    c: f32,
    /// efficiencyMultiplier; useProgress.
    d: f32,
    /// Last time of the block's timer.
    last: f32,
    pub crafts: u64,
    /// What a burner held when its update began, and when it ended.
    pub seen: (u32, u32),
    // belts
    ids: [u8; 3],
    ys: [f32; 3],
    len: usize,
    mid: usize,
    minitem: f32,
    aligned: usize,
    nap: u32,
    sleeping: bool,
    // routers
    held: usize,
    from: usize,
    age: f32,
    cycles: [usize; ITEMS],
    flips: usize,
    // unloaders
    partners: Vec<Partner>,
    // bridges
    to: usize,
    to_side: usize,
    incoming: [bool; 4],
    take: usize,
    had_link: bool,
    buffer: VecDeque<(u8, f32)>,
    lanes: [VecDeque<(u8, f32)>; 4],
    pub load: f32,
    in_reach: Vec<(usize, f32)>,
}

#[derive(Clone, Copy, Debug)]
struct Partner { who: usize, used: u32, load: f32, gives: bool, takes: bool }

#[derive(Clone, Debug, Default)]
pub struct Graph { pub makers: Vec<usize>, pub users: Vec<usize>, pub stores: Vec<usize>, stored: f32, pub needed: f32, pub made: f32 }

#[derive(Clone, Debug)]
struct Source { entry: usize, back: usize, item: usize, liquid: bool, want: f32, micro: u64, exact: u64, fed: f64, plan: Option<Vec<u32>> }
const WHOLE: u64 = 60_000_000;

#[derive(Clone, Debug)]
pub struct World {
    pub now: i64,
    time: f32,
    pub bs: Vec<B>,
    pub graphs: Vec<Graph>,
    order: Vec<usize>,
    cursor: isize,
    sources: Vec<Source>,
    /// Items each void took.
    pub sunk: Vec<[u64; ITEMS]>,
    /// A reactor that overheated, and when.
    pub burst: Option<(usize, i64)>,
}

fn touching(p: &Place, q: &Place) -> Option<usize> {
    let (s, t) = (def(p.def).size, def(q.def).size);
    let (over_x, over_y) = (p.x < q.x + t && q.x < p.x + s, p.y < q.y + t && q.y < p.y + s);
    match () {
        _ if over_y && q.x == p.x + s => Some(0),
        _ if over_x && q.y == p.y + s => Some(1),
        _ if over_y && q.x + t == p.x => Some(2),
        _ if over_x && q.y + t == p.y => Some(3),
        _ => None,
    }
}

/// `PowerNode.overlaps`: the target's edge is within the laser's range of the node's center.
pub fn laser(node: &Place, other: &Place) -> bool {
    let s = def(node.def).size;
    let (cx, cy) = (2 * node.x + s, 2 * node.y + s);
    let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + def(other.def).size)).max(0);
    let (dx, dy, r) = (gap(cx, other.x), gap(cy, other.y), (2.0 * def(node.def).range) as i32);
    dx * dx + dy * dy < r * r
}

fn lerp(a: f32, b: f32, p: f32) -> f32 { a + (b - a) * p.clamp(0.0, 1.0) }
fn zero(x: f32) -> bool { x.abs() <= 1e-6 }
fn equal(a: f32, b: f32) -> bool { (a - b).abs() <= 1e-6 }

pub fn neighbors(places: &[Place]) -> Result<Vec<Vec<usize>>, String> {
    let n = places.len();
    for i in 0..n {
        for j in 0..i {
            let (p, q) = (&places[i], &places[j]);
            let (s, t) = (def(p.def).size, def(q.def).size);
            if p.x < q.x + t && q.x < p.x + s && p.y < q.y + t && q.y < p.y + s { return Err(format!("overlap at {},{}", p.x.max(q.x), p.y.max(q.y))) }
        }
    }
    Ok((0..n).map(|i| (0..n).filter(|&j| j != i && touching(&places[i], &places[j]).is_some()).collect()).collect())
}

/// Which buildings share a power graph: `getPowerConnections`.
pub fn graphs(site: &Site, near: &[Vec<usize>]) -> Vec<Vec<usize>> {
    let places = &site.places;
    let n = places.len();
    let mut group: Vec<usize> = (0..n).collect();
    fn root(g: &mut [usize], mut i: usize) -> usize { while g[i] != i { g[i] = g[g[i]]; i = g[i] } i }
    let powered = |i: usize| def(places[i].def).power;
    let only_uses = |i: usize| { let d = def(places[i].def); d.uses && !d.gives };
    for i in (0..n).filter(|&i| powered(i)) {
        for &j in &near[i] {
            if powered(j) && !(only_uses(i) && only_uses(j)) {
                let (a, b) = (root(&mut group, i), root(&mut group, j));
                group[a] = b;
            }
        }
        for &(x, y) in &places[i].links {
            if let Some(j) = places.iter().position(|q| q.covers(x, y)) {
                let node = |k: usize| def(places[k].def).kind == Node;
                if j != i && powered(j) && (laser(&places[i], &places[j]) || node(j) && laser(&places[j], &places[i])) {
                    let (a, b) = (root(&mut group, i), root(&mut group, j));
                    group[a] = b;
                }
            }
        }
    }
    let grid = &site.grid;
    for w in grid.windows(2) {
        let (a, b) = (root(&mut group, w[0]), root(&mut group, w[1]));
        group[a] = b;
    }
    for &(a, b) in &site.joined {
        let (a, b) = (root(&mut group, a), root(&mut group, b));
        group[a] = b;
    }
    let mut out: Vec<Vec<usize>> = vec![vec![]; n];
    for i in (0..n).filter(|&i| powered(i)) { let r = root(&mut group, i); out[r].push(i) }
    out.retain(|g| !g.is_empty());
    out
}

impl World {
    pub fn new(site: &Site) -> Result<World, String> { World::with(site, neighbors(&site.places)?) }

    pub fn with(site: &Site, near: Vec<Vec<usize>>) -> Result<World, String> {
        let places = &site.places;
        let n = places.len();
        let mut w = World { now: 0, time: 0.0, bs: vec![], graphs: vec![], order: vec![], cursor: 0, sources: vec![], sunk: vec![[0; ITEMS]; n], burst: None };
        for (i, p) in places.iter().enumerate() {
            let d = def(p.def);
            let side: Vec<usize> = near[i].iter().map(|&j| touching(p, &places[j]).unwrap()).collect();
            let mut sides = [NO; 4];
            if d.size == 1 { near[i].iter().zip(&side).for_each(|(&j, &s)| sides[s] = j) }
            let mut b = B {
                def: p.def, kind: 0, x: p.x, y: p.y, rot: p.rot, near: near[i].clone(), side, sides, set: p.item, items: [0; ITEMS], total: 0, liquids: [0.0; LIQUIDS],
                current: 0, scale: 1.0, left: 0.0, status: 0.0, eff: 0.0, opt: 0.0, wants: false, cdump: 0, a: 0.0, b: 0.0, c: 1.0, d: 1.0,
                last: 0.0, crafts: 0, seen: (0, 0), ids: [0; 3], ys: [0.0; 3], len: 0, mid: 0, minitem: 1.0, aligned: NO, nap: 0, sleeping: false, held: NO,
                from: NO, age: 0.0, cycles: [0; ITEMS], flips: p.rot, partners: vec![], to: NO, to_side: 4, incoming: [false; 4], take: 0,
                had_link: false, buffer: VecDeque::new(), lanes: Default::default(), load: p.load, in_reach: vec![],
            };
            match d.kind {
                Belt => if sides[p.rot] != NO {
                    let q = &places[sides[p.rot]];
                    if def(q.def).is_belt() && q.rot == p.rot { b.aligned = sides[p.rot] }
                },
                Unloader => b.partners = near[i].iter().map(|&who| Partner { who, used: 0, load: 0.0, gives: false, takes: false }).collect(),
                Booster => {
                    (b.b, b.c, b.d) = (site.charge, 0.0, 0.0);
                    let c = |p: &Place| { let s = def(p.def).size as f32 * 4.0; (p.x as f32 * 8.0 + s, p.y as f32 * 8.0 + s) };
                    let (x, y) = c(p);
                    for (j, q) in places.iter().enumerate().filter(|(_, q)| def(q.def).boosted) {
                        let (u, v) = c(q);
                        let dist = ((x - u) * (x - u) + (y - v) * (y - v)).sqrt() - def(q.def).size as f32 * 4.0;
                        if dist < d.range + d.farther { b.in_reach.push((j, dist)) }
                    }
                }
                Bridge | Phase => {
                    let link = |i: usize| -> Option<(usize, usize)> {
                        let a = &places[i];
                        let (x, y) = a.to?;
                        let range = def(a.def).range as i32;
                        let (dx, dy) = (x - a.x, y - a.y);
                        if (dx != 0 && dy != 0) || dx.abs() > range || dy.abs() > range { return None }
                        let j = places.iter().position(|b| (b.x, b.y) == (x, y) && b.def == a.def)?;
                        if j == i || places[j].to == Some((a.x, a.y)) { return None }
                        Some((j, if dx > 0 { 0 } else if dy > 0 { 1 } else if dx < 0 { 2 } else { 3 }))
                    };
                    for j in (0..n).filter(|&j| places[j].def == p.def) {
                        if let Some((to, s)) = link(j) { if to == i { b.incoming[(s + 2) % 4] = true } }
                    }
                    (b.to, b.to_side) = link(i).unwrap_or((NO, 4));
                    b.a = 0.0;
                }
                _ => {}
            }
            if d.updates() { w.order.push(i) }
            w.bs.push(b);
        }
        for g in graphs(site, &near) {
            let mut x = Graph::default();
            for i in g {
                let d = def(places[i].def);
                if d.kind == Battery { x.stores.push(i) } else {
                    if d.gives { x.makers.push(i) }
                    if d.usage.is_some() || d.kind == Load { x.users.push(i) }
                }
            }
            if x.makers.len() + x.users.len() + x.stores.len() > 0 { w.graphs.push(x) }
        }
        for f in &site.feeds {
            w.sources.push(Source { entry: f.entry, back: f.back, item: f.item, liquid: f.liquid, want: f.rate as f32 / 60.0,
                micro: (f.rate * 1e6).round() as u64, exact: 0, fed: 0.0, plan: f.plan.clone() });
        }
        Ok(w)
    }

    pub fn fed(&self, k: usize) -> f64 { self.sources[k].fed }
    fn def(&self, i: usize) -> &'static Def { def(self.bs[i].def) }
    fn side(&self, me: usize, src: usize) -> usize {
        let b = &self.bs[me];
        b.side[b.near.iter().position(|&x| x == src).unwrap()]
    }
    /// Puts items or liquid into a machine before the start.
    pub fn put(&mut self, b: usize, item: usize, n: u32) { self.bs[b].items[item] += n; self.bs[b].total += n }
    pub fn pour(&mut self, b: usize, liquid: usize, n: f32) { self.bs[b].liquids[liquid] += n; self.bs[b].current = liquid }
    pub fn set_status(&mut self, b: usize, s: f32) { self.bs[b].status = s }

    /// `shouldConsume`
    fn should(&self, i: usize) -> bool {
        let (d, b) = (self.def(i), &self.bs[i]);
        match d.kind {
            Crafter => {
                if let Some((o, n)) = d.out { if b.items[o] + n > d.item_cap { return false } }
                if let Some((o, _)) = d.pours { if b.liquids[o] >= d.liquid_cap - 0.001 { return false } }
                true
            }
            Extractor => b.liquids[d.pours.unwrap().0] < d.liquid_cap - 0.01,
            Phase => b.had_link,
            _ => true,
        }
    }

    fn accepts(&self, me: usize, src: usize, item: usize) -> bool {
        let (d, b) = (self.def(me), &self.bs[me]);
        match d.kind {
            Belt => {
                if b.len >= 3 { return false }
                let turn = ((self.side(me, src) + 2) % 4).abs_diff(b.rot);
                (turn == 0 && b.minitem >= 0.4 || turn % 2 == 1 && b.minitem > 0.7) && !(self.def(src).rotates() && b.sides[b.rot] == src)
            }
            Router => b.total == 0 && b.held == NO,
            Junction => { let dir = (self.side(me, src) + 2) % 4; b.lanes[dir].len() < 6 && b.sides[dir] != NO }
            Bridge | Phase => {
                if b.total >= d.item_cap { return false }
                if self.def(src).kind == d.kind && self.bs[src].to == me { return true }
                b.to != NO && self.side(me, src) != b.to_side
            }
            Sorter | Inverted | Overflow | Underflow => self.target(me, src, item).is_some_and(|(to, _)| self.accepts(to, me, item)),
            Void => true,
            Unloader | Node | Mains | Load | Battery | Conduit | LiquidRouter => false,
            _ => d.takes[item] && b.items[item] < d.item_cap,
        }
    }

    fn target(&self, me: usize, src: usize, item: usize) -> Option<(usize, usize)> {
        let (b, kind) = (&self.bs[me], self.def(me).kind);
        let side = self.side(me, src);
        let front = b.sides[(side + 2) % 4];
        let chained = self.def(src).instant();
        let blocked = |x: usize| x == NO || chained && self.def(x).instant();
        let split = |first: usize, second: usize, bit: usize| {
            let ok = |x: usize| !blocked(x) && self.accepts(x, me, item);
            match (ok(first), ok(second)) {
                (true, false) => Some((first, 0)),
                (false, true) => Some((second, 0)),
                (false, false) => None,
                _ => Some((if b.flips & bit == 0 { first } else { second }, bit)),
            }
        };
        if matches!(kind, Sorter | Inverted) {
            let dir = (side + 2) % 4;
            if (Some(item) == b.set) != (kind == Inverted) { return if blocked(front) { None } else { Some((front, 0)) } }
            split(b.sides[(dir + 3) % 4], b.sides[(dir + 1) % 4], 1 << dir)
        } else {
            let forward = !blocked(front) && self.accepts(front, me, item);
            if forward && kind == Overflow { return Some((front, 0)) }
            split(b.sides[(side + 3) % 4], b.sides[(side + 1) % 4], 1 << side).or(if forward { Some((front, 0)) } else { None })
        }
    }

    fn wake(&mut self, me: usize) {
        self.bs[me].nap = 0;
        if std::mem::replace(&mut self.bs[me].sleeping, false) { self.order.push(me) }
    }
    /// `sleep`: after 60 idle updates the building leaves the list and the last one takes its place.
    fn doze(&mut self, me: usize) {
        self.bs[me].nap += 1;
        if self.bs[me].nap >= 60 && !self.bs[me].sleeping {
            self.bs[me].sleeping = true;
            self.order.swap_remove(self.cursor as usize);
            self.cursor -= 1;
        }
    }

    fn hand(&mut self, me: usize, src: usize, item: usize) {
        match self.def(me).kind {
            Belt => {
                let behind = (self.side(me, src) + 2) % 4 == self.bs[me].rot;
                self.wake(me);
                let b = &mut self.bs[me];
                if b.len >= 3 { return }
                let at = if behind { 0 } else { b.mid };
                let mut i = (at + 1).max(b.len);
                while i > at { b.ids[i] = b.ids[i - 1]; b.ys[i] = b.ys[i - 1]; i -= 1 }
                b.len += 1;
                b.ids[at] = item as u8;
                b.ys[at] = if behind { 0.0 } else { 0.5 };
            }
            Router => { let b = &mut self.bs[me]; (b.held, b.from, b.age) = (item, src, 0.0) }
            Junction => { let dir = (self.side(me, src) + 2) % 4; let t = self.time; self.bs[me].lanes[dir].push_back((item as u8, t)) }
            Sorter | Inverted | Overflow | Underflow => if let Some((to, bit)) = self.target(me, src, item) {
                self.bs[me].flips ^= bit;
                self.hand(to, me, item);
            },
            Void => self.sunk[me][item] += 1,
            _ => self.put(me, item, 1),
        }
    }
    fn give(&mut self, to: usize, src: usize, item: usize) -> bool {
        let ok = self.accepts(to, src, item);
        if ok { self.hand(to, src, item) }
        ok
    }

    /// `dump(item)`, `offload` and, with no item given, `dump()`. Says which item went.
    fn dump(&mut self, me: usize, only: Option<usize>, own: bool) -> Option<usize> {
        let (n, start) = (self.bs[me].near.len(), self.bs[me].cdump);
        if own && (self.bs[me].total == 0 || only.is_some_and(|i| self.bs[me].items[i] == 0)) { return None }
        for i in 0..n {
            let to = self.bs[me].near[(i + start) % n];
            self.bs[me].cdump = (self.bs[me].cdump + 1) % n;
            let open = !self.bs[me].incoming[self.bs[me].side[(i + start) % n]];
            for item in only.map_or(0..ITEMS, |i| i..i + 1) {
                if (!own || self.bs[me].items[item] > 0) && open && self.give(to, me, item) {
                    if own { self.bs[me].items[item] -= 1; self.bs[me].total -= 1 }
                    return Some(item);
                }
            }
        }
        None
    }

    fn accepts_liquid(&self, me: usize, src: usize, liquid: usize) -> bool {
        let (d, b) = (self.def(me), &self.bs[me]);
        match d.kind {
            Conduit | LiquidRouter => (b.current == liquid || b.liquids[b.current] < 0.2)
                && (d.kind == LiquidRouter || (self.reaches(src, me) + 2) % 4 != b.rot as i32),
            _ => d.liquid.is_some_and(|(l, _)| l == liquid),
        }
    }
    /// `Tile.absoluteRelativeTo` from `src` to the 1x1 building `me`.
    fn reaches(&self, src: usize, me: usize) -> i32 {
        let (s, m) = (&self.bs[src], &self.bs[me]);
        let size = self.def(src).size;
        let o = (size - 1) / 2;
        let half = if size % 2 == 1 { 0.0 } else { 0.5f32 };
        let (dx, dy) = ((s.x + o - m.x) as f32 + half, (s.y + o - m.y) as f32 + half);
        if dx.abs() > dy.abs() { if dx <= -1.0 { 0 } else if dx >= 1.0 { 2 } else { -1 } }
        else if dy <= -1.0 { 1 } else if dy >= 1.0 { 3 } else { -1 }
    }
    fn add_liquid(&mut self, me: usize, liquid: usize, amount: f32) { let b = &mut self.bs[me]; b.liquids[liquid] += amount; b.current = liquid }
    fn drop_liquid(&mut self, me: usize, liquid: usize, amount: f32) { let have = self.bs[me].liquids[liquid]; self.add_liquid(me, liquid, (-amount).max(-have)) }

    /// `dumpLiquid(liquid, 2)`
    fn dump_liquid(&mut self, me: usize, liquid: usize) {
        let (n, start) = (self.bs[me].near.len(), self.bs[me].cdump);
        if self.bs[me].liquids[liquid] <= 0.0001 { return }
        let cap = self.def(me).liquid_cap;
        for i in 0..n {
            self.bs[me].cdump = (self.bs[me].cdump + 1) % n;
            let to = self.bs[me].near[(i + start) % n];
            let far = self.def(to).liquid_cap;
            if far == 0.0 { continue }
            let (theirs, mine) = (self.bs[to].liquids[liquid] / far, self.bs[me].liquids[liquid] / cap);
            if theirs < mine {
                let flow = (far - self.bs[to].liquids[liquid]).min((mine - theirs) * cap / 2.0);
                if self.takes_liquid(to, me, liquid) {
                    self.add_liquid(to, liquid, flow);
                    self.drop_liquid(me, liquid, flow);
                }
            }
        }
    }
    fn takes_liquid(&mut self, to: usize, me: usize, liquid: usize) -> bool {
        // A conduit's acceptLiquid wakes it up, whatever it answers.
        if self.def(to).kind == Conduit { self.wake(to) }
        self.accepts_liquid(to, me, liquid)
    }

    pub fn tick(&mut self) {
        self.now += 1;
        self.time = self.now as f32;
        for k in 0..self.sources.len() {
            let (entry, back, item) = (self.sources[k].entry, self.sources[k].back, self.sources[k].item);
            if self.sources[k].liquid {
                let room = self.def(entry).liquid_cap - self.bs[entry].liquids[item];
                let flow = room.min(self.sources[k].want);
                if flow > 0.0 && self.takes_liquid(entry, back, item) { self.add_liquid(entry, item, flow); self.sources[k].fed += flow as f64 }
                continue;
            }
            match &self.sources[k].plan {
                Some(p) => self.sources[k].exact += p[(self.now - 1) as usize % p.len()] as u64 * WHOLE,
                None => self.sources[k].exact += self.sources[k].micro,
            }
            while self.sources[k].exact >= WHOLE && self.give(entry, back, item) { self.sources[k].exact -= WHOLE; self.sources[k].fed += 1.0 }
            if self.sources[k].plan.is_none() { self.sources[k].exact = self.sources[k].exact.min(5 * WHOLE) }
        }
        for g in 0..self.graphs.len() { self.power(g) }
        self.cursor = 0;
        while (self.cursor as usize) < self.order.len() {
            let me = self.order[self.cursor as usize];
            self.update(me);
            self.cursor += 1;
        }
    }

    /// `PowerGraph.update`
    fn power(&mut self, g: usize) {
        let g0 = std::mem::take(&mut self.graphs[g]);
        let Graph { makers, users, stores, stored: last_stored, .. } = g0;
        let mut needed = 0f32;
        for &i in &users {
            let b = &self.bs[i];
            if b.wants { needed += self.usage(i) * (if self.should(i) { 1f32 } else { 0.0 }) * b.scale }
        }
        let mut made = 0f32;
        for &i in &makers {
            let d = self.def(i);
            made += if d.kind == Mains { d.make } else { d.make * self.bs[i].b } * self.bs[i].scale;
        }
        let (asked, given) = (needed, made);
        let mut stored = 0f32;
        for &i in &stores { stored += self.bs[i].status * self.def(i).buffer }
        let mut charged = false;
        if !equal(needed, made) {
            if needed > made {
                if !equal(stored, 0.0) {
                    let short = needed - made;
                    let part = 1f32.min(short / stored);
                    for &i in &stores { self.bs[i].status *= 1.0 - part }
                    made += stored.min(short);
                }
            } else {
                charged = true;
                let over = made - needed;
                let mut room = 0f32;
                for &i in &stores { room += (1.0 - self.bs[i].status) * self.def(i).buffer }
                if !equal(room, 0.0) {
                    let part = (over / room).min(1.0);
                    for &i in &stores { let s = self.bs[i].status; self.bs[i].status += (1.0 - s) * part }
                    made -= over.min(room);
                }
            }
        }
        let _ = last_stored;
        let cover = if zero(needed) && zero(made) && !charged && zero(stored) { 0.0 } else if zero(needed) { 1.0 } else { 1f32.min(made / needed) };
        for &i in &users {
            let use_ = self.usage(i);
            let b = &mut self.bs[i];
            b.status = if b.wants { cover } else { let s = 1f32.min(made / (needed + use_ * b.scale)); if s.is_nan() { 0.0 } else { s } };
        }
        self.graphs[g] = Graph { makers, users, stores, stored, needed: asked, made: given };
    }
    fn usage(&self, i: usize) -> f32 { let d = self.def(i); if d.kind == Load { self.bs[i].load } else { d.usage.unwrap() } }

    /// `BuildingComp.update`
    fn update(&mut self, me: usize) {
        let d = self.def(me);
        self.bs[me].left -= 1.0;
        if self.bs[me].left <= 0.0 { self.bs[me].scale = 1.0 }
        self.consumption(me, d);
        match d.kind {
            Belt => self.belt(me, d),
            Crafter => self.craft(me, d),
            Extractor => {
                let (l, amount) = d.pours.unwrap();
                let b = &self.bs[me];
                if b.eff > 0.0 && b.liquids[l] < d.liquid_cap - 0.001 {
                    let flow = (d.liquid_cap - b.liquids[l]).min(amount * b.scale * 1.0 * b.eff);
                    self.add_liquid(me, l, flow);
                }
                self.dump_liquid(me, l);
            }
            Burner => self.burner(me, d),
            Solar => self.bs[me].b = 1.0,
            Reactor => self.reactor(me, d),
            Impact => self.impact(me, d),
            Booster => self.booster(me, d),
            Router => self.router(me, d),
            Junction => self.junction(me, d),
            Unloader => self.unloader(me, d),
            Bridge | Phase => self.bridge(me, d),
            Conduit => self.conduit(me, d),
            LiquidRouter => { let l = self.bs[me].current; self.dump_liquid(me, l) }
            _ => {}
        }
    }

    /// `updateConsumption`
    fn consumption(&mut self, me: usize, d: &Def) {
        let plain = d.usage.is_none() && d.input.is_empty() && d.fuel.is_none() && d.liquid.is_none() && d.kind != Load;
        if plain {
            let b = &mut self.bs[me];
            (b.eff, b.opt, b.wants) = (1.0, 1.0, true);
            return;
        }
        let update = self.should(me);
        let b = &mut self.bs[me];
        let (mut min, mut wants) = (1f32, true);
        let mut see = |r: f32| { if r <= 0.0000001 { wants = false } min = min.min(r) };
        let burning = d.kind == Burner && b.a > 0.0;
        if !d.input.is_empty() { see(if burning || d.input.iter().all(|&(i, n)| b.items[i] >= n) { 1.0 } else { 0.0 }) }
        if let Some(f) = &d.fuel { see(if burning || (0..ITEMS).any(|i| f[i] > 0.0 && b.items[i] > 0) { 1.0 } else { 0.0 }) }
        if let Some((l, amount)) = d.liquid { see((b.liquids[l] / (amount * b.scale)).min(1.0)) }
        if d.usage.is_some() || d.kind == Load { min = min.min(b.status) }
        b.wants = wants;
        let opt = if d.boost.is_empty() { 1.0 } else if d.boost.iter().all(|&(i, n)| b.items[i] >= n) { 1.0 } else { 0f32 };
        (b.eff, b.opt) = if update { (min, opt.min(min)) } else { (0.0, 0.0) };
        // updateEfficiencyMultiplier of a burner
        if let (Burner, Some(f)) = (d.kind, &d.fuel) {
            if let Some(i) = (0..ITEMS).find(|&i| f[i] > 0.0 && b.items[i] > 0) { b.d = f[i] }
        }
        if update && b.eff > 0.0 && d.kind != Reactor {
            if let Some((l, amount)) = d.liquid { let use_ = amount * (b.eff * b.scale); self.drop_liquid(me, l, use_) }
        }
    }

    /// `consume`
    fn consume(&mut self, me: usize, d: &Def) {
        let b = &mut self.bs[me];
        for &(i, n) in d.input.iter().chain(&d.boost) { let n = n.min(b.items[i]); b.items[i] -= n; b.total -= n }
        if let Some(f) = &d.fuel {
            if let Some(i) = (0..ITEMS).find(|&i| f[i] > 0.0 && b.items[i] > 0) { b.items[i] -= 1; b.total -= 1 }
        }
    }

    fn craft(&mut self, me: usize, d: &Def) {
        let b = &mut self.bs[me];
        if b.eff > 0.0 {
            let edelta = b.eff * b.scale;
            let mut scaling = 1f32;
            if let Some((l, amount)) = d.pours { scaling = scaling.min((d.liquid_cap - b.liquids[l]) / (amount * edelta)) }
            b.a += 1f32 / d.craft * edelta * scaling;
            if let Some((l, amount)) = d.pours {
                let scaling = 1f32.min((d.liquid_cap - b.liquids[l]) / (amount * edelta));
                let inc = 1f32 / 1f32 * edelta * scaling;
                let flow = (amount * inc).min(d.liquid_cap - b.liquids[l]);
                self.add_liquid(me, l, flow);
            }
        }
        if self.bs[me].a >= 1.0 {
            self.consume(me, d);
            self.bs[me].crafts += 1;
            if let Some((o, n)) = d.out {
                for _ in 0..n { if self.dump(me, Some(o), false).is_none() { self.put(me, o, 1) } }
            }
            self.bs[me].a %= 1.0;
        }
        if let Some((o, n)) = d.out {
            if self.time - self.bs[me].last >= 5f32 / self.bs[me].scale {
                self.bs[me].last = self.time;
                for _ in 0..n { if self.dump(me, Some(o), true).is_none() { break } }
            }
        }
        if let Some((l, _)) = d.pours { self.dump_liquid(me, l) }
    }

    /// `ConsumeGeneratorBuild.updateTile`
    fn burner(&mut self, me: usize, d: &Def) {
        let b = &mut self.bs[me];
        let valid = b.eff > 0.0;
        b.seen.0 = b.total as u32;
        b.b = b.eff * b.d;
        if valid && d.has_longer {
            if let Some(i) = (0..ITEMS).find(|&i| d.fuel.unwrap()[i] > 0.0 && b.items[i] > 0) { b.c = d.longer[i] }
        }
        if valid && b.a <= 0.0 {
            self.consume(me, d);
            self.bs[me].crafts += 1;
            self.bs[me].a = 1.0;
        }
        let b = &mut self.bs[me];
        b.a -= b.scale / (d.burn * b.c);
        b.seen.1 = b.total as u32;
    }

    /// `NuclearReactorBuild.updateTile`
    fn reactor(&mut self, me: usize, d: &Def) {
        let (fuel, _) = d.input[0];
        let time = self.time;
        let b = &mut self.bs[me];
        let full = b.items[fuel] as f32 / d.item_cap as f32;
        b.b = full;
        if b.items[fuel] > 0 {
            let more = full * d.heating * b.scale.min(4.0);
            b.a += more;
            let wait = d.burn / (b.scale + if b.a > more { 1.0 * b.a * d.hotter } else { 0.0 });
            if time - b.last >= wait { b.last = time; self.consume(me, d) }
        } else {
            b.b = 0.0;
            b.a = 0f32.max(b.a - 1.0 / d.ambient);
        }
        let b = &mut self.bs[me];
        if b.a > 0.0 {
            let used = b.liquids[b.current].min(b.a / d.coolant);
            b.a -= used * d.coolant;
            let l = b.current;
            self.drop_liquid(me, l, used);
        }
        let b = &mut self.bs[me];
        b.a = b.a.clamp(0.0, 1.0);
        if b.a >= 0.999 && self.burst.is_none() { self.burst = Some((me, self.now)) }
    }

    /// `ImpactReactorBuild.updateTile`
    fn impact(&mut self, me: usize, d: &Def) {
        let time = self.time;
        let b = &mut self.bs[me];
        if b.eff >= 0.9999 && b.status >= 0.99 {
            b.a = lerp(b.a, 1.0, d.warmup * b.scale);
            if (b.a - 1.0).abs() <= 0.001 { b.a = 1.0 }
            if time - b.last >= d.burn / b.scale { b.last = time; self.consume(me, d) }
        } else { b.a = lerp(b.a, 0.0, 0.01) }
        let b = &mut self.bs[me];
        b.b = (b.a as f64).powi(5) as f32;
    }

    /// `OverdriveBuild.updateTile`
    fn booster(&mut self, me: usize, d: &Def) {
        let b = &mut self.bs[me];
        b.a = lerp(b.a, if b.eff > 0.0 { 1.0 } else { 0.0 }, 0.08);
        b.b += b.a;
        if d.phase > 0.0 { b.c = lerp(b.c, b.opt, 0.1) }
        if b.b >= d.reload {
            let reach = d.range + b.c * d.farther;
            b.b = 0.0;
            let boost = (d.speed + b.c * d.phase) * b.eff;
            let near = std::mem::take(&mut b.in_reach);
            for &(j, dist) in near.iter().filter(|x| x.1 < reach) {
                let _ = dist;
                let o = &mut self.bs[j];
                if boost >= o.scale - 0.001 { o.left = o.left.max(d.reload + 1.0) }
                o.scale = o.scale.max(boost);
            }
            self.bs[me].in_reach = near;
        }
        let b = &mut self.bs[me];
        if b.eff > 0.0 { b.d += b.scale }
        if b.d >= d.burn { self.consume(me, d); self.bs[me].d %= d.burn }
    }

    fn belt(&mut self, me: usize, d: &Def) {
        let ahead = self.bs[me].aligned;
        let ahead = if ahead == NO { 1.0 } else { self.bs[ahead].minitem };
        let b = &mut self.bs[me];
        (b.minitem, b.mid) = (1.0, 0);
        if b.len == 0 && equal(b.scale, 1.0) { return self.doze(me) }
        let next = b.sides[b.rot];
        let limit = if b.aligned == NO { 1.0 } else { 1.0 - (0.4f32 - ahead).max(0.0) };
        let moved = d.speed * (b.eff * b.scale);
        for i in (0..b.len).rev() {
            let b = &mut self.bs[me];
            let room = (if i == b.len - 1 { 100.0 } else { b.ys[i + 1] }) - 0.4f32;
            b.ys[i] += (room - b.ys[i]).min(moved).max(0.0);
            if b.ys[i] > limit { b.ys[i] = limit }
            if b.ys[i] > 0.5 && i > 0 { b.mid = i - 1 }
            let (y, item) = (b.ys[i], b.ids[i]);
            if y >= 1.0 && next != NO && self.give(next, me, item as usize) { self.bs[me].len = self.bs[me].len.min(i) }
            else if y < self.bs[me].minitem { self.bs[me].minitem = y }
        }
        self.wake(me);
    }

    fn router(&mut self, me: usize, d: &Def) {
        let b = &mut self.bs[me];
        if b.held == NO { return }
        b.age += 1f32 / d.speed * b.scale;
        let (item, from, age, n) = (b.held, b.from, b.age, b.near.len());
        let start = b.cycles[item];
        for i in 0..n {
            let to = self.bs[me].near[(i + start) % n];
            if to == from && self.def(from).kind == Overflow || !self.accepts(to, me, item) { continue }
            let slow = self.def(to).kind == Router || self.def(to).instant();
            if age >= 1.0 || !slow {
                self.bs[me].cycles[item] = (start + i + 1) % n;
                self.hand(to, me, item);
                self.bs[me].held = NO;
            }
            return;
        }
    }

    fn junction(&mut self, me: usize, d: &Def) {
        for dir in 0..4 {
            let b = &self.bs[me];
            let Some(&(item, since)) = b.lanes[dir].front() else { continue };
            let to = b.sides[dir];
            if self.time >= since + d.speed / b.scale && to != NO && self.give(to, me, item as usize) { self.bs[me].lanes[dir].pop_front(); }
        }
    }

    /// `items.take()`
    fn take(&mut self, me: usize) -> Option<usize> {
        let b = &mut self.bs[me];
        for i in 0..ITEMS {
            let k = (i + b.take) % ITEMS;
            if b.items[k] > 0 { b.items[k] -= 1; b.total -= 1; b.take = (k + 1) % ITEMS; return Some(k) }
        }
        None
    }

    fn bridge(&mut self, me: usize, d: &Def) {
        let time = self.time;
        let to = self.bs[me].to;
        self.bs[me].had_link = to != NO;
        if to == NO {
            // `dumpAccumulate`, but `dump` of a buffered bridge
            if d.kind == Bridge { self.dump(me, None, true); return }
            self.bs[me].age += self.bs[me].scale;
            while self.bs[me].age >= 1.0 { self.dump(me, None, true); self.bs[me].age -= 1.0 }
            return;
        }
        if d.kind == Phase {
            self.bs[me].a += self.bs[me].eff * self.bs[me].scale;
            while self.bs[me].a >= 2.0 {
                if let Some(item) = self.take(me) { if !self.give(to, me, item) { self.put(me, item, 1) } }
                self.bs[me].a -= 2.0;
            }
            return;
        }
        if self.bs[me].buffer.len() < 14 {
            if let Some(item) = self.take(me) { self.bs[me].buffer.push_back((item as u8, time)) }
        }
        let b = &mut self.bs[me];
        let ready = b.buffer.front().filter(|x| time >= x.1 + 74f32 / b.scale).map(|x| x.0);
        if time - b.last >= 4f32 / b.scale {
            b.last = time;
            if let Some(item) = ready { if self.give(to, me, item as usize) { self.bs[me].buffer.pop_front(); } }
        }
    }

    fn conduit(&mut self, me: usize, d: &Def) {
        let l = self.bs[me].current;
        if self.bs[me].liquids[l] <= 0.0001 { return self.doze(me) }
        let next = self.bs[me].sides[self.bs[me].rot];
        if next == NO {
            let leak = self.bs[me].liquids[l] / 1.5;
            self.drop_liquid(me, l, leak);
        } else if self.def(next).liquid_cap > 0.0 {
            let far = self.def(next).liquid_cap;
            let have = self.bs[me].liquids[l];
            let (theirs, mine) = (self.bs[next].liquids[l] / far, have / d.liquid_cap * d.pressure);
            let flow = ((mine - theirs).clamp(0.0, 1.0) * d.liquid_cap).min(have).min(far - self.bs[next].liquids[l]);
            if flow > 0.0 && theirs <= mine && self.takes_liquid(next, me, l) { self.add_liquid(next, l, flow); self.drop_liquid(me, l, flow) }
        }
        self.wake(me);
    }

    fn load(&self, b: usize, item: usize) -> f32 {
        let (d, b) = (self.def(b), &self.bs[b]);
        let have = match d.kind {
            Belt => b.ids[..b.len].iter().filter(|&&i| i as usize == item).count() as u32,
            Router => (b.held == item) as u32,
            _ => b.items[item],
        };
        if d.item_cap == 0 { 0.0 } else { have as f32 / d.item_cap as f32 }
    }
    fn gives(&self, b: usize, item: usize) -> bool {
        // Belts, routers, bridges and boosters aren't `unloadable`, except boosters, which are.
        matches!(self.def(b).kind, Crafter | Burner | Reactor | Impact | Booster) && self.bs[b].items[item] > 0
    }

    fn possible(&mut self, me: usize, item: usize) -> bool {
        let (mut giver, mut taker, mut distinct) = (false, false, false);
        for k in 0..self.bs[me].partners.len() {
            let who = self.bs[me].partners[k].who;
            let (takes, gives) = (self.accepts(who, me, item), self.gives(who, item));
            distinct |= giver && takes || taker && gives;
            giver |= gives;
            taker |= takes;
            let p = &mut self.bs[me].partners[k];
            (p.takes, p.gives) = (takes, gives);
        }
        distinct
    }

    /// `UnloaderBuild.updateTile`
    fn unloader(&mut self, me: usize, d: &Def) {
        let b = &mut self.bs[me];
        b.a += b.scale;
        if b.a < d.speed || b.partners.len() < 2 { return }
        let item = match b.set {
            Some(i) => self.possible(me, i).then_some(i),
            None => { let last = b.held.min(ITEMS); (1..=ITEMS_ALL).map(|i| (if last == ITEMS { 0 } else { last } + i) % ITEMS_ALL).find(|&i| i < ITEMS && self.possible(me, i)) }
        };
        let mut moved = false;
        if let Some(item) = item {
            self.bs[me].held = item;
            let mut ps = std::mem::take(&mut self.bs[me].partners);
            for p in ps.iter_mut() { p.load = self.load(p.who, item); p.used = (p.used + 1) % i32::MAX as u32 }
            ps.sort_by(|a, b| (a.gives && !a.takes).cmp(&(b.gives && !b.takes)).then((a.gives || !a.takes).cmp(&(b.gives || !b.takes)))
                .then(a.load.partial_cmp(&b.load).unwrap()).then(b.used.cmp(&a.used)));
            while self.bs[me].a >= d.speed {
                // canLoad is as found before; acceptItem and has are asked again.
                let Some(to) = ps.iter().position(|p| p.takes && self.accepts(p.who, me, item)) else { break };
                let Some(from) = ps.iter().rposition(|p| p.gives && self.gives(p.who, item)) else { break };
                (ps[from].load, ps[to].load) = (self.load(ps[from].who, item), self.load(ps[to].who, item));
                if ps[from].load == ps[to].load && ps[from].takes { break }
                self.hand(ps[to].who, me, item);
                let g = &mut self.bs[ps[from].who];
                g.items[item] -= 1;
                g.total -= 1;
                (ps[to].used, ps[from].used) = (0, 0);
                self.bs[me].a -= d.speed;
                moved = true;
            }
            self.bs[me].partners = ps;
        }
        if !moved { self.bs[me].a = self.bs[me].a.min(d.speed) }
    }

    /// The whole state, for the comparison with the game. Compare.java writes the same.
    pub fn state(&self, i: usize, out: &mut Vec<u32>) {
        let (d, b) = (self.def(i), &self.bs[i]);
        let f = |x: f32| x.to_bits();
        if d.updates() && !matches!(d.kind, Battery | Void) { out.extend([f(b.scale), f(b.left)]) }
        if d.power && (d.usage.is_some() || d.buffer > 0.0 || d.kind == Load) { out.push(f(b.status)) }
        if d.item_cap > 0 && !matches!(d.kind, Belt | Router) { out.extend(b.items) }
        if d.liquid_cap > 0.0 { out.extend(b.liquids.map(|x| f(x))) }
        match d.kind {
            Belt => { out.push(b.len as u32); for k in 0..b.len { out.extend([b.ids[k] as u32, f(b.ys[k])]) } out.extend([f(b.minitem), b.mid as u32]) }
            Crafter => out.extend([f(b.a), f(b.eff), b.cdump as u32]),
            Burner => out.extend([f(b.a), f(b.b)]),
            Solar => out.push(f(b.b)),
            Reactor | Impact => out.extend([f(b.a), f(b.b)]),
            Booster => out.extend([f(b.a), f(b.b), f(b.c), f(b.d)]),
            Router => out.push(if b.held == NO { u32::MAX } else { b.held as u32 }),
            Bridge => { out.push(b.buffer.len() as u32); out.extend(b.buffer.iter().map(|x| x.0 as u32)) }
            Phase => out.push(f(b.a)),
            Unloader => if b.partners.len() >= 2 { out.push(f(b.a)) },
            Void => out.extend(self.sunk[i].map(|x| x as u32)),
            _ => {}
        }
    }
}
/// The game's items in all, Erekir's included: an unset unloader goes through them.
const ITEMS_ALL: usize = 22;
