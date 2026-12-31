import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./PressOrder.bend as O
import ./PressSeats.bend as U
import ./PulvClock.bend as C
import ./PulvExit.bend as E
import ./PulvLane.bend as La
import ./PulvOne.bend as P
import ./PulvSplit.bend as X
import ./PulvSums.bend as S
import ./Timing.bend as T
import ./PulvPair.bend as Q
import ./PulvTwin.bend as W
import ./AnySupply.bend as Any
import ./GenLaw.bend as GL
import ./PulvAny.bend as An
import ./PulvAny2.bend as Ay
import ./PulvSold.bend as So
import ./PulvTick.bend as Tk
import ./PulvTick2.bend as Tw
import ./PulvToil.bend as To
import ./Rate.bend as R

# The ticks of full work of both pulverizers over all ticks of the print of PulvPair, under Float timing.
# Written by explore/pulver/proof/goal2.py and pre.py.


# ---- One tick after another ----

def Settled(+ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, re))), 0n)), R.Rate{n, q1}, yes, gg), q1) && Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, re))), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, re))), 0n)), R.Rate{n, q1}, yes, gg)))

# The work of both keeps up with what is asked of both, but for 160 ticks.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +q: Nat) -> Data:
  T.Le(Nat.mul(2n, Nat.add(base, Nat.mul(ticks, x))), Nat.add(Nat.mul(1n, Nat.mul(q, k)), Nat.mul(160n, k)))

# What this tick adds. s0: the state before it, re: what comes of it.
def Got(+ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +yes: Bool, +s0: G.State, +re: G.After) -> Nat:
  GL.between(s0, GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, re)), 15n)

def Bound(+ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +yes: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +s0: G.State, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(Got(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, s0, re), GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, re)))), q))

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +got: Nat, +all: Nat, +q: Nat, +low: T.Le(all, Nat.add(Nat.add(got, g), q)), h: Sells(k, x, Nat.add(base, x), ticks, all)) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(got, g), q)):
  T.lin(T.Claim{T.Times{2n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.Times{1n, T.V{3n}}, T.Times{160n, T.V{4n}}}}, [T.Claim{T.Times{2n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.Times{1n, T.V{5n}}, T.Times{160n, T.V{4n}}}}, T.Claim{T.Times{1n, T.V{5n}}, T.Times{1n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(got, g), q), k), k, Nat.mul(all, k)], (h, (A.mul_le_mul_l(1n, Nat.mul(all, k), Nat.mul(Nat.add(Nat.add(got, g), q), k), A.mul_le_mul_r(all, Nat.add(Nat.add(got, g), q), k, low)), Unit{})), {==})

def prog0(x: W.St) -> U32:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}:
      p0

def prog1(x: W.St) -> U32:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}:
      p1

# With power, or with little behind.
def Cool(+warm: Bool, +k: Nat, y: W.Gh) -> Data:
  match y:
    case W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      M.Both(Tk.Brisk(warm, k, d0), Tk.Brisk(warm, k, d1))

def did_of(y: W.Gh, +had0: Nat, +had1: Nat) -> Nat:
  match y:
    case W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      Nat.add(Nat.add(y0, had0), Nat.add(y1, had1))

def work_sum(+g: Nat, +got: Nat, +y0: Nat, +y1: Nat, +h0: Nat, +h1: Nat, +low: T.Le(Nat.add(y0, y1), got)) -> T.Le(Nat.add(g, Nat.add(Nat.add(y0, h0), Nat.add(y1, h1))), Nat.add(Nat.add(got, g), Nat.add(h0, h1))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.Plus{T.V{5n}, T.V{0n}}, T.Plus{T.V{2n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{5n}}], [g, y0, h0, y1, h1, got], (low, Unit{}), {==})

