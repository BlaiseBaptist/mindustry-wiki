//! Exhaustive enumeration of prints with k smelters in a w x h box under
//! THE PORT RULES, with sound static filters, then simulation of every
//! labelling of inlets (one coal and one sand inlet per smelter) under a few
//! tile orders and belt types.
use crate::cycle::Verdict;
use crate::design::*;
use crate::model::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Cellv {
    Empty,
    Node,
    Belt(Rot),
    Sm(usize), // part of smelter i
}

#[derive(Clone, Debug)]
pub struct Found {
    pub design: Design,
    pub mixed: bool,
    /// no belt that can take silicon from a smelter leads into an input path
    pub clean: bool,
    pub verdict: Verdict,
    pub order: String,
    pub belts: String,
}

pub struct Stats {
    pub grids: u64,
    pub structural: u64,
    pub labellings: u64,
    pub runs: u64,
    pub prepower: u64,
    pub clean: u64,
}

/// Where a belt's items end: a smelter (index into smelter list), the
/// outside (points out of the box), or nowhere (wall, node, head-on, loop).
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum End {
    Smelter(usize),
    Out,
    Dead,
}

struct Grid<'a> {
    w: i32,
    h: i32,
    g: &'a [Cellv],
}

impl<'a> Grid<'a> {
    fn at(&self, x: i32, y: i32) -> Option<Cellv> {
        if x < 0 || y < 0 || x >= self.w || y >= self.h {
            None
        } else {
            Some(self.g[(y * self.w + x) as usize])
        }
    }
    fn next(&self, x: i32, y: i32, r: Rot) -> Result<(i32, i32), End> {
        let (fx, fy) = front(r, x, y);
        match self.at(fx, fy) {
            None => Err(End::Out),
            Some(Cellv::Sm(i)) => Err(End::Smelter(i)),
            Some(Cellv::Belt(r2)) => {
                if (r + 2) % 4 == r2 {
                    Err(End::Dead)
                } else {
                    Ok((fx, fy))
                }
            }
            _ => Err(End::Dead),
        }
    }
    /// the chain from a belt: its tiles and where it ends
    fn chain(&self, x: i32, y: i32) -> (Vec<(i32, i32)>, End) {
        let mut path = vec![(x, y)];
        let (mut cx, mut cy) = (x, y);
        loop {
            let Some(Cellv::Belt(r)) = self.at(cx, cy) else { unreachable!() };
            match self.next(cx, cy, r) {
                Err(e) => return (path, e),
                Ok(p) => {
                    if path.contains(&p) {
                        return (path, End::Dead);
                    }
                    path.push(p);
                    (cx, cy) = p;
                }
            }
        }
    }
}

