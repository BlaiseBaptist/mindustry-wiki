//! `sim2 lumps`: a print that jams for good after a pause, one that doesn't, and one that makes units.
use sim2::print::Print;
use sim2::*;

fn world(text: &str) -> World {
    let o = Options { feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
    Print::parse(text).unwrap().world(&o).unwrap()
}

#[test]
fn finds_the_jam() {
    let x = lumps::search(&world(include_str!("../../law/k2-cost126.json")), 1).unwrap();
    assert!(x.dead && !x.leak && x.lost > 0, "{x:?}");
    assert!((1..5).all(|n| lumps::search(&world(include_str!("../../../tests/fixtures/banks/4x2.json")), n).is_none()));
}

#[test]
fn a_stopped_inlet_brings_nothing() {
    let mut w = world(include_str!("../../../tests/fixtures/banks/4x2.json"));
    w.stop(0, true);
    w.bring(0, true);
    (0..1000).for_each(|_| w.tick());
    assert_eq!(w.tabs()[0].0, 0);
    assert_eq!(w.fed()[0], 0);
    w.stop(0, false);
    (0..1000).for_each(|_| w.tick());
    assert!(w.fed()[0] > 0);
}
