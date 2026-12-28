//! explore/more/sim/src/machine.rs with routers added.
//! B.step of model/Blocks.bend for the blocks these prints use, on the plant the compiled model builds.
//! `trace` in main.rs is compared with the compiled B.step, whole state, tick for tick.
pub const ONE: u32 = 536870912;
const GAP: u32 = 214748368;
const SIDE: u32 = 375809632;
const MID: u32 = 268435456;
pub const SAND: usize = 0;
pub const COAL: usize = 1;
pub const SI: usize = 2;
const NO: usize = usize::MAX;

#[derive(Clone, Debug)]
pub enum Part {
    Track { speed: u32, armored: bool, rot: u8, front: usize, aligned: bool },
    Oven { on: bool, gain: u32, full: u32, near: Vec<(usize, u8)> },
    Gate { kind: u8, item: usize, near: [usize; 4] },
    Lifter { item: usize, unit: u32, full: u32 },
    Phase { on: bool, to: usize, dir: u8, open: [bool; 4], near: Vec<(usize, u8)> },
    Hub { near: Vec<(usize, u8)> },
    Sink,
    Fixed,
}
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Partner { pub to: u8, pub dir: u8, pub used: u8 }
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Cell {
    Belt { n: u8, item: [u8; 3], y: [u32; 3], low: u32, nap: u8 },
    /// have: sand, coal, silicon
    Smelt { have: [u8; 3], p: u32, turn: u8 },
    Flips([bool; 4]),
    Lift { timer: u32, last: u8, n: u8, ps: [Partner; 6] },
    Stock { have: [u8; 3], take: u8, turn: u8, count: u8, had: bool },
    /// turn: per item
    Held { item: u8, age: u8, turn: [u8; 3] },
    Still,
}
#[derive(Clone, Debug)]
pub struct Feed { pub entry: usize, pub dir: u8, pub item: usize, pub num: u64, pub den: u64 }
#[derive(Clone, Debug)]
pub struct Plant { pub parts: Vec<Part>, pub feeds: Vec<Feed>, pub order: Vec<u8>, pub start: Vec<Cell> }
#[derive(Clone, Debug)]
pub struct Live {
    pub cells: Vec<Cell>, pub order: Vec<u8>, pub levels: Vec<u64>, pub clock: u8, pub warm: bool, pub fault: bool,
    /// of the last tick
    pub sold: u32, pub took: [u32; 3], pub worked: u32, pub busy: u32,
    todo: Vec<u8>, done: Vec<u8>,
}

fn nearest(s: u32, half: u32) -> u32 {
    let tie = if s & (2 * half) == 0 { half - 1 } else { half };
    s.wrapping_add(tie) & !(2 * half - 1)
}
pub fn rounded(s: u32) -> u32 {
    if s < 16777216 { return s; }
    let (mut n, mut half, mut fits) = (7, 1u32, s < 33554432);
    while n > 0 && !fits { fits = s < half.wrapping_mul(67108864); half *= 2; n -= 1; }
    nearest(s, half)
}
fn above(a: u32, b: u32) -> u32 { if b < a { rounded(a - b) } else { 0 } }
fn lead(p: u32, v: u32, lim: u32) -> u32 { rounded(p + v).min(lim).min(ONE) }
fn follow(q: u32, ahead: u32, v: u32, lim: u32) -> u32 { rounded(q + above(above(ahead, GAP), q).min(v)).min(lim).min(ONE) }
fn left(d: u8) -> u8 { (d + 1) % 4 }
fn right(d: u8) -> u8 { (d + 3) % 4 }
fn back(d: u8) -> u8 { (d + 2) % 4 }

#[derive(Clone, Copy)]
struct From { inst: bool, third: bool, link: bool, belt: bool }
const PLAIN: From = From { inst: false, third: false, link: false, belt: false };

