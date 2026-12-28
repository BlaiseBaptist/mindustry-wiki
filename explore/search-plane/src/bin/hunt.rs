//! hunt w h mode seconds seed steps k: anneal pieces of k smelters (random ones left out), print what is found.
//! mode 10, 11: as 0, 1, with ports only below and a mirror image above.
//! mode 0: a middle piece, 1: right end, 2: middle without a seam (only to see what is possible).
use search_plane::{mini::Rng, piece::*};
fn main() {
    let v: Vec<i64> = std::env::args().skip(1).map(|x| x.parse().unwrap()).collect();
    let (w, h, mode, k) = (v[0] as i32, v[1] as i32, v[2], v[6] as usize);
    let make = |gone: &[(i32, i32)]| Shape::with(w, h, mode % 10 == 1, gone, mode % 10 == 2, mode >= 10);
    let all = make(&[]).smelters;
    println!("{} smelters fit", all.len());
    let t = std::time::Instant::now();
    let best = std::sync::Mutex::new(-99.0);
    let threads = std::env::var("TH").map_or(4, |x| x.parse().unwrap());
    std::thread::scope(|sc| for th in 0..threads {
        let (best, v, make, all) = (&best, &v, &make, &all);
        sc.spawn(move || {
            let mut rng = Rng(v[4] as u64 * 100 + th);
            while t.elapsed().as_secs() < v[3] as u64 {
                let mut rest = all.clone();
                let mut gone = vec![];
                // ROWS=1: leave out the lowest row first, 2: also the highest.
                let rows: i32 = std::env::var("ROWS").map_or(0, |x| x.parse().unwrap());
                rest.retain(|&(x, y)| { let out = (rows > 0 && y == 0 || rows > 1 && y == h - 2) && (x, y).0 < w; if out { gone.push((x, y)); } !out });
                while rest.len() > k {
                    let i = rng.below(rest.len());
                    // A smelter over the seam would leave a hole in the next piece.
                    if mode % 10 == 1 || rest[i].0 < w - 1 { gone.push(rest.swap_remove(i)); }
                }
                let shape = make(&gone);
                let mut s = Search { shape: &shape, fixed: vec![None; shape.cells.len()], rng: Rng(rng.next()) };
                s.force();
                let (p, e) = s.run(v[5] as usize, &|| t.elapsed().as_secs() >= v[3] as u64);
                let mut b = best.lock().unwrap();
                if e > 0.0 { println!("FOUND {} s\n{}", t.elapsed().as_secs(), p.draw(&shape)); }
                if e > *b {
                    *b = e;
                    println!("{e:.5} after {} s, faults {:.2}, missing {:.2}, crafts {:?}\n{}", t.elapsed().as_secs(), p.plan(&shape).faults, p.missing(&shape, 19), p.crafts(&shape, 6000, 2000, 1), p.draw(&shape));
                }
            }
        });
    });
}
