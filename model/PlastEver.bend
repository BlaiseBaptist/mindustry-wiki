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
import ./PlastDay.bend as Dy
import ./PlastEve.bend as E
import ./Rate.bend as Ra

# All ticks of the print of PlastPair, for any arrivals that keep the guarantee.
# Written by explore/plast/proof/pre.py from ever.src.


def state(x: W.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold}:
      G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked for in a tick, at most the work of both in a tick
# and at most what the supply guarantees; c times one titanium is 30 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(2n, k)), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(30n, Nat.mul(1n, k)) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(2n, k)):
  (a, (b, d)) = h
  a

def fit_n(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(c, n)):
  (a, (b, d)) = h
  b

def fit_c(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> {Nat.mul(c, 1n+p1) == Nat.mul(30n, Nat.mul(1n, k)) : Nat}:
  (a, (b, d)) = h
  d

# ---- What is owed ----


def owed_most(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x), +low: T.Le(g, p1)) -> T.Le(Nat.mul(c, g), Nat.mul(30n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{30n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{30n, T.Times{1n, T.V{1n}}}}], [Nat.mul(c, g), k, Nat.mul(c, 1n+p1)], (A.mul_le_mul_l(c, g, 1n+p1, A.le_trans(g, p1, 1n+p1, low, A.le_succ(p1))), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(30n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{})), {==})

def sub_most(+a: Nat, +b: Nat, or: {Nat.is_le(b, a) == True{} : Bool} | {Nat.is_lt(a, b) == True{} : Bool}) -> T.Le(a, Nat.add(Nat.sub(a, b), b)):
  match or:
    case Inl{y}:
      %A.add_comm(b, Nat.sub(a, b)) : T.Le(a, _)
      %Equal.sym(Nat, Nat.add(b, Nat.sub(a, b)), a, A.add_sub_of_le(b, a, y)) : T.Le(a, _)
      A.le_refl(a)
    case Inr{y}:
      A.le_trans(a, b, Nat.add(Nat.sub(a, b), b), A.lt_le(a, b, y), A.le_add_l(Nat.sub(a, b), b))

def owing(b: Bool, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x)) -> S.Owing(M.ones(b), k, x, Nat.mul(c, g), Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, g))):
  match b:
    case True{}:
      +s = {Nat.sub(Nat.add(n, g), 1n+p1) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{30n, T.Times{1n, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{30n, T.Times{1n, T.V{3n}}}}], [Nat.mul(c, g), x, Nat.mul(c, s), k, Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+p1)), Nat.mul(c, 1n+p1)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+p1), sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+p1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+p1)), A.mul_add(c, s, 1n+p1)), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(30n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{30n, T.K{0n}}}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

def kept_owed(full: Bool, +c: Nat, +n: Nat, +p1: Nat, +b: Bool, +g: Nat) -> {E.kept(full, Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, g))) == Nat.mul(c, Any.owed(full, Ra.Rate{n, p1}, b, g)) : Nat}:
  match full:
    case True{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case False{}:
      {==}

# ---- One tick after another ----

def Settled(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, re))), 0n)), Ra.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, re))), Ra.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, re))), 0n)), Ra.Rate{n, p1}, b, gg)))

# What is sold keeps up with what is asked for, but for 930 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +sold: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(60n, Nat.mul(sold, k)), Nat.mul(930n, k)))

# And the ticks worked, but for 450.
def Toils(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +worked: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(worked, k), Nat.mul(450n, k)))

# Under Nominal what is sold counts, under Float what is worked.
def Tally(t: M.Timing, +k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +sold: Nat, +worked: Nat) -> Data:
  match t:
    case M.Nominal{}:
      Sells(k, x, base, ticks, sold)
    case M.Float{}:
      Toils(k, x, base, ticks, worked)

# The makers whose work counts: the compressors, number 5.
def Counted(t: M.Timing, +gauge: Nat) -> Data:
  match t:
    case M.Nominal{}:
      Unit
    case M.Float{}:
      {gauge == 5n : Nat}

# xs: the blocks before the tick. q was sold before it, wq worked.
def Bound(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +cl: Nat, +wa: Bool, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +wq: Nat, +re: G.After) -> Data:
  Tally(t, k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(G.report_of(re), GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, re)))), q),
    Nat.add(Nat.add(GL.between(G.State{xs, od, ls, cl, wa, False{}}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, re)), gauge), GL.gained(~(y => GL.work(y)), rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, re)))), wq))

