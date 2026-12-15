//! Compact wet water-panel builder and 0-gap docking onto a dry hub layout.

use std::collections::{BTreeMap, HashMap, HashSet, VecDeque};
use crate::router::{link_power_grids, phase_rays_valid};
use crate::types::*;

pub struct WetSplit {
    pub dry_input: FactoryInput,
    pub wet_extr: Option<StageInput>,
    pub wet_cons: Option<StageInput>,
    pub wet_out_res: String,
    pub wet_out_rate: f64,
}

/// Split optional internal `water-extractor` + pure-water item producer (e.g. `cultivator`)
/// from the dry stages, injecting the wet output item as a raw input into the dry factory.
pub fn split_wet_stages(input: &FactoryInput) -> WetSplit {
    let wet_extr: Vec<StageInput> = input
        .stages
        .iter()
        .filter(|s| s.block == "water-extractor" && s.inputs.is_empty() && s.item_outputs.is_empty())
        .cloned()
        .collect();
    let wet_cons: Vec<StageInput> = if !wet_extr.is_empty() {
        input
            .stages
            .iter()
            .filter(|s| {
                s.inputs.is_empty()
                    && s.liquid_inputs.len() == 1
                    && s.liquid_inputs.contains_key("water")
                    && s.item_outputs.len() == 1
            })
            .cloned()
            .collect()
    } else {
        Vec::new()
    };

    if wet_extr.len() == 1 && wet_cons.len() == 1 {
        let extr = wet_extr[0].clone();
        let cons = wet_cons[0].clone();
        let (wet_out_res, &per_rate) = cons.item_outputs.iter().next().unwrap();
        let wet_out_res = wet_out_res.clone();
        let wet_out_rate = per_rate * cons.run;

        let dry_stages: Vec<StageInput> = input
            .stages
            .iter()
            .filter(|s| s.block != extr.block && s.block != cons.block)
            .cloned()
            .collect();
        let mut dry_raw = input.raw.clone();
        *dry_raw.entry(wet_out_res.clone()).or_insert(0.0) += wet_out_rate;

        WetSplit {
            dry_input: FactoryInput {
                stages: dry_stages,
                raw: dry_raw,
                products: input.products.clone(),
                no_excess: input.no_excess,
            },
            wet_extr: Some(extr),
            wet_cons: Some(cons),
            wet_out_res,
            wet_out_rate,
        }
    } else {
        WetSplit {
            dry_input: input.clone(),
            wet_extr: None,
            wet_cons: None,
            wet_out_res: String::new(),
            wet_out_rate: 0.0,
        }
    }
}

