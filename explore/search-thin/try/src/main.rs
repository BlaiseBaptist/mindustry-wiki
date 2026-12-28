//! Tries witnesses of `thin` as real prints: gives every cell a block that fits it, runs the print in sim2 and
//! climbs: change one or two cells, keep what makes more silicon. A random search: finding nothing proves nothing.
//! `try WITNESSES OUTDIR SECONDS THREADS`; a witness is the drawing `thin` prints, drawings separated by empty lines.
use sim2::{Place, print::{Inlet, Outlet, Print}, Block, Options, Via, COAL, SAND, SILICON};
use std::sync::{atomic::{AtomicU64, AtomicUsize, Ordering::Relaxed}, Mutex};
use std::time::Instant;

struct Rng(u64);
impl Rng {
    fn below(&mut self, n: usize) -> usize { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; (self.0 >> 11) as usize % n }
}

#[derive(Clone, PartialEq)]
struct Tile { block: Block, rot: usize, item: Option<u8>, to: Option<(i32, i32)> }
#[derive(Clone)]
struct Try { w: i32, h: i32, k: usize, smelters: Vec<(i32, i32)>, free: Vec<(i32, i32)>, cells: Vec<Tile>, coal: (usize, usize), sand: (usize, usize), out: (usize, usize), turn: bool }

impl Try {
    fn sides(&self, i: usize) -> Vec<usize> {
        let (x, y) = self.free[i];
        let mut v = vec![];
        for (d, on) in [x + 1 == self.w, y + 1 == self.h, x == 0, y == 0].into_iter().enumerate() { if on { v.push(d); } }
        v
    }
    fn rate(&self) -> f64 { 1.5 * (self.k as f64 - 1.0) + 0.05 }
    fn print(&self) -> Print {
        let mut tiles: Vec<Place> = self.smelters.iter().map(|&(x, y)| Place::new(Block::Smelter, x, y, 0)).collect();
        let mut nodes = vec![];
        for (&(x, y), t) in self.free.iter().zip(&self.cells) {
            let mut p = Place::new(t.block, x, y, t.rot);
            p.item = t.item;
            p.to = t.to;
            if t.block == Block::Node { nodes.push((x, y)); }
            tiles.push(p);
        }
        // just above what k - 1 smelters make
        let k = self.rate();
        let inlet = |item, (i, from): (usize, usize), rate| Inlet { item, x: self.free[i].0, y: self.free[i].1, from, rate };
        let mut outside = vec![];
        let mut inlets = vec![inlet(COAL, self.coal, k), inlet(SAND, self.sand, 2.0 * k)];
        if self.coal == self.sand {
            // both over one side: two outside phase conveyors in line, linked to the same tile, and a node for them
            let ((x, y), d) = (self.free[self.coal.0], self.coal.1);
            let at = |n: i32| (x + [1, 0, -1, 0][d] * n, y + [0, 1, 0, -1][d] * n);
            for (j, n) in [(0, 2), (1, 4)] {
                let (p, q) = at(n);
                let mut b = Place::new(Block::Phase, p, q, 0);
                b.to = Some((x, y));
                outside.push(b);
                inlets[j].x = p;
                inlets[j].y = q;
            }
            inlets[0].from = (d + if self.turn { 1 } else { 3 }) % 4;
            outside.push(Place::new(Block::Node, at(3).0, at(3).1, 0));
        }
        Print { name: format!("k{} {}x{}", self.k, self.w, self.h), tiles, outside, inlets,
            outlets: vec![Outlet { x: self.free[self.out.0].0, y: self.free[self.out.0].1, side: self.out.1 }], nodes, want: k }
    }
    fn random(&self, i: usize, r: &mut Rng) -> Tile {
        let item = [SAND, COAL, SILICON][r.below(3)];
        let plain = |block| Tile { block, rot: 0, item: None, to: None };
        match r.below(16) {
            0 | 1 | 2 => Tile { item: Some(item), ..plain(Block::Unloader) },
            3 => plain(Block::Unloader),
            4 => Tile { item: Some(item), ..plain(Block::Sorter) },
            5 | 6 => Tile { item: Some(item), ..plain(Block::InvertedSorter) },
            7 => plain(Block::Router),
            8 => plain([Block::Overflow, Block::Underflow][r.below(2)]),
            9 => plain(Block::Junction),
            10 => Tile { rot: r.below(4), ..plain([Block::Titanium, Block::Conveyor, Block::Armored][r.below(3)]) },
            11 => Tile { rot: r.below(4), ..plain(Block::Plastanium) },
            12 => plain(Block::Bridge),
            13 => plain(Block::Phase),
            14 => plain(Block::Node),
            _ => {
                let block = [Block::Bridge, Block::Phase][r.below(2)];
                let (x, y) = self.free[i];
                let far = if block == Block::Phase { 12 } else { 4 };
                let t: Vec<(i32, i32)> = self.free.iter().zip(&self.cells).filter(|(p, c)| c.block == block && **p != (x, y) && c.to != Some((x, y)) && (p.0 == x || p.1 == y) && (p.0 - x).abs() + (p.1 - y).abs() < far).map(|(p, _)| *p).collect();
                Tile { to: if t.is_empty() { None } else { Some(t[r.below(t.len())]) }, ..plain(block) }
            }
        }
    }
    /// Links must end at a tile of the same block; big inlets must be phase conveyors.
    fn mend(&mut self) {
        if self.coal == self.sand && self.cells[self.coal.0].block != Block::Phase { self.cells[self.coal.0] = Tile { block: Block::Phase, rot: 0, item: None, to: None }; }
        for i in [(self.coal.0, 1.0), (self.sand.0, 2.0)] { if self.rate() * i.1 > 11.0 && self.cells[i.0].block != Block::Phase { self.cells[i.0] = Tile { block: Block::Phase, rot: 0, item: None, to: None }; } }
        for i in 0..self.cells.len() { if let Some(q) = self.cells[i].to { let j = self.free.iter().position(|p| *p == q).unwrap(); if self.cells[j].block != self.cells[i].block { self.cells[i].to = None; } } }
        if !self.cells.iter().any(|c| c.block == Block::Node) { if let Some(i) = (0..self.cells.len()).rev().find(|&i| i != self.coal.0 && i != self.sand.0 && i != self.out.0) { self.cells[i] = Tile { block: Block::Node, rot: 0, item: None, to: None }; } }
    }
    fn step(&self, r: &mut Rng) -> Try {
        let mut t = self.clone();
        for _ in 0..1 + r.below(3) {
            let i = r.below(t.cells.len());
            match r.below(12) {
                0 => { let s = t.sides(i); if !s.is_empty() { t.coal = (i, s[r.below(s.len())]); } }
                1 => { let s = t.sides(i); if !s.is_empty() { t.sand = (i, s[r.below(s.len())]); } }
                2 => { let s = t.sides(i); if !s.is_empty() { t.out = (i, s[r.below(s.len())]); } }
                3 => { let j = r.below(t.cells.len()); if t.cells[i].to.is_none() && t.cells[j].to.is_none() { t.cells.swap(i, j); } }
                _ => t.cells[i] = t.random(i, r),
            }
        }
        // two of the three may share a tile, not a side of it
        if t.coal == t.out || t.sand == t.out { return self.clone(); }
        if r.below(20) == 0 { t.turn = !t.turn; }
        t.mend();
        t
    }
    /// Silicon a second at the outlet, with the crafts to tell apart prints that deliver nothing. 0: a wrong item.
    fn score(&self, seconds: u64, o: &Options) -> f64 {
        match self.print().measure(o, seconds) {
            Ok(r) => {
                let made = 0.3 * r.smelters.iter().sum::<f64>() + 0.05 * r.smelters.iter().filter(|&&x| x > 0.05).count() as f64;
                if r.status == "wrong item" || r.status == "leak" { 0.2 * made } else { r.rate + made }
            }
            _ => 0.0,
        }
    }
}