def sums(+s2: Nat, +g: Nat, +q: Nat) -> T.Le(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, [], [g, s2, q], Unit{}, {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{60n, T.V{3n}}, T.Times{930n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{60n, T.V{5n}}, T.Times{930n, T.V{4n}}}}, T.Claim{T.Times{60n, T.V{5n}}, T.Times{60n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(s2, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(s2, q)), k)], (h, (A.mul_le_mul_l(60n, Nat.mul(Nat.add(g, Nat.add(s2, q)), k), Nat.mul(Nat.add(Nat.add(s2, g), q), k), A.mul_le_mul_r(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q), k, sums(s2, g, q))), Unit{})), {==})

# y0, y1: what each of the two worked in the tick.
def sums2(+y0: Nat, +y1: Nat, +g: Nat, +q: Nat) -> T.Le(Nat.add(g, Nat.add(y0, Nat.add(y1, q))), Nat.add(Nat.add(Nat.add(y0, Nat.add(y1, 0n)), g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.K{0n}}}, T.V{0n}}, T.V{3n}}}, [], [g, y0, y1, q], Unit{}, {==})

def toils_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +y0: Nat, +y1: Nat, +q: Nat, h: Toils(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(y0, Nat.add(y1, q))))) -> Toils(k, x, base, 1n+ticks, Nat.add(Nat.add(Nat.add(y0, Nat.add(y1, 0n)), g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{450n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{5n}, T.Times{450n, T.V{4n}}}}, T.Claim{T.V{5n}, T.V{3n}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(Nat.add(y0, Nat.add(y1, 0n)), g), q), k), k, Nat.mul(Nat.add(g, Nat.add(y0, Nat.add(y1, q))), k)], (h, (A.mul_le_mul_r(Nat.add(g, Nat.add(y0, Nat.add(y1, q))), Nat.add(Nat.add(Nat.add(y0, Nat.add(y1, 0n)), g), q), k, sums2(y0, y1, g, q)), Unit{})), {==})

def turns_is(r: P.Ride, u: P.Ride, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +low5: U32, +n5: Nat, +low6: U32, +n6: Nat, +n7: Nat) -> {GL.turns(Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7)) == [GL.Turn{P.press(), p0}, GL.Turn{P.press(), p1}] : +List<GL.Turn>}:
  match r u:
    case P.R0{} P.R0{}:
      {==}
    case P.R0{} P.R1{y1}:
      {==}
    case P.R0{} P.R2{y1, y2}:
      {==}
    case P.R0{} P.R3{y1, y2, y3}:
      {==}
    case P.R1{x1} P.R0{}:
      {==}
    case P.R1{x1} P.R1{y1}:
      {==}
    case P.R1{x1} P.R2{y1, y2}:
      {==}
    case P.R1{x1} P.R3{y1, y2, y3}:
      {==}
    case P.R2{x1, x2} P.R0{}:
      {==}
    case P.R2{x1, x2} P.R1{y1}:
      {==}
    case P.R2{x1, x2} P.R2{y1, y2}:
      {==}
    case P.R2{x1, x2} P.R3{y1, y2, y3}:
      {==}
    case P.R3{x1, x2, x3} P.R0{}:
      {==}
    case P.R3{x1, x2, x3} P.R1{y1}:
      {==}
    case P.R3{x1, x2, x3} P.R2{y1, y2}:
      {==}
    case P.R3{x1, x2, x3} P.R3{y1, y2, y3}:
      {==}

# The compressors' steps, as the law counts work.
def step_is(+xs: +List<G.Cell>, +ys: +List<G.Cell>, +q0: U32, +q1: U32, +p0: U32, +p1: U32, +gauge: Nat, +ex: {GL.turns(xs) == [GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{P.press(), p0}, GL.Turn{P.press(), p1}] : +List<GL.Turn>}, +five: {gauge == 5n : Nat}) -> {GL.worked(GL.turns(xs), GL.turns(ys), gauge) == Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), 0n)) : Nat}:
  %Equal.sym(+List<GL.Turn>, GL.turns(xs), [GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}], ex) : {GL.worked(_, GL.turns(ys), gauge) == Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), 0n)) : Nat}
  %Equal.sym(+List<GL.Turn>, GL.turns(ys), [GL.Turn{P.press(), p0}, GL.Turn{P.press(), p1}], ey) : {GL.worked([GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}], _, gauge) == Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), 0n)) : Nat}
  %Equal.sym(Nat, gauge, 5n, five) : {GL.worked([GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}], [GL.Turn{P.press(), p0}, GL.Turn{P.press(), p1}], _) == Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), 0n)) : Nat}
  {==}

