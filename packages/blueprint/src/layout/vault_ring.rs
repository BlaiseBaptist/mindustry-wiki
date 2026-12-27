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
use std::collections::{HashMap, HashSet, VecDeque};

/// Rows top to bottom: `#` vault, `u` unloader, `p` phase collector, `o` the outlet collector,
/// `i` an inlet's first phase and `e` its last, beside the vault, any other letter or digit a 2×2
/// machine, `.` empty. These have no inlets: the vault is the request's input vault.
pub(crate) const VAULTS: &[&str] = &[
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
    // 15 machines, 11x11 (s16_11x11_1.txt)
    "pDD..p.pMM.
     .DDuHHJJMM.
     .uFFHHJJuu.
     BBFFuuu.LLp
     BBp.###uLLp
     .CC.###..OO
     pCCu###u.OO
     AA..uuuKKu.
     AAuuGGuKKNN
     ..EEGGIIpNN
     o.EEp.IIp.p",
    // 16 machines, 11x11 (s16_11x11_2.txt)
    "...GG..pNN.
     p.pGGIIpNN.
     BBFFuIIKKu.
     BBFFuuuKKQQ
     uDDu###u.QQ
     uDDu###.MMp
     AAp.###uMMp
     AAEEu.u.uOO
     .uEEu.JJuOO
     pCCuHHJJLL.
     .CC.HHppLLo",
    // 17 machines, 12x12 (s20_12x12_2.txt)
    "...ouIIp.uRR
     ...FFII.NNRR
     .ppFFHHpNNpp
     p.EEuHHKKu.p
     BBEEuuuKKQQ.
     BBuu###uuQQp
     .CC.###uMM..
     pCC.###.MMp.
     .uDDuuu.uOO.
     AADDGGJJuOO.
     AAppGGJJLL..
     ..pp...pLL..",
    // 19 machines, 12x12 (s20_12x12_1.txt)
    "....HHppppTT
     CC.uHH..OOTT
     CCpGGJJpOOu.
     .u.GGJJLLu..
     BB..uuuLLQQ.
     BBu.###uuQQ.
     pDDu###uNNpp
     .DDu###uNNSS
     .uEEu.uKKuSS
     AAEEuIIKKuRR
     AApFFIIpMMRR
     o.pFFu.pMM.p",
    // 20 machines, 12x13 (s20_12x13_2.txt)
    "oEEpp..pQQ..
     uEE..uKKQQ..
     CCppIIKKuRR.
     CCGGII.MMRR.
     .uGGuu.MMp..
     BB.u###u.pWW
     BBu.###uOOWW
     pDDu###uOOu.
     pDD.uuuLL.TT
     AAuuHH.LLpTT
     AAFFHHuuNNu.
     ..FFpJJ.NNSS
     ....pJJ..pSS",
];

