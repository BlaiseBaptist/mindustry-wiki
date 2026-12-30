import Base
import ./Arith.bend as A
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Rate.bend as R
import ./Stock.bend as St
import ./Table.bend as Tb
import ./Timing.bend as T

# What ThreeRuns.loop_is asks for and does not give itself: the speeds of the
# two kinds of belt, and that the request fits the stock of the 6x3 print.

# ---- The speeds ----
# Literals stay behind T.val: the checker would count them one by one.

def most_96() -> T.Le(96n, T.val(96)):
  {==}

# x + k <= y if x + z <= y and k <= z.
def under_sum(+x: Nat, +k: Nat, +z: Nat, +y: Nat, +kz: T.Le(k, z), +h: T.Le(Nat.add(x, z), y)) -> T.Le(Nat.add(x, k), y):
  A.le_trans(Nat.add(x, k), Nat.add(x, z), y, A.add_le_add_l(x, k, z, kz), h)

def slack(+g: U32, +v: Nat, +c: Nat, +w: U32, +tg: M.No(T.tall32(g)), +hi: T.Le(T.val((g + 96 : U32)), T.val(w)), +le: T.Le(T.val(w), Nat.mul(c, v))) ->
    T.Le(Nat.add(T.val(g), 96n), Nat.mul(c, v)):
  under_sum(T.val(g), 96n, T.val(96), Nat.mul(c, v), most_96(), A.le_trans(Nat.add(T.val(g), T.val(96)), T.val((g + 96 : U32)), Nat.mul(c, v), T.add_least(g, 96, tg, {==}),
    A.le_trans(T.val((g + 96 : U32)), T.val(w), Nat.mul(c, v), hi, le)))

def twice(+a: U32, +v: Nat, +k: Nat, +ta: M.No(T.tall32(a)), +le: T.Le(T.val(a), Nat.mul(k, v))) ->
    T.Le(T.val((a + a : U32)), Nat.mul(Nat.add(k, k), v)):
  %Equal.sym(Nat, Nat.mul(Nat.add(k, k), v), Nat.add(Nat.mul(k, v), Nat.mul(k, v)), A.add_mul(k, k, v)) : T.Le(T.val((a + a : U32)), _)
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}],
    [T.val((a + a : U32)), Nat.mul(k, v), T.val(a)], (T.add_most(a, a, ta, ta), (le, (le, Unit{}))), {==})

def once(+a: U32, +b: U32, +v: Nat, +k: Nat, +j: Nat, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +x: T.Le(T.val(a), Nat.mul(k, v)), +y: T.Le(T.val(b), Nat.mul(j, v))) ->
    T.Le(T.val((a + b : U32)), Nat.mul(Nat.add(k, j), v)):
  %Equal.sym(Nat, Nat.mul(Nat.add(k, j), v), Nat.add(Nat.mul(k, v), Nat.mul(j, v)), A.add_mul(k, j, v)) : T.Le(T.val((a + b : U32)), _)
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{2n}}],
    [T.val((a + b : U32)), Nat.mul(k, v), Nat.mul(j, v), T.val(a), T.val(b)], (T.add_most(a, b, ta, tb), (x, (y, Unit{}))), {==})

def self(+a: U32) -> T.Le(T.val(a), Nat.mul(1n, T.val(a))):
  A.le_of_eq(T.val(a), Nat.mul(1n, T.val(a)), Equal.sym(Nat, Nat.mul(1n, T.val(a)), T.val(a), A.one_mul(T.val(a))))

def step_of(+a: U32, +s: U32, +ta: M.No(T.tall32(a)), +le: T.Below((a + 32 : U32), s)) -> T.Le(Nat.add(T.val(a), 32n), T.val(s)):
  under_sum(T.val(a), 32n, T.val(32), T.val(s), T.most_32(), A.le_trans(Nat.add(T.val(a), T.val(32)), T.val((a + 32 : U32)), T.val(s), T.add_least(a, 32, ta, {==}), T.le_val((a + 32 : U32), s, le)))

# q is the step and s the speed. The sums of q are variables with their
# equations, so that no literal stands under T.val in a law's body.
def twice_is(+a: U32, +b: U32, +v: Nat, +k: Nat, +e: {(a + a : U32) == b : U32}, +ta: M.No(T.tall32(a)), +le: T.Le(T.val(a), Nat.mul(k, v))) -> T.Le(T.val(b), Nat.mul(Nat.add(k, k), v)):
  %e : T.Le(T.val(_), Nat.mul(Nat.add(k, k), v))
  twice(a, v, k, ta, le)