def tally_on(t: M.Timing, +k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, +gw: Nat, +wq: Nat, +xs: +List<G.Cell>, +ys: +List<G.Cell>, +q0: U32, +q1: U32, +p0: U32, +p1: U32, +gauge: Nat, +ex: {GL.turns(xs) == [GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{P.press(), p0}, GL.Turn{P.press(), p1}] : +List<GL.Turn>}, counted: Counted(t, gauge),
  h: Tally(t, k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)), Nat.add(gw, Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), wq))))) -> Tally(t, k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q), Nat.add(Nat.add(GL.worked(GL.turns(xs), GL.turns(ys), gauge), gw), wq)):
  match t:
    case M.Nominal{}:
      sells_on(k, x, base, ticks, g, s2, q, h)
    case M.Float{}:
      %Equal.sym(Nat, GL.worked(GL.turns(xs), GL.turns(ys), gauge), Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), 0n)), step_is(xs, ys, q0, q1, p0, p1, gauge, ex, ey, counted)) : Toils(k, x, base, 1n+ticks, Nat.add(Nat.add(_, gw), wq))
      toils_on(k, x, base, ticks, gw, C.worked(q0, p0), C.worked(q1, p1), wq, h)

def pa_of(x: W.St) -> U32:
  match x:
    case W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}:
      p0

def pb_of(x: W.St) -> U32:
  match x:
    case W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}:
      p1

def d_of(y: W.Gh) -> Nat:
  match y:
    case W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}:
      d


def morning(x2: W.St, y2: W.Gh, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +cl: Nat, +wa: Bool, +q0: U32, +q1: U32, +ex: {GL.turns(xs) == [GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}] : +List<GL.Turn>}, +counted: Counted(t, gauge), +wm: Bool, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +wq: Nat, +lv: Nat, +done: +List<Nat>, +clock: Nat, +same: {H.after(Dy.left_of(clock)) == Dy.left_of(B.later(clock)) : Nat}, +still: T.Le(B.later(clock), 19n),
  good: W.Good(t, wm, o1, v5, v6, k, H.after(Dy.left_of(clock)), E.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), q, wq, q0, q1, x2, y2, Nil{}, done),
  +hs: Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, G.After{E.state_of(x2, done, lv, B.later(clock)), E.sold_of(x2)}), then: @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+wm:Bool -> @+ws:Nat -> @+q0:U32 -> @+q1:U32 -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, p1) -> @+good:W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Ra.Rate{n, p1}, gg)) -> Tally(t, k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(E.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(C.worked(q0, pa_of(x2)), Nat.add(C.worked(q1, pb_of(x2)), ws))))) -> Bound(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, b, rest, base, q, wq, G.After{E.state_of(x2, done, lv, B.later(clock)), E.sold_of(x2)}):
  match x2 y2:
    case W.St{+a0, +m0, +pp0, +t0, +a1, +m1, +pp1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold} W.Gh{+la, +wa1, +lb, +wb, +d, +i, +e5, +c1, +z, +ready, +e6, +f0, +f1, +f5, +f6, +h7, +f8}:
      tally_on(t, k, x, base, Any.ticks(rest), GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, done, lv, B.later(clock), True{})), sold, q, GL.gained(~(y => GL.work(y)), rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, done, lv, B.later(clock), True{})), wq,
        xs, Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), q0, q1, pp0, pp1, gauge, ex, turns_is(r, u, a0, m0, pp0, t0, a1, m1, pp1, t1, low5, n5, low6, n6, n7), counted,
        then(W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8}, lv, B.later(clock), done, Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg), Nat.add(base, x), q, wm, wq, q0, q1, still,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, done, lv, B.later(clock), True{})), Ra.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg)), hs),
          (%kept_owed(Nat.is_le(5n, lv), c, n, p1, b, gg) : W.Good(t, wm, o1, v5, v6, k, Dy.left_of(B.later(clock)), _, lv, Nat.add(base, x), q, wq, q0, q1, W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8}, Nil{}, done)
            (%same : W.Good(t, wm, o1, v5, v6, k, _, E.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), q, wq, q0, q1, W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8}, Nil{}, done)
              good)),
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, done, lv, B.later(clock), True{})), Ra.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg)), hs)))

