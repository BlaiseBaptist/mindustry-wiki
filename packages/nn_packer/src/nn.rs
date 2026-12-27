//! Compact two-head Neural Network (20 -> 32 -> 16 -> 2) for floorplan placement & critic scoring.
//! Zero external dependencies; compiles to native & wasm32-unknown-unknown.

pub const IN_DIM: usize = 20;
pub const H1_DIM: usize = 32;
pub const H2_DIM: usize = 16;
pub const OUT_DIM: usize = 2;

/// Rollouts and annealing revisit the same features even at different
/// coordinates. Keep a bounded cache for one pack and one set of weights.
pub(crate) struct ScoreCache<'a> {
    net: &'a PolicyValueNet,
    entries: Vec<Option<Score>>,
}

#[derive(Clone, Copy)]
struct Score {
    key: [u32; IN_DIM],
    heads: (f32, f32),
}

impl<'a> ScoreCache<'a> {
    const INDEX_BITS: u32 = 12;

    pub(crate) fn new(net: &'a PolicyValueNet) -> Self {
        Self { net, entries: Vec::new() }
    }

    fn forward(&mut self, x: &[f32; IN_DIM]) -> (f32, f32) {
        let key = x.map(f32::to_bits);
        let hash = key.iter().fold(0u32, |h, &k| {
            (h.rotate_left(5) ^ k).wrapping_mul(0x9e37_79b9)
        });
        if self.entries.is_empty() {
            self.entries.resize(1 << Self::INDEX_BITS, None);
        }
        let slot = &mut self.entries[(hash >> (32 - Self::INDEX_BITS)) as usize];
        if let Some(s) = slot {
            if s.key == key {
                return s.heads;
            }
        }
        let heads = self.net.forward(x);
        *slot = Some(Score { key, heads });
        heads
    }

    pub(crate) fn policy(&mut self, x: &[f32; IN_DIM]) -> f32 {
        self.forward(x).0
    }

    pub(crate) fn value(&mut self, x: &[f32; IN_DIM]) -> f32 {
        self.forward(x).1
    }
}

#[derive(Clone)]
pub struct PolicyValueNet {
    pub w1: [f32; H1_DIM * IN_DIM],
    pub b1: [f32; H1_DIM],
    pub w2: [f32; H2_DIM * H1_DIM],
    pub b2: [f32; H2_DIM],
    pub w3: [f32; OUT_DIM * H2_DIM],
    pub b3: [f32; OUT_DIM],
}

impl PolicyValueNet {
    /// Default pre-trained / domain-initialized network weights.
    /// Can be further fine-tuned via evolutionary / self-play training (`--train`).
    pub fn default_net() -> Self {
        let mut net = Self {
            w1: [0.0; H1_DIM * IN_DIM],
            b1: [0.0; H1_DIM],
            w2: [0.0; H2_DIM * H1_DIM],
            b2: [0.0; H2_DIM],
            w3: [0.0; OUT_DIM * H2_DIM],
            b3: [0.0; OUT_DIM],
        };
        // Structured initialization encoding strong floorplanning priors across hidden units:
        // Features:
        //  0: d_area_norm (new_area - cur_area) / total_machine_area
        //  1: aspect_imbalance |w - h| / max(w, h)
        //  2: fill_ratio (sum s^2 / new_area)
        //  3: hub_gap1_cov (min(2, hub_gap1 / need_slots))
        //  4: hub_gap0_ratio (hub_gap0 / s)
        //  5: same_gap1_cov (min(2, same_gap1 / need_slots))
        //  6: same_gap0_ratio (same_gap0 / s)
        //  7: other_gap1_ratio
        //  8: other_gap0_ratio
        //  9: dist_to_hub_norm (dist / 15)
        // 10: interm_hub_touch (+1 if interm & hub_gap0>0, -0.5 if interm & hub_gap0==0)
        // 11: final_hub_penalty (-2 if final & hub_gap0>0, +0.3 if safe)
        // 12: shared_pocket_score (number of 1x1 unloader pockets touching BOTH hub and >=2 machines!)
        // 13: perim_growth (d_perimeter / (4*s))
        // 14: interior_compactness (1 if candidate fits inside current bbox!)
        // 15: free_hub_faces_ratio (remaining free hub faces / needed)
        // 16: corner_alignment (1 if aligns with an existing block edge)
        // 17: output_escape_faces (free faces of candidate / (4*s))
        // 18: multi_hub_balance (balance of load across hubs)
        // 19: block_size_norm (s / 3.0)

        // Deterministic PRNG for small symmetry-breaking weights
        let mut rng: u64 = 0x9E3779B97F4A7C15;
        let mut next_f = || -> f32 {
            rng ^= rng << 13;
            rng ^= rng >> 7;
            rng ^= rng << 17;
            ((rng & 0xFFFF) as f32 / 65535.0 - 0.5) * 0.18
        };
        for v in net.w1.iter_mut() { *v = next_f(); }
        for v in net.w2.iter_mut() { *v = next_f(); }
        for v in net.w3.iter_mut() { *v = next_f(); }

        // Direct interpretable feature pathways in units 0..15 -> h2 0..15 -> policy/value
        let policy_priors: [(usize, f32); 18] = [
            (0, -1.65),  // strongly minimize d_area
            (1, -0.55),  // prefer square-ish aspect ratio
            (2,  1.25),  // maximize fill ratio
            (3,  1.35),  // strong hub gap=1 coverage for unloaders
            (4,  0.30),  // hub gap=0 (modulated by interm/final)
            (5,  0.75),  // same-stage gap=1 daisy-chain
            (6, -0.35),  // slight penalty for same-stage gap=0 unless needed
            (7,  0.15),  // other-stage gap=1
            (8,  0.25),  // other-stage gap=0 packs tightly!
            (9, -0.65),  // keep close to hub
            (10, 1.40),  // HUGE bonus for intermediate touching hub directly (0-belt dump!)
            (11, 1.80),  // avoid final touching hub
            (12, 1.50),  // HUGE bonus for shared 1x1 unloader pockets (1 unloader feeds 2+ machines!)
            (13, -0.85), // minimize perimeter growth
            (14, 1.45),  // HUGE bonus for placing inside current bbox (zero area increase!)
            (15, 0.70),  // preserve free hub faces for raw inlets
            (16, 0.50),  // align with existing edges
            (17, 0.55),  // keep free output faces
        ];

        for (idx, &(feat, weight)) in policy_priors.iter().enumerate() {
            let h1 = idx % H1_DIM;
            let h2 = idx % H2_DIM;
            net.w1[h1 * IN_DIM + feat] += weight.signum() * 0.9;
            net.w2[h2 * H1_DIM + h1] += 0.85;
            net.w3[0 * H2_DIM + h2] += weight;
            // Value head predicts negative routed area overhead (higher = more compact)
            net.w3[1 * H2_DIM + h2] += weight * 0.7;
        }
        // Extra nonlinear interaction units in h1[18..32]
        // Unit 18: high fill + inside bbox + hub_gap1
        net.w1[18 * IN_DIM + 2] = 0.8;
        net.w1[18 * IN_DIM + 14] = 0.9;
        net.w1[18 * IN_DIM + 3] = 0.7;
        net.w2[0 * H1_DIM + 18] = 0.9;
        // Unit 19: shared pocket + tight d_area
        net.w1[19 * IN_DIM + 12] = 1.1;
        net.w1[19 * IN_DIM + 0] = -0.9;
        net.w2[1 * H1_DIM + 19] = 0.9;
        // Unit 20: interm direct hub touch + tight d_area
        net.w1[20 * IN_DIM + 10] = 1.2;
        net.w1[20 * IN_DIM + 15] = 0.7;
        net.w2[2 * H1_DIM + 20] = 0.9;

        net
    }

