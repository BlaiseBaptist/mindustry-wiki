//! Column-by-column transfer matrix for strips of fixed width `w`.
//!
//! A strip has rows 0..w (row 0 is the south edge) and is read west to east,
//! one column at a time. Only *local necessary conditions* of a working print
//! are modelled (see README.md in this folder for the list and why each one is
//! necessary). Power is ignored, so every bound found here is a lower bound.
//!
//! A cut between column x and x+1 is described by one token per row, saying
//! what the cell (x, r) means for the cell (x+1, r), plus a small table of
//! components (open smelter demands, open feed chains, open silicon chains).

use std::collections::HashMap;

pub const E: u8 = 0; // directions: east, north, west, south
pub const N: u8 = 1;
pub const W: u8 = 2;
pub const S: u8 = 3;

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Tok {
    /// Nothing for the next cell (empty, node, or a belt that needs nothing).
    E,
    /// A feed belt that may not have a smelter beside or behind it and takes
    /// no more inputs (used only with the no-leak rule).
    Blk,
    /// Left half of a smelter: the next cell is its right half. bool = top row.
    SL(u8, bool),
    /// Right half of smelter (component id): the next cell touches it.
    SR(u8),
    /// Silicon belt pointing east into the next cell.
    EO(u8),
    /// Silicon belt not pointing east; the next cell may point west into it.
    XO(u8),
    /// Feed belt pointing east into the next cell.
    EF(u8),
    /// Feed belt not pointing east; bool = the next cell MUST point west into
    /// it (it has no input yet), else it may.
    XF(u8, bool),
}

#[derive(Clone, Copy, PartialEq, Eq, Hash, Debug)]
pub enum Comp {
    /// A smelter: d = inlets (leaves) its feed forest still needs (0..2),
    /// on = it still needs an adjacent silicon belt.
    Sm { d: u8, on: bool },
    /// A feed chain whose end lies to the east; c = leaves above it (cap 2).
    FOpen(u8),
    /// A silicon chain whose end lies to the east.
    OOpen,
    /// A silicon chain that already reaches an outlet.
    ORes,
}

#[derive(Clone, PartialEq, Eq, Hash, Debug)]
pub struct State {
    pub toks: Vec<Tok>,
    pub comps: Vec<Comp>,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Cell {
    Emp,
    /// smelter tile: top row?, new (left half) or continuing (right half)
    Sm { top: bool, new: bool },
    Belt { dir: u8, o: bool },
}

#[derive(Clone, Copy, Debug)]
pub struct Opts {
    pub w: usize,
    /// The no-leak rule: a feed belt never has a smelter at its back or side.
    pub noleak: bool,
}

impl State {
    pub fn start(w: usize) -> State {
        State { toks: vec![Tok::E; w], comps: vec![] }
    }

