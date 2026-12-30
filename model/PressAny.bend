import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./AnySupply.bend as Any
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenRecipes.bend as Rs
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./PressClock.bend as C
import ./PressOrder.bend as O
import ./PressSums.bend as S
import ./PressOne.bend as P
import ./PressTick.bend as Tk
import ./PressTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# All ticks of the print of PressOne, for any arrivals that keep the guarantee.
# Written by explore/graphite/proof/pre.py from any.src.




def state(x: P.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked for in a tick, at most a tick k of
# work and at most what the supply guarantees; c times one coal is 45 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(1n, k)), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(45n, Nat.mul(1n, k)) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(1n, k)):
  (a, (b, d)) = h
  a

def fit_n(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(c, n)):
  (a, (b, d)) = h
  b

def fit_c(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> {Nat.mul(c, 1n+p1) == Nat.mul(45n, Nat.mul(1n, k)) : Nat}:
  (a, (b, d)) = h
  d

# ---- What is owed ----


def owed_most(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x), +low: T.Le(g, p1)) -> T.Le(Nat.mul(c, g), Nat.mul(45n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{45n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{45n, T.Times{1n, T.V{1n}}}}], [Nat.mul(c, g), k, Nat.mul(c, 1n+p1)], (A.mul_le_mul_l(c, g, 1n+p1, A.le_trans(g, p1, 1n+p1, low, A.le_succ(p1))), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(45n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{})), {==})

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
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{45n, T.Times{1n, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{45n, T.Times{1n, T.V{3n}}}}], [Nat.mul(c, g), x, Nat.mul(c, s), k, Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+p1)), Nat.mul(c, 1n+p1)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+p1), sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+p1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+p1)), A.mul_add(c, s, 1n+p1)), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(45n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{45n, T.K{0n}}}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

def kept_owed(full: Bool, +c: Nat, +n: Nat, +p1: Nat, +b: Bool, +g: Nat) -> {Tk.kept(full, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))) == Nat.mul(c, Any.owed(full, R.Rate{n, p1}, b, g)) : Nat}:
  match full:
    case True{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case False{}:
      {==}

# ---- One tick after another ----

def Settled(+t: M.Timing, +o: P.Order2, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +re: G.After) -> Data:
  M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, re))), 0n)), R.Rate{n, p1}, b, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, re))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, re))), 0n)), R.Rate{n, p1}, b, gg)))

# What is sold keeps up with what is asked for, but for 360 ticks of work.
def Sells(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +sold: Nat) -> Data:
  T.Le(Nat.add(base, Nat.mul(ticks, x)), Nat.add(Nat.mul(90n, Nat.mul(sold, k)), Nat.mul(360n, k)))

def Bound(+t: M.Timing, +o: P.Order2, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +re: G.After) -> Data:
  Sells(k, x, base, 1n+Any.ticks(rest), Nat.add(Nat.add(G.report_of(re), GL.gained(~(y => G.report(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(b), 0n}}], gauge}, re)))), q))

def sums(+s2: Nat, +g: Nat, +q: Nat) -> T.Le(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, [], [g, s2, q], Unit{}, {==})

def sells_on(+k: Nat, +x: Nat, +base: Nat, +ticks: Nat, +g: Nat, +s2: Nat, +q: Nat, h: Sells(k, x, Nat.add(base, x), ticks, Nat.add(g, Nat.add(s2, q)))) -> Sells(k, x, base, 1n+ticks, Nat.add(Nat.add(s2, g), q)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{360n, T.V{4n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{90n, T.V{5n}}, T.Times{360n, T.V{4n}}}}, T.Claim{T.Times{90n, T.V{5n}}, T.Times{90n, T.V{3n}}}], [base, x, Nat.mul(ticks, x), Nat.mul(Nat.add(Nat.add(s2, g), q), k), k, Nat.mul(Nat.add(g, Nat.add(s2, q)), k)], (h, (A.mul_le_mul_l(90n, Nat.mul(Nat.add(g, Nat.add(s2, q)), k), Nat.mul(Nat.add(Nat.add(s2, g), q), k), A.mul_le_mul_r(Nat.add(g, Nat.add(s2, q)), Nat.add(Nat.add(s2, g), q), k, sums(s2, g, q))), Unit{})), {==})


