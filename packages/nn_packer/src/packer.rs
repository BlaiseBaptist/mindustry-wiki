//! NN-guided floorplan packer: Policy+Value constructive rollouts, SA+LNS,
//! hub-flow-aware energy, K-way D4 tiling, and balanced multi-cluster splitting.

use std::collections::{BTreeMap, HashMap, HashSet};
use crate::nn::{PolicyValueNet, ScoreCache, IN_DIM};
use crate::router::{link_power_grids, phase_rays_valid, route_hub_candidate};
use crate::types::*;
use crate::dock::dock_stage_pair;
use crate::wet::{dock_wet_panel, split_wet_stages};

#[derive(Clone, Debug)]
pub struct PackConfig {
    pub seed: u64,
    pub rollouts: usize,
    pub sa_seeds: usize,
    pub sa_steps: usize,
    pub max_route_evals: usize,
}

impl Default for PackConfig {
    fn default() -> Self {
        Self {
            seed: 0x5EED_CAFE_1234_5678,
            rollouts: 24,
            sa_seeds: 6,
            sa_steps: 1800,
            max_route_evals: 60,
        }
    }
}

/// Build flat list of `MachineSpec` from a `FactoryInput`.
pub fn build_machines(input: &FactoryInput) -> Vec<MachineSpec> {
    let mut consumed_items: HashSet<String> = HashSet::new();
    for s in &input.stages {
        for k in s.inputs.keys() {
            consumed_items.insert(k.clone());
        }
    }

    let mut machines = Vec::new();
    let mut id = 0usize;
    for (si, s) in input.stages.iter().enumerate() {
        let in_rate: f64 = s.inputs.values().sum();
        let (item_out, out_rate) = s
            .item_outputs
            .iter()
            .next()
            .map(|(k, &v)| (k.clone(), v))
            .unwrap_or_else(|| (String::new(), 0.0));
        let is_final = !item_out.is_empty() && input.products.contains_key(&item_out);
        let is_interm = !item_out.is_empty() && consumed_items.contains(&item_out);
        for _ in 0..s.count {
            machines.push(MachineSpec {
                id,
                stage_idx: si,
                block: s.block.clone(),
                size: s.size,
                in_rate,
                in_types: s.inputs.len(),
                item_out: item_out.clone(),
                out_rate,
                is_interm,
                is_final,
                power: s.power,
                hub_group: 0,
            });
            id += 1;
        }
    }

    machines.sort_by(|a, b| {
        b.size
            .cmp(&a.size)
            .then_with(|| b.in_rate.partial_cmp(&a.in_rate).unwrap_or(std::cmp::Ordering::Equal))
            .then_with(|| b.is_interm.cmp(&a.is_interm))
            .then_with(|| a.stage_idx.cmp(&b.stage_idx))
    });
    for (i, m) in machines.iter_mut().enumerate() {
        m.id = i;
    }
    machines
}

fn needed_raw_inlets(raw: &BTreeMap<String, f64>) -> usize {
    let mut n = 0usize;
    for &rate in raw.values() {
        if rate <= 1e-6 {
            continue;
        }
        if rate <= BUS_MAX + 1e-9 {
            n += 1;
        } else {
            n += (rate / BUS_MAX_PHASE).ceil().max(1.0) as usize;
        }
    }
    n
}

fn extract_features(
    m: &MachineSpec,
    x0: i32,
    y0: i32,
    placed: &[Placed],
    cur_bb: &BBox,
    total_m_area: f32,
    placed_area: f32,
    min_free_hub_cells: i32,
) -> [f32; IN_DIM] {
    let s = m.size;
    let nx0 = cur_bb.x0.min(x0);
    let ny0 = cur_bb.y0.min(y0);
    let nx1 = cur_bb.x1.max(x0 + s);
    let ny1 = cur_bb.y1.max(y0 + s);
    let nw = (nx1 - nx0) as f32;
    let nh = (ny1 - ny0) as f32;
    let new_area = nw * nh;
    let d_area = new_area - cur_bb.area as f32;
    let cur_perim = 2.0 * (cur_bb.w + cur_bb.h) as f32;
    let new_perim = 2.0 * (nw + nh);

    let mut hub_gap1 = 0i32;
    let mut hub_gap0 = 0i32;
    let mut same_gap1 = 0i32;
    let mut same_gap0 = 0i32;
    let mut other_gap1 = 0i32;
    let mut other_gap0 = 0i32;
    let mut min_hub_dist = 1e9f32;
    let mut aligned = 0.0f32;
    let mut blocked_faces = 0i32;

    let mcx = x0 as f32 + s as f32 * 0.5;
    let mcy = y0 as f32 + s as f32 * 0.5;

    let mut free_hub_faces = 0i32;
    for p in placed {
        if x0 == p.x0 || x0 + s == p.x0 + p.size || y0 == p.y0 || y0 + s == p.y0 + p.size {
            aligned = 1.0;
        }
        if p.is_hub {
            let hcx = p.x0 as f32 + p.size as f32 * 0.5;
            let hcy = p.y0 as f32 + p.size as f32 * 0.5;
            let d = (mcx - hcx).abs() + (mcy - hcy).abs();
            if d < min_hub_dist {
                min_hub_dist = d;
            }
            let hs = p.size;
            for k in 0..hs {
                let cells = [
                    (p.x0 + hs, p.y0 + k),
                    (p.x0 - 1, p.y0 + k),
                    (p.x0 + k, p.y0 + hs),
                    (p.x0 + k, p.y0 - 1),
                ];
                for &(cx, cy) in &cells {
                    let hit_cand = cx >= x0 && cx < x0 + s && cy >= y0 && cy < y0 + s;
                    if !hit_cand && !overlaps_any(placed, cx, cy, 1, None) {
                        free_hub_faces += 1;
                    }
                }
            }
        }
        if let Some((gap, ov)) = edge_overlap_rect(x0, y0, s, p.x0, p.y0, p.size) {
            if gap == 0 {
                blocked_faces += ov;
            }
            if p.is_hub {
                if gap == 1 {
                    hub_gap1 += ov;
                } else if gap == 0 {
                    hub_gap0 += ov;
                }
            } else if p.stage_idx == m.stage_idx {
                if gap == 1 {
                    same_gap1 += ov;
                } else if gap == 0 {
                    same_gap0 += ov;
                }
            } else if gap == 1 {
                other_gap1 += ov;
            } else if gap == 0 {
                other_gap0 += ov;
            }
        }
    }

    let mut shared_pockets = 0i32;
    if hub_gap1 > 0 {
        for &(dx, dy) in &DIRS {
            for k in 0..s {
                let (cx, cy) = if dx == 1 {
                    (x0 + s, y0 + k)
                } else if dx == -1 {
                    (x0 - 1, y0 + k)
                } else if dy == 1 {
                    (x0 + k, y0 + s)
                } else {
                    (x0 + k, y0 - 1)
                };
                if overlaps_any(placed, cx, cy, 1, None) {
                    continue;
                }
                let mut touches_hub = false;
                let mut touches_other_m = false;
                for p in placed {
                    if let Some((g, _)) = edge_overlap_rect(cx, cy, 1, p.x0, p.y0, p.size) {
                        if g == 0 {
                            if p.is_hub {
                                touches_hub = true;
                            } else {
                                touches_other_m = true;
                            }
                        }
                    }
                }
                if touches_hub && touches_other_m {
                    shared_pockets += 1;
                }
            }
        }
    }

    let need_slots = (m.in_rate / BUS_MAX).ceil().max(1.0) as f32;
    let sf = s as f32;
    let interm_hub = if m.is_interm {
        if hub_gap0 > 0 {
            if free_hub_faces >= min_free_hub_cells {
                1.0
            } else {
                -1.5
            }
        } else {
            -0.2
        }
    } else {
        0.0
    };
    let final_hub = if m.is_final {
        if hub_gap0 > 0 { -2.0 } else { 0.3 }
    } else {
        0.0
    };
    let inside_bb =
        if x0 >= cur_bb.x0 && y0 >= cur_bb.y0 && x0 + s <= cur_bb.x1 && y0 + s <= cur_bb.y1 {
            1.0
        } else {
            0.0
        };
    let free_faces = ((4 * s - blocked_faces).max(0) as f32) / (4.0 * sf);
    let free_hub_ratio = (free_hub_faces as f32 / min_free_hub_cells.max(1) as f32).min(2.0);

    [
        d_area / total_m_area.max(1.0),
        (nw - nh).abs() / nw.max(nh).max(1.0),
        (placed_area + sf * sf) / new_area.max(1.0),
        (hub_gap1 as f32 / need_slots).min(2.0),
        hub_gap0 as f32 / sf,
        (same_gap1 as f32 / need_slots).min(2.0),
        same_gap0 as f32 / sf,
        other_gap1 as f32 / sf,
        other_gap0 as f32 / sf,
        (min_hub_dist / 15.0).min(2.0),
        interm_hub,
        final_hub,
        (shared_pockets as f32 / 2.0).min(2.0),
        (new_perim - cur_perim) / (4.0 * sf),
        inside_bb,
        free_hub_ratio,
        aligned,
        free_faces,
        0.0,
        sf / 3.0,
    ]
}

