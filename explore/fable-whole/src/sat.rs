//! The "clean" static model of a print as a SAT problem (solved with CaDiCaL).
//!
//! Does a w x h box hold at least k smelters such that
//!   (a) every belt carries something and its chain ends at a smelter (feed) or leaves the box (out);
//!   (b) every smelter is faced by a belt carrying coal and one carrying sand, each traced back to an
//!       inlet of that item on the ring (an inlet belt holds one inlet, unless `corner2`);
//!   (c) a belt next to a smelter and not facing it takes silicon, so it must be an out belt, and
//!       out belts never carry coal or sand (the CLEAN rule: no timing tricks, no saturated belts);
//!   (d) every smelter touches an out belt; out chains have no loops;
//!   (e) at least `outlets` outlets; every smelter is touched by a node or within laser range of
//!       one, and a node gives at most `links` laser links.
//! A model is only a candidate: the tick simulator decides whether it runs.
use crate::layout::*;
use std::io::Write;
use std::process::Command;

pub struct Cnf { pub nvars: u32, pub clauses: Vec<Vec<i32>> }

impl Cnf {
    pub fn new() -> Cnf { Cnf { nvars: 0, clauses: vec![] } }
    pub fn var(&mut self) -> i32 { self.nvars += 1; self.nvars as i32 }
    pub fn add(&mut self, c: &[i32]) { self.clauses.push(c.to_vec()); }
    /// Sequential counter: returns r with r[j] true if at least j+1 of xs are true (one direction:
    /// enough to force "at most"), and with the reverse direction when `both`.
    fn counter(&mut self, xs: &[i32], k: usize, both: bool) -> Vec<i32> {
        // s[i][j]: among xs[0..=i] at least j+1 are true.
        let mut prev: Vec<i32> = vec![];
        for (i, &x) in xs.iter().enumerate() {
            let m = k.min(i + 1);
            let cur: Vec<i32> = (0..m).map(|_| self.var()).collect();
            for j in 0..m {
                // x and prev[j-1] -> cur[j];  prev[j] -> cur[j]
                if j == 0 { self.add(&[-x, cur[0]]); } else if j - 1 < prev.len() { self.add(&[-x, -prev[j - 1], cur[j]]); }
                if j < prev.len() { self.add(&[-prev[j], cur[j]]); }
                if both {
                    // cur[j] -> prev[j] or (x and prev[j-1])
                    let pj = if j < prev.len() { Some(prev[j]) } else { None };
                    let pjm = if j == 0 { None } else if j - 1 < prev.len() { Some(prev[j - 1]) } else { Some(0) };
                    // cur[j] -> pj or x
                    let mut c = vec![-cur[j], x]; if let Some(p) = pj { c.push(p); } self.add(&c);
                    // cur[j] -> pj or prev[j-1]
                    if let Some(q) = pjm { if q != 0 { let mut c = vec![-cur[j], q]; if let Some(p) = pj { c.push(p); } self.add(&c); } else { let mut c = vec![-cur[j]]; if let Some(p) = pj { c.push(p); } self.add(&c); } }
                }
            }
            prev = cur;
        }
        prev
    }
    pub fn at_most(&mut self, xs: &[i32], k: usize) {
        if xs.len() <= k { return; }
        let r = self.counter(xs, k + 1, false);
        self.add(&[-r[k]]);
    }
    pub fn at_least(&mut self, xs: &[i32], k: usize) {
        if k == 0 { return; }
        if xs.len() < k { self.add(&[]); return; }
        let r = self.counter(xs, k, true);
        self.add(&[r[k - 1]]);
    }
    pub fn solve(&self, tag: &str, secs: u64) -> Option<Option<Vec<bool>>> {
        let dir = std::env::var("SAT_TMP").unwrap_or("/tmp/claude-0/s/134590516817/scratchpad".into());
        let path = format!("{dir}/{tag}.cnf");
        {
            let mut f = std::io::BufWriter::new(std::fs::File::create(&path).unwrap());
            writeln!(f, "p cnf {} {}", self.nvars, self.clauses.len()).unwrap();
            for c in &self.clauses { for l in c { write!(f, "{} ", l).unwrap(); } writeln!(f, "0").unwrap(); }
        }
        let bin = std::env::var("CADICAL").unwrap_or(format!("{}/tc/lean/lean-4.34.0-linux/bin/cadical", std::env::var("HOME").unwrap()));
        let mut cmd = Command::new(bin);
        cmd.arg("-q");
        if secs > 0 { cmd.arg("-t").arg(secs.to_string()); }
        let out = cmd.arg(&path).output().expect("cadical");
        let _ = std::fs::remove_file(&path);
        let text = String::from_utf8_lossy(&out.stdout);
        if text.contains("s UNSATISFIABLE") { return Some(None); }
        if !text.contains("s SATISFIABLE") { return None; }
        let mut m = vec![false; self.nvars as usize + 1];
        for line in text.lines() { if let Some(r) = line.strip_prefix("v ") { for t in r.split_whitespace() { let v: i32 = t.parse().unwrap(); if v > 0 { m[v as usize] = true; } } } }
        Some(Some(m))
    }
}

