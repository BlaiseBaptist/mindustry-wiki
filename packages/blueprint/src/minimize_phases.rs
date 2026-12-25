//! `minimizePhases(lay, maxPortRate)`: downgrade phase conveyors that a bridge chain can carry
//! (gen/blueprint.js ~4925–5302).

use std::collections::{HashMap, HashSet};

use serde_json::Value;

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, DIRS, PHASE, RANGE, SERPULO_BRIDGE, SIDES};
use crate::fixtures::{arg, arg_or_default, encode};
use crate::js;
use crate::registry::Outcome;
use crate::shared::{belt_for, tag_rate};
use crate::types::{Config, Lay, Pt, Tile};

const PASSIVE_RELAY_NEIGHBORS: &[&str] = &[
    "power-node",
    "power-node-large",
    "battery",
    "battery-large",
    "solar-panel",
    "solar-panel-large",
    "overdrive-projector",
    "overdrive-dome",
    "mend-projector",
    "mender",
    "conduit",
    "pulse-conduit",
    "plated-conduit",
    "liquid-router",
    "liquid-junction",
    "liquid-container",
    "liquid-tank",
    "bridge-conduit",
    "phase-conduit",
    "water-extractor",
    "oil-extractor",
    "mechanical-pump",
    "rotary-pump",
    "impulse-pump",
    "spore-press",
    "cryofluid-mixer",
    "combustion-generator",
    "thermal-generator",
    "steam-generator",
    "differential-generator",
    "rtg-generator",
    "thorium-reactor",
    "impact-reactor",
    "ground-factory",
    "air-factory",
    "naval-factory",
    "additive-reconstructor",
    "multiplicative-reconstructor",
    "exponential-reconstructor",
    "tetrative-reconstructor",
    "payload-conveyor",
    "payload-router",
    "container",
    "vault",
];

const BELT_BLOCKS: &[&str] = &[
    "conveyor",
    "titanium-conveyor",
    "armored-conveyor",
    "plastanium-conveyor",
];

/// `sides.indexOf(side)` (`None` for -1).
fn side_idx(side: Option<&str>) -> Option<usize> {
    let s = side?;
    SIDES.iter().position(|n| *n == s)
}

/// `step([x, y], d, k)`.
fn step(p: Pt, d: usize, k: i32) -> Pt {
    [p[0] + DIRS[d][0] * k, p[1] + DIRS[d][1] * k]
}

fn is_power_node(t: &Tile) -> bool {
    t.block == "power-node" || t.block == "power-node-large"
}

/// An item inlet registered against its origin tile (`itemPorts`); `res`/`idx` locate the live
/// port object in `lay.ports.items` (the JS mutates `p.block` through the shared object).
#[derive(Clone)]
struct ItemPort {
    res: usize,
    idx: usize,
    at: Pt,
    rate: f64,
    from: Option<usize>,
}

/// An outlet registered against its origin tile (`outPorts`).
struct OutPort {
    at: Pt,
    side: Option<usize>,
    rate: f64,
    is_excess: bool,
}

struct Grid {
    width: i32,
    height: i32,
    origin: HashMap<Pt, usize>,
    occ: HashMap<Pt, usize>,
    reserved: HashSet<Pt>,
}

impl Grid {
    fn in_bounds(&self, p: Pt) -> bool {
        p[0] >= 0 && p[0] < self.width && p[1] >= 0 && p[1] < self.height
    }

    fn neighbors_safe(&self, tiles: &[Tile], p: Pt, u: usize, v: usize) -> bool {
        !DIRS.iter().any(|[dx, dy]| {
            let Some(&n) = self.occ.get(&[p[0] + dx, p[1] + dy]) else {
                return false;
            };
            if n == u || n == v {
                return false;
            }
            let nt = &tiles[n];
            if PASSIVE_RELAY_NEIGHBORS.contains(&nt.block.as_str()) {
                return false;
            }
            if (nt.block == SERPULO_BRIDGE || nt.block == PHASE) && nt.point().is_some() {
                return false;
            }
            if BELT_BLOCKS.contains(&nt.block.as_str()) {
                let [bdx, bdy] = DIRS[nt.rot as usize];
                if nt.x + bdx != p[0] || nt.y + bdy != p[1] {
                    return false;
                }
            }
            true
        })
    }

    fn safe_cell(&self, tiles: &[Tile], p: Pt, u: usize, v: usize, local_occ: &HashSet<Pt>) -> bool {
        if !self.in_bounds(p) || self.occ.contains_key(&p) || local_occ.contains(&p) || self.reserved.contains(&p) {
            return false;
        }
        self.neighbors_safe(tiles, p, u, v)
    }
}