def morning(x2: P.St, y2: P.Gh, +t: M.Timing, +o: P.Order2, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +lv: Nat, +done: +List<Nat>, +now: Nat,
  good: P.Good(t, o1, v, k, Tk.kept(Nat.is_le(5n, lv), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg))), lv, Nat.add(base, x), q, x2, y2, Nil{}, done),
  +hs: Settled(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+low:T.Le(gg, p1) -> @+good:P.Good(t, o1, v, k, Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y => G.report(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, rest, base, q, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}):
  match x2 y2:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      sells_on(k, x, base, Any.ticks(rest), GL.gained(~(y => G.report(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), sold, q,
        then(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, lv, now, done, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), Nat.add(base, x), q,
          M.left(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs),
          (%kept_owed(Nat.is_le(5n, lv), c, n, p1, b, gg) : P.Good(t, o1, v, k, _, lv, Nat.add(base, x), q, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done)
            good),
          M.right(Nat.is_le(Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg), p1), Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, done, lv, now, True{})), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, lv), R.Rate{n, p1}, b, gg)), hs)))

def evening(+t: M.Timing, +o: P.Order2, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +tk: B.Tick, +b: Bool, +gg: Nat, +rest: +List<Any.Haul>, +base: Nat, +q: Nat, +now: Nat, +re: G.After,
  ev: Tk.Evening(t, o, tk, s, f3, al, o1, gp, v, k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, gg)), Nat.add(base, x), q, now, re), hs: Settled(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, re), then: @+x2:P.St -> @+y2:P.Gh -> @+l:Nat -> @+clock:Nat -> @+done:+List<Nat> -> @+gg:Nat -> @+base:Nat -> @+was:Nat -> @+low:T.Le(gg, p1) -> @+good:P.Good(t, o1, v, k, Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done) -> @+hs:M.Yes(Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), R.Rate{n, p1}, gg)) -> Sells(k, x, base, Any.ticks(rest), Nat.add(GL.gained(~(y => G.report(y)), rest, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(x2, done, l, clock, True{})), Nat.add(Tk.sold_of(x2), was)))) -> Bound(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, rest, base, q, re):
  (+lv, q1) = ev
  (+x2, q2) = q1
  (+y2, q3) = q2
  (+done, q4) = q3
  (+its, good) = q4
  %Equal.sym(G.After, re, G.After{Tk.state_of(x2, done, lv, now), Tk.sold_of(x2)}, its) : Bound(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, rest, base, q, _)
  morning(x2, y2, t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, base, q, lv, done, now, good, (%its : Settled(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, b, gg, rest, _); hs), then)

def one_out(u: P.Out) -> T.Le(P.out(u), 1n):
  match u:
    case P.O0{}:
      {==}
    case P.O1{x}:
      {==}

def idle_cap(a: Nat, +f0: Nat, +k: Nat, +d: Nat, +z: {0n == f0 : Nat}, h: S.Cap(a, f0, k, d)) -> S.Cap(a, 0n, k, d):
  %Equal.sym(Nat, 0n, f0, z) : S.Cap(a, _, k, d)
  h

