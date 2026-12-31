import Base
import ./Arith.bend as A
import ./AutoSpot.bend as Sp
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# What is used of the speeds of the two belts: how long an item takes from the
# start and from the middle, and where one that blocks an entry can be.
# w: the first place where an item leaves room at the side.
def Gear(+o: U32, +g: U32, +s: U32, +w: U32, +mid: U32, +v: Nat, +quick: Bool) -> Data:
  M.Both(Fe.Belt(o, g, s, v, Sp.apart(quick), Sp.whole(quick)),
    M.Both(Dr.Near(o, mid, Nat.mul(1n+Sp.half(quick), v)),
      M.Both(T.Le(Nat.add(Nat.mul(Sp.room(quick, False{}), v), T.val(g)), T.val(o)), T.Le(Nat.add(Nat.mul(Sp.room(quick, True{}), v), T.val(w)), T.val(o)))))

# a is k times q, without rounding.
def Times(+a: U32, +k: Nat, +v: Nat) -> Data:
  M.Both(T.Le(T.val(a), Nat.mul(k, v)), T.Le(Nat.mul(k, v), T.val(a)))

def sum_is(+a: U32, +b: U32, +c: U32, +k: Nat, +j: Nat, +v: Nat, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), x: Times(a, k, v), y: Times(b, j, v)) -> Times(c, Nat.add(k, j), v):
  (+xh, +xl) = x
  (+yh, +yl) = y
  (Fe.once_is(a, b, c, v, k, j, e, ta, tb, xh, yh),
    (%Equal.sym(Nat, Nat.mul(Nat.add(k, j), v), Nat.add(Nat.mul(k, v), Nat.mul(j, v)), A.add_mul(k, j, v)) : T.Le(_, T.val(c))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}], [Nat.mul(k, v), Nat.mul(j, v), T.val(c), T.val(a), T.val(b)],
        (xl, (yl, (Fe.once_low(a, b, c, e, ta, tb), Unit{}))), {==})))

def self_is(+q: U32) -> Times(q, 1n, T.val(q)):
  (A.le_of_eq(T.val(q), Nat.mul(1n, T.val(q)), Equal.sym(Nat, Nat.mul(1n, T.val(q)), T.val(q), A.one_mul(T.val(q)))), A.le_of_eq(Nat.mul(1n, T.val(q)), T.val(q), A.one_mul(T.val(q))))

# a + mid covers the belt.
def near_is(+o: U32, +mid: U32, +a: U32, +c: U32, +k: Nat, +v: Nat, +e: {(mid + a : U32) == c : U32}, +tm: M.No(T.tall32(mid)), +ta: M.No(T.tall32(a)), +oc: T.Below(o, c), x: Times(a, k, v)) -> Dr.Near(o, mid, Nat.mul(k, v)):
  (+xh, +xl) = x
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{2n}}], [T.val(o), T.val(mid), Nat.mul(k, v), T.val(c), T.val(a)],
    (T.le_val(o, c, oc), ((%e : T.Le(T.val(_), Nat.add(T.val(mid), T.val(a)))
      T.add_most(mid, a, tm, ta)), (xh, Unit{}))), {==})

# a and g fit on the belt.
def short_is(+o: U32, +g: U32, +a: U32, +c: U32, +k: Nat, +v: Nat, +e: {(a + g : U32) == c : U32}, +tg: M.No(T.tall32(g)), +ta: M.No(T.tall32(a)), +co: T.Below(c, o), x: Times(a, k, v)) -> T.Le(Nat.add(Nat.mul(k, v), T.val(g)), T.val(o)):
  (+xh, +xl) = x
  T.lin(T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{0n}}, [T.Claim{T.V{2n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{0n}}], [T.val(o), T.val(g), Nat.mul(k, v), T.val(c), T.val(a)],
    (xl, (Fe.once_low(a, g, c, e, ta, tg), (T.le_val(c, o, co), Unit{}))), {==})

