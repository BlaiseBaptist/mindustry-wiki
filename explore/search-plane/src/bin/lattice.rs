//! Which holes of the lattice of 2x2 smelters and single tiles should be what? Torus a x b with shift s.
//! lattice a b s sands coals nodes seconds [seed]
use search_plane::mini::*;
fn main() {
    let v: Vec<usize> = std::env::args().skip(1).map(|x| x.parse().unwrap()).collect();
    let (a, b, s, sands, coals, nodes, secs) = (v[0], v[1], v[2], v[3], v[4], v[5], v[6]);
    let seed = *v.get(7).unwrap_or(&1) as u64;
    let n = a * b;
    // Hole (x, y) touches smelters (x-1..x, y-1..y).
    let id = |x: i64, y: i64| {
        let q = y.div_euclid(b as i64);
        let y = y.rem_euclid(b as i64) as usize;
        let x = (x - q * s as i64).rem_euclid(a as i64) as usize;
        y * a + x
    };
    let near: Vec<Vec<usize>> = (0..n).map(|h| {
        let (x, y) = ((h % a) as i64, (h / a) as i64);
        let mut v = vec![id(x, y), id(x - 1, y), id(x, y - 1), id(x - 1, y - 1)];
        v.sort();
        v.dedup();
        v
    }).collect();
    let best = std::sync::Mutex::new(0f64);
    std::thread::scope(|sc| for th in 0..4u64 {
        let (near, best) = (&near, &best);
        sc.spawn(move || {
            let mut rng = Rng(seed * 1000 + th);
            let start = std::time::Instant::now();
            let free: Vec<usize> = (0..n).filter(|h| (h % a) % 2 != 0 || (h / a) % 2 != 0).collect();
            let rate = [n as f64 * 3.0 / 60.0 / sands as f64, n as f64 * 1.5 / 60.0 / coals as f64];
            let eval = |h: &[Hole], seed: u64, long: bool| {
                let (t, w) = if long { (24000, 8000) } else { (5000, 2600) };
                let c = run(n, h, near, rate, t, w, seed);
                c.iter().sum::<u32>() as f64 / (n as f64 * ((t - w) / 40) as f64)
            };
            while start.elapsed().as_secs() < secs as u64 {
                let mut h = vec![Hole::Out; n];
                let mut p = free.clone();
                for i in (1..p.len()).rev() { p.swap(i, rng.below(i + 1)); }
                for (i, &q) in p.iter().enumerate() {
                    h[q] = if i < sands { Hole::Sand } else if i < sands + coals { Hole::Coal } else if i < sands + coals + nodes { Hole::Node } else { Hole::Lift(rng.below(3) as u8) };
                }
                let mut e = eval(&h, 1, false);
                let steps = 3000;
                for k in 0..steps {
                    let temp = 0.03 * (1.0 - k as f64 / steps as f64) + 0.0005;
                    let mut g = h.clone();
                    let i = free[rng.below(free.len())];
                    if let (Hole::Lift(x), true) = (g[i], rng.below(2) == 0) {
                        g[i] = Hole::Lift((x + 1 + rng.below(2) as u8) % 3);
                    } else {
                        let j = free[rng.below(free.len())];
                        if g[i] == g[j] { continue; }
                        g.swap(i, j);
                    }
                    let f = eval(&g, k as u64, false);
                    if f >= e || ((f - e) / temp).exp() > (rng.next() % 1000000) as f64 / 1e6 {
                        h = g;
                        e = f;
                    }
                    if e >= 1.0 || start.elapsed().as_secs() > secs as u64 { break; }
                }
                let l = (0..4).map(|i| eval(&h, i + 7, true)).fold(1.0, f64::min);
                let mut bst = best.lock().unwrap();
                if l > *bst || l >= 0.9999 {
                    *bst = bst.max(l);
                    println!("{l:.5} {}s", start.elapsed().as_secs());
                    for y in (0..b).rev() {
                        println!("  {}", (0..a).map(|x| match h[y * a + x] { Hole::Sand => 'S', Hole::Coal => 'C', Hole::Lift(i) => ['u', 's', 'c'][i as usize], Hole::Out => 'O', Hole::Node => '.' }).collect::<String>());
                    }
                }
            }
        });
    });
}
