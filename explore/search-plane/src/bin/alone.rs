//! alone piece.json...: a piece with its supply and sinks, for sim2, beside it as *.alone.json
fn main() {
    for f in std::env::args().skip(1) {
        let p = sim2::print::Print::parse(&std::fs::read_to_string(&f).unwrap()).unwrap();
        std::fs::write(f.replace(".json", ".alone.json"), search_plane::print::outside(&p).json()).unwrap();
    }
}
