import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressExit.bend as E
import ./PressOne.bend as P
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PressSplit.bend as X
import ./PressSums.bend as S
import ./Timing.bend as T
import ./PressPair.bend as Q
import ./PressSide.bend as Sd
import ./PressTwin.bend as W
import ./AnySupply.bend as Any
import ./GenLaw.bend as GL
import ./PressAny2.bend as An
import ./PressMade2.bend as Md
import ./PressShare.bend as H
import ./PressUp.bend as Pu
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe

# The plant of the 5x2 for two graphite presses keeps up at every rate up to 4/3 a second,
# for all arrivals that keep the guarantee. Written by
# explore/graphite/proof/pre.py from up2.src.

# ---- The belts ----

def sum_most(+a: U32, +b: U32, +s: U32, +e: {(a + b : U32) == s : U32}, +ta: M.No(T.tall32( a)), +tb: M.No(T.tall32( b))) -> T.Le(T.val(s), Nat.add(T.val(a), T.val(b))):
  %e : T.Le(T.val(_), Nat.add(T.val(a), T.val(b)))
  T.first(T.Le(T.val((a + b : U32)), Nat.add(T.val(a), T.val(b))), T.Le(Nat.add(T.val(a), T.val(b)), T.val((a + b : U32))), T.add_val(a, b, ta, tb))

# From the middle of the slow belt 15 steps are enough.
def middle_go(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a12: U32, +a14: U32, +a15: U32, +mid: U32, +all: U32, +o1: U32,
  +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e12: {(a8 + a4 : U32) == a12 : U32}, +e14: {(a12 + a2 : U32) == a14 : U32}, +e15: {(a14 + q : U32) == a15 : U32}, +es: {(mid + a15 : U32) == all : U32},
  +tq: M.No(T.tall32( q)), +t2: M.No(T.tall32( a2)), +t4: M.No(T.tall32( a4)), +t8: M.No(T.tall32( a8)), +t12: M.No(T.tall32( a12)), +t14: M.No(T.tall32( a14)), +t15: M.No(T.tall32( a15)), +tm: M.No(T.tall32( mid)), +end: T.Below(o1, all)) -> D.Near(o1, mid, Nat.mul(15n, T.val(q))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{15n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{5n}, T.V{2n}}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.Claim{T.V{6n}, T.Plus{T.V{8n}, T.V{9n}}}, T.Claim{T.V{8n}, T.Plus{T.V{9n}, T.V{9n}}}, T.Claim{T.V{9n}, T.Plus{T.V{7n}, T.V{7n}}}, T.Claim{T.V{9n}, T.Plus{T.V{7n}, T.V{7n}}}, T.Claim{T.V{9n}, T.Plus{T.V{7n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}, T.Claim{T.V{7n}, T.Plus{T.V{2n}, T.V{2n}}}], [T.val(o1), T.val(mid), T.val(q), T.val(all), T.val(a15), T.val(a14), T.val(a12), T.val(a2), T.val(a8), T.val(a4)], (T.le_val(o1, all, end), (sum_most(mid, a15, all, es, tm, t15), (sum_most(a14, q, a15, e15, t14, tq), (sum_most(a12, a2, a14, e14, t12, t2), (sum_most(a8, a4, a12, e12, t8, t4), (sum_most(a4, a4, a8, e8, t4, t4), (sum_most(a2, a2, a4, e4, t2, t2), (sum_most(a2, a2, a4, e4, t2, t2), (sum_most(a2, a2, a4, e4, t2, t2), (sum_most(q, q, a2, e2, tq, tq), (sum_most(q, q, a2, e2, tq, tq), (sum_most(q, q, a2, e2, tq, tq), (sum_most(q, q, a2, e2, tq, tq), (sum_most(q, q, a2, e2, tq, tq), (sum_most(q, q, a2, e2, tq, tq), (sum_most(q, q, a2, e2, tq, tq), Unit{})))))))))))))))), {==})

def slow_with(+s: U32, +o1: U32, +gp: U32, +v: Nat, +mid: U32, h: Fe.Belt(o1, gp, s, v, 12n, 28n), +em: {M.middle() == mid : U32}, near: D.Near(o1, mid, Nat.mul(15n, v))) -> W.Slow(s, o1, gp, v, mid):
  (speed, wide) = h
  (speed, (em, near))

def slow() -> W.Slow(18790482, M.one(), M.gap(), T.val(18790450), 268435456):
  slow_with(18790482, M.one(), M.gap(), T.val(18790450), 268435456, Fe.slow_belt(), {==},
    middle_go(18790450, 37580900, 75161800, 150323600, 225485400, 263066300, 281856750, 268435456, 550292206, M.one(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}))

def fast_with(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Fe.Belt(o1, gp, s, v, 5n, 12n)) -> W.Fast(s, o1, gp, v):
  (speed, wide) = h
  (speed, wide)

def fast() -> W.Fast(43003360, M.one(), M.gap(), T.val(43003328)):
  fast_with(43003360, M.one(), M.gap(), T.val(43003328), Fe.quick_belt())

# ---- The first state is good ----

def all_start() -> U.All([0n, 0n, 60n, 0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n, 0n, 0n, 0n], Nil{}, [6n, 5n, 4n, 3n, 1n, 0n]):
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), Unit{}))))))), (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))

