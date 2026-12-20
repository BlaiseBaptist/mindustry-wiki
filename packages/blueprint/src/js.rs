//! JS-compatibility helpers. Every function here reproduces what V8 (node 24) computes,
//! bit for bit where it matters: use these instead of the Rust std equivalents when porting.
//!
//! - `Math.round` → [`round`] (not `f64::round`, which rounds halves away from zero).
//! - `Math.max(...xs)` / `Math.min(...xs)` → [`max_of`] / [`min_of`] (-Infinity / Infinity when empty,
//!   NaN-propagating); two arguments → [`max2`] / [`min2`].
//! - `Math.hypot`, `Math.exp`, `Math.tanh` → [`hypot`], [`exp`], [`tanh`]: V8 uses its own
//!   algorithms (fdlibm ports, Kahan-summed hypot); Rust's std versions differ in the last bit on
//!   ~10–35% of inputs, enough to flip a comparison or a sort. The node binary the fixtures were
//!   recorded with (arm64 macOS) was compiled with FP contraction, so its fdlibm code fuses
//!   `a * b + c` into FMAs; [`exp`] and [`expm1`] use `mul_add` in exactly those places. Verified
//!   bit-exact against node 24 on 300,000 random inputs each (`tests/v8_math.txt` keeps a sample).
//! - `Math.pow` → `f64::powf` matched V8 on every value we tested, but prefer [`pow`] so a later
//!   difference can be fixed in one place.
//! - `x.toFixed(d)` → [`to_fixed`]; `String(x)`, template literals, `+x.toFixed(2)` printed →
//!   [`num_str`] (and `num_str(to_fixed_num(x, 2))` for `+x.toFixed(2)`).
//! - `x | 0` → [`to_int32`]; `x >>> 0` → [`to_uint32`]; `Math.imul` → `i32::wrapping_mul`.
//! - `Math.floor(a / b)` on integers → [`floor_div`] (Rust `/` truncates toward zero).
//! - `arr.sort((a, b) => expr)` → [`sort_by`] with the same numeric comparator. It is a stable
//!   merge sort that treats a NaN result as 0 like V8 and never panics; Rust's `slice::sort_by`
//!   may panic on an inconsistent order (e.g. a comparator that yields NaN). For a consistent
//!   comparator every stable sort gives the same order as V8's TimSort.
//! - default `Array.prototype.sort()` on strings → [`sort_strings`] (UTF-16 order; equals byte
//!   order for our ASCII names). Never `sort_unstable*`.

use indexmap::IndexMap;

/// `Math.round`: nearest integer, halves toward +Infinity. Exact for every input
/// (e.g. `round(0.49999999999999994) == 0`, `round(-0.5) == -0`).
pub fn round(x: f64) -> f64 {
    if !x.is_finite() {
        return x;
    }
    let c = x.ceil();
    if c - 0.5 > x {
        c - 1.0
    } else {
        c
    }
}

/// `Math.sign` for numbers: NaN → NaN, ±0 → ±0, otherwise ±1.
pub fn sign(x: f64) -> f64 {
    if x.is_nan() || x == 0.0 {
        x
    } else if x > 0.0 {
        1.0
    } else {
        -1.0
    }
}

/// `Math.max(a, b)`: NaN if either is NaN; +0 beats -0.
pub fn max2(a: f64, b: f64) -> f64 {
    if a.is_nan() || b.is_nan() {
        return f64::NAN;
    }
    if a == b {
        // Only zeros differ here: max(-0, 0) is 0.
        return if a.is_sign_negative() { b } else { a };
    }
    if a > b {
        a
    } else {
        b
    }
}

/// `Math.min(a, b)`: NaN if either is NaN; -0 beats +0.
pub fn min2(a: f64, b: f64) -> f64 {
    if a.is_nan() || b.is_nan() {
        return f64::NAN;
    }
    if a == b {
        return if a.is_sign_negative() { a } else { b };
    }
    if a < b {
        a
    } else {
        b
    }
}

/// `Math.max(...xs)`: -Infinity for no values.
pub fn max_of<I: IntoIterator<Item = f64>>(xs: I) -> f64 {
    xs.into_iter().fold(f64::NEG_INFINITY, max2)
}

/// `Math.min(...xs)`: Infinity for no values.
pub fn min_of<I: IntoIterator<Item = f64>>(xs: I) -> f64 {
    xs.into_iter().fold(f64::INFINITY, min2)
}

