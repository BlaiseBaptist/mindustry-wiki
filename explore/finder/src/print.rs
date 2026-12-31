//! Finished prints: from a part of the search, and as the JSON of tests/fixtures/banks.
use crate::{geo::*, recipe::*, search::*};

/// The cheapest finished print that a part stands for; None if there is no place for a node that reaches everything.
/// The second value lists the cells with power needs that the node links to.
pub fn finish(r: &Recipe, g: &Geo, p: &Part) -> Option<Part> {
    let mut q = p.clone();
    for c in 0..g.cells.len() {
        if q.dom[c].count_ones() == 1 { continue; }
        let k = &g.kinds[c];
        let best = (0..k.t.len()).filter(|&i| q.dom[c] >> i & 1 == 1).min_by_key(|&i| k.t[i].cost()).unwrap();
        q.dom[c] = 1 << best;
    }
    let users = users(r, g, &q);
    if users.is_empty() || (0..g.cells.len()).any(|c| known(g, &q, c) == Some(T::Node) && reach(g, c, &users, r).is_some()) { return Some(q); }
    let c = (0..g.cells.len()).find(|&c| p.dom[c] & g.kinds[c].node != 0 && reach(g, c, &users, r).is_some())?;
    q.dom[c] = g.kinds[c].node;
    Some(q)
}
/// What needs power: lower left tile and size.
pub fn users(r: &Recipe, g: &Geo, p: &Part) -> Vec<((i32, i32), i32)> {
    let mut v = vec![];
    if r.power { v.extend(g.machines.iter().map(|&m| (m, r.size))); }
    for c in 0..g.cells.len() { if matches!(known(g, p, c), Some(T::Span(true, to)) if to != NONE) { v.push((g.cells[c], 1)); } }
    v
}
/// The links a small node at cell c needs to power all users, if it can: 6 tiles, 10 links with the grid's.
pub fn reach(g: &Geo, c: usize, users: &[((i32, i32), i32)], _r: &Recipe) -> Option<Vec<(i32, i32)>> {
    let (nx, ny) = g.cells[c];
    let mut links = vec![];
    for &((x, y), s) in users {
        // half tiles from the node's middle to the user's edge
        let gap = |n: i32, lo: i32| (2 * lo - (2 * n + 1)).max(2 * n + 1 - 2 * (lo + s)).max(0);
        let (dx, dy) = (gap(nx, x), gap(ny, y));
        if dx + dy == 1 { continue; }
        if dx * dx + dy * dy >= 144 { return None; }
        links.push((x, y));
    }
    (links.len() <= 9).then_some(links)
}
pub fn cost(r: &Recipe, g: &Geo, p: &Part) -> u32 { r.cost * g.machines.len() as u32 + 8 * g.dists.len() as u32 + (0..g.cells.len()).map(|c| known(g, p, c).unwrap().cost()).sum::<u32>() }

const SIDES: [&str; 4] = ["east", "north", "west", "south"];
/// `p` must be finished; `order` as in Setup; w: product a second.
pub fn json(r: &Recipe, g: &Geo, p: &Part, order: &[u8], name: &str, w: f64) -> String {
    let (nm, nd) = (g.machines.len(), g.dists.len());
    let us = users(r, g, p);
    let mut node = None;
    let mut tiles = vec![];
    for &i in order {
        let i = i as usize;
        if i < nm { let m = g.machines[i]; tiles.push(format!("{{\"block\":\"{}\",\"x\":{},\"y\":{},\"rot\":0}}", r.machine, m.0, m.1)); continue; }
        if i < nm + nd { let m = g.dists[i - nm]; tiles.push(format!("{{\"block\":\"distributor\",\"x\":{},\"y\":{},\"rot\":0}}", m.0, m.1)); continue; }
        let c = i - nm - nd;
        let (x, y) = g.cells[c];
        let (name, rot, more) = match known(g, p, c).unwrap() {
            T::Empty => continue,
            T::Node => {
                let l = if node.is_none() { reach(g, c, &us, r) } else { None };
                if l.is_some() { node = Some((x, y)); }
                ("power-node", 0, format!(",\"links\":[{}]", l.unwrap_or_default().iter().map(|(a, b)| format!("[{a},{b}]")).collect::<Vec<_>>().join(",")))
            }
            T::Belt(v, d) => (["conveyor", "titanium-conveyor", "armored-conveyor"][v as usize], d, String::new()),
            T::Plast(d) => ("plastanium-conveyor", d, String::new()),
            T::Junction => ("junction", 0, String::new()),
            T::Router => ("router", 0, String::new()),
            T::Gate(u) => (if u { "underflow-gate" } else { "overflow-gate" }, 0, String::new()),
            T::Sorter(i, inv) => (if inv { "inverted-sorter" } else { "sorter" }, 0, item(r, i)),
            T::Unloader(i) => ("unloader", 0, item(r, i)),
            T::Span(k, to) => (if k { "phase-conveyor" } else { "bridge-conveyor" }, 0, if to == NONE { ",\"to\":null".to_string() } else { let t = g.cells[to as usize]; format!(",\"to\":[{},{}]", t.0, t.1) }),
        };
        tiles.push(format!("{{\"block\":\"{name}\",\"x\":{x},\"y\":{y},\"rot\":{rot}{more}}}"));
    }
    let ins: Vec<String> = p.ports.iter().enumerate().map(|(i, &o)| { let (_, d, (x, y)) = g.outer[o as usize]; format!("{{\"item\":\"{}\",\"x\":{x},\"y\":{y},\"from\":\"{}\",\"rate\":{:.6}}}", r.items[r.inputs[i] as usize], SIDES[d as usize], r.use_of(r.inputs[i], w)) }).collect();
    let outs: Vec<String> = (0..g.outer.len()).filter(|i| p.yes >> i & 1 == 1).map(|i| { let (_, d, (x, y)) = g.outer[i]; format!("{{\"x\":{x},\"y\":{y},\"side\":\"{}\"}}", SIDES[d as usize]) }).collect();
    format!("{{\n  \"name\": \"{name}\",\n  \"tiles\": [\n    {}\n  ],\n  \"inlets\": [{}],\n  \"outlets\": [{}],\n  \"nodes\": [{}],\n  \"want\": {w}\n}}\n", tiles.join(",\n    "), ins.join(", "), outs.join(", "), node.map_or(String::new(), |n: (i32, i32)| format!("[{},{}]", n.0, n.1)))
}
fn item(r: &Recipe, i: u8) -> String { if i == NONE { String::new() } else { format!(",\"item\":\"{}\"", r.items[i as usize]) } }
