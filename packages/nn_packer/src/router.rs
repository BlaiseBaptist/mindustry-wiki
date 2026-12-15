//! Exact Mindustry Serpulo Hub Router: max-flow unloader placement & pruning,
//! bounding-box-aware Steiner bridge/conveyor routing, multi-mode inlets,
//! interior-first power grid, and exact phase-ray validation.

use std::collections::{BTreeMap, HashMap, HashSet, VecDeque};
use crate::types::*;

struct Edge {
    to: usize,
    rev: usize,
    cap: f64,
}

fn max_flow(n: usize, src: usize, snk: usize, raw_edges: &[(usize, usize, f64)]) -> f64 {
    let mut adj: Vec<Vec<Edge>> = (0..n).map(|_| Vec::new()).collect();
    for &(u, v, cap) in raw_edges {
        let rev_u = adj[v].len();
        let rev_v = adj[u].len();
        adj[u].push(Edge { to: v, rev: rev_u, cap });
        adj[v].push(Edge { to: u, rev: rev_v, cap: 0.0 });
    }
    let mut flow = 0.0;
    let mut prev_node = vec![usize::MAX; n];
    let mut prev_edge = vec![0usize; n];
    let mut q = VecDeque::new();
    loop {
        prev_node.fill(usize::MAX);
        q.clear();
        prev_node[src] = src;
        q.push_back(src);
        while let Some(u) = q.pop_front() {
            if u == snk { break; }
            for (ei, e) in adj[u].iter().enumerate() {
                if prev_node[e.to] == usize::MAX && e.cap > 1e-7 {
                    prev_node[e.to] = u;
                    prev_edge[e.to] = ei;
                    q.push_back(e.to);
                }
            }
        }
        if prev_node[snk] == usize::MAX { break; }
        let mut add = f64::INFINITY;
        let mut v = snk;
        while v != src {
            let u = prev_node[v];
            let ei = prev_edge[v];
            add = add.min(adj[u][ei].cap);
            v = u;
        }
        v = snk;
        while v != src {
            let u = prev_node[v];
            let ei = prev_edge[v];
            let rev = adj[u][ei].rev;
            adj[u][ei].cap -= add;
            adj[v][rev].cap += add;
            v = u;
        }
        flow += add;
    }
    flow
}

fn perim1(x0: i32, y0: i32, s: i32) -> Vec<(i32, i32, usize)> {
    let mut res = Vec::with_capacity((s * 4) as usize);
    for dx in 0..s {
        res.push((x0 + dx, y0 - 1, 1));      // south face, pointing north into block
        res.push((x0 + dx, y0 + s, 3));      // north face, pointing south into block
    }
    for dy in 0..s {
        res.push((x0 - 1, y0 + dy, 0));      // west face, pointing east into block
        res.push((x0 + s, y0 + dy, 2));      // east face, pointing west into block
    }
    res
}

pub fn phase_rays_valid(
    tiles: &[Tile],
    items: &BTreeMap<String, Vec<ItemPort>>,
    products: &BTreeMap<String, ProductPort>,
) -> bool {
    let mut occ: HashSet<(i32, i32)> = HashSet::new();
    for t in tiles {
        let off = lo(t.size);
        for dx in 0..t.size {
            for dy in 0..t.size {
                occ.insert((t.x + dx - off, t.y + dy - off));
            }
        }
    }
    let mut reserved_p: HashSet<(i32, i32)> = HashSet::new();
    for ps in items.values() {
        for p in ps {
            if let Some(fd) = side_to_dir(&p.from) {
                let (ax, ay) = (p.at.0 + DIRS[fd].0, p.at.1 + DIRS[fd].1);
                if occ.contains(&(ax, ay)) || !reserved_p.insert((ax, ay)) {
                    return false;
                }
            }
        }
    }
    for prod in products.values() {
        for o in &prod.outlets {
            if let Some(sd) = side_to_dir(&o.side) {
                let (ax, ay) = (o.at.0 + DIRS[sd].0, o.at.1 + DIRS[sd].1);
                if occ.contains(&(ax, ay)) || !reserved_p.insert((ax, ay)) {
                    return false;
                }
            }
        }
    }
    for ps in items.values() {
        for p in ps {
            if p.rate > BUS_MAX + 1e-9 {
                let Some(fd) = side_to_dir(&p.from) else { return false; };
                let (dx, dy) = DIRS[fd];
                let mut found = false;
                for d in 2..=12 {
                    let (sx, sy) = (p.at.0 + dx * d, p.at.1 + dy * d);
                    let (fx, fy) = (sx + dx, sy + dy);
                    if occ.contains(&(sx, sy)) || reserved_p.contains(&(sx, sy))
                        || occ.contains(&(fx, fy)) || reserved_p.contains(&(fx, fy))
                    {
                        continue;
                    }
                    let adj_bad = DIRS.iter().any(|&(ax, ay)| {
                        occ.contains(&(sx + ax, sy + ay)) || reserved_p.contains(&(sx + ax, sy + ay))
                    });
                    if adj_bad { continue; }
                    reserved_p.insert((sx, sy));
                    reserved_p.insert((fx, fy));
                    found = true;
                    break;
                }
                if !found { return false; }
            }
        }
    }
    true
}

pub fn link_power_grids(
    tiles: &mut Vec<Tile>,
    p_node_indices: &[usize],
    total_w: i32,
    total_h: i32,
) -> bool {
    if p_node_indices.len() <= 1 { return true; }
    let mut occ: HashSet<(i32, i32)> = HashSet::new();
    for t in tiles.iter() {
        let off = lo(t.size);
        for dx in 0..t.size {
            for dy in 0..t.size {
                occ.insert((t.x + dx - off, t.y + dy - off));
            }
        }
    }
    for i in 1..p_node_indices.len() {
        let ia = p_node_indices[i - 1];
        let ib = p_node_indices[i];
        let (ax, ay, a_large, a_len) = {
            let a = &tiles[ia];
            let l = match &a.config { TileConfig::Links(v) => v.len(), _ => 0 };
            (a.x, a.y, a.block == "power-node-large", l)
        };
        let (bx, by, b_large, b_len) = {
            let b = &tiles[ib];
            let l = match &b.config { TileConfig::Links(v) => v.len(), _ => 0 };
            (b.x, b.y, b.block == "power-node-large", l)
        };
        let ra: f64 = if a_large { 14.5 } else { 5.8 };
        let rb: f64 = if b_large { 14.5 } else { 5.8 };
        let max_a = if a_large { MAX_LARGE_LINKS } else { MAX_SMALL_LINKS };
        let max_b = if b_large { MAX_LARGE_LINKS } else { MAX_SMALL_LINKS };
        let dist = (((ax - bx) as f64).powi(2) + ((ay - by) as f64).powi(2)).sqrt();
        if dist <= ra.min(rb) && a_len < max_a && b_len < max_b {
            if let TileConfig::Links(ref mut v) = tiles[ia].config { v.push((bx - ax, by - ay)); }
            if let TileConfig::Links(ref mut v) = tiles[ib].config { v.push((ax - bx, ay - by)); }
            continue;
        }
        // Try 1x1 small relay first (within existing bbox!), then 2x2 large relay
        let mx = (ax + bx) / 2;
        let my = (ay + by) / 2;
        let mut placed = false;
        if dist <= 11.4 && a_len < max_a && b_len < max_b {
            'small: for rad in 0..=6 {
                for dx in -rad..=rad {
                    for dy in -rad..=rad {
                        let (rx, ry) = (mx + dx, my + dy);
                        if rx < 0 || ry < 0 || rx >= total_w || ry >= total_h { continue; }
                        if occ.contains(&(rx, ry)) { continue; }
                        let da = (((ax - rx) as f64).powi(2) + ((ay - ry) as f64).powi(2)).sqrt();
                        let db = (((bx - rx) as f64).powi(2) + ((by - ry) as f64).powi(2)).sqrt();
                        if da <= ra.min(5.8) && db <= rb.min(5.8) {
                            let relay = Tile {
                                block: "power-node".into(),
                                x: rx, y: ry, rot: 0, size: 1,
                                config: TileConfig::Links(vec![(ax - rx, ay - ry), (bx - rx, by - ry)]),
                                item_tag: None,
                            };
                            if let TileConfig::Links(ref mut v) = tiles[ia].config { v.push((rx - ax, ry - ay)); }
                            if let TileConfig::Links(ref mut v) = tiles[ib].config { v.push((rx - bx, ry - by)); }
                            tiles.push(relay);
                            occ.insert((rx, ry));
                            placed = true;
                            break 'small;
                        }
                    }
                }
            }
        }
        if !placed {
            'large: for rad in 0..=10 {
                for dx in -rad..=rad {
                    for dy in -rad..=rad {
                        let (rx, ry) = (mx + dx, my + dy);
                        if rx < 0 || ry < 0 || rx + 1 >= total_w || ry + 1 >= total_h { continue; }
                        if occ.contains(&(rx, ry)) || occ.contains(&(rx + 1, ry))
                            || occ.contains(&(rx, ry + 1)) || occ.contains(&(rx + 1, ry + 1))
                        {
                            continue;
                        }
                        let (cx, cy) = (rx as f64 + 0.5, ry as f64 + 0.5);
                        let da = ((ax as f64 - cx).powi(2) + (ay as f64 - cy).powi(2)).sqrt();
                        let db = ((bx as f64 - cx).powi(2) + (by as f64 - cy).powi(2)).sqrt();
                        if da <= 14.5 && db <= 14.5 {
                            let relay = Tile {
                                block: "power-node-large".into(),
                                x: rx, y: ry, rot: 0, size: 2,
                                config: TileConfig::Links(vec![(ax - rx, ay - ry), (bx - rx, by - ry)]),
                                item_tag: None,
                            };
                            if let TileConfig::Links(ref mut v) = tiles[ia].config { v.push((rx - ax, ry - ay)); }
                            if let TileConfig::Links(ref mut v) = tiles[ib].config { v.push((rx - bx, ry - by)); }
                            tiles.push(relay);
                            occ.insert((rx, ry)); occ.insert((rx + 1, ry));
                            occ.insert((rx, ry + 1)); occ.insert((rx + 1, ry + 1));
                            placed = true;
                            break 'large;
                        }
                    }
                }
            }
        }
        if !placed { return false; }
    }
    true
}

