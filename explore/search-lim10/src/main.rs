//! lim10: which boxes can hold a print for k smelters? README.md explains.
mod climb;
mod cuts;
mod geo;
mod lp;
mod model;
mod tree;
use geo::*;
use model::*;
use std::io::Write;
use std::sync::Mutex;
use std::time::Instant;

/// A print of sim2 as a choice of types on its own tiling.
fn fix(text: &str) -> (Geo, Vec<Ty>, [usize; 2]) {
    use sim2::Block as B;
    let p = sim2::print::Print::parse(text).unwrap();
    let (x0, y0) = (p.tiles.iter().map(|t| t.x).min().unwrap(), p.tiles.iter().map(|t| t.y).min().unwrap());
    let (w, h) = p.size();
    let s: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block == B::Smelter).map(|t| (t.x - x0, t.y - y0)).collect();
    let g = Geo::new(w, h, &s);
    let ty = g.free.iter().map(|&(x, y)| {
        let t = p.tiles.iter().find(|t| { let s = t.block.size(); (t.x - x0..t.x - x0 + s).contains(&x) && (t.y - y0..t.y - y0 + s).contains(&y) });
        // an empty tile: a node that isn't needed
        let Some(t) = t else { return Ty::Gate };
        let to = t.to.map(|(a, b)| g.free.iter().position(|&f| f == (a - x0, b - y0)).unwrap());
        let r = t.rot as u8;
        match t.block {
            B::Node => Ty::Node,
            B::Conveyor | B::Titanium | B::Armored => Ty::Belt(r),
            B::Junction => Ty::Junction,
            B::Router => Ty::Router,
            B::Distributor => Ty::Dist(g.squares.iter().position(|q| g.free[q[0]] == (t.x - x0, t.y - y0)).unwrap()),
            B::Unloader => Ty::Unloader,
            B::Bridge => to.map_or(Ty::BridgeEnd, Ty::Bridge),
            B::Phase => to.map_or(Ty::PhaseEnd, Ty::Phase),
            // the start of a plastanium line has nothing leading into it
            B::Plastanium => {
                let led = p.tiles.iter().any(|q| q.block == B::Plastanium && (q.x + D4[q.rot].0, q.y + D4[q.rot].1) == (t.x, t.y));
                if led { Ty::Stack(r) } else { Ty::Load(r) }
            }
            b if b.instant() => Ty::Gate,
            b => panic!("{b:?}"),
        }
    }).collect();
    let port = [sim2::COAL, sim2::SAND].map(|i| { let q = p.inlets.iter().find(|q| q.item == i).unwrap(); 
        // an inlet drawn with outside supply starts there; take the nearest block of the print
        let (mut x, mut y) = (q.x - x0, q.y - y0);
        if let Some(t) = p.outside.iter().find(|t| (t.x, t.y) == (q.x, q.y)) { if let Some((a, b)) = t.to { (x, y) = (a - x0, b - y0); } else { while x < 0 || y < 0 || x >= w || y >= h { x += D4[t.rot].0; y += D4[t.rot].1; } } }
        g.free.iter().position(|&f| f == (x, y)).unwrap_or(usize::MAX) });
    // an end without a link that is no inlet does nothing
    let mut ty: Vec<Ty> = ty;
    for c in 0..ty.len() {
        let linked = ty.iter().any(|t| *t == Ty::Phase(c) || *t == Ty::Bridge(c));
        if matches!(ty[c], Ty::PhaseEnd | Ty::BridgeEnd) && !linked && !port.contains(&c) { ty[c] = Ty::Gate; }
    }
    (g, ty, port)
}

