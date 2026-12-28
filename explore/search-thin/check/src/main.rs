//! check FILE [threads]: rechecks a certificate of `thin rate`. Shares no code with it.
//!
//! A certificate lists states of the cut between two columns, each with an excess e. Claim: for every print of
//! height h, Q * smelters <= P * (columns - 1) + W. Proof by the list:
//!  1. The perfect cut (it gives everything, takes everything, owes nothing) is on the list with e = 0.
//!  2. For every listed state and every way to fill the next column with d new smelters, e + Q*d - P is at most 0
//!     (then the perfect cut at 0 is as good), or a listed state with at least that excess is as good.
//!  3. No listed e is above W. No smelter begins in the last column.
//! "As good": whatever completes the one completes the other, perhaps with nodes in place of some tiles.
//!
//! State: ports 0..h-1 are the sides of the cells west of the cut, the others are links over the cut. Per item:
//! `need`, ports over which something west may be helped; `give`, for each port the set of need
//! ports any of which makes what it offers good (ALL: it is good); `want`, sets, one port of each must be helped.
//! Helped means: gets coal or sand; for silicon: gets rid of it.
use std::collections::HashMap;

const ALL: u32 = 1 << 31;
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
struct Link { row: usize, sends: bool, age: u8, used: bool, tag: u8 }
const SKY: u8 = 15;
#[derive(Clone, Debug, Default)]
struct State { side: Vec<char>, links: Vec<Link>, need: [u32; 3], give: [Vec<u32>; 3], want: [Vec<u32>; 3], near: u8, dark: u8 }
struct Head { h: usize, p: i32, q: i32, w: i32, range: u8, laser: bool, open: bool, items: [bool; 3] }

fn parse(l: &str) -> (i32, State) {
    let f: Vec<&str> = l.split('|').collect();
    let n = |s: &str| -> Vec<u32> { s.split_whitespace().map(|x| if x == "*" { ALL } else { x.parse().unwrap() }).collect() };
    let mut s = State { side: f[1].trim().chars().collect(), ..State::default() };
    for c in n(f[2]).chunks(5) { s.links.push(Link { row: c[0] as usize, sends: c[1] == 1, age: c[2] as u8, used: c[3] == 1, tag: c[4] as u8 }); }
    for i in 0..3 { s.need[i] = n(f[3 + 3 * i])[0]; s.give[i] = n(f[4 + 3 * i]); s.want[i] = n(f[5 + 3 * i]); }
    let v = n(f[12]);
    s.near = v[0] as u8;
    s.dark = v[1] as u8;
    (f[0].trim().parse().unwrap(), s)
}

