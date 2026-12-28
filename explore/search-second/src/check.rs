//! Tests of the exclusions themselves. A known print must pass every cut and every run; and a layout that
//! runs in sim2 must never be one that the cuts exclude.
use crate::model::*;
use crate::tiling::Tiling;
use crate::trial::*;
use sim2::{print::Print, Block};

/// Set: requests just above what one smelter less makes, instead of full speed.
pub static LOW: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);
fn asked(k: usize) -> [f64; 2] {
    let w = if LOW.load(std::sync::atomic::Ordering::Relaxed) { least(k) } else { 1.5 * k as f64 };
    [2.0 * w, w]
}

/// How many smelters of each print read count as not needed.
pub static SPARE: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

/// A print of the JSON format as a layout of this program.
pub fn read(path: &str) -> Result<(Model, Sets, Layout, [f64; 2]), String> {
    let text = std::fs::read_to_string(path).map_err(|e| e.to_string())?;
    let json = sim2::json::Json::parse(&text)?;
    let mut p = Print::parse(&text)?;
    // Belts drawn outside only show where a port is.
    let drawn: Vec<(i32, i32)> = json.get("tiles").and_then(|t| t.arr()).unwrap_or(&[]).iter()
        .filter(|t| t.get("outside").is_some())
        .map(|t| ["x", "y"].map(|k| t.get(k).and_then(|v| v.num()).unwrap() as i32).into()).collect();
    p.tiles.retain(|t| !drawn.contains(&(t.x, t.y)));
    let (x0, y0) = (p.tiles.iter().map(|t| t.x).min().unwrap(), p.tiles.iter().map(|t| t.y).min().unwrap());
    let size = |b: Block| if b == Block::Smelter { 2 } else { 1 };
    let (w, h) = (p.tiles.iter().map(|t| t.x + size(t.block)).max().unwrap() - x0, p.tiles.iter().map(|t| t.y + size(t.block)).max().unwrap() - y0);
    let mut sm: Vec<_> = p.tiles.iter().filter(|t| t.block == Block::Smelter).map(|t| (t.x - x0, t.y - y0)).collect();
    sm.sort();
    let mut cells = vec![];
    for x in 0..w {
        for y in 0..h {
            if !sm.iter().any(|&(a, b)| (a..a + 2).contains(&x) && (b..b + 2).contains(&y)) { cells.push((x, y)) }
        }
    }
    // Fewer than are there: how the print serves a smaller request.
    let k = sm.len() - SPARE.load(std::sync::atomic::Ordering::Relaxed);
    let t = Tiling { w, h, smelters: sm, cells };
    let rates = asked(k);
    let m = Model::new(t, rates, false, ALL_RULES);
    let cell = |x: i32, y: i32| m.t.cells.iter().position(|&c| c == (x - x0, y - y0));
    let mut l = Layout { cells: vec![Type::Inert; m.t.cells.len()], faces: vec![Face::None; m.faces.len()] };
    for t in p.tiles.iter().filter(|t| t.block != Block::Smelter && t.block != Block::Node) {
        let c = cell(t.x, t.y).unwrap();
        let i = t.item.map_or(3, |i| i as usize);
        let link = |p: bool| match t.to {
            Some((a, b)) => cell(a, b).map(|e| Type::Link(p, e, D4.iter().position(|d| *d == ((a - t.x).signum(), (b - t.y).signum())).unwrap())),
            None => Some(Type::End(p)),
        };
        l.cells[c] = match t.block {
            Block::Conveyor => Type::Belt(0, t.rot),
            Block::Titanium => Type::Belt(1, t.rot),
            Block::Armored => Type::Belt(2, t.rot),
            Block::Plastanium => Type::Plast(t.rot),
            Block::Junction => Type::Junction,
            Block::Bridge => link(false).ok_or("a bridge links out of the print")?,
            Block::Phase => link(true).ok_or("a phase conveyor links out of the print")?,
            Block::Sorter => Type::Sorter(false, i),
            Block::InvertedSorter => Type::Sorter(true, i),
            Block::Router => Type::Router,
            Block::Overflow => Type::Gate(false),
            Block::Underflow => Type::Gate(true),
            Block::Unloader => Type::Unloader(i),
            b => return Err(format!("{} not read", b.name())),
        };
    }
    let face = |x: i32, y: i32, d: usize| cell(x, y).and_then(|c| m.faces.iter().position(|&f| f == (c, d)));
    let sides = ["east", "north", "west", "south"];
    // The ports as drawn: from print.ports if there, else the inlets, which then stand on the edge.
    let ports = json.get("print").and_then(|p| p.get("ports")).and_then(|p| p.arr()).or(json.get("inlets").and_then(|p| p.arr())).unwrap_or(&[]);
    for q in ports {
        let g = |k: &str| q.get(k).and_then(|v| v.num()).unwrap() as i32;
        let item = if q.get("item").and_then(|v| v.str()) == Some("coal") { COAL } else { SAND };
        let d = sides.iter().position(|s| Some(*s) == q.get("from").and_then(|v| v.str())).unwrap();
        let f = face(g("x"), g("y"), d).or(face(g("x") - D4[d].0, g("y") - D4[d].1, d)).ok_or("an inlet that isn't on the edge")?;
        let ends = matches!(l.cells[m.faces[f].0], Type::End(_));
        l.faces[f] = if ends { Face::Link(item) } else { Face::Push(item) };
    }
    for o in &p.outlets {
        let (a, b) = D4[o.side];
        let f = face(o.x, o.y, o.side).or(face(o.x - a, o.y - b, o.side)).ok_or("an outlet that isn't on the edge")?;
        l.faces[f] = Face::Out;
    }
    let sets = Sets {
        cells: l.cells.iter().enumerate().map(|(c, t)| 1u128 << m.types[c].iter().position(|u| u == t).unwrap()).collect(),
        faces: l.faces.iter().enumerate().map(|(f, t)| 1u16 << m.uses[f].iter().position(|u| u == t).unwrap()).collect(),
    };
    Ok((m, sets, l, rates))
}