/// Candidate deduplication is membership-only, so a bitmap can cover the
/// common case without changing iteration order. Removed machines are parked
/// far away during repair; keep the sparse fallback for those coordinates.
struct CandidateSeen {
    origin: (i32, i32),
    rows: [u64; 64],
    distant: HashSet<(i32, i32)>,
}

impl CandidateSeen {
    fn new(center: (i32, i32)) -> Self {
        Self {
            origin: (center.0.wrapping_sub(32), center.1.wrapping_sub(32)),
            rows: [0; 64],
            distant: HashSet::new(),
        }
    }

    fn insert(&mut self, p: (i32, i32)) -> bool {
        let x = p.0.wrapping_sub(self.origin.0) as u32;
        let y = p.1.wrapping_sub(self.origin.1) as u32;
        if x < 64 && y < 64 {
            let row = &mut self.rows[y as usize];
            let bit = 1 << x;
            let fresh = *row & bit == 0;
            *row |= bit;
            fresh
        } else {
            self.distant.insert(p)
        }
    }
}

fn generate_candidates(
    m: &MachineSpec,
    placed: &[Placed],
    ignore: Option<usize>,
) -> Vec<(i32, i32)> {
    let s = m.size;
    let mut cands: Vec<(i32, i32)> = Vec::with_capacity(placed.len() * 18);
    let mut seen = CandidateSeen::new(placed.first().map_or((0, 0), |p| (p.x0, p.y0)));

    for (pi, p) in placed.iter().enumerate() {
        if ignore == Some(pi) {
            continue;
        }
        for &gap in &[0i32, 1i32] {
            if gap == 0 && p.is_hub && m.is_final {
                continue;
            }
            let xs = [p.x0 - s - gap, p.x0 + p.size + gap];
            let y_min = p.y0 - s + 1;
            let y_max = p.y0 + p.size - 1;
            for &cx in &xs {
                for cy in y_min..=y_max {
                    if seen.insert((cx, cy)) && !overlaps_any(placed, cx, cy, s, ignore) {
                        if !m.is_final || !touches_any_hub_gap0(placed, cx, cy, s, ignore) {
                            cands.push((cx, cy));
                        }
                    }
                }
            }
            let ys = [p.y0 - s - gap, p.y0 + p.size + gap];
            let x_min = p.x0 - s + 1;
            let x_max = p.x0 + p.size - 1;
            for &cy in &ys {
                for cx in x_min..=x_max {
                    if seen.insert((cx, cy)) && !overlaps_any(placed, cx, cy, s, ignore) {
                        if !m.is_final || !touches_any_hub_gap0(placed, cx, cy, s, ignore) {
                            cands.push((cx, cy));
                        }
                    }
                }
            }
        }
    }
    cands
}

#[inline]
fn touches_any_hub_gap0(placed: &[Placed], x0: i32, y0: i32, s: i32, ignore: Option<usize>) -> bool {
    for (i, p) in placed.iter().enumerate() {
        if !p.is_hub || ignore == Some(i) {
            continue;
        }
        if let Some((0, _)) = edge_overlap_rect(x0, y0, s, p.x0, p.y0, p.size) {
            return true;
        }
    }
    false
}

