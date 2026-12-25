//! The search: take rows and columns out along cheap seams, and shuffle small parts and runs
//! between tries until a seam opens.

use std::collections::{HashSet, VecDeque};

use super::route::{Router, Scratch};
use super::{around, can, opp, power, Grid, Model, Part, Placed, Plan, Pos, ANY_SIDE, LINK_SIDE};
use crate::consts::SCHEM_MAX;
use crate::js;

const NEVER: i32 = 1 << 28;

/// Deterministic noise for retries.
struct Rng(u64);
impl Rng {
    fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }
    fn below(&mut self, n: u64) -> u64 {
        (self.next() >> 11) % n
    }
}

/// Minimum cut (Dinic).
struct Flow {
    head: Vec<i32>,
    next: Vec<i32>,
    to: Vec<u32>,
    cap: Vec<i32>,
}

impl Flow {
    fn new(n: usize) -> Flow {
        Flow {
            head: vec![-1; n],
            next: vec![],
            to: vec![],
            cap: vec![],
        }
    }
    fn arc(&mut self, a: usize, b: usize, there: i32, back: i32) {
        for (a, b, c) in [(a, b, there), (b, a, back)] {
            self.next.push(self.head[a]);
            self.head[a] = self.to.len() as i32;
            self.to.push(b as u32);
            self.cap.push(c);
        }
    }
    /// The source side of a minimum cut, or `None` if it costs `NEVER`.
    fn cut(&mut self, s: usize, t: usize) -> Option<Vec<bool>> {
        let n = self.head.len();
        let mut total = 0i64;
        loop {
            let mut level = vec![-1i32; n];
            level[s] = 0;
            let mut q = VecDeque::from([s]);
            while let Some(u) = q.pop_front() {
                let mut e = self.head[u];
                while e >= 0 {
                    let v = self.to[e as usize] as usize;
                    if self.cap[e as usize] > 0 && level[v] < 0 {
                        level[v] = level[u] + 1;
                        q.push_back(v);
                    }
                    e = self.next[e as usize];
                }
            }
            if level[t] < 0 {
                return Some(level.iter().map(|&l| l >= 0).collect());
            }
            let mut it = self.head.clone();
            // Depth-first augmenting paths without recursion.
            loop {
                let mut path: Vec<usize> = Vec::new();
                let mut u = s;
                while u != t {
                    let e = it[u];
                    if e < 0 {
                        // Dead end: step back.
                        let Some(p) = path.pop() else { break };
                        u = self.to[p ^ 1] as usize;
                        it[u] = self.next[p];
                        continue;
                    }
                    let v = self.to[e as usize] as usize;
                    if self.cap[e as usize] > 0 && level[v] == level[u] + 1 {
                        path.push(e as usize);
                        u = v;
                    } else {
                        it[u] = self.next[e as usize];
                    }
                }
                if u != t {
                    break;
                }
                let f = path.iter().map(|&e| self.cap[e]).min().unwrap_or(0);
                for &e in &path {
                    self.cap[e] -= f;
                    self.cap[e ^ 1] += f;
                }
                total += f as i64;
                if total >= NEVER as i64 {
                    return None;
                }
            }
        }
    }
}

/// Why an arrangement can't be mended.
enum Fail {
    /// Pairs of elements that would start to feed each other.
    Touch(Vec<(usize, usize)>),
    Other,
}

struct Search<'a> {
    model: &'a Model,
    s: Scratch,
    rng: Rng,
    /// Extra seam cost of nets that failed to route.
    blame: Vec<i32>,
    /// Unlinked hand-overs the graph wants.
    wanted: HashSet<(u32, u32)>,
    /// Nets at each element.
    at: Vec<Vec<usize>>,
}

