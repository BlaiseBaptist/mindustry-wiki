//! Take a row or column out along the cheapest seam.

use std::collections::VecDeque;

use super::route::{Router, Scratch};
use super::{power, Grid, Model, Placed, Plan, ANY_SIDE};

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

/// What tends to fail, learned over the attempts.
struct Blame {
    nets: Vec<i32>,
}

/// Shift everything on one side of a seam by one and mend what tore. `up` removes a row.
fn step(
    model: &Model,
    plan: &Plan,
    up: bool,
    rng: &mut Rng,
    noise: u64,
    blame: &mut Blame,
    s: &mut Scratch,
) -> Option<Plan> {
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
        grid.put(&super::Part { x, y, ..el.part }, i as u32 + 1, false);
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
    let mut flow = Flow::new(n + 2);
    let mut price = |base: i32, k: usize| {
        let b = if k == usize::MAX { 0 } else { blame.nets[k] };
        base + b + if noise > 0 { rng.below(noise) as i32 } else { 0 }
    };
    let (len, across) = if up { (plan.h, plan.w) } else { (plan.w, plan.h) };
    let get = |along: i32, a: i32| if up { grid.get(a, along) } else { grid.get(along, a) } as usize;
    for a in 0..across {
        let top = get(len - 1, a);
        if top > 0 {
            let c = if top <= e { NEVER } else { price(10, owner[top - 1]) };
            flow.arc(src, top - 1, c, 0);
        }
        let low = get(0, a);
        if low > 0 {
            let c = if low <= e { NEVER } else { price(10, owner[low - 1]) };
            flow.arc(low - 1, dst, c, 0);
        }
        for i in 0..len - 1 {
            let (p, q) = (get(i, a), get(i + 1, a));
            if p == 0 || q == 0 || p == q {
                continue;
            }
            let c = match (p <= e, q <= e) {
                (true, true) => NEVER,
                (true, false) => price(10, owner[q - 1]),
                (false, true) => price(10, owner[p - 1]),
                (false, false) if owner[p - 1] == owner[q - 1] => 2,
                _ => price(10, owner[p - 1]).min(price(10, owner[q - 1])),
            };
            flow.arc(q - 1, p - 1, c, 0);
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
            let (dp, dq) = if up {
                (p.1 - q.1, p.0 - q.0)
            } else {
                (p.0 - q.0, p.1 - q.1)
            };
            let straight = dp == 0;
            let c = if run.is_empty() && !link {
                price(26, k)
            } else if link && !straight && dq == 0 {
                3
            } else {
                price(9, k)
            };
            flow.arc(node(i), node(i + 1), c, c);
        }
    }
    for &(a, b, ..) in &model.rigid {
        flow.arc(a, b, NEVER, NEVER);
    }
    let side = flow.cut(src, dst)?;
    let mut next = plan.clone();
    next.nodes.clear();
    if up {
        next.h -= 1;
    } else {
        next.w -= 1;
    }
    let shift = |(x, y): (i32, i32), moves: bool| match (moves, up) {
        (false, _) => (x, y),
        (true, true) => (x, y - 1),
        (true, false) => (x - 1, y),
    };
    for (i, p) in next.at.iter_mut().enumerate() {
        *p = shift(*p, side[i]);
    }
    for (k, run) in next.runs.iter_mut().enumerate() {
        for (i, w) in run.iter_mut().enumerate() {
            (w.x, w.y) = shift((w.x, w.y), side[first[k] + i]);
        }
    }
    mend(model, next, blame, s)
}