fn floorplan_energy(
    placed: &[Placed],
    net: &mut ScoreCache<'_>,
    total_m_area: f32,
    n_inlets: usize,
) -> f64 {
    let bb = bbox_of(placed);
    let mut energy = bb.area as f64;
    energy += (bb.w - bb.h).abs() as f64 * 0.35;

    let n = placed.len();
    let mut hop = vec![99u8; n];
    let mut hub_g1_cnt = vec![0i32; n];
    let mut hub_g0_cnt = vec![0i32; n];
    let mut same_g1_cnt = vec![0i32; n];
    let mut min_hd = vec![100i32; n];

    let mut free_hub_cells = 0usize;
    let mut hub_unloader_cells = 0usize;
    let mut approx_flow = vec![0.0f64; n];
    for (hi, h) in placed.iter().enumerate() {
        if !h.is_hub {
            continue;
        }
        hop[hi] = 0;
        let hs = h.size;
        for k in 0..hs {
            let cells = [
                (h.x0 + hs, h.y0 + k),
                (h.x0 - 1, h.y0 + k),
                (h.x0 + k, h.y0 + hs),
                (h.x0 + k, h.y0 - 1),
            ];
            for &(cx, cy) in &cells {
                if overlaps_any(placed, cx, cy, 1, None) {
                    continue;
                }
                free_hub_cells += 1;
                let mut touched: Vec<usize> = Vec::new();
                for (mi, m) in placed.iter().enumerate() {
                    if m.is_hub {
                        continue;
                    }
                    if let Some((0, _)) = edge_overlap_rect(cx, cy, 1, m.x0, m.y0, m.size) {
                        touched.push(mi);
                        hop[mi] = 1;
                        hub_g1_cnt[mi] += 1;
                    }
                }
                if !touched.is_empty() {
                    hub_unloader_cells += 1;
                    let share = BUS_MAX / (touched.len() as f64);
                    for &mi in &touched {
                        approx_flow[mi] += share;
                    }
                }
            }
        }
    }

    let mut total_in_need = 0.0f64;
    for i in 0..n {
        if placed[i].is_hub {
            continue;
        }
        total_in_need += placed[i].in_rate;
        for j in 0..n {
            if i == j {
                continue;
            }
            if placed[j].is_hub {
                let d = (placed[i].x0 - placed[j].x0).abs() + (placed[i].y0 - placed[j].y0).abs();
                if d < min_hd[i] {
                    min_hd[i] = d;
                }
                if let Some((0, ov)) = edge_overlap_rect(
                    placed[i].x0,
                    placed[i].y0,
                    placed[i].size,
                    placed[j].x0,
                    placed[j].y0,
                    placed[j].size,
                ) {
                    hub_g0_cnt[i] += ov;
                }
            } else if placed[j].stage_idx == placed[i].stage_idx {
                if let Some((1, ov)) = edge_overlap_rect(
                    placed[i].x0,
                    placed[i].y0,
                    placed[i].size,
                    placed[j].x0,
                    placed[j].y0,
                    placed[j].size,
                ) {
                    same_g1_cnt[i] += ov;
                }
            }
        }
    }

    for i in 0..n {
        if placed[i].is_hub || hop[i] <= 1 || placed[i].in_types > 2 {
            continue;
        }
        for j in 0..n {
            if placed[j].is_hub || hop[j] != 1 || placed[j].stage_idx != placed[i].stage_idx {
                continue;
            }
            if let Some((1, _)) = edge_overlap_rect(
                placed[i].x0,
                placed[i].y0,
                placed[i].size,
                placed[j].x0,
                placed[j].y0,
                placed[j].size,
            ) {
                hop[i] = 2;
                break;
            }
        }
    }

    let min_unloaders = (total_in_need / BUS_MAX).ceil() as usize;
    let needed_hub_cells = n_inlets + min_unloaders;
    let mut penalty = 0.0f64;

    if free_hub_cells < needed_hub_cells {
        penalty += (needed_hub_cells - free_hub_cells) as f64 * 120.0;
    }
    let usable_unloaders = hub_unloader_cells.min(free_hub_cells.saturating_sub(n_inlets));
    if usable_unloaders < min_unloaders {
        penalty += (min_unloaders - usable_unloaders) as f64 * 110.0;
    }

    let mut total_val = 0.0f64;
    for i in 0..n {
        let p = &placed[i];
        if p.is_hub {
            continue;
        }
        if p.is_final && hub_g0_cnt[i] > 0 {
            penalty += 150.0;
        }
        if hop[i] > 2 {
            penalty += 140.0 + min_hd[i] as f64 * 4.0;
        } else if hop[i] == 2 {
            let need_hop2 = (p.in_rate / 5.0).ceil() as i32;
            if same_g1_cnt[i] < need_hop2 {
                penalty += (need_hop2 - same_g1_cnt[i]) as f64 * 90.0;
            }
        } else if hop[i] == 1 {
            let need_hop1 = (p.in_rate / BUS_MAX).ceil() as i32;
            if hub_g1_cnt[i] < need_hop1 {
                penalty += (need_hop1 - hub_g1_cnt[i]) as f64 * 60.0;
            }
            if approx_flow[i] + 1e-4 < p.in_rate {
                penalty += (p.in_rate - approx_flow[i]) * 25.0;
            }
        }
        if p.is_interm && hub_g0_cnt[i] > 0 && free_hub_cells >= needed_hub_cells && n_inlets < 4 {
            energy -= 2.5;
        }

        let need = (p.in_rate / BUS_MAX).ceil().max(1.0) as f32;
        let feat = [
            0.0,
            (bb.w - bb.h).abs() as f32 / bb.w.max(bb.h).max(1) as f32,
            total_m_area / bb.area.max(1) as f32,
            (hub_g1_cnt[i] as f32 / need).min(2.0),
            hub_g0_cnt[i] as f32 / p.size as f32,
            (same_g1_cnt[i] as f32 / need).min(2.0),
            0.0,
            0.0,
            0.0,
            (min_hd[i] as f32 / 15.0).min(2.0),
            if p.is_interm && hub_g0_cnt[i] > 0 { 1.0 } else { 0.0 },
            if p.is_final && hub_g0_cnt[i] > 0 { -2.0 } else { 0.3 },
            0.0,
            0.0,
            1.0,
            (free_hub_cells as f32 / needed_hub_cells.max(1) as f32).min(2.0),
            0.5,
            0.5,
            0.0,
            p.size as f32 / 3.0,
        ];
        total_val += net.value(&feat) as f64;
    }

    let n_m = placed.iter().filter(|p| !p.is_hub).count().max(1) as f64;
    energy + penalty - (total_val / n_m) * 3.0
}

fn nn_construct(
    hubs: &[(&str, i32, i32, i32)],
    machines: &[MachineSpec],
    net: &mut ScoreCache<'_>,
    rng: &mut Rng,
    temp: f32,
    min_free_hub_cells: i32,
) -> Option<Vec<Placed>> {
    let mut placed: Vec<Placed> = Vec::with_capacity(hubs.len() + machines.len());
    for (hi, &(blk, sz, x0, y0)) in hubs.iter().enumerate() {
        placed.push(Placed {
            is_hub: true,
            hub_idx: hi,
            spec_idx: 0,
            block: blk.to_string(),
            size: sz,
            stage_idx: usize::MAX,
            in_rate: 0.0,
            in_types: 0,
            out_rate: 0.0,
            item_out: String::new(),
            is_interm: false,
            is_final: false,
            power: false,
            x0,
            y0,
        });
    }

    let total_m_area: f32 = machines.iter().map(|m| (m.size * m.size) as f32).sum::<f32>()
        + hubs.iter().map(|h| (h.1 * h.1) as f32).sum::<f32>();
    let mut placed_area: f32 = hubs.iter().map(|h| (h.1 * h.1) as f32).sum();

    let mut order: Vec<usize> = (0..machines.len()).collect();
    if temp > 0.08 && order.len() > 2 {
        for i in 0..order.len() - 1 {
            if rng.next_f32() < 0.25 {
                order.swap(i, i + 1);
            }
        }
    }

    for &mi in &order {
        let m = &machines[mi];
        let cands = generate_candidates(m, &placed, None);
        if cands.is_empty() {
            return None;
        }
        let cur_bb = bbox_of(&placed);
        let mut scores: Vec<f32> = Vec::with_capacity(cands.len());
        let mut max_s = f32::NEG_INFINITY;
        for &(cx, cy) in &cands {
            let feat = extract_features(
                m,
                cx,
                cy,
                &placed,
                &cur_bb,
                total_m_area,
                placed_area,
                min_free_hub_cells,
            );
            let sc = net.policy(&feat);
            if sc > max_s {
                max_s = sc;
            }
            scores.push(sc);
        }

        let chosen_idx = if temp <= 0.02 {
            scores
                .iter()
                .enumerate()
                .max_by(|a, b| a.1.partial_cmp(b.1).unwrap_or(std::cmp::Ordering::Equal))
                .map(|(i, _)| i)
                .unwrap_or(0)
        } else {
            let mut weights = Vec::with_capacity(scores.len());
            let mut sum = 0.0f32;
            for &sc in &scores {
                let w = ((sc - max_s) / temp).clamp(-20.0, 0.0).exp();
                weights.push(w);
                sum += w;
            }
            let mut r = rng.next_f32() * sum;
            let mut pick = weights.len() - 1;
            for (i, &w) in weights.iter().enumerate() {
                r -= w;
                if r <= 0.0 {
                    pick = i;
                    break;
                }
            }
            pick
        };

        let (cx, cy) = cands[chosen_idx];
        placed.push(Placed {
            is_hub: false,
            hub_idx: m.hub_group,
            spec_idx: mi,
            block: m.block.clone(),
            size: m.size,
            stage_idx: m.stage_idx,
            in_rate: m.in_rate,
            in_types: m.in_types,
            out_rate: m.out_rate,
            item_out: m.item_out.clone(),
            is_interm: m.is_interm,
            is_final: m.is_final,
            power: m.power,
            x0: cx,
            y0: cy,
        });
        placed_area += (m.size * m.size) as f32;
    }

    Some(placed)
}

