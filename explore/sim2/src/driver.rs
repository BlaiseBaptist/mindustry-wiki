//! The mass driver's angles and the flight of its bolts, in the game's own approximations
//! (arc.math.Mathf, Angles; BulletComp and MassDriverBolt).

/// World units; the bolt's position is absolute there, so rounding could depend on where a print is
/// built. Compare.java builds at tile 45,45.
pub const BASE: i32 = 45;
pub const RANGE: f32 = 440.0;
const PI: f32 = 3.1415927;
const RAD_DEG: f32 = 180.0 / PI;
const DEG_RAD: f32 = PI / 180.0;

pub(crate) fn sine(i: i32) -> f32 {
    let i = i & 16383;
    match i {
        0 | 8192 => 0.0,
        4096 => 1.0,
        12288 => -1.0,
        _ => (((i as f32 + 0.5) / 16384.0 * (PI * 2.0)) as f64).sin() as f32,
    }
}
fn sin_deg(a: f32) -> f32 {
    sine((a * (16384.0 / 360.0)) as i32)
}
fn cos_deg(a: f32) -> f32 {
    sine(((a + 90.0) * (16384.0 / 360.0)) as i32)
}
fn atn(i: f64) -> f32 {
    let n = i.abs();
    let c = (n - 1.0) / (n + 1.0);
    let c2 = c * c;
    let (c3, c5) = (c * c2, c * c2 * c2);
    let (c7, c9) = (c5 * c2, c5 * c2 * c2);
    let c11 = c9 * c2;
    let r = std::f64::consts::PI * 0.25
        + (0.99997726 * c - 0.33262347 * c3 + 0.19354346 * c5 - 0.11643287 * c7 + 0.05265332 * c9 - 0.0117212 * c11);
    r.copysign(i) as f32
}
fn atan2(x: f32, y: f32) -> f32 {
    if x == 0.0 {
        return if y > 0.0 { PI / 2.0 } else if y < 0.0 { -PI / 2.0 } else { 0.0 };
    }
    let n = (y / x) as f64;
    if x > 0.0 { atn(n) } else if y >= 0.0 { atn(n) + PI } else { atn(n) - PI }
}
/// `Angles.angle`
pub fn angle(from: (f32, f32), to: (f32, f32)) -> f32 {
    let a = atan2(to.0 - from.0, to.1 - from.1) * RAD_DEG;
    if a < 0.0 { a + 360.0 } else { a }
}
fn wrap(f: f32) -> f32 {
    ((f % 360.0) + 360.0) % 360.0
}
fn apart(a: f32, b: f32) -> f32 {
    let (a, b) = (wrap(a), wrap(b));
    let (p, q) = (a - b, b - a);
    (if p < 0.0 { p + 360.0 } else { p }).min(if q < 0.0 { q + 360.0 } else { q })
}
/// `Angles.near`
pub fn near(a: f32, b: f32, range: f32) -> bool {
    apart(a, b) < range
}
/// `Angles.moveToward`
pub fn toward(from: f32, to: f32, speed: f32) -> f32 {
    if apart(from, to).abs() < speed {
        return to;
    }
    let (a, b) = (wrap(from), wrap(to));
    if (a > b) == (360.0 - (a - b).abs() > (a - b).abs()) { a - speed } else { a + speed }
}
pub fn dst(a: (f32, f32), b: (f32, f32)) -> f32 {
    let (x, y) = (a.0 - b.0, a.1 - b.1);
    ((x * x + y * y) as f64).sqrt() as f32
}

/// Ticks from the shot until the bolt arrives, or `None` if it expires first.
pub fn flight(from: (f32, f32), to: (f32, f32), pace: f32) -> Option<i64> {
    let (speed, life) = (5.5 * pace, 200f32 / pace);
    let a = angle(from, to);
    let mut p = (from.0 + 7.0 * cos_deg(a), from.1 + 7.0 * sin_deg(a));
    // vel.trns: rotate (speed, 0) with the radian table
    let r = a * DEG_RAD;
    let index = 16384.0 / (PI * 2.0);
    let v = (speed * sine(((r + PI / 2.0) * index) as i32), speed * sine((r * index) as i32));
    let base = dst(from, to);
    for t in (0..200).take_while(|&t| (t as f32) < life) {
        if t > 0 {
            p = (p.0 + v.0, p.1 + v.1);
        }
        if dst(p, from) > base && near(angle(p, to), angle(to, from), 2.0) {
            return Some(t);
        }
        let (d1, d2) = (dst(p, from), dst(p, to));
        if (d1 + d2 - base).abs() < 4.0 && d2 <= 7.0 {
            return Some(t);
        }
    }
    None
}
/// Ticks until the shooter leaves the receiver's queue: `Time.run(min(200, dst / 5.5))`.
pub fn leaves(from: (f32, f32), to: (f32, f32), pace: f32) -> i64 {
    let mut delay = (dst(from, to) / (5.5 * pace)).min(200.0 / pace);
    let mut t = 0;
    loop {
        t += 1;
        delay -= 1.0;
        if delay <= 0.0 {
            return t;
        }
    }
}
