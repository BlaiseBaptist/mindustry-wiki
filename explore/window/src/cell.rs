//! Cell-by-cell transfer matrix (broken profile) for strips of width `w`.
//!
//! The box is read column by column, west to east, each column bottom to top.
//! A state has one token per row: rows below `r` describe column x, the others
//! column x-1. See README.md for the conditions; the rules here were written
//! afresh, not derived from `model.rs`, so the two can be compared.

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Opt {
    pub w: usize,
    /// a feed belt never has a smelter behind or beside it
    pub noleak: bool,
    /// a feed belt never has a smelter behind it (lemma in README.md)
    pub noback: bool,
    /// every smelter has an empty cell (a node) within laser range, by columns
    pub power: bool,
    /// identify a cut with its mirror image
    pub flip: bool,
}

// token kinds (high nibble); the low nibble is a component id
pub const X: u8 = 0; // nothing to offer or to ask
pub const SLB: u8 = 1; // left half of an open smelter, bottom / top
pub const SLT: u8 = 2;
pub const DLB: u8 = 3; // left half of a finished smelter
pub const DLT: u8 = 4;
pub const SR: u8 = 5; // right half of an open smelter
pub const SD: u8 = 6; // right half of a finished smelter
pub const OP: u8 = 7; // silicon belt pointing east
pub const OQ: u8 = 8; // silicon belt not pointing east, exit not known yet
pub const OR: u8 = 9; // silicon belt not pointing east that reaches an outlet
pub const FP: u8 = 10; // feed belt pointing east
pub const FR: u8 = 11; // feed belt not pointing east that still needs an input
pub const FO: u8 = 12; // feed belt not pointing east that may take one more
pub const FD: u8 = 13; // feed belt with nothing left to take

// component kinds
pub const CS: u8 = 1; // smelter
pub const CF: u8 = 2; // feed chain
pub const CO: u8 = 3; // silicon chain

pub const PN: u8 = 1; // the cell below points up into this one
pub const CT: u8 = 2; // the cell below is the bottom half of a new smelter
pub const LF: u8 = 8; // the cell below is an inlet (it takes from no other belt)
pub const NQ: u8 = 4; // the cell below points east and still needs an input

pub const FAR: u8 = 7; // no node in the last 6 columns
pub const WAIT: u8 = 8; // WAIT+j: a smelter needs a node within j more columns

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct St {
    pub t: [u8; 6],
    /// component: kind<<4 | wants silicon belt<<2 | leaves
    pub c: [u8; 7],
    pub nc: u8,
    pub f: u8,
    pub p: u8,
}

