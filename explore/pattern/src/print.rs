//! Prints as text, power links, automatic outlets, JSON in the format of
//! tests/fixtures/banks, and the acceptance test used by the searches.
//!
//! Text, rows from the top: S/s smelter (S lower left), N node, > ^ < v conveyor,
//! r u l d titanium, 0 1 2 3 armored (rot 0..3), U unset unloader, C coal, A sand,
//! Q silicon unloader, c a q sorters (coal, sand, silicon), i j k inverted sorters
//! (coal, sand, silicon), O overflow gate, G underflow gate, R router, J junction,
//! P phase conveyor, B bridge conveyor, . empty. Bridge links are given apart.
use crate::blocks::*;
use std::collections::HashMap;

#[derive(Clone, Debug)]
pub struct Print {
    pub w: i32,
    pub h: i32,
    pub tiles: Vec<Tile>,
    pub inlets: Vec<Inlet>,
    pub outlets: Vec<Outlet>,
    pub links: Vec<Vec<usize>>, // per tile: tiles its laser links reach
    pub grid: usize,            // tile index of the grid's node
    pub power: Vec<bool>,
}

pub fn kind(c: char) -> Option<(K, u8)> {
    let belt = |s, a| K::Belt { speed: s, armored: a };
    Some(match c {
        '>' => (belt(0, false), 0),
        '^' => (belt(0, false), 1),
        '<' => (belt(0, false), 2),
        'v' => (belt(0, false), 3),
        'r' => (belt(1, false), 0),
        'u' => (belt(1, false), 1),
        'l' => (belt(1, false), 2),
        'd' => (belt(1, false), 3),
        '0'..='3' => (belt(1, true), c as u8 - b'0'),
        'N' => (K::Node, 0),
        'U' => (K::Unloader(3), 0),
        'C' => (K::Unloader(COAL), 0),
        'A' => (K::Unloader(SAND), 0),
        'Q' => (K::Unloader(SIL), 0),
        'c' => (K::Sorter { item: COAL, inv: false }, 0),
        'a' => (K::Sorter { item: SAND, inv: false }, 0),
        'q' => (K::Sorter { item: SIL, inv: false }, 0),
        'i' => (K::Sorter { item: COAL, inv: true }, 0),
        'j' => (K::Sorter { item: SAND, inv: true }, 0),
        'k' => (K::Sorter { item: SIL, inv: true }, 0),
        'O' => (K::Gate { under: false }, 0),
        'G' => (K::Gate { under: true }, 0),
        'R' => (K::Router, 0),
        'J' => (K::Junction, 0),
        'P' => (K::Phase, 0),
        'B' => (K::Bridge, 0),
        'S' => (K::Smelter, 0),
        _ => return None,
    })
}

pub fn letter(t: &Tile) -> char {
    for c in ">^<vruld0123NUCAQcaqijkOGRJPBS".chars() {
        if kind(c) == Some((t.k, t.rot)) {
            return c;
        }
    }
    '?'
}

pub fn name(k: K) -> (&'static str, u32) {
    match k {
        K::Smelter => ("silicon-smelter", 55),
        K::Node => ("power-node", 8),
        K::Belt { armored: true, .. } => ("armored-conveyor", 3),
        K::Belt { speed: 0, .. } => ("conveyor", 1),
        K::Belt { .. } => ("titanium-conveyor", 3),
        K::Unloader(_) => ("unloader", 55),
        K::Sorter { inv: false, .. } => ("sorter", 4),
        K::Sorter { .. } => ("inverted-sorter", 4),
        K::Gate { under: false } => ("overflow-gate", 6),
        K::Gate { .. } => ("underflow-gate", 6),
        K::Router => ("router", 3),
        K::Junction => ("junction", 3),
        K::Phase => ("phase-conveyor", 32),
        K::Bridge => ("bridge-conveyor", 12),
        K::Sink => ("sink", 0),
    }
}
pub const ITEM: [&str; 3] = ["sand", "coal", "silicon"];
pub const SIDE: [&str; 4] = ["east", "north", "west", "south"];

