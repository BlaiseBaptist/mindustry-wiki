//! Puts pieces side by side: every second one is mirrored left to right, and the upper half of the box is the mirror
//! image of the lower. So at every seam a tile faces its own mirror image, and no item can cross.
use sim2::print::{Inlet, Print};
use sim2::{Block, Place, COAL, SAND};

/// A piece moved to x, y; `mx`, `my`: mirrored inside its w x h box first.
pub fn moved(p: &Print, (w, h): (i32, i32), (x, y): (i32, i32), mx: bool, my: bool) -> Print {
    let at = |a: i32, b: i32, s: i32| (x + if mx { w - s - a } else { a }, y + if my { h - s - b } else { b });
    let mut q = p.clone();
    // A link to a tile is a link to the block there: name a smelter by the tile that stays its lower left one.
    let size = |t: (i32, i32)| p.tiles.iter().find(|q| (q.x, q.y) == t).map_or(1, |q| q.block.size());
    let side = |s: usize| if s % 2 == 0 && mx || s % 2 == 1 && my { (s + 2) % 4 } else { s };
    for t in &mut q.tiles {
        (t.x, t.y) = at(t.x, t.y, t.block.size());
        t.to = t.to.map(|(a, b)| at(a, b, 1));
        if let Some(l) = &mut t.links { for l in l { *l = at(l.0, l.1, size(*l)); } }
    }
    for i in &mut q.inlets { (i.x, i.y) = at(i.x, i.y, 1); i.from = side(i.from); }
    for o in &mut q.outlets { (o.x, o.y) = at(o.x, o.y, 1); o.side = side(o.side); }
    for n in &mut q.nodes { *n = at(n.0, n.1, 1); }
    q
}

/// Joins pieces that don't overlap and gives them one power net. Panics if the nodes have no room for that.
pub fn join(name: &str, parts: &[Print]) -> Print { try_join(name, parts).unwrap() }
pub fn try_join(name: &str, parts: &[Print]) -> Result<Print, String> {
    let mut p = Print { name: name.into(), ..Print::default() };
    // The net of each node, and all node to node links.
    let (mut nodes, mut net, mut free, mut pairs): (Vec<(i32, i32)>, Vec<usize>, Vec<i32>, Vec<(usize, usize)>) = Default::default();
    for (n, q) in parts.iter().enumerate() {
        let first = nodes.len();
        for t in q.tiles.iter().filter(|t| t.block == Block::Node) {
            nodes.push((t.x, t.y));
            net.push(n);
            free.push(10);
        }
        for t in q.tiles.iter().filter(|t| t.block == Block::Node) {
            let me = nodes.iter().position(|&x| x == (t.x, t.y)).unwrap();
            for l in t.links.iter().flatten() {
                free[me] -= 1;
                if let Some(j) = nodes[first..].iter().position(|x| x == l) { free[first + j] -= 1; pairs.push((me, first + j)); }
            }
        }
        p.tiles.extend(q.tiles.iter().cloned());
        p.inlets.extend(q.inlets.iter().cloned());
        p.outlets.extend(q.outlets.iter().cloned());
    }
    // The grid needs a link too.
    let grid = (0..nodes.len()).filter(|&i| free[i] > 0).max_by_key(|&i| (free[i], std::cmp::Reverse(i))).unwrap();
    free[grid] -= 1;
    p.nodes = vec![nodes[grid]];
    loop {
        if net.iter().all(|&n| n == net[0]) { break; }
        // The pair with most room, over different nets.
        let mut best = None;
        for a in 0..nodes.len() { for b in 0..a {
            if net[a] == net[b] || free[a] < 1 || free[b] < 1 { continue; }
            let ((ax, ay), (bx, by)) = (nodes[a], nodes[b]);
            if !crate::piece::laser(ax, ay, bx, by, 1) { continue; }
            let key = (free[a].min(free[b]), free[a] + free[b]);
            if best.is_none_or(|(k, _, _)| key > k) { best = Some((key, a, b)); }
        } }
        let Some((_, a, b)) = best else { return Err(format!("the pieces' nodes cannot be joined: room {free:?}, nets {net:?}")) };
        free[a] -= 1;
        free[b] -= 1;
        pairs.push((a, b));
        let (x, y) = (net[a], net[b]);
        net.iter_mut().filter(|n| **n == x).for_each(|n| *n = y);
    }
    // Node links are named by the later node: a node's list clears what earlier ones linked to it.
    let order = |n: usize| p.tiles.iter().position(|t| (t.x, t.y) == nodes[n]).unwrap();
    let all: Vec<(usize, (i32, i32))> = pairs.iter().map(|&(a, b)| { let (i, j) = (order(a), order(b)); if i > j { (i, nodes[b]) } else { (j, nodes[a]) } }).collect();
    for t in &mut p.tiles { if let Some(l) = &mut t.links { l.retain(|l| !nodes.contains(l)); } }
    for (i, l) in all { p.tiles[i].links.as_mut().unwrap().push(l); }
    p.want = 1.5 * p.smelters() as f64;
    Ok(p)
}

