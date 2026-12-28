//! Density of strips with the cell automaton: explore, solve, certify.

use crate::cell::*;
use std::collections::HashMap;
use std::hash::{BuildHasherDefault, Hasher};

#[derive(Default, Clone, Copy)]
pub struct Mix(u64);
impl Hasher for Mix {
    fn finish(&self) -> u64 {
        self.0
    }
    fn write(&mut self, _: &[u8]) {
        unreachable!()
    }
    fn write_u128(&mut self, v: u128) {
        let a = (v as u64).wrapping_mul(0x9E3779B97F4A7C15) ^ ((v >> 64) as u64);
        let b = (a ^ (a >> 32)).wrapping_mul(0xD6E8FEB86659FD93);
        self.0 = b ^ (b >> 32);
    }
}
type Map = HashMap<u128, u32, BuildHasherDefault<Mix>>;
const SH: usize = 64;
const TH: usize = 4;

fn shard(k: u128) -> usize {
    let mut h = Mix(0);
    h.write_u128(k);
    (h.0 >> 40) as usize % SH
}

/// Edge payload: smelters<<1 | empty.
#[derive(Clone, Copy)]
pub struct Edge {
    pub to: u32,
    pub pay: u8,
}

/// Layer r holds the states before row r is filled; an edge fills one cell.
#[derive(Default)]
pub struct Layer {
    maps: Vec<Map>,
    pub keys: Vec<u128>,
    pub off: Vec<u64>,
    pub edges: Vec<Edge>,
}

pub struct G {
    pub o: Opt,
    pub l: Vec<Layer>,
    /// states of layer 0 after a first column, with (smelters, empties)
    pub first: Vec<(u32, u32, u32)>,
    /// (state of layer 0, smelters, empties) of last columns
    pub fin: Vec<(u32, u32, u32)>,
}

/// Successor through one middle-column cell, normalised.
pub fn succ(o: &Opt, s: &St, r: usize, c: C) -> Option<(u128, u8)> {
    let (n, dk, e) = place(o, s, r, c, false, false)?;
    Some((boundary(o, n, r)?, (dk << 1 | e) as u8))
}
fn boundary(o: &Opt, n: St, r: usize) -> Option<u128> {
    if r + 1 < o.w {
        return Some(n.key());
    }
    let n = n.next_column(o)?;
    Some(if o.flip { n.key().min(n.flipped(o).key()) } else { n.key() })
}

/// All ways to fill a first or last column from a state.
pub fn column(o: &Opt, s: St, first: bool, last: bool) -> Vec<(St, u32, u32)> {
    let mut v = vec![(s, 0, 0)];
    for r in 0..o.w {
        let mut n = vec![];
        for (s, k, e) in &v {
            for &c in &CELLS {
                if let Some((t, dk, de)) = place(o, s, r, c, first, last) {
                    n.push((t, k + dk, e + de));
                }
            }
        }
        n.sort_by_key(|x| (x.0.key(), x.1, x.2));
        n.dedup_by_key(|x| (x.0.key(), x.1, x.2));
        v = n;
    }
    v
}

impl G {
    fn intern(l: &mut Layer, k: u128) -> u32 {
        let n = l.keys.len() as u32;
        let m = &mut l.maps[shard(k)];
        *m.entry(k).or_insert_with(|| {
            l.keys.push(k);
            n
        })
    }

