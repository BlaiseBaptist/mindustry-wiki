//! The smallest and then cheapest prints for crafters with a liquid in or out. README.md says what is searched.
//!   fluids scan RECIPE N FROM TO [DIR]   every box of FROM to TO tiles, smallest first, until one has a print
//!   fluids box RECIPE N W H [DIR]        one box
use sim2::print::{Inlet, Outlet, Print};
use sim2::*;
use std::collections::{BTreeMap, HashSet};
use std::sync::atomic::{AtomicU32, AtomicU64, AtomicUsize, Ordering::Relaxed};
use std::sync::Mutex;

mod net;
use net::*;

pub struct Kind {
    pub name: &'static str,
    pub block: Block,
    /// Item in, item out, liquid in, liquid out: which, and how much a second for one machine.
    pub item_in: Option<(u8, f64)>,
    pub item_out: Option<(u8, f64)>,
    pub liquid_in: Option<(u8, f64)>,
    pub liquid_out: Option<(u8, f64)>,
}
static KINDS: [Kind; 5] = [
    Kind { name: "cryofluid", block: Block::CryofluidMixer, item_in: Some((TITANIUM, 0.5)), item_out: None, liquid_in: Some((WATER, 12.0)), liquid_out: Some((CRYOFLUID, 12.0)) },
    Kind { name: "slag", block: Block::Melter, item_in: Some((SCRAP, 6.0)), item_out: None, liquid_in: None, liquid_out: Some((SLAG, 12.0)) },
    Kind { name: "oil", block: Block::SporePress, item_in: Some((SPORE, 3.0)), item_out: None, liquid_in: None, liquid_out: Some((OIL, 18.0)) },
    Kind { name: "spores", block: Block::Cultivator, item_in: None, item_out: Some((SPORE, 0.6)), liquid_in: Some((WATER, 18.0)), liquid_out: None },
    Kind { name: "coal", block: Block::Centrifuge, item_in: None, item_out: Some((COAL, 2.0)), liquid_in: Some((OIL, 6.0)), liquid_out: None },
];

fn env(k: &str, d: u64) -> u64 {
    std::env::var(k).ok().and_then(|v| v.parse().ok()).unwrap_or(d)
}

/// All places for n machines of side s, one of each set of mirrored and turned ones.
fn places(w: i32, h: i32, n: usize, s: i32) -> Vec<Vec<(i32, i32)>> {
    fn go(w: i32, h: i32, n: usize, s: i32, from: i32, now: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if now.len() == n {
            let mut all = vec![];
            for t in 0..if w == h { 8 } else { 4 } {
                let mut v: Vec<(i32, i32)> = now.iter().map(|&(x, y)| {
                    let (x, y) = if t & 1 > 0 { (w - s - x, y) } else { (x, y) };
                    let (x, y) = if t & 2 > 0 { (x, h - s - y) } else { (x, y) };
                    if t & 4 > 0 { (y, x) } else { (x, y) }
                }).collect();
                v.sort_by_key(|p| p.1 * w + p.0);
                all.push(v);
            }
            if all.iter().min() == Some(&all[0]) {
                out.push(all.swap_remove(0));
            }
            return;
        }
        for c in from..w * h {
            let (x, y) = (c % w, c / w);
            if x + s <= w && y + s <= h && now.iter().all(|&(u, v)| (u - x).abs() >= s || (v - y).abs() >= s) {
                now.push((x, y));
                go(w, h, n, s, c + 1, now, out);
                now.pop();
            }
        }
    }
    let mut out = vec![];
    go(w, h, n, s, 0, &mut vec![], &mut out);
    out
}

#[derive(Clone)]
struct Found {
    cost: u32,
    print: Print,
}

struct Joint<'a> {
    parts: Vec<&'a Net>,
}