fn optimize_topology(
    hubs: &[(&str, i32, i32, i32)],
    machines: &[MachineSpec],
    cluster_raw: &BTreeMap<String, f64>,
    cluster_prods: &BTreeMap<String, ProductSpec>,
    net: &mut ScoreCache<'_>,
    cfg: &PackConfig,
    seed_offset: u64,
    best_known_area: i32,
) -> Option<Layout> {
    if machines.is_empty() {
        return None;
    }
    let mut rng = Rng::new(cfg.seed ^ seed_offset);
    let total_m_area: f32 = machines.iter().map(|m| (m.size * m.size) as f32).sum::<f32>()
        + hubs.iter().map(|h| (h.1 * h.1) as f32).sum::<f32>();
    let n_inlets = needed_raw_inlets(cluster_raw);
    let total_in_rate: f64 = machines.iter().map(|m| m.in_rate).sum();
    let min_free_hub_cells = (n_inlets + (total_in_rate / BUS_MAX).ceil() as usize) as i32;

    let mut pool: Vec<(f64, Vec<Placed>)> = Vec::with_capacity(cfg.rollouts);
    for r in 0..cfg.rollouts {
        let temp = if r == 0 {
            0.0
        } else if r < 6 {
            0.15
        } else {
            0.35 + (r as f32 / cfg.rollouts as f32) * 0.55
        };
        if let Some(pl) = nn_construct(hubs, machines, net, &mut rng, temp, min_free_hub_cells) {
            let e = floorplan_energy(&pl, net, total_m_area, n_inlets);
            pool.push((e, pl));
        }
    }
    if pool.is_empty() {
        return None;
    }
    pool.sort_by(|a, b| a.0.partial_cmp(&b.0).unwrap_or(std::cmp::Ordering::Equal));

    let mut best_layout: Option<Layout> = None;
    let mut route_evals = 0usize;
    let mut seen_sigs: HashSet<Vec<(i32, i32)>> = HashSet::new();

    let mut try_route = |pl: &[Placed], best_layout: &mut Option<Layout>| {
        if route_evals >= cfg.max_route_evals {
            return;
        }
        let bb = bbox_of(pl);
        let area_cap = best_layout
            .as_ref()
            .map(|l| l.area())
            .unwrap_or(best_known_area);
        if bb.area > area_cap.saturating_add(24) {
            return;
        }
        let mut sig: Vec<(i32, i32)> = pl.iter().map(|p| (p.x0 - bb.x0, p.y0 - bb.y0)).collect();
        sig.sort();
        if !seen_sigs.insert(sig) {
            return;
        }
        route_evals += 1;
        if let Some(lay) = route_hub_candidate(pl, cluster_raw, cluster_prods) {
            if best_layout.as_ref().map_or(true, |b| lay.better_than(b)) {
                *best_layout = Some(lay);
            }
        }
    };

    for (_, pl) in pool.iter().take(4) {
        try_route(pl, &mut best_layout);
    }

    let n_hubs = hubs.len();
    let n_total = n_hubs + machines.len();
    let num_seeds = cfg.sa_seeds.min(pool.len());

    for seed_i in 0..num_seeds {
        let mut cur = pool[seed_i].1.clone();
        let mut cur_e = pool[seed_i].0;
        let mut local_best = cur.clone();
        let mut local_best_e = cur_e;

        let t_start = 18.0f64;
        let t_end = 0.20f64;

        for step in 0..cfg.sa_steps {
            let frac = step as f64 / cfg.sa_steps.max(1) as f64;
            let temp = t_start * (t_end / t_start).powf(frac);

            let mv = rng.gen_range(100);
            if mv < 55 {
                let idx = n_hubs + rng.gen_range(machines.len());
                let m = &machines[cur[idx].spec_idx];
                let cands = generate_candidates(m, &cur, Some(idx));
                if cands.is_empty() {
                    continue;
                }
                let (nx, ny) = cands[rng.gen_range(cands.len())];
                let (ox, oy) = (cur[idx].x0, cur[idx].y0);
                if nx == ox && ny == oy {
                    continue;
                }
                cur[idx].x0 = nx;
                cur[idx].y0 = ny;
                let ne = floorplan_energy(&cur, net, total_m_area, n_inlets);
                let de = ne - cur_e;
                if de <= 0.0 || rng.next_f64() < (-de / temp).exp() {
                    cur_e = ne;
                    if ne < local_best_e {
                        local_best_e = ne;
                        local_best = cur.clone();
                    }
                } else {
                    cur[idx].x0 = ox;
                    cur[idx].y0 = oy;
                }
            } else if mv < 75 && machines.len() >= 2 {
                let a = n_hubs + rng.gen_range(machines.len());
                let b = n_hubs + rng.gen_range(machines.len());
                if a == b || cur[a].size != cur[b].size {
                    continue;
                }
                let (ax, ay) = (cur[a].x0, cur[a].y0);
                let (bx, by) = (cur[b].x0, cur[b].y0);
                if (cur[a].is_final && touches_any_hub_gap0(&cur, bx, by, cur[a].size, Some(b)))
                    || (cur[b].is_final && touches_any_hub_gap0(&cur, ax, ay, cur[b].size, Some(a)))
                {
                    continue;
                }
                cur[a].x0 = bx;
                cur[a].y0 = by;
                cur[b].x0 = ax;
                cur[b].y0 = ay;
                let ne = floorplan_energy(&cur, net, total_m_area, n_inlets);
                let de = ne - cur_e;
                if de <= 0.0 || rng.next_f64() < (-de / temp).exp() {
                    cur_e = ne;
                    if ne < local_best_e {
                        local_best_e = ne;
                        local_best = cur.clone();
                    }
                } else {
                    cur[a].x0 = ax;
                    cur[a].y0 = ay;
                    cur[b].x0 = bx;
                    cur[b].y0 = by;
                }
            } else if mv < 90 && machines.len() >= 2 {
                let bb = bbox_of(&cur);
                let mut border_idxs: Vec<usize> = Vec::new();
                for i in n_hubs..n_total {
                    let p = &cur[i];
                    if p.x0 == bb.x0
                        || p.x0 + p.size == bb.x1
                        || p.y0 == bb.y0
                        || p.y0 + p.size == bb.y1
                    {
                        border_idxs.push(i);
                    }
                }
                if border_idxs.is_empty() {
                    continue;
                }
                let idx = border_idxs[rng.gen_range(border_idxs.len())];
                let m = &machines[cur[idx].spec_idx];
                let cands = generate_candidates(m, &cur, Some(idx));
                if cands.is_empty() {
                    continue;
                }
                let mut best_c = (cur[idx].x0, cur[idx].y0);
                let mut best_sc = f32::NEG_INFINITY;
                let placed_area = total_m_area - (m.size * m.size) as f32;
                for &(cx, cy) in &cands {
                    let feat = extract_features(
                        m,
                        cx,
                        cy,
                        &cur,
                        &bb,
                        total_m_area,
                        placed_area,
                        min_free_hub_cells,
                    );
                    let sc = net.policy(&feat);
                    if sc > best_sc {
                        best_sc = sc;
                        best_c = (cx, cy);
                    }
                }
                let (ox, oy) = (cur[idx].x0, cur[idx].y0);
                cur[idx].x0 = best_c.0;
                cur[idx].y0 = best_c.1;
                let ne = floorplan_energy(&cur, net, total_m_area, n_inlets);
                let de = ne - cur_e;
                if de <= 0.0 || rng.next_f64() < (-de / temp).exp() {
                    cur_e = ne;
                    if ne < local_best_e {
                        local_best_e = ne;
                        local_best = cur.clone();
                    }
                } else {
                    cur[idx].x0 = ox;
                    cur[idx].y0 = oy;
                }
            } else if machines.len() >= 3 {
                let a = n_hubs + rng.gen_range(machines.len());
                let mut b = n_hubs + rng.gen_range(machines.len());
                if b == a {
                    b = n_hubs + ((a - n_hubs + 1) % machines.len());
                }
                let (hi_i, lo_i) = if a > b { (a, b) } else { (b, a) };
                let backup = cur.clone();
                let ma = cur[hi_i].spec_idx;
                let mb = cur[lo_i].spec_idx;
                cur[hi_i].x0 = 9999;
                cur[lo_i].x0 = 9999;
                let mut repaired = true;
                for &ti in &[lo_i, hi_i] {
                    let m = &machines[if ti == hi_i { ma } else { mb }];
                    let cands = generate_candidates(m, &cur, Some(ti));
                    if cands.is_empty() {
                        repaired = false;
                        break;
                    }
                    let bb = bbox_of(&cur);
                    let mut best_c = cands[0];
                    let mut best_sc = f32::NEG_INFINITY;
                    for &(cx, cy) in &cands {
                        let feat = extract_features(
                            m,
                            cx,
                            cy,
                            &cur,
                            &bb,
                            total_m_area,
                            total_m_area * 0.8,
                            min_free_hub_cells,
                        );
                        let sc = net.policy(&feat) + (rng.next_f32() - 0.5) * 0.25;
                        if sc > best_sc {
                            best_sc = sc;
                            best_c = (cx, cy);
                        }
                    }
                    cur[ti].x0 = best_c.0;
                    cur[ti].y0 = best_c.1;
                }
                if repaired {
                    let ne = floorplan_energy(&cur, net, total_m_area, n_inlets);
                    let de = ne - cur_e;
                    if de <= 0.0 || rng.next_f64() < (-de / temp).exp() {
                        cur_e = ne;
                        if ne < local_best_e {
                            local_best_e = ne;
                            local_best = cur.clone();
                        }
                    } else {
                        cur = backup;
                    }
                } else {
                    cur = backup;
                }
            }

            if step == cfg.sa_steps / 3 || step == (cfg.sa_steps * 2) / 3 || step == cfg.sa_steps - 1 {
                try_route(&local_best, &mut best_layout);
            }
        }
        try_route(&local_best, &mut best_layout);
    }

    best_layout
}

