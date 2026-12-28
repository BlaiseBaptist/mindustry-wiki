//! Rule P5. Laser links are undirected (node, target) pairs; a node has at most 10, the grid's
//! included. A link reaches less than 6 tiles from the node's centre to the target's edge (for
//! two nodes, from either). Touching blocks conduct without a link, except smelter to smelter.
use crate::layout::*;

/// Squared distance, in half tiles, from the centre of node n to the box of tile q.
fn reach2(n: &Tile, q: &Tile) -> i32 {
    let axis = |c: i32, lo: i32, size: i32| { let c2 = 2 * c + 1; (2 * lo - c2).max(0) + (c2 - (2 * lo + 2 * size)).max(0) };
    let (dx, dy) = (axis(n.x, q.x, q.block.size()), axis(n.y, q.y, q.block.size()));
    dx * dx + dy * dy
}

pub fn in_range(a: &Tile, b: &Tile) -> bool {
    (a.block == Block::Node && reach2(a, b) < 144) || (b.block == Block::Node && reach2(b, a) < 144)
}

fn shifted(t: &Tile, dx: i32) -> Tile { Tile { x: t.x + dx, ..t.clone() } }
fn in_range_w(a: &Tile, b: &Tile, wrap: Option<i32>) -> bool {
    match wrap { None => in_range(a, b), Some(w) => in_range(a, b) || in_range(a, &shifted(b, w)) || in_range(a, &shifted(b, -w)) }
}
fn touching_w(a: &Tile, b: &Tile, wrap: Option<i32>) -> bool {
    match wrap { None => touching(a, b), Some(w) => touching(a, b) || touching(a, &shifted(b, w)) || touching(a, &shifted(b, -w)) }
}

fn touching(a: &Tile, b: &Tile) -> bool {
    let (ax, ay, sa, bx, by, sb) = (a.x, a.y, a.block.size(), b.x, b.y, b.block.size());
    let overlap = |p: i32, s: i32, q: i32, t: i32| p < q + t && q < p + s;
    ((ax + sa == bx || bx + sb == ax) && overlap(ay, sa, by, sb)) || ((ay + sa == by || by + sb == ay) && overlap(ax, sa, bx, sb))
}

/// Which tiles have power (only smelters and nodes can). Err if a link is illegal.
pub fn powered(l: &Layout) -> Result<Vec<bool>, String> {
    let t = &l.tiles;
    let n = t.len();
    let mut on = vec![false; n];
    // Experiments only (belt capacities): FREE_POWER=1 powers every smelter.
    if std::env::var("FREE_POWER").is_ok() { return Ok(vec![true; n]); }
    let grid = match l.grid { Some(g) => g, None => return Ok(on) };
    if t[grid].block != Block::Node { return Err("grid must attach to a node".into()); }
    let mut deg = vec![0u32; n];
    deg[grid] += 1;
    let mut adj: Vec<Vec<usize>> = vec![vec![]; n];
    for &(a, b) in &l.links {
        if t[a].block != Block::Node || !matches!(t[b].block, Block::Node | Block::Smelter) { return Err(format!("bad link {a}-{b}")); }
        if !in_range_w(&t[a], &t[b], l.wrap) { return Err(format!("link {a}-{b} out of range")); }
        if adj[a].contains(&b) { return Err(format!("duplicate link {a}-{b}")); }
        deg[a] += 1; if t[b].block == Block::Node { deg[b] += 1; }
        adj[a].push(b); adj[b].push(a);
    }
    for i in 0..n { if t[i].block == Block::Node && deg[i] > 10 { return Err(format!("node {i} has {} links", deg[i])); } }
    let power = |b: Block| matches!(b, Block::Node | Block::Smelter);
    let nodes: Vec<usize> = (0..n).filter(|&i| t[i].block == Block::Node).collect();
    for &i in &nodes { for j in 0..n { if j != i && power(t[j].block) && touching_w(&t[i], &t[j], l.wrap) && !adj[i].contains(&j) { adj[i].push(j); adj[j].push(i); } } }
    let mut stack = vec![grid]; on[grid] = true;
    while let Some(i) = stack.pop() { for &j in &adj[i] { if !on[j] { on[j] = true; stack.push(j); } } }
    Ok(on)
}