def quick_go(+q: U32, +a2: U32, +a3: U32, +a4: U32, +a7: U32, +g: U32, +w: U32, +o: U32, +mid: U32, +s: U32, +c1: U32, +c2: U32, +c3: U32,
  +e2: {(q + q : U32) == a2 : U32}, +e3: {(a2 + q : U32) == a3 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e7: {(a4 + a3 : U32) == a7 : U32}, +f1: {(mid + a7 : U32) == c1 : U32}, +f2: {(a7 + g : U32) == c2 : U32}, +f3: {(a3 + w : U32) == c3 : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t3: M.No(T.tall32(a3)), +t4: M.No(T.tall32(a4)), +t7: M.No(T.tall32(a7)), +tg: M.No(T.tall32(g)), +tw: M.No(T.tall32(w)), +tm: M.No(T.tall32(mid)),
  +h1: T.Below(o, c1), +h2: T.Below(c2, o), +h3: T.Below(c3, o), +belt: Fe.Belt(o, g, s, T.val(q), 5n, 12n)) -> Gear(o, g, s, w, mid, T.val(q), True{}):
  +v = {T.val(q) : Nat}
  +x1 = {self_is(q) : Times(q, 1n, v)}
  +x2 = {sum_is(q, q, a2, 1n, 1n, v, e2, tq, tq, x1, x1) : Times(a2, 2n, v)}
  +x3 = {sum_is(a2, q, a3, 2n, 1n, v, e3, t2, tq, x2, x1) : Times(a3, 3n, v)}
  +x4 = {sum_is(a2, a2, a4, 2n, 2n, v, e4, t2, t2, x2, x2) : Times(a4, 4n, v)}
  +x7 = {sum_is(a4, a3, a7, 4n, 3n, v, e7, t4, t3, x4, x3) : Times(a7, 7n, v)}
  (belt, (near_is(o, mid, a7, c1, 7n, v, f1, tm, t7, h1, x7), (short_is(o, g, a7, c2, 7n, v, f2, tg, t7, h2, x7), short_is(o, w, a3, c3, 3n, v, f3, tw, t3, h3, x3))))

def slow_go(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a12: U32, +a14: U32, +a15: U32, +a16: U32, +a17: U32, +g: U32, +w: U32, +o: U32, +mid: U32, +s: U32, +c1: U32, +c2: U32, +c3: U32,
  +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e12: {(a8 + a4 : U32) == a12 : U32}, +e14: {(a12 + a2 : U32) == a14 : U32}, +e15: {(a14 + q : U32) == a15 : U32},
  +e16: {(a8 + a8 : U32) == a16 : U32}, +e17: {(a16 + q : U32) == a17 : U32}, +f1: {(mid + a15 : U32) == c1 : U32}, +f2: {(a17 + g : U32) == c2 : U32}, +f3: {(a8 + w : U32) == c3 : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t12: M.No(T.tall32(a12)), +t14: M.No(T.tall32(a14)), +t15: M.No(T.tall32(a15)), +t16: M.No(T.tall32(a16)), +t17: M.No(T.tall32(a17)),
  +tg: M.No(T.tall32(g)), +tw: M.No(T.tall32(w)), +tm: M.No(T.tall32(mid)), +h1: T.Below(o, c1), +h2: T.Below(c2, o), +h3: T.Below(c3, o), +belt: Fe.Belt(o, g, s, T.val(q), 12n, 28n)) -> Gear(o, g, s, w, mid, T.val(q), False{}):
  +v = {T.val(q) : Nat}
  +x1 = {self_is(q) : Times(q, 1n, v)}
  +x2 = {sum_is(q, q, a2, 1n, 1n, v, e2, tq, tq, x1, x1) : Times(a2, 2n, v)}
  +x4 = {sum_is(a2, a2, a4, 2n, 2n, v, e4, t2, t2, x2, x2) : Times(a4, 4n, v)}
  +x8 = {sum_is(a4, a4, a8, 4n, 4n, v, e8, t4, t4, x4, x4) : Times(a8, 8n, v)}
  +x12 = {sum_is(a8, a4, a12, 8n, 4n, v, e12, t8, t4, x8, x4) : Times(a12, 12n, v)}
  +x14 = {sum_is(a12, a2, a14, 12n, 2n, v, e14, t12, t2, x12, x2) : Times(a14, 14n, v)}
  +x15 = {sum_is(a14, q, a15, 14n, 1n, v, e15, t14, tq, x14, x1) : Times(a15, 15n, v)}
  +x16 = {sum_is(a8, a8, a16, 8n, 8n, v, e16, t8, t8, x8, x8) : Times(a16, 16n, v)}
  +x17 = {sum_is(a16, q, a17, 16n, 1n, v, e17, t16, tq, x16, x1) : Times(a17, 17n, v)}
  (belt, (near_is(o, mid, a15, c1, 15n, v, f1, tm, t15, h1, x15), (short_is(o, g, a17, c2, 17n, v, f2, tg, t17, h2, x17), short_is(o, w, a8, c3, 8n, v, f3, tw, t8, h3, x8))))

def side_room() -> U32:
  375809633

def quick_gear() -> Gear(M.one(), M.gap(), 43003360, side_room(), M.middle(), T.val(43003328), True{}):
  quick_go(43003328, 86006656, 129009984, 172013312, 301023296, M.gap(), side_room(), M.one(), M.middle(), 43003360, 569458752, 515771664, 504819617, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, Fe.quick_belt())

def slow_gear() -> Gear(M.one(), M.gap(), 18790482, side_room(), M.middle(), T.val(18790450), False{}):
  slow_go(18790450, 37580900, 75161800, 150323600, 225485400, 263066300, 281856750, 300647200, 319437650, M.gap(), side_room(), M.one(), M.middle(), 18790482, 550292206, 534186018, 526133233, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, Fe.slow_belt())
