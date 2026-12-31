import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./Machine.bend as M
import ./PulvLane.bend as La
import ./Timing.bend as T

# The slow belt (4 a second) with its numbers does what PulvLane asks of it.
# Written by explore/pulver/proof/pre.py from gears.src. The numbers come in as names, with
# sums between them, since the checker would unfold a number of this size bit by bit.

def whole(+a: U32, +b: U32, +s: U32, +e: {(a + b : U32) == s : U32}, +ta: M.No(T.tall32( a)), +tb: M.No(T.tall32( b))) -> {T.val(s) == Nat.add(T.val(a), T.val(b)) : Nat}:
  %e : {T.val(_) == Nat.add(T.val(a), T.val(b)) : Nat}
  A.le_antisym(T.val((a + b : U32)), Nat.add(T.val(a), T.val(b)),
    T.first(T.Le(T.val((a + b : U32)), Nat.add(T.val(a), T.val(b))), T.Le(Nat.add(T.val(a), T.val(b)), T.val((a + b : U32))), T.add_val(a, b, ta, tb)),
    T.second(T.Le(T.val((a + b : U32)), Nat.add(T.val(a), T.val(b))), T.Le(Nat.add(T.val(a), T.val(b)), T.val((a + b : U32))), T.add_val(a, b, ta, tb)))

def four(+v: Nat, +a2: Nat, +a4: Nat, +e2: {a2 == Nat.add(v, v) : Nat}, +e4: {a4 == Nat.add(a2, a2) : Nat}) -> {a4 == Nat.mul(4n, v) : Nat}:
  %Equal.sym(Nat, a4, Nat.add(a2, a2), e4) : {_ == Nat.mul(4n, v) : Nat}
  %Equal.sym(Nat, a2, Nat.add(v, v), e2) : {Nat.add(_, _) == Nat.mul(4n, v) : Nat}
  A.le_antisym(Nat.add(Nat.add(v, v), Nat.add(v, v)), Nat.mul(4n, v), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.V{0n}, T.V{0n}}}, T.Times{4n, T.V{0n}}}, [], [v], Unit{}, {==}), T.lin(T.Claim{T.Times{4n, T.V{0n}}, T.Plus{T.Plus{T.V{0n}, T.V{0n}}, T.Plus{T.V{0n}, T.V{0n}}}}, [], [v], Unit{}, {==}))

def five(+v: Nat, +a4: Nat, +a5: Nat, +e4: {a4 == Nat.mul(4n, v) : Nat}, +e5: {a5 == Nat.add(a4, v) : Nat}) -> {a5 == Nat.mul(5n, v) : Nat}:
  %Equal.sym(Nat, a5, Nat.add(a4, v), e5) : {_ == Nat.mul(5n, v) : Nat}
  %Equal.sym(Nat, a4, Nat.mul(4n, v), e4) : {Nat.add(_, v) == Nat.mul(5n, v) : Nat}
  A.le_antisym(Nat.add(Nat.mul(4n, v), v), Nat.mul(5n, v), T.lin(T.Claim{T.Plus{T.Times{4n, T.V{0n}}, T.V{0n}}, T.Times{5n, T.V{0n}}}, [], [v], Unit{}, {==}), T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Plus{T.Times{4n, T.V{0n}}, T.V{0n}}}, [], [v], Unit{}, {==}))

def twelve(+v: Nat, +a4: Nat, +a8: Nat, +a12: Nat, +e4: {a4 == Nat.mul(4n, v) : Nat}, +e8: {a8 == Nat.add(a4, a4) : Nat}, +e12: {a12 == Nat.add(a8, a4) : Nat}) -> {a12 == Nat.mul(12n, v) : Nat}:
  %Equal.sym(Nat, a12, Nat.add(a8, a4), e12) : {_ == Nat.mul(12n, v) : Nat}
  %Equal.sym(Nat, a8, Nat.add(a4, a4), e8) : {Nat.add(_, a4) == Nat.mul(12n, v) : Nat}
  %Equal.sym(Nat, a4, Nat.mul(4n, v), e4) : {Nat.add(Nat.add(_, _), _) == Nat.mul(12n, v) : Nat}
  A.le_antisym(Nat.add(Nat.add(Nat.mul(4n, v), Nat.mul(4n, v)), Nat.mul(4n, v)), Nat.mul(12n, v), T.lin(T.Claim{T.Plus{T.Plus{T.Times{4n, T.V{0n}}, T.Times{4n, T.V{0n}}}, T.Times{4n, T.V{0n}}}, T.Times{12n, T.V{0n}}}, [], [v], Unit{}, {==}), T.lin(T.Claim{T.Times{12n, T.V{0n}}, T.Plus{T.Plus{T.Times{4n, T.V{0n}}, T.Times{4n, T.V{0n}}}, T.Times{4n, T.V{0n}}}}, [], [v], Unit{}, {==}))

