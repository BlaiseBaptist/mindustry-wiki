//! What stands beside the belts and pipes a player attaches to a marked port.
//!
//! A conveyor or conduit takes from its back and both sides. A crafter, splitter or bridge end
//! beside the one leading into an IN or away from an OUT therefore pushes its own item in too.

use std::collections::{HashMap, HashSet};

use crate::consts::{DIRS, PHASE, SERPULO_BRIDGE, SIDES};
use crate::js;
use crate::types::{Lay, Pt, Tile};

/// Crafters that dump items into any neighbour that takes them.
const ITEM_CRAFTERS: &[&str] = &[
    "graphite-press",
    "multi-press",
    "silicon-smelter",
    "silicon-crucible",
    "kiln",
    "plastanium-compressor",
    "phase-weaver",
    "surge-smelter",
    "pyratite-mixer",
    "blast-mixer",
    "cultivator",
    "pulverizer",
    "coal-centrifuge",
    "separator",
    "disassembler",
];
/// The same for liquids.
const LIQUID_CRAFTERS: &[&str] = &["cryofluid-mixer", "melter", "spore-press", "water-extractor"];

/// The occupied cells of a layout, and the bridges that link into each cell.
struct Cells<'a> {
    at: HashMap<Pt, &'a Tile>,
    senders: HashMap<Pt, Vec<Pt>>,
}

impl<'a> Cells<'a> {
    fn new(lay: &'a Lay) -> Self {
        let mut at = HashMap::new();
        let mut senders: HashMap<Pt, Vec<Pt>> = HashMap::new();
        for t in &lay.tiles {
            let lo = js::lo(t.size);
            for x in 0..t.size {
                for y in 0..t.size {
                    at.insert([t.x - lo + x, t.y - lo + y], t);
                }
            }
            if let Some([dx, dy]) = t.point() {
                let side = [-dx.signum(), -dy.signum()];
                senders.entry([t.x + dx, t.y + dy]).or_default().push(side);
            }
        }
        Cells { at, senders }
    }

    /// Whether `t` moves something into its neighbour in direction `d`.
    fn pushes(&self, t: &Tile, d: Pt, liquid: bool) -> bool {
        let end = || {
            t.point().is_none() && !self.senders.get(&[t.x, t.y]).is_some_and(|from| from.contains(&d))
        };
        match (t.block.as_str(), liquid) {
            ("router" | "distributor" | "unloader" | "sorter" | "inverted-sorter", false) => true,
            ("overflow-gate" | "underflow-gate", false) => true,
            (PHASE | SERPULO_BRIDGE, false) | ("phase-conduit" | "bridge-conduit", true) => end(),
            ("conveyor" | "titanium-conveyor" | "armored-conveyor", false) | ("conduit" | "pulse-conduit", true) => {
                DIRS[t.rot.rem_euclid(4) as usize] == d
            }
            ("liquid-router", true) => true,
            (b, false) => ITEM_CRAFTERS.contains(&b),
            (b, true) => LIQUID_CRAFTERS.contains(&b),
        }
    }