/// a is as good as b
fn as_good(a: &State, b: &State, perm: &[usize]) -> bool {
    let h = a.side.len();
    if a.near > b.near || a.dark > b.dark { return false; }
    for r in 0..h {
        let ok = a.side[r] == b.side[r] || b.side[r] == '.' && !"lt".contains(a.side[r]) || a.side[r] == 'P' && "NS".contains(b.side[r]);
        if !ok { return false; }
    }
    // port x of b is port at[x] of a
    let at = |x: usize| if x < h { x } else if perm[x - h] == GONE { 30 } else { h + perm[x - h] };
    let map = |m: u32| if m == ALL { ALL } else { let mut o = 0; let mut k = m; while k != 0 { o |= 1 << at(k.trailing_zeros() as usize); k &= k - 1; } o };
    for x in 0..b.links.len() { if perm[x] == GONE { continue; } let (u, v) = (a.links[perm[x]], b.links[x]);
        if u.row != v.row || u.sends != v.sends || (u.tag == SKY) != (v.tag == SKY) || u.age > v.age || v.used && !u.used || u.tag != 0 && v.tag == 0 { return false; }
        // two links of one tile in a must be two links of one tile in b
        if u.tag != 0 && u.tag != SKY && (0..b.links.len()).any(|y| y != x && perm[y] != GONE && a.links[perm[y]].tag == u.tag && b.links[y].tag != v.tag) { return false; } }
    for i in 0..3 {
        for x in 0..b.give[i].len() { if x >= h && perm[x - h] == GONE { continue; } let (u, v) = (a.give[i][at(x)], map(b.give[i][x])); if u != ALL && (v == ALL || v & !u != 0) { return false; } }
        for w in &a.want[i] { if !b.want[i].iter().any(|v| map(*v) & !w == 0) { return false; } }
    }
    true
}
/// Every way to pair the links of b with those of a. A link of b that offers nothing may have no partner: in
/// what completes b, the tile at its other end can then be a node (it would only bring items a doesn't need).
fn covered(a: &State, b: &State) -> bool {
    fn go(a: &State, b: &State, p: &mut Vec<usize>, skip: usize) -> bool {
        let x = p.len();
        if x == b.links.len() { return as_good(a, b, p); }
        let v = b.links[x];
        for j in 0..a.links.len() { if !p.contains(&j) && a.links[j].row == v.row && a.links[j].sends == v.sends && a.links[j].age <= v.age { p.push(j); if go(a, b, p, skip) { return true; } p.pop(); } }
        if skip > 0 && idle(b, x) { p.push(GONE); if go(a, b, p, skip - 1) { return true; } p.pop(); }
        false
    }
    a.links.len() <= b.links.len() && go(a, b, &mut vec![], b.links.len() - a.links.len())
}
const GONE: usize = 99;
fn idle(s: &State, x: usize) -> bool { s.links[x].tag != SKY && (0..3).all(|i| s.give[i][s.side.len() + x] == 0) }
/// The groups in which a state that covers s can be.
fn groups(s: &State) -> Vec<String> {
    let idle: Vec<usize> = (0..s.links.len()).filter(|&x| idle(s, x)).collect();
    let mut v: Vec<String> = (0u32..1 << idle.len()).map(|m| { let mut t = State { side: s.side.clone(), links: s.links.clone(), ..State::default() }; let mut x = 0; t.links.retain(|_| { x += 1; !idle.iter().enumerate().any(|(j, &i)| i == x - 1 && m >> j & 1 == 1) }); group(&t) }).collect();
    v.sort();
    v.dedup();
    v
}
/// The state upside down: the rules don't know up from down.
fn flip(s: &State) -> State {
    let h = s.side.len();
    let m = |x: u32| if x == ALL { ALL } else { let mut o = x >> h << h; for r in 0..h { if x >> r & 1 == 1 { o |= 1 << (h - 1 - r); } } o };
    let mut t = s.clone();
    t.side = s.side.iter().rev().map(|&c| match c { 'l' => 't', 't' => 'l', c => c }).collect();
    for l in &mut t.links { l.row = h - 1 - l.row; }
    for i in 0..3 { t.need[i] = m(s.need[i]); t.give[i][..h].reverse(); for x in t.give[i].iter_mut().chain(&mut t.want[i]) { *x = m(*x); } }
    t
}
fn group(s: &State) -> String {
    let mut l: Vec<(usize, bool, bool)> = s.links.iter().map(|l| (l.row, l.sends, l.tag == SKY)).collect();
    l.sort();
    format!("{}{l:?}", s.side.iter().map(|c| if "lt".contains(*c) { *c } else { '-' }).collect::<String>())
}

/// What stands in a cell of the new column.
#[derive(Clone, Copy, PartialEq, Debug)]
enum K { Node, /// bottom and top left cell of a new smelter
    NewB, NewT, /// right half of a smelter begun before
    Half, Any, Unl, End, To(u8), /// outlet: side, [coal, sand] turn (else straight), silicon from behind, from the sides
    Out(u8, [bool; 2], bool, bool), OutU, OutEnd }

struct Column<'a> { hd: &'a Head, s: &'a State, k: Vec<K>, inlet: Vec<[bool; 2]> }