fn read(text: &str, r: &mut Rng) -> Option<Try> {
    let rows: Vec<Vec<&str>> = text.lines().map(|l| l.split_whitespace().collect()).collect();
    let (h, w) = (rows.len(), rows[0].len());
    if rows.iter().any(|x| x.len() != w) { return None; }
    let mut t = Try { w: w as i32, h: h as i32, k: 0, smelters: vec![], free: vec![], cells: vec![], coal: (99, 0), sand: (99, 0), out: (99, 0), turn: false };
    let mut links = vec![];
    for y in 0..h { for x in 0..w {
        let c = rows[h - 1 - y][x];
        if c == "S" { t.smelters.push((x as i32, y as i32)); }
        if c == "s" || c == "S" { continue; }
        t.free.push((x as i32, y as i32));
        let (i, tile) = (t.cells.len(), |block| Tile { block, rot: 0, item: None, to: None });
        let base = c.split('+').next().unwrap();
        let phase = Block::Phase;
        t.cells.push(match base { "n" => tile(Block::Node), "U" => Tile { item: Some([SAND, COAL, SILICON][r.below(3)]), ..tile(Block::Unloader) }, "M" => tile(Block::Router), "E" => tile(phase), _ => tile(phase) });
        if let Some(d) = base.strip_prefix('B') { links.push((i, d.chars().next().unwrap())); }
        let side = |c: char| "enws".find(c).unwrap();
        if let Some(o) = base.strip_prefix('O') {
            let b: Vec<char> = o.chars().collect();
            let d = if b[0] == 'u' || b[0] == 'e' && b.len() == 2 { b[1] } else { b[0] };
            t.out = (i, d.to_digit(10).map_or_else(|| side(d), |n| n as usize));
            t.cells[i] = if b[0] == 'u' { Tile { item: Some(SILICON), ..tile(Block::Unloader) } } else if b[0] == 'e' && b.len() == 2 { tile(phase) } else { Tile { item: Some(SILICON), ..tile(Block::InvertedSorter) } };
        }
        for p in c.split('+').skip(1) { if p == "c" { t.coal = (i, 9); } else { t.sand = (i, 9); } }
    } }
    if t.coal.0 == 99 || t.sand.0 == 99 || t.out.0 == 99 { return None; }
    t.k = t.smelters.len();
    let free = |i: usize, taken: &[(usize, usize)], t: &Try| t.sides(i).into_iter().find(|&d| !taken.contains(&(i, d)));
    let out = t.out;
    t.coal.1 = free(t.coal.0, &[out], &t)?;
    let coal = t.coal;
    t.sand.1 = match free(t.sand.0, &[out, coal], &t) { Some(d) => d, None => free(t.sand.0, &[out], &t)? };
    for (i, d) in links {
        let (dx, dy) = match d { '>' => (1, 0), '^' => (0, 1), '<' => (-1, 0), _ => (0, -1) };
        let (x, y) = t.free[i];
        t.cells[i].to = (1..12).map(|n| (x + dx * n, y + dy * n)).find(|q| t.free.iter().position(|p| p == q).is_some_and(|j| t.cells[j].block == Block::Phase));
    }
    t.mend();
    Some(t)
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let mut r = Rng(88172645463325252);
    let text = std::fs::read_to_string(&a[1]).unwrap();
    let starts: Vec<Try> = text.split("\n\n").map(|p| p.lines().filter(|l| l.split_whitespace().all(|w| w.len() <= 8 && !w.starts_with("height") && !w.starts_with("length")) && !l.contains("area")).collect::<Vec<_>>().join("\n")).filter(|p| !p.trim().is_empty()).filter_map(|p| read(&p, &mut r)).collect();
    let (seconds, threads): (u64, usize) = (a[3].parse().unwrap(), a[4].parse().unwrap());
    println!("{} witnesses", starts.len());
    let (runs, next) = (AtomicU64::new(0), AtomicUsize::new(0));
    let best = Mutex::new(vec![0.0f64; starts.len()]);
    let hits: Vec<AtomicUsize> = starts.iter().map(|_| AtomicUsize::new(0)).collect();
    let start = Instant::now();
    let done = |s: &Instant| s.elapsed().as_secs() >= seconds;
    std::thread::scope(|sc| { for th in 0..threads { let (starts, next, runs, best, start, out, hits) = (&starts, &next, &runs, &best, &start, &a[2], &hits); sc.spawn(move || {
        let mut r = Rng(0x9e3779b97f4a7c15 ^ (th as u64 + 1) << 20);
        let o = Options::default();
        while !done(start) {
            let j = next.fetch_add(1, Relaxed) % starts.len();
            // two prints of a witness are enough
            if hits.iter().all(|h| h.load(Relaxed) > 1) { return; }
            if hits[j].load(Relaxed) > 1 { continue; }
            let mut cur = starts[j].clone();
            let full = cur.rate() * 1.3 + 0.05 * cur.k as f64;
            let mut v = cur.score(40, &o);
            let mut top = v;
            let steps = 30000;
            for n in 0..steps {
                if done(start) { break; }
                // annealing: the heat falls from 6 % of full speed to 0.3 %
                let heat = full * 0.06 * (0.05f64).powf(n as f64 / steps as f64);
                let t = cur.step(&mut r);
                let x = t.score(20, &o);
                runs.fetch_add(1, Relaxed);
                if x >= v || (r.below(1 << 30) as f64 / (1u64 << 30) as f64) < ((x - v) / heat).exp() { v = x; cur = t; }
                top = top.max(v);
                if v > 0.96 * full {
                    let mut p = cur.print();
                    let good = [Via::Direct, Via::Belt].iter().all(|&via| p.measure(&Options { via, ..Options::default() }, 600).is_ok_and(|r| r.status == "ok"));
                    if good {
                        p.name += &format!(" try {j}");
                        let f = format!("{out}/k{}-{}x{}-{}-{th}-{}.json", cur.k, cur.w, cur.h, j, runs.load(Relaxed));
                        std::fs::write(&f, p.json()).unwrap();
                        hits[j].fetch_add(1, Relaxed);
                        println!("FOUND {f}");
                        break;
                    }
                }
            }
            let mut b = best.lock().unwrap();
            b[j] = b[j].max(top / full);
        }
    }); } });
    let b = best.lock().unwrap();
    println!("{} runs in {}s; best part of the rate per witness: {}", runs.load(Relaxed), start.elapsed().as_secs(), b.iter().map(|x| format!("{x:.2}")).collect::<Vec<_>>().join(" "));
}
