//! Hand-off modules for T1–T3 Serpulo units: crafters stand flush against the factory and
//! reconstructors, so silicon, graphite and metaglass move by dumping or through one unloader.
//!
//! `unit_modules.txt` holds one module per line, each checked in the real game at its listed
//! rate (`dumper/Sim.java`). A `strip` module has feeds and exits only on its top and bottom
//! edges, so copies of it stand side by side in one schematic. A `lone` one may use every side.
//!
//! Line: `unit strip|lone width height units/min part...`, with lower-left coordinates:
//! `1:x,y,rot` factory, `2:`/`3:` reconstructors, `S:`/`P:`/`K:` smelter, press and kiln at `x,y`,
//! `U:x,y[,item]` unloader, `N:x,y` power node, `I:item,x,y,dir,len,last,amount` a belt entering
//! at `x,y` along `dir`, turned to `last` on its final tile, carrying `amount` items per unit.

use std::collections::HashMap;

use indexmap::IndexMap;

use crate::consts::{BUS_MAX, DIRS, MAX_LINKS, RANGE, SCHEM_MAX, SIDES};
use crate::shared::{append, belt_for};
use crate::types::{Config, Fed, Lay, Port, Ports, ProductPort, Rates, Stage, Tile};

const TABLE: &str = include_str!("unit_modules.txt");

/// A machine's lower-left corner, size, and whether it draws power.
#[derive(Clone, Copy)]
struct Body {
    x: i32,
    y: i32,
    size: i32,
    powered: bool,
}

impl Body {
    fn center(&self) -> (i32, i32) {
        let a = (self.size - 1) / 2;
        (self.x + a, self.y + a)
    }

    /// Whether a node at `(x, y)` powers this machine by touching it.
    fn touches(&self, (x, y): (i32, i32)) -> bool {
        let gap = |p: i32, at: i32| (at - p).max(p - (at + self.size - 1)).max(0);
        gap(x, self.x) + gap(y, self.y) == 1
    }

    /// Whether a node's laser reaches the nearest edge, with a little slack.
    fn in_range(&self, (x, y): (i32, i32)) -> bool {
        let gap = |p: i32, at: i32| {
            let c = p as f64 + 0.5;
            c - c.clamp(at as f64, (at + self.size) as f64)
        };
        gap(x, self.x).powi(2) + gap(y, self.y).powi(2) < (RANGE as f64 - 0.1).powi(2)
    }
}

struct Feed<'a> {
    item: &'a str,
    x: i32,
    y: i32,
    dir: i32,
    len: i32,
    last: i32,
    /// Items per finished unit.
    amount: f64,
}

pub struct Module<'a> {
    pub strip: bool,
    pub width: i32,
    pub height: i32,
    /// Finished units per second.
    pub rate: f64,
    /// Hand-made relays between modules, which the shrinker must not rearrange.
    fixed: bool,
    parts: Vec<(char, Vec<i32>, Option<&'a str>)>,
    feeds: Vec<Feed<'a>>,
}

fn parse(line: &str) -> Option<(&str, Module<'_>)> {
    let mut words = line.split_whitespace();
    let unit = words.next().filter(|u| !u.starts_with('#'))?;
    let strip = words.next()? == "strip";
    let width = words.next()?.parse().ok()?;
    let height = words.next()?.parse().ok()?;
    let rate = words.next()?.parse::<f64>().ok()? / 60.0;
    let (mut parts, mut feeds, mut fixed) = (vec![], vec![], false);
    for word in words {
        let (kind, rest) = word.split_once(':')?;
        if kind == "X" {
            fixed = true;
            continue;
        }
        let fields: Vec<&str> = rest.split(',').collect();
        let ints = |f: &[&str]| f.iter().map(|v| v.parse::<i32>().ok()).collect::<Option<Vec<_>>>();
        if kind == "I" {
            let at = ints(fields.get(1..6)?)?;
            feeds.push(Feed {
                item: fields[0],
                x: at[0],
                y: at[1],
                dir: at[2],
                len: at[3],
                last: at[4],
                amount: fields.get(6)?.parse().ok()?,
            });
        } else {
            let filter = if kind == "U" { fields.get(2).copied() } else { None };
            let end = if filter.is_some() { 2 } else { fields.len() };
            parts.push((kind.chars().next()?, ints(&fields[..end])?, filter));
        }
    }
    Some((
        unit,
        Module {
            strip,
            width,
            height,
            rate,
            fixed,
            parts,
            feeds,
        },
    ))
}