    /// The tiles pushing into the cell outside `port`, other than the port itself.
    fn beside(&self, port: Pt, side: &str, liquid: bool) -> Vec<&'a Tile> {
        let Some(out) = outside(port, side) else { return vec![] };
        DIRS.iter()
            .filter_map(|&[dx, dy]| {
                let cell = [out[0] + dx, out[1] + dy];
                let t = *self.at.get(&cell).filter(|_| cell != port)?;
                self.pushes(t, [-dx, -dy], liquid).then_some(t)
            })
            .collect()
    }

    /// The cells a raw item can reach from its inlets before a machine or vault takes it.
    fn reach(&self, lay: &Lay, res: &str) -> HashSet<Pt> {
        let bridge = |t: &Tile| t.block == PHASE || t.block == SERPULO_BRIDGE;
        let mut queue: Vec<Pt> = lay.ports.items.get(res).into_iter().flatten().map(|p| p.at).collect();
        let mut seen: HashSet<Pt> = queue.iter().copied().collect();
        while let Some(pos) = queue.pop() {
            let Some(t) = self.at.get(&pos).filter(|t| t.size == 1) else { continue };
            let linked = t.point().filter(|_| bridge(t));
            let next: Vec<Pt> = match linked {
                Some([dx, dy]) => vec![[pos[0] + dx, pos[1] + dy]],
                None => DIRS
                    .iter()
                    .filter(|&&d| self.pushes(t, d, false))
                    .map(|[dx, dy]| [pos[0] + dx, pos[1] + dy])
                    .collect(),
            };
            for q in next {
                let Some(n) = self.at.get(&q) else { continue };
                let from = [(pos[0] - q[0]).signum(), (pos[1] - q[1]).signum()];
                let takes = if bridge(n) {
                    // An unlinked bridge only takes from bridges linked to it, a linked one from
                    // everywhere but the side it sends to.
                    linked.is_some() || n.point().is_some_and(|[x, y]| [x.signum(), y.signum()] != from)
                } else {
                    !n.block.ends_with("conveyor") || DIRS[n.rot.rem_euclid(4) as usize] != from
                };
                if takes && seen.insert(q) {
                    queue.push(q);
                }
            }
        }
        seen
    }

    /// A bridge that leaves over its own inlet side can only be fed by another bridge.
    fn bridge_fed(&self, port: Pt, side: &str) -> bool {
        let link = self.at.get(&port).and_then(|t| t.point());
        let dir = SIDES.iter().position(|s| *s == side).map(|d| DIRS[d]);
        link.is_some_and(|[dx, dy]| Some([dx.signum(), dy.signum()]) == dir)
    }
}

/// Whether folded lanes, where every item has its own path, let a raw item run into an OUT.
pub(crate) fn raw_reaches_outlet(lay: &Lay) -> bool {
    if lay.folded_lanes != Some(true) {
        return false;
    }
    let cells = Cells::new(lay);
    lay.ports.items.keys().any(|res| {
        let reached = cells.reach(lay, res);
        lay.ports
            .products
            .iter()
            .filter(|(k, _)| *k != res)
            .flat_map(|(_, p)| p.outlets_or_self())
            .any(|o| o.kind == "item" && reached.contains(&o.at))
    })
}

/// The cell a player attaches to at a port facing `side`.
pub(crate) fn outside(port: Pt, side: &str) -> Option<Pt> {
    let d = DIRS[SIDES.iter().position(|s| *s == side)?];
    Some([port[0] + d[0], port[1] + d[1]])
}

/// Whether a crafter would dump its product into the belt feeding an item inlet.
pub(crate) fn feeder_touches_crafter(lay: &Lay) -> bool {
    let cells = Cells::new(lay);
    lay.ports.items.values().flatten().any(|p| {
        !cells.bridge_fed(p.at, &p.from)
            && cells
                .beside(p.at, &p.from, false)
                .iter()
                .any(|t| ITEM_CRAFTERS.contains(&t.block.as_str()))
    })
}

/// Whether joining copies put something beside a port that does not belong there: another copy's
/// machine or exit, or a branch of another item's inlet. The same product from another copy counts
/// too, since it moves output from one OUT to the next.
pub(crate) fn copies_mix(lay: &Lay) -> bool {
    let cells = Cells::new(lay);
    let foreign = |port: Pt, res: &str, t: &Tile| match &t.res {
        Some(item) => item != res,
        None => t.copy.is_none() || cells.at.get(&port).is_none_or(|p| p.copy != t.copy),
    };
    let items = lay.ports.items.iter().map(|x| (x, false));
    let liquids = lay.ports.liquids.iter().map(|x| (x, true));
    items.chain(liquids).any(|((res, ports), liquid)| {
        ports.iter().any(|p| {
            !cells.bridge_fed(p.at, &p.from)
                && cells.beside(p.at, &p.from, liquid).iter().any(|t| foreign(p.at, res, t))
        })
    }) || lay.ports.products.iter().any(|(res, p)| {
        p.outlets_or_self().iter().filter(|o| o.kind != "unit").any(|o| {
            let beside = cells.beside(o.at, &o.side, o.kind == "liquid");
            beside.iter().any(|t| foreign(o.at, res, t))
        })
    })
}

