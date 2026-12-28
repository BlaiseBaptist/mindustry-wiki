//! The relaxation: average flows of coal, sand and silicon through a print with a given tiling. README.md has
//! the reason for every row. Flows are in thousandths of an item a second.
use crate::geo::{Geo, Side, Side::*};
use crate::lp::Lp;

pub const COAL: usize = 0;
pub const SAND: usize = 1;
pub const SIL: usize = 2;

// Capacities, a thousandth above what the source allows (rounding costs a craft tick in 2.8 million).
pub const BELT: i64 = 12012; // 5 ticks for 0.4 tiles at 0.0801
pub const PLAST: i64 = 40040; // 10 items in 15 ticks
pub const JUNCTION: i64 = 13861; // 6 items in 26 ticks, each direction
pub const BRIDGE: i64 = 11363; // 14 items in 74 ticks
pub const PHASE: i64 = 30030; // one item in 2 ticks
pub const FAST: i64 = 60060; // one item a tick
pub const SLOW: i64 = 7508; // router into router, sorter or gate: 8 ticks
pub const UNLOADER: i64 = 11011; // 60/11 ticks

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
pub enum Ty {
    Node, Belt(u8), Load(u8), Stack(u8), Junction, Gate, Router, Dist(usize), Unloader,
    /// unlinked ends
    PhaseEnd, BridgeEnd,
    Phase(usize), Bridge(usize),
}
use Ty::*;
pub const CLASSES: usize = 11;
impl Ty {
    pub fn class(self) -> usize {
        match self { Node => 0, Belt(_) => 1, Load(_) | Stack(_) => 2, Junction => 3, Gate => 4, Router => 5, Dist(_) => 6, Unloader => 7, PhaseEnd | BridgeEnd => 8, Phase(_) => 9, Bridge(_) => 10 }
    }
}

pub struct Model {
    pub lp: Lp,
    /// per cell: type and its column
    pub ty: Vec<Vec<(Ty, usize)>>,
    /// per item (coal, sand) and cell: the column that says "this is the inlet", if the cell is on the edge
    pub port: [Vec<Option<usize>>; 2],
    /// exactly one node, more than one
    pub count: [usize; 2],
    /// what an item does at a gate: [item][cell][straight, sideways] flows
    pub gate: Vec<Vec<[Vec<usize>; 2]>>,
    /// what an unloader takes: [item][cell]
    pub pull: Vec<Vec<Vec<usize>>>,
    /// silicon out of the box: [cell][side]
    pub outs: Vec<[Vec<usize>; 4]>,
    /// other sets of columns of which at most one is 1
    pub extra: Vec<Vec<usize>>,
    /// with `pure`: per cell, the columns "its store carries only this item"
    pub only: Vec<Option<[usize; 3]>>,
    /// the column that says that a smelter runs, for each
    pub on: Vec<usize>,
}

/// Direction from a to b in one line, with the distance.
pub fn toward(a: (i32, i32), b: (i32, i32)) -> Option<(u8, i32)> {
    let (x, y) = (b.0 - a.0, b.1 - a.1);
    match () {
        _ if x > 0 && y == 0 => Some((0, x)),
        _ if x == 0 && y > 0 => Some((1, y)),
        _ if x < 0 && y == 0 => Some((2, -x)),
        _ if x == 0 && y < 0 => Some((3, -y)),
        _ => None,
    }
}

type V = Vec<(usize, i64)>;

