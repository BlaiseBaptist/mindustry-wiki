//! Skipping must end in the very state that simulating every tick gives.
use touch::drift::{drift, sweep};
use touch::orders::Orders;
use touch::print::Print;
use touch::*;

#[test]
fn skipping_changes_nothing() {
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../tests/fixtures/banks");
    let print = |f: &str| Print::parse(&std::fs::read_to_string(dir.join(f)).unwrap()).unwrap();
    std::thread::scope(|s| {
        for (f, supply, via, neighbors) in [
            ("unloader/chain3.json", 1.0, Via::Direct, Neighbors::Placed),
            ("unloader/chain2.json", 1.0, Via::Belt, Neighbors::Reversed),
            ("tricks/k4-6x4.json", 1.0, Via::Belt, Neighbors::Shuffled(3)),
            ("tricks/k5-7x4.json", 1.2, Via::Direct, Neighbors::Shuffled(4)),
            ("tricks/k3-6x3.json", 1.0, Via::Direct, Neighbors::Placed),
            ("side/beltfirst-conveyor-1.5.json", 1.2, Via::Direct, Neighbors::Placed),
        ] {
            let print = &print;
            s.spawn(move || {
                let o = Options { supply, via, neighbors, exact_clock: true, ..Options::default() };
                let p = print(f);
                for limit in [2_900_000, 12_000_000] {
                    let d = drift(p.world(&o).unwrap(), limit, u64::MAX, false);
                    let mut w = p.world(&o).unwrap();
                    (0..d.ticks).for_each(|_| w.tick());
                    let (mut a, mut b) = (vec![], vec![]);
                    w.key(&mut a);
                    d.end.as_ref().unwrap().key(&mut b);
                    assert_eq!(a, b, "{f}");
                    assert_eq!(w.idle(), d.idle, "{f}");
                    let first: Vec<i64> = w.pauses.iter().map(|p| (p.0 + 119) / 120 * 120).take(5).collect();
                    println!("{f}: {} ticks, {} simulated, idle {:?}, first pauses {first:?} and {:?}", d.ticks, d.simulated, d.idle,
                        d.pauses.iter().filter(|p| p.0 > 6000).take(3).collect::<Vec<_>>());
                }
            });
        }
    });
}

/// Orders that a run covers give the same when run by themselves, and the parts add up to all orders.
#[test]
fn covered_orders_behave_the_same() {
    let dir = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../tests/fixtures/banks");
    for (f, supply) in [("tricks/k3-9x2.json", 1.0), ("tricks/k4-6x4.json", 1.0), ("unloader/chain3.json", 1.0), ("tricks/k5-7x4.json", 1.2)] {
        let p = Print::parse(&std::fs::read_to_string(dir.join(f)).unwrap()).unwrap();
        let o = Options { supply, exact_clock: true, ..Options::default() };
        let all = Orders::new(&p.site(&o).unwrap().0, &o).unwrap();
        let (runs, left) = sweep(&all, 3_000_000, u64::MAX, 40, false).unwrap();
        let count = |v: &mut dyn Iterator<Item = u128>| v.sum::<u128>();
        assert_eq!(count(&mut runs.iter().map(|r| r.0.count())) + count(&mut left.iter().map(|p| p.count())), all.count(), "{f}");
        println!("{f}: {} runs cover {} of {}", runs.len(), count(&mut runs.iter().map(|r| r.0.count())), all.count());
        for (n, (part, d)) in runs.iter().enumerate() {
            for k in 0..4 {
                let one = orders::Part(part.0.iter().map(|w| vec![w[(n * 7 + k * 5 + w.len() / 2) % w.len()]]).collect());
                let e = drift(all.first(&one), 3_000_000, u64::MAX, false);
                assert_eq!((&e.pauses, &e.idle, e.ticks, e.leak), (&d.pauses, &d.idle, d.ticks, d.leak), "{f} {one:?}");
            }
        }
    }
}
