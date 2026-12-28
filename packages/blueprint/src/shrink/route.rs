//! Route torn nets through free cells, tearing up other nets where that is the way through.

use std::cmp::Ordering;
use std::collections::{BinaryHeap, VecDeque};

use super::{around, can, dir_to, linkable, opp, Cls, Grid, Model, Part, Placed, Plan, Pos, Wire, ANY_SIDE};
use crate::consts::DIRS;

const WIRE: u32 = 1 << 20;
const RUN: u32 = 256;
/// Cost of a cell held by another net, and of an unwanted hand-over with one.
const TEAR: f32 = 7.0;
/// Give up on a run this much dearer than the straight way.
const DETOUR: f32 = 15.0;

/// What a visited cell would hold and how the route got there.
const BELT: usize = 0;
const NEAR: usize = 1; // bridge entered from beside: must link on
const FAR: usize = 2; // bridge entered through a link
const PHASE_NEAR: usize = 3;
const PHASE_FAR: usize = 4;
const STATES: usize = 20;

#[derive(PartialEq)]
struct Visit(f32, u32);
impl Eq for Visit {}
impl PartialOrd for Visit {
    fn partial_cmp(&self, o: &Self) -> Option<Ordering> {
        Some(self.cmp(o))
    }
}
impl Ord for Visit {
    fn cmp(&self, o: &Self) -> Ordering {
        o.0.total_cmp(&self.0).then(o.1.cmp(&self.1))
    }
}

/// Buffers shared by all searches.
#[derive(Default)]
pub(super) struct Scratch {
    dist: Vec<f32>,
    prev: Vec<u32>,
    stamp: Vec<u32>,
    round: u32,
    heap: BinaryHeap<Visit>,
    /// Cells visited so far, over all searches.
    pub work: u64,
}

pub(super) struct Router<'a> {
    pub model: &'a Model,
    pub plan: Plan,
    parts: Vec<Part>,
    grid: Grid,
    open: Vec<bool>,
    history: Vec<f32>,
}