/// All fillings of the column by kinds.
fn kinds(hd: &Head, s: &State, k: &mut Vec<K>, inl: &mut Vec<[bool; 2]>, f: &mut dyn FnMut(&[K], &[[bool; 2]], i32), least: i32, d: i32) {
    let (h, r) = (hd.h, k.len());
    // too few smelters can still begin
    if d + ((h - r) / 2) as i32 + (k.last() == Some(&K::NewB)) as i32 * 0 < least { return; }
    if r == h { if k.last() != Some(&K::NewB) && d >= least { f(k, inl, d); } return; }
    let mut put = |x: K, i: [bool; 2], n: i32, k: &mut Vec<K>, inl: &mut Vec<[bool; 2]>| { k.push(x); inl.push(i); kinds(hd, s, k, inl, f, least, d + n); k.pop(); inl.pop(); };
    let no = [false; 2];
    let free = !"lt".contains(s.side[r]);
    if k.last() == Some(&K::NewB) { if free { put(K::NewT, no, 0, k, inl); } return; }
    if !free { put(K::Half, no, 0, k, inl); return; }
    if r + 1 < h { put(K::NewB, no, 1, k, inl); }
    put(K::Node, no, 0, k, inl);
    put(K::Unl, no, 0, k, inl);
    let faces = (r == 0) as usize + (r + 1 == h) as usize;
    for i in [[false, false], [true, false], [false, true], [true, true]] {
        let n = i[0] as usize + i[1] as usize;
        if n > 0 && faces == 0 { continue; }
        if n <= faces { put(K::Any, i, 0, k, inl); }
        put(K::End, i, 0, k, inl);
        for d in 0..4 { put(K::To(d), i, 0, k, inl); }
    }
    // with `open` a mover, unloader or end at the edge is an outlet as it is
    if hd.open { return; }
    for d in [1u8, 3] { if (d == 1 && r + 1 == h) || (d == 3 && r == 0) {
        put(K::OutU, no, 0, k, inl);
        put(K::OutEnd, no, 0, k, inl);
        // in a middle column the only outside face of the tile is the outlet's (h > 1), so it is no inlet
        for a in [false, true] { for b in [false, true] { for (back, sides) in [(true, false), (false, true)] { if !(a && b) { put(K::Out(d, [a, b], back, sides), no, 0, k, inl); } } } }
        put(K::Out(d, no, true, true), no, 0, k, inl);
        // an underflow gate: from behind to the sides, silicon out
        put(K::Out(d, [true, true], true, true), no, 0, k, inl);
    } }
}

/// Which links are chosen: for each old sending link of the row whether the tile takes it, and so on.
#[derive(Clone, Default, Debug)]
struct Pick { closed: Vec<Option<usize>>, /// old waiting link that a west link picks
    west: Vec<Option<usize>>, /// row that a north or south link picks
    to: Vec<Option<usize>>, wait: Vec<bool> }

