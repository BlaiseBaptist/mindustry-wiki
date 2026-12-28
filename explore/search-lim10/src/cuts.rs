//! Rows that follow from the choice being a real print: take any part of the box with smelter s and without the inlet.
//! Coal (sand) must cross into it somewhere, so at least one crossing is there in full. The same for the silicon of s and
//! the way out. Found where the current fractional solution breaks them, by max-flow.
use crate::geo::{Geo, Side::*};
use crate::model::{toward, Model, Ty, Ty::*, SIL};

/// A way from one place to another, with sets of columns: in each set one is 1 if the way is used.
struct Way { from: usize, to: usize, by: Vec<Vec<usize>> }
/// Places: free cells, then smelters, then the world outside.
pub struct Graph { ways: Vec<Vec<Way>>, n: usize, k: usize, on: Vec<usize> }

fn offers(g: &Geo, c: usize, t: Ty, d: usize) -> bool {
    let _ = (g, c);
    match t {
        Belt(r) | Load(r) => r as usize == d,
        Stack(r) => r as usize != (d + 2) % 4,
        Junction | Gate | Router | Dist(_) | Unloader | PhaseEnd | BridgeEnd => true,
        Node | Phase(_) | Bridge(_) => false,
    }
}
fn accepts(g: &Geo, c: usize, t: Ty, d: usize) -> bool {
    match t {
        Belt(r) | Load(r) | Stack(r) => r as usize != (d + 2) % 4,
        Junction | Gate | Router | Dist(_) => true,
        Phase(b) | Bridge(b) => toward(g.free[c], g.free[b]).unwrap().0 as usize != (d + 2) % 4,
        Node | Unloader | PhaseEnd | BridgeEnd => false,
    }
}

impl Graph {
    pub fn new(g: &Geo, m: &Model) -> Graph {
        let (n, k) = (g.free.len(), g.smelters.len());
        let world = n + k;
        let cols = |c: usize, f: &dyn Fn(Ty) -> bool| -> Vec<usize> { m.ty[c].iter().filter(|t| f(t.0)).map(|t| t.1).collect() };
        let ways = (0..3).map(|i| {
            // with one item per store: a type that holds nothing, or the item is the store's own
            let own = |c: usize, f: &dyn Fn(Ty) -> bool| -> Option<Vec<usize>> {
                let w = m.only[c]?[i];
                if w == usize::MAX { return None; }
                let mut v = cols(c, &|t| matches!(t, Junction | Gate | Unloader) && f(t));
                v.push(w);
                Some(v)
            };
            let mut v = vec![];
            for c in 0..n {
                for d in 0..4 {
                    let give = |t: Ty| offers(g, c, t, d);
                    let mut by = vec![cols(c, &give)];
                    by.extend(own(c, &give));
                    match g.side[c][d] {
                        Free(b) => {
                            let take = |t: Ty| accepts(g, b, t, d);
                            by.push(cols(b, &take));
                            by.extend(own(b, &take));
                            v.push(Way { from: c, to: b, by });
                            // an unloader empties plastanium
                            v.push(Way { from: c, to: b, by: vec![cols(c, &|t| matches!(t, Stack(_))), cols(b, &|t| t == Unloader)] });
                        }
                        Smelter(s) => {
                            if i != SIL { v.push(Way { from: c, to: n + s, by }); }
                            let e = (d + 2) % 4;
                            let take = |t: Ty| t == Unloader || i == SIL && accepts(g, c, t, e);
                            let mut by = vec![cols(c, &take)];
                            by.extend(own(c, &take));
                            v.push(Way { from: n + s, to: c, by });
                        }
                        Out => if i == SIL { v.push(Way { from: c, to: world, by }); }
                    }
                }
                for &(t, z) in &m.ty[c] { if let Phase(b) | Bridge(b) = t { v.push(Way { from: c, to: b, by: vec![vec![z]] }); } }
                if i != SIL { if let Some(p) = m.port[i][c] { v.push(Way { from: world, to: c, by: vec![vec![p]] }); } }
            }
            v
        }).collect();
        Graph { ways, n, k, on: m.on.clone() }
    }

    /// Sets of columns of which at least one must be 1 if the smelter (the column for that comes first) runs at all, but which
    /// add up to less than that column in x, by more than `gap`.
    pub fn find(&self, x: &[f64], gap: f64) -> Vec<(usize, Vec<usize>)> {
        let places = self.n + self.k + 1;
        let world = places - 1;
        let mut out: Vec<(f64, usize, Vec<usize>)> = vec![];
        for i in 0..3 {
            let ways = &self.ways[i];
            // each way with its cheapest reason
            let best: Vec<(f64, usize)> = ways.iter().map(|w| w.by.iter().enumerate().map(|(j, v)| (v.iter().map(|&c| x[c].max(0.0)).sum::<f64>(), j)).min_by(|a, b| a.0.total_cmp(&b.0)).unwrap()).collect();
            for s in 0..self.k {
                let v = self.on[s];
                let below = x[v] - gap;
                if below <= 0.0 { continue; }
                let (a, b) = if i == SIL { (self.n + s, world) } else { (world, self.n + s) };
                let mut cap = vec![0.0; places * places];
                for (w, v) in ways.iter().zip(&best) { cap[w.from * places + w.to] += v.0; }
                let mut flow = 0.0;
                let side = loop {
                    let mut from = vec![usize::MAX; places];
                    from[a] = a;
                    let mut q = vec![a];
                    let mut h = 0;
                    while h < q.len() && from[b] == usize::MAX {
                        let u = q[h];
                        h += 1;
                        for v in 0..places { if from[v] == usize::MAX && cap[u * places + v] > 1e-7 { from[v] = u; q.push(v); } }
                    }
                    if from[b] == usize::MAX { break from; }
                    let mut f = f64::MAX;
                    let mut v = b;
                    while v != a { f = f.min(cap[from[v] * places + v]); v = from[v]; }
                    v = b;
                    while v != a { let u = from[v]; cap[u * places + v] -= f; cap[v * places + u] += f; v = u; }
                    flow += f;
                    if flow >= below { break vec![]; }
                };
                if side.is_empty() { continue; }
                // each column counts once
                let mut cut: Vec<usize> = vec![];
                for (w, v) in ways.iter().zip(&best) { if side[w.from] != usize::MAX && side[w.to] == usize::MAX { cut.extend(&w.by[v.1]); } }
                cut.sort();
                cut.dedup();
                let sum: f64 = cut.iter().map(|&c| x[c].max(0.0)).sum();
                if sum < below && !out.iter().any(|o| o.1 == v && o.2 == cut) { out.push((sum - x[v], v, cut)); }
            }
        }
        out.sort_by(|a, b| a.0.total_cmp(&b.0));
        out.into_iter().map(|o| (o.1, o.2)).collect()
    }
}
