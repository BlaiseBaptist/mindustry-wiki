//! A chosen layout in sim2: what stands outside, the supplies tried, and the verdict.
use crate::model::*;
use crate::tiling::Tiling;
use sim2::{Block, Feed, Neighbors, Options, Place, Site, World};

/// A layout: one type per cell, one use per face.
#[derive(Clone, Debug)]
pub struct Layout {
    pub cells: Vec<Type>,
    pub faces: Vec<Face>,
}

pub fn block(t: Type) -> Option<Block> {
    Some(match t {
        Type::Inert => return None,
        Type::Belt(0, _) => Block::Conveyor,
        Type::Belt(1, _) => Block::Titanium,
        Type::Belt(..) => Block::Armored,
        Type::Plast(_) => Block::Plastanium,
        Type::Junction => Block::Junction,
        Type::End(false) | Type::Link(false, ..) | Type::LinkOut(false, _) => Block::Bridge,
        Type::End(true) | Type::Link(true, ..) | Type::LinkOut(true, _) => Block::Phase,
        Type::Sorter(false, _) => Block::Sorter,
        Type::Sorter(true, _) => Block::InvertedSorter,
        Type::Router => Block::Router,
        Type::Quarter(0, _) => Block::Distributor,
        Type::Quarter(..) => return None,
        Type::Gate(false) => Block::Overflow,
        Type::Gate(true) => Block::Underflow,
        Type::Unloader(_) => Block::Unloader,
    })
}

/// The site, and by feed whether it comes by link (30/s phase, 11/s bridge).
pub fn site(t: &Tiling, faces: &[(usize, usize)], l: &Layout, rates: [f64; 2], order: Neighbors) -> (Site, Vec<f64>) {
    let mut own: Vec<Place> = t.smelters.iter().map(|&(x, y)| Place::new(Block::Smelter, x, y, 0)).collect();
    for (c, &ty) in l.cells.iter().enumerate() {
        let Some(b) = block(ty) else { continue };
        let mut p = Place::new(b, t.cells[c].0, t.cells[c].1, 0);
        match ty {
            Type::Belt(_, d) | Type::Plast(d) => p.rot = d,
            Type::Link(_, e, _) => p.to = Some(t.cells[e]),
            Type::LinkOut(_, d) => p.to = Some((t.cells[c].0 + D4[d].0, t.cells[c].1 + D4[d].1)),
            Type::Sorter(_, i) | Type::Unloader(i) => p.item = (i < 3).then_some(i as u8),
            _ => {}
        }
        own.push(p);
    }
    match order {
        Neighbors::Placed => {}
        Neighbors::Reversed => own.reverse(),
        Neighbors::Shuffled(mut s) => {
            for i in (1..own.len()).rev() {
                s = s.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
                own.swap(i, (s >> 33) as usize % (i + 1));
            }
        }
    }
    let mut site = Site { places: own, ..Site::default() };
    let (mut backs, mut voids, mut most) = (vec![], vec![], vec![]);
    for (f, &(c, d)) in faces.iter().enumerate() {
        let far = |m: i32| (t.cells[c].0 + D4[d].0 * m, t.cells[c].1 + D4[d].1 * m);
        let back = (d + 2) % 4;
        match l.faces[f] {
            Face::None => {}
            Face::Out if matches!(l.cells[c], Type::LinkOut(_, e) if e == d) => {
                site.places.push(Place::new(block(l.cells[c]).unwrap(), far(1).0, far(1).1, 0));
                site.places.push(Place::new(Block::Titanium, far(2).0, far(2).1, d));
                voids.push(Place::new(Block::Void, far(3).0, far(3).1, 0));
            }
            Face::Out => {
                site.places.push(Place::new(Block::Titanium, far(1).0, far(1).1, d));
                voids.push(Place::new(Block::Void, far(2).0, far(2).1, 0));
            }
            u => {
                let mut at = 2;
                if let Some(i) = u.push() {
                    site.places.push(Place::new(Block::Titanium, far(1).0, far(1).1, back));
                    backs.push((site.places.len() - 1, far(2), back, i, 11.0));
                    at = 3;
                }
                for i in [COAL, SAND].into_iter().filter(|&i| u.link(i)) {
                    let b = block(l.cells[c]).unwrap();
                    let mut p = Place::new(b, far(at).0, far(at).1, back);
                    p.to = Some(t.cells[c]);
                    site.places.push(p);
                    site.grid.push(site.places.len() - 1);
                    backs.push((site.places.len() - 1, far(at + 1), back, i, if b == Block::Phase { 30.0 } else { 11.0 }));
                    at += 2;
                }
            }
        }
    }
    // Coal before sand, as tests feed them.
    backs.sort_by_key(|b| 2 - b.3);
    for (entry, (x, y), rot, item, cap) in backs {
        site.places.push(Place::new(Block::Conveyor, x, y, rot));
        site.feeds.push(Feed { entry, back: site.places.len() - 1, item: item as u8, rate: rates[item] });
        most.push(cap);
    }
    site.places.extend(voids);
    // Power where a node could bring it was checked before; here it comes straight from the grid.
    for (i, p) in site.places.iter().enumerate() {
        if matches!(p.block, Block::Smelter | Block::Phase) && !site.grid.contains(&i) {
            site.grid.push(i);
        }
    }
    (site, most)
}

