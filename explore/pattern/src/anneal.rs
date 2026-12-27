//! Simulated annealing over all layouts in a W x H box with k smelters.
//! The energy counts static violations of the port rules; a layout with none
//! is then run in the simulator until its state repeats.
use crate::layout::*;
use crate::sim::Timing;

pub struct Rng(pub u64);
impl Rng {
    pub fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }
    pub fn below(&mut self, n: u64) -> u64 {
        self.next() % n.max(1)
    }
    pub fn unit(&mut self) -> f64 {
        (self.next() >> 11) as f64 / (1u64 << 53) as f64
    }
}

/// Codes: 0 empty, 1..=4 conveyor E N W S, 5..=8 titanium, 9 node, 10 smelter origin, 11 smelter part.
#[derive(Clone)]
pub struct Grid {
    pub w: i32,
    pub h: i32,
    pub c: Vec<u8>,
}

impl Grid {
    pub fn to_layout(&self) -> Layout {
        let mut l = Layout::new(self.w, self.h);
        for y in 0..self.h {
            for x in 0..self.w {
                let v = self.c[(y * self.w + x) as usize];
                match v {
                    1..=4 => l.set(x, y, T::Belt { rot: v - 1, ti: false }),
                    5..=8 => l.set(x, y, T::Belt { rot: v - 5, ti: true }),
                    9 => l.set(x, y, T::Node),
                    _ => {}
                }
            }
        }
        for y in 0..self.h {
            for x in 0..self.w {
                if self.c[(y * self.w + x) as usize] == 10 {
                    l.add_smelter(x, y);
                }
            }
        }
        l.auto_inlets();
        l.auto_power();
        l
    }
    fn clear_smelter_at(&mut self, x: i32, y: i32) {
        // Find the origin covering (x, y) and clear its four tiles.
        for oy in [y - 1, y] {
            for ox in [x - 1, x] {
                if ox >= 0 && oy >= 0 && ox < self.w && oy < self.h && self.c[(oy * self.w + ox) as usize] == 10 {
                    if ox <= x && x <= ox + 1 && oy <= y && y <= oy + 1 {
                        for dy in 0..2 {
                            for dx in 0..2 {
                                self.c[((oy + dy) * self.w + ox + dx) as usize] = 0;
                            }
                        }
                        return;
                    }
                }
            }
        }
    }
    fn put(&mut self, x: i32, y: i32, v: u8) {
        let i = (y * self.w + x) as usize;
        if self.c[i] >= 10 {
            self.clear_smelter_at(x, y);
        }
        self.c[i] = v;
    }
    fn put_smelter(&mut self, x: i32, y: i32) {
        for dy in 0..2 {
            for dx in 0..2 {
                self.put(x + dx, y + dy, 0);
            }
        }
        for dy in 0..2 {
            for dx in 0..2 {
                self.c[((y + dy) * self.w + x + dx) as usize] = 11;
            }
        }
        self.c[(y * self.w + x) as usize] = 10;
    }
    pub fn count(&self) -> usize {
        self.c.iter().filter(|&&v| v == 10).count()
    }
}

pub fn energy(g: &Grid, k: usize) -> (f64, Layout) {
    let l = g.to_layout();
    let c = l.check();
    let n = g.count() as f64;
    let kk = k as f64;
    let mut e = 6.0 * (n - kk).abs();
    e += 1.0 * c.dead as f64 + 2.0 * c.contaminated as f64 + 2.0 * c.unfed as f64 + 2.0 * c.no_out as f64 + 1.5 * c.unpowered as f64;
    // Mild pressure toward cheap prints.
    e += 0.0005 * l.cost() as f64;
    (e, l)
}

pub fn violations_only(l: &Layout, k: usize) -> bool {
    l.smelters.len() == k && l.check().violations() == 0
}