pub struct Piece { pub print: Print, pub size: (i32, i32) }

/// All inlets of an item are full but the last.
pub fn order_inlets(inlets: &mut [Inlet], k: usize) {
    for item in [COAL, SAND] {
        let mut left = k as f64 * if item == COAL { 1.5 } else { 3.0 };
        for i in inlets.iter_mut().filter(|i| i.item == item) { i.rate = left.min(30.0); left -= i.rate; }
        assert!(left < 1e-9);
    }
}
/// What can cross the seams between pieces, `owner` telling which piece a tile belongs to.
pub fn seams(p: &Print, owner: impl Fn(i32, i32) -> usize) -> Vec<String> {
    let at = |x: i32, y: i32| p.tiles.iter().find(|t| (t.x..t.x + t.block.size()).contains(&x) && (t.y..t.y + t.block.size()).contains(&y));
    let inert = |t: Option<&Place>| t.is_none_or(|t| t.block == Block::Node);
    let mut bad = vec![];
    let (w, h) = p.size();
    for x in 0..w { for y in 0..h { for (u, v) in [(x + 1, y), (x, y + 1)] {
        if u >= w || v >= h || owner(x, y) == owner(u, v) { continue; }
        let (a, b) = (at(x, y), at(u, v));
        if inert(a) || inert(b) { continue; }
        let (a, b) = (a.unwrap(), b.unwrap());
        // A start that links straight over the seam takes nothing from there, and hands nothing out there.
        let over = |s: &Place, x: i32, y: i32, u: i32, v: i32| s.block == Block::Phase && s.to.is_some_and(|t| ((t.0 - x).signum(), (t.1 - y).signum()) == (u - x, v - y));
        if over(a, x, y, u, v) || over(b, u, v, x, y) { continue; }
// Who can hand something to whom: a smelter and an unloader or a start (which takes from all sides but its link's),
        // a phase end and a smelter or a start, an unloader and a smelter or a start. An end takes only from its own
        // links, an unloader takes nothing from phase conveyors, and a start hands out only over its link.
        let kind = |t: &Place| match t.block { Block::Smelter => 0, Block::Unloader => 1, Block::Phase if t.to.is_none() && !p.outlets.iter().any(|o| (o.x, o.y) == (t.x, t.y)) => 2, Block::Phase => 3, _ => 4 };
        let (m, n) = (kind(a).min(kind(b)), kind(a).max(kind(b)));
        if n == 4 || !matches!((m, n), (0, 0) | (1, 1) | (1, 2) | (2, 2) | (3, 3)) { bad.push(format!("{} at {x},{y} faces {} at {u},{v}", a.block.name(), b.block.name())); }
    } } }
    bad
}

/// What crosses the seams of a rest `r` right of `b` and under it; Err: no power link reaches over.
pub fn fits(b: &Print, r: &Print, size: (i32, i32)) -> Result<Vec<String>, String> {
    let s = b.size();
    let side = try_join("", &[b.clone(), moved(r, size, (s.0, 0), false, false)])?;
    let top = try_join("", &[r.clone(), moved(b, s, (0, size.1), true, true)])?;
    let mut all = seams(&side, |x, _| (x >= s.0) as usize);
    all.extend(seams(&top, |_, y| (y >= size.1) as usize).into_iter().map(|s| format!("top {s}")));
    Ok(all)
}
