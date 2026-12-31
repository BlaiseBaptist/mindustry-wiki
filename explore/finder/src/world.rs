//! One print, tick by tick. The rules are those of explore/sim2/src/world.rs (compared there with the real game),
//! with the machine's numbers taken from the recipe, and with tiles that aren't decided yet: when the run asks
//! such a tile anything that its types answer differently, `event` is set and the run is of no further use.
use crate::{geo::*, recipe::*};
use std::cell::Cell as Mem;

pub const NO: u8 = 255;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum K { Open, OpenOut, Node, Belt, Tray, Junction, Bridge, Phase, Gate, Hub, Unloader, Machine, Void }

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Event {
    /// `side` asks `cell` whether it takes an item (4: over a link)
    Ask { cell: u8, side: u8, belt: bool },
    /// is there a block at all?
    Exist { cell: u8 },
    /// an unloader here would move one of these items
    Act { cell: u8, items: u8 },
    /// does `from` link to the end `to`?
    Link { from: u8, to: u8, phase: bool },
    Outlet(u8),
    /// the types with these codes (`code`) go another way than the rest of the cell's
    Divide { cell: u8, codes: u32 },
}

/// Types that are followed together until they differ: gates and sorters, unloaders, titanium and armored conveyors.
pub fn code(t: T) -> u32 {
    let of = |i: u8| if i == NONE { 6 } else { i as u32 };
    match t { T::Gate(u) => 1 << u as u32, T::Sorter(i, inv) => 1 << (2 + of(i) + 7 * inv as u32), T::Unloader(i) => 1 << of(i), T::Belt(v, _) => 1 << v, _ => 0 }
}
const OVER: u32 = 1;
const UNDER: u32 = 2;
/// Codes of the sorters that let this item go straight on.
fn straight(item: u8) -> u32 { let own = 1u32 << (2 + item); own | (0x7F << 9) & !(own << 7) }


#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Dock { Move, Load, Unload }

#[derive(Clone, Debug)]
pub struct Info {
    pub k: K,
    pub x: i32,
    pub y: i32,
    pub size: i32,
    pub rot: u8,
    /// belts: 0 plain, 1 titanium, 2 armored; open tiles: items that an unloader here could take
    pub v: u8,
    /// `code` of what it may be
    pub mask: u32,
    slot: usize,
    near: [u8; 4],
    pub nb: Vec<u8>,
    aligned: u8,
    to: u8,
    to_side: u8,
    incoming: [bool; 4],
    dock: Dock,
    /// the cell or outlet it stands for
    pub cell: u8,
    refuse: u16,
    /// ends: open cells that may link to it, and the side they are on
    maybe: Vec<(u8, u8)>,
    order: bool,
    /// open, but known not to be empty
    there: bool,
}
impl Info {
    fn instant(&self) -> bool { self.k == K::Gate }
    fn rotates(&self) -> bool { matches!(self.k, K::Belt | K::Tray) }
}

#[derive(Clone, Debug)]
struct Belt { ids: [u8; 3], ys: [f32; 3], len: usize, mid: usize, minitem: f32, nap: u32, sleeping: bool }
#[derive(Clone, Debug)]
struct Oven { items: [u32; MAXI], progress: f32, cdump: usize, crafts: u64 }
#[derive(Clone, Debug)]
struct Hub { item: u8, from: u8, age: u32, cycles: [u8; MAXI] }
#[derive(Clone, Debug, Default)]
struct Lane { q: [(u8, u32); 6], n: usize }
#[derive(Clone, Debug)]
struct Span { items: [u32; MAXI], take: usize, buf: [(u8, u32); 14], n: usize, counter: u32, had: bool, cdump: usize }
#[derive(Clone, Copy, Debug)]
struct Partner { who: u8, used: u32, load: f32, gives: bool, takes: bool }
#[derive(Clone, Debug)]
struct Lifter { timer: u32, last: u8, p: Vec<Partner> }
#[derive(Clone, Debug)]
struct Tray { items: [u32; MAXI], last: u8, full: bool, cooldown: f32, cdump: usize }

/// How an inlet's items come.
#[derive(Clone, Copy, PartialEq, Debug)]
pub enum Come {
    /// one every tick
    Flood,
    /// as late as the guarantee of num / den a tick lets them
    Late(u32, u32),
    /// evenly
    Even(u32, u32),
    /// at random, the same again every `PERIOD` ticks, but never owing an item: seed, chance of 16 for each stretch
    Rough(u32, u32, u32),
    /// more than the law allows: until LUMPS_END items run ahead of the rate in lumps and then nothing comes for a while,
    /// never behind since the start; after it as Late
    Lumps(u32, u32, u32),
}
pub const LUMPS_END: u32 = 12_000;
/// A multiple of 20 and 4, the clocks that the key doesn't hold.
pub const PERIOD: u32 = 960;
#[derive(Clone, Debug)]
pub struct Feed { pub entry: u8, pub back: u8, pub item: u8, pub come: Come, pub level: u32, pub owed: u32, pub fed: u64, /** items that came, for Lumps */ pub came: u32 }

impl Feed {
    /// Without an item now a whole one would be owed.
    pub fn must(&self) -> bool { match self.come { Come::Flood => true, Come::Late(n, d) | Come::Even(n, d) | Come::Rough(n, d, _) | Come::Lumps(n, d, _) => self.owed + n >= d } }
}

#[derive(Clone, Copy, Debug)]
pub struct Setup<'a> {
    pub ports: &'a [u8],
    pub dom: &'a [Set],
    pub yes: u64,
    pub no: u64,
    /// placement order of machines, distributors and cells
    pub order: &'a [u8],
    /// the game's rounding instead of exact times
    pub float: bool,
    /// shuffles neighbours and unloader counters if not 0
    pub seed: u64,
    /// linked phase inlets get an outside phase conveyor
    /** for tests: belts never leave the list of updates, so that unused tiles have no effect at all */ pub awake: bool, pub beam: bool,
}

#[derive(Clone)]
pub struct World {
    awake: bool,

    pub now: u32,
    pub float: bool,
    n: usize,
    cap: u32,
    time: u32,
    need: [u32; MAXI],
    product: u8,
    amount: u32,
    pub info: Vec<Info>,
    belts: Vec<Belt>,
    ovens: Vec<Oven>,
    hubs: Vec<Hub>,
    lanes: Vec<[Lane; 4]>,
    spans: Vec<Span>,
    flips: Vec<u8>,
    lifters: Vec<Lifter>,
    trays: Vec<Tray>,
    pub sold: [u64; MAXI],
    pub feeds: Vec<Feed>,
    order: Vec<u8>,
    cursor: isize,
    warm: bool,
    pub event: Mem<Option<Event>>,
}