/// `w`: the request in thousandths of silicon a second. Each smelter has a speed from 0 to 1, together theta * w.
/// `k`: how many smelters have to run at all, at any speed. An idle one still holds items, and unloaders may empty it.
/// A print that serves more than w fits as well (all flows scaled down), so w = 1500 (k - 1) stands for every request above it.
///
/// `pure`: 1: assume that a block that holds items (and each direction of a junction) only ever carries one item; false below
/// full speed. 2: assume only that it doesn't carry both coal and sand. 0: neither.
pub fn build(g: &Geo, k: usize, w: i64, pure: u8) -> Model {
    let n = g.free.len();
    let all_smelters = g.smelters.len();
    let mut lp = Lp::default();
    // more than 1 tells the search which choice has more room
    let theta = lp.col(std::env::var("CAP").ok().and_then(|s| s.parse().ok()).unwrap_or(1), "theta".into());
    let back = |d: usize| (d + 2) % 4;
    // what the whole print takes in: no edge carries more of an item
    let whole = [w, 2 * w, w];

    // types
    let dist: Vec<usize> = (0..g.squares.len()).map(|q| lp.col(1, format!("dist{q}"))).collect();
    let mut ty: Vec<Vec<(Ty, usize)>> = vec![];
    for c in 0..n {
        let mut v = vec![];
        let mut add = |lp: &mut Lp, t: Ty| { let z = lp.col(1, format!("{c}:{t:?}")); v.push((t, z)); };
        add(&mut lp, Node);
        for r in 0..4u8 { add(&mut lp, Belt(r)); }
        for r in 0..4u8 {
            // plastanium comes in lines of at least two
            if matches!(g.side[c][r as usize], Free(_)) { add(&mut lp, Load(r)); }
            if (0..4).any(|d| d != r as usize && matches!(g.side[c][d], Free(_))) { add(&mut lp, Stack(r)); }
        }
        for t in [Junction, Gate, Router, Unloader] { add(&mut lp, t); }
        add(&mut lp, PhaseEnd);
        if (0..n).any(|b| toward(g.free[c], g.free[b]).is_some_and(|t| t.1 <= 4)) { add(&mut lp, BridgeEnd); }
        for b in 0..n {
            if let Some((_, l)) = toward(g.free[c], g.free[b]) {
                if l <= 12 { add(&mut lp, Phase(b)); }
                if l <= 4 { add(&mut lp, Bridge(b)); }
            }
        }
        for (q, s) in g.squares.iter().enumerate() { if s.contains(&c) { v.push((Dist(q), dist[q])); } }
        ty.push(v);
    }
    // sum of a coefficient over the types of c
    let sum = |c: usize, f: &dyn Fn(Ty) -> i64| -> V { ty[c].iter().map(|&(t, z)| (z, f(t))).filter(|t| t.1 != 0).collect() };
    let neg = |v: V| -> V { v.into_iter().map(|(c, a)| (c, -a)).collect() };
    let cat = |a: &V, b: V| -> V { let mut a = a.clone(); a.extend(b); a };
    let dir = |c: usize, b: usize| toward(g.free[c], g.free[b]).unwrap().0 as usize;

    for c in 0..n { let v = sum(c, &|_| 1); lp.eq(v, 1); }

    // flows per item and cell; index by the direction in which the item moves
    let none = || vec![vec![[None::<usize>; 4]; n]; 3];
    let (mut si, mut so, mut ju, mut pu) = (none(), none(), none(), none());
    // gates: [item][cell][in][gates passed before][0 straight, 1 left, 2 right]
    let mut ga = vec![vec![[[[None::<usize>; 3]; 2]; 4]; n]; 3];
    let from = |c: usize, d: usize| g.side[c][back(d)];
    for i in 0..3 {
        let gives = |s: Side| match s { Free(_) => true, Smelter(_) => i == SIL, Out => false };
        let takes = |s: Side| match s { Free(_) => true, Smelter(_) => i != SIL, Out => i == SIL };
        for c in 0..n {
            for d in 0..4 {
                let src = if matches!(from(c, d), Smelter(_)) { 1500 } else { whole[i] };
                if gives(from(c, d)) { si[i][c][d] = Some(lp.col(src, format!("in{i} {c} {d}"))); }
                if takes(g.side[c][d]) { so[i][c][d] = Some(lp.col(whole[i], format!("out{i} {c} {d}"))); }
                if gives(from(c, d)) && takes(g.side[c][d]) { ju[i][c][d] = Some(lp.col(src.min(JUNCTION), format!("jun{i} {c} {d}"))); }
                // what an unloader takes out of a smelter or a plastanium tile
                if !matches!(from(c, d), Out) { pu[i][c][d] = Some(lp.col(whole[i].min(UNLOADER), format!("pull{i} {c} {d}"))); }
                for m in 0..2 {
                    if !gives(from(c, d)) || m == 1 && !matches!(from(c, d), Free(_)) { continue; }
                    for (t, e) in [0, 1, 3].into_iter().enumerate() {
                        if takes(g.side[c][(d + e) % 4]) { ga[i][c][d][m][t] = Some(lp.col(src, format!("gate{i} {c} {d} {m} {t}"))); }
                    }
                }
            }
        }
    }
    let one = |x: Option<usize>, a: i64| -> V { x.map(|c| (c, a)).into_iter().collect() };
    let all3 = |v: &Vec<Vec<[Option<usize>; 4]>>, c: usize, d: usize| -> V { (0..3).filter_map(|i| v[i][c][d]).map(|x| (x, 1)).collect() };
    let gin = |i: usize, c: usize, d: usize, m: usize| -> V { ga[i][c][d][m].iter().flatten().map(|&x| (x, 1)).collect() };
    let gout = |i: usize, c: usize, e: usize, m: usize| -> V { [0usize, 3, 1].into_iter().enumerate().filter_map(|(t, b)| ga[i][c][(e + b) % 4][m][t]).map(|x| (x, 1)).collect() };

    // links
    let mut li: Vec<Vec<(usize, usize, bool, [usize; 3])>> = vec![vec![]; n]; // into b: (from c, column of the type, phase, flows)
    let mut lo: Vec<Vec<(usize, usize, bool, [usize; 3])>> = vec![vec![]; n];
    for c in 0..n {
        for &(t, z) in &ty[c] {
            let (b, phase) = match t { Phase(b) => (b, true), Bridge(b) => (b, false), _ => continue };
            let cap = if phase { PHASE } else { BRIDGE };
            let f: [usize; 3] = std::array::from_fn(|i| lp.col(whole[i].min(cap), format!("link{i} {c} {b} {phase}")));
            let all: V = f.iter().map(|&x| (x, 1)).collect();
            lp.le(cat(&all, vec![(z, -cap)]), 0);
            let kind = sum(b, &|t| match t { PhaseEnd | Phase(_) if phase => cap, BridgeEnd | Bridge(_) if !phase => cap, _ => 0 });
            lp.le(cat(&all, neg(kind)), 0);
            li[b].push((c, z, phase, f));
            lo[c].push((b, z, phase, f));
        }
    }

    // inlets
    let edge = |c: usize| g.side[c].contains(&Out);
    let need = [w, 2 * w];
    let port: [Vec<Option<usize>>; 2] = std::array::from_fn(|i| (0..n).map(|c| edge(c).then(|| lp.col(1, format!("port{i} {c}")))).collect());
    let inj: [Vec<Option<usize>>; 2] = std::array::from_fn(|i| (0..n).map(|c| edge(c).then(|| lp.col(need[i], format!("inj{i} {c}")))).collect());
    let big = [need[0] > 11000, need[1] > 11000];
    for i in 0..2 {
        let v = port[i].iter().flatten().map(|&p| (p, 1)).collect();
        lp.le(v, 1);
        for c in 0..n {
            let Some(p) = port[i][c] else { continue };
            lp.le(vec![(inj[i][c].unwrap(), 1), (p, -need[i])], 0);
            // above 11 a second the inlet is a phase conveyor
            let v = sum(c, &|t| match t { Phase(_) | PhaseEnd => 1, Unloader | Node => 0, Belt(r) if matches!(g.side[c][r as usize], Out) => 0, _ => !big[i] as i64 });
            lp.le(cat(&vec![(p, 1)], neg(v)), 0);
        }
    }
    // distributors: flows between its four cells through its middle
    let mut dup: Vec<Vec<(usize, i64)>> = vec![vec![]; 3 * n]; // terms of the store balance (in minus out)
    for (q, s) in g.squares.iter().enumerate() {
        let (mut up, mut tot) = (vec![], vec![]);
        for i in 0..3 {
            let mut mid = vec![];
            for &c in s {
                let (a, b) = (lp.col(whole[i], format!("dup{i} {q} {c}")), lp.col(whole[i], format!("ddown{i} {q} {c}")));
                dup[3 * c + i].extend([(a, -1), (b, 1)]);
                mid.extend([(a, 1), (b, -1)]);
                up.push((a, 1));
            }
            lp.eq(mid, 0);
        }
        up.push((dist[q], -FAST));
        lp.le(up, 0);
        for &c in s { for d in 0..4 { tot.extend(all3(&si, c, d)); } }
        let mut others: V = s.iter().flat_map(|&c| sum(c, &|t| match t { Dist(p) if p == q => 0, _ => 4 * FAST })).collect();
        others.push((dist[q], FAST));
        lp.le(cat(&tot, neg(others)), 0);
    }

    let mut leaky: Vec<Vec<usize>> = vec![];
    let small = !(big[0] && big[1]);
    for c in 0..n {
        // the four sides
        for d in 0..4 {
            let accepts = |t: Ty| match t {
                Belt(r) => if r as usize != back(d) { BELT } else { 0 },
                Load(r) => if r as usize != back(d) { PLAST } else { 0 },
                Stack(r) => if r as usize != back(d) && matches!(from(c, d), Free(_)) { PLAST } else { 0 },
                Router | Dist(_) => FAST,
                Phase(b) => if dir(c, b) != back(d) { PHASE } else { 0 },
                Bridge(b) => if dir(c, b) != back(d) { BRIDGE } else { 0 },
                _ => 0,
            };
            let ins = all3(&si, c, d);
            if !ins.is_empty() {
                lp.le(cat(&ins, neg(sum(c, &accepts))), 0);
                for i in 0..3 { if let Some(x) = si[i][c][d] {
                    let w = if matches!(from(c, d), Smelter(_)) { 1500 } else { whole[i] };
                    lp.le(cat(&vec![(x, 1)], neg(sum(c, &|t| accepts(t).min(w)))), 0);
                } }
                if let Free(b) = from(c, d) {
                    // a plastanium tile that isn't at the start takes only from plastanium
                    let v = cat(&sum(c, &|t| if matches!(t, Stack(_)) { 0 } else { accepts(t) }), sum(b, &|t| match t { Load(r) | Stack(r) if r as usize == d => PLAST, _ => 0 }));
                    lp.le(cat(&ins, neg(v)), 0);
                }
            }
            let offers = |t: Ty| match t {
                Belt(r) => if r as usize == d { BELT } else { 0 },
                Load(r) => if r as usize == d { PLAST } else { 0 },
                Stack(r) => if r as usize != back(d) { PLAST } else { 0 },
                Router | Dist(_) | PhaseEnd | BridgeEnd => FAST,
                Unloader => UNLOADER,
                // only for an inlet below 11 a second: nothing else gets into their store
                Junction | Gate if small && edge(c) => FAST,
                _ => 0,
            };
            let outs = all3(&so, c, d);
            if !outs.is_empty() {
                lp.le(cat(&outs, neg(sum(c, &offers))), 0);
                for i in 0..3 { if let Some(x) = so[i][c][d] { lp.le(cat(&vec![(x, 1)], neg(sum(c, &|t| offers(t).min(whole[i])))), 0); } }
                // the start of a plastanium line hands on to plastanium only
                let next = if let Free(b) = g.side[c][d] { sum(b, &|t| if matches!(t, Stack(_) ) { PLAST } else { 0 }) } else { vec![] };
                lp.le(cat(&outs, neg(cat(&sum(c, &|t| if matches!(t, Load(_)) { 0 } else { offers(t) }), next))), 0);
                // an end gives nothing to the side a link comes from
                let inc: V = li[c].iter().filter(|l| dir(c, l.0) == d).map(|l| (l.1, FAST)).collect();
                if !inc.is_empty() {
                    // one row for each: at most one of them counts if two came from this side
                    for l in &inc { lp.le(cat(&cat(&outs, vec![*l]), neg(sum(c, &|t| if matches!(t, PhaseEnd | BridgeEnd) { 0 } else { offers(t) }))), FAST); }
                }
                if g.side[c][d] == Out {
                    // one conveyor stands outside
                    lp.le(outs.clone(), BELT);
                }
            }
            let v: V = (0..3).filter_map(|i| ju[i][c][d]).map(|x| (x, 1)).collect();
            if !v.is_empty() { lp.le(cat(&v, neg(sum(c, &|t| if t == Junction { JUNCTION } else { 0 }))), 0); }
            for i in 0..3 {
                if let Some(x) = ju[i][c][d] {
                    let w = if matches!(from(c, d), Smelter(_)) { 1500 } else { whole[i].min(JUNCTION) };
                    lp.le(cat(&vec![(x, 1)], neg(sum(c, &|t| if t == Junction { w } else { 0 }))), 0);
                }
                let v = cat(&gin(i, c, d, 0), gin(i, c, d, 1));
                let w = if matches!(from(c, d), Smelter(_)) { 1500 } else { whole[i] };
                if !v.is_empty() { lp.le(cat(&v, neg(sum(c, &|t| if t == Gate { w } else { 0 }))), 0); }
                let v = cat(&gout(i, c, d, 0), gout(i, c, d, 1));
                if !v.is_empty() { lp.le(cat(&v, neg(sum(c, &|t| if t == Gate { whole[i] } else { 0 }))), 0); }
            }
            if g.side[c][d] == Out {
                let v: V = [ju[SIL][c][d]].into_iter().flatten().map(|x| (x, 1)).chain(gout(SIL, c, d, 0)).chain(gout(SIL, c, d, 1)).collect();
                if !v.is_empty() { lp.le(v, BELT); }
            }
        }
        // the store
        let mut total: V = vec![];
        for i in 0..3 {
            let mut v: V = dup[3 * c + i].clone();
            for d in 0..4 {
                v.extend(one(si[i][c][d], 1));
                v.extend(one(pu[i][c][d], 1));
                v.extend(one(so[i][c][d], -1));
                if let Free(b) = g.side[c][d] { v.extend(one(pu[i][b][d], -1)); }
                total.extend(one(si[i][c][d], 1));
                total.extend(one(pu[i][c][d], 1));
            }
            for l in &li[c] { v.push((l.3[i], 1)); total.push((l.3[i], 1)); }
            for l in &lo[c] { v.push((l.3[i], -1)); }
            if i < 2 { if let Some(x) = inj[i][c] { v.push((x, 1)); total.push((x, 1)); } }
            lp.eq(v, 0);
        }
        // An inlet below 11 a second may be any block; what a sorter, gate or junction takes in then is counted at
        // the store as well, which hands it on as a router would. That allows more.
        lp.le(cat(&total, neg(sum(c, &|t| match t {
            Node => 0, Belt(_) => BELT, Load(_) | Stack(_) => PLAST, Junction | Gate => if small && edge(c) { FAST } else { 0 }, Router | Dist(_) | PhaseEnd | BridgeEnd => FAST,
            Unloader => UNLOADER, Phase(_) => PHASE, Bridge(_) => BRIDGE,
        }))), 0);
        let pull: V = (0..4).flat_map(|d| all3(&pu, c, d)).collect();
        lp.le(cat(&pull, neg(sum(c, &|t| if t == Unloader { UNLOADER } else { 0 }))), 0);
        for d in 0..4 {
            for i in 0..3 { if let Some(x) = pu[i][c][d] {
                if let Smelter(_) = from(c, d) { if i == SIL { lp.le(vec![(x, 1), (ty[c].iter().find(|t| t.0 == Unloader).unwrap().1, -1500)], 0); } }
            } }
            if let Free(b) = from(c, d) { lp.le(cat(&all3(&pu, c, d), neg(sum(b, &|t| if matches!(t, Stack(_)) { UNLOADER } else { 0 }))), 0); }
        }
        // a router waits 8 ticks before it hands an item to a router, sorter or gate
        let mut slow: V = vec![];
        for d in 0..4 {
            let Free(b) = g.side[c][d] else { continue };
            let w = lp.col(FAST, format!("slow {c} {d}"));
            slow.push((w, 1));
            let mut v = all3(&so, c, d);
            v.push((w, -1));
            v.extend(neg(sum(c, &|t| match t { Router | Dist(_) => 0, Belt(r) => if r as usize == d { BELT } else { 0 }, Load(r) => if r as usize == d { PLAST } else { 0 },
                Stack(r) => if r as usize != back(d) { PLAST } else { 0 }, PhaseEnd | BridgeEnd => FAST, Unloader => UNLOADER, Junction | Gate if small && edge(c) => FAST, _ => 0 })));
            v.extend(neg(sum(b, &|t| if matches!(t, Router | Dist(_) | Gate) { 0 } else { FAST })));
            lp.le(v, 0);
        }
        if !slow.is_empty() { lp.le(cat(&slow, neg(sum(c, &|t| if matches!(t, Router | Dist(_)) { SLOW } else { 0 }))), 0); }

        // between free cells c -> b
        for e in 0..4 {
            let Free(b) = g.side[c][e] else { continue };
            for i in 0..3 {
                let l0 = cat(&one(so[i][c][e], 1), one(ju[i][c][e], 1));
                let (l1, l2) = (gout(i, c, e, 0), gout(i, c, e, 1));
                let hold = cat(&one(si[i][b][e], 1), one(ju[i][b][e], 1));
                let (g0, g1) = (gin(i, b, e, 0), gin(i, b, e, 1));
                lp.eq(cat(&cat(&cat(&l0, l1.clone()), l2), neg(cat(&cat(&hold, g0.clone()), g1.clone()))), 0);
                lp.le(cat(&g0, neg(l0)), 0);
                lp.le(cat(&g1, neg(l1)), 0);
            }
        }
    }

    // Each outer side of a tile serves one inlet or one outlet: the supply or the conveyor stands there (apart in Blocks.bend).
    if std::env::var("FACES").map_or(true, |s| s != "0") {
        for c in 0..n {
            let sides = (0..4).filter(|&d| g.side[c][d] == Out).count() as i64;
            if sides == 0 { continue; }
            let ports: V = (0..2).filter_map(|i| port[i][c]).map(|p| (p, 1)).collect();
            lp.le(ports.clone(), sides);
            let mut v: V = ports.iter().map(|&(p, _)| (p, BELT)).collect();
            for d in 0..4 { if g.side[c][d] == Out {
                v.extend([so[SIL][c][d], ju[SIL][c][d]].into_iter().flatten().map(|x| (x, 1)));
                v.extend(gout(SIL, c, d, 0));
                v.extend(gout(SIL, c, d, 1));
            } }
            lp.le(v, sides * BELT);
        }
    }

    // Assumption (LEAK=1): a block that holds coal or sand and has an outlet hands some of it to the outlet sooner or later.
    if std::env::var("LEAK").is_ok_and(|s| s != "0") {
        let exit: Vec<Option<usize>> = (0..n).map(|c| edge(c).then(|| lp.col(1, format!("exit {c}")))).collect();
        for c in 0..n {
            let Some(e) = exit[c] else { continue };
            for d in 0..4 { if g.side[c][d] == Out { if let Some(x) = so[SIL][c][d] { lp.le(vec![(x, 1), (e, -BELT)], 0); } } }
            // the blocks that share its store: a distributor's other tiles, if it is one
            let mut same: Vec<(usize, Option<usize>)> = vec![(c, None)];
            for (q, s) in g.squares.iter().enumerate() { if s.contains(&c) { same.extend(s.iter().filter(|&&b| b != c).map(|&b| (b, Some(q)))); } }
            for (b, q) in same { for i in [COAL, SAND] {
                let mut v: V = vec![];
                for d in 0..4 { v.extend(one(si[i][b][d], 1)); v.extend(one(pu[i][b][d], 1)); }
                for l in &li[b] { v.push((l.3[i], 1)); }
                if let Some(x) = inj[i][b] { v.push((x, 1)); }
                v.push((e, FAST));
                let mut rhs = FAST;
                // what a sorter, gate or junction that is an inlet passes on isn't held
                if small { v.extend(neg(sum(b, &|t| if matches!(t, Junction | Gate) { FAST } else { 0 }))); }
                if let Some(q) = q { v.push((dist[q], FAST)); rhs += FAST; }
                lp.le(v, rhs);
            } }
            let no = lp.col(1, format!("no exit {c}"));
            lp.eq(vec![(e, 1), (no, 1)], 1);
            leaky.push(vec![e, no]);
        }
    }

    // smelters
    let mut lights: Vec<V> = vec![];
    // the speed of each, and whether it runs at all (theta if all have to)
    let speed: Vec<usize> = (0..all_smelters).map(|s| if w == 1500 * all_smelters as i64 { theta } else { lp.col(1, format!("speed {s}")) }).collect();
    let on: Vec<usize> = (0..all_smelters).map(|s| if all_smelters == k { theta } else { lp.col(1, format!("on {s}")) }).collect();
    if w < 1500 * all_smelters as i64 {
        let mut v: V = speed.iter().map(|&s| (s, 1500)).collect();
        v.push((theta, -w));
        lp.eq(v, 0);
        for s in 0..all_smelters { lp.le(vec![(speed[s], 1), (on[s], -1)], 0); }
    }
    if all_smelters > k { let mut v: V = on.iter().map(|&s| (s, -1)).collect(); v.push((theta, k as i64)); lp.le(v, 0); }
    for s in 0..all_smelters {
        let mut bal: [V; 3] = std::array::from_fn(|i| vec![(speed[s], -[1500, 3000, 1500][i])]);
        let mut lit: V = vec![(on[s], -1)];
        let mut used: [V; 2] = [vec![(speed[s], -1500)], vec![(speed[s], -3000)]];
        for c in 0..n {
            for d in 0..4 {
                if g.side[c][d] == Smelter(s) {
                    for i in [COAL, SAND] {
                        bal[i].extend(cat(&cat(&one(so[i][c][d], 1), one(ju[i][c][d], 1)), cat(&gout(i, c, d, 0), gout(i, c, d, 1))));
                        bal[i].extend(one(pu[i][c][back(d)], -1));
                    }
                    let e = back(d);
                    bal[SIL].extend(cat(&cat(&one(si[SIL][c][e], 1), one(ju[SIL][c][e], 1)), gin(SIL, c, e, 0)));
                    bal[SIL].extend(one(pu[SIL][c][e], 1));
                    // What this smelter uses up itself is at most its need, over any contact (what an unloader
                    // takes on from it may be more).
                    for i in [COAL, SAND] {
                        let need = [1500, 3000][i];
                        let y = lp.col(need, format!("use{i} {s} {c}"));
                        used[i].push((y, 1));
                        let flow = cat(&cat(&one(so[i][c][d], 1), one(ju[i][c][d], 1)), cat(&gout(i, c, d, 0), gout(i, c, d, 1)));
                        lp.le(cat(&neg(flow), vec![(y, 1)]), 0);
                        let gives = sum(c, &|t| match t {
                            Belt(r) => (r as usize == d) as i64, Stack(r) => (r as usize != back(d)) as i64,
                            Junction | Gate | Router | Dist(_) | Unloader | PhaseEnd | BridgeEnd => 1, _ => 0 });
                        lp.le(cat(&vec![(y, 1)], gives.iter().map(|&(z, _)| (z, -need)).collect()), 0);
                    }
                    let node = ty[c][0].1;
                    lit.push((node, 1));
                }
            }
        }
        for b in bal { lp.eq(b, 0); }
        for u in used { lp.eq(u, 0); }
        lights.push(lit);
    }
    // power: a laser from a node in range, or touching one
    let mut lasers: Vec<V> = vec![vec![]; n];
    let consumers: Vec<((i32, i32), i32, V, i64)> = lights.into_iter().enumerate().map(|(s, v)| (g.smelters[s], 2, v, 0))
        .chain((0..n).map(|c| {
            // a linked phase conveyor
            let mut v: V = vec![(theta, -1)];
            v.extend(neg(sum(c, &|t| matches!(t, Phase(_)) as i64)));
            for d in 0..4 { if let Free(b) = g.side[c][d] { v.push((ty[b][0].1, 1)); } }
            (g.free[c], 1, v, -1)
        })).collect();
    for (p, size, mut v, rhs) in consumers {
        for c in 0..n {
            if g.free[c] == p || !g.laser(c, p, size) { continue; }
            let x = lp.col(1, format!("laser {c} {p:?}"));
            lp.le(vec![(x, 1), (ty[c][0].1, -1)], 0);
            lasers[c].push((x, 1));
            v.push((x, 1));
        }
        lp.le(neg(v), -rhs);
    }
    let mut all: V = vec![(theta, 1)];
    for c in 0..n {
        all.extend(lasers[c].clone());
        all.push((ty[c][0].1, -10));
        lp.le(cat(&lasers[c], vec![(ty[c][0].1, -10)]), 0);
    }
    lp.le(all, 0);
    let mut extra: Vec<Vec<usize>> = leaky;
    let mut only = vec![None; n];
    if pure > 0 {
        let kinds = if pure == 1 { 3 } else { 2 };
        let share = |lp: &mut Lp, name: String, flows: [Vec<V>; 3], extra: &mut Vec<Vec<usize>>| {
            if flows.iter().take(kinds).filter(|f| f.iter().any(|v| !v.is_empty())).count() < 2 { return; }
            let w: Vec<usize> = (0..kinds).map(|i| lp.col(1, format!("only{i} {name}"))).collect();
            lp.le(w.iter().map(|&x| (x, 1)).collect(), 1);
            for (i, f) in flows.into_iter().take(kinds).enumerate() { for v in f { if !v.is_empty() {
                let most = v.iter().map(|x| lp.ub[x.0]).max().unwrap().max(1).min(whole[i]);
                // several flows into one store: all of the item that the print takes in at most
                let most = if v.len() > 1 { whole[i] } else { most };
                lp.le(cat(&v, vec![(w[i], -most)]), 0);
            } } }
            extra.push(w);
        };
        for c in 0..n {
            let mut f: [Vec<V>; 3] = Default::default();
            for i in 0..3 {
                for d in 0..4 { f[i].push(one(si[i][c][d], 1)); }
                for l in &li[c] { f[i].push(vec![(l.3[i], 1)]); }
                for l in &lo[c] { f[i].push(vec![(l.3[i], 1)]); }
                if i < 2 { if let Some(x) = inj[i][c] { if big[i] { f[i].push(vec![(x, 1)]); } } }
            }
            let before = extra.len();
            share(&mut lp, format!("{c}"), f, &mut extra);
            if extra.len() > before { only[c] = Some([extra[before][0], extra[before][1], if kinds == 3 { extra[before][2] } else { usize::MAX }]); }
            for d in 0..4 { share(&mut lp, format!("{c} lane {d}"), std::array::from_fn(|i| vec![one(ju[i][c][d], 1)]), &mut extra); }
        }
    }

    // exactly one node, or more
    let count = [lp.col(1, "one node".into()), lp.col(1, "more nodes".into())];
    lp.eq(count.iter().map(|&c| (c, 1)).collect(), 1);
    let nodes: V = (0..n).map(|c| (ty[c][0].1, 1)).collect();
    lp.le(cat(&nodes, vec![(count[0], -1), (count[1], -(n as i64)), (theta, n as i64)]), n as i64);
    lp.le(cat(&neg(nodes), vec![(count[0], 1), (count[1], 2), (theta, 2)]), 2);

    // Without loss: a block nothing gets into, or that hands on to nothing, may as well be a gate, which can do more.
    for c in 0..n {
        for phase in [true, false] {
            let mut v = sum(c, &|t| (t == if phase { PhaseEnd } else { BridgeEnd }) as i64);
            if v.is_empty() { continue; }
            v.extend(li[c].iter().filter(|l| l.2 == phase).map(|l| (l.1, -1)));
            v.extend(port.iter().filter_map(|p| p[c]).map(|p| (p, -1)));
            v.push((theta, 1));
            lp.le(v, 1);
        }
        for &(b, z, phase, _) in &lo[c] {
            let mut v = neg(sum(b, &|t| match t { PhaseEnd | Phase(_) => phase, BridgeEnd | Bridge(_) => !phase, _ => false } as i64));
            v.extend([(z, 1), (theta, 1)]);
            lp.le(v, 1);
        }
        for d in 0..2 { if let Free(b) = g.side[c][d] {
            let at = |c: usize, r: usize| ty[c].iter().find(|t| t.0 == Belt(r as u8)).unwrap().1;
            lp.le(vec![(at(c, d), 1), (at(b, back(d)), 1), (theta, 1)], 2);
        } }
    }
    let gate = (0..3).map(|i| (0..n).map(|c| {
        let of = |t: &[usize]| (0..4).flat_map(|d| (0..2).flat_map(move |m| t.iter().map(move |&t| (d, m, t)))).filter_map(|(d, m, t)| ga[i][c][d][m][t]).collect();
        [of(&[0]), of(&[1, 2])]
    }).collect()).collect();
    let pull = (0..3).map(|i| (0..n).map(|c| pu[i][c].iter().flatten().copied().collect()).collect()).collect();
    let outs = (0..n).map(|c| std::array::from_fn(|d| if g.side[c][d] != Out { vec![] } else {
        [so[SIL][c][d], ju[SIL][c][d]].into_iter().flatten().chain(gout(SIL, c, d, 0).into_iter().chain(gout(SIL, c, d, 1)).map(|x| x.0)).collect()
    })).collect();
    Model { lp, ty, port, count, extra, gate, pull, outs, only, on }
}

