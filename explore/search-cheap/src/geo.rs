//! Boxes, tilings by smelters, the types a free tile can have. Every tile not under a smelter is a "mover"
//! with a type, `Inert` (a node or nothing) being one of them.
use touch::D4;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum T {
    Wild,
    /// Nothing, or a power node: they differ only for a junction that points at them.
    Inert,
    /// The power node, where that matters. (cost: with the print's first node)
    Node,
    /// 0 plain, 1 titanium, 2 armored, 3 plastanium
    Belt(u8, u8),
    Junction,
    /// kind (0 bridge, 1 phase), target or 99
    Span(u8, u8),
    /// item (3: none), inverted
    Sorter(u8, bool),
    Router,
    /// true: underflow
    Gate(bool),
    Unloader(u8),
    /// one of the four tiles of a distributor
    Dist,
}
use T::*;
impl T {
    pub fn cost(self) -> i32 {
        match self {
            Wild | Inert | Node => 0,
            Belt(0, _) => 1,
            Belt(..) | Junction | Router => 3,
            Sorter(..) => 4,
            Gate(_) => 6,
            Span(0, _) => 12,
            Span(..) => 32,
            Unloader(_) => 55,
            Dist => 0, // counted with the geometry
        }
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Cell { Smelter(u8), Mover(u8), Inert }

#[derive(Clone)]
pub struct Geo {
    pub w: i32,
    pub h: i32,
    pub dist: Vec<[u8; 4]>,
    pub smelters: Vec<(i32, i32)>,
    pub movers: Vec<(i32, i32)>,
    pub side: Vec<[Option<Cell>; 4]>,
    pub touch: Vec<Vec<(u8, u8)>>,
}

fn tilings(w: i32, h: i32, k: usize) -> Vec<Vec<(i32, i32)>> {
    fn go(w: i32, h: i32, k: usize, c: i32, used: &mut Vec<bool>, s: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if s.len() == k { out.push(s.clone()); return; }
        for c in c..w * h {
            let (x, y) = (c % w, c / w);
            if x + 1 >= w || y + 1 >= h { continue; }
            let f = [c, c + 1, c + w, c + w + 1];
            if f.iter().any(|&i| used[i as usize]) { continue; }
            f.iter().for_each(|&i| used[i as usize] = true);
            s.push((x, y));
            go(w, h, k, c + 1, used, s, out);
            s.pop();
            f.iter().for_each(|&i| used[i as usize] = false);
        }
    }
    let mut out = vec![];
    go(w, h, k, 0, &mut vec![false; (w * h) as usize], &mut vec![], &mut out);
    out
}

/// The least drawing of a tiling under the symmetries of its box.
fn canon(w: i32, h: i32, s: &[(i32, i32)], d: &[(i32, i32)]) -> Vec<u8> {
    (0..if w == h { 8 } else { 4 }).map(|t| {
        let f = |x: i32, y: i32| { let x = if t & 1 == 1 { w - 1 - x } else { x }; let y = if t & 2 == 2 { h - 1 - y } else { y }; if t & 4 == 4 { (y, x) } else { (x, y) } };
        let mut g = vec![0u8; (w * h) as usize];
        for (v, l) in [(1, s), (2, d)] { for &(a, b) in l { let (p, q) = (f(a, b), f(a + 1, b + 1)); g[(p.1.min(q.1) * w + p.0.min(q.0)) as usize] = v; } }
        g
    }).min().unwrap()
}

pub fn geo_of(w: i32, h: i32, s: &[(i32, i32)], dist: &[(i32, i32)]) -> Geo {
    let covered = |x: i32, y: i32| s.iter().any(|&(a, b)| a <= x && x < a + 2 && b <= y && y < b + 2);
    let movers: Vec<(i32, i32)> = (0..w * h).map(|c| (c % w, c / w)).filter(|&(x, y)| !covered(x, y)).collect();
    let mut cell = vec![Cell::Inert; (w * h) as usize];
    for (i, &(a, b)) in s.iter().enumerate() { for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { cell[((b + dy) * w + a + dx) as usize] = Cell::Smelter(i as u8); } }
    for (i, p) in movers.iter().enumerate() { cell[(p.1 * w + p.0) as usize] = Cell::Mover(i as u8); }
    let side: Vec<[Option<Cell>; 4]> = movers.iter().map(|&(x, y)| std::array::from_fn(|d| {
        let (u, v) = (x + D4[d].0, y + D4[d].1);
        (0 <= u && u < w && 0 <= v && v < h).then(|| cell[(v * w + u) as usize])
    })).collect();
    // per smelter: (mover, side of the mover on which the smelter is)
    let touch = (0..s.len()).map(|i| (0..movers.len()).flat_map(|j| (0..4).filter(|&d| side[j][d] == Some(Cell::Smelter(i as u8))).map(|d| (j as u8, d as u8)).collect::<Vec<_>>()).collect()).collect();
    let at = |x: i32, y: i32| movers.iter().position(|&m| m == (x, y)).unwrap() as u8;
    let dist = dist.iter().map(|&(x, y)| [at(x, y), at(x + 1, y), at(x, y + 1), at(x + 1, y + 1)]).collect();
    Geo { w, h, dist, smelters: s.to_vec(), movers, side, touch }
}

/// Every tiling up to symmetry, with every choice of at most `most` distributors.
pub fn geos(w: i32, h: i32, k: usize, most: usize) -> Vec<Geo> {
    let mut seen = std::collections::HashSet::new();
    let mut out = vec![];
    for s in tilings(w, h, k) {
        let covered = |x: i32, y: i32| s.iter().any(|&(a, b)| a <= x && x < a + 2 && b <= y && y < b + 2);
        let sq: Vec<(i32, i32)> = (0..w * h).map(|c| (c % w, c / w)).filter(|&(x, y)| x + 1 < w && y + 1 < h && [(0, 0), (1, 0), (0, 1), (1, 1)].iter().all(|&(a, b)| !covered(x + a, y + b))).collect();
        let mut sets: Vec<Vec<(i32, i32)>> = vec![vec![]];
        let mut i = 0;
        while i < sets.len() {
            let c = sets[i].clone();
            i += 1;
            if c.len() == most { continue; }
            for &p in &sq {
                if c.last().is_none_or(|l| *l < p) && c.iter().all(|a| (a.0 - p.0).abs() > 1 || (a.1 - p.1).abs() > 1) { let mut n = c.clone(); n.push(p); sets.push(n); }
            }
        }
        for d in sets { if seen.insert(canon(w, h, &s, &d)) { out.push(geo_of(w, h, &s, &d)); } }
    }
    out
}

pub fn types(g: &Geo, j: usize) -> Vec<T> {
    let dist = |m: usize| g.dist.iter().any(|d| d.contains(&(m as u8)));
    if dist(j) { return vec![Dist]; }
    let mut v = vec![Inert, Junction, Router, Gate(false), Gate(true)];
    for i in 0..4 { v.push(Sorter(i, false)); v.push(Sorter(i, true)); v.push(Unloader(i)); }
    for b in 0..4 { for r in 0..4 { v.push(Belt(b, r)); } }
    for (kd, range) in [(0, 4), (1, 12)] {
        v.push(Span(kd, 99));
        for m in 0..g.movers.len() { if m != j && !dist(m) {
            let (p, q) = (g.movers[j], g.movers[m]);
            let d = if p.0 == q.0 { (p.1 - q.1).abs() } else if p.1 == q.1 { (p.0 - q.0).abs() } else { 99 };
            if d <= range { v.push(Span(kd, m as u8)); }
        } }
    }
    v
}

pub fn links_ok(t: &[T]) -> bool {
    t.iter().enumerate().all(|(j, x)| match *x {
        Span(k, to) if to != 99 => match t[to as usize] { Wild => true, Span(k2, t2) => k2 == k && t2 as usize != j, _ => false },
        _ => true,
    })
}
