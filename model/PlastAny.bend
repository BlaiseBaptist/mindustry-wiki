import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./AnySupply.bend as Any
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastOne.bend as P
import ./PlastTick.bend as Tk
import ./PlastTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of the print of PlastOne, for any arrivals that keep the guarantee.
# Written by explore/plast/proof/pre.py from any.src.




def state(x: P.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked for in a tick, at most a tick k of
# work and at most what the supply guarantees; c times one titanium is 30 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(1n, k)), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(30n, Nat.mul(1n, k)) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(1n, k)):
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

def owing(b: Bool, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x)) -> S.Owing(M.ones(b), k, x, Nat.mul(c, g), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))):
  match b:
    case True{}:
      +s = {Nat.sub(Nat.add(n, g), 1n+p1) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{30n, T.Times{1n, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{30n, T.Times{1n, T.V{3n}}}}], [Nat.mul(c, g), x, Nat.mul(c, s), k, Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+p1)), Nat.mul(c, 1n+p1)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+p1), sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+p1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+p1)), A.mul_add(c, s, 1n+p1)), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(30n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{30n, T.K{0n}}}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

def kept_owed(full: Bool, +c: Nat, +n: Nat, +p1: Nat, +b: Bool, +g: Nat) -> {Tk.kept(full, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))) == Nat.mul(c, Any.owed(full, R.Rate{n, p1}, b, g)) : Nat}:
  match full:
    case True{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case False{}:
      {==}

# ---- One tick after another ----

def Settled(+t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, re))), 0n)), R.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, re))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, re))), 0n)), R.Rate{n, p1}, b, gg)))

# What is sold keeps up with what is asked for, but for 240 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +sold: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(60n, Nat.mul(sold, k)), Nat.mul(240n, k)))

# And the ticks worked, but for 120.
def Toils(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +worked: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(worked, k), Nat.mul(120n, k)))

# Under Nominal what is sold counts, under Float what is worked.
def Tally(t: M.Timing, +k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +sold: Nat, +worked: Nat) -> Data:
  match t:
    case M.Nominal{}:
      Sells(k, x, base, ticks, sold)
    case M.Float{}:
      Toils(k, x, base, ticks, worked)

# The makers whose work counts: the compressor, number 5.
def Counted(t: M.Timing, +gauge: Nat) -> Data:
  match t:
    case M.Nominal{}:
      Unit
    case M.Float{}:
      {gauge == 5n : Nat}

# xs: the blocks before the tick. q was sold before it, wq worked.
def Bound(+t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +cl: Nat, +wa: Bool, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +wq: Nat, +re: G.After) -> Data:
  Tally(t, k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(G.report_of(re), GL.gained(~G.report, rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, re)))), q),
    Nat.add(Nat.add(GL.between(G.State{xs, od, ls, cl, wa, False{}}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, re)), gauge), GL.gained(~(y => GL.work(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(b), 0n}}], gauge}, re)))), wq))

def sums(+s2: Nat, +g: Nat, +q: Nat) -> T.Le(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, [], [g, s2, q], Unit{}, {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{60n, T.V{3n}}, T.Times{240n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{60n, T.V{5n}}, T.Times{240n, T.V{4n}}}}, T.Claim{T.Times{60n, T.V{5n}}, T.Times{60n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(s2, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(s2, q)), k)], (h, (A.mul_le_mul_l(60n, Nat.mul(Nat.add(g, Nat.add(s2, q)), k), Nat.mul(Nat.add(Nat.add(s2, g), q), k), A.mul_le_mul_r(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q), k, sums(s2, g, q))), Unit{})), {==})

def toils_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, h: Toils(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)))) -> Toils(k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Times{120n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{5n}, T.Times{120n, T.V{4n}}}}, T.Claim{T.V{5n}, T.V{3n}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(s2, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(s2, q)), k)], (h, (A.mul_le_mul_r(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q), k, sums(s2, g, q)), Unit{})), {==})

