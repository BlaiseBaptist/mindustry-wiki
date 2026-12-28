//! A second reading of the conditions in README.md, for whole boxes and without cuts: used only to test the
//! automaton. It shares the drawing (`Step`) with model.rs and nothing else.
use crate::model::{Cell, Cfg, Step};

const D: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

pub struct Box_<'a> { pub w: usize, pub h: usize, pub cells: &'a [Vec<Step>] }

impl Box_<'_> {
    fn at(&self, x: i32, y: i32) -> Option<Cell> { if x < 0 || y < 0 || x >= self.w as i32 || y >= self.h as i32 { None } else { Some(self.cells[x as usize][y as usize].cell) } }
    fn id(&self, x: i32, y: i32) -> usize { x as usize * self.h + y as usize }
}

/// Which smelters can be fed and can deliver, for the first choice of links that serves the most; power is left out.
pub fn served(b: &Box_, c: &Cfg) -> Option<Vec<bool>> {
    let c = Cfg { laser: false, ..c.clone() };
    MASK.with(|m| m.borrow_mut().clear());
    score(b, &c)?;
    MASK.with(|m| m.borrow().iter().max_by_key(|v| v.iter().filter(|x| **x).count()).cloned())
}
thread_local! { static MASK: std::cell::RefCell<Vec<Vec<bool>>> = const { std::cell::RefCell::new(vec![]) }; static KEEP: std::cell::Cell<bool> = const { std::cell::Cell::new(false) }; }
pub fn keep(on: bool) { KEEP.with(|k| k.set(on)); }

/// Is there a choice of link targets with which every condition holds?
pub fn works(b: &Box_, c: &Cfg) -> bool { score(b, c).is_some_and(|(s, k)| s == 3 * k) }

