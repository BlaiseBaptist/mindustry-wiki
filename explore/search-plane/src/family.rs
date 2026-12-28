//! The family: for every k the smallest print that the pieces give.
//! k = 20 n + r. B is the closed piece of 20, A the piece of 20 that carries the lanes of a piece I (also of 20) standing on it, R the
//! piece of r. `half` halves (1, or 2 with the upper one mirrored), each one (B) or two (A, I) layers.
use crate::plane::*;
use sim2::print::Print;
use sim2::Block;

pub const H: i32 = 12;
pub struct Pieces { pub b: Piece, pub a: Option<Piece>, pub inner: Option<Piece>, pub rest: Vec<Option<Piece>> }
/// One piece in the plan: what it is, where, and how it is turned.
#[derive(Clone, Copy, PartialEq, Debug)]
pub enum What { A, B, I, R }
#[derive(Clone, Debug)]
pub struct Plan { pub w: i32, pub h: i32, pub put: Vec<(What, i32, i32, bool, bool)>, pub deep: bool }

pub fn load(f: &str) -> Option<Piece> {
    let print = Print::parse(&std::fs::read_to_string(f).ok()?).unwrap();
    // The box can be wider than its tiles: from the name.
    let size = print.name.split_whitespace().find_map(|w| { let (a, b) = w.trim_end_matches(',').split_once('x')?; Some((a.parse().ok()?, b.parse().ok()?)) }).unwrap_or(print.size());
    Some(Piece { print, size })
}
impl Pieces {
    pub fn load(dir: &str) -> Pieces {
        Pieces { b: load(&format!("{dir}/B-10x12.json")).unwrap(), a: load(&format!("{dir}/A.json")), inner: load(&format!("{dir}/I.json")), rest: (0..20).map(|r| load(&format!("{dir}/R{r}.json"))).collect() }
    }
    pub fn plans(&self, k: usize) -> Vec<Plan> {
        let (n, r) = (k / 20, k % 20);
        let mut all = vec![];
        let rest = if r > 0 { match &self.rest[r] { Some(p) => p.size.0, None => return all } } else { 0 };
        let w = self.b.size.0;
        // One or two rows of B, the rest at the right end: under nothing if n is even, under a B... beside the last one if odd.
        for half in [1, 2] {
            let (mut put, full) = (vec![], n / half);
            // Column c shows its right side to column c + 1, which is turned so that it shows the same side.
            // The last full column stands unturned, so that R meets the side it was made for.
            let turned = |c: usize| (full + c) % 2 == 0;
            for c in 0..full { for u in 0..half { put.push((What::B, c as i32 * w, u as i32 * H, turned(c), u == 1)); } }
            let x = full as i32 * w;
            let mut width = x;
            if n % half == 1 {
                // The odd B in the upper half, R under it.
                put.push((What::B, x, H, turned(full), true));
                width = x + w.max(rest);
            } else { width += rest; }
            if r > 0 { put.push((What::R, x, 0, false, false)); }
            if n + r > 0 { all.push(Plan { w: width, h: half as i32 * H, put, deep: false }); }
        }
        if let (Some(a), Some(i)) = (&self.a, &self.inner) { for layers in [3, 4] { if n < 2 { break; }
            // What stands in a column, by row, in the order of filling; the last column can be part empty.
            let (t, all_h) = (i.size.1, if layers == 3 { H + 2 * i.size.1 } else { 2 * (H + i.size.1) });
            let column: &[(What, i32, bool)] = if layers == 3 { &[(What::A, 0, false), (What::I, H + t, true), (What::I, H, false)] }
                else { &[(What::A, 0, false), (What::A, H + 2 * t, true), (What::I, H, false), (What::I, H + t, true)] };
            let w = a.size.0;
            let put: Vec<_> = (0..n).map(|i| { let (c, q) = ((i / layers) as i32, column[i % layers]); (q.0, c * w, q.1, c % 2 == 1, q.2) }).collect();
            let mut plan = Plan { w: n.div_ceil(layers) as i32 * w, h: all_h, put, deep: true };
            // A free column keeps R apart from A.
            if r > 0 { plan.put.push((What::R, plan.w + 1, 0, false, false)); plan.w += 1 + rest; }
            all.push(plan);
        } }
        all.retain(|p| p.w <= 128 && p.h <= 128);
        all
    }
    fn piece(&self, k: usize, what: What) -> &Piece {
        match what { What::A => self.a.as_ref().unwrap(), What::B => &self.b, What::I => self.inner.as_ref().unwrap(), What::R => self.rest[k % 20].as_ref().unwrap() }
    }
    /// None: the nodes of two neighbours have no free slot or are too far apart.
    pub fn build(&self, k: usize, plan: &Plan) -> Option<Print> {
        // An I with its ports inside the print. The one in the third layer of three has them on the edge.
        let buried = |what: What, y: i32, my: bool| what == What::I && if my { y + self.piece(k, what).size.1 < plan.h } else { y > 0 };
        let parts: Vec<Print> = plan.put.iter().map(|&(what, x, y, mx, my)| {
            let p = self.piece(k, what);
            let mut q = moved(&p.print, p.size, (x, y), mx, my);
            let on = |s: i32, t: i32| plan.put.iter().any(|&(o, a, b, _, _)| o == What::I && a == s && b == t);
            if what == What::A && !on(x, if my { y - self.piece(k, What::I).size.1 } else { y + H }) {
                // No piece stands on it: its inlets for that piece are left out.
                q = drop_lanes(q, if my { y - 1 } else { y + H });
            }
            if buried(what, y, my) {
                // The lanes of A start and end at its ports. So its inlets are 12 rows further out.
                for i in &mut q.inlets { i.y += if my { H } else { -H }; }
                q.outlets.clear();
            }
            q
        }).collect();
        let mut p = try_join(&format!("k{k}"), &parts).ok()?;
        // Its silicon goes to A's outlets.
        for (q, &(what, x, y, mx, my)) in parts.iter().zip(&plan.put) { if buried(what, y, my) {
            let i = self.piece(k, what);
            for o in moved(&i.print, i.size, (x, y), mx, my).outlets {
                assert!(q.tiles.iter().any(|t| (t.x, t.y) == (o.x, o.y)));
                p.tiles.iter_mut().find(|t| (t.x, t.y) == (o.x, o.y)).unwrap().to = Some((o.x, if my { o.y + H } else { o.y - H }));
            }
        } }
        order_inlets(&mut p.inlets, k);
        Some(p)
    }
    /// Which piece a tile belongs to.
    pub fn owner(&self, k: usize, plan: &Plan, x: i32, y: i32) -> usize {
        plan.put.iter().position(|&(what, a, b, _, _)| { let (w, h) = self.piece(k, what).size; (a..a + w).contains(&x) && (b..b + h).contains(&y) }).unwrap_or(usize::MAX)
    }
}
/// Takes out the starts that link to row `y`, outside the piece, and their inlets.
fn drop_lanes(mut p: Print, y: i32) -> Print {
    let gone: Vec<(i32, i32)> = p.tiles.iter().filter(|t| t.block == Block::Phase && t.to.is_some_and(|to| to.1 == y)).map(|t| (t.x, t.y)).collect();
    p.tiles.retain(|t| !gone.contains(&(t.x, t.y)));
    p.inlets.retain(|i| !gone.contains(&(i.x, i.y)));
    for t in &mut p.tiles { if let Some(l) = &mut t.links { l.retain(|l| !gone.contains(l)); } }
    p
}
