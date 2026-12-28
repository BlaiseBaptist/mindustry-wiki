//! Combine the per-width results into a lower bound on area for each k.
//! Inputs: results/exact_w{w}_{variant}.txt and results/bounds_{variant}.txt
//! (the BOUND lines printed by `window check`).

use std::collections::HashMap;

fn universal(k: i64) -> i64 {
    // 4 per smelter, 2 private inlet belts, one silicon belt per 3 smelters,
    // one node per 14 smelters (plus the grid link)
    6 * k + (k + 2) / 3 + (k + 1 + 13) / 14
}

pub fn table(variant: &str, kmax: i64) {
    let mut exact: HashMap<i64, (i64, HashMap<i64, i64>)> = HashMap::new();
    for w in 2..=8i64 {
        let f = format!("results/exact_w{}_{}.txt", w, variant);
        if let Ok(s) = std::fs::read_to_string(&f) {
            let mut maxlen = 0;
            let mut m = HashMap::new();
            for l in s.lines() {
                if l.starts_with("# exact") {
                    maxlen = l.split("maxlen=").nth(1).unwrap().split(' ').next().unwrap().parse().unwrap();
                }
                if l.starts_with("w=") {
                    let get = |key: &str| -> i64 {
                        l.split(key).nth(1).unwrap().split(' ').next().unwrap().parse().unwrap()
                    };
                    m.insert(get("k="), get("min_len="));
                }
            }
            exact.insert(w, (maxlen, m));
        }
    }
    // (m, rho, lam, const) per width
    let mut lin: HashMap<i64, (i64, i64, i64, i64)> = HashMap::new();
    if let Ok(s) = std::fs::read_to_string(format!("results/bounds_{}.txt", variant)) {
        for l in s.lines().filter(|l| l.starts_with("BOUND")) {
            let get = |key: &str| -> i64 {
                l.split(key).nth(1).unwrap().split(' ').next().unwrap().parse().unwrap()
            };
            lin.insert(get(" w="), (get(" m="), get(" rho="), get(" lam="), get(" const=")));
        }
    }
    println!("variant={}  (LB = proved lower bound on area in this model; DPbest = smallest w*len the DP found for w<=5)", variant);
    println!("{:>3} {:>5} {:>5} {:>7} {:>8}  {}", "k", "LB", "w@LB", "DPbest", "LB/k", "how");
    for k in 1..=kmax {
        let mut best = (i64::MAX, 0i64, String::new());
        for w in 2..=128i64 {
            let mut l = w; // w is the short side
            let mut how = "short side".to_string();
            let mut upd = |cand: i64, why: &str, l: &mut i64, how: &mut String| {
                if cand >= *l {
                    *l = cand;
                    *how = why.to_string();
                }
            };
            upd(k + 3 - w, "edge: 2k inlets + 1 outlet", &mut l, &mut how);
            upd((universal(k) + w - 1) / w, "local count", &mut l, &mut how);
            // ring count, for a w x l box:
            //  - ring 0 (the edge) holds the 2k inlets and r >= 1 outlets;
            //  - smelters that miss rings 0 and 1 need 3 feed belts, and the
            //    others put >= 2 footprint cells in rings 0..1 (w >= 4);
            //  - the silicon forest: an O belt with j belt inputs takes from at
            //    most 3 - j smelters, so k <= 2n + r, r <= ring0 - 2k.
            loop {
                let ring0 = 2 * (l + w) - 4;
                let r_max = ring0 - 2 * k;
                let deep = if w >= 4 {
                    let band = 4 * (l + w) - 16;
                    let a_max = (band - 2 * k - 1).div_euclid(2).max(0);
                    (k - a_max).max(0)
                } else {
                    0
                };
                let o_lb = ((k + 2) / 3).max((k - r_max + 1).div_euclid(2));
                let cells = 6 * k + deep + o_lb + (k + 1 + 13) / 14;
                if r_max < 1 || w * l < cells {
                    l += 1;
                    how = "ring count".to_string();
                } else {
                    break;
                }
            }
            if let Some((maxlen, m)) = exact.get(&w) {
                match m.get(&k) {
                    Some(&len) => upd(len, "exact DP", &mut l, &mut how),
                    None => upd(maxlen + 1, "exact DP (none up to maxlen)", &mut l, &mut how),
                }
            }
            if let Some(&(m, rho, lam, c)) = lin.get(&w) {
                // 14*m*w*len >= (14 rho + lam) k + lam + 14 c
                let rhs = (14 * rho + lam) * k + lam + 14 * c;
                let den = 14 * m * w;
                upd((rhs + den - 1).div_euclid(den), "density certificate", &mut l, &mut how);
            }
            if l > 128 {
                continue;
            }
            if w * l < best.0 {
                best = (w * l, w, how);
            }
        }
        let dpbest = exact
            .iter()
            .filter_map(|(&w, (_, m))| m.get(&k).map(|&len| w * len.max(w)))
            .min();
        println!(
            "{:>3} {:>5} {:>5} {:>7} {:>8.3}  {}",
            k,
            best.0,
            best.1,
            dpbest.map_or("-".to_string(), |v| v.to_string()),
            best.0 as f64 / k as f64,
            best.2
        );
    }
}
