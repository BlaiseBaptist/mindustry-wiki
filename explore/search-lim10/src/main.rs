//! lim10: which boxes can hold a print for k smelters? README.md explains.
mod geo;
mod lp;
mod model;
mod tree;
use geo::*;
use model::*;
use std::io::Write;
use std::sync::{atomic::*, Mutex};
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

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let num = |i: usize, d: u64| a.get(i).and_then(|s| s.parse().ok()).unwrap_or(d);
    match a.first().map(|s| s.as_str()) {
        // lim10 fits print.json...: does the print satisfy every row?
        Some("fits") => for f in &a[1..] {
            let (g, ty, port) = fix(&std::fs::read_to_string(f).unwrap());
            let m = build(&g, g.smelters.len());
            let mut ub = m.lp.ub.clone();
            for (c, v) in m.ty.iter().enumerate() {
                assert!(v.iter().any(|x| x.0 == ty[c]), "{f}: {:?} {:?}", g.free[c], ty[c]);
                for &(t, z) in v { if t != ty[c] { ub[z] = 0; } }
            }
            for i in 0..2 { if port[i] != usize::MAX { for (c, p) in m.port[i].iter().enumerate() { if let Some(p) = p { if c != port[i] { ub[*p] = 0; } } } } }
            let mut s = lp::Solver::new(&m.lp);
            s.set(&(0..ub.len()).collect::<Vec<_>>(), &ub);
            let y = s.solve();
            println!("{f}: theta {:.4}, at most {:.4}, ports {port:?} ({} columns, {} rows)", s.x[0], y.map_or(9.0, |y| lp::bound(&m.lp, &ub, &y) as f64 / lp::ONE as f64), ub.len(), m.lp.rows.len());
        },
        // lim10 box K W H [threads] [nodes per tiling] [from] [to] [smelters in all]
        Some("box") => {
            let (k, w, h) = (num(1, 0) as usize, num(2, 0) as i32, num(3, 0) as i32);
            let all = num(8, k as u64) as usize;
            let t = tilings(w, h, all);
            let (from, to) = (num(6, 0) as usize, (num(7, u64::MAX) as usize).min(t.len()));
            let limit = num(5, u64::MAX);
            eprintln!("k={k} of {all}, {w}x{h}: {} tilings", t.len());
            let next = AtomicUsize::new(from);
            let sum = Mutex::new([0usize; 3]);
            let start = Instant::now();
            std::thread::scope(|sc| for _ in 0..num(4, 4) { sc.spawn(|| loop {
                let i = next.fetch_add(1, Ordering::SeqCst);
                if i >= to { break; }
                let g = Geo::new(w, h, &t[i]);
                let m = build(&g, k);
                let mut s = tree::Search::new(&m, limit);
                let t0 = Instant::now();
                let r = s.run();
                let (n, l) = match &r { tree::End::Refuted(_) => (0, "refuted"), tree::End::Found(_) => (1, "found"), tree::End::GaveUp => (2, "gave up") };
                let mut sum = sum.lock().unwrap();
                sum[n] += 1;
                let mut line = format!("{i} {l} {} nodes {:.1} s", s.nodes, t0.elapsed().as_secs_f64());
                if let tree::End::Found(x) = &r { line += &format!("\n{}", show(&g, &m, x)); }
                println!("{line}");
                std::io::stdout().flush().unwrap();
            }); });
            let s = sum.into_inner().unwrap();
            println!("k={k} of {all}, {w}x{h}: refuted {}, found {}, gave up {}, {:.0} s", s[0], s[1], s[2], start.elapsed().as_secs_f64());
        }
        // lim10 look K W H TILING: the first relaxed solution
        Some("look") => {
            let (k, w, h, i) = (num(1, 0) as usize, num(2, 0) as i32, num(3, 0) as i32, num(4, 0) as usize);
            let g = Geo::new(w, h, &tilings(w, h, k)[i]);
            println!("{}", g.draw().join("\n"));
            let m = build(&g, k);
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