def evening(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +cl: Nat, +wa: Bool, +q0: U32, +q1: U32, +ex: {GL.turns(xs) == [GL.Turn{P.press(), q0}, GL.Turn{P.press(), q1}] : +List<GL.Turn>}, +counted: Counted(t, gauge), +warm: Bool, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +wq: Nat, +clock: Nat, +same: {H.after(Dy.left_of(clock)) == Dy.left_of(B.later(clock)) : Nat}, +still: T.Le(B.later(clock), 19n), +re: G.After,
  ev: E.Evening(t, oa, ob, B.tick_of(B.later(clock), warm), s5, s6, f7, al, o1, gp, v5, v6, k, H.after(Dy.left_of(clock)), Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, gg)), Nat.add(base, x), q, wq, q0, q1, B.later(clock), re), hs: Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, re), then: @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+wm:Bool -> @+ws:Nat -> @+q0:U32 -> @+q1:U32 -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, p1) -> @+good:W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Ra.Rate{n, p1}, gg)) -> Tally(t, k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(E.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(C.worked(q0, pa_of(x2)), Nat.add(C.worked(q1, pb_of(x2)), ws))))) -> Bound(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, b, rest, base, q, wq, re):
  (+lv, u1) = ev
  (+x2, u2) = u1
  (+y2, u3) = u2
  (+done, u4) = u3
  (+its, good) = u4
  %Equal.sym(G.After, re, G.After{E.state_of(x2, done, lv, B.later(clock)), E.sold_of(x2)}, its) : Bound(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, b, rest, base, q, wq, _)
  morning(x2, y2, t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, q0, q1, ex, counted, warm, b, gg, rest, base, q, wq, lv, done, clock, same, still, good, (%its : Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, _); hs), then)

# ---- What is still owed after the tick is less than one titanium ----

def as_ticks(+k: Nat, +y: Nat, +h: T.Le(y, Nat.mul(30n, k))) -> T.Le(y, Nat.mul(30n, Nat.mul(1n, k))):
  T.lin(T.Claim{T.V{0n}, T.Times{30n, T.Times{1n, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Times{30n, T.V{1n}}}], [y, k], (h, Unit{}), {==})

def low_kept(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +full: Bool, +fits: Fits(k, c, n, p1, x), +h: T.Le(Any.owed(full, Ra.Rate{n, p1}, b, gg), p1)) -> T.Le(E.kept(full, Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, gg))), Nat.mul(30n, Nat.mul(1n, k))):
  %Equal.sym(Nat, E.kept(full, Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, gg))), Nat.mul(c, Any.owed(full, Ra.Rate{n, p1}, b, gg)), kept_owed(full, c, n, p1, b, gg)) : T.Le(_, Nat.mul(30n, Nat.mul(1n, k)))
  as_ticks(k, Nat.mul(c, Any.owed(full, Ra.Rate{n, p1}, b, gg)), owed_most(k, c, n, p1, x, Any.owed(full, Ra.Rate{n, p1}, b, gg), fits, h))

def knows_at(w: G.Work, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +now: Nat, +lv: Nat, +hs: Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, G.close(G.Pour{[lv], w}, now, False{}))) -> T.Le(Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg), p1):
  match w:
    case G.Work{+cs, +dn, +rs, +so, +fa, +fb}:
      M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(b), 0n}}], gauge}, G.close(G.Pour{[lv], G.Work{cs, dn, rs, so, fa, fb}}, now, False{})))), Ra.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), Ra.Rate{n, p1}, b, gg)), hs)

def knows(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +now: Nat, +re: G.After, +fits: Fits(k, c, n, p1, x), +hs: Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, re)) -> E.Known(k, Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, b, gg)), now, re):
  +lv => +w => +e => low_kept(k, c, n, p1, x, b, gg, Nat.is_le(5n, lv), fits, knows_at(w, t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, now, lv, (%e : Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, b, gg, rest, _); hs)))

# ---- The end ----

def three_most(g: Nat, +h: T.Le(Nat.mul(170n, g), 360n)) -> T.Le(1n+g, 3n):
  match g:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n+x:
      Empty.absurd(T.Le(4n+x, 3n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{170n, T.Plus{T.K{3n}, T.V{0n}}}, T.K{360n}}], [x], (h, Unit{}), {==})))