pub struct Rng(pub u64);
impl Rng {
    pub fn next(&mut self) -> u64 {
        self.0 = self.0.wrapping_add(0x9E3779B97F4A7C15);
        let mut z = self.0;
        z = (z ^ (z >> 30)).wrapping_mul(0xBF58476D1CE4E5B9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94D049BB133111EB);
        z ^ (z >> 31)
    }
    pub fn below(&mut self, n: usize) -> usize { (self.next() % n as u64) as usize }
    pub fn shuffle<X>(&mut self, v: &mut [X]) { for i in (1..v.len()).rev() { v.swap(i, self.below(i + 1)); } }
}

fn touching(p: &Info, q: &Info) -> Option<usize> {
    let (s, t) = (p.size, q.size);
    let (over_x, over_y) = (p.x < q.x + t && q.x < p.x + s, p.y < q.y + t && q.y < p.y + s);
    if over_y && q.x == p.x + s { Some(0) } else if over_x && q.y == p.y + s { Some(1) } else if over_y && q.x + t == p.x { Some(2) } else if over_x && q.y + t == p.y { Some(3) } else { None }
}

fn blank(k: K, x: i32, y: i32, size: i32, cell: u8) -> Info {
    Info { k, x, y, size, rot: 0, v: 0, mask: 0, slot: 0, near: [NO; 4], nb: vec![], aligned: NO, to: NO, to_side: 4, incoming: [false; 4], dock: Dock::Move, cell, refuse: 0, maybe: vec![], order: true, there: false }
}

/// Of plastanium conveyor r at cell c: may the tile ahead be one that takes its stacks?
fn leads_on(g: &Geo, dom: &[Set], c: usize, r: usize) -> bool {
    matches!(g.side[c][r], At::Cell(m) if dom[m as usize] & g.kinds[m as usize].plast & !g.kinds[m as usize].plast_rot[(r + 2) % 4] != 0)
}
/// The types of cell c that take an item from side s.
pub fn takers(g: &Geo, dom: &[Set], c: usize, s: usize, belt: bool) -> Set {
    let k = &g.kinds[c];
    let mut x = dom[c] & k.takes[s][belt as usize];
    if x & k.plast != 0 { for r in 0..4 { if x & k.plast_rot[r] != 0 && !leads_on(g, dom, c, r) { x &= !k.plast_rot[r]; } } }
    x
}