/// `sum(xs)` = `xs.reduce((a, b) => a + b, 0)`: left to right from 0.
pub fn sum<I: IntoIterator<Item = f64>>(xs: I) -> f64 {
    xs.into_iter().fold(0.0, |a, b| a + b)
}

/// `x | 0` (ToInt32).
pub fn to_int32(x: f64) -> i32 {
    to_uint32(x) as i32
}

/// `x >>> 0` (ToUint32).
pub fn to_uint32(x: f64) -> u32 {
    if !x.is_finite() {
        return 0;
    }
    let t = x.trunc();
    let m = t.rem_euclid(4294967296.0);
    m as u32
}

/// `Math.floor(a / b)` for integers (b != 0).
pub fn floor_div(a: i32, b: i32) -> i32 {
    let q = a / b;
    if (a % b != 0) && ((a < 0) != (b < 0)) {
        q - 1
    } else {
        q
    }
}

/// `Math.floor((size - 1) / 2)`: offset from a building's origin tile to its lower-left corner.
pub fn lo(size: i32) -> i32 {
    floor_div(size - 1, 2)
}

/// `` `${x},${y}` ``: the cell key the JS uses in its Maps and Sets.
pub fn key(x: i32, y: i32) -> String {
    format!("{x},{y}")
}

/// Default `Array.prototype.sort()` on strings (UTF-16 code unit order), stable.
pub fn sort_strings(v: &mut [String]) {
    v.sort_by(|a, b| a.encode_utf16().cmp(b.encode_utf16()));
}

/// `arr.sort(cmp)` with a JS comparator returning a number (`> 0` puts `b` first; NaN counts as
/// 0). Stable.
pub fn sort_by<T: Clone, F: FnMut(&T, &T) -> f64>(v: &mut [T], mut cmp: F) {
    if v.len() < 2 {
        return;
    }
    let mut buf: Vec<T> = v.to_vec();
    merge_sort(v, &mut buf, &mut cmp);
}

fn merge_sort<T: Clone, F: FnMut(&T, &T) -> f64>(v: &mut [T], buf: &mut [T], cmp: &mut F) {
    let n = v.len();
    if n <= 1 {
        return;
    }
    let mid = n / 2;
    merge_sort(&mut v[..mid], &mut buf[..mid], cmp);
    merge_sort(&mut v[mid..], &mut buf[mid..], cmp);
    buf[..n].clone_from_slice(v);
    let (mut i, mut j, mut k) = (0, mid, 0);
    while i < mid && j < n {
        // Take the right element only if it must come strictly before the left one.
        if cmp(&buf[i], &buf[j]) > 0.0 {
            v[k] = buf[j].clone();
            j += 1;
        } else {
            v[k] = buf[i].clone();
            i += 1;
        }
        k += 1;
    }
    while i < mid {
        v[k] = buf[i].clone();
        i += 1;
        k += 1;
    }
    while j < n {
        v[k] = buf[j].clone();
        j += 1;
        k += 1;
    }
}

/// `Number.prototype.toString()` / `String(x)` / template literal interpolation.
pub fn num_str(x: f64) -> String {
    if x.is_nan() {
        return "NaN".into();
    }
    if x == 0.0 {
        return "0".into();
    }
    if x.is_infinite() {
        return if x > 0.0 { "Infinity".into() } else { "-Infinity".into() };
    }
    let neg = x < 0.0;
    // Rust's `{:e}` prints the shortest round-trip digits, as JS does.
    let e = format!("{:e}", x.abs());
    let (mant, exp) = e.split_once('e').unwrap();
    let digits: String = mant.chars().filter(|c| *c != '.').collect();
    let k = digits.len() as i32;
    let n = exp.parse::<i32>().unwrap() + 1; // decimal point position
    let mut s = String::new();
    if neg {
        s.push('-');
    }
    if k <= n && n <= 21 {
        s.push_str(&digits);
        for _ in 0..(n - k) {
            s.push('0');
        }
    } else if 0 < n && n <= 21 {
        s.push_str(&digits[..n as usize]);
        s.push('.');
        s.push_str(&digits[n as usize..]);
    } else if -6 < n && n <= 0 {
        s.push_str("0.");
        for _ in 0..(-n) {
            s.push('0');
        }
        s.push_str(&digits);
    } else {
        s.push_str(&digits[..1]);
        if k > 1 {
            s.push('.');
            s.push_str(&digits[1..]);
        }
        s.push('e');
        s.push(if n > 0 { '+' } else { '-' });
        s.push_str(&(n - 1).abs().to_string());
    }
    s
}