fn pack_dry_single_cluster(
    input: &FactoryInput,
    net: &mut ScoreCache<'_>,
    cfg: &PackConfig,
    best_known_area: i32,
) -> Vec<Layout> {
    let machines = build_machines(input);
    if machines.is_empty() {
        return Vec::new();
    }
    let n_m = machines.len();
    let total_in: f64 = machines.iter().map(|m| m.in_rate).sum();
    let n_inlets = needed_raw_inlets(&input.raw);
    let mut results: Vec<Layout> = Vec::new();
    let mut cur_best_area = best_known_area;

    let mut try_topo = |hubs: &[(&str, i32, i32, i32)], seed_off: u64| {
        if let Some(lay) = optimize_topology(
            hubs,
            &machines,
            &input.raw,
            &input.products,
            net,
            cfg,
            seed_off,
            cur_best_area,
        ) {
            if lay.area() < cur_best_area {
                cur_best_area = lay.area();
            }
            results.push(lay);
        }
    };

    let min_un = (total_in / BUS_MAX).ceil() as usize;
    if n_m <= 12 && n_inlets + min_un <= 8 {
        try_topo(&[("container", 2, 0, 0)], 0x101);
    }
    if n_inlets + min_un <= 12 && n_m <= 16 {
        try_topo(&[("vault", 3, 0, 0)], 0x202);
        if n_m <= 14 {
            try_topo(&[("vault", 3, 0, 0)], 0x707);
        }
    }


    results.sort_by(|a, b| {
        if a.better_than(b) {
            std::cmp::Ordering::Less
        } else if b.better_than(a) {
            std::cmp::Ordering::Greater
        } else {
            std::cmp::Ordering::Equal
        }
    });
    results.truncate(3);
    results
}

