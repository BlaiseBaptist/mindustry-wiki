import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Law.bend as L
import ./Machine.bend as M
import ./PlastBalance.bend as Bl
import ./PlastCash.bend as Ca
import ./PlastClock.bend as C
import ./PlastHeld.bend as H
import ./PlastOne.bend as P
import ./PlastPair.bend as Q
import ./PlastRow.bend as R
import ./PlastSums.bend as S
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./Timing.bend as T
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V
import ./AnySupply.bend as Any
import ./GenLaw.bend as GL
import ./GenUp.bend as Up
import ./PlastEver.bend as An
import ./PlastPlan.bend as Md
import ./PlastUp.bend as Pu
import ./Rate.bend as Ra
import ./ThreeFeed.bend as Fe

# The 4x3 for two plastanium compressors keeps up at every rate up to 2 a second, for all
# arrivals that keep the guarantee. Written by explore/plast/proof/pre.py from rise.src.

# ---- The belts ----

def fast_with(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Fe.Belt(o1, gp, s, v, 5n, 12n), +more: T.Le(Nat.add(Nat.mul(7n, v), T.val(gp)), T.val(o1))) -> W.Fast(s, o1, gp, v):
  (speed, (wide, few)) = h
  (speed, (wide, (%A.add_comm(Nat.mul(7n, v), T.val(gp)) : T.Le(_, T.val(o1)); more)))

def fast() -> W.Fast(43003360, M.one(), M.gap(), T.val(43003328)):
  fast_with(43003360, M.one(), M.gap(), T.val(43003328), Fe.quick_belt(), Fe.quick_seven())

def slow_with(+s: U32, +o1: U32, +gp: U32, +v: Nat, h: Fe.Belt(o1, gp, s, v, 12n, 28n), +more: T.Le(Nat.add(T.val(gp), Nat.mul(17n, v)), T.val(o1))) -> W.Slow(s, o1, gp, v):
  (speed, (wide, few)) = h
  (speed, (wide, more))

# Seventeen steps and a gap fit on a belt.
def seventeen(+q: Nat, +a2: Nat, +a4: Nat, +a8: Nat, +a16: Nat, +a17: Nat, +g: Nat, +w: Nat, +o: Nat, +x2: T.Le(Nat.add(q, q), a2), +x4: T.Le(Nat.add(a2, a2), a4), +x8: T.Le(Nat.add(a4, a4), a8), +x16: T.Le(Nat.add(a8, a8), a16), +x17: T.Le(Nat.add(a16, q), a17),
  +xw: T.Le(Nat.add(a17, g), w), +xo: T.Le(w, o)) -> T.Le(Nat.add(g, Nat.mul(17n, q)), o):
  +y4 = {T.lin(T.Claim{T.Times{4n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{2n}}, T.V{1n}}], [q, a4, a2], (x2, (x2, (x4, Unit{}))), {==}) : T.Le(Nat.mul(4n, q), a4)}
  +y8 = {T.lin(T.Claim{T.Times{8n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{4n, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{2n}}, T.V{1n}}], [q, a8, a4], (y4, (y4, (x8, Unit{}))), {==}) : T.Le(Nat.mul(8n, q), a8)}
  +y16 = {T.lin(T.Claim{T.Times{16n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Times{8n, T.V{0n}}, T.V{2n}}, T.Claim{T.Times{8n, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{2n}}, T.V{1n}}], [q, a16, a8], (y8, (y8, (x16, Unit{}))), {==}) : T.Le(Nat.mul(16n, q), a16)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{17n, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Times{16n, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{2n}}], [g, q, o, a16, a17, w], (y16, (x17, (xw, (xo, Unit{})))), {==})

def seventeen_of(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a16: U32, +a17: U32, +g: U32, +w: U32, +o: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e16: {(a8 + a8 : U32) == a16 : U32}, +e17: {(a16 + q : U32) == a17 : U32}, +ew: {(a17 + g : U32) == w : U32},
  +tq: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t16: M.No(T.tall32(a16)), +t17: M.No(T.tall32(a17)), +tg: M.No(T.tall32(g)), +hw: T.Below(w, o)) -> T.Le(Nat.add(T.val(g), Nat.mul(17n, T.val(q))), T.val(o)):
  seventeen(T.val(q), T.val(a2), T.val(a4), T.val(a8), T.val(a16), T.val(a17), T.val(g), T.val(w), T.val(o), Fe.twice_low(q, a2, e2, tq), Fe.twice_low(a2, a4, e4, t2), Fe.twice_low(a4, a8, e8, t4), Fe.twice_low(a8, a16, e16, t8), Fe.once_low(a16, q, a17, e17, t16, tq), Fe.once_low(a17, g, w, ew, t17, tg), T.le_val(w, o, hw))