#[cfg(test)]
mod tests {
    use super::{copies_mix, feeder_touches_crafter, raw_reaches_outlet};
    use crate::types::{Config, Lay, Port, ProductPort, Tile};

    fn copy_of(block: &str, x: i32, y: i32, size: i32, copy: i32) -> Tile {
        Tile {
            copy: Some(copy),
            ..Tile::new(block, x, y, 0, size)
        }
    }

    fn outlet(kind: &str) -> ProductPort {
        ProductPort {
            at: [0, 0],
            side: "east".into(),
            kind: kind.into(),
            ..Default::default()
        }
    }

    fn sand_inlet(block: &str) -> Port {
        Port {
            at: [0, 0],
            rate: 1.0,
            from: "west".into(),
            block: block.into(),
        }
    }

    #[test]
    fn a_crafter_beside_a_feeding_belt_spoils_the_inlet() {
        let mut lay = Lay::default();
        lay.ports.items.insert("sand".into(), vec![sand_inlet("conveyor")]);
        lay.tiles = vec![Tile::new("conveyor", 0, 0, 0, 1), Tile::new("silicon-smelter", -2, 1, 0, 2)];
        assert!(feeder_touches_crafter(&lay));
        lay.tiles[1].y = 2;
        assert!(!feeder_touches_crafter(&lay));
    }

    #[test]
    fn another_copys_machine_spoils_an_outlet_but_its_own_does_not() {
        for (kind, res, exit, crafter) in [
            ("item", "silicon", "bridge-conveyor", "kiln"),
            ("liquid", "cryofluid", "pulse-conduit", "cryofluid-mixer"),
        ] {
            let mut lay = Lay::default();
            lay.ports.products.insert(res.into(), outlet(kind));
            lay.tiles = vec![copy_of(exit, 0, 0, 1, 0), copy_of(crafter, 2, 0, 2, 1)];
            assert!(copies_mix(&lay), "{crafter}");
            lay.tiles[1].copy = Some(0);
            assert!(!copies_mix(&lay), "{crafter}");
        }
    }

    #[test]
    fn a_splitter_only_spoils_ports_of_other_items() {
        let mut lay = Lay::default();
        lay.ports.items.insert("sand".into(), vec![sand_inlet("conveyor")]);
        let mut splitter = Tile::new("distributor", -3, 0, 0, 2);
        splitter.res = Some("lead".into());
        lay.tiles = vec![Tile::new("conveyor", 0, 0, 0, 1), splitter];
        assert!(copies_mix(&lay));
        lay.tiles[1].res = Some("sand".into());
        assert!(!copies_mix(&lay));
    }

    #[test]
    fn a_feed_ending_beside_another_items_collector_reaches_its_outlet() {
        let link = |x, y, point: Option<[i32; 2]>| Tile {
            config: point.map(|p| Config {
                point: Some(p),
                ..Default::default()
            }),
            ..Tile::new("bridge-conveyor", x, y, 0, 1)
        };
        let mut lay = Lay {
            folded_lanes: Some(true),
            // Sand crosses to (2, 0), beside a silicon bridge at (3, 0) that links to the outlet.
            tiles: vec![link(0, 0, Some([2, 0])), link(2, 0, None), link(3, 0, Some([3, 0])), link(6, 0, None)],
            ..Default::default()
        };
        lay.ports.items.insert("sand".into(), vec![sand_inlet("bridge-conveyor")]);
        let out = ProductPort { at: [6, 0], ..outlet("item") };
        lay.ports.products.insert("silicon".into(), out);
        assert!(raw_reaches_outlet(&lay));
        // One more column between them keeps the sand in its own lane.
        lay.tiles[2].x = 4;
        lay.tiles[2].config.as_mut().unwrap().point = Some([2, 0]);
        assert!(!raw_reaches_outlet(&lay));
    }
}