    #[inline]
    pub fn forward(&self, x: &[f32; IN_DIM]) -> (f32, f32) {
        let mut h1 = [0.0f32; H1_DIM];
        for i in 0..H1_DIM {
            let mut z = self.b1[i];
            let off = i * IN_DIM;
            for j in 0..IN_DIM {
                z += self.w1[off + j] * x[j];
            }
            h1[i] = z.tanh();
        }
        let mut h2 = [0.0f32; H2_DIM];
        for i in 0..H2_DIM {
            let mut z = self.b2[i];
            let off = i * H1_DIM;
            for j in 0..H1_DIM {
                z += self.w2[off + j] * h1[j];
            }
            h2[i] = z.tanh();
        }
        let mut o0 = self.b3[0];
        let mut o1 = self.b3[1];
        for j in 0..H2_DIM {
            o0 += self.w3[j] * h2[j];
            o1 += self.w3[H2_DIM + j] * h2[j];
        }
        (o0, o1)
    }

    #[inline]
    pub fn policy(&self, x: &[f32; IN_DIM]) -> f32 {
        self.forward(x).0
    }

    #[inline]
    pub fn value(&self, x: &[f32; IN_DIM]) -> f32 {
        self.forward(x).1
    }

    /// Perturb weights by Gaussian-like noise for evolutionary / self-play training.
    pub fn perturbed(&self, sigma: f32, seed: u64) -> Self {
        let mut out = self.clone();
        let mut s = seed ^ 0xA0761D6478BD642F;
        let mut randn = || -> f32 {
            // Irwin-Hall approximation to N(0,1)
            let mut sum = 0.0f32;
            for _ in 0..4 {
                s ^= s << 13;
                s ^= s >> 7;
                s ^= s << 17;
                sum += (s & 0xFFFF) as f32 / 65535.0;
            }
            (sum - 2.0) * 1.73205
        };
        for v in out.w1.iter_mut() { *v += randn() * sigma; }
        for v in out.b1.iter_mut() { *v += randn() * sigma * 0.5; }
        for v in out.w2.iter_mut() { *v += randn() * sigma; }
        for v in out.b2.iter_mut() { *v += randn() * sigma * 0.5; }
        for v in out.w3.iter_mut() { *v += randn() * sigma; }
        for v in out.b3.iter_mut() { *v += randn() * sigma * 0.5; }
        out
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cached_heads_match_inference_through_evictions() {
        let net = PolicyValueNet::default_net();
        let mut cache = ScoreCache::new(&net);
        for i in 0..20_000 {
            let x = std::array::from_fn(|j| (i % (25 + j)) as f32 / (j + 1) as f32);
            let (policy, value) = net.forward(&x);
            assert_eq!(policy.to_bits(), cache.policy(&x).to_bits());
            assert_eq!(value.to_bits(), cache.value(&x).to_bits());
        }
    }
}
