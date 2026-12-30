//! A print, its surroundings in a test, and what it does there.
use crate::cases::{Rng, Start};
use crate::defs::{Kind::*, *};
use crate::world::*;

#[derive(Clone, Debug, PartialEq)]
pub struct Port { pub what: usize, pub liquid: bool, pub x: i32, pub y: i32, pub side: usize, pub rate: f64 }

#[derive(Clone, Debug, Default)]
pub struct Print {
    pub name: String,
    pub w: i32,
    pub h: i32,
    pub tiles: Vec<Place>,
    pub inlets: Vec<Port>,
    /// `what` is the item that leaves there.
    pub outlets: Vec<Port>,
    /// Power a second it has to give the grid. Below 0 it takes from the grid; 0 is a print of its own.
    pub power: f64,
}
pub const SIDES: [&str; 4] = ["east", "north", "west", "south"];

/// How a test supplies a print.
#[derive(Clone, Debug)]
pub struct Test {
    pub ticks: u64,
    /// Every inlet's rate is multiplied by this.
    pub supply: f64,
    /// Arrivals that never fall behind the rate but come in lumps: the seed, and how far ahead they run.
    pub uneven: Option<(u64, u32)>,
    /// Shuffles neighbors (and with `built` the update order).
    pub order: u64,
    pub built: bool,
    pub charge: f32,
    /// Outside belts before the feed.
    pub belts: i32,
}
impl Default for Test { fn default() -> Test { Test { ticks: 6000, supply: 1.0, uneven: None, order: 0, built: false, charge: 0.0, belts: 1 } } }

#[derive(Clone, Debug, Default)]
pub struct Result_ {
    /// Items a second at the outlets in the last half, what else came out, crafts a second by machine.
    pub out: f64,
    pub foreign: u64,
    pub crafts: Vec<(usize, f64)>,
    /// Ticks after the first full one in which the grid's or a machine's wish wasn't met, the first full one, the least cover.
    pub short: u64,
    pub first: i64,
    pub made: f64,
    pub needed: f64,
    pub burst: bool,
    /// Share of the grid's wish that was met in the last half, and of all users' in all ticks after the first full one.
    pub cover: f64,
    pub least: f64,
}

impl Print {
    pub fn cost(&self) -> u32 { self.tiles.iter().map(|t| def(t.def).cost).sum() }
    pub fn area(&self) -> i32 { self.w * self.h }