def slow_room() -> T.Le(Nat.add(T.val(M.gap()), Nat.mul(17n, T.val(18790450))), T.val(M.one())):
  seventeen_of(18790450, 37580900, 75161800, 150323600, 300647200, 319437650, M.gap(), (319437650 + M.gap() : U32), M.one(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def slow() -> W.Slow(18790482, M.one(), M.gap(), T.val(18790450)):
  slow_with(18790482, M.one(), M.gap(), T.val(18790450), Fe.slow_belt(), slow_room())

# ---- The first state is good ----

def all_start() -> U.All([0n, 0n, 60n, 60n, 60n, 0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n], Nil{}, [8n, 7n, 6n, 5n, 1n, 0n]):
  ((({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), (({==}, {==}), Unit{}))))))))), (Unit{}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{}))))))))

def good_start(+t: M.Timing, +o1: U32, +v5: Nat, +v6: Nat, +k: Nat, +c: Nat) -> W.Good(t, False{}, o1, v5, v6, k, 0n, Nat.mul(c, 0n), 0n, 0n, 0n, 0n, 0, 0, Md.first(), W.Gh{60n, 0n, 60n, 0n, 0n, 0n, D.D0{}, 0n, 0n, False{}, D.D0{}, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [8n, 7n, 6n, 5n, 1n, 0n]):
  %Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c)) : W.Good(t, False{}, o1, v5, v6, k, 0n, _, 0n, 0n, 0n, 0n, 0, 0, Md.first(), W.Gh{60n, 0n, 60n, 0n, 0n, 0n, D.D0{}, 0n, 0n, False{}, D.D0{}, 0n, 0n, 0n, 0n, 0n, 0n}, Nil{}, [8n, 7n, 6n, 5n, 1n, 0n])
  (all_start(), ((Bl.start(k), ((C.wound_start(t), C.wound_start(t)), (A.zero_le(Nat.mul(2n, k)), Ca.pay_start(t, k)))), ((Unit{}, (Unit{}, {==})), ((({==}, {==}), (Unit{}, (Unit{}, {==})))))))

# ---- The sizes ----

# rn / (1 + rp) plastanium a second is asked for, gn / (1 + gd) titanium a second is
# guaranteed. p is 1 + rp and q is 1 + gd. The units are those of PlastUp.
def under_two(+rn: Nat, +p: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, p))) -> T.Le(rn, Nat.mul(2n, p)):
  T.lin(T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, [T.Claim{T.V{2n}, T.Times{2n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{0n}}, T.V{2n}}], [rn, p, Nat.mul(rn, 1n)], (top, (A.le_of_eq(Nat.mul(1n, rn), Nat.mul(rn, 1n), A.mul_comm(1n, rn)), Unit{})), {==})

def fits_work(+rn: Nat, +p: Nat, +q: Nat, +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, p))) -> T.Le(Nat.mul(2n, Nat.mul(rn, q)), Nat.mul(2n, Nat.mul(2n, Nat.mul(p, q)))):
  A.mul_le_mul_l(2n, Nat.mul(rn, q), Nat.mul(2n, Nat.mul(p, q)), T.lin(T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{2n, T.V{1n}}}], [Nat.mul(rn, q), Nat.mul(p, q), Nat.mul(Nat.mul(2n, p), q)], (A.mul_le_mul_r(rn, Nat.mul(2n, p), q, under_two(rn, p, top)), (A.le_of_eq(Nat.mul(Nat.mul(2n, p), q), Nat.mul(2n, Nat.mul(p, q)), A.mul_assoc(2n, p, q)), Unit{})), {==}))

# ---- Out of the units ----