/// Route a single-hub (or multi-hub shared-pool) floorplan into a complete, Sim.java-valid Layout.
pub fn route_hub_candidate(
    placed: &[Placed],
    cluster_raw: &BTreeMap<String, f64>,
    cluster_prods: &BTreeMap<String, ProductSpec>,
) -> Option<Layout> {
    let mut tiles: Vec<Tile> = Vec::with_capacity(placed.len() * 3 + 16);
    // Maps cell (x, y) -> index in `tiles`
    let mut occupied: HashMap<(i32, i32), usize> = HashMap::with_capacity(placed.len() * 12);
    let mut reserved: HashSet<(i32, i32)> = HashSet::new();
    // Maps tile index -> index in `placed`
    let mut tile_to_placed: HashMap<usize, usize> = HashMap::new();
    // Power consumers: tile index
    let mut consumers: Vec<usize> = Vec::new();

    let put = |tiles: &mut Vec<Tile>,
               occupied: &mut HashMap<(i32, i32), usize>,
               consumers: &mut Vec<usize>,
               block: &str,
               x0: i32,
               y0: i32,
               rot: usize,
               config: TileConfig,
               size: i32,
               item_tag: Option<String>,
               needs_power: bool|
     -> Option<usize> {
        for dx in 0..size {
            for dy in 0..size {
                if occupied.contains_key(&(x0 + dx, y0 + dy)) {
                    return None;
                }
            }
        }
        let ti = tiles.len();
        let tx = x0 + lo(size);
        let ty = y0 + lo(size);
        tiles.push(Tile {
            block: block.to_string(),
            x: tx,
            y: ty,
            rot,
            size,
            config,
            item_tag,
        });
        for dx in 0..size {
            for dy in 0..size {
                occupied.insert((x0 + dx, y0 + dy), ti);
            }
        }
        if needs_power || block == PHASE {
            consumers.push(ti);
        }
        Some(ti)
    };

    let mut hub_placed_indices = Vec::new();
    let mut mach_placed_indices = Vec::new();
    let mut hub_tile_set: HashSet<usize> = HashSet::new();

    for (pi, p) in placed.iter().enumerate() {
        let ti = put(
            &mut tiles,
            &mut occupied,
            &mut consumers,
            &p.block,
            p.x0,
            p.y0,
            0,
            TileConfig::None,
            p.size,
            None,
            !p.is_hub && p.power,
        )?;
        tile_to_placed.insert(ti, pi);
        if p.is_hub {
            hub_placed_indices.push(pi);
            hub_tile_set.insert(ti);
        } else {
            mach_placed_indices.push(pi);
        }
    }
    if hub_placed_indices.is_empty() { return None; }

    // Direct hub touch check
    let mut direct_hub_touch: HashSet<usize> = HashSet::new();
    for &mi in &mach_placed_indices {
        let m = &placed[mi];
        if m.is_interm {
            for &hi in &hub_placed_indices {
                let h = &placed[hi];
                if let Some((0, len)) = edge_overlap_rect(m.x0, m.y0, m.size, h.x0, h.y0, h.size) {
                    if len >= 1 {
                        direct_hub_touch.insert(mi);
                        break;
                    }
                }
            }
        }
        if m.is_final {
            for &hi in &hub_placed_indices {
                let h = &placed[hi];
                if let Some((0, _)) = edge_overlap_rect(m.x0, m.y0, m.size, h.x0, h.y0, h.size) {
                    return None;
                }
            }
        }
    }

    // Build cell adjacency map (cell -> list of adjacent placed indices)
    let mut cell_adj: BTreeMap<(i32, i32), Vec<usize>> = BTreeMap::new();
    for (pi, p) in placed.iter().enumerate() {
        for (cx, cy, _) in perim1(p.x0, p.y0, p.size) {
            if occupied.contains_key(&(cx, cy)) { continue; }
            let e = cell_adj.entry((cx, cy)).or_default();
            if !e.contains(&pi) { e.push(pi); }
        }
    }

    // Split raw inputs into <= BUS_MAX_PHASE chunks
    let mut raw_entries: Vec<(String, f64)> = cluster_raw.iter().map(|(k, &v)| (k.clone(), v)).collect();
    raw_entries.sort_by(|a, b| b.1.partial_cmp(&a.1).unwrap_or(std::cmp::Ordering::Equal));
    let mut raw_perim: Vec<(String, f64)> = Vec::new();
    for (res, mut rem) in raw_entries {
        while rem > 1e-9 {
            let take = rem.min(BUS_MAX_PHASE);
            raw_perim.push((res.clone(), take));
            rem -= take;
        }
    }

    // Collect hub perimeter cells
    struct HubPerimCell {
        x: i32,
        y: i32,
        _in_dir: usize,
        adj_count: usize,
    }
    let mut hub_perim_cells: Vec<HubPerimCell> = Vec::new();
    let mut seen_hpc: HashSet<(i32, i32)> = HashSet::new();
    for &hi in &hub_placed_indices {
        let h = &placed[hi];
        for (cx, cy, in_dir) in perim1(h.x0, h.y0, h.size) {
            if occupied.contains_key(&(cx, cy)) || !seen_hpc.insert((cx, cy)) { continue; }
            let adj_count = cell_adj.get(&(cx, cy)).map(|v| v.len()).unwrap_or(1);
            hub_perim_cells.push(HubPerimCell { x: cx, y: cy, _in_dir: in_dir, adj_count });
        }
    }
    hub_perim_cells.sort_by_key(|c| c.adj_count);
    if hub_perim_cells.len() < raw_perim.len() { return None; }

    let mut reserved_inlet_hub_cells: HashSet<(i32, i32)> = HashSet::new();
    for c in &hub_perim_cells {
        if reserved_inlet_hub_cells.len() >= raw_perim.len() { break; }
        if c.adj_count <= 1 {
            reserved_inlet_hub_cells.insert((c.x, c.y));
        }
    }

    // Candidate seam cells for unloaders
    struct SeamCell {
        x: i32,
        y: i32,
        ps: Vec<usize>,
        has_hub: bool,
        is_inter_hub: bool,
    }
    let mut cand_seam: Vec<SeamCell> = Vec::new();
    for (&(cx, cy), ps) in &cell_adj {
        if reserved_inlet_hub_cells.contains(&(cx, cy)) { continue; }
        let n_hubs_here = ps.iter().filter(|&&pi| placed[pi].is_hub).count();
        let has_hub = n_hubs_here > 0;
        let ms: Vec<usize> = ps.iter().copied().filter(|&pi| !placed[pi].is_hub).collect();
        if n_hubs_here >= 2 {
            cand_seam.push(SeamCell { x: cx, y: cy, ps: ps.clone(), has_hub: true, is_inter_hub: true });
        } else if has_hub && !ms.is_empty() {
            cand_seam.push(SeamCell { x: cx, y: cy, ps: ps.clone(), has_hub: true, is_inter_hub: false });
        } else if !has_hub && ms.len() >= 2 {
            let mut same_pair = false;
            for i in 0..ms.len() {
                for j in (i + 1)..ms.len() {
                    if placed[ms[i]].stage_idx == placed[ms[j]].stage_idx
                        && placed[ms[i]].in_types <= 2
                    {
                        same_pair = true;
                        break;
                    }
                }
                if same_pair { break; }
            }
            if same_pair {
                cand_seam.push(SeamCell { x: cx, y: cy, ps: ps.clone(), has_hub: false, is_inter_hub: false });
            }
        }
    }
    // Sort: hub unloaders first, then by number of adjacent blocks (prefer multi-machine shared unloaders!)
    cand_seam.sort_by(|a, b| {
        (if a.has_hub { 0 } else { 1 })
            .cmp(&(if b.has_hub { 0 } else { 1 }))
            .then_with(|| a.ps.len().cmp(&b.ps.len()))
    });

    // Group non-direct intermediate machines by output item
    let mut interm_by_res: BTreeMap<String, Vec<usize>> = BTreeMap::new();
    for &mi in &mach_placed_indices {
        let m = &placed[mi];
        if m.is_interm && !direct_hub_touch.contains(&mi) {
            interm_by_res.entry(m.item_out.clone()).or_default().push(mi);
        }
    }

    let total_in_need: f64 = mach_placed_indices.iter().map(|&mi| placed[mi].in_rate).sum();
    let num_placed = placed.len();

    let check_flow = |subset: &[&SeamCell]| -> bool {
        let mut sub_keys: HashSet<(i32, i32)> = HashSet::with_capacity(subset.len());
        for c in subset { sub_keys.insert((c.x, c.y)); }
        if hub_placed_indices.len() >= 2 {
            let n_ih = subset.iter().filter(|c| c.is_inter_hub).count();
            if n_ih < 2 { return false; }
        }
        let free_hub = hub_perim_cells.iter().filter(|c| !sub_keys.contains(&(c.x, c.y))).count();
        if free_hub < raw_perim.len() + interm_by_res.len() { return false; }

        // Enforce <= 2 hops from hub
        let mut hop_dist = vec![99u8; num_placed];
        for c in subset {
            if c.has_hub {
                for &pi in &c.ps {
                    if !placed[pi].is_hub { hop_dist[pi] = 1; }
                }
            }
        }
        let mut prog = true;
        while prog {
            prog = false;
            for c in subset {
                if c.has_hub { continue; }
                let mut min_h = 99u8;
                for &pi in &c.ps {
                    if !placed[pi].is_hub && hop_dist[pi] < min_h { min_h = hop_dist[pi]; }
                }
                if min_h < 2 {
                    for &pi in &c.ps {
                        if !placed[pi].is_hub && hop_dist[pi] > min_h + 1 {
                            let same_ok = placed[pi].in_types <= 2 && c.ps.iter().any(|&oi| {
                                oi != pi && !placed[oi].is_hub
                                    && placed[oi].stage_idx == placed[pi].stage_idx
                                    && hop_dist[oi] == min_h
                            });
                            if same_ok {
                                hop_dist[pi] = min_h + 1;
                                prog = true;
                            }
                        }
                    }
                }
            }
        }
        if mach_placed_indices.iter().any(|&mi| hop_dist[mi] > 2) { return false; }

        // Max-flow check
        let n_hubs = hub_placed_indices.len();
        let n_machs = mach_placed_indices.len();
        let n_un = subset.len();
        // Node indexing: 0=src, 1=snk, 2..2+n_hubs = hubs, 2+n_hubs..2+n_hubs+2*n_machs = (m, mr),
        // rest = (u_in, u_out)
        let base_m = 2 + n_hubs;
        let base_u = base_m + 2 * n_machs;
        let total_n = base_u + 2 * n_un;

        let mut p_to_h = vec![usize::MAX; num_placed];
        for (idx, &hi) in hub_placed_indices.iter().enumerate() { p_to_h[hi] = idx; }
        let mut p_to_m = vec![usize::MAX; num_placed];
        for (idx, &mi) in mach_placed_indices.iter().enumerate() { p_to_m[mi] = idx; }

        let mut edges: Vec<(usize, usize, f64)> = Vec::with_capacity(n_hubs + n_machs * 2 + n_un * 6);
        for hi in 0..n_hubs {
            edges.push((0, 2 + hi, 1000.0));
        }
        for (mi_idx, &mi) in mach_placed_indices.iter().enumerate() {
            let m_node = base_m + mi_idx * 2;
            let mr_node = m_node + 1;
            edges.push((m_node, 1, placed[mi].in_rate));
            edges.push((m_node, mr_node, 100.0));
        }
        for (ui, c) in subset.iter().enumerate() {
            let u_in = base_u + ui * 2;
            let u_out = u_in + 1;
            let cap = if c.has_hub { BUS_MAX } else { 5.0 };
            let ms_deg = c.ps.iter().filter(|&&pi| !placed[pi].is_hub).count().max(1);
            let per_m_cap = if c.has_hub && ms_deg >= 2 { cap / (ms_deg as f64) } else { cap };
            edges.push((u_in, u_out, cap));
            for &pi in &c.ps {
                if placed[pi].is_hub {
                    edges.push((2 + p_to_h[pi], u_in, BUS_MAX));
                } else {
                    let mi_idx = p_to_m[pi];
                    let m_node = base_m + mi_idx * 2;
                    let mr_node = m_node + 1;
                    edges.push((u_out, m_node, per_m_cap));
                    if !c.has_hub {
                        let same_peer = c.ps.iter().any(|&oi| {
                            oi != pi && !placed[oi].is_hub && placed[oi].stage_idx == placed[pi].stage_idx
                        });
                        if same_peer {
                            edges.push((mr_node, u_in, cap));
                        }
                    }
                }
            }
        }
        max_flow(total_n, 0, 1, &edges) >= total_in_need - 1e-5
    };

    let mut active_refs: Vec<&SeamCell> = cand_seam.iter().collect();
    if !check_flow(&active_refs) { return None; }

    let need_output: Vec<usize> = mach_placed_indices
        .iter()
        .copied()
        .filter(|&mi| placed[mi].is_final || (placed[mi].is_interm && !direct_hub_touch.contains(&mi)))
        .collect();

    let mut used_unloader: HashSet<(i32, i32)> = active_refs.iter().map(|c| (c.x, c.y)).collect();
    let is_unloader_adj = |u_set: &HashSet<(i32, i32)>, x: i32, y: i32| -> bool {
        DIRS.iter().any(|&(dx, dy)| u_set.contains(&(x + dx, y + dy)))
    };
    let has_safe_output_cell = |u_set: &HashSet<(i32, i32)>, mi: usize| -> bool {
        let m = &placed[mi];
        perim1(m.x0, m.y0, m.size).into_iter().any(|(cx, cy, _)| {
            !occupied.contains_key(&(cx, cy))
                && !u_set.contains(&(cx, cy))
                && !reserved_inlet_hub_cells.contains(&(cx, cy))
                && !is_unloader_adj(u_set, cx, cy)
        })
    };
    let bad_safe_count = |u_set: &HashSet<(i32, i32)>| -> usize {
        need_output.iter().filter(|&&mi| !has_safe_output_cell(u_set, mi)).count()
    };

    // Prune redundant unloaders to free up output cells and interior space
    let mut i = 0;
    while i < active_refs.len() {
        let free_hub_now = hub_perim_cells.iter().filter(|c| !used_unloader.contains(&(c.x, c.y))).count();
        if active_refs[i].is_inter_hub || (active_refs[i].has_hub && bad_safe_count(&used_unloader) == 0 && free_hub_now >= raw_perim.len()) {
            i += 1;
            continue;
        }
        let mut test = active_refs.clone();
        let removed = test.remove(i);
        if !check_flow(&test) {
            i += 1;
            continue;
        }
        let before_bad = bad_safe_count(&used_unloader);
        used_unloader.remove(&(removed.x, removed.y));
        let after_bad = bad_safe_count(&used_unloader);
        if !removed.has_hub || after_bad < before_bad || (free_hub_now < raw_perim.len() && after_bad <= before_bad) {
            active_refs = test;
        } else {
            used_unloader.insert((removed.x, removed.y));
            i += 1;
        }
    }
    let min_unloaders = (total_in_need / 11.0).ceil() as usize;
    let mut j = active_refs.len();
    while j > 0 {
        j -= 1;
        if active_refs[j].is_inter_hub { continue; }
        let mut test = active_refs.clone();
        let removed = test.remove(j);
        let before_bad = bad_safe_count(&used_unloader);
        if !check_flow(&test) { continue; }
        used_unloader.remove(&(removed.x, removed.y));
        let after_bad = bad_safe_count(&used_unloader);
        if after_bad < before_bad || (after_bad <= before_bad && active_refs.len() > min_unloaders) {
            active_refs = test;
        } else {
            used_unloader.insert((removed.x, removed.y));
        }
    }
    if bad_safe_count(&used_unloader) > 0 { return None; }

    used_unloader.clear();
    for c in &active_refs {
        put(
            &mut tiles,
            &mut occupied,
            &mut consumers,
            "unloader",
            c.x,
            c.y,
            0,
            TileConfig::None,
            1,
            None,
            false,
        )?;
        used_unloader.insert((c.x, c.y));
    }

    reserved_inlet_hub_cells.clear();
    for c in &hub_perim_cells {
        if reserved_inlet_hub_cells.len() >= raw_perim.len() { break; }
        if !used_unloader.contains(&(c.x, c.y)) {
            reserved_inlet_hub_cells.insert((c.x, c.y));
        }
    }
    if reserved_inlet_hub_cells.len() < raw_perim.len() { return None; }

    let cur_box = bbox_of(placed);
    let min_b = (cur_box.x0 - 2, cur_box.y0 - 2, cur_box.x1 + 2, cur_box.y1 + 2);

    let clean_cell = |tiles: &[Tile],
                      occupied: &HashMap<(i32, i32), usize>,
                      reserved: &HashSet<(i32, i32)>,
                      x: i32,
                      y: i32,
                      allow_hub_touch: bool,
                      target_item: Option<&str>,
                      item_tag: Option<&str>|
     -> bool {
        if reserved.contains(&(x, y)) || occupied.contains_key(&(x, y)) || is_unloader_adj(&used_unloader, x, y) {
            return false;
        }
        for &(dx, dy) in &DIRS {
            if let Some(&ti) = occupied.get(&(x + dx, y + dy)) {
                let b = &tiles[ti];
                if let (Some(tag), Some(btag)) = (item_tag, b.item_tag.as_deref()) {
                    if tag != btag { return false; }
                }
                if !allow_hub_touch && hub_tile_set.contains(&ti) {
                    return false;
                }
                if let (Some(titem), Some(&pi)) = (target_item, tile_to_placed.get(&ti)) {
                    let pm = &placed[pi];
                    if !pm.is_hub && pm.item_out != titem {
                        return false;
                    }
                }
            }
        }
        true
    };

    // Route bridge tree from `from_list` (placed indices) to either 'OUT' or hubs
    let connect_bridge = |from_list: &[usize],
                              to_out: bool,
                              rate: f64,
                              tiles: &mut Vec<Tile>,
                              occupied: &mut HashMap<(i32, i32), usize>,
                              reserved: &mut HashSet<(i32, i32)>,
                              consumers: &mut Vec<usize>|
     -> Option<(i32, i32, usize)> {
        let need_phase = rate > BUS_MAX + 1e-9;
        let bridge_block = if need_phase { PHASE } else { SERPULO_BRIDGE };
        let range: i32 = if need_phase { 12 } else { 4 };
        let allow_hub_touch = !to_out;
        let target_item = placed[from_list[0]].item_out.as_str();
        let item_tag = format!("{}{}", if allow_hub_touch { "in:" } else { "out:" }, target_item);

        // Compute current tile bbox
        let (mut bx0, mut bx1, mut by0, mut by1) = (i32::MAX, i32::MIN, i32::MAX, i32::MIN);
        for t in tiles.iter() {
            let off = lo(t.size);
            bx0 = bx0.min(t.x - off);
            bx1 = bx1.max(t.x + t.size - 1 - off);
            by0 = by0.min(t.y - off);
            by1 = by1.max(t.y + t.size - 1 - off);
        }

        // Fast path: single machine going OUT with rate <= BUS_MAX and a clean edge cell -> single conveyor!
        if to_out && from_list.len() == 1 && !need_phase {
            let m = &placed[from_list[0]];
            let mut best_conv: Option<(i32, i32, usize, i32)> = None;
            for (cx, cy, in_dir) in perim1(m.x0, m.y0, m.size) {
                let out_dir = (in_dir + 2) % 4;
                if reserved_inlet_hub_cells.contains(&(cx, cy)) { continue; }
                if !clean_cell(tiles, occupied, reserved, cx, cy, false, Some(target_item), Some(&item_tag)) {
                    continue;
                }
                let (ax, ay) = (cx + DIRS[out_dir].0, cy + DIRS[out_dir].1);
                if !clean_cell(tiles, occupied, reserved, ax, ay, false, Some(target_item), Some(&item_tag)) {
                    continue;
                }
                if ax < bx0 || ax > bx1 || ay < by0 || ay > by1 {
                    let nw = bx1.max(cx) - bx0.min(cx) + 1;
                    let nh = by1.max(cy) - by0.min(cy) + 1;
                    let area = nw * nh;
                    if best_conv.is_none() || area < best_conv.unwrap().3 {
                        best_conv = Some((cx, cy, out_dir, area));
                    }
                }
            }
            if let Some((cx, cy, out_dir, _)) = best_conv {
                let blk = belt_for(rate);
                put(tiles, occupied, consumers, blk, cx, cy, out_dir, TileConfig::None, 1, Some(item_tag.clone()), false)?;
                reserved.insert((cx + DIRS[out_dir].0, cy + DIRS[out_dir].1));
                return Some((cx, cy, out_dir));
            }
        }

        // Greedy set cover of pickup cells on perimeter of from_list
        let mut grouped: BTreeMap<(i32, i32), Vec<usize>> = BTreeMap::new();
        for &mi in from_list {
            let m = &placed[mi];
            for (cx, cy, _) in perim1(m.x0, m.y0, m.size) {
                if reserved_inlet_hub_cells.contains(&(cx, cy)) { continue; }
                if !clean_cell(tiles, occupied, reserved, cx, cy, allow_hub_touch, Some(target_item), Some(&item_tag)) {
                    continue;
                }
                let v = grouped.entry((cx, cy)).or_default();
                if !v.contains(&mi) { v.push(mi); }
            }
        }
        let mut sorted: Vec<((i32, i32), Vec<usize>)> = grouped.into_iter().collect();
        // Prefer cells covering more machines, and inside existing bbox
        sorted.sort_by(|a, b| {
            let a_in = a.0 .0 >= bx0 && a.0 .0 <= bx1 && a.0 .1 >= by0 && a.0 .1 <= by1;
            let b_in = b.0 .0 >= bx0 && b.0 .0 <= bx1 && b.0 .1 >= by0 && b.0 .1 <= by1;
            b.1.len().cmp(&a.1.len()).then_with(|| b_in.cmp(&a_in))
        });

        let mut covered: HashSet<usize> = HashSet::new();
        let mut chosen_cells: Vec<(i32, i32)> = Vec::new();
        while covered.len() < from_list.len() {
            let mut best_idx = None;
            let mut best_new = 0usize;
            for (idx, &((gx, gy), ref ms)) in sorted.iter().enumerate() {
                if occupied.contains_key(&(gx, gy)) { continue; }
                let cnt = ms.iter().filter(|m| !covered.contains(m)).count();
                if cnt > best_new {
                    best_new = cnt;
                    best_idx = Some(idx);
                }
            }
            let idx = best_idx?;
            for &m in &sorted[idx].1 { covered.insert(m); }
            chosen_cells.push(sorted[idx].0);
        }

        let mut nodes: Vec<usize> = Vec::with_capacity(chosen_cells.len());
        for (gx, gy) in chosen_cells {
            let ti = put(
                tiles, occupied, consumers, bridge_block, gx, gy, 0,
                TileConfig::None, 1, Some(item_tag.clone()), false
            )?;
            nodes.push(ti);
        }

        let from_set: HashSet<usize> = from_list.iter().copied().collect();
        let side_blocked_by_source = |occupied: &HashMap<(i32, i32), usize>, tx: i32, ty: i32, r: usize| -> bool {
            let (dx, dy) = DIRS[r];
            if let Some(&ti) = occupied.get(&(tx + dx, ty + dy)) {
                if let Some(&pi) = tile_to_placed.get(&ti) {
                    return from_set.contains(&pi);
                }
            }
            false
        };

        // BFS from start_ti to any cell satisfying goal_test
        struct BfsNode {
            x: i32,
            y: i32,
            prev: Option<usize>,
            hops: usize,
            dir: usize,
        }
        let bfs_to_goal = |start_ti: usize,
                           tiles: &mut Vec<Tile>,
                           occupied: &mut HashMap<(i32, i32), usize>,
                           reserved: &HashSet<(i32, i32)>,
                           consumers: &mut Vec<usize>,
                           goal_fn: &dyn Fn(&[Tile], i32, i32, usize, &HashMap<(i32, i32), usize>) -> Option<Option<usize>>|
         -> Option<(usize, usize, Vec<usize>)> {
            let sx = tiles[start_ti].x;
            let sy = tiles[start_ti].y;
            let mut q: Vec<BfsNode> = vec![BfsNode { x: sx, y: sy, prev: None, hops: 0, dir: 0 }];
            let mut seen: HashSet<(i32, i32)> = HashSet::new();
            seen.insert((sx, sy));
            let mut qi = 0;
            while qi < q.len() {
                let (cx, cy, hops) = (q[qi].x, q[qi].y, q[qi].hops);
                if hops < 6 {
                    for r in 0..4 {
                        if hops == 0 && side_blocked_by_source(occupied, cx, cy, r) { continue; }
                        let (dx, dy) = DIRS[r];
                        for d in (1..=range).rev() {
                            let (nx, ny) = (cx + dx * d, cy + dy * d);
                            if nx < min_b.0 || nx > min_b.2 || ny < min_b.1 || ny > min_b.3 { continue; }
                            if let Some(existing_opt) = goal_fn(tiles, nx, ny, r, occupied) {
                                // Reconstruct path
                                let mut steps: Vec<(i32, i32, usize, Option<usize>)> = vec![(nx, ny, r, existing_opt)];
                                let mut cur = qi;
                                while let Some(p) = q[cur].prev {
                                    steps.push((q[cur].x, q[cur].y, q[cur].dir, None));
                                    cur = p;
                                }
                                steps.reverse();
                                let mut prev_ti = start_ti;
                                let mut created = Vec::new();
                                let mut last_dir = r;
                                for (stx, sty, stdir, ex_opt) in steps {
                                    let nt = if let Some(ex) = ex_opt {
                                        ex
                                    } else {
                                        put(
                                            tiles, occupied, consumers, bridge_block, stx, sty, stdir,
                                            TileConfig::None, 1, Some(item_tag.clone()), false
                                        )?
                                    };
                                    let (px, py) = (tiles[prev_ti].x, tiles[prev_ti].y);
                                    let (ntx, nty) = (tiles[nt].x, tiles[nt].y);
                                    tiles[prev_ti].config = TileConfig::Point(ntx - px, nty - py);
                                    prev_ti = nt;
                                    last_dir = stdir;
                                    created.push(nt);
                                }
                                return Some((prev_ti, last_dir, created));
                            }
                            if reserved_inlet_hub_cells.contains(&(nx, ny)) { continue; }
                            if !clean_cell(tiles, occupied, reserved, nx, ny, allow_hub_touch, Some(target_item), Some(&item_tag)) {
                                continue;
                            }
                            if seen.insert((nx, ny)) {
                                q.push(BfsNode { x: nx, y: ny, prev: Some(qi), hops: hops + 1, dir: r });
                            }
                        }
                    }
                }
                qi += 1;
            }
            None
        };

        if to_out {
            let no_machine_touch = |occupied: &HashMap<(i32, i32), usize>, x: i32, y: i32| -> bool {
                !DIRS.iter().any(|&(dx, dy)| {
                    occupied.get(&(x + dx, y + dy))
                        .and_then(|ti| tile_to_placed.get(ti))
                        .map(|&pi| !placed[pi].is_hub)
                        .unwrap_or(false)
                })
            };
            nodes.sort_by_key(|&ti| {
                let (x, y) = (tiles[ti].x, tiles[ti].y);
                (x - bx0).min(bx1 - x).min(y - by0).min(by1 - y)
            });
            let root = nodes[0];
            let mut out_end: Option<(usize, usize)> = None;
            let mut tree_tiles: HashSet<usize> = HashSet::new();
            tree_tiles.insert(root);

            // Try 1-step adjacent exit first (preferring inside bbox!)
            let (rx, ry) = (tiles[root].x, tiles[root].y);
            let mut best_1step: Option<(i32, i32, usize, i32)> = None;
            for r in 0..4 {
                if side_blocked_by_source(occupied, rx, ry, r) { continue; }
                let (dx, dy) = DIRS[r];
                let (ex, ey) = (rx + dx, ry + dy);
                let (ax, ay) = (ex + dx, ey + dy);
                if reserved_inlet_hub_cells.contains(&(ex, ey)) { continue; }
                if !clean_cell(tiles, occupied, reserved, ex, ey, false, Some(target_item), Some(&item_tag))
                    || !no_machine_touch(occupied, ex, ey)
                    || !clean_cell(tiles, occupied, reserved, ax, ay, false, Some(target_item), Some(&item_tag))
                {
                    continue;
                }
                if ex <= bx0 || ex >= bx1 || ey <= by0 || ey >= by1
                    || ax < bx0 || ax > bx1 || ay < by0 || ay > by1
                {
                    let nw = bx1.max(ex) - bx0.min(ex) + 1;
                    let nh = by1.max(ey) - by0.min(ey) + 1;
                    let area = nw * nh;
                    if best_1step.is_none() || area < best_1step.unwrap().3 {
                        best_1step = Some((ex, ey, r, area));
                    }
                }
            }
            if let Some((ex, ey, r, _)) = best_1step {
                let et = put(tiles, occupied, consumers, bridge_block, ex, ey, r, TileConfig::None, 1, Some(item_tag.clone()), false)?;
                tiles[root].config = TileConfig::Point(ex - rx, ey - ry);
                reserved.insert((ex + DIRS[r].0, ey + DIRS[r].1));
                tree_tiles.insert(et);
                out_end = Some((et, r));
            }
            if out_end.is_none() {
                let (et, dir, created) = bfs_to_goal(
                    root, tiles, occupied, reserved, consumers,
                    &|tiles, x, y, r, occ| {
                        if reserved_inlet_hub_cells.contains(&(x, y)) { return None; }
                        if !clean_cell(tiles, occ, reserved, x, y, false, Some(target_item), Some(&item_tag)) { return None; }
                        if !no_machine_touch(occ, x, y) { return None; }
                        let (ax, ay) = (x + DIRS[r].0, y + DIRS[r].1);
                        if !clean_cell(tiles, occ, reserved, ax, ay, false, Some(target_item), Some(&item_tag)) { return None; }
                        if x <= bx0 || x >= bx1 || y <= by0 || y >= by1
                            || ax < bx0 || ax > bx1 || ay < by0 || ay > by1
                        {
                            Some(None)
                        } else {
                            None
                        }
                    }
                )?;
                tiles[et].rot = dir;
                let (ex, ey) = (tiles[et].x, tiles[et].y);
                reserved.insert((ex + DIRS[dir].0, ey + DIRS[dir].1));
                for c in created { tree_tiles.insert(c); }
                out_end = Some((et, dir));
            }
            let (et, ed) = out_end?;
            for &n in &nodes[1..] {
                if tree_tiles.contains(&n) { continue; }
                let (_, _, created) = bfs_to_goal(
                    n, tiles, occupied, reserved, consumers,
                    &|_tiles, x, y, _r, occ| {
                        if let Some(&hit) = occ.get(&(x, y)) {
                            if tree_tiles.contains(&hit) { return Some(Some(hit)); }
                        }
                        None
                    }
                )?;
                tree_tiles.insert(n);
                for c in created { tree_tiles.insert(c); }
            }
            Some((tiles[et].x, tiles[et].y, ed))
        } else {
            // Route intermediate into any free hub perimeter cell
            let mut hub_face_keys: HashSet<(i32, i32)> = HashSet::new();
            for &hi in &hub_placed_indices {
                let h = &placed[hi];
                for (cx, cy, _) in perim1(h.x0, h.y0, h.size) {
                    if !occupied.contains_key(&(cx, cy))
                        && !reserved.contains(&(cx, cy))
                        && !reserved_inlet_hub_cells.contains(&(cx, cy))
                    {
                        hub_face_keys.insert((cx, cy));
                    }
                }
            }
            let mut tree_tiles: HashSet<usize> = HashSet::new();
            for &n in &nodes {
                if tree_tiles.contains(&n) { continue; }
                let (end_ti, _, created) = bfs_to_goal(
                    n, tiles, occupied, reserved, consumers,
                    &|_tiles, x, y, _r, occ| {
                        if let Some(&hit) = occ.get(&(x, y)) {
                            if tree_tiles.contains(&hit) { return Some(Some(hit)); }
                        }
                        if hub_face_keys.contains(&(x, y))
                            && !occ.contains_key(&(x, y))
                            && !reserved.contains(&(x, y))
                            && !reserved_inlet_hub_cells.contains(&(x, y))
                        {
                            Some(None)
                        } else {
                            None
                        }
                    }
                )?;
                tree_tiles.insert(n);
                tree_tiles.insert(end_ti);
                for c in created { tree_tiles.insert(c); }
            }
            Some((tiles[nodes[0]].x, tiles[nodes[0]].y, 0))
        }
    };

    // 1. Route non-direct intermediates into hubs
    for ms in interm_by_res.values() {
        let rate: f64 = ms.iter().map(|&mi| placed[mi].out_rate).sum();
        connect_bridge(ms, false, rate, &mut tiles, &mut occupied, &mut reserved, &mut consumers)?;
    }

    // 2. Route final products OUT
    let mut out_ports: BTreeMap<String, ProductPort> = BTreeMap::new();
    for (prod, p_spec) in cluster_prods {
        let ms: Vec<usize> = mach_placed_indices
            .iter()
            .copied()
            .filter(|&mi| placed[mi].is_final && placed[mi].item_out == *prod)
            .collect();
        if ms.is_empty() { return None; }
        let total_out = p_spec.rate;
        let mut chunks: Vec<(Vec<usize>, f64)> = Vec::new();
        if total_out <= BUS_MAX_PHASE + 1e-9 {
            chunks.push((ms, total_out));
        } else {
            let per_m = placed[ms[0]].out_rate;
            let cap_n = ((BUS_MAX_PHASE / per_m).floor() as usize).max(1);
            let mut idx = 0;
            while idx < ms.len() {
                let end = (idx + cap_n).min(ms.len());
                let sub = ms[idx..end].to_vec();
                let r = (total_out - idx as f64 * per_m).min(sub.len() as f64 * per_m);
                chunks.push((sub, r));
                idx = end;
            }
        }
        let mut outlets = Vec::new();
        for (sub, r) in chunks {
            let (ex, ey, dir) = connect_bridge(&sub, true, r, &mut tiles, &mut occupied, &mut reserved, &mut consumers)?;
            outlets.push(OutletPort {
                at: (ex, ey),
                mark: (ex, ey),
                side: SIDES[dir].to_string(),
                rate: r,
                at_least: p_spec.at_least,
            });
        }
        out_ports.insert(prod.clone(), ProductPort {
            outlets,
            total_rate: total_out,
            at_least: p_spec.at_least,
        });
    }

    // 3. Route raw inlets into hubs
    let (mut bx0, mut bx1, mut by0, mut by1) = (i32::MAX, i32::MIN, i32::MAX, i32::MIN);
    for t in &tiles {
        let off = lo(t.size);
        bx0 = bx0.min(t.x - off);
        bx1 = bx1.max(t.x + t.size - 1 - off);
        by0 = by0.min(t.y - off);
        by1 = by1.max(t.y + t.size - 1 - off);
    }

    struct OpenTarget {
        cx: i32,
        cy: i32,
        in_dir: usize,
        direct_outer: bool,
        used: bool,
    }
    let mut open_targets: Vec<OpenTarget> = Vec::new();
    let mut seen_ot: HashSet<(i32, i32)> = HashSet::new();
    for &hi in &hub_placed_indices {
        let h = &placed[hi];
        for (cx, cy, in_dir) in perim1(h.x0, h.y0, h.size) {
            if occupied.contains_key(&(cx, cy)) || !seen_ot.insert((cx, cy)) { continue; }
            let (dx, dy) = DIRS[in_dir];
            let (back_x, back_y) = (cx - dx, cy - dy);
            let direct_outer = !occupied.contains_key(&(back_x, back_y))
                && !reserved.contains(&(back_x, back_y))
                && (back_x < bx0 || back_x > bx1 || back_y < by0 || back_y > by1);
            open_targets.push(OpenTarget { cx, cy, in_dir, direct_outer, used: false });
        }
    }
    open_targets.sort_by_key(|t| if t.direct_outer { 0 } else { 1 });

    let mut placed_entry_set: HashSet<(i32, i32)> = HashSet::new();
    let mut placed_land_set: HashSet<(i32, i32)> = HashSet::new();
    let mut phase_ray_clear_set: HashSet<(i32, i32)> = HashSet::new();
    let mut item_ports: BTreeMap<String, Vec<ItemPort>> = BTreeMap::new();

    let is_free_all = |occupied: &HashMap<(i32, i32), usize>, reserved: &HashSet<(i32, i32)>, x: i32, y: i32| -> bool {
        !occupied.contains_key(&(x, y)) && !reserved.contains(&(x, y))
    };

    for (res, rate) in &raw_perim {
        let need_phase = *rate > BUS_MAX + 1e-9;
        let direct_block = if need_phase { PHASE } else { belt_for(*rate) };
        let hop_block = if need_phase { PHASE } else { SERPULO_BRIDGE };
        let max_d: i32 = if need_phase { 12 } else { 4 };

        let inlet_isolated = |occupied: &HashMap<(i32, i32), usize>,
                              pe: &HashSet<(i32, i32)>,
                              pl: &HashSet<(i32, i32)>,
                              pr: &HashSet<(i32, i32)>,
                              x: i32,
                              y: i32,
                              rot: usize| -> bool {
            let (fx, fy) = DIRS[rot];
            for &(dx, dy) in &DIRS {
                let (nx, ny) = (x + dx, y + dy);
                if pe.contains(&(nx, ny)) || pl.contains(&(nx, ny)) || pr.contains(&(nx, ny)) {
                    return false;
                }
                if dx == fx && dy == fy { continue; }
                if let Some(&ti) = occupied.get(&(nx, ny)) {
                    if !hub_tile_set.contains(&ti) { return false; }
                }
            }
            true
        };
        let land_safe = |occupied: &HashMap<(i32, i32), usize>,
                         pe: &HashSet<(i32, i32)>,
                         pl: &HashSet<(i32, i32)>,
                         pr: &HashSet<(i32, i32)>,
                         x: i32,
                         y: i32| -> bool {
            for &(dx, dy) in &DIRS {
                let (nx, ny) = (x + dx, y + dy);
                if pe.contains(&(nx, ny)) || pl.contains(&(nx, ny)) || pr.contains(&(nx, ny)) {
                    return false;
                }
                if let Some(&ti) = occupied.get(&(nx, ny)) {
                    if !hub_tile_set.contains(&ti) { return false; }
                }
            }
            true
        };
        let find_phase_ray = |occupied: &HashMap<(i32, i32), usize>,
                              reserved: &HashSet<(i32, i32)>,
                              pe: &HashSet<(i32, i32)>,
                              pr: &HashSet<(i32, i32)>,
                              x: i32,
                              y: i32,
                              rot: usize| -> Option<[(i32, i32); 2]> {
            let (dx, dy) = DIRS[rot];
            for d in 2..=12 {
                let (sx, sy) = (x - dx * d, y - dy * d);
                let (fx, fy) = (sx - dx, sy - dy);
                if !(sx < bx0 || sx > bx1 || sy < by0 || sy > by1) { continue; }
                if !is_free_all(occupied, reserved, sx, sy)
                    || !is_free_all(occupied, reserved, fx, fy)
                    || pr.contains(&(sx, sy))
                    || pr.contains(&(fx, fy))
                {
                    continue;
                }
                let bad = DIRS.iter().any(|&(ax, ay)| {
                    occupied.contains_key(&(sx + ax, sy + ay))
                        || pe.contains(&(sx + ax, sy + ay))
                        || pr.contains(&(sx + ax, sy + ay))
                });
                if bad { continue; }
                return Some([(sx, sy), (fx, fy)]);
            }
            None
        };
        let area_with = |pts: &[(i32, i32)]| -> i32 {
            let (mut x0, mut x1, mut y0, mut y1) = (bx0, bx1, by0, by1);
            for &(x, y) in pts {
                x0 = x0.min(x); x1 = x1.max(x);
                y0 = y0.min(y); y1 = y1.max(y);
            }
            (x1 - x0 + 1) * (y1 - y0 + 1)
        };

        enum InletOpt {
            Direct { ci: usize, block: &'static str, pray: Option<[(i32, i32); 2]>, score: i32 },
            Belt { ci: usize, path: Vec<(i32, i32)>, bx: i32, by: i32, block: &'static str, score: i32 },
            Hop1 { ci: usize, r: usize, fe: usize, ex: i32, ey: i32, bx: i32, by: i32, block: &'static str, pray: Option<[(i32, i32); 2]>, score: i32 },
            Hop2 { ci: usize, r1: usize, r2: usize, mx: i32, my: i32, fe: usize, ex: i32, ey: i32, bx: i32, by: i32, score: i32 },
        }
        impl InletOpt {
            fn score(&self) -> i32 {
                match self {
                    InletOpt::Direct { score, .. } => *score,
                    InletOpt::Belt { score, .. } => *score,
                    InletOpt::Hop1 { score, .. } => *score,
                    InletOpt::Hop2 { score, .. } => *score,
                }
            }
        }

        let mut opts: Vec<InletOpt> = Vec::new();
        for (ci, cand) in open_targets.iter().enumerate() {
            if cand.used || !is_free_all(&occupied, &reserved, cand.cx, cand.cy) { continue; }
            let can_direct = inlet_isolated(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, cand.cx, cand.cy, cand.in_dir)
                && (!need_phase || land_safe(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, cand.cx, cand.cy));
            let pray = if need_phase {
                find_phase_ray(&occupied, &reserved, &placed_entry_set, &phase_ray_clear_set, cand.cx, cand.cy, cand.in_dir)
            } else { None };
            if cand.direct_outer && can_direct && (!need_phase || pray.is_some()) {
                let (dx, dy) = DIRS[cand.in_dir];
                if is_free_all(&occupied, &reserved, cand.cx - dx, cand.cy - dy) {
                    opts.push(InletOpt::Direct {
                        ci, block: direct_block, pray,
                        score: area_with(&[(cand.cx, cand.cy)]) * 10,
                    });
                }
            }
            if !need_phase {
                let (dx, dy) = DIRS[cand.in_dir];
                for len in 2..=4 {
                    let path: Vec<(i32, i32)> = (0..len).map(|s| (cand.cx - dx * s, cand.cy - dy * s)).collect();
                    let (ex, ey) = *path.last().unwrap();
                    let (bx, by) = (ex - dx, ey - dy);
                    if !(bx < bx0 || bx > bx1 || by < by0 || by > by1) || !is_free_all(&occupied, &reserved, bx, by) {
                        continue;
                    }
                    if path.iter().all(|&(px, py)| {
                        is_free_all(&occupied, &reserved, px, py)
                            && inlet_isolated(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, px, py, cand.in_dir)
                    }) {
                        let sc = area_with(&path) * 10 + len;
                        opts.push(InletOpt::Belt { ci, path, bx, by, block: direct_block, score: sc });
                    }
                }
            }
            if land_safe(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, cand.cx, cand.cy) {
                let tries: &[( &'static str, i32, i32 )] = if need_phase {
                    &[(PHASE, 12, 0)]
                } else {
                    &[(hop_block, max_d, 0), (PHASE, 12, 50000)]
                };
                for &(try_blk, try_max_d, pen) in tries {
                    for r in 0..4 {
                        let (dx, dy) = DIRS[r];
                        for d in 2..=try_max_d {
                            let (ex, ey) = (cand.cx - dx * d, cand.cy - dy * d);
                            if !is_free_all(&occupied, &reserved, ex, ey)
                                || !inlet_isolated(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, ex, ey, r)
                            {
                                continue;
                            }
                            for fe in 0..4 {
                                if fe == (r + 2) % 4 { continue; }
                                let (fdx, fdy) = DIRS[fe];
                                let (bx, by) = (ex - fdx, ey - fdy);
                                if !is_free_all(&occupied, &reserved, bx, by) { continue; }
                                let hpray = if try_blk == PHASE {
                                    find_phase_ray(&occupied, &reserved, &placed_entry_set, &phase_ray_clear_set, ex, ey, fe)
                                } else { None };
                                if try_blk == PHASE && hpray.is_none() { continue; }
                                if bx < bx0 || bx > bx1 || by < by0 || by > by1 {
                                    let sc = area_with(&[(cand.cx, cand.cy), (ex, ey)]) * 10 + 2 + pen;
                                    opts.push(InletOpt::Hop1 { ci, r, fe, ex, ey, bx, by, block: try_blk, pray: hpray, score: sc });
                                }
                            }
                        }
                    }
                }
                if !need_phase {
                    for r1 in 0..4 {
                        let (dx1, dy1) = DIRS[r1];
                        for d1 in 2..=4 {
                            let (mx, my) = (cand.cx - dx1 * d1, cand.cy - dy1 * d1);
                            if !is_free_all(&occupied, &reserved, mx, my)
                                || !land_safe(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, mx, my)
                            {
                                continue;
                            }
                            for r2 in 0..4 {
                                let (dx2, dy2) = DIRS[r2];
                                for d2 in 2..=4 {
                                    let (ex, ey) = (mx - dx2 * d2, my - dy2 * d2);
                                    if (ex == cand.cx && ey == cand.cy)
                                        || !is_free_all(&occupied, &reserved, ex, ey)
                                        || !inlet_isolated(&occupied, &placed_entry_set, &placed_land_set, &phase_ray_clear_set, ex, ey, r2)
                                    {
                                        continue;
                                    }
                                    for fe in 0..4 {
                                        if fe == (r2 + 2) % 4 { continue; }
                                        let (fdx, fdy) = DIRS[fe];
                                        let (bx, by) = (ex - fdx, ey - fdy);
                                        if !is_free_all(&occupied, &reserved, bx, by) { continue; }
                                        if bx < bx0 || bx > bx1 || by < by0 || by > by1 {
                                            let sc = area_with(&[(cand.cx, cand.cy), (mx, my), (ex, ey)]) * 10 + 5;
                                            opts.push(InletOpt::Hop2 { ci, r1, r2, mx, my, fe, ex, ey, bx, by, score: sc });
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        opts.sort_by_key(|o| o.score());

        let mut placed_port: Option<ItemPort> = None;
        for opt in opts {
            match opt {
                InletOpt::Direct { ci, block, pray, .. } => {
                    let (cx, cy, in_dir) = (open_targets[ci].cx, open_targets[ci].cy, open_targets[ci].in_dir);
                    if put(&mut tiles, &mut occupied, &mut consumers, block, cx, cy, in_dir, TileConfig::None, 1, None, false).is_none() {
                        continue;
                    }
                    open_targets[ci].used = true;
                    if block == PHASE {
                        placed_land_set.insert((cx, cy));
                        if let Some([p0, p1]) = pray {
                            phase_ray_clear_set.insert(p0);
                            phase_ray_clear_set.insert(p1);
                        }
                    } else {
                        placed_entry_set.insert((cx, cy));
                    }
                    let (dx, dy) = DIRS[in_dir];
                    reserved.insert((cx - dx, cy - dy));
                    bx0 = bx0.min(cx); bx1 = bx1.max(cx); by0 = by0.min(cy); by1 = by1.max(cy);
                    placed_port = Some(ItemPort {
                        at: (cx, cy), rate: *rate, from: SIDES[(in_dir + 2) % 4].to_string(), block: block.to_string(),
                    });
                    break;
                }
                InletOpt::Belt { ci, path, bx, by, block, .. } => {
                    let in_dir = open_targets[ci].in_dir;
                    if !path.iter().all(|&(px, py)| !occupied.contains_key(&(px, py))) { continue; }
                    for &(px, py) in &path {
                        put(&mut tiles, &mut occupied, &mut consumers, block, px, py, in_dir, TileConfig::None, 1, None, false);
                        placed_entry_set.insert((px, py));
                        bx0 = bx0.min(px); bx1 = bx1.max(px); by0 = by0.min(py); by1 = by1.max(py);
                    }
                    open_targets[ci].used = true;
                    reserved.insert((bx, by));
                    let &(ex, ey) = path.last().unwrap();
                    placed_port = Some(ItemPort {
                        at: (ex, ey), rate: *rate, from: SIDES[(in_dir + 2) % 4].to_string(), block: block.to_string(),
                    });
                    break;
                }
                InletOpt::Hop1 { ci, r, fe, ex, ey, bx, by, block, pray, .. } => {
                    let (cx, cy, in_dir) = (open_targets[ci].cx, open_targets[ci].cy, open_targets[ci].in_dir);
                    if occupied.contains_key(&(cx, cy)) || occupied.contains_key(&(ex, ey)) { continue; }
                    put(&mut tiles, &mut occupied, &mut consumers, block, cx, cy, in_dir, TileConfig::None, 1, None, false);
                    put(&mut tiles, &mut occupied, &mut consumers, block, ex, ey, r, TileConfig::Point(cx - ex, cy - ey), 1, None, false);
                    open_targets[ci].used = true;
                    placed_land_set.insert((cx, cy));
                    placed_entry_set.insert((ex, ey));
                    if let Some([p0, p1]) = pray {
                        phase_ray_clear_set.insert(p0);
                        phase_ray_clear_set.insert(p1);
                    }
                    reserved.insert((bx, by));
                    bx0 = bx0.min(cx).min(ex); bx1 = bx1.max(cx).max(ex);
                    by0 = by0.min(cy).min(ey); by1 = by1.max(cy).max(ey);
                    placed_port = Some(ItemPort {
                        at: (ex, ey), rate: *rate, from: SIDES[(fe + 2) % 4].to_string(), block: block.to_string(),
                    });
                    break;
                }
                InletOpt::Hop2 { ci, r1, r2, mx, my, fe, ex, ey, bx, by, .. } => {
                    let (cx, cy, in_dir) = (open_targets[ci].cx, open_targets[ci].cy, open_targets[ci].in_dir);
                    if occupied.contains_key(&(cx, cy)) || occupied.contains_key(&(mx, my)) || occupied.contains_key(&(ex, ey)) {
                        continue;
                    }
                    put(&mut tiles, &mut occupied, &mut consumers, SERPULO_BRIDGE, cx, cy, in_dir, TileConfig::None, 1, None, false);
                    put(&mut tiles, &mut occupied, &mut consumers, SERPULO_BRIDGE, mx, my, r1, TileConfig::Point(cx - mx, cy - my), 1, None, false);
                    put(&mut tiles, &mut occupied, &mut consumers, SERPULO_BRIDGE, ex, ey, r2, TileConfig::Point(mx - ex, my - ey), 1, None, false);
                    open_targets[ci].used = true;
                    placed_land_set.insert((cx, cy));
                    placed_land_set.insert((mx, my));
                    placed_entry_set.insert((ex, ey));
                    reserved.insert((bx, by));
                    bx0 = bx0.min(cx).min(mx).min(ex); bx1 = bx1.max(cx).max(mx).max(ex);
                    by0 = by0.min(cy).min(my).min(ey); by1 = by1.max(cy).max(my).max(ey);
                    placed_port = Some(ItemPort {
                        at: (ex, ey), rate: *rate, from: SIDES[(fe + 2) % 4].to_string(), block: SERPULO_BRIDGE.to_string(),
                    });
                    break;
                }
            }
        }
        let port = placed_port?;
        item_ports.entry(res.clone()).or_default().push(port);
    }

    // 4. Interior-first power grid placement
    if !consumers.is_empty() {
        let (mut minx, mut maxx, mut miny, mut maxy) = (i32::MAX, i32::MIN, i32::MAX, i32::MIN);
        for t in &tiles {
            let off = lo(t.size);
            minx = minx.min(t.x - off);
            maxx = maxx.max(t.x + t.size - 1 - off);
            miny = miny.min(t.y - off);
            maxy = maxy.max(t.y + t.size - 1 - off);
        }
        let cur_area = (maxx - minx + 1) * (maxy - miny + 1);
        let span = (maxx - minx + 1).max(maxy - miny + 1);

        let place_small = |pad: i32,
                           tiles: &mut Vec<Tile>,
                           occupied: &mut HashMap<(i32, i32), usize>,
                           reserved: &HashSet<(i32, i32)>| -> bool {
            let mut uncov: Vec<usize> = consumers.clone();
            let mut placed_nodes: Vec<(usize, i32, i32, usize)> = Vec::new(); // (ti, x, y, used_links)
            let saved_len = tiles.len();
            let mut added_cells: Vec<(i32, i32)> = Vec::new();

            for _ in 0..20 {
                if uncov.is_empty() { return true; }
                let mut best: Option<(i32, i32, Vec<usize>, Option<usize>, i32)> = None;
                for x in (minx - pad)..=(maxx + pad) {
                    for y in (miny - pad)..=(maxy + pad) {
                        if occupied.contains_key(&(x, y)) || reserved.contains(&(x, y)) { continue; }
                        let mut hits = Vec::new();
                        for &ci in &uncov {
                            let (cx, cy) = (tiles[ci].x, tiles[ci].y);
                            if (((cx - x) as f64).powi(2) + ((cy - y) as f64).powi(2)).sqrt() <= 5.85 {
                                hits.push(ci);
                            }
                        }
                        if hits.is_empty() { continue; }
                        let parent_idx = if placed_nodes.is_empty() {
                            None
                        } else {
                            let p = placed_nodes.iter().position(|&(_, nx, ny, ul)| {
                                ul < MAX_SMALL_LINKS
                                    && (((nx - x) as f64).powi(2) + ((ny - y) as f64).powi(2)).sqrt() <= 5.85
                            });
                            if p.is_none() { continue; }
                            p
                        };
                        let max_c = if uncov.len() > 8 { 8 } else { 9 };
                        hits.truncate(max_c);
                        let nw = maxx.max(x) - minx.min(x) + 1;
                        let nh = maxy.max(y) - miny.min(y) + 1;
                        let sc = hits.len() as i32 * 100 - nw * nh * 20;
                        if best.is_none() || sc > best.as_ref().unwrap().4 {
                            best = Some((x, y, hits, parent_idx, sc));
                        }
                    }
                }
                if best.is_none() && !placed_nodes.is_empty() {
                    // Relay node toward closest uncovered consumer
                    for x in (minx - pad - 1)..=(maxx + pad + 1) {
                        for y in (miny - pad - 1)..=(maxy + pad + 1) {
                            if occupied.contains_key(&(x, y)) || reserved.contains(&(x, y)) { continue; }
                            let Some(p_idx) = placed_nodes.iter().position(|&(_, nx, ny, ul)| {
                                ul < MAX_SMALL_LINKS
                                    && (((nx - x) as f64).powi(2) + ((ny - y) as f64).powi(2)).sqrt() <= 5.85
                            }) else { continue; };
                            let min_un = uncov.iter().map(|&ci| {
                                (((tiles[ci].x - x) as f64).powi(2) + ((tiles[ci].y - y) as f64).powi(2)).sqrt()
                            }).fold(f64::INFINITY, f64::min);
                            let nw = maxx.max(x) - minx.min(x) + 1;
                            let nh = maxy.max(y) - miny.min(y) + 1;
                            let sc = -(min_un * 100.0) as i32 - nw * nh * 20;
                            if best.is_none() || sc > best.as_ref().unwrap().4 {
                                best = Some((x, y, Vec::new(), Some(p_idx), sc));
                            }
                        }
                    }
                }
                let Some((bx, by, hits, parent_idx, _)) = best else { break; };
                let mut links: Vec<(i32, i32)> = hits.iter().map(|&ci| (tiles[ci].x - bx, tiles[ci].y - by)).collect();
                uncov.retain(|ci| !hits.contains(ci));
                if let Some(pi) = parent_idx {
                    let (pti, px, py, _) = placed_nodes[pi];
                    if let TileConfig::Links(ref mut pl) = tiles[pti].config {
                        pl.push((bx - px, by - py));
                    }
                    placed_nodes[pi].3 += 1;
                    links.push((px - bx, py - by));
                }
                let used_l = links.len() + if parent_idx.is_none() { 1 } else { 0 };
                let nti = tiles.len();
                tiles.push(Tile {
                    block: "power-node".into(), x: bx, y: by, rot: 0, size: 1,
                    config: TileConfig::Links(links), item_tag: None,
                });
                occupied.insert((bx, by), nti);
                added_cells.push((bx, by));
                placed_nodes.push((nti, bx, by, used_l));
            }
            if uncov.is_empty() {
                true
            } else {
                // Rollback
                tiles.truncate(saved_len);
                for c in added_cells { occupied.remove(&c); }
                false
            }
        };

        let mut powered_done = false;
        // 1) Try 1x1 small power nodes strictly inside bbox (pad=0)!
        if place_small(0, &mut tiles, &mut occupied, &reserved) {
            powered_done = true;
        }
        // 2) Try 2x2 large power node strictly inside bbox (cur_area unchanged)
        if !powered_done && consumers.len() <= MAX_LARGE_LINKS && span <= 24 {
            let mut best_lg: Option<(i32, i32, i32)> = None;
            for x in (minx - 1)..=maxx {
                for y in (miny - 1)..=maxy {
                    if !is_free_all(&occupied, &reserved, x, y)
                        || !is_free_all(&occupied, &reserved, x + 1, y)
                        || !is_free_all(&occupied, &reserved, x, y + 1)
                        || !is_free_all(&occupied, &reserved, x + 1, y + 1)
                    {
                        continue;
                    }
                    let (cx, cy) = (x as f64 + 0.5, y as f64 + 0.5);
                    if consumers.iter().all(|&ci| {
                        ((tiles[ci].x as f64 - cx).powi(2) + (tiles[ci].y as f64 - cy).powi(2)).sqrt() <= 14.8
                    }) {
                        let nw = maxx.max(x + 1) - minx.min(x) + 1;
                        let nh = maxy.max(y + 1) - miny.min(y) + 1;
                        let area = nw * nh;
                        if best_lg.is_none() || area < best_lg.unwrap().2 {
                            best_lg = Some((x, y, area));
                        }
                    }
                }
            }
            if let Some((lx, ly, area)) = best_lg {
                if area == cur_area {
                    let links: Vec<(i32, i32)> = consumers.iter().map(|&ci| (tiles[ci].x - lx, tiles[ci].y - ly)).collect();
                    if put(&mut tiles, &mut occupied, &mut Vec::new(), "power-node-large", lx, ly, 0, TileConfig::Links(links), 2, None, false).is_some() {
                        powered_done = true;
                    }
                }
            }
            if !powered_done && place_small(1, &mut tiles, &mut occupied, &reserved) {
                powered_done = true;
            }
            if !powered_done {
                if let Some((lx, ly, _)) = best_lg {
                    let links: Vec<(i32, i32)> = consumers.iter().map(|&ci| (tiles[ci].x - lx, tiles[ci].y - ly)).collect();
                    if put(&mut tiles, &mut occupied, &mut Vec::new(), "power-node-large", lx, ly, 0, TileConfig::Links(links), 2, None, false).is_some() {
                        powered_done = true;
                    }
                }
            }
        }
        if !powered_done && place_small(1, &mut tiles, &mut occupied, &reserved) {
            powered_done = true;
        }
        if !powered_done && place_small(2, &mut tiles, &mut occupied, &reserved) {
            powered_done = true;
        }
        if !powered_done { return None; }
    }

    // 5. Normalize coordinates to (0, 0)
    let (mut min_x, mut min_y) = (i32::MAX, i32::MAX);
    for t in &tiles {
        let off = lo(t.size);
        min_x = min_x.min(t.x - off);
        min_y = min_y.min(t.y - off);
    }
    for t in &mut tiles {
        t.x -= min_x;
        t.y -= min_y;
    }
    for ps in item_ports.values_mut() {
        for p in ps.iter_mut() {
            p.at.0 -= min_x;
            p.at.1 -= min_y;
        }
    }
    for p in out_ports.values_mut() {
        for o in p.outlets.iter_mut() {
            o.at.0 -= min_x; o.at.1 -= min_y;
            o.mark.0 -= min_x; o.mark.1 -= min_y;
        }
    }
    let (mut width, mut height) = (0, 0);
    for t in &tiles {
        let off = lo(t.size);
        width = width.max(t.x + t.size - off);
        height = height.max(t.y + t.size - off);
    }
    if width.max(height) > SCHEM_MAX { return None; }

    let p_node = tiles.iter()
        .find(|t| t.block == "power-node" || t.block == "power-node-large")
        .map(|t| (t.x, t.y));
    let powered: Vec<(i32, i32)> = consumers.iter().map(|&ci| (tiles[ci].x, tiles[ci].y)).collect();
    let phase_count = tiles.iter().filter(|t| t.block == PHASE).count();

    if !phase_rays_valid(&tiles, &item_ports, &out_ports) {
        return None;
    }

    Some(Layout {
        tiles,
        width,
        height,
        phase_count,
        ports: Ports {
            items: item_ports,
            products: out_ports,
            node: p_node,
            powered,
        },
    })
}