/// None: a rule about single tiles is broken. Else the most smelter needs (of 3 each) met, and the smelters.
pub fn score(b: &Box_, c: &Cfg) -> Option<(usize, usize)> {
    let plain: Vec<Vec<Step>>;
    let b = if c.open { plain = b.cells.iter().map(|v| v.iter().map(|s| Step { cell: match s.cell { Cell::Out(..) => Cell::Mover, Cell::OutU(_) => Cell::Unloader, Cell::OutE(_) => Cell::End, x => x }, ..*s }).collect()).collect(); &Box_ { cells: &plain, ..*b } } else { b };
    let (w, h) = (b.w as i32, b.h as i32);
    let pos: Vec<(i32, i32)> = (0..w).flat_map(|x| (0..h).map(move |y| (x, y))).collect();
    // smelters: which one covers a cell
    let mut own = vec![99usize; pos.len()];
    let mut ns = 0;
    for &(x, y) in &pos { if b.at(x, y) == Some(Cell::Smelter) {
        for (i, j) in [(0, 0), (1, 0), (0, 1), (1, 1)] {
            let (p, q) = (x + i, y + j);
            if p >= w || q >= h || own[b.id(p, q)] != 99 || (i, j) != (0, 0) && b.at(p, q) != Some(Cell::Part) { return None; }
            own[b.id(p, q)] = ns;
        }
        ns += 1;
    } }
    if pos.iter().any(|&(x, y)| b.at(x, y) == Some(Cell::Part) && own[b.id(x, y)] == 99) { return None; }
    // power
    let nodes: Vec<(i32, i32)> = pos.iter().copied().filter(|&(x, y)| b.at(x, y) == Some(Cell::Inert)).collect();
    if nodes.len() < c.nodes as usize { return None; }
    if c.laser { for &(x, y) in &pos { if b.at(x, y) == Some(Cell::Smelter) && !nodes.iter().any(|n| x - n.0 <= 6 && n.0 - (x + 1) <= 6) { return None; } } }
    // inlets
    let mut count = [0u8; 2];
    for &(x, y) in &pos {
        let s = b.cells[x as usize][y as usize];
        let open: Vec<usize> = (0..4).filter(|&d| b.at(x + D[d].0, y + D[d].1).is_none()).collect();
        let phase = matches!(s.cell, Cell::End | Cell::Start(_));
        for (i, on) in [s.coal, s.sand].into_iter().enumerate() { if on {
            count[i] += 1;
            if open.is_empty() || c.big[i] && !phase || !matches!(s.cell, Cell::Mover | Cell::End | Cell::Start(_) | Cell::Out(..)) { return None; }
        } }
        match s.cell {
            Cell::Mover => if s.coal && s.sand && open.len() < 2 { return None; },
            Cell::Out(d, a, e, _) => {
                if !open.contains(&(d as usize)) { return None; }
                // some way to give each inlet its own side, none of them the outlet's
                let may = |m: u8| -> Vec<usize> { open.iter().copied().filter(|&o| if m == 0 { o % 2 != d as usize % 2 } else { o == (d as usize + 2) % 4 }).collect() };
                let (p, q) = (may(a), may(e));
                if s.coal && p.is_empty() || s.sand && q.is_empty() { return None; }
                if s.coal && s.sand && !p.iter().any(|x| q.iter().any(|y| x != y)) { return None; }
            }
            Cell::OutU(d) | Cell::OutE(d) => if !open.contains(&(d as usize)) { return None; },
            _ => {}
        }
    }
    if count[0] > c.inlets[0] || count[1] > c.inlets[1] { return None; }
    // links
    let starts: Vec<((i32, i32), usize)> = pos.iter().filter_map(|&(x, y)| if let Some(Cell::Start(d)) = b.at(x, y) { Some(((x, y), d as usize)) } else { None }).collect();
    let opts: Vec<Vec<(i32, i32)>> = starts.iter().map(|&((x, y), d)| (1..=if c.range == 0 { 99 } else { c.range as i32 }).map(|n| (x + D[d].0 * n, y + D[d].1 * n)).take_while(|&(p, q)| b.at(p, q).is_some()).filter(|&(p, q)| matches!(b.at(p, q), Some(Cell::End | Cell::Start(_) | Cell::OutE(_)))).collect()).collect();
    if opts.iter().any(|o| o.is_empty()) { return None; }
    let mut best = None;
    let mut pick = vec![0usize; starts.len()];
    loop {
        let to: Vec<(i32, i32)> = pick.iter().zip(&opts).map(|(&i, o)| o[i]).collect();
        let mutual = (0..starts.len()).any(|i| (0..starts.len()).any(|j| to[i] == starts[j].0 && to[j] == starts[i].0));
        if !mutual { if let Some(n) = flows(b, &pos, &own, ns, &starts, &to, c.open) { best = best.max(Some((n, ns))); if n == 3 * ns { return best; } } }
        let mut i = 0;
        loop { if i == pick.len() { return best; } pick[i] += 1; if pick[i] < opts[i].len() { break; } pick[i] = 0; i += 1; }
    }
}