/// More rings with input vaults, for graphite presses only: their flow was checked with a press's
/// 1⅓ coal/s, too little for a smelter.
pub(crate) const LIGHT_VAULTS: &[&str] = &[
    // 5 machines, 7x8 (g8_7x8_1.txt)
    "p.oCCpp
     BB.CCEE
     BBu.uEE
     ..###..
     ..###..
     .u###u.
     AA...DD
     AAp.pDD",
    // 6 machines, 8x8 (g8_8x8_1.txt)
    "ppCC...o
     BBCC.EE.
     BBu..EEp
     ..###uFF
     ..###.FF
     .u###...
     AA..uDD.
     AAp..DDp",
    // 8 machines, 8x9 (g12_8x9_1.txt)
    "ppDD.FFp
     BBDDuFFp
     BBu..uHH
     ..###.HH
     ..###.GG
     ..###uGG
     AAu..EEp
     AACC.EE.
     ppCC...o",
    // 10 machines, 9x9 (g12_9x9_1.txt)
    "ppEEGGpJJ
     CCEEGG.JJ
     CCuu.u.u.
     BBu###uII
     BB.###.II
     p..###u.p
     AAuu.uHH.
     AADDFFHH.
     ppDDFFp.o",
    // 11 machines, 9x10 (g15_9x10_1.txt)
    "BB.FF.uKK
     BBuFFHHKK
     pDDp.HHpp
     pDD..u.JJ
     AAu###uJJ
     AA.###...
     ...###...
     .CCu.uuII
     .CCEEGGII
     o.pEEGGpp",
    // 13 machines, 10x10 (g20_10x10_1.txt)
    "CC.ppHH..o
     CCuFFHHuMM
     pDDFF.IIMM
     pDDu..IIpp
     BBu###uKK.
     BB.###.KK.
     u..###uJJ.
     AAu...uJJp
     AAEE.GGuLL
     p.EEpGG.LL",
    // 14 machines, 10x11 (g20_10x11_1.txt)
    "o..GGp...p
     .EEGGII.NN
     pEEuuIIuNN
     BB....uKK.
     BBu###uKKp
     AAu###..MM
     AAu###u.MM
     pDDuu.JJ.u
     .DDFFpJJLL
     .CCFFHHuLL
     pCCu.HH.p.",
    // 16 machines, 11x11 (n23_11x11_d1.3333_k0_1.txt)
    "CC.HHu.LL..
     CCpHHJJLLu.
     .uFFuJJp.PP
     BBFFu...uPP
     BBp.###uNNp
     oEE.###.NNp
     uEE.###.uOO
     AA..u..KKOO
     AApGG..KKu.
     uDDGGIIpMMp
     .DDuuII.MM.",
    // 18 machines, 11x13 (g30_11x13_1.txt)
    ".DDp.pp.p.p
     .DDHH.KKOO.
     ..uHHuKKOOo
     ..FFp.pMMu.
     AAFF...MMRR
     AAu.###u.RR
     pCC.###uNNp
     .CCu###uNNp
     ppEE.u..uQQ
     ..EEII.LLQQ
     .BBuIIpLL.p
     pBBGG.JJuPP
     p..GGpJJ.PP",
    // 19 machines, 12x12 (g30_12x12_1.txt)
    "CCpGGJJuuRRp
     CC.GGJJMMRR.
     uEEuIIpMMuSS
     .EEuIIpLLuSS
     .pp.u..LLQQp
     BB..###u.QQ.
     BBp.###uOOpp
     uDDu###uOOp.
     .DD...uuNN..
     .uFFuuKKNNp.
     AAFFHHKKuPP.
     AAp.HHp.oPP.",
    // 20 machines, 12x12 (n30_12x12_d1.3333_k0_2.txt)
    "..GGp.ouPPu.
     CCGGIIKKPPTT
     CCu.IIKKppTT
     ppFFu.uMM..u
     BBFF...MMpSS
     BBuu###uOOSS
     .DD.###uOO..
     pDDu###.pQQ.
     .pEE..uLLQQ.
     AAEEuJJLLuRR
     AAuHHJJ.NNRR
     .p.HHpp.NNpp",
    // 22 machines, 12x13 (g36_12x13_1.txt)
    "oFFp.KK.pTT.
     uFFppKKOOTT.
     BBppIIuOOuVV
     BBGGII.NNuVV
     .uGG.uuNNSSp
     pEE.###.pSS.
     pEEu###uQQ.p
     .DDu###.QQu.
     uDD.u.uMMRR.
     AApHHJJMMRRu
     AApHHJJp.pUU
     uCC..uLLPPUU
     .CC...LLPPu.",
    // 24 machines, 13x13 (n36_13x13_d1.3333_k0_1.txt)
    "CC.JJuNNp.UU.
     CCuJJ.NN.uUUu
     pEEppMM.QQpXX
     .EEIIMMuQQ.XX
     BBuIIu..p.pWW
     BBGGu###.RRWW
     .pGG.###uRRu.
     .DDp.###..TT.
     .DDHHu.uPPTTu
     AAuHHLLuPPpVV
     AAFFpLLOOppVV
     .pFFKKpOO.SSu
     ...uKKp..oSS.",
    // 29 machines, 14x14 (g45_14x14_1.txt)
    "DDp..p.pSSuYYp
     DDHH..OOSS.YY.
     uuHHLLOOuUUu22
     CC.uLLuPPUU.22
     CC.KKp.PPpXX.p
     .ppKK..u.pXX11
     BBGGu###.TTu11
     BBGGu###uTT.uu
     uFFu.###uuu.00
     .FFJJ.u.RRWW00
     AApJJMMpRRWWpp
     AApIIMM.QQu.ZZ
     uEEIIuNNQQVVZZ
     .EEu.oNNppVVu.",
    // 30 machines, 14x14 (n45_14x14_d1.3333_k0_1.txt)
    ".EE..pOOp...33
     .EEuLLOOpVVu33
     ppHHLLuQQVV..p
     BBHHuNNQQuXX22
     BBuJJNNpSSXX22
     oDDJJu..SSp00u
     .DDp.###uUU00u
     .pGGu###uUUu11
     AAGGu###u.WW11
     AAuII.u.RRWWpp
     .CCIIMM.RRuZZ.
     pCCppMMppTTZZ.
     .uFFKKuPPTTYYp
     ..FFKK.PP.uYY.",
    // 33 machines, 15x14 (n45_15x14_d1.3333_k0_2.txt)
    "pFF...PPpp.u33p
     pFFKKuPPTTYY33.
     CCuKKOOuTTYYu66
     CCHHpOORRpp0066
     BBHHMMuRRVV00.p
     BBu.MMuu.VVu22.
     pEEpp.###uXX22.
     .EEJJu###uXXp55
     .DDJJ.###u.u.55
     .DDuLL.uuUUZZu.
     .pGGLLpQQUUZZ44
     AAGGpNNQQpWWp44
     AAuIINNuSSWW11.
     p..II.o.SSuu11p",
];

