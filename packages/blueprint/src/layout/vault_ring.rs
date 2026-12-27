//! Silicon smelters standing around one vault. Unloaders on the vault's faces feed the nearest
//! smelters, and unset unloaders between smelters pass sand and coal on to the next ones. Unloaders
//! never load a vault or a conveyor bridge they don't face, so phase collectors that touch no
//! unloader carry only silicon out.
//!
//! The arrangements are fixed templates, found offline by a search that maximised smelters per
//! tile under the rules above, checked for flow with 9 of the unloader's 11 items/s.
use super::ctx::{Ctx, Out, T};
use crate::consts::{BUS_MAX_PHASE, PHASE, SIDES};
use crate::types::{Fed, InputVault, Lay, LayoutArgs, Rates};
use std::collections::{HashMap, VecDeque};

/// Rows top to bottom: `#` vault, `u` unloader, `p` phase collector, `o` the outlet collector,
/// any other letter a 2×2 silicon smelter, `.` empty.
pub(crate) const TEMPLATES: &[&str] = &[
    // 8 smelters, 9×9.
    "o.pAA...p
     .BBAA.DD.
     .BBuuuDDp
     p.u###uCC
     GGu###uCC
     GGu###u..
     .HHuuuFF.
     .HH.EEFF.
     ..p.EEp.p",
];

/// Smelters in a template.
fn smelters(tpl: &str) -> usize {
    let mut seen = std::collections::HashSet::new();
    for c in tpl.chars() {
        if c.is_ascii_alphabetic() && !matches!(c, 'u' | 'p' | 'o') {
            seen.insert(c);
        }
    }
    seen.len()
}

/// The smallest template with room for the stage's smelters.
fn template(count: f64) -> Option<&'static str> {
    TEMPLATES
        .iter()
        .copied()
        .filter(|t| smelters(t) as f64 >= count - 1e-9)
        .min_by_key(|t| {
            let rows: Vec<&str> = t.lines().collect();
            rows.len() * rows[0].len()
        })
}

/// Whether `fed` is plain silicon from sand and coal that one ring can make.
fn fits(fed: &Fed) -> bool {
    let [s] = fed.stages.as_slice() else { return false };
    fed.why.is_none()
        && s.block == "silicon-smelter"
        && s.size == 2
        && s.boost <= 1.0
        && fed.raw.len() == 2
        && fed.raw.contains_key("sand")
        && fed.raw.contains_key("coal")
        && fed.products.len() == 1
        && fed.products.contains_key("silicon")
        && fed.liquids.is_empty()
        && fed.tail.is_empty()
        && fed.products["silicon"].rate <= BUS_MAX_PHASE + 1e-9
        && template(s.count).is_some()
}

/// A ring fed from its own vault: the request's input vault. `None` when the stage doesn't fit.
pub(crate) fn vault_ring(fed: &Fed) -> Option<Lay> {
    if !fits(fed) {
        return None;
    }
    let tpl = template(fed.stages[0].count)?;
    let mut lay = super::layout_inner(&fed.stages, &LayoutArgs::from_fed(fed), Some(super::Row::VaultRing(tpl)))
        .ok()
        .flatten()?;
    let vault = lay.tiles.iter().find(|t| t.block == "vault")?;
    let items: Rates = fed.raw.clone();
    lay.ports.input_vaults = Some(vec![InputVault {
        at: [vault.x, vault.y],
        items,
    }]);
    lay.ports.items.clear();
    lay.fixed = true;
    Some(lay)
}

impl Ctx<'_> {
    pub(super) fn vault_ring(&mut self, tpl: &str) -> Result<Lay, String> {
        let rows: Vec<&str> = tpl.lines().map(str::trim).filter(|l| !l.is_empty()).collect();
        let h = rows.len() as i32;
        let w = rows[0].len() as i32;
        let cell = |x: i32, y: i32| -> char {
            if x < 0 || y < 0 || x >= w || y >= h {
                return ' ';
            }
            rows[(h - 1 - y) as usize].as_bytes()[x as usize] as char
        };
        let stage = self.stages[0].clone();
        let rate = self.a.fed.products["silicon"].rate;
        let mut placed: HashMap<char, ()> = HashMap::new();
        let mut vault = false;
        let mut collectors: Vec<(i32, i32)> = Vec::new();
        let mut outlet = None;
        for y in 0..h {
            for x in 0..w {
                match cell(x, y) {
                    '#' => {
                        if !vault {
                            // The lowest-left vault cell; the vault's centre is one up and right.
                            self.put("vault", x + 1, y + 1, 0, None, 3)?;
                            vault = true;
                        }
                    }
                    'u' => {
                        self.put1("unloader", x, y, 0)?;
                    }
                    'p' => collectors.push((x, y)),
                    'o' => outlet = Some((x, y)),
                    '.' => {}
                    c if c.is_ascii_alphabetic() => {
                        if placed.insert(c, ()).is_none() {
                            let t = self.put(&stage.block, x, y, 0, None, 2)?;
                            let b = self.body(x, y, 2, t, Some(stage.clone()), Some(0), y + 1);
                            self.crafters.push(b);
                            self.consumers.push(b);
                        }
                    }
                    c => return Err(format!("unknown ring cell {c}")),
                }
            }
        }
        let (ox, oy) = outlet.ok_or("ring has no outlet")?;
        // The outlet's open side is the edge it stands on.
        let side = if oy == h - 1 {
            1
        } else if oy == 0 {
            3
        } else if ox == 0 {
            2
        } else if ox == w - 1 {
            0
        } else {
            return Err("ring outlet is not on an edge".into());
        };
        let out = self.put1(PHASE, ox, oy, side)?;
        self.tag(out, rate);
        // Link every collector towards the outlet along rows and columns (breadth first).
        let mut ts: HashMap<(i32, i32), T> = HashMap::new();
        for &(x, y) in &collectors {
            let t = self.put1(PHASE, x, y, 0)?;
            self.tag(t, rate);
            ts.insert((x, y), t);
        }
        let mut done: HashMap<(i32, i32), T> = HashMap::from([((ox, oy), out)]);
        let mut queue = VecDeque::from([(ox, oy)]);
        while let Some((x, y)) = queue.pop_front() {
            let to = done[&(x, y)];
            let mut next: Vec<(i32, i32)> = collectors
                .iter()
                .copied()
                .filter(|&(a, b)| {
                    // A bridge refuses items from the side it sends to, so never send over a smelter.
                    let first = cell(a + (x - a).signum(), b + (y - b).signum());
                    !done.contains_key(&(a, b))
                        && ((a == x && (b - y).abs() <= 12) || (b == y && (a - x).abs() <= 12))
                        && !(first.is_ascii_alphabetic() && !matches!(first, 'u' | 'p' | 'o'))
                })
                .collect();
            next.sort_by_key(|&(a, b)| (a - x).abs() + (b - y).abs());
            for p in next {
                let t = ts[&p];
                self.link_b(t, to)?;
                done.insert(p, t);
                queue.push_back(p);
            }
        }
        if done.len() != collectors.len() + 1 {
            return Err("ring collectors are not connected".into());
        }
        self.reserve(out, 1);
        self.outs.insert(
            "silicon".into(),
            Out {
                t: out,
                mark: None,
                side: Some(SIDES[side as usize].to_string()),
            },
        );
        let nodes = self.place_power(true)?;
        Ok(self.finish(&nodes))
    }
}