    pub fn build(o: Opt) -> G {
        let w = o.w;
        let mut l: Vec<Layer> = (0..w)
            .map(|_| Layer { maps: vec![Map::default(); SH], off: vec![0], ..Default::default() })
            .collect();
        let mut first = vec![];
        for (s, k, e) in column(&o, St::start(&o), true, false) {
            if let Some(q) = boundary(&o, s, w - 1) {
                first.push((Self::intern(&mut l[0], q), k, e));
            }
        }
        first.sort();
        first.dedup();
        let mut done = vec![0usize; w];
        loop {
            let mut any = false;
            for r in 0..w {
                let (a, b) = (done[r], l[r].keys.len());
                if a == b {
                    continue;
                }
                any = true;
                done[r] = b;
                let mut x = a;
                while x < b {
                    let y = (x + 2_000_000).min(b);
                    let src = &l[r].keys[x..y];
                    let step = src.len().div_ceil(TH);
                    let parts: Vec<(Vec<u8>, Vec<(u128, u8)>)> = std::thread::scope(|sc| {
                        let hs: Vec<_> = src
                            .chunks(step)
                            .map(|ch| {
                                sc.spawn(move || {
                                    let (mut cnt, mut out) = (vec![], vec![]);
                                    for &k in ch {
                                        let s = St::from_key(k);
                                        let n0 = out.len();
                                        for &c in &CELLS {
                                            if let Some(e) = succ(&o, &s, r, c) {
                                                out.push(e);
                                            }
                                        }
                                        out[n0..].sort_unstable();
                                        let mut m = n0;
                                        for i in n0..out.len() {
                                            if i == n0 || out[i] != out[m - 1] {
                                                out[m] = out[i];
                                                m += 1;
                                            }
                                        }
                                        out.truncate(m);
                                        cnt.push((m - n0) as u8);
                                    }
                                    (cnt, out)
                                })
                            })
                            .collect();
                        hs.into_iter().map(|h| h.join().unwrap()).collect()
                    });
                    let nr = (r + 1) % w;
                    for (cnt, out) in parts {
                        let mut p = 0;
                        for c in cnt {
                            for &(k, pay) in &out[p..p + c as usize] {
                                let to = Self::intern(&mut l[nr], k);
                                l[r].edges.push(Edge { to, pay });
                            }
                            p += c as usize;
                            let e = l[r].edges.len() as u64;
                            l[r].off.push(e);
                        }
                    }
                    x = y;
                }
            }
            if !any {
                break;
            }
        }
        for q in l.iter_mut() {
            q.maps = vec![];
        }
        let mut fin = vec![];
        for (i, &k) in l[0].keys.iter().enumerate() {
            let mut v: Vec<(u32, u32)> = column(&o, St::from_key(k), false, true)
                .into_iter()
                .filter(|x| x.0.closed())
                .map(|x| (x.1, x.2))
                .collect();
            v.sort();
            v.dedup();
            fin.extend(v.into_iter().map(|(a, b)| (i as u32, a, b)));
        }
        G { o, l, first, fin }
    }

    /// Which states can still reach a last column.
    pub fn live(&self) -> Vec<Vec<bool>> {
        let w = self.o.w;
        let mut v: Vec<Vec<bool>> = self.l.iter().map(|q| vec![false; q.keys.len()]).collect();
        for f in &self.fin {
            v[0][f.0 as usize] = true;
        }
        loop {
            let mut ch = false;
            for r in (0..w).rev() {
                let nr = (r + 1) % w;
                for i in 0..self.l[r].keys.len() {
                    if !v[r][i] && self.out(r, i).iter().any(|e| v[nr][e.to as usize]) {
                        v[r][i] = true;
                        ch = true;
                    }
                }
            }
            if !ch {
                return v;
            }
        }
    }
    #[inline]
    pub fn out(&self, r: usize, i: usize) -> &[Edge] {
        &self.l[r].edges[self.l[r].off[i] as usize..self.l[r].off[i + 1] as usize]
    }

