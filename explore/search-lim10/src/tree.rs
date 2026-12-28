//! Branch and bound over what each free cell is. Every leaf keeps multipliers that bound theta below 1.
use crate::cuts::Graph;
use crate::lp::{bound, Lp, Row, Solver, ONE};
use crate::model::*;

/// A finished search below one tiling.
pub enum Node {
    /// multipliers that prove theta < 1
    Leaf(Vec<(u32, i64)>),
    /// the columns in `off` are 0 in the first branch; the others of `all` are 0 in the second
    Split { all: Vec<usize>, off: Vec<usize>, kids: Box<[Node; 2]> },
    /// left for later; its place is in `Search::open`
    Open,
}

pub enum End { Refuted(Node), Found(Vec<f64>), GaveUp }

pub struct Search<'a> { pub m: &'a Model, /// the model's rows and the cuts found on the way
    pub lp: Lp, graph: Option<Graph>, pub s: Solver, pub ub: Vec<i64>, pub nodes: u64, pub limit: u64, pub tries: usize, pub rounds: usize, /// the columns set to 0 above here
    pub path: Vec<Vec<usize>>, pub open: Vec<Vec<Vec<usize>>>, /// closed share of the tree, a half for each split
    pub closed: f64 }

impl<'a> Search<'a> {
    pub fn new(m: &'a Model, limit: u64) -> Self { Search { m, lp: m.lp.clone(), graph: None, s: Solver::new(&m.lp), ub: m.lp.ub.clone(), nodes: 0, limit, rounds: std::env::var("ROUNDS").ok().and_then(|s| s.parse().ok()).unwrap_or(3), path: vec![], open: vec![], closed: 0.0, tries: std::env::var("TRIES").ok().and_then(|s| s.parse().ok()).unwrap_or(1) } }

    /// Uses the rows of `cuts`.
    pub fn with_cuts(mut self, g: &crate::geo::Geo) -> Self { self.graph = Some(Graph::new(g, self.m)); self }

    /// Goes to the place an open part was left at.
    pub fn enter(&mut self, path: Vec<Vec<usize>>) {
        for zero in &path { for &c in zero { self.ub[c] = 0; } self.s.set(zero, &self.ub); }
        self.path = path;
    }

    /// Sets of columns of which exactly (or at most) one is 1.
    fn groups(&self) -> impl Iterator<Item = Vec<(usize, usize)>> + '_ {
        // (column, class)
        self.m.ty.iter().map(|v| v.iter().map(|&(t, z)| (z, t.class())).collect())
            .chain(self.m.port.iter().map(|p| p.iter().flatten().map(|&z| (z, 0)).collect()))
            .chain([vec![(self.m.count[0], 0), (self.m.count[1], 1)]])
            .chain(self.m.extra.iter().map(|e| e.iter().map(|&z| (z, 0)).collect()))
    }

    /// Splits worth trying: how far the solution is from it, the columns set to 0 in the first branch, and all
    /// of the group.
    fn splits(&self) -> Vec<(f64, Vec<usize>, Vec<usize>)> {
        let mut out = vec![];
        let cells = self.m.ty.len();
        for (at, g) in self.groups().enumerate() {
            // where the inlets are comes first, then the nodes, then what the inlets are
            let inlet = at < cells && self.m.port.iter().any(|p| p[at].is_some_and(|z| self.s.x[z] > 1.0 - 1e-6));
            let first = if at > cells + 2 { 0.0 } else if at >= cells { 40.0 } else if inlet { 20.0 } else { 0.0 };
            let open: Vec<(usize, usize)> = g.into_iter().filter(|c| self.ub[c.0] == 1).collect();
            if open.len() < 2 { continue; }
            let x = |c: usize| self.s.x[c].clamp(0.0, 1.0);
            let all: Vec<usize> = open.iter().map(|c| c.0).collect();
            let mut push = |score: f64, keep: &dyn Fn(&(usize, usize)) -> bool| {
                let off: Vec<usize> = open.iter().filter(|c| !keep(c)).map(|c| c.0).collect();
                if off.len() < all.len() && !off.is_empty() { out.push((score, off, all.clone())); }
            };
            let mut class = [0.0f64; CLASSES];
            for &(c, k) in &open { class[k] += x(c); }
            let mut mixed = false;
            for k in 0..CLASSES {
                let far = class[k].min(1.0 - class[k]);
                if far > 1e-6 { mixed = true; push(first + 1.0 + far + if k == 0 && at < cells { 30.0 } else { 0.0 }, &|c| c.1 == k); }
            }
            if !mixed { for &(c, _) in &open { let far = x(c).min(1.0 - x(c)); if far > 1e-6 { push(first + far, &|d| d.0 == c); } } }
        }
        out.sort_by(|a, b| b.0.total_cmp(&a.0));
        if let Some(top) = out.first().map(|b| b.0) { out.retain(|b| b.0 > top - 5.0); }
        out
    }

