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
import ./PlastFirst.bend as First
import ./PlastMade.bend as Md
import ./PlastSize.bend as Sz
import ./Rate.bend as R
import ./Timing.bend as T

# THE BEST BLUEPRINT FOR ONE PLASTANIUM COMPRESSOR: the 2x4 of PlastMade. It keeps up under
# any arrivals (PlastFirst) and nothing covers fewer tiles (PlastSize).

def laid() -> Wet.Laid(Wr.plastanium(), Wr.plastanium_drinks(), Md.wet()):
  r => {==}

def placed() -> C.Placed(Wr.plastanium(), Wet.dry_print(Md.wet())):
  r => {==}

def core() -> C.Core(Wr.plastanium(), Wet.dry_print(Md.wet()), R.Rate{1n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def upto_go(+a: Nat, +p: Nat, +k: Nat, +h: T.Le(Nat.mul(a, 1n), Nat.mul(k, 1n+p))) -> T.Le(Nat.mul(a, 60n), Nat.mul(k, Nat.mul(60n, 1n+p))):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Times{60n, T.V{2n}}, T.Times{60n, T.V{3n}}}, T.Claim{T.V{0n}, T.Times{60n, T.V{4n}}}, T.Claim{T.Times{60n, T.Times{1n, T.V{4n}}}, T.Times{60n, T.V{2n}}}, T.Claim{T.Times{60n, T.V{3n}}, T.V{1n}}], [Nat.mul(a, 60n), Nat.mul(k, Nat.mul(60n, 1n+p)), Nat.mul(a, 1n), Nat.mul(k, 1n+p), a], (A.mul_le_mul_l(60n, Nat.mul(a, 1n), Nat.mul(k, 1n+p), h), (A.le_of_eq(Nat.mul(a, 60n), Nat.mul(60n, a), A.mul_comm(a, 60n)), (A.mul_le_mul_l(60n, Nat.mul(1n, a), Nat.mul(a, 1n), A.le_of_eq(Nat.mul(1n, a), Nat.mul(a, 1n), A.mul_comm(1n, a))), (A.le_of_eq(Nat.mul(60n, Nat.mul(k, 1n+p)), Nat.mul(k, Nat.mul(60n, 1n+p)), R.mul_left(60n, k, 1n+p)), Unit{})))), {==})

# Up to k plastanium a second take no more than k compressors.
def upto(w: R.Rate, +k: Nat, +h: R.Le(w, R.Rate{k, 0n})) -> T.Le(Best.makers_for(w, Ta.speed(Sz.compressor())), k):
  match w:
    case R.Rate{+a, +p}:
      F.ceil_least(Nat.mul(a, 60n), A.pred(Nat.mul(60n, 1n+p)), k, upto_go(a, p, k, h))

def one_does(+w: R.Rate, +want: Up.positive(w), +le: R.Le(w, R.Rate{1n, 0n})) -> {Best.makers_for(w, Ta.speed(Sz.compressor())) == 1n : Nat}:
  A.le_antisym(Best.makers_for(w, Ta.speed(Sz.compressor())), 1n, upto(w, 1n, le), A.succ_le_of_lt(0n, Best.makers_for(w, Ta.speed(Sz.compressor())), Best.some_maker(w, Ta.speed(Sz.compressor()), want)))

# w: any rate up to 1 plastanium a second, not zero. bs: what there is of titanium and
# plastanium a second, there: of oil; enough of both for w. Then one copy of the 2x4 keeps
# the order for every arrival pattern, luck and timing, and no answer scores lower, or the
# same with fewer copies.
law one_best:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(L.Request{Wr.plastanium(), w, bs})
  for +oil: Wet.Water(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, Md.wet(), R.Rate{1n, 0n})
  for +le: R.Le(w, R.scale(1n, R.Rate{1n, 0n}))
  Wet.Best(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, Wet.design_of(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, Md.wet(), 1n), 1n)

def one_best(w, bs, there, want, fit, oil, le):
  Wet.best_print(Md.wet(), R.Rate{1n, 0n}, W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, core(), placed(), laid(), First.one_compressor(), 1n, want, fit, oil, le, F.lowest(~(m => Sz.limit(m)), 1n), {==},
    (%one_does(w, want, le) : Wet.Floor(W.Order{L.Request{Wr.plastanium(), w, bs}, Wr.plastanium_drinks(), there}, F.lowest(~(m => Sz.limit(m)), _))
      Sz.plast_floor(w, bs, there, want)))

def its_area() -> {Wet.print_area(Md.wet()) == 8n : Nat}:
  {==}