/// Route the nets that no longer hold, then place power.
fn mend(model: &Model, mut plan: Plan, blame: &mut Blame, s: &mut Scratch) -> Option<Plan> {
    s.work += 200;
    if !model.aligned(&plan) {
        return None;
    }
    let placed = model.place(&plan)?;
    if model.payload_touch(&plan, &placed.grid) != model.rigid.len() {
        return None;
    }
    // Nets that overlap something are torn first.
    let mut torn = vec![false; model.nets.len()];
    let mut grid = placed.grid.clone();
    for (k, run) in plan.runs.iter().enumerate() {
        let mut fits = run.iter().all(|w| grid.inside(w.x, w.y) && grid.get(w.x, w.y) == 0);
        if fits {
            for w in run {
                let c = grid.at(w.x, w.y);
                fits &= grid.cells[c] == 0;
                grid.cells[c] = u32::MAX;
            }
        }
        torn[k] = !fits;
    }
    // Then nets that lost a hand-over or gained one.
    let mut trial = plan.clone();
    for (k, t) in torn.iter().enumerate() {
        if *t {
            trial.runs[k].clear();
        }
    }
    let has = model.flows(&trial)?;
    let want = model.expected(&trial);
    let wire0 = model.wire0();
    let mut owner = Vec::new();
    for (k, run) in trial.runs.iter().enumerate() {
        owner.extend(std::iter::repeat_n(k, run.len()));
    }
    for (k, (n, run)) in model.nets.iter().zip(&trial.runs).enumerate() {
        if !torn[k] && run.is_empty() {
            let side = if n.link_from {
                super::LINK_SIDE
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
    for e in has.iter().filter(|e| want.binary_search(e).is_err()) {
        let mut wired = false;
        for v in [e.0, e.1] {
            if v >= wire0 {
                torn[owner[(v - wire0) as usize]] = true;
                wired = true;
            }
        }
        if !wired {
            // Two elements that now touch: fine if a net joins them anyway.
            let k = model
                .nets
                .iter()
                .position(|n| n.from as u32 == e.0 && n.to as u32 == e.1 && !n.link_from && !n.link_to)?;
            torn[k] = true;
        }
    }
    let mut router = Router::new(model, plan, placed, &torn);
    let mut failed = Vec::new();
    if !router.settle(s, &mut failed) {
        for k in failed {
            blame.nets[k] = (blame.nets[k] + 6).min(60);
        }
        return None;
    }
    plan = router.plan;
    finish(model, plan)
}

/// Check the flow graph and place power nodes.
fn finish(model: &Model, mut plan: Plan) -> Option<Plan> {
    if !model.valid(&plan) {
        return None;
    }
    if model.has_nodes {
        plan.nodes = wire_up(model, &plan)?;
    }
    Some(plan)
}

fn wire_up(model: &Model, plan: &Plan) -> Option<Vec<super::Node>> {
    let Placed { mut grid, .. } = model.place(plan)?;
    for w in plan.runs.iter().flatten() {
        let c = grid.at(w.x, w.y);
        grid.cells[c] = 1;
    }
    let free = |x: i32, y: i32| grid.get(x, y) == 0;
    for large in [false, true] {
        for skip in 0..2 {
            if let Some(nodes) = power::place(model, plan, &free, large, skip) {
                return Some(nodes);
            }
        }
    }
    None
}

/// Remove rows and columns until nothing works or `effort` is used up.
pub(super) fn reduce(model: &Model, plan: &mut Plan, effort: u64) {
    let mut s = Scratch::default();
    let mut rng = Rng(0x9e37_79b9_7f4a_7c15);
    let mut blame = Blame {
        nets: vec![0; model.nets.len()],
    };
    let mut misses = 0;
    while misses < 40 && s.work < effort {
        let mut any = false;
        // A row is worth the layout's width, so try the longer cut first.
        let rows_first = plan.w >= plan.h;
        for up in if misses % 2 == 0 {
            [rows_first, !rows_first]
        } else {
            [!rows_first, rows_first]
        } {
            if (if up { plan.h } else { plan.w }) < 2 {
                continue;
            }
            let noise = if misses < 2 { 0 } else { 12 + misses as u64 };
            if let Some(next) = step(model, plan, up, &mut rng, noise, &mut blame, &mut s) {
                *plan = next;
                any = true;
                break;
            }
        }
        if any {
            misses = 0;
        } else {
            misses += 1;
        }
    }
}
