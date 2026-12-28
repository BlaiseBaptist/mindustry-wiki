//! search-second box W H K [--from N] [--to N] [--threads N] [--out DIR]
//!   goes through every tiling of a W x H box with K smelters. Writes DIR/WxHkK.txt: a line per tiling,
//!   and every layout that isn't excluded. --first: stop at the first of these.
//!   --link-out: a bridge or phase conveyor on the edge may also link out of the box to hand over silicon.
//!   --no-leak, --no-idle, --no-flow: without these cuts; --no-runs: stop each piece at a layout that passes the cuts.
//! search-second proof DIR/clauses.cnf...   solves each formula again with a proof and checks the proof
//! search-second check PRINT.json...        whether known prints pass the cuts and the runs
//! search-second random W H K SECONDS       random layouts that the cuts exclude must not run
//! search-second mutate SECONDS PRINT.json...  changed prints that still run must pass the cuts
//! search-second members SECONDS PRINT.json... what a widened reason rules out must fail one by one
//! search-second tilings W H K              how many there are
mod check;
mod lp;
mod model;
mod proof;
mod range;
mod tiling;
mod trial;
use cadical_sys::{CaDiCal, Status};
use model::*;
use std::io::Write;
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering::Relaxed};
use std::sync::Mutex;
use trial::*;

/// A SAT solver that also keeps its clauses.
struct Sat {
    s: CaDiCal,
    clauses: Vec<Vec<i32>>,
}
impl Sat {
    fn add(&mut self, c: Vec<i32>) {
        c.iter().for_each(|&l| self.s.add(l));
        self.s.add(0);
        self.clauses.push(c);
    }
    fn one(&mut self, v: &[i32]) {
        self.add(v.to_vec());
        for i in 0..v.len() {
            (0..i).for_each(|j| self.add(vec![-v[i], -v[j]]));
        }
    }
}

/// A node's laser is less than 6 tiles long, from its center to the target's edge.
fn reaches(node: (i32, i32), at: (i32, i32), size: i32) -> bool {
    let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + size)).max(0);
    let (dx, dy) = (gap(2 * node.0 + 1, at.0), gap(2 * node.1 + 1, at.1));
    dx * dx + dy * dy < 144
}

#[derive(Default)]
struct Count {
    solves: u64,
    /// By reason: starved, stuck, idle, dry, flow, drain.
    cuts: [u64; 6],
    candidates: u64,
    /// Different ones of these, if there are smelters to spare.
    judged: u64,
    /// By verdict of a run, one per placement order.
    runs: [u64; 4],
    left: Vec<String>,
    /// Seconds in the solver, in cuts, in runs.
    time: [f64; 3],
}

impl Count {
    fn add(&mut self, o: &Count) {
        self.solves += o.solves;
        self.candidates += o.candidates;
        self.judged += o.judged;
        self.cuts.iter_mut().zip(&o.cuts).for_each(|(a, b)| *a += b);
        self.runs.iter_mut().zip(&o.runs).for_each(|(a, b)| *a += b);
        self.left.extend(o.left.iter().cloned());
    }
}

struct Problem {
    m: Model,
    x: Vec<Vec<i32>>,
    y: Vec<Vec<i32>>,
    /// By smelter: it is one of the needed ones, which never stop. None if there are no others.
    z: Vec<i32>,
    vars: i32,
}

