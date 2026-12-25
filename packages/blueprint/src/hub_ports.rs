//! Shared hub helpers (gen/blueprint.js ~4440–4925): orthogonal bridge routing, power
//! attachment, shifting, full-phase I/O consolidation, input vaults, and the nn_packer bridge
//! (called natively here instead of through WASM).
//!
//! Occupancy maps (`occ`) are cell key (`js::key`) → index into the working tile list; the JS
//! keeps the tile objects themselves, but only ever reads `block` through them.

use std::collections::hash_map::Entry;
use std::collections::{HashMap, HashSet};

use indexmap::IndexMap;
use serde_json::Value;

use crate::consts::{BELT_MAX, BUS_MAX, BUS_MAX_PHASE, DIRS, PHASE, SCHEM_MAX, SERPULO_BRIDGE, SIDES};
use crate::fixtures::{arg, arg_or_default, arg_truthy, encode, undefined};
use crate::js;
use crate::registry::Outcome;
use crate::types::{Config, Fed, InputVault, Lay, Port, Ports, ProductPort, Pt, Rates, Tile};

/// Cell key → index into the working tile list.
pub type Occ = HashMap<String, usize>;
/// A JS `Set` of cell keys (membership only).
pub type Keys = HashSet<String>;

/// `{x0, y0, x1, y1}` inclusive cell bounds.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct Bounds {
    pub x0: i32,
    pub y0: i32,
    pub x1: i32,
    pub y1: i32,
}

/// `sides.indexOf(side)` (-1 when absent).
pub(crate) fn side_index(side: &str) -> i32 {
    SIDES.iter().position(|s| *s == side).map_or(-1, |i| i as i32)
}

/// `dirs[d]` for a known-valid direction.
pub(crate) fn dir(d: i32) -> Pt {
    DIRS[d as usize]
}

/// `dirs[d]` where the JS would throw on `-1` (destructuring `undefined`).
fn dir_or_throw(d: i32) -> Result<Pt, String> {
    if (0..4).contains(&d) {
        Ok(DIRS[d as usize])
    } else {
        Err("undefined is not iterable (cannot read property Symbol(Symbol.iterator))".into())
    }
}

/// `Math.floor((s - 1) / 2)`.
fn lo_s(s: i32) -> i32 {
    js::lo(s)
}

/// Every cell of a tile's footprint, in the JS order (`dx` outer, `dy` inner).
pub(crate) fn footprint(t: &Tile) -> Vec<(i32, i32)> {
    let off = lo_s(t.size);
    let mut v = Vec::with_capacity((t.size * t.size).max(0) as usize);
    for dx in 0..t.size {
        for dy in 0..t.size {
            v.push((t.x + dx - off, t.y + dy - off));
        }
    }
    v
}

/// `t.config?.links ? { links: copy } : t.config ? { ...t.config } : null`.
pub(crate) fn copy_config(t: &Tile) -> Option<Config> {
    match &t.config {
        Some(c) if c.links.is_some() => Some(Config {
            links: c.links.clone(),
            ..Default::default()
        }),
        other => other.clone(),
    }
}

/// `/power-node/.test(block)`.
fn has_power_node(block: &str) -> bool {
    block.contains("power-node")
}

/// `/^power-node/.test(block)`.
fn starts_power_node(block: &str) -> bool {
    block.starts_with("power-node")
}

fn hyp(x: i32, y: i32) -> f64 {
    js::hypot2(x as f64, y as f64)
}

/// `routeOrthogonalBridge(occ, reserved, start, goal, maxD, bounds, safeCell = null, maxHops = 5,
/// forbidFirstDirs = null, forbidLastDirs = null)`: BFS over straight bridge hops; the path of
/// cells from `start` to `goal`, or `None` (`null`). Only `occ` membership matters.
pub fn route_orthogonal_bridge(
    occ: &Occ,
    reserved: &Keys,
    start: Pt,
    goal: Pt,
    max_d: i32,
    bounds: &Bounds,
    safe_cell: Option<&dyn Fn(i32, i32) -> bool>,
    max_hops: i32,
    forbid_first_dirs: Option<&[Pt]>,
    forbid_last_dirs: Option<&[Pt]>,
) -> Option<Vec<Pt>> {
    let [sx, sy] = start;
    let [gx, gy] = goal;
    let is_forbid_f =
        |dx: i32, dy: i32| forbid_first_dirs.is_some_and(|f| f.iter().any(|&[fx, fy]| fx == dx && fy == dy));
    let is_forbid_l = |px: i32, py: i32| {
        forbid_last_dirs.is_some_and(|f| {
            f.iter()
                .any(|&[fx, fy]| fx == (px - gx).signum() && fy == (py - gy).signum())
        })
    };
    let man = (gx - sx).abs() + (gy - sy).abs();
    if (sx == gx || sy == gy)
        && man >= 1
        && man <= max_d
        && !is_forbid_f((gx - sx).signum(), (gy - sy).signum())
        && !is_forbid_l(sx, sy)
    {
        return Some(vec![start, goal]);
    }
    struct Q {
        x: i32,
        y: i32,
        prev: Option<usize>,
        hops: i32,
    }
    let mut q = vec![Q {
        x: sx,
        y: sy,
        prev: None,
        hops: 0,
    }];
    let mut seen: Keys = HashSet::new();
    seen.insert(js::key(sx, sy));
    let mut i = 0;
    while i < q.len() {
        let (cx, cy, chops) = (q[i].x, q[i].y, q[i].hops);
        if chops >= max_hops {
            i += 1;
            continue;
        }
        for [dx, dy] in DIRS {
            if chops == 0 && is_forbid_f(dx, dy) {
                continue;
            }
            let mut d = max_d;
            while d >= 1 {
                let (nx, ny) = (cx + dx * d, cy + dy * d);
                d -= 1;
                if nx == gx && ny == gy {
                    if is_forbid_l(cx, cy) {
                        continue;
                    }
                    let mut path = vec![goal];
                    let mut p = Some(i);
                    while let Some(pi) = p {
                        path.push([q[pi].x, q[pi].y]);
                        p = q[pi].prev;
                    }
                    path.reverse();
                    return Some(path);
                }
                if nx < bounds.x0 || nx > bounds.x1 || ny < bounds.y0 || ny > bounds.y1 {
                    continue;
                }
                let nk = js::key(nx, ny);
                if occ.contains_key(&nk)
                    || reserved.contains(&nk)
                    || seen.contains(&nk)
                    || safe_cell.is_some_and(|f| !f(nx, ny))
                {
                    continue;
                }
                seen.insert(nk);
                q.push(Q {
                    x: nx,
                    y: ny,
                    prev: Some(i),
                    hops: chops + 1,
                });
            }
        }
        i += 1;
    }
    None
}

/// `n.config.links.push(l)`, throwing like the JS when `config` or `links` is missing.
fn push_link(t: &mut Tile, l: Pt) -> Result<(), String> {
    match &mut t.config {
        None => Err("Cannot read properties of null (reading 'links')".into()),
        Some(c) => match &mut c.links {
            None => Err("Cannot read properties of undefined (reading 'push')".into()),
            Some(ls) => {
                ls.push(l);
                Ok(())
            }
        },
    }
}

fn links_len(t: &Tile) -> usize {
    t.links().map_or(0, Vec::len)
}

