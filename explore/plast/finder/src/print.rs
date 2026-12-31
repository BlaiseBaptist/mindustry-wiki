//! Finished prints: from a part of the search, and as the JSON of tests/fixtures/banks.
use crate::{geo::*, recipe::*, search::*};

/// The cheapest finished print that a part stands for, with one small node, two that are linked, or a large one (2x2, 18).
/// None if none of these reaches everything that needs power.
pub fn finish(r: &Recipe, g: &Geo, p: &Part) -> Option<Part> {
    let n = g.cells.len();
    let mut q = p.clone();
    for c in 0..n {
        if q.dom[c].count_ones() == 1 { continue; }
        let k = &g.kinds[c];
        let best = (0..k.t.len()).filter(|&i| q.dom[c] >> i & 1 == 1).min_by_key(|&i| k.t[i].cost()).unwrap();
        q.dom[c] = 1 << best;
    }
    let users = users(r, g, &q);
    if users.is_empty() { return Some(q); }
    let with = |nodes: &[u8]| { let mut x = q.clone(); for &c in nodes { x.dom[c as usize] = g.kinds[c as usize].node; } x.nodes = nodes.iter().map(|&c| (g.cells[c as usize], false)).collect(); powered(r, g, &x).then_some(x) };
    let mut can: Vec<u8> = (0..n as u8).filter(|&c| p.dom[c as usize] & g.kinds[c as usize].node != 0).collect();
    // tiles that are nodes in any case first
    can.sort_by_key(|&c| known(g, p, c as usize) != Some(T::Node));
    let mut all: Vec<Part> = can.iter().filter_map(|&c| with(&[c])).collect();
    if all.is_empty() { for (i, &a) in can.iter().enumerate() { for &b in &can[i + 1..] { all.extend(with(&[a, b])); } } }
    if all.is_empty() {
        let free = |x: i32, y: i32| g.cells.iter().position(|&c| c == (x, y)).filter(|&c| p.dom[c] & g.kinds[c].empty != 0);
        for &(x, y) in &g.cells {
            let four: Vec<usize> = [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)].iter().filter_map(|&(x, y)| free(x, y)).collect();
            if four.len() < 4 { continue; }
            let mut z = q.clone();
            for c in four { z.dom[c] = g.kinds[c].empty; }
            z.nodes = vec![((x, y), true)];
            if powered(r, g, &z) { all.push(z); }
        }
    }
    all.into_iter().min_by_key(|x| cost(r, g, x))
}
fn powered(r: &Recipe, g: &Geo, p: &Part) -> bool { links(&p.nodes, &users(r, g, p)).is_some() }
/// The laser links of each node, the first one's to the second included; None if something is out of reach. Range from the
/// node's middle to the other's edge, 6 and 15 tiles; 10 and 15 links, one of the first node's is the grid's.
pub fn links(nodes: &[((i32, i32), bool)], users: &[((i32, i32), i32)]) -> Option<Vec<Vec<(i32, i32)>>> {
    // distances between edges and, across, how much two squares share
    let gap = |a: i32, s: i32, b: i32, t: i32| (b - a - s).max(a - b - t);
    let apart = |((x, y), s): ((i32, i32), i32), ((u, v), t): ((i32, i32), i32)| (gap(x, s, u, t), gap(y, s, v, t));
    let touch = |a, b| { let (x, y) = apart(a, b); x.max(y) == 0 && x.min(y) < 0 };
    // a circle about the middle of the node has to overlap the other's square (PowerNode.java:199-218); in half tiles
    let near = |((x, y), s): ((i32, i32), i32), ((u, v), t): ((i32, i32), i32), range: i32| {
        let far = |a: i32, s: i32, b: i32, t: i32| (2 * b - (2 * a + s)).max(2 * a + s - 2 * (b + t)).max(0);
        let (dx, dy) = (far(x, s, u, t), far(y, s, v, t));
        dx * dx + dy * dy < 4 * range * range
    };
    let square = |n: &((i32, i32), bool)| (n.0, if n.1 { 2 } else { 1 });
    let mut out = vec![vec![]; nodes.len()];
    let room = |i: usize| if nodes[i].1 { 15 } else { 10 } - 1;
    if nodes.is_empty() { return None; }
    let mut joint = None;
    if nodes.len() == 2 && !touch(square(&nodes[0]), square(&nodes[1])) {
        if near(square(&nodes[0]), square(&nodes[1]), 6) { out[0].push(nodes[1].0); } else {
            // joined through something that both power
            let by = |i: usize, u| if touch(square(&nodes[i]), u) { Some(false) } else { near(square(&nodes[i]), u, 6).then_some(true) };
            let &u = users.iter().find(|&&u| by(0, u).is_some() && by(1, u).is_some())?;
            joint = Some(u.0);
            for i in 0..2 { if by(i, u) == Some(true) { out[i].push(u.0); } }
        }
    }
    'user: for &u in users {
        if joint == Some(u.0) || nodes.iter().any(|n| touch(square(n), u)) { continue; }
        for i in 0..nodes.len() { if out[i].len() < room(i) && near(square(&nodes[i]), u, if nodes[i].1 { 15 } else { 6 }) { out[i].push(u.0); continue 'user; } }
        return None;
    }
    Some(out)
}
/// What needs power: lower left tile and size.
pub fn users(r: &Recipe, g: &Geo, p: &Part) -> Vec<((i32, i32), i32)> {
    let mut v = vec![];
    if r.power { v.extend(g.machines.iter().map(|&m| (m, r.size))); }
    for c in 0..g.cells.len() { if matches!(known(g, p, c), Some(T::Span(true, to)) if to != NONE) { v.push((g.cells[c], 1)); } }
    v
}
pub fn cost(r: &Recipe, g: &Geo, p: &Part) -> u32 { r.cost * g.machines.len() as u32 + 8 * g.dists.len() as u32 + (0..g.cells.len()).map(|c| known(g, p, c).unwrap().cost()).sum::<u32>() + g.oil.as_ref().map_or(0, |n| n.cost) + 18 * p.nodes.iter().filter(|n| n.1).count() as u32 }

const SIDES: [&str; 4] = ["east", "north", "west", "south"];
/// `p` must be finished; `order` as in Setup; w: product a second.
pub fn json(r: &Recipe, g: &Geo, p: &Part, order: &[u8], name: &str, w: f64) -> String {
    let (nm, nd) = (g.machines.len(), g.dists.len());
    let us = users(r, g, p);
    let own = links(&p.nodes, &us).unwrap_or_default();
    let node = p.nodes.first().map(|n| n.0);
    let laser = |at: (i32, i32)| p.nodes.iter().position(|n| n.0 == at).map_or(String::new(), |i| own[i].iter().map(|(a, b)| format!("[{a},{b}]")).collect::<Vec<_>>().join(","));
    let mut tiles = vec![];
    for &i in order {
        let i = i as usize;
        if i < nm { let m = g.machines[i]; tiles.push(format!("{{\"block\":\"{}\",\"x\":{},\"y\":{},\"rot\":0}}", r.machine, m.0, m.1)); continue; }
        if i < nm + nd { let m = g.dists[i - nm]; tiles.push(format!("{{\"block\":\"distributor\",\"x\":{},\"y\":{},\"rot\":0}}", m.0, m.1)); continue; }
        let c = i - nm - nd;
        let (x, y) = g.cells[c];
        let (name, rot, more) = match known(g, p, c).unwrap() {
            T::Empty => continue,
            T::Node => ("power-node", 0, format!(",\"links\":[{}]", laser((x, y)))),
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
    if let Some(net) = &g.oil {
        for &(c, k) in &net.blocks {
            let (x, y) = (c as i32 % g.w, c as i32 / g.w);
            let more = match k { crate::net::K::PipeBridge(t) => t.map_or(",\"to\":null".into(), |t| format!(",\"to\":[{},{}]", t as i32 % g.w, t as i32 / g.w)), _ => String::new() };
            tiles.push(format!("{{\"block\":\"{}\",\"x\":{x},\"y\":{y},\"rot\":{}{more}}}", k.block().name(), k.rot()));
        }
    }
    for &((x, y), large) in &p.nodes { if large { tiles.push(format!("{{\"block\":\"power-node-large\",\"x\":{x},\"y\":{y},\"rot\":0,\"links\":[{}]}}", laser((x, y)))); } }
    let mut ins: Vec<String> = p.ports.iter().enumerate().map(|(i, &o)| { let (_, d, (x, y)) = g.outer[o as usize]; format!("{{\"item\":\"{}\",\"x\":{x},\"y\":{y},\"from\":\"{}\",\"rate\":{:.6}}}", r.items[r.inputs[i] as usize], SIDES[d as usize], r.use_of(r.inputs[i], w)) }).collect();
    if let (Some(net), Some((liquid, rate))) = (&g.oil, &r.liquid) {
        let (c, side) = net.ports[0];
        ins.push(format!("{{\"item\":\"{liquid}\",\"x\":{},\"y\":{},\"from\":\"{}\",\"rate\":{}}}", c as i32 % g.w, c as i32 / g.w, SIDES[side], rate * nm as f64 * 1.05));
    }
    let outs: Vec<String> = (0..g.outer.len()).filter(|i| p.yes >> i & 1 == 1).map(|i| { let (_, d, (x, y)) = g.outer[i]; format!("{{\"x\":{x},\"y\":{y},\"side\":\"{}\"}}", SIDES[d as usize]) }).collect();
    format!("{{\n  \"name\": \"{name}\",\n  \"tiles\": [\n    {}\n  ],\n  \"inlets\": [{}],\n  \"outlets\": [{}],\n  \"nodes\": [{}],\n  \"want\": {w}\n}}\n", tiles.join(",\n    "), ins.join(", "), outs.join(", "), node.map_or(String::new(), |n: (i32, i32)| format!("[{},{}]", n.0, n.1)))
}
fn item(r: &Recipe, i: u8) -> String { if i == NONE { String::new() } else { format!(",\"item\":\"{}\"", r.items[i as usize]) } }