/// The free cells of `left` for the power nodes: one that reaches everything that uses power, or two joined ones.
fn nodes(k: &Kind, g: &Grid, parts: &[&Net], left: u64) -> Option<Vec<usize>> {
    let s = k.block.size();
    let mut users: Vec<(i32, i32, i32)> = g.at.iter().map(|&(x, y)| (x, y, s)).collect();
    users.extend(parts.iter().flat_map(|p| p.blocks.iter()).filter(|b| b.1.block().uses_power() && b.1.to().is_some()).map(|b| (b.0 as i32 % g.w, b.0 as i32 / g.w, 1)));
    let near = |c: usize, &(x, y, s): &(i32, i32, i32)| {
        // Twice the way from the node's middle to the edge.
        let (u, v) = (c as i32 % g.w * 2 + 1, c as i32 / g.w * 2 + 1);
        let (dx, dy) = ((2 * x - u).max(u - 2 * (x + s)).max(0), (2 * y - v).max(v - 2 * (y + s)).max(0));
        dx * dx + dy * dy < 144
    };
    let cells: Vec<usize> = (0..64).filter(|c| left >> c & 1 > 0).collect();
    if let Some(&c) = cells.iter().find(|&&c| users.iter().all(|u| near(c, u))) {
        return Some(vec![c]);
    }
    cells.iter().flat_map(|&a| cells.iter().filter(move |&&b| b > a).map(move |&b| vec![a, b]))
        .find(|v| near(v[0], &(v[1] as i32 % g.w, v[1] as i32 / g.w, 1)) && users.iter().all(|u| near(v[0], u) || near(v[1], u)))
}

fn build(k: &Kind, g: &Grid, n: usize, joint: &Joint, node: &[usize]) -> Print {
    let mut p = Print { product: vec![k.item_out.or(k.liquid_out).unwrap().0], ..Print::default() };
    let xy = |c: usize| ((c as i32) % g.w, (c as i32) / g.w);
    for &(x, y) in &g.at {
        p.tiles.push(Place::new(k.block, x, y, 0));
    }
    let mut links: Vec<(i32, i32)> = g.at.clone();
    let mut had = HashSet::new();
    for part in &joint.parts {
        for &(c, b) in &part.blocks {
            if !had.insert(c) {
                continue;
            }
            let (x, y) = xy(c);
            let mut t = Place::new(b.block(), x, y, b.rot());
            t.to = b.to().map(xy);
            if b.block().uses_power() && t.to.is_some() {
                links.push((x, y));
            }
            p.tiles.push(t);
        }
        for &(c, side) in &part.ports {
            let (x, y) = xy(c);
            if part.inward {
                let (item, rate) = if part.liquid { k.liquid_in.unwrap() } else { k.item_in.unwrap() };
                p.inlets.push(Inlet { item, x, y, from: side, rate: rate * n as f64 * if part.liquid { 1.1 } else { 1.0 } });
            } else {
                p.outlets.push(Outlet { x, y, side });
            }
        }
    }
    let size = |p: &(i32, i32)| if g.at.contains(p) { k.block.size() } else { 1 };
    for (i, &c) in node.iter().enumerate() {
        let (x, y) = xy(c);
        let mut t = Place::new(Block::Node, x, y, 0);
        let reach = |p: &(i32, i32)| {
            let s = size(p);
            let (dx, dy) = ((2 * p.0 - 2 * x - 1).max(2 * x + 1 - 2 * (p.0 + s)).max(0), (2 * p.1 - 2 * y - 1).max(2 * y + 1 - 2 * (p.1 + s)).max(0));
            dx * dx + dy * dy < 144
        };
        let (mine, rest): (Vec<_>, Vec<_>) = links.into_iter().partition(reach);
        links = rest;
        let mut mine = mine;
        if i == 0 && node.len() > 1 {
            mine.push(xy(node[1]));
        }
        t.links = Some(mine);
        p.tiles.push(t);
    }
    p.nodes = vec![xy(node[0])];
    p.want = p.most();
    p
}

