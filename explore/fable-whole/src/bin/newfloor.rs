//! newfloor [kmax]: the counting floor for rules P9-P11 with ports as tiles of the print.
//!   tiles >= 4k                         smelters
//!          + ceil((k+1)/14)             nodes (4 touching + 10 links each, one link is the grid's)
//!          + p + max(0, ceil((k-2p)/4)) helpers: p = port tiles, each on the edge and so touching
//!                                       at most 2 smelters; any other helper touches at most 4;
//!                                       every smelter touches a helper (nothing outside feeds it)
//!   p = ceil(k/20) coal inlets + ceil(k/10) sand inlets + max(1, ceil(k/20)) outlets (30/s each at most)
//! and the box must hold k smelters: floor(W/2)*floor(H/2) >= k, W, H <= 128.
//! Prints k, the tile count, and the smallest box area that passes both tests.
fn main() {
    let kmax: u64 = std::env::args().nth(1).and_then(|s| s.parse().ok()).unwrap_or(40);
    let tiles = |k: u64| { let p = k.div_ceil(20) + k.div_ceil(10) + k.div_ceil(20).max(1);
        4 * k + (k + 1).div_ceil(14) + p + (k.saturating_sub(2 * p)).div_ceil(4) };
    let boxed = |k: u64| -> Option<(u64, u64, u64)> {
        let t = tiles(k); let mut best: Option<(u64, u64, u64)> = None;
        for h in 2..=128u64 { for w in h..=128u64 { if w * h >= t && (w / 2) * (h / 2) >= k {
            if best.map_or(true, |b| w * h < b.0) { best = Some((w * h, w, h)); } break; } } }
        best };
    println!("k  tiles  smallest box");
    for k in 1..=kmax { match boxed(k) { Some((a, w, h)) => println!("{k:3} {:5}  {a} ({w}x{h})", tiles(k)), None => println!("{k:3} {:5}  none", tiles(k)) } }
    let mut k = 1; while boxed(k + 1).is_some() { k += 1; }
    println!("largest k with a box under this floor: {k} (tiles {})", tiles(k));
}
