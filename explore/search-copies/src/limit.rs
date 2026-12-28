//! Lower limits on the area of a print that serves a rate above 1.5 (k - 1) silicon/s, so has k smelters that
//! work, full speed or not. Formulas good for every k; none uses the rate within the step.
//!
//! - `slope`: 4k + ceil(4k/9) + ceil((k+1)/14), proved in Bend (model/Slope.bend of claude/bend-slope) for k smelters
//!   that have power, that raw items can reach and whose silicon can leave.
//! - `lp`: bound/shared.cert: area >= 230371/50000 u - 9327579/25000000 for a rate of 1.5 u, and 4 more for each
//!   smelter above u. Argued from the game source, not proved in Bend. Taken at u = k - 1, it holds in the whole step.
//! - `boxed`: the least number of tiles from there on that some box really has: two sides of at most
//!   128, room for k 2x2 blocks.

pub const SIDE: u64 = 128;
/// Rates are whole thousandths of a silicon a second; a smelter makes 1.5.
pub const SMELTER: u64 = 1500;

pub fn slope(k: u64) -> u64 {
    4 * k + (4 * k).div_ceil(9) + (k + 1).div_ceil(14)
}

pub fn lp(k: u64) -> u64 {
    // 4k + 30371/50000 (k - 1) - 9327579/25000000, in units of 1/50000000.
    4 * k + (30_371_000 * (k - 1)).saturating_sub(18_655_158).div_ceil(50_000_000)
}

/// Does a w by h box hold k smelters?
pub fn holds(w: u64, h: u64, k: u64) -> bool {
    w <= SIDE && h <= SIDE && (w / 2) * (h / 2) >= k
}

/// The least area of a box for k smelters with at least `least` tiles; None if 128 x 128 is too small.
pub fn boxed(k: u64, least: u64) -> Option<u64> {
    (2..=SIDE).filter_map(|w| {
        let h = least.div_ceil(w).max(2 * k.div_ceil(w / 2));
        (h <= SIDE).then_some(w * h)
    }).min()
}

pub fn formula(k: u64) -> Option<(u64, &'static str)> {
    let least = lp(k).max(slope(k));
    boxed(k, least).map(|a| (a, if a > least { "box" } else if slope(k) >= lp(k) { "slope" } else { "lp" }))
}

/// The most smelters that can work in any print by these limits.
pub fn most() -> u64 {
    (1..).take_while(|&k| formula(k).is_some()).last().unwrap()
}