/// A print of explore/sat/small for sim2.
fn simulated(smelters: &[(i32, i32)], movers: &[(i32, i32)], words: &[&str], ports: &[(i32, i32)], exits: &[(usize, usize)], free: &[(i32, i32)]) -> sim2::print::Print {
    use sim2::{Block as B, print::*, Place};
    let mut p = Print { want: 1.5 * smelters.len() as f64, ..Print::default() };
    let nums = |s: &str| -> Vec<usize> { s.split(|c: char| !c.is_ascii_digit()).filter_map(|x| x.parse().ok()).collect() };
    // small numbers the items sand, coal, silicon as sim2 does
    let item = |i: usize| (i < 3).then_some(i as u8);
    let mut dist = vec![];
    for (j, w) in words.iter().enumerate() {
        let (x, y) = movers[j];
        let v = nums(w);
        let mut t = Place::new(B::Router, x, y, 0);
        match w.split('(').next().unwrap() {
            "Belt" => { t.block = [B::Conveyor, B::Titanium, B::Armored, B::Plastanium][v[0]]; t.rot = v[1]; }
            "Junction" => t.block = B::Junction,
            "Router" => {}
            "Span" => { t.block = [B::Bridge, B::Phase][v[0]]; if v[1] != 99 { t.to = Some(movers[v[1]]); } }
            "Sorter" => { t.block = if w.contains("true") { B::InvertedSorter } else { B::Sorter }; t.item = item(v[0]); }
            "Gate" => t.block = if w.contains("true") { B::Underflow } else { B::Overflow },
            "Unloader" => { t.block = B::Unloader; t.item = item(v[0]); }
            "Dist" => { dist.push((x, y)); continue; }
            x => panic!("{x}"),
        }
        p.tiles.push(t);
    }
    while let Some(&(x, y)) = dist.iter().min_by_key(|p| (p.1, p.0)) {
        p.tiles.push(Place::new(B::Distributor, x, y, 0));
        dist.retain(|q| !((x..x + 2).contains(&q.0) && (y..y + 2).contains(&q.1)));
    }
    for &(x, y) in smelters { p.tiles.push(Place::new(B::Smelter, x, y, 0)); }
    let need: Vec<(i32, i32)> = smelters.iter().copied().chain(p.tiles.iter().filter(|t| t.block == B::Phase && t.to.is_some()).map(|t| (t.x, t.y))).collect();
    for &(x, y) in free.iter().filter(|f| !movers.contains(f)) {
        let mut t = Place::new(B::Node, x, y, 0);
        t.links = Some(need.iter().copied().take(9).collect());
        p.nodes.push((x, y));
        p.tiles.push(t);
    }
    p.nodes.truncate(1);
    let k = smelters.len() as f64;
    for (i, q) in ports.iter().enumerate() {
        let (x, y) = movers[q.0 as usize];
        p.inlets.push(Inlet { item: [sim2::COAL, sim2::SAND][i], x, y, from: q.1 as usize, rate: [1.5, 3.0][i] * k });
    }
    for &(j, side) in exits { let (x, y) = movers[j]; p.outlets.push(Outlet { x, y, side }); }
    p
}