/// Outside items one finished unit costs, through the crafters of this plan.
fn raw_per_unit(fed: &Fed, chain: &[Stage]) -> Option<Rates> {
    let mut raw = Rates::new();
    for stage in chain {
        for (item, input) in &stage.inputs {
            let amount = input / stage.unit_rate?;
            match fed.stages.iter().find(|s| s.lane.is_none() && s.out == *item) {
                Some(crafter) => {
                    let made = crafter.item_outputs.get(item)?;
                    for (k, r) in &crafter.inputs {
                        *raw.entry(k.clone()).or_insert(0.0) += amount * r / made;
                    }
                }
                None => *raw.entry(item.clone()).or_insert(0.0) += amount,
            }
        }
    }
    Some(raw)
}

/// Every checked module for a unit.
pub fn modules(unit: &str) -> Vec<Module<'static>> {
    TABLE
        .lines()
        .filter_map(parse)
        .filter(|(u, _)| *u == unit)
        .map(|(_, m)| m)
        .collect()
}

impl Module<'_> {
    /// Whether `right` may stand against this module's east edge. No belt may touch the
    /// neighbour's crafters or unloaders, which would drop their items on it, and no material may
    /// cross the seam, so each exit holds its own share of the rate.
    fn clear_of(&self, right: &Module) -> bool {
        let edge = |m: &Module, x: i32| {
            let mut cells: HashMap<i32, char> = HashMap::new();
            for (kind, at, _) in &m.parts {
                let size = part_size(*kind);
                if (at[0]..at[0] + size).contains(&x) {
                    cells.extend((at[1]..at[1] + size).map(|y| (y, *kind)));
                }
            }
            for f in &m.feeds {
                let d = DIRS[f.dir as usize];
                let belt = (0..f.len).map(|i| (f.x + i * d[0], f.y + i * d[1]));
                cells.extend(belt.filter(|c| c.0 == x).map(|c| (c.1, 'I')));
            }
            cells
        };
        let (a, b) = (edge(self, self.width - 1), edge(right, 0));
        let dumps = |kind: char| "SPKU".contains(kind);
        let spills = |from: char, to: char| {
            to == 'I' && dumps(from)
                || match from {
                    'U' => to != 'N' && to != 'U',
                    'S' => to.is_ascii_digit(),
                    'P' => to == '2',
                    'K' => to == '1' || to == '3',
                    _ => false,
                }
        };
        a.iter()
            .all(|(y, &k)| b.get(y).is_none_or(|&other| !spills(k, other) && !spills(other, k)))
    }

    fn bodies(&self) -> Vec<Body> {
        self.parts
            .iter()
            .filter(|p| part_size(p.0) > 1)
            .map(|(kind, at, _)| Body {
                x: at[0],
                y: at[1],
                size: part_size(*kind),
                powered: *kind != 'P',
            })
            .collect()
    }

    fn nodes(&self) -> Vec<(i32, i32)> {
        self.parts.iter().filter(|p| p.0 == 'N').map(|(_, at, _)| (at[0], at[1])).collect()
    }
}

/// Side of a part's square footprint.
fn part_size(kind: char) -> i32 {
    match kind {
        '1' | '2' => 3,
        '3' => 5,
        'S' | 'P' | 'K' => 2,
        _ => 1,
    }
}

/// One copy: modules from west to east.
pub type Row<'m> = Vec<&'m Module<'static>>;

