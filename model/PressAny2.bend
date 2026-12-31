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
import ./PressAny.bend as An
import ./PressOven.bend as Ov
import ./PressShare.bend as H
import ./PressTick.bend as Tk
import ./PressTick2.bend as Tw
import ./Rate.bend as R

# All ticks of the print of PressPair, for any arrivals that keep the guarantee.
# Written by explore/graphite/proof/pre.py from any2.src.


def state(x: W.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold}:
      G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked of each press in a tick, at most a tick k of
# work, and both together at most what the supply guarantees; c times one coal is 45 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(1n, k)), M.Both(T.Le(Nat.mul(2n, x), Nat.mul(1n, Nat.mul(c, n))), {Nat.mul(c, 1n+q1) == Nat.mul(45n, k) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, h: Fits(k, c, n, q1, x)) -> T.Le(x, Nat.mul(1n, k)):
  (a, (b, d)) = h
  a

def fit_n(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, h: Fits(k, c, n, q1, x)) -> T.Le(Nat.mul(2n, x), Nat.mul(c, n)):
  (a, (b, d)) = h
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Times{2n, T.V{0n}}, T.Times{1n, T.V{1n}}}], [x, Nat.mul(c, n)], (b, Unit{}), {==})

def fit_c(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, h: Fits(k, c, n, q1, x)) -> {Nat.mul(c, 1n+q1) == Nat.mul(45n, k) : Nat}:
  (a, (b, d)) = h
  d

def owed_most(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, q1, x), +low: T.Le(g, q1)) -> T.Le(Nat.mul(c, g), Nat.mul(45n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{45n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{45n, T.V{1n}}}], [Nat.mul(c, g), k, Nat.mul(c, 1n+q1)], (A.mul_le_mul_l(c, g, 1n+q1, A.le_trans(g, q1, 1n+q1, low, A.le_succ(q1))), (A.le_of_eq(Nat.mul(c, 1n+q1), Nat.mul(45n, k), fit_c(k, c, n, q1, x, h)), Unit{})), {==})

def owing(b: Bool, +k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, q1, x)) -> Tw.Owes(b, k, x, Nat.mul(c, g), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, b, g))):
  match b:
    case True{}:
      +s = {Nat.sub(Nat.add(n, g), 1n+q1) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{2n}, T.Times{45n, T.V{3n}}}}, [T.Claim{T.Times{2n, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{45n, T.V{3n}}}], [Nat.mul(c, g), x, Nat.mul(c, s), k, Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+q1)), Nat.mul(c, 1n+q1)], (fit_n(k, c, n, q1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+q1), An.sub_most(Nat.add(n, g), 1n+q1, A.le_or_gt(1n+q1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+q1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+q1)), A.mul_add(c, s, 1n+q1)), (A.le_of_eq(Nat.mul(c, 1n+q1), Nat.mul(45n, k), fit_c(k, c, n, q1, x, h)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Times{2n, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, c, n, q1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

# ---- W.One tick after another ----

def Settled(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(yes), 0n}}], gauge}, re))), 0n)), R.Rate{n, q1}, yes, gg), q1) && Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(yes), 0n}}], gauge}, re))), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(yes), 0n}}], gauge}, re))), 0n)), R.Rate{n, q1}, yes, gg)))

# What is sold keeps up with what is asked of both, but for 1080 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +sold: Nat) -> Data:
  T.Le(Nat.mul(2n, Nat.add(base, Nat.mul(ticks, x))), Nat.add(Nat.mul(90n, Nat.mul(sold, k)), Nat.mul(1080n, k)))

def Bound(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +yes: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(G.report_of(re), GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(yes), 0n}}], gauge}, re)))), q))

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Times{2n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{1080n, T.V{4n}}}}, [T.Claim{T.Times{2n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.Times{90n, T.V{5n}}, T.Times{1080n, T.V{4n}}}}, T.Claim{T.Times{90n, T.V{5n}}, T.Times{90n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(s2, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(s2, q)), k)], (h, (A.mul_le_mul_l(90n, Nat.mul(Nat.add(g, Nat.add(s2, q)), k), Nat.mul(Nat.add(Nat.add(s2, g), q), k), A.mul_le_mul_r(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q), k, An.sums(s2, g, q))), Unit{})), {==})