def fits_of(+o: Nat, +g: Nat, +v: Nat, +a5: Nat, +a12: Nat, +r1: Nat, +r2: Nat, +r4: Nat, +e5: {a5 == Nat.mul(5n, v) : Nat}, +e12: {a12 == Nat.mul(12n, v) : Nat},
  +x1: {r1 == Nat.add(r2, a12) : Nat}, +x2: {r2 == Nat.add(r4, a5) : Nat}, +xo: {o == Nat.add(g, r1) : Nat}, +le: T.Le(r4, v), +gc: T.Le(g, Nat.mul(12n, v))) -> La.Fits(o, g, v, r1, r2, r4):
  +y1 = {(%e12 : {r1 == Nat.add(r2, _) : Nat}; x1) : {r1 == Nat.add(r2, Nat.mul(12n, v)) : Nat}}
  +y2 = {(%e5 : {r2 == Nat.add(r4, _) : Nat}; x2) : {r2 == Nat.add(r4, Nat.mul(5n, v)) : Nat}}
  +z1 = {A.le_of_eq(r1, Nat.add(r2, Nat.mul(12n, v)), y1) : T.Le(r1, Nat.add(r2, Nat.mul(12n, v)))}
  +z2 = {A.le_of_eq(r2, Nat.add(r4, Nat.mul(5n, v)), y2) : T.Le(r2, Nat.add(r4, Nat.mul(5n, v)))}
  +w1 = {A.le_of_eq(Nat.add(r2, Nat.mul(12n, v)), r1, Equal.sym(Nat, r1, Nat.add(r2, Nat.mul(12n, v)), y1)) : T.Le(Nat.add(r2, Nat.mul(12n, v)), r1)}
  +w2 = {A.le_of_eq(Nat.add(r4, Nat.mul(5n, v)), r2, Equal.sym(Nat, r2, Nat.add(r4, Nat.mul(5n, v)), y2)) : T.Le(Nat.add(r4, Nat.mul(5n, v)), r2)}
  ((w1, T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Times{12n, T.V{1n}}}}], [r1, v, r2], (z1, Unit{}), {==})), ((w2, T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{5n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Times{5n, T.V{1n}}}}], [r2, v, r4], (z2, Unit{}), {==})), ((le,
    T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.Times{12n, T.V{1n}}}], [o, v, r1, g], (A.le_of_eq(o, Nat.add(g, r1), xo), (gc, Unit{})), {==})), A.le_of_eq(Nat.add(g, r1), o, Equal.sym(Nat, o, Nat.add(g, r1), xo)))))

def past96(+g: Nat, +x: Nat, +h: T.Le(Nat.add(g, 96n), x)) -> T.Le(g, x):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{96n}}, T.V{1n}}], [g, x], (h, Unit{}), {==})

def plus_low(+a: U32, +b: U32, +s: U32, +ta: M.No(T.tall32( a)), +tb: M.No(T.tall32( b)), +h: T.Below((a + b : U32), s)) -> T.Le(Nat.add(T.val(a), T.val(b)), T.val(s)):
  A.le_trans(Nat.add(T.val(a), T.val(b)), T.val((a + b : U32)), T.val(s), T.add_least(a, b, ta, tb), T.le_val((a + b : U32), s, h))

# w is n as a U32.
def room_for(+a: U32, +w: U32, +n: Nat, +s: U32, +ew: {T.val(w) == n : Nat}, +ta: M.No(T.tall32( a)), +tw: M.No(T.tall32( w)), +h: T.Below((a + w : U32), s)) -> T.Le(Nat.add(T.val(a), n), T.val(s)):
  %ew : T.Le(Nat.add(T.val(a), _), T.val(s))
  plus_low(a, w, s, ta, tw, h)