/// Rings whose own vault is filled by phase inlets from the edge.
pub(crate) const HUBS: &[&str] = &[];

fn is_machine(c: char) -> bool {
    c.is_ascii_alphanumeric() && !matches!(c, 'u' | 'p' | 'o' | 'i' | 'e')
}

/// Machines in a template.
fn machines(tpl: &str) -> usize {
    tpl.chars().filter(|&c| is_machine(c)).collect::<std::collections::HashSet<_>>().len()
}

/// Inlets in a template.
fn inlets(tpl: &str) -> usize {
    tpl.chars().filter(|&c| c == 'e').count()
}

/// Phase inlets each raw item needs: full ones first, then at most one part-full.
fn chunks(fed: &Fed) -> Vec<(String, f64)> {
    let mut out = Vec::new();
    for (res, &rate) in &fed.raw {
        let mut left = rate;
        while left > 1e-9 {
            let take = left.min(BUS_MAX_PHASE);
            out.push((res.clone(), take));
            left -= take;
        }
    }
    out
}

/// The templates for a machine, with or without inlets.
fn templates(light: bool, input_vault: bool) -> impl Iterator<Item = &'static str> {
    let (heavy, more): (&[&str], &[&str]) = if input_vault { (VAULTS, LIGHT_VAULTS) } else { (HUBS, &[]) };
    heavy.iter().chain(if light { more } else { &[] }).copied()
}

fn tiles(t: &str) -> usize {
    let rows: Vec<&str> = t.lines().collect();
    rows.len() * rows[0].trim().len()
}

/// The smallest template with room for the stage's machines and the inlets it needs.
fn template(fed: &Fed, input_vault: bool) -> Option<&'static str> {
    let stage = fed.stages.first()?;
    let need = if input_vault { 0 } else { chunks(fed).len() };
    templates(stage.block == "graphite-press", input_vault)
        .filter(|t| machines(t) as f64 >= stage.count - 1e-9 && inlets(t) >= need)
        .min_by_key(|t| tiles(t))
}

/// The machines a ring holds: each feeds from unloaders and dumps into collectors.
const MACHINES: &[(&str, &str, &[&str])] = &[
    ("silicon-smelter", "silicon", &["sand", "coal"]),
    ("graphite-press", "graphite", &["coal"]),
];

/// The area of the template a ring of `count` machines with `need` inlets would use: a lower
/// bound on its exported area (power may add an edge).
pub(crate) fn ring_area(block: &str, count: f64, input_vault: bool, need: usize) -> Option<i32> {
    templates(block == "graphite-press", input_vault)
        .filter(|t| machines(t) as f64 >= count - 1e-9 && inlets(t) >= need)
        .map(|t| tiles(t) as i32)
        .min()
}

