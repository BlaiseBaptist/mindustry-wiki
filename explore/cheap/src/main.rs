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
    while let Some(a) = q.pop() { for s in steps(w, item, a) { if !seen.contains(&s) { seen.push(s); q.push(s); } } }
    seen.iter().map(|s| s.0).collect()
}
/// Where an item at block k can go next. dir: the way it moves in a gate or junction; deep: gates passed in a row.
fn steps(w: &World, item: u8, (k, dir, deep): (usize, u8, u8)) -> Vec<(usize, u8, u8)> {
    let mut seen = vec![]; let p = &w.parts[k];
        let mut push = |to: i8, d: u8, dp: u8, belt: bool| { if to < 0 { return; } let t = &w.parts[to as usize];
            let ok = match t.b { Conveyor | Titanium => (d + 2) % 4 != t.rot, Armored => d == t.rot || (belt && (d + 2) % 4 != t.rot),
                Smelter => item != SIL, Router | Void => true, Junction => t.four[d as usize] >= 0, Plastanium => t.dock == Dock::Loads,
                b if is_gate(b) => dp < 2, _ => false };
            let g = is_gate(t.b); let s = (to as usize, if g || t.b == Junction { d } else { 0 }, if g { dp + 1 } else { 0 });
            if ok { seen.push(s); } };
        match p.b {
            Conveyor | Titanium | Armored => push(p.front, p.rot, 0, true),
            Router => for &(t, d) in &p.near { push(t as i8, d, 0, false) },
            Smelter => if item == SIL { for &(t, d) in &p.near { push(t as i8, d, 0, false) } },
            Plastanium => if p.dock == Dock::Loads { let f = p.front as usize; let s = (f, 0, 0); seen.push(s); }
                else if p.dock == Dock::Unloads { for &(t, d) in &p.near { push(t as i8, d, 0, false) } },
            Junction => push(p.four[dir as usize], dir, 0, false),
            Sorter | Inverted => { let ahead = (p.set == item) == (p.b == Sorter);
                if ahead { push(p.four[dir as usize], dir, deep, false) } else { for d in [(dir + 1) % 4, (dir + 3) % 4] { push(p.four[d as usize], d, deep, false) } } },
            Overflow | Underflow => for d in [dir, (dir + 1) % 4, (dir + 3) % 4] { push(p.four[d as usize], d, deep, false) },
            _ => {}
        }
    seen
}
fn chained(d: &Design) -> bool {
    let Some(w) = World::new(&d.tiles, &d.ins, &d.outs, false) else { return false };
    let sm: Vec<usize> = (0..d.tiles.len()).filter(|&i| d.tiles[i].b == Smelter).collect();
    for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b);
        let r = reach(&w, f.item, vec![(e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8)]);
        if !sm.iter().all(|s| r.contains(s)) { return false; } }
    sm.iter().all(|&s| reach(&w, SIL, vec![(s, 0, 0)]).iter().any(|&k| w.parts[k].b == Void))
}
/// Which of coal and sand has a path to the outside: "tight" if neither.
fn leaks(d: &Design) -> String {
    let w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap(); let mut s = String::new();
    for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b);
        let r = reach(&w, f.item, vec![(e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8)]);
        if r.iter().any(|&k| w.parts[k].b == Void) { s += ["sand ", "coal "][f.item as usize]; } }
    if s.is_empty() { "tight".into() } else { s }
}
/// What has to pass one router, in items for each 2 silicon of the print (raw 6, silicon 2), for the busiest router.
fn load(d: &Design) -> String {
    let w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap(); let mut best = 0;
    let sm: Vec<usize> = (0..d.tiles.len()).filter(|&i| d.tiles[i].b == Smelter).collect();
    for k in 0..d.tiles.len() { if w.parts[k].b != Router { continue; } let mut n = 0;
        let go = |item: u8, s: (usize, u8, u8)| { let mut seen = vec![s]; let mut q = vec![s]; while let Some(a) = q.pop() { if a.0 == k { continue; } for b in steps(&w, item, a) { if !seen.contains(&b) { seen.push(b); q.push(b); } } } seen.iter().filter(|s| s.0 != k).map(|s| s.0).collect::<Vec<_>>() };
        for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b);
            let r = go(f.item, (e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8));
            for s in &sm { if !r.contains(s) { n += if f.item == SAND { 2 } else { 1 }; } } }
        for &s in &sm { if !go(SIL, (s, 0, 0)).iter().any(|&x| w.parts[x].b == Void) { n += 1; } }
        best = best.max(n); }
    format!("load {best}")
}
/// The kinds of blocks on a shortest path out for a raw item, the inlet first.
fn trail(d: &Design) -> String {
    let w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap(); let mut best: Option<Vec<usize>> = None;
    for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b);
        let full: Vec<usize> = path(&w, f.item, (e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8));
        if !full.is_empty() && best.as_ref().map_or(true, |b| full.len() < b.len()) { best = Some(full); } }
    best.map_or("none".into(), |b| b.iter().map(|&k| format!("{:?}{}", w.parts[k].b, if k >= d.tiles.len() && w.parts[k].b != Void { "'" } else { "" })).collect::<Vec<_>>().join(">"))
}
/// Is there a trail as LastSplit.rushed asks for (which neighbor comes first is free)? "yes", "late" (after tick 39), or what stands in its way.
fn rushed(d: &Design) -> String {
    let w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap();
    let belt = |k: usize| matches!(w.parts[k].b, Conveyor | Titanium | Armored);
    // best time over all simple paths. ban: no set sorters.
    fn go(w: &World, item: u8, at: (usize, u8, u8), t: u32, ban: bool, used: &mut Vec<usize>, best: &mut u32) {
        let b = w.parts[at.0].b; if b == Void { *best = (*best).min(t); return; }
        if used.contains(&at.0) || matches!(b, Junction | Plastanium | Smelter) { return; }
        if ban && matches!(b, Sorter | Inverted) && w.parts[at.0].set < 3 { return; }
        used.push(at.0);
        for n in steps(w, item, at) { let nb = w.parts[n.0].b;
            // An overflow gate and an unset inverted sorter send straight on.
            let out = nb == Void && matches!(b, Conveyor | Titanium | Armored);
            let c = if out { 0 } else { match b { Conveyor => 30, Titanium | Armored => 13, Router => if nb == Router || is_gate(nb) { 8 } else { 1 }, _ => 0 } };
            go(w, item, n, t + c, ban, used, best); }
        used.pop();
    }
    let mut r = [9999u32; 2];
    for (i, ban) in [(0, true), (1, false)] { for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b);
        let due = if d.ins.iter().any(|_| belt(e) && w.parts[e].b == Conveyor) { 15 } else { 6 };
        go(&w, f.item, (e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8), due, ban, &mut vec![], &mut r[i]); } }
    if r[0] <= 39 { "yes".into() } else if r[0] < 9999 { format!("late {}", r[0]) } else if r[1] <= 39 { "set sorter".into() } else if r[1] < 9999 { format!("set sorter, late {}", r[1]) } else { "other".into() }
}
fn path(w: &World, item: u8, s: (usize, u8, u8)) -> Vec<usize> {
    // Grow the reach by one block at a time: a block is one step on if it is reached from the last one alone.
    let mut from: Vec<((usize, u8, u8), usize)> = vec![(s, 99)]; let mut i = 0;
    while i < from.len() { let a = from[i].0;
        if w.parts[a.0].b == Void { let mut v = vec![]; let mut j = i; loop { v.push(from[j].0 .0); if from[j].1 == 99 { break; } j = from[j].1; } v.reverse(); return v; }
        for b in steps(w, item, a) { if !from.iter().any(|q| q.0 == b) { from.push((b, i)); } } i += 1; }
    vec![]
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

/// Coal at full supply and sand as late as allowed (how 1), at full supply (0), or both as they like in every tick: longest row of sand items
/// the smelters get without a coal item between, and the most by which sand is ahead of coal.
fn rows(d: &Design, how: u8, seed: u64) -> (u32, i32) {
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap(); let mut r = seed.wrapping_mul(0x9E3779B97F4A7C15) | 1;
    let mut debts: Vec<Debt> = w.feeds.iter().map(|f| Debt { num: if f.item == SAND { 360 } else { 180 }, den: 3600, owed: 0 }).collect();
    let (mut row, mut most, mut ahead, mut top) = (0u32, 0u32, 0i32, 0i32);
    for _ in 0..4000 { let old = w.got.clone();
        let bring: Vec<bool> = (0..2).map(|i| if w.feeds[i].item == COAL { how < 2 || debts[i].must() || rnd(&mut r) % 3 == 0 } else { how == 0 || debts[i].must() || (how == 2 && rnd(&mut r) % 12 == 0) }).collect();
        w.tick(&bring); if w.fault { return (99, 99); }
        for i in 0..2 { debts[i].after(bring[i], w.levels[i] >= 5); }
        let s: u32 = (0..w.got.len()).map(|k| w.got[k][0] - old[k][0]).sum(); let c: u32 = (0..w.got.len()).map(|k| w.got[k][1] - old[k][1]).sum();
        if c > 0 { row = 0; } row += s; most = most.max(row); ahead += s as i32 - c as i32; top = top.max(ahead); }
    (most, top)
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
fn rnd(r: &mut u64) -> u64 { *r ^= *r << 13; *r ^= *r >> 7; *r ^= *r << 17; *r >> 20 }
/// Evidence as CheapTest.Proof has it, for requests up to top / 60 silicon a tick: a fault at full supply, or
/// arrivals that keep the guarantee and end in a loop with at most 1 silicon in 40 ticks. how: per inlet 0 every
/// tick, 1 as late as allowed, 2 now and then (fixed by the state, so that a loop comes).
fn try_run(d: &Design, luck: u64, how: [u8; 2], top: (u32, u32), ticks: u32) -> Option<&'static str> {
    use std::hash::{Hash, Hasher};
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, false)?;
    if luck > 0 { let mut r = luck.wrapping_mul(0x9E3779B97F4A7C15) | 1; w.shuffle(&mut |n| rnd(&mut r) % n); }
    let mut debts: Vec<Debt> = w.feeds.iter().map(|f| Debt { num: if f.item == SAND { 2 * top.0 } else { top.0 }, den: 3600 * top.1, owed: 0 }).collect();
    let mut seen = HashMap::new();
    for t in 0..ticks {
        let key = (w.cells.clone(), w.order.clone(), w.levels.clone(), w.clock, debts.clone());
        let mut h = std::collections::hash_map::DefaultHasher::new(); (&key.0, &key.2, key.3, &key.4, luck).hash(&mut h); let h = h.finish();
        if let Some(&(t0, s0)) = seen.get(&key) { let z: u32 = t - t0; let g: u32 = w.sold - s0; return if 40 * g <= z { Some(if how == [0, 0] { "flood" } else { "late" }) } else { None }; }
        seen.insert(key, (t, w.sold));
        let bring: Vec<bool> = (0..2).map(|i| how[i] == 0 || debts[i].must() || (how[i] == 2 && (h >> (8 * i)) % 4 == 0)).collect();
        w.tick(&bring);
        for i in 0..2 { debts[i].after(bring[i], w.levels[i] >= 5); }
        if w.fault { return if how == [0, 0] { Some("fault") } else { None }; }
    }
    None
}
/// Spaced arrivals for some time, then every tick: at most 1 silicon in 40 ticks from then on?
fn prefix_run(d: &Design, seed: u64, top: (u32, u32)) -> bool {
    let mut r = seed.wrapping_mul(0x9E3779B97F4A7C15) | 1;
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap();
    let mut debts: Vec<Debt> = w.feeds.iter().map(|f| Debt { num: if f.item == SAND { 2 * top.0 } else { top.0 }, den: 3600 * top.1, owed: 0 }).collect();
    let end = 100 + rnd(&mut r) % 1000; let gap: Vec<(u64, u64)> = (0..2).map(|i| { let full = debts[i].den as u64 / debts[i].num as u64; match rnd(&mut r) % 6 { 0 => (1, 0), 1 => (full, 0), 2 => (full.saturating_sub(3).max(1), 4), 3 => (8, 12), 4 => (5 * (1 + rnd(&mut r) % 3), 0), _ => (1, 5) } }).collect();
    let mut wait = [0u64; 2]; let (stop, first) = (rnd(&mut r) % 2 == 0, rnd(&mut r) % 400); let feeds: Vec<usize> = w.feeds.iter().map(|f| f.entry as usize).collect();
    for t in 0..end {
        // Silicon on the belt of an inlet: from here on full supply may jam it.
        if stop && t > first && feeds.iter().any(|&k| matches!(&w.cells[k], Cell::Belt { n, it, .. } if (0..*n as usize).any(|j| it[j] == SIL))) { break; }
        let bring: Vec<bool> = (0..2).map(|i| { wait[i] = wait[i].saturating_sub(1); let b = debts[i].must() || wait[i] == 0; if b { wait[i] = gap[i].0 + if gap[i].1 > 0 { rnd(&mut r) % gap[i].1 } else { 0 }; } b }).collect();
        w.tick(&bring); if w.fault { return false; }
        for i in 0..2 { debts[i].after(bring[i], w.levels[i] >= 5); }
    }
    let mut seen = HashMap::new();
    for t in 0..5000u32 { let key = (w.cells.clone(), w.order.clone(), w.levels.clone(), w.clock);
        if let Some(&(t0, s0)) = seen.get(&key) { let (z, g): (u32, u32) = (t - t0, w.sold - s0); return 40 * g <= z; }
        seen.insert(key, (t, w.sold)); w.tick(&[true, true]); if w.fault { return false; } }
    false
}
fn evidence(d: &Design, seed: u64, top: (u32, u32)) -> &'static str {
    for l in 0..30 { let l = if l == 0 { 0 } else { seed + l }; if let Some(e) = try_run(d, l, [0, 0], top, 6000) { return e; } }
    for l in 0..60 { for how in [[0, 1], [1, 0], [1, 1], [0, 2], [2, 0], [1, 2], [2, 1], [2, 2]] { let l = if l == 0 { 0 } else { seed + l };
        if let Some(e) = try_run(d, l, how, top, 6000) { return e; } } }
    let tries = std::env::var("TRIES").ok().and_then(|x| x.parse().ok()).unwrap_or(2000); for k in 0..tries { if prefix_run(d, seed + k, top) { return "prefix"; } }
    "NONE"
}
/// Stuck, whatever comes and in whatever order: routers and belts whose first item no taker will ever take are frozen,
/// and every smelter lacks an item that can't reach it past the frozen blocks. Largest set of frozen blocks.
fn stuck(w: &World) -> bool {
    let n = w.parts.len(); let first = |k: usize| match &w.cells[k] { Cell::Belt { n, it, .. } if *n > 0 => Some(it[0]), Cell::Held { item, .. } if *item < 3 => Some(*item), _ => None };
    let mut ice: Vec<bool> = (0..n).map(|k| matches!(w.parts[k].b, Router | Conveyor | Titanium | Armored) && first(k).is_some()).collect();
    loop {
        // may[k]: the items that may ever stand at a block that isn't frozen, or come to a smelter.
        let mut may = vec![[false; 3]; n]; let mut todo: Vec<(usize, u8)> = vec![];
        for k in 0..n { if ice[k] { continue; } match &w.cells[k] { Cell::Belt { n, it, .. } => for j in 0..*n as usize { todo.push((k, it[j])); }, Cell::Held { item, .. } if *item < 3 => todo.push((k, *item)), Cell::Smelt { .. } => todo.push((k, SIL)), Cell::Lanes { .. } => for i in 0..3 { todo.push((k, i)); }, _ => {} } }
        let refuses = |t: usize, i: u8| match &w.cells[t] { Cell::Smelt { coal, sand, .. } => i == SIL || (i == COAL && *coal >= 10) || (i == SAND && *sand >= 10), Cell::Held { .. } => ice[t], _ => false };
        for f in &w.feeds { let e = f.entry as usize; let g = is_gate(w.parts[e].b); let mut q = vec![(e, if g || w.parts[e].b == Junction { f.dir } else { 0 }, g as u8)];
            while let Some(a) = q.pop() { if is_gate(w.parts[a.0].b) { q.extend(steps(w, f.item, a)); } else if !refuses(a.0, f.item) && !ice[a.0] { todo.push((a.0, f.item)); } } }
        let land = |k: usize, i: u8| { let mut v = vec![]; let dirs: Vec<u8> = if w.parts[k].b == Junction { (0..4).collect() } else { vec![0] };
            for d in dirs { let mut q = steps(w, i, (k, d, 0)); while let Some(a) = q.pop() { if is_gate(w.parts[a.0].b) { q.extend(steps(w, i, a)); } else { v.push(a.0); } } } v };
        while let Some((k, i)) = todo.pop() { if may[k][i as usize] { continue; } may[k][i as usize] = true;
            if w.parts[k].b == Smelter && i != SIL { continue; }
            for t in land(k, i) { if !refuses(t, i) && !ice[t] { todo.push((t, i)); } } }
        // A frozen block whose first item someone takes after all is not frozen.
        let bad: Vec<usize> = (0..n).filter(|&k| ice[k] && land(k, first(k).unwrap()).iter().any(|&t| !refuses(t, first(k).unwrap()) && !(ice[t] && matches!(w.cells[t], Cell::Held { .. })))).collect();
        if bad.is_empty() { return (0..n).all(|k| match &w.cells[k] { Cell::Smelt { coal, sand, .. } => (*coal < 1 && !may[k][COAL as usize]) || (*sand < 2 && !may[k][SAND as usize]), _ => true }); }
        for k in bad { ice[k] = false; }
    }
}
/// After a stop at full supply: what the smelters hold, and does it stay so under any arrivals and a new order of updates in every tick?
fn jam(d: &Design, seed: u64) -> String {
    let mut w = World::new(&d.tiles, &d.ins, &d.outs, false).unwrap(); let mut quiet = 0; let mut s = 0;
    for _ in 0..6000 { w.tick(&[true, true]); if w.fault { return "fault".into(); } if w.sold != s { s = w.sold; quiet = 0; } else { quiet += 1; } if quiet > 400 { break; } }
    if quiet <= 400 { return "runs".into(); }
    let mut v: Vec<String> = w.cells.iter().filter_map(|c| match c { Cell::Smelt { coal, sand, .. } => Some(format!("{}/{}", if *coal == 10 { "full" } else if *coal == 0 { "none" } else { "some" }, if *sand == 10 { "full" } else if *sand < 2 { "none" } else { "some" })), _ => None }).collect(); v.sort();
    let mut r = seed.wrapping_mul(0x9E3779B97F4A7C15) | 1; let mut stay = true;
    'a: for _ in 0..40 { let mut u = w.clone(); let p = 1 + rnd(&mut r) % 9; let q = 1 + rnd(&mut r) % 9;
        for _ in 0..600 { for i in (1..u.order.len()).rev() { let j = rnd(&mut r) as usize % (i + 1); u.order.swap(i, j); }
            u.tick(&[rnd(&mut r) % p == 0, rnd(&mut r) % q == 0]); if u.sold > w.sold + 20 || u.fault { stay = false; break 'a; } } }
    format!("coal/sand {} {} {}", v.join(" "), if stuck(&w) { "stuck" } else { "not shown stuck" }, if stay { "for good" } else { "NOT for good" })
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
        loop { let i = next.fetch_add(1, std::sync::atomic::Ordering::Relaxed); if i >= all.len() { break; } if let Some(p) = a2.iter().position(|x| x == "part") { let k: usize = a2[p + 1].parse().unwrap(); let m: usize = a2[p + 2].parse().unwrap(); if i % m != k { continue; } }
            let (w, h, f) = &all[i]; if a2.iter().any(|x| x == "gates") && !f.iter().any(|t| matches!(t.b, Overflow | Underflow)) { continue; } let e = edges(f, *w, *h);
            // Quick: with every outlet, does each item have a path at all?
            for c in 0..e.len() { for sa in 0..e.len() { if c == sa { continue; }
                if fast && f[e[sa].0].b == Conveyor { continue; }
                let ins = [In { x: e[c].1, y: e[c].2, from: e[c].3, item: COAL }, In { x: e[sa].1, y: e[sa].2, from: e[sa].3, item: SAND }];
                let o: Vec<_> = (0..e.len()).filter(|&j| j != c && j != sa && (!is_belt(f[e[j].0].b) || f[e[j].0].rot == e[j].3)).collect();
                for m in 1u32..1 << o.len() {
                    let outs = (0..o.len()).filter(|&j| m >> j & 1 == 1).map(|j| Out { x: e[o[j]].1, y: e[o[j]].2, dir: e[o[j]].3 }).collect();
                    let d = Design { tiles: f.clone(), ins, outs };
                    if !chained(&d) { continue; }
                    if a2.iter().any(|x| x == "jam") { if leaks(&d) == "tight" { mine.push((format!("{} |", jam(&d, i as u64 + 1)), 0, show(&d))); } continue; }
                    // orders N TOP: N random file orders, TOP in silicon a minute, as 180 or 660/7. PART K M: only every M-th drawing, from K.
                    if let Some(p) = a2.iter().position(|x| x == "orders") { let n: u64 = a2[p + 1].parse().unwrap(); let top: Vec<u32> = a2[p + 2].split('/').map(|x| x.parse().unwrap()).collect(); let top = (top[0], *top.get(1).unwrap_or(&1));
                        let mut r = (i as u64 * 7919 + m as u64 + 1000 * (c * 64 + sa) as u64).wrapping_mul(0x9E3779B97F4A7C15) | 1;
                        for o in 0..n { let mut q = d.clone(); if o > 0 { for x in (1..q.tiles.len()).rev() { let y = rnd(&mut r) as usize % (x + 1); q.tiles.swap(x, y); } if rnd(&mut r) % 2 == 0 { q.ins.swap(0, 1); } }
                            let e = evidence(&q, rnd(&mut r) % 1000000, top);
                            mine.push((format!("{e} {}", if e == "NONE" { kinds(&d) } else { String::new() }), 0, show(&q))); }
                        continue; }
                    let (mut how, mut t) = death(&d, 0);
                    if a2.iter().any(|x| x == "luck") { for sd in 1..60 { if how == "fault" { break; } let r = death(&d, sd); if r.0 == "fault" || (how.contains("runs") && !r.0.contains("runs")) { how = r.0; t = r.1; } } }
                    if a2.iter().any(|x| x == "sig") { how += " | "; how += &sig(&d); }
                    if a2.iter().any(|x| x == "leaks") { how = format!("{} | {how}", leaks(&d)); }
                    if a2.iter().any(|x| x == "load") { how = format!("{} | {how}", load(&d)); }
                    // every order of the blocks that update, both orders of the inlets: does full supply alone end it, for some neighbor order?
                    if a2.iter().any(|x| x == "every") { if leaks(&d) != "tight" { continue; }
                        let live: Vec<usize> = (0..d.tiles.len()).filter(|&k| !matches!(d.tiles[k].b, Node) && !is_gate(d.tiles[k].b)).collect(); let still: Vec<usize> = (0..d.tiles.len()).filter(|k| !live.contains(k)).collect();
                        let mut all: Vec<Vec<usize>> = vec![vec![]]; for &k in &live { all = all.iter().flat_map(|v| (0..=v.len()).map(|p| { let mut u = v.clone(); u.insert(p, k); u }).collect::<Vec<_>>()).collect(); }
                        for sw in [false, true] { for v in &all { let mut q = d.clone(); q.tiles = v.iter().chain(still.iter()).map(|&k| d.tiles[k].clone()).collect(); if sw { q.ins.swap(0, 1); }
                            if a2.iter().any(|x| x == "rows") { let b = |v: i32| if v <= 2 { "<=2" } else if v <= 5 { "<=5" } else if v <= 12 { "<=12" } else if v <= 25 { "<=25" } else { "more" };
                                let r = rows(&q, 1, 1); mine.push((format!("ahead {} {} |", b(r.1), if b(r.1) == "more" { kinds(&d) } else { String::new() }), 0, show(&q))); continue; }
                            let mut got = String::from("NONE"); let mut t9 = 0;
                            for l in 0..std::env::var("TRIES").map_or(60u64, |x| x.parse().unwrap()) { let r = death(&q, l); if r.0 == "fault" || !r.0.contains("runs") { if r.0 != "no loop" { got = format!("luck {}", if l == 0 { "0" } else if l < 8 { "1-7" } else { "8-59" }); t9 = r.1; break; } } }
                            mine.push((format!("{got} | {}", if got == "NONE" { kinds(&d) } else { String::new() }), t9, show(&q))); } }
                        continue; }
                    if a2.iter().any(|x| x == "nets") { if leaks(&d) == "tight" { mine.push((format!("{} |", sig(&d)), 0, show(&d))); } continue; }
                    if a2.iter().any(|x| x == "rushed") { if leaks(&d) != "tight" { mine.push((format!("{} |", rushed(&d)), 0, show(&d))); } continue; }
                    if a2.iter().any(|x| x == "trail") { how = format!("{} | {how}", trail(&d)); }
                    mine.push((format!("{how} | {}", kinds(&d)), t, show(&d)));
                } } } }
        let mut g = res.lock().unwrap(); for (k, t, x) in mine { let e = g.entry(k).or_insert((0, 0, x)); e.0 += 1; e.1 = e.1.max(t); }
    }); } });
    let g = res.lock().unwrap(); let mut v: Vec<_> = g.iter().collect(); v.sort();
    println!("{} designs, {} classes", v.iter().map(|x| x.1.0).sum::<usize>(), v.len());
    for (k, (n, t, x)) in v { if a.iter().any(|x| x == "nofault") && k.starts_with("fault") { continue; } println!("{n:5} last {t:4} {k}   || {x}"); }
}
fn kinds(d: &Design) -> String { let mut v: Vec<String> = d.tiles.iter().filter(|t| !matches!(t.b, Smelter | Node)).map(|t| format!("{:?}", t.b)).collect(); v.sort(); v.join(" ") }
