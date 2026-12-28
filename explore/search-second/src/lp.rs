//! Is there x >= 0 with A x = b (some rows with <=)? Dense simplex, first phase only. "No" is only
//! answered with a Farkas certificate checked against the original rows.
pub struct Lp {
    pub n: usize,
    /// Row: coefficients (column, value), right side >= 0, whether it is an upper bound.
    pub rows: Vec<(Vec<(usize, f64)>, f64, bool)>,
}
impl Lp {
    pub fn infeasible(&self) -> bool {
        let m = self.rows.len();
        let slacks = self.rows.iter().filter(|r| r.2).count();
        let (n0, w) = (self.n + slacks, self.n + slacks + m + 1);
        // Columns: x, slacks, artificials, right side. Upper-bound rows start with their slack in the basis.
        let mut t = vec![0f64; (m + 1) * w];
        let mut basis = vec![0; m];
        let mut sl = self.n;
        for (i, (r, b, upper)) in self.rows.iter().enumerate() {
            for &(j, v) in r {
                t[i * w + j] += v;
            }
            t[i * w + n0 + i] = 1.0;
            t[i * w + w - 1] = *b;
            if *upper {
                t[i * w + sl] = 1.0;
                basis[i] = sl;
                sl += 1;
            } else {
                basis[i] = n0 + i;
            }
        }
        // Objective row: minus the sum of the rows with a basic artificial.
        for j in 0..w {
            if j >= n0 && j < w - 1 {
                t[m * w + j] = if basis[j - n0] == j { 0.0 } else { 1.0 };
            } else {
                t[m * w + j] = -(0..m).filter(|&i| basis[i] >= n0).map(|i| t[i * w + j]).sum::<f64>();
            }
        }
        for step in 0..20 * (m + n0) + 200 {
            let obj = &t[m * w..m * w + n0];
            let col = if step < 4 * (m + 20) {
                let (j, v) = obj.iter().enumerate().fold((0, 0.0), |a, (j, &v)| if v < a.1 { (j, v) } else { a });
                (v < -1e-9).then_some(j)
            } else {
                obj.iter().position(|&v| v < -1e-9)
            };
            let Some(col) = col else { break };
            let mut best: Option<(usize, f64)> = None;
            for i in 0..m {
                let a = t[i * w + col];
                if a > 1e-9 {
                    let q = t[i * w + w - 1] / a;
                    if best.map_or(true, |(r, p)| q < p - 1e-12 || q < p + 1e-12 && basis[i] < basis[r]) {
                        best = Some((i, q));
                    }
                }
            }
            let Some((r, _)) = best else { return false };
            let p = t[r * w + col];
            t[r * w..(r + 1) * w].iter_mut().for_each(|v| *v /= p);
            let row = t[r * w..(r + 1) * w].to_vec();
            for i in 0..=m {
                let f = t[i * w + col];
                if i != r && f != 0.0 {
                    t[i * w..(i + 1) * w].iter_mut().zip(&row).for_each(|(v, r)| *v -= f * r);
                }
            }
            basis[r] = col;
        }
        if -t[m * w + w - 1] < 1e-6 {
            return false;
        }
        // Prices: y_i = 1 - reduced cost of artificial i.
        let y: Vec<f64> = (0..m).map(|i| 1.0 - t[m * w + n0 + i]).collect();
        let mut cost = vec![0f64; self.n];
        let mut gain = 0.0;
        for (y, (r, b, upper)) in y.iter().zip(&self.rows) {
            if *upper && *y > 1e-7 {
                return false;
            }
            gain += y * b;
            r.iter().for_each(|&(j, v)| cost[j] += y * v);
        }
        gain > 1e-4 && cost.iter().all(|&c| c < 1e-7)
    }
}