def good_start(+t: M.Timing, +o1: U32, +v: Nat, +vf: Nat, +k: Nat, +c: Nat) -> W.Good(t, o1, v, vf, k, 0n, Nat.mul(c, 0n), 0n, 0n, 0n, Md.first(), W.Gh{90n, 0n, 0n, 0n, 90n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [6n, 5n, 4n, 3n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : W.Good(t, o1, v, vf, k, 0n, _, 0n, 0n, 0n, Md.first(), W.Gh{90n, 0n, 0n, 0n, 90n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [6n, 5n, 4n, 3n, 1n, 0n])
  (all_start(), (((H.begins(k, 0n, 1n, {==}, {==}), (S.paid_start(k), (C.wound_start(t), {==}))), (H.begins(k, 1n, 0n, {==}, {==}), (S.paid_start(k), (C.wound_start(t), {==})))),
    (({==}, Unit{}), ((Unit{}, {==}), (Unit{}, {==})))))

# ---- The sizes ----

# rn / (1 + rp) graphite a second is asked for, gn / (1 + gd) coal a second is
# guaranteed. p is 1 + rp and q is 1 + gd.

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 3n), Nat.mul(4n, p))) -> T.Le(Nat.mul(6n, Nat.mul(rn, q)), Nat.mul(1n, Nat.mul(8n, Nat.mul(p, q)))):
  +h = {A.mul_le_mul_r(Nat.mul(rn, 3n), Nat.mul(4n, p), q, top) : T.Le(Nat.mul(Nat.mul(rn, 3n), q), Nat.mul(Nat.mul(4n, p), q))}
  +a = {A.le_of_eq(Nat.mul(3n, Nat.mul(rn, q)), Nat.mul(Nat.mul(rn, 3n), q), Equal.sym(Nat, Nat.mul(Nat.mul(rn, 3n), q), Nat.mul(3n, Nat.mul(rn, q)), Pu.three_q(rn, q))) : T.Le(Nat.mul(3n, Nat.mul(rn, q)), Nat.mul(Nat.mul(rn, 3n), q))}
  +b2 = {A.le_of_eq(Nat.mul(Nat.mul(4n, p), q), Nat.mul(4n, Nat.mul(p, q)), A.mul_assoc(4n, p, q)) : T.Le(Nat.mul(Nat.mul(4n, p), q), Nat.mul(4n, Nat.mul(p, q)))}
  T.lin(T.Claim{T.Times{6n, T.V{0n}}, T.Times{1n, T.Times{8n, T.V{1n}}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{3n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{3n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.Times{4n, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{4n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(p, q), Nat.mul(Nat.mul(rn, 3n), q), Nat.mul(Nat.mul(4n, p), q)], (h, (h, (a, (a, (b2, (b2, Unit{})))))), {==})

def fits_coal(+rn: Nat, +gn: Nat, +p: Nat, +q: Nat, +en: T.Le(Nat.mul(Nat.mul(2n, rn), q), Nat.mul(gn, p))) -> T.Le(Nat.mul(2n, Nat.mul(6n, Nat.mul(rn, q))), Nat.mul(1n, Nat.mul(Nat.mul(6n, p), gn))):
  +a = {A.le_of_eq(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, rn), q), Equal.sym(Nat, Nat.mul(Nat.mul(2n, rn), q), Nat.mul(2n, Nat.mul(rn, q)), A.mul_assoc(2n, rn, q))) : T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(Nat.mul(2n, rn), q))}
  +b2 = {A.le_of_eq(Nat.mul(gn, p), Nat.mul(p, gn), A.mul_comm(gn, p)) : T.Le(Nat.mul(gn, p), Nat.mul(p, gn))}
  +e = {A.le_of_eq(Nat.mul(6n, Nat.mul(p, gn)), Nat.mul(Nat.mul(6n, p), gn), Equal.sym(Nat, Nat.mul(Nat.mul(6n, p), gn), Nat.mul(6n, Nat.mul(p, gn)), A.mul_assoc(6n, p, gn))) : T.Le(Nat.mul(6n, Nat.mul(p, gn)), Nat.mul(Nat.mul(6n, p), gn))}
  T.lin(T.Claim{T.Times{2n, T.Times{6n, T.V{0n}}}, T.Times{1n, T.V{1n}}}, [T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{3n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.Times{6n, T.V{4n}}, T.V{1n}}], [Nat.mul(rn, q), Nat.mul(Nat.mul(6n, p), gn), Nat.mul(Nat.mul(2n, rn), q), Nat.mul(gn, p), Nat.mul(p, gn)], (en, (en, (en, (en, (en, (en, (a, (a, (a, (a, (a, (a, (b2, (b2, (b2, (b2, (b2, (b2, (e, Unit{}))))))))))))))))))), {==})

def coal_is(+p: Nat, +q: Nat) -> {Nat.mul(Nat.mul(6n, p), Nat.mul(60n, q)) == Nat.mul(45n, Nat.mul(8n, Nat.mul(p, q))) : Nat}:
  +w = {Nat.mul(p, q) : Nat}
  Equal.trans(Nat, Nat.mul(Nat.mul(6n, p), Nat.mul(60n, q)), Nat.mul(6n, Nat.mul(60n, w)), Nat.mul(45n, Nat.mul(8n, w)),
    Equal.trans(Nat, Nat.mul(Nat.mul(6n, p), Nat.mul(60n, q)), Nat.mul(6n, Nat.mul(p, Nat.mul(60n, q))), Nat.mul(6n, Nat.mul(60n, w)), A.mul_assoc(6n, p, Nat.mul(60n, q)),
      Equal.cong(Nat, Nat, z => Nat.mul(6n, z), Nat.mul(p, Nat.mul(60n, q)), Nat.mul(60n, w), Pu.turn(p, 60n, q))),
    A.le_antisym(Nat.mul(6n, Nat.mul(60n, w)), Nat.mul(45n, Nat.mul(8n, w)), T.lin(T.Claim{T.Times{6n, T.Times{60n, T.V{0n}}}, T.Times{45n, T.Times{8n, T.V{0n}}}}, [], [w], Unit{}, {==}), T.lin(T.Claim{T.Times{45n, T.Times{8n, T.V{0n}}}, T.Times{6n, T.Times{60n, T.V{0n}}}}, [], [w], Unit{}, {==})))

# ---- Out of the units ----

def twelve_off(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +q: Nat, +h: An.Sells(Nat.mul(8n, Nat.mul(p, q)), Nat.mul(6n, Nat.mul(rn, q)), 0n, ti, so)) -> T.Le(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q)))):
  +a = {A.le_of_eq(Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))), Equal.sym(Nat, Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))), Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), Pu.deep(ti, 6n, rn, q))) : T.Le(Nat.mul(6n, Nat.mul(Nat.mul(rn, ti), q)), Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))))}
  +b2 = {A.mul_le_mul_l(90n, Nat.mul(so, Nat.mul(8n, Nat.mul(p, q))), Nat.mul(8n, Nat.mul(Nat.mul(p, so), q)), A.le_of_eq(Nat.mul(so, Nat.mul(8n, Nat.mul(p, q))), Nat.mul(8n, Nat.mul(Nat.mul(p, so), q)), Pu.deep(so, 8n, p, q))) : T.Le(Nat.mul(90n, Nat.mul(so, Nat.mul(8n, Nat.mul(p, q)))), Nat.mul(90n, Nat.mul(8n, Nat.mul(Nat.mul(p, so), q))))}
  R.le_mul_cancel(Nat.mul(Nat.mul(rn, ti), q), Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))), 11n,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Times{2n, T.Plus{T.K{0n}, T.V{2n}}}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{1080n, T.Times{8n, T.V{4n}}}}}, T.Claim{T.Times{6n, T.V{5n}}, T.V{2n}}, T.Claim{T.Times{6n, T.V{5n}}, T.V{2n}}, T.Claim{T.Times{90n, T.V{3n}}, T.Times{90n, T.Times{8n, T.V{6n}}}}, T.Claim{T.V{0n}, T.Times{12n, T.V{5n}}}, T.Claim{T.Times{12n, T.Plus{T.Times{60n, T.V{6n}}, T.Times{720n, T.V{4n}}}}, T.V{1n}}], [Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 12n), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))), 12n), Nat.mul(ti, Nat.mul(6n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(8n, Nat.mul(p, q))), Nat.mul(p, q), Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q)], (h, (a, (a, (b2, (A.le_of_eq(Nat.mul(Nat.mul(Nat.mul(rn, ti), q), 12n), Nat.mul(12n, Nat.mul(Nat.mul(rn, ti), q)), A.mul_comm(Nat.mul(Nat.mul(rn, ti), q), 12n)), (A.le_of_eq(Nat.mul(12n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q)))), Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))), 12n), A.mul_comm(12n, Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))))), Unit{})))))), {==}))