impl World {
    pub fn new(r: &Recipe, g: &Geo, s: &Setup) -> World {
        let nm = g.machines.len();
        let nd = g.dists.len();
        let mut info: Vec<Info> = Vec::with_capacity(48);
        let mut at_cell = [NO; 64];
        let known = |c: usize| group(&g.kinds[c], s.dom[c]);
        for &i in s.order {
            let i = i as usize;
            if i < nm { let mut p = blank(K::Machine, g.machines[i].0, g.machines[i].1, r.size, i as u8); p.v = 0; info.push(p); continue; }
            if i < nm + nd { let q = g.dists[i - nm]; info.push(blank(K::Hub, q.0, q.1, 2, 100 + (i - nm) as u8)); continue; }
            let c = i - nm - nd;
            let (x, y) = g.cells[c];
            let mut p = blank(K::Open, x, y, 1, c as u8);
            let ty = match group(&g.kinds[c], s.dom[c]) { Some(t) => t, None => {
                if s.dom[c] & g.kinds[c].empty == 0 { p.there = true; }
                for side in 0..4 { for b in 0..2 { if takers(g, s.dom, c, side, b == 1) == 0 { p.refuse |= 1 << (2 * side + b); } } }
                at_cell[c] = info.len() as u8;
                info.push(p);
                continue;
            } };
            if ty.belt() || ty.instant() || matches!(ty, T::Unloader(_)) { p.mask = one(s.dom[c]).fold(0, |a, b| a | code(g.kinds[c].t[b.trailing_zeros() as usize])); }
            match ty {
                T::Empty => continue,
                T::Node => { p.k = K::Node; p.order = false; }
                T::Belt(v, d) => { p.k = K::Belt; (p.v, p.rot) = (v, d); }
                T::Plast(d) => { p.k = K::Tray; p.rot = d; }
                T::Junction => p.k = K::Junction,
                T::Router => p.k = K::Hub,
                T::Gate(_) | T::Sorter(..) => { p.k = K::Gate; p.order = false; }
                T::Unloader(_) => p.k = K::Unloader,
                T::Span(k, to) => { p.k = if k { K::Phase } else { K::Bridge }; p.to = to; }
            }
            at_cell[c] = info.len() as u8;
            info.push(p);
        }
        // Links of cells to cells, and where an end may still get one.
        for i in 0..info.len() {
            if !matches!(info[i].k, K::Bridge | K::Phase) { continue; }
            let c = info[i].cell as usize;
            if info[i].to != NO {
                let to = info[i].to as usize;
                let d = dir(g.cells[c], g.cells[to]);
                info[i].to_side = d;
                info[i].to = at_cell[to];
                let j = at_cell[to] as usize;
                info[j].incoming[(d as usize + 2) % 4] = true;
            } else {
                let phase = info[i].k == K::Phase;
                for m in 0..g.cells.len() {
                    if m != c && s.dom[m].count_ones() > 1 && s.dom[m] & g.kinds[m].to[c] != 0 && s.dom[m] & g.kinds[m].to[c] & links(&g.kinds[m], phase, c) != 0 {
                        info[i].maybe.push((m as u8, dir(g.cells[c], g.cells[m])));
                    }
                }
            }
        }
        // What stands outside, in the order of Blocks.site.
        let step = |(x, y): (i32, i32), d: u8, n: i32| (x + D4[d as usize].0 * n, y + D4[d as usize].1 * n);
        let find = |info: &Vec<Info>, (x, y): (i32, i32)| info.iter().position(|p| p.x <= x && x < p.x + p.size && p.y <= y && y < p.y + p.size).unwrap();
        let mut leads: Vec<(u8, u8, (i32, i32), u8)> = vec![];
        for (i, &o) in s.ports.iter().enumerate() {
            let (_, side, p) = g.outer[o as usize];
            let back = (side + 2) % 4;
            let t = find(&info, p);
            let (k, v, rot, to) = (info[t].k, info[t].v, info[t].rot, info[t].to);
            let (entry, at) = if k == K::Belt && rot == back { (t, step(p, side, 1)) }
            else if k == K::Phase && (to == NO || s.beam) || k == K::Bridge && to == NO {
                let q = step(p, side, 2);
                let mut b = blank(k, q.0, q.1, 1, NO);
                (b.to, b.to_side) = (t as u8, back);
                info[t].incoming[side as usize] = true;
                info.push(b);
                (info.len() - 1, step(p, side, 3))
            } else {
                let q = step(p, side, 1);
                let mut b = blank(K::Belt, q.0, q.1, 1, NO);
                (b.v, b.rot) = (if k == K::Belt { v } else { 1 }, back);
                b.mask = 1 << b.v;
                info.push(b);
                (info.len() - 1, step(p, side, 2))
            };
            leads.push((r.inputs[i], entry as u8, at, back));
        }
        let mut voids = vec![];
        for (o, &(c, side, p)) in g.outer.iter().enumerate() {
            if s.ports.contains(&(o as u8)) || s.no >> o & 1 == 1 { continue; }
            let faces = if c >= 100 { None } else {
                match known(c as usize) {
                    Some(T::Belt(_, d)) => if d == side { Some(()) } else { continue },
                    // nothing leaves an open tile; it only counts as a way out for an unloader that it may be
                    None => { let q = step(p, side, 1); let mut b = blank(K::OpenOut, q.0, q.1, 1, o as u8); b.order = false; info.push(b); continue; }
                    Some(T::Empty | T::Node) => continue,
                    _ => None,
                }
            };
            let q = step(p, side, 1);
            if s.yes >> o & 1 == 0 { let mut b = blank(K::OpenOut, q.0, q.1, 1, o as u8); b.order = false; info.push(b); }
            else if faces.is_some() { voids.push((q, side)); }
            else { let mut b = blank(K::Belt, q.0, q.1, 1, NO); b.rot = side; info.push(b); voids.push((step(p, side, 2), side)); }
        }
        let mut feeds = vec![];
        for &(item, entry, at, rot) in &leads {
            let mut b = blank(K::Belt, at.0, at.1, 1, NO);
            b.rot = rot;
            feeds.push(Feed { entry, back: info.len() as u8, item, come: Come::Flood, level: 0, owed: 0, fed: 0, came: 0 });
            info.push(b);
        }
        for (q, d) in voids { let mut b = blank(K::Void, q.0, q.1, 1, NO); b.rot = d; info.push(b); }
        let n = info.len();
        for i in 0..n { for j in 0..n { if i != j { if let Some(d) = touching(&info[i], &info[j]) { info[i].nb.push(j as u8); if info[i].size == 1 { info[i].near[d] = j as u8; } } } } }
        let mut rng = Rng(s.seed);
        if s.seed > 0 { for p in &mut info { rng.shuffle(&mut p.nb); } }
        if info.iter().any(|p| p.k == K::Tray) { docks(&mut info); }
        let mut w = World {
            now: 0, float: s.float, n: r.n(), cap: r.cap, time: r.time, need: r.need, product: r.product, amount: r.amount,
            belts: vec![], ovens: vec![], hubs: vec![], lanes: vec![], spans: vec![], flips: vec![], lifters: vec![], trays: vec![],
            sold: [0; MAXI], feeds, order: (0..n as u8).filter(|&i| info[i as usize].order).collect(), cursor: 0, warm: !r.power, event: Mem::new(None), awake: s.awake, info,
        };
        for i in 0..n {
            let p = &w.info[i];
            let (slot, mut aligned, mut lift) = (match p.k {
                K::Belt => { w.belts.push(Belt { ids: [0; 3], ys: [0.0; 3], len: 0, mid: 0, minitem: 1.0, nap: 0, sleeping: false }); w.belts.len() }
                K::Machine => { w.ovens.push(Oven { items: [0; MAXI], progress: 0.0, cdump: 0, crafts: 0 }); w.ovens.len() }
                K::Hub => { w.hubs.push(Hub { item: NO, from: NO, age: 0, cycles: [0; MAXI] }); w.hubs.len() }
                K::Junction => { w.lanes.push(Default::default()); w.lanes.len() }
                K::Bridge | K::Phase => { w.spans.push(Span { items: [0; MAXI], take: 0, buf: [(0, 0); 14], n: 0, counter: 0, had: false, cdump: 0 }); w.spans.len() }
                K::Gate => { w.flips.push(0); w.flips.len() }
                K::Unloader => {
                    let used = |rng: &mut Rng| if s.seed == 0 { 0 } else { match rng.below(10) { 0..=4 => rng.below(4) as u32, 5..=7 => rng.below(1000) as u32, _ => i32::MAX as u32 - 1 - rng.below(60) as u32 } };
                    let q = p.nb.iter().map(|&who| Partner { who, used: used(&mut rng), load: 0.0, gives: false, takes: false }).collect();
                    w.lifters.push(Lifter { timer: 0, last: r.first, p: q });
                    w.lifters.len()
                }
                K::Tray => { w.trays.push(Tray { items: [0; MAXI], last: NO, full: false, cooldown: 0.0, cdump: 0 }); w.trays.len() }
                K::Open | K::OpenOut | K::Node | K::Void => 1,
            } - 1, NO, 0u8);
            if p.k == K::Belt { let f = p.near[p.rot as usize]; if f != NO && w.info[f as usize].k == K::Belt && w.info[f as usize].rot == p.rot { aligned = f; } }
            if p.k == K::Open {
                let k = &g.kinds[p.cell as usize];
                for i in 0..w.n { if s.dom[p.cell as usize] & k.lifts[i] != 0 { lift |= 1 << i; } }
            }
            w.info[i].v |= if p.k == K::Open { lift } else { 0 };
            (w.info[i].slot, w.info[i].aligned) = (slot, aligned);
        }
        w
    }

    fn side(&self, me: u8, src: u8) -> usize { self.info[me as usize].near.iter().position(|&n| n == src).unwrap_or(4) }
    fn touch(&self, e: Event) { if self.event.get().is_none() { self.event.set(Some(e)); } }

