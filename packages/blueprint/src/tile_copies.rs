//! `tileCopies(lay, copies, {...})`: one combined schematic of several copies
//! (gen/blueprint.js ~4195–4410).

use std::collections::{HashMap, HashSet};

use indexmap::IndexMap;
use serde_json::Value;

use crate::consts::{BUS_MAX, DIRS, MAX_LINKS, R, RANGE, SCHEM_MAX, SIDES, U};
use crate::contacts::copies_mix;
use crate::fixtures::{arg, arg_or_default, encode, undefined};
use crate::js;
use crate::minimize_phases::minimize_phases;
use crate::pack_inlets::pack_inlets;
use crate::registry::Outcome;
use crate::shared::append;
use crate::types::{Config, InputVault, Lay, OverdrivePorts, Ports, Pt, Rates, Tile, TileCopiesOpts};

fn half(t: &Tile) -> i32 {
    js::lo(t.size)
}
fn splitter_touches_outlet(lay: &Lay, base: usize) -> bool {
    let Some(product) = lay.ports.products.get("phase-fabric") else {
        return false;
    };
    let outlets = product.outlets_or_self();
    lay.tiles[base..].iter().filter(|t| t.block != "power-node").any(|t| {
        let x = t.x - half(t);
        let y = t.y - half(t);
        outlets.iter().any(|p| {
            DIRS.iter()
                .any(|[dx, dy]| (x..x + t.size).contains(&(p.at[0] + dx)) && (y..y + t.size).contains(&(p.at[1] + dy)))
        })
    })
}

/// The conveyor a player brings to an inlet must not collect a weaver's output.
fn feeder_touches_weaver(lay: &Lay) -> bool {
    lay.ports.items.values().flatten().any(|p| {
        let Some(side) = SIDES.iter().position(|s| *s == p.from) else {
            return false;
        };
        let [x, y] = [p.at[0] + DIRS[side][0], p.at[1] + DIRS[side][1]];
        lay.tiles.iter().filter(|t| t.block == "phase-weaver").any(|t| {
            let span = |v: i32, lo: i32| (lo..lo + t.size).contains(&v);
            DIRS.iter()
                .any(|[dx, dy]| span(x + dx, t.x - half(t)) && span(y + dy, t.y - half(t)))
        })
    })
}

/// One candidate grid of copies.
struct Grid {
    cols: i32,
    rows: i32,
    pitch: i32,
    width: i32,
    height: i32,
}

