//! Surge alloy under one overdrive projector or dome. Three surge smelters stand in a row below
//! the silicon smelters that feed them. Raw items end in the gaps, one inlet each, and unloaders,
//! which the booster speeds up too, pass them along. The alloy leaves on a line underneath.
//!
//! ```text
//! . SS c SS s SS s SS t WW >    S silicon, A surge, W weaver, U unloader
//! . SS U SS U SS U SS u WW .    c coal, s sand, t thorium, > spare phase fabric
//! AAA U AAA U AAA . DDD .       D dome, or a fifth smelter above a projector
//! AAA U AAA U AAA . DDD .
//! AAA c AAA t AAA l DDD .       c copper, t titanium, l lead
//! <= .. = ... = ... . f . .     = alloy line, f silicon for the dome
//! ```
use super::ctx::{Booster, Ctx, Feed, FeedRef, Out, T};
use crate::consts::{BUS_MAX_PHASE, L, PHASE, R, U};
use crate::types::{Config, Fed, Lay, LayoutArgs, Overdrive};

const DOWN: i32 = 3;
const LOAD: f64 = 0.985;
/// Share of its burn rate that a booster is offered.
const SPARE: f64 = 1.1;
const FABRIC: &str = "phase-fabric";

#[derive(Clone, Debug)]
pub(super) struct Boosted {
    dome: bool,
}

impl Boosted {
    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let find = |block: &str| c.a.fed.stages.iter().position(|s| s.block == block).ok_or("no such machine");
        let (silicon, surge) = (find("silicon-smelter")?, find("surge-smelter")?);
        for x in [0, 4, 8] {
            c.wet_machine(surge, x, 1)?;
        }
        for x in [1, 4, 7, 10] {
            c.wet_machine(silicon, x, 4)?;
        }
        for (x, y) in [(3, 2), (3, 3), (7, 2), (7, 3), (3, 4), (6, 4), (9, 4)] {
            c.put1("unloader", x, y, 0)?;
        }
        let raw = |c: &Ctx, item: &str| c.a.fed.raw[item];
        for (item, x) in [("copper", 3), ("titanium", 7), ("lead", 11)] {
            let rate = raw(c, item);
            inlet(c, item, PHASE, (x, 1), U, rate)?;
        }
        let coal = raw(c, "coal");
        inlet(c, "coal", PHASE, (3, 5), DOWN, coal)?;
        let sand = raw(c, "sand");
        inlet(c, "sand", PHASE, (6, 5), DOWN, sand.min(BUS_MAX_PHASE))?;
        if sand > BUS_MAX_PHASE + 1e-9 {
            inlet(c, "sand", PHASE, (9, 5), DOWN, sand - BUS_MAX_PHASE)?;
        } else {
            c.put1("unloader", 9, 5, 0)?;
        }
        c.boost_targets = c.crafters.clone();

        let rate = c.a.fed.products["surge-alloy"].rate;
        let mut line = Vec::new();
        for x in [9, 5, 1, 0] {
            let t = c.put1(PHASE, x, 0, L)?;
            line.push(c.tag(t, rate.max(12.)));
        }
        c.chain(&line)?;
        outlet(c, "surge-alloy", line[3]);

        let od = c.a.overdrive.clone().ok_or("no booster")?;
        if self.dome {
            let weaver = find("phase-weaver")?;
            c.wet_machine(weaver, 13, 4)?;
            c.boost_targets = c.crafters.clone();
            // Set, or it would hand the dome silicon that the alloy needs.
            let sand = Config { item: Some("sand".into()), ..Default::default() };
            c.put("unloader", 12, 4, 0, Some(sand), 1)?;
            let thorium = raw(c, "thorium");
            inlet(c, "thorium", PHASE, (12, 5), DOWN, thorium)?;
            let spare = c.put1("conveyor", 15, 5, R)?;
            outlet(c, FABRIC, spare);
            let burn = od.fuel["silicon"] * SPARE;
            let fuel = inlet(c, "silicon", "conveyor", (13, 0), U, burn)?;
            let maker = c.bodies[*c.crafters.last().unwrap()].t;
            booster(c, &od, (13, 2), vec![maker, fuel])?;
            c.internal.insert(FABRIC.into());
            c.fuel_spot_count.insert(FABRIC.into(), 1);
        } else {
            c.wet_machine(silicon, 11, 2)?;
            c.boost_targets = c.crafters.clone();
            c.put1("unloader", 12, 4, 0)?;
            // Only conveyors can hand items to an armored one, so the smelter beside it can't. The
            // belt that brings the fuel stands clear of the smelter too.
            let burn = od.fuel[FABRIC] * SPARE;
            let fuel = inlet(c, FABRIC, "armored-conveyor", (13, 4), DOWN, burn)?;
            for y in [3, 2] {
                c.put1("armored-conveyor", 13, y, DOWN)?;
            }
            booster(c, &od, (12, 0), vec![fuel])?;
        }
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }
}