def ten(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(Nat.mul(10n, a), Nat.mul(10n, b)):
  A.mul_le_mul_l(10n, a, b, h)

# At most three plastanium wait in the compressors.
def waits(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +most: T.Le(Nat.mul(10n, z), 360n), x: H.Held(h, ready, c, z, j, m, f0, q, f1)) -> T.Le(h, 3n):
  match h ready:
    case 0n ready:
      {==}
    case 1n++g False{}:
      three_most(g, T.lin(T.Claim{T.Times{170n, T.V{0n}}, T.K{360n}}, [T.Claim{T.Times{10n, T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.K{5n}}}}, T.Times{10n, T.V{2n}}}, T.Claim{T.Times{10n, T.V{2n}}, T.K{360n}}], [g, c, z], (ten(Nat.add(Nat.mul(17n, g), Nat.add(c, 5n)), z, x), (most, Unit{})), {==}))
    case 1n++g True{}:
      (a, (b, d)) = x
      three_most(g, T.lin(T.Claim{T.Times{170n, T.V{0n}}, T.K{360n}}, [T.Claim{T.Times{10n, T.Plus{T.Times{17n, T.V{0n}}, T.V{1n}}}, T.Times{10n, T.V{2n}}}, T.Claim{T.Times{10n, T.V{2n}}, T.K{360n}}], [g, j, z], (ten(Nat.add(Nat.mul(17n, g), j), z, b), (most, Unit{})), {==}))

def slack_most(+z: Nat, +wa: Nat, +wb: Nat, +f0: Nat, +f1: Nat, +la: Nat, +lb: Nat, +ha: T.Le(1n+wa, la), +hb: T.Le(1n+wb, lb), +a60: T.Le(la, 60n), +b60: T.Le(lb, 60n), h: H.Slack(z, wa, wb, f0, f1)) -> T.Le(Nat.mul(10n, z), 360n):
  T.lin(T.Claim{T.Times{10n, T.V{0n}}, T.K{360n}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{3n}, T.V{4n}}}, T.K{6n}}}, T.Claim{T.Times{3n, T.V{3n}}, T.K{177n}}, T.Claim{T.Times{3n, T.V{4n}}, T.K{177n}}], [z, f0, f1, wa, wb], (h, (A.mul_le_mul_l(3n, wa, 59n, T.lin(T.Claim{T.V{0n}, T.K{59n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{60n}}], [wa, la], (ha, (a60, Unit{})), {==})), (A.mul_le_mul_l(3n, wb, 59n, T.lin(T.Claim{T.V{0n}, T.K{59n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{60n}}], [wb, lb], (hb, (b60, Unit{})), {==})), Unit{}))), {==})

def len_three(r: P.Ride) -> T.Le(P.len(r), 3n):
  match r:
    case P.R0{}:
      {==}
    case P.R1{x}:
      {==}
    case P.R2{x, y}:
      {==}
    case P.R3{x, y, z}:
      {==}

def sure_a(+k: Nat, +g: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, h: Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1)) -> T.Le(la, 60n):
  (((x, ((y, z), w)), sb), more) = h
  z

def sure_b(+k: Nat, +g: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, h: Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1)) -> T.Le(lb, 60n):
  ((sa, (x, ((y, z), w))), more) = h
  z

def capped(+k: Nat, +g: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +z0: {0n == f0 : Nat}, +z1: {0n == f1 : Nat}, h: Bl.Bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1)) -> T.Le(d, Nat.mul(450n, k)):
  Bl.end(k, g, l, a0, a1, la, lb, n, d, i, Dy.idle_bal(k, g, l, a0, a1, la, lb, n, d, i, f0, f1, z0, z1, h))

def six_more(+n: Nat, +m: Nat, +s: Nat, +hn: T.Le(n, 3n), +hm: T.Le(m, 3n)) -> T.Le(Nat.add(n, Nat.add(m, s)), Nat.add(6n, s)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.K{6n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.K{3n}}, T.Claim{T.V{1n}, T.K{3n}}], [n, m, s], (hn, (hm, Unit{})), {==})

