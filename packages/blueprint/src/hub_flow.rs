//! Whether two products of one hub keep their labelled rates when they share a scarce raw item.
//!
//! A bus feeds its rows in order, so [`crate::plan::feed`] can hold every product but the last to
//! its share and leave the rest to that one. A hub has no such order: its unloaders hand a scarce
//! item to whichever machine has room, and a machine with spare capacity takes what another product
//! needs. [`contested`] finds those plans. Some hubs still split the item correctly, so
//! [`starves`] plays the vault, its unloaders and its machines through before giving one up.

use std::collections::HashMap;

use crate::consts::DIRS;
use crate::js;
use crate::types::{Fed, Lay, Pt, Stage};

/// Whether products share a raw item that nothing divides between them. Sharing is safe if each
/// product runs whole machines or is held to its rate by a raw item of its own.
pub(crate) fn contested(fed: &Fed) -> bool {
    let users = |k: &str| fed.stages.iter().filter(|s| s.inputs.contains_key(k)).count();
    let exported = |s: &Stage| s.item_outputs.keys().any(|k| fed.products.contains_key(k));
    let held = |s: &Stage| {
        s.run.is_none_or(|run| run >= s.count - 1e-6)
            || s.inputs.keys().any(|k| fed.raw.contains_key(k) && users(k) == 1)
    };
    fed.raw.keys().any(|k| {
        let sharing: Vec<&Stage> = fed.stages.iter().filter(|s| s.inputs.contains_key(k)).collect();
        sharing.iter().filter(|s| exported(s)).count() > 1 && !sharing.iter().all(|s| held(s))
    })
}

/// Items the game ranks for an unloader's rotation, in its content order.
const ITEMS: &[&str] = &[
    "copper",
    "lead",
    "metaglass",
    "graphite",
    "sand",
    "coal",
    "titanium",
    "thorium",
    "scrap",
    "silicon",
    "plastanium",
    "phase-fabric",
    "surge-alloy",
    "spore-pod",
    "blast-compound",
    "pyratite",
];
/// Ticks between an unloader's items.
const UNLOAD: f64 = 60.0 / 11.0;
const SECONDS: usize = 1200;

type Stock = [i32; ITEMS.len()];

fn id(item: &str) -> Option<usize> {
    ITEMS.iter().position(|i| *i == item)
}

/// A vault, or a crafter with its recipe.
struct Holder {
    items: Stock,
    cap: i32,
    recipe: Option<Recipe>,
}

struct Recipe {
    needs: Stock,
    /// Crafts per tick.
    speed: f64,
    progress: f64,
    product: String,
    makes: f64,
    made: f64,
}

struct Slot {
    holder: usize,
    storage: bool,
    can_load: bool,
    can_unload: bool,
    load: f64,
    idle: i64,
}

struct Unloader {
    slots: Vec<Slot>,
    timer: f64,
    last: usize,
}

enum Part {
    Crafter(usize),
    Unloader(Unloader),
}

fn takes(h: &Holder, item: usize) -> bool {
    h.recipe.as_ref().is_some_and(|r| r.needs[item] > 0) && h.items[item] < h.cap
}

fn fill(h: &Holder, item: usize) -> f64 {
    f64::from(h.items[item]) / f64::from(h.cap)
}

/// One tick of the game's `Unloader`.
fn unload(u: &mut Unloader, holders: &mut [Holder]) {
    u.timer += 1.0;
    if u.timer < UNLOAD || u.slots.len() < 2 {
        return;
    }
    let mut item = None;
    for i in 0..ITEMS.len() {
        let k = (u.last + i + 1) % ITEMS.len();
        let (mut from, mut to, mut pair) = (false, false, false);
        for s in &mut u.slots {
            let h = &holders[s.holder];
            s.can_load = takes(h, k);
            s.can_unload = h.items[k] > 0;
            pair |= from && s.can_load || to && s.can_unload;
            from |= s.can_unload;
            to |= s.can_load;
        }
        if pair {
            item = Some(k);
            break;
        }
    }
    let Some(k) = item else {
        u.timer = u.timer.min(UNLOAD);
        return;
    };
    u.last = k;
    for s in &mut u.slots {
        s.load = fill(&holders[s.holder], k);
        s.idle += 1;
    }
    u.slots.sort_by(|a, b| {
        let rank = |s: &Slot| (s.storage, s.can_unload && !s.can_load, s.can_unload || !s.can_load);
        rank(a)
            .cmp(&rank(b))
            .then(a.load.total_cmp(&b.load))
            .then(b.idle.cmp(&a.idle))
    });
    while u.timer >= UNLOAD {
        let to = u.slots.iter().position(|s| s.can_load && takes(&holders[s.holder], k));
        let from = u.slots.iter().rposition(|s| s.can_unload && holders[s.holder].items[k] > 0);
        let (Some(to), Some(from)) = (to, from) else { break };
        let (a, b) = (u.slots[from].holder, u.slots[to].holder);
        if u.slots[from].can_load && fill(&holders[a], k) == fill(&holders[b], k) {
            break;
        }
        holders[b].items[k] += 1;
        holders[a].items[k] -= 1;
        u.slots[from].idle = 0;
        u.slots[to].idle = 0;
        u.timer -= UNLOAD;
    }
    u.timer = u.timer.min(UNLOAD);
}

