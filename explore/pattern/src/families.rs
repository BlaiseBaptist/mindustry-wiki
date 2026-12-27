//! Hand-designed pattern families. Each returns a layout with inlets and power
//! links filled in; `layout::verify` decides whether it runs.
use crate::layout::*;

fn belt(l: &mut Layout, x: i32, y: i32, rot: u8, ti: bool) {
    l.set(x, y, T::Belt { rot, ti });
}

/// Slab stack, width 7: rows of `X A Y B Z`, X and Z inlet columns pointing in,
/// Y a titanium collector column flowing to outlets at the bottom and top
/// edges, with one or two nodes where the two halves meet. k = 2r, or 2r - 1 when
/// `odd` drops the top right smelter.
pub fn slabs(r: i32, odd: bool) -> Layout {
    let h = 2 * r;
    let mut l = Layout::new(7, h);
    for i in 0..r {
        let y = 2 * i;
        let drop_b = odd && i == r - 1;
        l.add_smelter(1, y);
        belt(&mut l, 0, y, 0, false);
        belt(&mut l, 0, y + 1, 0, false);
        if !drop_b {
            l.add_smelter(4, y);
            belt(&mut l, 6, y, 2, false);
            belt(&mut l, 6, y + 1, 2, false);
        }
    }
    // Nodes at the boundary between slab r/2 - 1 and r/2 (rows 2m - 1 and 2m),
    // one node when r <= 5.
    let m = r / 2;
    let nodes: Vec<i32> = if r <= 5 { vec![(2 * m - 1).max(0)] } else { vec![2 * m - 1, 2 * m] };
    let lo = *nodes.iter().min().unwrap();
    let hi = *nodes.iter().max().unwrap();
    for y in 0..h {
        if nodes.contains(&y) {
            l.set(3, y, T::Node);
        } else if y < lo {
            belt(&mut l, 3, y, 3, true);
        } else if y > hi {
            belt(&mut l, 3, y, 1, true);
        }
    }
    finish(l)
}

pub fn finish(mut l: Layout) -> Layout {
    l.auto_inlets();
    l.auto_power();
    l
}

/// Two-wide column. Per pair of smelters, 7 rows from the bottom:
/// `^^` inlets, smelter, `<N` (outlet on the left edge shared by both smelters,
/// node touching both), smelter, `vv` inlets. Inner inlets are fed from the
/// left and right edges (from the side); the first and last from behind.
/// Odd k ends with `^^`, smelter, `<N`. Height 7k/2 or 7(k-1)/2 + 4.
pub fn column(k: i32) -> Layout {
    let r = k / 2;
    let h = 7 * r + if k % 2 == 1 { 4 } else { 0 };
    let mut l = Layout::new(2, h);
    for j in 0..r {
        let y = 7 * j;
        belt(&mut l, 0, y, 1, false);
        belt(&mut l, 1, y, 1, false);
        l.add_smelter(0, y + 1);
        belt(&mut l, 0, y + 3, 2, false);
        l.set(1, y + 3, T::Node);
        l.add_smelter(0, y + 4);
        belt(&mut l, 0, y + 6, 3, false);
        belt(&mut l, 1, y + 6, 3, false);
    }
    if k % 2 == 1 {
        let y = 7 * r;
        belt(&mut l, 0, y, 1, false);
        belt(&mut l, 1, y, 1, false);
        l.add_smelter(0, y + 1);
        belt(&mut l, 0, y + 3, 2, false);
        l.set(1, y + 3, T::Node);
    }
    finish(l)
}

/// Height-3 band: bottom row `^^ N ^^` (inlets from behind, node), smelters on
/// rows 1-2, and between each pair a column `^^` rising to an outlet on the top
/// edge, shared by both smelters. Two smelters per 5 columns; an odd k ends
/// with one smelter and its column.
pub fn band3(k: i32) -> Layout {
    let pairs = k / 2;
    let w = 5 * pairs + if k % 2 == 1 { 3 } else { 0 };
    let mut l = Layout::new(w, 3);
    for p in 0..pairs {
        let x = 5 * p;
        for (sx, flip) in [(x, false), (x + 3, true)] {
            let _ = flip;
            belt(&mut l, sx, 0, 1, false);
            belt(&mut l, sx + 1, 0, 1, false);
            l.add_smelter(sx, 1);
        }
        l.set(x + 2, 0, T::Node);
        belt(&mut l, x + 2, 1, 1, false);
        belt(&mut l, x + 2, 2, 1, false);
    }
    if k % 2 == 1 {
        let x = 5 * pairs;
        belt(&mut l, x, 0, 1, false);
        belt(&mut l, x + 1, 0, 1, false);
        l.add_smelter(x, 1);
        l.set(x + 2, 0, T::Node);
        belt(&mut l, x + 2, 1, 1, false);
        belt(&mut l, x + 2, 2, 1, false);
    }
    finish(l)
}