/// Phase fabric under one booster: three columns of two weavers.
///
/// ```text
/// WW U WW s WW . SS <    s sand, t end of the thorium bridge T, S silicon for the dome
/// WW f WW t WW s SS >    f unloader set to phase fabric beside a stop of the line =
/// <. = .t . =. DDD T     U unset unloader, D dome fed by the smelter and a weaver
/// WW f WW t WW DDD .
/// WW U WW s WW DDD .
/// ```
#[derive(Clone, Debug)]
pub(super) struct Weavers {
    dome: bool,
}

fn only(item: &str) -> Option<Config> {
    Some(Config { item: Some(item.into()), ..Default::default() })
}

impl Weavers {
    pub(super) fn place(&self, c: &mut Ctx) -> Result<Lay, String> {
        let find = |block: &str| c.a.fed.stages.iter().position(|s| s.block == block).ok_or("no such machine");
        let weaver = find("phase-weaver")?;
        for x in [0, 3, 6] {
            for y in [3, 0] {
                c.wet_machine(weaver, x, y)?;
            }
        }
        let corner = c.bodies[*c.crafters.last().unwrap()].t;
        let sand = c.a.fed.raw["sand"];
        inlet(c, "sand", PHASE, (5, 4), DOWN, BUS_MAX_PHASE)?;
        inlet(c, "sand", PHASE, (5, 0), U, sand - BUS_MAX_PHASE)?;
        for y in [0, 4] {
            c.put1("unloader", 2, y, 0)?;
        }
        for y in [1, 3] {
            c.put("unloader", 2, y, 0, only(FABRIC), 1)?;
            c.put("unloader", 5, y, 0, only("thorium"), 1)?;
        }
        let rate = c.a.fed.raw["thorium"];
        let entry = inlet(c, "thorium", PHASE, (if self.dome { 11 } else { 8 }, 2), L, rate)?;
        let end = c.put1(PHASE, 4, 2, L)?;
        c.tag(end, rate.max(12.));
        c.link_b(entry, end)?;
        // Fabric would go astray in a last bridge's neighbour, so both sides of it stay empty.
        c.reserved.extend([(3, 2), (5, 2)]);
        let mut line = Vec::new();
        for x in [6, 2, 0] {
            let t = c.put1(PHASE, x, 2, L)?;
            line.push(c.tag(t, 12.));
        }
        c.chain(&line)?;
        outlet(c, FABRIC, line[2]);

        let od = c.a.overdrive.clone().ok_or("no booster")?;
        if self.dome {
            let silicon = find("silicon-smelter")?;
            c.wet_machine(silicon, 9, 3)?;
            c.put("unloader", 8, 3, 0, only("sand"), 1)?;
            let rate = c.a.fed.raw["coal"];
            inlet(c, "coal", "conveyor", (11, 4), L, rate)?;
            let spare = c.put1("conveyor", 11, 3, R)?;
            outlet(c, "silicon", spare);
            c.boost_targets = c.crafters.clone();
            let smelter = c.bodies[*c.crafters.last().unwrap()].t;
            booster(c, &od, (9, 1), vec![corner, smelter])?;
            for res in [FABRIC, "silicon"] {
                c.internal.insert(res.into());
                c.fuel_spot_count.insert(res.into(), 1);
            }
        } else {
            c.boost_targets = c.crafters.clone();
            // The projector stands clear of the weavers, which would feed it their fabric.
            let burn = od.fuel[FABRIC] * SPARE;
            let fuel = inlet(c, FABRIC, "conveyor", (10, 2), U, burn)?;
            booster(c, &od, (9, 3), vec![fuel])?;
            c.reserved.insert((10, 0));
        }
        let nodes = c.place_power(true)?;
        Ok(c.finish(&nodes))
    }
}

