//! All ways to put k 2x2 smelters into a w x h box, up to mirroring and turning.
#[derive(Clone, Debug)]
pub struct Tiling {
    pub w: i32,
    pub h: i32,
    pub smelters: Vec<(i32, i32)>,
    pub cells: Vec<(i32, i32)>,
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum At {
    Outside,
    Smelter(usize),
    Cell(usize),
}
impl Tiling {
    pub fn at(&self, x: i32, y: i32) -> At {
        if x < 0 || y < 0 || x >= self.w || y >= self.h {
            return At::Outside;
        }
        if let Some(s) = self.smelters.iter().position(|&(a, b)| (a..a + 2).contains(&x) && (b..b + 2).contains(&y)) {
            return At::Smelter(s);
        }
        At::Cell(self.cells.iter().position(|&c| c == (x, y)).unwrap())
    }
}
fn images(w: i32, h: i32, s: &[(i32, i32)]) -> Vec<Vec<(i32, i32)>> {
    let mut out = vec![];
    for turn in 0..if w == h { 2 } else { 1 } {
        for fx in 0..2 {
            for fy in 0..2 {
                let mut v: Vec<_> = s.iter().map(|&(x, y)| {
                    let (x, y) = if turn == 1 { (y, x) } else { (x, y) };
                    (if fx == 1 { w - 2 - x } else { x }, if fy == 1 { h - 2 - y } else { y })
                }).collect();
                v.sort();
                out.push(v);
            }
        }
    }
    out
}
pub fn all(w: i32, h: i32, k: usize) -> Vec<Tiling> {
    fn go(w: i32, h: i32, k: usize, from: i32, used: &mut Vec<bool>, s: &mut Vec<(i32, i32)>, out: &mut Vec<Vec<(i32, i32)>>) {
        if s.len() == k {
            return out.push(s.clone());
        }
        for p in from..w * h {
            let (x, y) = (p / h, p % h);
            if x + 2 > w || y + 2 > h {
                continue;
            }
            let c = [(x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)].map(|(a, b)| (a * h + b) as usize);
            if c.iter().any(|&i| used[i]) {
                continue;
            }
            c.iter().for_each(|&i| used[i] = true);
            s.push((x, y));
            go(w, h, k, p + 1, used, s, out);
            s.pop();
            c.iter().for_each(|&i| used[i] = false);
        }
    }
    let mut found = vec![];
    go(w, h, k, 0, &mut vec![false; (w * h) as usize], &mut vec![], &mut found);
    found.into_iter().filter(|s| images(w, h, s).iter().all(|i| s <= i)).map(|s| {
        let mut cells = vec![];
        for x in 0..w {
            for y in 0..h {
                if !s.iter().any(|&(a, b)| (a..a + 2).contains(&x) && (b..b + 2).contains(&y)) {
                    cells.push((x, y));
                }
            }
        }
        Tiling { w, h, smelters: s, cells }
    }).collect()
}
