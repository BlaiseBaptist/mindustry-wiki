//! `hubAnnealPack(fed, {...})`: neural-guided simulated-annealing hub packer for Serpulo crafter
//! factories (gen/blueprint.js ~5304–7130). Randomness: `js::Mulberry32` (bit-exact); the
//! network weights are `consts::NN_FLOORPLAN`; use `js::tanh`/`js::exp`/`js::pow`.
//!
//! Identity: the JS compares placed nodes (`p === h`, `Map`s keyed by node) and tiles (`Set`s of
//! tiles, `occupied.get(k) === t`) by reference. Here a placed node is an index into its
//! `placed` list and a tile an index into the working tile list; the routed tile for `placed[i]`
//! is tile `i` (routeHubCandidate puts every placed node first, in order).

use std::collections::{HashMap, HashSet};

use indexmap::{IndexMap, IndexSet};
use serde_json::Value;

use crate::consts::{BUS_MAX, BUS_MAX_PHASE, DIRS, MAX_LINKS, NN_FLOORPLAN, PHASE, SCHEM_MAX, SERPULO_BRIDGE, SIDES};
use crate::fixtures::{arg, arg_or_default, encode, undefined};
use crate::hub_ports::{consolidate_hub_ports, dir, footprint, side_index};
use crate::js::{self, Truthy};
use crate::registry::Outcome;
use crate::shared::{append, belt_for, tag_rate};
use crate::types::{
    Config, Fed, FedProduct, HubOpts, Lay, Overdrive, OverdrivePorts, Port, Ports, ProductPort, Pt, Rates, Stage, Tile,
};

fn key(x: i32, y: i32) -> String {
    js::key(x, y)
}

fn lo(s: i32) -> i32 {
    js::lo(s)
}

fn hyp(x: f64, y: f64) -> f64 {
    js::hypot2(x, y)
}

fn hypi(x: i32, y: i32) -> f64 {
    js::hypot2(x as f64, y as f64)
}

// ---------------------------------------------------------------------------------------------
// Placed nodes
// ---------------------------------------------------------------------------------------------

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
enum Kind {
    Hub,
    Od,
    /// A machine (the JS leaves `kind` undefined).
    Machine,
    /// A bare `{ x0, y0, s }` probe (also kind undefined); it has no metadata.
    Rect,
}

/// What a placed node carries besides its position (`{ ...m, x0, y0 }` copies share it).
#[derive(Clone, Debug)]
struct Meta {
    block: String,
    /// Interned `stageKey`.
    stage: u32,
    in_rate: f64,
    item_out: Option<String>,
    out_rate: f64,
    is_interm: bool,
    is_final: bool,
    /// `undefined` on hubs and overdrives.
    power: Option<bool>,
}

#[derive(Clone, Copy, Debug)]
struct Node {
    kind: Kind,
    x0: i32,
    y0: i32,
    s: i32,
    meta: usize,
}

impl Node {
    fn rect(x0: i32, y0: i32, s: i32) -> Node {
        Node {
            kind: Kind::Rect,
            x0,
            y0,
            s,
            meta: usize::MAX,
        }
    }
    fn at(self, x0: i32, y0: i32) -> Node {
        Node { x0, y0, ..self }
    }
    fn is_machine(self) -> bool {
        matches!(self.kind, Kind::Machine | Kind::Rect)
    }
}

/// Machine metadata of one cluster plus its hub/overdrive metadata.
struct Metas {
    list: Vec<Meta>,
}

impl Metas {
    fn get(&self, n: &Node) -> &Meta {
        &self.list[n.meta]
    }
    fn stage(&self, n: &Node) -> Option<u32> {
        (n.meta != usize::MAX).then(|| self.list[n.meta].stage)
    }
    fn is_interm(&self, n: &Node) -> bool {
        n.meta != usize::MAX && self.list[n.meta].is_interm
    }
    fn is_final(&self, n: &Node) -> bool {
        n.meta != usize::MAX && self.list[n.meta].is_final
    }
}

fn edge_overlap(a: &Node, b: &Node) -> Option<(i32, i32)> {
    let ox = (a.x0 + a.s).min(b.x0 + b.s) - a.x0.max(b.x0);
    let oy = (a.y0 + a.s).min(b.y0 + b.s) - a.y0.max(b.y0);
    if ox > 0 {
        let gap = (a.y0 - (b.y0 + b.s)).max(b.y0 - (a.y0 + a.s));
        if gap >= 0 {
            return Some((gap, ox));
        }
    }
    if oy > 0 {
        let gap = (a.x0 - (b.x0 + b.s)).max(b.x0 - (a.x0 + a.s));
        if gap >= 0 {
            return Some((gap, oy));
        }
    }
    None
}

fn gap_of(a: &Node, b: &Node) -> Option<i32> {
    edge_overlap(a, b).map(|e| e.0)
}

fn overlaps_one(p: &Node, x0: i32, y0: i32, s: i32) -> bool {
    let pad = if p.kind == Kind::Od && s > 1 { 1 } else { 0 };
    x0 < p.x0 + p.s + pad && x0 + s > p.x0 - pad && y0 < p.y0 + p.s + pad && y0 + s > p.y0 - pad
}

/// `overlaps(placed, x0, y0, s, ignore)`.
fn overlaps(placed: &[Node], x0: i32, y0: i32, s: i32, ignore: Option<usize>) -> bool {
    placed
        .iter()
        .enumerate()
        .any(|(i, p)| Some(i) != ignore && overlaps_one(p, x0, y0, s))
}

/// `overlaps([...placed, extra], x0, y0, s)`.
fn overlaps_with(placed: &[Node], extra: &Node, x0: i32, y0: i32, s: i32) -> bool {
    overlaps(placed, x0, y0, s, None) || overlaps_one(extra, x0, y0, s)
}

#[derive(Clone, Copy, Debug)]
struct BBox {
    x0: i32,
    y0: i32,
    x1: i32,
    y1: i32,
    area: i32,
}

fn bbox_of<'a, I: IntoIterator<Item = &'a Node>>(placed: I) -> BBox {
    let (mut x0, mut y0, mut x1, mut y1) = (i32::MAX, i32::MAX, i32::MIN, i32::MIN);
    for p in placed {
        x0 = x0.min(p.x0);
        y0 = y0.min(p.y0);
        x1 = x1.max(p.x0 + p.s);
        y1 = y1.max(p.y0 + p.s);
    }
    BBox {
        x0,
        y0,
        x1,
        y1,
        area: (x1 - x0) * (y1 - y0),
    }
}

/// `maxFlow(N, src, snk, edges)`: Edmonds–Karp.
fn max_flow(n: usize, src: usize, snk: usize, edges: &[(usize, usize, f64)]) -> f64 {
    struct E {
        to: usize,
        rev: usize,
        cap: f64,
    }
    let mut adj: Vec<Vec<E>> = (0..n).map(|_| vec![]).collect();
    for &(u, v, cap) in edges {
        let rev = adj[v].len();
        adj[u].push(E { to: v, rev, cap });
        let rev = adj[u].len() - 1;
        adj[v].push(E { to: u, rev, cap: 0.0 });
    }
    let mut flow = 0.0;
    loop {
        // prev[v] = (u, edge index in adj[u])
        let mut prev: Vec<Option<(usize, usize)>> = vec![None; n];
        let mut q = vec![src];
        prev[src] = Some((usize::MAX, usize::MAX));
        let mut i = 0;
        while i < q.len() && prev[snk].is_none() {
            let u = q[i];
            for (ei, e) in adj[u].iter().enumerate() {
                if prev[e.to].is_none() && e.cap > 1e-7 {
                    prev[e.to] = Some((u, ei));
                    q.push(e.to);
                }
            }
            i += 1;
        }
        if prev[snk].is_none() {
            break;
        }
        let mut add = f64::INFINITY;
        let mut v = snk;
        while v != src {
            let (u, ei) = prev[v].unwrap();
            add = js::min2(add, adj[u][ei].cap);
            v = u;
        }
        let mut v = snk;
        while v != src {
            let (u, ei) = prev[v].unwrap();
            adj[u][ei].cap -= add;
            let rev = adj[u][ei].rev;
            adj[v][rev].cap += add;
            v = u;
        }
        flow += add;
    }
    flow
}

fn eval_nn(feats: &[f64; 12]) -> f64 {
    let nn = &NN_FLOORPLAN;
    let mut out = nn.b2;
    for h in 0..16 {
        let mut z = nn.b1[h];
        let off = h * 12;
        for i in 0..12 {
            z += nn.w1[off + i] * feats[i];
        }
        out += nn.w2[h] * js::tanh(z);
    }
    out
}

fn extract_features(
    metas: &Metas,
    placed: &[Node],
    cand: &Node,
    node: &Node,
    cur_box: &BBox,
    total_area: i32,
) -> [f64; 12] {
    let nm = metas.get(node);
    let nx0 = cur_box.x0.min(cand.x0);
    let ny0 = cur_box.y0.min(cand.y0);
    let nx1 = cur_box.x1.max(cand.x0 + cand.s);
    let ny1 = cur_box.y1.max(cand.y0 + cand.s);
    let (nw, nh) = (nx1 - nx0, ny1 - ny0);
    let new_area = nw * nh;
    let d_area = (new_area - cur_box.area) as f64 / 1.max(total_area) as f64;
    let aspect = (nw - nh).abs() as f64 / 1.max(nw).max(nh) as f64;
    let fill_ratio =
        (js::sum(placed.iter().map(|p| (p.s * p.s) as f64)) + (node.s * node.s) as f64) / 1.max(new_area) as f64;
    let (mut hub_gap1, mut hub_gap0, mut same_gap1, mut same_gap0, mut other_gap1, mut other_gap0) = (0, 0, 0, 0, 0, 0);
    let mut dist_to_hub = 100.0;
    let cx = cand.x0 as f64 + cand.s as f64 / 2.0;
    let cy = cand.y0 as f64 + cand.s as f64 / 2.0;
    for p in placed {
        let d = (cx - (p.x0 as f64 + p.s as f64 / 2.0)).abs() + (cy - (p.y0 as f64 + p.s as f64 / 2.0)).abs();
        if p.kind == Kind::Hub {
            dist_to_hub = js::min2(dist_to_hub, d);
        }
        let Some((gap, len)) = edge_overlap(cand, p) else {
            continue;
        };
        let same = metas.stage(p) == Some(nm.stage);
        if gap == 1 {
            if p.kind == Kind::Hub {
                hub_gap1 += len;
            } else if same {
                same_gap1 += len;
            } else {
                other_gap1 += len;
            }
        } else if gap == 0 {
            if p.kind == Kind::Hub {
                hub_gap0 += len;
            } else if same {
                same_gap0 += len;
            } else {
                other_gap0 += len;
            }
        }
    }
    let need_slots = (nm.in_rate / 11.0).ceil();
    let s = node.s as f64;
    let f = |x: i32| x as f64;
    [
        js::min2(2.0, d_area),
        aspect,
        fill_ratio,
        js::min2(2.0, f(hub_gap1) / js::max2(1.0, need_slots)),
        js::min2(1.0, f(hub_gap0) / js::max2(1.0, s)),
        js::min2(2.0, f(same_gap1) / js::max2(1.0, need_slots)),
        js::min2(1.0, f(same_gap0) / s),
        js::min2(1.0, f(other_gap1) / s),
        js::min2(1.0, f(other_gap0) / s),
        js::min2(1.0, (if dist_to_hub == 100.0 { 15.0 } else { dist_to_hub }) / 15.0),
        (if nm.is_interm { 1.0 } else { 0.0 }) * (if hub_gap0 > 0 { 1.0 } else { -0.5 }),
        (if nm.is_final { 1.0 } else { 0.0 }) * (if other_gap0 == 0 { 0.5 } else { -0.2 }),
    ]
}

/// `perim1(p)`: the ring of cells around a node, each with the direction pointing back at it.
fn perim1(p: &Node) -> Vec<[i32; 3]> {
    let mut res = Vec::with_capacity((p.s * 4) as usize);
    for dx in 0..p.s {
        res.push([p.x0 + dx, p.y0 - 1, 1]);
        res.push([p.x0 + dx, p.y0 + p.s, 3]);
    }
    for dy in 0..p.s {
        res.push([p.x0 - 1, p.y0 + dy, 0]);
        res.push([p.x0 + p.s, p.y0 + dy, 2]);
    }
    res
}

// ---------------------------------------------------------------------------------------------
// The packer's shared context
// ---------------------------------------------------------------------------------------------

struct Ctx<'a> {
    overdrive: Option<&'a Overdrive>,
    od_internal: IndexSet<String>,
    od_fuels: Vec<(String, f64)>,
    vault_export_prods: IndexSet<String>,
    stages: Vec<&'a Stage>,
    final_stages: HashSet<usize>,
    interm_stages: HashSet<usize>,
}

/// One machine of a cluster (`buildMachinesFrom` / `splitMachines`), before placement.
#[derive(Clone, Debug)]
struct MachineSpec {
    stage_key: String,
    block: String,
    s: i32,
    in_rate: f64,
    item_out: Option<String>,
    out_rate: f64,
    is_interm: bool,
    is_final: bool,
    power: bool,
}

// ---------------------------------------------------------------------------------------------
// routeHubCandidate
// ---------------------------------------------------------------------------------------------

/// `cellAdj` entries: a free cell next to placed nodes, and which (an insertion-ordered set).
struct CellAdj {
    x: i32,
    y: i32,
    ps: Vec<usize>,
}

#[derive(Clone)]
struct HubPerimCell {
    k: String,
    adj_count: usize,
}

#[derive(Clone)]
struct OpenHubTarget {
    cx: i32,
    cy: i32,
    in_dir: i32,
    direct_outer: bool,
    used: bool,
}

/// A goal test hit: `{ existing }`, `{ dir }` or `{}` (all truthy).
#[derive(Clone, Copy, Default)]
struct Hit {
    existing: Option<usize>,
}

struct BfsRes {
    end: usize,
    dir: i32,
    created: Vec<usize>,
}

/// `connectBridge`'s per-call settings.
struct Bridge {
    bridge_block: &'static str,
    range: i32,
    allow_hub_touch: bool,
    target_item: Option<String>,
    item_tag: String,
    rate: f64,
    from_set: Vec<usize>,
}

struct Route<'a> {
    cx: &'a Ctx<'a>,
    metas: &'a Metas,
    placed: &'a [Node],
    tiles: Vec<Tile>,
    occupied: HashMap<String, usize>,
    reserved: HashSet<String>,
    /// Consumer tile indices (`{x, y, sz, t}`; positions are read before any shift).
    consumers: Vec<usize>,
    od_count: usize,
    used_unloader: HashSet<String>,
    reserved_inlet_hub_cells: HashSet<String>,
    od_seam_keys: HashSet<String>,
    min_b: [i32; 4],
}

impl<'a> Route<'a> {
    fn is_hub_tile(&self, ti: usize) -> bool {
        ti < self.placed.len() && self.placed[ti].kind == Kind::Hub
    }
    fn is_od_tile(&self, ti: usize) -> bool {
        ti < self.placed.len() && self.placed[ti].kind == Kind::Od
    }
    /// `placedOfTile.get(t)`.
    fn placed_of(&self, ti: Option<usize>) -> Option<usize> {
        ti.filter(|&t| t < self.placed.len())
    }
    fn occ(&self, x: i32, y: i32) -> Option<usize> {
        self.occupied.get(&key(x, y)).copied()
    }
    fn has_occ(&self, x: i32, y: i32) -> bool {
        self.occupied.contains_key(&key(x, y))
    }

    /// `put(block, x0, y0, rot = 0, config = null, size = 1, rateHint = null)`.
    fn put(
        &mut self,
        block: &str,
        x0: i32,
        y0: i32,
        rot: i32,
        config: Option<Config>,
        size: i32,
        rate_hint: Option<f64>,
    ) -> Option<usize> {
        let mut t = Tile::new(block, x0 + lo(size), y0 + lo(size), rot, size);
        t.config = config;
        for dx in 0..size {
            for dy in 0..size {
                if self.has_occ(x0 + dx, y0 + dy) {
                    return None;
                }
            }
        }
        let ti = self.tiles.len();
        for dx in 0..size {
            for dy in 0..size {
                self.occupied.insert(key(x0 + dx, y0 + dy), ti);
            }
        }
        tag_rate(&mut t, rate_hint);
        self.tiles.push(t);
        let owner = self.placed.iter().find(|p| self.metas.get(p).block == block);
        if block == PHASE || owner.is_some_and(|o| o.kind != Kind::Hub && self.metas.get(o).power != Some(false)) {
            self.consumers.push(ti);
        }
        Some(ti)
    }

    fn is_free(&self, x: i32, y: i32) -> bool {
        let k = key(x, y);
        !self.occupied.contains_key(&k) && !self.reserved.contains(&k)
    }

    fn is_unloader_adj(&self, x: i32, y: i32) -> bool {
        DIRS.iter()
            .any(|&[dx, dy]| self.used_unloader.contains(&key(x + dx, y + dy)))
    }

    fn touches_od(&self, x: i32, y: i32) -> bool {
        self.od_count > 0
            && DIRS
                .iter()
                .any(|&[dx, dy]| self.occ(x + dx, y + dy).is_some_and(|b| self.is_od_tile(b)))
    }

    /// `cleanCell(x, y, allowHubTouch = false, targetItem = null, itemTag = null)`.
    fn clean_cell(
        &self,
        x: i32,
        y: i32,
        allow_hub_touch: bool,
        target_item: Option<&str>,
        item_tag: Option<&str>,
    ) -> bool {
        let k = key(x, y);
        if self.reserved.contains(&k) || self.occupied.contains_key(&k) || self.is_unloader_adj(x, y) {
            return false;
        }
        if self.touches_od(x, y) {
            return false;
        }
        for [dx, dy] in DIRS {
            let Some(b) = self.occ(x + dx, y + dy) else { continue };
            let bt = &self.tiles[b];
            if let (Some(tag), Some(btag)) = (item_tag, bt.item_tag.as_deref()) {
                if !tag.is_empty() && !btag.is_empty() && btag != tag {
                    return false;
                }
            }
            if !allow_hub_touch && self.is_hub_tile(b) {
                return false;
            }
            if let (Some(ti), Some(pm)) = (target_item, self.placed_of(Some(b))) {
                let p = &self.placed[pm];
                if !ti.is_empty() && p.kind != Kind::Hub && self.metas.get(p).item_out.as_deref() != Some(ti) {
                    return false;
                }
            }
        }
        true
    }

    fn allow_cell(&self, br: &Bridge, x: i32, y: i32) -> bool {
        self.clean_cell(x, y, br.allow_hub_touch, br.target_item.as_deref(), Some(&br.item_tag))
            && !self.reserved_inlet_hub_cells.contains(&key(x, y))
    }

    fn side_blocked_by_source(&self, br: &Bridge, tx: i32, ty: i32, r: i32) -> bool {
        let [dx, dy] = dir(r);
        self.placed_of(self.occ(tx + dx, ty + dy))
            .is_some_and(|pm| br.from_set.contains(&pm))
    }

    fn put_bridge(&mut self, br: &Bridge, x: i32, y: i32, rot: i32) -> Option<usize> {
        let t = self.put(br.bridge_block, x, y, rot, None, 1, Some(br.rate))?;
        self.tiles[t].item_tag = Some(br.item_tag.clone());
        Some(t)
    }

    fn set_point(&mut self, from: usize, to: usize) {
        let (fx, fy, tx, ty) = (
            self.tiles[from].x,
            self.tiles[from].y,
            self.tiles[to].x,
            self.tiles[to].y,
        );
        self.tiles[from].config = Some(point_config([tx - fx, ty - fy]));
    }

