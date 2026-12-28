//! Boxes, tilings by smelters and what stands beside what.
pub const D4: [(i32, i32); 4] = [(1, 0), (0, 1), (-1, 0), (0, -1)];

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Side { Out, Smelter(usize), Free(usize) }

#[derive(Clone, Debug)]
pub struct Geo {
    pub w: i32,
    pub h: i32,
    pub smelters: Vec<(i32, i32)>,
    pub free: Vec<(i32, i32)>,
    pub side: Vec<[Side; 4]>,
    /// lower left corners of 2x2 squares of free cells, with their cells
    pub squares: Vec<[usize; 4]>,
}

impl Geo {
    pub fn new(w: i32, h: i32, s: &[(i32, i32)]) -> Geo {
        let mut cell = vec![usize::MAX; (w * h) as usize];
        for (i, &(a, b)) in s.iter().enumerate() {
            for (dx, dy) in [(0, 0), (1, 0), (0, 1), (1, 1)] { cell[((b + dy) * w + a + dx) as usize] = i; }
        }
        let free: Vec<(i32, i32)> = (0..w * h).filter(|&c| cell[c as usize] == usize::MAX).map(|c| (c % w, c / w)).collect();
        let at = |x: i32, y: i32| free.iter().position(|&p| p == (x, y));
        let side = free.iter().map(|&(x, y)| std::array::from_fn(|d| {
            let (u, v) = (x + D4[d].0, y + D4[d].1);
            if u < 0 || v < 0 || u >= w || v >= h { Side::Out }
            else if cell[(v * w + u) as usize] != usize::MAX { Side::Smelter(cell[(v * w + u) as usize]) }
            else { Side::Free(at(u, v).unwrap()) }
        })).collect();
        let squares = free.iter().filter_map(|&(x, y)| Some([at(x, y)?, at(x + 1, y)?, at(x, y + 1)?, at(x + 1, y + 1)?])).collect();
        Geo { w, h, smelters: s.to_vec(), free, side, squares }
    }

    /// Does the laser of a node at free cell c reach the block of `size` at (x, y)? As in sim2: the target's
    /// edge is less than 6 tiles from the node's center.
    pub fn laser(&self, c: usize, (x, y): (i32, i32), size: i32) -> bool {
        let (a, b) = self.free[c];
        let gap = |c: i32, lo: i32| (2 * lo - c).max(c - 2 * (lo + size)).max(0);
        let (dx, dy) = (gap(2 * a + 1, x), gap(2 * b + 1, y));
        dx * dx + dy * dy < 144
    }

    pub fn draw(&self) -> Vec<String> {
        (0..self.h).rev().map(|y| (0..self.w).map(|x| match self.smelters.iter().position(|&(a, b)| (0..2).contains(&(x - a)) && (0..2).contains(&(y - b))) {
            Some(i) => (b'A' + i as u8) as char,
            None => '.',
        }).collect()).collect()
    }
}

/// Every way to put k smelters into the box, one for each class under the box's symmetries.
pub fn tilings(w: i32, h: i32, k: usize) -> Vec<Vec<(i32, i32)>> {
    fn go(w: i32, h: i32, k: usize, from: i32, used: &mut Vec<bool>, s: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if s.len() == k { out.push(s.clone()); return; }
        for c in from..w * h {
            let (x, y) = (c % w, c / w);
            if x + 1 >= w || y + 1 >= h { continue; }
            let f = [c, c + 1, c + w, c + w + 1];
            if f.iter().any(|&i| used[i as usize]) { continue; }
            f.iter().for_each(|&i| used[i as usize] = true);
            s.push((x, y));
            go(w, h, k, c + 1, used, s, out);
            s.pop();
            f.iter().for_each(|&i| used[i as usize] = false);
        }
    }
    let mut out = vec![];
    go(w, h, k, 0, &mut vec![false; (w * h) as usize], &mut vec![], &mut out);
    out.retain(|s| {
        (1..if w == h { 8 } else { 4 }).all(|t| {
            let mut v: Vec<(i32, i32)> = s.iter().map(|&(x, y)| {
                let x = if t & 1 == 1 { w - 2 - x } else { x };
                let y = if t & 2 == 2 { h - 2 - y } else { y };
                if t & 4 == 4 { (y, x) } else { (x, y) }
            }).collect();
            v.sort_by_key(|p| (p.1, p.0));
            let key = |v: &[(i32, i32)]| v.iter().map(|p| (p.1, p.0)).collect::<Vec<_>>();
            key(s) <= key(&v)
        })
    });
    out
}
