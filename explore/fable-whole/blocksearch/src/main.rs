//! blocksearch <k> <w> <h> [threads]: every print of k smelters in a w x h box with exactly four
//! other tiles: one node, one coal inlet, one sand inlet, one outlet (the least the rules allow,
//! 4k + 4 tiles). Each of the three item tiles may be any 1x1 Distribution block in any rotation
//! and setting; bridges may link to each other; an inlet may also be a phase conveyor end. Every candidate runs on explore/sim2 (Float timing):
//! 15 s, then 40 s, then the survivors 300 s each at exact supply, with coal, sand and both doubled,
//! and with reversed and shuffled neighbour orders. Prints every print that passes all of it.
use sim2::print::{Inlet, Outlet, Print};
use sim2::{Block, Neighbors, Options, Place, COAL, D4, SAND, SILICON};
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::Mutex;

#[derive(Clone, Copy, PartialEq, Debug)]
struct Kind { block: Block, rot: usize, item: Option<u8>, link: bool }

fn kinds(outlet: bool) -> Vec<Kind> {
    let mut v = vec![];
    for b in [Block::Conveyor, Block::Titanium, Block::Armored, Block::Plastanium] { for rot in 0..4 { v.push(Kind { block: b, rot, item: None, link: false }); } }
    for b in [Block::Junction, Block::Router, Block::Overflow, Block::Underflow] { v.push(Kind { block: b, rot: 0, item: None, link: false }); }
    for b in [Block::Sorter, Block::InvertedSorter] { for it in [SAND, COAL, SILICON] { v.push(Kind { block: b, rot: 0, item: Some(it), link: false }); } }
    v.push(Kind { block: Block::Bridge, rot: 0, item: None, link: false });
    v.push(Kind { block: Block::Bridge, rot: 0, item: None, link: true });
    if !outlet { v.push(Kind { block: Block::Phase, rot: 0, item: None, link: false }); }
    if outlet { for it in [None, Some(SILICON)] { v.push(Kind { block: Block::Unloader, rot: 0, item: it, link: false }); } }
    v
}

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let (k, w, h): (usize, i32, i32) = (a[1].parse().unwrap(), a[2].parse().unwrap(), a[3].parse().unwrap());
    let threads: usize = a.get(4).and_then(|s| s.parse().ok()).unwrap_or(4);
    assert_eq!((w * h) as usize, 4 * k + 4, "the box must have exactly 4k + 4 tiles");
    // smelter placements
    let mut placements: Vec<Vec<(i32, i32)>> = vec![];
    fn place(k: usize, w: i32, h: i32, from: i32, used: &mut Vec<bool>, cur: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if cur.len() == k { out.push(cur.clone()); return; }
        for p in from..w * h { let (x, y) = (p % w, p / w);
            if x + 1 >= w || y + 1 >= h { continue; }
            let cells = [p, p + 1, p + w, p + w + 1];
            if cells.iter().any(|&c| used[c as usize]) { continue; }
            for &c in &cells { used[c as usize] = true; }
            cur.push((x, y)); place(k, w, h, p + 1, used, cur, out); cur.pop();
            for &c in &cells { used[c as usize] = false; }
        }
    }
    place(k, w, h, 0, &mut vec![false; (w * h) as usize], &mut vec![], &mut placements);
    println!("k={k} {w}x{h}: {} smelter placements", placements.len());
    let (ik, ok) = (kinds(false), kinds(true));
    let tried = AtomicU64::new(0); let stage2 = AtomicU64::new(0);
    let found: Mutex<Vec<String>> = Mutex::new(vec![]);
    let jobs: Mutex<Vec<(usize, usize, [usize; 3])>> = Mutex::new(vec![]);
    let perms = [[0usize, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]];
    for pi in 0..placements.len() { for node in 0..4 { for p in perms { jobs.lock().unwrap().push((pi, node, p)); } } }
    std::thread::scope(|s| { for _ in 0..threads { s.spawn(|| loop {
        let job = jobs.lock().unwrap().pop();
        let Some((pi, node, perm)) = job else { break };
        let sm = &placements[pi];
        let inside = |x: i32, y: i32| x >= 0 && y >= 0 && x < w && y < h;
        let smelter_at = |x: i32, y: i32| sm.iter().position(|&(a, b)| x >= a && x <= a + 1 && y >= b && y <= b + 1);
        let free: Vec<(i32, i32)> = (0..w * h).map(|p| (p % w, p / w)).filter(|&(x, y)| smelter_at(x, y).is_none()).collect();
        let nodec = free[node];
        let rest: Vec<(i32, i32)> = free.iter().copied().filter(|&c| c != nodec).collect();
        let (coalc, sandc, outc) = (rest[perm[0]], rest[perm[1]], rest[perm[2]]);
        let sides = |c: (i32, i32)| -> Vec<usize> { (0..4).filter(|&d| !inside(c.0 + D4[d].0, c.1 + D4[d].1)).collect() };
        // every smelter must touch an item tile
        let touches = |c: (i32, i32), si: usize| (0..4).any(|d| smelter_at(c.0 + D4[d].0, c.1 + D4[d].1) == Some(si));
        if (0..k).any(|si| !rest.iter().any(|&c| touches(c, si))) { continue; }
        let (cs, ss, os) = (sides(coalc), sides(sandc), sides(outc));
        if cs.is_empty() || ss.is_empty() || os.is_empty() { continue; }
        let mut base: Vec<Place> = sm.iter().map(|&(x, y)| Place::new(Block::Smelter, x, y, 0)).collect();
        let mut n = Place::new(Block::Node, nodec.0, nodec.1, 0);
        n.links = Some(sm.iter().enumerate().filter(|&(si, _)| !touches(nodec, si)).map(|(_, &(x, y))| (x, y)).collect());
        let mk = |c: (i32, i32), kd: Kind, others: [((i32, i32), Kind); 2]| -> Option<Place> {
            let mut p = Place::new(kd.block, c.0, c.1, kd.rot); p.item = kd.item;
            if kd.link { let t = others.iter().find(|(o, ok)| ok.block == Block::Bridge && !ok.link && (o.0 == c.0 || o.1 == c.1) && (o.0 - c.0).abs() + (o.1 - c.1).abs() <= 4)?; p.to = Some(t.0); }
            Some(p) };
        for &ck in &ik { for &sk in &ik { for &okd in &ok {
            let (Some(cp), Some(sp), Some(op)) = (mk(coalc, ck, [(sandc, sk), (outc, okd)]), mk(sandc, sk, [(coalc, ck), (outc, okd)]), mk(outc, okd, [(coalc, ck), (sandc, sk)])) else { continue };
            for &cf in &cs { for &sf in &ss { for &of in &os {
                if cp.block.is_belt() && cp.rot == cf { continue; }
                if sp.block.is_belt() && sp.rot == sf { continue; }
                if op.block.is_belt() && op.rot != of { continue; }
                let mut tiles = base.clone(); tiles.push(cp.clone()); tiles.push(sp.clone()); tiles.push(op.clone()); tiles.push(n.clone());
                let print = Print { name: String::new(), tiles, inlets: vec![
                    Inlet { item: COAL, x: coalc.0, y: coalc.1, from: cf, rate: 1.5 * k as f64 },
                    Inlet { item: SAND, x: sandc.0, y: sandc.1, from: sf, rate: 3.0 * k as f64 }],
                    outlets: vec![Outlet { x: outc.0, y: outc.1, side: of }], nodes: vec![nodec], want: 1.5 * k as f64 };
                tried.fetch_add(1, Ordering::Relaxed);
                let opts = Options::default();
                let Ok(mut wd) = print.world(&opts) else { continue };
                for _ in 0..900 { wd.tick(); }
                if wd.delivered(SILICON) < (k as u64) * 10 || wd.delivered(SAND) + wd.delivered(COAL) > 0 { continue; }
                let d0 = wd.delivered(SILICON);
                for _ in 0..2400 { wd.tick(); }
                if wd.delivered(SILICON) - d0 + 2 < (k as u64) * 60 || wd.delivered(SAND) + wd.delivered(COAL) > 0 { continue; }
                stage2.fetch_add(1, Ordering::Relaxed);
                let mut good = true;
                'checks: for nb in [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(1), Neighbors::Shuffled(2), Neighbors::Shuffled(3)] {
                    for (cm, smul) in [(1.0, 1.0), (2.0, 1.0), (1.0, 2.0), (2.0, 2.0)] {
                        let mut p2 = print.clone(); p2.inlets[0].rate *= cm; p2.inlets[1].rate *= smul;
                        let o = Options { neighbors: nb, ..Options::default() };
                        match p2.measure(&o, 300) { Ok(r) if r.status == "ok" => {} _ => { good = false; break 'checks; } }
                    }
                }
                if good {
                    let mut rows = vec![vec!['.'; w as usize]; h as usize];
                    for t in &print.tiles { let ch = match t.block { Block::Smelter => 'S', Block::Node => 'N', _ => '?' };
                        let s = if t.block == Block::Smelter { 2 } else { 1 };
                        for dx in 0..s { for dy in 0..s { rows[(h - 1 - t.y - dy) as usize][(t.x + dx) as usize] = ch; } } }
                    let pic: Vec<String> = rows.iter().map(|r| r.iter().collect()).collect();
                    let desc = format!("FOUND k={k} {w}x{h} cost {}\n  {}\n  coal inlet {:?} from side {cf}: {:?}\n  sand inlet {:?} from side {sf}: {:?}\n  outlet {:?} side {of}: {:?}\n  node {:?}\n{}",
                        print.cost(), pic.join("\n  "), coalc, ck, sandc, sk, outc, okd, nodec, print.json());
                    println!("{desc}");
                    found.lock().unwrap().push(desc);
                }
            } } }
        } } }
    }); } });
    println!("DONE k={k} {w}x{h}: {} candidates simulated, {} passed 55 s, {} pass every check", tried.load(Ordering::Relaxed), stage2.load(Ordering::Relaxed), found.lock().unwrap().len());
}