pub fn row_size(row: &[&Module]) -> (i32, i32) {
    (
        row.iter().map(|m| m.width).sum(),
        row.iter().map(|m| m.height).max().unwrap_or(0),
    )
}

/// Every sensible `(copies, row)` for a total rate, least total tiles first. A strip row holds
/// one kind of module and, to serve a remainder, a few of a second kind.
pub fn rows<'m>(modules: &'m [Module<'static>], rate: f64) -> Vec<(f64, Row<'m>)> {
    let need = |rate: f64, m: &Module| (rate / m.rate - 1e-9).ceil().max(0.0) as i32;
    let mut out: Vec<(f64, Row)> = vec![];
    for m in modules {
        if !m.strip {
            out.push((f64::from(need(rate, m).max(1)), vec![m]));
            continue;
        }
        let first = need(rate, m).max(1).div_euclid(SCHEM_MAX / m.width).max(1);
        for copies in first..=first + 2 {
            let share = rate / f64::from(copies);
            let most = need(share, m).max(1);
            if most * m.width <= SCHEM_MAX {
                out.push((f64::from(copies), vec![m; most as usize]));
            }
            for other in modules.iter().filter(|o| o.strip && !std::ptr::eq(*o, m)) {
                if !m.clear_of(other) {
                    continue;
                }
                for n in 1..most {
                    let extra = need(share - f64::from(n) * m.rate, other);
                    if extra > 0 && n * m.width + extra * other.width <= SCHEM_MAX {
                        let mut row = vec![m; n as usize];
                        row.extend(vec![other; extra as usize]);
                        out.push((f64::from(copies), row));
                    }
                }
            }
        }
    }
    let tiles = |(copies, row): &(f64, Row)| {
        let (w, h) = row_size(row);
        copies * f64::from(w * h)
    };
    out.sort_by(|a, b| tiles(a).total_cmp(&tiles(b)).then(a.0.total_cmp(&b.0)));
    out
}

/// Rows of one lone-standing module per copy, for every copy count that serves the rate with up to
/// one copy more than the fewest. Few big copies can beat the packed rows of [`rows`].
pub fn single_rows<'m>(modules: &'m [Module<'static>], rate: f64) -> Vec<(f64, Row<'m>)> {
    let mut out = vec![];
    for m in modules {
        let each = (rate / m.rate - 1e-9).ceil().max(1.0) as i32;
        for copies in (each / 2).max(1)..=each + 1 {
            if f64::from(copies) * m.rate >= rate - 1e-9 {
                out.push((f64::from(copies), vec![m]));
            }
        }
    }
    out
}

