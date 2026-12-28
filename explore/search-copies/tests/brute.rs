//! A second program for the same questions, written without looking anything up in the first: scores are plain
//! fractions over one denominator in u128, winners come from trying every (c, k), certainty from trying every value of
//! every open area.
use copies::{decide::Decider, limit, table::*};

/// c * a * 6^(c-1) * 5^(n-c): the score times 5^(n-1).
fn score(n: u32, c: u32, total: u64) -> u128 {
    total as u128 * 6u128.pow(c - 1) * 5u128.pow(n - c)
}

/// (score, copies, total cost, k) of the winner; areas[k-1] is Some((area, cost)).
fn best(areas: &[Option<(u64, u64)>], want: u32, exact: bool) -> Option<(u128, u32, u64, u32)> {
    let mut all = vec![];
    for c in 1..=want {
        for (i, a) in areas.iter().enumerate() {
            let k = i as u32 + 1;
            if let Some((a, cost)) = a {
                if if exact { c * k == want } else { c * k >= want } {
                    all.push((score(want, c, c as u64 * a), c, c as u64 * cost, k));
                }
            }
        }
    }
    all.into_iter().min()
}

struct Random(u64);
impl Random {
    fn below(&mut self, n: u64) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (self.0 >> 11) % n
    }
}

fn table(low: &[Option<u64>], known: &[Option<(u64, u64)>]) -> Table {
    Table {
        low: std::iter::once(None).chain(low.iter().copied()).collect(),
        known: std::iter::once(None).chain(known.iter().map(|p| p.map(|(area, cost)| Known { area, cost, note: String::new() }))).collect(),
    }
}

#[test]
fn random_tables_against_every_value() {
    let mut r = Random(88172645463325252);
    let (mut open, mut sure, mut several) = (0, 0, 0);
    for round in 0..6000 {
        let n = 2 + r.below(5) as usize;
        let exact = round % 5 == 4;
        let (mut low, mut known) = (vec![], vec![]);
        for k in 1..=n as u64 {
            // From nearly free to dear, not always rising, so that copies win often.
            let base = 4 * k + r.below(3 * k + 6);
            let l = if r.below(12) == 0 { None } else { Some(base) };
            low.push(l);
            known.push(l.filter(|_| r.below(5) > 0).map(|l| (l + r.below(3) * r.below(3), 50 * k + r.below(4))));
        }
        let t = table(&low, &known);
        let d = Decider::new(&t, 14, exact);
        for want in 1..=14u32 {
            let naive = best(&known, want, exact);
            let v = d.verdict(want as usize);
            assert_eq!(naive.is_some(), v.is_some());
            let (Some(b), Some(v)) = (naive, v) else { continue };
            assert_eq!((b.1 as usize, b.2), (v.copies, v.cost), "{low:?} {known:?} {want}");
            assert_eq!(b.0, score(want, v.copies as u32, v.copies as u64 * v.area));
            several += (v.copies > 1) as u32;
            // Every open area takes every value from its limit to the known one; without a known
            // print, the limit, a little more, or no print at all.
            let choices: Vec<Vec<Option<(u64, u64)>>> = (0..n).map(|i| match (low[i], known[i]) {
                (None, _) => vec![None],
                (Some(l), Some((a, c))) => (l..=a).map(|x| Some((x, c))).collect(),
                (Some(l), None) => vec![Some((l, 0)), Some((l + 1, 0)), None],
            }).collect();
            let (mut same_copies, mut same_score) = (true, true);
            let mut at = vec![0; n];
            'all: loop {
                let areas: Vec<_> = (0..n).map(|i| choices[i][at[i]]).collect();
                let w = best(&areas, want, exact).unwrap();
                same_copies &= w.1 == b.1;
                same_score &= w.0 == b.0;
                for i in 0..n {
                    at[i] += 1;
                    if at[i] < choices[i].len() { continue 'all }
                    at[i] = 0;
                }
                break;
            }
            assert_eq!(same_copies, v.certain, "{low:?} {known:?} {want} {v:?}");
            assert_eq!(same_score && same_copies, v.settled, "{low:?} {known:?} {want} {v:?}");
            if v.certain { sure += 1 } else { open += 1 }
            // One area at a time: exactly the values up to the named one change the number of copies to d.
            for q in &v.rivals {
                for &k in &q.sizes {
                    for x in [q.tiles, q.tiles + 1] {
                        let beats = (score(want, q.copies as u32, q.copies as u64 * x), q.copies as u32) < (b.0, b.1);
                        assert_eq!(beats, x == q.tiles);
                    }
                    assert!(low[k - 1].unwrap() <= q.tiles);
                }
            }
            // One print of at most sure(K) tiles wins against all; one more tile can lose.
            if want > 1 && !exact {
                let s = d.sure(want as usize);
                for x in [s, s.saturating_add(1)] {
                    if x > 10_000 { continue }
                    let mut areas: Vec<Option<(u64, u64)>> = low.iter().map(|l| l.map(|l| (l, 0))).collect();
                    areas.resize(want as usize - 1, None);
                    areas.push(Some((x, 0)));
                    let one = best(&areas, want, false).unwrap().1 == 1;
                    assert_eq!(one, x == s, "{low:?} {want} {s}");
                }
            }
        }
    }
    assert!(open > 1000 && sure > 1000 && several > 1000, "{open} {sure} {several}");
}