/// `reachNode(nx, ny, b, range)` with `b = {x, y, size}`.
fn reach_node(nx: i32, ny: i32, bx: i32, by: i32, size: i32, range: f64) -> bool {
    let sz = size as f64;
    let o = (sz - 1.0) / 2.0 - ((sz - 1.0) / 2.0).floor();
    let h = sz / 2.0;
    let dx = js::max2(0.0, ((nx as f64) - (bx as f64 + o)).abs() - h);
    let dy = js::max2(0.0, ((ny as f64) - (by as f64 + o)).abs() - h);
    dx * dx + dy * dy <= range * range
}

#[allow(clippy::too_many_arguments)]
fn find_power_move(
    g: &Grid,
    tiles: &[Tile],
    pn: usize,
    comp_set: &HashSet<usize>,
    local_occ: &HashSet<Pt>,
    extra_blocked: &HashSet<Pt>,
) -> Option<Pt> {
    let p = &tiles[pn];
    let mut out_targets: Vec<usize> = Vec::new();
    for [ldx, ldy] in p.links().cloned().unwrap_or_default() {
        if let Some(&tgt) = g.origin.get(&[p.x + ldx, p.y + ldy]) {
            if !comp_set.contains(&tgt) {
                out_targets.push(tgt);
            }
        }
    }
    let mut in_nodes: Vec<usize> = Vec::new();
    for (oi, other) in tiles.iter().enumerate() {
        if oi == pn || !is_power_node(other) {
            continue;
        }
        let Some(links) = other.links() else { continue };
        if links
            .iter()
            .any(|[ldx, ldy]| other.x + ldx == p.x && other.y + ldy == p.y)
        {
            in_nodes.push(oi);
        }
    }
    let mut best: Option<Pt> = None;
    let mut best_d = f64::INFINITY;
    let range = RANGE as f64;
    let (y0, y1) = (0.max(p.y - RANGE), (g.height - 1).min(p.y + RANGE));
    for ry in y0..=y1 {
        let (x0, x1) = (0.max(p.x - RANGE), (g.width - 1).min(p.x + RANGE));
        for rx in x0..=x1 {
            let rk = [rx, ry];
            if g.occ.contains_key(&rk)
                || local_occ.contains(&rk)
                || g.reserved.contains(&rk)
                || extra_blocked.contains(&rk)
            {
                continue;
            }
            let d = ((rx - p.x).abs() + (ry - p.y).abs()) as f64;
            if d >= best_d {
                continue;
            }
            if !out_targets.iter().all(|&b| {
                let bt = &tiles[b];
                reach_node(rx, ry, bt.x, bt.y, bt.size, range)
            }) {
                continue;
            }
            if !in_nodes.iter().all(|&o| {
                let ot = &tiles[o];
                reach_node(
                    ot.x,
                    ot.y,
                    rx,
                    ry,
                    1,
                    if ot.block == "power-node-large" { 14.5 } else { range },
                )
            }) {
                continue;
            }
            best = Some([rx, ry]);
            best_d = d;
        }
    }
    best
}

struct Split {
    u: usize,
    v: usize,
    mids: Vec<Pt>,
}

type Move = (usize, Pt);

