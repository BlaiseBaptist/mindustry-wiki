import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Wr
import ./PlastSecond.bend as First
import ./PlastPlan.bend as Md
import ./PlastSize.bend as Sz
import ./Rate.bend as R
import ./Timing.bend as T
import ./PlastBest.bend as One
import ./Machine.bend as M

# THE BEST BLUEPRINT FOR TWO PLASTANIUM COMPRESSORS: the 4x3 of PlastPlan. It keeps up under
# any arrivals (PlastSecond) and nothing covers fewer tiles (PlastSize).

def laid() -> Wet.Laid(Wr.plastanium(), Wr.plastanium_drinks(), Md.wet()):
  r => {==}

def placed() -> C.Placed(Wr.plastanium(), Wet.dry_print(Md.wet())):
  r => {==}

def core() -> C.Core(Wr.plastanium(), Wet.dry_print(Md.wet()), R.Rate{2n, 0n}):
  ({==}, ({==}, ({==}, {==})))

# More than 1 plastanium a second.
def Over(w: R.Rate) -> Data:
  match w:
    case R.Rate{+a, +p}:
      T.Le(2n+p, a)

# One compressor is too few.
def too_few(+a: Nat, +p: Nat, +m: Nat, +enough: T.Le(Nat.mul(a, 60n), Nat.mul(m, Nat.mul(60n, 1n+p))), +more: T.Le(2n+p, a), +few: T.Le(m, 1n)) -> T.Le(2n, m):
  Empty.absurd(T.Le(2n, m), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}, T.Claim{T.Times{60n, T.V{3n}}, T.V{0n}}, T.Claim{T.Times{60n, T.Plus{T.K{2n}, T.V{4n}}}, T.Times{60n, T.V{3n}}}, T.Claim{T.V{2n}, T.Times{60n, T.Plus{T.K{1n}, T.V{4n}}}}], [Nat.mul(a, 60n), Nat.mul(m, Nat.mul(60n, 1n+p)), Nat.mul(60n, 1n+p), a, p], (enough, (A.mul_le_mul_r(m, 1n, Nat.mul(60n, 1n+p), few), (A.le_of_eq(Nat.mul(60n, a), Nat.mul(a, 60n), A.mul_comm(60n, a)), (A.mul_le_mul_l(60n, 2n+p, a, more), (A.le_refl(Nat.mul(60n, 1n+p)), Unit{}))))), {==})))

def two_by(+a: Nat, +p: Nat, +m: Nat, +enough: T.Le(Nat.mul(a, 60n), Nat.mul(m, Nat.mul(60n, 1n+p))), +more: T.Le(2n+p, a), or: {Nat.is_le(2n, m) == True{} : Bool} | {Nat.is_lt(m, 2n) == True{} : Bool}) -> T.Le(2n, m):
  match or:
    case Inl{x}:
      x
    case Inr{x}:
      too_few(a, p, m, enough, more, A.succ_le_of_lt(m, 2n, x))

def at_least(w: R.Rate, more: Over(w)) -> T.Le(2n, Best.makers_for(w, Ta.speed(Sz.compressor()))):
  match w:
    case R.Rate{+a, +p}:
      +m = {F.ceil(Nat.mul(a, 60n), A.pred(Nat.mul(60n, 1n+p))) : Nat}
      two_by(a, p, m, F.ceil_enough(Nat.mul(a, 60n), A.pred(Nat.mul(60n, 1n+p))), more, A.le_or_gt(2n, m))

def two_do(+w: R.Rate, +more: Over(w), +le: R.Le(w, R.Rate{2n, 0n})) -> {Best.makers_for(w, Ta.speed(Sz.compressor())) == 2n : Nat}:
  A.le_antisym(Best.makers_for(w, Ta.speed(Sz.compressor())), 2n, One.upto(w, 2n, le), at_least(w, more))

# w: any rate over 1 and up to 2 plastanium a second. bs: what there is of titanium and
# plastanium a second, there: of oil; enough of both for w. Then one copy of the 4x3 keeps
# the order for every arrival pattern, luck and timing, and no answer scores lower, or the
# same with fewer copies.
law two_best:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(L.Request{Wr.plastanium(), w, bs})
  for +oil: Wet.Water(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, Md.wet(), R.Rate{2n, 0n})
  for +more: Over(w)
  for +le: R.Le(w, R.scale(1n, R.Rate{2n, 0n}))
  Wet.Best(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, Wet.design_of(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, Md.wet(), 1n), 1n)

def two_best(w, bs, there, want, fit, oil, more, le):
  Wet.best_print(Md.wet(), R.Rate{2n, 0n}, W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, core(), placed(), laid(), First.two_compressors(), 1n, want, fit, oil, le, F.lowest(~(m => Sz.limit(m)), 2n), {==},
    (%two_do(w, more, le) : Wet.Floor(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, F.lowest(~(m => Sz.limit(m)), _))
      Sz.plast_floor(w, bs, there, want)))

def its_area() -> {Wet.print_area(Md.wet()) == 12n : Nat}:
  {==}
