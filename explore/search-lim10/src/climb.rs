//! Simulated annealing in sim2 over the blocks in the free tiles of a tiling. It only finds prints; it excludes nothing.
use crate::geo::{Geo, Side::*};
use sim2::{print::*, Block as B, Options, Place};

#[derive(Clone, Copy, PartialEq)]
struct Cell { block: B, rot: usize, item: Option<u8>, to: usize }
#[derive(Clone)]
struct State { cells: Vec<Cell>, port: [(usize, usize); 2], outs: Vec<[bool; 4]> }

pub struct Climb<'a> { g: &'a Geo, /// the request, silicon a second
    want: f64, rng: u64, pub tried: u64 }

impl<'a> Climb<'a> {
    pub fn new(g: &'a Geo, want: f64, seed: u64) -> Self { Climb { g, want, rng: seed.wrapping_mul(0x9E3779B97F4A7C15) | 1, tried: 0 } }
    fn next(&mut self, n: usize) -> usize {
        self.rng ^= self.rng << 13;
        self.rng ^= self.rng >> 7;
        self.rng ^= self.rng << 17;
        ((self.rng >> 20) as usize) % n
    }
    fn cell(&mut self, c: usize) -> Cell {
        let g = self.g;
        let far = |l: i32| -> Vec<usize> { (0..g.free.len()).filter(|&b| crate::model::toward(g.free[c], g.free[b]).is_some_and(|t| t.1 <= l)).collect() };
        let mut v = Cell { block: B::Unloader, rot: self.next(4), item: [None, Some(0), Some(1), Some(2)][self.next(4)], to: usize::MAX };
        let (phase, bridge) = (far(12), far(4));
        match self.next(24) {
            0..=8 => {}
            9..=10 => v.block = B::Sorter,
            11..=12 => v.block = B::InvertedSorter,
            13 => v.block = [B::Overflow, B::Underflow][self.next(2)],
            14 => v.block = B::Router,
            15 => v.block = B::Junction,
            16..=17 => v.block = [B::Titanium, B::Armored][self.next(2)],
            18 => v.block = B::Plastanium,
            19 => v.block = B::Phase,
            20..=21 => { v.block = B::Phase; if !phase.is_empty() { v.to = phase[self.next(phase.len())]; } }
            22 => { v.block = B::Bridge; if !bridge.is_empty() { v.to = bridge[self.next(bridge.len())]; } }
            _ => v.block = B::Node,
        }
        v
    }
    fn print(&self, s: &State) -> Print {
        let g = self.g;
        let mut p = Print { want: self.want, name: format!("{} in {}x{}", self.want, g.w, g.h), ..Print::default() };
        let smelters: Vec<Place> = g.smelters.iter().map(|&(x, y)| Place::new(B::Smelter, x, y, 0)).collect();
        // each consumer once, by the first node that reaches it
        let mut done = vec![false; smelters.len() + g.free.len()];
        for (c, v) in s.cells.iter().enumerate() {
            let (a, b) = g.free[c];
            let mut t = Place::new(v.block, a, b, 0);
            match v.block {
                B::Node => {
                    let mut l = vec![];
                    for (i, &q) in g.smelters.iter().enumerate() {
                        if g.side[c].contains(&Smelter(i)) { done[i] = true; }
                        if !done[i] && l.len() < 9 && g.laser(c, q, 2) { done[i] = true; l.push(q); }
                    }
                    for (j, w) in s.cells.iter().enumerate() {
                        let d = &mut done[smelters.len() + j];
                        if j == c || !(w.block == B::Phase && w.to != usize::MAX || w.block == B::Node && j < c) || *d { continue; }
                        if g.side[c].contains(&Free(j)) && w.block == B::Phase { *d = true; continue; }
                        if l.len() < 10 && g.laser(c, g.free[j], 1) { *d = true; l.push(g.free[j]); }
                    }
                    t.links = Some(l);
                    p.nodes.push((a, b));
                }
                B::Phase | B::Bridge => if v.to != usize::MAX && s.cells[v.to].block == v.block { t.to = Some(g.free[v.to]); },
                B::Titanium | B::Armored | B::Plastanium => t.rot = v.rot,
                B::Unloader | B::Sorter | B::InvertedSorter => t.item = v.item,
                _ => {}
            }
            p.tiles.push(t);
        }
        p.tiles.extend(smelters);
        for i in 0..2 {
            let (c, d) = s.port[i];
            p.inlets.push(Inlet { item: [sim2::COAL, sim2::SAND][i], x: g.free[c].0, y: g.free[c].1, from: d, rate: [1.0, 2.0][i] * self.want });
        }
        for (c, o) in s.outs.iter().enumerate() { for d in 0..4 {
            if o[d] && !s.port.contains(&(c, d)) && s.cells[c].block != B::Node { p.outlets.push(Outlet { x: g.free[c].0, y: g.free[c].1, side: d }); }
        } }
        p
    }
    fn rate(&mut self, p: &Print, o: &Options, seconds: u64) -> f64 {
        self.tried += 1;
        match p.measure(o, seconds) {
            Ok(r) => r.rate / self.want - match r.status { "wrong item" | "leak" => 0.3, "unpowered" => 0.2, _ => 0.0 },
            Err(_) => -1.0,
        }
    }
    /// The best print of one run of `seconds`, with its share of the request (the lowest over exact and larger supplies).
    pub fn run(&mut self, seconds: f64, start: Option<&Print>) -> (f64, Print) {
        let g = self.g;
        let n = g.free.len();
        let edges: Vec<(usize, usize)> = (0..n).flat_map(|c| (0..4).map(move |d| (c, d))).filter(|&(c, d)| g.side[c][d] == Out).collect();
        let mut s = State { cells: (0..n).map(|c| self.cell(c)).collect(), port: [edges[self.next(edges.len())], edges[self.next(edges.len())]], outs: vec![[false; 4]; n] };
        for &(c, d) in &edges { s.outs[c][d] = self.next(2) == 0; }
        if let Some(p) = start {
            let at = |q: (i32, i32)| g.free.iter().position(|&f| f == q).unwrap();
            for t in &p.tiles { if t.block != B::Smelter { s.cells[at((t.x, t.y))] = Cell { block: t.block, rot: t.rot, item: t.item, to: t.to.map_or(usize::MAX, at) }; } }
            for (i, l) in p.inlets.iter().enumerate() { s.port[i] = (at((l.x, l.y)), l.from); }
            s.outs = vec![[false; 4]; n];
            for o in &p.outlets { s.outs[at((o.x, o.y))][o.side] = true; }
        } else {
            let c = self.next(n);
            s.cells[c].block = B::Node;
        }
        for i in 0..2 { if [1.0, 2.0][i] * self.want > 11.0 { let c = s.port[i].0; if s.cells[c].block != B::Phase { s.cells[c] = Cell { block: B::Phase, rot: 0, item: None, to: usize::MAX }; } } }
        let clock = std::time::Instant::now();
        let ample = Options { supply: 1.2, ..Options::default() };
        let p = self.print(&s);
        let mut at = self.rate(&p, &Options::default(), 100);
        let mut best = (at.min(0.5), p);
        loop {
            let t = clock.elapsed().as_secs_f64() / seconds;
            if t > 1.0 { return best; }
            let heat = 0.06 * (1.0 - t) + 0.003;
            let mut q = s.clone();
            for _ in 0..1 + self.next(3) {
                match self.next(12) {
                    0 => { let i = self.next(2); q.port[i] = edges[self.next(edges.len())]; }
                    1..=2 => { let (c, d) = edges[self.next(edges.len())]; q.outs[c][d] ^= true; }
                    3 => { let (a, b) = (self.next(n), self.next(n)); q.cells.swap(a, b); }
                    4..=5 => { let c = self.next(n); q.cells[c].item = [None, Some(0), Some(1), Some(2)][self.next(4)]; q.cells[c].rot = self.next(4); }
                    _ => { let c = self.next(n); q.cells[c] = self.cell(c); }
                }
            }
            let k = self.want;
            for i in 0..2 {
                let c = q.port[i].0;
                if [1.0, 2.0][i] * k > 11.0 && q.cells[c].block != B::Phase { q.cells[c] = Cell { block: B::Phase, rot: 0, item: None, to: usize::MAX }; }
            }
            let p = self.print(&q);
            let r = self.rate(&p, &Options::default(), 100);
            if r >= at || ((r - at) / heat).exp() * 1e6 > self.next(1_000_000) as f64 {
                s = q;
                at = r;
                if r > best.0 {
                    let mut worst = r;
                    if r > 0.9 { worst = worst.min(self.rate(&p, &ample, 300)).min(self.rate(&p, &Options::default(), 600)); }
                    if worst > best.0 { best = (worst, p); if best.0 > 0.9995 { return best; } }
                }
            }
        }
    }
}