def mid_is(+so: Nat, +p: Nat, +q: Nat) -> {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))) == Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(720n, p)), q) : Nat}:
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(720n, p)), q), Nat.add(Nat.mul(Nat.mul(60n, Nat.mul(p, so)), q), Nat.mul(Nat.mul(720n, p), q)), A.add_mul(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(720n, p), q)) : {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))) == _ : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, Nat.mul(p, so)), q), Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), A.mul_assoc(60n, Nat.mul(p, so), q)) : {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))) == Nat.add(_, Nat.mul(Nat.mul(720n, p), q)) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(720n, p), q), Nat.mul(720n, Nat.mul(p, q)), A.mul_assoc(720n, p, q)) : {Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), Nat.mul(720n, Nat.mul(p, q))) == Nat.add(Nat.mul(60n, Nat.mul(Nat.mul(p, so), q)), _) : Nat}
  {==}

def plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: An.Sells(Nat.mul(8n, Nat.mul(p, 1n+gd)), Nat.mul(6n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(720n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(720n, p)))
  R.le_mul_cancel(Nat.mul(rn, ti), Nat.add(Nat.mul(60n, Nat.mul(p, so)), Nat.mul(720n, p)), gd, (%mid_is(so, p, 1n+gd) : T.Le(Nat.mul(Nat.mul(rn, ti), 1n+gd), _)
    twelve_off(rn, ti, so, p, 1n+gd, h)))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +n: Nat, +d: Nat, fair: GL.Fair([R.per_tick(R.Rate{gn, gd})], w, G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n)):
  Any.enough_settled(R.per_tick(R.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), R.per_tick(R.Rate{gn, gd}), 0n), {==}, fair(0n))

