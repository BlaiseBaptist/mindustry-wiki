//! Stage-split producer-hub -> consumer-hub docking.
//! Docks a producer layout (outputting intermediate `interm_res`) next to a consumer layout
//! (taking `interm_res` as a raw input), wiring all outlets of `interm_res` into the consumer's
//! inlet(s) via bridge-conveyor or phase-conveyor, and linking power grids.

use std::collections::{BTreeMap, HashMap, HashSet, VecDeque};
use crate::router::{link_power_grids, phase_rays_valid};
use crate::types::*;

/// Try docking `prod_base` (producing `interm_res`) into `cons_base` (consuming `interm_res`).
/// Tries D4 orientations of both layouts and `dock_gap in 0..=2`.
pub fn dock_stage_pair(
    prod_base: &Layout,
    cons_base: &Layout,
    interm_res: &str,
    interm_rate: f64,
) -> Option<Layout> {
    let need_phase = interm_rate > BUS_MAX + 1e-9;
    let bridge_modes: &[bool] = if need_phase { &[true] } else { &[false, true] };
    let mut best: Option<Layout> = None;

    for rp in 0..4 {
        for &fp in &[false, true] {
            let prod = prod_base.transform(rp, fp);
            let p_port = match prod.ports.products.get(interm_res) {
                Some(p) if !p.outlets.is_empty() => p,
                _ => continue,
            };
            for rc in 0..4 {
                for &fc in &[false, true] {
                let cons = cons_base.transform(rc, fc);
                let c_inlets = match cons.ports.items.get(interm_res) {
                    Some(v) if v.len() == 1 => v,
                    Some(v) if v.len() == p_port.outlets.len() => {
                        let per_out = p_port.total_rate / (p_port.outlets.len() as f64);
                        if v.iter().all(|ci| ci.rate <= per_out + 1e-4) {
                            v
                        } else {
                            continue;
                        }
                    }
                    _ => continue,
                };
                let c_in = &c_inlets[0];
                let f_dir = match side_to_dir(&c_in.from) {
                    Some(d) => d,
                    None => continue,
                };
                let (fdx, fdy) = DIRS[f_dir];

                for &try_phase in bridge_modes {
                    let br_blk = if try_phase { PHASE } else { SERPULO_BRIDGE };
                    let max_d = if try_phase { 12 } else { 4 };

                    // Early skip if prod outlets cannot possibly reach c_in with standard bridge
                    for &dock_gap in &[0i32, 1, 2, 3] {
                        let mut positions: Vec<(i32, i32)> = Vec::new();
                        if fdx == -1 {
                            let ox = -prod.width - dock_gap;
                            positions.push((ox, 0));
                            positions.push((ox, cons.height - prod.height));
                            positions.push((ox, c_in.at.1 - p_port.outlets[0].at.1));
                        } else if fdx == 1 {
                            let ox = cons.width + dock_gap;
                            positions.push((ox, 0));
                            positions.push((ox, cons.height - prod.height));
                            positions.push((ox, c_in.at.1 - p_port.outlets[0].at.1));
                        } else if fdy == -1 {
                            let oy = -prod.height - dock_gap;
                            positions.push((0, oy));
                            positions.push((cons.width - prod.width, oy));
                            positions.push((c_in.at.0 - p_port.outlets[0].at.0, oy));
                        } else {
                            let oy = cons.height + dock_gap;
                            positions.push((0, oy));
                            positions.push((cons.width - prod.width, oy));
                            positions.push((c_in.at.0 - p_port.outlets[0].at.0, oy));
                        }
                        positions.sort();
                        positions.dedup();

                        for (dock_ox, dock_oy) in positions {
                            let min_x = 0.min(dock_ox);
                            let min_y = 0.min(dock_oy);
                            let tw = cons.width.max(dock_ox + prod.width) - min_x;
                            let th = cons.height.max(dock_oy + prod.height) - min_y;
                            if tw.max(th) > SCHEM_MAX {
                                continue;
                            }
                            if let Some(ref b) = best {
                                if tw * th > b.area() {
                                    continue;
                                }
                            }
                            if let Some(cand) = try_dock_stage(
                                &prod,
                                &cons,
                                dock_ox,
                                dock_oy,
                                dock_gap,
                                interm_res,
                                br_blk,
                                max_d,
                            ) {
                                if best.as_ref().map_or(true, |b| cand.better_than(b)) {
                                    best = Some(cand);
                                }
                            }
                        }
                    }
                }
                }
            }
        }
    }
    best
}