fn merge_layouts_grid(units: &[Layout], cols: usize, pad: i32) -> Option<Layout> {
    if units.is_empty() || cols == 0 {
        return None;
    }
    let rows = (units.len() + cols - 1) / cols;
    let mut col_w = vec![0i32; cols];
    let mut row_h = vec![0i32; rows];
    for (idx, u) in units.iter().enumerate() {
        let c = idx % cols;
        let r = idx / cols;
        col_w[c] = col_w[c].max(u.width);
        row_h[r] = row_h[r].max(u.height);
    }
    let mut col_x = vec![0i32; cols];
    let mut row_y = vec![0i32; rows];
    for c in 1..cols {
        col_x[c] = col_x[c - 1] + col_w[c - 1] + pad;
    }
    for r in 1..rows {
        row_y[r] = row_y[r - 1] + row_h[r - 1] + pad;
    }
    let total_w = col_x[cols - 1] + col_w[cols - 1];
    let total_h = row_y[rows - 1] + row_h[rows - 1];
    if total_w.max(total_h) > SCHEM_MAX {
        return None;
    }

    let mut tiles: Vec<Tile> = Vec::new();
    let mut occ: HashMap<(i32, i32), usize> = HashMap::new();
    let mut ext_cells: HashSet<(i32, i32)> = HashSet::new();
    let mut new_items: BTreeMap<String, Vec<ItemPort>> = BTreeMap::new();
    let mut new_prods: BTreeMap<String, ProductPort> = BTreeMap::new();
    let mut all_powered: Vec<(i32, i32)> = Vec::new();

    for (idx, u) in units.iter().enumerate() {
        let ox = col_x[idx % cols];
        let oy = row_y[idx / cols];
        for t in &u.tiles {
            let mut nt = t.clone();
            nt.x += ox;
            nt.y += oy;
            let ti = tiles.len();
            let off = lo(nt.size);
            for dx in 0..nt.size {
                for dy in 0..nt.size {
                    let cell = (nt.x + dx - off, nt.y + dy - off);
                    if occ.contains_key(&cell) {
                        return None;
                    }
                    occ.insert(cell, ti);
                }
            }
            tiles.push(nt);
        }
        for (r, ps) in &u.ports.items {
            for p in ps {
                let mut sp = p.clone();
                sp.at = (p.at.0 + ox, p.at.1 + oy);
                if let Some(d) = side_to_dir(&sp.from) {
                    ext_cells.insert((sp.at.0 + DIRS[d].0, sp.at.1 + DIRS[d].1));
                }
                new_items.entry(r.clone()).or_default().push(sp);
            }
        }
        for (r, p) in &u.ports.products {
            let entry = new_prods.entry(r.clone()).or_insert_with(|| ProductPort {
                outlets: Vec::new(),
                total_rate: 0.0,
                at_least: p.at_least,
            });
            entry.total_rate += p.total_rate;
            for o in &p.outlets {
                let mut so = o.clone();
                so.at = (o.at.0 + ox, o.at.1 + oy);
                so.mark = (o.mark.0 + ox, o.mark.1 + oy);
                if let Some(d) = side_to_dir(&so.side) {
                    ext_cells.insert((so.at.0 + DIRS[d].0, so.at.1 + DIRS[d].1));
                }
                entry.outlets.push(so);
            }
        }
        for &(px, py) in &u.ports.powered {
            all_powered.push((px + ox, py + oy));
        }
    }

    for &ec in &ext_cells {
        if occ.contains_key(&ec) {
            return None;
        }
    }
    let mut out_ext_cells: Vec<(i32, i32)> = Vec::new();
    for p in new_prods.values() {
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
    for ps in new_items.values() {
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
    if pad == 0 {
        let mut cell_unit: HashMap<(i32, i32), usize> = HashMap::new();
        for (idx, u) in units.iter().enumerate() {
            let ox = col_x[idx % cols];
            let oy = row_y[idx / cols];
            for t in &u.tiles {
                let off = lo(t.size);
                for dx in 0..t.size {
                    for dy in 0..t.size {
                        cell_unit.insert((t.x + ox + dx - off, t.y + oy + dy - off), idx);
                    }
                }
            }
        }
        for (&(x, y), &ti) in &occ {
            let ua = cell_unit[&(x, y)];
            let ba = tiles[ti].block.as_str();
            let a_io = ba == "unloader"
                || ba == SERPULO_BRIDGE
                || ba == PHASE
                || ba == "conveyor"
                || ba == "titanium-conveyor"
                || ba == "vault"
                || ba == "container";
            if !a_io {
                continue;
            }
            for &(dx, dy) in &DIRS {
                if let Some(&nb_ti) = occ.get(&(x + dx, y + dy)) {
                    let ub = cell_unit[&(x + dx, y + dy)];
                    if ua != ub {
                        let bb = tiles[nb_ti].block.as_str();
                        if bb != "power-node" && bb != "power-node-large" {
                            return None;
                        }
                    }
                }
            }
        }
    }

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

    let pn_ids: Vec<usize> = tiles
        .iter()
        .enumerate()
        .filter(|(_, t)| t.block == "power-node" || t.block == "power-node-large")
        .map(|(i, _)| i)
        .collect();
    if !link_power_grids(&mut tiles, &pn_ids, total_w, total_h) {
        return None;
    }

    let node_pos = tiles
        .iter()
        .find(|t| t.block == "power-node-large" || t.block == "power-node")
        .map(|t| (t.x, t.y));
    let ports = Ports {
        items: new_items,
        products: new_prods,
        node: node_pos,
        powered: all_powered,
    };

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

fn divide_factory(input: &FactoryInput, k: usize) -> Option<FactoryInput> {
    if k <= 1 {
        return None;
    }
    for s in &input.stages {
        if s.count % k != 0 || s.count == 0 {
            return None;
        }
    }
    let kf = k as f64;
    let stages = input
        .stages
        .iter()
        .map(|s| StageInput {
            block: s.block.clone(),
            size: s.size,
            count: s.count / k,
            run: s.run / kf,
            inputs: s.inputs.clone(),
            item_outputs: s.item_outputs.clone(),
            liquid_inputs: s.liquid_inputs.clone(),
            liquid_outputs: s.liquid_outputs.clone(),
            power: s.power,
        })
        .collect();
    let raw = input.raw.iter().map(|(r, &v)| (r.clone(), v / kf)).collect();
    let products = input
        .products
        .iter()
        .map(|(r, p)| {
            (
                r.clone(),
                ProductSpec {
                    rate: p.rate / kf,
                    at_least: p.at_least,
                },
            )
        })
        .collect();
    Some(FactoryInput {
        stages,
        raw,
        products,
        no_excess: input.no_excess,
    })
}

fn split_factory_two_way(input: &FactoryInput) -> Option<(FactoryInput, FactoryInput)> {
    let total_m: usize = input.stages.iter().map(|s| s.count).sum();
    if total_m < 5 {
        return None;
    }
    if input.stages.iter().any(|s| s.count < 2) {
        return None;
    }
    if input.stages.iter().all(|s| s.count % 2 == 0) {
        return None;
    }
    let build_half = |ceil_half: bool| -> FactoryInput {
        let mut stages = Vec::with_capacity(input.stages.len());
        for s in &input.stages {
            let c = if ceil_half {
                (s.count + 1) / 2
            } else {
                s.count / 2
            };
            let ratio = c as f64 / s.count as f64;
            stages.push(StageInput {
                block: s.block.clone(),
                size: s.size,
                count: c,
                run: s.run * ratio,
                inputs: s.inputs.clone(),
                item_outputs: s.item_outputs.clone(),
                liquid_inputs: s.liquid_inputs.clone(),
                liquid_outputs: s.liquid_outputs.clone(),
                power: s.power,
            });
        }
        let mut consumed: BTreeMap<String, f64> = BTreeMap::new();
        let mut produced: BTreeMap<String, f64> = BTreeMap::new();
        for s in &stages {
            for (k, &v) in &s.inputs {
                *consumed.entry(k.clone()).or_insert(0.0) += v * s.run;
            }
            for (k, &v) in &s.item_outputs {
                *produced.entry(k.clone()).or_insert(0.0) += v * s.run;
            }
        }
        let mut raw: BTreeMap<String, f64> = BTreeMap::new();
        for (k, &c_rate) in &consumed {
            let p_rate = produced.get(k).copied().unwrap_or(0.0);
            if c_rate > p_rate + 1e-6 {
                raw.insert(k.clone(), c_rate - p_rate);
            }
        }
        let mut products: BTreeMap<String, ProductSpec> = BTreeMap::new();
        for (k, spec) in &input.products {
            let p_rate = produced.get(k).copied().unwrap_or(0.0);
            let c_rate = consumed.get(k).copied().unwrap_or(0.0);
            let net = (p_rate - c_rate).max(0.0);
            if net > 1e-6 {
                products.insert(
                    k.clone(),
                    ProductSpec {
                        rate: net,
                        at_least: spec.at_least,
                    },
                );
            }
        }
        FactoryInput {
            stages,
            raw,
            products,
            no_excess: input.no_excess,
        }
    };

    let a = build_half(true);
    let b = build_half(false);
    if !a.raw.keys().chain(b.raw.keys()).any(|k| !input.raw.contains_key(k)) {
        return Some((a, b));
    }
    // For 2-stage chains where ceil/floor broke intermediate balance (e.g. surge-3.2: 7+4 -> (5+3)+(2+1)),
    // search for any self-sufficient integer split (c0_a, c1_a) + (c0_b, c1_b)!
    if input.stages.len() == 2 {
        let s0 = &input.stages[0];
        let s1 = &input.stages[1];
        for c0a in 1..s0.count {
            for c1a in 1..s1.count {
                let c0b = s0.count - c0a;
                let c1b = s1.count - c1a;
                // Compute exact producer run needed by consumer c1 (if s0 -> s1 or s1 -> s0)
                let (r0a, r1a, r0b, r1b) = if let Some((ir, &per_out)) = s0.item_outputs.iter().next() {
                    if let Some(&per_in) = s1.inputs.get(ir) {
                        let r1a = s1.run * (c1a as f64 / s1.count as f64);
                        let r1b = s1.run - r1a;
                        let r0a = (r1a * per_in / per_out).min(s0.run);
                        let r0b = (s0.run - r0a).max(0.0);
                        if r0a <= c0a as f64 + 1e-6 && r0b <= c0b as f64 + 1e-6 && r0b * per_out + 1e-6 >= r1b * per_in {
                            (r0a, r1a, r0b, r1b)
                        } else {
                            continue;
                        }
                    } else {
                        (s0.run * (c0a as f64 / s0.count as f64), s1.run * (c1a as f64 / s1.count as f64),
                         s0.run * (c0b as f64 / s0.count as f64), s1.run * (c1b as f64 / s1.count as f64))
                    }
                } else {
                    (s0.run * (c0a as f64 / s0.count as f64), s1.run * (c1a as f64 / s1.count as f64),
                     s0.run * (c0b as f64 / s0.count as f64), s1.run * (c1b as f64 / s1.count as f64))
                };
                let make_sub = |c0: usize, r0: f64, c1: usize, r1: f64| -> FactoryInput {
                    let st = vec![
                        StageInput { count: c0, run: r0, ..s0.clone() },
                        StageInput { count: c1, run: r1, ..s1.clone() },
                    ];
                    let mut consumed: BTreeMap<String, f64> = BTreeMap::new();
                    let mut produced: BTreeMap<String, f64> = BTreeMap::new();
                    for s in &st {
                        for (k, &v) in &s.inputs { *consumed.entry(k.clone()).or_insert(0.0) += v * s.run; }
                        for (k, &v) in &s.item_outputs { *produced.entry(k.clone()).or_insert(0.0) += v * s.run; }
                    }
                    let mut raw = BTreeMap::new();
                    for (k, &cr) in &consumed {
                        let pr = produced.get(k).copied().unwrap_or(0.0);
                        if cr > pr + 1e-6 { raw.insert(k.clone(), cr - pr); }
                    }
                    let mut products = BTreeMap::new();
                    for (k, spec) in &input.products {
                        let net = (produced.get(k).copied().unwrap_or(0.0) - consumed.get(k).copied().unwrap_or(0.0)).max(0.0);
                        if net > 1e-6 { products.insert(k.clone(), ProductSpec { rate: net, at_least: spec.at_least }); }
                    }
                    FactoryInput { stages: st, raw, products, no_excess: input.no_excess }
                };
                // Check max capacity (count * per_out >= c_run * per_in) on BOTH halves!
                let fa = make_sub(c0a, r0a, c1a, r1a);
                let fb = make_sub(c0b, r0b, c1b, r1b);
                let ok_a = !fa.raw.keys().any(|k| !input.raw.contains_key(k));
                let ok_b = !fb.raw.keys().any(|k| !input.raw.contains_key(k));
                if ok_a && ok_b {
                    return Some((fa, fb));
                }
            }
        }
    }
    None
}

pub fn pack_factory(
    input: &FactoryInput,
    net: &PolicyValueNet,
    cfg: &PackConfig,
) -> Option<Layout> {
    pack_factory_candidates(input, &mut ScoreCache::new(net), cfg, 0).into_iter().next()
}

fn pack_factory_candidates(
    input: &FactoryInput,
    net: &mut ScoreCache<'_>,
    cfg: &PackConfig,
    depth: usize,
) -> Vec<Layout> {
    let wet = split_wet_stages(input);
    let has_wet = wet.wet_extr.is_some() && wet.wet_cons.is_some();

    let mut dry_candidates: Vec<Layout> = Vec::new();
    let mut best_dry_area = i32::MAX;

    let single_layouts = pack_dry_single_cluster(&wet.dry_input, net, cfg, best_dry_area);
    for l in single_layouts {
        if l.area() < best_dry_area {
            best_dry_area = l.area();
        }
        dry_candidates.push(l);
    }

    if !has_wet {
        let total_m: usize = wet.dry_input.stages.iter().map(|s| s.count).sum();
        if total_m >= 4 {
            for &k in &[2usize, 3, 4, 5, 6] {
                if let Some(unit_input) = divide_factory(&wet.dry_input, k) {
                    let mut u_cfg = cfg.clone();
                    u_cfg.rollouts = (cfg.rollouts * 3 / 4).max(16);
                    u_cfg.sa_steps = (cfg.sa_steps * 3 / 4).max(1000);
                    let mut unit_layouts =
                        pack_dry_single_cluster(&unit_input, net, &u_cfg, i32::MAX);
                    if depth == 0 && unit_input.stages.len() == 2 {
                        if let Some(sp) = try_stage_split(&unit_input, net, &u_cfg, depth + 1) {
                            unit_layouts.push(sp);
                            unit_layouts.sort_by(|a, b| if a.better_than(b) { std::cmp::Ordering::Less } else { std::cmp::Ordering::Greater });
                        }
                    }
                    for unit in unit_layouts.into_iter().take(2) {
                        let mut grid_cols: Vec<usize> = Vec::new();
                        for c in 1..=k {
                            if k % c == 0 {
                                grid_cols.push(c);
                            }
                        }
                        let mut best_tiled: Option<Layout> = None;
                        for rot90 in 0..4 {
                            for &flip_x in &[false, true] {
                                let u_t = unit.transform(rot90, flip_x);
                                // Try identical tiling + mirrored outward-facing tiling (for k=2 and k=4)!
                                let mut patterns: Vec<(Vec<Layout>, usize)> = Vec::new();
                                let identical: Vec<Layout> = (0..k).map(|_| u_t.clone()).collect();
                                for &cols in &grid_cols {
                                    patterns.push((identical.clone(), cols));
                                }
                                if k == 2 {
                                    let u_fx = u_t.transform(0, true);
                                    let u_fy = u_t.transform(2, true);
                                    patterns.push((vec![u_t.clone(), u_fx], 2)); // side-by-side mirror
                                    patterns.push((vec![u_t.clone(), u_fy], 1)); // stacked mirror
                                } else if k == 4 {
                                    let u_fx = u_t.transform(0, true);
                                    let u_fy = u_t.transform(2, true);
                                    let u_fxy = u_t.transform(2, false);
                                    // 2x2 outward-facing mirrored quad (ports on 2 adjacent sides all face out!)
                                    patterns.push((vec![u_t.clone(), u_fx, u_fy, u_fxy], 2));
                                }
                                for (copies, cols) in patterns {
                                    for &pad in &[0i32, 1, 2] {
                                        if let Some(merged) = merge_layouts_grid(&copies, cols, pad) {
                                            if best_tiled
                                                .as_ref()
                                                .map_or(true, |b| merged.better_than(b))
                                            {
                                                best_tiled = Some(merged);
                                            }
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                        if let Some(bt) = best_tiled {
                            if bt.area() < best_dry_area {
                                best_dry_area = bt.area();
                            }
                            dry_candidates.push(bt);
                        }
                    }
                }
            }

            if let Some((half_a, half_b)) = split_factory_two_way(&wet.dry_input) {
                let mut u_cfg = cfg.clone();
                u_cfg.rollouts = (cfg.rollouts * 3 / 4).max(16);
                u_cfg.sa_steps = (cfg.sa_steps * 3 / 4).max(1000);
                let la = if depth == 0 {
                    pack_factory_candidates(&half_a, net, &u_cfg, depth + 1).into_iter().next()
                } else {
                    pack_dry_single_cluster(&half_a, net, &u_cfg, i32::MAX).into_iter().next()
                };
                let lb = if depth == 0 {
                    pack_factory_candidates(&half_b, net, &u_cfg, depth + 1).into_iter().next()
                } else {
                    pack_dry_single_cluster(&half_b, net, &u_cfg, i32::MAX).into_iter().next()
                };
                if let (Some(ua), Some(ub)) = (la, lb) {
                    let mut best_pair: Option<Layout> = None;
                    for ra in 0..4 {
                        for &fa in &[false, true] {
                            let a_t = ua.transform(ra, fa);
                            for rb in 0..4 {
                                let b_t = ub.transform(rb, false);
                                for &cols in &[1usize, 2] {
                                    for &pad in &[0i32, 1, 2] {
                                        if let Some(merged) =
                                            merge_layouts_grid(&[a_t.clone(), b_t.clone()], cols, pad)
                                        {
                                            if best_pair
                                                .as_ref()
                                                .map_or(true, |b| merged.better_than(b))
                                            {
                                                best_pair = Some(merged);
                                            }
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if let Some(bp) = best_pair {
                        dry_candidates.push(bp);
                    }
                }
            }
        }
    }

    // Strategy D: Stage-split producer-hub -> consumer-hub docking (for 2-stage chains)
    if wet.dry_input.stages.len() == 2 {
        let total_m: usize = wet.dry_input.stages.iter().map(|s| s.count).sum();
        if depth < 2 && total_m >= 3 {
            if let Some(split_lay) = try_stage_split(&wet.dry_input, net, cfg, depth + 1) {
                dry_candidates.push(split_lay);
            }
        }
    }

    if dry_candidates.is_empty() {
        return Vec::new();
    }

    let cmp_lay = |a: &Layout, b: &Layout| {
        if a.better_than(b) {
            std::cmp::Ordering::Less
        } else if b.better_than(a) {
            std::cmp::Ordering::Greater
        } else {
            std::cmp::Ordering::Equal
        }
    };

    if !has_wet {
        dry_candidates.sort_by(cmp_lay);
        let mut out: Vec<Layout> = Vec::new();
        let mut seen_dims: HashSet<(i32, i32, usize)> = HashSet::new();
        for l in dry_candidates {
            let n_out: usize = l.ports.products.values().map(|p| p.outlets.len()).sum();
            let sig = (l.width.min(l.height), l.width.max(l.height), n_out);
            if seen_dims.insert(sig) {
                out.push(l);
                if out.len() >= 3 {
                    break;
                }
            }
        }
        return out;
    }

    let extr = wet.wet_extr.as_ref().unwrap();
    let cons = wet.wet_cons.as_ref().unwrap();
    let mut best_full: Option<Layout> = None;
    for dry in &dry_candidates {
        if let Some(full) = dock_wet_panel(dry, extr, cons, &wet.wet_out_res, wet.wet_out_rate) {
            if best_full.as_ref().map_or(true, |b| full.better_than(b)) {
                best_full = Some(full);
            }
        }
    }
    best_full.into_iter().collect()
}


/// Try splitting a 2-stage chain (Stage A -> intermediate item X -> Stage B) into two
/// independently packed factories and docking them together via `dock_stage_pair`.
fn try_stage_split(
    dry_input: &FactoryInput,
    net: &mut ScoreCache<'_>,
    cfg: &PackConfig,
    depth: usize,
) -> Option<Layout> {
    if dry_input.stages.len() != 2 {
        return None;
    }
    // Identify producer stage (outputs intermediate X consumed by the other stage, not a final product)
    let (pi, ci, interm_res) = {
        let s0 = &dry_input.stages[0];
        let s1 = &dry_input.stages[1];
        if let Some((r, _)) = s0.item_outputs.iter().next() {
            if s1.inputs.contains_key(r) && !dry_input.products.contains_key(r) {
                (0usize, 1usize, r.clone())
            } else if let Some((r1, _)) = s1.item_outputs.iter().next() {
                if s0.inputs.contains_key(r1) && !dry_input.products.contains_key(r1) {
                    (1usize, 0usize, r1.clone())
                } else {
                    return None;
                }
            } else {
                return None;
            }
        } else {
            return None;
        }
    };

    let ps = &dry_input.stages[pi];
    let cs = &dry_input.stages[ci];
    let interm_rate = cs.inputs.get(&interm_res).copied().unwrap_or(0.0) * cs.run;
    if interm_rate <= 1e-6 || interm_rate > BUS_MAX_PHASE + 1e-6 {
        return None;
    }

    // Build FactoryA (producer stage only)
    let mut raw_a = BTreeMap::new();
    for (k, &v) in &ps.inputs {
        raw_a.insert(k.clone(), v * ps.run);
    }
    let mut prods_a = BTreeMap::new();
    prods_a.insert(
        interm_res.clone(),
        ProductSpec {
            rate: interm_rate,
            at_least: true,
        },
    );
    let fac_a = FactoryInput {
        stages: vec![ps.clone()],
        raw: raw_a,
        products: prods_a,
        no_excess: dry_input.no_excess,
    };

    // Build FactoryB (consumer stage only, with interm_res as raw input)
    let mut raw_b = BTreeMap::new();
    for (k, &v) in &cs.inputs {
        raw_b.insert(k.clone(), v * cs.run);
    }
    let fac_b = FactoryInput {
        stages: vec![cs.clone()],
        raw: raw_b,
        products: dry_input.products.clone(),
        no_excess: dry_input.no_excess,
    };

    let mut sub_cfg = cfg.clone();
    sub_cfg.rollouts = (cfg.rollouts * 3 / 4).max(16);
    sub_cfg.sa_steps = (cfg.sa_steps * 3 / 4).max(1000);

    // Pack each half into top-3 diverse candidates so docking can match 1-outlet or 2-outlet layouts!
    let cands_a = pack_factory_candidates(&fac_a, net, &sub_cfg, depth);
    let cands_b = pack_factory_candidates(&fac_b, net, &sub_cfg, depth);
    let mut best: Option<Layout> = None;
    for la in &cands_a {
        for lb in &cands_b {
            if let Some(docked) = dock_stage_pair(la, lb, &interm_res, interm_rate) {
                if best.as_ref().map_or(true, |b| docked.better_than(b)) {
                    best = Some(docked);
                }
            }
        }
    }
    best
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn candidate_bitmap_matches_sparse_membership() {
        let mut grid = CandidateSeen::new((2, -3));
        let mut sparse = HashSet::new();
        let points = [(-30, -35), (33, 28), (-31, -35), (34, 28), (9999, 0), (0, i32::MIN)];
        for p in points.into_iter().chain(points.into_iter().rev()) {
            assert_eq!(grid.insert(p), sparse.insert(p));
        }
    }
}