/// Full speed with a steady supply?
fn runs(p: &Print, o: &Options, seconds: u64) -> bool {
    let Ok(r) = p.measure(o, seconds) else { return false };
    let ticks = seconds * 30 * r.idle.len() as u64;
    r.problems.is_empty() && r.idle.iter().sum::<u64>() * 1000 <= ticks
}

/// Uneven supply, lumps with pauses, other orders of building and of neighbors. `effort` 0 is quick.
fn hardy(p: &Print, effort: u64) -> bool {
    for n in 0..4 + effort * 4 {
        let q = p.reordered(match n { 0 => Neighbors::Placed, 1 => Neighbors::Reversed, n => Neighbors::Shuffled(n) });
        for timing in [Timing::Float, Timing::Nominal] {
            let o = Options { neighbors: if n == 0 { Neighbors::Placed } else { Neighbors::Shuffled(n * 7) }, counters: if n == 0 { Counters::Zero } else { Counters::Random(n) }, timing, ..Options::default() };
            if !runs(&q, &o, 120) {
                return false;
            }
            let o = Options { feed: FeedCount::Pattern, exact_clock: true, ..o };
            let Ok(w) = q.world(&o) else { return false };
            if sim2::lumps::search(&w, n + 1).is_some() {
                return false;
            }
            let e = sim2::adversary::Effort { beams: 1, width: 6, ways: 5, depth: 12 };
            if sim2::adversary::search(|_| w.clone(), e, n).failure.is_some() {
                return false;
            }
        }
    }
    true
}