# A tick that counts here is a full step for the law.
def full_step(y: Nat, +ps: U32, +p: U32, +f: Nat, +z: {0n == f : Nat}, h: P.Pace(M.Float{}, f, y, ps, p)) -> T.Le(y, Nat.add(M.ones(U32.is_eq(p, GL.paced(13421773, 536870912, ps))), 0n)):
  To.pace_low(y, ps, p, (%Equal.sym(Nat, 0n, f, z) : P.Pace(M.Float{}, _, y, ps, p); h))

def both_steps(+y0: Nat, +y1: Nat, +q0: U32, +p0: U32, +q1: U32, +p1: U32, +h0: T.Le(y0, Nat.add(M.ones(U32.is_eq(p0, GL.paced(13421773, 536870912, q0))), 0n)), +h1: T.Le(y1, Nat.add(M.ones(U32.is_eq(p1, GL.paced(13421773, 536870912, q1))), 0n))) -> T.Le(Nat.add(y0, y1), Nat.add(M.ones(U32.is_eq(p0, GL.paced(13421773, 536870912, q0))), Nat.add(M.ones(U32.is_eq(p1, GL.paced(13421773, 536870912, q1))), 0n))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{0n}}}, T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.K{0n}}}], [y0, y1, M.ones(U32.is_eq(p0, GL.paced(13421773, 536870912, q0))), M.ones(U32.is_eq(p1, GL.paced(13421773, 536870912, q1)))], (h0, (h1, Unit{})), {==})

def steps(x0: W.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, +lv: Nat, +now: Nat, +ob: Q.Order2, +s: U32, +sf: U32, +yes: Bool, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, h: M.Both(P.Pace(M.Float{}, f0, y0, prog0(x0), p0), P.Pace(M.Float{}, f1, y1, prog1(x0), p1))) ->
    T.Le(Nat.add(y0, y1), GL.between(Ay.state(x0, done0, l0, clock0, warm0), GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, G.After{Tw.state_of(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now), sold})), 15n)):
  match x0:
    case W.St{+a2, +m2, +q0, +t2, +a3, +m3, +q1, +t3, +b3, +r3, +w4, +i4, +u3, +w5, +i5, +i6, +sold0}:
      (h0, h1) = h
      both_steps(y0, y1, q0, p0, q1, p1, full_step(y0, q0, p0, f0, z0, h0), full_step(y1, q1, p1, f1, z1, h1))

def paces_of(+tk: B.Tick, +o1: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, good: W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, Nil{}, done)) ->
    M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, ps0, p0), P.Pace(M.Float{}, f1, y1, ps1, p1))):
  (all, (((s0, (d0_, (w0_, (pace0, chill0)))), (s1, (d1_, (w1_, (pace1, chill1))))), more)) = good
  +zs = {Tw.zeros(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, all) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})))}
  ((T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs), T.first({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs))), (pace0, pace1))

def works_by(+x0: W.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, +lv: Nat, +now: Nat, +ob: Q.Order2, +s: U32, +sf: U32, +yes: Bool, h: M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, prog0(x0), p0), P.Pace(M.Float{}, f1, y1, prog1(x0), p1)))) ->
    T.Le(Nat.add(y0, y1), GL.between(Ay.state(x0, done0, l0, clock0, warm0), GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, G.After{Tw.state_of(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now), sold})), 15n)):
  ((z0, z1), paces) = h
  steps(x0, done0, l0, clock0, warm0, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, lv, now, ob, s, sf, yes, z0, z1, paces)

def works(+x0: W.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +tk: B.Tick, +o1: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +j: Nat, +g: Nat, +lv: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, +now: Nat,
  +ob: Q.Order2, +s: U32, +sf: U32, +yes: Bool, +eq0: {ps0 == prog0(x0) : U32}, +eq1: {ps1 == prog1(x0) : U32}, good: W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, j, g, lv, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, Nil{}, done)) ->
    T.Le(Nat.add(y0, y1), GL.between(Ay.state(x0, done0, l0, clock0, warm0), GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(yes), 0n}}], 15n}, G.After{Tw.state_of(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now), sold})), 15n)):
  works_by(x0, done0, l0, clock0, warm0, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, lv, now, ob, s, sf, yes,
    (%eq0 : M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, _, p0), P.Pace(M.Float{}, f1, y1, prog1(x0), p1)))
      (%eq1 : M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both(P.Pace(M.Float{}, f0, y0, ps0, p0), P.Pace(M.Float{}, f1, y1, _, p1)))
        paces_of(tk, o1, v, vf, v1, v2, v4, k, j, g, lv, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, good))))