fn craft(h: &mut Holder, count: bool) {
    let Some(r) = &mut h.recipe else { return };
    if r.needs.iter().zip(&h.items).any(|(n, have)| have < n) {
        return;
    }
    r.progress += r.speed;
    if r.progress >= 1.0 {
        r.progress %= 1.0;
        for (have, n) in h.items.iter_mut().zip(&r.needs) {
            *have -= n;
        }
        if count {
            r.made += r.makes;
        }
    }
}

/// A stage's recipe in whole items per craft.
fn recipe(s: &Stage) -> Option<Recipe> {
    let (product, &rate) = s.item_outputs.first()?;
    let unit = s.inputs.values().copied().fold(rate, f64::min);
    let mut needs = [0; ITEMS.len()];
    for (k, r) in &s.inputs {
        needs[id(k)?] = (r / unit).round() as i32;
    }
    Some(Recipe {
        needs,
        speed: unit / 60.0,
        progress: 0.0,
        product: product.clone(),
        makes: (rate / unit).round(),
        made: 0.0,
    })
}

/// Whether a hub with a [`contested`] raw item misses a labelled rate. `true` if it can't tell.
pub(crate) fn starves(lay: &Lay, fed: &Fed) -> bool {
    if !lay.tiles.iter().any(|t| t.block == "unloader") || !contested(fed) {
        return false;
    }
    output(lay, fed).is_none_or(|made| {
        fed.products.iter().any(|(res, p)| {
            let got = made.get(res).copied().unwrap_or(0.0);
            // The simulated window may start or end within a batch.
            got < p.rate * 0.98 || !p.at_least && got > p.rate * 1.01 + 0.005
        })
    })
}

/// Items/s of each product over the second half of the run.
fn output(lay: &Lay, fed: &Fed) -> Option<HashMap<String, f64>> {
    let mut holders: Vec<Holder> = Vec::new();
    let mut at: HashMap<Pt, usize> = HashMap::new();
    let mut parts = Vec::new();
    let mut vault = None;
    for t in &lay.tiles {
        let cap = match t.block.as_str() {
            "vault" => 1000,
            "container" => 300,
            _ => 10,
        };
        let recipe = if cap > 10 {
            // Which vault an inlet serves would need its route.
            if vault.replace(holders.len()).is_some() {
                return None;
            }
            None
        } else if let Some(s) = fed.stages.iter().find(|s| s.block == t.block) {
            parts.push((t, Some(holders.len())));
            Some(recipe(s)?)
        } else {
            if t.block == "unloader" {
                if t.config.as_ref().is_some_and(|c| c.item.is_some()) {
                    return None;
                }
                parts.push((t, None));
            }
            continue;
        };
        let lo = js::lo(t.size);
        for x in 0..t.size {
            for y in 0..t.size {
                at.insert([t.x - lo + x, t.y - lo + y], holders.len());
            }
        }
        holders.push(Holder {
            items: [0; ITEMS.len()],
            cap,
            recipe,
        });
    }
    let vault = vault?;
    // The game updates buildings in the order they were placed.
    let mut parts: Vec<Part> = parts
        .into_iter()
        .map(|(t, crafter)| {
            if let Some(h) = crafter {
                return Part::Crafter(h);
            }
            let mut slots: Vec<Slot> = Vec::new();
            for [dx, dy] in DIRS {
                if let Some(&holder) = at.get(&[t.x + dx, t.y + dy]) {
                    if !slots.iter().any(|s| s.holder == holder) {
                        slots.push(Slot {
                            holder,
                            storage: holder == vault,
                            can_load: false,
                            can_unload: false,
                            load: 0.0,
                            idle: 0,
                        });
                    }
                }
            }
            Part::Unloader(Unloader {
                slots,
                timer: 0.0,
                last: 0,
            })
        })
        .collect();
    let mut feeds = Vec::new();
    for (res, ports) in &lay.ports.items {
        let rate = js::sum(ports.iter().map(|p| p.rate));
        feeds.push((id(res)?, rate / 60.0, 0.0));
    }
    let ticks = SECONDS * 60;
    for tick in 0..ticks {
        for (item, rate, waiting) in &mut feeds {
            *waiting += *rate;
            while *waiting >= 1.0 && holders[vault].items[*item] < holders[vault].cap {
                holders[vault].items[*item] += 1;
                *waiting -= 1.0;
            }
            *waiting = waiting.min(5.0);
        }
        for part in &mut parts {
            match part {
                Part::Crafter(h) => craft(&mut holders[*h], tick >= ticks / 2),
                Part::Unloader(u) => unload(u, &mut holders),
            }
        }
    }
    let mut made = HashMap::new();
    for r in holders.into_iter().filter_map(|h| h.recipe) {
        *made.entry(r.product).or_insert(0.0) += r.made / (SECONDS / 2) as f64;
    }
    Some(made)
}