/// The cheapest print of the box. Second: how many joints there were, tested, and cut lists.
fn search(k: &Kind, n: usize, w: i32, h: i32) -> (Option<Found>, String) {
    let s = k.block.size();
    // AT="0,0 3,0" looks at one place for the machines only.
    let all = match std::env::var("AT") {
        Ok(v) => vec![v.split(' ').map(|p| p.split_once(',').unwrap()).map(|(x, y)| (x.parse().unwrap(), y.parse().unwrap())).collect()],
        _ => places(w, h, n, s),
    };
    let next = AtomicUsize::new(0);
    let best: Mutex<Option<Found>> = Mutex::new(None);
    let low = AtomicU32::new(u32::MAX);
    let (joints, tested, cut, fits) = (AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0), AtomicU64::new(0));
    let bare = k.block.cost() * n as u32 + Block::Node.cost();
    let limit = env("KEEP", 400_000) as usize;
    let spare = (w * h) as usize - n * (s * s) as usize;
    std::thread::scope(|sc| {
        for _ in 0..env("THREADS", 4) {
            sc.spawn(|| loop {
                let i = next.fetch_add(1, Relaxed);
                if i >= all.len() {
                    break;
                }
                let g = Grid::new(w, h, s, &all[i]);
                let mut wants: Vec<(bool, bool, f64)> = vec![];
                if let Some((_, r)) = k.liquid_in { wants.push((true, true, r)); }
                if let Some((_, r)) = k.liquid_out { wants.push((true, false, r)); }
                if let Some((_, r)) = k.item_in { wants.push((false, true, r)); }
                if let Some((_, r)) = k.item_out { wants.push((false, false, r)); }
                if g.least() * wants.len() + 1 > spare + (k.liquid_in.is_some() && k.liquid_out.is_some()) as usize * 2 {
                    continue;
                }
                // The least tiles of each net, then each as large as the others leave room for.
                let cross = k.liquid_in.is_some() && k.liquid_out.is_some();
                let mut least = vec![];
                for &(liquid, inward, rate) in &wants {
                    let rest = spare as i32 - 1 - least.iter().sum::<usize>() as i32 - (wants.len() - least.len() - 1) as i32 + cross as i32 * 2;
                    let m = (1..=rest.max(0) as usize).find(|&t| !nets(&g, liquid, inward, rate, t, 1, cross).is_empty());
                    match m {
                        Some(m) => least.push(m),
                        None => break,
                    }
                }
                let sum: usize = least.iter().sum();
                // Two crossings at most are looked at.
                if least.len() < wants.len() || sum + 1 > spare + cross as usize * 2 {
                    continue;
                }
                fits.fetch_add(1, Relaxed);
                let clock = std::time::Instant::now();
                let mut lists: Vec<Vec<Net>> = wants.iter().zip(&least).map(|(&(liquid, inward, rate), m)| {
                    let room = (spare + cross as usize * 2 - 1 - (sum - m)).min(m + env("SLACK", 99) as usize);
                    let v = nets(&g, liquid, inward, rate, room, limit, cross);
                    if v.len() >= limit {
                        cut.fetch_add(1, Relaxed);
                    }
                    v
                }).collect();
                if env("DEBUG", 0) > 0 {
                    eprintln!("place {i} {:?}: least {least:?} of {spare}, lists {:?} in {:?}", g.at, lists.iter().map(|l| l.len()).collect::<Vec<_>>(), clock.elapsed());
                }
                lists.iter_mut().for_each(|l| l.sort_by_key(|x| x.cost));
                // By cost, then test the cheapest first.
                let mut heap: BTreeMap<u32, Vec<(Vec<usize>, Vec<usize>)>> = BTreeMap::new();
                let mut held = 0;
                let ends: Vec<u32> = (0..lists.len()).map(|i| lists[i + 1..].iter().map(|l| l[0].cost).sum()).collect();
                fn go(lists: &[Vec<Net>], ends: &[u32], at: &mut Vec<usize>, mask: u64, cost: u32, low: &AtomicU32, bare: u32, f: &mut impl FnMut(&[usize], u64, u32) -> bool) -> bool {
                    let d = at.len();
                    if d == lists.len() {
                        return f(at, mask, cost);
                    }
                    for (i, x) in lists[d].iter().enumerate() {
                        if bare + cost + x.cost + ends[d] >= low.load(Relaxed) {
                            break;
                        }
                        let both = mask & x.mask;
                        if both & !x.crossings != 0 || both != 0 && !at.iter().enumerate().all(|(e, &j)| lists[e][j].mask & x.mask & !lists[e][j].crossings == 0) {
                            continue;
                        }
                        at.push(i);
                        if !go(lists, ends, at, mask | x.mask, cost + x.cost - 12 * both.count_ones(), low, bare, f) {
                            return false;
                        }
                        at.pop();
                    }
                    true
                }
                let free = g.free_mask();
                go(&lists, &ends, &mut vec![], 0, bare, &low, 0, &mut |at, mask, cost| {
                    let left = free & !mask;
                    if left == 0 {
                        return true;
                    }
                    let parts: Vec<&Net> = at.iter().enumerate().map(|(e, &j)| &lists[e][j]).collect();
                    if !parts.iter().all(|p| p.crossings & !(mask_of_others(&parts, p)) == 0) || cross && !apart(&g, &parts) {
                        return true;
                    }
                    let Some(v) = nodes(k, &g, &parts, left) else { return true };
                    joints.fetch_add(1, Relaxed);
                    heap.entry(cost + 8 * (v.len() as u32 - 1)).or_default().push((at.to_vec(), v));
                    held += 1;
                    if held > 200_000 {
                        // Drop the dearest.
                        let (_, v) = heap.pop_last().unwrap();
                        held -= v.len();
                        cut.fetch_add(1 << 32, Relaxed);
                    }
                    true
                });
                'costs: for (cost, v) in heap {
                    if cost >= low.load(Relaxed) {
                        break;
                    }
                    for (at, node) in v {
                        let joint = Joint { parts: at.iter().enumerate().map(|(e, &j)| &lists[e][j]).collect() };
                        let p = build(k, &g, n, &joint, &node);
                        tested.fetch_add(1, Relaxed);
                        if runs(&p, &Options::default(), 40) && runs(&p, &Options::default(), 300) && hardy(&p, 0) {
                            let mut b = best.lock().unwrap();
                            if cost < low.load(Relaxed) {
                                low.store(cost, Relaxed);
                                *b = Some(Found { cost, print: p });
                            }
                            break 'costs;
                        }
                    }
                }
            });
        }
    });
    let c = cut.load(Relaxed);
    let note = format!("{} places, {} with room, {} joined, {} run{}", all.len(), fits.load(Relaxed), joints.load(Relaxed), tested.load(Relaxed), if c > 0 { format!(", LISTS CUT {} JOINTS CUT {}", c & 0xffffffff, c >> 32) } else { "".into() });
    (best.into_inner().unwrap(), note)
}

