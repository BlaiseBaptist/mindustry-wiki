//! fits B.json rest.json...: does nothing cross the seams of these rests right of B and under it?
use search_plane::{family::load, plane::fits};
fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let b = load(&a[0]).unwrap();
    for f in &a[1..] {
        let r = load(f).unwrap();
        println!("{} {:?}", f.rsplit('/').next().unwrap(), fits(&b.print, &r.print, r.size));
    }
}