#[cfg(test)]
mod tests {
    use indexmap::IndexMap;

    use super::{contested, starves};
    use crate::types::{Fed, FedProduct, Lay, Port, Stage, Tile};

    fn rates(list: &[(&str, f64)]) -> IndexMap<String, f64> {
        list.iter().map(|(k, r)| ((*k).to_string(), *r)).collect()
    }

    fn stage(block: &str, out: (&str, f64), inputs: &[(&str, f64)], count: f64, run: f64) -> Stage {
        Stage {
            block: block.into(),
            size: 2,
            count,
            run: Some(run),
            inputs: rates(inputs),
            item_outputs: rates(&[out]),
            ..Default::default()
        }
    }

    /// Smelters making `silicon`/s and presses making `graphite`/s from the same coal.
    fn plan(silicon: f64, graphite: f64) -> Fed {
        let smelters = silicon / 1.5;
        let presses = graphite * 1.5;
        let product = |rate| FedProduct {
            rate,
            kind: "item".into(),
            ..Default::default()
        };
        Fed {
            stages: vec![
                stage(
                    "silicon-smelter",
                    ("silicon", 1.5),
                    &[("coal", 1.5), ("sand", 3.0)],
                    smelters.ceil(),
                    smelters,
                ),
                stage(
                    "graphite-press",
                    ("graphite", 2.0 / 3.0),
                    &[("coal", 4.0 / 3.0)],
                    presses.ceil(),
                    presses,
                ),
            ],
            raw: rates(&[("coal", silicon + 2.0 * graphite), ("sand", 2.0 * silicon)]),
            products: [("silicon", silicon), ("graphite", graphite)]
                .into_iter()
                .map(|(k, r)| (k.to_string(), product(r)))
                .collect(),
            ..Default::default()
        }
    }

    /// One smelter and one press on opposite sides of a vault, unloading in the given order.
    fn hub(fed: &Fed, press_first: bool) -> Lay {
        let mut unloaders = vec![Tile::new("unloader", 2, 1, 0, 1), Tile::new("unloader", 6, 1, 0, 1)];
        if press_first {
            unloaders.reverse();
        }
        let mut lay = Lay {
            tiles: vec![
                Tile::new("vault", 4, 1, 0, 3),
                Tile::new("silicon-smelter", 0, 1, 0, 2),
                Tile::new("graphite-press", 7, 1, 0, 2),
            ],
            ..Default::default()
        };
        lay.tiles.extend(unloaders);
        for (res, &rate) in &fed.raw {
            let port = Port {
                rate,
                ..Default::default()
            };
            lay.ports.items.insert(res.clone(), vec![port]);
        }
        lay
    }

    #[test]
    fn only_spare_machines_without_their_own_raw_item_contest_a_share() {
        // The smelters' sand holds them back, and whole presses cannot take more than their share.
        assert!(!contested(&plan(1.0, 2.0 / 3.0)));
        assert!(contested(&plan(1.0, 0.5)));
        let mut single = plan(1.0, 0.5);
        single.products.shift_remove("graphite");
        assert!(!contested(&single));
    }

    #[test]
    fn a_press_with_spare_capacity_starves_the_smelter() {
        let fed = plan(1.5, 0.5);
        assert!(starves(&hub(&fed, true), &fed));
        let whole = plan(1.5, 2.0 / 3.0);
        assert!(!starves(&hub(&whole, true), &whole));
        // A minimum label allows the surplus, but the other product must still arrive in full.
        let mut minimum = plan(1.0, 0.5);
        minimum.raw.insert("coal".into(), 3.0);
        assert!(starves(&hub(&minimum, true), &minimum));
        minimum.products.get_mut("graphite").unwrap().at_least = true;
        assert!(!starves(&hub(&minimum, true), &minimum));
        // Only the order the unloaders were built in differs.
        assert!(!starves(&hub(&fed, false), &fed));
    }
}