#[derive(Clone, Debug)]
pub struct Spec {
    pub w: i32, pub h: i32, pub k: usize,
    pub outlets: usize,
    /// Laser links one node may give to smelters.
    pub links: usize,
    /// Longest out chain allowed (belts).
    pub chain: usize,
    /// Allow a corner belt to hold a coal inlet and a sand inlet.
    pub corner2: bool,
    /// Drop rule (c) for feed belts (lower bounds that allow timing tricks).
    pub dirty: bool,
    /// The box repeats every w columns: a strip without ends (only top and bottom are ring).
    pub wrap: bool,
    /// Allow coal and sand on one belt (rule P8 makes such prints jam; default off).
    pub mixed: bool,
}

pub fn env_flag(name: &str) -> bool { std::env::var(name).is_ok() }

pub struct Model {
    pub spec: Spec, pub cnf: Cnf,
    anchor: Vec<i32>, belt: Vec<[i32; 4]>, node: Vec<i32>, ic: Vec<i32>, ia: Vec<i32>, coal: Vec<i32>, sand: Vec<i32>, out: Vec<i32>, empty: Vec<i32>,
}

/// What a cell holds, for fixing part of a box to a known pattern.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Kind { Empty, Node, Anchor, Covered, Belt(u8) }

impl Model {
    pub fn build(spec: Spec) -> Model {
        let (w, h) = (spec.w, spec.h);
        let n = (w * h) as usize;
        let wrap = spec.wrap;
        let id = |x: i32, y: i32| (y * w + x.rem_euclid(w)) as usize;
        let inside = |x: i32, y: i32| (wrap || (x >= 0 && x < w)) && y >= 0 && y < h;
        let anchor_ok = |x: i32, y: i32| inside(x, y) && (wrap || x < w - 1) && y < h - 1;
        let mut f = Cnf::new();
        let vars = |f: &mut Cnf, n: usize| -> Vec<i32> { (0..n).map(|_| f.var()).collect() };
        let anchor = vars(&mut f, n); // only x < w-1, y < h-1 meaningful
        let empty = vars(&mut f, n); let node = vars(&mut f, n); let cov = vars(&mut f, n); let isbelt = vars(&mut f, n);
        let belt: Vec<[i32; 4]> = (0..n).map(|_| [f.var(), f.var(), f.var(), f.var()]).collect();
        let coal = vars(&mut f, n); let sand = vars(&mut f, n); let out = vars(&mut f, n);
        let ic = vars(&mut f, n); let ia = vars(&mut f, n);
        let fc: Vec<[i32; 4]> = (0..n).map(|_| [f.var(), f.var(), f.var(), f.var()]).collect();
        let fa: Vec<[i32; 4]> = (0..n).map(|_| [f.var(), f.var(), f.var(), f.var()]).collect();
        let r = spec.chain;
        let rank: Vec<Vec<i32>> = (0..n).map(|_| (0..r).map(|_| f.var()).collect()).collect();
        for y in 0..h { for x in 0..w {
            let c = id(x, y);
            if !anchor_ok(x, y) { f.add(&[-anchor[c]]); }
            // cover
            let mut cs = vec![];
            for (dx, dy) in [(0, 0), (-1, 0), (0, -1), (-1, -1)] { if anchor_ok(x + dx, y + dy) { cs.push(anchor[id(x + dx, y + dy)]); } }
            for &a in &cs { f.add(&[-a, cov[c]]); }
            let mut cl = vec![-cov[c]]; cl.extend(&cs); f.add(&cl);
            for i in 0..cs.len() { for j in i + 1..cs.len() { f.add(&[-cs[i], -cs[j]]); } }
            // exactly one kind
            let kinds = [empty[c], node[c], cov[c], belt[c][0], belt[c][1], belt[c][2], belt[c][3]];
            f.add(&kinds);
            for i in 0..7 { for j in i + 1..7 { f.add(&[-kinds[i], -kinds[j]]); } }
            for d in 0..4 { f.add(&[-belt[c][d], isbelt[c]]); }
            f.add(&[-isbelt[c], belt[c][0], belt[c][1], belt[c][2], belt[c][3]]);
            for v in [coal[c], sand[c], out[c]] { f.add(&[-v, isbelt[c]]); }
            f.add(&[-isbelt[c], coal[c], sand[c], out[c]]);
            f.add(&[-out[c], -coal[c]]); f.add(&[-out[c], -sand[c]]);
            if !spec.mixed { f.add(&[-coal[c], -sand[c]]); }
            for i in 1..r { f.add(&[-rank[c][i], rank[c][i - 1]]); }
            let ring = (!wrap && (x == 0 || x == w - 1)) || y == 0 || y == h - 1;
            if !ring { f.add(&[-ic[c]]); f.add(&[-ia[c]]); }
            f.add(&[-ic[c], coal[c]]); f.add(&[-ia[c], sand[c]]);
            let corner = !wrap && (x == 0 || x == w - 1) && (y == 0 || y == h - 1);
            if !(spec.corner2 && corner) { f.add(&[-ic[c], -ia[c]]); }
            for d in 0..4usize {
                f.add(&[-fc[c][d], belt[c][d]]); f.add(&[-fc[c][d], coal[c]]);
                f.add(&[-fa[c][d], belt[c][d]]); f.add(&[-fa[c][d], sand[c]]);
                let (qx, qy) = (x + DX[d], y + DY[d]);
                if !inside(qx, qy) { f.add(&[-belt[c][d], out[c]]); continue; }
                let q = id(qx, qy);
                f.add(&[-belt[c][d], -empty[q]]); f.add(&[-belt[c][d], -node[q]]); f.add(&[-belt[c][d], -belt[q][(d + 2) % 4]]);
                f.add(&[-belt[c][d], -coal[c], coal[q], cov[q]]);
                f.add(&[-belt[c][d], -sand[c], sand[q], cov[q]]);
                f.add(&[-belt[c][d], -out[c], out[q]]);
                if r > 0 {
                    f.add(&[-belt[c][d], -out[c], rank[c][0]]);
                    for j in 0..r { if j + 1 < r { f.add(&[-belt[c][d], -out[c], -rank[q][j], rank[c][j + 1]]); } else { f.add(&[-belt[c][d], -out[c], -rank[q][j]]); } }
                } else { f.add(&[-belt[c][d], -out[c]]); }
            }
            // support
            let mut sc = vec![-coal[c], ic[c]]; let mut sa = vec![-sand[c], ia[c]];
            for d in 0..4usize { let (px, py) = (x - DX[d], y - DY[d]); if inside(px, py) { sc.push(fc[id(px, py)][d]); sa.push(fa[id(px, py)][d]); } }
            f.add(&sc); f.add(&sa);
        } }
        // smelters
        let mut anchors = vec![];
        let mut reach: Vec<(usize, Vec<usize>, Vec<usize>)> = vec![]; // anchor, touching cells, in-range cells
        for y in 0..h - 1 { for x in 0..w {
            if !anchor_ok(x, y) { continue; }
            let a = id(x, y); anchors.push(anchor[a]);
            let adj: [(i32, i32, usize); 8] = [(x + 2, y, 0), (x + 2, y + 1, 0), (x, y + 2, 1), (x + 1, y + 2, 1), (x - 1, y, 2), (x - 1, y + 1, 2), (x, y - 1, 3), (x + 1, y - 1, 3)];
            let (mut needc, mut needa, mut needo) = (vec![-anchor[a]], vec![-anchor[a]], vec![-anchor[a]]);
            let mut touching = vec![];
            for (qx, qy, rdir) in adj {
                if !inside(qx, qy) { continue; }
                let q = id(qx, qy); let back = (rdir + 2) % 4;
                touching.push(q);
                for d in 0..4 { if d != back { if !spec.dirty { f.add(&[-anchor[a], -belt[q][d], out[q]]); } } else { f.add(&[-anchor[a], -belt[q][d], -out[q]]); } }
                needc.push(fc[q][back]); needa.push(fa[q][back]);
                if spec.dirty {
                    // an out belt here must not face the smelter: out and not belt[q][back]
                    let t = f.var(); f.add(&[-t, out[q]]); f.add(&[-t, -belt[q][back]]); needo.push(t);
                } else { needo.push(out[q]); }
            }
            f.add(&needc); f.add(&needa); f.add(&needo);
            let mut inr = vec![];
            for ny in 0..h { for nx in 0..w {
                let ax = |c: i32, lo: i32| { let c2 = 2 * c + 1; (2 * lo - c2).max(0) + (c2 - (2 * lo + 4)).max(0) };
                let dy = ax(ny, y);
                let dx = if wrap { ax(nx, x).min(ax(nx + w, x)).min(ax(nx - w, x)) } else { ax(nx, x) };
                let covered = (nx == x.rem_euclid(w) || nx == (x + 1).rem_euclid(w)) && ny >= y && ny < y + 2;
                if dx * dx + dy * dy < 144 && !covered { inr.push(id(nx, ny)); }
            } }
            reach.push((a, touching, inr));
        } }
        f.at_least(&anchors, spec.k);
        // outlets
        let mut outs = vec![];
        for y in 0..h { for x in 0..w { for d in 0..4usize { if !inside(x + DX[d], y + DY[d]) { outs.push(belt[id(x, y)][d]); } } } }
        f.at_least(&outs, spec.outlets);
        // power
        f.add(&node.clone());
        let everything_near = !wrap && reach.iter().all(|(_, _, inr)| inr.len() + 4 >= n);
        if everything_near && spec.k <= spec.links {
            // one node anywhere reaches every smelter
        } else {
            let mut per_node: Vec<Vec<i32>> = vec![vec![]; n];
            for (a, touching, inr) in &reach {
                let mut cl = vec![-anchor[*a]];
                for &q in touching { cl.push(node[q]); }
                for &q in inr { let l = f.var(); f.add(&[-l, node[q]]); cl.push(l); per_node[q].push(l); }
                f.add(&cl);
            }
            for q in 0..n { f.at_most(&per_node[q].clone(), spec.links); }
        }
        Model { spec, cnf: f, anchor, belt, node, ic, ia, coal, sand, out, empty }
    }