/// Height-6 double band, smelters back to back: rows 0 and 5 are inlets
/// (from behind), rows 1-2 and 3-4 smelters. Between pairs a column: rows 1
/// down to an outlet at row 0, a node at row 2 (touching both lower smelters),
/// rows 3-4 up to an outlet at row 5. Four smelters per 5 columns.
pub fn band6(k: i32) -> Layout {
    let full = k / 4;
    let rest = k % 4;
    let w = 5 * full + match rest { 0 => 0, 1 | 2 => 3, _ => 5 };
    let mut l = Layout::new(w, 6);
    let mut put = |l: &mut Layout, sx: i32, upper: bool| {
        if upper {
            belt(l, sx, 5, 3, false);
            belt(l, sx + 1, 5, 3, false);
            l.add_smelter(sx, 3);
        } else {
            belt(l, sx, 0, 1, false);
            belt(l, sx + 1, 0, 1, false);
            l.add_smelter(sx, 1);
        }
    };
    let column = |l: &mut Layout, x: i32| {
        belt(l, x, 0, 3, false);
        belt(l, x, 1, 3, false);
        l.set(x, 2, T::Node);
        belt(l, x, 3, 1, false);
        belt(l, x, 4, 1, false);
        belt(l, x, 5, 1, false);
    };
    for p in 0..full {
        let x = 5 * p;
        put(&mut l, x, false);
        put(&mut l, x, true);
        put(&mut l, x + 3, false);
        put(&mut l, x + 3, true);
        column(&mut l, x + 2);
    }
    let x = 5 * full;
    if rest >= 1 {
        put(&mut l, x, false);
        column(&mut l, x + 2);
    }
    if rest >= 2 {
        put(&mut l, x, true);
    }
    if rest >= 3 {
        put(&mut l, x + 3, false);
    }
    finish(l)
}

/// Places local band coordinates (u along the edge, v inward) on one side of a
/// W x H box. r: 0 bottom, 1 right, 2 top, 3 left (quarter turns counterclockwise).
struct Side {
    r: i32,
    w: i32,
    h: i32,
}
impl Side {
    fn at(&self, u: i32, v: i32) -> (i32, i32) {
        match self.r {
            0 => (u, v),
            1 => (self.w - 1 - v, u),
            2 => (self.w - 1 - u, self.h - 1 - v),
            _ => (v, self.h - 1 - u),
        }
    }
    fn belt(&self, l: &mut Layout, u: i32, v: i32, d: u8, ti: bool) {
        let (x, y) = self.at(u, v);
        l.set(x, y, T::Belt { rot: ((d as i32 + self.r) % 4) as u8, ti });
    }
    fn node(&self, l: &mut Layout, u: i32, v: i32) {
        let (x, y) = self.at(u, v);
        l.set(x, y, T::Node);
    }
    fn smelter(&self, l: &mut Layout, u: i32, v: i32) {
        let (a, b) = self.at(u, v);
        let (c, d) = self.at(u + 1, v + 1);
        l.add_smelter(a.min(c), b.min(d));
    }
}

/// An edge band from u0 to u1 (exclusive) with inlets and outlets on the same
/// edge: v=0 inlets (pointing in, fed from behind) and outlets, v=1-2 smelters,
/// v=3 a titanium collector flowing along +u into an outlet column after every
/// g smelters, v=4 nodes every 5 tiles. Returns the smelters placed.
fn edge_band(l: &mut Layout, s: &Side, u0: i32, u1: i32, g: i32) -> i32 {
    let mut u = u0;
    let mut placed = 0;
    while u + 3 <= u1 {
        // As many smelters as fit before this group's column, up to g.
        let n = g.min((u1 - u - 1) / 2);
        if n <= 0 {
            break;
        }
        for j in 0..n {
            let su = u + 2 * j;
            s.belt(l, su, 0, 1, false);
            s.belt(l, su + 1, 0, 1, false);
            s.smelter(l, su, 1);
            s.belt(l, su, 3, 0, true);
            s.belt(l, su + 1, 3, 0, true);
        }
        let c = u + 2 * n;
        for v in 0..4 {
            s.belt(l, c, v, 3, true);
        }
        placed += n;
        u = c + 1;
    }
    let mut x = u0 + 2;
    while x < u1 {
        s.node(l, x, 4);
        x += 5;
    }
    placed
}

/// One edge band along the bottom of a box `len` long: depth 5.
pub fn edgeband(len: i32, g: i32) -> Layout {
    let mut l = Layout::new(len, 5);
    let s = Side { r: 0, w: len, h: 5 };
    edge_band(&mut l, &s, 0, len, g);
    finish(l)
}

/// Edge bands on all four sides of a W x H box (W, H at least 10).
pub fn frame(w: i32, h: i32, g: i32) -> Layout {
    let mut l = Layout::new(w, h);
    for r in 0..4 {
        let s = Side { r, w, h };
        let (len, cut) = if r % 2 == 0 { (w, 0) } else { (h, 5) };
        edge_band(&mut l, &s, cut, len - cut, g);
    }
    finish(l)
}

/// Removes smelters (with their inlets) from the end of the list until k remain.
pub fn trim(mut l: Layout, k: usize) -> Layout {
    while l.smelters.len() > k {
        let (sx, sy) = l.smelters.pop().unwrap();
        for dy in 0..2 {
            for dx in 0..2 {
                l.set(sx + dx, sy + dy, T::Empty);
            }
        }
        // Drop belts that now lead nowhere.
        loop {
            let class = l.classify();
            let mut changed = false;
            for y in 0..l.h {
                for x in 0..l.w {
                    if matches!(l.at(x, y), T::Belt { .. }) && class[(y * l.w + x) as usize] == Class::Dead {
                        l.set(x, y, T::Empty);
                        changed = true;
                    }
                }
            }
            if !changed {
                break;
            }
        }
    }
    finish(l)
}