fn booster(c: &mut Ctx, od: &Overdrive, (x, y): (i32, i32), feeds: Vec<T>) -> Result<(), String> {
    let t = c.put(&od.block, x, y, 0, None, od.size)?;
    let b = c.body(x, y, od.size, t, None, None, 0);
    c.consumers.push(b);
    let center = |x: i32, y: i32, size: i32| {
        let d = if size % 2 == 0 { 0.5 } else { 0. };
        (f64::from(x) + d, f64::from(y) + d)
    };
    let (bx, by) = center(x, y, od.size);
    for &target in &c.boost_targets {
        let m = &c.bodies[target];
        let (mx, my) = center(m.x, m.y, m.sz);
        if (mx - bx).hypot(my - by) > od.range - 0.25 {
            return Err("not within overdrive range".into());
        }
    }
    let feeds = feeds.into_iter().map(FeedRef::Tile).collect();
    c.boosters.push(Booster { t, feeds });
    Ok(())
}

fn outlet(c: &mut Ctx, item: &str, t: T) {
    c.reserve(t, 1);
    c.outs.insert(item.into(), Out { t, mark: None, side: None });
}

fn inlet(c: &mut Ctx, item: &str, block: &str, (x, y): (i32, i32), dir: i32, rate: f64) -> Result<T, String> {
    let t = c.put1(block, x, y, dir)?;
    if block == PHASE {
        c.tag(t, rate.max(12.));
    }
    c.reserve(t, -1);
    c.items.entry(item.into()).or_default().push(Feed { t, rate });
    Ok(t)
}

/// Whether `fed` runs this recipe, `boost` times as fast as usual.
fn runs(fed: &Fed, boost: f64, block: &str, size: i32, out: (&str, f64), inputs: &[(&str, f64)]) -> bool {
    let near = |rate: Option<&f64>, want: f64| rate.is_some_and(|r| (r - want * boost).abs() < 1e-6);
    fed.stages.iter().any(|s| {
        s.block == block
            && s.size == size
            && !s.random
            && s.lane.is_none()
            && s.liquid_inputs.is_empty()
            && s.item_outputs.len() == 1
            && near(s.item_outputs.get(out.0), out.1)
            && s.inputs.len() == inputs.len()
            && inputs.iter().all(|(k, v)| near(s.inputs.get(*k), *v))
    })
}

/// The module for this copy, if a projector or dome drives the standard recipes.
pub(crate) fn boosted_alloy(fed: &Fed, od: &Overdrive) -> Option<Lay> {
    let boost = fed.stages.iter().find(|s| s.block == "surge-smelter")?.boost;
    let dome = od.block == "overdrive-dome";
    let known = runs(fed, boost, "silicon-smelter", 2, ("silicon", 1.5), &[("coal", 1.5), ("sand", 3.)])
        && runs(
            fed,
            boost,
            "surge-smelter",
            3,
            ("surge-alloy", 0.8),
            &[("copper", 2.4), ("lead", 3.2), ("titanium", 1.6), ("silicon", 2.4)],
        );
    let fuel: Vec<&str> = od.internal.iter().flat_map(|m| m.keys()).map(String::as_str).collect();
    let (stages, products, raw) = if dome {
        let weaver = runs(fed, boost, "phase-weaver", 2, (FABRIC, 0.5), &[("sand", 5.), ("thorium", 2.)]);
        let own = weaver && fuel == [FABRIC] && od.fuel.len() == 2 && od.fuel.contains_key("silicon");
        if !own || fed.products.get(FABRIC)?.rate > 1e-9 {
            return None;
        }
        (3, 2, 6)
    } else {
        if od.block != "overdrive-projector" || !fuel.is_empty() || od.fuel.keys().ne([FABRIC]) {
            return None;
        }
        (2, 1, 5)
    };
    let rate = fed.products.get("surge-alloy")?.rate;
    let smelters = if dome { 4. } else { 5. };
    if !known
        || fed.why.is_some()
        || !fed.liquids.is_empty()
        || fed.stages.len() != stages
        || fed.products.len() != products
        || fed.raw.len() != raw
        || rate > LOAD * boost * (0.8_f64 * 3.).min(smelters * 0.5)
        || fed.raw.iter().any(|(k, &r)| r > if k == "sand" { 2. } else { 1. } * BUS_MAX_PHASE)
    {
        return None;
    }
    let mut args = LayoutArgs::from_fed(fed);
    args.overdrive = Some(od.clone());
    args.optimize_grid = true;
    args.split_raw = true;
    args.flush_phase = true;
    super::layout_inner(&fed.stages, &args, Some(super::Row::Boosted(Boosted { dome }))).ok().flatten()
}