/// Prints for sim2 that do what a relaxed solution asks for: every sorter setting that agrees with its flows, or a gate.
/// Tries up to `most` of them, in random choices, and says how the best did.
fn realize(g: &Geo, m: &Model, want: f64, x: &[f64], most: usize, seed: u64) -> (f64, String, sim2::print::Print) {
    use sim2::{Block as B, print::*, Place};
    let some = |v: &Vec<usize>| v.iter().any(|&c| x[c] > 1.0);
    let ty: Vec<Ty> = m.ty.iter().map(|v| v.iter().fold((Ty::Node, -1.0), |b, &(t, z)| if x[z] > b.1 { (t, x[z]) } else { b }).0).collect();
    let mut rng = seed;
    let mut next = |n: usize| { rng = rng.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407); ((rng >> 33) as usize) % n };
    // item numbers of sim2 for coal, sand, silicon
    let id = [sim2::COAL, sim2::SAND, sim2::SILICON];
    let mut best: Option<(f64, String, Print)> = None;
    for _ in 0..most {
        let mut p = Print { want, name: format!("{want} in {}x{}", g.w, g.h), ..Print::default() };
        for &(x, y) in &g.smelters { p.tiles.push(Place::new(B::Smelter, x, y, 0)); }
        for (c, &(a, b)) in g.free.iter().enumerate() {
            let mut t = Place::new(B::Node, a, b, 0);
            match ty[c] {
                Ty::Node => {
                    let mut l: Vec<(i32, i32)> = vec![];
                    for (d, &(u, v)) in m.ty.iter().zip(&g.free).filter(|(d, _)| d.iter().any(|z| matches!(z.0, Ty::Phase(_)) && x[z.1] > 0.5)).chain([]) { let _ = d; if g.laser(c, (u, v), 1) { l.push((u, v)); } }
                    for (i, &s) in g.smelters.iter().enumerate() { if g.laser(c, s, 2) && !g.side[c].contains(&Side::Smelter(i)) { l.push(s); } }
                    l.retain(|&(u, v)| (u - a).abs() + (v - b).abs() > 1);
                    l.truncate(9);
                    t.links = Some(l);
                    p.nodes.push((a, b));
                }
                Ty::Belt(r) => { t.block = [B::Titanium, B::Armored, B::Titanium][next(3)]; t.rot = r as usize; }
                Ty::Load(r) | Ty::Stack(r) => { t.block = B::Plastanium; t.rot = r as usize; }
                Ty::Junction => t.block = B::Junction,
                Ty::Router => t.block = B::Router,
                Ty::Dist(q) => { if g.squares[q][0] != c { continue; } t.block = B::Distributor; }
                Ty::PhaseEnd => t.block = B::Phase,
                Ty::BridgeEnd => t.block = B::Bridge,
                Ty::Phase(b) => { t.block = B::Phase; t.to = Some(g.free[b]); }
                Ty::Bridge(b) => { t.block = B::Bridge; t.to = Some(g.free[b]); }
                Ty::Unloader => {
                    let v: Vec<usize> = (0..3).filter(|&i| some(&m.pull[i][c])).collect();
                    t.block = B::Unloader;
                    if v.len() == 1 { t.item = Some(id[v[0]]); }
                }
                Ty::Gate => {
                    // straight, sideways per item
                    let need: Vec<[bool; 2]> = (0..3).map(|i| [some(&m.gate[i][c][0]), some(&m.gate[i][c][1])]).collect();
                    let mut v = vec![];
                    for i in 0..4 { for inv in [false, true] {
                        // item j goes straight if it is the sorter's item (inverted: if it isn't)
                        let fits = (0..3).all(|j| { let straight = (i == j) != inv; !need[j][straight as usize] });
                        if fits { v.push((if inv { B::InvertedSorter } else { B::Sorter }, (i < 3).then(|| id[i]))); }
                    } }
                    if v.is_empty() || next(6) == 0 { v = vec![(B::Overflow, None), (B::Underflow, None)]; }
                    (t.block, t.item) = v[next(v.len())];
                }
            }
            p.tiles.push(t);
        }
        for i in 0..2 {
            let c = (0..g.free.len()).find(|&c| m.port[i][c].is_some_and(|z| x[z] > 0.5)).unwrap();
            let out: Vec<usize> = (0..4).filter(|&d| g.side[c][d] == Side::Out).collect();
            // not the side on which silicon leaves, if there is another
            let mut sides: Vec<usize> = out.iter().copied().filter(|&d| !some(&m.outs[c][d])).collect();
            if sides.is_empty() { sides = out; }
            p.inlets.push(Inlet { item: id[i], x: g.free[c].0, y: g.free[c].1, from: sides[next(sides.len())], rate: [1.0, 2.0][i] * want });
        }
        for c in 0..g.free.len() { for d in 0..4 { if some(&m.outs[c][d]) && !p.inlets.iter().any(|l| (l.x, l.y) == g.free[c] && l.from == d) { p.outlets.push(Outlet { x: g.free[c].0, y: g.free[c].1, side: d }); } } }
        for i in (1..p.tiles.len()).rev() { p.tiles.swap(i, next(i + 1)); }
        let r = match p.measure(&sim2::Options::default(), 200) {
            Ok(r) => r,
            Err(e) => { if best.is_none() { best = Some((-9.0, format!("no print ({e})"), p)); } continue; }
        };
        let score = r.rate / want - if r.status == "wrong item" || r.status == "leak" { 0.5 } else { 0.0 };
        if best.as_ref().is_none_or(|b| score > b.0) { best = Some((score, format!("{} {:.3}", r.status, r.rate), p)); }
    }
    best.unwrap()
}