def morning(x2: W.St, y2: W.Gh, +ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +tk: B.Tick, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +had0: Nat, +had1: Nat, +lv: Nat, +done: +List<Nat>, +now: Nat, +x0: W.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +j: Nat, +ej: {j == Tw.left_of(now) : Nat}, +hc: T.Le(now, 19n),
  +good: W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, j, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg))), lv, Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1, x2, y2, Nil{}, done),
  +hs: Settled(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, gg, rest, G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}), then: @+tk:B.Tick -> @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+ps0:U32 -> @+had0:Nat -> @+ps1:U32 -> @+had1:Nat -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, q1) -> @+good:W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, ps0, had0, ps1, had1, x2, y2, Nil{}, done) -> @+cool:Cool(True{}, k, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(x2, done, l, clock, True{})), R.Rate{n, q1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(x2, done, l, clock, True{})), did_of(y2, had0, had1)))) -> Bound(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, rest, base, Nat.add(had0, had1), Ay.state(x0, done0, l0, clock0, warm0), G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}):
  match x2 y2:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      sells_on(k, x, base, Any.ticks(rest), GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now, True{})), Got(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, Ay.state(x0, done0, l0, clock0, warm0), G.After{Tw.state_of(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now), sold}), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now, True{})), Nat.add(Nat.add(y0, had0), Nat.add(y1, had1))), Nat.add(had0, had1),
        work_sum(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now, True{})), Got(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, Ay.state(x0, done0, l0, clock0, warm0), G.After{Tw.state_of(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now), sold}), y0, y1, had0, had1, works(x0, done0, l0, clock0, warm0, tk, o1, v, vf, v1, v2, v4, k, j, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg))), lv, Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, now, ob, s, sf, yes, {==}, {==}, good)),
        then(tk, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, lv, now, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg), Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1, hc,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg), q1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now, True{})), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg)), hs),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, q1, yes, gg) : W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, Tw.left_of(now), _, lv, Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, Nil{}, done)
            (%ej : W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, _, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg))), lv, Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, Nil{}, done)
              good)), (Unit{}, Unit{}),
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg), q1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, lv, now, True{})), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg)), hs)))

def evening(+ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +tk: B.Tick, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +was: Nat, +had0: Nat, +had1: Nat, +now: Nat, +x0: W.St, +done0: +List<Nat>, +l0: Nat, +clock0: Nat, +warm0: Bool, +j: Nat, +ej: {j == Tw.left_of(now) : Nat}, +hc: T.Le(now, 19n), +re: G.After,
  ev: Tw.Evening(M.Float{}, ob, tk, s, sf, o1, gp, v, vf, v1, v2, v4, k, j, Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg)), Nat.add(base, x), was, prog0(x0), had0, prog1(x0), had1, now, re), hs: Settled(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, gg, rest, re), then: @+tk:B.Tick -> @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+ps0:U32 -> @+had0:Nat -> @+ps1:U32 -> @+had1:Nat -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, q1) -> @+good:W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, ps0, had0, ps1, had1, x2, y2, Nil{}, done) -> @+cool:Cool(True{}, k, y2) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(x2, done, l, clock, True{})), R.Rate{n, q1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y9 => GL.work(y9)), rest, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(x2, done, l, clock, True{})), did_of(y2, had0, had1)))) -> Bound(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, rest, base, Nat.add(had0, had1), Ay.state(x0, done0, l0, clock0, warm0), re):
  (+lv, e1) = ev
  (+x2, e2) = e1
  (+y2, e3) = e2
  (+done, e4) = e3
  (+its, good) = e4
  %Equal.sym(G.After, re, G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}, its) : Bound(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, rest, base, Nat.add(had0, had1), Ay.state(x0, done0, l0, clock0, warm0), _)
  morning(x2, y2, ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, tk, yes, gg, rest, base, was, had0, had1, lv, done, now, x0, done0, l0, clock0, warm0, j, ej, hc, good, (%its : Settled(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, yes, gg, rest, _); hs), then)