    /// Renumber components by first appearance; drop unreferenced ones.
    fn canon(toks: Vec<Tok>, comps: &[Comp]) -> State {
        let mut map: Vec<Option<u8>> = vec![None; comps.len()];
        let mut out: Vec<Comp> = vec![];
        let mut res_id: Option<u8> = None;
        let mut get = |id: u8, out: &mut Vec<Comp>| -> u8 {
            let id = id as usize;
            if comps[id] == Comp::ORes {
                if let Some(r) = res_id {
                    return r;
                }
                let r = out.len() as u8;
                out.push(Comp::ORes);
                res_id = Some(r);
                return r;
            }
            if let Some(m) = map[id] {
                return m;
            }
            let m = out.len() as u8;
            out.push(comps[id]);
            map[id] = Some(m);
            m
        };
        let toks = toks
            .into_iter()
            .map(|t| match t {
                Tok::SL(g, b) => Tok::SL(get(g, &mut out), b),
                Tok::SR(g) => Tok::SR(get(g, &mut out)),
                Tok::EO(g) => Tok::EO(get(g, &mut out)),
                Tok::XO(g) => Tok::XO(get(g, &mut out)),
                Tok::EF(g) => Tok::EF(get(g, &mut out)),
                Tok::XF(g, b) => Tok::XF(get(g, &mut out), b),
                t => t,
            })
            .collect();
        State { toks, comps: out }
    }
}

fn is_belt_into(c: Cell, dir: u8) -> bool {
    matches!(c, Cell::Belt { dir: d, .. } if d == dir)
}

/// Candidate cells for row r given the left token (cheap per-row pruning).
fn candidates(o: &Opts, lt: &[Tok], r: usize, first: bool, last: bool) -> Vec<Cell> {
    let w = o.w;
    let t = lt[r];
    if let Tok::SL(_, top) = t {
        return vec![Cell::Sm { top, new: false }];
    }
    let mut v = vec![];
    // empty
    let empty_ok = match t {
        Tok::EO(_) | Tok::EF(_) => false,
        Tok::XF(_, true) => false,
        _ => true,
    };
    if empty_ok {
        v.push(Cell::Emp);
    }
    // new smelter tiles (pairing checked in the DFS)
    if !last {
        let sm_ok = match t {
            Tok::EO(_) => false,
            Tok::XF(_, true) => false,
            Tok::XF(_, false) | Tok::Blk => !o.noleak,
            _ => true,
        };
        if sm_ok {
            if r + 1 < w {
                v.push(Cell::Sm { top: false, new: true });
            }
            if r >= 1 {
                v.push(Cell::Sm { top: true, new: true });
            }
        }
    }
    for dir in 0..4u8 {
        for &ob in &[true, false] {
            // pointing out of the box: only silicon (an outlet)
            let out = (dir == S && r == 0)
                || (dir == N && r + 1 == w)
                || (dir == W && first)
                || (dir == E && last);
            if out && !ob {
                continue;
            }
            let ok = match t {
                Tok::E => dir != W || first,
                Tok::Blk => dir != W,
                Tok::SL(..) => unreachable!(),
                Tok::SR(_) => {
                    if dir == W {
                        !ob // into the smelter: feed only
                    } else {
                        ob || !o.noleak
                    }
                }
                Tok::EO(_) => ob && dir != W,
                Tok::XO(_) => dir != W || ob,
                Tok::EF(_) => !ob && dir != W,
                Tok::XF(_, req) => {
                    if dir == W {
                        !ob
                    } else {
                        !req
                    }
                }
            };
            if ok {
                v.push(Cell::Belt { dir, o: ob });
            }
        }
    }
    v
}

/// Vertical consistency of rows r (a) and r+1 (b).
fn pair_ok(o: &Opts, a: Cell, b: Cell) -> bool {
    // smelter pairing
    let a_bot_new = matches!(a, Cell::Sm { top: false, new: true });
    let b_top_new = matches!(b, Cell::Sm { top: true, new: true });
    if a_bot_new != b_top_new {
        return false;
    }
    let a_bot_old = matches!(a, Cell::Sm { top: false, new: false });
    let b_top_old = matches!(b, Cell::Sm { top: true, new: false });
    if a_bot_old != b_top_old {
        return false;
    }
    let a_sm_top = matches!(a, Cell::Sm { top: true, .. });
    let b_sm_bot = matches!(b, Cell::Sm { top: false, .. });
    // a points north into b
    if let Cell::Belt { dir: N, o: ao } = a {
        match b {
            Cell::Emp => return false,
            Cell::Belt { dir: S, .. } => return false,
            Cell::Belt { o: bo, .. } => {
                if ao != bo {
                    return false;
                }
            }
            Cell::Sm { .. } => {
                if ao {
                    return false;
                }
            }
        }
    }
    if let Cell::Belt { dir: S, o: bo } = b {
        match a {
            Cell::Emp => return false,
            Cell::Belt { dir: N, .. } => return false,
            Cell::Belt { o: ao, .. } => {
                if ao != bo {
                    return false;
                }
            }
            Cell::Sm { .. } => {
                if bo {
                    return false;
                }
            }
        }
    }
    if o.noleak {
        // feed belt with a smelter at its back or side
        if a_sm_top {
            if let Cell::Belt { dir, o: false } = b {
                if dir != S {
                    return false;
                }
            }
        }
        if b_sm_bot {
            if let Cell::Belt { dir, o: false } = a {
                if dir != N {
                    return false;
                }
            }
        }
    }
    true
}

struct Uf {
    p: Vec<usize>,
}
impl Uf {
    fn find(&mut self, x: usize) -> usize {
        let mut x = x;
        while self.p[x] != x {
            self.p[x] = self.p[self.p[x]];
            x = self.p[x];
        }
        x
    }
    /// false if already joined (a cycle in the successor graph)
    fn union(&mut self, a: usize, b: usize) -> bool {
        let (a, b) = (self.find(a), self.find(b));
        if a == b {
            return false;
        }
        self.p[a] = b;
        true
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
enum Term {
    Outlet,
    ERoot { o: bool },
}

/// Evaluate one full column. Returns the successor states (several when feed
/// belts without inputs may be inlets or wait for an input from the east).
fn eval(
    o: &Opts,
    st: &State,
    cells: &[Cell],
    first: bool,
    last: bool,
    out: &mut Vec<(State, u32)>,
) {
    let w = o.w;
    let lt = &st.toks;
    let nc = st.comps.len();
    let cell_node = |r: usize| nc + r;
    let sm_node = |rb: usize| nc + w + rb;
    let term_base = nc + 2 * w;
    let n = term_base + w;

    // bottom row of each smelter tile in this column, and its node
    let sm_bottom = |r: usize| -> usize {
        match cells[r] {
            Cell::Sm { top: true, .. } => r - 1,
            _ => r,
        }
    };
    // node of the smelter that owns tile r of this column
    let smelter_of = |r: usize| -> usize {
        match cells[r] {
            Cell::Sm { new: true, .. } => sm_node(sm_bottom(r)),
            Cell::Sm { new: false, .. } => match lt[r] {
                Tok::SL(g, _) => g as usize,
                _ => unreachable!(),
            },
            _ => unreachable!(),
        }
    };

    // preds of each belt known now (west EF token, vertical neighbours)
    let mut has_pred = vec![false; w];
    for r in 0..w {
        if let Cell::Belt { o: false, .. } = cells[r] {
            let mut p = matches!(lt[r], Tok::EF(_));
            if r >= 1 && is_belt_into(cells[r - 1], N) {
                p = true;
            }
            if r + 1 < w && is_belt_into(cells[r + 1], S) {
                p = true;
            }
            has_pred[r] = p;
        }
    }
    // feed belts with no input yet: leaf (inlet) or required-input choices
    let mut choice_rows: Vec<(usize, bool, bool)> = vec![]; // (row, can_leaf, can_req)
    for r in 0..w {
        if let Cell::Belt { dir, o: false } = cells[r] {
            if !has_pred[r] {
                let can_leaf = r == 0 || r + 1 == w || first || last;
                let can_req = dir != E && !last;
                if !can_leaf && !can_req {
                    return;
                }
                choice_rows.push((r, can_leaf, can_req));
            }
        }
    }

    // build the successor graph once; leaf choices only change counts/tokens
    let mut uf = Uf { p: (0..n).collect() };
    let mut succ: Vec<Option<usize>> = vec![None; n];
    let mut term: Vec<Option<Term>> = vec![None; n];
    let mut nterm = 0usize;
    let mut new_term = |t: Term, term: &mut Vec<Option<Term>>| -> usize {
        let id = term_base + nterm;
        nterm += 1;
        term[id] = Some(t);
        id
    };
    // left open chains point into this column
    for r in 0..w {
        match lt[r] {
            Tok::EO(g) | Tok::EF(g) => {
                let tgt = match cells[r] {
                    Cell::Belt { .. } => cell_node(r),
                    Cell::Sm { .. } => smelter_of(r),
                    Cell::Emp => return,
                };
                succ[g as usize] = Some(tgt);
            }
            _ => {}
        }
    }
    for r in 0..w {
        if let Cell::Belt { dir, o: ob } = cells[r] {
            let tgt = match dir {
                E => {
                    if last {
                        new_term(Term::Outlet, &mut term)
                    } else {
                        new_term(Term::ERoot { o: ob }, &mut term)
                    }
                }
                W => {
                    if first {
                        new_term(Term::Outlet, &mut term)
                    } else {
                        match lt[r] {
                            Tok::SR(g) => g as usize,
                            Tok::XO(g) => {
                                if st.comps[g as usize] == Comp::ORes {
                                    new_term(Term::Outlet, &mut term)
                                } else {
                                    g as usize
                                }
                            }
                            Tok::XF(g, _) => g as usize,
                            _ => return,
                        }
                    }
                }
                N => {
                    if r + 1 == w {
                        new_term(Term::Outlet, &mut term)
                    } else {
                        match cells[r + 1] {
                            Cell::Belt { .. } => cell_node(r + 1),
                            Cell::Sm { .. } => smelter_of(r + 1),
                            Cell::Emp => return,
                        }
                    }
                }
                _ => {
                    if r == 0 {
                        new_term(Term::Outlet, &mut term)
                    } else {
                        match cells[r - 1] {
                            Cell::Belt { .. } => cell_node(r - 1),
                            Cell::Sm { .. } => smelter_of(r - 1),
                            Cell::Emp => return,
                        }
                    }
                }
            };
            succ[cell_node(r)] = Some(tgt);
        }
    }
    for x in 0..n {
        if let Some(y) = succ[x] {
            if !uf.union(x, y) {
                return; // cycle
            }
        }
    }
    // class roots and kinds
    let mut root_of_class: Vec<Option<usize>> = vec![None; n];
    let mut is_node = vec![false; n];
    for g in 0..nc {
        is_node[g] = true;
    }
    for r in 0..w {
        match cells[r] {
            Cell::Belt { .. } => is_node[cell_node(r)] = true,
            Cell::Sm { top: false, new: true } => is_node[sm_node(r)] = true,
            _ => {}
        }
    }
    for x in term_base..term_base + nterm {
        is_node[x] = true;
    }
    for x in 0..n {
        if is_node[x] && succ[x].is_none() {
            let c = uf.find(x);
            debug_assert!(root_of_class[c].is_none());
            root_of_class[c] = Some(x);
        }
    }
    // kind of each class: true = silicon (O)
    let class_kind = |x: usize, uf: &mut Uf| -> Option<bool> {
        let c = uf.find(x);
        let rt = root_of_class[c]?;
        if rt < nc {
            match st.comps[rt] {
                Comp::Sm { .. } => Some(false),
                Comp::ORes => Some(true),
                _ => None, // open chains always have a successor
            }
        } else if rt >= term_base {
            match term[rt].unwrap() {
                Term::Outlet => Some(true),
                Term::ERoot { o } => Some(o),
            }
        } else {
            Some(false) // a new smelter
        }
    };
    // kinds must agree
    for g in 0..nc {
        let want = match st.comps[g] {
            Comp::FOpen(_) => Some(false),
            Comp::OOpen => Some(true),
            _ => None,
        };
        if let Some(wk) = want {
            if class_kind(g, &mut uf) != Some(wk) {
                return;
            }
        }
    }
    for r in 0..w {
        if let Cell::Belt { o: ob, .. } = cells[r] {
            if class_kind(cell_node(r), &mut uf) != Some(ob) {
                return;
            }
        }
    }

    // silicon adjacency for smelters touched in this column
    // smelter node -> got an adjacent silicon belt
    let mut o_hit = vec![false; n];
    for r in 0..w {
        // left token silicon belt beside a new smelter tile
        if let Cell::Sm { new: true, .. } = cells[r] {
            if let Tok::XO(_) = lt[r] {
                o_hit[smelter_of(r)] = true;
            }
        }
        // a silicon belt in this column beside a smelter on the left
        if let (Tok::SR(g), Cell::Belt { o: true, .. }) = (lt[r], cells[r]) {
            o_hit[g as usize] = true;
        }
        if let Cell::Sm { .. } = cells[r] {
            if r >= 1 {
                if let Cell::Belt { o: true, .. } = cells[r - 1] {
                    o_hit[smelter_of(r)] = true;
                }
            }
            if r + 1 < w {
                if let Cell::Belt { o: true, .. } = cells[r + 1] {
                    o_hit[smelter_of(r)] = true;
                }
            }
        }
    }

    let nch = choice_rows.len();
    let combos = 1u32 << nch;
    'combo: for mask in 0..combos {
        let mut leaf = vec![false; w];
        let mut req = vec![false; w];
        for (i, &(r, cl, cr)) in choice_rows.iter().enumerate() {
            let want_leaf = mask >> i & 1 == 1;
            if want_leaf && !cl || !want_leaf && !cr {
                continue 'combo;
            }
            if want_leaf {
                leaf[r] = true;
            } else {
                req[r] = true;
            }
        }
        // leaf counts per class
        let mut cnt = vec![0u8; n];
        for g in 0..nc {
            if let Comp::FOpen(c) = st.comps[g] {
                let k = uf.find(g);
                cnt[k] = (cnt[k] + c).min(2);
            }
        }
        for r in 0..w {
            if leaf[r] {
                let k = uf.find(cell_node(r));
                cnt[k] = (cnt[k] + 1).min(2);
            }
        }
        // new component table: reuse old indices for old smelters, new ids for others
        let mut comps: Vec<Comp> = st.comps.clone();
        // smelter demand updates
        let mut sm_id: Vec<Option<u8>> = vec![None; n];
        for g in 0..nc {
            if let Comp::Sm { d, on } = st.comps[g] {
                let k = uf.find(g);
                let nd = d.saturating_sub(cnt[k]);
                comps[g] = Comp::Sm { d: nd, on: on && !o_hit[g] };
                sm_id[g] = Some(g as u8);
            }
        }
        let mut dk = 0u32;
        for r in 0..w {
            if let Cell::Sm { top: false, new: true } = cells[r] {
                let x = sm_node(r);
                let k = uf.find(x);
                let id = comps.len() as u8;
                comps.push(Comp::Sm { d: 2u8.saturating_sub(cnt[k]), on: !o_hit[x] });
                sm_id[x] = Some(id);
                dk += 1;
            }
        }
        // ids for classes rooted at an east root / outlet
        let res_id = comps.len() as u8;
        comps.push(Comp::ORes);
        let mut class_id: Vec<Option<u8>> = vec![None; n];
        for x in 0..n {
            if let Some(rt) = root_of_class[x] {
                let id = if rt < nc && st.comps[rt] == Comp::ORes {
                    res_id
                } else if rt < nc || (rt >= nc + w && rt < term_base) {
                    sm_id[rt].unwrap()
                } else {
                    match term[rt].unwrap() {
                        Term::Outlet => res_id,
                        Term::ERoot { o: true } => {
                            comps.push(Comp::OOpen);
                            (comps.len() - 1) as u8
                        }
                        Term::ERoot { o: false } => {
                            comps.push(Comp::FOpen(cnt[x]));
                            (comps.len() - 1) as u8
                        }
                    }
                };
                class_id[x] = Some(id);
            }
        }
        let cid = |x: usize, uf: &mut Uf| class_id[uf.find(x)].unwrap();
        let mut toks = vec![Tok::E; w];
        for r in 0..w {
            toks[r] = match cells[r] {
                Cell::Emp => Tok::E,
                Cell::Sm { top, new: true } => Tok::SL(sm_id[sm_node(sm_bottom(r))].unwrap(), top),
                Cell::Sm { new: false, .. } => match lt[r] {
                    Tok::SL(g, _) => Tok::SR(g),
                    _ => unreachable!(),
                },
                Cell::Belt { dir, o: true } => {
                    let id = cid(cell_node(r), &mut uf);
                    if dir == E && !last {
                        Tok::EO(id)
                    } else {
                        Tok::XO(id)
                    }
                }
                Cell::Belt { dir, o: false } => {
                    let id = cid(cell_node(r), &mut uf);
                    let blk = if o.noleak { Tok::Blk } else { Tok::E };
                    if dir == E {
                        Tok::EF(id)
                    } else if leaf[r] {
                        blk
                    } else {
                        // a feed chain whose smelter is satisfied needs nothing more
                        let sat = matches!(comps[id as usize], Comp::Sm { d: 0, .. });
                        if sat || last {
                            blk
                        } else {
                            Tok::XF(id, req[r])
                        }
                    }
                }
            };
        }
        // smelters no longer reachable must be satisfied
        let mut ref_side = vec![false; comps.len()];
        let mut ref_any = vec![false; comps.len()];
        for t in &toks {
            match *t {
                Tok::SL(g, _) | Tok::SR(g) => {
                    ref_side[g as usize] = true;
                    ref_any[g as usize] = true;
                }
                Tok::XF(g, _) => ref_any[g as usize] = true,
                _ => {}
            }
        }
        for (i, c) in comps.iter().enumerate() {
            if let Comp::Sm { d, on } = *c {
                if (on && (!ref_side[i] || last)) || (d > 0 && (!ref_any[i] || last)) {
                    continue 'combo;
                }
            }
        }
        if last {
            for t in &toks {
                match t {
                    Tok::E | Tok::Blk | Tok::XO(_) | Tok::SR(_) => {}
                    _ => continue 'combo,
                }
            }
        }
        out.push((State::canon(toks, &comps), dk));
    }
}

/// All successor states of `st` over one column, with the column contents.
pub fn step(o: &Opts, st: &State, first: bool, last: bool, f: &mut dyn FnMut(&[Cell], State, u32)) {
    let w = o.w;
    let cands: Vec<Vec<Cell>> = (0..w).map(|r| candidates(o, &st.toks, r, first, last)).collect();
    let mut cells = vec![Cell::Emp; w];
    let mut buf = vec![];
    fn dfs(
        o: &Opts,
        st: &State,
        cands: &[Vec<Cell>],
        r: usize,
        cells: &mut Vec<Cell>,
        first: bool,
        last: bool,
        buf: &mut Vec<(State, u32)>,
        f: &mut dyn FnMut(&[Cell], State, u32),
    ) {
        let w = o.w;
        if r == w {
            // top row may not be an unpaired bottom smelter tile (handled by cands)
            buf.clear();
            eval(o, st, cells, first, last, buf);
            for (s, dk) in buf.drain(..) {
                f(cells, s, dk);
            }
            return;
        }
        for &c in &cands[r] {
            if r == 0 && matches!(c, Cell::Sm { top: true, .. }) {
                continue;
            }
            if r + 1 == w && matches!(c, Cell::Sm { top: false, .. }) {
                continue;
            }
            if r >= 1 && !pair_ok(o, cells[r - 1], c) {
                continue;
            }
            cells[r] = c;
            dfs(o, st, cands, r + 1, cells, first, last, buf, f);
        }
    }
    dfs(o, st, &cands, 0, &mut cells, first, last, &mut buf, f);
}

pub type Layer = HashMap<State, u64>;

pub fn render(cols: &[Vec<Cell>], w: usize) -> String {
    let mut s = String::new();
    for r in (0..w).rev() {
        for col in cols {
            let ch = match col[r] {
                Cell::Emp => '.',
                Cell::Sm { .. } => '#',
                Cell::Belt { dir, o: true } => ['>', '^', '<', 'v'][dir as usize],
                Cell::Belt { dir, o: false } => ['}', 'A', '{', 'V'][dir as usize],
            };
            s.push(ch);
        }
        s.push('\n');
    }
    s
}