def once_is(+a: U32, +b: U32, +c: U32, +v: Nat, +k: Nat, +j: Nat, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +x: T.Le(T.val(a), Nat.mul(k, v)), +y: T.Le(T.val(b), Nat.mul(j, v))) ->
    T.Le(T.val(c), Nat.mul(Nat.add(k, j), v)):
  %e : T.Le(T.val(_), Nat.mul(Nat.add(k, j), v))
  once(a, b, v, k, j, ta, tb, x, y)

def Belt(+o: U32, +g: U32, +s: U32, +v: Nat, +c: Nat, +j: Nat) -> Data:
  M.Both(Dr.Speed(o, g, s, v, c), Dr.Wide(o, v, c, j))

def belt_of(+o: U32, +g: U32, +s: U32, +q: U32, +c: Nat, +j: Nat, +near: U32, +far: U32,
  +eo: {M.one() == o : U32}, +eg: {M.gap() == g : U32}, +short: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)),
  +tq: M.No(T.tall32(q)), +tg: M.No(T.tall32(g)), +st: T.Below((q + 32 : U32), s), +hn: T.Below((g + 96 : U32), near), +hf: T.Below(o, far),
  +ln: T.Le(T.val(near), Nat.mul(c, T.val(q))), +lf: T.Le(T.val(far), Nat.mul(1n+j, T.val(q))), +cj: T.Le(c, j)) -> Belt(o, g, s, T.val(q), c, j):
  (((eo, eg), ((short, cap), (step_of(q, s, tq, st), slack(g, T.val(q), c, near, tg, T.le_val((g + 96 : U32), near, hn), ln)))),
    (A.le_trans(T.val(o), T.val(far), Nat.mul(1n+j, T.val(q)), T.le_val(o, far, hf), lf), cj))

# The titanium conveyor and the belts outside: five steps cover the gap, 13 the belt.
def quick_near(+q: U32, +a2: U32, +a4: U32, +a5: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e5: {(a4 + q : U32) == a5 : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4))) -> M.Both(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a5), Nat.mul(5n, T.val(q)))):
  +x2 = {twice_is(q, a2, T.val(q), 1n, e2, tq, self(q)) : T.Le(T.val(a2), Nat.mul(2n, T.val(q)))}
  +x4 = {twice_is(a2, a4, T.val(q), 2n, e4, t2, x2) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  (x4, once_is(a4, q, a5, T.val(q), 4n, 1n, e5, t4, tq, x4, self(q)))

def quick_far(+q: U32, +a4: U32, +a5: U32, +a8: U32, +a13: U32, +e8: {(a4 + a4 : U32) == a8 : U32}, +e13: {(a8 + a5 : U32) == a13 : U32},
  +t4: M.No(T.tall32(a4)), +t5: M.No(T.tall32(a5)), +t8: M.No(T.tall32(a8)), +x4: T.Le(T.val(a4), Nat.mul(4n, T.val(q))), +x5: T.Le(T.val(a5), Nat.mul(5n, T.val(q)))) -> T.Le(T.val(a13), Nat.mul(13n, T.val(q))):
  once_is(a8, a5, a13, T.val(q), 8n, 5n, e13, t8, t5, twice_is(a4, a8, T.val(q), 4n, e8, t4, x4), x5)

# The belt behind the inverted sorter: 12 steps cover the gap, 29 the belt.
def slow_near(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a12: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e12: {(a8 + a4 : U32) == a12 : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8))) -> M.Both(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a12), Nat.mul(12n, T.val(q)))):
  +x2 = {twice_is(q, a2, T.val(q), 1n, e2, tq, self(q)) : T.Le(T.val(a2), Nat.mul(2n, T.val(q)))}
  +x4 = {twice_is(a2, a4, T.val(q), 2n, e4, t2, x2) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  (x4, once_is(a8, a4, a12, T.val(q), 8n, 4n, e12, t8, t4, twice_is(a4, a8, T.val(q), 4n, e8, t4, x4), x4))

def slow_far(+q: U32, +a4: U32, +a12: U32, +a24: U32, +a28: U32, +a29: U32, +e24: {(a12 + a12 : U32) == a24 : U32}, +e28: {(a24 + a4 : U32) == a28 : U32}, +e29: {(a28 + q : U32) == a29 : U32},
  +tq: M.No(T.tall32(q)), +t4: M.No(T.tall32(a4)), +t12: M.No(T.tall32(a12)), +t24: M.No(T.tall32(a24)), +t28: M.No(T.tall32(a28)), +x4: T.Le(T.val(a4), Nat.mul(4n, T.val(q))), +x12: T.Le(T.val(a12), Nat.mul(12n, T.val(q)))) -> T.Le(T.val(a29), Nat.mul(29n, T.val(q))):
  once_is(a28, q, a29, T.val(q), 28n, 1n, e29, t28, tq, once_is(a24, a4, a28, T.val(q), 24n, 4n, e28, t24, t4, twice_is(a12, a24, T.val(q), 12n, e24, t12, x12), x4), self(q))

def quick_go(+q: U32, +a2: U32, +a4: U32, +a5: U32, +a8: U32, +a13: U32, +o: U32, +g: U32, +s: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e5: {(a4 + q : U32) == a5 : U32},
  +e8: {(a4 + a4 : U32) == a8 : U32}, +e13: {(a8 + a5 : U32) == a13 : U32}, +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t5: M.No(T.tall32(a5)), +t8: M.No(T.tall32(a8)),
  +eo: {M.one() == o : U32}, +eg: {M.gap() == g : U32}, +short: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)), +tg: M.No(T.tall32(g)), +st: T.Below((q + 32 : U32), s),
  +hn: T.Below((g + 96 : U32), a5), +hf: T.Below(o, a13)) -> Belt(o, g, s, T.val(q), 5n, 12n):
  +x = {quick_near(q, a2, a4, a5, e2, e4, e5, tq, t2, t4) : M.Both(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a5), Nat.mul(5n, T.val(q))))}
  +x4 = {M.fst(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a5), Nat.mul(5n, T.val(q))), x) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  +x5 = {M.snd(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a5), Nat.mul(5n, T.val(q))), x) : T.Le(T.val(a5), Nat.mul(5n, T.val(q)))}
  belt_of(o, g, s, q, 5n, 12n, a5, a13, eo, eg, short, cap, tq, tg, st, hn, hf, x5, quick_far(q, a4, a5, a8, a13, e8, e13, t4, t5, t8, x4, x5), {==})