impl<'a> Search<'a> {
    fn new(model: &'a Model) -> Search<'a> {
        let mut at = vec![Vec::new(); model.elems.len()];
        for (k, n) in model.nets.iter().enumerate() {
            at[n.from].push(k);
            if n.to != n.from {
                at[n.to].push(k);
            }
        }
        Search {
            model,
            s: Scratch::default(),
            rng: Rng(0x9e37_79b9_7f4a_7c15),
            blame: vec![0; model.nets.len()],
            wanted: model
                .nets
                .iter()
                .filter(|n| !n.link_from && !n.link_to)
                .map(|n| (n.from as u32, n.to as u32))
                .collect(),
            at,
        }
    }

    /// Cost of picking an element up and putting it down elsewhere.
    fn lift_cost(&self, i: usize) -> i32 {
        let e = &self.model.elems[i];
        if e.payload || e.part.size > 3 {
            return NEVER;
        }
        [0, 36, 80, 150][e.part.size as usize] + 5 * self.at[i].len() as i32
    }

    /// Shift everything on one side of a seam by one and mend what tore. `up` removes a row.
    fn step(&mut self, plan: &Plan, up: bool, noise: u64) -> Option<Plan> {
        let model = self.model;
        let e = model.elems.len();
        let mut first = Vec::with_capacity(model.nets.len());
        let mut n = e;
        for run in &plan.runs {
            first.push(n);
            n += run.len();
        }
        // Who holds each cell: elements (with their outside cells) and wires.
        let mut grid = Grid::new(plan.w, plan.h);
        for (i, (el, &(x, y))) in model.elems.iter().zip(&plan.at).enumerate() {
            grid.put(&Part { x, y, ..el.part }, i as u32 + 1, false);
        }
        for (k, p) in model.outside(plan)? {
            grid.put(&p, model.exits[k].owner as u32 + 1, true);
        }
        let mut owner = vec![usize::MAX; n];
        for (k, run) in plan.runs.iter().enumerate() {
            for (i, w) in run.iter().enumerate() {
                let c = grid.at(w.x, w.y);
                grid.cells[c] = (first[k] + i) as u32 + 1;
                owner[first[k] + i] = k;
            }
        }
        let (src, dst) = (n, n + 1);
        // (a, b, cost, cost back): b must move if a does.
        let mut arcs: Vec<(usize, usize, i32, i32)> = Vec::new();
        // Element pairs that collide when only the first moves; `usize::MAX` is the edge.
        let mut clash: Vec<(usize, usize)> = Vec::new();
        let base: Vec<i32> = (0..e).map(|i| self.lift_cost(i)).collect();
        let rng = &mut self.rng;
        let blame = &self.blame;
        let mut price = |base: i32, k: usize| {
            let b = if k == usize::MAX { 0 } else { blame[k] };
            base + b + if noise > 0 { rng.below(noise) as i32 } else { 0 }
        };
        let lift: Vec<i32> = base
            .into_iter()
            .map(|c| if c < NEVER { price(c, usize::MAX) } else { c })
            .collect();
        let (len, across) = if up { (plan.h, plan.w) } else { (plan.w, plan.h) };
        let get = |along: i32, a: i32| if up { grid.get(a, along) } else { grid.get(along, a) } as usize;
        for a in 0..across {
            let top = get(len - 1, a);
            if top > 0 {
                let c = if top <= e {
                    lift[top - 1]
                } else {
                    price(10, owner[top - 1])
                };
                arcs.push((src, top - 1, c, 0));
            }
            let low = get(0, a);
            if low > 0 {
                let c = if low <= e {
                    lift[low - 1]
                } else {
                    price(10, owner[low - 1])
                };
                arcs.push((low - 1, dst, c, 0));
            }
            for i in 0..len - 1 {
                let (p, q) = (get(i, a), get(i + 1, a));
                if p == 0 || q == 0 || p == q {
                    continue;
                }
                let c = match (p <= e, q <= e) {
                    (true, true) => {
                        clash.push((q - 1, p - 1));
                        lift[p - 1].min(lift[q - 1])
                    }
                    (true, false) => price(10, owner[q - 1]),
                    (false, true) => price(10, owner[p - 1]),
                    (false, false) if owner[p - 1] == owner[q - 1] => 2,
                    _ => price(10, owner[p - 1]).min(price(10, owner[q - 1])),
                };
                arcs.push((q - 1, p - 1, c, 0));
            }
        }
        // Hand-overs that part when their ends move differently.
        for (k, (net, run)) in model.nets.iter().zip(&plan.runs).enumerate() {
            let pos = |i: usize| match i {
                0 => plan.at[net.from],
                i if i <= run.len() => (run[i - 1].x, run[i - 1].y),
                _ => plan.at[net.to],
            };
            let node = |i: usize| match i {
                0 => net.from,
                i if i <= run.len() => first[k] + i - 1,
                _ => net.to,
            };
            for i in 0..=run.len() {
                let (p, q) = (pos(i), pos(i + 1));
                let link = if i == 0 { net.link_from } else { run[i - 1].link };
                let across = if up { p.0 - q.0 } else { p.1 - q.1 };
                let c = if run.is_empty() && !link {
                    price(26, k)
                } else if link && across == 0 {
                    3
                } else {
                    price(9, k)
                };
                arcs.push((node(i), node(i + 1), c, c));
            }
        }
        for &(a, b, ..) in &model.rigid {
            arcs.push((a, b, NEVER, NEVER));
        }
        for _ in 0..24 {
            let mut flow = Flow::new(n + 2);
            for &(a, b, c, d) in &arcs {
                flow.arc(a, b, c, d);
            }
            self.s.work += arcs.len() as u64;
            let Some(side) = flow.cut(src, dst) else {
                return None;
            };
            let mut next = plan.clone();
            next.nodes.clear();
            if up {
                next.h -= 1;
            } else {
                next.w -= 1;
            }
            let shift = |(x, y): Pos, moves: bool| match (moves, up) {
                (false, _) => (x, y),
                (true, true) => (x, y - 1),
                (true, false) => (x - 1, y),
            };
            let mut lifted: Vec<usize> = Vec::new();
            for (i, p) in next.at.iter_mut().enumerate() {
                let size = model.elems[i].part.size;
                let base = if up { p.1 } else { p.0 } - js::lo(size);
                *p = shift(*p, side[i]);
                if side[i] && base == 0 || !side[i] && base + size == len {
                    lifted.push(i);
                }
            }
            for &(a, b) in &clash {
                if side[a] && !side[b] && !lifted.contains(&a) && !lifted.contains(&b) {
                    lifted.push(if lift[a] <= lift[b] { a } else { b });
                }
            }
            if lifted.iter().any(|&i| lift[i] >= NEVER) {
                return None;
            }
            for (k, run) in next.runs.iter_mut().enumerate() {
                for (i, w) in run.iter_mut().enumerate() {
                    (w.x, w.y) = shift((w.x, w.y), side[first[k] + i]);
                }
            }
            match self.mend(next, lifted, true, 0) {
                Ok(p) => return Some(p),
                Err(Fail::Other) => return None,
                Err(Fail::Touch(pairs)) => {
                    // They always meet when moved like this; next time pay for it.
                    for (a, b) in pairs {
                        let (a, b) = if side[a] { (a, b) } else { (b, a) };
                        if side[a] == side[b] {
                            return None; // a lifted part landed badly
                        }
                        arcs.push((a, b, lift[a].min(lift[b]), 0));
                        clash.push((a, b));
                    }
                }
            }
        }
        None
    }

    /// Put lifted elements down, route the nets that no longer hold, and place power if this
    /// arrangement is to be kept (`last`).
    fn mend(&mut self, mut plan: Plan, lifted: Vec<usize>, last: bool, stray: u64) -> Result<Plan, Fail> {
        let model = self.model;
        self.s.work += 100 + model.elems.len() as u64;
        let mut torn = vec![false; model.nets.len()];
        if !lifted.is_empty() {
            for &i in &lifted {
                for &k in &self.at[i] {
                    torn[k] = true;
                }
            }
            for (k, t) in torn.iter().enumerate() {
                if *t {
                    plan.runs[k].clear();
                }
            }
            if self.put_down(&mut plan, lifted, stray).is_none() {
                return Err(Fail::Other);
            }
        }
        if !model.aligned(&plan) {
            return Err(Fail::Other);
        }
        let Some(placed) = model.place(&plan) else {
            return Err(Fail::Other);
        };
        if model.payload_touch(&plan, &placed.grid) != model.rigid.len() {
            return Err(Fail::Other);
        }
        // Nets that overlap something are torn first.
        let mut grid = placed.grid.clone();
        for (k, run) in plan.runs.iter_mut().enumerate() {
            let mut fits = !torn[k] && run.iter().all(|w| grid.inside(w.x, w.y) && grid.get(w.x, w.y) == 0);
            if fits {
                for w in run.iter() {
                    let c = grid.at(w.x, w.y);
                    fits &= grid.cells[c] == 0;
                    grid.cells[c] = u32::MAX;
                }
            }
            if !fits {
                torn[k] = true;
                run.clear();
            }
        }
        // Then nets that lost a hand-over or gained one.
        let has = model.flows(&plan).ok_or(Fail::Other)?;
        let want = model.expected(&plan);
        let wire0 = model.wire0();
        let mut owner = Vec::new();
        for (k, run) in plan.runs.iter().enumerate() {
            owner.extend(std::iter::repeat_n(k, run.len()));
        }
        for (k, (n, run)) in model.nets.iter().zip(&plan.runs).enumerate() {
            if !torn[k] && run.is_empty() {
                let side = if n.link_from {
                    LINK_SIDE
                } else if n.side_to == ANY_SIDE {
                    n.side_from
                } else {
                    n.side_to
                };
                if has.binary_search(&(n.from as u32, n.to as u32, side)).is_err() {
                    torn[k] = true;
                }
            }
        }
        for e in want.iter().filter(|e| has.binary_search(e).is_err()) {
            for v in [e.0, e.1] {
                if v >= wire0 {
                    torn[owner[(v - wire0) as usize]] = true;
                }
            }
        }
        let mut touch = Vec::new();
        for e in has.iter().filter(|e| want.binary_search(e).is_err()) {
            let mut wired = false;
            for v in [e.0, e.1] {
                if v >= wire0 {
                    torn[owner[(v - wire0) as usize]] = true;
                    wired = true;
                }
            }
            if wired {
                continue;
            }
            // Two elements that now touch: fine if a net joins them anyway.
            let k = model
                .nets
                .iter()
                .position(|n| n.from as u32 == e.0 && n.to as u32 == e.1 && !n.link_from && !n.link_to);
            if let Some(k) = k {
                torn[k] = true;
            } else {
                let id = |v: u32| {
                    let v = v as usize;
                    if v < model.elems.len() {
                        v
                    } else {
                        model.exits[v - model.elems.len()].owner
                    }
                };
                touch.push((id(e.0), id(e.1)));
            }
        }
        if !touch.is_empty() {
            return Err(Fail::Touch(touch));
        }
        let mut router = Router::new(model, plan, placed, &torn);
        let mut failed = Vec::new();
        if !router.settle(&mut self.s, &mut failed) {
            for k in failed {
                self.blame[k] = (self.blame[k] + 6).min(60);
            }
            return Err(Fail::Other);
        }
        let mut plan = router.plan;
        self.s.work += 100 + model.elems.len() as u64;
        if !model.valid(&plan) {
            return Err(Fail::Other);
        }
        if last && model.has_nodes {
            let Some(nodes) = self.wire_up(&plan) else {
                return Err(Fail::Other);
            };
            plan.nodes = nodes;
        }
        Ok(plan)
    }

    /// Find a place for each lifted element, close to what it trades with.
    fn put_down(&mut self, plan: &mut Plan, mut lifted: Vec<usize>, stray: u64) -> Option<()> {
        let model = self.model;
        lifted.sort_by_key(|&i| (-model.elems[i].part.size, i));
        let mut up: Vec<bool> = vec![false; model.elems.len()];
        for &i in &lifted {
            up[i] = true;
        }
        let mut parts = model.elem_parts(plan);
        let mut grid = Grid::new(plan.w, plan.h);
        for (i, p) in parts.iter().enumerate() {
            if !up[i] && !grid.put(p, i as u32 + 1, false) {
                return None;
            }
        }
        const KEPT: u32 = 1 << 20; // outside cells
        const WIRE: u32 = 1 << 21;
        for (k, e) in model.exits.iter().enumerate() {
            if up[e.owner] {
                continue;
            }
            for p in model.exit_cells(e, plan.at[e.owner], plan.turn[e.owner], plan)? {
                if !grid.put(&p, KEPT + k as u32, true) {
                    return None;
                }
            }
        }
        for w in plan.runs.iter().flatten() {
            if grid.inside(w.x, w.y) && grid.get(w.x, w.y) == 0 {
                let c = grid.at(w.x, w.y);
                grid.cells[c] = WIRE;
            }
        }
        for i in lifted {
            let e = &model.elems[i];
            let size = e.part.size;
            let lo = js::lo(size);
            let old = plan.at[i];
            let mut best: Option<(i32, Pos, u8)> = None;
            let turns = if model.turns(i) { 4 } else { 1 };
            let spin = if stray > 0 {
                self.rng.below(turns as u64) as u8
            } else {
                0
            };
            self.s.work += (plan.w * plan.h) as u64 / 4;
            for y in lo..plan.h - size + lo + 1 {
                'spot: for x in lo..plan.w - size + lo + 1 {
                    if stray > 0 && turns == 1 && (x, y) == old {
                        continue;
                    }
                    let mut cost = if stray > 0 { self.rng.below(stray) as i32 } else { 0 };
                    for cy in y - lo..y - lo + size {
                        for cx in x - lo..x - lo + size {
                            match grid.get(cx, cy) {
                                0 => {}
                                WIRE => cost += 8,
                                _ => continue 'spot,
                            }
                        }
                    }
                    for &k in &self.at[i] {
                        let n = &model.nets[k];
                        let o = if n.from == i { n.to } else { n.from };
                        if up[o] {
                            continue;
                        }
                        let (q, qs) = (plan.at[o], model.elems[o].part.size);
                        let gap = |a: i32, s: i32, b: i32, t: i32| {
                            (b - js::lo(t) - (a - js::lo(s) + s - 1))
                                .max(a - js::lo(s) - (b - js::lo(t) + t - 1))
                                .max(0)
                        };
                        let (gx, gy) = (gap(x, size, q.0, qs), gap(y, size, q.1, qs));
                        cost += 4 * (gx + gy);
                        if (n.link_from || n.link_to) && gx > 0 && gy > 0 {
                            cost += 6;
                        }
                    }
                    if best.is_some_and(|(b, ..)| b <= cost) {
                        continue;
                    }
                    'turn: for t in 0..turns {
                        // It must not start trading with its new neighbours.
                        let turn = (plan.turn[i] + (t + spin) % turns) % 4;
                        let me = Part {
                            x,
                            y,
                            rot: (e.part.rot + turn) % 4,
                            ..parts[i]
                        };
                        for (cx, cy, d) in around(x, y, size) {
                            let c = grid.get(cx, cy);
                            if c == 0 || c >= WIRE {
                                continue;
                            }
                            if c >= KEPT {
                                // Someone else's way in or out: only quiet neighbours.
                                if me.cls != super::Cls::Solid {
                                    continue 'turn;
                                }
                                continue;
                            }
                            let j = c - 1;
                            let q = &parts[j as usize];
                            if can(&me, q, d, model.masks, true) && !self.wanted.contains(&(i as u32, j))
                                || can(q, &me, opp(d), model.masks, true) && !self.wanted.contains(&(j, i as u32))
                            {
                                continue 'turn;
                            }
                        }
                        for x_ in model.exits.iter().filter(|x| x.owner == i) {
                            match model.exit_cells(x_, (x, y), turn, plan) {
                                Some(cells) if cells.iter().all(|p| matches!(grid.get(p.x, p.y), 0 | WIRE)) => {}
                                _ => continue 'turn,
                            }
                        }
                        best = Some((cost, (x, y), turn));
                        break;
                    }
                }
            }
            let (_, at, turn) = best?;
            plan.at[i] = at;
            plan.turn[i] = turn;
            up[i] = false;
            let me = Part {
                x: at.0,
                y: at.1,
                rot: (e.part.rot + turn) % 4,
                ..parts[i]
            };
            parts[i] = me;
            for cy in me.y - lo..me.y - lo + size {
                for cx in me.x - lo..me.x - lo + size {
                    let c = grid.at(cx, cy);
                    grid.cells[c] = i as u32 + 1;
                }
            }
            for (k, x) in model.exits.iter().enumerate().filter(|(_, x)| x.owner == i) {
                for p in model.exit_cells(x, at, turn, plan)? {
                    let c = grid.at(p.x, p.y);
                    grid.cells[c] = KEPT + k as u32;
                }
            }
        }
        Some(())
    }

    fn wire_up(&mut self, plan: &Plan) -> Option<Vec<super::Node>> {
        let Placed { mut grid, .. } = self.model.place(plan)?;
        for w in plan.runs.iter().flatten() {
            let c = grid.at(w.x, w.y);
            grid.cells[c] = 1;
        }
        let free = |x: i32, y: i32| grid.get(x, y) == 0;
        for large in [false, true] {
            for skip in 0..2 {
                self.s.work += (plan.w * plan.h) as u64;
                if let Some(nodes) = power::place(self.model, plan, &free, large, skip) {
                    return Some(nodes);
                }
            }
        }
        None
    }

    /// Move a few parts or runs without changing the size.
    fn shuffle(&mut self, plan: &Plan) -> Option<Plan> {
        let model = self.model;
        let mut lifted = Vec::new();
        let mut next = plan.clone();
        next.nodes.clear();
        let roll = self.rng.below(10);
        if roll < 7 {
            let i = self.rng.below(model.elems.len() as u64) as usize;
            if self.lift_cost(i) >= NEVER {
                return None;
            }
            lifted.push(i);
            // Sometimes take what it trades with along.
            let more = self.rng.below(3);
            for _ in 0..more {
                let from = lifted[self.rng.below(lifted.len() as u64) as usize];
                if self.at[from].is_empty() {
                    continue;
                }
                let k = self.at[from][self.rng.below(self.at[from].len() as u64) as usize];
                let n = &model.nets[k];
                let o = if n.from == from { n.to } else { n.from };
                if !lifted.contains(&o) && self.lift_cost(o) < NEVER {
                    lifted.push(o);
                }
            }
        } else {
            for _ in 0..1 + self.rng.below(5) {
                let k = self.rng.below(model.nets.len().max(1) as u64) as usize;
                if let Some(run) = next.runs.get_mut(k) {
                    // Off the grid: the router starts it afresh.
                    for w in run.iter_mut() {
                        w.x = -9;
                    }
                }
            }
        }
        let stray = 1 + self.rng.below(24);
        self.mend(next, lifted, false, stray).ok()
    }

    fn energy(&self, plan: &Plan) -> i32 {
        plan.runs.iter().map(|r| r.len() as i32).sum()
    }

    /// Try both axes, or just the one given. A row is worth the layout's width, so try the better
    /// cut first.
    fn cut(&mut self, plan: &Plan, only: Option<bool>, noise: u64) -> Option<Plan> {
        let rows_first = plan.w >= plan.h;
        for up in [rows_first, !rows_first] {
            if (if up { plan.h } else { plan.w }) < 2 || only.is_some_and(|o| o != up) {
                continue;
            }
            if let Some(next) = self.step(plan, up, noise) {
                return Some(next);
            }
        }
        None
    }

    /// Open an empty line somewhere inside: a row if `up`, else a column.
    fn widen(&mut self, plan: &Plan, up: bool) -> Option<Plan> {
        let len = if up { plan.h } else { plan.w };
        if !(2..SCHEM_MAX).contains(&len) {
            return None;
        }
        let line = 1 + self.rng.below(len as u64 - 1) as i32;
        let mut next = plan.clone();
        next.nodes.clear();
        let shift = |p: &mut Pos, lo: i32| {
            let v = if up { &mut p.1 } else { &mut p.0 };
            if *v - lo >= line {
                *v += 1;
            }
        };
        for (p, e) in next.at.iter_mut().zip(&self.model.elems) {
            shift(p, js::lo(e.part.size));
        }
        for w in next.runs.iter_mut().flatten() {
            let mut p = (w.x, w.y);
            shift(&mut p, 0);
            (w.x, w.y) = p;
        }
        if up {
            next.h += 1;
        } else {
            next.w += 1;
        }
        self.mend(next, vec![], false, 0).ok()
    }

    /// Can the elements alone still fit once a line is gone?
    fn full(&self, plan: &Plan) -> bool {
        let solid: i32 = self.model.elems.iter().map(|e| e.part.size * e.part.size).sum();
        solid > plan.w * plan.h - plan.w.min(plan.h)
    }
}

