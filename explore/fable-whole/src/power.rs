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

/// Greedy wiring: the first node takes the grid; then repeatedly a powered node links the
/// nearest unpowered smelter or node in range. Returns false if something stays dark.
pub fn wire(l: &mut Layout) -> bool {
    let t = l.tiles.clone();
    let nodes: Vec<usize> = (0..t.len()).filter(|&i| t[i].block == Block::Node).collect();
    if nodes.is_empty() { return false; }
    l.links.clear();
    l.grid = Some(nodes[0]);
    let mut deg = vec![0u32; t.len()];
    deg[nodes[0]] = 1;
    loop {
        let on = powered(l).unwrap();
        if (0..t.len()).all(|i| on[i] || !matches!(t[i].block, Block::Node | Block::Smelter)) { return true; }
        // Prefer smelters no other way can reach: pick the globally closest pair.
        let mut best: Option<(i32, usize, usize)> = None;
        for &a in &nodes {
            if !on[a] || deg[a] >= 10 { continue; }
            for b in 0..t.len() {
                if on[b] || !matches!(t[b].block, Block::Node | Block::Smelter) { continue; }
                if t[b].block == Block::Node && deg[b] >= 10 { continue; }
                if !in_range_w(&t[a], &t[b], l.wrap) { continue; }
                let d = reach2(&t[a], &t[b]) + if t[b].block == Block::Node { 1000 } else { 0 };
                if best.map_or(true, |(bd, _, _)| d < bd) { best = Some((d, a, b)); }
            }
        }
        match best {
            None => return false,
            Some((_, a, b)) => { l.links.push((a, b)); deg[a] += 1; if t[b].block == Block::Node { deg[b] += 1; } }
        }
    }
}