def slow_go(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a12: U32, +a24: U32, +a28: U32, +a29: U32, +o: U32, +g: U32, +s: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32},
  +e12: {(a8 + a4 : U32) == a12 : U32}, +e24: {(a12 + a12 : U32) == a24 : U32}, +e28: {(a24 + a4 : U32) == a28 : U32}, +e29: {(a28 + q : U32) == a29 : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t12: M.No(T.tall32(a12)), +t24: M.No(T.tall32(a24)), +t28: M.No(T.tall32(a28)),
  +eo: {M.one() == o : U32}, +eg: {M.gap() == g : U32}, +short: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)), +tg: M.No(T.tall32(g)), +st: T.Below((q + 32 : U32), s),
  +hn: T.Below((g + 96 : U32), a12), +hf: T.Below(o, a29)) -> Belt(o, g, s, T.val(q), 12n, 28n):
  +x = {slow_near(q, a2, a4, a8, a12, e2, e4, e8, e12, tq, t2, t4, t8) : M.Both(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a12), Nat.mul(12n, T.val(q))))}
  +x4 = {M.fst(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a12), Nat.mul(12n, T.val(q))), x) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  +x12 = {M.snd(T.Le(T.val(a4), Nat.mul(4n, T.val(q))), T.Le(T.val(a12), Nat.mul(12n, T.val(q))), x) : T.Le(T.val(a12), Nat.mul(12n, T.val(q)))}
  belt_of(o, g, s, q, 12n, 28n, a12, a29, eo, eg, short, cap, tq, tg, st, hn, hf, x12, slow_far(q, a4, a12, a24, a28, a29, e24, e28, e29, tq, t4, t12, t24, t28, x4, x12), {==})

# Seven steps and a gap fit on a belt.
def twice_low(+a: U32, +b: U32, +e: {(a + a : U32) == b : U32}, +ta: M.No(T.tall32(a))) -> T.Le(Nat.add(T.val(a), T.val(a)), T.val(b)):
  %e : T.Le(Nat.add(T.val(a), T.val(a)), T.val(_))
  T.add_least(a, a, ta, ta)

def once_low(+a: U32, +b: U32, +c: U32, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b))) -> T.Le(Nat.add(T.val(a), T.val(b)), T.val(c)):
  %e : T.Le(Nat.add(T.val(a), T.val(b)), T.val(_))
  T.add_least(a, b, ta, tb)