fn flows(b: &Box_, pos: &[(i32, i32)], own: &[usize], ns: usize, starts: &[((i32, i32), usize)], to: &[(i32, i32)], open: bool) -> Option<usize> {
    let target = |p: (i32, i32)| starts.iter().position(|s| s.0 == p).map(|i| to[i]);
    // does an end hand out on side d?
    let free = |p: (i32, i32), d: usize| !starts.iter().zip(to).any(|(s, t)| *t == p && (s.1 + 2) % 4 == d);
    // an end that no link and no inlet reaches is not one; every linked tile needs a target, which `opts` gave
    for &(x, y) in pos { let s = b.cells[x as usize][y as usize]; if matches!(s.cell, Cell::End | Cell::OutE(_)) && !s.coal && !s.sand && !to.contains(&(x, y)) { return None; } }
    // may item i go from the block at p over side d into the next one?
    let give = |p: (i32, i32), d: usize, i: usize| -> bool {
        let q = (p.0 + D[d].0, p.1 + D[d].1);
        let (Some(a), Some(z)) = (b.at(p.0, p.1), b.at(q.0, q.1)) else { return false };
        let side = |o: u8| (d as u8 + 4 - o) % 4; // 0: towards the outlet
        let out = match a {
            Cell::Inert | Cell::Start(_) => false,
            Cell::Smelter | Cell::Part => i == 2 || z == Cell::Unloader,
            Cell::Mover | Cell::Unloader => true,
            Cell::End => free(p, d),
            Cell::Out(o, ..) => i < 2 && side(o) % 2 == 1,
            Cell::OutU(_) => i == 2,
            Cell::OutE(_) => i == 2 && free(p, d),
        };
        let from = |o: u8| (d as u8 + 2 + 4 - o) % 4; // side of z it comes in by: 0 the outlet's
        let into = match z {
            Cell::Inert | Cell::End | Cell::OutE(_) => false,
            Cell::Smelter | Cell::Part => i < 2,
            Cell::Mover => true,
            Cell::Start(l) => l as usize != (d + 2) % 4,
            Cell::Unloader => matches!(a, Cell::Smelter | Cell::Part | Cell::Mover),
            Cell::OutU(_) => i == 2 && matches!(a, Cell::Smelter | Cell::Part | Cell::Mover),
            Cell::Out(o, m, n, s) => { let f = from(o); if i < 2 { let m = [m, n][i]; if m == 0 { f % 2 == 1 } else { f == 2 } } else { f == 2 && s != 1 || f % 2 == 1 && s != 0 } }
        };
        out && into
    };
    let nx = |p: (i32, i32), i: usize| -> Vec<(i32, i32)> {
        let mut v: Vec<(i32, i32)> = (0..4).filter(|&d| give(p, d, i)).map(|d| (p.0 + D[d].0, p.1 + D[d].1)).collect();
        if let Some(t) = target(p) { if i == 2 || !matches!(b.at(t.0, t.1), Some(Cell::OutE(_))) { v.push(t); } }
        v
    };
    let mut met = 0;
    let mut each = vec![0; ns];
    for i in 0..2 {
        let mut got = vec![false; pos.len()];
        let mut todo: Vec<(i32, i32)> = pos.iter().copied().filter(|&(x, y)| { let s = b.cells[x as usize][y as usize]; [s.coal, s.sand][i] }).collect();
        while let Some(p) = todo.pop() {
            if got[b.id(p.0, p.1)] { continue; }
            let o = own[b.id(p.0, p.1)];
            let body: Vec<(i32, i32)> = if o == 99 { vec![p] } else { pos.iter().copied().filter(|&(x, y)| own[b.id(x, y)] == o).collect() };
            for p in body { got[b.id(p.0, p.1)] = true; todo.extend(nx(p, i)); }
        }
        for s in 0..ns { if (0..pos.len()).any(|j| own[j] == s && got[j]) { met += 1; each[s] += 1; } }
    }
    let out: Vec<usize> = (0..ns).filter(|&s| {
        let mut seen = vec![false; pos.len()];
        let mut todo: Vec<(i32, i32)> = pos.iter().copied().filter(|&(x, y)| own[b.id(x, y)] == s).collect();
        while let Some(p) = todo.pop() {
            if matches!(b.at(p.0, p.1), Some(Cell::Out(..) | Cell::OutU(_) | Cell::OutE(_))) { return true; }
            if open && matches!(b.at(p.0, p.1), Some(Cell::Mover | Cell::Unloader | Cell::End)) && D.iter().any(|d| b.at(p.0 + d.0, p.1 + d.1).is_none()) { return true; }
            if std::mem::replace(&mut seen[b.id(p.0, p.1)], true) { continue; }
            todo.extend(nx(p, 2));
        }
        false
    }).collect();
    for &s in &out { each[s] += 1; }
    if KEEP.with(|k| k.get()) { MASK.with(|m| m.borrow_mut().push(each.iter().map(|&n| n == 3).collect())); }
    Some(met + out.len())
}