def sold_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: An.Sells(Nat.mul(2n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(930n, p))):
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(p, so)), A.mul_assoc(60n, p, so)) : T.Le(Nat.mul(rn, ti), Nat.add(_, Nat.mul(930n, p)))
  +q = {1n+gd : Nat}
  Pu.plain(rn, ti, so, p, gd, 60n, 930n, Pu.two_off(rn, ti, so, p, q, 60n, 930n,
    T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{2n, T.Times{60n, T.V{1n}}}, T.Times{2n, T.Times{930n, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{930n, T.Times{2n, T.V{2n}}}}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{3n}}, T.Claim{T.Times{60n, T.V{4n}}, T.Times{60n, T.Times{2n, T.V{1n}}}}], [Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(2n, Nat.mul(p, q)))], (h, (Pu.asked_is(rn, ti, q), (A.mul_le_mul_l(60n, Nat.mul(so, Nat.mul(2n, Nat.mul(p, q))), Nat.mul(2n, Nat.mul(Nat.mul(p, so), q)), Pu.made_is(so, p, q)), Unit{}))), {==})))

# The work of a craft is 60 ticks, so both sides count 60 times.
def work_plain(+rn: Nat, +ti: Nat, +so: Nat, +p: Nat, +gd: Nat, +h: An.Toils(Nat.mul(2n, Nat.mul(p, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, ti, so)) ->
    T.Le(Nat.mul(Nat.mul(60n, rn), ti), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, Nat.mul(450n, p)))):
  +q = {1n+gd : Nat}
  +g = {Pu.plain(rn, ti, so, p, gd, 1n, 450n, Pu.two_off(rn, ti, so, p, q, 1n, 450n,
    T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Times{2n, T.Times{1n, T.V{1n}}}, T.Times{2n, T.Times{450n, T.V{2n}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Times{450n, T.Times{2n, T.V{2n}}}}}, T.Claim{T.Times{2n, T.V{0n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{2n, T.V{1n}}}], [Nat.mul(Nat.mul(rn, ti), q), Nat.mul(Nat.mul(p, so), q), Nat.mul(p, q), Nat.mul(ti, Nat.mul(2n, Nat.mul(rn, q))), Nat.mul(so, Nat.mul(2n, Nat.mul(p, q)))], (h, (Pu.asked_is(rn, ti, q), (Pu.made_is(so, p, q), Unit{}))), {==}))) : T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(1n, Nat.mul(p, so)), Nat.mul(450n, p)))}
  +g1 = {T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{450n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{1n, T.V{1n}}, T.Times{450n, T.V{2n}}}}], [Nat.mul(rn, ti), Nat.mul(p, so), p], (g, Unit{}), {==}) : T.Le(Nat.mul(rn, ti), Nat.add(Nat.mul(p, so), Nat.mul(450n, p)))}
  +a = {Nat.mul(p, so) : Nat}
  +c = {Nat.mul(450n, p) : Nat}
  A.le_trans(Nat.mul(Nat.mul(60n, rn), ti), Nat.mul(60n, Nat.mul(rn, ti)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)), A.le_of_eq(Nat.mul(Nat.mul(60n, rn), ti), Nat.mul(60n, Nat.mul(rn, ti)), A.mul_assoc(60n, rn, ti)),
    A.le_trans(Nat.mul(60n, Nat.mul(rn, ti)), Nat.mul(60n, Nat.add(a, c)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)), A.mul_le_mul_l(60n, Nat.mul(rn, ti), Nat.add(a, c), g1),
      A.le_of_eq(Nat.mul(60n, Nat.add(a, c)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)),
        Equal.trans(Nat, Nat.mul(60n, Nat.add(a, c)), Nat.add(Nat.mul(60n, a), Nat.mul(60n, c)), Nat.add(Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, c)), A.mul_add(60n, a, c),
          Equal.cong(Nat, Nat, z => Nat.add(z, Nat.mul(60n, c)), Nat.mul(60n, a), Nat.mul(Nat.mul(60n, p), so), Equal.sym(Nat, Nat.mul(Nat.mul(60n, p), so), Nat.mul(60n, a), A.mul_assoc(60n, p, so)))))))

# ---- For all arrivals ----

def settled(+gn: Nat, +gd: Nat, +w: +List<Any.Haul>, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +gg: Nat, +n: Nat, +d: Nat, fair: GL.Fair([Ra.per_tick(Ra.Rate{gn, gd})], w, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn())) -> M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()), Ra.per_tick(Ra.Rate{gn, gd}), 0n)):
  Any.enough_settled(Ra.per_tick(Ra.Rate{gn, gd}), GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()), Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()), Ra.per_tick(Ra.Rate{gn, gd}), 0n), {==}, fair(0n))