def turns_is(r: P.Ride, u: P.Out, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat) -> {GL.turns(P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3)) == [GL.Turn{P.press(), p}] : +List<GL.Turn>}:
  match r u:
    case P.R0{} P.O0{}:
      {==}
    case P.R0{} P.O1{x}:
      {==}
    case P.R1{x1} P.O0{}:
      {==}
    case P.R1{x1} P.O1{x}:
      {==}
    case P.R2{x1, x2} P.O0{}:
      {==}
    case P.R2{x1, x2} P.O1{x}:
      {==}
    case P.R3{x1, x2, x3} P.O0{}:
      {==}
    case P.R3{x1, x2, x3} P.O1{x}:
      {==}

# The compressor's step, as the law counts work.
def step_is(+xs: +List<G.Cell>, +ys: +List<G.Cell>, +pq: U32, +p: U32, +gauge: Nat, +ex: {GL.turns(xs) == [GL.Turn{P.press(), pq}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{P.press(), p}] : +List<GL.Turn>}, +five: {gauge == 5n : Nat}) -> {GL.worked(GL.turns(xs), GL.turns(ys), gauge) == C.worked(pq, p) : Nat}:
  %Equal.sym(+List<GL.Turn>, GL.turns(xs), [GL.Turn{P.press(), pq}], ex) : {GL.worked(_, GL.turns(ys), gauge) == C.worked(pq, p) : Nat}
  %Equal.sym(+List<GL.Turn>, GL.turns(ys), [GL.Turn{P.press(), p}], ey) : {GL.worked([GL.Turn{P.press(), pq}], _, gauge) == C.worked(pq, p) : Nat}
  %Equal.sym(Nat, gauge, 5n, five) : {GL.worked([GL.Turn{P.press(), pq}], [GL.Turn{P.press(), p}], _) == C.worked(pq, p) : Nat}
  A.add_zero(C.worked(pq, p))

def tally_on(t: M.Timing, +k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, +gw: Nat, +wq: Nat, +xs: +List<G.Cell>, +ys: +List<G.Cell>, +pq: U32, +p: U32, +gauge: Nat,
  +ex: {GL.turns(xs) == [GL.Turn{P.press(), pq}] : +List<GL.Turn>}, +ey: {GL.turns(ys) == [GL.Turn{P.press(), p}] : +List<GL.Turn>}, counted: Counted(t, gauge),
  h: Tally(t, k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)), Nat.add(gw, Nat.add(C.worked(pq, p), wq)))) -> Tally(t, k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q), Nat.add(Nat.add(GL.worked(GL.turns(xs), GL.turns(ys), gauge), gw), wq)):
  match t:
    case M.Nominal{}:
      sells_on(k, x, base, ticks, g, s2, q, h)
    case M.Float{}:
      %Equal.sym(Nat, GL.worked(GL.turns(xs), GL.turns(ys), gauge), C.worked(pq, p), step_is(xs, ys, pq, p, gauge, ex, ey, counted)) : Toils(k, x, base, 1n+ticks, Nat.add(Nat.add(_, gw), wq))
      toils_on(k, x, base, ticks, gw, C.worked(pq, p), wq, h)

def p_of(x: P.St) -> U32:
  match x:
    case P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}:
      p

def d_of(y: P.Gh) -> Nat:
  match y:
    case P.Gh{left, wait, d, e, eo, f0, f1, f2}:
      d


def morning(x2: P.St, y2: P.Gh, +t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +cl: Nat, +wa: Bool, +pq: U32, +ex: {GL.turns(xs) == [GL.Turn{P.press(), pq}] : +List<GL.Turn>}, +counted: Counted(t, gauge), +wm: Bool, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +wq: Nat, +lv: Nat, +done: +List<Nat>, +now: Nat,
  good: P.Good(t, o1, v, k, wm, wq, pq, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), q, x2, y2, Nil{}, done),
  +hs: Settled(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+wm:Bool -> @+wb:Nat -> @+p0:U32 -> @+low:T.Le(gg, p1) -> @+good:P.Good(t, o1, v, k, wm, wb, p0, Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Tally(t, k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(C.worked(p0, p_of(x2)), wb)))) -> Bound(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, b, rest, base, q, wq, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}):
  match x2 y2:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      tally_on(t, k, x, base, Any.ticks(rest), GL.gained(~G.report, rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), sold, q, GL.gained(~(y => GL.work(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), wq,
        xs, P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), pq, p, gauge, ex, turns_is(r, u, a, p, turn, low1, n1, low2, n2, n3), counted,
        then(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, lv, now, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), Nat.add(base, x), q, wm, wq, pq,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs),
          (%kept_owed(Nat.is_le(5n, lv), c, n, p1, b, gg) : P.Good(t, o1, v, k, wm, wq, pq, _, lv, Nat.add(base, x), q, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done)
            good),
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs)))