# ---- The end ----

def adds_up(+k: Nat, +base: Nat, +y0: Nat, +had0: Nat, +y1: Nat, +had1: Nat, +h0: T.Le(base, Nat.add(Nat.mul(Nat.add(y0, had0), k), Nat.mul(80n, k))), +h1: T.Le(base, Nat.add(Nat.mul(Nat.add(y1, had1), k), Nat.mul(80n, k)))) -> T.Le(Nat.mul(2n, Nat.add(base, 0n)), Nat.add(Nat.mul(1n, Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k)), Nat.mul(160n, k))):
  T.lin(T.Claim{T.Times{2n, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.Times{1n, T.V{1n}}, T.Times{160n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{80n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.Times{80n, T.V{2n}}}}, T.Claim{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}], [base, Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k), k, Nat.mul(Nat.add(y0, had0), k), Nat.mul(Nat.add(y1, had1), k)], (h0, (h1, (A.le_of_eq(Nat.add(Nat.mul(Nat.add(y0, had0), k), Nat.mul(Nat.add(y1, had1), k)), Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k), Equal.sym(Nat, Nat.mul(Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)), k), Nat.add(Nat.mul(Nat.add(y0, had0), k), Nat.mul(Nat.add(y1, had1), k)), A.add_mul(Nat.add(y0, had0), Nat.add(y1, had1), k))), Unit{}))), {==})

def stop(+o1: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +tk: B.Tick, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +x: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +r: P.Ride, +low4: U32, +n4: Nat, +u: P.Ride, +low5: U32, +n5: Nat, +n6: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +y0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +y1: Nat, +e: Nat, +c5: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f4: Nat, +f5: Nat, +h6: Nat, +f7: Nat, +done: +List<Nat>, good: W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, j, g, l, base, was, ps0, had0, ps1, had1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, W.Gh{left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7}, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, Nat.add(Nat.add(y0, had0), Nat.add(y1, had1)))):
  (all, ((one0_, one1_), (ins, (outs, (room, sum))))) = good
  +zs = {Tw.zeros(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, all) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})))}
  +zr = {T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs) : M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}))}
  +one0 = {one0_ : M.Both(X.Side(k, g, Nat.add(P.len(r), l), Bool.not(b), a0, wait0, d0, e, f0, f4), W.Own(M.Float{}, tk, k, base, ps0, had0, p0, left0, wait0, d0, c0, y0, f0))}
  +one1 = {one1_ : M.Both(X.Side(k, g, Nat.add(P.len(r), l), b, a1, wait1, d1, e, f1, f4), W.Own(M.Float{}, tk, k, base, ps1, had1, p1, left1, wait1, d1, c1, y1, f1))}
  adds_up(k, base, y0, had0, y1, had1, Ay.one_did(M.Float{}, tk, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, e, f4, ps0, had0, p0, left0, wait0, d0, c0, y0, f0, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat})), zs), one0), Ay.one_did(M.Float{}, tk, k, g, base, Nat.add(P.len(r), l), b, a1, e, f4, ps1, had1, p1, left1, wait1, d1, c1, y1, f1, T.first({0n == f1 : Nat}, M.Both({0n == f4 : Nat}, {0n == f5 : Nat}), zr), one1))

# ---- For all arrivals ----


