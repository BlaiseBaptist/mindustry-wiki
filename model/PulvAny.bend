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
import ./PulvClock.bend as C
import ./PressOrder.bend as O
import ./PulvSums.bend as S
import ./PulvOne.bend as P
import ./PulvTick.bend as Tk
import ./PulvTurns.bend as U
import ./Rate.bend as R
import ./Timing.bend as T

# What is known of the supply over all ticks of the print of PulvOne, for any arrivals that keep the guarantee.
# Written by explore/pulver/proof/pre.py from any.src, after PressAny of claude/bend2-graphite.

def state(x: P.St, +done: +List<Nat>, +l: Nat, +clock: Nat, +warm: Bool) -> G.State:
  match x:
    case P.St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}:
      G.State{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), List.reverse.go(&2, Nat, done, Nil{}), [l], clock, warm, False{}}

# What is known of the sizes: x is asked for in a tick, at most a tick k of
# work and at most what the supply guarantees; c times one scrap is 40 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(1n, k)), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(40n, Nat.mul(1n, k)) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(1n, k)):
  (a, (b, d)) = h
  a

def fit_n(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(c, n)):
  (a, (b, d)) = h
  b

def fit_c(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> {Nat.mul(c, 1n+p1) == Nat.mul(40n, Nat.mul(1n, k)) : Nat}:
  (a, (b, d)) = h
  d

# ---- What is owed ----


def owed_most(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x), +low: T.Le(g, p1)) -> T.Le(Nat.mul(c, g), Nat.mul(40n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{40n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{40n, T.Times{1n, T.V{1n}}}}], [Nat.mul(c, g), k, Nat.mul(c, 1n+p1)], (A.mul_le_mul_l(c, g, 1n+p1, A.le_trans(g, p1, 1n+p1, low, A.le_succ(p1))), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(40n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{})), {==})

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
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{40n, T.Times{1n, T.V{3n}}}}}, [T.Claim{T.V{1n}, T.V{4n}}, T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{40n, T.Times{1n, T.V{3n}}}}], [Nat.mul(c, g), x, Nat.mul(c, s), k, Nat.mul(c, n), Nat.mul(c, Nat.add(n, g)), Nat.mul(c, Nat.add(s, 1n+p1)), Nat.mul(c, 1n+p1)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), (A.mul_le_mul_l(c, Nat.add(n, g), Nat.add(s, 1n+p1), sub_most(Nat.add(n, g), 1n+p1, A.le_or_gt(1n+p1, Nat.add(n, g)))), (A.le_of_eq(Nat.mul(c, Nat.add(s, 1n+p1)), Nat.add(Nat.mul(c, s), Nat.mul(c, 1n+p1)), A.mul_add(c, s, 1n+p1)), (A.le_of_eq(Nat.mul(c, 1n+p1), Nat.mul(40n, Nat.mul(1n, k)), fit_c(k, c, n, p1, x, h)), Unit{}))))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{40n, T.K{0n}}}}, [T.Claim{T.V{1n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.V{2n}}], [Nat.mul(c, g), x, Nat.mul(c, Nat.add(n, g)), Nat.mul(c, n)], (fit_n(k, c, n, p1, x, h), (A.le_of_eq(Nat.add(Nat.mul(c, n), Nat.mul(c, g)), Nat.mul(c, Nat.add(n, g)), Equal.sym(Nat, Nat.mul(c, Nat.add(n, g)), Nat.add(Nat.mul(c, n), Nat.mul(c, g)), A.mul_add(c, n, g))), Unit{})), {==})

def kept_owed(full: Bool, +c: Nat, +n: Nat, +p1: Nat, +b: Bool, +g: Nat) -> {Tk.kept(full, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))) == Nat.mul(c, Any.owed(full, R.Rate{n, p1}, b, g)) : Nat}:
  match full:
    case True{}:
      Equal.sym(Nat, Nat.mul(c, 0n), 0n, A.mul_zero(c))
    case False{}:
      {==}