    pub fn kind(&self, m: &[bool], x: i32, y: i32) -> Kind {
        let c = (y * self.spec.w + x) as usize;
        if m[self.anchor[c] as usize] { return Kind::Anchor; }
        if m[self.node[c] as usize] { return Kind::Node; }
        for d in 0..4 { if m[self.belt[c][d] as usize] { return Kind::Belt(d as u8); } }
        if m[self.empty[c] as usize] { Kind::Empty } else { Kind::Covered }
    }

    pub fn fix(&mut self, x: i32, y: i32, k: Kind) {
        let c = (y * self.spec.w + x) as usize;
        match k {
            Kind::Empty => self.cnf.add(&[self.empty[c]]),
            Kind::Node => self.cnf.add(&[self.node[c]]),
            Kind::Anchor => self.cnf.add(&[self.anchor[c]]),
            Kind::Belt(d) => self.cnf.add(&[self.belt[c][d as usize]]),
            Kind::Covered => { self.cnf.add(&[-self.anchor[c]]); self.cnf.add(&[-self.empty[c]]); self.cnf.add(&[-self.node[c]]); for d in 0..4 { self.cnf.add(&[-self.belt[c][d]]); } }
        }
    }

    /// Forbid this arrangement of blocks (used when the simulator rejects a candidate).
    pub fn block(&mut self, m: &[bool]) {
        let n = (self.spec.w * self.spec.h) as usize;
        let mut cl = vec![];
        for c in 0..n {
            if m[self.anchor[c] as usize] { cl.push(-self.anchor[c]); }
            for d in 0..4 { if m[self.belt[c][d] as usize] { cl.push(-self.belt[c][d]); } }
            if m[self.node[c] as usize] { cl.push(-self.node[c]); }
            if m[self.ic[c] as usize] { cl.push(-self.ic[c]); }
            if m[self.ia[c] as usize] { cl.push(-self.ia[c]); }
        }
        self.cnf.add(&cl);
    }

