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
    /// Fewer smelters than needed made anything for 100 seconds.
    Jam,
    /// Not as much silicon as asked.
    Slow,
    Fine,
}

/// Runs for `ticks` and asks for `goal` silicon a second on average over the second half. Also gives what was made,
/// with two crafts a smelter on top that may be under way or held up at the ends of the count.
pub fn run(s: &Site, most: &[f64], supply: (f64, f64), ticks: u64, goal: f64) -> (Verdict, f64) {
    let need = need(goal);
    let mut s = s.clone();
    for (f, &m) in s.feeds.iter_mut().zip(most) {
        let x = if f.item == 1 { supply.0 } else { supply.1 };
        f.rate = (f.rate * x).min(m);
    }
    let o = Options { exact_clock: true, power_first: true, ..Options::default() };
    let mut w = World::new(&s, &o).unwrap_or_else(|e| panic!("{e} {s:?}"));
    let mut half = vec![];
    let mut past: Vec<Vec<u64>> = vec![];
    for t in 0..ticks {
        if t == ticks / 2 { half = w.crafts() }
        w.tick();
        if t % 16 == 15 && w.delivered(0) + w.delivered(1) > 0 { return (Verdict::Leak, 0.0) }
        // Every 50 seconds: too few smelters that made anything in the last 100.
        if t % 3000 == 2999 {
            let now = w.crafts();
            if past.len() > 1 && now.iter().zip(&past[past.len() - 2]).filter(|(a, b)| a > b).count() < need {
                return (Verdict::Jam, 0.0);
            }
            past.push(now);
        }
    }
    let made = w.crafts().iter().sum::<u64>() - half.iter().sum::<u64>() + 2 * half.len() as u64;
    let rate = made as f64 * 60.0 / (ticks - ticks / 2) as f64;
    (if rate < goal { Verdict::Slow } else { Verdict::Fine }, rate)
}

/// Smelters needed for so much silicon a second.
pub fn need(w: f64) -> usize { (w / 1.5 - 1e-9).ceil() as usize }

/// The least request looked at that needs this many smelters: just above what one less makes.
pub fn least(k: usize) -> f64 { 1.5 * (k - 1) as f64 + 0.05 }

pub const ORDERS: [Neighbors; 4] = [Neighbors::Placed, Neighbors::Reversed, Neighbors::Shuffled(7), Neighbors::Shuffled(12345)];

/// Requests tried above (k - 1) x 1.5.
pub const ABOVE: [f64; 10] = [0.05, 0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1.1, 1.3, 1.5];

/// The site for a request, with power only for the smelters in `on`.
pub fn site_for(t: &Tiling, faces: &[(usize, usize)], l: &Layout, w: f64, o: Neighbors, on: u32) -> (Site, Vec<f64>) {
    let (mut s, most) = site(t, faces, l, [2.0 * w, w], o);
    let places = &s.places;
    s.grid.retain(|&i| places[i].block != Block::Smelter || on >> t.smelters.iter().position(|&p| p == (places[i].x, places[i].y)).unwrap() & 1 == 1);
    (s, most)
}

/// Which of the requests `ABOVE` a layout serves at every supply tried, in this placement order.
pub fn serves(t: &Tiling, faces: &[(usize, usize)], l: &Layout, k: usize, o: Neighbors, on: u32, ticks: u64) -> Vec<f64> {
    ABOVE.iter().map(|a| 1.5 * (k - 1) as f64 + a).filter(|&w| {
        let (s, most) = site_for(t, faces, l, w, o, on);
        SUPPLIES.iter().all(|&x| run(&s, &most, x, ticks, w).0 == Verdict::Fine)
    }).collect()
}

/// None if every placement order tried fails for every request that needs k smelters, with power for all smelters
/// and also with any of the spare ones left without. Else the requests that the first order that doesn't serves.
pub fn judge(t: &Tiling, faces: &[(usize, usize)], l: &Layout, k: usize, tally: &mut [u64; 4]) -> Option<(Neighbors, Vec<f64>)> {
    // The supply that failed last comes first for the next order.
    let mut supplies = SUPPLIES;
    for (o, on) in ORDERS.into_iter().flat_map(|o| (0..1u32 << t.smelters.len()).rev().filter(|on| on.count_ones() as usize >= k).map(move |on| (o, on))) {
        // Supplies from the greatest request on are in the range of all of them. What leaks, or makes less than
        // the least request there, serves none.
        let (s, most) = site_for(t, faces, l, 1.5 * k as f64, o, on);
        let mut bad = None;
        for i in 0..supplies.len() {
            let mut v = run(&s, &most, supplies[i], 24000, least(k)).0;
            if v == Verdict::Slow { v = run(&s, &most, supplies[i], 200_000, least(k)).0 }
            if v != Verdict::Fine { bad = Some(v); supplies.swap(0, i); break }
        }
        if bad.is_none() {
            // Else each request by itself.
            let mut ok = serves(t, faces, l, k, o, on, 24000);
            if !ok.is_empty() { ok = serves(t, faces, l, k, o, on, 200_000) }
            if !ok.is_empty() { return Some((o, ok)) }
            bad = Some(Verdict::Fine);
        }
        tally[bad.unwrap() as usize] += 1;
    }
    None
}