impl Plant {
    pub fn parse(text: &str) -> Plant {
        let mut lines = text.lines();
        let n: usize = lines.next().unwrap().trim().parse().unwrap();
        let (mut parts, mut start, mut feeds, mut order) = (vec![], vec![], vec![], vec![]);
        for l in lines {
            let mut w = l.split_whitespace(); let kind = w.next().unwrap();
            let v: Vec<i64> = w.map(|x| x.parse().unwrap()).collect();
            let at = |i: usize| if v[i] < 0 { NO } else { v[i] as usize };
            let ways = |i: usize| -> Vec<(usize, u8)> { (0..v[i] as usize).map(|j| (v[i + 1 + 2 * j] as usize, v[i + 2 + 2 * j] as u8)).collect() };
            match kind {
                "T" => { parts.push(Part::Track { speed: v[0] as u32, armored: v[1] == 1, rot: v[2] as u8, front: at(3), aligned: v[4] == 1 });
                    start.push(Cell::Belt { n: 0, item: [0; 3], y: [0; 3], low: ONE, nap: 0 }); }
                "O" => { parts.push(Part::Oven { on: v[0] == 1, gain: v[1] as u32, full: v[2] as u32, near: ways(3) });
                    start.push(Cell::Smelt { have: [0; 3], p: 0, turn: 0 }); }
                "G" => { parts.push(Part::Gate { kind: v[0] as u8, item: at(1), near: [at(2), at(3), at(4), at(5)] }); start.push(Cell::Flips([false; 4])); }
                "L" => { parts.push(Part::Lifter { item: at(0), unit: v[1] as u32, full: v[2] as u32 });
                    let mut ps = [Partner { to: 0, dir: 0, used: 0 }; 6]; let ws = ways(3);
                    for (i, (to, dir)) in ws.iter().enumerate() { ps[i] = Partner { to: *to as u8, dir: *dir, used: 0 }; }
                    start.push(Cell::Lift { timer: 0, last: SI as u8, n: ws.len() as u8, ps }); }
                "P" => { assert!(v[0] == 1); parts.push(Part::Phase { on: v[1] == 1, to: at(2), dir: if v[3] < 0 { 0 } else { v[3] as u8 },
                        open: [v[4] == 1, v[5] == 1, v[6] == 1, v[7] == 1], near: ways(8) });
                    start.push(Cell::Stock { have: [0; 3], take: 0, turn: 0, count: 0, had: false }); }
                "H" => { parts.push(Part::Hub { near: ways(0) }); start.push(Cell::Held { item: 9, age: 0, turn: [0; 3] }); }
                "S" => { parts.push(Part::Sink); start.push(Cell::Still); }
                "F" => { parts.push(Part::Fixed); start.push(Cell::Still); }
                "I" => feeds.push(Feed { entry: at(0), dir: v[1] as u8, item: v[3] as usize, num: 0, den: 1 }),
                "Q" => order = v.iter().map(|x| *x as u8).collect(),
                _ => panic!("{l}"),
            }
        }
        assert!(parts.len() == n);
        Plant { parts, feeds, order, start }
    }
    /// orders: per part the codes of Blocks.permute. used: per part the unloader counters.
    pub fn lucky(&self, orders: &[Vec<u8>], used: &[Vec<u8>]) -> Plant {
        fn permute<T: Copy>(codes: &[u8], ws: &[T]) -> Vec<T> {
            let mut ws = ws.to_vec(); let mut o = vec![];
            for &c in codes { if ws.is_empty() { break; } o.push(ws.remove((c as usize).min(ws.len() - 1))); }
            o.extend(ws); o
        }
        let mut m = self.clone();
        for i in 0..m.parts.len() {
            match &mut m.parts[i] { Part::Oven { near, .. } | Part::Phase { near, .. } | Part::Hub { near } => *near = permute(&orders[i], near), _ => {} }
            if let Cell::Lift { n, ps, .. } = &mut m.start[i] {
                let v = permute(&orders[i], &ps[..*n as usize]);
                let us: Vec<u8> = (0..v.len()).map(|j| *used[i].get(j).unwrap_or(&0)).collect();
                for j in 0..v.len() { ps[j] = v[j]; ps[j].used = us.iter().filter(|x| **x < us[j]).count() as u8; }
            }
        }
        m
    }
    pub fn begin(&self) -> Live {
        Live { cells: self.start.clone(), order: self.order.clone(), levels: vec![0; self.feeds.len()], clock: 0, warm: false, fault: false,
            sold: 0, took: [0; 3], worked: 0, busy: 0, todo: vec![], done: vec![] }
    }
}