/// Build a compact wet panel and dock it onto `dry_base` (trying all 8 D4 orientations of `dry_base`,
/// 1-row and 2-row wet panel shapes, 0-gap and 1-gap docking, and standard vs phase bridges).
pub fn dock_wet_panel(
    dry_base: &Layout,
    extr_stage: &StageInput,
    cul_stage: &StageInput,
    wet_out_res: &str,
    wet_out_rate: f64,
) -> Option<Layout> {
    let n_cul = cul_stage.count;
    let n_extr = extr_stage.count;
    let wet_blocks = n_cul + n_extr;
    if wet_blocks == 0 {
        return Some(dry_base.clone());
    }

    let need_phase = wet_out_rate > BUS_MAX + 1e-9;
    let mut best: Option<Layout> = None;

    // Try all 8 D4 orientations of the dry layout so the wet inlet faces any convenient side
    for rot90 in 0..4 {
        for &flip_x in &[false, true] {
            let dry = dry_base.transform(rot90, flip_x);
            let in_ports = match dry.ports.items.get(wet_out_res) {
                Some(v) if v.len() == 1 => v,
                _ => continue,
            };
            let in_port = &in_ports[0];
            let f_dir = match side_to_dir(&in_port.from) {
                Some(d) => d,
                None => continue,
            };
            let (fdx, fdy) = DIRS[f_dir];

            // Try 2-row (compact) and 1-row (for small counts)
            let mut row_modes: Vec<bool> = vec![true];
            if wet_blocks <= 6 {
                row_modes.push(false);
            }

            let bridge_modes: &[bool] = if need_phase { &[true] } else { &[false, true] };

            for &two_row in &row_modes {
                let cols_w = if two_row {
                    (wet_blocks + 1) / 2
                } else {
                    wet_blocks
                };
                let bottom_count = if two_row { wet_blocks - cols_w } else { 0 };
                let all_cul_top = n_cul <= cols_w;

                // Build kind_list: first cols_w are top row, remaining are bottom row
                let mut kind_is_cul = vec![false; wet_blocks];
                if all_cul_top {
                    let span_cols = if two_row {
                        n_cul.max(bottom_count)
                    } else {
                        cols_w
                    };
                    for ci in 0..n_cul {
                        let idx = (((ci as f64 + 0.5) * span_cols as f64 / n_cul as f64).floor()
                            as usize)
                            .min(cols_w - 1);
                        kind_is_cul[idx] = true;
                    }
                    // Guarantee exact count of cultivators if rounding collided
                    let mut cur = kind_is_cul.iter().filter(|&&b| b).count();
                    for i in 0..cols_w {
                        if cur >= n_cul {
                            break;
                        }
                        if !kind_is_cul[i] {
                            kind_is_cul[i] = true;
                            cur += 1;
                        }
                    }
                } else {
                    for ci in 0..n_cul {
                        let idx = (((ci as f64 + 0.5) * wet_blocks as f64 / n_cul as f64).floor()
                            as usize)
                            .min(wet_blocks - 1);
                        kind_is_cul[idx] = true;
                    }
                    let mut cur = kind_is_cul.iter().filter(|&&b| b).count();
                    for i in 0..wet_blocks {
                        if cur >= n_cul {
                            break;
                        }
                        if !kind_is_cul[i] {
                            kind_is_cul[i] = true;
                            cur += 1;
                        }
                    }
                }

                // Compact vertical geometry:
                // - If two_row && all_cul_top: bottom at y=0..1, spine at y=2, top at y=3..4, bridges at y=5 => H=6!
                // - If two_row && !all_cul_top: bridges at y=0, bottom at y=1..2, spine at y=3, top at y=4..5, bridges at y=6 => H=7
                // - If !two_row: spine at y=0, top at y=1..2, bridges at y=3 => H=4!
                let (bot_y, spine_y, top_y, panel_h) = if two_row {
                    if all_cul_top {
                        (0, 2, 3, 6)
                    } else {
                        (1, 3, 4, 7)
                    }
                } else {
                    (0, 0, 1, 4)
                };
                let panel_w = (cols_w as i32) * 2;

                // Build local panel tiles
                let mut w_tiles: Vec<Tile> = Vec::new();
                let mut cul_coords: Vec<(i32, i32)> = Vec::new();

                for i in 0..cols_w {
                    let bx = (i as i32) * 2;
                    let is_cul = kind_is_cul[i];
                    let blk = if is_cul {
                        cul_stage.block.as_str()
                    } else {
                        extr_stage.block.as_str()
                    };
                    w_tiles.push(Tile {
                        block: blk.to_string(),
                        x: bx,
                        y: top_y,
                        rot: 0,
                        size: 2,
                        config: TileConfig::None,
                        item_tag: None,
                    });
                    if is_cul {
                        cul_coords.push((bx, top_y));
                    }
                }
                if two_row {
                    for i in 0..bottom_count {
                        let bx = (i as i32) * 2;
                        let is_cul = kind_is_cul[cols_w + i];
                        let blk = if is_cul {
                            cul_stage.block.as_str()
                        } else {
                            extr_stage.block.as_str()
                        };
                        w_tiles.push(Tile {
                            block: blk.to_string(),
                            x: bx,
                            y: bot_y,
                            rot: 0,
                            size: 2,
                            config: TileConfig::None,
                            item_tag: None,
                        });
                        if is_cul {
                            cul_coords.push((bx, bot_y));
                        }
                    }
                }
                for sx in 0..panel_w {
                    w_tiles.push(Tile {
                        block: "liquid-router".to_string(),
                        x: sx,
                        y: spine_y,
                        rot: 0,
                        size: 1,
                        config: TileConfig::None,
                        item_tag: None,
                    });
                }

                // Collect external dry port cells that must remain clear
                let mut dry_ext_cells: Vec<(i32, i32)> = Vec::new();
                for (r, ps) in &dry.ports.items {
                    if r == wet_out_res {
                        continue;
                    }
                    for p in ps {
                        if let Some(d) = side_to_dir(&p.from) {
                            dry_ext_cells.push((p.at.0 + DIRS[d].0, p.at.1 + DIRS[d].1));
                        }
                    }
                }
                for p in dry.ports.products.values() {
                    for o in &p.outlets {
                        if let Some(d) = side_to_dir(&o.side) {
                            dry_ext_cells.push((o.at.0 + DIRS[d].0, o.at.1 + DIRS[d].1));
                        }
                    }
                }

                for &try_phase in bridge_modes {
                    let w_bridge = if try_phase { PHASE } else { SERPULO_BRIDGE };
                    let w_max_d: i32 = if try_phase { 12 } else { 4 };

                    // Try docking with gap = 0 and gap = 1
                    for &dock_gap in &[0i32, 1i32] {
                        // Candidate alignments along the docking axis
                        let mut dock_positions: Vec<(i32, i32)> = Vec::new();
                        if fdx == -1 {
                            let ox = -panel_w - dock_gap;
                            dock_positions.push((ox, 0));
                            dock_positions.push((ox, dry.height - panel_h));
                            dock_positions.push((ox, in_port.at.1 - panel_h + 1));
                        } else if fdx == 1 {
                            let ox = dry.width + dock_gap;
                            dock_positions.push((ox, 0));
                            dock_positions.push((ox, dry.height - panel_h));
                            dock_positions.push((ox, in_port.at.1 - panel_h + 1));
                        } else if fdy == -1 {
                            let oy = -panel_h - dock_gap;
                            dock_positions.push((0, oy));
                            dock_positions.push((dry.width - panel_w, oy));
                            dock_positions.push((in_port.at.0 - panel_w / 2, oy));
                        } else {
                            let oy = dry.height + dock_gap;
                            dock_positions.push((0, oy));
                            dock_positions.push((dry.width - panel_w, oy));
                            dock_positions.push((in_port.at.0 - panel_w / 2, oy));
                        }
                        dock_positions.sort();
                        dock_positions.dedup();

                        for (dock_ox, dock_oy) in dock_positions {
                            if let Some(cand) = try_merge_wet(
                                &dry,
                                &w_tiles,
                                &cul_coords,
                                spine_y,
                                panel_w,
                                panel_h,
                                dock_ox,
                                dock_oy,
                                &dry_ext_cells,
                                wet_out_res,
                                w_bridge,
                                w_max_d,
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

    best
}

#[allow(clippy::too_many_arguments)]
fn try_merge_wet(
    dry: &Layout,
    w_tiles: &[Tile],
    cul_coords: &[(i32, i32)],
    spine_y: i32,
    panel_w: i32,
    panel_h: i32,
    dock_ox: i32,
    dock_oy: i32,
    dry_ext_cells: &[(i32, i32)],
    wet_out_res: &str,
    w_bridge: &str,
    w_max_d: i32,
) -> Option<Layout> {
    let in_port = &dry.ports.items.get(wet_out_res)?[0];
    let min_x = 0.min(dock_ox);
    let min_y = 0.min(dock_oy);
    let total_w = dry.width.max(dock_ox + panel_w) - min_x;
    let total_h = dry.height.max(dock_oy + panel_h) - min_y;
    if total_w.max(total_h) > SCHEM_MAX {
        return None;
    }

    // Check dry external port cells aren't covered by wet panel tiles
    for &(ex, ey) in dry_ext_cells {
        for t in w_tiles {
            let off = lo(t.size);
            let tx0 = dock_ox + t.x - off;
            let ty0 = dock_oy + t.y - off;
            if ex >= tx0 && ex < tx0 + t.size && ey >= ty0 && ey < ty0 + t.size {
                return None;
            }
        }
    }

    let mut merged: Vec<Tile> = Vec::with_capacity(dry.tiles.len() + w_tiles.len() + 16);
    let mut occ: HashMap<(i32, i32), usize> = HashMap::new();
    let mut dry_non_hub_indices: HashSet<usize> = HashSet::new();
    let mut in_target_idx: Option<usize> = None;

    for t in &dry.tiles {
        let mut c = t.clone();
        c.x -= min_x;
        c.y -= min_y;
        let idx = merged.len();
        let is_in = t.x == in_port.at.0 && t.y == in_port.at.1;
        if is_in {
            in_target_idx = Some(idx);
        } else if t.block != "vault"
            && t.block != "container"
            && !t.block.starts_with("power-node")
        {
            dry_non_hub_indices.insert(idx);
        }
        let off = lo(c.size);
        for dx in 0..c.size {
            for dy in 0..c.size {
                occ.insert((c.x + dx - off, c.y + dy - off), idx);
            }
        }
        merged.push(c);
    }
    let in_target_idx = in_target_idx?;

    let mut wet_consumers: Vec<usize> = Vec::new();
    for t in w_tiles {
        let mut c = t.clone();
        c.x += dock_ox - min_x;
        c.y += dock_oy - min_y;
        let idx = merged.len();
        let off = lo(c.size);
        for dx in 0..c.size {
            for dy in 0..c.size {
                let cell = (c.x + dx - off, c.y + dy - off);
                if occ.contains_key(&cell) {
                    return None;
                }
                occ.insert(cell, idx);
            }
        }
        if c.block != "liquid-router" {
            wet_consumers.push(idx);
        }
        merged.push(c);
    }

    let dry_ext_set: HashSet<(i32, i32)> = dry_ext_cells
        .iter()
        .map(|&(ex, ey)| (ex - min_x, ey - min_y))
        .collect();

    // Prevent any cultivator (which outputs on all 4 sides) from touching a dry non-hub tile or dry external port cell
    for &(cx, cy) in cul_coords {
        let ax = cx + dock_ox - min_x;
        let ay = cy + dock_oy - min_y;
        for dx in 0..2 {
            for dy in 0..2 {
                let (ux, uy) = (ax + dx, ay + dy);
                for &(ddx, ddy) in &DIRS {
                    let nb = (ux + ddx, uy + ddy);
                    if dry_ext_set.contains(&nb) {
                        return None;
                    }
                    if let Some(&ti) = occ.get(&nb) {
                        if dry_non_hub_indices.contains(&ti) {
                            return None;
                        }
                    }
                }
            }
        }
    }

    let wet_bridge_free = |x: i32, y: i32, occ: &HashMap<(i32, i32), usize>| -> bool {
        if occ.contains_key(&(x, y)) || dry_ext_set.contains(&(x, y)) {
            return false;
        }
        !DIRS.iter().any(|&(dx, dy)| {
            occ.get(&(x + dx, y + dy))
                .map_or(false, |&ti| dry_non_hub_indices.contains(&ti))
        })
    };

    // Convert inlet target tile to `w_bridge` receiver
    {
        let in_t = &mut merged[in_target_idx];
        if in_t.block != w_bridge {
            if in_t.block == "conveyor" || in_t.block == "titanium-conveyor" {
                let ix = in_t.x;
                let iy = in_t.y;
                let touch_hub = DIRS.iter().any(|&(dx, dy)| {
                    occ.get(&(ix + dx, iy + dy)).map_or(false, |&ti| {
                        merged[ti].block == "vault" || merged[ti].block == "container"
                    })
                });
                if !touch_hub {
                    return None;
                }
                merged[in_target_idx].block = w_bridge.to_string();
                merged[in_target_idx].config = TileConfig::None;
                merged[in_target_idx].rot = 0;
            } else if matches!(in_t.config, TileConfig::Point(_, _)) {
                return None;
            } else {
                in_t.block = w_bridge.to_string();
            }
        }
        if merged[in_target_idx].block == PHASE {
            wet_consumers.push(in_target_idx);
        }
    }

    // Place collector bridges on each cultivator and chain them together
    let mut prev_col: Option<usize> = None;
    for &(cx, cy) in cul_coords {
        let ax = cx + dock_ox - min_x;
        let ay = cy + dock_oy - min_y;
        let cand_y = if cy >= spine_y { ay + 2 } else { ay - 1 };
        // Try ax and ax+1 along the 2-wide cultivator edge
        let mut chosen_x = None;
        for &try_x in &[ax, ax + 1] {
            if try_x >= 0
                && try_x < total_w
                && cand_y >= 0
                && cand_y < total_h
                && wet_bridge_free(try_x, cand_y, &occ)
            {
                chosen_x = Some(try_x);
                break;
            }
        }
        let bx = chosen_x?;
        let bt_idx = merged.len();
        merged.push(Tile {
            block: w_bridge.to_string(),
            x: bx,
            y: cand_y,
            rot: 0,
            size: 1,
            config: TileConfig::None,
            item_tag: Some(wet_out_res.to_string()),
        });
        occ.insert((bx, cand_y), bt_idx);
        if w_bridge == PHASE {
            wet_consumers.push(bt_idx);
        }

        if let Some(prev_idx) = prev_col {
            let px = merged[prev_idx].x;
            let py = merged[prev_idx].y;
            let dist = (bx - px).abs() + (cand_y - py).abs();
            if dist <= w_max_d && (bx == px || cand_y == py) {
                merged[prev_idx].config = TileConfig::Point(bx - px, cand_y - py);
            } else {
                // BFS relay between prev_col and bt_idx
                let path = wet_bridge_bfs(
                    px,
                    py,
                    bx,
                    cand_y,
                    w_max_d,
                    total_w,
                    total_h,
                    &occ,
                    &dry_ext_set,
                    &dry_non_hub_indices,
                )?;
                let mut cur_idx = prev_idx;
                for &(rx, ry) in &path[1..path.len() - 1] {
                    let r_idx = merged.len();
                    merged.push(Tile {
                        block: w_bridge.to_string(),
                        x: rx,
                        y: ry,
                        rot: 0,
                        size: 1,
                        config: TileConfig::None,
                        item_tag: Some(wet_out_res.to_string()),
                    });
                    occ.insert((rx, ry), r_idx);
                    if w_bridge == PHASE {
                        wet_consumers.push(r_idx);
                    }
                    let cx0 = merged[cur_idx].x;
                    let cy0 = merged[cur_idx].y;
                    merged[cur_idx].config = TileConfig::Point(rx - cx0, ry - cy0);
                    cur_idx = r_idx;
                }
                let cx0 = merged[cur_idx].x;
                let cy0 = merged[cur_idx].y;
                merged[cur_idx].config = TileConfig::Point(bx - cx0, cand_y - cy0);
            }
        }
        prev_col = Some(bt_idx);
    }

    // Route last collector bridge to `in_target_idx`
    let last_col = prev_col?;
    let lx = merged[last_col].x;
    let ly = merged[last_col].y;
    let tx = merged[in_target_idx].x;
    let ty = merged[in_target_idx].y;
    let dist = (tx - lx).abs() + (ty - ly).abs();
    if dist <= w_max_d && (tx == lx || ty == ly) {
        merged[last_col].config = TileConfig::Point(tx - lx, ty - ly);
    } else {
        let path = wet_bridge_bfs(
            lx,
            ly,
            tx,
            ty,
            w_max_d,
            total_w,
            total_h,
            &occ,
            &dry_ext_set,
            &dry_non_hub_indices,
        )?;
        let mut cur_idx = last_col;
        for &(rx, ry) in &path[1..path.len() - 1] {
            let r_idx = merged.len();
            merged.push(Tile {
                block: w_bridge.to_string(),
                x: rx,
                y: ry,
                rot: 0,
                size: 1,
                config: TileConfig::None,
                item_tag: Some(wet_out_res.to_string()),
            });
            occ.insert((rx, ry), r_idx);
            if w_bridge == PHASE {
                wet_consumers.push(r_idx);
            }
            let cx0 = merged[cur_idx].x;
            let cy0 = merged[cur_idx].y;
            merged[cur_idx].config = TileConfig::Point(rx - cx0, ry - cy0);
            cur_idx = r_idx;
        }
        let cx0 = merged[cur_idx].x;
        let cy0 = merged[cur_idx].y;
        merged[cur_idx].config = TileConfig::Point(tx - cx0, ty - cy0);
    }

    // Power all wet consumers using interior 1x1 power-nodes first, then fallback to 2x2 power-node-large
    // Collect existing dry power nodes
    let mut all_pnodes: Vec<usize> = merged
        .iter()
        .enumerate()
        .filter(|(_, t)| t.block == "power-node" || t.block == "power-node-large")
        .map(|(i, _)| i)
        .collect();

    // First, try to cover wet consumers with existing dry nodes if in range and under link limit
    let mut uncov: Vec<usize> = Vec::new();
    for &c_idx in &wet_consumers {
        let cx = merged[c_idx].x as f64 + if merged[c_idx].size == 2 { 0.5 } else { 0.0 };
        let cy = merged[c_idx].y as f64 + if merged[c_idx].size == 2 { 0.5 } else { 0.0 };
        let mut covered = false;
        for &ni in &all_pnodes {
            let is_large = merged[ni].block == "power-node-large";
            let range = if is_large { 14.5 } else { 5.85 };
            let cap = if is_large { MAX_LARGE_LINKS - 2 } else { MAX_SMALL_LINKS - 2 };
            let nx = merged[ni].x as f64 + if is_large { 0.5 } else { 0.0 };
            let ny = merged[ni].y as f64 + if is_large { 0.5 } else { 0.0 };
            if (cx - nx).hypot(cy - ny) <= range {
                let dx = merged[c_idx].x - merged[ni].x;
                let dy = merged[c_idx].y - merged[ni].y;
                if let TileConfig::Links(ref mut links) = merged[ni].config {
                    if links.len() < cap && !links.contains(&(dx, dy)) {
                        links.push((dx, dy));
                        covered = true;
                        break;
                    }
                }
            }
        }
        if !covered {
            uncov.push(c_idx);
        }
    }

    // Place interior 1x1 power-nodes (pad=0) in free cells of the merged bounding box!
    let mut rounds = 0;
    while !uncov.is_empty() && rounds < 12 {
        rounds += 1;
        let mut best_cell: Option<(i32, i32, Vec<usize>, f64)> = None;
        for y in 0..total_h {
            for x in 0..total_w {
                if occ.contains_key(&(x, y)) || dry_ext_set.contains(&(x, y)) {
                    continue;
                }
                let mut hits: Vec<usize> = uncov
                    .iter()
                    .copied()
                    .filter(|&ci| {
                        let cx = merged[ci].x as f64 + if merged[ci].size == 2 { 0.5 } else { 0.0 };
                        let cy = merged[ci].y as f64 + if merged[ci].size == 2 { 0.5 } else { 0.0 };
                        (cx - x as f64).hypot(cy - y as f64) <= 5.85
                    })
                    .collect();
                if hits.is_empty() {
                    continue;
                }
                hits.truncate(MAX_SMALL_LINKS - 2);
                // Prefer cells that also connect directly to an existing power node
                let connects_existing = all_pnodes.iter().any(|&ni| {
                    let is_large = merged[ni].block == "power-node-large";
                    let range = if is_large { 14.5 } else { 5.85 };
                    let nx = merged[ni].x as f64 + if is_large { 0.5 } else { 0.0 };
                    let ny = merged[ni].y as f64 + if is_large { 0.5 } else { 0.0 };
                    (nx - x as f64).hypot(ny - y as f64) <= range
                });
                let score = hits.len() as f64 * 10.0 + if connects_existing { 5.0 } else { 0.0 };
                if best_cell.as_ref().map_or(true, |b| score > b.3) {
                    best_cell = Some((x, y, hits, score));
                }
            }
        }
        if let Some((px, py, hits, _)) = best_cell {
            let links: Vec<(i32, i32)> = hits
                .iter()
                .map(|&ci| (merged[ci].x - px, merged[ci].y - py))
                .collect();
            let n_idx = merged.len();
            merged.push(Tile {
                block: "power-node".to_string(),
                x: px,
                y: py,
                rot: 0,
                size: 1,
                config: TileConfig::Links(links),
                item_tag: None,
            });
            occ.insert((px, py), n_idx);
            all_pnodes.push(n_idx);
            let hset: HashSet<usize> = hits.into_iter().collect();
            uncov.retain(|ci| !hset.contains(ci));
        } else {
            break;
        }
    }

    // Fallback: place power-node-large on perimeter if anything remains uncovered
    let mut final_w = total_w;
    let mut final_h = total_h;
    if !uncov.is_empty() {
        let mut p_rounds = 0;
        while !uncov.is_empty() && p_rounds < 4 {
            p_rounds += 1;
            let mut best_large: Option<(i32, i32, Vec<usize>, i32)> = None;
            for y in -2..=(final_h + 1) {
                for x in -2..=(final_w + 1) {
                    let mut ok = true;
                    for dx in 0..2 {
                        for dy in 0..2 {
                            if occ.contains_key(&(x + dx, y + dy))
                                || dry_ext_set.contains(&(x + dx, y + dy))
                            {
                                ok = false;
                            }
                        }
                    }
                    if !ok {
                        continue;
                    }
                    let mut hits: Vec<usize> = uncov
                        .iter()
                        .copied()
                        .filter(|&ci| {
                            let cx = merged[ci].x as f64 + if merged[ci].size == 2 { 0.5 } else { 0.0 };
                            let cy = merged[ci].y as f64 + if merged[ci].size == 2 { 0.5 } else { 0.0 };
                            (cx - (x as f64 + 0.5)).hypot(cy - (y as f64 + 0.5)) <= 14.5
                        })
                        .collect();
                    if hits.is_empty() {
                        continue;
                    }
                    hits.truncate(MAX_LARGE_LINKS - 2);
                    let nw = final_w.max(x + 2) - 0.min(x);
                    let nh = final_h.max(y + 2) - 0.min(y);
                    let score = hits.len() as i32 * 500 - nw * nh;
                    if best_large.as_ref().map_or(true, |b| score > b.3) {
                        best_large = Some((x, y, hits, score));
                    }
                }
            }
            if let Some((px, py, hits, _)) = best_large {
                let links: Vec<(i32, i32)> = hits
                    .iter()
                    .map(|&ci| (merged[ci].x - px, merged[ci].y - py))
                    .collect();
                let n_idx = merged.len();
                merged.push(Tile {
                    block: "power-node-large".to_string(),
                    x: px,
                    y: py,
                    rot: 0,
                    size: 2,
                    config: TileConfig::Links(links),
                    item_tag: None,
                });
                for dx in 0..2 {
                    for dy in 0..2 {
                        occ.insert((px + dx, py + dy), n_idx);
                    }
                }
                all_pnodes.push(n_idx);
                let hset: HashSet<usize> = hits.into_iter().collect();
                uncov.retain(|ci| !hset.contains(ci));
            } else {
                return None;
            }
        }
    }
    if !uncov.is_empty() {
        return None;
    }

    // Re-normalize coordinates to (0, 0)
    let mut gx0 = i32::MAX;
    let mut gy0 = i32::MAX;
    let mut gx1 = i32::MIN;
    let mut gy1 = i32::MIN;
    for t in &merged {
        let off = lo(t.size);
        gx0 = gx0.min(t.x - off);
        gy0 = gy0.min(t.y - off);
        gx1 = gx1.max(t.x - off + t.size);
        gy1 = gy1.max(t.y - off + t.size);
    }
    final_w = gx1 - gx0;
    final_h = gy1 - gy0;
    if final_w.max(final_h) > SCHEM_MAX {
        return None;
    }
    for t in &mut merged {
        t.x -= gx0;
        t.y -= gy0;
    }

    // Rebuild occupied map after shift and connect all power nodes into one grid
    let mut occ2: HashMap<(i32, i32), usize> = HashMap::new();
    for (i, t) in merged.iter().enumerate() {
        let off = lo(t.size);
        for dx in 0..t.size {
            for dy in 0..t.size {
                occ2.insert((t.x + dx - off, t.y + dy - off), i);
            }
        }
    }
    let ext_shifted: HashSet<(i32, i32)> = dry_ext_set
        .iter()
        .map(|&(x, y)| (x - gx0, y - gy0))
        .collect();
    let pn_ids: Vec<usize> = merged.iter().enumerate().filter(|(_, t)| t.block == "power-node" || t.block == "power-node-large").map(|(i, _)| i).collect();
    let _ = (&occ2, &ext_shifted);
    if !link_power_grids(&mut merged, &pn_ids, final_w, final_h) {
        return None;
    }

    // Rebuild ports (dropping wet_out_res since it is now internally supplied)
    let mut new_items = BTreeMap::new();
    for (r, ps) in &dry.ports.items {
        if r == wet_out_res {
            continue;
        }
        let mut shifted = Vec::new();
        for p in ps {
            let mut sp = p.clone();
            sp.at = (p.at.0 - min_x - gx0, p.at.1 - min_y - gy0);
            shifted.push(sp);
        }
        new_items.insert(r.clone(), shifted);
    }
    let mut new_prods = BTreeMap::new();
    for (r, p) in &dry.ports.products {
        let mut sp = p.clone();
        for o in &mut sp.outlets {
            o.at = (o.at.0 - min_x - gx0, o.at.1 - min_y - gy0);
            o.mark = (o.mark.0 - min_x - gx0, o.mark.1 - min_y - gy0);
        }
        new_prods.insert(r.clone(), sp);
    }
    let node_pos = merged
        .iter()
        .find(|t| t.block == "power-node-large" || t.block == "power-node")
        .map(|t| (t.x, t.y));
    let powered: Vec<(i32, i32)> = merged
        .iter()
        .filter(|t| {
            t.block != "vault"
                && t.block != "container"
                && t.block != "unloader"
                && t.block != "conveyor"
                && t.block != "titanium-conveyor"
                && t.block != SERPULO_BRIDGE
                && t.block != "liquid-router"
                && !t.block.starts_with("power-node")
        })
        .map(|t| (t.x, t.y))
        .collect();

    let ports = Ports {
        items: new_items,
        products: new_prods,
        node: node_pos,
        powered,
    };

    if !phase_rays_valid(&merged, &ports.items, &ports.products) {
        return None;
    }

    let phase_count = merged.iter().filter(|t| t.block == PHASE).count();
    Some(Layout {
        tiles: merged,
        width: final_w,
        height: final_h,
        phase_count,
        ports,
    })
}

#[allow(clippy::too_many_arguments)]
fn wet_bridge_bfs(
    sx: i32,
    sy: i32,
    tx: i32,
    ty: i32,
    max_d: i32,
    w: i32,
    h: i32,
    occ: &HashMap<(i32, i32), usize>,
    dry_ext: &HashSet<(i32, i32)>,
    dry_non_hub: &HashSet<usize>,
) -> Option<Vec<(i32, i32)>> {
    let mut q: VecDeque<usize> = VecDeque::new();
    let mut nodes: Vec<(i32, i32, Option<usize>, usize)> = vec![(sx, sy, None, 0)];
    let mut seen: HashSet<(i32, i32)> = HashSet::new();
    seen.insert((sx, sy));
    q.push_back(0);

    while let Some(qi) = q.pop_front() {
        let (x, y, _, hops) = nodes[qi];
        if hops >= 8 {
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
                if seen.contains(&(nx, ny)) || occ.contains_key(&(nx, ny)) || dry_ext.contains(&(nx, ny)) {
                    continue;
                }
                let touch_dry = DIRS.iter().any(|&(adx, ady)| {
                    occ.get(&(nx + adx, ny + ady))
                        .map_or(false, |&ti| dry_non_hub.contains(&ti))
                });
                if touch_dry {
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
