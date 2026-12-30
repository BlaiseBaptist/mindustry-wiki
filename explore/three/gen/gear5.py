#!/usr/bin/env python3
"""Writes model/FiveGear.bend: the numbers of the two belts of the print."""
low='T.lin(T.Claim{T.Plus{T.Plus{%s}, %s}, T.V{%dn}}'
s='''import Base
import ./Arith.bend as A
import ./Drift.bend as Dr
import ./FiveCoal.bend as Co
import ./FiveLanes.bend as Fl
import ./FiveOpen.bend as Op
import ./FiveSpread.bend as Fs
import ./Machine.bend as M
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# The numbers of the two kinds of belt fit: the slow ones carry silicon, the
# titanium one coal. As in ThreeFeed.bend literals stay behind variables.

def low_twice(+a: U32, +b: U32, +n: Nat, +k: Nat, +e: {(a + a : U32) == b : U32}, +ta: M.No(T.tall32(a)), +h: T.Le(Nat.mul(k, n), T.val(a))) -> T.Le(Nat.mul(Nat.add(k, k), n), T.val(b)):
  %Equal.sym(Nat, Nat.mul(Nat.add(k, k), n), Nat.add(Nat.mul(k, n), Nat.mul(k, n)), A.add_mul(k, k, n)) : T.Le(_, T.val(b))
  A.le_trans(Nat.add(Nat.mul(k, n), Nat.mul(k, n)), Nat.add(T.val(a), T.val(a)), T.val(b), A.add_le_add(Nat.mul(k, n), T.val(a), Nat.mul(k, n), T.val(a), h, h), Fe.twice_low(a, b, e, ta))

def low_sum(+x: Nat, +n: Nat, +k: Nat, +y: Nat, +h: T.Le(Nat.mul(k, n), x), +e: T.Le(Nat.add(x, n), y)) -> T.Le(Nat.mul(1n+k, n), y):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{2n}}, [T.Claim{T.V{3n}, T.V{0n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [x, n, y, Nat.mul(k, n)], (h, (e, Unit{})), {==})

def low_once(+a: U32, +q: U32, +b: U32, +k: Nat, +e: {(a + q : U32) == b : U32}, +ta: M.No(T.tall32(a)), +tq: M.No(T.tall32(q)), +h: T.Le(Nat.mul(k, T.val(q)), T.val(a))) -> T.Le(Nat.mul(1n+k, T.val(q)), T.val(b)):
  low_sum(T.val(a), T.val(q), k, T.val(b), h, Fe.once_low(a, q, b, e, ta, tq))

# n more fit under w.
def low_fits(+a: U32, +g: U32, +w: U32, +o: U32, +n: Nat, +e: {(a + g : U32) == w : U32}, +ta: M.No(T.tall32(a)), +tg: M.No(T.tall32(g)), +h: T.Le(n, T.val(a)), +hw: T.Below(w, o)) -> T.Le(Nat.add(n, T.val(g)), T.val(o)):
  A.le_trans(Nat.add(n, T.val(g)), Nat.add(T.val(a), T.val(g)), T.val(o), A.add_le_add_r(n, T.val(a), T.val(g), h), A.le_trans(Nat.add(T.val(a), T.val(g)), T.val(w), T.val(o), Fe.once_low(a, g, w, e, ta, tg), T.le_val(w, o, hw)))

def self_low(+a: U32) -> T.Le(Nat.mul(1n, T.val(a)), T.val(a)):
  A.le_of_eq(Nat.mul(1n, T.val(a)), T.val(a), A.one_mul(T.val(a)))

def Eighth(+q: U32, +a8: U32, +a17: U32) -> Data:
  M.Both(T.Le(Nat.mul(8n, T.val(q)), T.val(a8)), T.Le(Nat.mul(17n, T.val(q)), T.val(a17)))

def eighth(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a16: U32, +a17: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e16: {(a8 + a8 : U32) == a16 : U32}, +e17: {(a16 + q : U32) == a17 : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t16: M.No(T.tall32(a16))) -> Eighth(q, a8, a17):
  +x8 = {low_twice(a4, a8, T.val(q), 4n, e8, t4, low_twice(a2, a4, T.val(q), 2n, e4, t2, low_twice(q, a2, T.val(q), 1n, e2, tq, self_low(q)))) : T.Le(Nat.mul(8n, T.val(q)), T.val(a8))}
  (x8, low_once(a16, q, a17, 16n, e17, t16, tq, low_twice(a8, a16, T.val(q), 8n, e16, t8, x8)))

# From the middle 15 steps reach the end.
def reach(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a12: U32, +a14: U32, +a15: U32, +m: U32, +w: U32, +o: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e12: {(a8 + a4 : U32) == a12 : U32},
  +e14: {(a12 + a2 : U32) == a14 : U32}, +e15: {(a14 + q : U32) == a15 : U32}, +ew: {(m + a15 : U32) == w : U32}, +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t12: M.No(T.tall32(a12)), +t14: M.No(T.tall32(a14)),
  +t15: M.No(T.tall32(a15)), +tm: M.No(T.tall32(m)), +hw: T.Below(o, w)) -> T.Le(T.val(o), Nat.add(T.val(m), Nat.mul(15n, T.val(q)))):
  +x2 = {Fe.twice_is(q, a2, T.val(q), 1n, e2, tq, Fe.self(q)) : T.Le(T.val(a2), Nat.mul(2n, T.val(q)))}
  +x4 = {Fe.twice_is(a2, a4, T.val(q), 2n, e4, t2, x2) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  +x12 = {Fe.once_is(a8, a4, a12, T.val(q), 8n, 4n, e12, t8, t4, Fe.twice_is(a4, a8, T.val(q), 4n, e8, t4, x4), x4) : T.Le(T.val(a12), Nat.mul(12n, T.val(q)))}
  +x15 = {Fe.once_is(a14, q, a15, T.val(q), 14n, 1n, e15, t14, tq, Fe.once_is(a12, a2, a14, T.val(q), 12n, 2n, e14, t12, t2, x12, x2), Fe.self(q)) : T.Le(T.val(a15), Nat.mul(15n, T.val(q)))}
  A.le_trans(T.val(o), T.val(w), Nat.add(T.val(m), Nat.mul(15n, T.val(q))), T.le_val(o, w, hw), A.le_trans(T.val(w), Nat.add(T.val(m), T.val(a15)), Nat.add(T.val(m), Nat.mul(15n, T.val(q))), (%ew : T.Le(T.val(_), Nat.add(T.val(m), T.val(a15)))
    T.add_most(m, a15, tm, t15)), A.add_le_add_l(T.val(m), T.val(a15), Nat.mul(15n, T.val(q)), x15)))

def most_2048() -> T.Le(2048n, T.val(2048)):
  {==}

def room_go(+g: U32, +b: U32, +w: U32, +m: U32, +k: Nat, +kb: T.Le(k, T.val(b)), +e: {(g + b : U32) == w : U32}, +tg: M.No(T.tall32(g)), +tb: M.No(T.tall32(b)), +hw: T.Below(w, m)) -> T.Le(Nat.add(T.val(g), k), T.val(m)):
  Fe.under_sum(T.val(g), k, T.val(b), T.val(m), kb, A.le_trans(Nat.add(T.val(g), T.val(b)), T.val(w), T.val(m), Fe.once_low(g, b, w, e, tg, tb), T.le_val(w, m, hw)))

# ---- The two gears ----

# Written out in both laws: under a name the checker would unfold them.
def slow_eighth() -> Eighth(18790450, 150323600, 319437650):
  eighth(18790450, 37580900, 75161800, 150323600, 300647200, 319437650, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def join(+o: U32, +g: U32, +s: U32, +sg: U32, +sh: U32, +mid: U32, +v: Nat, +es: {s == Fs.speed() : U32}, +b: Fe.Belt(o, g, s, v, 12n, 28n), +x: T.Le(Nat.add(Nat.mul(17n, v), T.val(g)), T.val(o)), +eg: {M.side_gap() == sg : U32}, +u: T.Under(sg, sh),
  +y: T.Le(Nat.add(Nat.mul(8n, v), T.val(sh)), T.val(o)), +em: {M.middle() == mid : U32}, +r: T.Le(T.val(o), Nat.add(T.val(mid), Nat.mul(15n, v)))) -> Fl.Fit(Fl.Gear{o, g, s, sg, sh, mid, v}):
  ((es, M.fst(Dr.Speed(o, g, s, v, 12n), Dr.Wide(o, v, 12n, 28n), b)), (M.snd(Dr.Speed(o, g, s, v, 12n), Dr.Wide(o, v, 12n, 28n), b), (x, ((eg, u), (y, (em, r))))))

def eight_v(+q: U32, +a8: U32, +a17: U32, +h: Eighth(q, a8, a17)) -> T.Le(Nat.mul(8n, T.val(q)), T.val(a8)):
  M.fst(T.Le(Nat.mul(8n, T.val(q)), T.val(a8)), T.Le(Nat.mul(17n, T.val(q)), T.val(a17)), h)

def far_v(+q: U32, +a8: U32, +a17: U32, +h: Eighth(q, a8, a17)) -> T.Le(Nat.mul(17n, T.val(q)), T.val(a17)):
  M.snd(T.Le(Nat.mul(8n, T.val(q)), T.val(a8)), T.Le(Nat.mul(17n, T.val(q)), T.val(a17)), h)

def slow_far(+q: U32, +a8: U32, +a17: U32, +g: U32, +w: U32, +o: U32, +h: Eighth(q, a8, a17), +e: {(a17 + g : U32) == w : U32}, +ta: M.No(T.tall32(a17)), +tg: M.No(T.tall32(g)), +hw: T.Below(w, o)) -> T.Le(Nat.add(Nat.mul(17n, T.val(q)), T.val(g)), T.val(o)):
  low_fits(a17, g, w, o, Nat.mul(17n, T.val(q)), e, ta, tg, far_v(q, a8, a17, h), hw)

def slow_side(+q: U32, +a8: U32, +a17: U32, +g: U32, +w: U32, +o: U32, +h: Eighth(q, a8, a17), +e: {(a8 + g : U32) == w : U32}, +ta: M.No(T.tall32(a8)), +tg: M.No(T.tall32(g)), +hw: T.Below(w, o)) -> T.Le(Nat.add(Nat.mul(8n, T.val(q)), T.val(g)), T.val(o)):
  low_fits(a8, g, w, o, Nat.mul(8n, T.val(q)), e, ta, tg, eight_v(q, a8, a17, h), hw)

def slow_fits() -> Fl.Fit(Fl.Gear{M.one(), M.gap(), 18790482, M.side_gap(), 375809633, M.middle(), T.val(18790450)}):
  join(M.one(), M.gap(), 18790482, M.side_gap(), 375809633, M.middle(), T.val(18790450), {==}, Fe.slow_belt(), slow_far(18790450, 150323600, 319437650, M.gap(), (319437650 + M.gap() : U32), M.one(), slow_eighth(), {==}, {==}, {==}, {==}), {==}, {==},
    slow_side(18790450, 150323600, 319437650, 375809633, 526133233, M.one(), slow_eighth(), {==}, {==}, {==}, {==}), {==},
      reach(18790450, 37580900, 75161800, 150323600, 225485400, 263066300, 281856750, M.middle(), 550292206, M.one(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}))

def room_join(+o: U32, +g: U32, +s: U32, +sg: U32, +sh: U32, +mid: U32, +v: Nat, +h: T.Le(Nat.add(T.val(g), 2048n), T.val(mid))) -> Op.Room(Fl.Gear{o, g, s, sg, sh, mid, v}):
  h

def slow_room() -> Op.Room(Fl.Gear{M.one(), M.gap(), 18790482, M.side_gap(), 375809633, M.middle(), T.val(18790450)}):
  room_join(M.one(), M.gap(), 18790482, M.side_gap(), 375809633, M.middle(), T.val(18790450), room_go(M.gap(), 2048, (M.gap() + 2048 : U32), M.middle(), 2048n, most_2048(), {==}, {==}, {==}, {==}))

def quick_join(+o: U32, +g: U32, +s: U32, +v: Nat, +e: {s == 43003360 : U32}, +b: Fe.Belt(o, g, s, v, 5n, 12n)) -> Co.Fit(Co.Gear{o, g, s, v}):
  (e, b)

def quick_fits() -> Co.Fit(Co.Gear{M.one(), M.gap(), 43003360, T.val(43003328)}):
  quick_join(M.one(), M.gap(), 43003360, T.val(43003328), {==}, Fe.quick_belt())
'''
open('model/FiveGear.bend','w').write(s)
