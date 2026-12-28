// Exhaustive search for the smallest print running k smelters under the new
// multi-port rules. See REPORT.md for the rules, the prunes and what each assumes.
use crate::layout::*;
use crate::sim::{self, Item};
use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Mutex;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum C {
    S(u8), // smelter index
    E,     // empty
    N,     // node
    B(u8), // belt facing 0 E, 1 N, 2 W, 3 S
}

#[derive(Clone, Debug)]
pub struct Design {
    pub w: i32,
    pub h: i32,
    pub smelters: Vec<(i32, i32)>,
    pub cells: Vec<C>,
}

impl Design {
    pub fn at(&self, x: i32, y: i32) -> Option<C> {
        if x < 0 || y < 0 || x >= self.w || y >= self.h { None } else { Some(self.cells[(y * self.w + x) as usize]) }
    }
    fn inside(&self, x: i32, y: i32) -> bool {
        x >= 0 && y >= 0 && x < self.w && y < self.h
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Next {
    Sink,
    Smelter(u8),
    Belt(usize),
    Wall,
}

pub struct Analysis {
    belts: Vec<usize>,           // cell ids of belts, row-major
    root: HashMap<usize, Next>,  // Sink or Smelter
    depth: HashMap<usize, u32>,  // distance to root
    pairs: Vec<Vec<(usize, usize)>>, // per smelter: possible (inlet, inlet) pairs
    sides: HashMap<usize, Vec<bool>>, // feed options per edge belt: false = from behind
}

fn next_of(d: &Design, c: usize) -> Next {
    let (x, y) = ((c as i32) % d.w, (c as i32) / d.w);
    let r = match d.cells[c] {
        C::B(r) => r as usize,
        _ => unreachable!(),
    };
    let (fx, fy) = (x + DX[r], y + DY[r]);
    match d.at(fx, fy) {
        None => Next::Sink,
        Some(C::S(j)) => Next::Smelter(j),
        Some(C::B(r2)) => {
            if (r2 as usize + 2) % 4 == r { Next::Wall } else { Next::Belt((fy * d.w + fx) as usize) }
        }
        _ => Next::Wall,
    }
}

// Exits a smelter offers silicon to: adjacent belts not facing it.
fn smelter_exits(d: &Design, j: usize) -> Vec<usize> {
    let (sx, sy) = d.smelters[j];
    let mut v = vec![];
    for y in sy - 1..=sy + 2 {
        for x in sx - 1..=sx + 2 {
            if let Some(dir) = touch(sx, sy, x, y) {
                if let Some(C::B(r)) = d.at(x, y) {
                    if (dir + 2) % 4 != r {
                        v.push((y * d.w + x) as usize);
                    }
                }
            }
        }
    }
    v
}

pub fn analyse(d: &Design, k: usize) -> Option<Analysis> {
    let n = d.cells.len();
    let belts: Vec<usize> = (0..n).filter(|&c| matches!(d.cells[c], C::B(_))).collect();
    let mut nxt = HashMap::new();
    let mut preds: HashMap<usize, Vec<usize>> = HashMap::new();
    for &b in &belts {
        let x = next_of(d, b);
        if x == Next::Wall {
            return None; // A2
        }
        if let Next::Belt(t) = x {
            preds.entry(t).or_default().push(b);
        }
        nxt.insert(b, x);
    }
    // Roots; cycles are rejected (A2).
    let mut root = HashMap::new();
    let mut depth = HashMap::new();
    for &b in &belts {
        let mut cur = b;
        let mut steps = 0u32;
        loop {
            match nxt[&cur] {
                Next::Belt(t) => {
                    cur = t;
                    steps += 1;
                    if steps as usize > belts.len() {
                        return None;
                    }
                }
                r => {
                    root.insert(b, r);
                    depth.insert(b, steps);
                    break;
                }
            }
        }
    }
    // Silicon trees: every belt must be able to get items (else removable: dominated).
    let mut fed: Vec<bool> = vec![false; n];
    let mut exits_to_sink = vec![false; k];
    for j in 0..k {
        for e in smelter_exits(d, j) {
            fed[e] = true;
            if root[&e] == Next::Sink {
                exits_to_sink[j] = true;
            }
        }
    }
    if exits_to_sink.iter().any(|x| !x) {
        return None; // each smelter needs an exit that reaches an outlet
    }
    if std::env::var("BANKS_CLEAN").is_ok() {
        // Clean: no smelter can offer silicon to a belt that leads to a smelter.
        for j in 0..k {
            for e in smelter_exits(d, j) {
                if root[&e] != Next::Sink {
                    return None;
                }
            }
        }
    }
    // propagate fed downstream in silicon trees
    let mut order: Vec<usize> = belts.iter().copied().filter(|b| root[b] == Next::Sink).collect();
    order.sort_by_key(|b| std::cmp::Reverse(depth[b]));
    for &b in &order {
        if fed[b] {
            if let Next::Belt(t) = nxt[&b] {
                fed[t] = true;
            }
        }
    }
    if order.iter().any(|b| !fed[*b]) {
        return None;
    }
    // Feed sides of edge belts.
    let mut sides: HashMap<usize, Vec<bool>> = HashMap::new();
    for &b in &belts {
        let (x, y) = ((b as i32) % d.w, (b as i32) / d.w);
        let r = match d.cells[b] {
            C::B(r) => r as usize,
            _ => 0,
        };
        let mut v = vec![];
        if !d.inside(x - DX[r], y - DY[r]) {
            v.push(false);
        }
        let (l, rr) = ((r + 1) % 4, (r + 3) % 4);
        if !d.inside(x + DX[l], y + DY[l]) || !d.inside(x + DX[rr], y + DY[rr]) {
            v.push(true);
        }
        if !v.is_empty() {
            sides.insert(b, v);
        }
    }
    // Input forests: exactly two inlets per smelter covering every belt (A1, A4).
    let mut pairs = vec![];
    for j in 0..k {
        let forest: Vec<usize> = belts.iter().copied().filter(|b| root[b] == Next::Smelter(j as u8)).collect();
        if forest.is_empty() {
            return None;
        }
        let leaves: Vec<usize> = forest.iter().copied().filter(|b| preds.get(b).map_or(true, |p| p.is_empty())).collect();
        if leaves.len() > 2 || leaves.iter().any(|l| !sides.contains_key(l)) {
            return None;
        }
        let mut p = vec![];
        if leaves.len() == 2 {
            p.push((leaves[0], leaves[1]));
        } else {
            for &o in &forest {
                if o != leaves[0] && sides.contains_key(&o) {
                    p.push((leaves[0], o));
                }
            }
        }
        if p.is_empty() {
            return None;
        }
        pairs.push(p);
    }
    Some(Analysis { belts, root, depth, pairs, sides })
}

// ---- Power ----
// Graph over nodes and smelters. Free edges: a node touching a smelter or a node.
// Laser edges: in range, each takes a slot on the node (on both nodes for node-node).
// The grid takes one slot on one node. At most 10 slots.
pub struct Power {
    pub links: HashMap<usize, Vec<(i32, i32)>>, // node cell -> linked positions (smelter origins, node tiles)
    pub grid: usize,
}

pub fn power(d: &Design, k: usize) -> Option<Power> {
    let nodes: Vec<usize> = (0..d.cells.len()).filter(|&c| d.cells[c] == C::N).collect();
    if nodes.is_empty() {
        return None;
    }
    let nn = nodes.len();
    // vertices: 0..nn nodes, nn..nn+k smelters
    let pos = |c: usize| ((c as i32) % d.w, (c as i32) / d.w);
    let mut free: Vec<Vec<usize>> = vec![vec![]; nn + k];
    let mut laser: Vec<Vec<usize>> = vec![vec![]; nn + k];
    for a in 0..nn {
        let (ax, ay) = pos(nodes[a]);
        for j in 0..k {
            let (sx, sy) = d.smelters[j];
            if touch(sx, sy, ax, ay).is_some() {
                free[a].push(nn + j);
                free[nn + j].push(a);
            } else if in_range(ax, ay, sx, sy, 2) {
                laser[a].push(nn + j);
                laser[nn + j].push(a);
            }
        }
        for b in 0..nn {
            if a == b {
                continue;
            }
            let (bx, by) = pos(nodes[b]);
            if (ax - bx).abs() + (ay - by).abs() == 1 {
                free[a].push(b);
            } else if in_range(ax, ay, bx, by, 1) {
                laser[a].push(b);
            }
        }
    }
    for g in 0..nn {
        // 0-1 BFS spanning tree from g.
        let mut seen = vec![false; nn + k];
        let mut slots = vec![0u32; nn];
        slots[g] = 1;
        let mut links: HashMap<usize, Vec<(i32, i32)>> = HashMap::new();
        let mut dq = std::collections::VecDeque::new();
        dq.push_back(g);
        seen[g] = true;
        let mut ok = true;
        while let Some(v) = dq.pop_front() {
            for &u in &free[v] {
                if !seen[u] {
                    seen[u] = true;
                    dq.push_front(u);
                }
            }
            for &u in &laser[v] {
                if seen[u] {
                    continue;
                }
                // the link is made by a node: v if v is a node, else u must be a node
                let (maker, other) = if v < nn { (v, u) } else { (u, v) };
                if maker >= nn {
                    continue;
                }
                if slots[maker] >= 10 || (other < nn && slots[other] >= 10) {
                    continue;
                }
                slots[maker] += 1;
                let target = if other < nn { pos(nodes[other]) } else { d.smelters[other - nn] };
                links.entry(nodes[maker]).or_default().push(target);
                if other < nn {
                    slots[other] += 1;
                    links.entry(nodes[other]).or_default().push(pos(nodes[maker]));
                }
                seen[u] = true;
                dq.push_back(u);
            }
        }
        for j in 0..k {
            if !seen[nn + j] {
                ok = false;
            }
        }
        if ok {
            return Some(Power { links, grid: nodes[g] });
        }
    }
    None
}

// ---- Simulation ----
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Order {
    RowMajor,
    Reverse,
    Downstream,
    Upstream,
}
pub const ORDERS: [Order; 4] = [Order::RowMajor, Order::Reverse, Order::Downstream, Order::Upstream];

#[derive(Clone, Debug)]
pub struct Choice {
    pub fast: Vec<bool>,                // per belt (Analysis.belts order)
    pub inlets: Vec<(usize, Item, bool)>, // cell, item, side feed
    pub order: Order,
}

pub fn tiles_of(d: &Design, a: &Analysis, ch: &Choice, p: &Power) -> (Vec<Tile>, Vec<Inlet>, Vec<bool>) {
    let mut tiles = vec![];
    let mut sm: Vec<usize> = (0..d.smelters.len()).collect();
    sm.sort_by_key(|&j| (d.smelters[j].1, d.smelters[j].0));
    for &j in &sm {
        let (x, y) = d.smelters[j];
        tiles.push(Tile { block: Block::Smelter, x, y, rot: 0, links: vec![] });
    }
    let mut bs: Vec<(usize, bool)> = a.belts.iter().copied().zip(ch.fast.iter().copied()).collect();
    match ch.order {
        Order::RowMajor => {}
        Order::Reverse => bs.reverse(),
        Order::Downstream => bs.sort_by_key(|(b, _)| a.depth[b]),
        Order::Upstream => bs.sort_by_key(|(b, _)| std::cmp::Reverse(a.depth[b])),
    }
    let mut index = HashMap::new();
    for (b, f) in bs {
        let r = match d.cells[b] {
            C::B(r) => r,
            _ => 0,
        };
        index.insert(b, tiles.len());
        tiles.push(Tile { block: if f { Block::Titanium } else { Block::Conveyor }, x: (b as i32) % d.w, y: (b as i32) / d.w, rot: r, links: vec![] });
    }
    let mut nodes: Vec<usize> = (0..d.cells.len()).filter(|&c| d.cells[c] == C::N).collect();
    nodes.sort();
    for c in nodes {
        tiles.push(Tile { block: Block::Node, x: (c as i32) % d.w, y: (c as i32) / d.w, rot: 0, links: p.links.get(&c).cloned().unwrap_or_default() });
    }
    let inlets = ch.inlets.iter().map(|&(c, item, side)| Inlet { tile: index[&c], item, side }).collect();
    let powered = tiles.iter().map(|t| t.block == Block::Smelter).collect();
    (tiles, inlets, powered)
}

#[derive(Clone, Debug)]
pub struct Verdict {
    pub works: bool,
    pub start: u32,
    pub period: u32,
    pub silicon: u64, // per period
    pub first: u32,   // tick of the first silicon
    pub fault: Option<u32>,
}

pub static SIMS: AtomicU64 = AtomicU64::new(0);

pub fn simulate(tiles: &[Tile], inlets: &[Inlet], powered: &[bool], k: usize, max: u32) -> Verdict {
    SIMS.fetch_add(1, Ordering::Relaxed);
    let (m, mut st) = new_machine(tiles, inlets, powered, Timing::Nominal);
    let mut seen: HashMap<sim::State, u32> = HashMap::new();
    let mut total: Vec<u64> = vec![0];
    let mut first = 0;
    for t in 1..=max {
        let r = sim::tick(&m, &mut st);
        if st.fault {
            return Verdict { works: false, start: 0, period: 0, silicon: 0, first, fault: Some(t) };
        }
        if r.silicon > 0 && first == 0 {
            first = t;
        }
        total.push(total[t as usize - 1] + r.silicon as u64);
        // Feeds repeat every 40 ticks and the unloading clock every 5, so a
        // state can only recur after a multiple of 40 ticks: sampling those suffices.
        if t % 40 == 0 {
            if let Some(&t0) = seen.get(&st) {
                let period = t - t0;
                let silicon = total[t as usize] - total[t0 as usize];
                let works = silicon * 40 == (period as u64) * (k as u64);
                return Verdict { works, start: t0, period, silicon, first, fault: None };
            }
            seen.insert(st.clone(), t);
        }
    }
    Verdict { works: false, start: 0, period: 0, silicon: 0, first, fault: None }
}

// All feed/item/order choices for one speed assignment; first that works.
fn try_speeds(d: &Design, a: &Analysis, p: &Power, k: usize, fast: &[bool], all_orders: bool) -> Option<(Choice, Verdict)> {
    // inlet pair choices per smelter x item swap x sides
    let mut combos: Vec<Vec<(usize, Item, bool)>> = vec![vec![]];
    for j in 0..k {
        let mut next = vec![];
        for c in &combos {
            for &(u, v) in &a.pairs[j] {
                for (cu, cv) in [(Item::Coal, Item::Sand), (Item::Sand, Item::Coal)] {
                    for &su in &a.sides[&u] {
                        for &sv in &a.sides[&v] {
                            let mut c2 = c.clone();
                            c2.push((u, cu, su));
                            c2.push((v, cv, sv));
                            next.push(c2);
                        }
                    }
                }
            }
        }
        combos = next;
    }
    let orders: &[Order] = if all_orders { &ORDERS } else { &ORDERS[..1] };
    for &o in orders {
        for c in &combos {
            let ch = Choice { fast: fast.to_vec(), inlets: c.clone(), order: o };
            let (tiles, inlets, powered) = tiles_of(d, a, &ch, p);
            let v = simulate(&tiles, &inlets, &powered, k, 4000);
            if v.works {
                return Some((ch, v));
            }
        }
    }
    None
}

pub struct Found {
    pub design: Design,
    pub choice: Choice,
    pub verdict: Verdict,
    pub cost: u32,
    pub power: Power,
}

fn cost_of(d: &Design, fast: &[bool]) -> u32 {
    let nodes = d.cells.iter().filter(|c| **c == C::N).count() as u32;
    55 * d.smelters.len() as u32 + 8 * nodes + fast.iter().map(|&f| if f { 3 } else { 1 }).sum::<u32>()
}

// The cheapest working speed assignment of one structure, by cost.
fn best_of_structure(d: &Design, a: &Analysis, p: &Power, k: usize, budget: u32, best: &AtomicU64, quick: bool) -> (Option<Found>, bool) {
    let b = a.belts.len();
    let mut exhausted = true;
    let base = cost_of(d, &vec![false; b]) as u64;
    for ti in 0..=b {
        if base + 2 * ti as u64 > best.load(Ordering::Relaxed) {
            break;
        }
        if quick && ti != 0 && ti != b {
            continue;
        }
        // all masks with ti titanium belts
        let mut found = None;
        let mut tried = 0u32;
        let mut mask: u64 = if ti == 0 { 0 } else { (1u64 << ti) - 1 };
        loop {
            if mask >> b != 0 {
                break;
            }
            tried += 1;
            if tried > budget {
                exhausted = false;
                break;
            }
            let fast: Vec<bool> = (0..b).map(|i| mask >> i & 1 == 1).collect();
            if let Some((ch, v)) = try_speeds(d, a, p, k, &fast, true) {
                found = Some(Found { design: d.clone(), cost: cost_of(d, &fast), choice: ch, verdict: v, power: Power { links: p.links.clone(), grid: p.grid } });
                break;
            }
            if ti == 0 {
                break;
            }
            // next mask with same popcount
            let c = mask & mask.wrapping_neg();
            let r = mask + c;
            mask = (((r ^ mask) >> 2) / c) | r;
        }
        if found.is_some() {
            return (found, exhausted);
        }
    }
    (None, exhausted)
}

// ---- Enumeration ----
pub struct Stats {
    pub structures: AtomicU64,
    pub undecided: AtomicU64,
}

fn placements(w: i32, h: i32, k: usize) -> Vec<Vec<(i32, i32)>> {
    let spots: Vec<(i32, i32)> = (0..h - 1).flat_map(|y| (0..w - 1).map(move |x| (x, y))).collect();
    let mut out = vec![];
    fn rec(spots: &[(i32, i32)], from: usize, k: usize, cur: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if cur.len() == k {
            out.push(cur.clone());
            return;
        }
        for i in from..spots.len() {
            let (x, y) = spots[i];
            if cur.iter().all(|&(a, b)| (a - x).abs() >= 2 || (b - y).abs() >= 2) {
                cur.push((x, y));
                rec(spots, i + 1, k, cur, out);
                cur.pop();
            }
        }
    }
    rec(&spots, 0, k, &mut vec![], &mut out);
    out
}

struct Ctx<'a> {
    k: usize,
    d: Design,
    free: Vec<usize>,
    belts: usize,
    nodes: usize,
    out: &'a Mutex<Vec<Found>>,
    best_cost: &'a AtomicU64,
    stats: &'a Stats,
    budget: u32,
    structural_only: bool,
    quick: bool,
    complete: Vec<Vec<usize>>,
}

// A belt at c facing r is fine if its front is outside, a smelter, unassigned, or a belt not facing back.
fn front_ok(d: &Design, c: usize, r: u8, assigned: &dyn Fn(usize) -> bool) -> bool {
    let (x, y) = ((c as i32) % d.w, (c as i32) / d.w);
    let (fx, fy) = (x + DX[r as usize], y + DY[r as usize]);
    match d.at(fx, fy) {
        None => true,
        Some(C::S(_)) => true,
        _ => {
            let f = (fy * d.w + fx) as usize;
            if !assigned(f) {
                return true;
            }
            match d.cells[f] {
                C::B(r2) => (r2 + 2) % 4 != r,
                _ => false,
            }
        }
    }
}

fn rec(ctx: &mut Ctx, i: usize) {
    let k = ctx.k;
    let remaining = ctx.free.len() - i;
    let need = (2 * k + 1).saturating_sub(ctx.belts) + 1usize.saturating_sub(ctx.nodes);
    if need > remaining {
        return;
    }
    if i == ctx.free.len() {
        finish(ctx);
        return;
    }
    let c = ctx.free[i];
    let pos_of: Vec<usize> = vec![];
    let _ = pos_of;
    for opt in [C::B(0), C::B(1), C::B(2), C::B(3), C::E, C::N] {
        ctx.d.cells[c] = opt;
        // assigned: smelter cells or free cells with index <= i
        let idx_c = i;
        let freeidx = &ctx.free;
        let assigned = |f: usize| -> bool {
            match freeidx.binary_search(&f) {
                Ok(j) => j <= idx_c,
                Err(_) => true,
            }
        };
        let mut ok = true;
        if let C::B(r) = opt {
            ok = front_ok(&ctx.d, c, r, &assigned);
        }
        if ok {
            // earlier neighbours pointing here
            let (x, y) = ((c as i32) % ctx.d.w, (c as i32) / ctx.d.w);
            for r in 0..4usize {
                let (nx, ny) = (x - DX[r], y - DY[r]);
                if let Some(C::B(r2)) = ctx.d.at(nx, ny) {
                    let nc = (ny * ctx.d.w + nx) as usize;
                    if r2 as usize == r && assigned(nc) && nc != c && !front_ok(&ctx.d, nc, r2, &assigned) {
                        ok = false;
                    }
                }
            }
        }
        if ok {
            // The cell below now has all its neighbours: a belt there that nothing
            // feeds must be an edge belt (an inlet) or a smelter's exit (A4, domination).
            let (x, y) = ((c as i32) % ctx.d.w, (c as i32) / ctx.d.w);
            if y > 0 {
                let b = ((y - 1) * ctx.d.w + x) as usize;
                if !leaf_ok(&ctx.d, b) {
                    ok = false;
                }
            }
            if ok {
                for &j in &ctx.complete[i] {
                    if !smelter_ok(&ctx.d, j) {
                        ok = false;
                    }
                }
            }
        }
        if ok {
            match opt {
                C::B(_) => ctx.belts += 1,
                C::N => ctx.nodes += 1,
                _ => {}
            }
            rec(ctx, i + 1);
            match opt {
                C::B(_) => ctx.belts -= 1,
                C::N => ctx.nodes -= 1,
                _ => {}
            }
        }
    }
    ctx.d.cells[c] = C::E;
}

fn leaf_ok(d: &Design, c: usize) -> bool {
    let r = match d.cells[c] {
        C::B(r) => r as usize,
        _ => return true,
    };
    let (x, y) = ((c as i32) % d.w, (c as i32) / d.w);
    for q in 0..4usize {
        if let Some(C::B(r2)) = d.at(x - DX[q], y - DY[q]) {
            if r2 as usize == q {
                return true; // fed by a belt
            }
        }
    }
    if !d.inside(x - DX[r], y - DY[r]) {
        return true;
    }
    let (l, rr) = ((r + 1) % 4, (r + 3) % 4);
    if !d.inside(x + DX[l], y + DY[l]) || !d.inside(x + DX[rr], y + DY[rr]) {
        return true;
    }
    for q in 0..4usize {
        if let Some(C::S(_)) = d.at(x + DX[q], y + DY[q]) {
            // smelter on side q: it offers silicon unless the belt faces it
            if q != r {
                return true;
            }
        }
    }
    false
}

// Every smelter needs a belt facing into it and an exit (a belt not facing it).
fn smelter_ok(d: &Design, j: usize) -> bool {
    let (sx, sy) = d.smelters[j];
    let (mut inn, mut out) = (false, false);
    for y in sy - 1..=sy + 2 {
        for x in sx - 1..=sx + 2 {
            if let Some(dir) = touch(sx, sy, x, y) {
                if let Some(C::B(r)) = d.at(x, y) {
                    if (dir + 2) % 4 == r { inn = true } else { out = true }
                }
            }
        }
    }
    inn && out
}

// For each free-cell index, the smelters whose neighbourhood is fully assigned there.
fn completions(d: &Design, free: &[usize]) -> Vec<Vec<usize>> {
    let mut v = vec![vec![]; free.len()];
    for (j, &(sx, sy)) in d.smelters.iter().enumerate() {
        let mut last = None;
        for y in sy - 1..=sy + 2 {
            for x in sx - 1..=sx + 2 {
                if touch(sx, sy, x, y).is_some() && d.inside(x, y) {
                    let c = (y * d.w + x) as usize;
                    if let Ok(i) = free.binary_search(&c) {
                        last = Some(last.map_or(i, |l: usize| l.max(i)));
                    }
                }
            }
        }
        match last {
            Some(i) => v[i].push(j),
            None => v[0].push(j), // no free neighbour at all: fails at once
        }
    }
    v
}

fn tight(d: &Design) -> bool {
    let row = |y: i32| (0..d.w).any(|x| d.at(x, y) != Some(C::E));
    let col = |x: i32| (0..d.h).any(|y| d.at(x, y) != Some(C::E));
    row(0) && row(d.h - 1) && col(0) && col(d.w - 1)
}

fn finish(ctx: &mut Ctx) {
    let d = &ctx.d;
    let k = ctx.k;
    if !tight(d) {
        return;
    }
    let a = match analyse(d, k) {
        Some(a) => a,
        None => return,
    };
    let p = match power(d, k) {
        Some(p) => p,
        None => return,
    };
    // A node whose removal keeps every smelter powered is dominated.
    let nodes: Vec<usize> = (0..d.cells.len()).filter(|&c| d.cells[c] == C::N).collect();
    if nodes.len() > 1 {
        let mut d2 = d.clone();
        for &n in &nodes {
            d2.cells[n] = C::E;
            if power(&d2, k).is_some() {
                return;
            }
            d2.cells[n] = C::N;
        }
    }
    ctx.stats.structures.fetch_add(1, Ordering::Relaxed);
    if ctx.structural_only {
        ctx.out.lock().unwrap().push(Found { design: d.clone(), choice: Choice { fast: vec![], inlets: vec![], order: Order::RowMajor }, verdict: Verdict { works: false, start: 0, period: 0, silicon: 0, first: 0, fault: None }, cost: 0, power: p });
        return;
    }
    // Cheapest possible for this structure: all conveyors.
    let floor = cost_of(d, &vec![false; a.belts.len()]) as u64;
    if floor > ctx.best_cost.load(Ordering::Relaxed) {
        return;
    }
    let (f, exhausted) = best_of_structure(d, &a, &p, k, ctx.budget, ctx.best_cost, ctx.quick);
    if !exhausted && f.is_none() {
        ctx.stats.undecided.fetch_add(1, Ordering::Relaxed);
        eprintln!("undecided structure:\n{}", show(d));
    }
    if let Some(f) = f {
        if std::env::var("BANKS_ALL").is_err() {
            ctx.best_cost.fetch_min(f.cost as u64, Ordering::Relaxed);
        }
        ctx.out.lock().unwrap().push(f);
    }
}

pub fn show(d: &Design) -> String {
    let mut s = String::new();
    for y in (0..d.h).rev() {
        for x in 0..d.w {
            s.push(match d.at(x, y).unwrap() {
                C::S(j) => {
                    let (sx, sy) = d.smelters[j as usize];
                    if sx == x && sy == y { 'S' } else { 's' }
                }
                C::E => '.',
                C::N => 'N',
                C::B(r) => ['>', '^', '<', 'v'][r as usize],
            });
        }
        s.push('\n');
    }
    s
}

pub fn search_area(k: usize, area: i32, budget: u32, structural_only: bool, quick: bool, bound: u64) -> (Vec<Found>, u64, u64) {
    let out = Mutex::new(vec![]);
    let best = AtomicU64::new(bound);
    let stats = Stats { structures: AtomicU64::new(0), undecided: AtomicU64::new(0) };
    let mut jobs = vec![];
    for h in 2..=area / 2 {
        if area % h != 0 {
            continue;
        }
        let w = area / h;
        if w < 2 || w > 128 || h > 128 {
            continue;
        }
        for pl in placements(w, h, k) {
            jobs.push((w, h, pl));
        }
    }
    let jobs = Mutex::new(jobs);
    std::thread::scope(|s| {
        for _ in 0..4 {
            s.spawn(|| loop {
                let job = jobs.lock().unwrap().pop();
                let (w, h, pl) = match job {
                    Some(j) => j,
                    None => break,
                };
                let mut cells = vec![C::E; (w * h) as usize];
                for (j, &(x, y)) in pl.iter().enumerate() {
                    for dy in 0..2 {
                        for dx in 0..2 {
                            cells[((y + dy) * w + x + dx) as usize] = C::S(j as u8);
                        }
                    }
                }
                let free: Vec<usize> = (0..cells.len()).filter(|&c| cells[c] == C::E).collect();
                let d0 = Design { w, h, smelters: pl.clone(), cells };
                let complete = completions(&d0, &free);
                let mut ctx = Ctx { k, d: d0, complete, free, belts: 0, nodes: 0, out: &out, best_cost: &best, stats: &stats, budget, structural_only, quick };
                rec(&mut ctx, 0);
            });
        }
    });
    let mut v = out.into_inner().unwrap();
    v.sort_by_key(|f| f.cost);
    (v, stats.structures.load(Ordering::Relaxed), stats.undecided.load(Ordering::Relaxed))
}

// Long run under Float timing (the game's own rounding). Returns silicon
// delivered in ticks (skip, skip + window] and the nominal expectation.
pub fn float_check(f: &Found, skip: u64, window: u64) -> (u64, f64, Option<u64>) {
    let d = &f.design;
    let a = analyse(d, d.smelters.len()).unwrap();
    let (tiles, inlets, powered) = tiles_of(d, &a, &f.choice, &f.power);
    let (m, mut st) = new_machine(&tiles, &inlets, &powered, Timing::Float);
    let mut got = 0u64;
    for t in 1..=skip + window {
        let r = sim::tick(&m, &mut st);
        if st.fault {
            return (got, 0.0, Some(t));
        }
        if t > skip {
            got += r.silicon as u64;
        }
    }
    (got, window as f64 * d.smelters.len() as f64 / 40.0, None)
}

pub fn describe(f: &Found) -> String {
    let d = &f.design;
    let a = analyse(d, d.smelters.len()).unwrap();
    let (tiles, inlets, _) = tiles_of(d, &a, &f.choice, &f.power);
    let mut s = format!("{}x{} area {} cost {} order {:?}\n{}", d.w, d.h, d.w * d.h, f.cost, f.choice.order, show(d));
    let speeds: String = tiles.iter().filter(|t| t.block.is_belt()).map(|t| if t.block == Block::Titanium { 'T' } else { 'c' }).collect();
    s += &format!("belt speeds in tile order (c conveyor, T titanium): {}\n", speeds);
    s += "tiles (block x y rot links):\n";
    for t in &tiles {
        s += &format!("  {} {} {} {}", t.block.name(), t.x, t.y, t.rot);
        if t.block == Block::Node {
            s += &format!(" links={:?}", t.links);
        }
        s += "\n";
    }
    let (gx, gy) = ((f.power.grid as i32) % d.w, (f.power.grid as i32) / d.w);
    s += &format!("grid attaches to node at {},{}\n", gx, gy);
    for i in &inlets {
        let t = &tiles[i.tile];
        s += &format!("  inlet {:?} at {},{} fed {}\n", i.item, t.x, t.y, if i.side { "across a side" } else { "from behind" });
    }
    for t in tiles.iter().filter(|t| t.block.is_belt()) {
        let (fx, fy) = (t.x + DX[t.rot as usize], t.y + DY[t.rot as usize]);
        if fx < 0 || fy < 0 || fx >= d.w || fy >= d.h {
            s += &format!("  outlet at {},{} facing {}\n", t.x, t.y, ["east", "north", "west", "south"][t.rot as usize]);
        }
    }
    let v = &f.verdict;
    s += &format!("simulation (Nominal): first silicon tick {}, state repeats from tick {} with period {}, {} silicon per period = {} per 40 ticks\n", v.first, v.start, v.period, v.silicon, v.silicon as f64 * 40.0 / v.period as f64);
    s
}

pub fn cli(args: &[String]) {
    match args[0].as_str() {
        "search" => {
            let k: usize = args[1].parse().unwrap();
            let from: i32 = args.get(2).map(|s| s.parse().unwrap()).unwrap_or(6 * k as i32 + 2);
            let to: i32 = args.get(3).map(|s| s.parse().unwrap()).unwrap_or(1000);
            let budget: u32 = args.get(4).map(|s| s.parse().unwrap()).unwrap_or(1 << 20);
            for area in from..=to {
                let t = std::time::Instant::now();
                // Phase 1 (quick: all conveyors or all titanium) gives a cost bound;
                // phase 2 is the full search below that bound (inclusive).
                let (q, _, _) = search_area(k, area, budget, false, true, u64::MAX);
                let bound = q.first().map_or(u64::MAX, |f| f.cost as u64);
                println!("k={} area={}: quick phase best cost {:?}", k, area, q.first().map(|f| f.cost));
                let (mut v, structures, undecided) = search_area(k, area, budget, false, false, bound);
                if v.is_empty() { v = q; }
                println!("k={} area={}: {} structures passed the static checks, {} undecided, {} working designs found, {:.1}s, {} sims so far",
                    k, area, structures, undecided, v.len(), t.elapsed().as_secs_f64(), SIMS.load(Ordering::Relaxed));
                if let Some(f) = v.first() {
                    let cheapest = f.cost;
                    let n = v.iter().filter(|g| g.cost == cheapest).count();
                    println!("BEST k={} area={} cost={} ({} structures at that cost)\n{}", k, area, cheapest, n, describe(f));
                    let (got, want, fault) = float_check(f, 3_000_000, 1_000_000);
                    println!("Float timing, ticks 3,000,001..4,000,000: {} silicon, nominal {:.1}, fault {:?}", got, want, fault);
                    for g in v.iter().filter(|g| g.cost == cheapest).skip(1).take(5) {
                        println!("also:\n{}", show(&g.design));
                    }
                    break;
                }
            }
        }
        "check" => {
            // rows from the top, from a file: > ^ < v conveyors, r u l D titanium,
            // S a smelter's lower left tile, s its others, N node, . empty.
            let text = std::fs::read_to_string(&args[1]).unwrap();
            let float_ticks: u64 = args.get(2).map(|s| s.parse().unwrap()).unwrap_or(0);
            let rows: Vec<&str> = text.lines().filter(|l| !l.trim().is_empty() && !l.starts_with('#')).collect();
            let h = rows.len() as i32;
            let w = rows[0].len() as i32;
            let mut cells = vec![C::E; (w * h) as usize];
            let mut fast_at = vec![false; (w * h) as usize];
            let mut smelters = vec![];
            for (ry, row) in rows.iter().enumerate() {
                let y = h - 1 - ry as i32;
                for (x, ch) in row.chars().enumerate() {
                    let c = (y * w + x as i32) as usize;
                    if let Some(r) = ">^<v".find(ch) { cells[c] = C::B(r as u8) }
                    if let Some(r) = "rulD".find(ch) { cells[c] = C::B(r as u8); fast_at[c] = true }
                    if ch == 'N' { cells[c] = C::N }
                    if ch == 'S' { smelters.push((x as i32, y)) }
                }
            }
            for (j, &(x, y)) in smelters.iter().enumerate() {
                for dy in 0..2 { for dx in 0..2 { cells[((y + dy) * w + x + dx) as usize] = C::S(j as u8); } }
            }
            let k = smelters.len();
            let d = Design { w, h, smelters, cells };
            let a = match analyse(&d, k) { Some(a) => a, None => { println!("fails the static checks"); return; } };
            let p = match power(&d, k) { Some(p) => p, None => { println!("cannot be powered"); return; } };
            let fast: Vec<bool> = a.belts.iter().map(|&b| fast_at[b]).collect();
            let mut done = None;
            if k <= 5 {
                done = try_speeds(&d, &a, &p, k, &fast, true);
                println!("all inlet, feed and order choices tried: works {}", done.is_some());
            }
            'outer: for &o in &ORDERS {
                if done.is_some() { break; }
                for swap in [false, true] {
                    let mut inl = vec![];
                    for j in 0..k {
                        let (u, v) = a.pairs[j][0];
                        let (cu, cv) = if swap { (Item::Sand, Item::Coal) } else { (Item::Coal, Item::Sand) };
                        inl.push((u, cu, a.sides[&u][0]));
                        inl.push((v, cv, a.sides[&v][0]));
                    }
                    let ch = Choice { fast: fast.clone(), inlets: inl, order: o };
                    let (tiles, inlets, powered) = tiles_of(&d, &a, &ch, &p);
                    let v = simulate(&tiles, &inlets, &powered, k, 20000);
                    println!("order {:?} swap {}: works {} (start {}, period {}, silicon/period {}, fault {:?})", o, swap, v.works, v.start, v.period, v.silicon, v.fault);
                    if v.works { done = Some((ch, v)); break 'outer; }
                }
            }
            if let Some((ch, v)) = done {
                let f = Found { cost: cost_of(&d, &ch.fast), design: d, choice: ch, verdict: v, power: p };
                println!("{}", describe(&f));
                if float_ticks > 0 {
                    let (got, want, fault) = float_check(&f, float_ticks, 1_000_000);
                    println!("Float timing, 1,000,000 ticks after tick {}: {} silicon, nominal {:.1}, fault {:?}", float_ticks, got, want, fault);
                }
            }
        }
        "survey" => {
            // Every structure's cheapest working choice at one area, each run under Float.
            std::env::set_var("BANKS_ALL", "1");
            let k: usize = args[1].parse().unwrap();
            let area: i32 = args[2].parse().unwrap();
            let ticks: u64 = args[3].parse().unwrap();
            let (v, n, _) = search_area(k, area, 1 << 20, false, false, u64::MAX);
            println!("{} structures, {} with a working choice", n, v.len());
            let fs = Mutex::new(v.into_iter().enumerate().collect::<Vec<_>>());
            let survivors = Mutex::new(vec![]);
            std::thread::scope(|s| {
                for _ in 0..4 {
                    s.spawn(|| loop {
                        let job = fs.lock().unwrap().pop();
                        let (i, f) = match job { Some(j) => j, None => break };
                        let (got, want, fault) = float_check(&f, ticks, 1_000_000);
                        println!("#{} cost {} float: {} of {:.0}, fault {:?}\n{}", i, f.cost, got, want, fault, show(&f.design));
                        if fault.is_none() && got as f64 >= want - 2.0 { survivors.lock().unwrap().push(f); }
                    });
                }
            });
            let sv = survivors.into_inner().unwrap();
            println!("{} survive Float", sv.len());
            for f in &sv { println!("{}", describe(f)); }
        }
        "structures" => {
            let k: usize = args[1].parse().unwrap();
            let area: i32 = args[2].parse().unwrap();
            let (v, n, _) = search_area(k, area, 0, true, false, u64::MAX);
            println!("{} structures", n);
            for f in v.iter().take(40) {
                println!("{}", show(&f.design));
            }
        }
        _ => eprintln!("unknown command"),
    }
}