impl Column<'_> {
    fn bridge(&self, r: usize) -> bool { matches!(self.k[r], K::End | K::To(_) | K::OutEnd) }
    fn picks(&self, f: &mut dyn FnMut(&Pick)) {
        let (h, nl) = (self.hd.h, self.s.links.len());
        let mut p = Pick { closed: vec![None; nl], west: vec![None; h], to: vec![None; h], wait: vec![false; h] };
        self.close(0, &mut p, f);
    }
    fn close(&self, l: usize, p: &mut Pick, f: &mut dyn FnMut(&Pick)) {
        if l == self.s.links.len() { return self.choose(0, p, f); }
        self.close(l + 1, p, f);
        let x = self.s.links[l];
        if x.sends && self.bridge(x.row) { p.closed[l] = Some(x.row); self.close(l + 1, p, f); p.closed[l] = None; }
    }
    fn choose(&self, r: usize, p: &mut Pick, f: &mut dyn FnMut(&Pick)) {
        let h = self.hd.h;
        if r == h {
            // tiles that link to each other are both unlinked
            if (0..h).any(|a| p.to[a].is_some_and(|b| p.to[b] == Some(a))) { return; }
            // an end that nothing reaches is a node
            for r in 0..h { if matches!(self.k[r], K::End | K::OutEnd) && self.inlet[r] == [false; 2] && !p.wait[r] && !p.closed.contains(&Some(r)) && !p.to.contains(&Some(r)) { return; } }
            return f(p);
        }
        if !self.bridge(r) { return self.choose(r + 1, p, f); }
        for w in [false, true] {
            p.wait[r] = w;
            match self.k[r] {
                K::To(2) => for (l, x) in self.s.links.iter().enumerate() { if !x.sends && x.row == r {
                    if x.tag != 0 && x.tag != SKY && (0..self.s.links.len()).any(|m| p.closed[m] == Some(r) && self.s.links[m].tag == x.tag) { continue; }
                    p.west[r] = Some(l); self.choose(r + 1, p, f); p.west[r] = None;
                } },
                K::To(d @ (1 | 3)) => for t in 0..h { if self.bridge(t) && if d == 1 { t > r } else { t < r } { p.to[r] = Some(t); self.choose(r + 1, p, f); p.to[r] = None; } },
                _ => self.choose(r + 1, p, f),
            }
        }
        p.wait[r] = false;
    }

    /// Item i may leave the block in row r over side d; may enter it there.
    fn out(&self, p: &Pick, r: usize, d: u8, i: usize) -> bool {
        let end = || match d { 0 => !p.wait[r], 2 => !p.closed.contains(&Some(r)), 1 => !(0..self.hd.h).any(|a| a > r && p.to[a] == Some(r)), _ => !(0..self.hd.h).any(|a| a < r && p.to[a] == Some(r)) };
        match self.k[r] { K::Node | K::To(_) => false, K::NewB | K::NewT | K::Half | K::Any | K::Unl => true, K::End => end(), K::Out(..) => i < 2 && d % 2 == 0, K::OutU => i == 2, K::OutEnd => i == 2 && end() }
    }
    fn inn(&self, r: usize, d: u8, i: usize) -> bool {
        match self.k[r] { K::Node | K::End | K::OutEnd => false, K::NewB | K::NewT | K::Half => i < 2, K::Any | K::Unl => true, K::OutU => i == 2, K::To(e) => e != d,
            K::Out(o, t, back, sides) => if i < 2 && !t[i] { d % 2 == 0 } else if i < 2 { d == (o + 2) % 4 } else { d == (o + 2) % 4 && back || d % 2 == 0 && sides } }
    }
    fn class(&self, r: usize) -> char { match self.k[r] { K::Node => '.', K::NewB => 'l', K::NewT => 't', K::Half => 'S', K::Any => 'P', K::Unl | K::OutU => 'U', _ => 'N' } }

    /// The state after this column, or None if it can't become a print or a node instead of a tile is as good.
    fn next(&self, p: &Pick) -> Option<State> {
        let (h, s) = (self.hd.h, self.s);
        // new ports: h sides, then links: old ones that stay, new waiting ones, new sending ones
        let mut links: Vec<Link> = vec![];
        #[derive(Clone, Copy)]
        enum Who { Old(usize), Block(usize) }
        let mut who: Vec<Who> = (0..h).map(Who::Block).collect();
        for (l, x) in s.links.iter().enumerate() {
            if x.tag != SKY && p.closed[l].is_some() { continue; }
            let y = Link { age: x.age + 1, used: x.used || p.west.contains(&Some(l)), ..*x };
            if y.age > self.hd.range && self.hd.range > 0 { if y.tag != SKY && (y.sends || !y.used) { return None; } continue; }
            links.push(if self.hd.range == 0 { Link { age: 1, ..y } } else { y });
            who.push(Who::Old(h + l));
        }
        for r in 0..h {
            let tag = 20 + r as u8;
            let sends = self.k[r] == K::To(0);
            if p.wait[r] { links.push(Link { row: r, sends: false, age: 1, used: false, tag: if sends { tag } else { 0 } }); who.push(Who::Block(r)); }
            if sends { links.push(Link { row: r, sends: true, age: 1, used: false, tag: if p.wait[r] { tag } else { 0 } }); who.push(Who::Block(r)); }
        }
        let np = who.len();
        let mut t = State { side: (0..h).map(|r| self.class(r)).collect(), links, near: s.near, dark: s.dark, ..State::default() };
        // the block a cell belongs to
        let block = |r: usize| if self.k[r] == K::NewT { r - 1 } else if self.k[r] == K::Half && s.side[r] == 't' { r - 1 } else { r };
        let cells = |b: usize| -> std::ops::Range<usize> { if matches!(self.k[b], K::NewB) || self.k[b] == K::Half { b..b + 2 } else { b..b + 1 } };
        let takes = |a: char, b: char, i: usize| if b == 'U' { a == 'S' || a == 'P' } else { a != 'S' || i == 2 };
        let cl = |c: char| if c == 'l' || c == 't' { 'S' } else { c };
        for i in 0..3 {
            let on = self.hd.items[i];
            // Things: old ports 0..h+links (helped over that port), blocks 100 + row. What helps a thing directly?
            let reach = |start: &mut Vec<usize>| -> u32 {
                let (mut seen, mut set) = (vec![false; 100 + h], 0u32);
                while let Some(x) = start.pop() {
                    if std::mem::replace(&mut seen[x], true) { continue; }
                    // y helps x with item i: for coal and sand y hands to x, for silicon x hands to y
                    if x >= 100 {
                        let b = x - 100;
                        for r in cells(b) {
                            let me = cl(self.class(r));
                            if i < 2 && self.inlet[r][i] || i == 2 && (matches!(self.k[r], K::Out(..) | K::OutU | K::OutEnd) || self.hd.open && (r == 0 || r + 1 == h) && matches!(self.k[r], K::Any | K::Unl | K::End)) { return ALL; }
                            // over side d of row r
                            let open = |d: u8| if i < 2 { self.inn(r, d, i) } else { self.out(p, r, d, i) };
                            let fits = |o: char| if i < 2 { takes(o, me, i) } else { takes(me, o, i) };
                            if self.k[r] != K::Half && open(2) && s.give[i][r] != 0 && fits(s.side[r]) { if s.give[i][r] == ALL { return ALL; } for q in 0..32 { if s.give[i][r] >> q & 1 == 1 { start.push(q); } } }
                            if open(0) && self.k[r] != K::NewB && self.k[r] != K::NewT { set |= 1 << r; }
                            for (d, o) in [(1u8, r + 1), (3, r.wrapping_sub(1))] { if o < h && block(o) != b && open(d) && (if i < 2 { self.out(p, o, (d + 2) % 4, i) } else { self.inn(o, (d + 2) % 4, i) }) && fits(cl(self.class(o))) { start.push(100 + block(o)); } }
                            // a new smelter's right half is still to come: it stays a port of its own
                            if matches!(self.k[r], K::NewB | K::NewT) { set |= 1 << r; }
                            // links
                            if i < 2 {
                                for (l, c) in p.closed.iter().enumerate() { if *c == Some(r) { let g = s.give[i][h + l]; if g == ALL { return ALL; } for q in 0..31 { if g >> q & 1 == 1 { start.push(q); } } } }
                                for a in 0..h { if p.to[a] == Some(r) { start.push(100 + a); } }
                                if p.wait[r] { set |= 1 << who.iter().zip(0..).position(|(w, j)| j >= h && matches!(w, Who::Block(b) if *b == r) && !t.links[j - h].sends).unwrap(); }
                            } else if let K::To(_) = self.k[r] {
                                if let Some(l) = p.west[r] { let g = s.give[2][h + l]; if g == ALL { return ALL; } for q in 0..31 { if g >> q & 1 == 1 { start.push(q); } } }
                                if let Some(a) = p.to[r] { start.push(100 + a); }
                                if self.k[r] == K::To(0) { set |= 1 << who.iter().zip(0..).position(|(w, j)| j >= h && matches!(w, Who::Block(b) if *b == r) && t.links[j - h].sends).unwrap(); }
                            }
                        }
                    } else {
                        // something west with an open need at old port x
                        if s.need[i] >> x & 1 == 0 { continue; }
                        if x < h {
                            // the half of an old smelter: whatever helps the new half
                            if "lt".contains(s.side[x]) { start.push(100 + block(x)); continue; }
                            let o = cl(s.side[x]);
                            let me = cl(self.class(x));
                            if i < 2 && self.out(p, x, 2, i) && takes(me, o, i) || i == 2 && self.inn(x, 2, i) && takes(o, me, i) { start.push(100 + block(x)); }
                        } else {
                            let l = x - h;
                            if s.links[l].sends { if let Some(r) = p.closed[l] { start.push(100 + r); } }
                            else { for r in 0..h { if p.west[r] == Some(l) { start.push(100 + r); } } }
                            if let Some(j) = who.iter().position(|w| matches!(w, Who::Old(y) if *y == x)) { set |= 1 << j; }
                        }
                    }
                }
                set
            };
            let mut give = vec![0u32; np];
            for j in 0..np {
                give[j] = match who[j] {
                    Who::Block(r) => {
                        let gives = if j < h { matches!(self.k[r], K::NewB | K::NewT) || (if i < 2 { self.out(p, r, 0, i) } else { self.inn(r, 0, i) }) } else { t.links[j - h].sends == (i < 2) };
                        let smelter = matches!(self.k[r], K::NewB | K::NewT | K::Half);
                        // coal and sand never pass into an outlet that is a bridge end
                        let bad = i < 2 && matches!(self.k[r], K::OutEnd | K::OutU);
                        if !gives || smelter && i == 2 || bad { 0 } else if !on { ALL } else { reach(&mut vec![100 + block(r)]) }
                    }
                    Who::Old(x) => { let g = s.give[i][x]; if g == 0 || g == ALL { g } else { reach(&mut (0..31).filter(|q| g >> q & 1 == 1).collect()) } }
                };
            }
            let mut want = vec![];
            if on {
                for w in &s.want[i] { let g = reach(&mut (0..31).filter(|q| w >> q & 1 == 1).collect()); if g == 0 { return None; } if g != ALL { want.push(g); } }
                for r in 0..h { if self.k[r] == K::NewB { let g = reach(&mut vec![100 + r]); if g == 0 { return None; } if g != ALL { want.push(g); } } }
            }
            t.give[i] = give;
            t.want[i] = want;
        }
        for i in 0..3 { t.need[i] = t.want[i].iter().chain(&t.give[i]).filter(|&&g| g != ALL).fold(0, |a, g| a | g); }
        // a link with nothing of use: it must go. If something had to come of it, a node instead is as good.
        loop {
            let Some(j) = (h..h + t.links.len()).find(|&j| (0..3).all(|i| t.give[i][j] == 0 && t.need[i] >> j & 1 == 0)) else { break };
            let l = t.links[j - h];
            if l.tag != SKY && (l.sends || !l.used) { return None; }
            t.links.remove(j - h);
            let cut = |m: u32| if m == ALL { ALL } else { m & ((1 << j) - 1) | (m >> (j + 1)) << j };
            for i in 0..3 { t.give[i].remove(j); for m in t.give[i].iter_mut().chain(&mut t.want[i]) { *m = cut(*m); } t.need[i] = cut(t.need[i]); }
        }
        for r in 0..h { if (0..3).all(|i| t.give[i][r] == 0 && t.need[i] >> r & 1 == 0) && !"lt".contains(t.side[r]) { t.side[r] = '.'; } }
        for x in 0..t.links.len() { let g = t.links[x].tag; if g != 0 && g != SKY && t.links.iter().filter(|l| l.tag == g).count() < 2 { t.links[x].tag = 0; } }
        let mut n = 0;
        for x in 0..t.links.len() { let g = t.links[x].tag; if g != 0 && g != SKY && t.links[..x].iter().all(|l| l.tag != g) { n += 1; for y in x..t.links.len() { if t.links[y].tag == g { t.links[y].tag = n + 100; } } } }
        for l in &mut t.links { if l.tag > 100 { l.tag -= 100; } }
        // light: a smelter begins at a + 0: nodes up to 6 columns west of it, or up to 6 east of its second column
        if self.hd.laser {
            let node = self.k.contains(&K::Node);
            if self.k.contains(&K::NewB) && s.near > 6 && t.dark == 0 { t.dark = 1; }
            if node { t.dark = 0; t.near = 0; }
            t.near = (t.near + 1).min(7);
            if t.dark > 0 { t.dark += 1; if t.dark > 8 { return None; } }
        } else { t.near = 0; t.dark = 0; }
        Some(t)
    }
}

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let text = std::fs::read_to_string(&a[0]).unwrap();
    let mut lines = text.lines();
    let f: Vec<&str> = lines.next().unwrap().split_whitespace().collect();
    assert_eq!(f[0], "thin-certificate");
    let n = |k: &str| f[f.iter().position(|x| *x == k).unwrap() + 1];
    let it = n("items");
    let hd = Head { h: n("h").parse().unwrap(), p: n("p").parse().unwrap(), q: n("q").parse().unwrap(), w: n("w").parse().unwrap(), range: n("range").parse().unwrap(), laser: n("laser") == "true", open: n("open") == "true", items: [it.contains('c'), it.contains('s'), it.contains('i')] };
    assert!(hd.p > 0 && hd.q > 0);
    let list: Vec<(i32, State)> = lines.filter(|l| !l.is_empty()).map(parse).collect();
    let mut by: HashMap<String, Vec<usize>> = HashMap::new();
    for (j, s) in list.iter().enumerate() { assert!(s.0 <= hd.w && s.1.side.len() == hd.h && s.1.links.len() + hd.h < 30, "line {j}"); by.entry(group(&s.1)).or_default().push(j); }
    // 1: the perfect cut
    let mut top = State { side: vec!['P'; hd.h], near: if hd.laser { 1 } else { 0 }, ..State::default() };
    for r in 0..hd.h { for sends in [false, true] { top.links.push(Link { row: r, sends, age: 1, used: true, tag: SKY }); } }
    for i in 0..3 { top.give[i] = (0..hd.h).map(|_| ALL).chain(top.links.iter().map(|l| if l.sends == (i < 2) { ALL } else { 0 })).collect(); }
    let found = |e: i32, t: &State| groups(t).iter().any(|g| by.get(g).is_some_and(|v| v.iter().any(|&j| list[j].0 >= e && covered(&list[j].1, t))));
    if !found(0, &top) { println!("REFUSED: the perfect cut is not covered"); std::process::exit(1); }
    let next = std::sync::atomic::AtomicUsize::new(0);
    let (ways, open) = (std::sync::atomic::AtomicU64::new(0), std::sync::atomic::AtomicU64::new(0));
    let o = std::sync::atomic::Ordering::Relaxed;
    std::thread::scope(|sc| { for _ in 0..a.get(1).map_or(4, |x| x.parse().unwrap()) { sc.spawn(|| loop {
        let j = next.fetch_add(1, o);
        if j >= list.len() { break; }
        let (e, s) = &list[j];
        // e + Q d - P > 0
        let least = (hd.p - e).div_euclid(hd.q) + 1;
        kinds(&hd, s, &mut vec![], &mut vec![], &mut |k, inl, d| {
            let c = Column { hd: &hd, s, k: k.to_vec(), inlet: inl.to_vec() };
            c.picks(&mut |p| { if let Some(t) = c.next(p) {
                ways.fetch_add(1, o);
                let e2 = e + hd.q * d - hd.p;
                if e2 > 0 && !found(e2, &t) && !found(e2, &flip(&t)) { if open.fetch_add(1, o) < 3 { println!("NOT COVERED from line {}: {s:?}\n  column {:?} inlets {:?} {p:?}\n  gives {e2} {t:?}", j + 2, c.k, c.inlet); } }
            } });
        }, least.max(0), 0);
    }); } });
    let (h, p, q, w) = (hd.h as i32, hd.p, hd.q, hd.w);
    if open.load(o) > 0 { println!("REFUSED: {} columns not covered", open.load(o)); std::process::exit(1); }
    println!("CHECKED: height {h}, {} states, {} columns: {q} k <= {p} (length - 1) + {w}, so area >= {}/{p} k - {}/{p}", list.len(), ways.load(o), h * q, h * (w - p));
}