/// Returns a running layout if one is found.
pub fn search(w: i32, h: i32, k: usize, iters: u64, seed: u64, restarts: u64) -> Option<Layout> {
    let mut rng = Rng(seed | 1);
    let mut tried = std::collections::HashSet::new();
    for _ in 0..restarts {
        let mut g = Grid { w, h, c: vec![0; (w * h) as usize] };
        // Random start: k smelters where they fit.
        for _ in 0..k * 4 {
            if g.count() >= k {
                break;
            }
            let (x, y) = (rng.below((w - 1) as u64) as i32, rng.below((h - 1) as u64) as i32);
            let free = (0..2).all(|dy| (0..2).all(|dx| g.c[((y + dy) * w + x + dx) as usize] == 0));
            if free {
                g.put_smelter(x, y);
            }
        }
        let (mut e, _) = energy(&g, k);
        let t0 = 2.0f64;
        for it in 0..iters {
            let temp = t0 * (1.0 - it as f64 / iters as f64) + 0.02;
            let mut g2 = g.clone();
            let moves = 1 + rng.below(2);
            for _ in 0..moves {
                let r = rng.below(100);
                let (x, y) = (rng.below(w as u64) as i32, rng.below(h as u64) as i32);
                if r < 55 {
                    let v = 1 + rng.below(4) as u8 + if rng.below(5) == 0 { 4 } else { 0 };
                    g2.put(x, y, v);
                } else if r < 67 {
                    g2.put(x, y, 0);
                } else if r < 75 {
                    g2.put(x, y, 9);
                } else if r < 90 {
                    if x < w - 1 && y < h - 1 {
                        g2.put_smelter(x, y);
                    }
                } else {
                    let i = (y * w + x) as usize;
                    if g2.c[i] >= 10 {
                        g2.clear_smelter_at(x, y);
                    }
                }
            }
            let (e2, l2) = energy(&g2, k);
            if e2 <= e || rng.unit() < ((e - e2) / temp).exp() {
                g = g2;
                e = e2;
                if violations_only(&l2, k) && tried.insert(g.c.clone()) {
                    let v = verify(&l2, Timing::Nominal, 0, 400_000);
                    if v.ok {
                        let v1 = verify(&l2, Timing::Nominal, 1, 400_000);
                        if v1.ok {
                            return Some(l2);
                        }
                    }
                }
            }
        }
    }
    None
}

/// A strip cell of h x p repeated m times along x. Smelters stay inside the cell.
pub fn tile_cell(cell: &Grid, m: i32) -> Grid {
    let (h, p) = (cell.h, cell.w);
    let mut g = Grid { w: p * m, h, c: vec![0; (p * m * h) as usize] };
    for r in 0..m {
        for y in 0..h {
            for x in 0..p {
                g.c[(y * p * m + r * p + x) as usize] = cell.c[(y * p + x) as usize];
            }
        }
    }
    g
}

/// Annealing over a periodic cell: the energy is that of m copies side by side.
pub fn search_periodic(h: i32, p: i32, s: usize, m: i32, iters: u64, seed: u64, restarts: u64) -> Option<Grid> {
    let mut rng = Rng(seed | 1);
    let k = s * m as usize;
    let mut tried = std::collections::HashSet::new();
    for _ in 0..restarts {
        let mut g = Grid { w: p, h, c: vec![0; (p * h) as usize] };
        for _ in 0..s * 6 {
            if g.count() >= s {
                break;
            }
            let (x, y) = (rng.below((p - 1) as u64) as i32, rng.below((h - 1) as u64) as i32);
            if (0..2).all(|dy| (0..2).all(|dx| g.c[((y + dy) * p + x + dx) as usize] == 0)) {
                g.put_smelter(x, y);
            }
        }
        let (mut e, _) = energy(&tile_cell(&g, m), k);
        for it in 0..iters {
            let temp = 2.0 * (1.0 - it as f64 / iters as f64) + 0.02;
            let mut g2 = g.clone();
            for _ in 0..1 + rng.below(2) {
                let r = rng.below(100);
                let (x, y) = (rng.below(p as u64) as i32, rng.below(h as u64) as i32);
                if r < 55 {
                    let v = 1 + rng.below(4) as u8 + if rng.below(5) == 0 { 4 } else { 0 };
                    g2.put(x, y, v);
                } else if r < 67 {
                    g2.put(x, y, 0);
                } else if r < 75 {
                    g2.put(x, y, 9);
                } else if r < 90 {
                    if x < p - 1 && y < h - 1 {
                        g2.put_smelter(x, y);
                    }
                } else if g2.c[(y * p + x) as usize] >= 10 {
                    g2.clear_smelter_at(x, y);
                }
            }
            let (e2, l2) = energy(&tile_cell(&g2, m), k);
            if e2 <= e || rng.unit() < ((e - e2) / temp).exp() {
                g = g2;
                e = e2;
                if violations_only(&l2, k) && tried.insert(g.c.clone()) {
                    if verify(&l2, Timing::Nominal, 0, 400_000).ok && verify(&l2, Timing::Nominal, 1, 400_000).ok {
                        return Some(g);
                    }
                }
            }
        }
    }
    None
}