/// Lay one copy's row. `None` if the plan's recipes need anything its modules do not take in.
pub fn lay_row(row: &[&Module], fed: &Fed) -> Option<Lay> {
    let (res, product) = fed.products.iter().next()?;
    let chain = fed.stages.last()?.lane.as_ref()?;
    if fed.products.len() != 1 || !fed.liquids.is_empty() {
        return None;
    }
    // The recipes' exact demand must match the modules' feeds item by item. (`fed.raw` can
    // include headroom for a shared bus; these separate feeds meter the output instead.)
    let need = raw_per_unit(fed, chain)?;
    for m in row {
        let same = |(item, &want): (&String, &f64)| {
            let amount: f64 = m.feeds.iter().filter(|f| f.item == item).map(|f| f.amount).sum();
            (amount - want).abs() <= 1e-4 * want
        };
        if !need.iter().all(same) || m.feeds.iter().any(|f| !need.contains_key(f.item)) {
            return None;
        }
    }

    let capacity: f64 = row.iter().map(|m| m.rate).sum();
    let mut nodes = row_nodes(row)?;
    let (mut tiles, mut outlets, mut powered) = (vec![], vec![], vec![]);
    let mut items: IndexMap<String, Vec<Port>> = IndexMap::new();
    let mut dx = 0;
    for m in row {
        let share = product.rate * m.rate / capacity;
        let exits = m.parts.iter().filter(|p| p.0.to_digit(10) == Some(chain.len() as u32)).count();
        for (kind, at, filter) in &m.parts {
            let (x, y) = (at[0] + dx, at[1]);
            let block = match kind {
                'S' => "silicon-smelter",
                'P' => "graphite-press",
                'K' => "kiln",
                'U' => {
                    let mut t = Tile::new("unloader", x, y, 0, 1);
                    t.config = filter.map(|item| Config {
                        item: Some(item.to_string()),
                        ..Default::default()
                    });
                    tiles.push(t);
                    continue;
                }
                'N' => continue,
                'R' => {
                    tiles.push(Tile::new("router", x, y, 0, 1));
                    continue;
                }
                _ => {
                    let tier = kind.to_digit(10)? as usize - 1;
                    let (stage, rot) = (chain.get(tier)?, *at.get(2)?);
                    let a = (stage.size - 1) / 2;
                    let mut t = Tile::new(&stage.block, x + a, y + a, rot, stage.size);
                    t.config = stage.unit_config.as_ref().filter(|u| !u.is_empty()).map(|u| Config {
                        unit: Some(u.clone()),
                        ..Default::default()
                    });
                    if tier + 1 == chain.len() {
                        let d = DIRS[rot as usize];
                        outlets.push(ProductPort {
                            at: [t.x, t.y],
                            mark: [t.x + a * d[0], t.y + a * d[1]],
                            side: SIDES[rot as usize].to_string(),
                            kind: product.kind.clone(),
                            rate: share / exits as f64,
                            // Exact feeds meter the output, so it never runs ahead of its label.
                            at_least: Some(false),
                            naval: product.naval,
                            ..Default::default()
                        });
                    }
                    tiles.push(t);
                    continue;
                }
            };
            tiles.push(Tile::new(block, x, y, 0, 2));
        }
        for f in &m.feeds {
            let rate = f.amount * share;
            if rate > BUS_MAX {
                return None;
            }
            let block = belt_for(rate);
            let d = DIRS[f.dir as usize];
            for i in 0..f.len {
                let rot = if i == f.len - 1 { f.last } else { f.dir };
                tiles.push(Tile::new(block, f.x + dx + i * d[0], f.y + i * d[1], rot, 1));
            }
            append(
                &mut items,
                f.item.to_string(),
                Port {
                    at: [f.x + dx, f.y],
                    rate,
                    from: SIDES[(f.dir as usize + 2) % 4].to_string(),
                    block: block.to_string(),
                },
            );
        }
        powered.extend(m.bodies().iter().filter(|b| b.powered).map(|b| {
            let (x, y) = b.center();
            [x + dx, y]
        }));
        dx += m.width;
    }
    let node = nodes.first().map(|n| [n.0 .0, n.0 .1]);
    for (at, links) in nodes.drain(..) {
        let mut t = Tile::new("power-node", at.0, at.1, 0, 1);
        t.config = Some(Config {
            links: Some(links),
            ..Default::default()
        });
        tiles.push(t);
    }
    let mut out = outlets.first()?.clone();
    out.rate = product.rate;
    if outlets.len() > 1 {
        out.outlets = Some(outlets);
    }
    let (width, height) = row_size(row);
    Some(Lay {
        tiles,
        width,
        height,
        ports: Ports {
            items,
            products: [(res.clone(), out)].into_iter().collect(),
            node,
            powered,
            ..Default::default()
        },
        fixed: row.iter().any(|m| m.fixed),
        ..Default::default()
    })
}

type Node = ((i32, i32), Vec<[i32; 2]>);