fn reach(n: i32, s: i32, size: i32) -> i32 {
    let c = 2 * n + 1;
    (2 * s - c).max(0) + (c - (2 * s + 2 * size)).max(0)
}
/// Laser range: less than 6 tiles from the node's centre to the target's edge.
pub fn in_range(n: &Tile, t: &Tile) -> bool {
    let (a, b) = (reach(n.x, t.x, size(t.k)), reach(n.y, t.y, size(t.k)));
    a * a + b * b < 144
}
fn touches(a: &Tile, b: &Tile) -> bool {
    let gx = (b.x - (a.x + size(a.k))).max(a.x - (b.x + size(b.k)));
    let gy = (b.y - (a.y + size(a.k))).max(a.y - (b.y + size(b.k)));
    (gx == 0 && gy < 0) || (gy == 0 && gx < 0)
}

impl Print {
    pub fn parse(rows: &[String], bridges: &[((i32, i32), (i32, i32))], inlets: Vec<Inlet>, outs: Vec<Outlet>) -> Print {
        let h = rows.len() as i32;
        let w = rows[0].chars().count() as i32;
        let mut tiles = vec![];
        let map: HashMap<_, _> = bridges.iter().copied().collect();
        for (r, row) in rows.iter().enumerate() {
            for (x, c) in row.chars().enumerate() {
                if let Some((k, rot)) = kind(c) {
                    let p = (x as i32, h - 1 - r as i32);
                    tiles.push(Tile { k, x: p.0, y: p.1, rot, to: map.get(&p).copied() });
                }
            }
        }
        Print::build(w, h, tiles, inlets, outs)
    }

    /// Smelters first (the order matters for races), then the rest as given.
    pub fn build(w: i32, h: i32, mut tiles: Vec<Tile>, inlets: Vec<Inlet>, outlets: Vec<Outlet>) -> Print {
        tiles.sort_by_key(|t| t.k != K::Smelter);
        let n = tiles.len();
        let mut p = Print { w, h, tiles, inlets, outlets, links: vec![vec![]; n], grid: 0, power: vec![false; n] };
        p.auto_outlets();
        p.auto_power();
        p
    }

    pub fn k(&self) -> usize {
        self.tiles.iter().filter(|t| t.k == K::Smelter).count()
    }
    pub fn cost(&self) -> u32 {
        self.tiles.iter().map(|t| name(t.k).1).sum()
    }

    /// Belts that point out of the box are outlets; other outlet blocks are given.
    pub fn auto_outlets(&mut self) {
        for t in &self.tiles {
            if let K::Belt { .. } = t.k {
                let (x, y) = (t.x + DX[t.rot as usize], t.y + DY[t.rot as usize]);
                let o = Outlet { x: t.x, y: t.y, side: t.rot };
                if (x < 0 || y < 0 || x >= self.w || y >= self.h) && !self.outlets.contains(&o) {
                    self.outlets.push(o);
                }
            }
        }
    }