def ends(t: M.Timing, +k: Nat, +x: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +n: Nat, +m: Nat, +s: Nat, +ws: Nat, +q0: U32, +p0: U32, +q1: U32, +p1: U32, +hn: T.Le(n, 3n), +hm: T.Le(m, 3n), +cap: T.Le(d, Nat.mul(450n, k)),
  h: Ca.Pay(t, k, base, la, lb, d, Nat.add(n, Nat.add(m, s)), ws, q0, p0, 0n, q1, p1, 0n)) -> Tally(t, k, x, base, 0n, Nat.add(0n, s), Nat.add(0n, Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)))):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{60n, T.V{1n}}, T.Times{930n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{60n, T.V{3n}}, T.Times{570n, T.V{2n}}}}, T.Claim{T.Times{60n, T.V{3n}}, T.Times{60n, T.Plus{T.Times{6n, T.V{2n}}, T.V{1n}}}}], [base, Nat.mul(s, k), k, Nat.mul(Nat.add(n, Nat.add(m, s)), k)], (Ca.paid_end(k, base, la, lb, d, Nat.add(n, Nat.add(m, s)), cap, h), (A.mul_le_mul_l(60n, Nat.mul(Nat.add(n, Nat.add(m, s)), k), Nat.add(Nat.mul(6n, k), Nat.mul(s, k)), A.le_trans(Nat.mul(Nat.add(n, Nat.add(m, s)), k), Nat.mul(Nat.add(6n, s), k), Nat.add(Nat.mul(6n, k), Nat.mul(s, k)),
          A.mul_le_mul_r(Nat.add(n, Nat.add(m, s)), Nat.add(6n, s), k, six_more(n, m, s, hn, hm)), A.le_of_eq(Nat.mul(Nat.add(6n, s), k), Nat.add(Nat.mul(6n, k), Nat.mul(s, k)), A.add_mul(6n, s, k)))), Unit{})), {==})
    case M.Float{}:
      (same, toil) = h
      +w0 = {C.worked(q0, p0) : Nat}
      +w1 = {C.worked(q1, p1) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Times{450n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{450n, T.V{2n}}}}], [base, Nat.mul(Nat.add(w0, Nat.add(w1, ws)), k), k], (Ca.toil_end(k, base, d, Nat.add(w0, Nat.add(w1, ws)), cap, toil), Unit{}), {==})

def stop_by(+t: M.Timing, +wm: Bool, +o1: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +x: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, zs: M.Both(M.Both({0n == f0 : Nat}, {0n == f1 : Nat}), M.Both({0n == f5 : Nat}, {0n == f6 : Nat})), core: W.Core(t, wm, k, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, P.len(r), Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), la, wa, lb, wb, d, i, f0, f1), outw: W.Outward(o1, v6, j, u, low6, m0, m1, wa, wb, c, z, ready, e6, f0, f1, f6)) -> Tally(t, k, x, base, 0n, Nat.add(0n, Nat.add(sold, was)), Nat.add(0n, Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)))):
  ((z0_, z1_), more) = zs
  (bal_, ((woa, wob), (ice, pay))) = core
  ((held, slack), belt) = outw
  +z0 = {z0_ : {0n == f0 : Nat}}
  +z1 = {z1_ : {0n == f1 : Nat}}
  +bal = {bal_ : Bl.Bal(k, g, l, a0, a1, la, lb, P.len(r), d, i, f0, f1)}
  ends(t, k, x, base, la, lb, d, P.len(u), Nat.add(m0, m1), Nat.add(sold, was), ws, q0, p0, q1, p1, len_three(u),
    waits(Nat.add(m0, m1), ready, c, z, j, m0, f0, m1, f1, slack_most(z, wa, wb, f0, f1, la, lb, C.wait_of(t, la, wa, p0, woa), C.wait_of(t, lb, wb, p1, wob), sure_a(k, g, l, a0, a1, la, lb, P.len(r), d, i, f0, f1, bal), sure_b(k, g, l, a0, a1, la, lb, P.len(r), d, i, f0, f1, bal), slack), held),
    capped(k, g, l, a0, a1, la, lb, P.len(r), d, i, f0, f1, z0, z1, bal),
    Dy.idle_pay(t, k, base, la, lb, d, Nat.add(P.len(u), Nat.add(Nat.add(m0, m1), Nat.add(sold, was))), ws, q0, p0, q1, p1, f0, f1, z0, z1, pay))