/// `tileCopies(lay, copies, { balancedEight, verticalClearance, pitches })`. Treats a copy's
/// rectangle as the repeat pitch; offers a combined schematic only if port clearances, transport
/// and a single grid survive the seam. Ends with `packInlets` + `minimizePhases(result, BUS_MAX)`.
/// `None` is `undefined`.
///
/// Tiles live in an arena (`arena`); `tiles` is the JS `tiles` array as arena indices, so
/// `tiles.splice` does not disturb the indices `occupied`, `nodes` and `powered` hold (the JS
/// keeps object references there).
pub fn tile_copies(lay: &Lay, copies: f64, opts: &TileCopiesOpts) -> Option<Lay> {
    if let Some(loose) = &lay.tile_from {
        let mut loose = loose.as_ref().clone();
        // The caller may have filled in the power budget since.
        loose.ports.generation = lay.ports.generation.clone();
        // The loose layout usually has more room for splitters, but its seams may lack a power
        // link or a clear feeder that the shrunk one has.
        return tile_copies(&loose, copies, opts).or_else(|| {
            let mut tight = lay.clone();
            tight.tile_from = None;
            let opts = TileCopiesOpts {
                clear_ports: true,
                ..opts.clone()
            };
            tile_copies(&tight, copies, &opts)
        });
    }
    if copies < 2.0 || copies > (SCHEM_MAX * SCHEM_MAX) as f64 / (lay.width * lay.height) as f64 {
        return None;
    }
    let ports = &lay.ports;
    let weaver_bank = lay
        .rows
        .as_ref()
        .is_some_and(|rows| rows.len() == 1 && rows[0].block == "phase-weaver")
        && lay.tiles.iter().any(|t| t.block == "vault");
    // Weaver rows take sand from above and below through bridges that only a bridge in line can
    // feed, and full inlets leave no slack for splitters. Stacked copies leave no room for either.
    let weaver_rows = !weaver_bank
        && lay.rows.as_ref().is_some_and(|rows| rows.len() == 1 && rows[0].block == "phase-weaver")
        && lay.tiles.iter().any(|t| t.block == "unloader" && t.config.as_ref().is_some_and(|c| c.item.is_some()));
    // Joining copies that each need two sand inlets starves one of them.
    let wide_alloy = lay.ports.items.get("sand").is_some_and(|ps| ps.len() > 1)
        && ["surge-smelter", "unloader"].iter().all(|b| lay.tiles.iter().any(|t| t.block == *b));
    if weaver_rows || wide_alloy {
        return None;
    }
    let native = ports.erekir();
    let node_block = if native { "beam-node" } else { "power-node" };
    let is_node = |t: &Tile| {
        if native {
            t.block == "beam-node"
        } else {
            t.block == "power-node" || t.block == "power-node-large"
        }
    };
    let vc = opts.vertical_clearance;
    // `Array.from({ length: copies })`.
    let ncopies = copies as usize;
    let mut layouts: Vec<Grid> = Vec::new();
    for &pitch in &opts.pitches {
        for i in 0..ncopies {
            let cols = i as i32 + 1;
            let rows = (copies / cols as f64).ceil() as i32;
            layouts.push(Grid {
                cols,
                rows,
                pitch,
                width: lay.width * cols + pitch * (cols - 1),
                height: lay.height * rows + (pitch + vc) * (rows - 1),
            });
        }
    }
    layouts.retain(|p| p.width.max(p.height) <= SCHEM_MAX);
    layouts.sort_by_key(|g| (g.pitch, g.cols * g.rows, g.width.max(g.height)));

    for &Grid {
        cols,
        rows,
        pitch,
        width,
        height,
    } in &layouts
    {
        let mut arena: Vec<Tile> = Vec::new();
        let mut tiles: Vec<usize> = Vec::new();
        let mut occupied: HashMap<Pt, usize> = HashMap::new();
        let mut reserved: HashSet<Pt> = HashSet::new();
        let mut nodes: Vec<usize> = Vec::new();
        // JS quirk: `map.get(key(...p))` can be undefined, and the Set keeps it (`None` here).
        let mut powered: HashSet<Option<usize>> = HashSet::new();
        let has_vaults = ports.input_vaults.as_ref().is_some_and(|v| !v.is_empty());
        let mut joined = Ports {
            excess: None,
            excesses: Some(vec![]),
            input_vaults: has_vaults.then(Vec::new),
            planet: native.then(|| "erekir".to_string()),
            node: ports.node,
            power_feed: ports.power_feed,
            ..Default::default()
        };
        if let Some(g) = &ports.generation {
            joined.generation = Some(g.iter().map(|(k, r)| (k.clone(), r * copies)).collect::<Rates>());
        }
        if let Some(od) = &ports.overdrive {
            joined.overdrive = Some(OverdrivePorts {
                at: vec![],
                feeds: vec![],
                targets: vec![],
                ..od.clone()
            });
        }
        let mut safe = true;
        let mut i = 0usize;
        while (i as f64) < copies && safe {
            let ox = (i as i32 % cols) * (lay.width + pitch);
            let oy = (i as i32 / cols) * (lay.height + pitch + vc);
            let at = |p: Pt| [p[0] + ox, p[1] + oy];
            let mut map: HashMap<Pt, usize> = HashMap::new();
            for t in &lay.tiles {
                let mut tile = t.clone_tile();
                tile.x = t.x + ox;
                tile.y = t.y + oy;
                tile.copy = Some(i as i32);
                tile.config = match t.links() {
                    Some(l) => Some(Config {
                        links: Some(l.clone()),
                        ..Default::default()
                    }),
                    None => t.config.clone(),
                };
                let id = arena.len();
                for dx in 0..t.size {
                    for dy in 0..t.size {
                        occupied.insert([tile.x + dx - half(t), tile.y + dy - half(t)], id);
                    }
                }
                arena.push(tile);
                tiles.push(id);
                map.insert([t.x, t.y], id);
                if is_node(t) {
                    nodes.push(id);
                }
            }
            for &p in &ports.powered {
                powered.insert(map.get(&p).copied());
                joined.powered.push(at(p));
            }
            // `clearPort(p, sign)`; `reserves(x, y)` is `reserved.insert`.
            let clear_port = |reserved: &mut HashSet<Pt>, p: Pt, sign: i32, safe: &mut bool| {
                let t = &arena[*map.get(&p).expect("JS: map.get(key(...p.at)) is undefined")];
                let [dx, dy] = DIRS[t.rot as usize];
                if !reserved.insert([t.x + sign * dx, t.y + sign * dy]) {
                    *safe = false;
                }
            };
            for (res, ps) in &ports.items {
                for p in ps {
                    append(
                        &mut joined.items,
                        res.clone(),
                        crate::types::Port {
                            at: at(p.at),
                            ..p.clone()
                        },
                    );
                    clear_port(&mut reserved, p.at, -1, &mut safe);
                }
            }
            for (res, ps) in &ports.liquids {
                for p in ps {
                    append(
                        &mut joined.liquids,
                        res.clone(),
                        crate::types::Port {
                            at: at(p.at),
                            ..p.clone()
                        },
                    );
                    clear_port(&mut reserved, p.at, -1, &mut safe);
                }
            }
            for (res, p) in &ports.products {
                let mv = |o: &crate::types::ProductPort| crate::types::ProductPort {
                    at: at(o.at),
                    mark: at(o.mark),
                    ..o.clone()
                };
                if !joined.products.contains_key(res) {
                    let mut first = mv(p);
                    first.rate = p.rate * copies;
                    first.outlets = Some(vec![]);
                    joined.products.insert(res.clone(), first);
                }
                for o in p.outlets_or_self() {
                    joined.products[res].outlets.as_mut().unwrap().push(mv(o));
                    if o.kind != "unit" {
                        clear_port(&mut reserved, o.at, 1, &mut safe);
                    } else {
                        let [x, y] = at(o.mark);
                        let side = SIDES.iter().position(|s| *s == o.side).map_or(-1, |i| i as i32);
                        let [dx, dy] = DIRS[side as usize];
                        let t = &arena[map[&o.at]];
                        let span = 3.min(half(t));
                        for d in 1..=4 {
                            for w in -span..=span {
                                if !reserved.insert([x + dx * d - dy * w, y + dy * d + dx * w]) {
                                    safe = false;
                                }
                            }
                        }
                    }
                }
            }
            for p in &ports.byproducts {
                joined.byproducts.push(crate::types::Byproduct {
                    at: at(p.at),
                    ..p.clone()
                });
                clear_port(&mut reserved, p.at, 1, &mut safe);
            }
            for p in &ports.seeds {
                joined.seeds.push(crate::types::Seed {
                    at: at(p.at),
                    craft_at: at(p.craft_at),
                    ..p.clone()
                });
            }
            if has_vaults {
                let vaults = joined.input_vaults.as_mut().unwrap();
                vaults.extend(ports.input_vaults.as_ref().unwrap().iter().map(|v| InputVault {
                    at: at(v.at),
                    ..v.clone()
                }));
            }
            if let Some(ex) = ports.excess {
                joined.excesses.as_mut().unwrap().push(at(ex));
                if let Some(side) = &ports.excess_side {
                    joined.excess_sides.get_or_insert_with(Vec::new).push(side.clone());
                }
                clear_port(&mut reserved, ex, 1, &mut safe);
            }
            if let (Some(src), Some(od)) = (&ports.overdrive, joined.overdrive.as_mut()) {
                od.at.extend(src.at.iter().map(|&p| at(p)));
                od.targets.extend(src.targets.iter().map(|&p| at(p)));
                od.feeds
                    .extend(src.feeds.iter().map(|ps| ps.iter().map(|&p| at(p)).collect::<Vec<_>>()));
            }
            i += 1;
        }
        // A projector fed from its own copy's outlet is part of that fuel line; keep it.
        if joined.overdrive.as_ref().is_some_and(|od| od.internal.is_none()) {
            let center = |occupied: &HashMap<Pt, usize>, arena: &[Tile], p: Pt| -> (f64, f64) {
                let t = &arena[occupied[&p]];
                let d = (t.size - 1) as f64 / 2.0 - half(t) as f64;
                (t.x as f64 + d, t.y as f64 + d)
            };
            let mut i = joined.overdrive.as_ref().unwrap().at.len() as isize - 1;
            while i >= 0 {
                let iu = i as usize;
                i -= 1;
                let od = joined.overdrive.as_ref().unwrap();
                let covered = od.targets.iter().all(|&p| {
                    let (x, y) = center(&occupied, &arena, p);
                    od.at.iter().enumerate().any(|(j, &a)| {
                        if iu == j {
                            return false;
                        }
                        let (cx, cy) = center(&occupied, &arena, a);
                        js::hypot2(cx - x, cy - y) <= od.range - 0.25
                    })
                });
                if !covered {
                    continue;
                }
                let removed: HashSet<Pt> = std::iter::once(od.at[iu]).chain(od.feeds[iu].iter().copied()).collect();
                for p in &od.feeds[iu] {
                    let t = &arena[occupied[p]];
                    let [dx, dy] = DIRS[t.rot as usize];
                    reserved.remove(&[t.x - dx, t.y - dy]);
                }
                let od = joined.overdrive.as_mut().unwrap();
                od.at.remove(iu);
                od.feeds.remove(iu);
                joined.powered.retain(|p| !removed.contains(p));
                for &n in &nodes {
                    let t = &mut arena[n];
                    let (nx, ny) = (t.x, t.y);
                    // JS: `n.config.links` throws on a node without links.
                    let links = t
                        .config
                        .as_mut()
                        .and_then(|c| c.links.as_mut())
                        .expect("JS: n.config.links");
                    links.retain(|&[dx, dy]| !removed.contains(&[nx + dx, ny + dy]));
                }
                let keys: Vec<String> = joined.items.keys().cloned().collect();
                for res in keys {
                    let ps = joined.items.get_mut(&res).unwrap();
                    ps.retain(|p| !removed.contains(&p.at));
                    if ps.is_empty() {
                        joined.items.shift_remove(&res);
                    }
                }
                let mut j = tiles.len() as isize - 1;
                while j >= 0 {
                    let ju = j as usize;
                    j -= 1;
                    let t = &arena[tiles[ju]];
                    if !removed.contains(&[t.x, t.y]) {
                        continue;
                    }
                    for dx in 0..t.size {
                        for dy in 0..t.size {
                            occupied.remove(&[t.x + dx - half(t), t.y + dy - half(t)]);
                        }
                    }
                    tiles.remove(ju);
                }
            }
        }
        if let Some(pf) = joined.power_feed {
            if !reserved.insert(pf) {
                safe = false;
            }
        }
        if !safe || reserved.iter().any(|k| occupied.contains_key(k)) {
            continue;
        }
        // An external feeder in a seam must not collect from the next
        // bank. A weaver can dump sideways into the feeder itself.
        if weaver_bank
            && reserved.iter().any(|&[x, y]| {
                DIRS.iter().any(|[dx, dy]| {
                    occupied
                        .get(&[x + dx, y + dy])
                        .is_some_and(|&i| arena[i].block == "phase-weaver")
                })
            })
        {
            continue;
        }
        // A bridge end or machine would unload into the belt at the next copy's port.
        if opts.clear_ports
            && reserved.iter().any(|&[x, y]| {
                let beside = DIRS.iter().filter_map(|[dx, dy]| occupied.get(&[x + dx, y + dy]));
                let copies: HashSet<_> = beside.map(|&i| &arena[i]).filter(|t| !is_node(t)).map(|t| t.copy).collect();
                copies.len() > 1
            })
        {
            continue;
        }
        // Do not let adjacent copies dump items or liquids into one another.
        for (&[x, y], &a) in &occupied {
            for [dx, dy] in [DIRS[R as usize], DIRS[U as usize]] {
                if let Some(&b) = occupied.get(&[x + dx, y + dy]) {
                    let (ta, tb) = (&arena[a], &arena[b]);
                    if ta.copy != tb.copy && !is_node(ta) && !is_node(tb) {
                        safe = false;
                    }
                }
            }
        }
        if native {
            for &ai in &tiles {
                let a = &arena[ai];
                if a.block != "duct-bridge" && a.block != "reinforced-bridge-conduit" {
                    continue;
                }
                let [dx, dy] = DIRS[a.rot as usize];
                for d in 1..=4 {
                    let b = occupied.get(&[a.x + dx * d, a.y + dy * d]).map(|&b| &arena[b]);
                    let Some(b) = b.filter(|b| b.block == a.block) else {
                        continue;
                    };
                    if b.copy != a.copy {
                        safe = false;
                    }
                    break;
                }
            }
        }
        if !safe {
            continue;
        }
        if !nodes.is_empty() && !native {
            let mut connected: HashSet<i32> = HashSet::from([0]);
            let node_range = |t: &Tile| {
                if t.block == "power-node-large" {
                    14.5
                } else {
                    RANGE as f64
                }
            };
            // The player's power source links to `ports.node`, so it keeps one link free.
            let root = ports.node;
            let node_max_links = |t: &Tile| {
                let max = if t.block == "power-node-large" { 15 } else { MAX_LINKS };
                max - usize::from(root == Some([t.x, t.y]))
            };
            let reach_box = |nx: i32, ny: i32, nsize: i32, bx: i32, by: i32, bsize: i32, range: f64| -> bool {
                let no = (nsize - 1) as f64 / 2.0 - js::floor_div(nsize - 1, 2) as f64;
                let bo = (bsize - 1) as f64 / 2.0 - js::floor_div(bsize - 1, 2) as f64;
                let bh = bsize as f64 / 2.0;
                let dx = js::max2(0.0, ((nx as f64 + no) - (bx as f64 + bo)).abs() - bh);
                let dy = js::max2(0.0, ((ny as f64 + no) - (by as f64 + bo)).abs() - bh);
                dx * dx + dy * dy <= range * range
            };
            let reach =
                |a: &Tile, bx: i32, by: i32, bsize: i32| reach_box(a.x, a.y, a.size, bx, by, bsize, node_range(a));
            let join = |arena: &mut Vec<Tile>, a: usize, b: usize| {
                let (ax, ay, bx, by) = (arena[a].x, arena[a].y, arena[b].x, arena[b].y);
                link_push(&mut arena[a], [bx - ax, by - ay]);
                link_push(&mut arena[b], [ax - bx, ay - by]);
            };
            let n_links = |t: &Tile| t.links().expect("JS: n.config.links").len();
            while (connected.len() as f64) < copies {
                let starts: Vec<usize> = nodes
                    .iter()
                    .copied()
                    .filter(|&n| {
                        connected.contains(&arena[n].copy.unwrap_or(-1))
                            && n_links(&arena[n]) < node_max_links(&arena[n])
                    })
                    .collect();
                let goals: Vec<usize> = nodes
                    .iter()
                    .copied()
                    .filter(|&n| {
                        !connected.contains(&arena[n].copy.unwrap_or(-1))
                            && n_links(&arena[n]) < node_max_links(&arena[n])
                    })
                    .collect();
                // (x, y, prev, origin)
                let mut queue: Vec<(i32, i32, Option<usize>, Option<usize>)> = starts
                    .iter()
                    .map(|&n| (arena[n].x, arena[n].y, None, Some(n)))
                    .collect();
                let mut seen: HashSet<Pt> = HashSet::new();
                let mut linked = false;
                let mut qi = 0;
                while qi < queue.len() {
                    let (px, py, _, origin) = queue[qi];
                    let b = goals.iter().copied().find(|&b| {
                        let bt = &arena[b];
                        match origin {
                            Some(o) => {
                                reach(&arena[o], bt.x, bt.y, bt.size)
                                    || reach(bt, arena[o].x, arena[o].y, arena[o].size)
                            }
                            None => reach_box(px, py, 1, bt.x, bt.y, bt.size, RANGE as f64) || reach(bt, px, py, 1),
                        }
                    });
                    if let Some(b) = b {
                        let bcopy = arena[b].copy;
                        let mut next = b;
                        let mut q = Some(qi);
                        while let Some(qq) = q {
                            let (qx, qy, qprev, qorigin) = queue[qq];
                            if let Some(o) = qorigin {
                                join(&mut arena, o, next);
                                break;
                            }
                            let n = Tile {
                                block: "power-node".into(),
                                x: qx,
                                y: qy,
                                size: 1,
                                rot: 0,
                                config: Some(Config {
                                    links: Some(vec![]),
                                    ..Default::default()
                                }),
                                copy: bcopy,
                                ..Default::default()
                            };
                            let id = arena.len();
                            arena.push(n);
                            join(&mut arena, id, next);
                            tiles.push(id);
                            nodes.push(id);
                            occupied.insert([qx, qy], id);
                            next = id;
                            q = qprev;
                        }
                        connected.insert(bcopy.unwrap_or(-1));
                        linked = true;
                        break;
                    }
                    let step_range = origin.map_or(RANGE, |o| {
                        if arena[o].block == "power-node-large" {
                            15
                        } else {
                            RANGE
                        }
                    });
                    for x in 0.max(px - step_range)..=(width - 1).min(px + step_range) {
                        for y in 0.max(py - step_range)..=(height - 1).min(py + step_range) {
                            let k = [x, y];
                            if !seen.contains(&k)
                                && !occupied.contains_key(&k)
                                && !reserved.contains(&k)
                                && match origin {
                                    Some(o) => reach(&arena[o], x, y, 1),
                                    None => reach_box(px, py, 1, x, y, 1, RANGE as f64),
                                }
                            {
                                seen.insert(k);
                                queue.push((x, y, Some(qi), None));
                            }
                        }
                    }
                    qi += 1;
                }
                if !linked {
                    safe = false;
                    break;
                }
            }
        }
        if !nodes.is_empty() && native {
            let power_feed = joined.power_feed.expect("JS: key(...joined.powerFeed) of undefined");
            let mut all: HashSet<Option<usize>> =
                powered.iter().copied().chain(nodes.iter().map(|&n| Some(n))).collect();
            let root = *occupied
                .get(&joined.node.expect("JS: key(...joined.node) of undefined"))
                .expect("JS: root");
            let mut linked: HashSet<usize> = HashSet::new();
            let ctx = BeamCtx { power_feed, node_block };
            ctx.visit(root, &arena, &occupied, &all, &mut linked);
            while linked.len() < all.len() {
                let mut winner: Option<Pt> = None;
                let mut coverage = linked.len();
                for y in 0..height {
                    for x in 0..width {
                        let k = [x, y];
                        if occupied.contains_key(&k) || reserved.contains(&k) {
                            continue;
                        }
                        let id = arena.len();
                        arena.push(Tile::new("beam-node", x, y, 0, 1));
                        occupied.insert(k, id);
                        all.insert(Some(id));
                        linked.clear();
                        ctx.visit(root, &arena, &occupied, &all, &mut linked);
                        if linked.contains(&id) && linked.len() - 1 > coverage {
                            winner = Some(k);
                            coverage = linked.len() - 1;
                        }
                        occupied.remove(&k);
                        all.remove(&Some(id));
                        arena.pop();
                    }
                }
                let Some([wx, wy]) = winner else {
                    safe = false;
                    break;
                };
                let id = arena.len();
                arena.push(Tile::new("beam-node", wx, wy, 0, 1));
                tiles.push(id);
                occupied.insert([wx, wy], id);
                all.insert(Some(id));
                linked.clear();
                ctx.visit(root, &arena, &occupied, &all, &mut linked);
            }
        }
        if safe {
            let candidate = Lay {
                tiles: tiles.iter().map(|&i| arena[i].clone()).collect(),
                width,
                height,
                ports: joined,
                phase: lay.phase,
                rows: lay.rows.clone(),
                cols: Some(cols),
                stacks: Some(rows),
                gap: Some(pitch),
                balanced_eight: Some(opts.balanced_eight),
                ..Default::default()
            };
            if let Some(mut result) = pack_inlets(&candidate, false, &IndexMap::new()) {
                // A receiving bridge dumps to every side, not just the
                // labeled OUT. Reject an inlet splitter against that face.
                if weaver_bank && (splitter_touches_outlet(&result, candidate.tiles.len()) || feeder_touches_weaver(&result))
                {
                    continue;
                }
                // A shrunk layout passes power on through its machines and phase conveyors.
                if !native && !one_grid(&result) {
                    continue;
                }
                let phased = result.clone();
                minimize_phases(&mut result, BUS_MAX);
                if !native && !one_grid(&result) {
                    result = phased;
                }
                if !native && copies_mix(&result) {
                    continue;
                }
                return Some(result);
            }
        }
    }
    None
}

