//! Lower limits on the area of a print with k running smelters, from formulas good for every k.
//!
//! - `lp`: explore/window/bound/bound.cert on claude/bend-window2: area >= 23361/5000 k - 63620441/50000000.
//!   No assumption about how items are mixed. Argued from the game source, not proved in Bend.
//! - `ports`: 4k + ports + ceil((k+1)/14), ports = ceil(k/20) + ceil(k/10) + 1: law `floor_ports` of
//!   model/Floor.bend on claude/bend-fable-floor.
//! - `boxed`: the least number of tiles from there on that some box really has: two sides of at most
//!   128, room for k 2x2 blocks, and the ports of `ports` on different tiles of its edge.

pub const SIDE: u64 = 128;

pub fn ports(k: u64) -> u64 {
    k.div_ceil(20) + k.div_ceil(10) + 1
}

pub fn lp(k: u64) -> u64 {
    // ceil((233_610_000 k - 63_620_441) / 50_000_000)
    (233_610_000 * k).saturating_sub(63_620_441).div_ceil(50_000_000)
}

pub fn counted(k: u64) -> u64 {
    4 * k + ports(k) + (k + 1).div_ceil(14)
}

/// Does a w by h box hold k smelters and their ports?
pub fn holds(w: u64, h: u64, k: u64) -> bool {
    let edge = if w < 2 || h < 2 { w * h } else { 2 * (w + h) - 4 };
    w <= SIDE && h <= SIDE && (w / 2) * (h / 2) >= k && edge >= ports(k)
}

/// The least area of a box for k smelters with at least `least` tiles; None if 128 x 128 is too small.
pub fn boxed(k: u64, least: u64) -> Option<u64> {
    let mut best = None;
    for w in 2..=SIDE {
        // The lowest height that has the tiles, the smelters and the ports.
        let edge = (ports(k) + 4).div_ceil(2).saturating_sub(w);
        let h = least.div_ceil(w).max(2 * k.div_ceil(w / 2)).max(edge).max(1);
        if h <= SIDE {
            debug_assert!(holds(w, h, k));
            best = Some(best.map_or(w * h, |b: u64| b.min(w * h)));
        }
    }
    best
}

pub fn formula(k: u64) -> Option<(u64, &'static str)> {
    let least = lp(k).max(counted(k));
    boxed(k, least).map(|a| (a, if a > least { "box" } else if lp(k) >= counted(k) { "lp" } else { "ports" }))
}

/// The most smelters any print can hold by these limits.
pub fn most() -> u64 {
    (1..).take_while(|&k| formula(k).is_some()).last().unwrap()
}
