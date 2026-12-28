//! Prints read from a grid (rows top first): S/s smelter (S its lower left tile), N node,
//! > ^ < v belts, . empty; and their inlet choices, speeds and tile orders.
use crate::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Kind { Smelter, Node, Belt }

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum End { Out, Smelter(usize), Dead }

#[derive(Clone, Debug)]
pub struct Print {
    pub w: i32, pub h: i32, pub grid: String,
    pub blocks: Vec<(Kind, i32, i32, u8)>,
    pub at: Vec<Option<usize>>,
    pub end: Vec<End>,
    pub chain: Vec<Vec<usize>>,
}

#[derive(Clone, Debug)]
pub struct Inlet { pub b: usize, pub item: u8, pub from: u8, pub num: u64, pub den: u64 }

#[derive(Clone, Debug)]
pub struct Config { pub inlets: Vec<Inlet>, pub fast: Vec<bool>, pub order: Vec<usize> }

pub fn touch(x: i32, y: i32, bx: i32, by: i32) -> Option<u8> {
    let inside = |a: i32, f: i32| f <= a && a < f + 2;
    if bx == x + 2 && inside(by, y) { Some(0) } else if by == y + 2 && inside(bx, x) { Some(1) }
    else if bx + 1 == x && inside(by, y) { Some(2) } else if by + 1 == y && inside(bx, x) { Some(3) } else { None }
}

pub fn in_range(nx: i32, ny: i32, sx: i32, sy: i32) -> bool {
    let r = |n: i32, s: i32| (2 * s - (2 * n + 1)).max(0) + ((2 * n + 1) - (2 * s + 4)).max(0);
    r(nx, sx).pow(2) + r(ny, sy).pow(2) < 144
}

fn meet(k: usize, moving: u8, facing: u8) -> Exit {
    if moving == facing { Exit::Rear(k as u8) } else if (moving + 2) % 4 == facing { Exit::Wall } else { Exit::Side(k as u8) }
}

impl Print {
    pub fn parse(grid: &str) -> Print {
        let rows: Vec<Vec<char>> = grid.split('/').map(|r| r.trim().chars().collect()).collect();
        let (h, w) = (rows.len() as i32, rows[0].len() as i32);
        let mut blocks = vec![];
        for y in 0..h { for x in 0..w {
            let c = rows[(h - 1 - y) as usize][x as usize];
            if let Some(d) = ">^<v".find(c) { blocks.push((Kind::Belt, x, y, d as u8)); }
            if c == 'S' { blocks.push((Kind::Smelter, x, y, 0)); }
            if c == 'N' { blocks.push((Kind::Node, x, y, 0)); }
        } }
        let mut at = vec![None; (w * h) as usize];
        for (i, b) in blocks.iter().enumerate() {
            let s = if b.0 == Kind::Smelter { 2 } else { 1 };
            for dx in 0..s { for dy in 0..s {
                let c = &mut at[((b.2 + dy) * w + b.1 + dx) as usize];
                assert!(c.is_none(), "overlap in {grid}");
                *c = Some(i);
            } }
        }
        let mut p = Print { w, h, grid: grid.to_string(), blocks, at, end: vec![], chain: vec![] };
        for i in 0..p.blocks.len() { let (e, c) = p.follow(i); p.end.push(e); p.chain.push(c); }
        p
    }
    pub fn inside(&self, x: i32, y: i32) -> bool { 0 <= x && x < self.w && 0 <= y && y < self.h }
    pub fn get(&self, x: i32, y: i32) -> Option<usize> { if self.inside(x, y) { self.at[(y * self.w + x) as usize] } else { None } }
    fn follow(&self, mut b: usize) -> (End, Vec<usize>) {
        let mut seen = vec![];
        loop {
            let (k, x, y, d) = self.blocks[b];
            if k == Kind::Smelter { return (if seen.is_empty() { End::Dead } else { End::Smelter(b) }, seen); }
            if k == Kind::Node || seen.contains(&b) { return (End::Dead, seen); }
            seen.push(b);
            let (fx, fy) = (x + DX[d as usize], y + DY[d as usize]);
            if !self.inside(fx, fy) { return (End::Out, seen); }
            match self.get(fx, fy) {
                None => return (End::Dead, seen),
                Some(t) => {
                    if self.blocks[t].0 == Kind::Belt && self.blocks[t].3 == (d + 2) % 4 { return (End::Dead, seen); }
                    b = t;
                }
            }
        }
    }
    pub fn of(&self, k: Kind) -> Vec<usize> { (0..self.blocks.len()).filter(|&i| self.blocks[i].0 == k).collect() }
    pub fn powered(&self, s: usize) -> bool {
        self.of(Kind::Node).iter().any(|&n| in_range(self.blocks[n].1, self.blocks[n].2, self.blocks[s].1, self.blocks[s].2))
    }
    /// Directions an inlet may be fed from (the side the feeder stands on).
    pub fn froms(&self, b: usize) -> Vec<u8> {
        let (_, x, y, d) = self.blocks[b];
        (0..4u8).filter(|&o| o != d && !self.inside(x + DX[o as usize], y + DY[o as usize])).collect()
    }
    /// Belts that can be an inlet, by the smelter their chain ends at.
    pub fn spots(&self) -> Vec<(usize, Vec<usize>)> {
        self.of(Kind::Smelter).into_iter().map(|s| (s, self.of(Kind::Belt).into_iter()
            .filter(|&b| self.end[b] == End::Smelter(s) && !self.froms(b).is_empty()).collect())).collect()
    }
    /// The laser links: every smelter no node touches links to the first node in reach with a
    /// free slot (nine per node, the tenth is the grid's or another node's).
    pub fn compile(&self, c: &Config, t: Timing) -> Machine {
        let n = self.blocks.len();
        let mut new = vec![usize::MAX; n];
        for (i, &b) in c.order.iter().enumerate() { new[b] = i; }
        let mut clean = vec![false; n];
        for i in &c.inlets { for &b in &self.chain[i.b] { clean[b] = true; } }
        let (gain, full) = t.gain();
        let mut parts = vec![];
        let mut sinks = 0;
        for &b in &c.order {
            let (k, x, y, d) = self.blocks[b];
            parts.push(match k {
                Kind::Node => Part::Fixed,
                Kind::Smelter => {
                    let mut outs = vec![];
                    for &o in &c.order {
                        let (ok, ox, oy, od) = self.blocks[o];
                        if ok != Kind::Belt { continue; }
                        if let Some(r) = touch(x, y, ox, oy) { let e = meet(new[o], r, od); if e != Exit::Wall { outs.push(e); } }
                    }
                    Part::Oven { on: self.powered(b), outs }
                }
                Kind::Belt => {
                    let v = SPEED[c.fast[b] as usize];
                    let (fx, fy) = (x + DX[d as usize], y + DY[d as usize]);
                    if !self.inside(fx, fy) { sinks += 1; Part::Track { v, exit: Exit::Sink, aligned: false, clean: clean[b] } }
                    else {
                        let (exit, belt) = match self.get(fx, fy) {
                            None => (Exit::Wall, false),
                            Some(o) => match self.blocks[o].0 {
                                Kind::Node => (Exit::Wall, false),
                                Kind::Smelter => (Exit::Rear(new[o] as u8), false),
                                Kind::Belt => (meet(new[o], d, self.blocks[o].3), true),
                            },
                        };
                        Part::Track { v, exit, aligned: belt && matches!(exit, Exit::Rear(_)), clean: clean[b] }
                    }
                }
            });
        }
        let mut order: Vec<u8> = (0..n).filter(|&i| self.blocks[c.order[i]].0 != Kind::Node).map(|i| i as u8).collect();
        for _ in &c.inlets { order.push(parts.len() as u8); parts.push(Part::Track { v: SPEED[0], exit: Exit::Wall, aligned: false, clean: false }); }
        for _ in 0..sinks { order.push(parts.len() as u8); parts.push(Part::Fixed); }
        assert!(parts.len() < 256);
        let feeds = c.inlets.iter().map(|i| Feed { port: new[i.b] as u8, side: i.from != (self.blocks[i.b].3 + 2) % 4, item: i.item, num: i.num, den: i.den }).collect();
        Machine { parts, feeds, order, gain, full }
    }