    /// These smelters with (a subset of) these nodes cannot be wired: ask for another node.
    pub fn block_power(&mut self, m: &[bool]) {
        let n = (self.spec.w * self.spec.h) as usize;
        let mut cl = vec![];
        for c in 0..n {
            cl.push(if m[self.anchor[c] as usize] { -self.anchor[c] } else { self.anchor[c] });
            if !m[self.node[c] as usize] { cl.push(self.node[c]); }
        }
        self.cnf.add(&cl);
    }

    pub fn decode(&self, m: &[bool]) -> Layout {
        let (w, h) = (self.spec.w, self.spec.h);
        let id = |x: i32, y: i32| (y * w + x) as usize;
        let wrap = self.spec.wrap;
        let mut l = Layout::default();
        if wrap { l.wrap = Some(w); }
        for y in 0..h { for x in 0..w { if m[self.anchor[id(x, y)] as usize] { l.tiles.push(Tile { block: Block::Smelter, x, y, rot: 0 }); } } }
        let mut inl = vec![];
        for y in 0..h { for x in 0..w {
            let c = id(x, y);
            for d in 0..4usize { if m[self.belt[c][d] as usize] {
                let mixed = m[self.coal[c] as usize] && m[self.sand[c] as usize];
                let block = if mixed || m[self.out[c] as usize] { Block::Titanium } else { Block::Conveyor };
                let t = l.tiles.len();
                l.tiles.push(Tile { block, x, y, rot: d as u8 });
                let mut dirs: Vec<u8> = vec![];
                for e in [(d + 2) % 4, (d + 1) % 4, (d + 3) % 4] { let (qx, qy) = (x + DX[e], y + DY[e]); if (!wrap && (qx < 0 || qx >= w)) || qy < 0 || qy >= h { dirs.push(e as u8); } }
                if m[self.ic[c] as usize] { inl.push(Inlet { tile: t, item: Item::Coal, from: dirs[0], num: 0, den: 1 }); }
                if m[self.ia[c] as usize] { let from = if m[self.ic[c] as usize] { dirs[1] } else { dirs[0] }; inl.push(Inlet { tile: t, item: Item::Sand, from, num: 0, den: 1 }); }
            } }
        } }
        for y in 0..h { for x in 0..w { if m[self.node[id(x, y)] as usize] { l.tiles.push(Tile { block: Block::Node, x, y, rot: 0 }); } } }
        l.inlets = inl;
        l
    }
}