pub fn print(path: &str) -> String {
    match read(path) {
        Err(e) => format!("not read: {e}"),
        Ok((m, s, l, rates)) => {
            let mut runs = vec![];
            for o in ORDERS {
                let (site, most) = site(&m.t, &m.faces, &l, rates, o);
                let bad: Vec<String> = SUPPLIES.iter().map(|&x| (x, run(&site, &most, x, 200_000, rates[1]).0)).filter(|(_, v)| *v != Verdict::Fine).map(|(x, v)| format!("{x:?} {v:?}")).collect();
                runs.push(if bad.is_empty() { "fine".into() } else { bad.join(" ") });
            }
            format!("cuts: {:?}; runs by placement order: {}", m.excludes(&s), runs.join(" | "))
        }
    }
}

/// Random layouts near a print or in a box: those the cuts exclude (other than for a useless block) must
/// not run. Returns how many were tried, excluded, and wrongly excluded.
pub fn random(w: i32, h: i32, k: usize, count: usize, seed: u64, secs: u64) -> (u64, u64, u64) {
    let all: Vec<_> = crate::tiling::all(w, h, count).into_iter().map(|t| Model::new(t, asked(k), false, ALL_RULES)).collect();
    let start = std::time::Instant::now();
    let mut s = seed;
    let mut rnd = |n: usize| { s = s.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407); (s >> 33) as usize % n };
    let mut out = (0, 0, 0);
    while start.elapsed().as_secs() < secs {
        let m = &all[rnd(all.len())];
        let n = m.t.cells.len();
        let mut l = Layout { cells: (0..n).map(|c| m.types[c][rnd(m.types[c].len())]).collect(), faces: vec![Face::None; m.faces.len()] };
        // More of what works: instant blocks and unloaders.
        for c in 0..n {
            if rnd(3) > 0 { l.cells[c] = [Type::Sorter(rnd(2) == 0, rnd(4)), Type::Gate(rnd(2) == 0), Type::Unloader(rnd(4)), Type::Belt(1, rnd(4)), Type::Inert, Type::Sorter(rnd(2) == 0, rnd(3))][rnd(6)] }
            if matches!(l.cells[c], Type::Quarter(..) | Type::Link(..)) { l.cells[c] = Type::Router }
        }
        for f in 0..m.faces.len() {
            if l.cells[m.faces[f].0] != Type::Inert && rnd(3) == 0 { l.faces[f] = Face::Out }
        }
        for item in [COAL, SAND] {
            let f = rnd(m.faces.len());
            if l.faces[f].push().is_some() || l.faces[f].link(COAL) { continue }
            l.faces[f] = if matches!(l.cells[m.faces[f].0], Type::End(_)) { Face::Link(item) } else { Face::Push(item) };
        }
        let one = |i: usize| l.faces.iter().filter(|f| f.brings(i)).count() == 1;
        if !one(COAL) || !one(SAND) || l.faces.iter().enumerate().any(|(f, u)| *u != Face::None && l.cells[m.faces[f].0] == Type::Inert) { continue }
        let Some(cells) = l.cells.iter().enumerate().map(|(c, t)| m.types[c].iter().position(|u| u == t).map(|i| 1u128 << i)).collect::<Option<Vec<_>>>() else { continue };
        let Some(faces) = l.faces.iter().enumerate().map(|(f, t)| m.uses[f].iter().position(|u| u == t).map(|i| 1u16 << i)).collect::<Option<Vec<_>>>() else { continue };
        let sets = Sets { cells, faces };
        out.0 += 1;
        let Some(why) = m.excludes(&sets) else { continue };
        if matches!(why, Reason::Idle(_) | Reason::Dry(_)) { continue }
        out.1 += 1;
        let (site, most) = site(&m.t, &m.faces, &l, asked(k), sim2::Neighbors::Placed);
        // Running at any one supply would do for a counterexample of starved, stuck and flow.
        if [(1.0, 1.0), (f64::INFINITY, f64::INFINITY)].iter().all(|&x| run(&site, &most, x, 24000, asked(k)[1]).0 == Verdict::Fine) {
            out.2 += 1;
            println!("WRONG {why:?}: {:?} {l:?}", m.t);
        }
    }
    out
}