#[test]
fn the_committed_table() {
    let text = std::fs::read_to_string(concat!(env!("CARGO_MANIFEST_DIR"), "/table.txt")).unwrap();
    let t = Table::read(&text).unwrap();
    let d = Decider::new(&t, 40, false);
    let known: Vec<_> = t.known[1..=40].iter().map(|p| p.as_ref().map(|p| (p.area, p.cost))).collect();
    for want in 1..=40 {
        let b = best(&known, want, false).unwrap();
        let v = d.verdict(want as usize).unwrap();
        assert_eq!((b.1 as usize, b.2), (v.copies, v.cost));
        assert_eq!(b.0, score(want, b.1, b.1 as u64 * v.area));
    }
}

/// Every way to split the smelters over prints of any sizes.
fn split(areas: &[Option<(u64, u64)>], left: u32, largest: usize, c: u32, total: u64, out: &mut Vec<(u32, u64)>) {
    if left == 0 {
        return out.push((c, total));
    }
    if c == 13 { return }
    for k in 1..=largest {
        if let Some((a, _)) = areas[k - 1] {
            split(areas, left.saturating_sub(k as u32), k, c + 1, total + a, out);
        }
    }
}

#[test]
fn different_sizes() {
    let mut r = Random(1234567);
    for _ in 0..200 {
        let n = 2 + r.below(5) as usize;
        let known: Vec<_> = (1..=n as u64).map(|k| (k == 1 || r.below(5) > 0).then(|| (4 * k + r.below(3 * k + 6), 0))).collect();
        let low: Vec<_> = known.iter().map(|p| p.map(|p| p.0)).collect();
        let t = table(&low, &known);
        let got = Decider::new(&t, 12, false).mixed(12);
        for want in 1..=12u32 {
            let mut all = vec![];
            split(&known, want, n, 0, 0, &mut all);
            let b = all.iter().map(|&(c, t)| (score(13, c, t), c)).min().unwrap();
            let g = got[want as usize].as_ref().unwrap();
            assert_eq!(b, (score(13, g.0 as u32, g.1), g.0 as u32), "{known:?} {want}");
            assert_eq!(g.2.iter().map(|&k| known[k - 1].unwrap().0).sum::<u64>(), g.1);
            assert!(g.2.iter().sum::<usize>() >= want as usize && g.2.len() == g.0);
        }
    }
}

#[test]
fn limits_by_trying_every_box() {
    for k in (1..200u64).chain((200..3400).step_by(97)).chain(3370..3390) {
        let ports = k.div_ceil(20) + k.div_ceil(10) + 1;
        // 4.6722 k - 1.27240882, in units of 1e-8, and the count of model/Floor.bend.
        let fits = |a: u64| a as i64 * 100_000_000 >= 467_220_000 * k as i64 - 127_240_882 && a >= 4 * k + ports + (k + 1).div_ceil(14);
        let mut least: Option<u64> = None;
        for w in 2..=128u64 {
            for h in 2..=128u64 {
                let edge = (0..w * h).filter(|i| i % w == 0 || i % w == w - 1 || i / w == 0 || i / w == h - 1);
                if (w / 2) * (h / 2) >= k && fits(w * h) && least.is_none_or(|l| w * h < l) && edge.count() as u64 >= ports {
                    least = Some(w * h);
                }
            }
        }
        assert_eq!(limit::formula(k).map(|f| f.0), least, "k = {k}");
    }
}

#[test]
fn scores_as_text() {
    let p = copies::Powers::up_to(40);
    assert_eq!(p.show((1, 8)), "8");
    assert_eq!(p.show((2, 100)), "120");
    assert_eq!(p.show((3, 105)), "151.2");
    assert_eq!(p.show((4, 180)), "311.04");
    assert_eq!(p.show((7, 1)), "2.9859.."); // 2.985984
}
