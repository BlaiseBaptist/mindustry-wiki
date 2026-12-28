use search_plane::{mini::Rng, piece::*};
fn main() {
    let shape = Shape::new(10, 21, false, &[]);
    let mut s = Search { shape: &shape, fixed: vec![None; shape.cells.len()], rng: Rng(5) };
    let p = s.start();
    let t = std::time::Instant::now();
    let mut z = 0.0;
    for _ in 0..2000 { z += p.plan(&shape).faults; }
    println!("plan {:?}", t.elapsed() / 2000);
    let t = std::time::Instant::now();
    for i in 0..200 { z += p.speed(&shape, 3600, 1600, i); }
    println!("speed {:?} {z}", t.elapsed() / 200);
}