/// Smelter origins in the box, non-overlapping, in increasing order.
pub fn placements(k: usize, w: i32, h: i32) -> Vec<Vec<(i32, i32)>> {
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

pub struct Config {
    pub k: usize,
    pub w: i32,
    pub h: i32,
    /// only designs where some smelter gets coal and sand through one belt
    pub want_mixed: Option<bool>,
    pub orders: usize,
    pub limit: u64,
    pub stop_at_first: bool,
    /// keep every labelled design (verdict of the first try), run or not
    pub keep_all: bool,
    /// only clean labellings
    pub want_clean: bool,
    /// allow more than one inlet of an item per smelter
    pub extra_inlets: bool,
}

pub fn search(cfg: &Config, found: &mut Vec<Found>) -> Stats {
    let mut st = Stats { grids: 0, structural: 0, labellings: 0, runs: 0, prepower: 0, clean: 0 };
    let (w, h, k) = (cfg.w, cfg.h, cfg.k);
    for pl in placements(k, w, h) {
        let mut g = vec![Cellv::Empty; (w * h) as usize];
        for (i, &(x, y)) in pl.iter().enumerate() {
            for dx in 0..2 {
                for dy in 0..2 {
                    g[((y + dy) * w + x + dx) as usize] = Cellv::Sm(i);
                }
            }
        }
        let free: Vec<usize> = (0..g.len()).filter(|&i| g[i] == Cellv::Empty).collect();
        let need = 2 * k + 2; // 2k inlets, an outlet, a node
        if free.len() < need {
            continue;
        }
        let max_empty = free.len() - need;
        let mut stop = false;
        fill(cfg, &pl, &mut g, &free, 0, max_empty, 0, &mut st, found, &mut stop);
        if stop {
            break;
        }
    }
    st
}

#[allow(clippy::too_many_arguments)]
fn fill(cfg: &Config, pl: &[(i32, i32)], g: &mut Vec<Cellv>, free: &[usize], i: usize, max_empty: usize, empties: usize, st: &mut Stats, found: &mut Vec<Found>, stop: &mut bool) {
    if *stop {
        return;
    }
    if i == free.len() {
        st.grids += 1;
        check(cfg, pl, g, st, found, stop);
        return;
    }
    let c = free[i];
    let opts: [Cellv; 6] = [Cellv::Belt(0), Cellv::Belt(1), Cellv::Belt(2), Cellv::Belt(3), Cellv::Node, Cellv::Empty];
    for o in opts {
        if o == Cellv::Empty && empties >= max_empty {
            continue;
        }
        g[c] = o;
        fill(cfg, pl, g, free, i + 1, max_empty, empties + (o == Cellv::Empty) as usize, st, found, stop);
    }
    g[c] = Cellv::Empty;
}

fn check(cfg: &Config, pl: &[(i32, i32)], g: &[Cellv], st: &mut Stats, found: &mut Vec<Found>, stop: &mut bool) {
    let (w, h, k) = (cfg.w, cfg.h, cfg.k);
    let grid = Grid { w, h, g };
    // C1 tight box
    let row = |y: i32| (0..w).any(|x| g[(y * w + x) as usize] != Cellv::Empty);
    let col = |x: i32| (0..h).any(|y| g[(y * w + x) as usize] != Cellv::Empty);
    if !(row(0) && row(h - 1) && col(0) && col(w - 1)) {
        return;
    }
    // C3 trees and C4 silicon routes
    let mut belts = vec![];
    for y in 0..h {
        for x in 0..w {
            if let Cellv::Belt(r) = g[(y * w + x) as usize] {
                belts.push((x, y, r));
            }
        }
    }
    let ends: Vec<(Vec<(i32, i32)>, End)> = belts.iter().map(|&(x, y, _)| grid.chain(x, y)).collect();
    let on_edge = |x: i32, y: i32, r: Rot| -> bool {
        // P2 inlet: some edge of the box, not the belt's front
        (x == 0 && r != 2) || (x == w - 1 && r != 0) || (y == 0 && r != 3) || (y == h - 1 && r != 1)
    };
    let mut tree: Vec<Vec<usize>> = vec![vec![]; k];
    for (bi, &(x, y, r)) in belts.iter().enumerate() {
        if let End::Smelter(s) = ends[bi].1 {
            if on_edge(x, y, r) {
                tree[s].push(bi);
            }
        }
    }
    if tree.iter().any(|t| t.len() < 2) {
        return;
    }
    for (s, &(sx, sy)) in pl.iter().enumerate() {
        let _ = s;
        let ok = belts.iter().enumerate().any(|(bi, &(x, y, r))| match touch(sx, sy, x, y) {
            Some(dir) => (dir + 2) % 4 != r && ends[bi].1 == End::Out,
            None => false,
        });
        if !ok {
            return;
        }
    }
    // build tiles (smelters first, then the rest row by row)
    let mut tiles = vec![];
    for &(x, y) in pl {
        tiles.push(Tile { block: Block::Smelter, x, y, rot: 0, links: vec![] });
    }
    for y in 0..h {
        for x in 0..w {
            match g[(y * w + x) as usize] {
                Cellv::Belt(r) => tiles.push(Tile { block: Block::Conveyor, x, y, rot: r, links: vec![] }),
                Cellv::Node => tiles.push(Tile { block: Block::Node, x, y, rot: 0, links: vec![] }),
                _ => {}
            }
        }
    }
    if !tiles.iter().any(|t| t.block == Block::Node) {
        return; // P5: at least one node
    }
    st.prepower += 1;
    let Some(_) = power(&tiles) else {
        if std::env::var("SHOW_POWER").is_ok() {
            eprintln!("power rejects: {:?}", render(&tiles));
        }
        return;
    };
    st.structural += 1;
    let idx = |x: i32, y: i32| find(&tiles, x, y).unwrap();
    let outlets: Vec<usize> = belts.iter().enumerate().filter(|(bi, _)| ends[*bi].1 == End::Out && ends[*bi].0.len() >= 1).map(|(_, &(x, y, _))| idx(x, y)).filter(|&t| points_out(&tiles, t)).collect();
    // labellings: per smelter, which of its tree's edge belts are inlets
    // and of which item, with their rates
    let opts: Vec<Vec<Vec<(usize, Item, u64, u64)>>> = tree.iter().map(|t| tree_options(t, &ends, &belts, cfg.extra_inlets)).collect();
    let mut choice = vec![vec![]; k];
    label(cfg, &belts, &ends, &opts, &tiles, &outlets, 0, &mut choice, st, found, stop);
}

/// The ways to make inlets of a smelter's tree: at least one coal and one
/// sand. Without `extra`, exactly one of each. Same-item inlets split the
/// smelter's rate equally, or 1:2 and 2:1 when there are two. An inlet whose
/// chain passes another inlet of the other item is skipped (it would be
/// impure at once).
fn tree_options(t: &[usize], ends: &[(Vec<(i32, i32)>, End)], belts: &[(i32, i32, Rot)], extra: bool) -> Vec<Vec<(usize, Item, u64, u64)>> {
    let n = t.len();
    let mut out = vec![];
    let mut code = vec![0u8; n];
    loop {
        let coal: Vec<usize> = (0..n).filter(|&i| code[i] == 1).map(|i| t[i]).collect();
        let sand: Vec<usize> = (0..n).filter(|&i| code[i] == 2).map(|i| t[i]).collect();
        let ok = !coal.is_empty() && !sand.is_empty() && (extra || (coal.len() == 1 && sand.len() == 1));
        let pos = |b: usize| (belts[b].0, belts[b].1);
        let pure = coal.iter().all(|&c| sand.iter().all(|&a| !ends[c].0.contains(&pos(a)) && !ends[a].0.contains(&pos(c))));
        if ok && pure {
            for cs in splits(coal.len(), COAL_PER_SMELTER) {
                for ss in splits(sand.len(), SAND_PER_SMELTER) {
                    let mut v = vec![];
                    for (i, &c) in coal.iter().enumerate() {
                        v.push((c, Item::Coal, cs[i].0, cs[i].1));
                    }
                    for (i, &a) in sand.iter().enumerate() {
                        v.push((a, Item::Sand, ss[i].0, ss[i].1));
                    }
                    out.push(v);
                }
            }
        }
        // next code
        let mut i = 0;
        while i < n && code[i] == 2 {
            code[i] = 0;
            i += 1;
        }
        if i == n {
            break;
        }
        code[i] += 1;
    }
    out
}

/// Rates (num, den) per tick for `m` inlets that together carry total/120.
fn splits(m: usize, total: u64) -> Vec<Vec<(u64, u64)>> {
    let den = DEN * m as u64;
    let mut v = vec![vec![(total, den); m]];
    if m == 2 {
        v.push(vec![(total, 3 * DEN), (2 * total, 3 * DEN)]);
        v.push(vec![(2 * total, 3 * DEN), (total, 3 * DEN)]);
    }
    v
}

#[allow(clippy::too_many_arguments)]
fn label(cfg: &Config, belts: &[(i32, i32, Rot)], ends: &[(Vec<(i32, i32)>, End)], opts: &[Vec<Vec<(usize, Item, u64, u64)>>], tiles: &[Tile], outlets: &[usize], s: usize, choice: &mut Vec<Vec<(usize, Item, u64, u64)>>, st: &mut Stats, found: &mut Vec<Found>, stop: &mut bool) {
    if *stop {
        return;
    }
    if s == opts.len() {
        st.labellings += 1;
        // mixed: a coal chain and a sand chain of some smelter share a belt
        let mixed = choice.iter().any(|ch| {
            ch.iter().any(|&(c, ic, _, _)| ic == Item::Coal && ch.iter().any(|&(a, ia, _, _)| ia == Item::Sand && ends[c].0.iter().any(|p| ends[a].0.contains(p))))
        });
        if let Some(wm) = cfg.want_mixed {
            if wm != mixed {
                return;
            }
        }
        // clean: every belt a smelter can unload into (touching, not pointing
        // into it) has a chain disjoint from every inlet's chain
        let input: Vec<(i32, i32)> = choice.iter().flatten().flat_map(|&(b, _, _, _)| ends[b].0.iter().copied()).collect();
        let mut clean = true;
        for t in tiles.iter().filter(|t| t.block == Block::Smelter) {
            for (bi, &(x, y, r)) in belts.iter().enumerate() {
                if let Some(dir) = touch(t.x, t.y, x, y) {
                    if (dir + 2) % 4 != r && ends[bi].0.iter().any(|p| input.contains(p)) {
                        clean = false;
                    }
                }
            }
        }
        st.clean += clean as u64;
        if cfg.want_clean && !clean {
            return;
        }
        let mut inl = vec![];
        for &(b, item, num, den) in choice.iter().flatten() {
            inl.push((belts[b].0, belts[b].1, item, num, den));
        }
        let base = Design::with_rates(tiles.to_vec(), &inl, &[]);
        // inlets must not also be outlets
        let outs: Vec<usize> = outlets.iter().copied().filter(|o| !base.inlets.iter().any(|i| i.tile == *o)).collect();
        if outs.is_empty() {
            return;
        }
        let base = Design { outlets: outs, ..base };
        if cfg.keep_all {
            let d = with_belts(&base, "conveyor");
            if let Some(v) = d.decide(cfg.limit) {
                found.push(Found { design: d, mixed, clean, verdict: v, order: "as built".into(), belts: "conveyor".into() });
            }
            return;
        }
        if let Some(f) = simulate(cfg, &base, mixed, clean) {
            st.runs += 1;
            found.push(f);
            if cfg.stop_at_first {
                *stop = true;
            }
        }
        return;
    }
    for o in &opts[s] {
        choice[s] = o.clone();
        label(cfg, belts, ends, opts, tiles, outlets, s + 1, choice, st, found, stop);
    }
}

/// Tile orders to try: as built (smelters first), belts first, reversed,
/// then seeded shuffles.
pub fn orders(n: usize, extra: usize) -> Vec<(String, Vec<usize>)> {
    let mut v = vec![("smelters first".to_string(), (0..n).collect::<Vec<_>>()), ("reversed".to_string(), (0..n).rev().collect())];
    let mut seed: u32 = 12345;
    for e in 0..extra {
        let mut p: Vec<usize> = (0..n).collect();
        for i in (1..n).rev() {
            seed = seed.wrapping_mul(1103515245).wrapping_add(12345);
            p.swap(i, ((seed >> 8) as usize) % (i + 1));
        }
        v.push((format!("shuffle {e}"), p));
    }
    v
}

pub fn with_belts(d: &Design, kind: &str) -> Design {
    let mut d = d.clone();
    for (k, t) in d.tiles.iter_mut().enumerate() {
        if t.block == Block::Conveyor || t.block == Block::Titanium {
            t.block = match kind {
                "conveyor" => Block::Conveyor,
                "titanium" => Block::Titanium,
                _ => {
                    if d.outlets.contains(&k) {
                        Block::Titanium
                    } else {
                        Block::Conveyor
                    }
                }
            };
        }
    }
    d
}

fn simulate(cfg: &Config, base: &Design, mixed: bool, clean: bool) -> Option<Found> {
    for kind in ["conveyor", "titanium outlets", "titanium"] {
        let d = with_belts(base, kind);
        for (name, perm) in orders(d.tiles.len(), cfg.orders) {
            let dp = d.permuted(&perm);
            if let Some(v) = dp.decide(cfg.limit) {
                let fed_ok = v.fed.iter().zip(&dp.inlets).all(|(f, i)| *f * i.den == i.num * v.period);
                if v.full(cfg.k as u64) && fed_ok {
                    return Some(Found { design: dp, mixed, clean, verdict: v, order: name, belts: kind.to_string() });
                }
            }
        }
    }
    None
}