/// The rules that need no flow: one type per cell, one inlet per item, links with ends, power.
fn rules(m: Model, sat: &mut Sat) -> Problem {
    let mut n = 0;
    let mut fresh = || { n += 1; n };
    let x: Vec<Vec<i32>> = m.types.iter().map(|t| t.iter().map(|_| fresh()).collect()).collect();
    let y: Vec<Vec<i32>> = m.uses.iter().map(|t| t.iter().map(|_| fresh()).collect()).collect();
    x.iter().chain(&y).for_each(|v| sat.one(v));
    // Exactly as many as needed: of any more one isn't, and of any set too big for the rest one is.
    let z: Vec<i32> = if m.k > m.need { (0..m.k).map(|_| fresh()).collect() } else { vec![] };
    let vars = fresh() - 1;
    if !z.is_empty() {
        for v in 0..1u32 << m.k {
            let list = |sign: i32| bits(v as u128).map(|i| sign * z[i]).collect();
            if v.count_ones() as usize == m.need + 1 { sat.add(list(-1)) }
            if v.count_ones() as usize == m.k - m.need + 1 { sat.add(list(1)) }
        }
    }
    for item in [SAND, COAL] {
        let v: Vec<i32> = y.iter().zip(&m.uses).flat_map(|(y, u)| y.iter().zip(u).filter(|(_, u)| u.brings(item)).map(|(y, _)| *y)).collect();
        sat.one(&v);
    }
    let near = |at: (i32, i32), size: i32| -> Vec<i32> {
        (0..x.len()).filter(|&c| reaches(m.t.cells[c], at, size)).map(|c| x[c][0]).collect()
    };
    // A smelter that isn't needed may stand without power.
    m.t.smelters.iter().enumerate().for_each(|(i, &s)| sat.add(near(s, 2).into_iter().chain(z.get(i).map(|v| -v)).collect()));
    for c in 0..x.len() {
        for (i, t) in m.types[c].iter().enumerate() {
            match *t {
                Type::Link(p, e, _) => {
                    let mut v = vec![-x[c][i]];
                    v.extend(m.types[e].iter().zip(&x[e]).filter(|(t, _)| matches!(t, Type::End(q) | Type::Link(q, ..) if *q == p) && !matches!(t, Type::Link(_, b, _) if *b == c)).map(|(_, v)| *v));
                    sat.add(v);
                    if p {
                        let mut v = near(m.t.cells[c], 1);
                        v.retain(|&l| l != x[c][0]);
                        v.push(-x[c][i]);
                        sat.add(v);
                    }
                }
                Type::LinkOut(p, d) => {
                    let f = m.faces.iter().position(|&f| f == (c, d)).unwrap();
                    sat.add(vec![-x[c][i], y[f][1]]);
                    if p {
                        let mut v = near(m.t.cells[c], 1);
                        v.retain(|&l| l != x[c][0]);
                        v.push(-x[c][i]);
                        sat.add(v);
                    }
                }
                Type::Quarter(q, a) => {
                    let (ax, ay) = m.t.cells[a];
                    for r in (0..4).filter(|&r| r != q) {
                        let e = m.t.cells.iter().position(|&p| p == (ax + r as i32 % 2, ay + r as i32 / 2)).unwrap();
                        let j = m.types[e].iter().position(|&t| t == Type::Quarter(r, a)).unwrap();
                        sat.add(vec![-x[c][i], x[e][j]]);
                    }
                }
                _ => {}
            }
        }
    }
    for (f, &(c, _)) in m.faces.iter().enumerate() {
        for (u, &use_) in m.uses[f].iter().enumerate() {
            if use_ != Face::None {
                sat.add(vec![-y[f][u], -x[c][0]]);
            }
            let kinds: Vec<usize> = [SAND, COAL].into_iter().filter(|&i| use_.link(i)).collect();
            if !kinds.is_empty() {
                let phase = kinds.iter().any(|&i| !m.link_ok(i));
                let mut v = vec![-y[f][u]];
                v.extend(m.types[c].iter().zip(&x[c]).filter(|(t, _)| matches!(t, Type::End(q) | Type::Link(q, ..) if *q || !phase)).map(|(_, v)| *v));
                sat.add(v);
            }
        }
    }
    Problem { m, x, y, z, vars }
}

/// Set: what passes the cuts is left as it is, without runs.
static NO_RUNS: AtomicBool = AtomicBool::new(false);

/// Layouts judged before.
type Known = std::collections::HashSet<Sets>;