/// Whether the power nodes' links hold every node and powered block in one grid.
fn one_grid(lay: &Lay) -> bool {
    let is_node = |t: &Tile| t.block == "power-node" || t.block == "power-node-large";
    let mut links: HashMap<Pt, Vec<Pt>> = HashMap::new();
    for t in lay.tiles.iter().filter(|t| is_node(t)) {
        let at = [t.x, t.y];
        links.entry(at).or_default();
        for [dx, dy] in t.links().into_iter().flatten() {
            let to = [t.x + dx, t.y + dy];
            links.entry(at).or_default().push(to);
            links.entry(to).or_default().push(at);
        }
    }
    let Some(&start) = links.keys().next() else { return true };
    let mut seen = HashSet::from([start]);
    let mut stack = vec![start];
    while let Some(p) = stack.pop() {
        stack.extend(links[&p].iter().copied().filter(|&q| seen.insert(q)));
    }
    seen.len() == links.len()
}

/// `a.config.links.push(d)` (a node built here always has links).
fn link_push(t: &mut Tile, d: Pt) {
    t.config
        .as_mut()
        .and_then(|c| c.links.as_mut())
        .expect("JS: a.config.links")
        .push(d);
}

/// The Erekir beam-node reachability walk (`visit`).
struct BeamCtx<'a> {
    power_feed: Pt,
    node_block: &'a str,
}