    /// Links: free touches first, then a tree of lasers, at most 10 per node with the grid's.
    pub fn auto_power(&mut self) -> bool {
        let n = self.tiles.len();
        let nodes: Vec<usize> = (0..n).filter(|&i| self.tiles[i].k == K::Node).collect();
        let users: Vec<usize> = (0..n).filter(|&i| self.tiles[i].k == K::Smelter || self.tiles[i].k == K::Phase && self.tiles[i].to.is_some()).collect();
        let mut best = 0;
        for &g in &nodes {
            let mut links = vec![vec![]; n];
            let mut on = vec![false; n];
            let mut count = vec![0; n];
            count[g] = 1;
            on[g] = true;
            loop {
                // spread through touches (node with anything powered)
                let mut more = true;
                while more {
                    more = false;
                    for &a in &nodes {
                        for &b in nodes.iter().chain(&users) {
                            if on[a] != on[b] && a != b && touches(&self.tiles[a], &self.tiles[b]) {
                                on[a] = true;
                                on[b] = true;
                                more = true;
                            }
                        }
                    }
                }
                // a laser: from an unpowered node to a powered user (a bridge), then node to node,
                // then the powered node with most room to an unpowered user
                let mut pick: Option<(i32, usize, usize)> = None;
                for &a in &nodes {
                    if count[a] >= 10 {
                        continue;
                    }
                    for &b in nodes.iter().chain(&users) {
                        if on[a] == on[b] || !in_range(&self.tiles[a], &self.tiles[b]) {
                            continue;
                        }
                        let nn = self.tiles[b].k == K::Node;
                        if nn && count[b] >= 10 {
                            continue;
                        }
                        if !on[a] && !nn || nn || on[a] {
                            let s = if !nn && !on[a] { 0 } else if nn { 20 } else {
                                let others = nodes.iter().filter(|&&m| m != a && count[m] < 10 && in_range(&self.tiles[m], &self.tiles[b])).count() as i32;
                                40 + count[a] as i32 + 20 * others
                            };
                            if pick.map_or(true, |p| s < p.0) {
                                pick = Some((s, a, b));
                            }
                        }
                    }
                }
                let Some((_, a, b)) = pick else { break };
                links[a].push(b);
                count[a] += 1;
                if self.tiles[b].k == K::Node {
                    links[b].push(a);
                    count[b] += 1;
                }
                on[a] = true;
                on[b] = true;
            }
            let got = users.iter().filter(|&&u| on[u]).count() + 1;
            if got > best {
                best = got;
                self.links = links;
                self.grid = g;
                self.power = on;
            }
            if got == users.len() + 1 {
                return true;
            }
        }
        false
    }
    pub fn all_power(&self) -> bool {
        (0..self.tiles.len()).all(|i| self.power[i] || !(self.tiles[i].k == K::Smelter || self.tiles[i].k == K::Phase && self.tiles[i].to.is_some()))
    }

    pub fn rows(&self) -> Vec<String> {
        let mut g = vec![vec!['.'; self.w as usize]; self.h as usize];
        for t in &self.tiles {
            for dy in 0..size(t.k) {
                for dx in 0..size(t.k) {
                    g[(self.h - 1 - t.y - dy) as usize][(t.x + dx) as usize] = if size(t.k) == 2 && (dx, dy) != (0, 0) { 's' } else { letter(t) };
                }
            }
        }
        g.into_iter().map(|r| r.into_iter().collect()).collect()
    }

    /// Exact inlet rates: all inlets of an item full (30/s) but the last.
    pub fn rates(&self) -> Vec<f64> {
        let k = self.k() as f64;
        let mut left = [3.0 * k, 1.5 * k];
        self.inlets.iter().map(|i| {
            let r = left[i.item as usize].min(30.0);
            left[i.item as usize] -= r;
            r
        }).collect()
    }
    fn block(&self, x: i32, y: i32) -> Option<K> {
        self.tiles.iter().find(|t| x >= t.x && y >= t.y && x < t.x + size(t.k) && y < t.y + size(t.k)).map(|t| t.k)
    }
    /// What each inlet can carry at most: 30/s on a phase conveyor, 4/s on a plain one, else 11/s.
    pub fn caps(&self) -> Vec<f64> {
        self.inlets.iter().map(|i| match self.block(i.x, i.y) {
            Some(K::Phase) => 30.0,
            Some(K::Belt { speed: 0, .. }) => 4.0,
            _ => 11.0,
        }).collect()
    }
    /// Ports are distinct edge tiles, none of them a smelter or node.
    pub fn legal_ports(&self) -> bool {
        let mut seen = std::collections::HashSet::new();
        let edge = |x: i32, y: i32, s: u8| { let (u, v) = (x + DX[s as usize], y + DY[s as usize]); u < 0 || v < 0 || u >= self.w || v >= self.h };
        let good = |x, y| !matches!(self.block(x, y), None | Some(K::Smelter) | Some(K::Node));
        self.inlets.iter().all(|i| edge(i.x, i.y, i.from) && good(i.x, i.y) && seen.insert((i.x, i.y)))
            && !self.outlets.is_empty()
            && self.outlets.iter().all(|o| edge(o.x, o.y, o.side) && good(o.x, o.y) && !self.inlets.iter().any(|i| (i.x, i.y) == (o.x, o.y)))
    }
    /// P10: the least number of inlets, each within its block's capacity.
    pub fn legal_inlets(&self) -> bool {
        let k = self.k();
        let n = |it| self.inlets.iter().filter(|i| i.item == it).count();
        self.legal_ports() && n(COAL) == k.div_ceil(20) && n(SAND) == k.div_ceil(10) && self.rates().iter().zip(self.caps()).all(|(r, c)| *r <= c)
    }
    pub fn sim(&self, rates: &[f64]) -> Sim {
        Sim::new(&self.tiles, &self.inlets, &self.outlets, &self.power, rates)
    }
    /// Silicon delivered in `n` ticks after `warm` ticks; None on a wrong item.
    pub fn made(&self, rates: &[f64], warm: u32, n: u32) -> Option<u64> {
        let mut s = self.sim(rates);
        s.run(warm);
        let a = s.sold;
        s.run(n);
        if s.fault { None } else { Some(s.sold - a) }
    }