/// Changes a known print at random. Every change that still runs at some supply must pass the cuts (a useless
/// block or outlet aside) and becomes the next start with some chance. Returns runs that worked, how many
/// of these pass, ones with useless blocks, wrongly excluded ones, and ones that stop without the
/// useless blocks.
pub fn mutate(path: &str, seed: u64, secs: u64) -> (u64, usize, u64, u64, u64) {
    let (m, _, first, rates) = read(path).unwrap();
    let start = std::time::Instant::now();
    let mut s = seed;
    let mut rnd = |n: usize| { s = s.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407); (s >> 33) as usize % n };
    let mut out = (0, 0, 0, 0, 0);
    let mut seen = std::collections::HashSet::new();
    let mut l = first.clone();
    while start.elapsed().as_secs() < secs {
        if rnd(60) == 0 { l = first.clone() }
        let mut n = l.clone();
        for _ in 0..1 + rnd(3) {
            if rnd(3) > 0 {
                let c = rnd(n.cells.len());
                n.cells[c] = m.types[c][rnd(m.types[c].len())];
            } else {
                let (f, g) = (rnd(n.faces.len()), rnd(n.faces.len()));
                match rnd(3) {
                    0 => n.faces.swap(f, g),
                    1 => if matches!(n.faces[f], Face::None | Face::Out) { n.faces[f] = Face::Out },
                    _ => if n.faces[f] == Face::Out { n.faces[f] = Face::None },
                }
            }
        }
        // Keep to what the rules allow.
        let ends = |c: usize| match n.cells[c] { Type::End(p) | Type::Link(p, ..) => Some(p), _ => None };
        let ok = n.cells.iter().enumerate().all(|(c, t)| match *t {
            Type::Quarter(..) => false,
            Type::Link(p, e, _) => ends(e) == Some(p) && !matches!(n.cells[e], Type::Link(_, b, _) if b == c),
            _ => true,
        }) && n.faces.iter().enumerate().all(|(f, u)| {
            let c = m.faces[f].0;
            *u == Face::None || n.cells[c] != Type::Inert && [SAND, COAL].iter().all(|&i| !u.link(i) || ends(c).is_some_and(|p| p || m.link_ok(i)))
        });
        if !ok || !seen.insert(format!("{n:?}")) { continue }
        let (site, most) = site(&m.t, &m.faces, &n, rates, sim2::Neighbors::Placed);
        // Full supply is part of the range every print must pass, and what the rule on leaks speaks of.
        if [(f64::INFINITY, f64::INFINITY), (1.0, 1.0)].iter().any(|&x| run(&site, &most, x, 24000, rates[1]).0 != Verdict::Fine) { continue }
        out.0 += 1;
        l = n.clone();
        let sets = Sets {
            cells: n.cells.iter().enumerate().map(|(c, t)| 1u128 << m.types[c].iter().position(|u| u == t).unwrap()).collect(),
            faces: n.faces.iter().enumerate().map(|(f, t)| 1u16 << m.uses[f].iter().position(|u| u == t).unwrap()).collect(),
        };
        match m.excludes(&sets) {
            None => {
                out.1 += 1;
            }
            Some(Reason::Idle(_) | Reason::Dry(_)) => {
                out.2 += 1;
                // The search looks at the print without its useless blocks and outlets instead: that must run too.
                let (mut n, mut q) = (n.clone(), sets.clone());
                loop {
                    match m.excludes(&q) {
                        Some(Reason::Idle(c)) => {
                            n.cells[c] = Type::Inert;
                            q.cells[c] = 1;
                            for f in (0..n.faces.len()).filter(|&f| m.faces[f].0 == c) {
                                n.faces[f] = Face::None;
                                q.faces[f] = 1;
                            }
                        }
                        Some(Reason::Dry(f)) => { n.faces[f] = Face::None; q.faces[f] = 1 }
                        Some(why) => { out.3 += 1; println!("WRONG without useless blocks {why:?}: {:?} {n:?}", m.t); break }
                        None => {
                            let (site, most) = trial_site(&m, &n, rates);
                            if [(f64::INFINITY, f64::INFINITY), (1.0, 1.0)].iter().any(|&x| run(&site, &most, x, 24000, rates[1]).0 != Verdict::Fine) {
                                out.4 += 1;
                                if out.4 < 3 { println!("stops without its useless blocks: {:?} {:?} now {n:?}", m.t, l) }
                            }
                            break;
                        }
                    }
                }
            }
            Some(why) => {
                out.3 += 1;
                if out.3 < 3 { println!("WRONG {why:?}: {:?} {n:?}", m.t) }
            }
        }
    }
    out
}