pub enum Outcome { Found(Layout, usize), Unsat(usize), Unknown, GaveUp }

/// SAT candidates until one passes the simulator.
pub fn find(spec: Spec, tries: usize, secs: u64, tag: &str) -> Outcome {
    let m = Model::build(spec);
    find_in(m, tries, secs, tag).0
}

/// The same for a model that already has cells fixed; also returns the SAT model of the answer.
pub fn find_in(mut m: Model, tries: usize, secs: u64, tag: &str) -> (Outcome, Option<(Model, Vec<bool>)>) {
    let k = m.spec.k;
    for t in 0..tries {
        match m.cnf.solve(tag, secs) {
            None => return (Outcome::Unknown, None),
            Some(None) => return (Outcome::Unsat(t), None),
            Some(Some(model)) => {
                let mut l = m.decode(&model);
                let wired = crate::power::wire(&mut l);
                let v = crate::sim::judge(&l, 500_000);
                if wired && matches!(&v, Ok(Some(v)) if v.full && v.smelters >= k) { return (Outcome::Found(l, t), Some((m, model))); }
                if std::env::var("DEBUG").is_ok() { for r in l.render() { eprintln!("{r}"); } eprintln!("wired {wired} {:?}", v); }
                if wired { m.block(&model); } else { m.block_power(&model); }
            }
        }
    }
    (Outcome::GaveUp, None)
}

#[allow(dead_code)]
fn find_old(spec: Spec, tries: usize, secs: u64, tag: &str) -> Outcome {
    let k = spec.k;
    let mut m = Model::build(spec);
    for t in 0..tries {
        match m.cnf.solve(tag, secs) {
            None => return Outcome::Unknown,
            Some(None) => return Outcome::Unsat(t),
            Some(Some(model)) => {
                let mut l = m.decode(&model);
                let wired = crate::power::wire(&mut l);
                let v = crate::sim::judge(&l, 500_000);
                if wired && matches!(&v, Ok(Some(v)) if v.full && v.smelters >= k) { return Outcome::Found(l, t); }
                if wired { m.block(&model); } else { m.block_power(&model); }
            }
        }
    }
    Outcome::GaveUp
}