fn show(g: &Geo, m: &Model, x: &[f64]) -> String {
    let mut s = String::new();
    for (i, l) in g.draw().iter().enumerate() {
        let y = g.h - 1 - i as i32;
        s += "  ";
        for (a, ch) in l.chars().enumerate() {
            let c = g.free.iter().position(|&f| f == (a as i32, y));
            s.push(match c {
                None => ch,
                Some(c) => {
                    let t = m.ty[c].iter().fold((Ty::Node, -1.0), |b, &(t, z)| if x[z] > b.1 { (t, x[z]) } else { b }).0;
                    match t { Ty::Node => '*', Ty::Belt(r) => ['>', '^', '<', 'v'][r as usize], Ty::Load(r) | Ty::Stack(r) => ['}', 'n', '{', 'u'][r as usize],
                        Ty::Junction => '+', Ty::Gate => '#', Ty::Router => 'o', Ty::Dist(_) => '0', Ty::Unloader => '%', Ty::PhaseEnd => 'p', Ty::BridgeEnd => 'b', Ty::Phase(_) => '=', Ty::Bridge(_) => '-' }
                }
            });
        }
        s.push('\n');
    }
    for i in 0..2 { if let Some(c) = (0..g.free.len()).find(|&c| m.port[i][c].is_some_and(|p| x[p] > 0.5)) { s += &format!("  {} at {:?}", ["coal", "sand"][i], g.free[c]); } }
    s.push('\n');
    s
}

/// The request in thousandths of silicon a second: W=..., or else the most that K - 1 smelters make, which stands for every
/// request that needs K.
fn rate(k: usize) -> i64 { std::env::var("W").map_or(1500 * (k as i64 - 1), |s| s.parse().unwrap()) }