#[allow(clippy::too_many_arguments)]
fn try_dock_stage(
    prod: &Layout,
    cons: &Layout,
    dock_ox: i32,
    dock_oy: i32,
    dock_gap: i32,
    interm_res: &str,
    br_blk: &str,
    max_d: i32,
) -> Option<Layout> {
    let min_x = 0.min(dock_ox);
    let min_y = 0.min(dock_oy);
    let total_w = cons.width.max(dock_ox + prod.width) - min_x;
    let total_h = cons.height.max(dock_oy + prod.height) - min_y;
    if total_w.max(total_h) > SCHEM_MAX {
        return None;
    }

    let c_inlets = cons.ports.items.get(interm_res)?;
    let p_prod = prod.ports.products.get(interm_res)?;

    let mut tiles: Vec<Tile> = Vec::with_capacity(cons.tiles.len() + prod.tiles.len() + 12);
    let mut occ: HashMap<(i32, i32), usize> = HashMap::new();
    let mut tile_side: Vec<u8> = Vec::new(); // 0 = cons, 1 = prod, 2 = relay
    let mut in_target_indices: Vec<usize> = Vec::new();

    // Place consumer tiles
    for t in &cons.tiles {
        let mut nt = t.clone();
        nt.x -= min_x;
        nt.y -= min_y;
        let idx = tiles.len();
        for ci in c_inlets {
            if t.x == ci.at.0 && t.y == ci.at.1 {
                in_target_indices.push(idx);
            }
        }
        let off = lo(nt.size);
        for dx in 0..nt.size {
            for dy in 0..nt.size {
                occ.insert((nt.x + dx - off, nt.y + dy - off), idx);
            }
        }
        tiles.push(nt);
        tile_side.push(0);
    }
    if in_target_indices.len() != c_inlets.len() {
        return None;
    }

    // Place producer tiles
    let mut prod_out_indices: Vec<usize> = Vec::new();
    let mut prod_out_dirs: HashMap<usize, usize> = HashMap::new();
    for t in &prod.tiles {
        let mut nt = t.clone();
        nt.x += dock_ox - min_x;
        nt.y += dock_oy - min_y;
        let idx = tiles.len();
        for o in &p_prod.outlets {
            if t.x == o.at.0 && t.y == o.at.1 {
                prod_out_indices.push(idx);
                if let Some(d) = side_to_dir(&o.side) {
                    prod_out_dirs.insert(idx, d);
                }
            }
        }
        let off = lo(nt.size);
        for dx in 0..nt.size {
            for dy in 0..nt.size {
                let cell = (nt.x + dx - off, nt.y + dy - off);
                if occ.contains_key(&cell) {
                    return None;
                }
                occ.insert(cell, idx);
            }
        }
        tiles.push(nt);
        tile_side.push(1);
    }
    if prod_out_indices.len() != p_prod.outlets.len() {
        return None;
    }

    // At dock_gap == 0, ensure no cross-side item contamination (IO blocks touching foreign non-power blocks)
    if dock_gap == 0 {
        for (&(x, y), &ti) in &occ {
            let sa = tile_side[ti];
            let ba = tiles[ti].block.as_str();
            if ba == "power-node" || ba == "power-node-large" {
                continue;
            }
            for &(dx, dy) in &DIRS {
                if let Some(&nb) = occ.get(&(x + dx, y + dy)) {
                    if tile_side[nb] != sa {
                        let bb = tiles[nb].block.as_str();
                        if bb == "power-node" || bb == "power-node-large" {
                            continue;
                        }
                        // Allow ONLY if one is the prod_out and the other is in_target (direct 1-tile transfer)
                        if (prod_out_indices.contains(&ti) && in_target_indices.contains(&nb))
                            || (prod_out_indices.contains(&nb) && in_target_indices.contains(&ti))
                        {
                            continue;
                        }
                        // Any crafter/belt/bridge/unloader/hub touching across sides risks item leak
                        return None;
                    }
                }
            }
        }
    }

    // Collect all remaining external ports (excluding interm_res!)
    let mut new_items: BTreeMap<String, Vec<ItemPort>> = BTreeMap::new();
    let mut new_prods: BTreeMap<String, ProductPort> = BTreeMap::new();
    let mut ext_cells: HashSet<(i32, i32)> = HashSet::new();

    for (r, ps) in &cons.ports.items {
        if r == interm_res {
            continue;
        }
        for p in ps {
            let mut sp = p.clone();
            sp.at = (p.at.0 - min_x, p.at.1 - min_y);
            if let Some(d) = side_to_dir(&sp.from) {
                ext_cells.insert((sp.at.0 + DIRS[d].0, sp.at.1 + DIRS[d].1));
            }
            new_items.entry(r.clone()).or_default().push(sp);
        }
    }
    for (r, ps) in &prod.ports.items {
        for p in ps {
            let mut sp = p.clone();
            sp.at = (p.at.0 + dock_ox - min_x, p.at.1 + dock_oy - min_y);
            if let Some(d) = side_to_dir(&sp.from) {
                ext_cells.insert((sp.at.0 + DIRS[d].0, sp.at.1 + DIRS[d].1));
            }
            new_items.entry(r.clone()).or_default().push(sp);
        }
    }
    for (r, p) in &cons.ports.products {
        let mut sp = p.clone();
        for o in &mut sp.outlets {
            o.at = (o.at.0 - min_x, o.at.1 - min_y);
            o.mark = (o.mark.0 - min_x, o.mark.1 - min_y);
            if let Some(d) = side_to_dir(&o.side) {
                ext_cells.insert((o.at.0 + DIRS[d].0, o.at.1 + DIRS[d].1));
            }
        }
        new_prods.insert(r.clone(), sp);
    }
    for (r, p) in &prod.ports.products {
        if r == interm_res {
            continue;
        }
        let mut sp = p.clone();
        for o in &mut sp.outlets {
            o.at = (o.at.0 + dock_ox - min_x, o.at.1 + dock_oy - min_y);
            o.mark = (o.mark.0 + dock_ox - min_x, o.mark.1 + dock_oy - min_y);
            if let Some(d) = side_to_dir(&o.side) {
                ext_cells.insert((o.at.0 + DIRS[d].0, o.at.1 + DIRS[d].1));
            }
        }
        new_prods.insert(r.clone(), sp);
    }

    // Check external port reachability & isolation (no foreign block adjacent to any item inlet feeder cell!)
    for &ec in &ext_cells {
        if occ.contains_key(&ec) {
            return None;
        }
    }
    for ps in new_items.values() {
        for p in ps {
            if p.block == PHASE { continue; }
            let d = side_to_dir(&p.from)?;
            let ec = (p.at.0 + DIRS[d].0, p.at.1 + DIRS[d].1);
            let port_ti = occ.get(&p.at).copied();
            for &(adx, ady) in &DIRS {
                if let Some(&nb_ti) = occ.get(&(ec.0 + adx, ec.1 + ady)) {
                    if Some(nb_ti) != port_ti {
                        let b = tiles[nb_ti].block.as_str();
                        if b != "power-node" && b != "power-node-large" {
                            return None;
                        }
                    }
                }
            }
        }
    }

    // Convert all `in_target_indices` to `br_blk` receivers
    let mut new_phase_consumers: Vec<usize> = Vec::new();
    for &in_target_idx in &in_target_indices {
        let in_t = &tiles[in_target_idx];
        if in_t.block != br_blk {
            if in_t.block == "conveyor" || in_t.block == "titanium-conveyor" {
                let (ix, iy) = (in_t.x, in_t.y);
                let touch_hub = DIRS.iter().any(|&(dx, dy)| {
                    occ.get(&(ix + dx, iy + dy)).map_or(false, |&ti| {
                        tiles[ti].block == "vault" || tiles[ti].block == "container"
                    })
                });
                if !touch_hub {
                    return None;
                }
                tiles[in_target_idx].block = br_blk.to_string();
                tiles[in_target_idx].config = TileConfig::None;
                tiles[in_target_idx].rot = 0;
            } else if matches!(in_t.config, TileConfig::Point(_, _)) {
                return None;
            } else {
                tiles[in_target_idx].block = br_blk.to_string();
            }
            if br_blk == PHASE {
                new_phase_consumers.push(in_target_idx);
            }
        }
    }

    // Match each producer outlet to its nearest consumer inlet
    let mut pairs: Vec<(usize, usize)> = Vec::new();
    if in_target_indices.len() == 1 {
        for &po in &prod_out_indices {
            pairs.push((po, in_target_indices[0]));
        }
    } else {
        let mut used_in = vec![false; in_target_indices.len()];
        for &po in &prod_out_indices {
            let (sx, sy) = (tiles[po].x, tiles[po].y);
            let mut best_j = None;
            let mut best_d = i32::MAX;
            for (j, &ti) in in_target_indices.iter().enumerate() {
                if used_in[j] { continue; }
                let d = (tiles[ti].x - sx).abs() + (tiles[ti].y - sy).abs();
                if d < best_d {
                    best_d = d;
                    best_j = Some(j);
                }
            }
            let j = best_j?;
            used_in[j] = true;
            pairs.push((po, in_target_indices[j]));
        }
    }

    // Check which tiles are targeted by an upstream bridge Point link
    let mut targeted_by_bridge: HashSet<usize> = HashSet::new();
    for t in &tiles {
        if let TileConfig::Point(dx, dy) = t.config {
            if let Some(&ti) = occ.get(&(t.x + dx, t.y + dy)) {
                targeted_by_bridge.insert(ti);
            }
        }
    }
    // Also reject if any in_target_idx had its block type changed while being targeted by another bridge
    // (handled cleanly: if targeted_by_bridge, its block MUST already equal br_blk)
    for &in_target_idx in &in_target_indices {
        if targeted_by_bridge.contains(&in_target_idx) && tiles[in_target_idx].block != br_blk {
            return None;
        }
    }

    for (po_idx_orig, in_target_idx) in pairs {
        let (tx, ty) = (tiles[in_target_idx].x, tiles[in_target_idx].y);
        if matches!(tiles[po_idx_orig].config, TileConfig::Point(_, _)) {
            return None;
        }
        let po_idx = if tiles[po_idx_orig].block == br_blk {
            po_idx_orig
        } else if !targeted_by_bridge.contains(&po_idx_orig)
            && (tiles[po_idx_orig].block == "conveyor" || tiles[po_idx_orig].block == "titanium-conveyor")
        {
            // Standalone 1-tile output conveyor: safe to replace with br_blk directly
            tiles[po_idx_orig].block = br_blk.to_string();
            tiles[po_idx_orig].rot = 0;
            if br_blk == PHASE {
                new_phase_consumers.push(po_idx_orig);
            }
            po_idx_orig
        } else {
            // po_idx_orig is a bridge receiver of a different type! Keep it intact and place a new br_blk
            // sender 1 tile ahead along its output direction so it dumps cleanly into the new sender!
            let out_d = *prod_out_dirs.get(&po_idx_orig)?;
            let (dx, dy) = DIRS[out_d];
            let (nx, ny) = (tiles[po_idx_orig].x + dx, tiles[po_idx_orig].y + dy);
            if nx < -1 || ny < -1 || nx > total_w || ny > total_h {
                return None;
            }
            if occ.contains_key(&(nx, ny)) || ext_cells.contains(&(nx, ny)) {
                return None;
            }
            // Ensure the new sender doesn't touch any foreign non-power block except po_idx_orig
            let bad_nb = DIRS.iter().any(|&(adx, ady)| {
                occ.get(&(nx + adx, ny + ady)).map_or(false, |&ti| {
                    if ti == po_idx_orig { return false; }
                    let b = tiles[ti].block.as_str();
                    b != "power-node" && b != "power-node-large"
                })
            });
            if bad_nb {
                return None;
            }
            tiles[po_idx_orig].rot = out_d;
            let new_idx = tiles.len();
            tiles.push(Tile {
                block: br_blk.to_string(),
                x: nx,
                y: ny,
                rot: 0,
                size: 1,
                config: TileConfig::None,
                item_tag: Some(interm_res.to_string()),
            });
            tile_side.push(2);
            occ.insert((nx, ny), new_idx);
            if br_blk == PHASE {
                new_phase_consumers.push(new_idx);
            }
            new_idx
        };
        let (sx, sy) = (tiles[po_idx].x, tiles[po_idx].y);
        let dist = (tx - sx).abs() + (ty - sy).abs();
        if dist <= max_d && (tx == sx || ty == sy) && dist > 0 {
            tiles[po_idx].config = TileConfig::Point(tx - sx, ty - sy);
        } else {
            // BFS relay bridges inside bounding box avoiding all occupied & ext_cells & non-power neighbors
            let path = stage_bridge_bfs(sx, sy, tx, ty, max_d, total_w, total_h, &occ, &ext_cells, &tiles)?;
            let mut cur = po_idx;
            for &(rx, ry) in &path[1..path.len() - 1] {
                let r_idx = tiles.len();
                tiles.push(Tile {
                    block: br_blk.to_string(),
                    x: rx,
                    y: ry,
                    rot: 0,
                    size: 1,
                    config: TileConfig::None,
                    item_tag: Some(interm_res.to_string()),
                });
                tile_side.push(2);
                occ.insert((rx, ry), r_idx);
                if br_blk == PHASE {
                    new_phase_consumers.push(r_idx);
                }
                let (cx, cy) = (tiles[cur].x, tiles[cur].y);
                tiles[cur].config = TileConfig::Point(rx - cx, ry - cy);
                cur = r_idx;
            }
            let (cx, cy) = (tiles[cur].x, tiles[cur].y);
            tiles[cur].config = TileConfig::Point(tx - cx, ty - cy);
        }
    }

    // Re-normalize coordinates in case a sender bridge expanded bbox by 1 tile
    let mut gx0 = 0i32;
    let mut gy0 = 0i32;
    let mut gx1 = total_w;
    let mut gy1 = total_h;
    for t in &tiles {
        let off = lo(t.size);
        gx0 = gx0.min(t.x - off);
        gy0 = gy0.min(t.y - off);
        gx1 = gx1.max(t.x - off + t.size);
        gy1 = gy1.max(t.y - off + t.size);
    }
    let total_w = gx1 - gx0;
    let total_h = gy1 - gy0;
    if total_w.max(total_h) > SCHEM_MAX {
        return None;
    }
    if gx0 != 0 || gy0 != 0 {
        for t in &mut tiles {
            t.x -= gx0;
            t.y -= gy0;
        }
        for ps in new_items.values_mut() {
            for p in ps.iter_mut() {
                p.at.0 -= gx0;
                p.at.1 -= gy0;
            }
        }
        for p in new_prods.values_mut() {
            for o in p.outlets.iter_mut() {
                o.at.0 -= gx0;
                o.at.1 -= gy0;
                o.mark.0 -= gx0;
                o.mark.1 -= gy0;
            }
        }
        occ.clear();
        for (i, t) in tiles.iter().enumerate() {
            let off = lo(t.size);
            for dx in 0..t.size {
                for dy in 0..t.size {
                    occ.insert((t.x + dx - off, t.y + dy - off), i);
                }
            }
        }
        ext_cells = ext_cells.into_iter().map(|(x, y)| (x - gx0, y - gy0)).collect();
    }

    // Verify all external non-phase inlets and product outlets have clear rays to exterior
    for ps in new_items.values() {
        for p in ps {
            let d = side_to_dir(&p.from)?;
            if p.block == PHASE {
                continue;
            }
            let (dx, dy) = DIRS[d];
            let mut cx = p.at.0 + dx;
            let mut cy = p.at.1 + dy;
            while cx >= 0 && cy >= 0 && cx < total_w && cy < total_h {
                if occ.contains_key(&(cx, cy)) {
                    return None;
                }
                cx += dx;
                cy += dy;
            }
        }
    }
    for p in new_prods.values() {
        for o in &p.outlets {
            let d = side_to_dir(&o.side)?;
            let (dx, dy) = DIRS[d];
            let mut cx = o.at.0 + dx;
            let mut cy = o.at.1 + dy;
            while cx >= 0 && cy >= 0 && cx < total_w && cy < total_h {
                if occ.contains_key(&(cx, cy)) {
                    return None;
                }
                cx += dx;
                cy += dy;
            }
        }
    }

    // Power any newly created phase-conveyors
    let mut pn_ids: Vec<usize> = tiles
        .iter()
        .enumerate()
        .filter(|(_, t)| t.block == "power-node" || t.block == "power-node-large")
        .map(|(i, _)| i)
        .collect();

    for &pc in &new_phase_consumers {
        let (px, py) = (tiles[pc].x, tiles[pc].y);
        let mut linked = false;
        for &ni in &pn_ids {
            let is_large = tiles[ni].block == "power-node-large";
            let range = if is_large { 14.5 } else { 5.8 };
            let cap = if is_large { MAX_LARGE_LINKS - 2 } else { MAX_SMALL_LINKS - 2 };
            let nx = tiles[ni].x as f64 + if is_large { 0.5 } else { 0.0 };
            let ny = tiles[ni].y as f64 + if is_large { 0.5 } else { 0.0 };
            if (px as f64 - nx).hypot(py as f64 - ny) <= range {
                let dx = px - tiles[ni].x;
                let dy = py - tiles[ni].y;
                if let TileConfig::Links(ref mut links) = tiles[ni].config {
                    if links.contains(&(dx, dy)) {
                        linked = true;
                        break;
                    }
                    if links.len() < cap {
                        links.push((dx, dy));
                        linked = true;
                        break;
                    }
                }
            }
        }
        if !linked {
            // Place a 1x1 power-node within range 5.8 inside the bounding box
            let mut placed_pn = None;
            'find_pn: for rad in 1..=5 {
                for dx in -rad..=rad {
                    for dy in -rad..=rad {
                        let (nx, ny) = (px + dx, py + dy);
                        if nx < 0 || ny < 0 || nx >= total_w || ny >= total_h {
                            continue;
                        }
                        if occ.contains_key(&(nx, ny)) || ext_cells.contains(&(nx, ny)) {
                            continue;
                        }
                        if ((dx * dx + dy * dy) as f64).sqrt() <= 5.8 {
                            placed_pn = Some((nx, ny));
                            break 'find_pn;
                        }
                    }
                }
            }
            let (nx, ny) = placed_pn?;
            let n_idx = tiles.len();
            tiles.push(Tile {
                block: "power-node".to_string(),
                x: nx,
                y: ny,
                rot: 0,
                size: 1,
                config: TileConfig::Links(vec![(px - nx, py - ny)]),
                item_tag: None,
            });
            occ.insert((nx, ny), n_idx);
            pn_ids.push(n_idx);
        }
    }

    if !link_power_grids(&mut tiles, &pn_ids, total_w, total_h) {
        return None;
    }

    let node_pos = tiles
        .iter()
        .find(|t| t.block == "power-node-large" || t.block == "power-node")
        .map(|t| (t.x, t.y));
    let mut all_powered: Vec<(i32, i32)> = Vec::new();
    for &(px, py) in &cons.ports.powered {
        all_powered.push((px - min_x - gx0, py - min_y - gy0));
    }
    for &(px, py) in &prod.ports.powered {
        all_powered.push((px + dock_ox - min_x - gx0, py + dock_oy - min_y - gy0));
    }
    for &pc in &new_phase_consumers {
        let pos = (tiles[pc].x, tiles[pc].y);
        if !all_powered.contains(&pos) {
            all_powered.push(pos);
        }
    }

    let ports = Ports {
        items: new_items,
        products: new_prods,
        node: node_pos,
        powered: all_powered,
    };

    // Final isolation check: no item-inlet feeder cell adjacent to any product-outlet counter cell
    let mut out_ext_cells: Vec<(i32, i32)> = Vec::new();
    for p in ports.products.values() {
        for o in &p.outlets {
            if let Some(d) = side_to_dir(&o.side) {
                let oc = (o.at.0 + DIRS[d].0, o.at.1 + DIRS[d].1);
                let out_ti = occ.get(&o.at).copied();
                for &(adx, ady) in &DIRS {
                    if let Some(&nb_ti) = occ.get(&(oc.0 + adx, oc.1 + ady)) {
                        if Some(nb_ti) != out_ti {
                            let b = tiles[nb_ti].block.as_str();
                            if b != "power-node" && b != "power-node-large" {
                                return None;
                            }
                        }
                    }
                }
                out_ext_cells.push(oc);
            }
        }
    }
    for ps in ports.items.values() {
        for p in ps {
            if let Some(d) = side_to_dir(&p.from) {
                let fc = (p.at.0 + DIRS[d].0, p.at.1 + DIRS[d].1);
                for &oc in &out_ext_cells {
                    if (fc.0 - oc.0).abs() + (fc.1 - oc.1).abs() <= 1 {
                        return None;
                    }
                }
            }
        }
    }
    // Final isolation check: no non-power block adjacent to any non-phase item-inlet feeder cell
    for ps in &ports.items {
        for p in ps.1 {
            if p.block == PHASE { continue; }
            let d = side_to_dir(&p.from)?;
            let ec = (p.at.0 + DIRS[d].0, p.at.1 + DIRS[d].1);
            let port_ti = occ.get(&p.at).copied();
            for &(adx, ady) in &DIRS {
                if let Some(&nb_ti) = occ.get(&(ec.0 + adx, ec.1 + ady)) {
                    if Some(nb_ti) != port_ti {
                        let b = tiles[nb_ti].block.as_str();
                        if b != "power-node" && b != "power-node-large" {
                            return None;
                        }
                    }
                }
            }
        }
    }
    if !phase_rays_valid(&tiles, &ports.items, &ports.products) {
        return None;
    }

    let phase_count = tiles.iter().filter(|t| t.block == PHASE).count();
    Some(Layout {
        tiles,
        width: total_w,
        height: total_h,
        phase_count,
        ports,
    })
}

