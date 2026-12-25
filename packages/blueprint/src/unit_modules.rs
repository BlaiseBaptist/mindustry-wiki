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
    let (mut parts, mut feeds) = (vec![], vec![]);
    for word in words {
        let (kind, rest) = word.split_once(':')?;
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
    /// `(copies, modules side by side in each copy)` for a total rate.
    pub fn split(&self, rate: f64) -> (f64, i32) {
        let need = (rate / self.rate - 1e-9).ceil().max(1.0);
        if !self.strip {
            return (need, 1);
        }
        let copies = (need / (SCHEM_MAX / self.width) as f64).ceil();
        (copies, (need / copies).ceil() as i32)
    }

    /// Lay `n` modules side by side for one copy's demand. `None` if the plan's recipes
    /// need anything this module does not take in.
    pub fn lay(&self, fed: &Fed, n: i32) -> Option<Lay> {
        let (res, product) = fed.products.iter().next()?;
        let chain = fed.stages.last()?.lane.as_ref()?;
        if fed.products.len() != 1 || !fed.liquids.is_empty() {
            return None;
        }
        // The recipes' exact demand must match the module's feeds item by item. (`fed.raw` can
        // include headroom for a shared bus; these separate feeds meter the output instead.)
        let need = raw_per_unit(fed, chain)?;
        let same = |(item, &want): (&String, &f64)| {
            let amount: f64 = self.feeds.iter().filter(|f| f.item == item).map(|f| f.amount).sum();
            (amount - want).abs() <= 1e-4 * want
        };
        if !need.iter().all(same) || self.feeds.iter().any(|f| !need.contains_key(f.item)) {
            return None;
        }

        let share = product.rate / n as f64;
        let (mut bodies, mut nodes) = (vec![], vec![]);
        let (mut tiles, mut outlets) = (vec![], vec![]);
        let mut items: IndexMap<String, Vec<Port>> = IndexMap::new();
        for (kind, at, _) in &self.parts {
            let size = match kind {
                '1'..='3' => chain.get(*kind as usize - '1' as usize)?.size,
                'S' | 'P' | 'K' => 2,
                'N' => {
                    nodes.push((at[0], at[1]));
                    continue;
                }
                _ => continue,
            };
            bodies.push(Body {
                x: at[0],
                y: at[1],
                size,
                powered: *kind != 'P',
            });
        }
        let links = self.links(&bodies, &nodes, n)?;
        let exits = self.parts.iter().filter(|p| p.0 as usize - '0' as usize == chain.len()).count();
        for k in 0..n {
            let dx = k * self.width;
            for (kind, at, filter) in &self.parts {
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
                    _ => {
                        let tier = *kind as usize - '1' as usize;
                        let (stage, rot) = (&chain[tier], *at.get(2)?);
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
            for f in &self.feeds {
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
        }
        for (i, links) in links.into_iter().enumerate() {
            let (k, node) = (i / nodes.len(), nodes[i % nodes.len()]);
            let mut t = Tile::new("power-node", node.0 + k as i32 * self.width, node.1, 0, 1);
            t.config = Some(Config {
                links: Some(links),
                ..Default::default()
            });
            tiles.push(t);
        }
        let powered = (0..n)
            .flat_map(|k| bodies.iter().filter(|b| b.powered).map(move |b| (b.center(), k)))
            .map(|((x, y), k)| [x + k * self.width, y])
            .collect();
        let mut out = outlets.first()?.clone();
        out.rate = product.rate;
        if outlets.len() > 1 {
            out.outlets = Some(outlets);
        }
        Some(Lay {
            tiles,
            width: self.width * n,
            height: self.height,
            ports: Ports {
                items,
                products: [(res.clone(), out)].into_iter().collect(),
                node: nodes.first().map(|&(x, y)| [x, y]),
                powered,
                ..Default::default()
            },
            ..Default::default()
        })
    }

    /// Laser links of every node, module by module. A machine carries power between the nodes
    /// linked to it, so one laser into the next module's machines joins the whole strip.
    fn links(&self, bodies: &[Body], nodes: &[(i32, i32)], n: i32) -> Option<Vec<Vec<[i32; 2]>>> {
        // Keep one link for the grid, and one each for the next node and the next module.
        let room = MAX_LINKS - 1 - usize::from(nodes.len() > 1) - usize::from(self.strip);
        let mut own: Vec<Vec<[i32; 2]>> = vec![vec![]; nodes.len()];
        let to = |b: &Body, from: (i32, i32)| [b.center().0 - from.0, b.center().1 - from.1];
        for b in bodies.iter().filter(|b| b.powered) {
            if nodes.iter().any(|&at| b.touches(at)) {
                continue;
            }
            let k = (0..nodes.len()).find(|&k| own[k].len() < room && b.in_range(nodes[k]))?;
            own[k].push(to(b, nodes[k]));
        }
        for k in 1..nodes.len() {
            own[k - 1].push([nodes[k].0 - nodes[k - 1].0, nodes[k].1 - nodes[k - 1].1]);
        }
        let mut join = None;
        if n > 1 {
            for step in [1, -1] {
                for (k, &at) in nodes.iter().enumerate() {
                    for b in bodies.iter().filter(|b| b.powered) {
                        let next = Body {
                            x: b.x + step * self.width,
                            ..*b
                        };
                        if join.is_none() && own[k].len() < MAX_LINKS - 1 && next.in_range(at) {
                            join = Some((step, k, to(&next, at)));
                        }
                    }
                }
            }
            join?;
        }
        let mut all = vec![];
        for r in 0..n {
            for (k, links) in own.iter().enumerate() {
                let mut links = links.clone();
                if let Some((step, from, link)) = join {
                    if k == from && (0..n).contains(&(r + step)) {
                        links.push(link);
                    }
                }
                all.push(links);
            }
        }
        Some(all)
    }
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
            let (mut bodies, mut nodes, mut cells) = (vec![], vec![], HashSet::new());
            for (kind, at, _) in &m.parts {
                let size = match kind {
                    '1' | '2' => 3,
                    '3' => 5,
                    'S' | 'P' | 'K' => 2,
                    _ => 1,
                };
                for x in at[0]..at[0] + size {
                    for y in at[1]..at[1] + size {
                        assert!((0..m.width).contains(&x) && (0..m.height).contains(&y), "{line}");
                        assert!(cells.insert((x, y)), "overlap at {x},{y}: {line}");
                    }
                }
                match kind {
                    'N' => nodes.push((at[0], at[1])),
                    'U' => {}
                    _ => bodies.push(Body {
                        x: at[0],
                        y: at[1],
                        size,
                        powered: *kind != 'P',
                    }),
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
            assert!(m.links(&bodies, &nodes, if m.strip { 3 } else { 1 }).is_some(), "{line}");
        }
    }

    #[test]
    fn strips_fill_one_schematic_before_adding_copies() {
        let m = Module {
            strip: true,
            width: 10,
            height: 11,
            rate: 2.0,
            parts: vec![],
            feeds: vec![],
        };
        assert_eq!(m.split(0.5), (1.0, 1));
        assert_eq!(m.split(12.0), (1.0, 6));
        assert_eq!(m.split(14.0), (2.0, 4));
        assert_eq!(Module { strip: false, ..m }.split(5.0), (3.0, 1));
    }
}