    fn accepts(&self, me: u8, src: u8, item: u8) -> bool {
        let p = &self.info[me as usize];
        match p.k {
            K::Open => {
                let from = &self.info[src as usize];
                if matches!(from.k, K::Bridge | K::Phase) && from.to == me { self.touch(Event::Ask { cell: p.cell, side: 4, belt: false }); return false; }
                let (s, b) = (self.side(me, src), from.k == K::Belt);
                if p.refuse >> (2 * s + b as usize) & 1 == 0 { self.touch(Event::Ask { cell: p.cell, side: s as u8, belt: b }); }
                false
            }
            K::OpenOut => { self.touch(Event::Outlet(p.cell)); false }
            K::Belt => {
                let b = &self.belts[p.slot];
                if b.len >= 3 { return false; }
                let into = (self.side(me, src) + 2) % 4;
                let turn = into.abs_diff(p.rot as usize);
                let from = &self.info[src as usize];
                if !(turn == 0 && b.minitem >= 0.4 || turn % 2 == 1 && b.minitem > 0.7) || from.rotates() && p.near[p.rot as usize] == src { return false; }
                if p.mask & 4 == 0 || from.k == K::Belt || turn == 0 { return true; }
                // an armored conveyor refuses
                if p.mask != 4 { self.touch(Event::Divide { cell: p.cell, codes: 4 }); }
                false
            }
            K::Machine => self.need[item as usize] > 0 && self.ovens[p.slot].items[item as usize] < self.cap,
            K::Hub => self.hubs[p.slot].item == NO,
            K::Junction => {
                let d = (self.side(me, src) + 2) % 4;
                if self.lanes[p.slot][d].n >= 6 || p.near[d] == NO { return false; }
                let q = &self.info[p.near[d] as usize];
                match q.k {
                    K::Open => { if !q.there { self.touch(Event::Exist { cell: q.cell }); } true }
                    K::OpenOut => { self.touch(Event::Outlet(q.cell)); false }
                    _ => true,
                }
            }
            K::Bridge | K::Phase => {
                let s = &self.spans[p.slot];
                if s.items.iter().sum::<u32>() >= 10 { return false; }
                let from = &self.info[src as usize];
                if from.k == p.k && from.to == me { return true; }
                p.to != NO && self.side(me, src) != p.to_side as usize
            }
            K::Gate => self.target(me, src, item).is_some_and(|(to, _)| self.accepts(to, me, item)),
            K::Tray => {
                let t = &self.trays[p.slot];
                let all = t.items.iter().sum::<u32>();
                !(t.cooldown > 1.0 || p.dock != Dock::Load || all > 0 && t.items[item as usize] == 0 || all >= 10 || p.near[p.rot as usize] == src)
            }
            K::Void => true,
            K::Unloader | K::Node => false,
        }
    }

    fn target(&self, me: u8, src: u8, item: u8) -> Option<(u8, u8)> {
        let p = &self.info[me as usize];
        let side = self.side(me, src);
        let front = p.near[(side + 2) % 4];
        let chained = self.info[src as usize].instant();
        let blocked = |b: u8| {
            if b == NO { return true; }
            if !chained { return false; }
            let q = &self.info[b as usize];
            // an open tile may be a gate: `accepts` will ask, and then it is known
            q.instant()
        };
        let ok = |b: u8| !blocked(b) && self.accepts(b, me, item);
        let (ahead, over, under) = (p.mask & straight(item), p.mask & OVER != 0, p.mask & UNDER != 0);
        let across = p.mask & !(3 | straight(item));
        // what each kind would do; the bit is that of the side of entry for all of them
        let front_ok = (ahead != 0 || over || under) && ok(front);
        let (left, right) = (p.near[(side + 3) % 4], p.near[(side + 1) % 4]);
        let sides = (across != 0 || under || over && !front_ok).then(|| (ok(left), ok(right)));
        let bit = 1u8 << side;
        let split = |first: u8, a: bool, second: u8, b: bool| match (a, b) {
            (true, false) => Some((first, 0)),
            (false, true) => Some((second, 0)),
            (false, false) => None,
            _ => Some((if self.flips[p.slot] & bit == 0 { first } else { second }, bit)),
        };
        let straight_on = if front_ok { Some((front, 0)) } else { None };
        // gates try the sides in the other order than sorters
        let gate = sides.and_then(|(l, r)| split(left, l, right, r));
        let sort = sides.and_then(|(l, r)| split(right, r, left, l));
        let (mut goes, mut codes) = (None, 0);
        for (c, to) in [(ahead, straight_on), (across, sort), (if over { OVER } else { 0 }, straight_on.or(gate)), (if under { UNDER } else { 0 }, gate.or(straight_on))] {
            if c == 0 { continue; }
            match goes { None => { goes = Some(to); codes = c; } Some(g) => if g == to { codes |= c; } }
        }
        if codes != p.mask { self.touch(Event::Divide { cell: p.cell, codes }); }
        goes.unwrap()
    }

    fn hand(&mut self, me: u8, src: u8, item: u8) {
        let (k, slot, rot) = { let p = &self.info[me as usize]; (p.k, p.slot, p.rot) };
        match k {
            K::Belt => {
                let behind = (self.side(me, src) + 2) % 4 == rot as usize;
                let b = &mut self.belts[slot];
                b.nap = 0;
                if std::mem::replace(&mut b.sleeping, false) { self.order.push(me); }
                let b = &mut self.belts[slot];
                if b.len >= 3 { return; }
                let at = if behind { 0 } else { b.mid };
                let mut i = (at + 1).max(b.len);
                while i > at { b.ids[i] = b.ids[i - 1]; b.ys[i] = b.ys[i - 1]; i -= 1; }
                b.len += 1;
                b.ids[at] = item;
                b.ys[at] = if behind { 0.0 } else { 0.5 };
            }
            K::Machine => self.ovens[slot].items[item as usize] += 1,
            K::Hub => { let h = &mut self.hubs[slot]; (h.item, h.from, h.age) = (item, src, 0); }
            K::Junction => { let d = (self.side(me, src) + 2) % 4; let now = self.now; let l = &mut self.lanes[slot][d]; l.q[l.n] = (item, now); l.n += 1; }
            K::Bridge | K::Phase => self.spans[slot].items[item as usize] += 1,
            K::Gate => if let Some((to, bit)) = self.target(me, src, item) { self.flips[slot] ^= bit; self.hand(to, me, item); },
            K::Tray => { let t = &mut self.trays[slot]; t.full = true; t.items[item as usize] += 1; t.last = item; }
            K::Void => self.sold[item as usize] += 1,
            // only after an event: the run is over anyway
            K::Unloader | K::Node | K::Open | K::OpenOut => {}
        }
    }
    fn give(&mut self, to: u8, src: u8, item: u8) -> bool {
        let ok = self.accepts(to, src, item);
        if ok { self.hand(to, src, item); }
        ok
    }
    fn dump(&mut self, me: u8, cdump: usize, items: &[u32; MAXI], only: u8, shut: [bool; 4]) -> (usize, u8) {
        let n = self.info[me as usize].nb.len();
        let mut next = cdump;
        for i in 0..n {
            let to = self.info[me as usize].nb[(i + cdump) % n];
            next = (next + 1) % n;
            if shut != [false; 4] && shut[self.side(me, to)] { continue; }
            for item in 0..self.n as u8 { if (only == NO || only == item) && items[item as usize] > 0 && self.give(to, me, item) { return (next, item); } }
        }
        (next, NO)
    }

