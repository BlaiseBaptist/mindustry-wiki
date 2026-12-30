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
fn show(d: &Design) -> String {
    let r = ["E", "N", "W", "S"]; let it = ["sand", "coal", "silicon", "-"];
    let mut s = format!("cost {} ", cost_of(d));
    for t in &d.tiles { s += &format!("{:?}@{},{}{}{} ", t.b, t.x, t.y, r[t.rot as usize], if t.set < 3 { format!(":{}", it[t.set as usize]) } else { String::new() }); }
    for i in &d.ins { s += &format!("in {} {},{}{} ", it[i.item as usize], i.x, i.y, r[i.from as usize]); }
    for o in &d.outs { s += &format!("out {},{}{} ", o.x, o.y, r[o.dir as usize]); }
    s
}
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

/// The flood until the state repeats: how it ends, when the smelter that stands last got something, and what each got.
fn death(d: &Design, seed: u64) -> (String, u32) {
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap();
    if seed > 0 { let mut r = seed.wrapping_mul(0x9E3779B97F4A7C15) | 1; w.shuffle(&mut |n| { r ^= r << 13; r ^= r >> 7; r ^= r << 17; (r >> 20) % n }); }
    let mut seen: HashMap<(Vec<Cell>, Vec<u8>, Vec<u8>, u8), (u32, Vec<u32>)> = HashMap::new();
    let mut last = 0; let mut old = w.got.clone();
    for t in 0..8000u32 {
        let key = (w.cells.clone(), w.order.clone(), w.levels.clone(), w.clock);
        if let Some((_, c)) = seen.get(&key) {
            let sm: Vec<usize> = (0..d.tiles.len()).filter(|&i| d.tiles[i].b == Smelter).collect();
            let mut v: Vec<String> = sm.iter().map(|&i| if w.crafts[i] > c[i] { "runs".into() } else { let g = w.got[i];
                if g[0] <= 1 && g[1] == 0 { "nothing".to_string() } else if g[0] <= 1 { "no sand".to_string() } else if g[1] == 0 { "no coal".to_string() } else { format!("stops") } }).collect();
            v.sort(); return (v.join(", "), last);
        }
        seen.insert(key, (t, w.crafts.clone()));
        w.tick(&[true, true]);
        if w.got != old { last = t; old = w.got.clone(); }
        if w.fault { return ("fault".into(), t); }
    }
    ("no loop".into(), 8000)
}
fn main() {
    let a: Vec<String> = std::env::args().collect();
    let rest: u32 = a[1].parse().unwrap();
    let fast = a.iter().any(|x| x == "fast"); // sand above 4 a second
    let boxes: Vec<(i32, i32)> = if a.iter().any(|x| x == "turned") { vec![(3, 4), (2, 6)] } else { vec![(6, 2), (4, 3)] };
    let mut all = vec![];
    for (w, h) in boxes { for f in fills(w, h, 2, rest) { if could(&f) { all.push((w, h, f)); } } }
    let a2 = &a; let next = std::sync::atomic::AtomicUsize::new(0);
    let res: Mutex<HashMap<String, (usize, u32, String)>> = Mutex::new(HashMap::new());
    std::thread::scope(|s| { for _ in 0..4 { s.spawn(|| { let mut mine: Vec<(String, u32, String)> = vec![];
        loop { let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed); if i >= all.len() { break; }
            let (w, h, f) = &all[i]; let e = edges(f, *w, *h);
            // Quick: with every outlet, does each item have a path at all?
            for c in 0..e.len() { for sa in 0..e.len() { if c == sa { continue; }
                if fast && f[e[sa].0].b == Conveyor { continue; }
                let ins = [In { x: e[c].1, y: e[c].2, from: e[c].3, item: COAL }, In { x: e[sa].1, y: e[sa].2, from: e[sa].3, item: SAND }];
                let o: Vec<_> = (0..e.len()).filter(|&j| j != c && j != sa && (!is_belt(f[e[j].0].b) || f[e[j].0].rot == e[j].3)).collect();
                for m in 1u32..1 << o.len() {
                    let outs = (0..o.len()).filter(|&j| m >> j & 1 == 1).map(|j| Out { x: e[o[j]].1, y: e[o[j]].2, dir: e[o[j]].3 }).collect();
                    let d = Design { tiles: f.clone(), ins, outs };
                    if !chained(&d) { continue; }
                    let (mut how, mut t) = death(&d, 0);
                    if a2.iter().any(|x| x == "luck") { for sd in 1..60 { if how == "fault" { break; } let r = death(&d, sd); if r.0 == "fault" || (how.contains("runs") && !r.0.contains("runs")) { how = r.0; t = r.1; } } }
                    mine.push((format!("{how} | {}", kinds(&d)), t, show(&d)));
                } } } }
        let mut g = res.lock().unwrap(); for (k, t, x) in mine { let e = g.entry(k).or_insert((0, 0, x)); e.0 += 1; e.1 = e.1.max(t); }
    }); } });
    let g = res.lock().unwrap(); let mut v: Vec<_> = g.iter().collect(); v.sort();
    println!("{} designs, {} classes", v.iter().map(|x| x.1.0).sum::<usize>(), v.len());
    for (k, (n, t, x)) in v { if a.iter().any(|x| x == "nofault") && k.starts_with("fault") { continue; } println!("{n:5} last {t:4} {k}   || {x}"); }
}
fn kinds(d: &Design) -> String { let mut v: Vec<String> = d.tiles.iter().filter(|t| !matches!(t.b, Smelter | Node)).map(|t| format!("{:?}", t.b)).collect(); v.sort(); v.join(" ") }