/// `attachPowerTiles(tiles, occ, extraTiles, bounds, reserved = new Set(), ports = null)`: link
/// every phase conveyor among `extra_tiles` (indices into `tiles`) to a power node, adding nodes
/// (to `tiles` and `occ`) as needed; may set `ports.node`. Mutates node `config.links` in place.
/// `Err` is the TypeError the JS throws when a chosen node has no `config.links`.
pub fn attach_power_tiles(
    tiles: &mut Vec<Tile>,
    occ: &mut Occ,
    extra_tiles: &[usize],
    bounds: &Bounds,
    reserved: &Keys,
    mut ports: Option<&mut Ports>,
) -> Result<bool, String> {
    let need: Vec<usize> = extra_tiles
        .iter()
        .copied()
        .filter(|&ti| {
            let t = &tiles[ti];
            t.block == PHASE
                && !tiles.iter().any(|n| {
                    has_power_node(&n.block)
                        && n.links()
                            .is_some_and(|ls| ls.iter().any(|&[dx, dy]| n.x + dx == t.x && n.y + dy == t.y))
                })
        })
        .collect();
    if need.is_empty() {
        return Ok(true);
    }
    let fits = |n: &Tile, x: i32, y: i32| {
        let large = n.block == "power-node-large";
        let (max_n, rad) = if large { (14, 14.5) } else { (9, 5.8) };
        links_len(n) < max_n && hyp(x - n.x, y - n.y) <= rad
    };
    for wi in need {
        let (wx, wy) = (tiles[wi].x, tiles[wi].y);
        let all_nodes: Vec<usize> = (0..tiles.len()).filter(|&i| has_power_node(&tiles[i].block)).collect();
        let mut host = all_nodes.iter().copied().find(|&n| fits(&tiles[n], wx, wy));
        if host.is_none() {
            // (x, y, parent, sc)
            let mut best: Option<(i32, i32, Option<usize>, f64)> = None;
            for x in bounds.x0..=bounds.x1 {
                for y in bounds.y0..=bounds.y1 {
                    let nk = js::key(x, y);
                    if occ.contains_key(&nk) || reserved.contains(&nk) || hyp(wx - x, wy - y) > 5.8 {
                        continue;
                    }
                    let parent = if all_nodes.is_empty() {
                        None
                    } else {
                        all_nodes.iter().copied().find(|&n| fits(&tiles[n], x, y))
                    };
                    if !all_nodes.is_empty() && parent.is_none() {
                        continue;
                    }
                    let sc = hyp(wx - x, wy - y) + parent.map_or(0.0, |p| hyp(tiles[p].x - x, tiles[p].y - y));
                    if best.is_none_or(|b| sc < b.3) {
                        best = Some((x, y, parent, sc));
                    }
                }
            }
            let Some((bx, by, parent, _)) = best else {
                return Ok(false);
            };
            let mut h = Tile::new("power-node", bx, by, 0, 1);
            h.config = Some(Config {
                links: Some(vec![]),
                ..Default::default()
            });
            if let Some(p) = parent {
                let (px, py) = (tiles[p].x, tiles[p].y);
                push_link(&mut tiles[p], [bx - px, by - py])?;
                push_link(&mut h, [px - bx, py - by])?;
            } else if let Some(ports) = ports.as_deref_mut() {
                if ports.node.is_none() {
                    ports.node = Some([bx, by]);
                }
            }
            tiles.push(h);
            occ.insert(js::key(bx, by), tiles.len() - 1);
            host = Some(tiles.len() - 1);
        }
        let h = host.unwrap();
        let (hx, hy) = (tiles[h].x, tiles[h].y);
        push_link(&mut tiles[h], [wx - hx, wy - hy])?;
    }
    Ok(true)
}

/// `shiftLayoutAndPorts(lay, dx, dy)`: move every tile and port in place.
/// JS quirk: seeds' `craftAt` is not moved.
pub fn shift_layout_and_ports(lay: &mut Lay, dx: i32, dy: i32) {
    if dx == 0 && dy == 0 {
        return;
    }
    for t in &mut lay.tiles {
        t.x += dx;
        t.y += dy;
    }
    shift_ports(&mut lay.ports, dx, dy);
}

fn shift_ports(p: &mut Ports, dx: i32, dy: i32) {
    let sh = |p: Pt| -> Pt { [p[0] + dx, p[1] + dy] };
    for ps in p.items.values_mut().chain(p.liquids.values_mut()) {
        for q in ps {
            q.at = sh(q.at);
        }
    }
    for pr in p.products.values_mut() {
        shift_product(pr, dx, dy);
    }
    shift_shared_lists(p, dx, dy);
    p.excess = p.excess.map(sh);
    if let Some(e) = &mut p.excesses {
        *e = e.iter().map(|&q| sh(q)).collect();
    }
    p.node = p.node.map(sh);
    p.power_feed = p.power_feed.map(sh);
    p.powered = p.powered.iter().map(|&q| sh(q)).collect();
}

fn shift_product(pr: &mut ProductPort, dx: i32, dy: i32) {
    let sh = |p: Pt| -> Pt { [p[0] + dx, p[1] + dy] };
    pr.at = sh(pr.at);
    pr.mark = sh(pr.mark);
    if let Some(os) = &mut pr.outlets {
        for o in os {
            o.at = sh(o.at);
            o.mark = sh(o.mark);
        }
    }
}

/// The nested port objects a `{ ...ports }` copy shares with the original, whose `at` the shift
/// rewrites in place: byproducts, seeds, input vaults and the overdrive object.
fn shift_shared_lists(p: &mut Ports, dx: i32, dy: i32) {
    let sh = |p: Pt| -> Pt { [p[0] + dx, p[1] + dy] };
    for bp in &mut p.byproducts {
        bp.at = sh(bp.at);
    }
    for sd in &mut p.seeds {
        sd.at = sh(sd.at);
    }
    for iv in p.input_vaults.iter_mut().flatten() {
        iv.at = sh(iv.at);
    }
    if let Some(od) = &mut p.overdrive {
        od.at = od.at.iter().map(|&q| sh(q)).collect();
        od.targets = od.targets.iter().map(|&q| sh(q)).collect();
        od.feeds = od.feeds.iter().map(|fs| fs.iter().map(|&q| sh(q)).collect()).collect();
    }
}

/// `binGroups(list)`: greedy bins of ports (nearest first) up to a phase conveyor's capacity.
fn bin_groups(list: &[(Pt, f64)]) -> Vec<Vec<usize>> {
    let mut rem: Vec<usize> = (0..list.len()).collect();
    rem.sort_by_key(|&i| (list[i].0[1], list[i].0[0]));
    let mut bins = vec![];
    while !rem.is_empty() {
        let cur = rem.remove(0);
        let mut g = vec![cur];
        let mut tot = list[cur].1;
        loop {
            let (mut best_j, mut best_d) = (None, f64::INFINITY);
            for (j, &r) in rem.iter().enumerate() {
                if tot + list[r].1 <= BUS_MAX_PHASE + 1e-9 {
                    let d = js::hypot2(
                        (list[r].0[0] - list[cur].0[0]) as f64,
                        (list[r].0[1] - list[cur].0[1]) as f64,
                    );
                    if d < best_d {
                        best_d = d;
                        best_j = Some(j);
                    }
                }
            }
            let Some(j) = best_j else { break };
            tot += list[rem[j]].1;
            g.push(rem.remove(j));
        }
        bins.push(g);
    }
    bins
}

fn belt_pick(speed: f64) -> &'static str {
    if speed <= BELT_MAX {
        "conveyor"
    } else {
        "titanium-conveyor"
    }
}

/// Which object of `cand.ports.products` an output port is (the JS reuses them by reference).
#[derive(Clone, Debug)]
enum ProdOrigin {
    /// `cand.ports.products[prod]` itself.
    Top(String),
    /// `cand.ports.products[prod].outlets[i]`.
    Outlet(String, usize),
}