/// `x.toFixed(digits)` (0 <= digits <= 100): exact decimal value of the double, ties rounded up
/// (away from zero), as the spec requires. Rust's `{:.N}` rounds ties to even instead.
pub fn to_fixed(x: f64, digits: usize) -> String {
    if x.is_nan() {
        return "NaN".into();
    }
    if x.abs() >= 1e21 {
        return num_str(x);
    }
    let neg = x < 0.0; // -0 prints as "0.00"
                       // 1100 fractional digits is exact for any double.
    let exact = format!("{:.1100}", x.abs());
    let (int_part, frac) = exact.split_once('.').unwrap();
    let mut ds: Vec<u8> = int_part
        .bytes()
        .chain(frac.bytes().take(digits))
        .map(|b| b - b'0')
        .collect();
    let round_up = frac.as_bytes()[digits] >= b'5';
    if round_up {
        let mut i = ds.len();
        loop {
            if i == 0 {
                ds.insert(0, 1);
                break;
            }
            i -= 1;
            if ds[i] == 9 {
                ds[i] = 0;
            } else {
                ds[i] += 1;
                break;
            }
        }
    }
    let int_len = ds.len() - digits;
    let mut s = String::new();
    if neg {
        // JS keeps the sign for any negative input, even one that rounds to zero ("-0.00").
        s.push('-');
    }
    for d in &ds[..int_len] {
        s.push((b'0' + d) as char);
    }
    if digits > 0 {
        s.push('.');
        for d in &ds[int_len..] {
            s.push((b'0' + d) as char);
        }
    }
    s
}

/// `+x.toFixed(digits)`: the number that string parses to.
pub fn to_fixed_num(x: f64, digits: usize) -> f64 {
    to_fixed(x, digits).parse().unwrap_or(f64::NAN)
}

/// `Math.hypot(...xs)` exactly as V8 computes it: normalize by the largest magnitude, Kahan-sum
/// the squares, `sqrt(sum) * max`.
pub fn hypot(xs: &[f64]) -> f64 {
    let mut max = 0f64;
    let mut nan = false;
    for &x in xs {
        if x.is_nan() {
            nan = true;
        } else if x.abs() > max {
            max = x.abs();
        }
    }
    if max == f64::INFINITY {
        return f64::INFINITY;
    }
    if nan {
        return f64::NAN;
    }
    if max == 0.0 {
        return 0.0;
    }
    let (mut sum, mut comp) = (0f64, 0f64);
    for &x in xs {
        let n = x.abs() / max;
        let summand = n * n - comp;
        let pre = sum + summand;
        comp = (pre - sum) - summand;
        sum = pre;
    }
    sum.sqrt() * max
}

/// Two-argument [`hypot`].
pub fn hypot2(x: f64, y: f64) -> f64 {
    hypot(&[x, y])
}

/// `Math.pow`.
pub fn pow(x: f64, y: f64) -> f64 {
    x.powf(y)
}

fn hi_word(x: f64) -> u32 {
    (x.to_bits() >> 32) as u32
}
fn lo_word(x: f64) -> u32 {
    x.to_bits() as u32
}
fn with_hi(x: f64, hi: u32) -> f64 {
    f64::from_bits(((hi as u64) << 32) | (x.to_bits() & 0xffff_ffff))
}
/// 2^k for -1022 <= k <= 1023.
fn two_pow(k: i32) -> f64 {
    f64::from_bits(((0x3ff + k) as u64) << 52)
}