    /// Shortest-path potentials for cell cost m - lam*empty - rho*smelters,
    /// or the (cells, empties, smelters) of a negative cycle.
    pub fn solve(&self, live: &[Vec<bool>], m: i64, lam: i64, rho: i64) -> Result<Vec<Vec<i32>>, (i64, i64, i64)> {
        let w = self.o.w;
        let mut d: Vec<Vec<i32>> = self.l.iter().map(|q| vec![0; q.keys.len()]).collect();
        let mut par: Vec<Vec<u32>> = self.l.iter().map(|q| vec![u32::MAX; q.keys.len()]).collect();
        let mut dirty: Vec<Vec<bool>> = live.to_vec();
        for sweep in 1.. {
            let mut ch = false;
            for r in 0..w {
                let nr = (r + 1) % w;
                let src: Vec<i32> = if w == 1 { d[r].clone() } else { vec![] };
                let _ = src;
                for i in 0..self.l[r].keys.len() {
                    if !dirty[r][i] {
                        continue;
                    }
                    dirty[r][i] = false;
                    let di = d[r][i];
                    for e in self.out(r, i) {
                        let j = e.to as usize;
                        if !live[nr][j] {
                            continue;
                        }
                        let c = (m - lam * (e.pay & 1) as i64 - rho * (e.pay >> 1) as i64) as i32;
                        if di + c < d[nr][j] {
                            d[nr][j] = di + c;
                            par[nr][j] = i as u32;
                            dirty[nr][j] = true;
                            ch = true;
                        }
                    }
                }
            }
            if !ch {
                return Ok(d);
            }
            if sweep % 8 == 0 {
                if let Some(c) = self.cycle(&par, m, lam, rho) {
                    return Err(c);
                }
            }
        }
        unreachable!()
    }

    /// Draw a tight cycle for optimal potentials (needs flip = false).
    pub fn draw(&self, live: &[Vec<bool>], m: i64, lam: i64, rho: i64, d: &[Vec<i32>], reps: usize) -> Vec<String> {
        // depth-first search for a cycle in the graph of tight edges
        let w = self.o.w;
        let mut col: Vec<Vec<u8>> = self.l.iter().map(|q| vec![0; q.keys.len()]).collect();
        let tight = |r: usize, i: usize| -> Vec<(usize, u8)> {
            let nr = (r + 1) % w;
            self.out(r, i)
                .iter()
                .filter(|e| live[nr][e.to as usize])
                .filter(|e| {
                    let c = m - lam * (e.pay & 1) as i64 - rho * (e.pay >> 1) as i64;
                    d[r][i] as i64 + c == d[nr][e.to as usize] as i64
                })
                .map(|e| (e.to as usize, e.pay))
                .collect()
        };
        for s in 0..self.l[0].keys.len() {
            if !live[0][s] || col[0][s] != 0 {
                continue;
            }
            let mut path: Vec<(usize, Vec<(usize, u8)>)> = vec![(s, tight(0, s))];
            let mut pays: Vec<u8> = vec![];
            col[0][s] = 1;
            while let Some(top) = path.last_mut() {
                let r = top.1.pop();
                let depth = path.len() - 1;
                match r {
                    None => {
                        let (i, _) = path.pop().unwrap();
                        col[depth % w][i] = 2;
                        pays.pop();
                    }
                    Some((j, pay)) => {
                        let nr = (depth + 1) % w;
                        if col[nr][j] == 1 {
                            // cycle: from the earlier visit of (nr, j) to here
                            let at = (0..=depth).find(|&x| x % w == nr && path[x].0 == j).unwrap();
                            let mut seq: Vec<usize> = path[at..].iter().map(|x| x.0).collect();
                            let mut ps: Vec<u8> = pays[at..].to_vec();
                            ps.push(pay);
                            let rot = (w - nr) % w;
                            seq.rotate_left(rot);
                            ps.rotate_left(rot);
                            return self.render(&seq, &ps, reps);
                        }
                        if col[nr][j] == 0 {
                            col[nr][j] = 1;
                            pays.push(pay);
                            path.push((j, tight(nr, j)));
                        }
                    }
                }
            }
        }
        vec!["no tight cycle".into()]
    }
    fn render(&self, seq: &[usize], ps: &[u8], reps: usize) -> Vec<String> {
        let w = self.o.w;
        let n = seq.len();
        let mut rows = vec![String::new(); w];
        for t in 0..n * reps {
            let r = t % w;
            let (i, j, pay) = (seq[t % n], seq[(t + 1) % n], ps[t % n]);
            let s = St::from_key(self.l[r].keys[i]);
            let c = CELLS
                .iter()
                .find(|&&c| succ(&self.o, &s, r, c) == Some((self.l[(r + 1) % w].keys[j], pay)))
                .unwrap();
            rows[w - 1 - r].push(match *c {
                C::Empty => '.',
                C::Smelter => '#',
                C::Sil(d) => ['>', '^', '<', 'v'][d as usize],
                C::Feed(d, _) => ['}', 'A', '{', 'V'][d as usize],
            });
        }
        rows
    }

