//! The cooling block beside a T5 strip that makes its own cryofluid.
//!
//! Mixers and water extractors stand in alternating two-tile columns. An extractor dumps
//! straight into the mixers it touches, so water needs no pipes. The one-row gaps between
//! mixers hold a titanium unloader (each mixer hands spare titanium to the next) and a
//! bridge conduit (the mixer below dumps cryofluid into the riser). A riser must never touch an
//! extractor, which could fill it with water before the first cryofluid arrives: the column
//! on that side leaves every gap row open, and the power nodes stand there.

use super::Pack;
use crate::consts::{SCHEM_MAX, U};
use crate::types::Config;

/// Cryofluid for one T5 and its T4: 240 s at 180/s and 90 s at 60/s.
const PER_UNIT: f64 = 240.0 * 180.0 + 90.0 * 60.0;
const DOWN: i32 = 3;
const HEIGHT: i32 = 63;

#[derive(Clone, Copy, PartialEq)]
enum Column {
    /// Extractors back to back, from row `y` up.
    Dense { y: i32 },
    /// Extractors level with the mixers beside them, clear of the risers.
    Open { y: i32 },
    /// Mixers from row `y` up, with the riser in the left or right half.
    Mixers { y: i32, riser: i32 },
}
use Column::{Dense, Mixers, Open};

/// Every mixer touches one or two of the extractors in a dense column. The starting rows
/// shift that pattern from column to column so that each extractor's water finds a taker.
const COLUMNS: [Column; 7] = [
    Dense { y: 0 },
    Mixers { y: 1, riser: 1 },
    Open { y: 1 },
    Mixers { y: 1, riser: 0 },
    Dense { y: 1 },
    Mixers { y: 2, riser: 1 },
    Open { y: 2 },
];
/// The last mixers have a dense column to themselves.
const WIDE: [Column; 8] = [
    Dense { y: 0 },
    Mixers { y: 1, riser: 1 },
    Open { y: 1 },
    Mixers { y: 1, riser: 0 },
    Dense { y: 1 },
    Dense { y: 0 },
    Mixers { y: 1, riser: 1 },
    Open { y: 1 },
];

/// The columns that make `flow` cryofluid/s, or `None` if it takes more than all of them.
/// The limits are flows measured in the game: they fall short of the rated flow of the
/// extractors because some can reach only a mixer that is already full.
fn columns(flow: f64) -> Option<&'static [Column]> {
    [
        (235.0, &COLUMNS[..3]),
        (300.0, &COLUMNS[..4]),
        (480.0, &COLUMNS[..5]),
        (510.0, &COLUMNS[..6]),
        (630.0, &COLUMNS[..]),
        (690.0, &WIDE[..]),
    ]
    .into_iter()
    .find(|&(max, _)| flow <= max)
    .map(|(_, c)| c)
}

/// Can `banks` T5 banks at `rate` units/s (all together) share one cooling block?
pub(super) fn fits(banks: i32, rate: f64) -> bool {
    columns(rate * PER_UNIT).is_some_and(|c| 12 * banks - 1 + 2 * c.len() as i32 <= SCHEM_MAX)
}

fn link(point: [i32; 2]) -> Config {
    Config {
        point: Some(point),
        ..Default::default()
    }
}

impl Pack {
    fn hop(&mut self, x: i32, y: i32, to: Option<[i32; 2]>) {
        self.put("phase-conduit", x, y, 1, 0, to.map(|to| link([to[0] - x, to[1] - y])), true);
    }

    /// Join the banks' cryofluid risers along the top row, over the T5s. The last bank's
    /// riser is a phase conduit, because the cooling block's extractors stand beside it.
    pub(super) fn join_risers(&mut self, banks: i32, shared: bool) {
        let top = HEIGHT - 1;
        for j in 0..banks {
            let x = 12 * j;
            if j + 1 == banks {
                self.hop(x + 10, top, None);
                self.hop(x + 10, top - 1, Some([x + 10, 53]));
                self.hop(x + 10, 53, None);
                continue;
            }
            self.hop(x + 11, top, None);
            if j > 0 {
                self.hop(x + 10, top, Some([x - 1, top]));
            }
            if !shared {
                self.p("liquid-router", x + 11, top - 1);
            }
        }
    }

    /// An extractor here would push water into a cryofluid tile. The far end of a bridge
    /// takes nothing from its neighbors.
    fn wets_riser(&self, x: i32, y: i32) -> bool {
        self.tiles.iter().any(|t| {
            let beside = (x..x + 2).contains(&t.x) && (t.y == y - 1 || t.y == y + 2)
                || (y..y + 2).contains(&t.y) && (t.x == x - 1 || t.x == x + 2);
            let open = match t.block.as_str() {
                "liquid-router" => true,
                "phase-conduit" | "bridge-conduit" => t.point().is_some(),
                _ => false,
            };
            beside && open
        })
    }

    /// Place the block to the right of the wired strip.
    pub(super) fn cooling(&mut self, banks: i32) -> Option<()> {
        let flow = self.product_rate * PER_UNIT;
        // The last bank needs no column for a riser of its own.
        let left = 12 * banks - 1;
        let columns = columns(flow)?;
        let top = HEIGHT - 1;
        let mut end = left - 1;
        for (i, c) in columns.iter().enumerate() {
            let x = left + 2 * i as i32;
            let Mixers { y: first, riser } = *c else { continue };
            let count = (top - 1 - first) / 3;
            let (riser, feed) = (x + riser, x + 1 - riser);
            // Both inlets together can keep every mixer in the column busy.
            let titanium = count as f64 * 0.5 / 2.0;
            self.inlet("titanium", titanium, feed, 0, U);
            self.inlet("titanium", titanium, feed, top, DOWN);
            let belt = crate::shared::belt_for(titanium);
            for y in 1..first {
                self.put(belt, feed, y, 1, U, None, false);
            }
            for y in first + 3 * count - 1..top {
                self.put(belt, feed, y, 1, DOWN, None, false);
            }
            for k in 0..count {
                let y = 3 * k + first;
                self.machine("cryofluid-mixer", x, y);
                let last = k + 1 == count;
                if !last {
                    self.unload(feed, y + 2, Some("titanium"));
                }
                // Only a linked bridge takes a mixer's output.
                let up = if last { top - 1 - (y + 2) } else { 3 };
                self.put("bridge-conduit", riser, y + 2, 1, 0, Some(link([0, up])), false);
            }
            self.put("bridge-conduit", riser, top - 1, 1, 0, None, false);
            self.hop(riser, top, Some([end, top]));
            end = riser;
            if i == 1 {
                // The first mixers feed the last bank, and the line past it to the others.
                self.hop(left, top, Some([left - 12, top]));
                self.hop(riser + 1, top, Some([left, top]));
                self.hop(riser + 1, top - 1, Some([riser + 1, top]));
                end = riser + 1;
            }
        }
        for (i, c) in columns.iter().enumerate() {
            let x = left + 2 * i as i32;
            let (mut y, step, end) = match *c {
                Dense { y } => (y, 2, HEIGHT),
                Open { y } => (y, 3, HEIGHT - 3),
                Mixers { .. } => continue,
            };
            while y + 2 <= end {
                if self.wets_riser(x, y) {
                    y += 1;
                } else {
                    self.machine("water-extractor", x, y);
                    y += step;
                }
            }
        }
        Some(())
    }
}
