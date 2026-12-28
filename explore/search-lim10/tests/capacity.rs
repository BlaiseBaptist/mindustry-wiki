//! The capacities of the relaxation (src/model.rs), measured in explore/sim2: each block is offered far more than it can
//! take, from several sides, and must stay at or below the number the rows allow, and come close to it.
use sim2::{Block::*, *};

/// Items a second into sinks. `feeds`: (the entry, the block behind it).
fn rate(places: Vec<Place>, feeds: &[(usize, usize)], grid: &[usize]) -> f64 {
    let site = Site { places, feeds: feeds.iter().map(|&(entry, back)| Feed { entry, back, item: SAND, rate: 200.0 }).collect(), grid: grid.to_vec() };
    let mut best: f64 = 0.0;
    for seed in 0..6 {
        let o = Options { neighbors: if seed == 0 { Neighbors::Placed } else { Neighbors::Shuffled(seed) }, exact_clock: true, ..Options::default() };
        let mut w = World::new(&site, &o).unwrap();
        for _ in 0..6000 { w.tick(); }
        let before = w.delivered(SAND);
        for _ in 0..60000 { w.tick(); }
        best = best.max((w.delivered(SAND) - before) as f64 / 1000.0);
    }
    best
}
fn at(b: Block, x: i32, y: i32) -> Place { Place::new(b, x, y, 0) }
fn to(b: Block, x: i32, y: i32, t: (i32, i32)) -> Place { Place { to: Some(t), ..at(b, x, y) } }
fn check(name: &str, got: f64, cap: f64, close: f64) {
    println!("{name}: {got:.3} of {cap}");
    assert!(got <= cap && got >= close * cap, "{name}: {got} of {cap}");
}

#[test]
fn belts() {
    // from behind and from a side
    let r = rate(vec![at(Titanium, 1, 0), at(Void, 2, 0), at(Router, 0, 0), at(Router, 1, 1)], &[(0, 2), (0, 3)], &[]);
    check("titanium conveyor", r, 12.012, 0.8);
    let r = rate(vec![at(Titanium, 1, 0), at(Titanium, 2, 0), at(Void, 3, 0), at(Router, 0, 0), at(Router, 1, 1)], &[(0, 3), (0, 4)], &[]);
    check("two titanium conveyors", r, 12.012, 0.8);
}
#[test]
fn junction() {
    let r = rate(vec![at(Junction, 1, 0), at(Void, 2, 0), at(Router, 0, 0)], &[(0, 2)], &[]);
    check("junction", r, 13.861, 0.9);
}
#[test]
fn routers() {
    let r = rate(vec![at(Router, 1, 0), at(Void, 2, 0), at(Void, 1, 1), at(Router, 0, 0)], &[(0, 3)], &[]);
    check("router", r, 60.06, 0.3);
    let r = rate(vec![at(Router, 1, 0), at(Sorter, 2, 0), at(Overflow, 1, 1), at(Void, 3, 0), at(Void, 1, 2), at(Void, 2, 1), at(Void, 2, -1), at(Conveyor, 0, 0)], &[(0, 7)], &[]);
    check("router into sorter and gate", r, 7.508, 0.9);
    let r = rate(vec![at(Distributor, 1, 0), at(Void, 3, 0), at(Void, 1, 2), at(Router, 0, 0), at(Router, 0, 1)], &[(0, 3), (0, 4)], &[]);
    check("distributor", r, 60.06, 0.3);
}
#[test]
fn bridges() {
    let sinks = |x: i32| [at(Void, x + 1, 0), at(Void, x, 1), at(Void, x, -1)];
    let mut p = vec![to(Bridge, 1, 0, (4, 0)), at(Bridge, 4, 0), at(Router, 0, 0)];
    p.extend(sinks(4));
    check("bridge", rate(p, &[(0, 2)], &[]), 11.363, 0.9);
    let mut p = vec![to(Phase, 1, 0, (4, 0)), at(Phase, 4, 0), at(Router, 0, 0)];
    p.extend(sinks(4));
    check("phase conveyor", rate(p, &[(0, 2)], &[0]), 30.03, 0.95);
    // three senders to one end
    let p = vec![to(Phase, 0, 0, (4, 0)), to(Phase, 4, 5, (4, 0)), to(Phase, 4, -5, (4, 0)), at(Phase, 4, 0), at(Void, 5, 0), at(Router, -1, 0), at(Router, 3, 5), at(Router, 3, -5)];
    check("end of three phase conveyors", rate(p, &[(0, 5), (1, 6), (2, 7)], &[0, 1, 2]), 60.06, 0.9);
}
#[test]
fn plastanium() {
    let r = rate(vec![at(Plastanium, 1, 0), at(Plastanium, 2, 0), at(Plastanium, 3, 0), at(Void, 4, 0), at(Void, 3, 1), at(Router, 0, 0)], &[(0, 5)], &[]);
    check("plastanium", r, 40.04, 0.4);
}
#[test]
fn unloader() {
    let r = rate(vec![at(Smelter, 0, 0), Place { item: Some(SAND), ..at(Unloader, 2, 0) }, at(Void, 3, 0), at(Void, 2, 1), at(Router, -1, 0)], &[(0, 4)], &[]);
    check("unloader", r, 11.011, 0.95);
}