impl<'a> Router<'a> {
    /// `torn` nets lose their runs; the others must fit where they are.
    pub fn new(model: &'a Model, mut plan: Plan, placed: Placed, torn: &[bool]) -> Router<'a> {
        let Placed { mut parts, mut grid } = placed;
        for p in &mut parts[..model.elems.len()] {
            p.inc = 0;
        }
        for (k, n) in model.nets.iter().enumerate() {
            if torn[k] {
                plan.runs[k].clear();
                continue;
            }
            if n.link_to {
                let from = plan.runs[k].last().map_or(plan.at[n.from], |w| (w.x, w.y));
                if let Some(d) = dir_to(plan.at[n.to], from) {
                    parts[n.to].inc |= 1 << d;
                }
            }
            for (i, w) in plan.runs[k].iter().enumerate() {
                let c = grid.at(w.x, w.y);
                grid.cells[c] = WIRE + k as u32 * RUN + i as u32;
            }
        }
        let cells = grid.cells.len();
        Router {
            model,
            plan,
            parts,
            grid,
            open: torn.to_vec(),
            history: vec![0.0; cells],
        }
    }

    fn part(&self, code: u32) -> Part {
        if code >= WIRE {
            let (k, i) = (((code - WIRE) / RUN) as usize, ((code - WIRE) % RUN) as usize);
            self.model
                .wire_part(&self.plan, &self.model.nets[k], &self.plan.runs[k], i)
        } else {
            self.parts[code as usize - 1]
        }
    }

    fn tear(&mut self, k: usize) {
        let run = std::mem::take(&mut self.plan.runs[k]);
        for w in &run {
            let c = self.grid.at(w.x, w.y);
            self.grid.cells[c] = 0;
        }
        self.open[k] = true;
        let to = self.model.nets[k].to;
        if self.model.nets[k].link_to {
            self.count_links(to);
        }
    }

    fn count_links(&mut self, to: usize) {
        let mut inc = 0;
        for (k, n) in self.model.nets.iter().enumerate() {
            if n.to == to && n.link_to && !self.open[k] {
                let from = self.plan.runs[k].last().map_or(self.plan.at[n.from], |w| (w.x, w.y));
                if let Some(d) = dir_to(self.plan.at[to], from) {
                    inc |= 1 << d;
                }
            }
        }
        self.parts[to].inc = inc;
    }

    fn install(&mut self, k: usize, run: Vec<Wire>) {
        for (i, w) in run.iter().enumerate() {
            let c = self.grid.at(w.x, w.y);
            self.grid.cells[c] = WIRE + k as u32 * RUN + i as u32;
        }
        self.open[k] = false;
        let n = &self.model.nets[k];
        if n.link_from {
            let to = run.first().map_or(self.plan.at[n.to], |w| (w.x, w.y));
            self.parts[n.from].link = dir_to(self.plan.at[n.from], to).map_or(-1, |d| d as i8);
        }
        let (to, linked) = (n.to, n.link_to);
        self.plan.runs[k] = run;
        if linked {
            self.count_links(to);
        }
    }

    /// Route every open net. `false` when it doesn't settle.
    pub fn settle(&mut self, s: &mut Scratch, failed: &mut Vec<usize>) -> bool {
        let mut queue: Vec<usize> = (0..self.open.len()).filter(|&k| self.open[k]).collect();
        let span = |r: &Self, k: usize| {
            let n = &r.model.nets[k];
            let (a, b) = (r.plan.at[n.from], r.plan.at[n.to]);
            (a.0 - b.0).abs() + (a.1 - b.1).abs()
        };
        queue.sort_by_key(|&k| (span(self, k), k));
        let mut queue: VecDeque<usize> = queue.into();
        let mut left = 2 * queue.len() + 10;
        while let Some(k) = queue.pop_front() {
            if left == 0 {
                failed.push(k);
                failed.extend(queue);
                return false;
            }
            left -= 1;
            let Some(run) = self.find(k, s) else {
                failed.push(k);
                return false;
            };
            for hit in self.hits(k, &run) {
                self.tear(hit);
                queue.push_back(hit);
            }
            for w in &run {
                let c = self.grid.at(w.x, w.y);
                self.history[c] += 1.5;
            }
            self.install(k, run);
        }
        true
    }

    /// Nets a new run can't live beside.
    fn hits(&self, k: usize, run: &[Wire]) -> Vec<usize> {
        let mut out: Vec<usize> = Vec::new();
        let mut hit = |code: u32| {
            let n = ((code - WIRE) / RUN) as usize;
            if !out.contains(&n) {
                out.push(n);
            }
        };
        for (i, w) in run.iter().enumerate() {
            let me = self.model.wire_part(&self.plan, &self.model.nets[k], run, i);
            let own = self.grid.get(w.x, w.y);
            if own >= WIRE {
                hit(own);
            }
            for (d, [dx, dy]) in DIRS.iter().enumerate() {
                let code = self.grid.get(w.x + dx, w.y + dy);
                if code < WIRE {
                    continue;
                }
                let q = self.part(code);
                let d = d as u8;
                if can(&me, &q, d, self.model.masks, true) || can(&q, &me, opp(d), self.model.masks, true) {
                    hit(code);
                }
            }
        }
        out
    }

    /// Extra cost of `me` beside what is already placed; `None` if an element objects.
    /// `prev`/`next` are the directions of the elements it is meant to touch.
    fn beside(&self, me: &Part, prev: Option<u8>, next: Option<u8>) -> Option<f32> {
        let mut cost = 0.0;
        for (d, [dx, dy]) in DIRS.iter().enumerate() {
            let code = self.grid.get(me.x + dx, me.y + dy);
            if code == 0 {
                continue;
            }
            let q = self.part(code);
            let d = d as u8;
            let gives = can(me, &q, d, self.model.masks, true) && next != Some(d);
            let takes = can(&q, me, opp(d), self.model.masks, true) && prev != Some(d);
            if gives || takes {
                if code < WIRE {
                    return None;
                }
                cost += TEAR;
            }
        }
        Some(cost)
    }

    /// Would turning the link of bridge element `i` to `r` change who feeds it?
    fn turns(&self, i: usize, r: u8) -> bool {
        let old = self.parts[i];
        if old.link == r as i8 {
            return true;
        }
        let new = Part { link: r as i8, ..old };
        DIRS.iter().enumerate().all(|(d, [dx, dy])| {
            let code = self.grid.get(old.x + dx, old.y + dy);
            if code == 0 || code >= WIRE {
                return true;
            }
            let q = self.part(code);
            let m = self.model.masks;
            can(&q, &old, opp(d as u8), m, true) == can(&q, &new, opp(d as u8), m, true)
        })
    }

    fn touches(&self, k: usize) -> bool {
        let n = &self.model.nets[k];
        let (a, b) = (&self.parts[n.from], &self.parts[n.to]);
        around(a.x, a.y, a.size).any(|(x, y, d)| {
            self.grid.get(x, y) == n.to as u32 + 1
                && (n.side_from == ANY_SIDE || n.side_from == d)
                && (n.side_to == ANY_SIDE || n.side_to == d)
                && can(a, b, d, self.model.masks, true)
        })
    }

    /// The cheapest run for net `k`.
    fn find(&self, k: usize, s: &mut Scratch) -> Option<Vec<Wire>> {
        let n = &self.model.nets[k];
        let (a, b) = (self.parts[n.from], self.parts[n.to]);
        let target = n.to as u32 + 1;
        if !n.link_from && !n.link_to && self.touches(k) {
            return Some(vec![]);
        }
        if n.link_from && n.link_to && a.cls == b.cls && linkable((a.x, a.y), (b.x, b.y), a.cls) {
            let d = dir_to((a.x, a.y), (b.x, b.y))?;
            if self.turns(n.from, d) {
                return Some(vec![]);
            }
        }
        if n.link_from && a.cls == Cls::LPhase || n.link_to && b.cls == Cls::LPhase {
            return None;
        }
        let (w, h) = (self.grid.w, self.grid.h);
        let size = (w * h) as usize * STATES;
        if s.dist.len() < size {
            s.dist.resize(size, 0.0);
            s.prev.resize(size, 0);
            s.stamp.resize(size, 0);
        }
        s.round += 1;
        s.heap.clear();
        let belts = n.cap < 2 || n.liquid;
        let phases = self.model.phase && !n.liquid;
        let (belt, near) = if n.liquid {
            (Cls::Conduit, Cls::LBridge)
        } else {
            (Cls::Belt, Cls::Bridge)
        };
        let per_cell = if phases { 0.1 } else { 0.25 };
        let lo = crate::js::lo(b.size);
        let guess = |x: i32, y: i32| {
            let dx = (b.x - lo - x).max(x - (b.x - lo + b.size - 1)).max(0);
            let dy = (b.y - lo - y).max(y - (b.y - lo + b.size - 1)).max(0);
            per_cell * (dx + dy) as f32
        };
        let phase_cost = if n.cap == 2 { 1.3 } else { 2.2 };
        let step_cost = [1.0, 1.2, 1.2, phase_cost, phase_cost];
        let id = |x: i32, y: i32, mode: usize, d: u8| ((y * w + x) as usize * STATES + mode * 4 + d as usize) as u32;
        // Enter a cell: `from` is the state before (or u32::MAX at the start).
        let enter = |s: &mut Scratch, x: i32, y: i32, mode: usize, d: u8, g: f32, from: u32| {
            if !self.grid.inside(x, y) {
                return;
            }
            let code = self.grid.get(x, y);
            let mut g = g + step_cost[mode];
            if code >= WIRE {
                g += TEAR + self.history[self.grid.at(x, y)];
            } else if code != 0 {
                return;
            }
            let i = id(x, y, mode, d);
            let iu = i as usize;
            if s.stamp[iu] == s.round && s.dist[iu] <= g {
                return;
            }
            s.stamp[iu] = s.round;
            s.dist[iu] = g;
            s.prev[iu] = from;
            s.heap.push(Visit(g + guess(x, y), i));
        };
        let sideways = |s: &mut Scratch, x: i32, y: i32, d: u8, g: f32, from: u32| {
            if belts {
                enter(s, x, y, BELT, d, g, from);
                enter(s, x, y, NEAR, d, g, from);
            }
            if phases {
                enter(s, x, y, PHASE_NEAR, d, g, from);
            }
        };
        if n.link_from {
            let far = if a.cls == Cls::Phase { PHASE_FAR } else { FAR };
            for d in 0..4u8 {
                if a.inc >> d & 1 == 1 || !self.turns(n.from, d) {
                    continue;
                }
                let [dx, dy] = DIRS[d as usize];
                for k in 1..=a.cls.range() {
                    enter(s, a.x + dx * k, a.y + dy * k, far, d, 0.02 * k as f32, u32::MAX);
                }
            }
        } else {
            for (x, y, d) in around(a.x, a.y, a.size) {
                let out = match a.cls {
                    Cls::Belt | Cls::Armored | Cls::Conduit => a.rot == d,
                    c if c.bridge() => a.inc >> d & 1 == 0,
                    _ => true,
                };
                if out && (n.side_from == ANY_SIDE || n.side_from == d) {
                    sideways(s, x, y, d, 0.0, u32::MAX);
                }
            }
        }
        // (state, leaving direction, by link)
        let limit = s.heap.peek().map_or(0.0, |v| v.0) + DETOUR;
        let mut done: Option<(f32, u32, u8, bool)> = None;
        while let Some(Visit(f, i)) = s.heap.pop() {
            if done.is_some_and(|(g, ..)| g <= f) {
                break;
            }
            s.work += 1;
            if f > limit {
                return None;
            }
            let iu = i as usize;
            let (mode, d) = (iu % STATES / 4, (iu % 4) as u8);
            let cell = (iu / STATES) as i32;
            let (x, y) = (cell % w, cell / w);
            let g = s.dist[iu];
            if f > g + guess(x, y) + 1e-4 {
                continue;
            }
            let cls = match mode {
                BELT => belt,
                NEAR | FAR => near,
                _ => Cls::Phase,
            };
            let far = mode == FAR || mode == PHASE_FAR;
            let from = opp(d);
            let prev = (!far && s.prev[iu] == u32::MAX).then_some(from);
            let mut me = Part::new(cls, x, y, 1, 0);
            me.out = n.carry;
            if far {
                me.inc = 1 << from;
            }
            for r in (0..4u8).filter(|&r| r != from) {
                let [dx, dy] = DIRS[r as usize];
                me.rot = r;
                if mode != BELT {
                    me.link = r as i8;
                    if let Some(extra) = self.beside(&me, prev, None) {
                        let next = if cls == Cls::Phase { PHASE_FAR } else { FAR };
                        for j in 1..=cls.range() {
                            let (tx, ty) = (x + dx * j, y + dy * j);
                            let g = g + extra + 0.02 * j as f32;
                            if self.grid.get(tx, ty) == target {
                                if n.link_to && b.cls == cls && done.is_none_or(|(b, ..)| g < b) {
                                    done = Some((g, i, r, true));
                                }
                            } else {
                                enter(s, tx, ty, next, r, g, i);
                            }
                        }
                    }
                    if !far {
                        continue;
                    }
                    me.link = -1;
                }
                let (tx, ty) = (x + dx, y + dy);
                if self.grid.get(tx, ty) == target {
                    if n.link_to || n.side_to != ANY_SIDE && n.side_to != r {
                        continue;
                    }
                    if !can(&me, &b, r, self.model.masks, true) {
                        continue;
                    }
                    if let Some(extra) = self.beside(&me, prev, Some(r)) {
                        if done.is_none_or(|(b, ..)| g + extra < b) {
                            done = Some((g + extra, i, r, false));
                        }
                    }
                } else if self.grid.inside(tx, ty) {
                    let code = self.grid.get(tx, ty);
                    if code != 0 && code < WIRE {
                        continue;
                    }
                    if let Some(extra) = self.beside(&me, prev, None) {
                        sideways(s, tx, ty, r, g + extra, i);
                    }
                }
            }
        }
        let (_, mut i, mut rot, mut link) = done?;
        let mut run = Vec::new();
        loop {
            let iu = i as usize;
            let mode = iu % STATES / 4;
            let cell = (iu / STATES) as i32;
            run.push(Wire {
                x: cell % w,
                y: cell / w,
                cls: match mode {
                    BELT => belt,
                    NEAR | FAR => near,
                    _ => Cls::Phase,
                },
                rot,
                link,
            });
            rot = (iu % 4) as u8;
            link = mode == FAR || mode == PHASE_FAR;
            if s.prev[iu] == u32::MAX {
                break;
            }
            i = s.prev[iu];
            if run.len() >= RUN as usize - 1 {
                return None;
            }
        }
        run.reverse();
        // A route may cross itself; such a run is useless.
        let mut cells: Vec<Pos> = run.iter().map(|w| (w.x, w.y)).collect();
        cells.sort_unstable();
        cells.dedup();
        (cells.len() == run.len()).then_some(run)
    }
}