fn bridge_tile(block: &str, x: i32, y: i32, point: Option<Pt>) -> Tile {
    let mut t = Tile::new(block, x, y, 0, 1);
    t.config = point.map(|p| Config {
        point: Some(p),
        ..Default::default()
    });
    t
}

thread_local! {
    /// Set for `factory`'s second pass, after the first produced a hand-off that cannot deliver.
    pub(crate) static STRICT: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// `consolidateHubPorts(cand)`: merge partial inlets/outlets of a hub candidate into full-phase
/// ports. Returns either `cand` itself (cloned here) or a new layout.
///
/// JS quirk: the new layout's ports are `{ ...cand.ports, ... }` and reuse cand's unmerged item
/// and product port objects, so shifting the new layout also shifts those objects (and cand's
/// liquids, byproducts, seeds, input vaults and overdrive) inside `cand`, even when the final
/// clearance re-check then returns `cand`. That mutation is mirrored here.
/// `Err` is a TypeError the JS would throw (a port without a side, a power node without links).
pub fn consolidate_hub_ports(cand: &mut Lay) -> Result<Lay, String> {
    let items_in = cand.ports.items.clone();
    let prods_in = cand.ports.products.clone();
    let item_list = |ps: &[Port]| ps.iter().map(|p| (p.at, p.rate)).collect::<Vec<_>>();
    let prod_list = |p: &ProductPort| p.outlets_or_self().iter().map(|o| (o.at, o.rate)).collect::<Vec<_>>();
    let needs_in = items_in
        .values()
        .any(|ps| ps.len() >= 2 && bin_groups(&item_list(ps)).iter().any(|g| g.len() >= 2));
    let needs_out = prods_in.values().any(|p| {
        let l = prod_list(p);
        l.len() >= 2 && bin_groups(&l).iter().any(|g| g.len() >= 2)
    });
    if !needs_in && !needs_out {
        return Ok(cand.clone());
    }

    let mut tiles: Vec<Tile> = cand
        .tiles
        .iter()
        .map(|t| Tile {
            config: copy_config(t),
            ..t.spread()
        })
        .collect();
    let mut occ: Occ = HashMap::new();
    let mut reserved: Keys = HashSet::new();
    let mut extra_tiles: Vec<usize> = vec![];
    for (i, t) in tiles.iter().enumerate() {
        for (x, y) in footprint(t) {
            occ.insert(js::key(x, y), i);
        }
    }
    let mut tile_at_pos: HashMap<String, usize> = HashMap::new();
    for (i, t) in tiles.iter().enumerate() {
        tile_at_pos.insert(js::key(t.x, t.y), i);
    }
    let (mut min_x, mut min_y, mut max_x, mut max_y) = (0, 0, cand.width - 1, cand.height - 1);
    macro_rules! expand_b {
        ($x:expr, $y:expr) => {{
            let (x, y) = ($x, $y);
            min_x = min_x.min(x);
            min_y = min_y.min(y);
            max_x = max_x.max(x);
            max_y = max_y.max(y);
        }};
    }
    let block_at = |occ_m: &Occ, tiles: &[Tile], x: i32, y: i32| -> Option<usize> {
        occ_m.get(&js::key(x, y)).map(|&i| {
            let _ = &tiles[i];
            i
        })
    };
    // cleanRelay closes over the main `occ`.
    let clean_relay = |occ: &Occ, tiles: &[Tile], x: i32, y: i32| {
        !DIRS
            .iter()
            .any(|&[dx, dy]| block_at(occ, tiles, x + dx, y + dy).is_some_and(|b| !starts_power_node(&tiles[b].block)))
    };
    let clean_goal = |occ_m: &Occ, tiles: &[Tile], x: i32, y: i32, tx: i32, ty: i32| {
        !DIRS.iter().any(|&[dx, dy]| {
            let (ax, ay) = (x + dx, y + dy);
            if ax == tx && ay == ty {
                return false;
            }
            block_at(occ_m, tiles, ax, ay).is_some_and(|b| !starts_power_node(&tiles[b].block))
        })
    };
    // (port, index in cand.ports.items[res] when reused)
    let mut items_out: IndexMap<String, Vec<(Port, Option<usize>)>> = IndexMap::new();
    // (port, origin, outlet origins)
    type Built = (ProductPort, Option<ProdOrigin>, Vec<Option<ProdOrigin>>);
    let mut out_built: IndexMap<String, Built> = IndexMap::new();
    let mut powered: Vec<Pt> = cand.ports.powered.clone();
    for ps in items_in.values() {
        for p in ps {
            let fd = side_index(&p.from);
            if fd >= 0 {
                let d = dir(fd);
                reserved.insert(js::key(p.at[0] + d[0], p.at[1] + d[1]));
            }
        }
    }
    for p in prods_in.values() {
        for o in p.outlets_or_self() {
            let sd = side_index(&o.side);
            if sd >= 0 {
                let d = dir(sd);
                reserved.insert(js::key(o.at[0] + d[0], o.at[1] + d[1]));
            }
        }
    }

    for (res, ps) in &items_in {
        let bins = bin_groups(&item_list(ps));
        items_out.insert(res.clone(), vec![]);
        for g in bins {
            if g.len() <= 1 || g.len() > 3 {
                let list = items_out.get_mut(res).unwrap();
                for &i in &g {
                    list.push((ps[i].clone(), Some(i)));
                }
                continue;
            }
            let total_r = js::sum(g.iter().map(|&i| ps[i].rate));
            let need_ph_in = total_r > BUS_MAX + 1e-9;
            let bounds = Bounds {
                x0: min_x - 4,
                y0: min_y - 4,
                x1: max_x + 4,
                y1: max_y + 4,
            };
            struct Target {
                p: Port,
                orig: Option<usize>,
                bx: i32,
                by: i32,
            }
            let mut targets = vec![];
            for &i in &g {
                let p = &ps[i];
                let [dx, dy] = dir_or_throw(side_index(&p.from))?;
                targets.push(Target {
                    p: p.clone(),
                    orig: tile_at_pos.get(&js::key(p.at[0], p.at[1])).copied(),
                    bx: p.at[0] + dx,
                    by: p.at[1] + dy,
                });
            }
            let gl = g.len() as f64;
            let avg_x = js::sum(g.iter().map(|&i| ps[i].at[0] as f64)) / gl;
            let avg_y = js::sum(g.iter().map(|&i| ps[i].at[1] as f64)) / gl;
            struct GateCand {
                gx: i32,
                gy: i32,
                in_d: i32,
                ix: i32,
                iy: i32,
                bx: i32,
                by: i32,
                send_pts: Vec<Pt>,
                sc: f64,
            }
            let mut gate_cands: Vec<GateCand> = vec![];
            let free = |occ: &Occ, reserved: &Keys, x: i32, y: i32| {
                let k = js::key(x, y);
                !(occ.contains_key(&k) || reserved.contains(&k))
            };
            for gx in (min_x - 2)..=(max_x + 2) {
                for gy in (min_y - 2)..=(max_y + 2) {
                    if !free(&occ, &reserved, gx, gy) || !clean_relay(&occ, &tiles, gx, gy) {
                        continue;
                    }
                    for in_d in 0..4 {
                        let [fdx, fdy] = dir(in_d);
                        let (ix, iy) = (gx - fdx, gy - fdy);
                        let (bx, by) = (ix - fdx, iy - fdy);
                        if !free(&occ, &reserved, ix, iy) || !clean_relay(&occ, &tiles, ix, iy) {
                            continue;
                        }
                        if !free(&occ, &reserved, bx, by) || !clean_relay(&occ, &tiles, bx, by) {
                            continue;
                        }
                        if !(bx < min_x && ix <= min_x
                            || bx > max_x && ix >= max_x
                            || by < min_y && iy <= min_y
                            || by > max_y && iy >= max_y)
                        {
                            continue;
                        }
                        let mut send_pts: Vec<Pt> = vec![];
                        let mut s_ok = true;
                        for sd in 0..4 {
                            if sd != (in_d + 2) % 4 {
                                let (sx, sy) = (gx + dir(sd)[0], gy + dir(sd)[1]);
                                if !free(&occ, &reserved, sx, sy) || !clean_relay(&occ, &tiles, sx, sy) {
                                    s_ok = false;
                                    break;
                                }
                                send_pts.push([sx, sy]);
                            }
                        }
                        if !s_ok || send_pts.len() < g.len() {
                            continue;
                        }
                        let xs = send_pts.iter().map(|s| s[0]);
                        let ys = send_pts.iter().map(|s| s[1]);
                        let grow = (max_x.max(gx).max(ix).max(xs.clone().max().unwrap())
                            - min_x.min(gx).min(ix).min(xs.min().unwrap())
                            + 1)
                            * (max_y.max(gy).max(iy).max(ys.clone().max().unwrap())
                                - min_y.min(gy).min(iy).min(ys.min().unwrap())
                                + 1);
                        send_pts.truncate(g.len());
                        gate_cands.push(GateCand {
                            gx,
                            gy,
                            in_d,
                            ix,
                            iy,
                            bx,
                            by,
                            send_pts,
                            sc: (grow * 100) as f64 + js::hypot2(gx as f64 - avg_x, gy as f64 - avg_y),
                        });
                    }
                }
            }
            let mut order: Vec<usize> = (0..gate_cands.len()).collect();
            js::sort_by(&mut order, |&a, &b| gate_cands[a].sc - gate_cands[b].sc);
            // (first local tile index, inTile index, inD, bx, by)
            let mut wired: Option<(usize, usize, i32, i32, i32)> = None;
            let n0 = tiles.len();
            for &ci in order.iter().take(24) {
                let gc = &gate_cands[ci];
                tiles.truncate(n0);
                let mut local_occ = occ.clone();
                let mut local_res = reserved.clone();
                let in_b = if need_ph_in { PHASE } else { belt_pick(total_r) };
                tiles.push(Tile::new("overflow-gate", gc.gx, gc.gy, gc.in_d, 1));
                local_occ.insert(js::key(gc.gx, gc.gy), tiles.len() - 1);
                tiles.push(Tile::new(in_b, gc.ix, gc.iy, gc.in_d, 1));
                let in_tile = tiles.len() - 1;
                local_occ.insert(js::key(gc.ix, gc.iy), in_tile);
                local_res.insert(js::key(gc.bx, gc.by));
                for &[sx, sy] in &gc.send_pts {
                    local_res.insert(js::key(sx, sy));
                }
                let mut ok_g = true;
                for (ti, tgt) in targets.iter().enumerate() {
                    let [sx, sy] = gc.send_pts[ti];
                    local_res.remove(&js::key(sx, sy));
                    let try_types: &[(&str, i32)] = if tgt.p.rate <= BUS_MAX + 1e-9 {
                        &[(SERPULO_BRIDGE, 4), (PHASE, 12)]
                    } else {
                        &[(PHASE, 12)]
                    };
                    let mut found: Option<(Vec<Pt>, &str)> = None;
                    let orig_t = tgt.orig.map(|o| &tiles[o]);
                    for &(bb, md) in try_types {
                        let direct_same = orig_t.is_some_and(|o| o.block == bb);
                        let goal = if direct_same { tgt.p.at } else { [tgt.bx, tgt.by] };
                        if !direct_same
                            && (local_occ.contains_key(&js::key(goal[0], goal[1]))
                                || !clean_goal(&local_occ, &tiles, goal[0], goal[1], tgt.p.at[0], tgt.p.at[1]))
                        {
                            continue;
                        }
                        let safe_in = |x: i32, y: i32| {
                            if x == goal[0] && y == goal[1] {
                                direct_same || clean_goal(&local_occ, &tiles, x, y, tgt.p.at[0], tgt.p.at[1])
                            } else {
                                clean_relay(&occ, &tiles, x, y)
                            }
                        };
                        let fd = side_index(&tgt.p.from);
                        let dump_dir: Option<Vec<Pt>> = (fd >= 0).then(|| vec![[-dir(fd)[0], -dir(fd)[1]]]);
                        let first = [[(gc.gx - sx).signum(), (gc.gy - sy).signum()]];
                        let last = if !direct_same || orig_t.and_then(Tile::point).is_none() {
                            dump_dir.as_deref()
                        } else {
                            None
                        };
                        let pth = route_orthogonal_bridge(
                            &local_occ,
                            &local_res,
                            [sx, sy],
                            goal,
                            md,
                            &bounds,
                            Some(&safe_in),
                            5,
                            Some(&first),
                            last,
                        );
                        if let Some(pth) = pth {
                            found = Some((pth, bb));
                            break;
                        }
                    }
                    let Some((path, b_block)) = found else {
                        ok_g = false;
                        break;
                    };
                    for k2 in 0..path.len() - 1 {
                        let ([px, py], [nx, ny]) = (path[k2], path[k2 + 1]);
                        tiles.push(bridge_tile(b_block, px, py, Some([nx - px, ny - py])));
                        local_occ.insert(js::key(px, py), tiles.len() - 1);
                    }
                    let [gx2, gy2] = *path.last().unwrap();
                    if let Entry::Vacant(e) = local_occ.entry(js::key(gx2, gy2)) {
                        tiles.push(bridge_tile(b_block, gx2, gy2, None));
                        e.insert(tiles.len() - 1);
                    }
                }
                if !ok_g {
                    continue;
                }
                wired = Some((n0, in_tile, gc.in_d, gc.bx, gc.by));
                break;
            }
            let Some((first, in_tile, in_d, wbx, wby)) = wired else {
                tiles.truncate(n0);
                let list = items_out.get_mut(res).unwrap();
                for &i in &g {
                    list.push((ps[i].clone(), Some(i)));
                }
                continue;
            };
            for (ti, t) in tiles.iter().enumerate().skip(first) {
                let (tx, ty) = (t.x, t.y);
                occ.insert(js::key(tx, ty), ti);
                extra_tiles.push(ti);
                expand_b!(tx, ty);
                if t.block == PHASE {
                    powered.push([tx, ty]);
                }
            }
            reserved.insert(js::key(wbx, wby));
            let it = &tiles[in_tile];
            items_out.get_mut(res).unwrap().push((
                Port {
                    at: [it.x, it.y],
                    rate: total_r,
                    from: SIDES[((in_d + 2) % 4) as usize].to_string(),
                    block: it.block.clone(),
                },
                None,
            ));
        }
    }

    let mut stuck_merge = false;
    for (prod, p) in &prods_in {
        let outlets: Vec<ProductPort> = p.outlets_or_self().into_iter().cloned().collect();
        let origins: Vec<ProdOrigin> = match &p.outlets {
            Some(os) => (0..os.len()).map(|i| ProdOrigin::Outlet(prod.clone(), i)).collect(),
            None => vec![ProdOrigin::Top(prod.clone())],
        };
        let bins = bin_groups(&prod_list(p));
        let mut merged_outs: Vec<(ProductPort, Option<ProdOrigin>)> = vec![];
        for g in bins {
            if g.len() <= 1 {
                for &i in &g {
                    merged_outs.push((outlets[i].clone(), Some(origins[i].clone())));
                }
                continue;
            }
            let total_r = js::sum(g.iter().map(|&i| outlets[i].rate));
            let bounds = Bounds {
                x0: min_x - 3,
                y0: min_y - 3,
                x1: max_x + 3,
                y1: max_y + 3,
            };
            // (first local tile, destO index, dcx, dcy, exitX, exitY)
            let mut hit_out: Option<(usize, usize, i32, i32, i32, i32)> = None;
            let n0 = tiles.len();
            let mut di = 0;
            // Set when a merge routes but the destination bank could not hand its items on.
            let mut stuck = false;
            let strict = STRICT.get();
            while di < g.len() && hit_out.is_none() {
                let dest_o = &outlets[g[di]];
                let sd = side_index(&dest_o.side);
                if sd < 0 {
                    di += 1;
                    continue;
                }
                let d = dir(sd);
                let (dcx, dcy) = (dest_o.at[0] + d[0], dest_o.at[1] + d[1]);
                let (exit_x, exit_y) = (dcx + d[0], dcy + d[1]);
                if occ.contains_key(&js::key(dcx, dcy))
                    || !clean_goal(&occ, &tiles, dcx, dcy, dest_o.at[0], dest_o.at[1])
                    || occ.contains_key(&js::key(exit_x, exit_y))
                    || !clean_relay(&occ, &tiles, exit_x, exit_y)
                {
                    di += 1;
                    continue;
                }
                tiles.truncate(n0);
                let mut local_occ = occ.clone();
                let mut local_res = reserved.clone();
                // The destination bank's exit must link into the collector: an unlinked
                // bridge refuses a neighbour that merely dumps.
                let exit = tiles.iter().find(|t| [t.x, t.y] == dest_o.at);
                let exit_block = exit
                    .filter(|t| (t.block == PHASE || t.block == SERPULO_BRIDGE) && t.point().is_none())
                    .map(|t| t.block.clone());
                let links = exit_block
                    .as_deref()
                    .is_some_and(|b| b == PHASE || total_r <= BUS_MAX + 1e-9);
                let b_block = if total_r > BUS_MAX + 1e-9 || exit_block.as_deref() == Some(PHASE) {
                    PHASE
                } else {
                    SERPULO_BRIDGE
                };
                let max_d = if b_block == PHASE { 12 } else { 4 };
                tiles.push(Tile::new(b_block, dcx, dcy, sd, 1));
                local_occ.insert(js::key(dcx, dcy), tiles.len() - 1);
                local_res.insert(js::key(exit_x, exit_y));
                let mut ok_o = true;
                for (oi, &gi) in g.iter().enumerate() {
                    if oi == di {
                        continue;
                    }
                    let o = &outlets[gi];
                    let osd = side_index(&o.side);
                    if osd < 0 {
                        ok_o = false;
                        break;
                    }
                    let (sx, sy) = (o.at[0] + dir(osd)[0], o.at[1] + dir(osd)[1]);
                    if local_occ.contains_key(&js::key(sx, sy))
                        || !clean_goal(&local_occ, &tiles, sx, sy, o.at[0], o.at[1])
                    {
                        ok_o = false;
                        break;
                    }
                    let safe_out = |x: i32, y: i32| {
                        if x == sx && y == sy {
                            clean_goal(&local_occ, &tiles, x, y, o.at[0], o.at[1])
                        } else if x == dcx && y == dcy {
                            clean_goal(&local_occ, &tiles, x, y, dest_o.at[0], dest_o.at[1])
                        } else {
                            clean_relay(&occ, &tiles, x, y)
                        }
                    };
                    let first = [[(o.at[0] - sx).signum(), (o.at[1] - sy).signum()]];
                    let last = [d];
                    let path = route_orthogonal_bridge(
                        &local_occ,
                        &local_res,
                        [sx, sy],
                        [dcx, dcy],
                        max_d,
                        &bounds,
                        Some(&safe_out),
                        5,
                        Some(&first),
                        Some(&last),
                    );
                    let Some(path) = path else {
                        ok_o = false;
                        break;
                    };
                    for k2 in 0..path.len() - 1 {
                        let ([px, py], [nx, ny]) = (path[k2], path[k2 + 1]);
                        tiles.push(bridge_tile(b_block, px, py, Some([nx - px, ny - py])));
                        local_occ.insert(js::key(px, py), tiles.len() - 1);
                    }
                }
                stuck |= ok_o && !links;
                if ok_o && (links || !strict) {
                    hit_out = Some((n0, g[di], dcx, dcy, exit_x, exit_y));
                }
                di += 1;
            }
            let Some((first, dest_i, dcx, dcy, exit_x, exit_y)) = hit_out else {
                if stuck && strict {
                    return Err("a merged bank cannot enter its collector".into());
                }
                tiles.truncate(n0);
                for &i in &g {
                    merged_outs.push((outlets[i].clone(), Some(origins[i].clone())));
                }
                continue;
            };
            let exit = outlets[dest_i].at;
            let link = Some([dcx - exit[0], dcy - exit[1]]);
            // Only the strict pass rewrites the exit, so working layouts stay as they were.
            if !strict {
                stuck_merge |= stuck;
            } else if let Some(t) = tiles.iter_mut().find(|t| [t.x, t.y] == exit) {
                t.config = bridge_tile(PHASE, 0, 0, link).config;
            }
            for (ti, t) in tiles.iter().enumerate().skip(first) {
                let (tx, ty) = (t.x, t.y);
                occ.insert(js::key(tx, ty), ti);
                extra_tiles.push(ti);
                expand_b!(tx, ty);
                if t.block == PHASE {
                    powered.push([tx, ty]);
                }
            }
            reserved.insert(js::key(exit_x, exit_y));
            merged_outs.push((
                ProductPort {
                    at: [dcx, dcy],
                    mark: [dcx, dcy],
                    rate: total_r,
                    ..outlets[dest_i].clone()
                },
                None,
            ));
        }
        let built = if merged_outs.len() == 1 {
            let (p0, o0) = merged_outs.pop().unwrap();
            (p0, o0, vec![])
        } else {
            let top = ProductPort {
                rate: p.rate,
                outlets: Some(merged_outs.iter().map(|m| m.0.clone()).collect()),
                ..merged_outs[0].0.clone()
            };
            (top, None, merged_outs.into_iter().map(|m| m.1).collect())
        };
        out_built.insert(prod.clone(), built);
    }

    let mut ports_obj = Ports {
        items: items_out
            .iter()
            .map(|(k, v)| (k.clone(), v.iter().map(|x| x.0.clone()).collect()))
            .collect(),
        products: out_built.iter().map(|(k, v)| (k.clone(), v.0.clone())).collect(),
        powered,
        ..cand.ports.clone()
    };
    let pb = Bounds {
        x0: min_x - 1,
        y0: min_y - 1,
        x1: max_x + 1,
        y1: max_y + 1,
    };
    if !attach_power_tiles(&mut tiles, &mut occ, &extra_tiles, &pb, &reserved, Some(&mut ports_obj))? {
        return Ok(cand.clone());
    }
    for t in &tiles {
        let off = lo_s(t.size);
        expand_b!(t.x - off, t.y - off);
        expand_b!(t.x + t.size - 1 - off, t.y + t.size - 1 - off);
    }
    let (fw, fh) = (max_x - min_x + 1, max_y - min_y + 1);
    if fw.max(fh) > SCHEM_MAX {
        return Ok(cand.clone());
    }
    let phase = tiles.iter().any(|t| t.block == PHASE);
    let mut out = Lay {
        tiles,
        width: fw,
        height: fh,
        phase,
        ports: ports_obj,
        ..Default::default()
    };
    let (dx, dy) = (-min_x, -min_y);
    shift_layout_and_ports(&mut out, dx, dy);
    if dx != 0 || dy != 0 {
        // Mirror the shift onto the objects `out` shares with `cand`.
        let cp = &mut cand.ports;
        for (res, list) in &items_out {
            for (_, origin) in list {
                if let Some(i) = origin {
                    let q = &mut cp.items.get_mut(res).unwrap()[*i];
                    q.at = [q.at[0] + dx, q.at[1] + dy];
                }
            }
        }
        let mut shift_origin = |o: &ProdOrigin| match o {
            ProdOrigin::Top(prod) => shift_product(cp.products.get_mut(prod).unwrap(), dx, dy),
            ProdOrigin::Outlet(prod, i) => {
                let o = &mut cp.products.get_mut(prod).unwrap().outlets.as_mut().unwrap()[*i];
                shift_product(o, dx, dy);
            }
        };
        for (_, origin, outlet_origins) in out_built.values() {
            if let Some(o) = origin {
                shift_origin(o);
            }
            for o in outlet_origins.iter().flatten() {
                shift_origin(o);
            }
        }
        for ps in cp.liquids.values_mut() {
            for q in ps {
                q.at = [q.at[0] + dx, q.at[1] + dy];
            }
        }
        shift_shared_lists(cp, dx, dy);
    }
    // Re-check phase ray clearance on every external high-rate inlet.
    let mut occ2: Keys = HashSet::new();
    let mut res2: Keys = HashSet::new();
    for t in &out.tiles {
        for (x, y) in footprint(t) {
            occ2.insert(js::key(x, y));
        }
    }
    let blocked = |occ2: &Keys, res2: &Keys, x: i32, y: i32| {
        let k = js::key(x, y);
        occ2.contains(&k) || res2.contains(&k)
    };
    for ps in out.ports.items.values() {
        for p in ps {
            let fd = side_index(&p.from);
            if fd < 0 {
                continue;
            }
            let (ax, ay) = (p.at[0] + dir(fd)[0], p.at[1] + dir(fd)[1]);
            if blocked(&occ2, &res2, ax, ay) {
                return Ok(cand.clone());
            }
            res2.insert(js::key(ax, ay));
        }
    }
    for p in out.ports.products.values() {
        for o in p.outlets_or_self() {
            let sd = side_index(&o.side);
            if sd < 0 {
                continue;
            }
            let (ax, ay) = (o.at[0] + dir(sd)[0], o.at[1] + dir(sd)[1]);
            if blocked(&occ2, &res2, ax, ay) {
                return Ok(cand.clone());
            }
            res2.insert(js::key(ax, ay));
        }
    }
    for ps in out.ports.items.values() {
        for p in ps {
            if p.rate > BUS_MAX + 1e-9 {
                let [dx, dy] = dir_or_throw(side_index(&p.from))?;
                let mut hit = false;
                for d in 2..=12 {
                    let (sx, sy) = (p.at[0] + dx * d, p.at[1] + dy * d);
                    let (fx, fy) = (sx + dx, sy + dy);
                    if blocked(&occ2, &res2, sx, sy) || blocked(&occ2, &res2, fx, fy) {
                        continue;
                    }
                    if DIRS.iter().any(|&[ax, ay]| blocked(&occ2, &res2, sx + ax, sy + ay)) {
                        continue;
                    }
                    res2.insert(js::key(sx, sy));
                    res2.insert(js::key(fx, fy));
                    hit = true;
                    break;
                }
                if !hit {
                    return Ok(cand.clone());
                }
            }
        }
    }
    out.stuck_merge = stuck_merge || cand.stuck_merge;
    Ok(out)
}

/// One raw inlet assigned to a vault face (`{ ...e, slots, mid }`).
#[derive(Clone, Debug)]
struct FaceEntry {
    res: String,
    p: Port,
    need_u: i32,
    slots: Vec<i32>,
    mid: i32,
}

struct VaultPlan {
    /// 0:E, 1:N, 2:W, 3:S.
    faces: [Vec<FaceEntry>; 4],
    items: Rates,
}

/// `attachInputVaults(lay)`: wrap raw inlets in vault + unloader inputs. Returns `lay` itself
/// (cloned) when there is nothing to do, `None` (`null`) when no placement fits.
///
/// JS quirk: the result's ports are `{ ...lay.ports, items: {}, ... }`, so shifting the result
/// also shifts `lay`'s liquid and product port objects, byproducts, seeds and overdrive in place;
/// that is mirrored on `lay` (hence `&mut`).
/// JS quirk: byproduct outlets are meant to be reserved via `bp.side`, which byproducts never have
/// (`sides.indexOf(undefined)` is -1), so they reserve nothing.
/// `Err` is a TypeError the JS would throw (an inlet without a side, a power node without links).
pub fn attach_input_vaults(lay: &mut Lay) -> Result<Option<Lay>, String> {
    if lay.tiles.is_empty() || lay.ports.erekir() || lay.ports.input_vaults.is_some() {
        return Ok(Some(lay.clone()));
    }
    struct Raw {
        res: String,
        p: Port,
        need_u: i32,
    }
    let raw_entries: Vec<Raw> = lay
        .ports
        .items
        .iter()
        .flat_map(|(res, ps)| {
            ps.iter().map(move |p| Raw {
                res: res.clone(),
                p: p.clone(),
                need_u: js::max2(1.0, (p.rate / BUS_MAX - 1e-9).ceil()) as i32,
            })
        })
        .collect();
    if raw_entries.is_empty() {
        return Ok(Some(lay.clone()));
    }
    let tiles: Vec<Tile> = lay
        .tiles
        .iter()
        .map(|t| Tile {
            config: copy_config(t),
            ..t.spread()
        })
        .collect();
    let mut reserved: Keys = HashSet::new();
    for ps in lay.ports.liquids.values() {
        for p in ps {
            let d = side_index(&p.from);
            if d >= 0 {
                reserved.insert(js::key(p.at[0] + dir(d)[0], p.at[1] + dir(d)[1]));
            }
        }
    }
    for pr in lay.ports.products.values() {
        for o in pr.outlets_or_self() {
            let d = side_index(&o.side);
            if d >= 0 {
                reserved.insert(js::key(o.at[0] + dir(d)[0], o.at[1] + dir(d)[1]));
            }
        }
    }
    if let (Some(ex), Some(side)) = (lay.ports.excess, lay.ports.excess_side.as_deref()) {
        let d = side_index(side);
        if d >= 0 {
            reserved.insert(js::key(ex[0] + dir(d)[0], ex[1] + dir(d)[1]));
        }
    }
    // Assign feeds to 3x3 vault faces: each face holds one multi-unloader group (2..3) or two
    // spaced single-unloader groups at -1 and +1.
    let mut sorted: Vec<usize> = (0..raw_entries.len()).collect();
    js::sort_by(&mut sorted, |&a, &b| {
        (raw_entries[b].need_u - raw_entries[a].need_u) as f64
    });
    let mut vaults: Vec<VaultPlan> = vec![];
    for &ei in &sorted {
        let e = &raw_entries[ei];
        let entry = |slots: Vec<i32>, mid: i32| FaceEntry {
            res: e.res.clone(),
            p: e.p.clone(),
            need_u: e.need_u,
            slots,
            mid,
        };
        let mut placed = false;
        for v in &mut vaults {
            if e.need_u >= 2 {
                if let Some(fi) = v.faces.iter().position(|f| f.is_empty()) {
                    v.faces[fi].push(entry(if e.need_u == 3 { vec![-1, 0, 1] } else { vec![-1, 0] }, 0));
                    placed = true;
                    break;
                }
            } else {
                if let Some(fi) = v.faces.iter().position(|f| f.len() == 1 && f[0].need_u == 1) {
                    v.faces[fi].push(entry(vec![1], 1));
                    placed = true;
                    break;
                }
                if let Some(fi) = v.faces.iter().position(|f| f.is_empty()) {
                    v.faces[fi].push(entry(vec![-1], -1));
                    placed = true;
                    break;
                }
            }
        }
        if !placed {
            let mut v = VaultPlan {
                faces: Default::default(),
                items: Rates::new(),
            };
            let slots = match e.need_u {
                3 => vec![-1, 0, 1],
                2 => vec![-1, 0],
                _ => vec![-1],
            };
            v.faces[0].push(entry(slots, if e.need_u >= 2 { 0 } else { -1 }));
            vaults.push(v);
        }
        // (The JS also adds to the last vault's items here; the loop below overwrites them.)
    }
    for v in &mut vaults {
        v.items = Rates::new();
        for f in &v.faces {
            for e in f {
                *v.items.entry(e.res.clone()).or_insert(0.0) += e.p.rate;
            }
        }
    }

    let n = raw_entries.len() as f64;
    let avg_y = js::round(js::sum(raw_entries.iter().map(|e| e.p.at[1] as f64)) / n) as i32;
    let avg_x = js::round(js::sum(raw_entries.iter().map(|e| e.p.at[0] as f64)) / n) as i32;
    let (w, h) = (lay.width, lay.height);
    let ay = 3.max((h - 4).min(avg_y));
    let ax = 3.max((w - 4).min(avg_x));
    let nv = vaults.len() as i32;
    let candidates: [Vec<Pt>; 4] = [
        (0..nv).map(|vi| [-5, ay + vi * 8]).collect(),
        (0..nv).map(|vi| [ax + vi * 8, -5]).collect(),
        (0..nv).map(|vi| [w + 4, ay + vi * 8]).collect(),
        (0..nv).map(|vi| [ax + vi * 8, h + 4]).collect(),
    ];
    for anchors in &candidates {
        let mut l_tiles: Vec<Tile> = tiles
            .iter()
            .map(|t| Tile {
                config: copy_config(t),
                ..t.spread()
            })
            .collect();
        let mut l_occ: Occ = HashMap::new();
        for (i, t) in l_tiles.iter().enumerate() {
            for (x, y) in footprint(t) {
                l_occ.insert(js::key(x, y), i);
            }
        }
        let l_res = reserved.clone();
        let mut extra: Vec<usize> = vec![];
        let mut vaults_meta: Vec<InputVault> = vec![];
        let mut powered: Vec<Pt> = lay.ports.powered.clone();
        let mut l_map: HashMap<String, usize> = HashMap::new();
        for (i, t) in l_tiles.iter().enumerate() {
            l_map.insert(js::key(t.x, t.y), i);
        }
        let (mut min_x, mut min_y, mut max_x, mut max_y) = (0, 0, w - 1, h - 1);
        macro_rules! expand {
            ($x:expr, $y:expr) => {{
                let (x, y) = ($x, $y);
                min_x = min_x.min(x);
                min_y = min_y.min(y);
                max_x = max_x.max(x);
                max_y = max_y.max(y);
            }};
        }
        let non_node_at = |l_occ: &Occ, l_tiles: &[Tile], x: i32, y: i32| {
            l_occ
                .get(&js::key(x, y))
                .is_some_and(|&b| !starts_power_node(&l_tiles[b].block))
        };
        let clean = |l_occ: &Occ, l_tiles: &[Tile], x: i32, y: i32| {
            !DIRS.iter().any(|&[dx, dy]| non_node_at(l_occ, l_tiles, x + dx, y + dy))
        };
        let taken = |l_occ: &Occ, l_res: &Keys, x: i32, y: i32| {
            let k = js::key(x, y);
            l_occ.contains_key(&k) || l_res.contains(&k)
        };
        let mut ok_all = true;
        let mut vi = 0;
        while vi < vaults.len() && ok_all {
            let [vx, vy] = anchors[vi];
            let v = &vaults[vi];
            l_tiles.push(Tile::new("vault", vx, vy, 0, 3));
            let vt = l_tiles.len() - 1;
            for dx in -1..=1 {
                for dy in -1..=1 {
                    if taken(&l_occ, &l_res, vx + dx, vy + dy) {
                        ok_all = false;
                    }
                    l_occ.insert(js::key(vx + dx, vy + dy), vt);
                }
            }
            expand!(vx - 1, vy - 1);
            expand!(vx + 1, vy + 1);
            vaults_meta.push(InputVault {
                at: [vx, vy],
                items: v.items.clone(),
            });
            let bounds = Bounds {
                x0: min_x.min(vx - 4) - 2,
                y0: min_y.min(vy - 4) - 2,
                x1: max_x.max(vx + 4) + 2,
                y1: max_y.max(vy + 4) + 2,
            };
            let mut fi = 0;
            while fi < 4 && ok_all {
                let [nx, ny] = dir(fi);
                let (tx, ty) = (-ny, nx);
                for g in &v.faces[fi as usize] {
                    let (sx, sy) = (vx + nx * 3 + tx * g.mid, vy + ny * 3 + ty * g.mid);
                    for &s_off in &g.slots {
                        let (ux, uy) = (vx + nx * 2 + tx * s_off, vy + ny * 2 + ty * s_off);
                        let (bx, by) = (vx + nx * 3 + tx * s_off, vy + ny * 3 + ty * s_off);
                        if taken(&l_occ, &l_res, ux, uy) || taken(&l_occ, &l_res, bx, by) {
                            ok_all = false;
                            break;
                        }
                        let mut un = Tile::new("unloader", ux, uy, fi, 1);
                        un.config = Some(Config {
                            item: Some(g.res.clone()),
                            ..Default::default()
                        });
                        l_tiles.push(un);
                        l_occ.insert(js::key(ux, uy), l_tiles.len() - 1);
                        expand!(ux, uy);
                        if s_off != g.mid {
                            let sg = (g.mid - s_off).signum();
                            let conv_dir = DIRS
                                .iter()
                                .position(|&[dx, dy]| dx == sg * tx && dy == sg * ty)
                                .map_or(-1, |i| i as i32);
                            l_tiles.push(Tile::new("titanium-conveyor", bx, by, conv_dir, 1));
                            l_occ.insert(js::key(bx, by), l_tiles.len() - 1);
                            expand!(bx, by);
                        }
                    }
                    if !ok_all {
                        break;
                    }
                    let fd = side_index(&g.p.from);
                    let orig_t = l_map.get(&js::key(g.p.at[0], g.p.at[1])).copied();
                    let fdir = dir_or_throw(fd)?;
                    let (back_x, back_y) = (g.p.at[0] + fdir[0], g.p.at[1] + fdir[1]);
                    let try_blocks: &[(&str, i32)] = if g.p.rate <= BUS_MAX + 1e-9 {
                        &[(SERPULO_BRIDGE, 4), (PHASE, 12)]
                    } else {
                        &[(PHASE, 12)]
                    };
                    let mut found: Option<(Vec<Pt>, &str)> = None;
                    for &(bb, md) in try_blocks {
                        let orig = orig_t.map(|o| &l_tiles[o]);
                        let direct_same = orig.is_some_and(|o| o.block == bb);
                        let goal = if direct_same { g.p.at } else { [back_x, back_y] };
                        let goal_clean = |x: i32, y: i32| {
                            !DIRS.iter().any(|&[dx, dy]| {
                                let (ax, ay) = (x + dx, y + dy);
                                if ax == g.p.at[0] && ay == g.p.at[1] {
                                    return false;
                                }
                                non_node_at(&l_occ, &l_tiles, ax, ay)
                            })
                        };
                        if !direct_same
                            && (l_occ.contains_key(&js::key(goal[0], goal[1])) || !goal_clean(goal[0], goal[1]))
                        {
                            continue;
                        }
                        let mut forbid: Vec<Pt> = vec![[-nx, -ny]];
                        for &s_off in &g.slots {
                            if s_off != g.mid {
                                let sg = (s_off - g.mid).signum();
                                forbid.push([sg * tx, sg * ty]);
                            }
                        }
                        let safe_mid = |x: i32, y: i32| {
                            if x == goal[0] && y == goal[1] {
                                direct_same || goal_clean(x, y)
                            } else {
                                !l_res.contains(&js::key(x, y)) && clean(&l_occ, &l_tiles, x, y)
                            }
                        };
                        let dump_forbid: Option<Vec<Pt>> =
                            (!direct_same || orig.and_then(Tile::point).is_none()).then(|| vec![[-fdir[0], -fdir[1]]]);
                        let pth = route_orthogonal_bridge(
                            &l_occ,
                            &l_res,
                            [sx, sy],
                            goal,
                            md,
                            &bounds,
                            Some(&safe_mid),
                            6,
                            Some(&forbid),
                            dump_forbid.as_deref(),
                        );
                        if let Some(pth) = pth {
                            found = Some((pth, bb));
                            break;
                        }
                    }
                    let Some((path, b_block)) = found else {
                        ok_all = false;
                        break;
                    };
                    for k2 in 0..path.len() - 1 {
                        let ([px, py], [nx2, ny2]) = (path[k2], path[k2 + 1]);
                        l_tiles.push(bridge_tile(b_block, px, py, Some([nx2 - px, ny2 - py])));
                        l_occ.insert(js::key(px, py), l_tiles.len() - 1);
                        extra.push(l_tiles.len() - 1);
                        expand!(px, py);
                        if b_block == PHASE {
                            powered.push([px, py]);
                        }
                    }
                    let [gx2, gy2] = *path.last().unwrap();
                    if let Entry::Vacant(e) = l_occ.entry(js::key(gx2, gy2)) {
                        l_tiles.push(bridge_tile(b_block, gx2, gy2, None));
                        e.insert(l_tiles.len() - 1);
                        extra.push(l_tiles.len() - 1);
                        expand!(gx2, gy2);
                        if b_block == PHASE {
                            powered.push([gx2, gy2]);
                        }
                    }
                }
                fi += 1;
            }
            vi += 1;
        }
        if !ok_all {
            continue;
        }
        let mut ports_obj = Ports {
            items: IndexMap::new(),
            input_vaults: Some(vaults_meta),
            powered,
            ..lay.ports.clone()
        };
        let pb = Bounds {
            x0: min_x - 1,
            y0: min_y - 1,
            x1: max_x + 1,
            y1: max_y + 1,
        };
        if !attach_power_tiles(&mut l_tiles, &mut l_occ, &extra, &pb, &l_res, Some(&mut ports_obj))? {
            continue;
        }
        for t in &l_tiles {
            let off = lo_s(t.size);
            expand!(t.x - off, t.y - off);
            expand!(t.x + t.size - 1 - off, t.y + t.size - 1 - off);
        }
        let (fw, fh) = (max_x - min_x + 1, max_y - min_y + 1);
        if fw.max(fh) > SCHEM_MAX {
            continue;
        }
        let phase = l_tiles.iter().any(|t| t.block == PHASE);
        let mut out = Lay {
            tiles: l_tiles,
            width: fw,
            height: fh,
            phase,
            ports: ports_obj,
            ..Default::default()
        };
        let (dx, dy) = (-min_x, -min_y);
        shift_layout_and_ports(&mut out, dx, dy);
        if dx != 0 || dy != 0 {
            let lp = &mut lay.ports;
            for ps in lp.liquids.values_mut() {
                for q in ps {
                    q.at = [q.at[0] + dx, q.at[1] + dy];
                }
            }
            for pr in lp.products.values_mut() {
                shift_product(pr, dx, dy);
            }
            // `inputVaults` is the new list (lay had none), so only these are shared.
            for bp in &mut lp.byproducts {
                bp.at = [bp.at[0] + dx, bp.at[1] + dy];
            }
            for sd in &mut lp.seeds {
                sd.at = [sd.at[0] + dx, sd.at[1] + dy];
            }
            if let Some(od) = &mut lp.overdrive {
                let sh = |q: &Pt| [q[0] + dx, q[1] + dy];
                od.at = od.at.iter().map(sh).collect();
                od.targets = od.targets.iter().map(sh).collect();
                od.feeds = od.feeds.iter().map(|fs| fs.iter().map(sh).collect()).collect();
            }
        }
        return Ok(Some(out));
    }
    Ok(None)
}

/// `runNnPacker(fed, noExcess = false, seed = 0)`: the nn_packer floorplan, then
/// `consolidateHubPorts`. The JS calls the WASM build; this calls the crate natively.
///
/// Native floats can differ from the WASM build where nn_packer calls `exp`/`tanh`/`powf`/
/// `hypot` (platform libm vs Rust's wasm libm); compare with the `runNnPacker` fixtures.
pub fn run_nn_packer(fed: &Fed, no_excess: bool, seed: f64) -> Option<Lay> {
    let stages: Vec<Value> = fed
        .stages
        .iter()
        .map(|s| {
            serde_json::json!({
                "block": s.block, "size": s.size, "count": s.count, "run": s.run.unwrap_or(s.count),
                "inputs": s.inputs, "itemOutputs": s.item_outputs,
                "liquidInputs": s.liquid_inputs, "liquidOutputs": s.liquid_outputs,
                // `power: s.power !== false`
                "power": s.power,
            })
        })
        .collect();
    let payload =
        serde_json::json!({ "stages": stages, "raw": fed.raw, "products": fed.products, "noExcess": no_excess });
    let lo = js::to_uint32(seed) as u64;
    let hi = js::to_uint32((seed / 4294967296.0).floor()) as u64;
    let out = nn_packer::pack_factory_json(&payload.to_string(), (hi << 32) | lo).ok()?;
    let res: Value = serde_json::from_str(&out).ok()?;
    let tiles = res.get("tiles").and_then(Value::as_array).map_or(0, Vec::len);
    let (w, h) = (
        res["width"].as_f64().unwrap_or(f64::NAN),
        res["height"].as_f64().unwrap_or(f64::NAN),
    );
    // `Math.max(w, h) > SCHEM_MAX` is false for NaN.
    if tiles == 0 || js::max2(w, h) > SCHEM_MAX as f64 {
        return None;
    }
    // JS: any exception inside the try (including a malformed result or a TypeError in
    // consolidateHubPorts) returns null.
    let mut lay: Lay = serde_json::from_value(res).ok()?;
    consolidate_hub_ports(&mut lay).ok()
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_consolidate_hub_ports(args: &[Value]) -> Result<Outcome, String> {
    let mut cand: Lay = arg(args, 0)?;
    Ok(match consolidate_hub_ports(&mut cand) {
        Ok(out) => Outcome::value(encode(&out)).with_after(0, None, encode(&cand)),
        Err(e) => Outcome::thrown(e),
    })
}

pub fn check_attach_input_vaults(args: &[Value]) -> Result<Outcome, String> {
    let mut lay: Lay = arg(args, 0)?;
    Ok(match attach_input_vaults(&mut lay) {
        Ok(out) => Outcome::value(out.as_ref().map_or_else(undefined, encode)).with_after(0, None, encode(&lay)),
        Err(e) => Outcome::thrown(e),
    })
}

pub fn check_run_nn_packer(args: &[Value]) -> Result<Outcome, String> {
    let fed: Fed = arg(args, 0)?;
    let no_excess = arg_truthy(args, 1);
    let seed: Option<f64> = arg_or_default(args, 2)?;
    let out = run_nn_packer(&fed, no_excess, seed.unwrap_or(0.0));
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