    pub fn site(&self, t: &Test) -> Result<(Site, Start), String> {
        let mut s = Site { places: self.tiles.clone(), charge: t.charge, ..Site::default() };
        let mut rng = Rng(t.order);
        if t.built { for i in (1..s.places.len()).rev() { let j = rng.below(i + 1); s.places.swap(i, j) } }
        let step = |x: i32, y: i32, d: usize, n: i32| (x + D4[d].0 * n, y + D4[d].1 * n);
        let node = s.places.iter().position(|p| def(p.def).kind == Node);
        let (mut outer, mut feeds, mut grid) = (vec![], vec![], vec![]);
        let base = s.places.len();
        for (k, i) in self.inlets.iter().enumerate() {
            // A lone powered block outside needs nothing from the print.
            let at = s.places.iter().position(|p| p.covers(i.x, i.y)).ok_or("no block at an inlet")?;
            let d = def(s.places[at].def);
            let back = (i.side + 2) % 4;
            let (ox, oy) = step(i.x, i.y, i.side, 1);
            if (0..self.w).contains(&ox) && (0..self.h).contains(&oy) { return Err("an inlet doesn't face out".into()) }
            if !d.carries() { return Err("an inlet at a machine".into()) }
            if d.rotates() && s.places[at].rot == i.side { return Err("an inlet fed head-on".into()) }
            let mut entry;
            let end;
            if i.liquid {
                outer.push(Place::new("conduit", ox, oy, back));
                entry = base + outer.len() - 1;
                end = step(i.x, i.y, i.side, 2);
            } else if d.kind == Phase || d.kind == Bridge {
                let mut p = Place::new(&d.name, step(i.x, i.y, i.side, 2).0, step(i.x, i.y, i.side, 2).1, back);
                p.to = Some((i.x, i.y));
                outer.push(p);
                entry = base + outer.len() - 1;
                if d.kind == Phase { grid.push(entry) }
                end = step(i.x, i.y, i.side, 3);
            } else {
                entry = NO;
                for n in 1..=t.belts {
                    let (x, y) = step(i.x, i.y, i.side, n);
                    outer.push(Place::new("titanium-conveyor", x, y, back));
                    entry = base + outer.len() - 1;
                }
                end = step(i.x, i.y, i.side, t.belts + 1);
            }
            if i.liquid { outer.push(Place::new("conveyor", end.0, end.1, back)) } else { outer.push(Place::new("conveyor", end.0, end.1, back)) }
            let plan = t.uneven.filter(|_| !i.liquid).map(|(seed, ahead)| uneven(seed.wrapping_add(k as u64 * 77), i.rate * t.supply, ahead, t.ticks));
            feeds.push(Feed { entry, back: base + outer.len() - 1, item: i.what, liquid: i.liquid, rate: i.rate * t.supply, plan });
        }
        for o in &self.outlets {
            let at = s.places.iter().position(|p| p.covers(o.x, o.y)).ok_or("no block at an outlet")?;
            let d = def(s.places[at].def);
            let (x, y) = step(o.x, o.y, o.side, 1);
            if (0..self.w).contains(&x) && (0..self.h).contains(&y) { return Err("an outlet doesn't face out".into()) }
            if !d.carries() { return Err("an outlet at a machine".into()) }
            if d.is_belt() {
                if s.places[at].rot != o.side { return Err("an outlet belt that doesn't face out".into()) }
                outer.push(Place::new("item-void", x, y, 0));
            } else {
                outer.push(Place::new("titanium-conveyor", x, y, o.side));
                let (x, y) = step(x, y, o.side, 1);
                outer.push(Place::new("item-void", x, y, 0));
            }
        }
        s.places.extend(outer);
        if self.power < 0.0 {
            s.places.push(Place::new("power-source", -60, -60, 0));
            s.grid = grid;
            s.grid.push(s.places.len() - 1);
            s.grid.push(node.ok_or("no power node")?);
        } else {
            // Outside phase conveyors have power of their own.
            if !grid.is_empty() { s.places.push(Place::new("power-source", -60, -60, 0)); grid.push(s.places.len() - 1) }
            s.grid = grid;
            if self.power > 0.0 {
                // The grid is a load that never rests, linked to the print's node.
                let n = node.ok_or("no power node")?;
                s.places.push(Place { load: (self.power / 60.0) as f32, ..Place::new("test-load", -60, -50, 0) });
                let l = s.places.len() - 1;
                s.joined.push((n, l));
            }
        }
        s.feeds = feeds;
        let mut near = neighbors(&s.places)?;
        if t.order > 0 { for v in near.iter_mut() { for i in (1..v.len()).rev() { let j = rng.below(i + 1); v.swap(i, j) } } }
        Ok((s, Start { near, ..Start::default() }))
    }

