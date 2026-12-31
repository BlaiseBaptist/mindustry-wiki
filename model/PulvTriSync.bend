import Base
import ./Arith.bend as A
import ./AnySupply.bend as Any
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./PulvTri.bend as F
import ./PulvTriBooks.bend as Bk
import ./PulvTriFront.bend as Fr
import ./PulvTriOrder.bend as On
import ./PulvTriState.bend as Fs
import ./PulvTriTick.bend as Tk
import ./PulvTriTurns.bend as Or
import ./PyraLine.bend as Li
import ./PyraOrder.bend as O
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# What is known of the clock and the supply over all ticks of the 7x1 of PulvTri.
# Written by explore/pulver/proof/triall.py and pre.py.

# z: ticks until the pulverizers offer their sand again, every 5 ticks.
def Sync(clock: Nat, +z: Nat) -> Data:
  match clock:
    case 0n:
      {z == 0n : Nat}
    case 1n:
      {z == 4n : Nat}
    case 2n:
      {z == 3n : Nat}
    case 3n:
      {z == 2n : Nat}
    case 4n:
      {z == 1n : Nat}
    case 5n:
      {z == 0n : Nat}
    case 6n:
      {z == 4n : Nat}
    case 7n:
      {z == 3n : Nat}
    case 8n:
      {z == 2n : Nat}
    case 9n:
      {z == 1n : Nat}
    case 10n:
      {z == 0n : Nat}
    case 11n:
      {z == 4n : Nat}
    case 12n:
      {z == 3n : Nat}
    case 13n:
      {z == 2n : Nat}
    case 14n:
      {z == 1n : Nat}
    case 15n:
      {z == 0n : Nat}
    case 16n:
      {z == 4n : Nat}
    case 17n:
      {z == 3n : Nat}
    case 18n:
      {z == 2n : Nat}
    case 19n:
      {z == 1n : Nat}
    case 20n+c:
      M.Yes(False{})

def sync_on(clock: Nat, +z: Nat, +warm: Bool, h: Sync(clock, z)) -> M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(clock), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sync(B.later(clock), Pa.ahead(z)))):
  match clock:
    case 0n:
      %Equal.sym(Nat, z, 0n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(0n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(0n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 1n:
      %Equal.sym(Nat, z, 4n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(1n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(1n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 2n:
      %Equal.sym(Nat, z, 3n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(2n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(2n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 3n:
      %Equal.sym(Nat, z, 2n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(3n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(3n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 4n:
      %Equal.sym(Nat, z, 1n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(4n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(4n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 5n:
      %Equal.sym(Nat, z, 0n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(5n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(5n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 6n:
      %Equal.sym(Nat, z, 4n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(6n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(6n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 7n:
      %Equal.sym(Nat, z, 3n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(7n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(7n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 8n:
      %Equal.sym(Nat, z, 2n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(8n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(8n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 9n:
      %Equal.sym(Nat, z, 1n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(9n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(9n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 10n:
      %Equal.sym(Nat, z, 0n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(10n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(10n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 11n:
      %Equal.sym(Nat, z, 4n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(11n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(11n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 12n:
      %Equal.sym(Nat, z, 3n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(12n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(12n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 13n:
      %Equal.sym(Nat, z, 2n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(13n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(13n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 14n:
      %Equal.sym(Nat, z, 1n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(14n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(14n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 15n:
      %Equal.sym(Nat, z, 0n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(15n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(15n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 16n:
      %Equal.sym(Nat, z, 4n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(16n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(16n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 17n:
      %Equal.sym(Nat, z, 3n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(17n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(17n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 18n:
      %Equal.sym(Nat, z, 2n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(18n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(18n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 19n:
      %Equal.sym(Nat, z, 1n, h) : M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(19n), warm)), Pa.ahead(_)), M.Both(T.Le(_, 4n), Sync(B.later(19n), Pa.ahead(_))))
      ({==}, ({==}, {==}))
    case 20n+c:
      Empty.absurd(M.Both(Co.Beat(B.fire_of(B.tick_of(B.later(20n+c), warm)), Pa.ahead(z)), M.Both(T.Le(z, 4n), Sync(B.later(20n+c), Pa.ahead(z)))), A.false_true(h))

# What is known of the sizes: x is asked for in a tick, at most a tick k of
# work for each of the three and at most what the supply guarantees; c times one scrap is 40 k.
def Fits(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat) -> Data:
  M.Both(T.Le(x, Nat.mul(3n, k)), M.Both(T.Le(x, Nat.mul(c, n)), {Nat.mul(c, 1n+p1) == Nat.mul(40n, Nat.mul(1n, k)) : Nat}))

def fit_x(+k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, h: Fits(k, c, n, p1, x)) -> T.Le(x, Nat.mul(3n, k)):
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

def owing(b: Bool, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +g: Nat, +h: Fits(k, c, n, p1, x)) -> T.Le(Nat.add(Nat.mul(c, g), x), Nat.add(Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g)), Nat.mul(40n, Nat.mul(M.ones(b), k)))):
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


# The supply settles when it owes less than one scrap after each tick.
def low_of(+re: G.After, +k: Nat, +c: Nat, +n: Nat, +p1: Nat, +x: Nat, +b: Bool, +g: Nat, +h: Fits(k, c, n, p1, x), +low: T.Le(Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), R.Rate{n, p1}, b, g), p1)) -> Tk.Low(k, Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g)), re):
  %Equal.sym(Nat, Tk.kept(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), Nat.mul(c, Any.owed(False{}, R.Rate{n, p1}, b, g))), Nat.mul(c, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), R.Rate{n, p1}, b, g)), kept_owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), c, n, p1, b, g)) : T.Le(_, Nat.mul(40n, k))
  owed_most(k, c, n, p1, x, Any.owed(Nat.is_le(5n, Any.nth_nat(GL.levels_of(Tk.state_in(re)), 0n)), R.Rate{n, p1}, b, g), h, low)

def seen_is(+m: G.Plant, re: G.After) -> {GL.live_state(G.after(m, re)) == Tk.state_in(re) : G.State}:
  match re:
    case G.After{s, sold}:
      {==}