def tally(+w: +List<Any.Haul>, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +gg: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp)), +counted: An.Counted(t, gg),
  fair: GL.Fair([Ra.per_tick(Ra.Rate{gn, gd})], w, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn())) -> An.Tally(t, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), 0n, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()), 0n), Nat.add(GL.gained(~(y => GL.work(y)), w, G.Plant{Q.parts(t, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()), Nat.add(C.worked(0, 0), Nat.add(C.worked(0, 0), 0n)))):
  An.runs(w, Md.first(), W.Gh{60n, 0n, 60n, 0n, 0n, 0n, D.D0{}, 0n, 0n, False{}, D.D0{}, 0n, 0n, 0n, 0n, 0n, 0n}, t, oa, ob, s5, s6, Some{5n}, True{}, o1, gp, v5, v6, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), Ra.per_tick(Ra.Rate{n, d}), gg,
    1n+rp, gn, Nat.add(gd, Nat.mul(59n, 1n+gd)), Nat.mul(2n, Nat.mul(rn, 1n+gd)), fast, slow, counted, (fits_work(rn, 1n+rp, 1n+gd, top), (Pu.fits_metal(rn, gn, 1n+rp, 1n+gd, en), Pu.metal_is(1n+rp, 1n+gd))),
    0n, 0n, False{}, [8n, 7n, 6n, 5n, 1n, 0n], 0n, 0n, 0n, False{}, 0n, 0, 0, {==}, A.zero_le(Nat.add(gd, Nat.mul(59n, 1n+gd))), {==}, good_start(t, o1, v5, v6, Nat.mul(2n, Nat.mul(1n+rp, 1n+gd)), 1n+rp), settled(gn, gd, w, t, oa, ob, s5, s6, gg, n, d, fair))

# Under Nominal timing the plastanium comes out.
def keeps_sold(+oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +gg: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~G.report, Ra.per_tick(Ra.Rate{rn, rp}), 1n, [Ra.per_tick(Ra.Rate{gn, gd})], G.Plant{Q.parts(M.Nominal{}, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()):
  (Nat.mul(930n, 1n+rp), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~G.report, w, G.Plant{Q.parts(M.Nominal{}, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()))), Nat.mul(930n, 1n+rp)),
      sold_plain(rn, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{Q.parts(M.Nominal{}, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], gg}, Md.dawn()), 0n), 1n+rp, gd, tally(w, M.Nominal{}, oa, ob, s5, s6, o1, gp, v5, v6, gg, n, d, rn, rp, gn, gd, fast, slow, top, en, Unit{}, fair))))

# Under Float the compressors work for it: 60 ticks for each plastanium.
def keeps_work(+oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +n: Nat, +d: Nat, +rn: Nat, +rp: Nat, +gn: Nat, +gd: Nat, +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +top: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp)), +en: T.Le(Nat.mul(Nat.mul(2n, rn), 1n+gd), Nat.mul(gn, 1n+rp))) -> GL.sure(~(y => GL.work(y)), Ra.per_tick(GL.times(Ra.Rate{60n, 0n}, Ra.Rate{rn, rp})), 1n, [Ra.per_tick(Ra.Rate{gn, gd})], G.Plant{Q.parts(M.Float{}, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], 5n}, Md.dawn()):
  (Nat.mul(60n, Nat.mul(450n, 1n+rp)), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(60n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, GL.gained(~(y => GL.work(y)), w, G.Plant{Q.parts(M.Float{}, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], 5n}, Md.dawn()))), Nat.mul(60n, Nat.mul(450n, 1n+rp))),
      work_plain(rn, Any.ticks(w), Nat.add(GL.gained(~(y => GL.work(y)), w, G.Plant{Q.parts(M.Float{}, oa, ob, s5, s6, Some{5n}, True{}), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.per_tick(Ra.Rate{n, d})}], 5n}, Md.dawn()), 0n), 1n+rp, gd, tally(w, M.Float{}, oa, ob, s5, s6, o1, gp, v5, v6, 5n, n, d, rn, rp, gn, gd, fast, slow, top, en, {==}, fair))))
