//! Cases for game/Compare.java: the placed buildings, their neighbor order and what they start with,
//! and a running hash of the whole state after every tick, which the game must match.
use crate::defs::{Kind::*, *};
use crate::world::*;
use std::fmt::Write;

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
    pub fn chance(&mut self, percent: usize) -> bool { self.below(100) < percent }
    pub fn pick<T: Clone>(&mut self, v: &[T]) -> T { v[self.below(v.len())].clone() }
}

#[derive(Clone, Default)]
pub struct Start { pub near: Vec<Vec<usize>>, pub items: Vec<(usize, usize, u32)>, pub liquids: Vec<(usize, usize, f32)>, pub status: Vec<(usize, f32)> }

pub fn world(site: &Site, s: &Start) -> Result<World, String> {
    let mut w = World::with(site, s.near.clone())?;
    for &(b, i, n) in &s.items { w.put(b, i, n) }
    for &(b, l, n) in &s.liquids { w.pour(b, l, n) }
    for &(b, x) in &s.status { w.set_status(b, x) }
    Ok(w)
}

pub fn write(name: &str, site: &Site, s: &Start, ticks: u64) -> Result<String, String> {
    let mut w = world(site, s)?;
    let mut t = String::new();
    for p in &site.places {
        let pt = |(x, y): (i32, i32)| format!("{x}:{y}");
        writeln!(t, "B\t{}\t{}\t{}\t{}\t{}\t{}\t{}\t{}", def(p.def).name, p.x, p.y, p.rot, p.item.map_or("-".into(), |i| i.to_string()),
            p.to.map_or("-".into(), pt), if p.links.is_empty() { "-".into() } else { p.links.iter().map(|&l| pt(l)).collect::<Vec<_>>().join(";") }, p.load).unwrap();
    }
    for n in &s.near { writeln!(t, "N\t{}", n.iter().map(|n| n.to_string()).collect::<Vec<_>>().join(",")).unwrap() }
    for g in &site.grid { writeln!(t, "G\t{g}").unwrap() }
    for (a, b) in &site.joined { writeln!(t, "J\t{a}\t{b}").unwrap() }
    for (b, i, n) in &s.items { writeln!(t, "I\t{b}\t{i}\t{n}").unwrap() }
    for (b, i, n) in &s.liquids { writeln!(t, "L\t{b}\t{i}\t{n}").unwrap() }
    for (b, n) in &s.status { writeln!(t, "S\t{b}\t{n}").unwrap() }
    for f in &site.feeds {
        writeln!(t, "F\t{}\t{}\t{}\t{}\t{}\t{}", f.entry, f.back, f.item, f.liquid as u8, f.rate,
            f.plan.as_ref().map_or("-".into(), |p| p.iter().map(|n| n.to_string()).collect::<String>())).unwrap();
    }
    let every = if ticks <= 5000 { 1 } else { ticks / 2000 };
    let (mut h, mut state, mut hashes, mut done) = (0x811c9dc5u32, vec![], String::new(), 0);
    for k in 1..=ticks {
        w.tick();
        // The reactor is gone after this tick, and much around it.
        if w.burst.is_some() { break }
        state.clear();
        for i in 0..site.places.len() { w.state(i, &mut state) }
        for v in &state { h = (h ^ v).wrapping_mul(0x01000193); h ^= h >> 15 }
        done = k;
        if k % every == 0 { write!(hashes, "{h:08x}").unwrap() }
    }
    Ok(format!("CASE\t{name}\t{done}\t{every}\t{}\n{t}H\t{hashes}\n", site.charge))
}

pub fn show(text: &str, name: &str, t: u64) -> String {
    let (mut site, mut s, mut mine) = (Site::default(), Start::default(), false);
    for line in text.lines() {
        let f: Vec<&str> = line.split('\t').collect();
        let int = |s: &str| s.parse::<i32>().unwrap();
        let point = |s: &str| s.split_once(':').map(|(x, y)| (int(x), int(y)));
        if f[0] == "CASE" { mine = f[1] == name; if mine { site.charge = f[4].parse().unwrap() } }
        if !mine { continue }
        match f[0] {
            "B" => {
                let mut p = Place::new(f[1], int(f[2]), int(f[3]), int(f[4]) as usize);
                p.item = f[5].parse().ok();
                p.to = point(f[6]);
                p.links = f[7].split(';').filter_map(point).collect();
                p.load = f[8].parse().unwrap();
                site.places.push(p);
            }
            "N" => s.near.push(f[1].split(',').filter_map(|n| n.parse().ok()).collect()),
            "G" => site.grid.push(int(f[1]) as usize),
            "J" => site.joined.push((int(f[1]) as usize, int(f[2]) as usize)),
            "I" => s.items.push((int(f[1]) as usize, int(f[2]) as usize, int(f[3]) as u32)),
            "L" => s.liquids.push((int(f[1]) as usize, int(f[2]) as usize, f[3].parse().unwrap())),
            "S" => s.status.push((int(f[1]) as usize, f[2].parse().unwrap())),
            "F" => site.feeds.push(Feed { entry: int(f[1]) as usize, back: int(f[2]) as usize, item: int(f[3]) as usize, liquid: f[4] == "1", rate: f[5].parse().unwrap(),
                plan: (f[6] != "-").then(|| f[6].bytes().map(|b| (b - b'0') as u32).collect()) }),
            _ => {}
        }
    }
    let mut w = world(&site, &s).unwrap();
    (0..t).for_each(|_| w.tick());
    let mut out = format!("tick {t}\n");
    for (i, p) in site.places.iter().enumerate() {
        let mut v = vec![];
        w.state(i, &mut v);
        writeln!(out, "  {i} {} {},{} r{}: {}", def(p.def).name, p.x, p.y, p.rot, v.iter().map(|v| (*v as i32).to_string()).collect::<Vec<_>>().join(" ")).unwrap();
    }
    out
}

