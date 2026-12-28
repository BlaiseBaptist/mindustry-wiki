import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./Rate.bend as R
import ./RowRuns.bend as Rows
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Top
import ./Yield.bend as Y

# The requests whose answer is certain with nothing left to assume: the print
# runs for every supply and luck, and no other design in any number of copies
# scores lower, or as low with fewer copies.

def zero_two(e: {0n == 2n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 0n), 2n, 0n, Equal.sym(Nat, 0n, 2n, e))

def one_two(e: {1n == 2n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 1n), 2n, 1n, Equal.sym(Nat, 1n, 2n, e))

# Two smelters are needed from 11 to 20 units, and there the 2x6 is the best row.
def upto_20(+u: Nat, +e: {F.ceil(u, 9n) == 2n : Nat}) -> X.Yes(Nat.is_le(u, 20n)):
  %e : X.Yes(Nat.is_le(u, Nat.mul(_, 10n)))
  F.ceil_enough(u, 9n)

def Best(u: Nat) -> Data:
  {X.place(Top.best_row(X.prints(), u)) == 2n : Nat}

def best_11() -> Best(11n):
  {==}

def best_12() -> Best(12n):
  {==}

def best_13() -> Best(13n):
  {==}

def best_14() -> Best(14n):
  {==}

def best_15() -> Best(15n):
  {==}

def best_16() -> Best(16n):
  {==}

def best_17() -> Best(17n):
  {==}

def best_18() -> Best(18n):
  {==}

def best_19() -> Best(19n):
  {==}

def best_20() -> Best(20n):
  {==}

def row_two(u: Nat, +e: {F.ceil(u, 9n) == 2n : Nat}, le: X.Yes(Nat.is_le(u, 20n))) -> Best(u):
  match u:
    case 0n:
      Empty.absurd(Best(0n), A.false_true(zero_two(e)))
    case 1n:
      Empty.absurd(Best(1n), A.false_true(one_two(e)))
    case 2n:
      Empty.absurd(Best(2n), A.false_true(one_two(e)))
    case 3n:
      Empty.absurd(Best(3n), A.false_true(one_two(e)))
    case 4n:
      Empty.absurd(Best(4n), A.false_true(one_two(e)))
    case 5n:
      Empty.absurd(Best(5n), A.false_true(one_two(e)))
    case 6n:
      Empty.absurd(Best(6n), A.false_true(one_two(e)))
    case 7n:
      Empty.absurd(Best(7n), A.false_true(one_two(e)))
    case 8n:
      Empty.absurd(Best(8n), A.false_true(one_two(e)))
    case 9n:
      Empty.absurd(Best(9n), A.false_true(one_two(e)))
    case 10n:
      Empty.absurd(Best(10n), A.false_true(one_two(e)))
    case 11n:
      best_11()
    case 12n:
      best_12()
    case 13n:
      best_13()
    case 14n:
      best_14()
    case 15n:
      best_15()
    case 16n:
      best_16()
    case 17n:
      best_17()
    case 18n:
      best_18()
    case 19n:
      best_19()
    case 20n:
      best_20()
    case 21n+r:
      Empty.absurd(Best(21n+r), A.false_true(le))

def units_two(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) ->
    {F.ceil(F.units(F.ask(a, p, c, s)), 9n) == 2n : Nat}:
  +q = {F.ask(a, p, c, s) : R.Request}
  Equal.trans(Nat, F.ceil(F.units(q), 9n), F.needed(q), 2n, Equal.sym(Nat, F.needed(q), F.ceil(F.units(q), 9n), F.needed_units(a, p, c, s)), need)

def run_at(-k: Nat, +q: R.Request, e: {k == 2n : Nat}) -> Y.Wants(q) -> Supply.Fits(q) -> X.Runs(k, q):
  want => fit =>
    %Equal.sym(Nat, k, 2n, e) : X.Runs(_, q)
    Rows.runs_two(q, want, fit)

def run_two(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) -> Top.Run(F.ask(a, p, c, s)):
  +u = {F.units(F.ask(a, p, c, s)) : Nat}
  +e = {units_two(a, p, c, s, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 9n) == 2n : Nat}}
  run_at(X.place(Top.best_row(X.prints(), F.units(F.ask(a, p, c, s)))), F.ask(a, p, c, s), row_two(u, e, upto_20(u, e)))

# Every request for more than 1.5 and at most 3 silicon a second that fits: a
# design that works, and none that beats it.
law certain_two:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  F.Certain(F.loose, F.ask(a, p, c, s))

def certain_two(a, p, c, s, fit, need):
  Top.sure(F.ask(a, p, c, s), {==}, fit, run_two(a, p, c, s, need), Top.rooms_two(a, p, c, s, need))