    /// comes: per feed, whether an item comes this tick.
    pub fn tick_with(&mut self, comes: &dyn Fn(usize, &Feed) -> bool) {
        self.now += 1;
        for i in 0..self.feeds.len() {
            let f = &self.feeds[i];
            let (entry, back, item) = (f.entry, f.back, f.item);
            let came = comes(i, f);
            if let Come::Late(n, d) | Come::Even(n, d) | Come::Rough(n, d, _) | Come::Lumps(n, d, _) = f.come { let f = &mut self.feeds[i]; f.owed += n; if came { f.owed = f.owed.saturating_sub(d); } }
            if came { self.feeds[i].level += 1; self.feeds[i].came += 1; }
            if self.now == LUMPS_END && matches!(self.feeds[i].come, Come::Lumps(..)) { self.feeds[i].owed = 0; }
            while self.feeds[i].level > 0 && self.give(entry, back, item) { self.feeds[i].level -= 1; self.feeds[i].fed += 1; }
            self.feeds[i].level = self.feeds[i].level.min(5);
        }
        self.cursor = 0;
        while (self.cursor as usize) < self.order.len() {
            let me = self.order[self.cursor as usize];
            let slot = self.info[me as usize].slot;
            match self.info[me as usize].k {
                K::Belt => self.belt(me, slot),
                K::Machine => self.oven(me, slot),
                K::Hub => self.hub(me, slot),
                K::Junction => self.cross(me, slot),
                K::Bridge => self.bridge(me, slot),
                K::Phase => self.phase(me, slot),
                K::Unloader => self.lifter(me, slot),
                K::Tray => self.tray(me, slot),
                K::Open => self.open(me),
                _ => {}
            }
            self.cursor += 1;
        }
        // Full: five items wait after the tick, and nothing is owed (AnySupply).
        for f in &mut self.feeds { if f.level == 5 && matches!(f.come, Come::Late(..) | Come::Rough(..) | Come::Lumps(..)) { f.owed = 0; } }
        self.warm = true;
    }
    pub fn tick(&mut self) {
        // the count of ticks before this one, within the period
        let (now, t) = (self.now % PERIOD, self.now);
        self.tick_with(&|_, f| match f.come {
            Come::Flood => true,
            Come::Late(n, d) | Come::Even(n, d) => f.owed + n >= d,
            Come::Lumps(n, d, seed) => {
                if t >= LUMPS_END { return f.owed + n >= d; }
                let due = ((t as u64 + 1) * n as u64 / d as u64) as u32;
                // a stretch as long as the lump lasts: half of them begin with one
                let most = [3, 6, 12, 12, 20, 40][seed as usize % 6];
                let span = (most as u64 * d as u64 / n as u64).clamp(20, 2000) as u32;
                let ahead = Rng((seed as u64) << 32 | (t / span) as u64).below(2) as u32 * most;
                f.came < due + ahead
            }
            Come::Rough(n, d, seed) => f.owed + n >= d || {
                // stretches of 8 to 120 ticks, each with its own density
                let span = [8, 20, 48, 120][seed as usize % 4];
                let chance = [0, 0, 1, 3, 8, 16][Rng((seed as u64) << 32 | (now / span) as u64).below(6)];
                (Rng((seed as u64) << 32 | 1 << 31 | now as u64).below(16)) < chance
            },
        });
    }

    fn belt(&mut self, me: u8, s: usize) {
        let p = &self.info[me as usize];
        let ahead = if p.aligned == NO { 1.0 } else { self.belts[self.info[p.aligned as usize].slot].minitem };
        let (next, aligned) = (p.near[p.rot as usize], p.aligned);
        let moved = if p.v == 0 { 0.035f32 } else { 0.0801 };
        let b = &mut self.belts[s];
        b.minitem = 1.0;
        b.mid = 0;
        if b.len == 0 {
            b.nap += !self.awake as u32;
            if b.nap >= 60 { b.sleeping = true; self.remove(); }
            return;
        }
        let limit = if aligned == NO { 1.0 } else { 1.0 - (0.4f32 - ahead).max(0.0) };
        for i in (0..b.len).rev() {
            let b = &mut self.belts[s];
            let room = (if i == b.len - 1 { 100.0 } else { b.ys[i + 1] }) - 0.4f32;
            b.ys[i] += (room - b.ys[i]).min(moved).max(0.0);
            if b.ys[i] > limit { b.ys[i] = limit; }
            if b.ys[i] > 0.5 && i > 0 { b.mid = i - 1; }
            let (y, item) = (b.ys[i], b.ids[i]);
            if y >= 1.0 && next != NO && self.give(next, me, item) { let b = &mut self.belts[s]; b.len = b.len.min(i); }
            else { let b = &mut self.belts[s]; if y < b.minitem { b.minitem = y; } }
        }
        self.belts[s].nap = 0;
    }
    /// The entry at the cursor leaves the list; the last takes its place. Open tiles count as not in the list.
    fn remove(&mut self) {
        let c = self.cursor as usize;
        let mut l = self.order.len() - 1;
        while self.info[self.order[l] as usize].k == K::Open { l -= 1; }
        self.order[c] = self.order[l];
        self.order.remove(l);
        self.cursor -= 1;
    }