impl Live {
    fn plan(&self, m: &Plant, me: usize, dir: u8, f: From, item: usize, fuel: u8) -> Option<(u8, Option<u8>)> {
        let Part::Gate { kind, item: set, near } = &m.parts[me] else { unreachable!() };
        let Cell::Flips(fl) = &self.cells[me] else { unreachable!() };
        let f = From { inst: true, third: f.inst, link: false, belt: false };
        let ok = |d: u8| near[d as usize] != NO && self.accepts(m, near[d as usize], d, f, item, fuel - 1);
        let split = |a: u8, b: u8, at: u8| match (ok(a), ok(b)) {
            (true, true) => Some((if fl[at as usize] { b } else { a }, Some(at))),
            (true, false) => Some((a, None)), (false, true) => Some((b, None)), _ => None };
        match kind {
            2 => if ok(dir) { Some((dir, None)) } else { split(left(dir), right(dir), back(dir)) },
            3 => split(left(dir), right(dir), back(dir)).or_else(|| if ok(dir) { Some((dir, None)) } else { None }),
            _ => if (*set == item) == (*kind == 0) { if ok(dir) { Some((dir, None)) } else { None } } else { split(right(dir), left(dir), dir) },
        }
    }
    fn accepts(&self, m: &Plant, me: usize, dir: u8, f: From, item: usize, fuel: u8) -> bool {
        if fuel == 0 { return false; }
        match (&m.parts[me], &self.cells[me]) {
            (Part::Gate { .. }, _) => !f.third && self.plan(m, me, dir, f, item, fuel).is_some(),
            (Part::Sink, _) => true,
            (Part::Track { rot, armored, .. }, Cell::Belt { n, low, .. }) => *n < 3 && if *rot == dir { *low >= GAP } else { *rot != back(dir) && *low > SIDE && (!armored || f.belt) },
            (Part::Oven { .. }, Cell::Smelt { have, .. }) => item != SI && have[item] < 10,
            (Part::Phase { to, dir: d, .. }, Cell::Stock { have, .. }) => have[0] + have[1] + have[2] < 10 && (f.link || (*to != NO && back(dir) != *d)),
            (Part::Hub { .. }, Cell::Held { item, .. }) => *item == 9,
            _ => false,
        }
    }
    fn hand(&mut self, m: &Plant, me: usize, dir: u8, f: From, item: usize, fuel: u8) {
        if fuel == 0 { self.fault = true; return; }
        if let Part::Gate { near, .. } = &m.parts[me] {
            let Some((d, flip)) = self.plan(m, me, dir, f, item, fuel) else { self.fault = true; return };
            if let (Some(at), Cell::Flips(fl)) = (flip, &mut self.cells[me]) { fl[at as usize] ^= true; }
            return self.hand(m, near[d as usize], d, From { inst: true, third: f.inst, link: false, belt: false }, item, fuel - 1);
        }
        match (&m.parts[me], &mut self.cells[me]) {
            (Part::Sink, _) => if item == SI { self.sold += 1 } else { self.fault = true },
            (Part::Track { rot, .. }, Cell::Belt { n, item: it, y, nap, .. }) => {
                it[*n as usize] = item as u8; y[*n as usize] = if *rot == dir { 0 } else { MID }; *n += 1;
                if *nap == 60 { self.todo.push(me as u8); }
                *nap = 0;
            }
            (_, Cell::Held { item: it, age, .. }) => { *it = item as u8; *age = 0; }
            (_, Cell::Smelt { have, .. }) | (_, Cell::Stock { have, .. }) => have[item] += 1,
            _ => self.fault = true,
        }
    }
    fn give(&mut self, m: &Plant, to: usize, dir: u8, f: From, item: usize) -> bool {
        if to == NO || !self.accepts(m, to, dir, f, item, 3) { return false; }
        self.hand(m, to, dir, f, item, 3); true
    }
    fn roll(&mut self, m: &Plant, i: usize) {
        let (Part::Track { speed, rot, front, aligned, .. }, Cell::Belt { n, mut item, mut y, nap, .. }) = (&m.parts[i], self.cells[i]) else { unreachable!() };
        let mut n = n as usize; let v = *speed;
        if n == 0 { self.cells[i] = Cell::Belt { n: 0, item: [0; 3], y: [0; 3], low: ONE, nap: (nap + 1).min(60) }; return; }
        let lim = if *aligned { if let Cell::Belt { low, .. } = self.cells[*front] { rounded(ONE - above(GAP, low)) } else { ONE } } else { ONE };
        loop {
            y[0] = lead(y[0], v, lim);
            if y[0] >= ONE && self.give(m, *front, *rot, From { belt: true, ..PLAIN }, item[0] as usize) {
                item = [item[1], item[2], 0]; y = [y[1], y[2], 0]; n -= 1;
                if n == 0 { self.cells[i] = Cell::Belt { n: 0, item: [0; 3], y: [0; 3], low: ONE, nap: 0 }; return; }
            } else { break; }
        }
        let mut low = y[0];
        for j in 1..n { y[j] = follow(y[j], y[j - 1], v, lim); low = low.min(y[j]); }
        self.cells[i] = Cell::Belt { n: n as u8, item, y, low, nap: 0 };
    }
    fn offer(&mut self, m: &Plant, near: &[(usize, u8)], turn: u8, open: &[bool; 4], has: [bool; 3]) -> Option<(u8, usize)> {
        let (t, n) = (turn as usize, near.len());
        for k in (t.min(n)..n).chain(0..t.min(n)) {
            let (to, d) = near[k];
            if !open[d as usize] { continue; }
            for item in 0..3 { if has[item] && self.accepts(m, to, d, PLAIN, item, 3) { self.hand(m, to, d, PLAIN, item, 3); return Some((k as u8 + 1, item)); } }
        }
        None
    }
    fn hub(&mut self, m: &Plant, i: usize) {
        let (Part::Hub { near }, Cell::Held { item, age, mut turn }) = (&m.parts[i], self.cells[i]) else { unreachable!() };
        if item == 9 { return; }
        let (it, age) = (item as usize, (age + 1).min(8)); let (t, n) = (turn[it] as usize, near.len());
        for k in (t.min(n)..n).chain(0..t.min(n)) {
            let (to, d) = near[k];
            if !self.accepts(m, to, d, PLAIN, it, 3) { continue; }
            if age >= 8 || !matches!(m.parts[to], Part::Hub { .. } | Part::Gate { .. }) {
                turn[it] = k as u8 + 1; self.cells[i] = Cell::Held { item: 9, age: 0, turn }; self.hand(m, to, d, PLAIN, it, 3); return; }
            break;
        }
        self.cells[i] = Cell::Held { item, age, turn };
    }
    fn cook(&mut self, m: &Plant, i: usize, fire: bool) {
        let (Part::Oven { on, gain, full, near }, Cell::Smelt { mut have, mut p, mut turn }) = (&m.parts[i], self.cells[i]) else { unreachable!() };
        const OPEN: [bool; 4] = [true; 4]; const SELL: [bool; 3] = [false, false, true];
        if *on && self.warm && have[SI] < 10 && have[COAL] >= 1 && have[SAND] >= 2 {
            self.worked += 1; self.busy |= 1 << i;
            p = rounded(p + gain);
            if p < *full { p = p.min(ONE); } else {
                p = (p - full).min(ONE); have[COAL] -= 1; have[SAND] -= 2;
                match self.offer(m, near, turn, &OPEN, SELL) { Some((t, _)) => turn = t, None => have[SI] += 1 }
            }
        }
        if fire && have[SI] >= 1 { if let Some((t, _)) = self.offer(m, near, turn, &OPEN, SELL) { turn = t; have[SI] -= 1; } }
        self.cells[i] = Cell::Smelt { have, p, turn };
    }
    fn load(&self, k: usize, item: usize) -> u32 {
        match &self.cells[k] {
            Cell::Smelt { have, .. } | Cell::Stock { have, .. } => 3 * have[item] as u32,
            Cell::Belt { n, item: it, .. } => 10 * it[..*n as usize].iter().filter(|x| **x as usize == item).count() as u32,
            _ => 0,
        }
    }
    fn lift(&mut self, m: &Plant, i: usize) {
        let (Part::Lifter { item: set, unit, full }, Cell::Lift { timer, last, n, mut ps }) = (&m.parts[i], self.cells[i]) else { unreachable!() };
        let now = timer + unit; let nn = n as usize;
        if nn < 2 { return; }
        if now < *full { self.cells[i] = Cell::Lift { timer: now, last, n, ps }; return; }
        let l = last as usize; let list = [(l + 1) % 3, (l + 2) % 3, l];
        let tries: &[usize] = if *set == NO { &list } else { std::slice::from_ref(set) };
        for &item in tries {
            let mut st = [(0u32, 0u8, false, false, 0u32, 0u8, 0u8); 6]; // key, used, gives, takes, load, to, dir
            for j in 0..nn {
                let q = ps[j]; let load = self.load(q.to as usize, item);
                let gives = matches!(self.cells[q.to as usize], Cell::Smelt { have, .. } if have[item] > 0);
                let takes = self.accepts(m, q.to as usize, q.dir, PLAIN, item, 3);
                st[j] = (62 * (gives && !takes) as u32 + 31 * (gives || !takes) as u32 + load, q.used + 1, gives, takes, load, q.to, q.dir);
            }
            let s = &mut st[..nn];
            if !(0..nn).any(|a| (0..nn).any(|b| a != b && s[a].2 && s[b].3)) { continue; }
            s.sort_by(|a, b| a.0.cmp(&b.0).then(b.1.cmp(&a.1)));
            let to = s.iter().find(|x| x.3).copied(); let fr = s.iter().rev().find(|x| x.2).copied();
            let mut moved = None;
            if let (Some(t), Some(f)) = (to, fr) { if f.4 != t.4 || !f.3 {
                self.hand(m, t.5 as usize, t.6, PLAIN, item, 3);
                if let Cell::Smelt { have, .. } = &mut self.cells[f.5 as usize] { have[item] -= 1; }
                moved = Some((t.5, f.5));
            } }
            for x in s.iter_mut() { if let Some((a, b)) = moved { if x.5 == a || x.5 == b { x.1 = 0; } } }
            for j in 0..nn { let u = s[j].1; ps[j] = Partner { to: s[j].5, dir: s[j].6, used: s.iter().filter(|x| x.1 < u).count() as u8 }; }
            self.cells[i] = Cell::Lift { timer: if moved.is_some() { now - full } else { now.min(*full) }, last: item as u8, n, ps };
            return;
        }
        self.cells[i] = Cell::Lift { timer: now.min(*full), last, n, ps };
    }
    fn span(&mut self, m: &Plant, i: usize) {
        let (Part::Phase { on, to, dir, open, near }, Cell::Stock { mut have, mut take, mut turn, mut count, .. }) = (&m.parts[i], self.cells[i]) else { unreachable!() };
        if *to == NO {
            if let Some((t, item)) = self.offer(m, near, turn, open, [have[0] > 0, have[1] > 0, have[2] > 0]) { turn = t; have[item] -= 1; }
            self.cells[i] = Cell::Stock { have, take, turn, count, had: false }; return;
        }
        let Cell::Stock { had, .. } = self.cells[i] else { unreachable!() };
        count += (self.warm && *on && had) as u8;
        if count >= 2 {
            count -= 2;
            if let Some(item) = (0..3).map(|j| (take as usize + j) % 3).find(|x| have[*x] > 0) {
                take = ((item + 1) % 3) as u8;
                if self.give(m, *to, *dir, From { inst: false, third: false, link: true, belt: false }, item) { have[item] -= 1; }
            }
        }
        self.cells[i] = Cell::Stock { have, take, turn, count, had: true };
    }
    pub fn step(&mut self, m: &Plant) {
        let now = if self.clock >= 19 { 0 } else { self.clock + 1 };
        self.sold = 0; self.took = [0; 3]; self.worked = 0; self.busy = 0;
        std::mem::swap(&mut self.todo, &mut self.order); self.done.clear();
        for (j, f) in m.feeds.iter().enumerate() {
            let mut lv = self.levels[j] + f.num;
            for _ in 0..6 { if lv >= f.den && self.give(m, f.entry, f.dir, PLAIN, f.item) { lv -= f.den; self.took[f.item] += 1; } else { break; } }
            self.levels[j] = lv.min(5 * f.den);
        }
        let (mut at, mut fuel) = (0, 4 * m.parts.len());
        while at < self.todo.len() {
            if fuel == 0 { self.fault = true; break; }
            fuel -= 1;
            let i = self.todo[at] as usize; at += 1;
            match &m.parts[i] {
                Part::Track { .. } => { self.roll(m, i);
                    if let Cell::Belt { nap: 60, .. } = self.cells[i] {
                        if at < self.todo.len() { at -= 1; self.todo[at] = self.todo.pop().unwrap(); }
                        continue; } }
                Part::Oven { .. } => self.cook(m, i, now % 5 == 0),
                Part::Lifter { .. } => self.lift(m, i),
                Part::Phase { .. } => self.span(m, i),
                Part::Hub { .. } => self.hub(m, i),
                _ => {}
            }
            self.done.push(i as u8);
        }
        self.todo.clear(); std::mem::swap(&mut self.order, &mut self.done);
        self.clock = now; self.warm = true;
    }
    pub fn show(&self) -> String {
        let mut o: Vec<String> = vec![]; let c = |v: Vec<u64>| v.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(",");
        for x in &self.cells { match x {
            Cell::Belt { n, item, y, low, nap } => o.push(format!("b{}/{low},{nap}", (0..*n as usize).map(|j| format!("{},{}", item[j], y[j])).collect::<Vec<_>>().join(","))),
            Cell::Smelt { have, p, turn } => o.push(format!("o{},{},{},{p},{turn}", have[1], have[0], have[2])),
            Cell::Flips(f) => o.push(format!("f{}{}{}{}", f[0] as u8, f[1] as u8, f[2] as u8, f[3] as u8)),
            Cell::Lift { timer, last, n, ps } => o.push(format!("l{timer},{last}{}", ps[..*n as usize].iter().map(|p| format!(";{},{}", p.to, p.used)).collect::<String>())),
            Cell::Stock { have, take, turn, count, had } => o.push(format!("s{},{},{},{take},{turn},{count},{}", have[0], have[1], have[2], *had as u8)),
            Cell::Held { item, age, turn } => o.push(format!("h{item},{age},{},{},{}", turn[0], turn[1], turn[2])),
            Cell::Still => {} } }
        format!("{} | {} {} {} {}", o.join(" "), c(self.order.iter().map(|x| *x as u64).collect()), c(self.levels.clone()), self.clock, self.fault as u8)
    }
}
