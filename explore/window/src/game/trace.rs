//! `meet` and `touch` from explore/pattern/src/trace.rs (branch claude/bend-pattern).
use super::sim::*;

/// How an item moving in direction `moving` meets a belt facing `facing`.
pub fn meet(k: usize, moving: i32, facing: i32) -> Exit {
    if moving == facing {
        Exit::Into { cell: k, side: false }
    } else if (moving - facing).abs() == 2 {
        Exit::Wall
    } else {
        Exit::Into { cell: k, side: true }
    }
}

/// Direction from a smelter at (x, y) to a 1x1 tile touching it, if it touches.
pub fn touch(x: i32, y: i32, bx: i32, by: i32) -> Option<i32> {
    let iny = by >= y && by < y + 2;
    let inx = bx >= x && bx < x + 2;
    if bx == x + 2 && iny {
        Some(0)
    } else if by == y + 2 && inx {
        Some(1)
    } else if bx + 1 == x && iny {
        Some(2)
    } else if by + 1 == y && inx {
        Some(3)
    } else {
        None
    }
}

fn hex(f: f32) -> String {
    format!("{:08x}", f.to_bits())
}

fn letter(i: Item) -> char {
    match i {
        Item::Coal => 'c',
        Item::Sand => 'a',
        Item::Silicon => 's',
    }
}