    pub fn json(&self, title: &str, rates: &[f64]) -> String {
        use serde_json::json;
        let tiles: Vec<_> = self.tiles.iter().enumerate().map(|(i, t)| {
            let mut o = json!({"block": name(t.k).0, "x": t.x, "y": t.y, "rot": t.rot});
            match t.k {
                K::Node => o["links"] = json!(self.links[i].iter().map(|&j| [self.tiles[j].x, self.tiles[j].y]).collect::<Vec<_>>()),
                K::Unloader(it) if it < 3 => o["item"] = json!(ITEM[it as usize]),
                K::Sorter { item, .. } => o["item"] = json!(ITEM[item as usize]),
                _ => {}
            }
            if let Some((x, y)) = t.to {
                o["to"] = json!([x, y]);
            }
            o
        }).collect();
        let g = &self.tiles[self.grid];
        let j = json!({
            "name": title,
            "tiles": tiles,
            "inlets": self.inlets.iter().zip(rates).map(|(i, r)| json!({"item": ITEM[i.item as usize], "x": i.x, "y": i.y, "from": SIDE[i.from as usize], "rate": r})).collect::<Vec<_>>(),
            "outlets": self.outlets.iter().map(|o| json!({"x": o.x, "y": o.y, "side": SIDE[o.side as usize]})).collect::<Vec<_>>(),
            "nodes": [[g.x, g.y]],
            "want": 1.5 * self.k() as f64
        });
        serde_json::to_string_pretty(&j).unwrap()
    }
}

/// The same print for explore/sim2, the simulator checked against the game.
pub fn to_sim2(p: &Print, rates: &[f64]) -> sim2::print::Print {
    use sim2::{Block as Q, Place};
    let mut o = sim2::print::Print { want: 1.5 * p.k() as f64, ..Default::default() };
    for (i, t) in p.tiles.iter().enumerate() {
        let (b, item) = match t.k {
            K::Smelter => (Q::Smelter, None),
            K::Node => (Q::Node, None),
            K::Belt { armored: true, .. } => (Q::Armored, None),
            K::Belt { speed: 0, .. } => (Q::Conveyor, None),
            K::Belt { .. } => (Q::Titanium, None),
            K::Unloader(i) => (Q::Unloader, Some(i).filter(|i| *i < 3)),
            K::Sorter { item, inv: false } => (Q::Sorter, Some(item)),
            K::Sorter { item, .. } => (Q::InvertedSorter, Some(item)),
            K::Gate { under: false } => (Q::Overflow, None),
            K::Gate { .. } => (Q::Underflow, None),
            K::Router => (Q::Router, None),
            K::Junction => (Q::Junction, None),
            K::Phase => (Q::Phase, None),
            K::Bridge => (Q::Bridge, None),
            K::Sink => (Q::Void, None),
        };
        let mut q = Place::new(b, t.x, t.y, t.rot as usize);
        q.item = item;
        q.to = t.to;
        if t.k == K::Node {
            q.links = Some(p.links[i].iter().map(|&j| (p.tiles[j].x, p.tiles[j].y)).collect());
        }
        o.tiles.push(q);
    }
    for (i, r) in p.inlets.iter().zip(rates) {
        o.inlets.push(sim2::print::Inlet { item: i.item, x: i.x, y: i.y, from: i.from as usize, rate: *r });
    }
    for q in &p.outlets {
        o.outlets.push(sim2::print::Outlet { x: q.x, y: q.y, side: q.side as usize });
    }
    o.nodes.push((p.tiles[p.grid].x, p.tiles[p.grid].y));
    o
}

