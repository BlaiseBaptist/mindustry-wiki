// early CASES ORDERS LUCKS: per case and rates, over random tile orders: the first tick coal or sand leaves, best luck.
use sim2::{print::{Inlet, Outlet, Print}, *};
fn load(l: &str) -> (String, Print) {
    let p: Vec<&str> = l.split(';').collect();
    let n = |s: &str| s.split_whitespace().map(|x| x.parse::<i32>().unwrap()).collect::<Vec<_>>();
    let nd = n(p[2]); let node = (nd[0], nd[1]);
    let mut q = Print { want: 6.0, nodes: vec![node], ..Print::default() };
    for x in n(p[1]) { q.tiles.push(Place::new(Block::Smelter, x, 0, 0)); }
    let w: Vec<&str> = p[3].split_whitespace().collect();
    for c in w.chunks(6) {
        let v: Vec<i32> = c[1..].iter().map(|x| x.parse().unwrap()).collect();
        let b = match c[0] { "Phase" => Block::Phase, "Over" => Block::Overflow, "Under" => Block::Underflow, "Router" => Block::Router, "Inv" => Block::InvertedSorter, "Unl" => Block::Unloader, x => panic!("{x}") };
        let mut t = Place::new(b, v[0], v[1], 0);
        if v[2] != 9 { t.item = Some(1 - v[2] as u8) }
        if v[3] >= 0 { t.to = Some((v[3], v[4])) }
        q.tiles.push(t);
    }
    let mut t = Place::new(Block::Node, node.0, node.1, 0);
    t.links = Some(q.tiles.iter().filter(|t| matches!(t.block, Block::Smelter | Block::Phase)).map(|t| (t.x, t.y)).collect());
    q.tiles.push(t);
    for c in n(p[4]).chunks(4) { q.inlets.push(Inlet { item: 1 - c[0] as u8, x: c[1], y: c[2], from: c[3] as usize, rate: 11.0 }) }
    for c in n(p[5]).chunks(3) { q.outlets.push(Outlet { x: c[0], y: c[1], side: c[2] as usize }) }
    (p[0].to_string(), q)
}
fn old_main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (os, ls): (u64, u64) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l);
        if p.outlets.len() > 1 { continue }
        let phase = |x: i32, y: i32| p.tiles.iter().any(|t| t.x == x && t.y == y && t.block == Block::Phase);
        let mut out = format!("{name}");
        for &(sand, coal) in &[(9.2, 4.6), (9.2, 11.0), (11.0, 4.6), (11.0, 11.0), (30.0, 4.6), (9.2, 30.0), (30.0, 30.0)] {
            if p.inlets.iter().any(|i| { let r = if i.item == SAND { sand } else { coal }; r > 11.0 && !phase(i.x, i.y) }) { continue }
            let mut v = vec![]; let mut sil = 0;
            for s in 0..os {
                let mut q = p.reordered(Neighbors::Shuffled(100 + s));
                for i in &mut q.inlets { i.rate = if i.item == SAND { sand } else { coal } }
                let mut best = 6000;
                for k in 0..ls {
                    let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
                    let mut w = q.world(&o).unwrap();
                    for t in 1..best { w.tick(); if w.delivered(SAND) + w.delivered(COAL) > 0 { best = t; if s == 0 || true { sil = sil.max(w.crafts().iter().sum()) } break } }
                }
                v.push(best);
            }
            v.sort();
            out += &format!(" | s{sand} c{coal}: {} {} {} si{sil}", v[0], v[v.len() / 2], v[v.len() - 1]);
        }
        println!("{out}");
    }
}
use std::collections::{HashMap, HashSet, BTreeSet};
fn gate(b: Block) -> bool { matches!(b, Block::Sorter | Block::InvertedSorter | Block::Overflow | Block::Underflow) }
/// Cells that an update of b may read or write.
fn touched(w: &World, site: &Site, b: usize) -> BTreeSet<usize> {
    let p = &site.places[b]; let mut out = BTreeSet::from([b]);
    let at = |x: i32, y: i32| site.places.iter().position(|q| { let s = q.block.size(); (q.x..q.x + s).contains(&x) && (q.y..q.y + s).contains(&y) });
    let mut todo: Vec<usize> = match p.block {
        Block::Conveyor | Block::Titanium => at(p.x + D4[p.rot].0, p.y + D4[p.rot].1).into_iter().collect(),
        Block::Phase | Block::Bridge => match p.to { Some((x, y)) => at(x, y).into_iter().collect(), None => w.neighbors()[b].clone() },
        Block::Void => vec![],
        Block::Smelter | Block::Router | Block::Unloader => w.neighbors()[b].clone(),
        _ => vec![],
    };
    while let Some(k) = todo.pop() {
        if matches!(site.places[k].block, Block::Node) { continue }
        if out.insert(k) && gate(site.places[k].block) { todo.extend(w.neighbors()[k].iter().copied()) }
    }
    out
}
/// Items b may hand on this tick, given what comes in.
fn zones(w: &World, site: &Site, todo: &BTreeSet<usize>) -> (BTreeSet<usize>, Vec<BTreeSet<usize>>) {
    let n = site.places.len();
    let at = |x: i32, y: i32| site.places.iter().position(|q| { let s = q.block.size(); (q.x..q.x + s).contains(&x) && (q.y..q.y + s).contains(&y) });
    let mut has: Vec<u8> = (0..n).map(|b| { let h = w.holds(b); let mut m = h[0].min(1) as u8 | (h[1].min(1) as u8) << 1 | (h[2].min(1) as u8) << 2;
        if site.places[b].block == Block::Smelter { m = 4 } if site.places[b].block == Block::Unloader { m = 7 } m }).collect();
    let full = |b: usize, i: u8| -> bool { site.places[b].block == Block::Smelter && w.holds(b)[i as usize] >= 10 && w.calm(b) != 0 };
    let sure = |b: usize, i: u8| -> bool { match site.places[b].block { Block::Smelter => i < 2 && w.holds(b)[i as usize] <= 7, Block::Phase => w.holds(b).iter().sum::<u32>() <= 6, _ => false } };
    let mut core: BTreeSet<usize> = todo.iter().copied().filter(|&b| w.calm(b) == 0).collect();
    loop {
        let mut z = vec![BTreeSet::new(); n];
        let mut got = vec![[0u32; 3]; n];
        let mut grew = false;
        for &x in todo {
            z[x].insert(x);
            if !core.contains(&x) { continue }
            let p = &site.places[x];
            let first: Vec<usize> = match p.block {
                Block::Conveyor | Block::Titanium => at(p.x + D4[p.rot].0, p.y + D4[p.rot].1).into_iter().collect(),
                Block::Phase | Block::Bridge => match p.to { Some((a, b)) => at(a, b).into_iter().collect(), None => w.neighbors()[x].clone() },
                _ => w.neighbors()[x].clone(),
            };
            for i in 0..3u8 { if has[x] >> i & 1 == 0 { continue }
                let mut todo2: Vec<(usize, usize)> = first.iter().map(|&k| (x, k)).collect(); let mut been = BTreeSet::new();
                while let Some((from, k)) = todo2.pop() {
                    let b = site.places[k].block;
                    if b == Block::Node || !been.insert((from, k)) { continue }
                    if gate(b) {
                        z[x].insert(k);
                        let ns = w.neighbors()[k].clone();
                        // the side it comes from
                        let mut outs: Vec<usize> = ns.into_iter().filter(|&q| q != from).collect();
                        let (g, f) = (&site.places[k], &site.places[from]);
                        let front = |q: usize| { let c = &site.places[q]; let (s, t) = (f.block.size(), c.block.size());
                            if f.x + s <= g.x { c.x > g.x } else if f.x > g.x { c.x + t <= g.x } else if f.y > g.y { c.y + t <= g.y } else { c.y > g.y } };
                        if b == Block::Underflow && outs.iter().any(|&q| !front(q) && sure(q, i)) { outs.retain(|&q| !front(q)) }
                        if b == Block::Overflow && outs.iter().any(|&q| front(q) && sure(q, i)) { outs.retain(|&q| front(q)) }
                        todo2.extend(outs.into_iter().map(|q| (k, q)));
                        continue;
                    }
                    if b == Block::Smelter && i == 2 { continue }
                    if full(k, i) && p.block != Block::Unloader { continue }
                    if z[x].insert(k) || got[k][i as usize] == 0 { got[k][i as usize] += 1 }
                    if has[k] >> i & 1 == 0 && matches!(b, Block::Phase | Block::Router) { has[k] |= 1 << i; grew = true }
                }
            }
        }
        for &b in todo { if !core.contains(&b) && core.iter().any(|&x| z[x].contains(&b)) {
            if std::env::var("PLAIN").is_err() {
                if w.calm(b) == 2 { continue }
                if site.places[b].block == Block::Smelter { let h = w.holds(b); let g = &got[b];
                    // an unloader may take as well: one that is short stays short
                    let lift = core.iter().any(|&x| z[x].contains(&b) && site.places[x].block == Block::Unloader);
                    if (h[1] + g[1] == 0 || h[0] + 2 * g[0] < 2 || h[2] >= 10) && !lift { continue } }
            } core.insert(b); grew = true } }
        if !grew { return (core, z) }
    }
}
/// Could x hand on an item of this kind? Known for belts and smelters only.
fn can(w: &World, site: &Site, x: usize, i: usize) -> bool { match site.places[x].block { Block::Conveyor | Block::Titanium => w.holds(x)[i] > 0, Block::Smelter => i == 2, _ => true } }
struct Got { visits: u64, end: usize, wide: usize, sum: usize, inner: usize }
fn flood(q: &Print, o: &Options, cap: u64) -> Option<Got> {
    let site = q.site(o).unwrap().0;
    let mut w = World::new(&site, o).unwrap();
    let all: Vec<usize> = w.take_order();
    let t: Vec<BTreeSet<usize>> = (0..site.places.len()).map(|b| if all.contains(&b) { touched(&w, &site, b) } else { Default::default() }).collect();
    let free = |a: usize, b: usize| t[a].is_disjoint(&t[b]);
    let ex = &q.outlets[0]; let (ox, oy) = (ex.x + D4[ex.side].0, ex.y + D4[ex.side].1);
    let belt = site.places.iter().position(|p| p.x == ox && p.y == oy).unwrap();
    let leaked = |w: &World| { let h = w.holds(belt); h[0] + h[1] > 0 };
    let key = |w: &World| { let mut k = vec![]; w.key(&mut k); k };
    type Rel = [u32; 32];
    let meet = |a: &Rel, b: &Rel| { let mut c = [0u32; 32]; for i in 0..32 { c[i] = a[i] & b[i] } c };
    let mut now: HashMap<Vec<u32>, (World, Rel)> = HashMap::from([(key(&w), (w, [0; 32]))]);
    let fixed_zone = std::env::var("STATIC").is_ok(); let one = std::env::var("ONE").is_ok();
    let notwist = std::env::var("NOTWIST").is_ok();
    let mut g = Got { visits: 0, end: 0, wide: 0, sum: 0, inner: 0 };
    for tick in 1..=600 {
        let mut next: HashMap<Vec<u32>, (World, Rel)> = HashMap::new();
        for (_, (mut w, rel)) in now.drain() {
            let mut napped = false;
            w.open_tick();
            let woke = w.take_order();
            let mut todo: BTreeSet<usize> = all.iter().copied().filter(|&b| !w.asleep(b)).collect();
            todo.extend(woke);
            let (mut core, t) = if fixed_zone {
                let mut core: BTreeSet<usize> = todo.iter().copied().filter(|&b| w.calm(b) == 0).collect();
                loop {
                    let more: Vec<usize> = todo.iter().copied().filter(|&b| !core.contains(&b) && w.calm(b) == 1 && core.iter().any(|&x| t[x].contains(&b))).filter(|&b| {
                        if site.places[b].block != Block::Smelter { return true }
                        // short of an item it can't get enough of now
                        let h = w.holds(b); let by: Vec<usize> = core.iter().copied().filter(|&x| t[x].contains(&b)).collect();
                        let may = |i: usize| by.iter().filter(|&&x| can(&w, &site, x, i)).count() as u32;
                        if by.iter().any(|&x| site.places[x].block == Block::Unloader) { return true }
                        !(h[1] + may(1) == 0 || h[0] + may(0) < 2 || h[2] >= 10)
                    }).collect();
                    if more.is_empty() { break }
                    core.extend(more);
                }
                (core, t.clone())
            } else { zones(&w, &site, &todo) };
            let free = |a: usize, b: usize| t[a].is_disjoint(&t[b]);
            let _ = notwist;
            if std::env::var("CORE").is_ok() { println!("  tick {tick} {:?}", core.iter().map(|&b| format!("{b}{:?}@{},{}", site.places[b].block, site.places[b].x, site.places[b].y)).collect::<Vec<_>>()) }
            for &b in &todo { if !core.contains(&b) { g.visits += 1; let was = w.asleep(b); assert!(w.visit(b).is_empty()); if !was && w.asleep(b) { napped = true } } }
            // parts of the core that touch nothing in common, one after another
            let mut set: HashMap<Vec<u32>, (World, Rel, bool)> = HashMap::from([(key(&w), (w, rel, napped))]);
            while let Some(&f) = core.iter().next() {
                let mut part = BTreeSet::from([f]);
                loop {
                    let more: Vec<usize> = core.iter().copied().filter(|b| !part.contains(b) && (one || part.iter().any(|&x| !free(x, *b)))).collect();
                    if more.is_empty() { break }
                    part.extend(more);
                }
                core.retain(|b| !part.contains(b));
                g.inner = g.inner.max(part.len());
                let mut layer: HashMap<(u32, Vec<u32>), (World, Rel, bool)> = set.drain().map(|(k, w)| ((part.iter().map(|b| 1u32 << b).sum(), k), w)).collect();
                while !layer.is_empty() {
                    let mut deeper: HashMap<(u32, Vec<u32>), (World, Rel, bool)> = HashMap::new();
                    for ((m, k), (w, rel, nap)) in layer.drain() {
                        if m == 0 { set.insert(k, (w, rel, nap)); continue }
                        for b in (0..32).filter(|b| m >> b & 1 == 1) {
                            if (0..32usize).any(|y| m >> y & 1 == 1 && y != b && rel[y] >> b & 1 == 1) { continue }
                            let mut v = w.clone();
                            let mut n = m & !(1 << b);
                            let mut r = rel; r[b] |= n;
                            // what follows from it
                            for y in 0..32 { if r[y] >> b & 1 == 1 { r[y] |= r[b] } }
                            let mut nap = nap;
                            for x in v.visit(b) { n |= 1 << x; for y in 0..32 { if y != x { r[y] |= 1 << x } } r[x] = 0; }
                            if v.asleep(b) { nap = true }
                            g.visits += 1;
                            if g.visits > cap { return None }
                            match deeper.entry((n, key(&v))) {
                                std::collections::hash_map::Entry::Occupied(mut e) => { let o = e.get_mut(); o.1 = meet(&o.1, &r); o.2 |= nap }
                                std::collections::hash_map::Entry::Vacant(e) => { e.insert((v, r, nap)); }
                            }
                        }
                    }
                    layer = deeper;
                }
            }
            for (_, (mut w, mut r, nap)) in set { w.close_tick(); if nap { r = [0; 32] } if !leaked(&w) {
                match next.entry(key(&w)) {
                    std::collections::hash_map::Entry::Occupied(mut e) => { let o = e.get_mut(); o.1 = meet(&o.1, &r) }
                    std::collections::hash_map::Entry::Vacant(e) => { e.insert((w, r)); }
                }
            } }
        }
        g.wide = g.wide.max(next.len()); g.sum += next.len();
        if std::env::var("LOG").is_ok() && (tick % 10 == 0 || tick < 60) { println!("{tick}: {} states, {} visits, layer {}", next.len(), g.visits, g.inner) }
        if next.is_empty() { g.end = tick; return Some(g) }
        now = next;
    }
    None
}
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let (ls, cap): (u64, u64) = (a[1].parse().unwrap(), a[2].parse().unwrap());
    let _: HashSet<u8> = HashSet::new();
    for l in std::fs::read_to_string(&a[0]).unwrap().lines() {
        let (name, p) = load(l);
        if p.outlets.len() > 1 { continue }
        let phase = |x: i32, y: i32| p.tiles.iter().any(|t| t.x == x && t.y == y && t.block == Block::Phase);
        let ex = &p.outlets[0]; let (ox, oy) = (ex.x + D4[ex.side].0, ex.y + D4[ex.side].1);
        let mut tries: Vec<(usize, f64, f64, u64, u64)> = vec![];
        for &(sand, coal) in &[(10.0, 5.0), (10.0, 11.0), (11.0, 5.0), (11.0, 11.0), (30.0, 5.0), (10.0, 30.0), (30.0, 30.0)] {
            if p.inlets.iter().any(|i| { let r = if i.item == SAND { sand } else { coal }; r > 11.0 && !phase(i.x, i.y) }) { continue }
            let mut q = p.clone();
            for i in &mut q.inlets { i.rate = if i.item == SAND { sand } else { coal } }
            for k in 0..ls {
                let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
                let site = q.site(&o).unwrap().0; let belt = site.places.iter().position(|p| p.x == ox && p.y == oy).unwrap();
                let mut seen: Vec<HashSet<Vec<Vec<u32>>>> = vec![Default::default(); 601]; let mut far = 0;
                for s in 0..24u64 {
                    let mut w = q.world(&o).unwrap();
                    for t in 1..=600u64 { w.shuffle(s * 7919 + t * 31 + 5); w.tick(); let h = w.holds(belt); if h[0] + h[1] > 0 { break } far = far.max(t); let mut g = w.state_groups(); g.pop(); seen[t as usize].insert(g); }
                }
                tries.push((seen.iter().map(|x| x.len()).sum(), sand, coal, k, far));
            }
        }
        tries.sort_by(|a, b| a.partial_cmp(b).unwrap());
        for &(m, sand, coal, k, far) in &tries[..1] {
            let mut q = p.clone();
            for i in &mut q.inlets { i.rate = if i.item == SAND { sand } else { coal } }
            let o = Options { timing: Timing::Nominal, feed: FeedCount::Exact, neighbors: Neighbors::Shuffled(k), power_first: true, ..Options::default() };
            match flood(&q, &o, cap) {
                None => println!("{name} | sand {sand} coal {coal} luck {k} sampled {m} by {far}: over {cap}"),
                Some(g) => println!("{name} | sand {sand} coal {coal} luck {k} sampled {m} by {far}: visits {} ends {} widest {} states {} inner {}", g.visits, g.end, g.wide, g.sum, g.inner),
            }
        }
    }
}