    pub fn run(&self, t: &Test) -> Result<Result_, String> {
        let (site, start) = self.site(t)?;
        let mut w = crate::cases::world(&site, &start)?;
        let load = site.places.iter().position(|p| def(p.def).kind == Load);
        let mut r = Result_ { first: -1, least: 1.0, ..Result_::default() };
        let half = t.ticks / 2;
        let want = self.outlets.first().map_or(ITEMS, |o| o.what);
        let voids: Vec<usize> = (0..site.places.len()).filter(|&i| def(site.places[i].def).kind == Void).collect();
        let mut at = (0, vec![]);
        for k in 0..t.ticks {
            if k == half { at = (voids.iter().map(|&v| w.sunk[v][want.min(15)]).sum(), w.bs.iter().map(|b| b.crafts).collect()) }
            w.tick();
            if w.burst.is_some() { r.burst = true; break }
            let mut full = true;
            if let (Some(l), true) = (load, k >= half) { r.cover += w.bs[l].status as f64 / (t.ticks - half) as f64 }
            let mut least = 1.0f32;
            for (i, b) in w.bs.iter().enumerate() {
                let d = def(b.def);
                if i < self.tiles.len() || d.kind == Load { if (d.usage.is_some() && !(d.kind == Phase && site.places[i].to.is_none())) || d.kind == Load { full &= b.status >= 0.9999; least = least.min(b.status) } }
            }
            if full && r.first < 0 { r.first = w.now }
            if !full && r.first >= 0 { r.short += 1; r.least = r.least.min(least as f64) }
        }
        if r.burst { return Ok(r) }
        let secs = (t.ticks - half) as f64 / 60.0;
        for &v in &voids { for i in 0..ITEMS { if i == want { r.out += w.sunk[v][i] as f64 } else { r.foreign += w.sunk[v][i] } } }
        r.out = (r.out - at.0 as f64) / secs;
        r.crafts = w.bs.iter().zip(&at.1).filter(|(b, _)| matches!(def(b.def).kind, Crafter | Burner)).map(|(b, a)| (b.def, (b.crafts - a) as f64 / secs)).collect();
        r.made = w.graphs.iter().map(|g| g.made as f64).map(|m| if m > 16000.0 { m - 1000000.0 / 60.0 } else { m }).sum::<f64>() * 60.0;
        r.needed = w.graphs.iter().map(|g| g.needed as f64).sum::<f64>() * 60.0;
        Ok(r)
    }

    /// Reads what plain.py writes.
    pub fn read(text: &str) -> Print {
        let mut p = Print::default();
        let int = |s: &str| s.parse::<i32>().unwrap();
        for l in text.lines() {
            let f: Vec<&str> = l.split(' ').collect();
            let side = |s: &str| SIDES.iter().position(|x| *x == s).unwrap();
            let port = || { let liquid = f[2] == "1"; let what = if liquid { LIQUID_NAMES.iter().position(|x| *x == f[1]) } else { defs().items.iter().position(|x| *x == f[1]) };
                Port { what: what.unwrap(), liquid, x: int(f[3]), y: int(f[4]), side: side(f[5]), rate: f[6].parse().unwrap() } };
            match f[0] {
                "P" => (p.name, p.w, p.h, p.power) = (f[1].into(), int(f[2]), int(f[3]), f[4].parse().unwrap()),
                "T" => p.tiles.push(Place { def: block(f[1]), x: int(f[2]), y: int(f[3]), rot: int(f[4]) as usize, item: defs().items.iter().position(|x| *x == f[5]),
                    to: (f[6] != "-").then(|| (int(f[6]), int(f[7]))),
                    links: f[8].split(';').filter(|l| *l != "-").map(|l| { let (a, b) = l.split_once(':').unwrap(); (int(a), int(b)) }).collect(), ..Place::default() }),
                "I" => p.inlets.push(port()),
                "O" => p.outlets.push(port()),
                _ => {}
            }
        }
        p
    }

    pub fn draw(&self) -> String {
        let mut g = vec![vec!["..".to_string(); self.w as usize]; self.h as usize];
        for t in &self.tiles {
            let d = def(t.def);
            let arrow = [">", "^", "<", "v"][t.rot];
            let set = t.item.map_or("*".to_string(), |i| defs().items[i][..1].to_string());
            let s = match d.kind {
                Belt => format!("{}{arrow}", if d.name == "conveyor" { "c" } else { "t" }), Conduit => format!("~{arrow}"),
                Sorter => format!("s{set}"), Inverted => format!("i{set}"), Unloader => format!("u{set}"),
                Router => "Ro".into(), Overflow => "Ov".into(), Underflow => "Un".into(), Bridge => if t.to.is_some() { "Bb".into() } else { "Be".into() },
                Phase => if t.to.is_some() { "Pp".into() } else { "Pe".into() }, Node => "No".into(), Junction => "Ju".into(), LiquidRouter => "~~".into(), Booster => "OO".into(),
                Battery => "Ba".into(),
                _ => { let mut c = d.name.split('-').map(|p| p[..1].to_uppercase()); format!("{}{}", c.next().unwrap(), c.next().unwrap_or(".".into())) }
            };
            for a in 0..d.size { for b in 0..d.size { g[(t.y + b) as usize][(t.x + a) as usize] = s.clone() } }
        }
        let ports = |v: &[Port]| v.iter().map(|p| format!("{} {},{} {} {:.3}", if p.liquid { LIQUID_NAMES[p.what] } else { &defs().items[p.what] }, p.x, p.y, SIDES[p.side], p.rate)).collect::<Vec<_>>().join("; ");
        format!("{} {}x{} = {} cost {} power {}\n{}\n  in: {}\n  out: {}\n", self.name, self.w, self.h, self.area(), self.cost(), self.power,
            g.iter().rev().map(|r| format!("  {}", r.join(" "))).collect::<Vec<_>>().join("\n"), ports(&self.inlets), ports(&self.outlets))
    }