def fits_u(+o: U32, +g: U32, +q: U32, +a2: U32, +a4: U32, +a5: U32, +a8: U32, +a12: U32, +r1: U32, +r2: U32, +r4: U32,
  +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e5: {(a4 + q : U32) == a5 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e12: {(a8 + a4 : U32) == a12 : U32},
  +x1: {(r2 + a12 : U32) == r1 : U32}, +x2: {(r4 + a5 : U32) == r2 : U32}, +xo: {(g + r1 : U32) == o : U32}, +le: T.Below(r4, q), +hn: T.Le(Nat.add(T.val(g), 96n), T.val(a12)),
  +tq: M.No(T.tall32( q)), +t2: M.No(T.tall32( a2)), +t4: M.No(T.tall32( a4)), +t5: M.No(T.tall32( a5)), +t8: M.No(T.tall32( a8)), +t12: M.No(T.tall32( a12)), +tr1: M.No(T.tall32( r1)), +tr2: M.No(T.tall32( r2)), +tr4: M.No(T.tall32( r4)), +tg: M.No(T.tall32( g))) ->
    M.Both(T.Le(Nat.add(T.val(g), 96n), Nat.mul(12n, T.val(q))), La.Fits(T.val(o), T.val(g), T.val(q), T.val(r1), T.val(r2), T.val(r4))):
  +v4 = {four(T.val(q), T.val(a2), T.val(a4), whole(q, q, a2, e2, tq, tq), whole(a2, a2, a4, e4, t2, t2)) : {T.val(a4) == Nat.mul(4n, T.val(q)) : Nat}}
  +v5 = {five(T.val(q), T.val(a4), T.val(a5), v4, whole(a4, q, a5, e5, t4, tq)) : {T.val(a5) == Nat.mul(5n, T.val(q)) : Nat}}
  +v12 = {twelve(T.val(q), T.val(a4), T.val(a8), T.val(a12), v4, whole(a4, a4, a8, e8, t4, t4), whole(a8, a4, a12, e12, t8, t4)) : {T.val(a12) == Nat.mul(12n, T.val(q)) : Nat}}
  +gc = {(%v12 : T.Le(Nat.add(T.val(g), 96n), _); hn) : T.Le(Nat.add(T.val(g), 96n), Nat.mul(12n, T.val(q)))}
  (gc,
    fits_of(T.val(o), T.val(g), T.val(q), T.val(a5), T.val(a12), T.val(r1), T.val(r2), T.val(r4), v5, v12, whole(r2, a12, r1, x1, tr2, t12), whole(r4, a5, r2, x2, tr4, t5), whole(g, r1, o, xo, tg, tr1), T.le_val(r4, q, le),
      past96(T.val(g), Nat.mul(12n, T.val(q)), gc)))

def gear_of(+s: U32, +o: U32, +g: U32, +v: Nat, +r1: Nat, +r2: Nat, +r4: Nat,
  +eo: {M.one() == o : U32}, +eg: {M.gap() == g : U32}, +short: T.Under(s, 536870912), +cap: M.Yes(T.capped((M.one() + s : U32), 1073741824)), +st: T.Le(Nat.add(v, 32n), T.val(s)),
  both: M.Both(T.Le(Nat.add(T.val(g), 96n), Nat.mul(12n, v)), La.Fits(T.val(o), T.val(g), v, r1, r2, r4))) -> La.Gear(s, o, g, v, r1, r2, r4):
  (gc, fits) = both
  (((eo, eg), ((short, cap), (st, gc))), fits)

# M.one() and M.gap() are the end of a belt and the gap between two items.
def slow() -> La.Gear(18790482, M.one(), M.gap(), T.val(17895706), T.val(322122544), T.val(107374072), T.val(17895542)):
  gear_of(18790482, M.one(), M.gap(), T.val(17895706), T.val(322122544), T.val(107374072), T.val(17895542), {==}, {==}, {==}, {==}, room_for(17895706, 32, 32n, 18790482, {==}, {==}, {==}, {==}),
    fits_u(M.one(), M.gap(), 17895706, 35791412, 71582824, 89478530, 143165648, 214748472, 322122544, 107374072, 17895542,
      {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, room_for(M.gap(), 96, 96n, 214748472, {==}, {==}, {==}, {==}),
      {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}))