def morning(x2: W.St, y2: W.Gh, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +lv: Nat, +done: +List<Nat>, +now: Nat, +j: Nat, +ej: {j == Tw.left_of(now) : Nat}, +hc: T.Le(now, 19n),
  good: W.Good(t, o1, v, vf, k, j, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg))), lv, Nat.add(base, x), q, x2, y2, Nil{}, done),
  +hs: Settled(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, gg, rest, G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}), then: @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, q1) -> @+good:W.Good(t, o1, v, vf, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), R.Rate{n, q1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(Tw.sold_of(x2), was)))) -> Bound(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, rest, base, q, G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}):
  match x2 y2:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      sells_on(k, x, base, Any.ticks(rest), GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, done, lv, now, True{})), sold, q,
        then(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, lv, now, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg), Nat.add(base, x), q, hc,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg), q1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, done, lv, now, True{})), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg)), hs),
          (%An.kept_owed(Nat.is_le(5n, lv), c, n, q1, yes, gg) : W.Good(t, o1, v, vf, k, Tw.left_of(now), _, lv, Nat.add(base, x), q, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, Nil{}, done)
            (%ej : W.Good(t, o1, v, vf, k, _, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg))), lv, Nat.add(base, x), q, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, Nil{}, done)
              good)),
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg), q1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, done, lv, now, True{})), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, q1}, yes, gg)), hs)))

def evening(+t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +tk: B.Tick, +yes: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +now: Nat, +j: Nat, +ej: {j == Tw.left_of(now) : Nat}, +hc: T.Le(now, 19n), +re: G.After,
  ev: Tw.Evening(t, oa, ob, tk, s, sf, f5, al, o1, gp, v, vf, mid, k, j, Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, yes, gg)), Nat.add(base, x), q, now, re), hs: Settled(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, gg, rest, re), then: @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, q1) -> @+good:W.Good(t, o1, v, vf, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), R.Rate{n, q1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(Tw.sold_of(x2), was)))) -> Bound(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, rest, base, q, re):
  (+lv, e1) = ev
  (+x2, e2) = e1
  (+y2, e3) = e2
  (+done, e4) = e3
  (+its, good) = e4
  %Equal.sym(G.After, re, G.After{Tw.state_of(x2, done, lv, now), Tw.sold_of(x2)}, its) : Bound(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, rest, base, q, _)
  morning(x2, y2, t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, gg, rest, base, q, lv, done, now, j, ej, hc, good, (%its : Settled(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, yes, gg, rest, _); hs), then)

# ---- The end ----

def ends(a: Nat, +k: Nat, +base: Nat, +left: Nat, +d: Nat, +s: Nat, +u: Nat, +z: {0n == u : Nat}, +cap: H.Cap(a, k, u, d), h: S.Paid(k, base, left, d, s)) -> T.Le(base, Nat.add(Nat.mul(90n, Nat.mul(s, k)), Nat.mul(210n, k))):
  match a:
    case 0n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{210n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{90n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Times{120n, T.V{2n}}}], [base, Nat.mul(s, k), k, Nat.mul(left, k), d], (h, (cap, Unit{})), {==})
    case 1n:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{210n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{90n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Times{120n, T.V{2n}}}], [base, Nat.mul(s, k), k, Nat.mul(left, k), d], (h, (cap, Unit{})), {==})
    case 2n+b:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{210n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{90n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Plus{T.Times{120n, T.V{2n}}, T.V{5n}}}, T.Claim{T.V{5n}, T.Times{0n, T.V{2n}}}], [base, Nat.mul(s, k), k, Nat.mul(left, k), d, Nat.mul(u, k)], (h, (cap, (A.mul_le_mul_r(u, 0n, k, (%z : T.Le(_, 0n); {==})), Unit{}))), {==})

def ride_few(u: P.Ride) -> T.Le(P.len(u), 3n):
  match u:
    case P.R0{}:
      {==}
    case P.R1{x}:
      {==}
    case P.R2{x, y}:
      {==}
    case P.R3{x, y, z}:
      {==}

def few_held(+u: P.Ride, +m0: Nat, +m1: Nat, +c0: Nat, +c1: Nat, +q: Nat, +h: T.Le(Nat.add(m0, m1), 3n), +sum: T.Le(Nat.add(c0, c1), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), q)))) -> T.Le(Nat.add(c0, c1), Nat.add(6n, q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{6n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{2n}}}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{3n}}], [c0, c1, q, P.len(u), m0, m1], (sum, (h, (ride_few(u), Unit{}))), {==})