fn trial_site(m: &Model, l: &Layout, rates: [f64; 2]) -> (sim2::Site, Vec<f64>) {
    site(&m.t, &m.faces, l, rates, sim2::Neighbors::Placed)
}

/// What a widened reason rules out must fail one by one too. Returns layouts drawn and wrong ones.
pub fn members(path: &str, seed: u64, secs: u64) -> (u64, u64) {
    let (m, one, ..) = read(path).unwrap();
    let start = std::time::Instant::now();
    let mut s = seed;
    let mut rnd = |n: usize| { s = s.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407); (s >> 33) as usize % n };
    let mut out = (0, 0);
    while start.elapsed().as_secs() < secs {
        let mut q = one.clone();
        for _ in 0..1 + rnd(4) {
            let c = rnd(q.cells.len());
            q.cells[c] = 1 << rnd(m.types[c].len());
        }
        let Some(why) = m.excludes(&q) else { continue };
        let mut order: Vec<usize> = (0..q.cells.len() + q.faces.len()).collect();
        (1..order.len()).rev().for_each(|i| order.swap(i, rnd(i + 1)));
        let wide = m.widen(&q, why, &order);
        for _ in 0..200 {
            let mut pick = |v: u128| { let b: Vec<usize> = bits(v).collect(); b[rnd(b.len())] };
            let r = Sets { cells: wide.cells.iter().map(|&v| 1 << pick(v)).collect(), faces: wide.faces.iter().map(|&v| 1 << pick(v as u128)).collect() };
            let mut r = r;
            // Keep one inlet each, where the sets leave room for it.
            for item in [COAL, SAND] {
                let brings = |f: usize, v: u16| bits(v as u128).any(|u| m.uses[f][u].brings(item));
                let at: Vec<usize> = (0..r.faces.len()).filter(|&f| brings(f, r.faces[f])).collect();
                if at.len() > 1 {
                    let keep = at[rnd(at.len())];
                    at.iter().filter(|&&f| f != keep && wide.faces[f] & 1 == 1).for_each(|&f| r.faces[f] = 1);
                }
            }
            let n = |item| r.faces.iter().enumerate().filter(|(f, &v)| bits(v as u128).any(|u| m.uses[*f][u].brings(item))).count();
            if n(COAL) != 1 || n(SAND) != 1 { continue }
            out.0 += 1;
            if m.fails(&r, None, m.all()).is_none() { out.1 += 1; if out.1 < 3 { println!("WRONG member of {why:?}") } }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    /// One smelter at 2,0 in a 7x2 box: sand by the belt at 1,0, silicon out along 1,1 and 0,1. Coal as given.
    fn coal(cells: &[((i32, i32), Type)], inlet: ((i32, i32), usize, Face)) {
        let t = crate::tiling::Tiling { w: 7, h: 2, smelters: vec![(2, 0)], cells: vec![(0, 0), (0, 1), (1, 0), (1, 1), (4, 0), (4, 1), (5, 0), (5, 1), (6, 0), (6, 1)] };
        let m = Model::new(t, [3.0, 1.5], false, ALL_RULES);
        let at = |p: (i32, i32)| m.t.cells.iter().position(|&c| c == p).unwrap();
        let mut l = Layout { cells: vec![Type::Inert; 10], faces: vec![Face::None; m.faces.len()] };
        for &(p, t) in [((1, 0), Type::Belt(1, 0)), ((1, 1), Type::Belt(1, 2)), ((0, 1), Type::Belt(1, 2))].iter().chain(cells) {
            l.cells[at(p)] = match t { Type::Link(p, _, d) => Type::Link(p, at((4, 0)), d), t => t };
        }
        for (p, d, u) in [((1, 0), 3, Face::Push(SAND)), ((0, 1), 2, Face::Out), inlet] {
            l.faces[m.faces.iter().position(|&f| f == (at(p), d)).unwrap()] = u;
        }
        let s = Sets {
            cells: l.cells.iter().enumerate().map(|(c, t)| 1u128 << m.types[c].iter().position(|u| u == t).unwrap()).collect(),
            faces: l.faces.iter().enumerate().map(|(f, t)| 1u16 << m.uses[f].iter().position(|u| u == t).unwrap()).collect(),
        };
        assert_eq!(m.excludes(&s), None);
        let (site, most) = site(&m.t, &m.faces, &l, [3.0, 1.5], sim2::Neighbors::Placed);
        for x in [(1.0, 1.0), (f64::INFINITY, f64::INFINITY)] {
            assert_eq!(run(&site, &most, x, 200_000, 1.5).0, Verdict::Fine, "{x:?}");
        }
    }
    #[test]
    fn unloader_empties_plastanium() {
        coal(&[((4, 0), Type::Unloader(COAL)), ((5, 0), Type::Plast(2)), ((6, 0), Type::Plast(2))], ((6, 0), 0, Face::Push(COAL)));
    }
    #[test]
    fn inlet_is_a_bridge_end() {
        coal(&[((4, 0), Type::End(false))], ((4, 0), 3, Face::Link(COAL)));
    }
    #[test]
    fn inlet_is_a_linked_phase_conveyor() {
        coal(&[((4, 0), Type::End(true)), ((6, 0), Type::Link(true, 0, 2))], ((6, 0), 0, Face::Link(COAL)));
    }
    /// A plain belt filled from the side takes just what two smelters use, so the gate behind it never leaks.
    #[test]
    fn plain_belt_holds_coal_back() {
        let t = crate::tiling::Tiling { w: 4, h: 3, smelters: vec![(0, 0), (2, 1)], cells: vec![(0, 2), (1, 2), (2, 0), (3, 0)] };
        let m = Model::new(t, [6.0, 3.0], false, ALL_RULES);
        let l = Layout { cells: vec![Type::Gate(false), Type::Unloader(3), Type::Belt(0, 0), Type::Gate(true)], faces: vec![Face::Push(0), Face::None, Face::None, Face::Push(1), Face::Out, Face::None] };
        let s = Sets {
            cells: l.cells.iter().enumerate().map(|(c, t)| 1u128 << m.types[c].iter().position(|u| u == t).unwrap()).collect(),
            faces: l.faces.iter().enumerate().map(|(f, t)| 1u16 << m.uses[f].iter().position(|u| u == t).unwrap()).collect(),
        };
        assert_eq!(m.excludes(&s), None);
    }
    /// The belt at 3,1 is always full of sand, so the gate at 3,0 never gets to put coal on it, which would leak.
    #[test]
    fn full_belt_keeps_coal_out() {
        let t = crate::tiling::Tiling { w: 9, h: 2, smelters: vec![(0, 0), (4, 0), (7, 0)], cells: vec![(2, 0), (2, 1), (3, 0), (3, 1), (6, 0), (6, 1)] };
        let m = Model::new(t, [9.0, 4.5], false, ALL_RULES);
        let l = Layout { cells: vec![Type::Sorter(false, 0), Type::Sorter(true, 1), Type::Gate(false), Type::Belt(1, 2), Type::Unloader(3), Type::Sorter(false, 2)], faces: vec![Face::Push(1), Face::Out, Face::Push(0), Face::None, Face::None, Face::Out] };
        let s = Sets {
            cells: l.cells.iter().enumerate().map(|(c, t)| 1u128 << m.types[c].iter().position(|u| u == t).unwrap()).collect(),
            faces: l.faces.iter().enumerate().map(|(f, t)| 1u16 << m.uses[f].iter().position(|u| u == t).unwrap()).collect(),
        };
        for o in ORDERS {
            let (site, most) = site(&m.t, &m.faces, &l, [9.0, 4.5], o);
            let v: Vec<Verdict> = SUPPLIES.iter().map(|&x| run(&site, &most, x, 24000, 4.5).0).collect();
            println!("{o:?} {v:?}");
        }
        assert_eq!(m.excludes(&s), None);
    }
}