    fn oven(&mut self, me: u8, s: usize) {
        let o = &mut self.ovens[s];
        let p = self.product as usize;
        if self.warm && (0..self.n).all(|i| o.items[i] >= self.need[i]) && o.items[p] + self.amount <= self.cap { o.progress += if self.float { 1.0 / self.time as f32 } else { 1.0 }; }
        let whole = if self.float { 1.0 } else { self.time as f32 };
        if o.progress >= whole {
            for i in 0..self.n { o.items[i] -= self.need[i]; }
            o.crafts += 1;
            let mut one = [0; MAXI];
            one[p] = 1;
            for _ in 0..self.amount {
                let (next, gone) = self.dump(me, self.ovens[s].cdump, &one, self.product, [false; 4]);
                self.ovens[s].cdump = next;
                if gone == NO { self.ovens[s].items[p] += 1; }
            }
            self.ovens[s].progress %= whole;
        }
        if self.now % 5 == 0 {
            for _ in 0..self.amount {
                if self.ovens[s].items[p] == 0 { break; }
                let items = self.ovens[s].items;
                let (next, gone) = self.dump(me, self.ovens[s].cdump, &items, self.product, [false; 4]);
                self.ovens[s].cdump = next;
                if gone == NO { break; }
                self.ovens[s].items[p] -= 1;
            }
        }
    }

    fn hub(&mut self, me: u8, s: usize) {
        let h = &mut self.hubs[s];
        if h.item == NO { return; }
        h.age = (h.age + 1).min(8);
        let (item, from, age, start) = (h.item, h.from, h.age, h.cycles[h.item as usize] as usize);
        let n = self.info[me as usize].nb.len();
        let gate = if from != NO && self.info[from as usize].k == K::Gate { self.info[from as usize].mask } else { 0 };
        for i in 0..n {
            let to = self.info[me as usize].nb[(i + start) % n];
            if to == from && gate == OVER || !self.accepts(to, me, item) { continue; }
            if to == from && gate & OVER != 0 { self.touch(Event::Divide { cell: self.info[from as usize].cell, codes: OVER }); }
            let q = &self.info[to as usize];
            if age >= 8 || !(q.k == K::Hub || q.instant()) {
                self.hubs[s].cycles[item as usize] = ((start + i + 1) % n) as u8;
                self.hand(to, me, item);
                self.hubs[s].item = NO;
            }
            return;
        }
    }

    fn cross(&mut self, me: u8, s: usize) {
        for d in 0..4 {
            let l = &self.lanes[s][d];
            if l.n == 0 { continue; }
            let (item, since) = l.q[0];
            let to = self.info[me as usize].near[d];
            if self.now >= since + 26 && to != NO && self.give(to, me, item) { let l = &mut self.lanes[s][d]; l.q.copy_within(1.., 0); l.n -= 1; }
        }
    }

    fn hand_out(&mut self, me: u8, s: usize) {
        let items = self.spans[s].items;
        if items.iter().sum::<u32>() == 0 || self.info[me as usize].nb.is_empty() { return; }
        let p = &self.info[me as usize];
        if let Some(&(m, _)) = p.maybe.iter().find(|x| !p.incoming[x.1 as usize]) { self.touch(Event::Link { from: m, to: p.cell, phase: p.k == K::Phase }); return; }
        let shut = p.incoming;
        let (next, item) = self.dump(me, self.spans[s].cdump, &items, NO, shut);
        self.spans[s].cdump = next;
        if item != NO { self.spans[s].items[item as usize] -= 1; }
    }
    fn take(&mut self, s: usize) -> Option<u8> {
        let b = &mut self.spans[s];
        for i in 0..self.n { let k = (i + b.take) % self.n; if b.items[k] > 0 { b.items[k] -= 1; b.take = (k + 1) % self.n; return Some(k as u8); } }
        None
    }
    fn bridge(&mut self, me: u8, s: usize) {
        let to = self.info[me as usize].to;
        if to == NO { return self.hand_out(me, s); }
        if self.spans[s].n < 14 { if let Some(item) = self.take(s) { let now = self.now; let b = &mut self.spans[s]; b.buf[b.n] = (item, now); b.n += 1; } }
        let b = &self.spans[s];
        if self.now % 4 == 0 && b.n > 0 && self.now >= b.buf[0].1 + 74 && self.give(to, me, b.buf[0].0) { let b = &mut self.spans[s]; b.buf.copy_within(1.., 0); b.n -= 1; }
    }
    fn phase(&mut self, me: u8, s: usize) {
        let to = self.info[me as usize].to;
        let runs = self.now > 1 && self.spans[s].had;
        self.spans[s].had = to != NO;
        if to == NO { return self.hand_out(me, s); }
        self.spans[s].counter += runs as u32;
        if self.spans[s].counter >= 2 {
            self.spans[s].counter -= 2;
            if let Some(item) = self.take(s) { if !self.give(to, me, item) { self.spans[s].items[item as usize] += 1; } }
        }
    }