/// Wiring heuristic. The first node takes the grid. First every group of blocks that conduct by
/// touching and holds a node is joined to the powered part by one laser (a node may also link an
/// already powered smelter and join through it); then each smelter no node touches is linked from
/// the least loaded node in range. Returns false if something stays dark.
pub fn wire(l: &mut Layout) -> bool {
    let t = l.tiles.clone();
    let n = t.len();
    let wrap = l.wrap;
    let nodes: Vec<usize> = (0..n).filter(|&i| t[i].block == Block::Node).collect();
    if nodes.is_empty() { return false; }
    l.links.clear();
    l.grid = Some(nodes[0]);
    if std::env::var("FREE_POWER").is_ok() { return true; }
    let power: Vec<usize> = (0..n).filter(|&i| matches!(t[i].block, Block::Node | Block::Smelter)).collect();
    let mut deg = vec![0u32; n];
    deg[nodes[0]] = 1;
    // groups that conduct by touching
    let mut group: Vec<usize> = (0..n).collect();
    fn root(g: &mut Vec<usize>, mut i: usize) -> usize { while g[i] != i { g[i] = g[g[i]]; i = g[i]; } i }
    for &a in &nodes { for &b in &power { if a != b && touching_w(&t[a], &t[b], wrap) { let (ra, rb) = (root(&mut group, a), root(&mut group, b)); group[ra] = rb; } } }
    let dist = |a: usize, b: usize| -> i32 {
        let cands: Vec<Tile> = match wrap { Some(w) => vec![t[b].clone(), shifted(&t[b], w), shifted(&t[b], -w)], None => vec![t[b].clone()] };
        cands.iter().map(|q| reach2(&t[a], q)).min().unwrap()
    };
    loop {
        let g0 = root(&mut group, nodes[0]);
        // a laser between the powered part and a dark group that has a node
        let mut best: Option<(i32, usize, usize)> = None;
        for &a in &nodes {
            if deg[a] >= 10 { continue; }
            let ra = root(&mut group, a);
            for &b in &power {
                let rb = root(&mut group, b);
                if ra == rb || (ra != g0 && rb != g0) { continue; }
                if t[b].block == Block::Node && deg[b] >= 10 { continue; }
                // the dark side must hold a node, or the link buys nothing yet
                let dark = if ra == g0 { rb } else { ra };
                if !nodes.iter().any(|&m| root(&mut group, m) == dark) { continue; }
                if !in_range_w(&t[a], &t[b], wrap) { continue; }
                let d = dist(a, b) + if t[b].block == Block::Node { 4 } else { 0 };
                if best.map_or(true, |(bd, _, _)| d < bd) { best = Some((d, a, b)); }
            }
        }
        match best {
            Some((_, a, b)) => {
                l.links.push((a, b)); deg[a] += 1; if t[b].block == Block::Node { deg[b] += 1; }
                let (ra, rb) = (root(&mut group, a), root(&mut group, b)); group[ra] = rb;
            }
            None => break,
        }
    }
    let g0 = root(&mut group, nodes[0]);
    // smelters still dark: fewest choices first
    let mut dark: Vec<usize> = power.iter().copied().filter(|&i| t[i].block == Block::Smelter && root(&mut group, i) != g0).collect();
    let choices = |s: usize, deg: &Vec<u32>, group: &mut Vec<usize>| -> Vec<usize> { nodes.iter().copied().filter(|&a| deg[a] < 10 && root(group, a) == g0 && in_range_w(&t[a], &t[s], wrap)).collect() };
    while !dark.is_empty() {
        let mut pick = 0; let mut fewest = usize::MAX;
        for (i, &s) in dark.iter().enumerate() { let c = choices(s, &deg, &mut group).len(); if c < fewest { fewest = c; pick = i; } }
        let s = dark.swap_remove(pick);
        let c = choices(s, &deg, &mut group);
        let Some(&a) = c.iter().min_by_key(|&&a| (deg[a], dist(a, s))) else { return false; };
        l.links.push((a, s)); deg[a] += 1;
    }
    let on = powered(l).unwrap_or(vec![]);
    !on.is_empty() && power.iter().all(|&i| on[i])
}