/// `minimizePhases(lay, maxPortRate = BUS_MAX)`: mutates `lay` in place (tiles, ports, `phase`).
/// The JS also returns `lay`; callers here just keep using their `&mut Lay`.
pub fn minimize_phases(lay: &mut Lay, max_port_rate: f64) {
    if lay.tiles.is_empty() || lay.ports.erekir() {
        return;
    }
    let mut g = Grid {
        width: lay.width,
        height: lay.height,
        origin: HashMap::new(),
        occ: HashMap::new(),
        reserved: HashSet::new(),
    };
    for (i, t) in lay.tiles.iter().enumerate() {
        g.origin.insert([t.x, t.y], i);
        let sz = t.size;
        let off = js::floor_div(sz - 1, 2);
        for dx in 0..sz {
            for dy in 0..sz {
                g.occ.insert([t.x + dx - off, t.y + dy - off], i);
            }
        }
    }
    let mut item_ports: HashMap<usize, Vec<ItemPort>> = HashMap::new();
    let mut out_ports: HashMap<usize, Vec<OutPort>> = HashMap::new();
    {
        let ports = &lay.ports;
        let tiles = &lay.tiles;
        for (ri, ps) in ports.items.values().enumerate() {
            for (pi, p) in ps.iter().enumerate() {
                let fd = side_idx(Some(&p.from));
                if let Some(&t) = g.origin.get(&p.at) {
                    item_ports.entry(t).or_default().push(ItemPort {
                        res: ri,
                        idx: pi,
                        at: p.at,
                        rate: p.rate,
                        from: fd,
                    });
                }
                if let Some(fd) = fd {
                    g.reserved.insert(step(p.at, fd, 1));
                }
            }
        }
        for ps in ports.liquids.values() {
            for p in ps {
                if let Some(fd) = side_idx(Some(&p.from)) {
                    g.reserved.insert(step(p.at, fd, 1));
                }
            }
        }
        let mut register_out =
            |g: &mut Grid, at: Pt, side: Option<&str>, kind: Option<&str>, mark: Option<Pt>, rate: f64| {
                let sd = side_idx(side);
                if let Some(&t) = g.origin.get(&at) {
                    out_ports.entry(t).or_default().push(OutPort {
                        at,
                        side: sd,
                        rate,
                        is_excess: false,
                    });
                }
                if kind == Some("unit") {
                    // JS quirk: an unknown side gives `dirs[-1]`, which throws in the JS; unreachable.
                    if let Some(d) = sd {
                        let sz = g.occ.get(&at).map(|&i| tiles[i].size).unwrap_or(1);
                        let lo = -3.min(js::floor_div(sz - 1, 2));
                        let hi = 3.min(js::floor_div(sz, 2));
                        for i in 1..=4 {
                            for w in lo..=hi {
                                let c = step(step(mark.unwrap_or(at), d, i), (d + 1) % 4, w);
                                g.reserved.insert(c);
                            }
                        }
                    }
                } else if let Some(sd) = sd {
                    g.reserved.insert(step(at, sd, 1));
                }
            };
        for p in ports.products.values() {
            for o in p.outlets_or_self() {
                register_out(
                    &mut g,
                    o.at,
                    Some(&o.side),
                    Some(&o.kind),
                    Some(o.mark),
                    // `o.rate ?? p.rate`: rate is always present
                    o.rate,
                );
            }
        }
        // JS quirk: byproducts carry no `side`/`kind`/`rate`, so each registers `{...p, rate: BUS_MAX}`
        // with an unknown side, which later fails the "one cell outside the grid" test.
        for p in &ports.byproducts {
            register_out(&mut g, p.at, None, None, None, BUS_MAX);
        }
        let ex_list = ports.excess_list();
        for (i, &at) in ex_list.iter().enumerate() {
            let t = g.origin.get(&at).copied();
            let explicit = ports
                .excess_sides
                .as_ref()
                .and_then(|s| s.get(i))
                .or(ports.excess_side.as_ref());
            if let Some(t) = t {
                let side = match explicit {
                    Some(s) => side_idx(Some(s)),
                    None => SIDES.get(tiles[t].rot as usize).and_then(|s| side_idx(Some(s))),
                };
                out_ports.entry(t).or_default().push(OutPort {
                    at,
                    side,
                    rate: BUS_MAX_PHASE,
                    is_excess: true,
                });
            }
            let sd = match explicit {
                Some(s) => side_idx(Some(s)),
                None => {
                    let rot = t.map(|t| tiles[t].rot).unwrap_or(0);
                    SIDES.get(rot as usize).and_then(|s| side_idx(Some(s)))
                }
            };
            if let Some(sd) = sd {
                g.reserved.insert(step(at, sd, 1));
            }
        }
        if let Some(pf) = ports.power_feed {
            g.reserved.insert(pf);
        }
    }

    let phases: Vec<usize> = (0..lay.tiles.len()).filter(|&i| lay.tiles[i].block == PHASE).collect();
    if phases.is_empty() {
        return;
    }
    let mut adj: HashMap<usize, Vec<usize>> = HashMap::new();
    for &t in &phases {
        adj.entry(t).or_default();
        if let Some([px, py]) = lay.tiles[t].point() {
            let key = [lay.tiles[t].x + px, lay.tiles[t].y + py];
            if let Some(&v) = g.origin.get(&key) {
                if lay.tiles[v].block == PHASE {
                    adj.get_mut(&t).unwrap().push(v);
                    adj.entry(v).or_default().push(t);
                }
            }
        }
    }
    let mut seen: HashSet<usize> = HashSet::new();
    let mut downgraded: HashSet<Pt> = HashSet::new();

    for &seed in &phases {
        if seen.contains(&seed) {
            continue;
        }
        let mut comp = vec![seed];
        seen.insert(seed);
        let mut i = 0;
        while i < comp.len() {
            if let Some(nbs) = adj.get(&comp[i]) {
                for &nb in nbs {
                    if !seen.contains(&nb) {
                        seen.insert(nb);
                        comp.push(nb);
                    }
                }
            }
            i += 1;
        }
        let mut ok = true;
        let comp_set: HashSet<usize> = comp.iter().copied().collect();
        let mut splits: Vec<Split> = Vec::new();
        let mut local_occ: HashSet<Pt> = HashSet::new();
        let mut node_moves: Vec<Move> = Vec::new();
        let mut moved_nodes: HashSet<usize> = HashSet::new();
        let tiles: &[Tile] = &lay.tiles;
        'tiles: for &t in &comp {
            let tt = &tiles[t];
            let ip = item_ports.get(&t);
            let op = out_ports.get(&t);
            if let Some(r) = tt.bridge_rate() {
                // A run loaded right to the cap that unloads through underflow gates delivers short
                // when an inlet can push more than a bridge carries.
                let gated = r > BUS_MAX - 1e-9
                    && lay.ports.items.values().flatten().any(|p| p.rate > BUS_MAX + 1e-9)
                    && DIRS.iter().any(|[dx, dy]| {
                        g.occ
                            .get(&[tt.x + dx, tt.y + dy])
                            .is_some_and(|&n| tiles[n].block == "underflow-gate")
                    });
                if gated || r > BUS_MAX + 1e-9 {
                    ok = false;
                    break;
                }
            } else {
                if ip.is_none() && op.is_none() {
                    ok = false;
                    break;
                }
                if ip.is_some_and(|l| l.iter().any(|p| p.rate > BUS_MAX + 1e-9))
                    || op.is_some_and(|l| l.iter().any(|p| p.rate > BUS_MAX + 1e-9))
                {
                    ok = false;
                    break;
                }
            }
            for p in ip.map(|l| l.as_slice()).unwrap_or(&[]) {
                if p.rate > max_port_rate + 1e-9 {
                    ok = false;
                    break 'tiles;
                }
                let back1 = p.from.map(|fd| step(p.at, fd, 1));
                if back1.is_none_or(|b| g.in_bounds(b)) {
                    ok = false;
                    break 'tiles;
                }
            }
            for p in op.map(|l| l.as_slice()).unwrap_or(&[]) {
                if p.is_excess && tt.bridge_rate().is_none() {
                    ok = false;
                    break 'tiles;
                }
                if !p.is_excess && p.rate > BUS_MAX + 1e-9 {
                    ok = false;
                    break 'tiles;
                }
                let fwd1 = p.side.map(|sd| step(p.at, sd, 1));
                if fwd1.is_none_or(|b| g.in_bounds(b)) {
                    ok = false;
                    break 'tiles;
                }
            }
            let Some([dx, dy]) = tt.point() else { continue };
            let dist = dx.abs() + dy.abs();
            let vk = [tt.x + dx, tt.y + dy];
            let v = match g.origin.get(&vk) {
                Some(&v) if tiles[v].block == PHASE => v,
                _ => {
                    ok = false;
                    break;
                }
            };
            if dist > 12 {
                ok = false;
                break;
            }
            if dist > 4 {
                let (sx, sy) = (dx.signum(), dy.signum());
                let mut mids: Option<Vec<Pt>> = None;
                if dist <= 8 {
                    for d in 1.max(dist - 4)..=4.min(dist - 1) {
                        let cand = [tt.x + sx * d, tt.y + sy * d];
                        if g.safe_cell(tiles, cand, t, v, &local_occ) {
                            mids = Some(vec![cand]);
                            break;
                        }
                    }
                }
                if mids.is_none() {
                    'outer: for d1 in (1..=4.min(dist - 2)).rev() {
                        let c1 = [tt.x + sx * d1, tt.y + sy * d1];
                        if !g.safe_cell(tiles, c1, t, v, &local_occ) {
                            continue;
                        }
                        for d2 in (d1 + 1).max(dist - 4)..=(d1 + 4).min(dist - 1) {
                            let c2 = [tt.x + sx * d2, tt.y + sy * d2];
                            if g.safe_cell(tiles, c2, t, v, &local_occ) {
                                mids = Some(vec![c1, c2]);
                                break 'outer;
                            }
                        }
                    }
                }
                if mids.is_none() {
                    // Bounded BFS (up to 4 relays, range 1..4) around obstacles.
                    let vt = &tiles[v];
                    let keep_dir = vt.point().is_none();
                    struct Node {
                        x: i32,
                        y: i32,
                        depth: i32,
                        prev: Option<usize>,
                    }
                    let mut q = vec![Node {
                        x: tt.x,
                        y: tt.y,
                        depth: 0,
                        prev: None,
                    }];
                    let mut vis: HashSet<Pt> = HashSet::new();
                    vis.insert([tt.x, tt.y]);
                    let mut qi = 0;
                    'bfs: while qi < q.len() {
                        let (cx, cy, cdepth) = (q[qi].x, q[qi].y, q[qi].depth);
                        for [ddx, ddy] in DIRS {
                            // ItemBridge.checkAccept rejects items from the side
                            // its link points toward. A detour must not send
                            // the first hop back through its feeding gate or belt.
                            if qi == 0
                                && g.occ.get(&[cx + ddx, cy + ddy]).is_some_and(|&n| {
                                    let b = &tiles[n];
                                    matches!(b.block.as_str(), "underflow-gate" | "overflow-gate")
                                        || BELT_BLOCKS.contains(&b.block.as_str())
                                            && DIRS[b.rot as usize] == [-ddx, -ddy]
                                })
                            {
                                continue;
                            }
                            for step_n in (1..=4).rev() {
                                let (nx, ny) = (cx + ddx * step_n, cy + ddy * step_n);
                                if nx == vt.x && ny == vt.y {
                                    if keep_dir && (ddx != sx || ddy != sy) {
                                        continue;
                                    }
                                    let mut path: Vec<Pt> = Vec::new();
                                    let mut p = Some(qi);
                                    while let Some(pi) = p {
                                        if q[pi].prev.is_none() {
                                            break;
                                        }
                                        path.push([q[pi].x, q[pi].y]);
                                        p = q[pi].prev;
                                    }
                                    path.reverse();
                                    mids = Some(path);
                                    break 'bfs;
                                }
                                if cdepth >= 6 {
                                    continue;
                                }
                                let nk = [nx, ny];
                                if vis.contains(&nk) || !g.safe_cell(tiles, nk, t, v, &local_occ) {
                                    continue;
                                }
                                vis.insert(nk);
                                q.push(Node {
                                    x: nx,
                                    y: ny,
                                    depth: cdepth + 1,
                                    prev: Some(qi),
                                });
                            }
                        }
                        qi += 1;
                    }
                }
                if mids.is_none() {
                    // Last resort: a straight-line 1-relay or 2-relay split that only needs a 1x1
                    // power-node relocated.
                    let try_cell_with_move =
                        |cand: Pt,
                         extra_blocked: &HashSet<Pt>,
                         local_occ: &HashSet<Pt>,
                         moved_nodes: &HashSet<usize>| {
                            // Some(None) = ok without a move, Some(Some(m)) = ok with a move, None = not ok.
                            if g.safe_cell(tiles, cand, t, v, local_occ) {
                                return Some(None);
                            }
                            if !g.in_bounds(cand)
                                || local_occ.contains(&cand)
                                || g.reserved.contains(&cand)
                                || !g.neighbors_safe(tiles, cand, t, v)
                            {
                                return None;
                            }
                            let o = *g.occ.get(&cand)?;
                            if tiles[o].block != "power-node" || moved_nodes.contains(&o) {
                                return None;
                            }
                            let dest = find_power_move(&g, tiles, o, &comp_set, local_occ, extra_blocked)?;
                            Some(Some((o, dest)))
                        };
                    if dist <= 8 {
                        for d in 1.max(dist - 4)..=4.min(dist - 1) {
                            let cand = [tt.x + sx * d, tt.y + sy * d];
                            let blocked: HashSet<Pt> = [cand].into_iter().collect();
                            if let Some(mv) = try_cell_with_move(cand, &blocked, &local_occ, &moved_nodes) {
                                mids = Some(vec![cand]);
                                if let Some(mv) = mv {
                                    node_moves.push(mv);
                                    moved_nodes.insert(mv.0);
                                    local_occ.insert(mv.1);
                                }
                                break;
                            }
                        }
                    }
                    if mids.is_none() {
                        'outer2: for d1 in (1..=4.min(dist - 2)).rev() {
                            let c1 = [tt.x + sx * d1, tt.y + sy * d1];
                            let blocked1: HashSet<Pt> = [c1].into_iter().collect();
                            let Some(r1) = try_cell_with_move(c1, &blocked1, &local_occ, &moved_nodes) else {
                                continue;
                            };
                            let mut blk: HashSet<Pt> = [c1].into_iter().collect();
                            if let Some(m1) = r1 {
                                blk.insert(m1.1);
                                moved_nodes.insert(m1.0);
                            }
                            for d2 in (d1 + 1).max(dist - 4)..=(d1 + 4).min(dist - 1) {
                                let c2 = [tt.x + sx * d2, tt.y + sy * d2];
                                blk.insert(c2);
                                if let Some(r2) = try_cell_with_move(c2, &blk, &local_occ, &moved_nodes) {
                                    mids = Some(vec![c1, c2]);
                                    if let Some(m1) = r1 {
                                        node_moves.push(m1);
                                        local_occ.insert(m1.1);
                                    }
                                    if let Some(m2) = r2 {
                                        node_moves.push(m2);
                                        moved_nodes.insert(m2.0);
                                        local_occ.insert(m2.1);
                                    }
                                    break 'outer2;
                                }
                                blk.remove(&c2);
                            }
                            if let Some(m1) = r1 {
                                moved_nodes.remove(&m1.0);
                            }
                        }
                    }
                }
                let Some(mids) = mids else {
                    ok = false;
                    break;
                };
                for m in &mids {
                    local_occ.insert(*m);
                }
                splits.push(Split { u: t, v, mids });
            }
        }
        if !ok {
            continue;
        }
        for (pn, [rx, ry]) in node_moves {
            let (old_x, old_y) = (lay.tiles[pn].x, lay.tiles[pn].y);
            g.occ.remove(&[old_x, old_y]);
            g.origin.remove(&[old_x, old_y]);
            if let Some(links) = lay.tiles[pn].config.as_mut().and_then(|c| c.links.as_mut()) {
                *links = links
                    .iter()
                    .map(|[ldx, ldy]| [old_x + ldx - rx, old_y + ldy - ry])
                    .collect();
            }
            for (oi, other) in lay.tiles.iter_mut().enumerate() {
                if oi == pn || !is_power_node(other) {
                    continue;
                }
                let (ox, oy) = (other.x, other.y);
                let Some(links) = other.config.as_mut().and_then(|c| c.links.as_mut()) else {
                    continue;
                };
                *links = links
                    .iter()
                    .map(|[ldx, ldy]| {
                        if ox + ldx == old_x && oy + ldy == old_y {
                            [rx - ox, ry - oy]
                        } else {
                            [*ldx, *ldy]
                        }
                    })
                    .collect();
            }
            lay.tiles[pn].x = rx;
            lay.tiles[pn].y = ry;
            g.occ.insert([rx, ry], pn);
            g.origin.insert([rx, ry], pn);
            if lay.ports.node == Some([old_x, old_y]) {
                lay.ports.node = Some([rx, ry]);
            }
        }
        for s in &splits {
            let (vx, vy) = (lay.tiles[s.v].x, lay.tiles[s.v].y);
            let mut pts = s.mids.clone();
            pts.push([vx, vy]);
            let (ux, uy) = (lay.tiles[s.u].x, lay.tiles[s.u].y);
            lay.tiles[s.u].config = Some(Config {
                point: Some([pts[0][0] - ux, pts[0][1] - uy]),
                ..Default::default()
            });
            for i in 0..s.mids.len() {
                let [mx, my] = s.mids[i];
                let [nx, ny] = pts[i + 1];
                let (sdx, sdy) = (js::sign((nx - mx) as f64), js::sign((ny - my) as f64));
                let rot = DIRS
                    .iter()
                    .position(|[ddx, ddy]| *ddx as f64 == sdx && *ddy as f64 == sdy)
                    .map(|r| r as i32)
                    .unwrap_or(-1);
                let mut relay = Tile::new(SERPULO_BRIDGE, mx, my, rot, 1);
                relay.config = Some(Config {
                    point: Some([nx - mx, ny - my]),
                    ..Default::default()
                });
                tag_rate(&mut relay, lay.tiles[s.u].bridge_rate());
                // Appended now rather than after the passes; the relays are never PHASE blocks, so
                // the later tile scans skip them, and they still land after every original tile.
                let ri = lay.tiles.len();
                lay.tiles.push(relay);
                g.occ.insert([mx, my], ri);
            }
        }
        for &t in &comp {
            lay.tiles[t].block = SERPULO_BRIDGE.to_string();
            downgraded.insert([lay.tiles[t].x, lay.tiles[t].y]);
            for p in item_ports.get(&t).cloned().unwrap_or_default() {
                lay.ports.items.get_index_mut(p.res).unwrap().1[p.idx].block = SERPULO_BRIDGE.to_string();
            }
        }
    }

    // Pass 2: Convert head-of-chain <= BUS_MAX phase-conveyors with a distance-1 link into belts.
    // Pass 3: Remove strictly redundant collinear pass-through phase-conveyors (u -> m -> v, dist <= 12).
    let mut removed: HashSet<usize> = HashSet::new();
    let mut changed_pass = true;
    while changed_pass {
        changed_pass = false;
        let mut in_deg: HashMap<usize, i32> = HashMap::new();
        let mut in_src: HashMap<usize, usize> = HashMap::new();
        for (ti, t) in lay.tiles.iter().enumerate() {
            if t.block != PHASE || removed.contains(&ti) {
                continue;
            }
            let Some([px, py]) = t.point() else { continue };
            if let Some(&v) = g.origin.get(&[t.x + px, t.y + py]) {
                if lay.tiles[v].block == PHASE && !removed.contains(&v) {
                    *in_deg.entry(v).or_insert(0) += 1;
                    in_src.insert(v, ti);
                }
            }
        }
        // Pass 2: head-of-chain dist-1 <= BUS_MAX -> beltFor(r)
        for ti in 0..lay.tiles.len() {
            let t = &lay.tiles[ti];
            if t.block != PHASE || removed.contains(&ti) {
                continue;
            }
            let Some([dx, dy]) = t.point() else { continue };
            if in_deg.get(&ti).copied().unwrap_or(0) > 0 {
                continue;
            }
            let Some(r) = t.bridge_rate() else { continue };
            if r > BUS_MAX + 1e-9 {
                continue;
            }
            if dx.abs() + dy.abs() != 1 {
                continue;
            }
            let Some(&v) = g.origin.get(&[t.x + dx, t.y + dy]) else {
                continue;
            };
            if removed.contains(&v) {
                continue;
            }
            let vt = &lay.tiles[v];
            // A linked sender can enter a bridge from its outgoing side;
            // a belt cannot. Keep the link when the route doubles back.
            if vt.point().is_some_and(|[x, y]| [x.signum(), y.signum()] == [-dx, -dy]) {
                continue;
            }
            if !((vt.block == PHASE && vt.point().is_some()) || BELT_BLOCKS.contains(&vt.block.as_str())) {
                continue;
            }
            if out_ports.contains_key(&ti) {
                continue;
            }
            let ips = item_ports.get(&ti).cloned().unwrap_or_default();
            if !ips.is_empty() && max_port_rate < BUS_MAX - 1e-9 {
                continue;
            }
            if ips.iter().any(|p| {
                if p.rate > max_port_rate + 1e-9 {
                    return true;
                }
                let back1 = p.from.map(|fd| step(p.at, fd, 1));
                back1.is_none_or(|b| g.in_bounds(b))
            }) {
                continue;
            }
            let Some(rot) = DIRS.iter().position(|[ddx, ddy]| *ddx == dx && *ddy == dy) else {
                continue;
            };
            // Do not turn a phase-conveyor into a belt when it merges multiple streams
            // (e.g. a back belt plus a side belt): Mindustry belts drop below full
            // capacity on side-merges under heavy traffic.
            let feeder_count = (1..=3)
                .filter(|&k| {
                    let sd = (rot + k) % 4;
                    if ips.iter().any(|p| p.from == Some(sd)) {
                        return true;
                    }
                    let nb_pos = step([t.x, t.y], sd, 1);
                    let Some(&ni) = g.occ.get(&nb_pos) else {
                        return false;
                    };
                    if removed.contains(&ni) {
                        return false;
                    }
                    let nt = &lay.tiles[ni];
                    let into = (sd + 2) % 4;
                    if BELT_BLOCKS.contains(&nt.block.as_str()) {
                        return nt.rot == into as i32;
                    }
                    if nt.block == SERPULO_BRIDGE || nt.block == PHASE {
                        return nt.point().is_none_or(|p| [nt.x + p[0], nt.y + p[1]] == [t.x, t.y]);
                    }
                    !PASSIVE_RELAY_NEIGHBORS.contains(&nt.block.as_str())
                })
                .count();
            if feeder_count > 1 {
                continue;
            }
            let block = belt_for(r).to_string();
            let t = &mut lay.tiles[ti];
            t.block = block.clone();
            t.rot = rot as i32;
            t.config = None;
            downgraded.insert([t.x, t.y]);
            for p in &ips {
                lay.ports.items.get_index_mut(p.res).unwrap().1[p.idx].block = block.clone();
            }
            changed_pass = true;
        }
        // Pass 3: collinear redundant pass-through phase-conveyor u -> m -> v (dist <= 12)
        for mi in 0..lay.tiles.len() {
            let m = &lay.tiles[mi];
            if m.block != PHASE || removed.contains(&mi) {
                continue;
            }
            let Some([px, py]) = m.point() else { continue };
            if in_deg.get(&mi) != Some(&1) {
                continue;
            }
            if item_ports.contains_key(&mi) || out_ports.contains_key(&mi) {
                continue;
            }
            if lay.ports.seeds.iter().any(|sd| sd.at[0] == m.x && sd.at[1] == m.y) {
                continue;
            }
            if lay
                .ports
                .overdrive
                .as_ref()
                .is_some_and(|od| od.feeds.iter().any(|fs| fs.iter().any(|f| f[0] == m.x && f[1] == m.y)))
            {
                continue;
            }
            let Some(&u) = in_src.get(&mi) else { continue };
            if removed.contains(&u) || lay.tiles[u].block != PHASE {
                continue;
            }
            let Some(&v) = g.origin.get(&[m.x + px, m.y + py]) else {
                continue;
            };
            if removed.contains(&v) || lay.tiles[v].block != PHASE || v == u {
                continue;
            }
            let (ut, vt) = (&lay.tiles[u], &lay.tiles[v]);
            let (dx1, dy1) = (m.x - ut.x, m.y - ut.y);
            let (dx2, dy2) = (vt.x - m.x, vt.y - m.y);
            if dx1.signum() != dx2.signum() || dy1.signum() != dy2.signum() {
                continue;
            }
            let total_dist = (vt.x - ut.x).abs() + (vt.y - ut.y).abs();
            if total_dist > 12 {
                continue;
            }
            if !g.neighbors_safe(&lay.tiles, [m.x, m.y], u, v) {
                continue;
            }
            let point = [vt.x - ut.x, vt.y - ut.y];
            let mk = [m.x, m.y];
            lay.tiles[u].config = Some(Config {
                point: Some(point),
                ..Default::default()
            });
            removed.insert(mi);
            g.occ.remove(&mk);
            g.origin.remove(&mk);
            downgraded.insert(mk);
            changed_pass = true;
            break;
        }
    }
    if !removed.is_empty() {
        let mut i = 0;
        lay.tiles.retain(|_| {
            let keep = !removed.contains(&i);
            i += 1;
            keep
        });
    }
    if downgraded.is_empty() {
        return;
    }
    for t in lay.tiles.iter_mut() {
        if is_power_node(t) {
            let (x, y) = (t.x, t.y);
            if let Some(links) = t.config.as_mut().and_then(|c| c.links.as_mut()) {
                links.retain(|[dx, dy]| !downgraded.contains(&[x + dx, y + dy]));
            }
        }
    }
    lay.ports.powered.retain(|p| !downgraded.contains(p));
    lay.phase = lay.tiles.iter().any(|t| t.block == PHASE);
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_minimize_phases(args: &[Value]) -> Result<Outcome, String> {
    let mut lay: Lay = arg(args, 0)?;
    let max: Option<f64> = arg_or_default(args, 1)?;
    minimize_phases(&mut lay, max.unwrap_or(crate::consts::BUS_MAX));
    let v = encode(&lay);
    Ok(Outcome::value(v.clone()).with_after(0, None, v))
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{Port, Ports};

    #[test]
    fn keep_link_when_receiver_points_back_past_sender() {
        let phase = |x, dx: Option<i32>, rate| {
            let mut t = Tile::new(PHASE, x, 0, 0, 1);
            t.rate = Some(rate);
            t.config = dx.map(|dx| Config {
                point: Some([dx, 0]),
                ..Default::default()
            });
            t
        };
        // The terminal also carries other traffic, so the whole chain
        // cannot be converted to ordinary bridges.
        let mut lay = Lay {
            tiles: vec![
                phase(1, Some(1), 1.),
                phase(2, Some(-2), 1.),
                phase(0, None, BUS_MAX + 1.),
            ],
            width: 3,
            height: 1,
            phase: true,
            ..Default::default()
        };
        minimize_phases(&mut lay, BUS_MAX);
        assert_eq!(lay.tiles[0].block, PHASE);
        assert_eq!(lay.tiles[0].point(), Some([1, 0]));
    }

    #[test]
    fn keep_phase_on_a_run_loaded_to_the_bridge_cap() {
        let phase = |x, dx: Option<i32>| {
            let mut t = Tile::new(PHASE, x, 0, 0, 1);
            t.rate = Some(BUS_MAX);
            t.config = dx.map(|dx| Config {
                point: Some([dx, 0]),
                ..Default::default()
            });
            t
        };
        let mut lay = Lay {
            tiles: vec![phase(0, Some(2)), phase(2, None), Tile::new("underflow-gate", 3, 0, 0, 1)],
            width: 4,
            height: 1,
            phase: true,
            ports: Ports {
                items: [("coal".to_string(), vec![Port { rate: 2. * BUS_MAX, at: [0, 0], ..Default::default() }])].into(),
                ..Default::default()
            },
            ..Default::default()
        };
        minimize_phases(&mut lay, BUS_MAX);
        assert!(lay.tiles[..2].iter().all(|t| t.block == PHASE));
    }
}