    /// Best cycle of the parent graph (every such cycle is negative).
    fn cycle(&self, par: &[Vec<u32>], m: i64, lam: i64, rho: i64) -> Option<(i64, i64, i64)> {
        let w = self.o.w;
        let n = par[0].len();
        let up = |i: usize| -> Option<(usize, i64, i64)> {
            let (mut j, mut e, mut k) = (i, 0, 0);
            for r in (0..w).rev() {
                let nr = (r + 1) % w;
                let p = par[nr][j];
                if p == u32::MAX {
                    return None;
                }
                let pay = self
                    .out(r, p as usize)
                    .iter()
                    .filter(|x| x.to as usize == j)
                    .map(|x| ((m - lam * (x.pay & 1) as i64 - rho * (x.pay >> 1) as i64), x.pay))
                    .min()
                    .unwrap()
                    .1;
                e += (pay & 1) as i64;
                k += (pay >> 1) as i64;
                j = p as usize;
            }
            Some((j, e, k))
        };
        let mut mark = vec![0u32; n];
        let mut best: Option<(f64, (i64, i64, i64))> = None;
        for s in 0..n {
            let ep = s as u32 + 1;
            let mut x = s;
            while mark[x] == 0 {
                mark[x] = ep;
                match up(x) {
                    None => break,
                    Some((p, _, _)) => x = p,
                }
            }
            if mark[x] == ep && up(x).is_some() {
                let (mut y, mut a, mut e, mut k) = (x, 0, 0, 0);
                loop {
                    let Some((p, de, dk)) = up(y) else { break };
                    a += w as i64;
                    e += de;
                    k += dk;
                    y = p;
                    if y == x {
                        break;
                    }
                }
                if y == x && k > 0 && m * a - lam * e - rho * k < 0 {
                    let v = (m * a - lam * e) as f64 / k as f64;
                    if best.map_or(true, |b| v < b.0) {
                        best = Some((v, (a, e, k)));
                    }
                }
            }
        }
        best.map(|b| b.1)
    }

    /// Largest rho = p/q (area per smelter, crediting an/ad per empty cell).
    pub fn density(&self, live: &[Vec<bool>], an: i64, ad: i64) -> (i64, i64, i64, Vec<Vec<i32>>, (i64, i64, i64)) {
        // start above any possible value; Dinkelbach steps down on cycles
        let (mut p, mut q) = (20i64 * ad, 1i64);
        let mut cyc = (0, 0, 0);
        loop {
            // cost scaled by ad*q
            let (m, lam, rho) = (ad * q, an * q, p);
            match self.solve(live, m, lam, rho) {
                Ok(d) => return (m, lam, rho, d, cyc),
                Err((a, e, k)) => {
                    cyc = (a, e, k);
                    p = ad * a - an * e;
                    q = k;
                    let g = gcd(p, q);
                    p /= g;
                    q /= g;
                }
            }
        }
    }
}

pub fn gcd(a: i64, b: i64) -> i64 {
    if b == 0 { a.abs() } else { gcd(b, a % b) }
}

