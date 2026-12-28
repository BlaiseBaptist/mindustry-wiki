//! Independent brute force over whole w x len boxes, for cross-checking the
//! transfer matrix. It states the conditions globally (follow every belt to
//! its end) instead of through cut tokens. Only for small boxes.

use crate::model::{Opts, E, N, S, W};

#[derive(Clone, Copy, PartialEq)]
enum C {
    Emp,
    Sm(usize), // smelter index
    Belt(u8),  // direction
}

fn front(x: usize, y: usize, d: u8, w: usize, len: usize) -> Option<(usize, usize)> {
    match d {
        E => if x + 1 < len { Some((x + 1, y)) } else { None },
        N => if y + 1 < w { Some((x, y + 1)) } else { None },
        W => if x > 0 { Some((x - 1, y)) } else { None },
        _ => if y > 0 { Some((x, y - 1)) } else { None },
    }
}

#[derive(Clone, Copy, PartialEq, Debug)]
enum End {
    Outlet,
    Smelter(usize),
    Dead,
}

fn ok(g: &[Vec<C>], w: usize, len: usize, k: usize, noleak: bool) -> bool {
    let at = |x: usize, y: usize| g[x][y];
    // successor of a belt: next belt cell, or an end
    let succ = |x: usize, y: usize| -> Result<(usize, usize), End> {
        let d = match at(x, y) {
            C::Belt(d) => d,
            _ => unreachable!(),
        };
        match front(x, y, d, w, len) {
            None => Err(End::Outlet),
            Some((a, b)) => match at(a, b) {
                C::Emp => Err(End::Dead),
                C::Sm(s) => Err(End::Smelter(s)),
                C::Belt(d2) => {
                    if front(a, b, d2, w, len) == Some((x, y)) {
                        Err(End::Dead) // head-on
                    } else {
                        Ok((a, b))
                    }
                }
            },
        }
    };
    let mut end = vec![vec![End::Dead; w]; len];
    for x in 0..len {
        for y in 0..w {
            if let C::Belt(_) = at(x, y) {
                let (mut cx, mut cy) = (x, y);
                let mut steps = 0;
                end[x][y] = loop {
                    match succ(cx, cy) {
                        Err(e) => break e,
                        Ok((a, b)) => {
                            cx = a;
                            cy = b;
                            steps += 1;
                            if steps > w * len {
                                break End::Dead; // cycle
                            }
                        }
                    }
                };
            }
        }
    }
    // inlet-capable: on the edge with an outside side that is not its front
    let capable = |x: usize, y: usize| -> bool {
        let d = match at(x, y) {
            C::Belt(d) => d,
            _ => return false,
        };
        (y == 0 && d != S) || (y + 1 == w && d != N) || (x == 0 && d != W) || (x + 1 == len && d != E)
    };
    // upstream test: is (a) on the path from (b) to its end?
    let downstream_of = |b: (usize, usize), a: (usize, usize)| -> bool {
        let mut c = b;
        for _ in 0..w * len {
            if c == a {
                return true;
            }
            match succ(c.0, c.1) {
                Ok(n) => c = n,
                Err(_) => return false,
            }
        }
        false
    };
    // supplied: an inlet-capable belt at or above it
    let mut supplied = vec![vec![false; w]; len];
    for x in 0..len {
        for y in 0..w {
            if capable(x, y) {
                let mut c = (x, y);
                for _ in 0..w * len {
                    supplied[c.0][c.1] = true;
                    match succ(c.0, c.1) {
                        Ok(n) => c = n,
                        Err(_) => break,
                    }
                }
            }
        }
    }
    for s in 0..k {
        // two incomparable inlets in its forest
        let mut inl = vec![];
        for x in 0..len {
            for y in 0..w {
                if end[x][y] == End::Smelter(s) && capable(x, y) {
                    inl.push((x, y));
                }
            }
        }
        let mut two = false;
        'p: for i in 0..inl.len() {
            for j in i + 1..inl.len() {
                if !downstream_of(inl[i], inl[j]) && !downstream_of(inl[j], inl[i]) {
                    two = true;
                    break 'p;
                }
            }
        }
        if !two {
            return false;
        }
        // an adjacent belt that ends at an outlet
        let mut sil = false;
        for x in 0..len {
            for y in 0..w {
                if at(x, y) == C::Sm(s) {
                    for d in 0..4 {
                        if let Some((a, b)) = front(x, y, d, w, len) {
                            if let C::Belt(_) = at(a, b) {
                                if end[a][b] == End::Outlet {
                                    sil = true;
                                }
                            }
                        }
                    }
                }
            }
        }
        if !sil {
            return false;
        }
    }
    if noleak {
        for x in 0..len {
            for y in 0..w {
                if let (C::Belt(d), End::Smelter(_)) = (at(x, y), end[x][y]) {
                    if !supplied[x][y] {
                        continue;
                    }
                    for e in 0..4u8 {
                        if e == d {
                            continue;
                        }
                        if let Some((a, b)) = front(x, y, e, w, len) {
                            if let C::Sm(_) = at(a, b) {
                                return false;
                            }
                        }
                    }
                }
            }
        }
    }
    let empt = g.iter().flatten().filter(|c| **c == C::Emp).count();
    empt >= crate::nodes_needed(k)
}

/// Set of smelter counts k >= 1 achievable in exactly w x len (as a bitmask).
/// Only placements whose free cells number at most `maxfree` are searched.
pub fn feasible(o: Opts, len: usize, maxfree: usize) -> (u64, u64) {
    let w = o.w;
    let mut found = 0u64;
    let mut skipped = 0u64;
    let mut g = vec![vec![C::Emp; w]; len];
    // place smelters by scanning cells
    fn place(
        o: &Opts, len: usize, maxfree: usize, g: &mut Vec<Vec<C>>, pos: usize, k: usize,
        found: &mut u64, skipped: &mut u64,
    ) {
        let w = o.w;
        if pos == w * len {
            if k == 0 {
                return;
            }
            let free: Vec<(usize, usize)> = (0..len)
                .flat_map(|x| (0..w).map(move |y| (x, y)))
                .filter(|&(x, y)| g[x][y] == C::Emp)
                .collect();
            if free.len() > maxfree {
                *skipped |= 1 << k;
                return;
            }
            if *found >> k & 1 == 1 {
                return;
            }
            let n = free.len();
            let total = 5usize.pow(n as u32);
            for code in 0..total {
                let mut c = code;
                for &(x, y) in &free {
                    let v = c % 5;
                    c /= 5;
                    g[x][y] = if v == 4 { C::Emp } else { C::Belt(v as u8) };
                }
                if ok(g, w, len, k, o.noleak) {
                    *found |= 1 << k;
                    break;
                }
            }
            for &(x, y) in &free {
                g[x][y] = C::Emp;
            }
            return;
        }
        let (x, y) = (pos / w, pos % w);
        if g[x][y] != C::Emp {
            place(o, len, maxfree, g, pos + 1, k, found, skipped);
            return;
        }
        // leave free
        place(o, len, maxfree, g, pos + 1, k, found, skipped);
        // smelter with lower-left here
        if x + 1 < len && y + 1 < w && g[x + 1][y] == C::Emp && g[x][y + 1] == C::Emp && g[x + 1][y + 1] == C::Emp {
            for (a, b) in [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)] {
                g[a][b] = C::Sm(k);
            }
            place(o, len, maxfree, g, pos + 1, k + 1, found, skipped);
            for (a, b) in [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)] {
                g[a][b] = C::Emp;
            }
        }
    }
    place(&o, len, maxfree, &mut g, 0, 0, &mut found, &mut skipped);
    (found, skipped)
}
