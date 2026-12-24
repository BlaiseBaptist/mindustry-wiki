//! `links(lay, powered)`: the connections the game draws for a layout (gen/blueprint.js
//! ~8584–8634): item and liquid bridge links, power node lasers and Erekir beams.

use std::collections::{HashMap, HashSet};

use crate::consts::DIRS;
use crate::js;
use crate::types::{Cell, Lay};

/// One end of a link: a tile of `lay.tiles` (by index) or a bare cell.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum LinkEnd {
    Tile(usize),
    Cell(Cell),
}

/// `[kind, from, to]` with kind "bridge", "power" (node laser) or "beam".
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Link {
    pub kind: &'static str,
    pub from: LinkEnd,
    pub to: LinkEnd,
}

/// `links(lay, powered)`: `powered(block)` says whether a block takes power, so beams know
/// where they stop. Each pair of cells is linked at most once (the first kind found wins).
pub fn links(lay: &Lay, powered: impl Fn(&str) -> bool) -> Vec<Link> {
    let key = js::key;
    let mut cells: HashMap<String, usize> = HashMap::new();
    let mut origin: HashMap<String, usize> = HashMap::new();
    for (i, t) in lay.tiles.iter().enumerate() {
        let size = t.size;
        let off = js::lo(size);
        origin.insert(key(t.x, t.y), i);
        for x in t.x - off..t.x - off + size {
            for y in t.y - off..t.y - off + size {
                cells.insert(key(x, y), i);
            }
        }
    }
    let pos = |e: LinkEnd| match e {
        LinkEnd::Tile(i) => (lay.tiles[i].x, lay.tiles[i].y),
        LinkEnd::Cell(c) => (c.x, c.y),
    };
    let mut out: Vec<Link> = Vec::new();
    let mut seen: HashSet<String> = HashSet::new();
    let mut add = |kind: &'static str, a: LinkEnd, b: LinkEnd| {
        let mut ids = vec![key(pos(a).0, pos(a).1), key(pos(b).0, pos(b).1)];
        js::sort_strings(&mut ids);
        if seen.insert(ids.join(" ")) {
            out.push(Link { kind, from: a, to: b });
        }
    };
    let to = |x: i32, y: i32| match origin.get(&key(x, y)) {
        Some(&i) => LinkEnd::Tile(i),
        None => LinkEnd::Cell(Cell { x, y }),
    };
    for (i, t) in lay.tiles.iter().enumerate() {
        let c = t.config.as_ref();
        if let Some([dx, dy]) = c.and_then(|c| c.point) {
            let target = origin.get(&key(t.x + dx, t.y + dy)).copied();
            let range = match t.block.as_str() {
                "bridge-conveyor" | "bridge-conduit" => 4,
                "phase-conveyor" | "phase-conduit" => 12,
                _ => 0,
            };
            if range != 0
                && target.is_some_and(|j| lay.tiles[j].block == t.block)
                && (dx == 0) != (dy == 0)
                && (dx + dy).abs() <= range
            {
                add("bridge", LinkEnd::Tile(i), LinkEnd::Tile(target.unwrap()));
            }
        }
        if let Some(ls) = c.and_then(|c| c.links.as_ref()) {
            for &[dx, dy] in ls {
                add("power", LinkEnd::Tile(i), to(t.x + dx, t.y + dy));
            }
        }
        // Duct bridges and reinforced bridge conduits link to the first one of their own kind
        // up to 4 tiles ahead.
        if t.block == "duct-bridge" || t.block == "reinforced-bridge-conduit" {
            let [dx, dy] = DIRS[t.rot as usize];
            for i2 in 1..=4 {
                if let Some(&o) = cells.get(&key(t.x + dx * i2, t.y + dy * i2)) {
                    if lay.tiles[o].block == t.block {
                        add("bridge", LinkEnd::Tile(i), LinkEnd::Tile(o));
                        break;
                    }
                }
            }
        }
        // A beam node reaches 10 tiles each way, through unpowered blocks, to the first powered
        // one (never a power node). The beam ends at the cell it hits; none to a neighbour.
        if t.block == "beam-node" {
            for [dx, dy] in DIRS {
                for i2 in 1..=10 {
                    let (x, y) = (t.x + dx * i2, t.y + dy * i2);
                    if let Some(&o) = cells.get(&key(x, y)) {
                        let ob = lay.tiles[o].block.as_str();
                        if ob != "power-node" && ob != "power-node-large" && (ob == "beam-node" || powered(ob)) {
                            if i2 > 1 {
                                let end = if ob == "beam-node" {
                                    LinkEnd::Tile(o)
                                } else {
                                    LinkEnd::Cell(Cell { x, y })
                                };
                                add("beam", LinkEnd::Tile(i), end);
                            }
                            break;
                        }
                    }
                }
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::types::{Config, Tile};

    fn cfg(t: &mut Tile, c: Config) {
        t.config = Some(c);
    }

    #[test]
    fn bridges_power_and_beams() {
        let mut tiles = vec![];
        // 0, 1: a bridge pair 3 apart; 2: a bridge pointing at a different block (no link).
        let mut b0 = Tile::new("bridge-conveyor", 0, 0, 0, 1);
        cfg(
            &mut b0,
            Config {
                point: Some([3, 0]),
                ..Default::default()
            },
        );
        let mut b1 = Tile::new("bridge-conveyor", 3, 0, 0, 1);
        cfg(
            &mut b1,
            Config {
                point: Some([-3, 0]),
                ..Default::default()
            },
        ); // same pair: deduped
        let mut b2 = Tile::new("bridge-conveyor", 0, 5, 0, 1);
        cfg(
            &mut b2,
            Config {
                point: Some([0, -5]),
                ..Default::default()
            },
        );
        tiles.extend([b0, b1, b2]);
        // 3: a power node linking to the 3x3 crafter's origin (4) and to an empty cell.
        let mut n = Tile::new("power-node", 8, 0, 0, 1);
        cfg(
            &mut n,
            Config {
                links: Some(vec![[2, 2], [0, 4]]),
                ..Default::default()
            },
        );
        tiles.push(n);
        tiles.push(Tile::new("silicon-smelter", 10, 2, 0, 3)); // 4: covers 9..=11 x 1..=3
                                                               // 5: duct bridges 2 apart facing east; 6 is the target.
        tiles.push(Tile::new("duct-bridge", 0, 10, 0, 1));
        tiles.push(Tile::new("duct-bridge", 2, 10, 0, 1));
        // 7: a beam node west of the crafter: passes the conveyor (8), hits the crafter at (9, 2).
        tiles.push(Tile::new("beam-node", 5, 2, 0, 1));
        tiles.push(Tile::new("conveyor", 7, 2, 0, 1));
        // 9: a beam node right next to a powered block draws nothing.
        tiles.push(Tile::new("beam-node", 12, 3, 0, 1));
        let lay = Lay {
            tiles,
            ..Default::default()
        };
        let got = links(&lay, |b| b == "silicon-smelter");
        let t = LinkEnd::Tile;
        assert_eq!(
            got,
            vec![
                Link {
                    kind: "bridge",
                    from: t(0),
                    to: t(1)
                },
                Link {
                    kind: "power",
                    from: t(3),
                    to: t(4)
                },
                Link {
                    kind: "power",
                    from: t(3),
                    to: LinkEnd::Cell(Cell { x: 8, y: 4 })
                },
                Link {
                    kind: "bridge",
                    from: t(5),
                    to: t(6)
                },
                Link {
                    kind: "beam",
                    from: t(7),
                    to: LinkEnd::Cell(Cell { x: 9, y: 2 })
                },
            ]
        );
    }
}