/// The supplies a print must stand (P8, P11): exact, +50%, coal x3, sand x1.8, all flooded.
pub fn supplies(p: &Print) -> Vec<(&'static str, Vec<f64>)> {
    let (r, c) = (p.rates(), p.caps());
    let mix = |coal: f64, sand: f64| (0..r.len()).map(|i| r[i] * if p.inlets[i].item == COAL { coal } else { sand }).collect::<Vec<f64>>();
    vec![("exact", r.clone()), ("coal x3", mix(3.0, 1.0)), ("sand x1.8", mix(1.0, 1.8)), ("+50%", mix(1.5, 1.5)), ("flood", c)]
}

/// One world: `ticks`, of which the second half must be without any pause. None is a pass.
pub fn trial(p: &Print, mut w: sim2::World, ticks: u64) -> Option<String> {
    for _ in 0..ticks / 2 { w.tick() }
    let (sold, idle) = (w.delivered(SIL), w.idle());
    let n = ticks - ticks / 2;
    for _ in 0..n { w.tick() }
    let stood: u64 = w.idle().iter().zip(&idle).map(|(a, b)| a - b).sum();
    let short = 1.5 * p.k() as f64 * n as f64 / 60.0 * (1.0 - 4e-7) - (w.delivered(SIL) - sold) as f64;
    if w.delivered(SAND) + w.delivered(COAL) > 0 { return Some("coal or sand left".into()) }
    if !w.powered().iter().all(|&x| x) { return Some("a smelter without power".into()) }
    if stood > 0 { return Some(format!("{stood} smelter-ticks stood still in the last {n}")) }
    if short > 2.0 * p.k() as f64 + 2.0 { return Some(format!("{short:.0} silicon short")) }
    None
}

/// `trial`, but pauses may die out: the run is made up to 16 times longer until its second half
/// has none. What still pauses then is taken to pause for ever.
pub fn settles(p: &Print, make: &dyn Fn() -> sim2::World, ticks: u64) -> Option<String> {
    let mut e = None;
    for f in [1, 4, 16] {
        e = trial(p, make(), ticks * f);
        if e.as_ref().map_or(true, |e| !e.contains("stood still")) { return e }
    }
    e
}

/// Random neighbour orders and unloader counters (sim2's `Orders`), each supply. Returns failures.
pub fn judge(p: &Print, seeds: std::ops::Range<u64>, ticks: u64, stop: bool) -> Vec<String> {
    let mut bad = vec![];
    for (n, r) in supplies(p) {
        let q = to_sim2(p, &r);
        let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
        let all = match site(&q, &opt).and_then(|s| sim2::orders::Orders::new(&s, &opt)) {
            Ok(a) => a,
            Err(e) => return vec![e],
        };
        for o in seeds.clone() {
            if let Some(e) = settles(p, &|| all.sample(o), ticks) {
                bad.push(format!("{n}, order {o}: {e}"));
                if stop { return bad }
            }
        }
    }
    bad
}

/// The acceptance test of the searches.
pub fn accept(p: &Print) -> bool {
    all_quiet(p, 60, 60_000).is_ok() && all_quiet(p, if p.k() > 12 { 30 } else { 60 }, 1_000_000).is_ok()
}