    pub fn load(&self, b: u8, item: u8) -> f32 {
        let p = &self.info[b as usize];
        let i = item as usize;
        match p.k {
            K::Belt => { let b = &self.belts[p.slot]; b.ids[..b.len].iter().filter(|&&x| x == item).count() as f32 / 3.0 }
            K::Machine => self.ovens[p.slot].items[i] as f32 / self.cap as f32,
            K::Hub => (self.hubs[p.slot].item == item) as u32 as f32,
            K::Bridge | K::Phase => self.spans[p.slot].items[i] as f32 / 10.0,
            K::Tray => self.trays[p.slot].items[i] as f32 / 10.0,
            _ => 0.0,
        }
    }
    fn gives(&self, b: u8, item: u8) -> bool {
        let p = &self.info[b as usize];
        match p.k {
            K::Machine => self.ovens[p.slot].items[item as usize] > 0,
            K::Tray => p.dock != Dock::Load && self.trays[p.slot].items[item as usize] > 0,
            _ => false,
        }
    }
    /// An open tile that may be an unloader: would it do anything?
    fn open(&mut self, me: u8) {
        if self.info[me as usize].v == 0 || self.now < 6 { return; }
        let mut act = 0;
        let nb = &self.info[me as usize].nb;
        for item in 0..self.n as u8 {
            if self.info[me as usize].v >> item & 1 == 0 { continue; }
            let givers = nb.iter().filter(|&&b| self.gives(b, item)).count();
            if givers == 0 { continue; }
            if nb.iter().any(|&b| (givers > 1 || !self.gives(b, item)) && {
                let p = &self.info[b as usize];
                match p.k { K::Open | K::OpenOut => true, _ => { let e = self.event.get(); let a = self.accepts(b, me, item); let hit = a || self.event.get() != e; self.event.set(e); hit } }
            }) { act |= 1 << item; }
        }
        if act != 0 { self.touch(Event::Act { cell: self.info[me as usize].cell, items: act }); }
    }
    fn lifter(&mut self, me: u8, s: usize) {
        if self.lifters[s].p.len() < 2 { return; }
        let (unit, whole) = if self.float { (1 << 21, ((60f32 / 11f32) * 2097152f32) as u32) } else { (11, 60) };
        self.lifters[s].timer += unit;
        if self.lifters[s].timer < whole { return; }
        let possible = |w: &mut World, item: u8| {
            if !w.lifters[s].p.iter().any(|p| w.gives(p.who, item)) { return false; }
            let (mut giver, mut taker, mut distinct) = (false, false, false);
            for k in 0..w.lifters[s].p.len() {
                let who = w.lifters[s].p[k].who;
                let (takes, gives) = (w.accepts(who, me, item), w.gives(who, item));
                distinct |= giver && takes || taker && gives;
                giver |= gives;
                taker |= takes;
                (w.lifters[s].p[k].takes, w.lifters[s].p[k].gives) = (takes, gives);
            }
            distinct
        };
        let mask = self.info[me as usize].mask;
        let mut item = None;
        let mut done = 0u32;
        if mask & 1 << 6 != 0 { let (last, n) = (self.lifters[s].last, self.n as u8); item = (1..=n).map(|i| (last + i) % n).find(|&i| possible(self, i)); done = 1 << 6; }
        if mask != done {
            // those with a setting
            let mut codes = done;
            for i in 0..self.n as u8 {
                if mask >> i & 1 == 0 { continue; }
                let own = possible(self, i).then_some(i);
                if codes == 0 { item = own; }
                if own == item { codes |= 1 << i; }
            }
            if codes != mask { let cell = self.info[me as usize].cell; self.touch(Event::Divide { cell, codes }); return; }
            // `possible` leaves what it found out about the last item
            if let Some(i) = item { possible(self, i); }
        }
        let mut moved = false;
        if let Some(item) = item {
            self.lifters[s].last = item;
            let mut ps = std::mem::take(&mut self.lifters[s].p);
            for p in &mut ps { p.load = self.load(p.who, item); p.used = (p.used + 1) % i32::MAX as u32; }
            ps.sort_by(|a, b| (a.gives && !a.takes).cmp(&(b.gives && !b.takes)).then((a.gives || !a.takes).cmp(&(b.gives || !b.takes))).then(a.load.partial_cmp(&b.load).unwrap()).then(b.used.cmp(&a.used)));
            if let (Some(to), Some(from)) = (ps.iter().position(|p| p.takes), ps.iter().rposition(|p| p.gives)) {
                if ps[from].load != ps[to].load || !ps[from].takes {
                    (ps[to].used, ps[from].used) = (0, 0);
                    let (to, from) = (ps[to].who, ps[from].who);
                    self.hand(to, me, item);
                    let slot = self.info[from as usize].slot;
                    if self.info[from as usize].k == K::Machine { self.ovens[slot].items[item as usize] -= 1; }
                    else { let t = &mut self.trays[slot]; t.items[item as usize] -= 1; t.full = t.items.iter().sum::<u32>() > 0; }
                    moved = true;
                }
            }
            self.lifters[s].p = ps;
        }
        let l = &mut self.lifters[s];
        if moved { l.timer -= whole; } else { l.timer = l.timer.min(whole); }
    }

    fn tray(&mut self, me: u8, s: usize) {
        let dock = self.info[me as usize].dock;
        let t = &mut self.trays[s];
        if t.cooldown > 0.0 { t.cooldown = (t.cooldown - 4f32 / 60f32).max(0.0).min(2.0); }
        if !t.full || t.cooldown > 0.0 { return; }
        if t.last == NO || t.items[t.last as usize] == 0 { t.last = (0..self.n as u8).find(|&i| t.items[i as usize] > 0).unwrap_or(NO); }
        if dock == Dock::Unload {
            loop {
                let (items, last) = (self.trays[s].items, self.trays[s].last);
                let (next, item) = self.dump(me, self.trays[s].cdump, &items, last, [false; 4]);
                let t = &mut self.trays[s];
                t.cdump = next;
                if item == NO { return; }
                t.items[item as usize] -= 1;
                if t.items[item as usize] == 0 { t.full = false; t.last = NO; return; }
            }
        }
        if dock != Dock::Load || t.items.iter().sum::<u32>() >= 10 {
            let next = self.info[me as usize].near[self.info[me as usize].rot as usize];
            if next == NO || self.info[next as usize].k != K::Tray { return; }
            let to = self.info[next as usize].slot;
            if !self.trays[to].full {
                let (items, last) = (self.trays[s].items, self.trays[s].last);
                for i in 0..MAXI { self.trays[to].items[i] += items[i]; }
                (self.trays[to].last, self.trays[to].full, self.trays[to].cooldown) = (last, true, 1.0);
                let t = &mut self.trays[s];
                (t.full, t.items, t.cooldown) = (false, [0; MAXI], 2.0);
            }
        }
    }

    pub fn crafts(&self) -> u64 { self.ovens.iter().map(|o| o.crafts).sum() }
    pub fn blocks(&self) -> usize { self.info.len() }
    /// Machine-ticks of work done.
    pub fn work(&self, time: u32) -> f64 { self.ovens.iter().map(|o| o.crafts as f64 * time as f64 + o.progress as f64 * if self.float { time as f64 } else { 1.0 }).sum() }
    pub fn each(&self) -> Vec<u64> { self.ovens.iter().map(|o| o.crafts).collect() }

