//! Pieces as prints for sim2, with what takes the silicon outside.
use crate::piece::*;
use sim2::print::{Inlet, Outlet, Print};
use sim2::{Block, Place, COAL, SAND};

pub fn node_links(p: &Print) -> usize {
    p.tiles.iter().filter_map(|t| t.links.as_ref()).map(|l| l.len()).sum()
}

/// The print of a box that stands alone, its lower left tile at 0, 0.
pub fn export(s: &Shape, p: &Piece, name: &str) -> Print {
    let plan = p.plan(s);
    let mut out = Print { name: name.into(), want: 1.5 * s.smelters.len() as f64, ..Print::default() };
    let at = |i: usize| (s.cells[i].x, s.cells[i].y);
    for &(x, y) in &s.smelters { out.tiles.push(Place::new(Block::Smelter, x, y, 0)); }
    for (i, &kind) in p.kind.iter().enumerate() {
        let (x, y) = at(i);
        let block = match kind {
            Kind::Empty => continue,
            Kind::End(_) | Kind::Relay(_) | Kind::Out | Kind::Pass(_) => Block::Phase,
            Kind::Lift(_) => Block::Unloader,
            Kind::Node => Block::Node,
        };
        let mut t = Place::new(block, x, y, 0);
        match kind {
            Kind::Relay(_) => t.to = Some(at(p.lanes.iter().find(|l| l.edge == i).unwrap().to.unwrap().0)),
            Kind::Out => {
                // Outlets get their target outside in `outside`.
                let (to, _) = plan.out[i].unwrap();
                match to { Some(j) => t.to = Some(at(j)), None => out.outlets.push(Outlet { x, y, side: plan.out[i].unwrap().1 }) }
            }
            Kind::Pass(_) => t.to = Some((x, s.h)),
            Kind::Lift(1) => t.item = Some(SAND),
            Kind::Lift(2) => t.item = Some(COAL),
            // The later of two nodes names their link: its list clears what earlier ones made.
            Kind::Node => t.links = Some(plan.links[i].iter().filter(|l| l.0 || p.kind[l.1] != Kind::Node || l.1 < i)
                .map(|&(smelter, j)| if smelter { s.smelters[j] } else { at(j) }).collect()),
            _ => {}
        }
        out.tiles.push(t);
    }
    for item in [COAL, SAND] {
        let lanes: Vec<&Lane> = p.lanes.iter().filter(|l| l.item == item as u8 && !l.inner).collect();
        for l in lanes {
            let c = &s.cells[l.edge];
            let from = (0..4).rev().find(|&d| c.near[d] == Near::Outside).unwrap();
            out.inlets.push(Inlet { item, x: c.x, y: c.y, from, rate: 0.0 });
        }
    }
    rates(&mut out);
    let (l, _) = plan.ends.unwrap();
    out.nodes = vec![at(l)];
    out
}

/// P10: all inlets of an item are full (30/s) but one.
pub fn rates(p: &mut Print) {
    let k = p.smelters() as f64;
    for item in [COAL, SAND] {
        let mut left = k * if item == COAL { 1.5 } else { 3.0 };
        for i in p.inlets.iter_mut().filter(|i| i.item == item) {
            i.rate = left.min(30.0);
            left -= i.rate;
        }
    }
}

/// Links every outlet to an outside phase conveyor that hands on to titanium belts. The outlets of `p` are moved to
/// those belts; `p.tiles` stay as they are but for the link.
pub fn outside(p: &Print) -> Print {
    let mut q = p.clone();
    q.outlets.clear();
    let mut used: Vec<(i32, i32)> = vec![];
    let step = |(x, y): (i32, i32), d: usize, n: i32| (x + D4[d].0 * n, y + D4[d].1 * n);
    for o in &p.outlets {
        let mut done = false;
        // Three belts if they fit, else one below: enough for 11 items/s.
        'level: for (wide, far) in [(true, 5), (true, 8), (true, 11), (false, 5), (false, 8), (false, 11)] {
            let end = step((o.x, o.y), o.side, far);
            let dirs: Vec<usize> = if wide { vec![o.side, (o.side + 1) % 4, (o.side + 3) % 4] } else { vec![o.side] };
            let mut need = vec![end];
            for &d in &dirs { need.push(step(end, d, 1)); need.push(step(end, d, 2)); }
            // Nothing else may touch these.
            for n in &need { for d in 0..4 { let t = step(*n, d, 1); if used.contains(&t) || used.contains(n) { continue 'level; } } }
            q.tiles.iter_mut().find(|t| (t.x, t.y) == (o.x, o.y)).unwrap().to = Some(end);
            q.outside.push(Place::new(Block::Phase, end.0, end.1, 0));
            for &d in &dirs {
                let b = step(end, d, 1);
                q.outside.push(Place::new(Block::Titanium, b.0, b.1, d));
                q.outlets.push(Outlet { x: b.0, y: b.1, side: d });
            }
            used.extend(need);
            done = true;
            break;
        }
        assert!(done, "no room outside for the outlet at {},{}", o.x, o.y);
    }
    q
}

/// What a piece asks of the one below it: what stands over its top row, the tiles in the lowest row that pass its
/// supply on or take its silicon, and how much silicon.
#[allow(clippy::type_complexity)]
pub fn above(p: &Print) -> (Vec<Over>, Vec<((i32, i32), Kind)>, Vec<(i32, f64)>) {
    let (w, _) = p.size();
    let over = (0..w).map(|x| {
        let t = p.tiles.iter().find(|t| t.y == 0 && (t.x..t.x + t.block.size()).contains(&x));
        match t {
            None => Over::Inert,
            Some(t) => match t.block {
                Block::Smelter => Over::Smelter,
                Block::Unloader => Over::Lift,
                Block::Phase if p.outlets.iter().any(|o| (o.x, o.y) == (x, 0)) => Over::Out(true),
                Block::Phase if p.inlets.iter().any(|i| (i.x, i.y) == (x, 0)) => if t.to.is_some() { Over::Relay } else { Over::End },
                // A silicon start that links up or sideways, or an inner relay.
                Block::Phase => if t.to.is_some() { Over::Relay } else { Over::End },
                _ => Over::Inert,
            },
        }
    }).collect();
    let mut fixed: Vec<((i32, i32), Kind)> = p.inlets.iter().map(|i| ((i.x, 0), Kind::Pass(i.item))).collect();
    let n = p.outlets.len() as f64;
    fixed.extend(p.outlets.iter().map(|o| ((o.x, 0), Kind::Out)));
    (over, fixed, p.outlets.iter().map(|o| (o.x, 1.5 * p.smelters() as f64 / n)).collect())
}