fn pure() -> u8 { std::env::var("PURE").map_or(0, |s| s.parse().unwrap()) }

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let num = |i: usize, d: u64| a.get(i).and_then(|s| s.parse().ok()).unwrap_or(d);
    match a.first().map(|s| s.as_str()) {
        // lim10 fits print.json...: does the print satisfy every row?
        Some("fits") => for f in &a[1..] {
            let (g, ty, port) = fix(&std::fs::read_to_string(f).unwrap());
            // its own request, unless W says otherwise
            let want = sim2::print::Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap().want;
            let w = std::env::var("W").map_or((want * 1000.0).round() as i64, |s| s.parse().unwrap());
            let m = build(&g, ((w + 1499) / 1500) as usize, w, pure());
            let mut ub = m.lp.ub.clone();
            for (c, v) in m.ty.iter().enumerate() {
                assert!(v.iter().any(|x| x.0 == ty[c]), "{f}: {:?} {:?}", g.free[c], ty[c]);
                for &(t, z) in v { if t != ty[c] { ub[z] = 0; } }
            }
            for i in 0..2 { if port[i] != usize::MAX { for (c, p) in m.port[i].iter().enumerate() { if let Some(p) = p { if c != port[i] { ub[*p] = 0; } } } } }
            let zero: Vec<usize> = (0..ub.len()).filter(|&c| ub[c] == 0).collect();
            let mut s = tree::Search::new(&m, 2000).with_cuts(&g);
            s.enter(vec![zero]);
            let r = s.run();
            // Found: a solution in whole numbers, with the cuts
            let how = match r { tree::End::Found(_) => "fits", tree::End::Refuted(_) if s.open.is_empty() => "REFUSED", _ => "undecided" };
            println!("{f}: {how}, ports {port:?} ({} nodes, {} columns, {} rows)", s.nodes, ub.len(), m.lp.rows.len());
        },
        // lim10 box K W H [threads] [nodes per part] [from] [to] [smelters in all]
        Some("box") => {
            let (k, w, h) = (num(1, 0) as usize, num(2, 0) as i32, num(3, 0) as i32);
            let all = num(8, k as u64) as usize;
            let t = tilings(w, h, all);
            let (from, to) = (num(6, 0) as usize, (num(7, u64::MAX) as usize).min(t.len()));
            // a tiling that takes more nodes is cut into parts, which any thread takes up
            let cut = num(5, 300);
            let most = std::env::var("MOST").ok().and_then(|s| s.parse().ok()).unwrap_or(u64::MAX);
            eprintln!("k={k} of {all}, w={}, {w}x{h}: {} tilings", rate(k), t.len());
            struct Job { nodes: u64, open: usize, time: f64, dead: bool, closed: f64, stuck: u64 }
            struct Work { next: usize, parts: Vec<(usize, Vec<Vec<usize>>)>, busy: usize, jobs: std::collections::HashMap<usize, Job>, sum: [usize; 3] }
            let work = Mutex::new(Work { next: from, parts: vec![], busy: 0, jobs: Default::default(), sum: [0; 3] });
            let start = Instant::now();
            std::thread::scope(|sc| for _ in 0..num(4, 4) { sc.spawn(|| loop {
                let (i, path) = {
                    let mut q = work.lock().unwrap();
                    if let Some(p) = q.parts.pop() { q.busy += 1; if q.jobs[&p.0].dead { q.busy -= 1; continue; } p }
                    else if q.next < to { q.next += 1; q.busy += 1; let i = q.next - 1; q.jobs.insert(i, Job { nodes: 0, open: 1, time: 0.0, dead: false, closed: 0.0, stuck: 0 }); (i, vec![]) }
                    else if q.busy == 0 { break; }
                    else { drop(q); std::thread::sleep(std::time::Duration::from_millis(50)); continue; }
                };
                let g = Geo::new(w, h, &t[i]);
                let m = build(&g, k, rate(k), pure());
                let mut s = tree::Search::new(&m, cut);
                s = s.with_cuts(&g);
                s.enter(path);
                let t0 = Instant::now();
                let r = s.run();
                let mut q = work.lock().unwrap();
                q.busy -= 1;
                if std::env::var("STEPS").is_ok() { eprintln!("{} steps in {} solves, {} rows added", s.s.steps, s.s.solves, s.lp.rows.len() - m.lp.rows.len()); }
                let left = std::mem::take(&mut s.open);
                let job = q.jobs.get_mut(&i).unwrap();
                job.nodes += s.nodes;
                job.time += t0.elapsed().as_secs_f64();
                job.closed += s.closed;
                job.stuck += s.s.stuck;
                job.open += left.len();
                job.open -= 1;
                if job.dead { continue; }
                let (nodes, time) = (job.nodes, job.time);
                let mut line = None;
                if nodes / 5000 > (nodes - s.nodes) / 5000 { eprintln!("  {i}: {nodes} nodes, {} parts open, {:.4} closed, {} stuck, {time:.0} s", job.open, job.closed, job.stuck); }
                match &r {
                    tree::End::Found(x) => { job.dead = true; q.sum[1] += 1; q.busy += 1; drop(q);
                        let (_, how, p) = realize(&g, &m, rate(k) as f64 / 1000.0, x, 200, i as u64);
                        if let Ok(d) = std::env::var("SAVE") { std::fs::write(format!("{d}/k{k}-{w}x{h}-{i}.json"), p.json()).unwrap(); }
                        q = work.lock().unwrap();
                        q.busy -= 1;
                        line = Some(format!("{i} found {nodes} nodes {time:.1} s, in sim2 at best {how}\n{}", show(&g, &m, x))); }
                    tree::End::GaveUp => { job.dead = true; q.sum[2] += 1; line = Some(format!("{i} solver failed {nodes} nodes {time:.1} s")); }
                    _ if job.open == 0 => { q.sum[0] += 1; line = Some(format!("{i} refuted {nodes} nodes {time:.1} s")); }
                    _ if nodes > most => { job.dead = true; q.sum[2] += 1; line = Some(format!("{i} gave up {nodes} nodes {time:.1} s")); }
                    _ => {}
                }
                if let Some(l) = line { println!("{l}"); std::io::stdout().flush().unwrap(); }
                q.parts.extend(left.into_iter().map(|p| (i, p)));
            }); });
            let s = work.into_inner().unwrap().sum;
            println!("k={k} of {all}, w={}, {w}x{h}: refuted {}, found {}, gave up {}, {:.0} s", rate(k), s[0], s[1], s[2], start.elapsed().as_secs_f64());
        }
        // lim10 certify K W H [threads] [from] [to] [smelters in all]: the tilings, their rows and the search trees, for check.py
        Some("certify") => {
            let (k, w, h) = (num(1, 0) as usize, num(2, 0) as i32, num(3, 0) as i32);
            let t = tilings(w, h, num(7, k as u64) as usize);
            let (from, to) = (num(5, 0) as usize, (num(6, u64::MAX) as usize).min(t.len()));
            let next = Mutex::new(from);
            fn put(n: &tree::Node, out: &mut String) {
                let list = |v: &Vec<usize>| v.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(",");
                match n {
                    tree::Node::Leaf(y) => *out += &format!("leaf {}\n", y.iter().map(|(r, m)| format!("{r}:{m}")).collect::<Vec<_>>().join(" ")),
                    tree::Node::Split { all, off, kids } => {
                        let rest = all.iter().copied().filter(|c| !off.contains(c)).collect();
                        *out += &format!("split {} | {}\n", list(off), list(&rest));
                        put(&kids[0], out);
                        put(&kids[1], out);
                    }
                    tree::Node::Open => unreachable!(),
                }
            }
            std::thread::scope(|sc| for _ in 0..num(4, 4) { sc.spawn(|| loop {
                let i = { let mut n = next.lock().unwrap(); *n += 1; *n - 1 };
                if i >= to { break; }
                let g = Geo::new(w, h, &t[i]);
                let m = build(&g, k, rate(k), pure());
                let mut s = tree::Search::new(&m, u64::MAX).with_cuts(&g);
                let tree::End::Refuted(tree) = s.run() else { eprintln!("tiling {i} isn't refuted"); continue };
                let mut out = format!("tiling {}\ncolumns {}\n", g.smelters.iter().map(|p| format!("{},{}", p.0, p.1)).collect::<Vec<_>>().join(" "),
                    m.lp.ub.iter().map(|u| u.to_string()).collect::<Vec<_>>().join(" "));
                for r in &s.lp.rows { out += &format!("{} {} {}\n", if r.eq { "eq" } else { "le" }, r.rhs, r.terms.iter().map(|(c, a)| format!("{c}:{a}")).collect::<Vec<_>>().join(" ")); }
                put(&tree, &mut out);
                out += "end\n";
                let mut o = std::io::stdout().lock();
                o.write_all(out.as_bytes()).unwrap();
            }); });
        }
        // lim10 climb K W H SECONDS [threads] [smelters] [from] [to] [start.json]: annealing in sim2, each tiling for SECONDS
        Some("climb") => {
            let (k, w, h) = (num(1, 0) as usize, num(2, 0) as i32, num(3, 0) as i32);
            let t = tilings(w, h, num(6, k as u64) as usize);
            let (from, to) = (num(7, 0) as usize, (num(8, u64::MAX) as usize).min(t.len()));
            let start = a.get(9).map(|f| sim2::print::Print::parse(&std::fs::read_to_string(f).unwrap()).unwrap());
            let seed = std::env::var("SEED").map_or(1, |s| s.parse().unwrap());
            let runs = std::env::var("RUNS").map_or(1, |s| s.parse().unwrap());
            let next = Mutex::new(0);
            std::thread::scope(|sc| for _ in 0..num(5, 4) { sc.spawn(|| loop {
                let j = { let mut n = next.lock().unwrap(); *n += 1; *n - 1 };
                if j >= (to - from) * runs { break; }
                let i = from + j % (to - from);
                let g = Geo::new(w, h, &t[i]);
                let mut c = climb::Climb::new(&g, rate(k) as f64 / 1000.0, seed * 1000003 + j as u64);
                let (r, p) = c.run(num(4, 10) as f64, start.as_ref());
                if let Ok(d) = std::env::var("SAVE") { if r > std::env::var("ABOVE").map_or(0.9, |s| s.parse().unwrap()) { std::fs::write(format!("{d}/climb-k{k}-{w}x{h}-{i}-{j}.json"), p.json()).unwrap(); } }
                println!("{i} {r:.4} ({} tried)", c.tried);
            }); });
        }
        // lim10 static W H < list: the prints that explore/sat/small lists with LIST=1 (reachability alone, a program of
        // another author). Prints those that the rows here refuse.
        Some("static") => {
            let (w, h) = (num(1, 0) as i32, num(2, 0) as i32);
            let (mut n, mut bad, mut by_cut) = (0, 0, 0);
            let mut last: Option<(Vec<(i32, i32)>, Geo, Model, lp::Solver)> = None;
            for line in std::io::stdin().lines().map(|l| l.unwrap()).filter(|l| l.starts_with("STATIC ports")) {
                let ints = |a: &str, b: &str| -> Vec<(i32, i32)> {
                    let t = line.split(a).nth(1).unwrap().split(b).next().unwrap();
                    let v: Vec<i32> = t.split(|c: char| !c.is_ascii_digit()).filter_map(|x| x.parse().ok()).collect();
                    v.chunks(2).map(|c| (c[0], c[1])).collect()
                };
                let (ports, smelters, movers) = (ints("ports [", "]"), ints("smelters [", "]"), ints("movers [", "]"));
                if last.as_ref().is_none_or(|l| l.0 != smelters) {
                    let g = Geo::new(w, h, &smelters);
                    let m = build(&g, smelters.len(), rate(smelters.len()), pure());
                    let s = lp::Solver::new(&m.lp);
                    last = Some((smelters.clone(), g, m, s));
                }
                let (_, g, m, s) = last.as_mut().unwrap();
                let words: Vec<&str> = line.rsplit("]: ").next().unwrap().split_whitespace().take(movers.len()).collect();
                let at = |j: usize| g.free.iter().position(|&f| f == movers[j]).unwrap();
                let args = |s: &str| -> Vec<i32> { s.split(|c: char| !c.is_ascii_digit()).filter_map(|x| x.parse().ok()).collect() };
                let plast = |s: &str| s.starts_with("Belt(3");
                let mut ub = m.lp.ub.clone();
                for c in 0..g.free.len() {
                    let mut ok: Vec<Ty> = match movers.iter().position(|&p| p == g.free[c]) {
                        None => vec![Ty::Node, Ty::Gate],
                        Some(j) => {
                            let v = args(words[j]);
                            vec![match words[j] {
                                x if plast(x) => {
                                    let led = (0..movers.len()).any(|i| plast(words[i]) && { let d = D4[args(words[i])[1] as usize]; (movers[i].0 + d.0, movers[i].1 + d.1) == movers[j] });
                                    if led { Ty::Stack(v[1] as u8) } else { Ty::Load(v[1] as u8) }
                                }
                                x if x.starts_with("Belt") => Ty::Belt(v[1] as u8),
                                x if x.starts_with("Span") => match (v[0], v[1]) { (0, 99) => Ty::BridgeEnd, (1, 99) => Ty::PhaseEnd, (0, t) => Ty::Bridge(at(t as usize)), (_, t) => Ty::Phase(at(t as usize)) },
                                "Junction" => Ty::Junction,
                                "Router" => Ty::Router,
                                x if x.starts_with("Unloader") => Ty::Unloader,
                                x if x.starts_with("Sorter") || x.starts_with("Gate") => Ty::Gate,
                                "Dist" => m.ty[c].iter().map(|t| t.0).find(|t| matches!(t, Ty::Dist(q) if g.squares[*q].iter().all(|&a| movers.iter().position(|&p| p == g.free[a]).is_some_and(|j| words[j] == "Dist")))).unwrap(),
                                x => panic!("{x}"),
                            }]
                        }
                    };
                    // a plastanium tile that can't hand on to another one fills up and then does nothing
                    if !m.ty[c].iter().any(|t| ok.contains(&t.0)) { ok = vec![Ty::Gate]; }
                    for &(t, z) in &m.ty[c] { if !ok.contains(&t) { ub[z] = 0; } }
                }
                for i in 0..2 { for (c, p) in m.port[i].iter().enumerate() { if let Some(p) = p { if c != at(ports[i].0 as usize) { ub[*p] = 0; } } } }
                s.set(&(0..ub.len()).collect::<Vec<_>>(), &ub);
                s.solve();
                n += 1;
                // The assumption's own choices are still open in this solution, so a broken cut doesn't settle it: search.
                if s.x[0] > 1.0 - 1e-7 && (!m.extra.is_empty() || !cuts::Graph::new(g, m).find(&s.x, 0.001).is_empty()) {
                    let mut t = tree::Search::new(m, 2000).with_cuts(g);
                    t.enter(vec![(0..ub.len()).filter(|&c| ub[c] == 0).collect()]);
                    match t.run() {
                        tree::End::Refuted(_) if t.open.is_empty() => { s.x[0] = 0.0; by_cut += 1; }
                        tree::End::Found(_) => {}
                        _ => println!("undecided {line}"),
                    }
                }
                if s.x[0] < 1.0 - 1e-7 {
                    bad += 1;
                    let exits: Vec<(usize, usize)> = ints("exits [", "]").iter().map(|e| (e.0 as usize, e.1 as usize)).collect();
                    let runs = std::env::var("SIM").is_ok().then(|| {
                        let mut p = simulated(&smelters, &movers, &words, &ports, &exits, &g.free);
                        p.want = rate(smelters.len()) as f64 / 1000.0;
                        for (i, l) in p.inlets.iter_mut().enumerate() { l.rate = [1.0, 2.0][i] * p.want; }
                        // exact supply, then more of both or of one item
                        let mut last = String::new();
                        for (a, extra) in [(1.0, [1.0, 1.0]), (1.02, [1.0, 1.0]), (1.05, [1.0, 1.0]), (1.2, [1.0, 1.0]), (1.0, [1.1, 1.0]), (1.0, [1.0, 1.1]), (10.0, [1.0, 1.0])] {
                            for seed in 0..4 {
                                let neighbors = if seed == 0 { sim2::Neighbors::Placed } else { sim2::Neighbors::Shuffled(seed) };
                                last = p.measure(&sim2::Options { supply: a, extra, neighbors, ..Default::default() }, 600).map_or("?".to_string(), |r| r.status.to_string());
                                if last != "ok" { return format!("{last} at {a} {extra:?} order {seed}"); }
                            }
                        }
                        last
                    });
                    println!("theta {:.4} {} {line}", s.x[0], runs.unwrap_or_default());
                }
            }
            println!("{n} prints, {bad} refused, {by_cut} of them by a cut");
        }
        // lim10 look K W H TILING: the first relaxed solution
        Some("look") => {
            let (k, w, h, i) = (num(1, 0) as usize, num(2, 0) as i32, num(3, 0) as i32, num(4, 0) as usize);
            let g = Geo::new(w, h, &tilings(w, h, k)[i]);
            println!("{}", g.draw().join("\n"));
            let m = build(&g, k, rate(k), pure());
            let mut s = lp::Solver::new(&m.lp);
            s.solve();
            println!("theta {}", s.x[0]);
            for c in 0..g.free.len() {
                let mut v: Vec<_> = m.ty[c].iter().filter(|t| s.x[t.1] > 0.005).map(|t| format!("{:?} {:.2}", t.0, s.x[t.1])).collect();
                for i in 0..2 { if let Some(p) = m.port[i][c] { if s.x[p] > 0.005 { v.push(format!("{} {:.2}", ["coal", "sand"][i], s.x[p])); } } }
                println!("{c} {:?} {}", g.free[c], v.join(", "));
            }
        }
        _ => eprintln!("see README.md"),
    }
}