/// Whether `fed` is one stage of 2×2 machines from raw items that one ring can make.
fn fits(fed: &Fed, input_vault: bool) -> bool {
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
        && template(fed, input_vault).is_some()
}

/// A ring around its own vault: the request's input vault, or one its inlets fill. `None` when
/// the stage doesn't fit.
pub(crate) fn vault_ring(fed: &Fed, input_vault: bool) -> Option<Lay> {
    if !fits(fed, input_vault) {
        return None;
    }
    let tpl = template(fed, input_vault)?;
    let lay = super::layout_inner(&fed.stages, &LayoutArgs::from_fed(fed), Some(super::Row::VaultRing(tpl)))
        .ok()
        .flatten()?;
    if !input_vault {
        return Some(Lay { fixed: true, ..lay });
    }
    let mut lay = lay;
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

/// Where each collector sends, breadth first from the outlet along rows and columns, nearest
/// first. A bridge refuses items from the side it sends to, so links first avoid passing over a
/// machine; only if that leaves a machine without a collector that takes from it may a link pass
/// over a machine that touches another collector. `None` when neither way serves every machine.
fn link_tree(
    cell: &dyn Fn(i32, i32) -> char,
    collectors: &[(i32, i32)],
    outlet: (i32, i32),
    machines: usize,
) -> Option<HashMap<(i32, i32), (i32, i32)>> {
    let side = |(x, y): (i32, i32)| [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)];
    let mut touching: HashMap<char, usize> = HashMap::new();
    for &p in collectors {
        let ms: HashSet<char> = side(p).iter().map(|&(x, y)| cell(x, y)).filter(|&c| is_machine(c)).collect();
        for m in ms {
            *touching.entry(m).or_default() += 1;
        }
    }
    let tree = |relaxed: bool| -> Option<HashMap<(i32, i32), (i32, i32)>> {
        let mut parent = HashMap::new();
        let mut done: HashSet<(i32, i32)> = HashSet::from([outlet]);
        let mut queue = VecDeque::from([outlet]);
        while let Some((x, y)) = queue.pop_front() {
            let first = |(a, b): (i32, i32)| cell(a + (x - a).signum(), b + (y - b).signum());
            let mut next: Vec<(i32, i32)> = collectors
                .iter()
                .copied()
                .filter(|&(a, b)| {
                    let f = first((a, b));
                    !done.contains(&(a, b))
                        && ((a == x && (b - y).abs() <= 12) || (b == y && (a - x).abs() <= 12))
                        && (!is_machine(f) || relaxed && touching.get(&f).copied().unwrap_or(0) >= 2)
                })
                .collect();
            next.sort_by_key(|&(a, b)| (is_machine(first((a, b))), (a - x).abs() + (b - y).abs()));
            for p in next {
                parent.insert(p, (x, y));
                done.insert(p);
                queue.push_back(p);
            }
        }
        if parent.len() != collectors.len() {
            return None;
        }
        // Every machine needs a collector that doesn't send towards it.
        let mut served: HashSet<char> = HashSet::new();
        for (&(x, y), &(px, py)) in &parent {
            let towards = cell(x + (px - x).signum(), y + (py - y).signum());
            for (a, b) in side((x, y)) {
                let c = cell(a, b);
                if is_machine(c) && c != towards {
                    served.insert(c);
                }
            }
        }
        (served.len() == machines).then_some(parent)
    };
    tree(false).or_else(|| tree(true))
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
        let mut ends: Vec<(i32, i32)> = Vec::new();
        let mut starts: Vec<(i32, i32)> = Vec::new();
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
                    'e' => ends.push((x, y)),
                    'i' => starts.push((x, y)),
                    '.' => {}
                    c if is_machine(c) => {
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
        // Each inlet runs straight in from the edge to a cell beside the vault; full ones first.
        let mut feeds = chunks(&self.a.fed);
        feeds.sort_by(|a, b| b.1.total_cmp(&a.1));
        if !ends.is_empty() {
            if feeds.len() > ends.len() {
                return Err("ring has too few inlets".into());
            }
            for (&(ex, ey), (res, take)) in ends.iter().zip(feeds) {
                let &(sx, sy) = starts
                    .iter()
                    .filter(|&&(sx, sy)| sx == ex || sy == ey)
                    .min_by_key(|&&(sx, sy)| (sx - ex).abs() + (sy - ey).abs())
                    .ok_or("ring inlet has no start")?;
                let d = if sx < ex {
                    0
                } else if sy < ey {
                    1
                } else if sx > ex {
                    2
                } else {
                    3
                };
                let src = self.put1(PHASE, sx, sy, d)?;
                let dst = self.put1(PHASE, ex, ey, d)?;
                self.tag(src, take);
                self.tag(dst, take);
                self.link_b(src, dst)?;
                self.reserve(src, -1);
                self.append_item(&res, src, take);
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
        let parent = link_tree(&cell, &collectors, (ox, oy), placed.len()).ok_or("ring collectors leave a machine out")?;
        for p in &collectors {
            let to = parent[p];
            let to = if to == (ox, oy) { out } else { ts[&to] };
            self.link_b(ts[p], to)?;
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

#[cfg(test)]
mod tests {
    use super::*;
    use crate::pack_inlets::{inlets_packed, single_inlets};
    use crate::types::{FedProduct, Stage};

    fn smelters(count: f64) -> Fed {
        let mut fed = Fed::default();
        fed.stages.push(Stage {
            key: "silicon-smelter".into(),
            block: "silicon-smelter".into(),
            out: "silicon".into(),
            count,
            size: 2,
            power: true,
            boost: 1.0,
            craft_seconds: 2.0 / 3.0,
            inputs: [("sand".to_string(), 2.0), ("coal".to_string(), 1.0)].into_iter().collect(),
            ..Default::default()
        });
        fed.raw = [("sand".to_string(), 3.0 * count), ("coal".to_string(), 1.5 * count)].into_iter().collect();
        fed.products.insert("silicon".into(), FedProduct { kind: "item".into(), rate: 1.5 * count, ..Default::default() });
        fed
    }

    #[test]
    fn templates_link_every_machine_to_the_outlet() {
        for (light, input_vault) in [(false, true), (true, true), (false, false)] {
            for t in templates(light, input_vault) {
                let rows: Vec<Vec<char>> = t.lines().map(|r| r.trim().chars().collect()).collect();
                let cell = |x: i32, y: i32| {
                    rows.get(y as usize).and_then(|r| r.get(x as usize)).copied().filter(|_| x >= 0 && y >= 0).unwrap_or('.')
                };
                let mut collectors = vec![];
                let mut outlet = None;
                for (y, r) in rows.iter().enumerate() {
                    for (x, &c) in r.iter().enumerate() {
                        match c {
                            'p' => collectors.push((x as i32, y as i32)),
                            'o' => outlet = Some((x as i32, y as i32)),
                            _ => {}
                        }
                    }
                }
                assert_eq!(t.matches('#').count(), 9, "one vault in\n{t}");
                assert!(link_tree(&cell, &collectors, outlet.expect("outlet"), machines(t)).is_some(), "{t}");
            }
        }
    }

    #[test]
    fn input_vault_ring_brings_raw_items_through_the_vault_only() {
        let fed = smelters(12.0);
        let lay = vault_ring(&fed, true).and_then(single_inlets).expect("12 smelters around a vault");
        assert!(inlets_packed(&lay));
        assert!(lay.ports.items.is_empty(), "no item inlets besides the vault");
        let vaults = lay.ports.input_vaults.as_ref().expect("input vault");
        assert_eq!(vaults.len(), 1);
        assert_eq!(vaults[0].items, fed.raw);
        let count = |b: &str| lay.tiles.iter().filter(|t| t.block == b).count();
        assert_eq!(count("vault"), 1);
        assert_eq!(count("silicon-smelter"), 12);
        assert!(count("unloader") > 0);
        assert!((lay.width * lay.height) as usize <= tiles(template(&fed, true).unwrap()) + 2 * (lay.width + lay.height) as usize);
        // Without an input vault no ring template is offered.
        assert!(vault_ring(&fed, false).is_none());
    }
}
