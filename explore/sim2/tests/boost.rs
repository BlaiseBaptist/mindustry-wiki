//! Projectors and domes: what their speed really is.
use sim2::*;

/// Kilns beside a booster; one is placed before it and one after, which sets who is updated first.
fn around(booster: Block, fed: bool) -> World {
    let mut site = Site::default();
    site.places.push(Place::new(Block::Kiln, 0, 0, 0));
    site.places.push(Place::new(booster, 2, 0, 0));
    site.places.push(Place::new(Block::Kiln, 5, 0, 0));
    site.grid = vec![0, 1, 2];
    let mut w = World::new(&site, &Options::default()).unwrap();
    if fed {
        w.put(1, PHASE, 10);
        if booster == Block::Dome {
            w.put(1, SILICON, 10);
        }
    }
    w
}

#[test]
fn speeds() {
    for (booster, fed) in [(Block::Projector, false), (Block::Projector, true), (Block::Dome, true), (Block::Dome, false)] {
        let mut w = around(booster, fed);
        let mut seen = vec![];
        for t in 1..=2400 {
            w.tick();
            if t >= 1000 {
                seen.push((w.speed(0), w.speed(2)));
            }
        }
        let sum = |f: &dyn Fn(&(f32, f32)) -> f32| seen.iter().map(|x| f(x) as f64).sum::<f64>();
        let gaps = |f: &dyn Fn(&(f32, f32)) -> f32| seen.iter().filter(|x| f(x) == 1.0).count();
        let (n, full) = (seen.len(), match (booster, fed) {
            (Block::Projector, false) => 1.5,
            (Block::Projector, true) => 2.25,
            (_, true) => 2.5,
            _ => 1.0,
        });
        assert!((sum(&|x| x.0) / n as f64 - full).abs() < 1e-6, "{}", booster.name());
        // The heat never quite reaches 1, so a charge takes 61 ticks. The boost lasts 61 updates: for what is updated
        // after the projector it is away for the last.
        assert!(fed || booster == Block::Projector || gaps(&|x| x.1) == n);
        assert!(!fed && booster == Block::Dome || (gaps(&|x| x.0), gaps(&|x| x.1)) == (0, n / 61 + 1), "{}", booster.name());
    }
}

/// A kiln with a dome beside it, whose phase fabric and silicon come on belts.
#[test]
fn searches_know_domes() {
    let p = print::Print::parse(r#"{"name":"dome","tiles":[{"block":"kiln","x":0,"y":0,"rot":0},{"block":"overdrive-dome","x":3,"y":0,"rot":0},
        {"block":"titanium-conveyor","x":-1,"y":0,"rot":0},{"block":"titanium-conveyor","x":-1,"y":1,"rot":0},{"block":"titanium-conveyor","x":0,"y":-1,"rot":3},
        {"block":"conveyor","x":6,"y":0,"rot":2},{"block":"conveyor","x":6,"y":1,"rot":2},{"block":"power-node","x":2,"y":0,"rot":0,"links":[[0,0],[3,0]]}],
        "inlets":[{"item":"lead","x":-1,"y":0,"from":"west","rate":5},{"item":"sand","x":-1,"y":1,"from":"west","rate":5},
        {"item":"phase-fabric","x":6,"y":0,"from":"east","rate":0.2},{"item":"silicon","x":6,"y":1,"from":"east","rate":0.2}],
        "outlets":[{"x":0,"y":-1,"side":"south"}],"want":4.95}"#).unwrap();
    let r = p.measure(&Options::default(), 1200).unwrap();
    assert_eq!(r.status, "ok", "{r:?}");
    let few = adversary::Effort { beams: 20, ..adversary::Effort::default() };
    let o = Options { feed: FeedCount::Pattern, exact_clock: true, ..Options::default() };
    let mut cases = vec![(o.clone(), true)];
    for i in [LEAD, SAND, PHASE, SILICON] {
        let mut o = o.clone();
        o.extra[i as usize] = 0.9;
        cases.push((o, false));
    }
    std::thread::scope(|s| for (o, good) in cases {
        let p = &p;
        s.spawn(move || {
            let w = p.world(&o).unwrap();
            let f = adversary::search(|_| w.clone(), few, 1).failure;
            assert_eq!(f.is_none(), good, "{:?} {f:?}", o.extra);
        });
    });
    assert!(p.forever(&Options::default(), 1000).is_err());
}