/// Goes through a whole family around a layout that passes the cuts: other blocks in some of its cells, outlets
/// more or less, as long as the rules without flow aren't touched. Each member either fails a cut or is judged.
/// Returns the family, for one clause.
fn family(m: &Model, one: &Sets, n: &mut Count, known: &mut Known, alive: u32) -> Sets {
    const MOST: usize = 4000;
    let plain = |t: Type| !matches!(t, Type::Inert | Type::LinkOut(..) | Type::Link(..) | Type::Quarter(..) | Type::End(_));
    let cells = one.cells.len();
    // For each cell and face, what also passes with the rest unchanged.
    let mut room: Vec<(usize, u128)> = vec![];
    for c in 0..cells {
        let now = one.cells[c].trailing_zeros() as usize;
        if !plain(m.types[c][now]) { continue }
        let mut v = one.cells[c];
        for i in (0..m.types[c].len()).filter(|&i| i != now && plain(m.types[c][i])) {
            let mut s = one.clone();
            s.cells[c] = 1 << i;
            if m.fails(&s, None, alive).is_none() { v |= 1 << i }
        }
        if v != one.cells[c] { room.push((c, v)) }
    }
    for f in 0..one.faces.len() {
        // None and Out are the first two uses.
        let c = m.faces[f].0;
        if one.faces[f] > 2 || one.cells[c] == 1 || matches!(m.types[c][one.cells[c].trailing_zeros() as usize], Type::LinkOut(..)) { continue }
        let mut s = one.clone();
        s.faces[f] ^= 3;
        if m.fails(&s, None, alive).is_none() { room.push((cells + f, 3)) }
    }
    room.sort_by_key(|r| std::cmp::Reverse(r.1.count_ones()));
    let mut size = 1;
    room.retain(|r| {
        let next = size * r.1.count_ones() as usize;
        if next <= MOST { size = next }
        next <= MOST
    });
    let lists: Vec<Vec<usize>> = room.iter().map(|r| bits(r.1).collect()).collect();
    for mut j in 0..size {
        let mut s = one.clone();
        for ((e, _), l) in room.iter().zip(&lists) {
            if *e < cells { s.cells[*e] = 1 << l[j % l.len()] } else { s.faces[*e - cells] = 1 << l[j % l.len()] }
            j /= l.len();
        }
        if m.fails(&s, None, alive).is_some() { continue }
        let t0 = std::time::Instant::now();
        n.candidates += 1;
        if std::env::var("TALK").is_ok() && n.candidates % 1777 == 0 { eprintln!("CAND {}", text(m, &Layout { cells: s.cells.iter().enumerate().map(|(i, t)| m.types[i][t.trailing_zeros() as usize]).collect(), faces: s.faces.iter().enumerate().map(|(i, u)| m.uses[i][u.trailing_zeros() as usize]).collect() })) }
        if std::env::var("TALK").is_ok() && n.candidates % 200 == 0 { eprintln!("{} of {size}, {:?} {:?} {:.0?}", n.candidates, n.cuts, n.runs, n.time) }
        let l = Layout { cells: s.cells.iter().enumerate().map(|(i, t)| m.types[i][t.trailing_zeros() as usize]).collect(), faces: s.faces.iter().enumerate().map(|(i, u)| m.uses[i][u.trailing_zeros() as usize]).collect() };
        // With smelters to spare the same layout comes back for other choices of the ones that never stop.
        if m.k > m.need && known.contains(&s) { continue }
        n.judged += 1;
        if let Some((o, w)) = judge(&m.t, &m.faces, &l, m.need, &mut n.runs) {
            n.left.push(format!("{w:.2?} in {o:?}: {}", text(m, &l)));
        }
        if m.k > m.need { known.insert(s); }
        n.time[2] += t0.elapsed().as_secs_f64();
    }
    let mut all = one.clone();
    for (e, v) in room {
        if e < cells { all.cells[e] = v } else { all.faces[e - cells] = v as u16 }
    }
    all
}