impl BeamCtx<'_> {
    fn visit(
        &self,
        t: usize,
        arena: &[Tile],
        occupied: &HashMap<Pt, usize>,
        all: &HashSet<Option<usize>>,
        linked: &mut HashSet<usize>,
    ) {
        if !linked.insert(t) {
            return;
        }
        let tile = &arena[t];
        let h = half(tile);
        for [dx, dy] in DIRS {
            for i in 0..tile.size {
                let x = if dx < 0 {
                    tile.x - h
                } else if dx > 0 {
                    tile.x - h + tile.size - 1
                } else {
                    tile.x - h + i
                };
                let y = if dy < 0 {
                    tile.y - h
                } else if dy > 0 {
                    tile.y - h + tile.size - 1
                } else {
                    tile.y - h + i
                };
                for d in 1..=10 {
                    let k = [x + dx * d, y + dy * d];
                    let b = occupied.get(&k).copied();
                    if k == self.power_feed {
                        break;
                    }
                    if !all.contains(&b) {
                        continue;
                    }
                    // JS: `isNode(b)` / `visit(undefined)` throw when b is an undefined `powered` entry.
                    let b = b.expect("JS: visit(undefined)");
                    if arena[t].block == self.node_block || arena[b].block == self.node_block {
                        self.visit(b, arena, occupied, all, linked);
                    }
                    break;
                }
            }
        }
    }
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_tile_copies(args: &[Value]) -> Result<Outcome, String> {
    let lay: Lay = arg(args, 0)?;
    let copies: f64 = arg(args, 1)?;
    let opts: TileCopiesOpts = arg_or_default(args, 2)?;
    let out = tile_copies(&lay, copies, &opts);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
