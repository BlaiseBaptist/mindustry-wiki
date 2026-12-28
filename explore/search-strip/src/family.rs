//! The family: one end piece and any number of equal modules of 20 smelters, side by side.
//! A module is pieces/half.txt and its mirror image. The end pieces pieces/endNN.txt (NN = k mod 20, right
//! edge inert) were not searched yet, so only multiples of 20 can be made.
use crate::*;

/// Puts pieces side by side. Nothing may pass a seam but power: by two nodes that touch,
/// or a single link from a node of one piece to a node or smelter of the next.
pub fn glue(pieces: &[Plan]) -> Result<Print, String> {
    for (n, p) in pieces.windows(2).enumerate() {
        for (y, (&a, &b)) in p[0].column(p[0].w - 1).iter().zip(&p[1].column(0)).enumerate() {
            if !inert(a, b) { return Err(format!("something can pass between pieces {n} and {} in row {y}", n + 1)); }
        }
    }
    let mut whole = Print::default();
    // Node tiles of each piece and the smelters and nodes that a link may go to.
    let (mut nodes, mut goals): (Vec<Vec<usize>>, Vec<Vec<usize>>) = (vec![], vec![]);
    let mut left = 0;
    for p in pieces {
        let q = p.print().ok_or("a piece without a node or outlet")?;
        let first = whole.tiles.len();
        whole.tiles.extend(q.tiles.into_iter().map(|mut t| {
            t.x += left;
            for l in t.links.iter_mut().flatten() { l.0 += left; }
            if let Some(to) = &mut t.to { to.0 += left; }
            t
        }));
        let of = |b: &[Block]| (first..whole.tiles.len()).filter(|&i| b.contains(&whole.tiles[i].block)).collect::<Vec<_>>();
        nodes.push(of(&[Block::Node]));
        goals.push(of(&[Block::Smelter, Block::Node]));
        whole.inlets.extend(q.inlets.into_iter().map(|i| Inlet { x: i.x + left, ..i }));
        whole.outlets.extend(q.outlets.into_iter().map(|o| Outlet { x: o.x + left, ..o }));
        left += p.w;
    }
    // Links at each node, those that end there included.
    let mut degree = vec![0; whole.tiles.len()];
    for i in nodes.iter().flatten() {
        for l in whole.tiles[*i].links.clone().unwrap() {
            degree[*i] += 1;
            if let Some(j) = whole.tiles.iter().position(|t| t.block == Block::Node && (t.x, t.y) == l) { degree[j] += 1; }
        }
    }
    let far = |t: &Place, u: &Place| {
        let g = |c: i32, lo: i32| (2 * lo - 2 * c - 1).max(2 * c + 1 - 2 * (lo + u.block.size())).max(0);
        g(t.x, u.x).pow(2) + g(t.y, u.y).pow(2)
    };
    for n in 1..pieces.len() {
        // Two nodes that touch across the seam need no link.
        if nodes[n - 1].iter().any(|&i| nodes[n].iter().any(|&j| {
            let (t, u) = (&whole.tiles[i], &whole.tiles[j]);
            t.x + 1 == u.x && t.y == u.y
        })) { continue; }
        let mut ways = vec![];
        for (a, b) in [(n - 1, n), (n, n - 1)] {
            for &i in &nodes[a] {
                for &j in &goals[b] {
                    let d = far(&whole.tiles[i], &whole.tiles[j]);
                    let node = whole.tiles[j].block == Block::Node;
                    if d < 144 && degree[i] < 9 && (!node || degree[j] < 9) { ways.push((node, d, i, j)); }
                }
            }
        }
        let &(node, _, i, j) = ways.iter().min().ok_or(format!("no link reaches over seam {n}"))?;
        let to = (whole.tiles[j].x, whole.tiles[j].y);
        whole.tiles[i].links.as_mut().unwrap().push(to);
        degree[i] += 1;
        if node { degree[j] += 1; }
    }
    let grid = *nodes[0].iter().find(|&&i| degree[i] < 10).ok_or("no free link for the grid")?;
    whole.nodes = vec![(whole.tiles[grid].x, whole.tiles[grid].y)];
    whole.want = 1.5 * whole.smelters() as f64;
    let (w, h) = whole.size();
    whole.name = format!("{w}x{h} k={}", whole.smelters());
    Ok(whole)
}

pub fn piece(name: &str) -> Result<Plan, String> {
    let dir = std::env::var("PIECES").unwrap_or(concat!(env!("CARGO_MANIFEST_DIR"), "/pieces").into());
    let f = format!("{dir}/{name}.txt");
    Ok(read(&std::fs::read_to_string(&f).map_err(|e| format!("{f}: {e}"))?))
}

/// The end piece for the remainder, then the modules.
pub fn make(k: usize) -> Result<Print, String> {
    if k == 0 { return Err("no smelters".into()); }
    let (n, rest) = (k / 20, k % 20);
    let mut error = String::new();
    for flip in [false, true] {
        let mut pieces = vec![];
        if rest > 0 { pieces.push(piece(&format!("end{rest:02}"))?); }
        for _ in 0..n {
            let m = piece("half")?.pair();
            pieces.push(if flip { m.flip() } else { m });
        }
        match glue(&pieces) { Ok(p) => return Ok(p), Err(e) => error = e }
    }
    Err(error)
}