/// A crowded random print. It is there to exercise the rules, not to make sense.
pub fn random(seed: u64) -> (Site, Start) {
    let mut d = Rng(seed.wrapping_mul(0x9E3779B97F4A7C15) ^ 0xD1B54A32D192ED03);
    let (w, h) = (4 + d.below(8) as i32, 4 + d.below(6) as i32);
    let crafters = ["silicon-smelter", "graphite-press", "kiln", "pyratite-mixer", "blast-mixer", "cryofluid-mixer", "multi-press", "phase-weaver", "surge-smelter", "plastanium-compressor", "silicon-crucible", "pulverizer", "cultivator"];
    let makers = ["combustion-generator", "combustion-generator", "steam-generator", "differential-generator", "rtg-generator", "solar-panel", "solar-panel-large", "thorium-reactor", "impact-reactor", "water-extractor", "battery", "battery-large"];
    let movers = ["conveyor", "titanium-conveyor", "router", "sorter", "inverted-sorter", "overflow-gate", "underflow-gate", "unloader", "bridge-conveyor", "phase-conveyor", "junction"];
    let pipes = ["conduit", "liquid-router", "pulse-conduit"];
    let mut kinds: Vec<&str> = vec!["power-node"];
    // From here on prints have large nodes too; the ones before stay as they were.
    if seed >= 20000 { kinds.push("power-node-large") }
    for _ in 0..2 { let k = d.pick(&crafters); kinds.extend([k; 2]) }
    if d.chance(75) { for _ in 0..1 + d.below(2) { let k = d.pick(&makers); kinds.extend([k; 2]) } }
    for _ in 0..3 { let k = d.pick(&movers); kinds.extend([k; 3]) }
    kinds.extend(["titanium-conveyor", "conveyor"]);
    if d.chance(60) { kinds.extend([d.pick(&pipes); 2]) }
    let mut site = Site { charge: (d.below(6000) as f32) / 100.0, ..Site::default() };
    let mut used = std::collections::HashSet::new();
    let mut place = |site: &mut Site, p: Place| {
        let s = def(p.def).size;
        let cells: Vec<_> = (0..s * s).map(|i| (p.x + i % s, p.y + i / s)).collect();
        let ok = cells.iter().all(|&(x, y)| !used.contains(&(x, y)));
        if ok { used.extend(cells); site.places.push(p) }
        ok
    };
    for _ in 0..[0, 1, 1, 2][d.below(4)] {
        let k = d.pick(&["overdrive-projector", "overdrive-projector", "overdrive-dome"]);
        let size = def(block(k)).size as usize - 1;
        place(&mut site, Place::new(k, d.below(w as usize - size) as i32, d.below(h as usize - size) as i32, 0));
    }
    let node = Place::new("power-node", d.below(w as usize) as i32, d.below(h as usize) as i32, 0);
    place(&mut site, node);
    let items: Vec<usize> = kinds.iter().flat_map(|k| { let x = def(block(k)); (0..ITEMS).filter(|&i| x.takes[i]).collect::<Vec<_>>() }).filter(|&i| i != 14 || seed % 2 == 0).chain([11, 9]).collect();
    for _ in 0..w * h * (1 + d.below(2) as i32) {
        let name = d.pick(&kinds);
        let k = def(block(name));
        let s = k.size;
        let mut p = Place::new(name, d.below((w - s + 1).max(1) as usize) as i32, d.below((h - s + 1).max(1) as usize) as i32, if k.rotates() || d.chance(20) { d.below(4) } else { 0 });
        if matches!(k.kind, Sorter | Inverted | Unloader) && d.chance(80) { p.item = Some(d.pick(&items)) }
        place(&mut site, p);
    }
    for _ in 0..d.below(2) { place(&mut site, Place { load: (1 + d.below(300)) as f32 / 60.0, ..Place::new("test-load", d.below(w as usize) as i32, d.below(h as usize) as i32, 0) }); }
    let n = site.places.len();
    for i in (1..n).rev() { let j = d.below(i + 1); site.places.swap(i, j) }
    for i in 0..n {
        let p = site.places[i].clone();
        let k = def(p.def);
        let others: Vec<(i32, i32)> = site.places.iter().filter(|q| (q.x, q.y) != (p.x, p.y) && match k.kind {
            Bridge | Phase => q.def == p.def && (q.x == p.x || q.y == p.y) && (q.x - p.x).abs() + (q.y - p.y).abs() <= k.range as i32,
            Node => def(q.def).power,
            _ => false,
        }).map(|q| (q.x, q.y)).collect();
        if matches!(k.kind, Bridge | Phase) && !others.is_empty() && d.chance(75) { site.places[i].to = Some(d.pick(&others)) }
        if k.kind == Node && site.places[i].links.is_empty() {
            let mut l: Vec<_> = others.into_iter().filter(|_| d.chance(80)).collect();
            l.truncate(5);
            site.places[i].links = l;
        }
    }
    // A node linked from both ends would lose the link again.
    let nodes: Vec<(usize, i32, i32)> = site.places.iter().enumerate().filter(|(_, p)| def(p.def).kind == Node).map(|(i, p)| (i, p.x, p.y)).collect();
    for (i, x, y) in nodes.clone() {
        let there: Vec<(i32, i32)> = site.places[i].links.clone();
        for (j, u, v) in nodes.clone() { if there.contains(&(u, v)) && i != j { site.places[j].links.retain(|&l| l != (x, y)) } }
    }
    let mut border: Vec<(i32, i32, usize)> = (0..h).flat_map(|y| [(-1, y, 0), (w, y, 2)]).chain((0..w).flat_map(|x| [(x, -1, 1), (x, h, 3)])).collect();
    for i in (1..border.len()).rev() { let j = d.below(i + 1); border.swap(i, j) }
    let mut open = border.into_iter();
    for _ in 0..3 + d.below(6) {
        let (x, y, r) = open.next().unwrap();
        let pipe = d.chance(25);
        site.places.push(Place::new(if pipe { "conduit" } else { d.pick(&["conveyor", "titanium-conveyor"]) }, x, y, r));
        site.places.push(Place::new("conveyor", x - D4[r].0, y - D4[r].1, r));
        let l = site.places.len();
        let rate = d.pick(&[0.3, 0.5, 1.5, 3.0, 6.0, 9.0, 15.0]);
        let plan = d.chance(30).then(|| (0..50 + d.below(100)).map(|_| if d.chance(10) { d.below(4) as u32 } else { 0 }).collect());
        site.feeds.push(Feed { entry: l - 2, back: l - 1, item: if pipe { d.pick(&[0, 0, 0, 3, 3, 2]) } else { d.pick(&items) }, liquid: pipe, rate, plan: if pipe { None } else { plan } });
    }
    for _ in 0..1 + d.below(4) {
        let (x, y, r) = open.next().unwrap();
        if d.chance(50) {
            site.places.push(Place::new(d.pick(&["conveyor", "titanium-conveyor"]), x, y, (r + 2) % 4));
            site.places.push(Place::new("item-void", x - D4[r].0, y - D4[r].1, 0));
        } else { site.places.push(Place::new("item-void", x, y, 0)) }
    }
    if d.chance(40) {
        site.places.push(Place::new("power-source", -30, -30, 0));
        let l = site.places.len() - 1;
        site.grid.push(l);
        if let Some(n) = nodes.first() { site.grid.push(n.0) }
    }
    let mut s = Start { near: neighbors(&site.places).unwrap(), ..Start::default() };
    for v in s.near.iter_mut() { for i in (1..v.len()).rev() { let j = d.below(i + 1); v.swap(i, j) } }
    for (i, p) in site.places.iter().enumerate() {
        let k = def(p.def);
        if k.carries() || k.kind == Void { continue }
        for it in 0..ITEMS { if k.takes[it] && d.chance(70) && (it != 14 || k.kind != Burner) { s.items.push((i, it, 1 + d.below(k.item_cap as usize) as u32)) } }
        if let Some((l, _)) = k.liquid { if d.chance(80) { s.liquids.push((i, l, d.below(k.liquid_cap as usize + 1) as f32 * 0.99)) } }
        if k.kind == Battery && d.chance(50) { s.status.push((i, d.below(100) as f32 / 100.0)) }
    }
    (site, s)
}
