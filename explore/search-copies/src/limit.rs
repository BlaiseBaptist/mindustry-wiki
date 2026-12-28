//! Lower limits on the area of a print with k running smelters, from formulas good for every k.
//!
//! - `lp`: bound/shared.cert: area >= 23187/5000 k - 45074983/50000000. The linear program of claude/bend-window2
//!   with one block allowed to be the coal and the sand inlet (rule R2). Argued from the game source, not proved in Bend.
//! - `counted`: 4k + ceil(k/10) + ceil((k+1)/14): smelters, blocks for the sand inlets (coal and silicon may share
//!   them), nodes.
//! - `boxed`: the least number of tiles from there on that some box really has: two sides of at most
//!   128, room for k 2x2 blocks, and the sand inlets on different tiles of its edge.

pub const SIDE: u64 = 128;

/// Edge tiles that ports need at least.
pub fn ports(k: u64) -> u64 {
    k.div_ceil(10)
}

pub fn lp(k: u64) -> u64 {
    // ceil((231_870_000 k - 45_074_983) / 50_000_000)
    (231_870_000 * k).saturating_sub(45_074_983).div_ceil(50_000_000)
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
    boxed(k, least).map(|a| (a, if a > least { "box" } else if lp(k) >= counted(k) { "lp" } else { "count" }))
}

/// The most smelters any print can hold by these limits.
pub fn most() -> u64 {
    (1..).take_while(|&k| formula(k).is_some()).last().unwrap()
}
