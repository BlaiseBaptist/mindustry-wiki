//! The family: for every k the smallest print that the pieces give.
//! k = 20 n + r. B is the closed piece of 20, A the piece of 20 that carries the lanes of a B standing on it, R the
//! piece of r. `half` halves (1, or 2 with the upper one mirrored), each one (B) or two (A, B) layers of 12 rows.
use crate::plane::*;
use sim2::print::Print;
use sim2::Block;

pub const H: i32 = 12;
pub struct Pieces { pub b: Piece, pub a: Option<Piece>, pub rest: Vec<Option<Piece>> }
/// One piece in the plan: what it is, where, and how it is turned.
#[derive(Clone, Copy, PartialEq, Debug)]
pub enum What { A, B, R }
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
        Pieces { b: load(&format!("{dir}/B-10x12.json")).unwrap(), a: load(&format!("{dir}/A.json")), rest: (0..20).map(|r| load(&format!("{dir}/R{r}.json"))).collect() }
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
        if let Some(a) = &self.a { for layers in [3, 4] { if n < 2 { break; }
            // What stands in a column, by row, in the order of filling; the last column can be part empty.
            let column: &[(What, i32, bool)] = if layers == 3 { &[(What::A, 0, false), (What::B, 2, true), (What::B, 1, false)] }
                else { &[(What::A, 0, false), (What::A, 3, true), (What::B, 1, false), (What::B, 2, true)] };
            let w = a.size.0;
            let put: Vec<_> = (0..n).map(|i| { let (c, q) = ((i / layers) as i32, column[i % layers]); (q.0, c * w, q.1 * H, c % 2 == 1, q.2) }).collect();
            let mut plan = Plan { w: n.div_ceil(layers) as i32 * w, h: layers as i32 * H, put, deep: true };
            // A free column keeps R apart from A.
            if r > 0 { plan.put.push((What::R, plan.w + 1, 0, false, false)); plan.w += 1 + rest; }
            all.push(plan);
        } }
        all.retain(|p| p.w <= 128 && p.h <= 128);
        all
    }
    pub fn build(&self, k: usize, plan: &Plan) -> Print {
        let parts: Vec<Print> = plan.put.iter().map(|&(what, x, y, mx, my)| {
            let p = match what { What::A => self.a.as_ref().unwrap(), What::B => &self.b, What::R => self.rest[k % 20].as_ref().unwrap() };
            // Inside the 11 wide slice of A, B keeps its left edge at the slice's.
            let slice = if plan.deep && what == What::B { self.a.as_ref().unwrap().size } else { p.size };
            let mut q = moved(&p.print, slice, (x, y), mx, my);
            let above = |s: i32, t: i32| plan.put.iter().any(|&(o, a, b, _, _)| o == What::B && a == s && b == t);
            if what == What::A && !above(x, if my { y - H } else { y + H }) {
                // No piece stands on it: its inlets for that piece are left out.
                q = drop_lanes(q, if my { y - 1 } else { y + H });
            }
            if what == What::B && plan.deep && !(my && y + H == plan.h) {
                // Its ports lie inside the print: the lanes of A start and end there. So its inlets are 12 rows further out.
                for i in &mut q.inlets { i.y += if my { H } else { -H }; }
                q.outlets.clear();
            }
            q
        }).collect();
        let mut p = join(&format!("k{k}"), &parts);
        // Silicon of B goes down to A's outlets.
        if plan.deep { for (q, &(what, _, y, _, my)) in parts.iter().zip(&plan.put) { if what == What::B && !(my && y + H == plan.h) {
            for t in &q.tiles { if t.block == Block::Phase && t.to.is_none() && t.y == if my { y + H - 1 } else { y } {
                let me = (t.x, t.y);
                let to = (t.x, if my { t.y + H } else { t.y - H });
                if p.outlets.iter().any(|o| (o.x, o.y) == to) { p.tiles.iter_mut().find(|t| (t.x, t.y) == me).unwrap().to = Some(to); }
            } }
        } } }
        order_inlets(&mut p.inlets, k);
        p
    }
    /// Which piece a tile belongs to.
    pub fn owner(&self, k: usize, plan: &Plan, x: i32, y: i32) -> usize {
        plan.put.iter().position(|&(what, a, b, _, _)| {
            let w = match what { What::A => self.a.as_ref().unwrap().size.0, What::B => if plan.deep { self.a.as_ref().unwrap().size.0 } else { self.b.size.0 }, What::R => self.rest[k % 20].as_ref().unwrap().size.0 };
            (a..a + w).contains(&x) && (b..b + H).contains(&y)
        }).unwrap_or(usize::MAX)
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