def adds_up(+k: Nat, +base: Nat, +c0: Nat, +c1: Nat, +q: Nat, +few: T.Le(Nat.add(c0, c1), Nat.add(6n, q)), +h0: T.Le(base, Nat.add(Nat.mul(90n, Nat.mul(c0, k)), Nat.mul(210n, k))), +h1: T.Le(base, Nat.add(Nat.mul(90n, Nat.mul(c1, k)), Nat.mul(210n, k)))) -> T.Le(Nat.mul(2n, Nat.add(base, 0n)), Nat.add(Nat.mul(90n, Nat.mul(q, k)), Nat.mul(1080n, k))):
  T.lin(T.Claim{T.Times{2n, T.Plus{T.V{0n}, T.K{0n}}}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{1080n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{210n, T.V{2n}}}}, T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{4n}}, T.Times{210n, T.V{2n}}}}, T.Claim{T.Times{90n, T.Plus{T.V{3n}, T.V{4n}}}, T.Times{90n, T.V{5n}}}, T.Claim{T.Times{90n, T.V{5n}}, T.Times{90n, T.V{6n}}}, T.Claim{T.Times{90n, T.V{6n}}, T.Times{90n, T.Plus{T.Times{6n, T.V{2n}}, T.V{1n}}}}], [base, Nat.mul(q, k), k, Nat.mul(c0, k), Nat.mul(c1, k), Nat.mul(Nat.add(c0, c1), k), Nat.mul(Nat.add(6n, q), k)], (h0, (h1, (A.mul_le_mul_l(90n, Nat.add(Nat.mul(c0, k), Nat.mul(c1, k)), Nat.mul(Nat.add(c0, c1), k), A.le_of_eq(Nat.add(Nat.mul(c0, k), Nat.mul(c1, k)), Nat.mul(Nat.add(c0, c1), k), Equal.sym(Nat, Nat.mul(Nat.add(c0, c1), k), Nat.add(Nat.mul(c0, k), Nat.mul(c1, k)), A.add_mul(c0, c1, k)))), (A.mul_le_mul_l(90n, Nat.mul(Nat.add(c0, c1), k), Nat.mul(Nat.add(6n, q), k), A.mul_le_mul_r(Nat.add(c0, c1), Nat.add(6n, q), k, few)), (A.mul_le_mul_l(90n, Nat.mul(Nat.add(6n, q), k), Nat.add(Nat.mul(6n, k), Nat.mul(q, k)), A.le_of_eq(Nat.mul(Nat.add(6n, q), k), Nat.add(Nat.mul(6n, k), Nat.mul(q, k)), A.add_mul(6n, q, k))), Unit{}))))), {==})

def done_one(+t: M.Timing, +k: Nat, +g: Nat, +base: Nat, +m: Nat, +y: Bool, +a: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +e: Nat, +f: Nat, +f4: Nat, +z: {0n == f : Nat}, h: W.One(t, k, g, base, m, y, a, p, left, wait, d, c, e, f, f4)) ->
    T.Le(base, Nat.add(Nat.mul(90n, Nat.mul(c, k)), Nat.mul(210n, k))):
  ((one, ((line, cap), more)), (paid, rest)) = h
  ends(a, k, base, left, d, c, f, z, cap, paid)

