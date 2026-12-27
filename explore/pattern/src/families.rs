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
