//! Unit factories and reconstructors: the speeds of model/UNITS.md on claude/bend2-units, whole chains, and hostile supply.
use sim2::print::Print;
use sim2::*;

/// A factory with reconstructors behind it, all in a row that points east; stocks are filled every tick.
fn row(factory: Block, unit: u8, steps: usize, ticks: u64) -> (Vec<u64>, u64) {
    let all = [Block::Additive, Block::Multiplicative, Block::Exponential, Block::Tetrative];
    let mut site = Site::default();
    let mut x = 0;
    for b in [factory].iter().chain(&all[..steps]) {
        let mut p = Place::new(*b, x, -b.size() / 2, 0);
        p.unit = (*b == factory).then_some(unit);
        site.grid.push(site.places.len());
        site.places.push(p);
        x += b.size();
    }
    let o = Options { power_first: true, ..Options::default() };
    let mut w = World::new(&site, &o).unwrap();
    let mut last = 0;
    for _ in 0..ticks {
        for (b, p) in site.places.iter().enumerate() {
            let kind = p.block.plant().unwrap();
            for &(i, _) in kind.plan(p.unit).unwrap().takes {
                w.put(b, i, kind.room(i) as u32 - w.holds(b)[i as usize]);
            }
            if let Some((l, _)) = kind.drinks {
                w.fill(b, l, kind.tank - w.liquids(b)[l as usize - ITEMS]);
            }
        }
        let before: u64 = w.units().iter().sum();
        w.tick();
        if w.units().iter().sum::<u64>() > before {
            last = w.now as u64;
        }
    }
    assert!(w.starved().iter().all(|&s| s == 0));
    (w.units().to_vec(), last)
}

#[test]
fn a_factory_takes_its_time_and_18_ticks() {
    for (factory, unit, time) in [(Block::GroundFactory, 0, 900), (Block::GroundFactory, 5, 600), (Block::GroundFactory, 10, 2400), (Block::AirFactory, 15, 900),
        (Block::AirFactory, 20, 2100), (Block::NavalFactory, 25, 2700), (Block::NavalFactory, 30, 2100)] {
        let (units, last) = row(factory, unit, 0, 10 * (time + 18));
        assert_eq!((units[unit as usize], units.iter().sum::<u64>(), last), (10, 10, 10 * (time + 18)));
    }
}

#[test]
fn units_go_through_every_step() {
    for (factory, unit) in [(Block::GroundFactory, 0), (Block::GroundFactory, 5), (Block::GroundFactory, 10), (Block::AirFactory, 15), (Block::AirFactory, 20), (Block::NavalFactory, 25), (Block::NavalFactory, 30)] {
        for steps in 1..=4 {
            let (units, _) = row(factory, unit, steps, 30_000);
            assert!(units[unit as usize + steps] > 0 && units.iter().sum::<u64>() == units[unit as usize + steps], "{} {units:?}", units::UNITS[unit as usize]);
        }
    }
}

const DAGGERS: &str = r#"{"name":"daggers","tiles":[{"block":"ground-factory","x":0,"y":0,"rot":0,"unit":"dagger"},{"block":"titanium-conveyor","x":-1,"y":0,"rot":0},
    {"block":"titanium-conveyor","x":-1,"y":1,"rot":0},{"block":"power-node","x":-1,"y":2,"rot":0,"links":[[0,0]]}],
    "inlets":[{"item":"silicon","x":-1,"y":0,"from":"west","rate":0.6536},{"item":"lead","x":-1,"y":1,"from":"west","rate":0.6536}],"outlets":[],"want":0.0653}"#;

#[test]
fn searches_know_units() {
    let p = Print::parse(DAGGERS).unwrap();
    let r = p.measure(&Options::default(), 3600).unwrap();
    assert_eq!(r.status, "ok", "{r:?}");
    assert_eq!(p.measure(&Options { supply: 0.9, ..Options::default() }, 3600).unwrap().status, "short");
    assert_eq!(Print::parse(&p.json()).unwrap().tiles, p.tiles);
    let few = adversary::Effort { beams: 20, ..adversary::Effort::default() };
    for (supply, good) in [(1.0, true), (0.9, false)] {
        let o = Options { feed: FeedCount::Pattern, exact_clock: true, supply, timing: Timing::Nominal, ..Options::default() };
        let w = p.world(&o).unwrap();
        let f = adversary::search(|_| w.clone(), few, 1).failure;
        assert_eq!(f.is_none(), good, "{supply} {f:?}");
        assert!(w.apart().is_err());
    }
}