/// `inlets`: the faces where coal and sand come in.
fn solve(m: Model, inlets: (usize, usize), first: Option<&AtomicUsize>, keep: Option<&str>) -> Count {
    let mut sat = Sat { s: CaDiCal::new(), clauses: vec![] };
    let p = rules(m, &mut sat);
    for (item, f) in [(COAL, inlets.0), (SAND, inlets.1)] {
        sat.add(p.y[f].iter().zip(&p.m.uses[f]).filter(|(_, u)| u.brings(item)).map(|(y, _)| *y).collect());
    }
    let mut n = Count::default();
    let mut seed = 1u64;
    let mut known = Known::new();
    loop {
        if let Some(f) = first {
            // Only whether there is one at all.
            f.fetch_add((n.left.len() > 0) as usize, Relaxed);
            if f.load(Relaxed) > 0 { return n }
        }
        n.solves += 1;
        if n.solves % 100 == 0 && n.candidates > 20000 { eprintln!("{:?} {inlets:?}: solves {} candidates {} runs {:?} {:.0?}", p.m.t.smelters, n.solves, n.candidates, n.runs, n.time) }
        let t0 = std::time::Instant::now();
        let found = sat.s.solve() == Status::SATISFIABLE;
        n.time[0] += t0.elapsed().as_secs_f64();
        if !found { break }
        let t0 = std::time::Instant::now();
        let mut pick = |v: &Vec<i32>| v.iter().position(|&l| sat.s.val(l) > 0).unwrap();
        let (c, f): (Vec<usize>, Vec<usize>) = (p.x.iter().map(&mut pick).collect(), p.y.iter().map(&mut pick).collect());
        let one = Sets { cells: c.iter().map(|&i| 1 << i).collect(), faces: f.iter().map(|&i| 1 << i).collect() };
        let alive = p.z.iter().enumerate().filter(|(_, l)| sat.s.val(**l) > 0).map(|(i, _)| 1 << i).sum::<u32>();
        let alive = if p.z.is_empty() { p.m.all() } else { alive };
        // Which smelters the clause speaks of.
        let mut of = 0;
        let sets = match p.m.fails(&one, None, alive) {
            Some(why) => {
                n.cuts[match why { Reason::Starved(..) => 0, Reason::Stuck(_) => 1, Reason::Idle(_) => 2, Reason::Dry(_) => 3, Reason::Flow => 4, Reason::Drain(..) => 5 }] += 1;
                let mut order: Vec<usize> = (0..c.len() + f.len()).collect();
                for i in (1..order.len()).rev() {
                    seed = seed.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
                    order.swap(i, (seed >> 33) as usize % (i + 1));
                }
                if let Reason::Starved(_, m) | Reason::Stuck(m) | Reason::Drain(_, m) = why { of = 1 << m }
                p.m.widen(&one, why, &order)
            }
            None => {
                if NO_RUNS.load(Relaxed) {
                    n.candidates += 1;
                    n.left.push(text(&p.m, &Layout { cells: c.iter().enumerate().map(|(i, &t)| p.m.types[i][t]).collect(), faces: f.iter().enumerate().map(|(i, &u)| p.m.uses[i][u]).collect() }));
                    return n;
                }
                of = alive;
                let sets = family(&p.m, &one, &mut n, &mut known, alive);
                n.time[1] += t0.elapsed().as_secs_f64();
                sets
            }
        };
        let mut v: Vec<i32> = p.z.iter().enumerate().filter(|(i, _)| of >> i & 1 == 1).map(|(_, l)| -l).collect();
        for (x, s) in p.x.iter().zip(&sets.cells) {
            v.extend(x.iter().enumerate().filter(|(i, _)| s >> i & 1 == 0).map(|(_, l)| *l));
        }
        for (y, s) in p.y.iter().zip(&sets.faces) {
            v.extend(y.iter().enumerate().filter(|(i, _)| s >> i & 1 == 0).map(|(_, l)| *l));
        }
        // The rest of a set is what the clause allows; a full set adds nothing.
        sat.add(v);
    }
    if let Some(path) = keep {
        let vars = p.vars;
        let mut s = format!("p cnf {vars} {}\n", sat.clauses.len());
        for c in &sat.clauses {
            c.iter().for_each(|l| s += &format!("{l} "));
            s += "0\n";
        }
        std::fs::write(path, s).unwrap();
    }
    n
}