    /// Some split, without a solution to go by.
    fn any(&self) -> Option<(Vec<usize>, Vec<usize>)> {
        self.groups().filter_map(|g| {
            let all: Vec<usize> = g.into_iter().map(|c| c.0).filter(|&c| self.ub[c] == 1).collect();
            (all.len() > 1).then(|| (all[1..].to_vec(), all))
        }).min_by_key(|s| s.1.len())
    }

    /// The next split. Tries the likely ones for a few iterations each.
    fn pick(&mut self) -> Option<(Vec<usize>, Vec<usize>)> {
        let mut v = self.splits();
        if v.is_empty() { return None; }
        v.truncate(self.tries.max(1));
        if v.len() > 1 {
            let now = self.s.x[0];
            let basis = self.s.basis();
            let mut best = (-1.0, 0);
            for (i, (_, off, all)) in v.iter().enumerate() {
                let mut gain = [0.0; 2];
                for b in 0..2 {
                    let zero: Vec<usize> = if b == 0 { off.clone() } else { all.iter().copied().filter(|c| !off.contains(c)).collect() };
                    for &c in &zero { self.ub[c] = 0; }
                    self.s.set(&zero, &self.ub);
                    // what lies below 1 is worth no more
                    gain[b] = (now - self.s.probe(60).unwrap_or(now).max(0.999)).max(0.0);
                    for &c in &zero { self.ub[c] = 1; }
                    self.s.set(&zero, &self.ub);
                    self.s.restore(&basis);
                }
                let score = gain[0].max(1e-4) * gain[1].max(1e-4);
                if score > best.0 { best = (score, i); }
            }
            v.swap(0, best.1);
        }
        let b = v.swap_remove(0);
        Some((b.1, b.2))
    }

    pub fn run(&mut self) -> End {
        if self.nodes >= self.limit { self.open.push(self.path.clone()); return End::Refuted(Node::Open); }
        self.nodes += 1;
        let (mut y, mut good) = self.s.solve();
        for _ in 0..self.rounds {
            let Some(graph) = &self.graph else { break };
            if !good || bound(&self.lp, &self.ub, &y) < ONE { break; }
            let cuts = graph.find(&self.s.x, 0.1);
            if cuts.is_empty() { break; }
            for (v, c) in cuts.into_iter().take(12) {
                // whether the smelter runs <= the sum
                let mut terms: Vec<(usize, i64)> = vec![(v, 1)];
                terms.extend(c.into_iter().map(|c| (c, -1)));
                let r = Row { terms, rhs: 0, eq: false };
                self.s.add(&r);
                self.lp.rows.push(r);
            }
            (y, good) = self.s.solve();
        }
        if bound(&self.lp, &self.ub, &y) < ONE { self.closed += 0.5f64.powi(self.path.len() as i32); return End::Refuted(Node::Leaf(y)); }
        if self.nodes % std::env::var("DEBUG").ok().and_then(|s| s.parse().ok()).unwrap_or(400u64) == 0 && std::env::var("DEBUG").is_ok() {
            eprintln!("--- depth {} theta {:.3}", self.path.len(), self.s.x[0]);
            for (c, v) in self.m.ty.iter().enumerate() {
                let open = v.iter().filter(|t| self.ub[t.1] == 1).count();
                let s: Vec<_> = v.iter().filter(|t| self.s.x[t.1] > 0.005).map(|t| format!("{:?} {:.2}", t.0, self.s.x[t.1])).collect();
                let p: Vec<_> = (0..2).filter(|&i| self.m.port[i][c].is_some_and(|z| self.s.x[z] > 0.01)).map(|i| format!("{} {:.2}", ["coal", "sand"][i], self.s.x[self.m.port[i][c].unwrap()])).collect();
                eprintln!("{c:3} open {open:2} {} {}", s.join(", "), p.join(" "));
            }
        }
        let split = if good { self.pick() } else { self.any() };
        let Some((off, all)) = split else {
            if !good { return End::GaveUp; }
            return End::Found(self.s.x.clone()) };
        let mut kids = vec![];
        let basis = self.s.basis();
        for b in 0..2 {
            if b == 1 { self.s.restore(&basis); }
            let zero: Vec<usize> = if b == 0 { off.clone() } else { all.iter().copied().filter(|c| !off.contains(c)).collect() };
            for &c in &zero { self.ub[c] = 0; }
            self.s.set(&zero, &self.ub);
            self.path.push(zero.clone());
            let r = self.run();
            self.path.pop();
            for &c in &zero { self.ub[c] = 1; }
            self.s.set(&zero, &self.ub);
            match r { End::Refuted(n) => kids.push(n), other => return other }
        }
        let b = kids.pop().unwrap();
        let a = kids.pop().unwrap();
        End::Refuted(Node::Split { all, off, kids: Box::new([a, b]) })
    }
}