    /// `bfsToGoal(startNode, goalTest, maxHops = 6)`.
    fn bfs_to_goal(
        &mut self,
        br: &Bridge,
        start: usize,
        goal_test: &dyn Fn(&Route, i32, i32, i32) -> Option<Hit>,
    ) -> Option<BfsRes> {
        let max_hops = 6;
        struct Q {
            x: i32,
            y: i32,
            prev: Option<usize>,
            hops: i32,
        }
        let (sx, sy) = (self.tiles[start].x, self.tiles[start].y);
        let mut q = vec![Q {
            x: sx,
            y: sy,
            prev: None,
            hops: 0,
        }];
        let mut seen: HashSet<String> = HashSet::new();
        seen.insert(key(sx, sy));
        let mut i = 0;
        while i < q.len() {
            let (cx, cy, chops) = (q[i].x, q[i].y, q[i].hops);
            if chops >= max_hops {
                i += 1;
                continue;
            }
            for r in 0..4 {
                // ItemBridge.checkAccept rejects items entering from the bridge's outgoing link face.
                if chops == 0 && self.side_blocked_by_source(br, cx, cy, r) {
                    continue;
                }
                let [dx, dy] = dir(r);
                let mut d = br.range;
                while d >= 1 {
                    let (nx, ny) = (cx + dx * d, cy + dy * d);
                    d -= 1;
                    if nx < self.min_b[0] || nx > self.min_b[2] || ny < self.min_b[1] || ny > self.min_b[3] {
                        continue;
                    }
                    if let Some(g_hit) = goal_test(self, nx, ny, r) {
                        // path: q chain from start to cur, then the hit {x, y, gHit, r}.
                        let mut chain = vec![];
                        let mut p = Some(i);
                        while let Some(pi) = p {
                            chain.push((q[pi].x, q[pi].y));
                            p = q[pi].prev;
                        }
                        chain.reverse();
                        let mut prev_t = start;
                        let mut created = vec![];
                        // Intermediate steps (no gHit, rot `step.r ?? 0`).
                        for &(x, y) in chain.iter().skip(1) {
                            let nt = self.put_bridge(br, x, y, 0)?;
                            self.set_point(prev_t, nt);
                            prev_t = nt;
                            created.push(nt);
                        }
                        let nt = match g_hit.existing {
                            Some(e) => e,
                            None => self.put_bridge(br, nx, ny, r)?,
                        };
                        self.set_point(prev_t, nt);
                        prev_t = nt;
                        created.push(nt);
                        return Some(BfsRes {
                            end: prev_t,
                            dir: r,
                            created,
                        });
                    }
                    if !self.allow_cell(br, nx, ny) || seen.contains(&key(nx, ny)) {
                        continue;
                    }
                    seen.insert(key(nx, ny));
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

    /// `connectBridge(fromList, toGoals, rate)`. `to_hubs = None` is `'OUT'`. Returns
    /// `(end tile, side)` for OUT, `(nodes[0], "")` otherwise.
    fn connect_bridge(&mut self, from_list: &[usize], to_hubs: Option<&[usize]>, rate: f64) -> Option<(usize, String)> {
        let need_phase = rate > BUS_MAX + 1e-9;
        let target_item = from_list
            .first()
            .and_then(|&m| self.metas.get(&self.placed[m]).item_out.clone());
        let allow_hub_touch = to_hubs.is_some();
        let br = Bridge {
            bridge_block: if need_phase { PHASE } else { SERPULO_BRIDGE },
            range: if need_phase { 12 } else { 4 },
            allow_hub_touch,
            item_tag: format!(
                "{}{}",
                if allow_hub_touch { "in:" } else { "out:" },
                target_item.as_deref().unwrap_or("?")
            ),
            target_item,
            rate,
            from_set: from_list.to_vec(),
        };

        // grouped: cell key -> (x, y, machines)
        let mut grouped: IndexMap<String, (i32, i32, Vec<usize>)> = IndexMap::new();
        for &m in from_list {
            for [cx, cy, _] in perim1(&self.placed[m]) {
                if !self.allow_cell(&br, cx, cy) {
                    continue;
                }
                let e = grouped.entry(key(cx, cy)).or_insert((cx, cy, vec![]));
                if !e.2.contains(&m) {
                    e.2.push(m);
                }
            }
        }
        let mut sorted: Vec<(i32, i32, Vec<usize>)> = grouped.into_values().collect();
        js::sort_by(&mut sorted, |a, b| b.2.len() as f64 - a.2.len() as f64);
        let mut covered: HashSet<usize> = HashSet::new();
        let mut chosen: Vec<usize> = vec![];
        while covered.len() < from_list.len() {
            let (mut best, mut best_new) = (None, 0);
            for (gi, g) in sorted.iter().enumerate() {
                if self.has_occ(g.0, g.1) {
                    continue;
                }
                let cnt = g.2.iter().filter(|m| !covered.contains(m)).count();
                if cnt > best_new {
                    best_new = cnt;
                    best = Some(gi);
                }
            }
            let best = best?;
            for &m in &sorted[best].2 {
                covered.insert(m);
            }
            chosen.push(best);
        }
        let mut nodes = vec![];
        for &gi in &chosen {
            let (x, y) = (sorted[gi].0, sorted[gi].1);
            let t = self.put_bridge(&br, x, y, 0)?;
            nodes.push(t);
        }

        match to_hubs {
            None => {
                let (bx0, bx1, by0, by1) = tile_bounds(&self.tiles);
                let no_machine_touch = |r: &Route, x: i32, y: i32| {
                    !DIRS.iter().any(|&[dx, dy]| {
                        r.placed_of(r.occ(x + dx, y + dy))
                            .is_some_and(|pm| r.placed[pm].kind != Kind::Hub)
                    })
                };
                let edge_d = |t: &Tile| (t.x - bx0).min(bx1 - t.x).min(t.y - by0).min(by1 - t.y);
                js::sort_by(&mut nodes, |&a, &b| {
                    (edge_d(&self.tiles[a]) - edge_d(&self.tiles[b])) as f64
                });
                let root = nodes[0];
                let (rx, ry) = (self.tiles[root].x, self.tiles[root].y);
                let mut out_end = None;
                let mut created_out: Vec<usize> = vec![];
                for r in 0..4 {
                    if self.side_blocked_by_source(&br, rx, ry, r) {
                        continue;
                    }
                    let [dx, dy] = dir(r);
                    let (ex, ey) = (rx + dx, ry + dy);
                    let (ax, ay) = (ex + dx, ey + dy);
                    if !self.allow_cell(&br, ex, ey)
                        || !no_machine_touch(self, ex, ey)
                        || !self.clean_cell(ax, ay, false, br.target_item.as_deref(), Some(&br.item_tag))
                    {
                        continue;
                    }
                    if ex <= bx0 || ex >= bx1 || ey <= by0 || ey >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1
                    {
                        out_end = self.put_bridge(&br, ex, ey, r);
                        if out_end.is_some() {
                            self.tiles[root].config = Some(point_config([ex - rx, ey - ry]));
                            self.reserved.insert(key(ax, ay));
                            created_out.push(out_end.unwrap());
                            break;
                        }
                    }
                }
                if out_end.is_none() {
                    let goal = |r: &Route, x: i32, y: i32, d: i32| -> Option<Hit> {
                        if !r.allow_cell(&br, x, y) || !no_machine_touch(r, x, y) {
                            return None;
                        }
                        let (ax, ay) = (x + dir(d)[0], y + dir(d)[1]);
                        if !r.clean_cell(ax, ay, false, br.target_item.as_deref(), Some(&br.item_tag)) {
                            return None;
                        }
                        (x <= bx0 || x >= bx1 || y <= by0 || y >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1)
                            .then(Hit::default)
                    };
                    let res = self.bfs_to_goal(&br, root, &goal)?;
                    self.tiles[res.end].rot = res.dir;
                    let (ex, ey) = (self.tiles[res.end].x, self.tiles[res.end].y);
                    self.reserved.insert(key(ex + dir(res.dir)[0], ey + dir(res.dir)[1]));
                    out_end = Some(res.end);
                    created_out = res.created;
                }
                let out_end = out_end.unwrap();
                let mut tree: HashSet<usize> = HashSet::new();
                tree.insert(root);
                tree.extend(created_out.iter().copied());
                tree.insert(out_end);
                for &n in nodes.iter().skip(1) {
                    if tree.contains(&n) {
                        continue;
                    }
                    let goal = |r: &Route, x: i32, y: i32, _d: i32| -> Option<Hit> {
                        let hit = r.occ(x, y)?;
                        tree.contains(&hit).then_some(Hit { existing: Some(hit) })
                    };
                    let r2 = self.bfs_to_goal(&br, n, &goal)?;
                    tree.insert(n);
                    tree.extend(r2.created);
                }
                let side = SIDES[self.tiles[out_end].rot as usize].to_string();
                Some((out_end, side))
            }
            Some(hubs) => {
                let allow_hub_dest = |r: &Route, x: i32, y: i32| {
                    let k = key(x, y);
                    !r.occupied.contains_key(&k)
                        && !r.reserved.contains(&k)
                        && !r.reserved_inlet_hub_cells.contains(&k)
                        && !r.od_seam_keys.contains(&k)
                        && !r.touches_od(x, y)
                };
                let mut hub_face_keys: HashSet<String> = HashSet::new();
                for &h in hubs {
                    for [cx, cy, _] in perim1(&self.placed[h]) {
                        if allow_hub_dest(self, cx, cy) {
                            hub_face_keys.insert(key(cx, cy));
                        }
                    }
                }
                let mut tree: HashSet<usize> = HashSet::new();
                for &n in &nodes {
                    if tree.contains(&n) {
                        continue;
                    }
                    let goal = |r: &Route, x: i32, y: i32, _d: i32| -> Option<Hit> {
                        if let Some(hit) = r.occ(x, y) {
                            if tree.contains(&hit) {
                                return Some(Hit { existing: Some(hit) });
                            }
                        }
                        (hub_face_keys.contains(&key(x, y)) && allow_hub_dest(r, x, y)).then(Hit::default)
                    };
                    let res = self.bfs_to_goal(&br, n, &goal)?;
                    tree.insert(n);
                    tree.insert(res.end);
                }
                Some((nodes[0], String::new()))
            }
        }
    }
}

fn point_config(p: Pt) -> Config {
    Config {
        point: Some(p),
        ..Default::default()
    }
}

fn links_config(links: Vec<Pt>) -> Config {
    Config {
        links: Some(links),
        ..Default::default()
    }
}

/// `(minX, maxX, minY, maxY)` of the tiles' footprints.
fn tile_bounds(tiles: &[Tile]) -> (i32, i32, i32, i32) {
    let bx0 = tiles.iter().map(|t| t.x - lo(t.size)).min().unwrap_or(i32::MAX);
    let bx1 = tiles
        .iter()
        .map(|t| t.x + t.size - 1 - lo(t.size))
        .max()
        .unwrap_or(i32::MIN);
    let by0 = tiles.iter().map(|t| t.y - lo(t.size)).min().unwrap_or(i32::MAX);
    let by1 = tiles
        .iter()
        .map(|t| t.y + t.size - 1 - lo(t.size))
        .max()
        .unwrap_or(i32::MIN);
    (bx0, bx1, by0, by1)
}

fn is_conv(t: Option<&Tile>) -> bool {
    t.is_some_and(|b| b.block == "titanium-conveyor" || b.block == "conveyor" || b.block == "armored-conveyor")
}

fn product_port(at: Pt, side: &str, rate: f64, at_least: bool) -> ProductPort {
    ProductPort {
        at,
        mark: at,
        side: side.to_string(),
        kind: "item".into(),
        rate,
        at_least: at_least.then_some(true),
        ..Default::default()
    }
}

/// `routeHubCandidate(placed, clusterRaw, clusterProds)`.
fn route_hub_candidate(
    cx: &Ctx,
    metas: &Metas,
    placed: &[Node],
    cluster_raw: &Rates,
    cluster_prods: &IndexMap<String, FedProduct>,
) -> Option<Lay> {
    let mut rt = Route {
        cx,
        metas,
        placed,
        tiles: vec![],
        occupied: HashMap::new(),
        reserved: HashSet::new(),
        consumers: vec![],
        od_count: placed.iter().filter(|p| p.kind == Kind::Od).count(),
        used_unloader: HashSet::new(),
        reserved_inlet_hub_cells: HashSet::new(),
        od_seam_keys: HashSet::new(),
        min_b: [0; 4],
    };
    for p in placed {
        let b = metas.get(p).block.clone();
        rt.put(&b, p.x0, p.y0, 0, None, p.s, None)?;
    }
    let hubs: Vec<usize> = (0..placed.len()).filter(|&i| placed[i].kind == Kind::Hub).collect();
    let ods: Vec<usize> = (0..placed.len()).filter(|&i| placed[i].kind == Kind::Od).collect();
    let machines: Vec<usize> = (0..placed.len()).filter(|&i| placed[i].is_machine()).collect();
    let mi_of = |p: usize| machines.iter().position(|&m| m == p);

    let mut direct_hub_touch: HashSet<usize> = HashSet::new();
    for &m in &machines {
        if metas.is_interm(&placed[m]) {
            for &h in &hubs {
                if edge_overlap(&placed[m], &placed[h]).is_some_and(|e| e.0 == 0 && e.1 >= 1) {
                    direct_hub_touch.insert(m);
                    break;
                }
            }
        }
    }
    for &m in &machines {
        if metas.is_final(&placed[m]) {
            for &h in &hubs {
                if gap_of(&placed[m], &placed[h]) == Some(0) {
                    return None;
                }
            }
        }
    }

    let mut cell_adj: IndexMap<String, CellAdj> = IndexMap::new();
    for (pi, p) in placed.iter().enumerate() {
        for [x, y, _] in perim1(p) {
            let k = key(x, y);
            if rt.occupied.contains_key(&k) {
                continue;
            }
            let c = cell_adj.entry(k).or_insert(CellAdj { x, y, ps: vec![] });
            if !c.ps.contains(&pi) {
                c.ps.push(pi);
            }
        }
    }
    let mut raw_sorted: Vec<(String, f64)> = cluster_raw.iter().map(|(k, v)| (k.clone(), *v)).collect();
    js::sort_by(&mut raw_sorted, |a, b| b.1 - a.1);
    let mut raw_perim: Vec<(String, f64)> = vec![];
    for (res, rate) in raw_sorted {
        let mut rem = rate;
        while rem > 1e-9 {
            let take = js::min2(BUS_MAX_PHASE, rem);
            raw_perim.push((res.clone(), take));
            rem -= take;
        }
    }
    for &o in &ods {
        for [x, y, _] in perim1(&placed[o]) {
            if rt.od_seam_keys.len() >= cx.od_internal.len() {
                break;
            }
            if !rt.has_occ(x, y)
                && DIRS
                    .iter()
                    .any(|&[dx, dy]| rt.occ(x + dx, y + dy).is_some_and(|b| rt.is_hub_tile(b)))
            {
                rt.od_seam_keys.insert(key(x, y));
            }
        }
    }
    let mut hub_perim_cells: Vec<HubPerimCell> = vec![];
    for &h in &hubs {
        for [x, y, _] in perim1(&placed[h]) {
            let k = key(x, y);
            if !rt.occupied.contains_key(&k) && !rt.od_seam_keys.contains(&k) {
                let adj_count = cell_adj.get(&k).map_or(1, |c| c.ps.len());
                hub_perim_cells.push(HubPerimCell { k, adj_count });
            }
        }
    }
    sort_by_key_stable(&mut hub_perim_cells, |c| c.adj_count as f64);
    if hub_perim_cells.len() < raw_perim.len() {
        return None;
    }
    for c in &hub_perim_cells {
        if rt.reserved_inlet_hub_cells.len() >= raw_perim.len() + cx.vault_export_prods.len() {
            break;
        }
        rt.reserved_inlet_hub_cells.insert(c.k.clone());
    }

    let has_hub = |c: &CellAdj| c.ps.iter().any(|&p| placed[p].kind == Kind::Hub);
    let cells: Vec<&CellAdj> = cell_adj.values().collect();
    let mut cand_seam: Vec<usize> = (0..cells.len())
        .filter(|&ci| {
            let c = cells[ci];
            if rt.reserved_inlet_hub_cells.contains(&key(c.x, c.y)) {
                return false;
            }
            let hh = has_hub(c);
            let has_od = c.ps.iter().any(|&p| placed[p].kind == Kind::Od);
            let ms: Vec<usize> = c.ps.iter().copied().filter(|&p| placed[p].is_machine()).collect();
            if has_od {
                return false;
            }
            if hh && !ms.is_empty() {
                return true;
            }
            if !hh
                && ms.len() >= 2
                && ms.iter().enumerate().any(|(i, &m)| {
                    ms.iter()
                        .enumerate()
                        .any(|(j, &n)| i != j && metas.stage(&placed[m]) == metas.stage(&placed[n]))
                })
            {
                return true;
            }
            false
        })
        .collect();
    js::sort_by(&mut cand_seam, |&a, &b| {
        let ah = if has_hub(cells[a]) { 0.0 } else { 1.0 };
        let bh = if has_hub(cells[b]) { 0.0 } else { 1.0 };
        let d = ah - bh;
        if d != 0.0 {
            d
        } else {
            cells[a].ps.len() as f64 - cells[b].ps.len() as f64
        }
    });

    let mut interm_by_res: IndexMap<String, Vec<usize>> = IndexMap::new();
    for &m in &machines {
        if metas.is_interm(&placed[m]) && !direct_hub_touch.contains(&m) {
            append(
                &mut interm_by_res,
                metas.get(&placed[m]).item_out.clone().unwrap_or_default(),
                m,
            );
        }
    }
    let total_in_need = js::sum(machines.iter().map(|&m| metas.get(&placed[m]).in_rate));
    let n_interm = interm_by_res.len();
    let check_flow = |rt: &Route, subset: &[usize]| -> bool {
        let sub_keys: HashSet<String> = subset.iter().map(|&c| key(cells[c].x, cells[c].y)).collect();
        let free_hub = hub_perim_cells.iter().filter(|c| !sub_keys.contains(&c.k)).count();
        if free_hub < raw_perim.len() + n_interm + rt.cx.vault_export_prods.len() {
            return false;
        }
        // Enforce <= 2 hops from hub so long machine snakes never starve.
        let mut hop: HashMap<usize, i32> = HashMap::new();
        for &u in subset {
            let c = cells[u];
            if has_hub(c) {
                for &m in &c.ps {
                    if placed[m].kind != Kind::Hub {
                        hop.insert(m, 1);
                    }
                }
            }
        }
        let hd = |hop: &HashMap<usize, i32>, m: usize| hop.get(&m).copied().unwrap_or(99);
        let mut prog = true;
        while prog {
            prog = false;
            for &u in subset {
                let c = cells[u];
                if has_hub(c) {
                    continue;
                }
                let ms: Vec<usize> = c.ps.iter().copied().filter(|&p| placed[p].kind != Kind::Hub).collect();
                let min_h = ms.iter().map(|&m| hd(&hop, m)).min().unwrap_or(i32::MAX);
                if min_h < 2 {
                    for &m in &ms {
                        if hd(&hop, m) > min_h + 1
                            && ms.iter().any(|&o| {
                                o != m && metas.stage(&placed[o]) == metas.stage(&placed[m]) && hd(&hop, o) == min_h
                            })
                        {
                            hop.insert(m, min_h + 1);
                            prog = true;
                        }
                    }
                }
            }
        }
        if machines.iter().any(|&m| hd(&hop, m) > 2) {
            return false;
        }
        #[derive(Hash, PartialEq, Eq)]
        enum Id {
            H(usize),
            M(i64),
            Mr(i64),
            Ui(usize),
            Uo(usize),
        }
        let mut idx: HashMap<Id, usize> = HashMap::new();
        let mut n = 2;
        let mut id = |x: Id| {
            *idx.entry(x).or_insert_with(|| {
                n += 1;
                n - 1
            })
        };
        let mut edges: Vec<(usize, usize, f64)> = vec![];
        let h_index = |h: usize| hubs.iter().position(|&x| x == h).unwrap();
        for hi in 0..hubs.len() {
            edges.push((0, id(Id::H(hi)), 1000.0));
        }
        for (mi, &m) in machines.iter().enumerate() {
            let a = id(Id::M(mi as i64));
            edges.push((a, 1, metas.get(&placed[m]).in_rate));
            let a = id(Id::M(mi as i64));
            let b = id(Id::Mr(mi as i64));
            edges.push((a, b, 100.0));
        }
        for (ui, &cu) in subset.iter().enumerate() {
            let c = cells[cu];
            let u_in = id(Id::Ui(ui));
            let u_out = id(Id::Uo(ui));
            let hs: Vec<usize> = c.ps.iter().copied().filter(|&p| placed[p].kind == Kind::Hub).collect();
            let ms: Vec<usize> = c.ps.iter().copied().filter(|&p| placed[p].kind != Kind::Hub).collect();
            let cap = if !hs.is_empty() { BUS_MAX } else { 5.0 };
            edges.push((u_in, u_out, cap));
            for &h in &hs {
                let a = id(Id::H(h_index(h)));
                edges.push((a, u_in, BUS_MAX));
            }
            for &m in &ms {
                let mi = mi_of(m).map_or(-1, |i| i as i64);
                let b = id(Id::M(mi));
                edges.push((u_out, b, cap));
                if hs.is_empty()
                    && ms
                        .iter()
                        .any(|&o| o != m && metas.stage(&placed[o]) == metas.stage(&placed[m]))
                {
                    let a = id(Id::Mr(mi));
                    edges.push((a, u_in, cap));
                }
            }
        }
        drop(id);
        max_flow(n, 0, 1, &edges) >= total_in_need - 1e-5
    };
    if !check_flow(&rt, &cand_seam) {
        return None;
    }

    let need_output: Vec<usize> = machines
        .iter()
        .copied()
        .filter(|&m| metas.is_final(&placed[m]) || (metas.is_interm(&placed[m]) && !direct_hub_touch.contains(&m)))
        .collect();
    let mut active: Vec<usize> = cand_seam.clone();
    rt.used_unloader = active.iter().map(|&c| key(cells[c].x, cells[c].y)).collect();
    let has_safe_output_cell = |rt: &Route, m: usize| {
        perim1(&placed[m]).iter().any(|&[x, y, _]| {
            let k = key(x, y);
            !rt.occupied.contains_key(&k)
                && !rt.used_unloader.contains(&k)
                && !rt.reserved_inlet_hub_cells.contains(&k)
                && !rt.is_unloader_adj(x, y)
        })
    };
    let bad_safe_count = |rt: &Route| need_output.iter().filter(|&&m| !has_safe_output_cell(rt, m)).count();
    let mut i: isize = 0;
    while (i as usize) < active.len() {
        let iu = i as usize;
        let c = cells[active[iu]];
        if has_hub(c) && !need_output.iter().any(|&m| !has_safe_output_cell(&rt, m)) {
            i += 1;
            continue;
        }
        let test: Vec<usize> = active
            .iter()
            .enumerate()
            .filter(|&(j, _)| j != iu)
            .map(|(_, &c)| c)
            .collect();
        if !check_flow(&rt, &test) {
            i += 1;
            continue;
        }
        let k = key(c.x, c.y);
        let before_bad = bad_safe_count(&rt);
        rt.used_unloader.remove(&k);
        let after_bad = bad_safe_count(&rt);
        if !has_hub(c) || after_bad < before_bad {
            active.remove(iu);
            i -= 1;
        } else {
            rt.used_unloader.insert(k);
        }
        i += 1;
    }
    let mut i = active.len() as isize - 1;
    while i >= 0 {
        let iu = i as usize;
        let c = cells[active[iu]];
        let test: Vec<usize> = active
            .iter()
            .enumerate()
            .filter(|&(j, _)| j != iu)
            .map(|(_, &c)| c)
            .collect();
        let before_bad = bad_safe_count(&rt);
        if !check_flow(&rt, &test) {
            i -= 1;
            continue;
        }
        let k = key(c.x, c.y);
        rt.used_unloader.remove(&k);
        let after_bad = bad_safe_count(&rt);
        if after_bad < before_bad || (after_bad <= before_bad && active.len() as f64 > (total_in_need / 11.0).ceil()) {
            active.remove(iu);
        } else {
            rt.used_unloader.insert(k);
        }
        i -= 1;
    }
    if need_output.iter().any(|&m| !has_safe_output_cell(&rt, m)) {
        return None;
    }
    rt.used_unloader.clear();
    for &c in &active {
        let (x, y) = (cells[c].x, cells[c].y);
        rt.put("unloader", x, y, 0, None, 1, None);
        rt.used_unloader.insert(key(x, y));
    }
    rt.reserved_inlet_hub_cells.clear();
    for c in &hub_perim_cells {
        if rt.reserved_inlet_hub_cells.len() >= raw_perim.len() {
            break;
        }
        if !rt.used_unloader.contains(&c.k) {
            rt.reserved_inlet_hub_cells.insert(c.k.clone());
        }
    }
    if rt.reserved_inlet_hub_cells.len() < raw_perim.len() {
        return None;
    }

    let cur_box = bbox_of(placed);
    rt.min_b = [cur_box.x0 - 2, cur_box.y0 - 2, cur_box.x1 + 2, cur_box.y1 + 2];

    for ms in interm_by_res.values() {
        let rate = js::sum(ms.iter().map(|&m| metas.get(&placed[m]).out_rate));
        rt.connect_bridge(ms, Some(&hubs), rate)?;
    }

    let mut out_ports: IndexMap<String, ProductPort> = IndexMap::new();
    let mut pending_vault_exports: Vec<(String, FedProduct)> = vec![];
    for (prod, p_spec) in cluster_prods {
        if cx.vault_export_prods.contains(prod) {
            pending_vault_exports.push((prod.clone(), p_spec.clone()));
            continue;
        }
        let ms: Vec<usize> = machines
            .iter()
            .copied()
            .filter(|&m| metas.is_final(&placed[m]) && metas.get(&placed[m]).item_out.as_deref() == Some(prod))
            .collect();
        if ms.is_empty() {
            return None;
        }
        let total_out = p_spec.rate;
        let mut chunks: Vec<(Vec<usize>, f64)> = vec![];
        if total_out <= BUS_MAX_PHASE + 1e-9 {
            chunks.push((ms.clone(), total_out));
        } else {
            let per_m = metas.get(&placed[ms[0]]).out_rate;
            let cap_n = js::max2(1.0, (BUS_MAX_PHASE / per_m).floor()) as usize;
            let mut i = 0;
            while i < ms.len() {
                let sub: Vec<usize> = ms[i..(i + cap_n).min(ms.len())].to_vec();
                let r = js::min2(total_out - i as f64 * per_m, sub.len() as f64 * per_m);
                chunks.push((sub, r));
                i += cap_n;
            }
        }
        let mut outs = vec![];
        for (ch_ms, ch_rate) in chunks {
            let (end, side) = rt.connect_bridge(&ch_ms, None, ch_rate)?;
            let t = &rt.tiles[end];
            outs.push(product_port([t.x, t.y], &side, ch_rate, p_spec.at_least));
        }
        let built = if outs.len() == 1 {
            outs.pop().unwrap()
        } else {
            ProductPort {
                rate: total_out,
                outlets: Some(outs.clone()),
                ..outs[0].clone()
            }
        };
        out_ports.insert(prod.clone(), built);
    }

    let (mut bx0, mut bx1, mut by0, mut by1) = tile_bounds(&rt.tiles);
    let mut item_ports: IndexMap<String, Vec<Port>> = IndexMap::new();
    let mut open_hub_targets: Vec<OpenHubTarget> = vec![];
    for &h in &hubs {
        for [x, y, in_dir] in perim1(&placed[h]) {
            if rt.has_occ(x, y) || rt.od_seam_keys.contains(&key(x, y)) {
                continue;
            }
            let [dx, dy] = dir(in_dir);
            let (back_x, back_y) = (x - dx, y - dy);
            let direct_outer = !rt.has_occ(back_x, back_y)
                && !rt.reserved.contains(&key(back_x, back_y))
                && (back_x < bx0 || back_x > bx1 || back_y < by0 || back_y > by1);
            open_hub_targets.push(OpenHubTarget {
                cx: x,
                cy: y,
                in_dir,
                direct_outer,
                used: false,
            });
        }
    }
    sort_by_key_stable(&mut open_hub_targets, |t| if t.direct_outer { 0.0 } else { 1.0 });

    let mut placed_entry: HashSet<String> = HashSet::new();
    let mut placed_land: HashSet<String> = HashSet::new();
    let mut phase_ray_clear: HashSet<String> = HashSet::new();

    macro_rules! inlet_isolated {
        ($x:expr, $y:expr, $rot:expr, $for_conv:expr) => {{
            let (x, y, rot, for_conv): (i32, i32, i32, bool) = ($x, $y, $rot, $for_conv);
            let [fx, fy] = dir(rot);
            let mut ok = true;
            for [dx, dy] in DIRS {
                let (nx, ny) = (x + dx, y + dy);
                let nk = key(nx, ny);
                if placed_land.contains(&nk) || phase_ray_clear.contains(&nk) {
                    ok = false;
                    break;
                }
                let b = rt.occ(nx, ny);
                let bt = b.map(|b| &rt.tiles[b]);
                if for_conv
                    && placed_entry.contains(&nk)
                    && is_conv(bt)
                    && bt.unwrap().rot == rot
                    && (dx != -fx || dy != -fy)
                    && (dx != fx || dy != fy)
                {
                    continue;
                }
                if placed_entry.contains(&nk) {
                    ok = false;
                    break;
                }
                if dx == fx && dy == fy {
                    continue;
                }
                if b.is_some_and(|b| !rt.is_hub_tile(b)) {
                    ok = false;
                    break;
                }
            }
            ok
        }};
    }
    macro_rules! back_isolated {
        ($bx:expr, $by:expr, $tx:expr, $ty:expr) => {{
            let (bx, by, tx, ty): (i32, i32, i32, i32) = ($bx, $by, $tx, $ty);
            let mut ok = true;
            for [dx, dy] in DIRS {
                let (nx, ny) = (bx + dx, by + dy);
                if nx == tx && ny == ty {
                    continue;
                }
                let nk = key(nx, ny);
                if placed_entry.contains(&nk) || placed_land.contains(&nk) || phase_ray_clear.contains(&nk) {
                    ok = false;
                    break;
                }
                if rt.occ(nx, ny).is_some_and(|b| !rt.is_hub_tile(b)) {
                    ok = false;
                    break;
                }
            }
            ok
        }};
    }
    macro_rules! land_safe {
        ($x:expr, $y:expr) => {{
            let (x, y): (i32, i32) = ($x, $y);
            let mut ok = true;
            for [dx, dy] in DIRS {
                let (nx, ny) = (x + dx, y + dy);
                let nk = key(nx, ny);
                if placed_entry.contains(&nk) || placed_land.contains(&nk) || phase_ray_clear.contains(&nk) {
                    ok = false;
                    break;
                }
                match rt.occ(nx, ny) {
                    None => continue,
                    Some(b) if rt.is_hub_tile(b) => continue,
                    Some(_) => {
                        ok = false;
                        break;
                    }
                }
            }
            ok
        }};
    }
    macro_rules! find_phase_ray {
        ($x:expr, $y:expr, $rot:expr) => {{
            let (x, y, rot): (i32, i32, i32) = ($x, $y, $rot);
            let [dx, dy] = dir(rot);
            let mut found: Option<[i32; 4]> = None;
            for d in 2..=12 {
                let (sx, sy) = (x - dx * d, y - dy * d);
                let (fx, fy) = (sx - dx, sy - dy);
                if !(sx < bx0 || sx > bx1 || sy < by0 || sy > by1) {
                    continue;
                }
                if !rt.is_free(sx, sy)
                    || !rt.is_free(fx, fy)
                    || phase_ray_clear.contains(&key(sx, sy))
                    || phase_ray_clear.contains(&key(fx, fy))
                {
                    continue;
                }
                if DIRS.iter().any(|&[ax, ay]| {
                    let k = key(sx + ax, sy + ay);
                    rt.occupied.contains_key(&k) || placed_entry.contains(&k) || phase_ray_clear.contains(&k)
                }) {
                    continue;
                }
                found = Some([sx, sy, fx, fy]);
                break;
            }
            found
        }};
    }
    macro_rules! area_with {
        ($pts:expr) => {{
            let (mut x0, mut x1, mut y0, mut y1) = (bx0, bx1, by0, by1);
            for &[x, y] in $pts {
                x0 = x0.min(x);
                x1 = x1.max(x);
                y0 = y0.min(y);
                y1 = y1.max(y);
            }
            (x1 - x0 + 1) * (y1 - y0 + 1)
        }};
    }

    let od_tile: Option<usize> = ods.first().copied();
    let mut od_feed_tiles: Vec<usize> = vec![];
    if let Some(od) = cx.overdrive {
        let Some(od_i) = od_tile else { return None };
        let od_obj = placed[od_i];
        let od_sz = od_obj.s;
        let od_range = od.range;
        let od_cx = od_obj.x0 as f64 + (od_sz - 1) as f64 / 2.0;
        let od_cy = od_obj.y0 as f64 + (od_sz - 1) as f64 / 2.0;
        if !machines.iter().all(|&m| {
            let p = &placed[m];
            hyp(
                od_cx - (p.x0 as f64 + (p.s - 1) as f64 / 2.0),
                od_cy - (p.y0 as f64 + (p.s - 1) as f64 / 2.0),
            ) <= od_range - 0.25
        }) {
            return None;
        }
        let od_perim = perim1(&od_obj);
        for &[px, py, in_dir] in &od_perim {
            let Some(b) = rt.occ(px, py) else { continue };
            if rt.is_hub_tile(b) || rt.is_od_tile(b) {
                continue;
            }
            let bt = &rt.tiles[b];
            let pm = rt.placed_of(Some(b));
            if pm.is_some()
                || bt.block == "unloader"
                || ((bt.block == SERPULO_BRIDGE || bt.block == PHASE) && bt.point().is_none())
                || bt.block.ends_with("gate")
                || bt.block.ends_with("sorter")
                || (bt.block.ends_with("conveyor") && bt.rot == in_dir)
            {
                return None;
            }
        }
        let mut used_keys: HashSet<String> = HashSet::new();
        for (res, burn) in &cx.od_fuels {
            if cx.od_internal.contains(res) {
                let spot = od_perim.iter().copied().find(|&[fx, fy, _]| {
                    let fk = key(fx, fy);
                    if used_keys.contains(&fk) || !rt.is_free(fx, fy) {
                        return false;
                    }
                    let mut touches_hub = false;
                    for [dx, dy] in DIRS {
                        let Some(b) = rt.occ(fx + dx, fy + dy) else { continue };
                        let bt = &rt.tiles[b];
                        if rt.is_od_tile(b)
                            || (bt.block == "unloader"
                                && bt.item().truthy()
                                && used_keys.contains(&key(fx + dx, fy + dy)))
                        {
                            continue;
                        }
                        if rt.is_hub_tile(b) {
                            touches_hub = true;
                        } else {
                            return false;
                        }
                    }
                    touches_hub
                });
                let [sx, sy, _] = spot?;
                used_keys.insert(key(sx, sy));
                let cfg = Config {
                    item: Some(res.clone()),
                    ..Default::default()
                };
                let u = rt.put("unloader", sx, sy, 0, Some(cfg), 1, None)?;
                od_feed_tiles.push(u);
            } else {
                let spot = od_perim.iter().copied().find(|&[fx, fy, in_dir]| {
                    let fk = key(fx, fy);
                    if used_keys.contains(&fk) || !rt.is_free(fx, fy) || !inlet_isolated!(fx, fy, in_dir, false) {
                        return false;
                    }
                    let [dx, dy] = dir(in_dir);
                    let (bx, by) = (fx - dx, fy - dy);
                    if !rt.is_free(bx, by) || !back_isolated!(bx, by, fx, fy) {
                        return false;
                    }
                    bx < bx0 || bx > bx1 || by < by0 || by > by1
                });
                let [fx, fy, in_dir] = spot?;
                used_keys.insert(key(fx, fy));
                let [dx, dy] = dir(in_dir);
                let rate = burn * 1.1;
                let blk = belt_for(rate);
                let c = rt.put(blk, fx, fy, in_dir, None, 1, Some(rate))?;
                rt.reserved.insert(key(fx - dx, fy - dy));
                bx0 = bx0.min(fx);
                bx1 = bx1.max(fx);
                by0 = by0.min(fy);
                by1 = by1.max(fy);
                let t = &rt.tiles[c];
                append(
                    &mut item_ports,
                    res.clone(),
                    Port {
                        at: [t.x, t.y],
                        rate,
                        from: SIDES[((in_dir + 2) % 4) as usize].into(),
                        block: blk.into(),
                    },
                );
                od_feed_tiles.push(c);
            }
        }
    }

    let only_hub_around = |rt: &Route, x: i32, y: i32| {
        !DIRS
            .iter()
            .any(|&[qx, qy]| rt.occ(x + qx, y + qy).is_some_and(|b| !rt.is_hub_tile(b)))
    };
    for (prod, p_spec) in &pending_vault_exports {
        let mut placed_exp = false;
        let item_cfg = || Config {
            item: Some(prod.clone()),
            ..Default::default()
        };
        for ci in 0..open_hub_targets.len() {
            let c = &open_hub_targets[ci];
            let (ccx, ccy, in_dir) = (c.cx, c.cy, c.in_dir);
            if c.used || rt.has_occ(ccx, ccy) || rt.reserved.contains(&key(ccx, ccy)) {
                continue;
            }
            let out_dir = (in_dir + 2) % 4;
            let [dx, dy] = dir(out_dir);
            let (ex, ey) = (ccx + dx, ccy + dy);
            let (ax, ay) = (ex + dx, ey + dy);
            // The unloader must only touch the hub; the belt must be isolated and on the edge.
            if !only_hub_around(&rt, ccx, ccy) {
                continue;
            }
            if !rt.is_free(ex, ey) || !rt.is_free(ax, ay) {
                continue;
            }
            if DIRS.iter().any(|&[qx, qy]| {
                let (nx, ny) = (ex + qx, ey + qy);
                !(nx == ccx && ny == ccy) && rt.has_occ(nx, ny)
            }) {
                continue;
            }
            if !(ex <= bx0 || ex >= bx1 || ey <= by0 || ey >= by1 || ax < bx0 || ax > bx1 || ay < by0 || ay > by1) {
                continue;
            }
            let u = rt.put("unloader", ccx, ccy, 0, Some(item_cfg()), 1, None);
            let blk = belt_for(p_spec.rate);
            let b = if u.is_some() {
                rt.put(blk, ex, ey, out_dir, None, 1, Some(p_spec.rate))
            } else {
                None
            };
            let (Some(_), Some(b)) = (u, b) else { continue };
            open_hub_targets[ci].used = true;
            rt.reserved.insert(key(ax, ay));
            bx0 = bx0.min(ccx).min(ex);
            bx1 = bx1.max(ccx).max(ex);
            by0 = by0.min(ccy).min(ey);
            by1 = by1.max(ccy).max(ey);
            let t = &rt.tiles[b];
            out_ports.insert(
                prod.clone(),
                product_port([t.x, t.y], SIDES[out_dir as usize], p_spec.rate, p_spec.at_least),
            );
            placed_exp = true;
            break;
        }
        if !placed_exp {
            // Unloader on a vault face -> bridge -> one hop to the outer edge.
            for ci in 0..open_hub_targets.len() {
                let c = &open_hub_targets[ci];
                let (ccx, ccy, in_dir) = (c.cx, c.cy, c.in_dir);
                if c.used || rt.has_occ(ccx, ccy) || rt.reserved.contains(&key(ccx, ccy)) {
                    continue;
                }
                if !only_hub_around(&rt, ccx, ccy) {
                    continue;
                }
                let out_dir = (in_dir + 2) % 4;
                let [dx, dy] = dir(out_dir);
                let (bx, by) = (ccx + dx, ccy + dy);
                if !rt.is_free(bx, by) {
                    continue;
                }
                if DIRS.iter().any(|&[qx, qy]| {
                    let (nx, ny) = (bx + qx, by + qy);
                    !(nx == ccx && ny == ccy) && rt.has_occ(nx, ny)
                }) {
                    continue;
                }
                let mut hop_ok: Option<(i32, i32, i32, i32, i32)> = None;
                let mut r = 0;
                while r < 4 && hop_ok.is_none() {
                    if r == in_dir {
                        r += 1;
                        continue;
                    }
                    let [hdx, hdy] = dir(r);
                    let mut d = 2;
                    while d <= 4 && hop_ok.is_none() {
                        let (ex, ey) = (bx + hdx * d, by + hdy * d);
                        let (ax, ay) = (ex + hdx, ey + hdy);
                        d += 1;
                        if !rt.is_free(ex, ey) || !rt.is_free(ax, ay) {
                            continue;
                        }
                        if DIRS.iter().any(|&[qx, qy]| rt.has_occ(ex + qx, ey + qy)) {
                            continue;
                        }
                        if ex <= bx0
                            || ex >= bx1
                            || ey <= by0
                            || ey >= by1
                            || ax < bx0
                            || ax > bx1
                            || ay < by0
                            || ay > by1
                        {
                            hop_ok = Some((ex, ey, ax, ay, r));
                        }
                    }
                    r += 1;
                }
                let Some((ex, ey, ax, ay, hr)) = hop_ok else { continue };
                let u = rt.put("unloader", ccx, ccy, 0, Some(item_cfg()), 1, None);
                let b1 = if u.is_some() {
                    rt.put(
                        SERPULO_BRIDGE,
                        bx,
                        by,
                        hr,
                        Some(point_config([ex - bx, ey - by])),
                        1,
                        Some(p_spec.rate),
                    )
                } else {
                    None
                };
                let b2 = if b1.is_some() {
                    rt.put(SERPULO_BRIDGE, ex, ey, hr, None, 1, Some(p_spec.rate))
                } else {
                    None
                };
                let (Some(_), Some(_), Some(b2)) = (u, b1, b2) else {
                    continue;
                };
                open_hub_targets[ci].used = true;
                rt.reserved.insert(key(ax, ay));
                bx0 = bx0.min(ccx).min(bx).min(ex);
                bx1 = bx1.max(ccx).max(bx).max(ex);
                by0 = by0.min(ccy).min(by).min(ey);
                by1 = by1.max(ccy).max(by).max(ey);
                let t = &rt.tiles[b2];
                out_ports.insert(
                    prod.clone(),
                    product_port([t.x, t.y], SIDES[hr as usize], p_spec.rate, p_spec.at_least),
                );
                placed_exp = true;
                break;
            }
        }
        if !placed_exp {
            return None;
        }
    }

    #[derive(Clone)]
    enum OptKind {
        Direct {
            pray: Option<[i32; 4]>,
        },
        Belt {
            path: Vec<Pt>,
            bx: i32,
            by: i32,
        },
        Hop {
            r: i32,
            fe: i32,
            ex: i32,
            ey: i32,
            bx: i32,
            by: i32,
            pray: Option<[i32; 4]>,
        },
        Hop2 {
            r1: i32,
            r2: i32,
            mx: i32,
            my: i32,
            fe: i32,
            ex: i32,
            ey: i32,
            bx: i32,
            by: i32,
        },
    }
    #[derive(Clone)]
    struct Opt {
        kind: OptKind,
        cand: usize,
        block: &'static str,
        area: i32,
        hops: i32,
        d: i32,
    }
    for (r_res, r_rate) in &raw_perim {
        let r_rate = *r_rate;
        let need_phase = r_rate > BUS_MAX + 1e-9;
        let direct_block: &'static str = if need_phase { PHASE } else { belt_for(r_rate) };
        let hop_block: &'static str = if need_phase { PHASE } else { SERPULO_BRIDGE };
        let max_d = if need_phase { 12 } else { 4 };
        let mut options: Vec<Opt> = vec![];
        for (ci, c) in open_hub_targets.iter().enumerate() {
            let (ccx, ccy, in_dir) = (c.cx, c.cy, c.in_dir);
            if c.used || rt.has_occ(ccx, ccy) || rt.reserved.contains(&key(ccx, ccy)) {
                continue;
            }
            let armored_safe = |x: i32, y: i32, rot: i32| {
                let [fx, fy] = dir(rot);
                if phase_ray_clear.contains(&key(x, y)) {
                    return false;
                }
                for [dx, dy] in DIRS {
                    if dx == fx && dy == fy {
                        continue;
                    }
                    if dx == -fx && dy == -fy {
                        continue;
                    }
                    let (nx, ny) = (x + dx, y + dy);
                    if phase_ray_clear.contains(&key(nx, ny)) {
                        return false;
                    }
                    if let Some(b) = rt.occ(nx, ny) {
                        let bt = &rt.tiles[b];
                        if is_conv(Some(bt)) && dir(bt.rot)[0] == -dx && dir(bt.rot)[1] == -dy {
                            return false;
                        }
                    }
                }
                true
            };
            let can_direct = inlet_isolated!(ccx, ccy, in_dir, !need_phase) && (!need_phase || land_safe!(ccx, ccy));
            let can_direct_armored = !need_phase && !can_direct && armored_safe(ccx, ccy, in_dir);
            let pray = if need_phase {
                find_phase_ray!(ccx, ccy, in_dir)
            } else {
                None
            };
            if c.direct_outer && (can_direct || can_direct_armored) && (!need_phase || pray.is_some()) {
                let [dx, dy] = dir(in_dir);
                let (bx, by) = (ccx - dx, ccy - dy);
                if rt.is_free(bx, by) && back_isolated!(bx, by, ccx, ccy) {
                    options.push(Opt {
                        kind: OptKind::Direct { pray },
                        cand: ci,
                        block: if can_direct { direct_block } else { "armored-conveyor" },
                        area: area_with!(&[[ccx, ccy]]),
                        hops: 0,
                        d: 0,
                    });
                }
            }
            // Straight belt path of length 2..4 from the free outer edge into cand (<= 11/s, no phases).
            if !need_phase {
                for len in 2..=4 {
                    let [dx, dy] = dir(in_dir);
                    let path: Vec<Pt> = (0..len).map(|s| [ccx - dx * s, ccy - dy * s]).collect();
                    let [ex, ey] = *path.last().unwrap();
                    let (bx, by) = (ex - dx, ey - dy);
                    if !(bx < bx0 || bx > bx1 || by < by0 || by > by1)
                        || !rt.is_free(bx, by)
                        || !back_isolated!(bx, by, ex, ey)
                    {
                        continue;
                    }
                    if !path.iter().all(|&[px, py]| rt.is_free(px, py)) {
                        continue;
                    }
                    let iso = path.iter().all(|&[px, py]| inlet_isolated!(px, py, in_dir, true));
                    if !iso && !path.iter().all(|&[px, py]| armored_safe(px, py, in_dir)) {
                        continue;
                    }
                    let area = area_with!(&path);
                    options.push(Opt {
                        kind: OptKind::Belt { path, bx, by },
                        cand: ci,
                        block: if iso { direct_block } else { "armored-conveyor" },
                        area,
                        hops: 0,
                        d: len,
                    });
                }
            }
            if land_safe!(ccx, ccy) {
                let mut tries: Vec<(&'static str, i32, i32)> = vec![(hop_block, max_d, 0)];
                if !need_phase {
                    tries.push((PHASE, 12, 5000));
                }
                for (try_block, try_max_d, pen) in tries {
                    for r in 0..4 {
                        let [dx, dy] = dir(r);
                        for d in 2..=try_max_d {
                            let (ex, ey) = (ccx - dx * d, ccy - dy * d);
                            if !rt.is_free(ex, ey) || !inlet_isolated!(ex, ey, r, false) {
                                continue;
                            }
                            for fe in 0..4 {
                                if fe == (r + 2) % 4 {
                                    continue;
                                }
                                let [fdx, fdy] = dir(fe);
                                let (bx, by) = (ex - fdx, ey - fdy);
                                if !rt.is_free(bx, by) || !back_isolated!(bx, by, ex, ey) {
                                    continue;
                                }
                                let hpray = if try_block == PHASE {
                                    find_phase_ray!(ex, ey, fe)
                                } else {
                                    None
                                };
                                if try_block == PHASE && hpray.is_none() {
                                    continue;
                                }
                                if bx < bx0 || bx > bx1 || by < by0 || by > by1 {
                                    options.push(Opt {
                                        kind: OptKind::Hop {
                                            r,
                                            fe,
                                            ex,
                                            ey,
                                            bx,
                                            by,
                                            pray: hpray,
                                        },
                                        cand: ci,
                                        block: try_block,
                                        area: area_with!(&[[ccx, ccy], [ex, ey]]) + pen,
                                        hops: 1,
                                        d,
                                    });
                                }
                            }
                        }
                    }
                }
            }
            // Two-hop regular bridge escape from boxed-in hub faces (no phase).
            if !need_phase && land_safe!(ccx, ccy) {
                for r1 in 0..4 {
                    let [dx1, dy1] = dir(r1);
                    for d1 in 2..=4 {
                        let (mx, my) = (ccx - dx1 * d1, ccy - dy1 * d1);
                        if !rt.is_free(mx, my) || !land_safe!(mx, my) {
                            continue;
                        }
                        for r2 in 0..4 {
                            let [dx2, dy2] = dir(r2);
                            for d2 in 2..=4 {
                                let (ex, ey) = (mx - dx2 * d2, my - dy2 * d2);
                                if (ex == ccx && ey == ccy)
                                    || !rt.is_free(ex, ey)
                                    || !inlet_isolated!(ex, ey, r2, false)
                                {
                                    continue;
                                }
                                for fe in 0..4 {
                                    if fe == (r2 + 2) % 4 {
                                        continue;
                                    }
                                    let [fdx, fdy] = dir(fe);
                                    let (bx, by) = (ex - fdx, ey - fdy);
                                    if !rt.is_free(bx, by)
                                        || !back_isolated!(bx, by, ex, ey)
                                        || (bx >= bx0 && bx <= bx1 && by >= by0 && by <= by1)
                                    {
                                        continue;
                                    }
                                    options.push(Opt {
                                        kind: OptKind::Hop2 {
                                            r1,
                                            r2,
                                            mx,
                                            my,
                                            fe,
                                            ex,
                                            ey,
                                            bx,
                                            by,
                                        },
                                        cand: ci,
                                        block: SERPULO_BRIDGE,
                                        area: area_with!(&[[ccx, ccy], [mx, my], [ex, ey]]),
                                        hops: 2,
                                        d: 0,
                                    });
                                }
                            }
                        }
                    }
                }
            }
        }
        // `(a.d ?? 0)`: only belts and hops carry `d`.
        let opt_d = |o: &Opt| match o.kind {
            OptKind::Belt { .. } | OptKind::Hop { .. } => o.d,
            _ => 0,
        };
        js::sort_by(&mut options, |a, b| {
            let x = (a.area - b.area) as f64;
            if x != 0.0 {
                return x;
            }
            let y = (a.hops - b.hops) as f64;
            if y != 0.0 {
                return y;
            }
            (opt_d(a) - opt_d(b)) as f64
        });
        // (entry tile, from, rate, block)
        let mut placed_inlet: Option<(usize, String, &'static str)> = None;
        for opt in &options {
            let c = &open_hub_targets[opt.cand];
            let (ccx, ccy, in_dir) = (c.cx, c.cy, c.in_dir);
            let block = opt.block;
            match &opt.kind {
                OptKind::Direct { pray } => {
                    let [dx, dy] = dir(in_dir);
                    let Some(t) = rt.put(block, ccx, ccy, in_dir, None, 1, Some(r_rate)) else {
                        continue;
                    };
                    open_hub_targets[opt.cand].used = true;
                    if block == PHASE {
                        placed_land.insert(key(ccx, ccy));
                        if let Some(p) = pray {
                            phase_ray_clear.insert(key(p[0], p[1]));
                            phase_ray_clear.insert(key(p[2], p[3]));
                        }
                    } else {
                        placed_entry.insert(key(ccx, ccy));
                    }
                    rt.reserved.insert(key(ccx - dx, ccy - dy));
                    bx0 = bx0.min(ccx);
                    bx1 = bx1.max(ccx);
                    by0 = by0.min(ccy);
                    by1 = by1.max(ccy);
                    placed_inlet = Some((t, SIDES[((in_dir + 2) % 4) as usize].into(), block));
                    break;
                }
                OptKind::Belt { path, bx, by } => {
                    let mut created = vec![];
                    let mut ok_b = true;
                    for &[px, py] in path {
                        let Some(t) = rt.put(block, px, py, in_dir, None, 1, Some(r_rate)) else {
                            ok_b = false;
                            break;
                        };
                        created.push(t);
                    }
                    if !ok_b {
                        continue;
                    }
                    open_hub_targets[opt.cand].used = true;
                    for &t in &created {
                        placed_entry.insert(key(rt.tiles[t].x, rt.tiles[t].y));
                    }
                    rt.reserved.insert(key(*bx, *by));
                    for &[px, py] in path {
                        bx0 = bx0.min(px);
                        bx1 = bx1.max(px);
                        by0 = by0.min(py);
                        by1 = by1.max(py);
                    }
                    placed_inlet = Some((
                        *created.last().unwrap(),
                        SIDES[((in_dir + 2) % 4) as usize].into(),
                        block,
                    ));
                    break;
                }
                OptKind::Hop2 {
                    r1,
                    r2,
                    mx,
                    my,
                    fe,
                    ex,
                    ey,
                    bx,
                    by,
                } => {
                    let (mx, my, ex, ey) = (*mx, *my, *ex, *ey);
                    let land = rt.put(block, ccx, ccy, in_dir, None, 1, Some(r_rate));
                    let mid = if land.is_some() {
                        rt.put(
                            block,
                            mx,
                            my,
                            *r1,
                            Some(point_config([ccx - mx, ccy - my])),
                            1,
                            Some(r_rate),
                        )
                    } else {
                        None
                    };
                    let entry = if mid.is_some() {
                        rt.put(
                            block,
                            ex,
                            ey,
                            *r2,
                            Some(point_config([mx - ex, my - ey])),
                            1,
                            Some(r_rate),
                        )
                    } else {
                        None
                    };
                    let (Some(_), Some(_), Some(entry)) = (land, mid, entry) else {
                        continue;
                    };
                    open_hub_targets[opt.cand].used = true;
                    placed_land.insert(key(ccx, ccy));
                    placed_land.insert(key(mx, my));
                    placed_entry.insert(key(ex, ey));
                    rt.reserved.insert(key(*bx, *by));
                    bx0 = bx0.min(ccx).min(mx).min(ex);
                    bx1 = bx1.max(ccx).max(mx).max(ex);
                    by0 = by0.min(ccy).min(my).min(ey);
                    by1 = by1.max(ccy).max(my).max(ey);
                    placed_inlet = Some((entry, SIDES[((fe + 2) % 4) as usize].into(), block));
                    break;
                }
                OptKind::Hop {
                    r,
                    fe,
                    ex,
                    ey,
                    bx,
                    by,
                    pray,
                } => {
                    let (ex, ey) = (*ex, *ey);
                    let land = rt.put(block, ccx, ccy, in_dir, None, 1, Some(r_rate));
                    let entry = if land.is_some() {
                        rt.put(
                            block,
                            ex,
                            ey,
                            *r,
                            Some(point_config([ccx - ex, ccy - ey])),
                            1,
                            Some(r_rate),
                        )
                    } else {
                        None
                    };
                    let (Some(_), Some(entry)) = (land, entry) else {
                        continue;
                    };
                    open_hub_targets[opt.cand].used = true;
                    placed_land.insert(key(ccx, ccy));
                    placed_entry.insert(key(ex, ey));
                    if let Some(p) = pray {
                        phase_ray_clear.insert(key(p[0], p[1]));
                        phase_ray_clear.insert(key(p[2], p[3]));
                    }
                    rt.reserved.insert(key(*bx, *by));
                    bx0 = bx0.min(ccx).min(ex);
                    bx1 = bx1.max(ccx).max(ex);
                    by0 = by0.min(ccy).min(ey);
                    by1 = by1.max(ccy).max(ey);
                    placed_inlet = Some((entry, SIDES[((fe + 2) % 4) as usize].into(), block));
                    break;
                }
            }
        }
        let (t, from, block) = placed_inlet?;
        let tt = &rt.tiles[t];
        append(
            &mut item_ports,
            r_res.clone(),
            Port {
                at: [tt.x, tt.y],
                rate: r_rate,
                from,
                block: block.into(),
            },
        );
    }

    if !rt.consumers.is_empty() {
        let (minx, maxx, miny, maxy) = tile_bounds(&rt.tiles);
        let cur_area = (maxx - minx + 1) * (maxy - miny + 1);
        let span = (maxx - minx + 1).max(maxy - miny + 1);
        let mut powered_done = false;
        let consumers = rt.consumers.clone();
        let cpos: Vec<(i32, i32)> = consumers.iter().map(|&c| (rt.tiles[c].x, rt.tiles[c].y)).collect();
        let place_small = |rt: &mut Route, pad: i32| -> bool {
            // Indices into `consumers` still uncovered, in insertion order.
            let mut uncov: Vec<usize> = (0..consumers.len()).collect();
            struct PNode {
                x: i32,
                y: i32,
                used_links: usize,
                t: usize,
            }
            let mut placed_nodes: Vec<PNode> = vec![];
            let mut iter = 0;
            while iter < 16 && !uncov.is_empty() {
                iter += 1;
                // (x, y, hits, parent, sc)
                let mut best: Option<(i32, i32, Vec<usize>, Option<usize>, f64)> = None;
                let find_parent = |placed_nodes: &[PNode], x: i32, y: i32| {
                    placed_nodes
                        .iter()
                        .position(|n| n.used_links < MAX_LINKS && hypi(n.x - x, n.y - y) <= 5.85)
                };
                for x in (minx - pad)..=(maxx + pad) {
                    for y in (miny - pad)..=(maxy + pad) {
                        if !rt.is_free(x, y) {
                            continue;
                        }
                        let hits: Vec<usize> = uncov
                            .iter()
                            .copied()
                            .filter(|&m| hypi(cpos[m].0 - x, cpos[m].1 - y) <= 5.85)
                            .collect();
                        if hits.is_empty() {
                            continue;
                        }
                        let parent = if placed_nodes.is_empty() {
                            None
                        } else {
                            find_parent(&placed_nodes, x, y)
                        };
                        if !placed_nodes.is_empty() && parent.is_none() {
                            continue;
                        }
                        let max_c = if uncov.len() > 8 { 8 } else { 9 };
                        let taken: Vec<usize> = hits.into_iter().take(max_c).collect();
                        let nw = maxx.max(x) - minx.min(x) + 1;
                        let nh = maxy.max(y) - miny.min(y) + 1;
                        let sc = (taken.len() as i32 * 100 - nw * nh) as f64;
                        if best.as_ref().is_none_or(|b| sc > b.4) {
                            best = Some((x, y, taken, parent, sc));
                        }
                    }
                }
                if best.is_none() && !placed_nodes.is_empty() {
                    for x in (minx - pad - 1)..=(maxx + pad + 1) {
                        for y in (miny - pad - 1)..=(maxy + pad + 1) {
                            if !rt.is_free(x, y) {
                                continue;
                            }
                            let Some(parent) = find_parent(&placed_nodes, x, y) else {
                                continue;
                            };
                            let min_un = js::min_of(uncov.iter().map(|&m| hypi(cpos[m].0 - x, cpos[m].1 - y)));
                            let sc = -min_un * 10.0
                                - ((maxx.max(x) - minx.min(x) + 1) * (maxy.max(y) - miny.min(y) + 1)) as f64;
                            if best.as_ref().is_none_or(|b| sc > b.4) {
                                best = Some((x, y, vec![], Some(parent), sc));
                            }
                        }
                    }
                }
                let Some((bx, by, hits, parent, _)) = best else {
                    return false;
                };
                let mut links: Vec<Pt> = hits.iter().map(|&h| [cpos[h].0 - bx, cpos[h].1 - by]).collect();
                uncov.retain(|u| !hits.contains(u));
                if let Some(pi) = parent {
                    let pn = &mut placed_nodes[pi];
                    let pt = pn.t;
                    if let Some(ls) = rt.tiles[pt].config.as_mut().and_then(|c| c.links.as_mut()) {
                        ls.push([bx - pn.x, by - pn.y]);
                    }
                    pn.used_links += 1;
                    links.push([pn.x - bx, pn.y - by]);
                }
                let n_links = links.len();
                let nt = rt
                    .put("power-node", bx, by, 0, Some(links_config(links)), 1, None)
                    .expect("power node cell is free");
                placed_nodes.push(PNode {
                    x: bx,
                    y: by,
                    used_links: n_links + if parent.is_some() { 0 } else { 1 },
                    t: nt,
                });
            }
            uncov.is_empty()
        };
        if consumers.len() <= 14 && span <= 24 {
            // (x, y, area)
            let mut cands: Vec<(i32, i32, i32)> = vec![];
            for x in (minx - 1)..=maxx {
                for y in (miny - 1)..=maxy {
                    if rt.is_free(x, y) && rt.is_free(x + 1, y) && rt.is_free(x, y + 1) && rt.is_free(x + 1, y + 1) {
                        let (ccx, ccy) = (x as f64 + 0.5, y as f64 + 0.5);
                        if cpos
                            .iter()
                            .all(|&(px, py)| hyp(px as f64 - ccx, py as f64 - ccy) <= 14.8)
                        {
                            let nw = maxx.max(x + 1) - minx.min(x) + 1;
                            let nh = maxy.max(y + 1) - miny.min(y) + 1;
                            cands.push((x, y, nw * nh));
                        }
                    }
                }
            }
            sort_by_key_stable(&mut cands, |c| c.2 as f64);
            let large_links =
                |c: (i32, i32, i32)| cpos.iter().map(|&(px, py)| [px - c.0, py - c.1]).collect::<Vec<Pt>>();
            if !cands.is_empty()
                && cands[0].2 == cur_area
                && rt
                    .put(
                        "power-node-large",
                        cands[0].0,
                        cands[0].1,
                        0,
                        Some(links_config(large_links(cands[0]))),
                        2,
                        None,
                    )
                    .is_some()
            {
                powered_done = true;
            }
            if !powered_done && place_small(&mut rt, 0) {
                powered_done = true;
            }
            if !powered_done
                && !cands.is_empty()
                && rt
                    .put(
                        "power-node-large",
                        cands[0].0,
                        cands[0].1,
                        0,
                        Some(links_config(large_links(cands[0]))),
                        2,
                        None,
                    )
                    .is_some()
            {
                powered_done = true;
            }
        }
        if !powered_done && place_small(&mut rt, 0) {
            powered_done = true;
        }
        if !powered_done && place_small(&mut rt, 1) {
            powered_done = true;
        }
        if !powered_done && place_small(&mut rt, 2) {
            powered_done = true;
        }
        if !powered_done {
            return None;
        }
    }

    let mut all = std::mem::take(&mut rt.tiles);
    let min_x = all.iter().map(|t| t.x - lo(t.size)).min().unwrap();
    let min_y = all.iter().map(|t| t.y - lo(t.size)).min().unwrap();
    for t in &mut all {
        t.x -= min_x;
        t.y -= min_y;
    }
    let sh = |p: Pt| [p[0] - min_x, p[1] - min_y];
    for ps in item_ports.values_mut() {
        for p in ps {
            p.at = sh(p.at);
        }
    }
    for p in out_ports.values_mut() {
        p.at = sh(p.at);
        p.mark = sh(p.mark);
        if let Some(os) = &mut p.outlets {
            for o in os {
                o.at = sh(o.at);
                o.mark = sh(o.mark);
            }
        }
    }
    let width = all.iter().map(|t| t.x + t.size - lo(t.size)).max().unwrap();
    let height = all.iter().map(|t| t.y + t.size - lo(t.size)).max().unwrap();
    if width.max(height) > SCHEM_MAX {
        return None;
    }
    let p_node = all
        .iter()
        .find(|t| t.block == "power-node" || t.block == "power-node-large");
    let phase_count = all.iter().filter(|t| t.block == PHASE).count() as i32;
    let overdrive = od_tile.map(|ot| {
        let od = cx.overdrive.unwrap();
        OverdrivePorts {
            at: vec![[all[ot].x, all[ot].y]],
            feeds: vec![od_feed_tiles.iter().map(|&f| [all[f].x, all[f].y]).collect()],
            targets: machines.iter().map(|&m| [all[m].x, all[m].y]).collect(),
            mult: od.mult,
            range: od.range,
            internal: (!cx.od_internal.is_empty()).then(|| cx.od_internal.iter().cloned().collect()),
        }
    });
    let ports = Ports {
        items: item_ports,
        products: out_ports,
        excess: None,
        node: p_node.map(|t| [t.x, t.y]),
        powered: rt.consumers.iter().map(|&c| [all[c].x, all[c].y]).collect(),
        overdrive,
        ..Default::default()
    };
    Some(Lay {
        tiles: all,
        width,
        height,
        phase_count: Some(phase_count),
        phase: phase_count > 0,
        ports,
        ..Default::default()
    })
}

/// A stable sort by a numeric key (`arr.sort((a, b) => f(a) - f(b))`).
fn sort_by_key_stable<T: Clone, F: Fn(&T) -> f64>(v: &mut [T], f: F) {
    js::sort_by(v, |a, b| f(a) - f(b));
}

// ---------------------------------------------------------------------------------------------
// solveCluster
// ---------------------------------------------------------------------------------------------

/// `globalBest`/routed results: a lay plus its `area` and `phaseCount`.
fn better_routed(best: &Option<Lay>, routed: &Lay) -> bool {
    let area = routed.width * routed.height;
    match best {
        None => true,
        Some(g) => {
            let ga = g.area.unwrap_or(0);
            area < ga || (area == ga && routed.phase_count.unwrap_or(0) < g.phase_count.unwrap_or(0))
        }
    }
}

fn solve_cluster(
    cx: &Ctx,
    specs: &[MachineSpec],
    cluster_raw: &Rates,
    cluster_prods: &IndexMap<String, FedProduct>,
    rollouts: usize,
    sa_steps: usize,
    seed_base: f64,
) -> Option<Lay> {
    let mut rnd = js::Mulberry32::new(seed_base);
    let mut interned: IndexMap<String, u32> = IndexMap::new();
    let mut intern = |s: &str| -> u32 {
        let n = interned.len() as u32;
        *interned.entry(s.to_string()).or_insert(n)
    };
    let mut metas = Metas { list: vec![] };
    let mut machines: Vec<Node> = vec![];
    for m in specs {
        metas.list.push(Meta {
            block: m.block.clone(),
            stage: intern(&m.stage_key),
            in_rate: m.in_rate,
            item_out: m.item_out.clone(),
            out_rate: m.out_rate,
            is_interm: m.is_interm,
            is_final: m.is_final,
            power: Some(m.power),
        });
        machines.push(Node {
            kind: Kind::Machine,
            x0: 0,
            y0: 0,
            s: m.s,
            meta: metas.list.len() - 1,
        });
    }
    let hub_meta = |metas: &mut Metas, block: &str, stage: u32| {
        metas.list.push(Meta {
            block: block.to_string(),
            stage,
            in_rate: 0.0,
            item_out: None,
            out_rate: 0.0,
            is_interm: false,
            is_final: false,
            power: None,
        });
        metas.list.len() - 1
    };
    let od_node = cx.overdrive.map(|od| {
        let st = intern(&od.block);
        let mi = hub_meta(&mut metas, &od.block, st);
        Node {
            kind: Kind::Od,
            x0: 0,
            y0: 0,
            s: od.size,
            meta: mi,
        }
    });
    let ml = machines.len();
    let total_machine_area: i32 = machines.iter().map(|m| m.s * m.s).sum();
    let total_in = js::sum(machines.iter().map(|m| metas.get(m).in_rate));
    let raw_ports_needed = js::sum(cluster_raw.values().map(|r| (r / BUS_MAX_PHASE).ceil()))
        + cx.vault_export_prods.len() as f64
        + cx.od_internal.len() as f64;
    let est_perim = (total_in / 11.0).ceil() + raw_ports_needed;
    let has_multi_in = machines.iter().any(|m| {
        let mt = metas.get(m);
        mt.in_rate > 1.0 && m.s >= 3 && !cx.stages.iter().any(|s| s.block == mt.block && s.inputs.len() <= 1)
    });
    let hub_types: Vec<(&str, i32)> = if cx.od_internal.is_empty()
        && est_perim <= 7.0
        && cluster_raw.values().all(|&r| r <= 20.0)
        && !(has_multi_in && ml >= 4)
    {
        vec![("container", 2), ("vault", 3)]
    } else {
        vec![("vault", 3)]
    };
    let mut hub_nodes = vec![];
    for &(b, s) in &hub_types {
        let st = intern(b);
        let mi = hub_meta(&mut metas, b, st);
        hub_nodes.push(Node {
            kind: Kind::Hub,
            x0: 0,
            y0: 0,
            s,
            meta: mi,
        });
    }
    let metas = metas;
    let mut global_best: Option<Lay> = None;
    let stage = |n: &Node| metas.stage(n);

    for (ht, &(_, hub_sz)) in hub_types.iter().enumerate() {
        let hub = hub_nodes[ht];
        let init_base = || -> Vec<Node> {
            match od_node {
                Some(od) => vec![
                    hub.at(0, 0),
                    od.at(0, if !cx.od_internal.is_empty() { hub_sz + 1 } else { hub_sz }),
                ],
                None => vec![hub.at(0, 0)],
            }
        };
        let fixed_count = if cx.overdrive.is_some() { 2 } else { 1 };
        let stage_groups = || -> Vec<Vec<usize>> {
            let mut keys: Vec<u32> = vec![];
            for m in &machines {
                let s = stage(m).unwrap();
                if !keys.contains(&s) {
                    keys.push(s);
                }
            }
            let mut groups: Vec<Vec<usize>> = keys
                .iter()
                .map(|&sk| (0..ml).filter(|&i| stage(&machines[i]) == Some(sk)).collect())
                .collect();
            js::sort_by(&mut groups, |a, b| {
                b.len() as f64 * metas.get(&machines[b[0]]).in_rate
                    - a.len() as f64 * metas.get(&machines[a[0]]).in_rate
            });
            groups
        };
        let free_hub_if = |placed: &[Node], extra: &Node| -> i32 {
            let h = placed[0];
            let mut f = 0;
            for dx in 0..h.s {
                if !overlaps_with(placed, extra, h.x0 + dx, h.y0 - 1, 1) {
                    f += 1;
                }
                if !overlaps_with(placed, extra, h.x0 + dx, h.y0 + h.s, 1) {
                    f += 1;
                }
            }
            for dy in 0..h.s {
                if !overlaps_with(placed, extra, h.x0 - 1, h.y0 + dy, 1) {
                    f += 1;
                }
                if !overlaps_with(placed, extra, h.x0 + h.s, h.y0 + dy, 1) {
                    f += 1;
                }
            }
            f
        };
        let bbox_plus = |placed: &[Node], extra: &Node| bbox_of(placed.iter().chain(std::iter::once(extra)));
        // The later-group placement shared by radialSeed and colSeed.
        let place_later_group = |placed: &mut Vec<Node>, grp: &[usize], s: i32| {
            for &mi in grp {
                let m = &machines[mi];
                let mst = stage(m);
                let interm = metas.is_interm(m);
                let mut best: Option<(i32, i32)> = None;
                let mut best_score = i32::MAX;
                let anchors: Vec<Node> = placed
                    .iter()
                    .copied()
                    .filter(|p| p.kind == Kind::Hub || stage(p) == mst)
                    .collect();
                let no_same_gap0 = |placed: &[Node], x0: i32, y0: i32| {
                    !placed
                        .iter()
                        .any(|p| stage(p) == mst && gap_of(&Node::rect(x0, y0, s), p) == Some(0))
                };
                let need = raw_ports_needed + if interm { 1.0 } else { 0.0 };
                for q in &anchors {
                    let mut tries: Vec<(i32, i32, bool)> = vec![];
                    for i in 0..(q.s + s + 1) {
                        tries.push((i - s, q.y0 - 1 - s, true));
                    }
                    for i in 0..(q.s + s + 1) {
                        tries.push((i - s, q.y0 + q.s + 1, true));
                    }
                    for i in 0..(q.s + s + 1) {
                        tries.push((i - s, q.x0 - 1 - s, false));
                    }
                    for i in 0..(q.s + s + 1) {
                        tries.push((i - s, q.x0 + q.s + 1, false));
                    }
                    for (d, fixed, horiz) in tries {
                        let (x0, y0) = if horiz { (q.x0 + d, fixed) } else { (fixed, q.y0 + d) };
                        if overlaps(placed, x0, y0, s, None) || !no_same_gap0(placed, x0, y0) {
                            continue;
                        }
                        let r = Node::rect(x0, y0, s);
                        if (free_hub_if(placed, &r) as f64) < need {
                            continue;
                        }
                        let b = bbox_plus(placed, &r);
                        let sc = b.area * 10 + (x0 - (hub_sz + 1)).abs() + y0.abs();
                        if sc < best_score {
                            best_score = sc;
                            best = Some((x0, y0));
                        }
                    }
                }
                if let Some((x0, y0)) = best {
                    placed.push(m.at(x0, y0));
                }
            }
        };
        let radial_seed = || -> Vec<Node> {
            let mut placed = init_base();
            let groups = stage_groups();
            for (gi, grp) in groups.iter().enumerate() {
                let s = machines[grp[0]].s;
                if gi == 0 {
                    let extra_raw = js::max2(0.0, raw_ports_needed - hub_sz as f64);
                    let anchors = [
                        [if extra_raw > 0.0 { 1 } else { 0 }, hub_sz + 1],
                        [if extra_raw > 1.0 { 1 } else { 0 }, -1 - s],
                        [-1 - s, 0],
                        [hub_sz + 1, 0],
                    ];
                    for (mi, &m) in grp.iter().enumerate() {
                        let mut cand: Option<(i32, i32)> = None;
                        if mi < 4 && !overlaps(&placed, anchors[mi][0], anchors[mi][1], s, None) {
                            cand = Some((anchors[mi][0], anchors[mi][1]));
                        } else {
                            let mut best_c = None;
                            let mut best_sc = i32::MAX;
                            let qs: Vec<Node> = placed.iter().take(5).copied().collect();
                            for q in &qs {
                                for dx in -s..=q.s {
                                    for y0 in [q.y0 - 1 - s, q.y0 + q.s + 1] {
                                        let x0 = q.x0 + dx;
                                        if overlaps(&placed, x0, y0, s, None) {
                                            continue;
                                        }
                                        let b = bbox_plus(&placed, &Node::rect(x0, y0, s));
                                        let sc = b.area * 10 + x0.abs() + y0.abs();
                                        if sc < best_sc {
                                            best_sc = sc;
                                            best_c = Some((x0, y0));
                                        }
                                    }
                                }
                                for dy in -s..=q.s {
                                    for x0 in [q.x0 - 1 - s, q.x0 + q.s + 1] {
                                        let y0 = q.y0 + dy;
                                        if overlaps(&placed, x0, y0, s, None) {
                                            continue;
                                        }
                                        let b = bbox_plus(&placed, &Node::rect(x0, y0, s));
                                        let sc = b.area * 10 + x0.abs() + y0.abs();
                                        if sc < best_sc {
                                            best_sc = sc;
                                            best_c = Some((x0, y0));
                                        }
                                    }
                                }
                            }
                            if best_c.is_some() {
                                cand = best_c;
                            }
                        }
                        if let Some((x0, y0)) = cand {
                            placed.push(machines[m].at(x0, y0));
                        }
                    }
                } else {
                    place_later_group(&mut placed, grp, s);
                }
            }
            placed
        };
        let col_seed = || -> Vec<Node> {
            let mut placed = init_base();
            let groups = stage_groups();
            for (gi, grp) in groups.iter().enumerate() {
                let s = machines[grp[0]].s;
                if gi == 0 {
                    let extra_raw = js::max2(0.0, raw_ports_needed - hub_sz as f64);
                    let mut cols = [
                        [if extra_raw > 0.0 { 1 } else { 0 }, hub_sz + 1, 1],
                        [if extra_raw > 1.0 { 1 } else { 0 }, -1 - s, -1],
                    ];
                    for (mi, &m) in grp.iter().enumerate() {
                        let cand;
                        if mi < 4 {
                            let c = mi % 2;
                            while overlaps(&placed, cols[c][0], cols[c][1], s, None) {
                                cols[c][1] += cols[c][2];
                            }
                            cand = (cols[c][0], cols[c][1]);
                            cols[c][1] += cols[c][2] * (s + 1);
                        } else {
                            let base = placed[(placed.len() - 1).min(1 + ((mi - 4) % 4))];
                            let step_dir = if mi % 2 == 0 { 1 } else { -1 };
                            let mut tx = base.x0 + step_dir * (base.s + 1);
                            while overlaps(&placed, tx, base.y0, s, None) {
                                tx += step_dir * (s + 1);
                            }
                            cand = (tx, base.y0);
                        }
                        placed.push(machines[m].at(cand.0, cand.1));
                    }
                } else {
                    place_later_group(&mut placed, grp, s);
                }
            }
            placed
        };

        let mut seeds: Vec<Vec<Node>> = vec![radial_seed(), col_seed()];
        let mut stage_in: IndexMap<u32, f64> = IndexMap::new();
        for m in &machines {
            *stage_in.entry(stage(m).unwrap()).or_insert(0.0) += metas.get(m).in_rate;
        }
        let mut by_stage: IndexMap<u32, Vec<usize>> = IndexMap::new();
        for (i, m) in machines.iter().enumerate() {
            append(&mut by_stage, stage(m).unwrap(), i);
        }
        let mut qs: Vec<Vec<usize>> = by_stage.values().cloned().collect();
        js::sort_by(&mut qs, |a, b| b.len() as f64 - a.len() as f64);
        let mut round_order: Vec<usize> = vec![];
        let mut i = 0;
        while round_order.len() < ml {
            for q in &qs {
                if i < q.len() {
                    round_order.push(q[i]);
                }
            }
            i += 1;
        }

        for r in 0..rollouts {
            let mut placed = init_base();
            for &mi in &round_order {
                let m = machines[mi];
                let mst = stage(&m);
                let cur_box = bbox_of(&placed);
                let rem_hub_reserve: f64 =
                    stage_in
                        .iter()
                        .filter(|(sk, _)| Some(**sk) != mst)
                        .fold(0.0, |acc, (&sk, &rt)| {
                            let mut c_h = 0;
                            for p in &placed {
                                if stage(p) == Some(sk) {
                                    if let Some((1, len)) = edge_overlap(p, &placed[0]) {
                                        c_h += len;
                                    }
                                }
                            }
                            acc + js::max2(0.0, (rt / 11.0).ceil() - c_h as f64)
                        });
                let mut cands: Vec<Node> = vec![];
                let mut seen: HashSet<(i32, i32)> = HashSet::new();
                let is_interm = metas.is_interm(&m);
                for p in &placed {
                    if p.kind == Kind::Od {
                        continue;
                    }
                    let gaps: &[i32] = if p.kind == Kind::Hub && !is_interm {
                        &[1]
                    } else if p.kind == Kind::Hub || stage(p) == mst {
                        &[1, 0]
                    } else {
                        &[0, 1]
                    };
                    for &gap in gaps {
                        let mut consider = |x0: i32, y0: i32, cands: &mut Vec<Node>| {
                            if !seen.contains(&(x0, y0)) && !overlaps(&placed, x0, y0, m.s, None) {
                                seen.insert((x0, y0));
                                let cand = Node::rect(x0, y0, m.s);
                                if placed
                                    .iter()
                                    .any(|q| (q.kind == Kind::Hub || stage(q) == mst) && gap_of(&cand, q) == Some(1))
                                    && free_hub_if(&placed, &cand) as f64 >= raw_ports_needed + rem_hub_reserve
                                {
                                    cands.push(cand);
                                }
                            }
                        };
                        for dx in -m.s..=p.s {
                            for y0 in [p.y0 - gap - m.s, p.y0 + p.s + gap] {
                                consider(p.x0 + dx, y0, &mut cands);
                            }
                        }
                        for dy in -m.s..=p.s {
                            for x0 in [p.x0 - gap - m.s, p.x0 + p.s + gap] {
                                consider(x0, p.y0 + dy, &mut cands);
                            }
                        }
                    }
                }
                if cands.is_empty() {
                    break;
                }
                let mut scored: Vec<(Node, f64)> = cands
                    .iter()
                    .map(|c| {
                        let base = eval_nn(&extract_features(&metas, &placed, c, &m, &cur_box, total_machine_area));
                        let noise = if r == 0 { 0.0 } else { (rnd.next() - 0.5) * 0.6 };
                        (*c, base + noise)
                    })
                    .collect();
                js::sort_by(&mut scored, |a, b| b.1 - a.1);
                let mut pick = scored[0].0;
                if r > 0 && scored.len() > 1 {
                    let top = &scored[..scored.len().min(4)];
                    let mx = top[0].1;
                    let exps: Vec<f64> = top.iter().map(|x| js::exp((x.1 - mx) / 0.5)).collect();
                    let sum_e = js::sum(exps.iter().copied());
                    let mut u = rnd.next() * sum_e;
                    for (i, e) in exps.iter().enumerate() {
                        u -= e;
                        if u <= 0.0 {
                            pick = top[i].0;
                            break;
                        }
                    }
                }
                placed.push(m.at(pick.x0, pick.y0));
            }
            seeds.push(placed);
        }

        let valid_seeds: Vec<&Vec<Node>> = seeds.iter().filter(|s| s.len() == fixed_count + ml).collect();
        if valid_seeds.is_empty() {
            continue;
        }

        let energy = |placed: &[Node]| -> f64 {
            let bx = bbox_of(placed);
            let h = placed[0];
            let touching: i32 = placed
                .iter()
                .enumerate()
                .filter(|&(i, q)| i != 0 && q.kind != Kind::Od && gap_of(q, &h) == Some(0))
                .map(|(_, q)| edge_overlap(q, &h).unwrap().1)
                .sum();
            let box_perim_ok = js::max2(0.0, (h.s * 4) as f64 - cx.od_internal.len() as f64 - touching as f64);
            let (mut unloader_cover, mut interm_bonus, mut unconnected) = (0.0, 0.0, 0.0);
            let n = placed.len();
            let mut hop_of: Vec<i32> = (0..n).map(|i| if i == 0 { 0 } else { 99 }).collect();
            let mut cap_to: Vec<f64> = (0..n).map(|i| if i == 0 { 999.0 } else { 0.0 }).collect();
            let mut changed = true;
            while changed {
                changed = false;
                for i in 1..n {
                    let p = &placed[i];
                    if p.kind == Kind::Od {
                        continue;
                    }
                    let mut cap = 0.0;
                    let mut best_h = hop_of[i];
                    for j in 0..n {
                        let q = &placed[j];
                        if j != i && hop_of[j] < 2 && (j == 0 || stage(q) == stage(p)) {
                            if let Some((1, len)) = edge_overlap(p, q) {
                                cap += len as f64 * if j == 0 { BUS_MAX } else { 5.0 };
                                best_h = best_h.min(hop_of[j] + 1);
                            }
                        }
                    }
                    if best_h < hop_of[i] && best_h <= 2 {
                        hop_of[i] = best_h;
                        changed = true;
                    }
                    cap_to[i] = cap;
                }
            }
            for i in 1..n {
                let p = &placed[i];
                if p.kind == Kind::Od {
                    continue;
                }
                if hop_of[i] > 2 {
                    unconnected += 1.0;
                }
                unloader_cover += js::min2(1.0, cap_to[i] / metas.get(p).in_rate);
                if metas.is_interm(p) && gap_of(p, &h) == Some(0) {
                    interm_bonus += 6.0;
                }
            }
            let is_final_touch_hub = placed.iter().any(|p| metas.is_final(p) && gap_of(p, &h) == Some(0));
            let mut trapped = 0.0;
            for i in 1..n {
                let p = placed[i];
                if !(metas.is_final(&p) || (metas.is_interm(&p) && gap_of(&p, &h) != Some(0))) {
                    continue;
                }
                let mut has_free_edge = false;
                let mut dx = 0;
                while dx < p.s && !has_free_edge {
                    if !overlaps(placed, p.x0 + dx, p.y0 - 1, 1, None) {
                        has_free_edge = true;
                    }
                    if !overlaps(placed, p.x0 + dx, p.y0 + p.s, 1, None) {
                        has_free_edge = true;
                    }
                    dx += 1;
                }
                let mut dy = 0;
                while dy < p.s && !has_free_edge {
                    if !overlaps(placed, p.x0 - 1, p.y0 + dy, 1, None) {
                        has_free_edge = true;
                    }
                    if !overlaps(placed, p.x0 + p.s, p.y0 + dy, 1, None) {
                        has_free_edge = true;
                    }
                    dy += 1;
                }
                if !has_free_edge {
                    trapped += 1.0;
                }
            }
            bx.area as f64 + (ml as f64 - unloader_cover + unconnected * 5.0) * 90.0 - interm_bonus
                + js::max2(0.0, raw_ports_needed - box_perim_ok) * 60.0
                + if is_final_touch_hub { 500.0 } else { 0.0 }
                + trapped * 120.0
        };

        let mut rest: Vec<&Vec<Node>> = valid_seeds[1..].to_vec();
        js::sort_by(&mut rest, |a, b| energy(a) - energy(b));
        let mut run_seeds: Vec<&Vec<Node>> = vec![valid_seeds[0]];
        run_seeds.extend(rest.iter().take(2));
        let mut consider = |cand: &[Node], global_best: &mut Option<Lay>| {
            if let Some(routed) = route_hub_candidate(cx, &metas, cand, cluster_raw, cluster_prods) {
                if better_routed(global_best, &routed) {
                    let area = routed.width * routed.height;
                    *global_best = Some(Lay {
                        area: Some(area),
                        ..routed
                    });
                }
            }
        };
        for seed_placed in run_seeds {
            let mut cur: Vec<Node> = seed_placed.clone();
            let mut cur_e = energy(&cur);
            let mut best_sa = cur.clone();
            let mut best_sae = cur_e;
            for step in 0..sa_steps {
                let t = 8.0 * js::pow(0.05 / 8.0, step as f64 / sa_steps as f64);
                let ni = fixed_count + (rnd.next() * ml as f64).floor() as usize;
                let (ox, oy) = (cur[ni].x0, cur[ni].y0);
                if rnd.next() < 0.72 {
                    let ti = (rnd.next() * cur.len() as f64).floor() as usize;
                    if ti == ni {
                        continue;
                    }
                    let (tg, nd) = (cur[ti], cur[ni]);
                    let nx = tg.x0 + (rnd.next() * (tg.s + nd.s + 3) as f64).floor() as i32 - nd.s - 1;
                    let ny = tg.y0 + (rnd.next() * (tg.s + nd.s + 3) as f64).floor() as i32 - nd.s - 1;
                    if overlaps(&cur, nx, ny, nd.s, Some(ni)) {
                        continue;
                    }
                    cur[ni].x0 = nx;
                    cur[ni].y0 = ny;
                    let new_e = energy(&cur);
                    if new_e <= cur_e || rnd.next() < js::exp((cur_e - new_e) / t) {
                        cur_e = new_e;
                        if cur_e < best_sae {
                            best_sae = cur_e;
                            best_sa = cur.clone();
                        }
                    } else {
                        cur[ni].x0 = ox;
                        cur[ni].y0 = oy;
                    }
                } else {
                    let nd = cur[ni];
                    let same: Vec<usize> = (0..cur.len())
                        .filter(|&j| j != ni && cur[j].kind != Kind::Hub && cur[j].kind != Kind::Od && cur[j].s == nd.s)
                        .collect();
                    if same.is_empty() {
                        continue;
                    }
                    let oi = same[(rnd.next() * same.len() as f64).floor() as usize];
                    cur[ni].x0 = cur[oi].x0;
                    cur[ni].y0 = cur[oi].y0;
                    cur[oi].x0 = ox;
                    cur[oi].y0 = oy;
                    let new_e = energy(&cur);
                    if new_e <= cur_e || rnd.next() < js::exp((cur_e - new_e) / t) {
                        cur_e = new_e;
                        if cur_e < best_sae {
                            best_sae = cur_e;
                            best_sa = cur.clone();
                        }
                    } else {
                        cur[oi].x0 = cur[ni].x0;
                        cur[oi].y0 = cur[ni].y0;
                        cur[ni].x0 = ox;
                        cur[ni].y0 = oy;
                    }
                }
                if step % 40 == 39 {
                    consider(&cur, &mut global_best);
                }
            }
            for cand in [seed_placed.as_slice(), best_sa.as_slice(), cur.as_slice()] {
                consider(cand, &mut global_best);
            }
        }
    }
    global_best
}

// ---------------------------------------------------------------------------------------------
// Tiling, D4 transforms, power linking
// ---------------------------------------------------------------------------------------------

fn occ_of(tiles: &[Tile]) -> HashMap<String, usize> {
    let mut occ = HashMap::new();
    for (i, t) in tiles.iter().enumerate() {
        for (x, y) in footprint(t) {
            occ.insert(key(x, y), i);
        }
    }
    occ
}

fn push_links(t: &mut Tile, l: Pt) {
    // Hub power nodes are always built with `config.links`; the JS would throw otherwise.
    t.config
        .as_mut()
        .and_then(|c| c.links.as_mut())
        .expect("hub power nodes carry config.links")
        .push(l);
}

/// `linkPowerGrids(allTiles, occ, pNodes, totalW, totalH)`.
fn link_power_grids(
    all: &mut Vec<Tile>,
    occ: &mut HashMap<String, usize>,
    p_nodes: &[usize],
    total_w: i32,
    total_h: i32,
) -> bool {
    let cap = |t: &Tile| if t.block == "power-node-large" { 14 } else { 9 };
    let rad = |t: &Tile| if t.block == "power-node-large" { 14.5 } else { 5.8 };
    for i in 1..p_nodes.len() {
        let (a, b) = (p_nodes[i - 1], p_nodes[i]);
        let (ax, ay, bx, by) = (all[a].x, all[a].y, all[b].x, all[b].y);
        if hypi(ax - bx, ay - by) <= js::min2(rad(&all[a]), rad(&all[b]))
            && all[a].links().map_or(0, Vec::len) < cap(&all[a])
            && all[b].links().map_or(0, Vec::len) < cap(&all[b])
        {
            push_links(&mut all[a], [bx - ax, by - ay]);
            push_links(&mut all[b], [ax - bx, ay - by]);
        } else {
            let mx = js::round((ax + bx) as f64 / 2.0) as i32;
            let my = js::round((ay + by) as f64 / 2.0) as i32;
            let mut placed = false;
            let mut rad_i = 0;
            while rad_i <= 8 && !placed {
                let mut dx = -rad_i;
                while dx <= rad_i && !placed {
                    let mut dy = -rad_i;
                    while dy <= rad_i && !placed {
                        let (rx, ry) = (mx + dx, my + dy);
                        dy += 1;
                        if rx < 0 || ry < 0 || rx + 1 >= total_w || ry + 1 >= total_h {
                            continue;
                        }
                        if [(rx, ry), (rx + 1, ry), (rx, ry + 1), (rx + 1, ry + 1)]
                            .iter()
                            .any(|&(x, y)| occ.contains_key(&key(x, y)))
                        {
                            continue;
                        }
                        let (ccx, ccy) = (rx as f64 + 0.5, ry as f64 + 0.5);
                        if hyp(ax as f64 - ccx, ay as f64 - ccy) <= 14.5
                            && hyp(bx as f64 - ccx, by as f64 - ccy) <= 14.5
                        {
                            let mut relay = Tile::new("power-node-large", rx, ry, 0, 2);
                            relay.config = Some(links_config(vec![[ax - rx, ay - ry], [bx - rx, by - ry]]));
                            push_links(&mut all[a], [rx - ax, ry - ay]);
                            push_links(&mut all[b], [rx - bx, ry - by]);
                            all.push(relay);
                            let ri = all.len() - 1;
                            for (x, y) in [(rx, ry), (rx + 1, ry), (rx, ry + 1), (rx + 1, ry + 1)] {
                                occ.insert(key(x, y), ri);
                            }
                            placed = true;
                        }
                    }
                    dx += 1;
                }
                rad_i += 1;
            }
            if !placed {
                return false;
            }
        }
    }
    true
}

/// `transformLayout(lay, rot90 = 0, flipX = false)`: a D4 symmetry of a hub sub-layout.
/// JS quirk: only tiles, item/product ports, `node` and `powered` are transformed; other port
/// fields (overdrive, ...) are copied unchanged.
fn transform_layout(lay: &Lay, rot90: i32, flip_x: bool) -> Lay {
    let (w, h) = (lay.width, lay.height);
    let map_pt = |[x, y]: Pt, sz: i32| -> Pt {
        let mut px = if flip_x { w - sz - (x - lo(sz)) + lo(sz) } else { x };
        let mut py = y;
        let (mut cw, mut ch) = (w, h);
        for _ in 0..rot90 {
            let (lx, ly) = (px - lo(sz), py - lo(sz));
            let (nx, ny) = (ly + lo(sz), (cw - sz - lx) + lo(sz));
            px = nx;
            py = ny;
            std::mem::swap(&mut cw, &mut ch);
        }
        [px, py]
    };
    let map_vec = |[dx, dy]: Pt| -> Pt {
        let (mut vx, mut vy) = (if flip_x { -dx } else { dx }, dy);
        for _ in 0..rot90 {
            let (nx, ny) = (vy, -vx);
            vx = nx;
            vy = ny;
        }
        [vx, vy]
    };
    let map_dir = |d: i32| -> i32 {
        let [vx, vy] = map_vec(dir(d));
        DIRS.iter()
            .position(|&[dx, dy]| dx == vx && dy == vy)
            .map_or(-1, |i| i as i32)
    };
    let map_side = |s: &str| -> String { SIDES[map_dir(side_index(s)) as usize].to_string() };
    let (nw, nh) = if rot90 % 2 != 0 { (h, w) } else { (w, h) };
    let tile_at_cell = occ_of(&lay.tiles);
    let tiles: Vec<Tile> = lay
        .tiles
        .iter()
        .map(|t| {
            let [nx, ny] = map_pt([t.x, t.y], t.size);
            let mut cfg = t.config.clone();
            if let Some(p) = t.point() {
                cfg = Some(point_config(map_vec(p)));
            } else if let Some(ls) = t.links() {
                cfg = Some(links_config(
                    ls.iter()
                        .map(|&[dx, dy]| {
                            let tgt = tile_at_cell.get(&key(t.x + dx, t.y + dy)).map(|&i| &lay.tiles[i]);
                            let [tnx, tny] = map_pt(
                                tgt.map_or([t.x + dx, t.y + dy], |g| [g.x, g.y]),
                                tgt.map_or(1, |g| g.size),
                            );
                            [tnx - nx, tny - ny]
                        })
                        .collect(),
                ));
            }
            Tile {
                x: nx,
                y: ny,
                rot: map_dir(t.rot),
                config: cfg,
                ..t.clone_tile()
            }
        })
        .collect();
    let map_item = |p: &Port| Port {
        at: map_pt(p.at, 1),
        from: if p.from.is_empty() {
            p.from.clone()
        } else {
            map_side(&p.from)
        },
        ..p.clone()
    };
    let map_prod = |p: &ProductPort| ProductPort {
        at: map_pt(p.at, 1),
        mark: map_pt(p.mark, 1),
        side: if p.side.is_empty() {
            p.side.clone()
        } else {
            map_side(&p.side)
        },
        ..p.clone()
    };
    let items = lay
        .ports
        .items
        .iter()
        .map(|(k, ps)| (k.clone(), ps.iter().map(map_item).collect()))
        .collect();
    let products = lay
        .ports
        .products
        .iter()
        .map(|(k, p)| {
            let mut q = map_prod(p);
            if let Some(os) = &p.outlets {
                q.outlets = Some(os.iter().map(map_prod).collect());
            }
            (k.clone(), q)
        })
        .collect();
    let size_at = |p: Pt| {
        lay.tiles
            .iter()
            .find(|t| t.x == p[0] && t.y == p[1])
            .map_or(1, |t| t.size)
    };
    Lay {
        tiles,
        width: nw,
        height: nh,
        ports: Ports {
            items,
            products,
            node: lay.ports.node.map(|n| map_pt(n, size_at(n))),
            powered: lay.ports.powered.iter().map(|&p| map_pt(p, size_at(p))).collect(),
            ..lay.ports.clone()
        },
        ..lay.clone()
    }
}

/// `phaseRaysValid(tiles, items, productsT, totalW, totalH)`.
fn phase_rays_valid(
    tiles: &[Tile],
    items: &IndexMap<String, Vec<Port>>,
    products: &IndexMap<String, ProductPort>,
) -> bool {
    let occ = occ_of(tiles);
    let mut res: HashSet<String> = HashSet::new();
    let blocked = |res: &HashSet<String>, x: i32, y: i32| {
        let k = key(x, y);
        occ.contains_key(&k) || res.contains(&k)
    };
    for ps in items.values() {
        for p in ps {
            let fd = side_index(&p.from);
            if fd < 0 {
                continue;
            }
            let (ax, ay) = (p.at[0] + dir(fd)[0], p.at[1] + dir(fd)[1]);
            if blocked(&res, ax, ay) {
                return false;
            }
            for [dx, dy] in DIRS {
                let (nx, ny) = (ax + dx, ay + dy);
                if nx == p.at[0] && ny == p.at[1] {
                    continue;
                }
                if res.contains(&key(nx, ny)) {
                    return false;
                }
                if let Some(&b) = occ.get(&key(nx, ny)) {
                    if !matches!(
                        tiles[b].block.as_str(),
                        "power-node" | "power-node-large" | "vault" | "container"
                    ) {
                        return false;
                    }
                }
            }
            res.insert(key(ax, ay));
        }
    }
    for p in products.values() {
        for o in p.outlets_or_self() {
            let sd = side_index(&o.side);
            if sd < 0 {
                continue;
            }
            let (ax, ay) = (o.at[0] + dir(sd)[0], o.at[1] + dir(sd)[1]);
            if blocked(&res, ax, ay) {
                return false;
            }
            res.insert(key(ax, ay));
        }
    }
    for ps in items.values() {
        for p in ps {
            if p.rate > BUS_MAX + 1e-9 {
                let fd = side_index(&p.from);
                if fd < 0 {
                    return false;
                }
                let [dx, dy] = dir(fd);
                let mut found = false;
                for d in 2..=12 {
                    let (sx, sy) = (p.at[0] + dx * d, p.at[1] + dy * d);
                    let (fx, fy) = (sx + dx, sy + dy);
                    if blocked(&res, sx, sy) || blocked(&res, fx, fy) {
                        continue;
                    }
                    if DIRS.iter().any(|&[ax, ay]| blocked(&res, sx + ax, sy + ay)) {
                        continue;
                    }
                    found = true;
                    res.insert(key(sx, sy));
                    res.insert(key(fx, fy));
                    break;
                }
                if !found {
                    return false;
                }
            }
        }
    }
    true
}

/// `{ ...t, x, y, config: t.config?.links ? { links: [...t.config.links] } : t.config }` via
/// `cloneTile` (keeps the hidden belt rate).
fn moved_clone(t: &Tile, x: i32, y: i32) -> Tile {
    let config = match &t.config {
        Some(c) if c.links.is_some() => Some(links_config(c.links.clone().unwrap())),
        other => other.clone(),
    };
    Tile {
        x,
        y,
        config,
        ..t.clone_tile()
    }
}

fn shifted_product(p: &ProductPort, dx: i32, dy: i32) -> ProductPort {
    ProductPort {
        at: [p.at[0] + dx, p.at[1] + dy],
        mark: [p.mark[0] + dx, p.mark[1] + dy],
        outlets: p.outlets.as_ref().map(|os| {
            os.iter()
                .map(|o| ProductPort {
                    at: [o.at[0] + dx, o.at[1] + dy],
                    mark: [o.mark[0] + dx, o.mark[1] + dy],
                    ..o.clone()
                })
                .collect()
        }),
        ..p.clone()
    }
}

fn fresh_ports(
    items: IndexMap<String, Vec<Port>>,
    products: IndexMap<String, ProductPort>,
    node: Option<Pt>,
    powered: Vec<Pt>,
) -> Ports {
    Ports {
        items,
        products,
        excess: None,
        node,
        powered,
        ..Default::default()
    }
}

/// `consolidateHubPorts` on a candidate the packer built (it never throws on those: every port
/// has a side and every power node has links).
fn consolidate(mut cand: Lay) -> Lay {
    consolidate_hub_ports(&mut cand).expect("hub candidates have sided ports and linked nodes")
}

// ---------------------------------------------------------------------------------------------
// hubAnnealPack
// ---------------------------------------------------------------------------------------------

/// `hubAnnealPack(fed, { erekir, overdrive, noExcess, combine })`. `None` is `null`/`undefined`.
pub fn hub_anneal_pack(fed: &Fed, opts: &HubOpts) -> Option<Lay> {
    if opts.erekir || fed.why.truthy() {
        return None;
    }
    let overdrive = opts.overdrive.as_ref();
    let od_internal: IndexSet<String> = match overdrive {
        Some(od) => od
            .internal
            .as_ref()
            .map(|m| {
                m.keys()
                    .filter(|r| od.fuel.get(*r).is_some_and(|f| f.truthy()))
                    .cloned()
                    .collect()
            })
            .unwrap_or_default(),
        None => IndexSet::new(),
    };
    let od_fuels: Vec<(String, f64)> =
        overdrive.map_or(vec![], |od| od.fuel.iter().map(|(k, v)| (k.clone(), *v)).collect());
    let raw_stages = &fed.stages;
    if raw_stages.is_empty()
        || raw_stages.iter().any(|s| {
            s.generation.truthy()
                || s.unit
                || s.lane.is_some()
                || s.return_items.truthy()
                || s.cyclic.as_ref().is_some_and(|c| !c.is_empty())
                || s.random
                || s.discard_items.truthy()
        })
    {
        return None;
    }
    if !fed.liquids.is_empty() {
        return None;
    }
    // Separate an optional internal wet water-extractor + pure-water item stage (e.g. cultivator).
    let wet_extr: Vec<usize> = (0..raw_stages.len())
        .filter(|&i| {
            let s = &raw_stages[i];
            s.block == "water-extractor" && s.inputs.is_empty() && s.item_outputs.is_empty()
        })
        .collect();
    let wet_cons: Vec<usize> = (0..raw_stages.len())
        .filter(|&i| {
            let s = &raw_stages[i];
            s.liquid_inputs.len() == 1
                && s.liquid_inputs.get("water").is_some_and(|&w| w > 0.0)
                && s.inputs.is_empty()
                && s.liquid_outputs.is_empty()
                && s.item_outputs.len() == 1
        })
        .collect();
    let stage_idx: Vec<usize> = (0..raw_stages.len())
        .filter(|i| !wet_extr.contains(i) && !wet_cons.contains(i))
        .collect();
    if stage_idx
        .iter()
        .any(|&i| !raw_stages[i].liquid_inputs.is_empty() || !raw_stages[i].liquid_outputs.is_empty())
    {
        return None;
    }
    if !wet_extr.is_empty() != !wet_cons.is_empty() {
        return None;
    }
    if wet_cons.len() > 1 {
        return None;
    }
    if stage_idx.is_empty() {
        return None;
    }
    let stages: Vec<&Stage> = stage_idx.iter().map(|&i| &raw_stages[i]).collect();

    let products: IndexMap<String, FedProduct> = fed
        .products
        .iter()
        .filter(|(_, p)| p.rate > 1e-9)
        .map(|(k, p)| (k.clone(), p.clone()))
        .collect();
    let wet_out_res: Option<String> = wet_cons
        .first()
        .map(|&i| raw_stages[i].item_outputs.keys().next().unwrap().clone());
    if let Some(w) = &wet_out_res {
        if products.contains_key(w) {
            return None;
        }
    }
    let wet_out_rate = match (&wet_out_res, wet_cons.first()) {
        (Some(w), Some(&i)) => raw_stages[i].item_outputs[w] * raw_stages[i].count,
        _ => 0.0,
    };
    let mut raw_all: Rates = fed.raw.clone();
    if let Some(w) = &wet_out_res {
        raw_all.insert(w.clone(), wet_out_rate);
    }
    let mut interm_stages: HashSet<usize> = HashSet::new();
    let mut final_stages: IndexSet<usize> = IndexSet::new();
    let mut vault_export_prods: IndexSet<String> = IndexSet::new();
    let used_by_stage: HashSet<&String> = stages.iter().flat_map(|s| s.inputs.keys()).collect();
    for (si, s) in stages.iter().enumerate() {
        if s.item_outputs.len() != 1 {
            return None;
        }
        let out = s.item_outputs.keys().next().unwrap();
        let is_exported = products.contains_key(out);
        let is_consumed = used_by_stage.contains(out);
        let is_od_fuel = od_internal.contains(out);
        if is_exported && is_consumed {
            return None; // keep dual-use dedicated on the bus
        }
        if is_exported && is_od_fuel {
            if products[out].rate > BUS_MAX + 1e-9 {
                return None;
            }
            interm_stages.insert(si);
            vault_export_prods.insert(out.clone());
        } else if is_exported {
            final_stages.insert(si);
        } else if is_consumed || is_od_fuel {
            interm_stages.insert(si);
        } else {
            return None;
        }
    }
    if overdrive.is_some() && final_stages.len() > 1 {
        let fin: Vec<&Stage> = final_stages.iter().map(|&i| stages[i]).collect();
        let shared_input = raw_all
            .keys()
            .any(|r| fin.iter().filter(|s| s.inputs.contains_key(r)).count() > 1);
        if shared_input && fin.iter().any(|s| s.run.unwrap_or(s.count) < s.count - 1e-6) {
            return None;
        }
    }
    let total_machines = js::sum(stages.iter().map(|s| s.count));
    if total_machines < (if stages.len() >= 2 { 2.0 } else { 3.0 }) || raw_all.is_empty() {
        return None;
    }

    let cx = Ctx {
        overdrive,
        od_internal,
        od_fuels,
        vault_export_prods,
        stages: stages.clone(),
        final_stages: final_stages.iter().copied().collect(),
        interm_stages,
    };

    let build_machines = |counts: &[f64]| -> Vec<MachineSpec> {
        let mut out = vec![];
        for (si, s) in cx.stages.iter().enumerate() {
            // `Array.from({ length: n })` truncates the length.
            let n = js::max2(0.0, counts[si].trunc());
            let item_out = s.item_outputs.keys().next().cloned();
            let is_final = cx.final_stages.contains(&si);
            let is_interm = cx.interm_stages.contains(&si);
            let full_in = js::sum(s.inputs.values().copied());
            let scaled_in = full_in * (s.run.unwrap_or(s.count) / s.count);
            let mut i = 0.0;
            while i < n {
                out.push(MachineSpec {
                    stage_key: format!("{}_{}", s.block, si),
                    block: s.block.clone(),
                    s: s.size,
                    in_rate: if is_interm && !cx.final_stages.is_empty() {
                        full_in
                    } else {
                        scaled_in
                    },
                    item_out: item_out.clone(),
                    out_rate: item_out.as_ref().map_or(f64::NAN, |o| s.item_outputs[o]),
                    is_interm,
                    is_final,
                    power: s.power,
                });
                i += 1.0;
            }
        }
        out
    };

    let mut cluster_counts: Vec<i32> = vec![];
    if total_machines <= 14.0 {
        cluster_counts.push(1);
    }
    if overdrive.is_none()
        && opts.combine
        && (total_machines > 10.0
            || raw_all.values().any(|&v| v > BUS_MAX_PHASE)
            || js::sum(stages.iter().map(|s| js::sum(s.inputs.values().copied()) * s.count)) > 68.0)
    {
        for k in [2, 3, 4] {
            if k as f64 <= total_machines && stages.iter().all(|s| s.count >= k as f64) {
                cluster_counts.push(k);
            }
        }
    }

    let mut overall_best: Option<Lay> = None;
    let port_count_of = |c: &Lay| -> i32 {
        c.ports.items.values().map(|ps| ps.len() as i32).sum::<i32>()
            + c.ports
                .products
                .values()
                .map(|p| p.outlets.as_ref().map_or(1, |o| o.len() as i32))
                .sum::<i32>()
    };
    let mut consider_candidate = |cand: Option<Lay>, overall_best: &mut Option<Lay>| {
        let Some(cand) = cand else { return };
        let area = cand.width * cand.height;
        let ph = cand.tiles.iter().filter(|t| t.block == PHASE).count() as i32;
        let pc = port_count_of(&cand);
        let with = |c: Lay| Lay {
            phase_count: Some(ph),
            area: Some(area),
            port_count: Some(pc),
            ..c
        };
        match overall_best {
            None => *overall_best = Some(with(cand)),
            Some(b) => {
                let score = |area: i32, pc: i32| area + pc * 35;
                let (ba, bpc, bph) = (
                    b.area.unwrap_or(0),
                    b.port_count.unwrap_or(0),
                    b.phase_count.unwrap_or(0),
                );
                let (s, bs) = (score(area, pc), score(ba, bpc));
                if s < bs || (s == bs && (area < ba || area == ba && ph < bph)) {
                    *overall_best = Some(with(cand));
                }
            }
        }
    };

    for &k in &cluster_counts {
        if k == 1 {
            let ms = build_machines(&stages.iter().map(|s| s.count).collect::<Vec<_>>());
            let res = solve_cluster(&cx, &ms, &raw_all, &products, 6, 130, 1337.0);
            consider_candidate(res, &mut overall_best);
        } else {
            let kf = k as f64;
            if !stages.iter().all(|s| s.count % kf == 0.0) {
                continue;
            }
            let sub_raw: Rates = raw_all.iter().map(|(r, v)| (r.clone(), v / kf)).collect();
            let sub_prods: IndexMap<String, FedProduct> = products
                .iter()
                .map(|(p, spec)| {
                    (
                        p.clone(),
                        FedProduct {
                            rate: spec.rate / kf,
                            ..spec.clone()
                        },
                    )
                })
                .collect();
            let sub_ms = build_machines(&stages.iter().map(|s| s.count / kf).collect::<Vec<_>>());
            if sub_ms.len() > 14 {
                continue;
            }
            let Some(unit) = solve_cluster(&cx, &sub_ms, &sub_raw, &sub_prods, 5, 100, 4242.0 + kf) else {
                continue;
            };
            let up = &unit.ports;
            let items_from = |side: &str| up.items.values().any(|ps| ps.iter().any(|p| p.from == side));
            let prods_side = |side: &str| {
                up.products
                    .values()
                    .any(|p| p.outlets_or_self().iter().any(|o| o.side == side))
            };
            let uses_west = items_from("west");
            let uses_east = items_from("east") || prods_side("east");
            let uses_south = items_from("south") || prods_side("south");
            let uses_north = items_from("north") || prods_side("north");
            let pad_xs: Vec<i32> = if uses_west || uses_east { vec![0, 1, 2] } else { vec![0] };
            let pad_ys: Vec<i32> = if uses_south || uses_north {
                vec![0, 1, 2]
            } else {
                vec![0]
            };
            let mut layouts: Vec<(i32, i32)> = vec![(k, 1), (1, k)];
            if k == 4 {
                layouts.push((2, 2));
            }
            for (cols, rows) in layouts {
                let pxs = if cols > 1 { pad_xs.clone() } else { vec![0] };
                let pys = if rows > 1 { pad_ys.clone() } else { vec![0] };
                for &px_try in &pxs {
                    // JS quirk: `if (tiledHit) break;` only leaves the inner (pyTry) loop, so every
                    // horizontal padding is still tried after a hit.
                    for &py_try in &pys {
                        let px = if cols > 1 { px_try } else { 0 };
                        let py = if rows > 1 { py_try } else { 0 };
                        let total_w = cols * unit.width + (cols - 1) * px;
                        let total_h = rows * unit.height + (rows - 1) * py;
                        if total_w.max(total_h) > SCHEM_MAX {
                            continue;
                        }
                        let mut all_tiles: Vec<Tile> = vec![];
                        let mut all_items: IndexMap<String, Vec<Port>> = IndexMap::new();
                        let mut all_out: IndexMap<String, Vec<ProductPort>> =
                            products.keys().map(|p| (p.clone(), vec![])).collect();
                        let mut all_powered: Vec<Pt> = vec![];
                        let mut p_nodes: Vec<usize> = vec![];
                        for idx in 0..k {
                            let ox = (idx % cols) * (unit.width + px);
                            let oy = (idx / cols) * (unit.height + py);
                            let mut cluster_root = None;
                            for t in &unit.tiles {
                                let mut c = moved_clone(t, t.x + ox, t.y + oy);
                                c.copy = Some(idx);
                                all_tiles.push(c);
                                if up.node.is_some_and(|n| t.x == n[0] && t.y == n[1]) {
                                    cluster_root = Some(all_tiles.len() - 1);
                                }
                            }
                            if let Some(r) = cluster_root {
                                p_nodes.push(r);
                            }
                            for (res, ps) in &up.items {
                                for p in ps {
                                    append(
                                        &mut all_items,
                                        res.clone(),
                                        Port {
                                            at: [p.at[0] + ox, p.at[1] + oy],
                                            ..p.clone()
                                        },
                                    );
                                }
                            }
                            for (prod, p) in &up.products {
                                for o in p.outlets_or_self() {
                                    all_out.get_mut(prod).unwrap().push(ProductPort {
                                        at: [o.at[0] + ox, o.at[1] + oy],
                                        mark: [o.mark[0] + ox, o.mark[1] + oy],
                                        ..o.clone()
                                    });
                                }
                            }
                            for &[qx, qy] in &up.powered {
                                all_powered.push([qx + ox, qy + oy]);
                            }
                        }
                        let mut occ = occ_of(&all_tiles);
                        let mut port_blocked = false;
                        for ps in all_items.values() {
                            for p in ps {
                                let fd = side_index(&p.from);
                                if fd >= 0 && occ.contains_key(&key(p.at[0] + dir(fd)[0], p.at[1] + dir(fd)[1])) {
                                    port_blocked = true;
                                }
                            }
                        }
                        for list in all_out.values() {
                            for o in list {
                                let sd = side_index(&o.side);
                                if sd >= 0 && occ.contains_key(&key(o.at[0] + dir(sd)[0], o.at[1] + dir(sd)[1])) {
                                    port_blocked = true;
                                }
                            }
                        }
                        if port_blocked {
                            continue;
                        }
                        let out_obj: IndexMap<String, ProductPort> = products
                            .keys()
                            .map(|prod| {
                                let list = &all_out[prod];
                                let v = if list.len() == 1 {
                                    list[0].clone()
                                } else {
                                    ProductPort {
                                        rate: products[prod].rate,
                                        outlets: Some(list.clone()),
                                        ..list.first().cloned().unwrap_or_default()
                                    }
                                };
                                (prod.clone(), v)
                            })
                            .collect();
                        if !phase_rays_valid(&all_tiles, &all_items, &out_obj) {
                            continue;
                        }
                        if !link_power_grids(&mut all_tiles, &mut occ, &p_nodes, total_w, total_h) {
                            continue;
                        }
                        let node = p_nodes.first().map(|&n| [all_tiles[n].x, all_tiles[n].y]);
                        let phase = all_tiles.iter().any(|t| t.block == PHASE);
                        let cand = Lay {
                            tiles: all_tiles,
                            width: total_w,
                            height: total_h,
                            phase,
                            ports: fresh_ports(all_items, out_obj, node, all_powered),
                            ..Default::default()
                        };
                        consider_candidate(Some(consolidate(cand)), &mut overall_best);
                        break;
                    }
                }
            }
        }
    }

    // Stage-split hubs: when one hub fails or is large on multi-stage chains, split producers
    // (vault 0) and final consumers (vault 1), align them by D4 orientation and connect the
    // intermediate output straight into vault 1.
    if opts.combine
        && overall_best.as_ref().is_none_or(|b| b.area.unwrap_or(0) > 150)
        && !cx.interm_stages.is_empty()
        && !cx.final_stages.is_empty()
    {
        let p_st: Vec<&Stage> = (0..stages.len())
            .filter(|i| cx.interm_stages.contains(i))
            .map(|i| stages[i])
            .collect();
        let c_st: Vec<&Stage> = (0..stages.len())
            .filter(|i| cx.final_stages.contains(i))
            .map(|i| stages[i])
            .collect();
        let p_count = js::sum(p_st.iter().map(|s| s.count));
        let c_count = js::sum(c_st.iter().map(|s| s.count));
        if p_count <= 14.0 && c_count <= 14.0 {
            let group_raw = |list: &[&Stage]| -> Rates {
                let mut m = Rates::new();
                for s in list {
                    for (r, per) in &s.inputs {
                        *m.entry(r.clone()).or_insert(0.0) += per * s.run.unwrap_or(s.count);
                    }
                }
                m
            };
            let p_raw = group_raw(&p_st);
            let p_prods: IndexMap<String, FedProduct> = p_st
                .iter()
                .map(|s| {
                    let out = s.item_outputs.keys().next().unwrap().clone();
                    let demand = js::sum(
                        c_st.iter()
                            .map(|cs| cs.inputs.get(&out).copied().unwrap_or(0.0) * cs.run.unwrap_or(cs.count)),
                    );
                    (
                        out,
                        FedProduct {
                            rate: demand,
                            at_least: false,
                            kind: "item".into(),
                            naval: None,
                        },
                    )
                })
                .collect();
            let c_raw = group_raw(&c_st);
            let split_machines = |list: &[&Stage], tag: &str| -> Vec<MachineSpec> {
                let mut out = vec![];
                for (si, s) in list.iter().enumerate() {
                    let item_out = s.item_outputs.keys().next().cloned();
                    let mut i = 0.0;
                    while i < js::max2(0.0, s.count.trunc()) {
                        out.push(MachineSpec {
                            stage_key: format!("{}_{}{}", s.block, tag, si),
                            block: s.block.clone(),
                            s: s.size,
                            in_rate: js::sum(s.inputs.values().copied()) * (s.run.unwrap_or(s.count) / s.count),
                            item_out: item_out.clone(),
                            out_rate: item_out.as_ref().map_or(f64::NAN, |o| s.item_outputs[o]),
                            is_interm: false,
                            is_final: true,
                            power: s.power,
                        });
                        i += 1.0;
                    }
                }
                out
            };
            let p_lay0 = solve_cluster(&cx, &split_machines(&p_st, "p"), &p_raw, &p_prods, 6, 110, 7771.0);
            let c_lay0 = solve_cluster(&cx, &split_machines(&c_st, "c"), &c_raw, &products, 6, 110, 8882.0);
            if let (Some(p_lay0), Some(c_lay0), 1) = (&p_lay0, &c_lay0, p_st.len()) {
                let d4 = |lay: &Lay, r: i32, f: bool| {
                    let mut tl = transform_layout(lay, r, f);
                    if let Some(n) = tl
                        .tiles
                        .iter()
                        .find(|t| t.block == "power-node" || t.block == "power-node-large")
                    {
                        tl.ports.node = Some([n.x, n.y]);
                    }
                    tl
                };
                let inter_res = p_prods.keys().next().unwrap().clone();
                let mut split_cands: Vec<Lay> = vec![];
                // Try D4 transforms so the producer output faces east and the consumer inlet west.
                for pr in 0..4 {
                    for pf in [false, true] {
                        let p_lay = d4(p_lay0, pr, pf);
                        let Some(p_out) = p_lay.ports.products.get(&inter_res) else {
                            continue;
                        };
                        if p_out.outlets.is_some() || p_out.side != "east" {
                            continue;
                        }
                        for cr in 0..4 {
                            for cf in [false, true] {
                                let c_lay = d4(c_lay0, cr, cf);
                                let Some(c_in) = c_lay.ports.items.get(&inter_res).and_then(|v| v.first()) else {
                                    continue;
                                };
                                if c_lay.ports.items[&inter_res].len() != 1 || c_in.from != "west" {
                                    continue;
                                }
                                let need_phase = c_in.rate > BUS_MAX + 1e-9;
                                let br = if need_phase { PHASE } else { SERPULO_BRIDGE };
                                let max_d = if need_phase { 12 } else { 4 };
                                for gap_x in [0, 1, 2] {
                                    let ox = p_out.at[0] + 1 + gap_x - c_in.at[0];
                                    let oy = p_out.at[1] - c_in.at[1];
                                    let (min_x, min_y) = (0.min(ox), 0.min(oy));
                                    let total_w = p_lay.width.max(ox + c_lay.width) - min_x;
                                    let total_h = p_lay.height.max(oy + c_lay.height) - min_y;
                                    if total_w.max(total_h) > SCHEM_MAX {
                                        continue;
                                    }
                                    if ox < p_lay.width
                                        && ox + c_lay.width > 0
                                        && oy < p_lay.height
                                        && oy + c_lay.height > 0
                                    {
                                        continue;
                                    }
                                    let mut all_tiles: Vec<Tile> = vec![];
                                    let mut p_nodes: Vec<usize> = vec![];
                                    let (mut p_root, mut c_root, mut p_out_tile, mut c_in_tile) =
                                        (None, None, None, None);
                                    for t in &p_lay.tiles {
                                        all_tiles.push(moved_clone(t, t.x - min_x, t.y - min_y));
                                        let ci = all_tiles.len() - 1;
                                        if p_lay.ports.node.is_some_and(|n| t.x == n[0] && t.y == n[1]) {
                                            p_root = Some(ci);
                                        }
                                        if t.x == p_out.at[0] && t.y == p_out.at[1] {
                                            p_out_tile = Some(ci);
                                        }
                                    }
                                    for t in &c_lay.tiles {
                                        all_tiles.push(moved_clone(t, t.x + ox - min_x, t.y + oy - min_y));
                                        let ci = all_tiles.len() - 1;
                                        if c_lay.ports.node.is_some_and(|n| t.x == n[0] && t.y == n[1]) {
                                            c_root = Some(ci);
                                        }
                                        if t.x == c_in.at[0] && t.y == c_in.at[1] {
                                            c_in_tile = Some(ci);
                                        }
                                    }
                                    let (Some(pot), Some(cit)) = (p_out_tile, c_in_tile) else {
                                        continue;
                                    };
                                    let is_belt_in = all_tiles[cit].block == "conveyor"
                                        || all_tiles[cit].block == "titanium-conveyor";
                                    if gap_x == 0 && is_belt_in {
                                        // Flush one-tile belt handoff.
                                    } else {
                                        if is_belt_in {
                                            continue;
                                        }
                                        let dist = (all_tiles[cit].x - all_tiles[pot].x).abs()
                                            + (all_tiles[cit].y - all_tiles[pot].y).abs();
                                        if dist < 1 || dist > max_d {
                                            continue;
                                        }
                                        if all_tiles[pot].block != all_tiles[cit].block {
                                            if all_tiles[cit].point().is_some() || all_tiles[pot].block != br {
                                                continue;
                                            }
                                            all_tiles[cit].block = br.into();
                                        }
                                        let p =
                                            [all_tiles[cit].x - all_tiles[pot].x, all_tiles[cit].y - all_tiles[pot].y];
                                        all_tiles[pot].config = Some(point_config(p));
                                    }
                                    let mut occ = occ_of(&all_tiles);
                                    if let Some(r) = p_root {
                                        p_nodes.push(r);
                                    }
                                    if let Some(r) = c_root {
                                        p_nodes.push(r);
                                    }
                                    if !link_power_grids(&mut all_tiles, &mut occ, &p_nodes, total_w, total_h) {
                                        continue;
                                    }
                                    let mut items_merged: IndexMap<String, Vec<Port>> = IndexMap::new();
                                    for (r, ps) in &p_lay.ports.items {
                                        for p in ps {
                                            append(
                                                &mut items_merged,
                                                r.clone(),
                                                Port {
                                                    at: [p.at[0] - min_x, p.at[1] - min_y],
                                                    ..p.clone()
                                                },
                                            );
                                        }
                                    }
                                    for (r, ps) in &c_lay.ports.items {
                                        if *r != inter_res {
                                            for p in ps {
                                                append(
                                                    &mut items_merged,
                                                    r.clone(),
                                                    Port {
                                                        at: [p.at[0] + ox - min_x, p.at[1] + oy - min_y],
                                                        ..p.clone()
                                                    },
                                                );
                                            }
                                        }
                                    }
                                    let prods_merged: IndexMap<String, ProductPort> = c_lay
                                        .ports
                                        .products
                                        .iter()
                                        .map(|(k, p)| (k.clone(), shifted_product(p, ox - min_x, oy - min_y)))
                                        .collect();
                                    if !phase_rays_valid(&all_tiles, &items_merged, &prods_merged) {
                                        continue;
                                    }
                                    let node = p_nodes.first().map(|&n| [all_tiles[n].x, all_tiles[n].y]);
                                    let powered: Vec<Pt> = p_lay
                                        .ports
                                        .powered
                                        .iter()
                                        .map(|&[x, y]| [x - min_x, y - min_y])
                                        .chain(
                                            c_lay
                                                .ports
                                                .powered
                                                .iter()
                                                .map(|&[x, y]| [x + ox - min_x, y + oy - min_y]),
                                        )
                                        .collect();
                                    let phase = all_tiles.iter().any(|t| t.block == PHASE);
                                    split_cands.push(Lay {
                                        tiles: all_tiles,
                                        width: total_w,
                                        height: total_h,
                                        phase,
                                        ports: fresh_ports(items_merged, prods_merged, node, powered),
                                        ..Default::default()
                                    });
                                }
                            }
                        }
                    }
                }
                sort_by_key_stable(&mut split_cands, |a| (a.width * a.height) as f64);
                for sc in split_cands.into_iter().take(6) {
                    consider_candidate(Some(consolidate(sc)), &mut overall_best);
                }
            }
        }
    }

    let best = overall_best?;

    // With an internal water-extractor + pure-water cultivator, dock a compact wet panel flush
    // alongside the best layout and bridge its output into the vault.
    if let (Some(&cul_i), Some(&extr_i)) = (wet_cons.first(), wet_extr.first()) {
        return dock_wet_panel(
            &best,
            &raw_stages[cul_i],
            &raw_stages[extr_i],
            wet_out_res.as_deref().unwrap(),
            wet_out_rate,
            overdrive,
        );
    }
    Some(best)
}

/// The wet-panel tail of hubAnnealPack.
fn dock_wet_panel(
    best: &Lay,
    cul_stage: &Stage,
    extr_stage: &Stage,
    wet_out_res: &str,
    wet_out_rate: f64,
    overdrive: Option<&Overdrive>,
) -> Option<Lay> {
    let n_cul = cul_stage.count as i32;
    let n_extr = extr_stage.count as i32;
    let wet_blocks = n_cul + n_extr;
    let in_ports = best.ports.items.get(wet_out_res)?;
    let in_port = in_ports.first()?;
    if in_ports.len() != 1 {
        return None;
    }
    let need_phase_w = wet_out_rate > BUS_MAX + 1e-9;
    let tries: &[bool] = if need_phase_w { &[true] } else { &[false, true] };
    for &try_phase_br in tries {
        let w_bridge = if try_phase_br { PHASE } else { SERPULO_BRIDGE };
        let w_max_d = if try_phase_br { 12 } else { 4 };
        // Cultivators first along the top row, evenly spaced.
        let cols_w = (wet_blocks as f64 / 2.0).ceil() as i32;
        let two_row_w = wet_blocks > cols_w;
        // true = cultivator, false = extractor
        let mut kind_list = vec![false; wet_blocks as usize];
        if n_cul <= cols_w {
            let span_cols = if two_row_w {
                n_cul.max(wet_blocks - cols_w)
            } else {
                cols_w
            };
            for ci in 0..n_cul {
                let i = (cols_w - 1).min(((ci as f64 + 0.5) * span_cols as f64 / n_cul as f64).floor() as i32);
                kind_list[i as usize] = true;
            }
        } else {
            for ci in 0..n_cul {
                let i = (wet_blocks - 1).min(((ci as f64 + 0.5) * wet_blocks as f64 / n_cul as f64).floor() as i32);
                kind_list[i as usize] = true;
            }
        }
        let need_corr = two_row_w && !try_phase_br && n_cul > cols_w;
        let panel_w = cols_w * 2 + if need_corr { 1 } else { 0 };
        let spine_y = if two_row_w { 3 } else { 0 };
        let mut w_tiles: Vec<Tile> = vec![];
        let mut w_consumers: Vec<usize> = vec![];
        let mut slots: Vec<Pt> = vec![];
        for i in 0..cols_w {
            slots.push([i * 2, if two_row_w { 4 } else { 1 }]);
        }
        if two_row_w {
            for i in 0..(wet_blocks - cols_w) {
                slots.push([i * 2, 1]);
            }
        }
        let mut cul_coords: Vec<Pt> = vec![];
        for (idx, &is_cul) in kind_list.iter().enumerate() {
            let [bx, by] = slots[idx];
            let st = if is_cul { cul_stage } else { extr_stage };
            w_tiles.push(Tile::new(st.block.clone(), bx, by, 0, 2));
            w_consumers.push(w_tiles.len() - 1);
            if is_cul {
                cul_coords.push([bx, by]);
            }
        }
        let min_spine_x = slots.iter().map(|s| s[0]).min().unwrap();
        let max_spine_x = slots.iter().map(|s| s[0]).max().unwrap() + 1;
        for sx in min_spine_x..=max_spine_x {
            w_tiles.push(Tile::new("liquid-router", sx, spine_y, 0, 1));
        }
        let mut panel_h = if two_row_w { 7 } else { 4 };
        let Some(in_tile) = best
            .tiles
            .iter()
            .position(|t| t.x == in_port.at[0] && t.y == in_port.at[1])
        else {
            continue;
        };
        let f_dir = side_index(&in_port.from);
        let [fdx, fdy] = dir(f_dir);
        // External dry port cells that must stay clear when docking the wet panel.
        let mut dry_ext_cells: Vec<Pt> = vec![];
        for (r, ps) in &best.ports.items {
            if r != wet_out_res {
                for p in ps {
                    let fd = side_index(&p.from);
                    if fd >= 0 {
                        dry_ext_cells.push([p.at[0] + dir(fd)[0], p.at[1] + dir(fd)[1]]);
                    }
                }
            }
        }
        for p in best.ports.products.values() {
            for o in p.outlets_or_self() {
                let sd = side_index(&o.side);
                if sd >= 0 {
                    dry_ext_cells.push([o.at[0] + dir(sd)[0], o.at[1] + dir(sd)[1]]);
                }
            }
        }
        let side_blocked = |wx: i32, wy: i32, w_sz: i32, ox0: i32, oy0: i32| {
            dry_ext_cells
                .iter()
                .any(|&[ex, ey]| ex >= ox0 + wx && ex < ox0 + wx + w_sz && ey >= oy0 + wy && ey < oy0 + wy + w_sz)
        };
        let base_ox0 = if fdx == -1 {
            -panel_w - 1
        } else if fdx == 1 {
            best.width + 1
        } else {
            0
        };
        let base_oy0 = if fdy == -1 {
            -panel_h - 1
        } else if fdy == 1 {
            best.height + 1
        } else {
            in_port.at[1] - 1
        };
        let mut all_w_nodes: Vec<usize> = vec![];
        let mut uncov_w: Vec<usize> = w_consumers.clone();
        if panel_w <= 14 && w_consumers.len() <= 13 && !side_blocked(panel_w, 0, 2, base_ox0, base_oy0) {
            let links = w_consumers
                .iter()
                .map(|&c| [w_tiles[c].x - panel_w, w_tiles[c].y])
                .collect();
            let mut nd = Tile::new("power-node-large", panel_w, 0, 0, 2);
            nd.config = Some(links_config(links));
            w_tiles.push(nd);
            all_w_nodes.push(w_tiles.len() - 1);
            uncov_w.clear();
        } else {
            let base_x = 0.max(panel_w / 2 - if w_consumers.len() > 11 { 2 } else { 1 });
            let mut p_round = 0;
            while p_round < 3 && !uncov_w.is_empty() {
                let (px, py) = (base_x + p_round * 2, panel_h);
                p_round += 1;
                let hits: Vec<usize> = uncov_w
                    .iter()
                    .copied()
                    .filter(|&c| {
                        let t = &w_tiles[c];
                        hyp(
                            t.x as f64 + 0.5 - (px as f64 + 0.5),
                            t.y as f64 + 0.5 - (py as f64 + 0.5),
                        ) <= 14.5
                    })
                    .take(11)
                    .collect();
                if hits.is_empty() {
                    continue;
                }
                let mut nd = Tile::new("power-node-large", px, py, 0, 2);
                nd.config = Some(links_config(
                    hits.iter().map(|&c| [w_tiles[c].x - px, w_tiles[c].y - py]).collect(),
                ));
                if let Some(&prev) = all_w_nodes.last() {
                    let (qx, qy) = (w_tiles[prev].x, w_tiles[prev].y);
                    push_links(&mut w_tiles[prev], [px - qx, py - qy]);
                    push_links(&mut nd, [qx - px, qy - py]);
                }
                w_tiles.push(nd);
                all_w_nodes.push(w_tiles.len() - 1);
                uncov_w.retain(|c| !hits.contains(c));
            }
            if !all_w_nodes.is_empty() {
                panel_h += 2;
            }
        }
        if !uncov_w.is_empty() || all_w_nodes.is_empty() {
            continue;
        }
        let w_actual_w = w_tiles.iter().map(|t| t.x + t.size).max().unwrap().max(panel_w);
        let dock_ox = if fdx == -1 {
            -w_actual_w - 1
        } else if fdx == 1 {
            best.width + 1
        } else {
            0
        };
        let dock_oy = if fdy == -1 {
            -panel_h - 1
        } else if fdy == 1 {
            best.height + 1
        } else {
            in_port.at[1] - 1
        };
        if all_w_nodes
            .iter()
            .any(|&n| side_blocked(w_tiles[n].x, w_tiles[n].y, 2, dock_ox, dock_oy))
        {
            continue;
        }
        let (min_x, min_y) = (0.min(dock_ox), 0.min(dock_oy));
        let total_w = best.width.max(dock_ox + w_actual_w) - min_x;
        let total_h = best.height.max(dock_oy + panel_h) - min_y;
        if total_w.max(total_h) > SCHEM_MAX {
            continue;
        }
        let mut merged: Vec<Tile> = vec![];
        let mut p_nodes: Vec<usize> = vec![];
        let mut dry_set: HashSet<usize> = HashSet::new();
        let mut in_target = 0;
        let mut dry_root = None;
        for (ti, t) in best.tiles.iter().enumerate() {
            merged.push(moved_clone(t, t.x - min_x, t.y - min_y));
            let c = merged.len() - 1;
            if ti != in_tile && t.block != "vault" && t.block != "container" && !t.block.contains("power-node") {
                dry_set.insert(c);
            }
            if ti == in_tile {
                in_target = c;
            }
            if best.ports.node.is_some_and(|n| t.x == n[0] && t.y == n[1]) {
                dry_root = Some(c);
            }
        }
        for (wi, t) in w_tiles.iter().enumerate() {
            merged.push(moved_clone(t, t.x + dock_ox - min_x, t.y + dock_oy - min_y));
            if wi == all_w_nodes[0] {
                p_nodes.push(merged.len() - 1);
            }
        }
        if let Some(r) = dry_root {
            p_nodes.insert(0, r);
        }
        let mut occ = occ_of(&merged);
        let dry_ext_merged: HashSet<String> = dry_ext_cells
            .iter()
            .map(|&[ex, ey]| key(ex - min_x, ey - min_y))
            .collect();
        let wet_bridge_free = |occ: &HashMap<String, usize>, x: i32, y: i32| {
            if occ.contains_key(&key(x, y)) || dry_ext_merged.contains(&key(x, y)) {
                return false;
            }
            // No wet relay bridges next to dry crafters/unloaders/bridges (item contamination).
            !DIRS
                .iter()
                .any(|&[dx, dy]| occ.get(&key(x + dx, y + dy)).is_some_and(|b| dry_set.contains(b)))
        };
        let mut ok_w = true;
        if merged[in_target].block != w_bridge {
            let b = merged[in_target].block.clone();
            if b == "conveyor" || b == "titanium-conveyor" {
                let (ix, iy) = (merged[in_target].x, merged[in_target].y);
                let touch_vault = DIRS.iter().any(|&[dx, dy]| {
                    occ.get(&key(ix + dx, iy + dy))
                        .is_some_and(|&t| merged[t].block == "vault" || merged[t].block == "container")
                });
                if !touch_vault {
                    ok_w = false;
                } else {
                    merged[in_target].block = w_bridge.into();
                }
            } else if merged[in_target].point().is_some() && w_bridge == SERPULO_BRIDGE {
                ok_w = false;
            } else {
                merged[in_target].block = w_bridge.into();
            }
        }
        if !ok_w {
            continue;
        }
        let new_bridge = |x: i32, y: i32| {
            let mut t = Tile::new(w_bridge, x, y, 0, 1);
            tag_rate(&mut t, Some(wet_out_rate));
            t
        };
        let set_point = |merged: &mut Vec<Tile>, from: usize, tx: i32, ty: i32| {
            let (fx, fy) = (merged[from].x, merged[from].y);
            merged[from].config = Some(point_config([tx - fx, ty - fy]));
        };
        // BFS over bridge hops from `start` to (gx, gy); the chain of cells from start (exclusive
        // of the goal), or None.
        let bfs = |occ: &HashMap<String, usize>, start: Pt, goal: Pt| -> Option<Vec<Pt>> {
            struct Q {
                x: i32,
                y: i32,
                prev: Option<usize>,
                hops: i32,
            }
            let mut q = vec![Q {
                x: start[0],
                y: start[1],
                prev: None,
                hops: 0,
            }];
            let mut seen: HashSet<String> = HashSet::new();
            seen.insert(key(start[0], start[1]));
            let mut qi = 0;
            while qi < q.len() {
                let (cx, cy, chops) = (q[qi].x, q[qi].y, q[qi].hops);
                if chops < 5 {
                    for [dx, dy] in DIRS {
                        let mut d = w_max_d;
                        while d >= 1 {
                            let (nx, ny) = (cx + dx * d, cy + dy * d);
                            d -= 1;
                            if nx == goal[0] && ny == goal[1] {
                                let mut path = vec![];
                                let mut p = Some(qi);
                                while let Some(pi) = p {
                                    path.push([q[pi].x, q[pi].y]);
                                    p = q[pi].prev;
                                }
                                path.reverse();
                                return Some(path);
                            }
                            if nx < 0
                                || ny < 0
                                || nx >= total_w
                                || ny >= total_h
                                || !wet_bridge_free(occ, nx, ny)
                                || seen.contains(&key(nx, ny))
                            {
                                continue;
                            }
                            seen.insert(key(nx, ny));
                            q.push(Q {
                                x: nx,
                                y: ny,
                                prev: Some(qi),
                                hops: chops + 1,
                            });
                        }
                    }
                }
                qi += 1;
            }
            None
        };
        let mut prev_col: Option<usize> = None;
        for &[ccx, ccy] in &cul_coords {
            let (ax, ay) = (ccx + dock_ox - min_x, ccy + dock_oy - min_y);
            let cand_y = if ay >= spine_y + dock_oy - min_y {
                ay + 2
            } else {
                ay - 1
            };
            if cand_y < 0 || cand_y >= total_h || !wet_bridge_free(&occ, ax, cand_y) {
                ok_w = false;
                break;
            }
            merged.push(new_bridge(ax, cand_y));
            let bt = merged.len() - 1;
            occ.insert(key(ax, cand_y), bt);
            // JS quirk: a wet phase bridge is linked on the panel node `allWNodes[0]`, i.e. the
            // pre-merge original whose links were already copied, so the link never reaches the
            // result.
            if let Some(pc) = prev_col {
                let (pcx, pcy) = (merged[pc].x, merged[pc].y);
                if (ax - pcx).abs() + (cand_y - pcy).abs() <= w_max_d && (ax == pcx || cand_y == pcy) {
                    set_point(&mut merged, pc, ax, cand_y);
                } else {
                    let Some(path) = bfs(&occ, [pcx, pcy], [ax, cand_y]) else {
                        ok_w = false;
                        break;
                    };
                    let mut p_prev = pc;
                    for &[sx, sy] in path.iter().skip(1) {
                        merged.push(new_bridge(sx, sy));
                        let rt = merged.len() - 1;
                        set_point(&mut merged, p_prev, sx, sy);
                        occ.insert(key(sx, sy), rt);
                        p_prev = rt;
                    }
                    set_point(&mut merged, p_prev, ax, cand_y);
                }
            }
            prev_col = Some(bt);
        }
        if !ok_w {
            continue;
        }
        if let Some(pc) = prev_col {
            let (tx, ty) = (merged[in_target].x, merged[in_target].y);
            let Some(path) = bfs(&occ, [merged[pc].x, merged[pc].y], [tx, ty]) else {
                continue;
            };
            let mut p_prev = pc;
            for &[sx, sy] in path.iter().skip(1) {
                merged.push(new_bridge(sx, sy));
                let rt = merged.len() - 1;
                set_point(&mut merged, p_prev, sx, sy);
                occ.insert(key(sx, sy), rt);
                p_prev = rt;
            }
            set_point(&mut merged, p_prev, tx, ty);
        }
        if !link_power_grids(&mut merged, &mut occ, &p_nodes, total_w, total_h) {
            continue;
        }
        // Connect any wet phase conveyors to a power node in range with free capacity.
        let wet_phases: Vec<usize> = (0..merged.len())
            .filter(|&i| {
                let t = &merged[i];
                t.block == PHASE
                    && !merged.iter().any(|n| {
                        n.block.contains("power-node")
                            && n.links()
                                .is_some_and(|ls| ls.iter().any(|&[dx, dy]| n.x + dx == t.x && n.y + dy == t.y))
                    })
            })
            .collect();
        let mut ph_pwr_ok = true;
        for wp in wet_phases {
            let (wx, wy) = (merged[wp].x, merged[wp].y);
            let host = (0..merged.len()).find(|&n| {
                let t = &merged[n];
                if !t.block.contains("power-node") {
                    return false;
                }
                let large = t.block == "power-node-large";
                let (max_n, rad) = if large { (14, 14.8) } else { (9, 5.8) };
                t.links().map_or(0, Vec::len) < max_n && hypi(wx - t.x, wy - t.y) <= rad
            });
            let Some(h) = host else {
                ph_pwr_ok = false;
                break;
            };
            let (hx, hy) = (merged[h].x, merged[h].y);
            push_links(&mut merged[h], [wx - hx, wy - hy]);
        }
        if !ph_pwr_ok {
            continue;
        }
        let mut items_w: IndexMap<String, Vec<Port>> = IndexMap::new();
        for (r, ps) in &best.ports.items {
            if r != wet_out_res {
                for p in ps {
                    append(
                        &mut items_w,
                        r.clone(),
                        Port {
                            at: [p.at[0] - min_x, p.at[1] - min_y],
                            ..p.clone()
                        },
                    );
                }
            }
        }
        let prods_w: IndexMap<String, ProductPort> = best
            .ports
            .products
            .iter()
            .map(|(k, p)| (k.clone(), shifted_product(p, -min_x, -min_y)))
            .collect();
        if !phase_rays_valid(&merged, &items_w, &prods_w) {
            continue;
        }
        let mut od_w: Option<OverdrivePorts> = None;
        if let Some(bod) = &best.ports.overdrive {
            let od = overdrive.expect("overdrive ports imply the overdrive option");
            let od_at: Vec<Pt> = bod.at.iter().map(|&[x, y]| [x - min_x, y - min_y]).collect();
            let od_off = (od.size - 1) as f64 / 2.0 - lo(od.size) as f64;
            let wet_pts: Vec<Pt> = w_consumers
                .iter()
                .map(|&c| [w_tiles[c].x + dock_ox - min_x, w_tiles[c].y + dock_oy - min_y])
                .collect();
            if !wet_pts.iter().all(|&[wx, wy]| {
                od_at.iter().any(|&[ox, oy]| {
                    hyp(
                        ox as f64 + od_off - (wx as f64 + 0.5),
                        oy as f64 + od_off - (wy as f64 + 0.5),
                    ) <= od.range - 0.25
                })
            }) {
                continue;
            }
            od_w = Some(OverdrivePorts {
                at: od_at,
                feeds: bod
                    .feeds
                    .iter()
                    .map(|fs| fs.iter().map(|&[x, y]| [x - min_x, y - min_y]).collect())
                    .collect(),
                targets: bod
                    .targets
                    .iter()
                    .map(|&[x, y]| [x - min_x, y - min_y])
                    .chain(wet_pts.iter().copied())
                    .collect(),
                ..bod.clone()
            });
        }
        let node = p_nodes.first().map(|&n| [merged[n].x, merged[n].y]);
        let powered: Vec<Pt> = best
            .ports
            .powered
            .iter()
            .map(|&[x, y]| [x - min_x, y - min_y])
            .chain(
                w_consumers
                    .iter()
                    .map(|&c| [w_tiles[c].x + dock_ox - min_x, w_tiles[c].y + dock_oy - min_y]),
            )
            .collect();
        let phase = merged.iter().any(|t| t.block == PHASE);
        let mut ports = fresh_ports(items_w, prods_w, node, powered);
        ports.overdrive = od_w;
        return Some(Lay {
            tiles: merged,
            width: total_w,
            height: total_h,
            phase,
            ports,
            ..Default::default()
        });
    }
    None
}

// --- port-check adapters -----------------------------------------------------------------------

pub fn check_hub_anneal_pack(args: &[Value]) -> Result<Outcome, String> {
    let fed: Fed = arg(args, 0)?;
    let opts: HubOpts = arg_or_default(args, 1)?;
    let out = hub_anneal_pack(&fed, &opts);
    Ok(Outcome::value(out.as_ref().map_or_else(undefined, encode)))
}