/// sim2's test bench with the outside phase conveyors three tiles further out, so that they do not
/// stand beside an outlet's sink. Fails when a block delivers into a sink that is not its own.
pub fn site(q: &sim2::print::Print, opt: &sim2::Options) -> Result<sim2::Site, String> {
    let (mut site, notes) = q.site(opt)?;
    if notes.is_empty() { return Ok(site) }
    for i in &q.inlets {
        let (dx, dy) = sim2::D4[i.from];
        if !q.tiles.iter().any(|t| (t.x, t.y) == (i.x, i.y) && t.block == sim2::Block::Phase) { continue }
        for p in site.places[q.tiles.len()..].iter_mut() {
            let (a, b) = (p.x - i.x, p.y - i.y);
            if a * dx + b * dy > 0 && a * dy == 0 && b * dx == 0 { p.x += 3 * dx; p.y += 3 * dy; }
        }
    }
    for (n, v) in site.places.iter().enumerate().filter(|(_, p)| p.block == sim2::Block::Void) {
        let into = site.places.iter().enumerate().filter(|(m, p)| {
            let s = p.block.size();
            *m != n && !matches!(p.block, sim2::Block::Node | sim2::Block::Void) && (0..4usize).any(|d| {
                let (x, y) = (v.x + sim2::D4[d].0, v.y + sim2::D4[d].1);
                let inside = x >= p.x && y >= p.y && x < p.x + s && y < p.y + s;
                let belt = matches!(p.block, sim2::Block::Conveyor | sim2::Block::Titanium | sim2::Block::Armored);
                inside && (!belt || (d + 2) % 4 == p.rot)
            })
        }).count();
        if into != 1 { return Err(format!("{into} blocks deliver into the sink at {},{}", v.x, v.y)) }
    }
    Ok(site)
}

/// No pause, leak or missing power in the second half of `budget` simulated ticks, nor in what repeats.
pub fn quiet(w: sim2::World, budget: u64) -> Result<u64, String> {
    let d = sim2::drift::drift(w, 1 << 40, budget, false);
    let last = d.pauses.last().map_or(0, |p| p.0);
    if let Some(t) = d.leak { return Err(format!("coal or sand left at tick {t}")) }
    if let Some(r) = &d.repeat { return if r.idle.iter().sum::<u64>() > 0 { Err("pauses in every round".into()) } else { Ok(last) } }
    if last * 2 > d.ticks { Err(format!("last pause at {last} of {}", d.ticks)) } else { Ok(last) }
}
/// `quiet` for `n` random orders of every different supply; the first failure.
pub fn all_quiet(p: &Print, n: u64, budget: u64) -> Result<(), String> {
    let opt = sim2::Options { via: sim2::Via::Belt, ..Default::default() };
    let caps = p.caps();
    let mut seen: Vec<Vec<f64>> = vec![];
    for (name, r) in supplies(p) {
        let c: Vec<f64> = r.iter().zip(&caps).map(|(a, b)| a.min(*b)).collect();
        if seen.contains(&c) { continue }
        seen.push(c);
        let all = sim2::orders::Orders::new(&site(&to_sim2(p, &r), &opt)?, &opt)?;
        for o in 0..n { quiet(all.sample(o + 5000), budget).map_err(|e| format!("{name}, order {o}: {e}"))?; }
    }
    Ok(())
}

/// Follows Float timing for `limit` ticks (skipping what repeats, `budget` ticks really simulated).
/// Ok: when the last pause was. Err: pauses that come back, a leak, or not decided.
pub fn drifts(w: sim2::World, limit: u64, budget: u64) -> Result<u64, String> {
    let d = sim2::drift::drift(w, limit, budget, false);
    if let Some(t) = d.leak { return Err(format!("coal or sand left at tick {t}")) }
    let last = d.pauses.last().map_or(0, |p| p.0);
    if let Some(r) = &d.repeat {
        let idle: u64 = r.idle.iter().sum();
        return if idle > 0 { Err(format!("{idle} smelter-ticks stood still in every round of {} ticks", r.ticks)) } else { Ok(last) };
    }
    if last * 2 > d.ticks { return Err(format!("{} smelter-ticks stood still in {} ticks, the last at {last}", d.idle.iter().sum::<u64>(), d.ticks)) }
    if d.ticks < limit { return Err(format!("undecided at tick {}, last pause at {last}", d.ticks)) }
    Ok(last)
}
