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
import ./PulvAny.bend as An
import ./PulvTick2.bend as Tw
import ./Rate.bend as R

# What is known of the supply over all ticks of the print of PulvPair, for any arrivals that
# keep the guarantee. Written by explore/pulver/proof/pre.py from any2.src, after PressAny2 of
# claude/bend2-graphite.

def state(x: W.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case W.St{+a0, +m0, +p0, +t0, +a1, +m1, +p1, +t1, +b, +r, +low4, +n4, +u, +low5, +n5, +n6, +sold}:
      G.State{Q.cells(a0, m0, p0, t0, a1, m1, p1, t1, b, r, low4, n4, u, low5, n5, n6), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked of each pulverizer in a tick, at most a tick k of
# work, and both together at most what the supply guarantees; c times one scrap is 40 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(1n, k)), M.Both(T.Le(Nat.mul(2n, x), Nat.mul(1n, Nat.mul(c, n))), {Nat.mul(c, 1n+q1) == Nat.mul(40n, k) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, h: Fits(k, c, n, q1, x)) -> T.Le(x, Nat.mul(1n, k)):
  (a, (b, d)) = h
  a

def fit_n(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, h: Fits(k, c, n, q1, x)) -> T.Le(Nat.mul(2n, x), Nat.mul(c, n)):
  (a, (b, d)) = h
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Times{2n, T.V{0n}}, T.Times{1n, T.V{1n}}}], [x, Nat.mul(c, n)], (b, Unit{}), {==})

def fit_c(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, h: Fits(k, c, n, q1, x)) -> {Nat.mul(c, 1n+q1) == Nat.mul(40n, k) : Nat}:
  (a, (b, d)) = h
  d

def owed_most(+k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, q1, x), +low: T.Le(g, q1)) -> T.Le(Nat.mul(c, g), Nat.mul(40n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{40n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{40n, T.V{1n}}}], [Nat.mul(c, g), k, Nat.mul(c, 1n+q1)], (A.mul_le_mul_l(c, g, 1n+q1, A.le_trans(g, q1, 1n+q1, low, A.le_succ(q1))), (A.le_of_eq(Nat.mul(c, 1n+q1), Nat.mul(40n, k), fit_c(k, c, n, q1, x, h)), Unit{})), {==})

def owing(b: Bool, +k: Nat, +c: Nat, +n: Nat, +q1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, q1, x)) -> Tw.Owes(b, k, x, Nat.mul(c, g), Nat.mul(c, Any.owed(False{}, R.Rate{n, q1}, b, g))):
  match b:
    case True{}:
      +s = {Nat.sub(Nat.add(n, g), 1n+q1) : Nat}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{2n}, T.Times{40n, T.V{3n}}}}, [T.Claim{T.Times{2n, T.V{1n}}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{40n, T.V{3n}}}], [Nat.mul(c, g), x, Nat.mul(c, s), k, Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+q1)), Nat.mul(c, 1n+q1)], (fit_n(k, c, n, q1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+q1), An.sub_most(Nat.add(n, g), 1n+q1, A.le_or_gt(1n+q1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+q1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+q1)), A.mul_add(c, s, 1n+q1)), (A.le_of_eq(Nat.mul(c, 1n+q1), Nat.mul(40n, k), fit_c(k, c, n, q1, x, h)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Times{2n, T.V{1n}}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, c, n, q1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

# ---- The end ----

def idle_cap(a: Nat, +f: Nat, +k: Nat, +d: Nat, +z: {0n == f : Nat}, h: S.Cap(a, f, k, d)) -> S.Cap(a, 0n, k, d):
  %Equal.sym(Nat, 0n, f, z) : S.Cap(a, _, k, d)
  h

# What one pulverizer was asked for, it has done, but for 80 ticks.
def one_did(+t: M.Timing, +tk: B.Tick, +k: Nat, +g: Nat, +base: Nat, +m: Nat, +side: Bool, +a: Nat, +e: Nat, +f4: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat, +z: {0n == f : Nat},
  h: M.Both(X.Side(k, g, m, side, a, wait, d, e, f, f4), W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, f))) -> T.Le(base, Nat.add(Nat.mul(Nat.add(y, had), k), Nat.mul(80n, k))):
  ((one, ((line, cap), more)), ((dn, tal), rest)) = h
  S.done_end(a, k, base, Nat.add(y, had), d, idle_cap(a, f, k, d, z, cap), dn)

def one_wait(+t: M.Timing, +tk: B.Tick, +k: Nat, +g: Nat, +base: Nat, +m: Nat, +side: Bool, +a: Nat, +e: Nat, +f4: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat,
  h: M.Both(X.Side(k, g, m, side, a, wait, d, e, f, f4), W.Own(t, tk, k, base, ps, had, p, left, wait, d, c, y, f))) -> T.Le(wait, 39n):
  (one, (two, ((wound, w39), more))) = h
  w39

def one_tally(+tk: B.Tick, +k: Nat, +g: Nat, +base: Nat, +m: Nat, +side: Bool, +a: Nat, +e: Nat, +f4: Nat, +ps: U32, +had: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +c: Nat, +y: Nat, +f: Nat,
  h: M.Both(X.Side(k, g, m, side, a, wait, d, e, f, f4), W.Own(M.Nominal{}, tk, k, base, ps, had, p, left, wait, d, c, y, f))) -> S.Tally(M.Nominal{}, Nat.add(y, had), left, c):
  (one, ((dn, tal), more)) = h
  tal