/// Weavers under a booster for this copy, if they make nothing but phase fabric and its fuel.
pub(crate) fn boosted_fabric(fed: &Fed, od: &Overdrive) -> Option<Lay> {
    let boost = fed.stages.iter().find(|s| s.block == "phase-weaver")?.boost;
    let dome = od.block == "overdrive-dome";
    let fuel: Vec<&str> = od.internal.iter().flat_map(|m| m.keys()).map(String::as_str).collect();
    let fits = if dome {
        runs(fed, boost, "silicon-smelter", 2, ("silicon", 1.5), &[("coal", 1.5), ("sand", 3.)])
            && fuel.len() == 2
            && fuel.contains(&FABRIC)
            && fuel.contains(&"silicon")
            && fed.products.get("silicon").is_some_and(|p| p.rate <= 1e-9)
            && (fed.stages.len(), fed.products.len(), fed.raw.len()) == (2, 2, 3)
    } else {
        od.block == "overdrive-projector"
            && fuel.is_empty()
            && od.fuel.keys().eq([FABRIC])
            && (fed.stages.len(), fed.products.len(), fed.raw.len()) == (1, 1, 2)
    };
    let (sand, thorium) = (*fed.raw.get("sand")?, *fed.raw.get("thorium")?);
    if !fits
        || !runs(fed, boost, "phase-weaver", 2, (FABRIC, 0.5), &[("sand", 5.), ("thorium", 2.)])
        || fed.why.is_some()
        || !fed.liquids.is_empty()
        || thorium / 4. > LOAD * boost * 3.
        || sand <= BUS_MAX_PHASE + 0.1
        || sand > 2. * BUS_MAX_PHASE + 1e-9
    {
        return None;
    }
    let mut args = LayoutArgs::from_fed(fed);
    args.overdrive = Some(od.clone());
    args.optimize_grid = true;
    args.split_raw = true;
    args.flush_phase = true;
    super::layout_inner(&fed.stages, &args, Some(super::Row::Weavers(Weavers { dome }))).ok().flatten()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{FeedOpts, Stage};
    use crate::{feed, plan};
    use indexmap::indexmap;

    fn request(rate: f64, dome: bool) -> (Fed, Overdrive) {
        let boost = if dome { 2.475 } else { 2.23 };
        let stage = |block: &str, out: &str, size: i32, made: f64, inputs: &[(&str, f64)]| Stage {
            block: block.into(),
            key: block.into(),
            out: out.into(),
            size,
            count: 1.,
            power: true,
            boost,
            inputs: inputs.iter().map(|(k, v)| (k.to_string(), v * boost)).collect(),
            item_outputs: indexmap! { out.to_string() => made * boost },
            ..Default::default()
        };
        let mut stages = vec![
            stage("silicon-smelter", "silicon", 2, 1.5, &[("coal", 1.5), ("sand", 3.)]),
            stage(
                "surge-smelter",
                "surge-alloy",
                3,
                0.8,
                &[("copper", 2.4), ("lead", 3.2), ("titanium", 1.6), ("silicon", 2.4)],
            ),
        ];
        let mut targets = indexmap! { "surge-alloy".to_string() => rate };
        let mut od = Overdrive {
            block: "overdrive-projector".into(),
            size: 2,
            mult: 2.25,
            range: 12.5,
            fuel: indexmap! { FABRIC.into() => 0.15 },
            ..Default::default()
        };
        if dome {
            stages.push(stage("phase-weaver", FABRIC, 2, 0.5, &[("sand", 5.), ("thorium", 2.)]));
            targets.insert(FABRIC.into(), 0.);
            od = Overdrive {
                block: "overdrive-dome".into(),
                size: 3,
                mult: 2.5,
                range: 25.,
                fuel: indexmap! { FABRIC.into() => 0.2, "silicon".into() => 0.2 },
                internal: Some(indexmap! { FABRIC.into() => 0.55 }),
                ..Default::default()
            };
        }
        let primary = stages.iter().map(|s| (s.out.clone(), s.key.clone())).collect();
        let p = plan(&stages, &targets, &primary, &Default::default()).unwrap();
        let extra = od.internal.clone().unwrap_or_default();
        (feed(&p, 1., &FeedOpts { extra, ..Default::default() }), od)
    }

    #[test]
    fn one_booster_covers_a_block_with_one_part_full_inlet_per_item() {
        for (rate, dome) in [(4., false), (5., false), (5.2, false), (4., true), (4.8, true)] {
            let (fed, od) = request(rate, dome);
            let lay = boosted_alloy(&fed, &od).unwrap_or_else(|| panic!("{rate} {dome}: {fed:?}"));
            assert!(lay.width * lay.height <= 96, "{}x{}", lay.width, lay.height);
            assert!(crate::pack_inlets::inlets_packed(&lay));
            assert_eq!(lay.ports.overdrive.as_ref().unwrap().targets.len(), 8);
            for (item, need) in &fed.raw {
                let got = lay.ports.items[item].iter().map(|p| p.rate).sum::<f64>();
                assert!((got - need).abs() < 1e-6, "{item}");
            }
            let fuel = if dome { "silicon" } else { FABRIC };
            assert!((lay.ports.items[fuel][0].rate - 1.1 * od.fuel[fuel]).abs() < 1e-6);
        }
        let (fed, od) = request(5.5, false);
        assert!(boosted_alloy(&fed, &od).is_none());
    }

    fn fabric(rate: f64, dome: bool) -> (Fed, Overdrive) {
        let (_, mut od) = request(4., dome);
        let boost = if dome { 2.475 } else { 2.23 };
        let stage = |block: &str, out: &str, need: f64, made: f64, inputs: [(&str, f64); 2]| Stage {
            block: block.into(),
            key: block.into(),
            out: out.into(),
            size: 2,
            count: need / made / boost,
            power: true,
            boost,
            inputs: inputs.iter().map(|(k, v)| (k.to_string(), v * boost)).collect(),
            item_outputs: indexmap! { out.to_string() => made * boost },
            ..Default::default()
        };
        let mut stages = vec![stage("phase-weaver", FABRIC, rate + if dome { 0.55 } else { 0. }, 0.5, [("sand", 5.), ("thorium", 2.)])];
        let mut targets = indexmap! { FABRIC.to_string() => rate };
        if dome {
            stages.push(stage("silicon-smelter", "silicon", 0.55, 1.5, [("coal", 1.5), ("sand", 3.)]));
            targets.insert("silicon".into(), 0.);
            od.internal = Some(indexmap! { FABRIC.into() => 0.55, "silicon".into() => 0.55 });
        }
        let primary = stages.iter().map(|s| (s.out.clone(), s.key.clone())).collect();
        let p = plan(&stages, &targets, &primary, &Default::default()).unwrap();
        let extra = od.internal.clone().unwrap_or_default();
        (feed(&p, 1., &FeedOpts { extra, ..Default::default() }), od)
    }

    #[test]
    fn boosted_weavers_take_one_thorium_inlet_and_at_most_one_part_full_sand_inlet() {
        for (rate, dome) in [(4., false), (6., false), (4.2, true), (5.3, true)] {
            let (fed, od) = fabric(rate, dome);
            let lay = boosted_fabric(&fed, &od).unwrap_or_else(|| panic!("{rate} {dome}: {fed:?}"));
            assert_eq!((lay.width, lay.height), (if dome { 12 } else { 11 }, 5));
            assert!(crate::pack_inlets::inlets_packed(&lay));
            assert_eq!(lay.ports.items["thorium"].len(), 1);
            assert_eq!(lay.ports.overdrive.as_ref().unwrap().targets.len(), if dome { 7 } else { 6 });
        }
        let (fed, od) = fabric(6.5, false);
        assert!(boosted_fabric(&fed, &od).is_none());
    }
}