# Whatever comes, as long as less than one scrap is owed.
def runs(w0: +List<Any.Haul>, x2: W.St, y2: W.Gh, +ob: Q.Order2, +s: U32, +sf: U32, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +v1: Nat, +v2: Nat, +v4: Nat, +k: Nat, +rt: R.Rate, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +tk: B.Tick, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +ps0: U32, +had0: Nat, +ps1: U32, +had1: Nat, +gear: La.Gear(s, o1, gp, v, v1, v2, v4), +fast: W.Fast(sf, o1, gp, vf), +fits: Ay.Fits(k, c, n, q1, x),
  +hc: T.Le(clock, 19n), +low: T.Le(gg, q1), +good: W.Good(M.Float{}, tk, o1, v, vf, v1, v2, v4, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, ps0, had0, ps1, had1, x2, y2, Nil{}, done), +cool: Cool(warm, k, y2), +hs: M.Yes(Any.settles(GL.seen(w0, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(x2, done, l, clock, warm)), R.Rate{n, q1}, gg))) ->
    Sells(k, x, base, Any.ticks(w0), Nat.add(GL.gained(~(y9 => GL.work(y9)), w0, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, Ay.state(x2, done, l, clock, warm)), did_of(y2, had0, had1))):
  match w0 x2 y2:
    case Nil{} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      stop(o1, v, vf, v1, v2, v4, k, tk, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, ps0, had0, ps1, had1, x, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, good)
    case Con{+h, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold} W.Gh{+left0, +wait0, +d0, +c0, +y0, +left1, +wait1, +d1, +c1, +y1, +e, +c5, +z, +tag, +f0, +f1, +f4, +f5, +h6, +f7}:
      evening(ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, B.tick_of(B.later(clock), warm), Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), Nat.add(y0, had0), Nat.add(y1, had1), B.later(clock), W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold}, done, l, clock, warm, E.later(Tw.left_of(clock)),
        T.second({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}, {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}, T.first(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}, {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(Tw.left_of(clock)), 4n), T.Le(B.later(clock), 19n)), Tw.clock_on(clock, warm, hc))), T.second(T.Le(E.later(Tw.left_of(clock)), 4n), T.Le(B.later(clock), 19n), T.second(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}, {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(Tw.left_of(clock)), 4n), T.Le(B.later(clock), 19n)), Tw.clock_on(clock, warm, hc))), G.tick(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
        Tw.tick_ok(Any.head_bool(Any.brings_of(h)), clock, warm, tk, 15n, M.Float{}, ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, Any.head_bool(Any.brings_of(h)), gg)), x, l, base, was, ps0, had0, ps1, had1, a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6, sold, left0, wait0, d0, c0, y0, left1, wait1, d1, c1, y1, e, c5, z, tag, f0, f1, f4, f5, h6, f7, done, gear, fast, hc,
          Ay.fit_x(k, c, n, q1, x, fits), Ay.owed_most(k, c, n, q1, x, gg, fits, low), Ay.owing(Any.head_bool(Any.brings_of(h)), k, c, n, q1, x, gg, fits), T.first(Tk.Brisk(warm, k, d0), Tk.Brisk(warm, k, d1), cool), T.second(Tk.Brisk(warm, k, d0), Tk.Brisk(warm, k, d1), cool), good),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, q1}, _, gg), q1) && Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, rt}], 15n}, GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.tick(G.Plant{Q.parts(M.Float{}, ob, s, sf), [G.Feed{Some{4n}, Game.South{}, 6n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], 15n}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, q1}, _, gg)))
          hs),
        +tk3 => +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +ps3 => +had3 => +ps4 => +had4 => +hc3 => +low3 => +good3 => +cool3 => +hs3 =>
          runs(rest, x3, y3, ob, s, sf, o1, gp, v, vf, v1, v2, v4, k, rt, c, n, q1, x, tk3, l3, clock3, True{}, done3, gg3, base3, was3, ps3, had3, ps4, had4, gear, fast, fits, hc3, low3, good3, cool3, hs3))