def keeps_up(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +n: Nat, +d: Nat, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf),
  +top: T.Le(Nat.mul(rn, 3n), Nat.mul(4n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [R.per_tick(R.Rate{gn, gd})], G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()):
  (Nat.mul(720n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()))), Nat.mul(720n, 1n+rp)),
      plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{Q.parts(t, oa, ob, s, sf, Some{4n}, True{}), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, Md.dawn()), 0n), 1n+rp, gd,
        An.runs(w, Md.first(), W.Gh{90n, 0n, 0n, 0n, 90n, 0n, 0n, 0n, 13n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}, t, oa, ob, s, sf, Some{4n}, True{}, o1, gp, v, vf, mid, Nat.mul(8n, Nat.mul(1n+rp, 1n+gd)), R.per_tick(R.Rate{n, d}), 0n,
          Nat.mul(6n, 1n+rp), gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(6n, Nat.mul(rn, 1n+gd)), 0n, 0n, False{}, [6n, 5n, 4n, 3n, 1n, 0n], 0n, 0n, 0n, gear, fast,
          (fits_work(rn, 1n+rp, 1n+gd, top), (fits_coal(rn, gn, 1n+rp, 1n+gd, en), coal_is(1n+rp, 1n+gd))), {==}, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))),
          good_start(t, o1, v, vf, Nat.mul(8n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(6n, 1n+rp)), settled(gn, gd, w, t, oa, ob, s, sf, n, d, fair)))))