#[allow(clippy::too_many_arguments)]
fn stage_bridge_bfs(
    sx: i32,
    sy: i32,
    tx: i32,
    ty: i32,
    max_d: i32,
    w: i32,
    h: i32,
    occ: &HashMap<(i32, i32), usize>,
    ext_cells: &HashSet<(i32, i32)>,
    tiles: &[Tile],
) -> Option<Vec<(i32, i32)>> {
    let mut q: VecDeque<usize> = VecDeque::new();
    let mut nodes: Vec<(i32, i32, Option<usize>, usize)> = vec![(sx, sy, None, 0)];
    let mut seen: HashSet<(i32, i32)> = HashSet::new();
    seen.insert((sx, sy));
    q.push_back(0);

    while let Some(qi) = q.pop_front() {
        let (x, y, _, hops) = nodes[qi];
        if hops >= 5 {
            continue;
        }
        for &(dx, dy) in &DIRS {
            for d in 1..=max_d {
                let nx = x + dx * d;
                let ny = y + dy * d;
                if nx == tx && ny == ty {
                    let mut path = vec![(tx, ty)];
                    let mut cur = Some(qi);
                    while let Some(ci) = cur {
                        path.push((nodes[ci].0, nodes[ci].1));
                        cur = nodes[ci].2;
                    }
                    path.reverse();
                    return Some(path);
                }
                if nx < 0 || ny < 0 || nx >= w || ny >= h {
                    continue;
                }
                if seen.contains(&(nx, ny)) || occ.contains_key(&(nx, ny)) || ext_cells.contains(&(nx, ny)) {
                    continue;
                }
                // Keep relay bridge isolated from all non-power blocks so it never picks up foreign items
                let touch_foreign = DIRS.iter().any(|&(adx, ady)| {
                    occ.get(&(nx + adx, ny + ady)).map_or(false, |&ti| {
                        let b = tiles[ti].block.as_str();
                        b != "power-node" && b != "power-node-large"
                    })
                });
                if touch_foreign {
                    continue;
                }
                seen.insert((nx, ny));
                let ni = nodes.len();
                nodes.push((nx, ny, Some(qi), hops + 1));
                q.push_back(ni);
            }
        }
    }
    None
}