/// (fdlibm's constants are kept digit for digit.)
#[allow(clippy::excessive_precision, clippy::approx_constant)]
/// `Math.exp` as V8 computes it (fdlibm `__ieee754_exp`, `exp(1) == E`, FMA-contracted).
pub fn exp(x: f64) -> f64 {
    const HALF: [f64; 2] = [0.5, -0.5];
    const O_THRESHOLD: f64 = 7.09782712893383973096e+02;
    const U_THRESHOLD: f64 = -7.45133219101941108420e+02;
    const LN2_HI: [f64; 2] = [6.93147180369123816490e-01, -6.93147180369123816490e-01];
    const LN2_LO: [f64; 2] = [1.90821492927058770002e-10, -1.90821492927058770002e-10];
    const INVLN2: f64 = 1.44269504088896338700e+00;
    const P1: f64 = 1.66666666666666019037e-01;
    const P2: f64 = -2.77777777770155933842e-03;
    const P3: f64 = 6.61375632143793436117e-05;
    const P4: f64 = -1.65339022054652515390e-06;
    const P5: f64 = 4.13813679705723846039e-08;
    const TWOM1000: f64 = 9.33263618503218878990e-302;

    let mut hx = hi_word(x);
    let xsb = ((hx >> 31) & 1) as usize;
    hx &= 0x7fff_ffff;
    if hx >= 0x4086_2E42 {
        if hx >= 0x7ff0_0000 {
            if ((hx & 0xfffff) | lo_word(x)) != 0 {
                return x + x;
            }
            return if xsb == 0 { x } else { 0.0 };
        }
        if x > O_THRESHOLD {
            return f64::INFINITY;
        }
        if x < U_THRESHOLD {
            return 0.0;
        }
    }
    let (mut x, mut hi, mut lo, mut k) = (x, 0.0, 0.0, 0i32);
    if hx > 0x3fd6_2e42 {
        if hx < 0x3FF0_A2B2 {
            // V8 special-cases exp(1) to return Math.E exactly.
            if x == 1.0 {
                return std::f64::consts::E;
            }
            hi = x - LN2_HI[xsb];
            lo = LN2_LO[xsb];
            k = 1 - xsb as i32 - xsb as i32;
        } else {
            k = INVLN2.mul_add(x, HALF[xsb]) as i32;
            let t = k as f64;
            hi = (-t).mul_add(LN2_HI[0], x);
            lo = t * LN2_LO[0];
        }
        x = hi - lo;
    } else if hx < 0x3e30_0000 {
        return 1.0 + x;
    }
    let t = x * x;
    let c = (-t).mul_add(t.mul_add(t.mul_add(t.mul_add(t.mul_add(P5, P4), P3), P2), P1), x);
    if k == 0 {
        return 1.0 - ((x * c) / (c - 2.0) - x);
    }
    let y = 1.0 - ((lo - (x * c) / (2.0 - c)) - hi);
    if k >= -1021 {
        if k == 1024 {
            return y * 2.0 * two_pow(1023);
        }
        y * two_pow(k)
    } else {
        y * two_pow(k + 1000) * TWOM1000
    }
}

/// (fdlibm's constants are kept digit for digit.)
#[allow(clippy::excessive_precision, clippy::approx_constant)]
/// `expm1` as V8's fdlibm port computes it (FMA-contracted; used by [`tanh`]).
pub fn expm1(x0: f64) -> f64 {
    const O_THRESHOLD: f64 = 7.09782712893383973096e+02;
    const LN2_HI: f64 = 6.93147180369123816490e-01;
    const LN2_LO: f64 = 1.90821492927058770002e-10;
    const INVLN2: f64 = 1.44269504088896338700e+00;
    const Q1: f64 = -3.33333333333331316428e-02;
    const Q2: f64 = 1.58730158725481460165e-03;
    const Q3: f64 = -7.93650757867487942473e-05;
    const Q4: f64 = 4.00821782732936239552e-06;
    const Q5: f64 = -2.01099218183624371326e-07;

    let x = x0;
    let mut hx = hi_word(x);
    let neg = hx & 0x8000_0000 != 0;
    hx &= 0x7fff_ffff;
    if hx >= 0x4043_687A {
        if hx >= 0x4086_2E42 {
            if hx >= 0x7ff0_0000 {
                if ((hx & 0xfffff) | lo_word(x)) != 0 {
                    return x + x;
                }
                return if !neg { x } else { -1.0 };
            }
            if x > O_THRESHOLD {
                return f64::INFINITY;
            }
        }
        if neg {
            return -1.0;
        }
    }
    let (mut x, mut k, mut c) = (x0, 0i32, 0.0f64);
    if hx > 0x3fd6_2e42 {
        let (hi, lo);
        if hx < 0x3FF0_A2B2 {
            if !neg {
                hi = x - LN2_HI;
                lo = LN2_LO;
                k = 1;
            } else {
                hi = x + LN2_HI;
                lo = -LN2_LO;
                k = -1;
            }
        } else {
            k = INVLN2.mul_add(x, if !neg { 0.5 } else { -0.5 }) as i32;
            let t = k as f64;
            hi = (-t).mul_add(LN2_HI, x);
            lo = t * LN2_LO;
        }
        x = hi - lo;
        c = (hi - x) - lo;
    } else if hx < 0x3c90_0000 {
        return x;
    }
    let hfx = 0.5 * x;
    let hxs = x * hfx;
    let r1 = hxs.mul_add(
        hxs.mul_add(hxs.mul_add(hxs.mul_add(hxs.mul_add(Q5, Q4), Q3), Q2), Q1),
        1.0,
    );
    let t = (-r1).mul_add(hfx, 3.0);
    let mut e = hxs * ((r1 - t) / (-x).mul_add(t, 6.0));
    if k == 0 {
        return x - x.mul_add(e, -hxs);
    }
    e = x.mul_add(e - c, -c);
    e -= hxs;
    if k == -1 {
        return 0.5f64.mul_add(x - e, -0.5);
    }
    if k == 1 {
        return if x < -0.25 {
            -2.0 * (e - (x + 0.5))
        } else {
            2.0f64.mul_add(x - e, 1.0)
        };
    }
    if k <= -2 || k > 56 {
        let mut y = 1.0 - (e - x);
        y = if k == 1024 {
            y * 2.0 * two_pow(1023)
        } else {
            with_hi(y, hi_word(y).wrapping_add((k << 20) as u32))
        };
        return y - 1.0;
    }
    if k < 20 {
        let t = f64::from_bits(((0x3ff0_0000u32 - (0x20_0000u32 >> k)) as u64) << 32); // 1 - 2^-k
        let y = t - (e - x);
        with_hi(y, hi_word(y).wrapping_add((k << 20) as u32))
    } else {
        let t = f64::from_bits((((0x3ff - k) as u32) as u64) << 52); // 2^-k
        let mut y = x - (e + t);
        y += 1.0;
        with_hi(y, hi_word(y).wrapping_add((k << 20) as u32))
    }
}