def evening(+t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +xs: +List<G.Cell>, +od: +List<Nat>, +ls: +List<Nat>, +cl: Nat, +wa: Bool, +pq: U32, +ex: {GL.turns(xs) == [GL.Turn{P.press(), pq}] : +List<GL.Turn>}, +counted: Counted(t, gauge), +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +wq: Nat, +now: Nat, +re: G.After,
  ev: Tk.Evening(t, o, tk, s, f3, al, o1, gp, v, k, wq, pq, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg)), Nat.add(base, x), q, now, re), hs: Settled(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, re), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+wm:Bool -> @+wb:Nat -> @+p0:U32 -> @+low:T.Le(gg, p1) -> @+good:P.Good(t, o1, v, k, wm, wb, p0, Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Tally(t, k, x, base, Any.ticks(rest), Nat.add(GL.gained(~G.report, rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(C.worked(p0, p_of(x2)), wb)))) -> Bound(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, b, rest, base, q, wq, re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+y2, q3) = q2
  (+done, q4) = q3
  (+its, good) = q4
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}, its) : Bound(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, b, rest, base, q, wq, _)
  morning(x2, y2, t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, xs, od, ls, cl, wa, pq, ex, counted, B.warm_of(tk), b, gg, rest, base, q, wq, lv, done, now, good, (%its : Settled(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, _); hs), then)

def one_out(u: P.Out) -> T.Le(P.out(u), 1n):
  match u:
    case P.O0{}:
      {==}
    case P.O1{x}:
      {==}

def idle_cap(a: Nat, +f0: Nat, +k: Nat, +d: Nat, +z: {0n == f0 : Nat}, h: S.Cap(a, f0, k, d)) -> S.Cap(a, 0n, k, d):
  %Equal.sym(Nat, 0n, f0, z) : S.Cap(a, _, k, d)
  h

def ends(t: M.Timing, +wm: Bool, +k: Nat, +x: Nat, +base: Nat, +a: Nat, +left: Nat, +d: Nat, +u: P.Out, +sold: Nat, +was: Nat, +wb: Nat, +p0: U32, +p: U32, +cap: S.Cap(a, 0n, k, d),
  h: S.Pay(t, wm, k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, 0n)) -> Tally(t, k, x, base, 0n, Nat.add(0n, Nat.add(sold, was)), Nat.add(0n, Nat.add(C.worked(p0, p), wb))):
  match t:
    case M.Nominal{}:
      (paid, ice) = h
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{60n, T.V{1n}}, T.Times{240n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{60n, T.V{3n}}, T.Times{180n, T.V{2n}}}}, T.Claim{T.Times{60n, T.V{3n}}, T.Times{60n, T.Plus{T.V{4n}, T.V{1n}}}}, T.Claim{T.Times{60n, T.V{4n}}, T.Times{60n, T.Times{1n, T.V{2n}}}}], [base, Nat.mul(Nat.add(sold, was), k), k, Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.mul(P.out(u), k)], (S.paid_end(a, k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), cap, paid), (A.mul_le_mul_l(60n, Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.add(Nat.mul(P.out(u), k), Nat.mul(Nat.add(sold, was), k)), A.le_of_eq(Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.add(Nat.mul(P.out(u), k), Nat.mul(Nat.add(sold, was), k)), A.add_mul(P.out(u), Nat.add(sold, was), k))), (A.mul_le_mul_l(60n, Nat.mul(P.out(u), k), Nat.mul(1n, k), A.mul_le_mul_r(P.out(u), 1n, k, one_out(u))), Unit{}))), {==})
    case M.Float{}:
      (paid, ice) = h
      +ws = {Nat.add(C.worked(p0, p), wb) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.Times{120n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{120n, T.V{2n}}}}], [base, Nat.mul(ws, k), k], (S.toil_end(a, k, base, d, Nat.add(C.worked(p0, p), wb), cap, paid), Unit{}), {==})