fn mask_of_others(parts: &[&Net], p: &Net) -> u64 {
    parts.iter().filter(|q| !std::ptr::eq(**q, p)).map(|q| q.crossings).fold(0, |a, b| a | b)
}

fn draw(p: &Print) -> String {
    let (w, h) = p.size();
    let mut rows = vec![vec!['.'; w as usize]; h as usize];
    let mut m = b'A';
    for t in &p.tiles {
        let c = match t.block {
            b if b.crafts() => { m += 1; (m - 1) as char }
            Block::Node => 'n',
            Block::Conveyor => ['>', '^', '<', 'v'][t.rot],
            Block::Titanium => ['}', '^', '{', 'v'][t.rot],
            Block::Conduit | Block::PulseConduit => ['r', 'u', 'l', 'd'][t.rot],
            Block::Router => 'R',
            Block::LiquidRouter => 'O',
            Block::LiquidJunction => '+',
            Block::Bridge => if t.to.is_some() { 'b' } else { 'e' },
            Block::BridgeConduit | Block::PhaseConduit => if t.to.is_some() { 'c' } else { 'o' },
            Block::Phase => if t.to.is_some() { 'p' } else { 'P' },
            Block::Unloader => 'U',
            _ => '?',
        };
        for x in 0..t.block.size() { for y in 0..t.block.size() { rows[(t.y + y) as usize][(t.x + x) as usize] = c; } }
    }
    rows.iter().rev().map(|r| r.iter().collect::<String>()).collect::<Vec<_>>().join("/")
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    if a.len() < 5 {
        return eprintln!("{}", include_str!("main.rs").lines().take_while(|l| l.starts_with("//!")).map(|l| &l[3..]).collect::<Vec<_>>().join("\n"));
    }
    let k = KINDS.iter().find(|k| k.name == a[1]).expect("cryofluid, slag, oil, spores or coal");
    let num = |i: usize| a[i].parse::<i32>().unwrap();
    let n = num(2) as usize;
    let s = k.block.size();
    let boxes: Vec<(i32, i32)> = if a[0] == "box" { vec![(num(3), num(4))] } else {
        (num(3)..=num(4)).flat_map(|t| (s..=t).filter(move |h| t % h == 0 && h * h <= t).map(move |h| (t / h, h)).rev()).collect()
    };
    let mut done = 0;
    for (w, h) in boxes {
        if done > 0 && w * h > done {
            break;
        }
        let t = std::time::Instant::now();
        let (f, note) = search(k, n, w, h);
        let secs = t.elapsed().as_secs_f32();
        match f {
            None => println!("{} {n} {w}x{h} {} none [{note}] {secs:.1}s", k.name, w * h),
            Some(mut f) => {
                done = w * h;
                f.print.name = format!("{}-k{n}-{w}x{h}", k.name);
                println!("{} {n} {w}x{h} {} cost {} {} [{note}] {secs:.1}s", k.name, w * h, f.cost, draw(&f.print));
                if let Some(d) = a.get(5) {
                    std::fs::create_dir_all(d).unwrap();
                    std::fs::write(format!("{d}/{}.json", f.print.name), f.print.json()).unwrap();
                }
            }
        }
    }
}