fn text(m: &Model, l: &Layout) -> String {
    let mut s = format!("{:?};", m.t.smelters);
    for (c, t) in l.cells.iter().enumerate() {
        s += &format!(" {:?}={t:?}", m.t.cells[c]);
    }
    s += ";";
    for (f, u) in l.faces.iter().enumerate().filter(|(_, u)| **u != Face::None) {
        s += &format!(" {:?}{}:{u:?}", m.t.cells[m.faces[f].0], ["E", "N", "W", "S"][m.faces[f].1]);
    }
    s
}

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    if let Some(i) = args.iter().position(|a| a == "--spare") {
        check::SPARE.store(args[i + 1].parse().unwrap(), Relaxed);
        args.drain(i..i + 2);
    }
    if let Some(i) = args.iter().position(|a| a == "--low") {
        check::LOW.store(true, Relaxed);
        args.remove(i);
    }
    let args = args;
    let num = |i: usize| args[i].parse::<i32>().unwrap();
    let opt = |k: &str| args.iter().position(|a| a == k).map(|i| args[i + 1].clone());
    match args.first().map(|s| s.as_str()) {
        Some("tilings") => println!("{}", tiling::all(num(1), num(2), num(3) as usize).len()),
        Some("box") => {
            let (w, h, k) = (num(1), num(2), num(3) as usize);
            // The least request that needs k smelters. What the cuts rule out then is ruled out for all greater ones.
            let rates = [2.0 * least(k), least(k)];
            // Smelters in the box, if more than the request needs.
            let count = opt("--smelters").map_or(k, |v| v.parse().unwrap());
            let all: Vec<_> = tiling::all(w, h, count);
            let (from, to) = (opt("--from").map_or(0, |v| v.parse().unwrap()), opt("--to").map_or(all.len(), |v| v.parse().unwrap()).min(all.len()));
            let link_out = args.iter().any(|a| a == "--link-out");
            let off = |k: &str| !args.iter().any(|a| a == k);
            let use_ = Rules { leak: off("--no-leak"), last: off("--no-last"), idle: off("--no-idle"), useless: !off("--useless"), flow: off("--no-flow") };
            NO_RUNS.store(args.iter().any(|a| a == "--no-runs"), Relaxed);
            let first = args.iter().any(|a| a == "--first");
            let found = AtomicUsize::new(0);
            let threads = opt("--threads").map_or(4, |v| v.parse().unwrap());
            let dir = opt("--out").unwrap_or("runs".into());
            std::fs::create_dir_all(format!("{dir}/cnf")).unwrap();
            let name = if count == k { format!("{w}x{h}k{k}") } else { format!("{w}x{h}k{k}m{count}") };
            let path = format!("{dir}/{name}.txt");
            let done: Vec<usize> = std::fs::read_to_string(&path).unwrap_or_default().lines().filter_map(|l| l.strip_prefix("tiling ")?.split(':').next()?.parse().ok()).collect();
            let log = Mutex::new(std::fs::OpenOptions::new().create(true).append(true).open(&path).unwrap());
            // Pieces: a tiling and the faces of its two inlets.
            let mut pieces = vec![];
            for i in (from..to).filter(|i| !done.contains(i)) {
                let t = &all[i];
                let touched = t.smelters.iter().filter(|&&(x, y)| t.cells.iter().any(|&(a, b)| (x - 1..x + 3).contains(&a) && (y..y + 2).contains(&b) || (y - 1..y + 3).contains(&b) && (x..x + 2).contains(&a))).count() >= k;
                let n = if touched { Model::new(t.clone(), rates, link_out, use_).faces.len() } else { 0 };
                if n == 0 {
                    writeln!(log.lock().unwrap(), "tiling {i}: {:?} {}", t.smelters, if touched { "has no free cell on the edge" } else { "has too few smelters that touch a free cell" }).unwrap();
                }
                pieces.extend((0..n * n).map(|j| (i, j / n, j % n)));
            }
            if let Some(p) = opt("--piece") {
                let v: Vec<usize> = p.split(',').map(|x| x.parse().unwrap()).collect();
                pieces.retain(|q| (q.1, q.2) == (v[0], v[1]));
            }
            let mut open: Vec<(usize, f64, Count)> = all.iter().enumerate().map(|(i, _)| (pieces.iter().filter(|p| p.0 == i).count(), 0.0, Count::default())).collect();
            let tail = |i: usize, n: &Count, time: f64| format!("{:?} solves {} cuts {:?} candidates {} different {} runs {:?} left {} in {time:.1}s\n", all[i].smelters, n.solves, n.cuts, n.candidates, n.judged, n.runs, n.left.len());
            // What earlier runs finished.
            let part = format!("{dir}/{name}.pieces");
            for l in std::fs::read_to_string(&part).unwrap_or_default().lines() {
                let v: Vec<f64> = l.split(' ').map(|x| x.parse().unwrap()).collect();
                let id = (v[0] as usize, v[1] as usize, v[2] as usize);
                let Some(at) = pieces.iter().position(|p| *p == id) else { continue };
                pieces.remove(at);
                let o = &mut open[id.0];
                o.0 -= 1;
                o.1 += v[3];
                o.2.add(&Count { solves: v[4] as u64, cuts: std::array::from_fn(|j| v[5 + j] as u64), candidates: v[11] as u64, runs: std::array::from_fn(|j| v[12 + j] as u64), left: vec![String::new(); v[16] as usize], time: [0.0; 3], judged: v.get(20).map_or(0, |&x| x as u64) });
            }
            let open = Mutex::new(open);
            let parts = Mutex::new(std::fs::OpenOptions::new().create(true).append(true).open(&part).unwrap());
            let next = AtomicUsize::new(0);
            std::thread::scope(|s| (0..threads).for_each(|_| {
                s.spawn(|| loop {
                    let Some(&(i, a, b)) = pieces.get(next.fetch_add(1, Relaxed)) else { break };
                    if first && found.load(Relaxed) > 0 { break }
                    let start = std::time::Instant::now();
                    let n = solve(Model::new(all[i].clone(), rates, link_out, use_), (a, b), first.then_some(&found), Some(&format!("{dir}/cnf/{name}-{i}-{a}-{b}.cnf")));
                    let time = start.elapsed().as_secs_f64();
                    let mut o = open.lock().unwrap();
                    n.left.iter().for_each(|l| writeln!(log.lock().unwrap(), "left {i}: {l}").unwrap());
                    let list: Vec<String> = [n.solves].iter().chain(&n.cuts).chain(&[n.candidates]).chain(&n.runs).chain(&[n.left.len() as u64]).map(|x| x.to_string()).collect();
                    writeln!(parts.lock().unwrap(), "{i} {a} {b} {time:.2} {} {:.1} {:.1} {:.1} {}", list.join(" "), n.time[0], n.time[1], n.time[2], n.judged).unwrap();
                    let e = &mut o[i];
                    e.0 -= 1;
                    e.1 += time;
                    e.2.add(&n);
                    if e.0 == 0 {
                        write!(log.lock().unwrap(), "tiling {i}: {}", tail(i, &e.2, e.1)).unwrap();
                    }
                });
            }));
            println!("{name}: {} tilings done, see {path}", to - from);
        }
        // range FILE W H K ORDERS TICKS: lines of layouts, as a search leaves them.
        Some("range") => {
            let lines: Vec<String> = std::fs::read_to_string(&args[1]).unwrap().lines().filter(|l| l.starts_with("left")).map(|l| l.into()).collect();
            let next = AtomicUsize::new(0);
            let (w, h, k, n, ticks) = (num(2), num(3), num(4) as usize, num(5) as u64, num(6) as u64);
            std::thread::scope(|s| (0..opt("--threads").map_or(4, |v| v.parse().unwrap())).for_each(|_| { s.spawn(|| while let Some(l) = lines.get(next.fetch_add(1, Relaxed)) {
                let r = range::range(l, w, h, k, n, ticks);
                let good: Vec<String> = r.iter().filter(|r| r.1 > 0).map(|r| format!("{:.2}:{}", r.0, r.1)).collect();
                println!("{} of {n} orders | {}", good.join(" "), l.rsplit(": [").next().unwrap());
            }); }));
        }
        Some("check") => std::thread::scope(|s| args[1..].iter().for_each(|f| { s.spawn(move || println!("{f}: {}", check::print(f))); })),
        Some("random") => std::thread::scope(|s| (0..4).for_each(|i| { let (w, h, k, n) = (num(1), num(2), num(3) as usize, num(4) as u64); let c = args.get(5).map_or(k, |v| v.parse().unwrap()); s.spawn(move || println!("{w}x{h} k={k} of {c}: {:?} tried, excluded, wrongly", check::random(w, h, k, c, 11 + i, n))); })),
        Some("mutate") => std::thread::scope(|s| args[2..].iter().enumerate().for_each(|(i, f)| { let n = num(1) as u64; s.spawn(move || println!("{f}: {:?} still run, of these pass, useless block, wrongly excluded, stop without it", check::mutate(f, 5 + i as u64, n))); })),
        Some("members") => std::thread::scope(|s| args[2..].iter().enumerate().for_each(|(i, f)| { let n = num(1) as u64; s.spawn(move || println!("{f}: {:?} layouts from widened reasons, that don't fail", check::members(f, 5 + i as u64, n))); })),
        Some("proof") => {
            let next = AtomicUsize::new(1);
            std::thread::scope(|s| (0..4).for_each(|_| { s.spawn(|| while let Some(f) = args.get(next.fetch_add(1, Relaxed)) { println!("{f}: {}", proof::check(f)) }); }));
        }
        _ => eprintln!("{}", include_str!("main.rs").lines().take_while(|l| l.starts_with("//!")).map(|l| &l[3..]).collect::<Vec<_>>().join("\n")),
    }
}