/// `Math.tanh` as V8 computes it (fdlibm `tanh` via [`expm1`]).
pub fn tanh(x: f64) -> f64 {
    let jx = hi_word(x) as i32;
    let ix = jx & 0x7fff_ffff;
    if ix >= 0x7ff0_0000 {
        return if jx >= 0 { 1.0 / x + 1.0 } else { 1.0 / x - 1.0 };
    }
    let z;
    if ix < 0x4036_0000 {
        if ix < 0x3e30_0000 {
            return x;
        }
        if ix >= 0x3ff0_0000 {
            let t = expm1(2.0 * x.abs());
            z = 1.0 - 2.0 / (t + 2.0);
        } else {
            let t = expm1(-2.0 * x.abs());
            z = -t / (t + 2.0);
        }
    } else {
        z = 1.0;
    }
    if jx >= 0 {
        z
    } else {
        -z
    }
}

/// The seeded PRNG of hubAnnealPack (`mulberry32`), bit-exact.
#[derive(Clone, Debug)]
pub struct Mulberry32 {
    a: i32,
}

impl Mulberry32 {
    /// `mulberry32(seed)`: the JS takes `seed >>> 0`.
    pub fn new(seed: f64) -> Self {
        Mulberry32 {
            a: to_uint32(seed) as i32,
        }
    }
    /// One call of the returned closure: a float in [0, 1).
    #[allow(clippy::should_implement_trait)]
    pub fn next(&mut self) -> f64 {
        self.a = self.a.wrapping_add(0x6D2B79F5);
        let a = self.a;
        let mut t = (a ^ ((a as u32) >> 15) as i32).wrapping_mul(1 | a);
        t = t.wrapping_add((t ^ ((t as u32) >> 7) as i32).wrapping_mul(61 | t)) ^ t;
        ((t ^ ((t as u32) >> 14) as i32) as u32) as f64 / 4294967296.0
    }
}

/// JS truthiness for the optional values our types use. Remember `[]` and `{}` are truthy in JS:
/// `Some(vec![])` is truthy, only `None` is not.
pub trait Truthy {
    fn truthy(&self) -> bool;
}
impl Truthy for bool {
    fn truthy(&self) -> bool {
        *self
    }
}
impl Truthy for f64 {
    fn truthy(&self) -> bool {
        *self != 0.0 && !self.is_nan()
    }
}
impl Truthy for i32 {
    fn truthy(&self) -> bool {
        *self != 0
    }
}
impl Truthy for String {
    fn truthy(&self) -> bool {
        !self.is_empty()
    }
}
impl Truthy for str {
    fn truthy(&self) -> bool {
        !self.is_empty()
    }
}
impl<T> Truthy for Vec<T> {
    fn truthy(&self) -> bool {
        true
    }
}
impl<K, V> Truthy for IndexMap<K, V> {
    fn truthy(&self) -> bool {
        true
    }
}
impl<T: Truthy> Truthy for Option<T> {
    fn truthy(&self) -> bool {
        self.as_ref().is_some_and(|v| v.truthy())
    }
}
impl<T: Truthy + ?Sized> Truthy for &T {
    fn truthy(&self) -> bool {
        (**self).truthy()
    }
}

