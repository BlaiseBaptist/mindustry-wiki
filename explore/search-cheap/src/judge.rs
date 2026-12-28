//! Does a print work? `sim2 drift` as a library, at every setting of rule R1.
use touch::{*, drift::{drift, Drift}, orders::Orders, print::Print};

#[derive(Clone, Copy, Debug)]
pub struct Setting { pub coal: f64, pub sand: f64, pub via: Via }

/// What an inlet block carries: 30/s on a phase conveyor, else what the titanium belt outside brings.
pub fn carries(p: &Print, i: usize) -> f64 {
    let i = &p.inlets[i];
    let phase = p.tiles.iter().chain(&p.outside).any(|t| t.x == i.x && t.y == i.y && t.block == Block::Phase);
    if phase { 30.0 } else { 11.0 }
}

/// Factors on coal and sand; 0: as much as the inlet carries. The ones that weak prints fail come first.
pub const FACTORS: [(f64, f64); 21] = [(0., 0.), (1.02, 1.02), (1.1, 1.1), (1.1, 1.), (1., 1.1), (1., 1.), (0., 1.), (1., 0.), (1.01, 1.01), (1.05, 1.05), (1.2, 1.2), (1.5, 1.5),
    (1.01, 1.), (1.02, 1.), (1.05, 1.), (1.5, 1.), (3., 1.), (1., 1.01), (1., 1.02), (1., 1.05), (1., 1.8)];

pub fn settings() -> Vec<Setting> {
    [Via::Direct, Via::Belt].iter().flat_map(|&via| FACTORS.map(|(coal, sand)| Setting { coal, sand, via })).collect()
}

#[derive(Clone, Debug, PartialEq)]
pub enum Verdict { Good, Bad(String), Open(String), /** an undecided tile, by its number in the site */ Touch(usize, usize) }

/// `spare`: smelters that needn't run. They may all run slower instead.
fn verdict(d: &Drift, end: u64, spare: u64) -> Verdict {
    if let Some((b, asks)) = d.touched { return Verdict::Touch(b, asks); }
    if d.leak.is_some() { return Verdict::Bad("leak".into()); }
    let late = d.idle_after(d.ticks / 2).saturating_sub(spare * (d.ticks - d.ticks / 2));
    match &d.repeat {
        Some(r) if r.idle.iter().sum::<u64>() <= spare * r.ticks => Verdict::Good,
        Some(r) => Verdict::Bad(if r.silicon == 0 { "jam" } else { "pauses" }.into()),
        // More than a hundredth of the time of one smelter lost, over the second half of 50,000 ticks or more.
        None if d.ticks >= 50_000 && late * 200 > d.ticks => Verdict::Bad("pauses all the time, no repeat".into()),
        // A tenth of one smelter's time between ticks 5,000 and 10,000 (tanks fill within about 1,000).
        None if d.ticks == 10_080 && late * 20 > d.ticks => Verdict::Bad("pauses all the time, no repeat".into()),
        None if d.ticks < end || end == 50_000 || end == 10_000 => Verdict::Open("budget".into()),
        None if late == 0 => Verdict::Good,
        None => Verdict::Bad("pauses, no repeat".into()),
    }
}

/// The print with the rates of a setting.
pub fn at(p: &Print, s: &Setting) -> Print {
    let mut q = p.clone();
    for i in 0..q.inlets.len() {
        let (f, c) = (if q.inlets[i].item == COAL { s.coal } else { s.sand }, carries(p, i));
        q.inlets[i].rate = if f == 0. { c } else { (q.inlets[i].rate * f).min(c) };
    }
    q
}

