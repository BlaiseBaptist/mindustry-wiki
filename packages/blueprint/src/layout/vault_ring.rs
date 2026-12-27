//! Silicon smelters or graphite presses standing around one vault. Unloaders on the vault's faces
//! feed the nearest machines, and unset unloaders between machines pass raw items on to the next ones. Unloaders
//! never load a vault or a conveyor bridge they don't face, so phase collectors that touch no
//! unloader carry only the product out.
//!
//! The arrangements are fixed templates, found offline by a search that maximised smelters per
//! tile under the rules above, checked for flow with 9 of the unloader's 11 items/s.
use super::ctx::{Ctx, Out, T};
use crate::consts::{BUS_MAX_PHASE, PHASE, SIDES};
use crate::types::{Fed, InputVault, Lay, LayoutArgs, Rates};
use std::collections::{HashMap, VecDeque};

/// Rows top to bottom: `#` vault, `u` unloader, `p` phase collector, `o` the outlet collector,
/// any other letter a 2×2 machine, `.` empty.
pub(crate) const TEMPLATES: &[&str] = &[
    // 6 machines, 7x9 (s6_7x9_2.txt)
    "pBBDDpp
     .BBDDFF
     ..u.uFF
     ..###..
     ..###..
     .u###..
     AA..uEE
     AApCCEE
     o.pCC.p",
    // 8 machines, 8x9 (s8_8x9_1.txt)
    "ppDDuFFp
     BBDD.FFp
     BBu..uHH
     ..###uHH
     ..###uGG
     ..###uGG
     AAu..EEp
     AACC.EE.
     p.CCp..o",
    // 10 machines, 9x10 (s10_9x10_2.txt)
    "..DD.uHHp
     .uDDFFHH.
     .CCpFFGGp
     .CC.uuGG.
     .uu###u..
     AA.###.JJ
     AAu###uJJ
     pBB.u...p
     .BB.EE.II
     o..pEEuII",
    // 12 machines, 10x10 (s12_10x10_1.txt)
    "CCoFFp...p
     CCuFFGGuLL
     pDD.uGG.LL
     .DDu.u.II.
     p.u###uIIp
     BBu###.uKK
     BB.###.uKK
     u...uuHH.u
     AA.EE.HHJJ
     AApEE..pJJ",
    // 13 machines, 10x11 (s14_10x11_1.txt)
    "p.EEuHH.p.
     ppEE.HHp.p
     .DDu..JJMM
     .DDu.uJJMM
     BBu###.KKu
     BB.###uKK.
     .p.###u.p.
     .CCuu.IIp.
     uCCFFuIILL
     AA.FFGGuLL
     AAp.pGG.o.",
    // 14 machines, 11x11 (s14_11x11_1.txt)
    ".p.FFp....p
     BBuFFHHJJpp
     BBEEuHHJJNN
     .uEEuuu.uNN
     AAp.###uLL.
     AAp.###uLLp
     .CCu###.uMM
     .CCu.uuIIMM
     ..DDGG.IIu.
     ..DDGG.pKK.
     ..p..p.pKKo",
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

/// The machines a ring holds: each feeds from unloaders and dumps into collectors.
const MACHINES: &[(&str, &str, &[&str])] = &[
    ("silicon-smelter", "silicon", &["sand", "coal"]),
    ("graphite-press", "graphite", &["coal"]),
];

/// Whether `fed` is one stage of 2×2 machines from raw items that one ring can make.
fn fits(fed: &Fed) -> bool {
    let [s] = fed.stages.as_slice() else { return false };
    let Some(&(_, product, raw)) = MACHINES.iter().find(|m| m.0 == s.block) else {
        return false;
    };
    fed.why.is_none()
        && s.size == 2
        && s.boost <= 1.0
        && fed.raw.len() == raw.len()
        && raw.iter().all(|r| fed.raw.contains_key(*r))
        && fed.products.len() == 1
        && fed.products.get(product).is_some_and(|p| p.rate <= BUS_MAX_PHASE + 1e-9)
        && fed.liquids.is_empty()
        && fed.tail.is_empty()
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
        let (product, rate) = self.a.fed.products.iter().next().map(|(k, p)| (k.clone(), p.rate)).ok_or("no product")?;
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
                            if stage.power {
                                self.consumers.push(b);
                            }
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
            product,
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