/// Every node of a row with its laser links. A machine carries power between the nodes linked
/// to it, so one laser into the next module's machines joins the whole row.
fn row_nodes(row: &[&Module]) -> Option<Vec<Node>> {
    let to = |b: &Body, from: (i32, i32)| [b.center().0 - from.0, b.center().1 - from.1];
    let mut all: Vec<Node> = vec![];
    let mut last: Option<(usize, Vec<Body>)> = None;
    let mut dx = 0;
    for m in row {
        let shift = |b: Body| Body { x: b.x + dx, ..b };
        let bodies: Vec<Body> = m.bodies().into_iter().filter(|b| b.powered).map(shift).collect();
        let start = all.len();
        all.extend(m.nodes().into_iter().map(|(x, y)| ((x + dx, y), vec![])));
        // Keep one link for the grid, and one each for the next node and the next module.
        let room = MAX_LINKS - 1 - usize::from(all.len() - start > 1) - usize::from(m.strip);
        for b in &bodies {
            if all[start..].iter().any(|n| b.touches(n.0)) {
                continue;
            }
            let n = all[start..].iter_mut().find(|n| n.1.len() < room && b.in_range(n.0))?;
            let link = to(b, n.0);
            n.1.push(link);
        }
        for k in start + 1..all.len() {
            let (a, b) = (all[k - 1].0, all[k].0);
            all[k - 1].1.push([b.0 - a.0, b.1 - a.1]);
        }
        if let Some((before, west)) = &last {
            let mut join = None;
            for (k, n) in all.iter().enumerate().skip(*before) {
                let others = if k < start { &bodies } else { west };
                if join.is_none() && n.1.len() < MAX_LINKS - 1 {
                    join = others.iter().find(|b| b.in_range(n.0)).map(|b| (k, to(b, n.0)));
                }
            }
            let (k, link) = join?;
            all[k].1.push(link);
        }
        last = Some((start, bodies));
        dx += m.width;
    }
    Some(all)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::collections::HashSet;

    #[test]
    fn every_module_is_in_bounds_powered_and_free_of_overlaps() {
        let lines = TABLE.lines().filter(|l| !l.is_empty() && !l.starts_with('#'));
        for line in lines {
            let (_, m) = parse(line).unwrap_or_else(|| panic!("bad module: {line}"));
            let mut cells = HashSet::new();
            for (kind, at, _) in &m.parts {
                let size = part_size(*kind);
                for x in at[0]..at[0] + size {
                    for y in at[1]..at[1] + size {
                        assert!((0..m.width).contains(&x) && (0..m.height).contains(&y), "{line}");
                        assert!(cells.insert((x, y)), "overlap at {x},{y}: {line}");
                    }
                }
            }
            for f in &m.feeds {
                assert!(f.amount * m.rate <= BUS_MAX, "{line}");
                assert!(!m.strip || f.dir % 2 == 1, "side feed on a strip: {line}");
                for i in 0..f.len {
                    let d = DIRS[f.dir as usize];
                    assert!(cells.insert((f.x + i * d[0], f.y + i * d[1])), "{line}");
                }
            }
            assert!(!m.strip || m.clear_of(&m), "{line}");
            assert!(row_nodes(&vec![&m; if m.strip { 3 } else { 1 }]).is_some(), "{line}");
        }
    }

    #[test]
    fn rows_serve_the_rate_within_one_schematic_and_mix_in_smaller_modules() {
        let strip = |width, per_minute: f64| Module {
            strip: true,
            width,
            height: 5,
            rate: per_minute / 60.0,
            fixed: false,
            parts: vec![],
            feeds: vec![],
        };
        let all = [strip(12, 3.0), strip(7, 1.0)];
        let best = |per_minute: f64| {
            let (copies, row) = rows(&all, per_minute / 60.0).swap_remove(0);
            (copies, row.iter().map(|m| m.width).collect::<Vec<_>>())
        };
        assert_eq!(best(0.5), (1.0, vec![7]));
        assert_eq!(best(4.0), (1.0, vec![12, 7]));
        assert_eq!(best(6.0), (1.0, vec![12, 12]));
        assert!(rows(&all, 0.5).iter().all(|(copies, row)| {
            row_size(row).0 <= SCHEM_MAX && copies * row.iter().map(|m| m.rate).sum::<f64>() >= 0.5 - 1e-6
        }));
    }
}