    /// Equal keys at ticks that differ by a multiple of 20 have equal futures.
    pub fn key(&self, out: &mut Vec<u32>) {
        out.clear();
        let age = |t: u32, cap: u32| (self.now - t).min(cap);
        for b in &self.belts {
            out.push(b.len as u32 | (b.mid as u32) << 8 | b.nap << 16);
            out.push(b.minitem.to_bits());
            for i in 0..b.len { out.extend([b.ids[i] as u32, b.ys[i].to_bits()]); }
        }
        for o in &self.ovens { out.extend(&o.items[..self.n]); out.extend([o.progress.to_bits(), o.cdump as u32]); }
        for h in &self.hubs { if h.item == NO { out.push(999); } else { out.push(h.item as u32 | (h.from as u32) << 8 | h.age << 16); } out.extend(h.cycles[..self.n].iter().map(|&c| c as u32)); }
        for l in self.lanes.iter().flatten() { out.push(l.n as u32); for &(i, t) in &l.q[..l.n] { out.push(i as u32 | age(t, 26) << 8); } }
        for s in &self.spans { out.extend(&s.items[..self.n]); out.push(s.take as u32 | s.counter << 8 | (s.had as u32) << 16 | (s.cdump as u32) << 20); out.push(s.n as u32); for &(i, t) in &s.buf[..s.n] { out.push(i as u32 | age(t, 74) << 8); } }
        for f in &self.flips { out.push(*f as u32); }
        for l in &self.lifters { out.extend([l.timer, l.last as u32]); for p in &l.p { out.extend([p.who as u32, l.p.iter().filter(|q| q.used < p.used).count() as u32]); } }
        for t in &self.trays { out.extend(&t.items[..self.n]); out.extend([t.last as u32, t.full as u32, t.cooldown.to_bits(), t.cdump as u32]); }
        out.push(self.order.len() as u32);
        out.extend(self.order.iter().map(|&i| i as u32));
        for f in &self.feeds { out.extend([f.level, f.owed]); }
    }
}

pub fn one(s: Set) -> impl Iterator<Item = Set> { let mut s = s; std::iter::from_fn(move || { if s == 0 { None } else { let b = s & s.wrapping_neg(); s ^= b; Some(b) } }) }

/// A type of `dom` if they can all be run as one.
pub fn group(k: &Kinds, dom: Set) -> Option<T> {
    let t = k.t[dom.trailing_zeros() as usize];
    let whole = dom & (dom - 1) == 0 || dom & !k.instant == 0 || dom & !k.unload == 0
        || matches!(t, T::Belt(1, d) if one(dom).all(|b| matches!(k.t[b.trailing_zeros() as usize], T::Belt(1 | 2, e) if e == d)));
    whole.then_some(t)
}
/// `set` divided into such groups.
pub fn groups(k: &Kinds, set: Set) -> Vec<Set> {
    let mut v = vec![];
    let mut left = set;
    for part in [set & k.instant, set & k.unload] { if part != 0 { v.push(part); left &= !part; } }
    while left != 0 {
        let b = left & left.wrapping_neg();
        let mut s = b;
        if let T::Belt(1, d) = k.t[b.trailing_zeros() as usize] { for c in one(left) { if k.t[c.trailing_zeros() as usize] == T::Belt(2, d) { s |= c; } } }
        v.push(s);
        left &= !s;
    }
    v
}

/// Types of a cell that are spans of this kind.
pub fn links(k: &Kinds, phase: bool, to: usize) -> Set {
    k.t.iter().enumerate().filter(|(_, x)| **x == T::Span(phase, to as u8)).fold(0, |a, (i, _)| a | 1 << i)
}

/// explore/sim2/src/stack.rs: what each plastanium conveyor does, by replaying the placements.
fn docks(info: &mut [Info]) {
    let n = info.len();
    struct Net { p: Vec<Info>, dock: Vec<Dock>, busy: Vec<bool>, placed: usize }
    impl Net {
        fn is(&self, i: usize) -> bool { self.p[i].k == K::Tray }
        fn at(&self, i: usize, d: usize) -> Option<usize> {
            let (x, y) = (self.p[i].x + D4[d].0, self.p[i].y + D4[d].1);
            self.p[..self.placed].iter().position(|q| (q.x..q.x + q.size).contains(&x) && (q.y..q.y + q.size).contains(&y))
        }
        fn blends(&self, i: usize, direction: usize) -> bool {
            let p = &self.p[i];
            let side = (p.rot as usize + 4 - direction) % 4;
            let Some(o) = self.at(i, side) else { return false };
            let q = &self.p[o];
            if matches!(q.k, K::Node | K::Void) { return false; }
            let rotated = q.rotates() && !(self.is(o) && self.dock[o] == Dock::Unload);
            let own = |a: &Info| { let o = (a.size - 1) / 2; (a.x + o, a.y + o) };
            let faces = |a: &Info, b: &Info| { let (x, y) = own(a); (x + D4[a.rot as usize].0, y + D4[a.rot as usize].1) == own(b) };
            let (ahead, faced) = (faces(p, q), faces(q, p));
            if self.dock[i] == Dock::Load { return ahead || !rotated || faced; }
            self.is(o) && (ahead || !rotated && (side + 2) % 4 == p.rot as usize || rotated && faced)
        }
        fn refresh(&mut self, i: usize) {
            if !self.is(i) { return; }
            let before = self.dock[i];
            self.dock[i] = Dock::Move;
            let straight = !self.blends(i, 1) && !self.blends(i, 3);
            let back = self.at(i, (self.p[i].rot as usize + 2) % 4);
            if straight && self.blends(i, 0) && (!self.blends(i, 2) || back.is_some_and(|b| self.is(b) && self.dock[b] == Dock::Unload)) { self.dock[i] = Dock::Load; }
            if straight && !self.blends(i, 0) && self.blends(i, 2) { self.dock[i] = Dock::Unload; }
            let near: Vec<usize> = self.p[i].nb.iter().map(|&j| j as usize).filter(|&j| j < self.placed).collect();
            if self.dock[i] == Dock::Load && near.iter().any(|&j| self.is(j) && self.at(j, self.p[j].rot as usize) == Some(i)) { self.dock[i] = Dock::Move; }
            if self.dock[i] != before {
                self.busy[i] = true;
                for j in near { if !(self.is(j) && self.busy[j] && self.dock[j] != Dock::Unload) { self.refresh(j); } }
                self.busy[i] = false;
            }
        }
    }
    let mut net = Net { p: info.to_vec(), dock: vec![Dock::Move; n], busy: vec![false; n], placed: 0 };
    for i in 0..n {
        net.placed = i + 1;
        net.refresh(i);
        for j in net.p[i].nb.clone() { if (j as usize) < i { net.refresh(j as usize); } }
    }
    for i in 0..n { info[i].dock = net.dock[i]; }
}