    /// Text form of a config: inlets as x,y,from,item,num/den; fast belts; tile order.
    pub fn show(&self, c: &Config) -> String {
        let i: Vec<String> = c.inlets.iter().map(|i| format!("{},{},{},{},{}/{}", self.blocks[i.b].1, self.blocks[i.b].2, i.from, i.item, i.num, i.den)).collect();
        let f: String = c.fast.iter().map(|&b| if b { '1' } else { '0' }).collect();
        let o: Vec<String> = c.order.iter().map(|b| b.to_string()).collect();
        format!("{}|{}|{}|{}", self.grid, i.join(";"), f, o.join(","))
    }
    pub fn read(s: &str) -> (Print, Config) {
        let f: Vec<&str> = s.trim().split('|').collect();
        let p = Print::parse(f[0]);
        let inlets = f[1].split(';').map(|i| {
            let v: Vec<&str> = i.split(',').collect();
            let (n, d) = v[4].split_once('/').unwrap();
            Inlet { b: p.get(v[0].parse().unwrap(), v[1].parse().unwrap()).unwrap(), from: v[2].parse().unwrap(), item: v[3].parse().unwrap(), num: n.parse().unwrap(), den: d.parse().unwrap() }
        }).collect();
        let fast = f[2].chars().map(|c| c == '1').collect();
        let order = f[3].split(',').map(|x| x.parse().unwrap()).collect();
        (p, Config { inlets, fast, order })
    }
}

pub struct Rng(pub u64);
impl Rng {
    pub fn next(&mut self) -> u64 { self.0 ^= self.0 << 13; self.0 ^= self.0 >> 7; self.0 ^= self.0 << 17; self.0 }
    pub fn below(&mut self, n: usize) -> usize { ((self.next() >> 11) % n as u64) as usize }
    pub fn shuffle<T>(&mut self, v: &mut [T]) { for i in (1..v.len()).rev() { let j = self.below(i + 1); v.swap(i, j); } }
}

/// Tile orders: smelters or belts first, belts upstream or downstream first, then random ones.
pub fn orders(p: &Print, extra: usize, seed: u64) -> Vec<Vec<usize>> {
    let (s, n) = (p.of(Kind::Smelter), p.of(Kind::Node));
    let mut up = p.of(Kind::Belt);
    up.sort_by_key(|&b| std::cmp::Reverse(p.chain[b].len()));
    let down: Vec<usize> = up.iter().rev().copied().collect();
    let cat = |a: &[usize], b: &[usize]| [a, b, &n[..]].concat();
    let mut v = vec![cat(&s, &up), cat(&up, &s), cat(&s, &down), cat(&down, &s)];
    let mut r = Rng(seed | 1);
    for _ in 0..extra { let mut o = v[0].clone(); r.shuffle(&mut o); v.push(o); }
    v
}
