import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FloorCrucible.bend as Fc
import ./FloorSideCrucible.bend as Rows
import ./FloorTable.bend as Ft
import ./GenBest.bend as Best
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./MultiCruAny.bend as Ca
import ./MultiCruClose.bend as Cl
import ./Rate.bend as R
import ./Timing.bend as T

# THE BEST ANSWER FOR SILICON IN ONE CRUCIBLE. That nothing smaller works is
# FloorCrucible.crucible_silicon_size (session bend2-floor, 16ff6b50).
# Written by explore/multi/fill.py from explore/multi/src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def top() -> R.Rate:
  R.Rate{4n, 0n}

def one() -> R.Rate:
  Ft.speed(Fc.crucible_silicon_kind())

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.crucible_silicon(), w, bs}

def core() -> C.Core(Rs.crucible_silicon(), Cl.chosen(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.crucible_silicon(), Cl.chosen()):
  r => {==}

def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})) -> Yes(Nat.is_le(Nat.mul(a, 90n), Nat.mul(1n, 1n+A.pred(Nat.mul(480n, 1n+p))))):
  +l = {(%A.mul_comm(a, 1n) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(Nat.mul(1n, a), Nat.mul(4n, 1n+p))}
  %A.mul_comm(90n, a) : Yes(Nat.is_le(_, Nat.mul(1n, 1n+A.pred(Nat.mul(480n, 1n+p)))))
  @lin{{ 90*a <= 1*b ||| 1*a <= 4*(1+p) :: l ||| 480*(1+p) <= b :: A.le_refl(Nat.mul(480n, 1n+p)) ||| b := 1n+A.pred(Nat.mul(480n, 1n+p)) }}

# Up to 4 silicon a second is the work of one crucible.
def one_crucible_is(w: R.Rate, +want: U.positive(w), +le: R.Le(w, top())) -> {Best.makers_for(w, one()) == 1n : Nat}:
  match w:
    case R.Rate{+a, +p}:
      A.le_antisym(Best.makers_for(R.Rate{a, p}, one()), 1n,
        F.ceil_least(Nat.mul(a, 90n), A.pred(Nat.mul(480n, 1n+p)), 1n, slack(a, p, le)), A.succ_le_of_lt(0n, Best.makers_for(R.Rate{a, p}, one()), Best.some_maker(R.Rate{a, p}, one(), want)))

# w: any rate up to 4 silicon a second, not zero. bs: what there is of each item a
# second, enough sand, coal and pyratite for w. Then one copy of the 3x4 (12 tiles, cost 311) meets
# the request for every arrival pattern, luck and timing (GenLaw.works), and nothing
# built of crucibles that does scores lower, or the same with fewer copies: with any
# number of crucibles, idle ones too, and small and large nodes.
law one_crucible:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, top())
  Best.Best(ask(w, bs), C.design_of(Cl.chosen(), ask(w, bs), 1n), 1n)

def one_crucible(w, bs, want, fit, le):
  Best.best_for(~(m => Rows.crucible_limit(m)), ~(m => Rows.crucible_least(m)), one(), {==}, Cl.chosen(), top(), ask(w, bs), core(), still(), Ca.crucible_any(), Fc.crucible_silicon_size(), 1n, want, fit, le, 1n, one_crucible_is(w, want, le), {==})

def its_size() -> {Best.area(U.base_of(Cl.chosen())) == 12n : Nat}:
  {==}

def its_cost() -> {Best.cost(U.base_of(Cl.chosen())) == 311n : Nat}:
  {==}