    /// The format of tests/fixtures/banks, with `liquid` for an inlet of liquid and `power` for what it gives the grid.
    pub fn json(&self) -> String {
        let tiles: Vec<String> = self.tiles.iter().map(|t| {
            let d = def(t.def);
            let mut s = format!("{{\"block\":\"{}\",\"x\":{},\"y\":{},\"rot\":{}", d.name, t.x, t.y, t.rot);
            if let Some(i) = t.item { s += &format!(",\"item\":\"{}\"", defs().items[i]) }
            if let Some((x, y)) = t.to { s += &format!(",\"to\":[{x},{y}]") }
            if !t.links.is_empty() { s += &format!(",\"links\":[{}]", t.links.iter().map(|(x, y)| format!("[{x},{y}]")).collect::<Vec<_>>().join(",")) }
            s + "}"
        }).collect();
        let nodes: Vec<String> = self.tiles.iter().filter(|t| def(t.def).kind == Node).map(|t| format!("[{},{}]", t.x, t.y)).collect();
        let inl: Vec<String> = self.inlets.iter().map(|i| format!("{{\"{}\":\"{}\",\"x\":{},\"y\":{},\"from\":\"{}\",\"rate\":{}}}", if i.liquid { "liquid" } else { "item" },
            if i.liquid { LIQUID_NAMES[i.what] } else { &defs().items[i.what] }, i.x, i.y, SIDES[i.side], (i.rate * 1e6).round() / 1e6)).collect();
        let out: Vec<String> = self.outlets.iter().map(|o| format!("{{\"item\":\"{}\",\"x\":{},\"y\":{},\"side\":\"{}\"}}", defs().items[o.what], o.x, o.y, SIDES[o.side])).collect();
        format!("{{\n  \"name\": \"{}\",\n  \"width\": {}, \"height\": {}, \"cost\": {},\n  \"tiles\": [\n    {}\n  ],\n  \"inlets\": [{}],\n  \"outlets\": [{}],\n  \"nodes\": [{}],\n  \"want\": {},\n  \"power\": {}\n}}\n",
            self.name, self.w, self.h, self.cost(), tiles.join(",\n    "), inl.join(", "), out.join(", "), nodes.join(", "), self.outlets.iter().map(|o| o.rate).sum::<f64>(), self.power)
    }
}

/// Arrivals a tick for `ticks`: at every tick at least floor(rate * t) items have come in all, in lumps
/// that run up to `ahead` items ahead, with dry spells in between.
pub fn uneven(seed: u64, rate: f64, ahead: u32, ticks: u64) -> Vec<u32> {
    let mut d = Rng(seed);
    let (mut came, mut out) = (0u64, vec![]);
    let mut lump = 0u64;
    for t in 1..=ticks {
        let due = (rate * t as f64 / 60.0 + 1e-9).floor() as u64;
        let mut n = 0;
        if came < due { lump = if d.chance(60) { 0 } else { d.below(ahead as usize + 1) as u64 }; n = (due - came).max(1) }
        if lump > 0 && came + n < due + ahead as u64 { let k = lump.min(1 + d.below(3) as u64).min(9 - n.min(8)); n += k; lump -= k }
        came += n;
        out.push(n.min(9) as u32);
    }
    out
}