/// Tries without a cut before starting over from the best layout.
const PATIENCE: u64 = 40;

/// Remove rows and columns until `effort` is used up.
pub(super) fn reduce(model: &Model, plan: &mut Plan, effort: u64) {
    let mut search = Search::new(model);
    let mut now = plan.clone();
    let mut stall = 0u64;
    // After widening one way, cut only the other way until the area is less than the best.
    let mut only = None;
    // Stop early once nothing has helped for a long while.
    let mut last = 0;
    while search.s.work < effort.min(3 * last + effort / 3) && !search.full(plan) {
        let noise = if stall == 0 { 0 } else { 4 + stall % 24 };
        if let Some(next) = search.cut(&now, only, noise) {
            now = next;
            stall = 0;
            if now.w * now.h < plan.w * plan.h {
                *plan = now.clone();
                only = None;
                last = search.s.work;
            }
            continue;
        }
        stall += 1;
        if stall % PATIENCE == 0 {
            now = plan.clone();
            only = None;
            stall = 1;
            // Worth it only if the line gained costs less than the line to be lost.
            let up = search.rng.below(2) == 0;
            let (gain, loss) = if up { (plan.w, plan.h + 1) } else { (plan.h, plan.w + 1) };
            if search.rng.below(3) > 0 && gain < loss {
                if let Some(next) = search.widen(plan, up) {
                    now = next;
                    only = Some(!up);
                }
            }
        }
        for _ in 0..12 {
            if let Some(next) = search.shuffle(&now) {
                let worse = search.energy(&next) - search.energy(&now);
                if worse <= search.rng.below(8) as i32 {
                    now = next;
                }
            }
        }
    }
}