def seven_go(+q: Nat, +a2: Nat, +a4: Nat, +a6: Nat, +a7: Nat, +g: Nat, +w: Nat, +o: Nat, +x2: T.Le(Nat.add(q, q), a2), +x4: T.Le(Nat.add(a2, a2), a4), +x6: T.Le(Nat.add(a4, a2), a6), +x7: T.Le(Nat.add(a6, q), a7),
  +xw: T.Le(Nat.add(a7, g), w), +xo: T.Le(w, o)) -> T.Le(Nat.add(Nat.mul(7n, q), g), o):
  T.lin(T.Claim{T.Plus{T.Times{7n, T.V{0n}}, T.V{5n}}, T.V{7n}}, [T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{1n}}, T.V{2n}},
      T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}, T.Claim{T.V{6n}, T.V{7n}}],
    [q, a2, a4, a6, a7, g, w, o], (x2, (x2, (x2, (x4, (x6, (x7, (xw, (xo, Unit{})))))))), {==})

def seven_of(+q: U32, +a2: U32, +a4: U32, +a6: U32, +a7: U32, +g: U32, +w: U32, +o: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e6: {(a4 + a2 : U32) == a6 : U32}, +e7: {(a6 + q : U32) == a7 : U32}, +ew: {(a7 + g : U32) == w : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t6: M.No(T.tall32(a6)), +t7: M.No(T.tall32(a7)), +tg: M.No(T.tall32(g)), +hw: T.Below(w, o)) -> T.Le(Nat.add(Nat.mul(7n, T.val(q)), T.val(g)), T.val(o)):
  seven_go(T.val(q), T.val(a2), T.val(a4), T.val(a6), T.val(a7), T.val(g), T.val(w), T.val(o), twice_low(q, a2, e2, tq), twice_low(a2, a4, e4, t2), once_low(a4, a2, a6, e6, t4, t2), once_low(a6, q, a7, e7, t6, tq), once_low(a7, g, w, ew, t7, tg), T.le_val(w, o, hw))

def quick_seven() -> T.Le(Nat.add(Nat.mul(7n, T.val(43003328)), T.val(M.gap())), T.val(M.one())):
  seven_of(43003328, 86006656, 172013312, 258019968, 301023296, M.gap(), (301023296 + M.gap() : U32), M.one(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

# ---- The request ----
# r = n / (1 + p) a second, at most 4.5. What a tick owes, over 3 (1 + p): 2 n.

def tens(+n: Nat) -> T.Le(Nat.mul(Nat.mul(2n, n), 10n), Nat.mul(20n, n)):
  %A.mul_comm(10n, Nat.mul(2n, n)) : T.Le(_, Nat.mul(20n, n))
  T.lin(T.Claim{T.Times{10n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.V{0n}}}, [], [n], Unit{}, {==})

def nines(+d: Nat) -> T.Le(Nat.mul(90n, d), Nat.mul(Nat.mul(3n, Nat.mul(3n, d)), 10n)):
  %A.mul_comm(10n, Nat.mul(3n, Nat.mul(3n, d))) : T.Le(Nat.mul(90n, d), _)
  T.lin(T.Claim{T.Times{90n, T.V{0n}}, T.Times{10n, T.Times{3n, T.Times{3n, T.V{0n}}}}}, [], [d], Unit{}, {==})

def owed_half(+n: Nat, +d: Nat, +h: T.Le(Nat.mul(n, 20n), Nat.mul(90n, d))) -> T.Le(Nat.mul(2n, n), Nat.mul(3n, Nat.mul(3n, d))):
  R.le_mul_cancel(Nat.mul(2n, n), Nat.mul(3n, Nat.mul(3n, d)), 9n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.Times{20n, T.V{2n}}}, T.Claim{T.Times{20n, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Times{90n, T.V{4n}}}, T.Claim{T.Times{90n, T.V{4n}}, T.V{1n}}],
      [Nat.mul(Nat.mul(2n, n), 10n), Nat.mul(Nat.mul(3n, Nat.mul(3n, d)), 10n), n, Nat.mul(90n, d), d],
      (tens(n), ((%A.mul_comm(n, 20n) : T.Le(_, Nat.mul(90n, d))
        h), (A.le_refl(Nat.mul(90n, d)), (nines(d), Unit{})))), {==}))

# ---- The two belts of the game ----

def quick_belt() -> Belt(M.one(), M.gap(), 43003360, T.val(43003328), 5n, 12n):
  quick_go(43003328, 86006656, 172013312, 215016640, 344026624, 559043264, M.one(), M.gap(), 43003360, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def slow_belt() -> Belt(M.one(), M.gap(), 18790482, T.val(18790450), 12n, 28n):
  slow_go(18790450, 37580900, 75161800, 150323600, 225485400, 450970800, 526132600, 544923050, M.one(), M.gap(), 18790482, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})