pub fn run(o: Opt) {
    let t = std::time::Instant::now();
    let g = G::build(o);
    let live = g.live();
    let n: usize = g.l.iter().map(|q| q.keys.len()).sum();
    let e: usize = g.l.iter().map(|q| q.edges.len()).sum();
    let nl: usize = live.iter().flatten().filter(|&&x| x).count();
    println!(
        "w={} noleak={} power={} columns-states={} states={} live={} edges={} built {:.1}s",
        o.w, o.noleak, o.power, g.l[0].keys.len(), n, nl, e, t.elapsed().as_secs_f64()
    );
    let mut best: Option<(f64, i64)> = None;
    for a in 0..=4i64 {
        let (m, lam, rho, d, cyc) = g.density(&live, a, 4);
        // 13 smelters per node (README): area*m >= rho*k + lam*E + const
        let v = (rho as f64 + lam as f64 / 13.0) / m as f64;
        let cost = |k: u32, e: u32| m * o.w as i64 - lam * e as i64 - rho * k as i64;
        let al = g.first.iter().filter(|x| live[0][x.0 as usize]).map(|x| cost(x.1, x.2) - d[0][x.0 as usize] as i64).min().unwrap();
        let be = g.fin.iter().map(|x| cost(x.1, x.2) + d[0][x.0 as usize] as i64).min().unwrap();
        println!(
            "  lam={}/4: {}*area >= {}*k + {}*E + {}   per smelter {:.5}   tight cycle: {} cells, {} empty, {} smelters   {:.1}s",
            a, m, rho, lam, al + be, v, cyc.0, cyc.1, cyc.2, t.elapsed().as_secs_f64()
        );
        if !o.flip {
            for r in g.draw(&live, m, lam, rho, &d, 2) {
                println!("    {}", r);
            }
        }
        if best.map_or(true, |b| v > b.0 + 1e-12) {
            best = Some((v, a));
        }
    }
    println!("  BEST per smelter {:.5} at lam={}/4", best.unwrap().0, best.unwrap().1);
}

/// Least length of a strip of width w for each k (bit k set = possible),
/// forward over columns; at least one cell must be empty (a node). For k <= 13
/// and power off this is what `exact` computes.
pub fn lengths(o: Opt, maxlen: usize) {
    let mut cur: HashMap<u128, u128, BuildHasherDefault<Mix>> = HashMap::default();
    for (s, k, e) in column(&o, St::start(&o), true, false) {
        if let Some(q) = boundary(&o, s, o.w - 1) {
            *cur.entry(q).or_default() |= 1 << (k + 64 * e.min(1));
        }
    }
    let mut best = vec![0usize; 64];
    let mut tails: HashMap<u128, u128, BuildHasherDefault<Mix>> = HashMap::default();
    for len in 2..=maxlen {
        let mut m = 0u64;
        for (&q, &b) in &cur {
            let t = *tails.entry(q).or_insert_with(|| {
                column(&o, St::from_key(q), false, true).iter().filter(|x| x.0.closed()).fold(0, |a, x| a | 1 << (x.1 + 64 * x.2.min(1)))
            });
            // a last column starts no smelter
            if t & 1 != 0 {
                m |= (b >> 64) as u64;
            }
            if t >> 64 & 1 != 0 {
                m |= b as u64 | (b >> 64) as u64;
            }
        }
        for k in 1..14 {
            if m >> k & 1 == 1 && best[k] == 0 {
                best[k] = len;
                println!("w={} k={} min_len={}", o.w, k, len);
            }
        }
        for r in 0..o.w {
            let mut n: HashMap<u128, u128, BuildHasherDefault<Mix>> = HashMap::default();
            for (&q, &b) in &cur {
                let s = St::from_key(q);
                for &c in &CELLS {
                    if let Some((t, pay)) = succ(&o, &s, r, c) {
                        let b = if pay & 1 == 1 { (b | b >> 64) << 64 } else { b };
                        *n.entry(t).or_default() |= b << (pay >> 1);
                    }
                }
            }
            cur = n;
        }
    }
}