#[inline]
fn kd(t: u8) -> u8 {
    t >> 4
}
#[inline]
fn id(t: u8) -> usize {
    (t & 15) as usize
}
#[inline]
fn tk(k: u8, i: usize) -> u8 {
    k << 4 | i as u8
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum C {
    Empty,
    /// a new smelter, or the forced continuation of one
    Smelter,
    /// silicon belt, direction 0..3 = E N W S
    Sil(u8),
    /// feed belt; true = it is an inlet
    Feed(u8, bool),
}

pub const CELLS: [C; 14] = [
    C::Empty,
    C::Smelter,
    C::Sil(0),
    C::Sil(1),
    C::Sil(2),
    C::Sil(3),
    C::Feed(0, false),
    C::Feed(1, false),
    C::Feed(2, false),
    C::Feed(3, false),
    C::Feed(0, true),
    C::Feed(1, true),
    C::Feed(2, true),
    C::Feed(3, true),
];

pub const GONE: usize = 15; // target "reaches an outlet"

impl St {
    pub fn start(o: &Opt) -> St {
        St { t: [0; 6], c: [0; 7], nc: 0, f: 0, p: if o.power { FAR } else { 0 } }
    }
    pub fn key(&self) -> u128 {
        let mut k = 0u128;
        for i in 0..6 {
            k = k << 8 | self.t[i] as u128;
        }
        for i in 0..6 {
            k = k << 8 | self.c[i] as u128;
        }
        k << 8 | (self.f << 4 | self.p) as u128
    }
    pub fn from_key(mut k: u128) -> St {
        let b = (k & 255) as u8;
        k >>= 8;
        let mut s = St { t: [0; 6], c: [0; 7], nc: 0, f: b >> 4, p: b & 15 };
        for i in (0..6).rev() {
            s.c[i] = (k & 255) as u8;
            if s.c[i] != 0 {
                s.nc += 1;
            }
            k >>= 8;
        }
        for i in (0..6).rev() {
            s.t[i] = (k & 255) as u8;
            k >>= 8;
        }
        s
    }
    fn new_comp(&mut self, v: u8) -> usize {
        self.c[self.nc as usize] = v;
        self.nc += 1;
        self.nc as usize - 1
    }
    /// feed chain or smelter `b` takes over everything of chain `a`
    fn join_feed(&mut self, a: usize, b: usize) -> bool {
        if a == b {
            return false;
        }
        let s = (self.c[a] & 3) + (self.c[b] & 3);
        if s > 2 {
            return false;
        }
        self.c[b] = self.c[b] & !3 | s;
        for t in self.t.iter_mut() {
            if kd(*t) >= FP && kd(*t) <= FO && id(*t) == a {
                *t = tk(kd(*t), b);
            }
        }
        true
    }
    fn join_sil(&mut self, a: usize, b: usize) -> bool {
        if a == b {
            return false;
        }
        for t in self.t.iter_mut() {
            if kd(*t) == OQ && id(*t) == a {
                *t = if b == GONE { tk(OR, 0) } else { tk(OQ, b) };
            }
        }
        true
    }
    /// Tidy up: finished parts lose their ids, unmeetable demands fail,
    /// components are renumbered in order of first appearance.
    fn settle(mut self, o: &Opt, r: usize) -> Option<St> {
        let mut need = [0u8; 7];
        let mut side = [false; 7];
        let mut open = [false; 7];
        for (i, &t) in self.t.iter().enumerate() {
            match kd(t) {
                SLB | SLT | SR => side[id(t)] = true,
                FR => need[id(t)] += 1,
                FO => open[id(t)] = true,
                FP if i == r && self.f & NQ != 0 => need[id(t)] += 1,
                _ => {}
            }
        }
        let mut done = [false; 7];
        for i in 0..self.nc as usize {
            let c = self.c[i];
            let n = c & 3;
            if n + need[i] > 2 {
                return None;
            }
            if c >> 4 == CS {
                let on = c & 4 != 0;
                if on && !side[i] || n < 2 && !side[i] && !open[i] && need[i] == 0 {
                    return None;
                }
                done[i] = n == 2 && !on;
            }
        }
        let mut map = [255u8; 7];
        let mut c2 = [0u8; 7];
        let mut n2 = 0u8;
        for t in self.t.iter_mut() {
            let (k, i) = (kd(*t), id(*t));
            if matches!(k, X | DLB | DLT | SD | OR | FD) {
                continue;
            }
            if k == FO && self.c[i] & 3 == 2 {
                *t = if o.noleak { tk(FD, 0) } else { 0 };
                continue;
            }
            if done[i] {
                *t = match k {
                    SLB => tk(DLB, 0),
                    SLT => tk(DLT, 0),
                    SR => {
                        if o.noleak || o.noback {
                            tk(SD, 0)
                        } else {
                            0
                        }
                    }
                    _ => return None,
                };
                continue;
            }
            if map[i] == 255 {
                map[i] = n2;
                c2[n2 as usize] = self.c[i];
                n2 += 1;
            }
            *t = tk(k, map[i] as usize);
        }
        self.c = c2;
        self.nc = n2;
        Some(self)
    }

    /// End of a column: nodes get one column further away.
    pub fn next_column(mut self, o: &Opt) -> Option<St> {
        if self.f != 0 {
            return None;
        }
        if o.power {
            self.p = match self.p {
                q if q < 6 => q + 1,
                6 | FAR => FAR,
                WAIT => return None,
                q => q - 1,
            };
        }
        Some(self)
    }
    /// The same cut seen upside down.
    pub fn flipped(&self, o: &Opt) -> St {
        let mut s = *self;
        for i in 0..o.w {
            let t = self.t[o.w - 1 - i];
            s.t[i] = match kd(t) {
                SLB => tk(SLT, id(t)),
                SLT => tk(SLB, id(t)),
                DLB => tk(DLT, 0),
                DLT => tk(DLB, 0),
                _ => t,
            };
        }
        s.settle(o, 99).unwrap()
    }
    /// Nothing is left open after the last column.
    pub fn closed(&self) -> bool {
        self.f == 0
            && self.t.iter().all(|&t| matches!(kd(t), X | SD | OR | FD))
            && self.p < WAIT
    }
}

fn is_smelter(k: u8) -> bool {
    k >= SLB && k <= SD
}
fn is_sil(k: u8) -> bool {
    k >= OP && k <= OR
}
fn is_feed(k: u8) -> bool {
    k >= FP
}

/// Put `cell` at row r. Returns the new state, new smelters, empty cells.
pub fn place(o: &Opt, s0: &St, r: usize, cell: C, first: bool, last: bool) -> Option<(St, u32, u32)> {
    let w = o.w;
    let mut s = *s0;
    let wt = s.t[r];
    let wk = kd(wt);
    let st = if r > 0 { s.t[r - 1] } else { 0 };
    let sk = kd(st);
    let (pn, ct, nq) = (s.f & PN != 0, s.f & CT != 0, s.f & NQ != 0);
    let lf = s.f & LF != 0;
    let inert = if o.noleak { tk(FD, 0) } else { 0 };
    s.f = 0;
    if ct || (SLB..=DLT).contains(&wk) {
        if cell != C::Smelter || last && ct {
            return None;
        }
    }
    match cell {
        C::Empty => {
            if pn || nq || matches!(wk, OP | FP | FR) {
                return None;
            }
            s.t[r] = 0;
            if o.power {
                s.p = 0;
            }
            Some((s.settle(o, r)?, 0, 1))
        }
        C::Smelter => {
            let right = (SLB..=DLT).contains(&wk);
            if right && ct {
                return None;
            }
            let mut dk = 0;
            // g = component, GONE if finished
            let g = if right {
                if wk == DLB || wk == DLT { GONE } else { id(wt) }
            } else if ct {
                if sk == DLB { GONE } else { id(st) }
            } else {
                if last || r + 1 >= w {
                    return None;
                }
                dk = 1;
                s.f |= CT;
                if o.power && s.p == FAR {
                    s.p = WAIT + 7;
                }
                s.new_comp(CS << 4 | 4)
            };
            if !ct && wk != SLT && wk != DLT {
                // below is another block
                if nq {
                    return None;
                }
                if is_sil(sk) {
                    if pn {
                        return None;
                    }
                    if g != GONE {
                        s.c[g] &= !4;
                    }
                }
                if is_feed(sk) {
                    if pn {
                        if g == GONE || !s.join_feed(id(st), g) {
                            return None;
                        }
                        if lf {
                            s.t[r - 1] = inert;
                        }
                    } else if o.noleak {
                        return None;
                    }
                }
            }
            if !right {
                match wk {
                    OP | FR => return None,
                    OQ | OR if g != GONE => s.c[g] &= !4,
                    FP => {
                        if g == GONE || !s.join_feed(id(wt), g) {
                            return None;
                        }
                    }
                    FO | FD if o.noleak => return None,
                    _ => {}
                }
            }
            s.t[r] = match (right, wk, ct) {
                (true, _, _) => {
                    if g == GONE {
                        if o.noleak || o.noback { tk(SD, 0) } else { 0 }
                    } else {
                        tk(SR, g)
                    }
                }
                (_, _, true) if g == GONE => tk(DLT, 0),
                (_, _, true) => tk(SLT, g),
                _ => tk(SLB, g),
            };
            Some((s.settle(o, r)?, dk, 0))
        }
        C::Sil(d) => {
            if nq || matches!(wk, FP | FR) || pn && is_feed(sk) || pn && d == 3 || wk == OP && d == 2 {
                return None;
            }
            let tgt = match d {
                3 if r == 0 => GONE,
                3 => match sk {
                    OP | OQ => id(st),
                    OR => GONE,
                    _ => return None,
                },
                2 if first => GONE,
                2 => match wk {
                    OQ => id(wt),
                    OR => GONE,
                    _ => return None,
                },
                1 if r + 1 == w => GONE,
                0 if last => GONE,
                _ => s.new_comp(CO << 4),
            };
            if d == 1 && r + 1 < w {
                s.f |= PN;
            }
            if wk == SR {
                s.c[id(wt)] &= !4;
            }
            if matches!(sk, SLB | SLT | SR) {
                s.c[id(st)] &= !4;
            }
            s.t[r] = if d == 0 && !last {
                tk(OP, tgt)
            } else if tgt == GONE {
                tk(OR, 0)
            } else {
                tk(OQ, tgt)
            };
            if wk == OP && !s.join_sil(id(wt), tgt) {
                return None;
            }
            if pn && !s.join_sil(id(st), tgt) {
                return None;
            }
            Some((s.settle(o, r)?, 0, 0))
        }
        C::Feed(d, leaf) => {
            if wk == OP || pn && is_sil(sk) || pn && d == 3 || wk == FP && d == 2 {
                return None;
            }
            if nq && d != 3 || wk == FR && d != 2 {
                return None;
            }
            if o.noleak && (wk == SR || wk == SD) && d != 2 {
                return None;
            }
            if o.noleak && is_smelter(sk) && d != 3 {
                return None;
            }
            if o.noback && (d == 0 && (wk == SR || wk == SD) || d == 1 && is_smelter(sk)) {
                return None;
            }
            let pred = wk == FP || pn;
            let edge = r == 0 || r + 1 == w || first || last;
            if leaf && (pred || !edge) {
                return None;
            }
            let ask = !leaf && !pred;
            if ask && !(r + 1 < w && d != 1 || !last && d != 0) {
                return None;
            }
            let tgt = match d {
                3 => match sk {
                    SLB | SLT | SR => id(st),
                    FP | FO if !lf => id(st),
                    FR => {
                        s.t[r - 1] = tk(FO, id(st));
                        id(st)
                    }
                    _ => return None,
                },
                2 => match wk {
                    SR | FR | FO if !first => id(wt),
                    _ => return None,
                },
                1 if r + 1 == w => return None,
                0 if last => return None,
                _ => s.new_comp(CF << 4),
            };
            if r == 0 && d == 3 {
                return None;
            }
            if d == 1 {
                s.f |= PN;
            }
            s.t[r] = if d == 0 {
                if ask {
                    s.f |= NQ;
                }
                tk(FP, tgt)
            } else if ask {
                tk(FR, tgt)
            } else {
                tk(FO, tgt)
            };
            if leaf {
                if s.c[tgt] & 3 == 2 {
                    return None;
                }
                s.c[tgt] += 1;
                if d <= 1 {
                    if r + 1 < w {
                        s.f |= LF;
                    }
                } else {
                    s.t[r] = inert;
                }
            }
            if wk == FP && !s.join_feed(id(wt), tgt) {
                return None;
            }
            if pn {
                if !s.join_feed(id(st), tgt) {
                    return None;
                }
                if lf {
                    s.t[r - 1] = inert;
                }
            }
            Some((s.settle(o, r)?, 0, 0))
        }
    }
}
