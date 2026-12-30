mod sim;
use sim::*;
use sim::B::*;
use std::collections::HashMap;
use std::sync::Mutex;

#[derive(Clone, Debug)]
pub struct Design { tiles: Vec<Tile>, ins: [In; 2], outs: Vec<Out> }
fn cost_of(d: &Design) -> u32 { d.tiles.iter().map(|t| cost(t.b)).sum() }

/// Every filling of a w by h box with k smelters, one node and other blocks of at most `rest`.
fn fills(w: i32, h: i32, k: usize, rest: u32) -> Vec<Vec<Tile>> {
    let mut sm: Vec<Vec<Tile>> = vec![vec![]];
    for _ in 0..k { let mut nx = vec![];
        for s in &sm { for x in 0..w - 1 { for y in 0..h - 1 { let t = Tile { b: Smelter, x, y, rot: 0, set: 3 };
            if s.iter().all(|q| !overlap(&t, q) && (q.x, q.y) < (x, y)) { let mut v = s.clone(); v.push(t); nx.push(v); } } } }
        sm = nx; }
    let mut out = vec![];
    for s in sm {
        let free: Vec<(i32, i32)> = (0..w * h).map(|i| (i % w, i / w)).filter(|&(x, y)| !s.iter().any(|q| overlap(&Tile { b: Node, x, y, rot: 0, set: 3 }, q))).collect();
        for n in 0..free.len() {
            let cells: Vec<_> = (0..free.len()).filter(|&i| i != n).map(|i| free[i]).collect();
            let mut v = s.clone(); v.push(Tile { b: Node, x: free[n].0, y: free[n].1, rot: 0, set: 3 });
            fill(&cells, &mut v, rest, &mut out);
        }
    }
    out
}
fn fill(cells: &[(i32, i32)], v: &mut Vec<Tile>, rest: u32, out: &mut Vec<Vec<Tile>>) {
    let Some(&(x, y)) = cells.first() else { out.push(v.clone()); return };
    fill(&cells[1..], v, rest, out);
    for b in [Conveyor, Titanium, Armored, Plastanium, Junction, Router, Sorter, Inverted, Overflow, Underflow] {
        if cost(b) > rest { continue; }
        let rots = if matches!(b, Junction | Router) { 1 } else { 4 };
        let sets: &[u8] = if matches!(b, Sorter | Inverted) { &[0, 1, 2, 3] } else { &[3] };
        for rot in 0..rots { for &set in sets {
            v.push(Tile { b, x, y, rot, set }); fill(&cells[1..], v, rest - cost(b), out); v.pop();
        } }
    }
}
/// Each smelter touches a block that could hand to it and another way out for its silicon.
fn could(t: &[Tile]) -> bool {
    t.iter().filter(|s| s.b == Smelter).all(|s| {
        let (mut give, mut take, mut both) = (0, 0, 0);
        for q in t { if matches!(q.b, Smelter | Node) { continue; }
            for d in 0..4usize { let (x, y) = (q.x + DX[d], q.y + DY[d]);
                if x >= s.x && x < s.x + 2 && y >= s.y && y < s.y + 2 { if is_belt(q.b) { if q.rot as usize == d { give += 1 } else { take += 1 } } else { both += 1 } } } }
        (give > 0 || both > 0) && (take > 0 || both > 0)
    })
}
/// The edges a port may take: block, place, side.
fn edges(t: &[Tile], w: i32, h: i32) -> Vec<(usize, i32, i32, u8)> {
    let mut e = vec![];
    for (k, q) in t.iter().enumerate() { if matches!(q.b, Smelter | Node) { continue; }
        for d in 0..4u8 { let (x, y) = (q.x + DX[d as usize], q.y + DY[d as usize]); if x < 0 || y < 0 || x >= w || y >= h { e.push((k, q.x, q.y, d)); } } }
    e
}
/// How the outside may bring items: the guarantee is `coal` and `sand` per 1200 ticks at the least.
#[derive(Clone, Copy, Debug)]
pub enum How { Flood, Late(usize, u32), Lazy, LazyThen(u32), One(usize), OneThen(usize, u32), Gaps(u64, u32), Drift(u64, u32) }
/// The crafts of each smelter in the second half of the run, and whether it faulted.
fn play(d: &Design, how: How, coal: u32, sand: u32, ticks: u32, float: bool) -> Option<(Vec<u32>, bool)> {
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, float)?;
    let mut debt = [0u8; 2].map(|_| Debt { num: coal, den: 1200, owed: 0 });
    for f in 0..2 { if w.feeds[f].item == SAND { debt[f].num = sand; } }
    let mut half = vec![0; w.crafts.len()];
    let mut r = 1u64; let mut wait = 0u64;
    for t in 0..ticks {
        if t == ticks / 2 { half = w.crafts.clone(); }
        let mut b = [false; 2];
        for f in 0..2 { let it = w.feeds[f].item as usize; let must = debt[f].must();
            b[f] = must || match how { How::Flood => true, How::Late(i, n) => it != i || t >= n, How::Lazy => false, How::LazyThen(n) => t >= n,
                How::One(i) => it == i, How::OneThen(i, n) => it == i || t >= n,
                How::Gaps(s, n) => { if t == 0 { r = s; } r ^= r << 13; r ^= r >> 7; r ^= r << 17; (r >> 20) % (n as u64) == 0 }
                // Coal every 17 to 20 ticks, sand every ten, and both without end from tick n.
                How::Drift(s, n) => if t >= n { true } else if it == SAND as usize { t % 10 == 0 } else { if t == 0 { r = s; wait = 0; }
                    if wait == 0 { r ^= r << 13; r ^= r >> 7; r ^= r << 17; wait = 16 + (r >> 20) % 4; true } else { wait -= 1; false } } } }
        w.tick(&b);
        for f in 0..2 { assert!(debt[f].after(b[f], w.levels[f] == 5)); }
        if w.fault { return Some((vec![0; w.crafts.len()], true)); }
    }
    Some((w.crafts.iter().zip(&half).map(|(a, b)| a - b).collect(), false))
}
fn hows() -> Vec<How> {
    let mut v = vec![How::Flood, How::Lazy, How::One(0), How::One(1)];
    for n in [1, 2, 10, 19] { v.push(How::Late(0, n)); v.push(How::Late(1, n)); }
    for n in [100, 400, 800, 845, 1600, 3000] { v.push(How::LazyThen(n)); v.push(How::OneThen(0, n)); v.push(How::OneThen(1, n)); }
    for s in 1..400u64 { v.push(How::Drift(s * 7919, 300 + (s as u32 * 97) % 1500)); }
    for s in 1..13u64 { v.push(How::Gaps(s * 7919, [3, 5, 8, 12][s as usize % 4])); }
    v
}
/// None: every way of bringing was served. The rates are items per 1200 ticks.
fn broken(d: &Design, coal: u32, sand: u32, ticks: u32) -> Option<How> {
    for h in hows() {
        let Some((c, fault)) = play(d, h, coal, sand, ticks, false) else { return Some(h) };
        // The work asked for, less five crafts of slack.
        if fault || c.iter().sum::<u32>() + 5 < coal * (ticks / 2) / 1200 { return Some(h); }
    }
    None
}
fn show(d: &Design) -> String {
    let r = ["E", "N", "W", "S"]; let it = ["sand", "coal", "silicon", "-"];
    let mut s = format!("cost {} ", cost_of(d));
    for t in &d.tiles { s += &format!("{:?}@{},{}{}{} ", t.b, t.x, t.y, r[t.rot as usize], if t.set < 3 { format!(":{}", it[t.set as usize]) } else { String::new() }); }
    for i in &d.ins { s += &format!("in {} {},{}{} ", it[i.item as usize], i.x, i.y, r[i.from as usize]); }
    for o in &d.outs { s += &format!("out {},{}{} ", o.x, o.y, r[o.dir as usize]); }
    s
}
mod edge;
fn main() {
    let a: Vec<String> = std::env::args().collect();
    if a[1] == "edge" { edge::main(&a[2..]); return; }
    if a[1] == "probe" { for g in [Overflow, Underflow] { for float in [false, true] { probe(g, true, float); } } return; }
    let k: usize = a[1].parse().unwrap();
    let rest: u32 = a[2].parse().unwrap();
    let lo: u32 = a[3].parse().unwrap(); // coal per 1200 ticks: 60 is 3 a second
    let boxes: Vec<(i32, i32)> = if k == 1 { vec![(4, 2), (2, 4)] } else { if a.iter().any(|x| x == "turned") { vec![(3, 4), (2, 6)] } else { vec![(6, 2), (4, 3)] } };
    let mut all = vec![];
    for (w, h) in boxes { for f in fills(w, h, k, rest) { if could(&f) { all.push((w, h, f)); } } }
    eprintln!("{} fills", all.len());
    let next = std::sync::atomic::AtomicUsize::new(0);
    let stats: Mutex<HashMap<&str, usize>> = Mutex::new(HashMap::new());
    let left: Mutex<Vec<Design>> = Mutex::new(vec![]);
    std::thread::scope(|s| { for _ in 0..4 { s.spawn(|| {
        let mut st: HashMap<&str, usize> = HashMap::new();
        loop { let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed); if i >= all.len() { break; } if i % 20000 == 0 { eprintln!("{i}"); }
            let (w, h, f) = &all[i];
            let e = edges(f, *w, *h);
            for c in 0..e.len() { for sa in 0..e.len() { if c == sa { continue; }
                let ins = [In { x: e[c].1, y: e[c].2, from: e[c].3, item: COAL }, In { x: e[sa].1, y: e[sa].2, from: e[sa].3, item: SAND }];
                let o: Vec<_> = (0..e.len()).filter(|&j| j != c && j != sa && (!is_belt(f[e[j].0].b) || f[e[j].0].rot == e[j].3)).collect();
                for m in 1u32..1 << o.len() {
                    let outs = (0..o.len()).filter(|&j| m >> j & 1 == 1).map(|j| Out { x: e[o[j]].1, y: e[o[j]].2, dir: e[o[j]].3 }).collect();
                    let d = Design { tiles: f.clone(), ins, outs };
                    *st.entry("designs").or_default() += 1;
                    if !chained(&d) { *st.entry("no path").or_default() += 1; continue; }
                    // Every order of the tiles and of the inlets.
                    if a.iter().any(|x| x == "orders") {
                        for t in orders(&d.tiles) { for flip in [false, true] {
                            let e = Design { tiles: t.clone(), ins: if flip { [d.ins[1].clone(), d.ins[0].clone()] } else { d.ins.clone() }, outs: d.outs.clone() };
                            *st.entry("ordered").or_default() += 1;
                            let how = death(&e);
                            if !how.starts_with(&format!("{k} run")) { *st.entry(if how.starts_with("fault") { "flood: fault" } else { "flood: a smelter stands" }).or_default() += 1; continue; }
                            *st.entry("runs in the flood").or_default() += 1;
                            if broken(&e, lo, 2 * lo, 6000).is_some() { *st.entry("broken").or_default() += 1; } else { left.lock().unwrap().push(e); }
                        } }
                        continue;
                    }
                    if a.iter().any(|x| x == "signs") { if leaks_at_once(&d) { *st.entry("leaks at once").or_default() += 1; } else { println!("SIG {}", sig(&d)); } continue; }
                    let how = death(&d);
                    if !how.starts_with(&format!("{k} run")) { *st.entry(if how.starts_with("fault") { "flood: fault" } else { "flood: a smelter stands" }).or_default() += 1; continue; }
                    *st.entry("runs in the flood").or_default() += 1;
                    if let Some(h) = broken(&d, lo, 2 * lo, 6000) { *st.entry("broken").or_default() += 1; if a.iter().any(|x| x == "show") { println!("{h:?} {how} {}", show(&d)); } continue; }
                    left.lock().unwrap().push(d);
                }
            } }
        }
        let mut g = stats.lock().unwrap(); for (k, v) in st { *g.entry(k).or_default() += v; }
    }); } });
    println!("{:?}", stats.lock().unwrap());
    let l = left.lock().unwrap(); println!("{} left", l.len());
    for d in l.iter() { println!("LEFT {} {}", death(d), show(d)); }
}
/// Where an item can get to, by where blocks stand alone (the steps of model/Chain.bend, never fewer).
fn reach(w: &World, item: u8, from: Vec<(usize, u8, u8)>) -> Vec<usize> {
    let mut seen = from.clone(); let mut q = from;
    while let Some((k, dir, deep)) = q.pop() {
        let p = &w.parts[k];
        let mut push = |to: i8, d: u8, dp: u8, belt: bool| { if to < 0 { return; } let t = &w.parts[to as usize];
            let ok = match t.b { Conveyor | Titanium => (d + 2) % 4 != t.rot, Armored => d == t.rot || (belt && (d + 2) % 4 != t.rot),
                Smelter => item != SIL, Router | Void => true, Junction => t.four[d as usize] >= 0, Plastanium => t.dock == Dock::Loads,
                b if is_gate(b) => dp < 2, _ => false };
            let g = is_gate(t.b); let s = (to as usize, if g || t.b == Junction { d } else { 0 }, if g { dp + 1 } else { 0 });
            if ok && !seen.contains(&s) { seen.push(s); q.push(s); } };
        match p.b {
            Conveyor | Titanium | Armored => push(p.front, p.rot, 0, true),
            Router => for &(t, d) in &p.near { push(t as i8, d, 0, false) },
            Smelter => if item == SIL { for &(t, d) in &p.near { push(t as i8, d, 0, false) } },
            Plastanium => if p.dock == Dock::Loads { let f = p.front as usize; let s = (f, 0, 0); if !seen.contains(&s) { seen.push(s); q.push(s); } }
                else if p.dock == Dock::Unloads { for &(t, d) in &p.near { push(t as i8, d, 0, false) } },
            Junction => push(p.four[dir as usize], dir, 0, false),
            Sorter | Inverted => { let ahead = (p.set == item) == (p.b == Sorter);
                if ahead { push(p.four[dir as usize], dir, deep, false) } else { for d in [(dir + 1) % 4, (dir + 3) % 4] { push(p.four[d as usize], d, deep, false) } } },
            Overflow | Underflow => for d in [dir, (dir + 1) % 4, (dir + 3) % 4] { push(p.four[d as usize], d, deep, false) },
            _ => {}
        }
    }
    seen.iter().map(|s| s.0).collect()
}
fn chained(d: &Design) -> bool {
    let Some(w) = World::new(&d.tiles, &d.ins, &d.outs, false) else { return false };
    let sm: Vec<usize> = (0..d.tiles.len()).filter(|&i| d.tiles[i].b == Smelter).collect();
    for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b);
        let r = reach(&w, f.item, vec![(e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8)]);
        if !sm.iter().all(|s| r.contains(s)) { return false; } }
    sm.iter().all(|&s| reach(&w, SIL, vec![(s, 0, 0)]).iter().any(|&k| w.parts[k].b == Void))
}
/// How the flood kills a design: the tick of a fault, or the tick from which the state repeats and who still crafts.
fn death(d: &Design) -> String {
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap();
    let mut seen: HashMap<(Vec<Cell>, Vec<u8>, Vec<u8>, u8), (u32, Vec<u32>)> = HashMap::new();
    for t in 0..6000u32 {
        if let Some((t0, c)) = seen.get(&(w.cells.clone(), w.order.clone(), w.levels.clone(), w.clock)) {
            let n = w.crafts.iter().zip(c).filter(|(a, b)| a > b).count();
            return format!("{n} run, from {:4} period {}", t0 / 100 * 100, t - t0);
        }
        seen.insert((w.cells.clone(), w.order.clone(), w.levels.clone(), w.clock), (t, w.crafts.clone()));
        w.tick(&[true, true]);
        if w.fault { return format!("fault at {:4}", t / 50 * 50); }
    }
    "no loop".into()
}
fn orders(t: &[Tile]) -> Vec<Vec<Tile>> {
    if t.is_empty() { return vec![vec![]]; }
    let mut out = vec![];
    for i in 0..t.len() { let mut r = t.to_vec(); let x = r.remove(i); for mut o in orders(&r) { o.insert(0, x.clone()); out.push(o); } }
    out
}
/// The structure that kills: a router beside a belt that leads straight into a sink.
fn leaks_at_once(d: &Design) -> bool {
    let w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap();
    w.parts.iter().enumerate().any(|(k, p)| p.b == Router && p.near.iter().any(|&(t, dir)| { let q = &w.parts[t as usize];
        let _ = k; is_belt(q.b) && q.b != Armored && (dir + 2) % 4 != q.rot && q.front >= 0 && w.parts[q.front as usize].b == Void }))
}
fn sig(d: &Design) -> String {
    let w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap();
    let n = |k: i8| if k < 0 { "-".to_string() } else { let p = &w.parts[k as usize]; if p.b == Smelter { "S".into() } else if p.b == Void { "V".into() } else if p.b == Node { "-".into() } else { format!("{:?}{}", p.b, if k as usize >= d.tiles.len() { "'" } else { "" }) } };
    let mut v: Vec<String> = vec![];
    for (k, p) in w.parts.iter().enumerate() { if matches!(p.b, Smelter | Node | Void) || (k >= d.tiles.len() && w.feeds.iter().any(|f| f.back as usize == k)) { continue; }
        if is_belt(p.b) { let mut s = format!("{:?}>{}", p.b, n(p.front)); 
            for (i, f) in w.feeds.iter().enumerate() { if f.entry as usize == k { s += &format!(" {}", ["C", "S"][i]); } }
            if k < d.tiles.len() { let m = p.near.iter().filter(|&&(t, dir)| w.parts[t as usize].b == Smelter && t as i8 != p.front && dir != p.rot).count(); if m > 0 { s += &format!(" si{m}"); } } v.push(s); }
        else { let mut s = format!("{:?}{}[", p.b, if p.set < 3 { [":sa", ":co", ":si"][p.set as usize] } else { "" });
            let mut q: Vec<_> = (0..4).map(|e| n(p.four[e])).collect(); let r = (0..4).map(|i| { let mut z = q.clone(); z.rotate_left(i); z }).min().unwrap(); q = r; s += &q.join(","); s += "]"; v.push(s); } }
    v.sort(); v.join(" | ")
}
/// A strong adversary: stretches of random length, each inlet in each stretch flooded, idle, even or random.
/// Gives the fewest crafts seen in any `win` ticks in a row, and the seed's first tick of that window.
fn hard(d: &Design, seed: u64, coal: u32, sand: u32, per: u32, ticks: u32, win: usize, float: bool) -> (u32, u32, bool) {
    let mut r = seed.wrapping_mul(0x9E3779B97F4A7C15) | 1;
    let mut rnd = |n: u64| { r ^= r << 13; r ^= r >> 7; r ^= r << 17; (r >> 20) % n };
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, float).unwrap();
    if seed > 8 { w.shuffle(&mut rnd); }
    let mut debt = [0u8; 2].map(|_| Debt { num: coal, den: per, owed: 0 });
    for f in 0..2 { if w.feeds[f].item == SAND { debt[f].num = sand; } }
    let mut end = 0u32; let mut mode = [(0u64, 0u64, 0u64); 2]; let mut wait = [0u64; 2];
    let mut made = Vec::with_capacity(ticks as usize + 1); made.push(0u32);
    let long = [60, 200, 600, 2000][rnd(4) as usize];
    let mut worst = (u32::MAX, 0u32);
    for t in 0..ticks {
        if t == end { end = t + 1 + rnd(long) as u32; for f in 0..2 { mode[f] = (rnd(4), 5 + rnd(40), 1 + rnd(6)); } }
        let mut b = [false; 2];
        for f in 0..2 { let (m, g, j) = mode[f]; if wait[f] > 0 { wait[f] -= 1; }
            let want = match m { 0 => true, 1 => false, 2 => wait[f] == 0, _ => wait[f] == 0 };
            b[f] = debt[f].must() || want;
            if b[f] { wait[f] = if m == 2 { g } else if m == 3 { g + rnd(j) } else { 0 }; } }
        w.tick(&b);
        for f in 0..2 { assert!(debt[f].after(b[f], w.levels[f] == 5)); }
        if w.fault { return (0, t, true); }
        made.push(w.crafts.iter().sum());
        if made.len() > win { let c = made[made.len() - 1] - made[made.len() - 1 - win]; if c < worst.0 { worst = (c, t + 1 - win as u32); } }
    }
    (worst.0, worst.1, false)
}
/// The four turns of the cost-126 print with a gate, and its edges in exact fractions: silicon a second = a / b.
fn probe(gate: B, coal_at_gate: bool, float: bool) {
    let t = |b, x, y, rot| Tile { b, x, y, rot, set: 3 };
    let tiles = vec![t(Smelter, 0, 0, 0), t(Smelter, 2, 1, 0), t(Node, 3, 0, 0), t(Conveyor, 2, 0, 3), t(Conveyor, 0, 2, 0), t(gate, 1, 2, 0)];
    let (a, b) = (In { x: 1, y: 2, from: 1, item: if coal_at_gate { COAL } else { SAND } }, In { x: 0, y: 2, from: 2, item: if coal_at_gate { SAND } else { COAL } });
    let ins = if coal_at_gate { [a, b] } else { [b, a] };
    let d = Design { tiles, ins, outs: vec![Out { x: 2, y: 0, dir: 3 }] };
    println!("{gate:?} coal at gate {coal_at_gate} float {float}: {}; {}", death(&d), show(&d));
    for (a, b) in [(301u32, 200u32), (31, 20), (157, 100), (30, 19), (8, 5), (9, 5), (2, 1)] {
        // a / b a second is a coal and 2 a sand in 60 b ticks. Windows of 6000 ticks: 100 a / b crafts asked.
        let worst = std::sync::Mutex::new((u32::MAX, 0u64, 0u32)); let bad = std::sync::atomic::AtomicUsize::new(0);
        std::thread::scope(|s| { for k in 0..4u64 { let (d, worst, bad) = (&d, &worst, &bad); s.spawn(move || for i in 0..60u64 { let sd = i * 4 + k + 1;
            let (c, at, _) = hard(d, sd, a, 2 * a, 60 * b, 30000, 6000, float); if (c + 15) * b < 100 * a { bad.fetch_add(1, std::sync::atomic::Ordering::Relaxed); }
            let mut w = worst.lock().unwrap(); if c < w.0 { *w = (c, sd, at); } }); } });
        let w = worst.lock().unwrap();
        println!("  {a}/{b} = {:.4}/s: fewest crafts in 6000 ticks {} of {:.1} (seed {}, tick {}), {} of 240 seeds short", a as f64 / b as f64, w.0, 100.0 * a as f64 / b as f64, w.1, w.2, bad.load(std::sync::atomic::Ordering::Relaxed));
    }
}