def stop(+t: M.Timing, +wm: Bool, +o1: U32, +v5: Nat, +v6: Nat, +k: Nat, +j: Nat, +x: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat, +la: Nat, +wa: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +done: +List<Nat>, good: W.Good(t, wm, o1, v5, v6, k, j, g, l, base, was, ws, q0, q1, W.St{a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8}, Nil{}, done)) -> Tally(t, k, x, base, 0n, Nat.add(0n, Nat.add(sold, was)), Nat.add(0n, Nat.add(C.worked(q0, p0), Nat.add(C.worked(q1, p1), ws)))):
  (all_, (core, (inw, outw))) = good
  +all = {all_ : U.All([0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n], [f0, f1, 0n, 0n, 0n, f5, f6, h7, f8], Nil{}, done)}
  stop_by(t, wm, o1, v5, v6, k, j, x, g, l, base, was, ws, q0, q1, a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, Dy.zeros(a0, m0, p0, t0, a1, m1, p1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa, lb, wb, d, i, e5, c, z, ready, e6, f0, f1, f5, f6, h7, f8, done, all), core, outw)

# Before the first tick there is no power, and nothing was asked for yet.
def Frost(warm: Bool, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def chilly(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(2n, k)), h: Frost(warm, d)) -> W.Chill(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, h) : T.Le(Nat.add(_, x), Nat.mul(2n, k))
      hx

# For all arrivals: whatever comes, as long as less than one titanium is owed.
def day_by(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +counted: Counted(t, gauge), +fits: Fits(k, c, n, p1, x), +h: Any.Haul, +rest: +List<Any.Haul>, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +wm: Bool, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +pp0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +pp1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat,
  +la: Nat, +wa1: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c1: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +hc: T.Le(clock, 19n), +low: T.Le(gg, p1), +frost: Frost(warm, d),
  +good: W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8}, Nil{}, done), +hs: Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, Any.head_bool(Any.brings_of(h)), gg, rest, G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})), then: @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+wm:Bool -> @+ws:Nat -> @+q0:U32 -> @+q1:U32 -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, p1) -> @+good:W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Ra.Rate{n, p1}, gg)) -> Tally(t, k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(E.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(C.worked(q0, pa_of(x2)), Nat.add(C.worked(q1, pb_of(x2)), ws)))), ck: Dy.ClockOk(clock, warm)) -> Bound(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, Any.head_bool(Any.brings_of(h)), rest, base, Nat.add(sold, was), Nat.add(C.worked(q0, pp0), Nat.add(C.worked(q1, pp1), ws)), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  ((fire, same_), (four, still_)) = ck
  +same = {same_ : {H.after(Dy.left_of(clock)) == Dy.left_of(B.later(clock)) : Nat}}
  +still = {still_ : T.Le(B.later(clock), 19n)}
  evening(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, pp0, pp1, turns_is(r, u, a0, m0, pp0, t0, a1, m1, pp1, t1, low5, n5, low6, n6, n7), counted, warm, Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), Nat.add(C.worked(q0, pp0), Nat.add(C.worked(q1, pp1), ws)), clock, same, still, G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
    Dy.tick_ok(Any.head_bool(Any.brings_of(h)), clock, warm, gauge, t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, Nat.mul(c, gg), l, base, was, ws, q0, q1, Nat.mul(c, Any.owed(False{}, Ra.Rate{n, p1}, Any.head_bool(Any.brings_of(h)), gg)), x, a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8, done, wm, hc, fast, slow, fit_x(k, c, n, p1, x, fits), owing(Any.head_bool(Any.brings_of(h)), k, c, n, p1, x, gg, fits),
      chilly(warm, k, d, x, fit_x(k, c, n, p1, x, fits), frost), knows(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, Any.head_bool(Any.brings_of(h)), gg, rest, B.later(clock), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}), fits, hs), good),
    hs, then)