/// Supplies: factors on coal and sand; infinity is all that the inlet carries.
const F: f64 = f64::INFINITY;
pub const SUPPLIES: [(f64, f64); 16] = [(F, F), (1.0, 1.0), (1.02, 1.02), (1.1, 1.1), (F, 1.0), (1.0, F), (1.2, 1.2), (1.5, 1.5),
    (1.01, 1.01), (1.05, 1.05), (3.0, 1.0), (1.0, 1.8), (1.02, 1.0), (1.0, 1.02), (1.1, 1.0), (1.0, 1.1)];

#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash, PartialOrd, Ord)]
pub enum Verdict {
    /// Coal or sand got out.
    Leak,
    /// Fewer smelters than needed made anything for 100 seconds, or none did for 50.
    Jam,
    /// Not as much silicon as asked: with no smelter to spare, one went on losing ticks.
    Slow,
    Fine,
}

pub fn run(s: &Site, most: &[f64], supply: (f64, f64), ticks: u64, need: usize) -> Verdict {
    let mut s = s.clone();
    for (f, &m) in s.feeds.iter_mut().zip(most) {
        let x = if f.item == 1 { supply.0 } else { supply.1 };
        // Never less than asked: rounding of the most must not starve a print.
        f.rate = (f.rate * x).min(m.max(f.rate));
    }
    let o = Options { exact_clock: true, power_first: true, ..Options::default() };
    let mut w = World::new(&s, &o).unwrap_or_else(|e| panic!("{e} {s:?}"));
    let mut at = (vec![], vec![]);
    let mut past: Vec<Vec<u64>> = vec![];
    for t in 0..ticks {
        if t == ticks / 2 { at = (w.idle(), w.crafts()) }
        w.tick();
        if t % 16 == 15 && w.delivered(0) + w.delivered(1) > 0 { return Verdict::Leak }
        // Every 50 seconds: too few that made anything in the last 100, or none that did in the last 50.
        if t % 3000 == 2999 {
            let now = w.crafts();
            let same = |old: &[u64]| now.iter().zip(old).filter(|(a, b)| a == b).count();
            if past.len() > 0 && same(&past[past.len() - 1]) == now.len() || past.len() > 1 && now.len() - same(&past[past.len() - 2]) < need {
                return Verdict::Jam;
            }
            past.push(now);
        }
    }
    let made: Vec<u64> = w.crafts().iter().zip(&at.1).map(|(a, b)| a - b).collect();
    if made.iter().filter(|&&n| n > 0).count() < need { return Verdict::Jam }
    if made.len() > need {
        // 40 ticks each. Two for every smelter may be under way or held up at the ends of the count.
        let asked = need as u64 * (ticks - ticks / 2) / 40;
        return if made.iter().sum::<u64>() + 2 * (made.len() as u64) < asked { Verdict::Slow } else { Verdict::Fine };
    }
    if w.idle().iter().zip(&at.0).any(|(a, b)| a > b) { return Verdict::Slow }
    Verdict::Fine
}

pub const ORDERS: [Neighbors; 4] = [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(7), Neighbors::Shuffled(12345)];

/// Whether every placement order tried fails at some supply, with power for all smelters and also with
/// any of the spare ones left without.
pub fn judge(t: &Tiling, faces: &[(usize, usize)], l: &Layout, rates: [f64; 2], tally: &mut [u64; 4]) -> bool {
    let need = (rates[1] / 1.5).round() as usize;
    // The supply that failed last comes first for the next order.
    let mut supplies = SUPPLIES;
    for (o, on) in ORDERS.into_iter().flat_map(|o| (0..1u32 << t.smelters.len()).rev().filter(|on| on.count_ones() as usize >= need).map(move |on| (o, on))) {
        let (mut s, most) = site(t, faces, l, rates, o);
        let places = &s.places;
        s.grid.retain(|&i| places[i].block != Block::Smelter || on >> t.smelters.iter().position(|&p| p == (places[i].x, places[i].y)).unwrap() & 1 == 1);
        let mut bad = None;
        // Short runs first; what is only slow there gets a long one.
        let mut slow = vec![];
        for i in 0..supplies.len() {
            let x = supplies[i];
            match run(&s, &most, x, 24000, need) {
                Verdict::Fine => {}
                Verdict::Slow => slow.push(x),
                v => { bad = Some(v); supplies.swap(0, i); break }
            }
        }
        if bad.is_none() {
            if std::env::var("TALK").is_ok() { eprintln!("long {o:?} slow at {slow:?}: {:?} {:?}", l.cells, l.faces) }
            bad = slow.into_iter().map(|x| run(&s, &most, x, 1_000_000, need)).find(|&v| v != Verdict::Fine);
        }
        match bad {
            Some(v) => {
                tally[v as usize] += 1;
                // Rare, so worth a look: neither a leak nor a standstill.
                if v == Verdict::Slow { eprintln!("slow {o:?} at {:?}: {:?} {l:?}", supplies[0], t.smelters) }
            }
            None => return false,
        }
    }
    true
}