def stop(+t: M.Timing, +o1: U32, +v: Nat, +vf: Nat, +k: Nat, +j: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +x: Nat, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +b: Bool, +u: P.Ride, +low3: U32, +n3: Nat, +r: P.Ride, +low4: U32, +n4: Nat, +n5: Nat, +sold: Nat, +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat, +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat, +e: Nat, +eo: Nat, +z: Nat, +tag: Nat, +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat, +done: +List<Nat>, good: W.Good(t, o1, v, vf, k, j, g, l, base, was, W.St{a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold}, W.Gh{left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6}, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, Nat.add(sold, was))):
  (all, ((one0_, one1_), (ins, (outs, (room, sum))))) = good
  +zs = {Tw.zeros(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, done, all) : M.Both({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})))}
  +zr = {T.second({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs) : M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}))}
  +z3 = {T.first({0n == f3 : Nat}, {0n == f4 : Nat}, T.second({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}), zr)) : {0n == f3 : Nat}}
  +one0 = {one0_ : W.One(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4)}
  +one1 = {one1_ : W.One(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4)}
  adds_up(k, base, c0, c1, Nat.add(sold, was),
    few_held(u, m0, m1, c0, c1, Nat.add(sold, was),
      E.holds_few(P.len(u), m0, m1, j, tag, z, eo, wait0, f0, f0, wait1, f1, f1, f3, (%z3 : T.Le(_, 1n); {==}),
        Ov.other_wait(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4, one0), Ov.other_wait(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4, one1), room), sum),
    done_one(t, k, g, base, Nat.add(P.len(r), l), Bool.not(b), a0, p0, left0, wait0, d0, c0, e, f0, f4, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat})), zs), one0),
    done_one(t, k, g, base, Nat.add(P.len(r), l), b, a1, p1, left1, wait1, d1, c1, e, f1, f4, T.first({0n == f1 : Nat}, M.Both({0n == f3 : Nat}, {0n == f4 : Nat}), zr), one1))

# ---- For all arrivals ----


# Whatever comes, as long as less than one coal is owed.
def runs(w: +List<Any.Haul>, x2: W.St, y2: W.Gh, +t: M.Timing, +oa: P.Order2, +ob: P.Order2, +s: U32, +sf: U32, +f5: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +gear: W.Slow(s, o1, gp, v, mid), +fast: W.Fast(sf, o1, gp, vf), +fits: Fits(k, c, n, q1, x),
  +hc: T.Le(clock, 19n), +low: T.Le(gg, q1), +good: W.Good(t, o1, v, vf, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done), +hs: M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(x2, done, l, clock, warm)), R.Rate{n, q1}, gg))) ->
    Sells(k, x, base, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, state(x2, done, l, clock, warm)), Nat.add(Tw.sold_of(x2), was))):
  match w x2 y2:
    case Nil{} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      stop(t, o1, v, vf, k, Tw.left_of(clock), Nat.mul(c, gg), l, base, was, x, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, done, good)
    case Con{+h, +rest} W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +u, +low3, +n3, +r, +low4, +n4, +n5, +sold} W.Gh{+left0, +wait0, +d0, +c0, +left1, +wait1, +d1, +c1, +e, +eo, +z, +tag, +f0, +f1, +f3, +f4, +h5, +f6}:
      evening(t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, B.tick_of(B.later(clock), warm), Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), B.later(clock), E.later(Tw.left_of(clock)),
        T.second({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}, {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}, T.first(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}, {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(Tw.left_of(clock)), 4n), T.Le(B.later(clock), 19n)), Tw.clock_on(clock, warm, hc))),
        T.second(T.Le(E.later(Tw.left_of(clock)), 4n), T.Le(B.later(clock), 19n), T.second(M.Both({B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(E.later(Tw.left_of(clock)), 0n) : Bool}, {E.later(Tw.left_of(clock)) == Tw.left_of(B.later(clock)) : Nat}), M.Both(T.Le(E.later(Tw.left_of(clock)), 4n), T.Le(B.later(clock), 19n)), Tw.clock_on(clock, warm, hc))), G.tick(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
        Tw.tick_ok(Any.head_bool(Any.brings_of(h)), clock, warm, gauge, t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, Any.head_bool(Any.brings_of(h)), gg)), x, l, base, was, a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5, sold, left0, wait0, d0, c0, left1, wait1, d1, c1, e, eo, z, tag, f0, f1, f3, f4, h5, f6, done, gear, fast, hc,
          fit_x(k, c, n, q1, x, fits), owed_most(k, c, n, q1, x, gg, fits, low), owing(Any.head_bool(Any.brings_of(h)), k, c, n, q1, x, gg, fits), good),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, q1}, _, gg), q1) && Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, q1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{Q.parts(t, oa, ob, s, sf, f5, al), [G.Feed{Some{4n}, Game.South{}, 5n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, u, low3, n3, r, low4, n4, n5), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, q1}, _, gg)))
          hs),
        +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +hc3 => +low3 => +good3 => +hs3 => runs(rest, x3, y3, t, oa, ob, s, sf, f5, al, o1, gp, v, vf, mid, k, rt, gauge, c, n, q1, x, l3, clock3, True{}, done3, gg3, base3, was3, gear, fast, fits, hc3, low3, good3, hs3))