def one_day(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +counted: Counted(t, gauge), +fits: Fits(k, c, n, p1, x), +h: Any.Haul, +rest: +List<Any.Haul>, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +wm: Bool, +ws: Nat, +q0: U32, +q1: U32, +a0: Nat, +m0: Nat, +pp0: U32, +t0: Nat, +a1: Nat, +m1: Nat, +pp1: U32, +t1: Nat, +r: P.Ride, +low5: U32, +n5: Nat, +u: P.Ride, +low6: U32, +n6: Nat, +n7: Nat, +sold: Nat,
  +la: Nat, +wa1: Nat, +lb: Nat, +wb: Nat, +d: Nat, +i: Nat, +e5: D.Due, +c1: Nat, +z: Nat, +ready: Bool, +e6: D.Due, +f0: Nat, +f1: Nat, +f5: Nat, +f6: Nat, +h7: Nat, +f8: Nat, +hc: T.Le(clock, 19n), +low: T.Le(gg, p1), +frost: Frost(warm, d),
  +good: W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, W.St{a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold}, W.Gh{la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8}, Nil{}, done), +hs: Settled(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, Any.head_bool(Any.brings_of(h)), gg, rest, G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})), then: @+x2:W.St -> @+y2:W.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+wm:Bool -> @+ws:Nat -> @+q0:U32 -> @+q1:U32 -> @+hc:T.Le(clock, 19n) -> @+low:T.Le(gg, p1) -> @+good:W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Ra.Rate{n, p1}, gg)) -> Tally(t, k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(E.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(C.worked(q0, pa_of(x2)), Nat.add(C.worked(q1, pb_of(x2)), ws))))) -> Bound(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, Any.head_bool(Any.brings_of(h)), rest, base, Nat.add(sold, was), Nat.add(C.worked(q0, pp0), Nat.add(C.worked(q1, pp1), ws)), G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})):
  day_by(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, fast, slow, counted, fits, h, rest, l, clock, warm, done, gg, base, was, wm, ws, q0, q1, a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8, hc, low, frost, good, hs, then, Dy.clock_on(clock, warm, hc))
def runs(w: +List<Any.Haul>, x2: W.St, y2: W.Gh, +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v5: Nat, +v6: Nat, +k: Nat, +rt: Ra.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +fast: W.Fast(s5, o1, gp, v5), +slow: W.Slow(s6, o1, gp, v6), +counted: Counted(t, gauge), +fits: Fits(k, c, n, p1, x), +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +wm: Bool, +ws: Nat, +q0: U32, +q1: U32, +hc: T.Le(clock, 19n), +low: T.Le(gg, p1), +frost: Frost(warm, d_of(y2)),
  +good: W.Good(t, wm, o1, v5, v6, k, Dy.left_of(clock), Nat.mul(c, gg), l, base, was, ws, q0, q1, x2, y2, Nil{}, done), +hs: M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, warm)), Ra.Rate{n, p1}, gg))) ->
    Tally(t, k, x, base, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, warm)), Nat.add(E.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), w, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, state(x2, done, l, clock, warm)), Nat.add(C.worked(q0, pa_of(x2)), Nat.add(C.worked(q1, pb_of(x2)), ws)))):
  match w x2 y2:
    case Nil{} W.St{+a0, +m0, +pp0, +t0, +a1, +m1, +pp1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold} W.Gh{+la, +wa1, +lb, +wb, +d, +i, +e5, +c1, +z, +ready, +e6, +f0, +f1, +f5, +f6, +h7, +f8}:
      stop(t, wm, o1, v5, v6, k, Dy.left_of(clock), x, Nat.mul(c, gg), l, base, was, ws, q0, q1, a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8, done, good)
    case Con{+h, +rest} W.St{+a0, +m0, +pp0, +t0, +a1, +m1, +pp1, +t1, +r, +low5, +n5, +u, +low6, +n6, +n7, +sold} W.Gh{+la, +wa1, +lb, +wb, +d, +i, +e5, +c1, +z, +ready, +e6, +f0, +f1, +f5, +f6, +h7, +f8}:
      one_day(t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, fast, slow, counted, fits, h, rest, l, clock, warm, done, gg, base, was, wm, ws, q0, q1, a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7, sold, la, wa1, lb, wb, d, i, e5, c1, z, ready, e6, f0, f1, f5, f6, h7, f8, hc, low, frost, good,
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), Ra.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), Ra.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{Q.parts(t, oa, ob, s5, s6, f7, al), [G.Feed{Some{5n}, Game.North{}, 7n, 0n, Ra.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{Q.cells(a0, m0, pp0, t0, a1, m1, pp1, t1, r, low5, n5, u, low6, n6, n7), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), Ra.Rate{n, p1}, _, gg)))
          hs),
        +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +wm3 => +ws3 => +qa3 => +qb3 => +hc3 => +low3 => +good3 => +hs3 => runs(rest, x3, y3, t, oa, ob, s5, s6, f7, al, o1, gp, v5, v6, k, rt, gauge, c, n, p1, x, fast, slow, counted, fits, l3, clock3, True{}, done3, gg3, base3, was3, wm3, ws3, qa3, qb3, hc3, low3, Unit{}, good3, hs3))