def stop(+t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +wm: Bool, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +done: +List<Nat>, good: P.Good(t, o1, v, k, wm, wb, p0, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done)) ->
    Tally(t, k, x, base, 0n, Nat.add(0n, Nat.add(sold, was)), Nat.add(0n, Nat.add(C.worked(p0, p), wb))):
  (five_, (((one, ((line, cap), due)), (paid, wound)), rest)) = good
  +five = {five_ : U.Five(Nil{}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  +z0 = {T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), Tk.none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five)) : {0n == f0 : Nat}}
  ends(t, wm, k, x, base, a, left, d, u, sold, was, wb, p0, p, idle_cap(a, f0, k, d, z0, cap),
    (%Equal.sym(Nat, 0n, f0, z0) : S.Pay(t, wm, k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, _); paid))

# Before the first tick there is no power, and nothing was asked for yet.
def Frost(warm: Bool, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      {d == 0n : Nat}

def chilly(warm: Bool, +k: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), h: Frost(warm, d)) -> S.Chill(warm, k, Nat.add(d, x)):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      %Equal.sym(Nat, d, 0n, h) : T.Le(Nat.add(_, x), Nat.mul(1n, k))
      hx

# For all arrivals: whatever comes, as long as less than one titanium is owed.
def runs(w: +List<Any.Haul>, x2: P.St, y2: P.Gh, +t: M.Timing, +o: Fo.Three, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +wm: Bool, +wb: Nat, +p0: U32, +gear: P.Gear(s, o1, gp, v), +counted: Counted(t, gauge), +fits: Fits(k, c, n, p1, x),
  +frost: Frost(warm, d_of(y2)), +low: T.Le(gg, p1),
  +good: P.Good(t, o1, v, k, wm, wb, p0, Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done), +hs: M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, warm)), R.Rate{n, p1}, gg))) ->
    Tally(t, k, x, base, Any.ticks(w), Nat.add(GL.gained(~G.report, w, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, warm)), Nat.add(Tk.sold_of(x2), was)), Nat.add(GL.gained(~(y => GL.work(y)), w, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, state(x2, done, l, clock, warm)), Nat.add(C.worked(p0, p_of(x2)), wb))):
  match w x2 y2:
    case Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      stop(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, wm, wb, p0, Nat.mul(c, gg), l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, done, good)
    case Con{+h, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      evening(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, p, turns_is(r, u, a, p, turn, low1, n1, low2, n2, n3), counted,
        B.tick_of(B.later(clock), warm), Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), Nat.add(C.worked(p0, p), wb), B.later(clock), G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
        Tk.tick_ok(Any.head_bool(Any.brings_of(h)), clock, warm, gauge, t, o, s, f3, al, o1, gp, v, k, wb, p0, wm, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(h)), gg)), x, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, done, gear,
          fit_x(k, c, n, p1, x, fits), owed_most(k, c, n, p1, x, gg, fits, low), owing(Any.head_bool(Any.brings_of(h)), k, c, n, p1, x, gg, fits), chilly(warm, k, d, x, fit_x(k, c, n, p1, x, fits), frost), good),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.North{}, 4n, 0n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg)))
          hs),
        +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +wm3 => +wb3 => +p3 => +low3 => +good3 => +hs3 => runs(rest, x3, y3, t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, l3, clock3, True{}, done3, gg3, base3, was3, wm3, wb3, p3, gear, counted, fits, Unit{}, low3, good3, hs3))