/// One setting: `orders` 0: only the first order; else every order, in at most that many runs.
/// `used`: after a refusal, the outlets through which anything went (bits, in the order of the print).
pub fn check(p: &Print, s: &Setting, end: u64, budget: u64, orders: usize, used: &mut u64) -> Verdict {
    *used = u64::MAX;
    // An unlinked phase conveyor takes only from a phase conveyor outside, which sim2 places above 11/s or with `Via::Belt`.
    let end_of_link = p.inlets.iter().any(|i| p.tiles.iter().any(|t| t.x == i.x && t.y == i.y && t.block == Block::Phase && t.to.is_none()));
    let o = Options { exact_clock: true, via: if end_of_link { Via::Belt } else { s.via }, ..Options::default() };
    let q = at(p, s);
    let (mut site, notes) = match q.site(&o) { Ok(x) => x, Err(e) => return Verdict::Bad(format!("site: {e}")) };
    // sim2 also names the outside phase conveyor of an inlet when it stands beside a sink, but a linked one only gives to its link.
    let notes: Vec<_> = notes.into_iter().filter(|n| !n.starts_with("phase-conveyor") && !n.starts_with("bridge-conveyor")).collect();
    if !notes.is_empty() { return Verdict::Open(format!("site: {}", notes[0])); }
    // An unfinished print: the grid reaches everything.
    if q.frame.is_some() { for (i, t) in q.tiles.iter().enumerate() { if t.block.uses_power() && t.refuses == 0 { site.grid.push(i); } } }
    let spare = (p.smelters() as f64 - p.want / 1.5).round() as u64;
    // A first look at an unfinished print: the order as placed, all counters 0. One order that fails is enough to refuse.
    if orders == 0 && q.frame.is_some() {
        let w = match touch::World::new(&site, &touch::Options { neighbors: touch::Neighbors::Placed, counters: touch::Counters::Zero, ..o.clone() }) { Ok(w) => w, Err(e) => return Verdict::Bad(format!("world: {e}")) };
        return verdict(&drift(w, end, budget, false), end, spare);
    }
    let all = match Orders::new(&site, &o) { Ok(x) => x, Err(e) => return Verdict::Bad(format!("world: {e}")) };
    // A smelter marked with `refuses` stands there without power, as a store.
    if all.world(0).powered().iter().zip(site.places.iter().filter(|t| t.block == Block::Smelter)).any(|(&on, t)| on != (t.refuses == 0)) { return Verdict::Bad("no power".into()); }
    let whole = match all.whole() {
        Ok(w) => w,
        // plastanium conveyors: one by one
        Err(_) => {
            let n = all.count().min(orders.max(1) as u128);
            for i in 0..n { let v = verdict(&drift(all.world(i), end, budget, false), end, spare); if v != Verdict::Good { return v; } }
            return if n < all.count() && orders > 0 { Verdict::Open("orders".into()) } else { Verdict::Good };
        }
    };
    if orders == 0 {
        let d = drift(all.first(&whole), end, budget, false);
        *used = d.end.as_ref().unwrap().voids().iter().enumerate().filter(|(_, v)| v.iter().any(|&n| n > 0)).fold(0, |a, (i, _)| a | 1 << i);
        return verdict(&d, end, spare);
    }
    let (mut todo, mut runs, mut open) = (vec![whole], 0, None);
    while let Some(part) = todo.pop() {
        if runs == orders { return Verdict::Open(format!("{} orders left", part.count() + todo.iter().map(|p| p.count()).sum::<u128>())); }
        runs += 1;
        let mut d = drift(all.first(&part), end, budget, false);
        match verdict(&d, end, spare) { Verdict::Good => {} v @ (Verdict::Bad(_) | Verdict::Touch(..)) => return v, v => open = Some(v) }
        let covered = all.covered(&part, &d.end.take().unwrap());
        todo.extend(part.without(&covered));
    }
    open.unwrap_or(Verdict::Good)
}

/// Every setting, quick refusals first. The text says where it failed.
/// `hint`: the setting that refused the last placement order of the same print, tried first and at full length.
/// Length in ticks, ticks simulated at most, runs for all orders (0: the first order only).
pub const STAGES: [(u64, u64, usize); 5] = [(5_000, 5_000, 0), (10_000, 10_000, 0), (50_000, 50_000, 0), (10_000_000_000, 3_000_000, 0), (10_000_000_000, 100_000_000, 20_000)];

pub fn judge(p: &Print, runs: usize, hint: &mut Option<Setting>, used: &mut u64) -> Verdict {
    let all = settings();
    if let Some(s) = *hint {
        for (end, budget) in [(10_000, 10_000), (50_000, 50_000), (10_000_000_000, 3_000_000)] {
            if let Verdict::Bad(e) = check(p, &s, end, budget, 0, used) { return Verdict::Bad(format!("{e} at coal {} sand {} {:?}", s.coal, s.sand, s.via)); }
        }
    }
    for (end, budget, orders) in STAGES {
        let orders = orders.min(runs);
        // runs 0: a short look only
        if runs == 0 && end > 5_000 { return Verdict::Good; }
        let mut open = None;
        for s in &all {
            match check(p, s, end, budget, orders, used) {
                Verdict::Good => {}
                Verdict::Bad(e) => {
                    *hint = Some(*s);
                    // 5,000 ticks may not be enough to start up
                    if end == 5_000 && e == "pauses, no repeat" { break; }
                    return Verdict::Bad(format!("{e} at coal {} sand {} {:?}{}", s.coal, s.sand, s.via, if orders > 0 { " in some order" } else { "" }));
                }
                v => open = Some(match v { Verdict::Open(e) => Verdict::Open(format!("{e} at coal {} sand {} {:?}", s.coal, s.sand, s.via)), v => v }),
            }
        }
        if orders > 0 { if let Some(v) = open { return v; } }
    }
    Verdict::Good
}