def stop(+t: M.Timing, +o: P.Order2, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +e: Nat, +eo: Nat, +f0: Nat, +f1: Nat, +f2: Nat, +done: +List<Nat>, good: P.Good(t, o1, v, k, g, l, base, was, P.St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}, P.Gh{left, wait, d, e, eo, f0, f1, f2}, Nil{}, done)) -> Sells(k, x, base, 0n, Nat.add(0n, Nat.add(sold, was))):
  (five_, (((one, ((line, cap), due)), (paid, wound)), rest)) = good
  +five = {five_ : U.Five(Nil{}, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{360n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{90n, T.V{3n}}, T.Times{270n, T.V{2n}}}}, T.Claim{T.Times{90n, T.V{3n}}, T.Times{90n, T.Plus{T.V{4n}, T.V{1n}}}}, T.Claim{T.Times{90n, T.V{4n}}, T.Times{90n, T.Times{1n, T.V{2n}}}}], [base, Nat.mul(Nat.add(sold, was), k), k, Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.mul(P.out(u), k)], (S.paid_end(a, k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)),
      idle_cap(a, f0, k, d, T.first({0n == f0 : Nat}, M.Both({0n == f1 : Nat}, {0n == f2 : Nat}), Tk.none_three(done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, f1, f2, five)), cap), paid), (A.mul_le_mul_l(90n, Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.add(Nat.mul(P.out(u), k), Nat.mul(Nat.add(sold, was), k)), A.le_of_eq(Nat.mul(Nat.add(P.out(u), Nat.add(sold, was)), k), Nat.add(Nat.mul(P.out(u), k), Nat.mul(Nat.add(sold, was), k)), A.add_mul(P.out(u), Nat.add(sold, was), k))), (A.mul_le_mul_l(90n, Nat.mul(P.out(u), k), Nat.mul(1n, k), A.mul_le_mul_r(P.out(u), 1n, k, one_out(u))), Unit{}))), {==})

# For all arrivals: whatever comes, as long as less than one coal is owed.
def runs(w: +List<Any.Haul>, x2: P.St, y2: P.Gh, +t: M.Timing, +o: P.Order2, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +rt: R.Rate, +gauge: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +l: Nat, +clock: Nat, +warm: Bool, +done: +List<Nat>, +gg: Nat, +base: Nat, +was: Nat, +gear: P.Gear(s, o1, gp, v), +fits: Fits(k, c, n, p1, x), +low: T.Le(gg, p1),
  +good: P.Good(t, o1, v, k, Nat.mul(c, gg), l, base, was, x2, y2, Nil{}, done), +hs: M.Yes(Any.settles(GL.seen(w, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(x2, done, l, clock, warm)), R.Rate{n, p1}, gg))) ->
    Sells(k, x, base, Any.ticks(w), Nat.add(GL.gained(~(y => G.report(y)), w, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, state(x2, done, l, clock, warm)), Nat.add(Tk.sold_of(x2), was))):
  match w x2 y2:
    case Nil{} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      stop(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, Nat.mul(c, gg), l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, done, good)
    case Con{+h, +rest} P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold} P.Gh{+left, +wait, +d, +e, +eo, +f0, +f1, +f2}:
      evening(t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, B.tick_of(B.later(clock), warm), Any.head_bool(Any.brings_of(h)), gg, rest, base, Nat.add(sold, was), B.later(clock), G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}),
        Tk.tick_ok(Any.head_bool(Any.brings_of(h)), clock, warm, gauge, t, o, s, f3, al, o1, gp, v, k, Nat.mul(c, gg), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, Any.head_bool(Any.brings_of(h)), gg)), x, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, e, eo, f0, f1, f2, done, gear,
          fit_x(k, c, n, p1, x, fits), owed_most(k, c, n, p1, x, gg, fits, low), owing(Any.head_bool(Any.brings_of(h)), k, c, n, p1, x, gg, fits), good),
        (%Equal.sym(Bool, Any.head_bool(Any.brings_of(h)), Any.nth_bool(Any.brings_of(h), 0n), Any.head_bool_nth(Any.brings_of(h))) : M.Yes(Nat.is_le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg), p1) && Any.settles(GL.seen(rest, 0n, G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, rt}], gauge}, GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), R.Rate{n, p1}, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(GL.live_state(G.after(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.tick(G.Plant{P.parts(t, o, s, f3, al), [G.Feed{Some{1n}, Game.West{}, 3n, 1n, R.Rate{M.ones(Any.head_bool(Any.brings_of(h))), 0n}}], gauge}, G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}})))), 0n)), R.Rate{n, p1}, _, gg)))
          hs),
        +x3 => +y3 => +l3 => +clock3 => +done3 => +gg3 => +base3 => +was3 => +low3 => +good3 => +hs3 => runs(rest, x3, y3, t, o, s, f3, al, o1, gp, v, k, rt, gauge, c, n, p1, x, l3, clock3, True{}, done3, gg3, base3, was3, gear, fits, low3, good3, hs3))