/// `Object.values(rates).reduce(+)` etc. helper: values of a resource map in key order.
pub fn values(m: &IndexMap<String, f64>) -> impl Iterator<Item = f64> + '_ {
    m.values().copied()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn h(s: &str) -> f64 {
        f64::from_bits(u64::from_str_radix(s, 16).unwrap())
    }

    #[test]
    fn rounding_and_strings() {
        assert_eq!(round(0.49999999999999994), 0.0);
        assert_eq!(round(2.5), 3.0);
        assert_eq!(round(-2.5), -2.0);
        assert!(round(-0.4).is_sign_negative());
        assert_eq!(num_str(3.0), "3");
        assert_eq!(num_str(0.1 + 0.2), "0.30000000000000004");
        assert_eq!(num_str(1e21), "1e+21");
        assert_eq!(num_str(123456789012345680000.0), "123456789012345680000");
        assert_eq!(num_str(1e-7), "1e-7");
        assert_eq!(num_str(0.000001), "0.000001");
        assert_eq!(num_str(-1.5), "-1.5");
        assert_eq!(num_str(f64::INFINITY), "Infinity");
        assert_eq!(to_fixed(0.125, 2), "0.13");
        assert_eq!(to_fixed(1.005, 2), "1.00");
        assert_eq!(to_fixed(2.675, 2), "2.67");
        assert_eq!(to_fixed(9.995, 2), "9.99");
        assert_eq!(to_fixed(99.996, 2), "100.00");
        assert_eq!(to_fixed(-0.0, 2), "0.00");
        assert_eq!(to_fixed(-0.001, 2), "-0.00");
        assert_eq!(to_fixed(10.0, 0), "10");
        assert_eq!(num_str(to_fixed_num(13.3333333, 2)), "13.33");
        assert_eq!(num_str(to_fixed_num(20.0, 2)), "20");
        assert_eq!(to_int32(4294967297.5), 1);
        assert_eq!(to_uint32(-1.0), 4294967295);
        assert_eq!(floor_div(-3, 2), -2);
        assert_eq!(lo(3), 1);
        assert_eq!(max_of([]), f64::NEG_INFINITY);
        assert_eq!(min_of([]), f64::INFINITY);
        assert!(max2(-0.0, 0.0).is_sign_positive());
    }

    #[test]
    fn js_sort_is_stable_and_nan_safe() {
        let mut v = vec![(3, 'a'), (1, 'b'), (3, 'c'), (2, 'd'), (1, 'e')];
        sort_by(&mut v, |a, b| (a.0 - b.0) as f64);
        assert_eq!(v, vec![(1, 'b'), (1, 'e'), (2, 'd'), (3, 'a'), (3, 'c')]);
        let mut w = vec![1.0, f64::NAN, 0.5];
        sort_by(&mut w, |a, b| a - b);
        assert_eq!(w.len(), 3);
    }

    #[test]
    fn mulberry_matches_js() {
        // node: r = mulberry32(1337); [r(), r(), r()]
        let mut r = Mulberry32::new(1337.0);
        let got: Vec<f64> = (0..3).map(|_| r.next()).collect();
        assert_eq!(got, vec![0.1844118325971067, 0.18998925131745636, 0.8104719922412187]);
    }

    /// Values recorded from node 24 (`Math.exp`, `Math.tanh`, `Math.hypot`); each is one where
    /// Rust's std differs in the last bit.
    #[test]
    fn transcendental_matches_v8() {
        for line in include_str!("../tests/v8_math.txt").lines() {
            let v: Vec<&str> = line.split(' ').collect();
            let (a, b) = (h(v[1]), h(v[2]));
            let want = h(v[3]);
            let got = match v[0] {
                "exp" => exp(a),
                "tanh" => tanh(a),
                "hypot" => hypot2(a, b),
                "pow" => pow(a, b),
                _ => unreachable!(),
            };
            assert_eq!(got.to_bits(), want.to_bits(), "{line}");
        }
    }
}
