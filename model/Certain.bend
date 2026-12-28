import Base
import ./Arith.bend as A
import ./Final.bend as F
import ./FourRuns.bend as Four
import ./Rate.bend as R
import ./RowRuns.bend as Rows
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Top
import ./Yield.bend as Y

# The requests whose answer is certain with nothing left to assume, up to 3
# silicon a second: the print runs for every supply and luck, and no other design
# in any number of copies scores lower, or as low with fewer copies.

def zero_one(e: {0n == 1n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 0n), 1n, 0n, Equal.sym(Nat, 0n, 1n, e))

def zero_two(e: {0n == 2n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 0n), 2n, 0n, Equal.sym(Nat, 0n, 2n, e))

def one_two(e: {1n == 2n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 1n), 2n, 1n, Equal.sym(Nat, 1n, 2n, e))

# k is the place of the best row for a request of u units.
def Best(+k: Nat, u: Nat) -> Data:
  {X.place(Top.best_row(X.prints(), u)) == k : Nat}

def upto(+k: Nat, +u: Nat, +e: {F.ceil(u, 29n) == k : Nat}) -> X.Yes(Nat.is_le(u, Nat.mul(k, 30n))):
  %e : X.Yes(Nat.is_le(u, Nat.mul(_, 30n)))
  F.ceil_enough(u, 29n)

# ---- one: 1 to 30 units ----

def best_1() -> Best(1n, 1n):
  {==}

def best_2() -> Best(1n, 2n):
  {==}

def best_3() -> Best(1n, 3n):
  {==}

def best_4() -> Best(1n, 4n):
  {==}

def best_5() -> Best(1n, 5n):
  {==}

def best_6() -> Best(1n, 6n):
  {==}

def best_7() -> Best(1n, 7n):
  {==}

def best_8() -> Best(1n, 8n):
  {==}

def best_9() -> Best(1n, 9n):
  {==}

def best_10() -> Best(1n, 10n):
  {==}

def best_11() -> Best(1n, 11n):
  {==}

def best_12() -> Best(1n, 12n):
  {==}

def best_13() -> Best(1n, 13n):
  {==}

def best_14() -> Best(1n, 14n):
  {==}

def best_15() -> Best(1n, 15n):
  {==}

def best_16() -> Best(1n, 16n):
  {==}

def best_17() -> Best(1n, 17n):
  {==}

def best_18() -> Best(1n, 18n):
  {==}

def best_19() -> Best(1n, 19n):
  {==}

def best_20() -> Best(1n, 20n):
  {==}

def best_21() -> Best(1n, 21n):
  {==}

def best_22() -> Best(1n, 22n):
  {==}

def best_23() -> Best(1n, 23n):
  {==}

def best_24() -> Best(1n, 24n):
  {==}

def best_25() -> Best(1n, 25n):
  {==}

def best_26() -> Best(1n, 26n):
  {==}

def best_27() -> Best(1n, 27n):
  {==}

def best_28() -> Best(1n, 28n):
  {==}

def best_29() -> Best(1n, 29n):
  {==}

def best_30() -> Best(1n, 30n):
  {==}

def row_one(u: Nat, +e: {F.ceil(u, 29n) == 1n : Nat}, le: X.Yes(Nat.is_le(u, 30n))) -> Best(1n, u):
  match u:
    case 0n:
      Empty.absurd(Best(1n, 0n), A.false_true(zero_one(e)))
    case 1n:
      best_1()
    case 2n:
      best_2()
    case 3n:
      best_3()
    case 4n:
      best_4()
    case 5n:
      best_5()
    case 6n:
      best_6()
    case 7n:
      best_7()
    case 8n:
      best_8()
    case 9n:
      best_9()
    case 10n:
      best_10()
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
    case 21n:
      best_21()
    case 22n:
      best_22()
    case 23n:
      best_23()
    case 24n:
      best_24()
    case 25n:
      best_25()
    case 26n:
      best_26()
    case 27n:
      best_27()
    case 28n:
      best_28()
    case 29n:
      best_29()
    case 30n:
      best_30()
    case 31n+r:
      Empty.absurd(Best(1n, 31n+r), A.false_true(le))

# ---- two: 31 to 60 units ----

def best_31() -> Best(2n, 31n):
  {==}

def best_32() -> Best(2n, 32n):
  {==}

def best_33() -> Best(2n, 33n):
  {==}

def best_34() -> Best(2n, 34n):
  {==}

def best_35() -> Best(2n, 35n):
  {==}

def best_36() -> Best(2n, 36n):
  {==}

def best_37() -> Best(2n, 37n):
  {==}

def best_38() -> Best(2n, 38n):
  {==}

def best_39() -> Best(2n, 39n):
  {==}

def best_40() -> Best(2n, 40n):
  {==}

def best_41() -> Best(2n, 41n):
  {==}

def best_42() -> Best(2n, 42n):
  {==}

def best_43() -> Best(2n, 43n):
  {==}

def best_44() -> Best(2n, 44n):
  {==}

def best_45() -> Best(2n, 45n):
  {==}

def best_46() -> Best(2n, 46n):
  {==}

def best_47() -> Best(2n, 47n):
  {==}

def best_48() -> Best(2n, 48n):
  {==}

def best_49() -> Best(2n, 49n):
  {==}

def best_50() -> Best(2n, 50n):
  {==}

def best_51() -> Best(2n, 51n):
  {==}

def best_52() -> Best(2n, 52n):
  {==}

def best_53() -> Best(2n, 53n):
  {==}

def best_54() -> Best(2n, 54n):
  {==}

def best_55() -> Best(2n, 55n):
  {==}

def best_56() -> Best(2n, 56n):
  {==}

def best_57() -> Best(2n, 57n):
  {==}

def best_58() -> Best(2n, 58n):
  {==}

def best_59() -> Best(2n, 59n):
  {==}

def best_60() -> Best(2n, 60n):
  {==}

def row_two(u: Nat, +e: {F.ceil(u, 29n) == 2n : Nat}, le: X.Yes(Nat.is_le(u, 60n))) -> Best(2n, u):
  match u:
    case 0n:
      Empty.absurd(Best(2n, 0n), A.false_true(zero_two(e)))
    case 1n:
      Empty.absurd(Best(2n, 1n), A.false_true(one_two(e)))
    case 2n:
      Empty.absurd(Best(2n, 2n), A.false_true(one_two(e)))
    case 3n:
      Empty.absurd(Best(2n, 3n), A.false_true(one_two(e)))
    case 4n:
      Empty.absurd(Best(2n, 4n), A.false_true(one_two(e)))
    case 5n:
      Empty.absurd(Best(2n, 5n), A.false_true(one_two(e)))
    case 6n:
      Empty.absurd(Best(2n, 6n), A.false_true(one_two(e)))
    case 7n:
      Empty.absurd(Best(2n, 7n), A.false_true(one_two(e)))
    case 8n:
      Empty.absurd(Best(2n, 8n), A.false_true(one_two(e)))
    case 9n:
      Empty.absurd(Best(2n, 9n), A.false_true(one_two(e)))
    case 10n:
      Empty.absurd(Best(2n, 10n), A.false_true(one_two(e)))
    case 11n:
      Empty.absurd(Best(2n, 11n), A.false_true(one_two(e)))
    case 12n:
      Empty.absurd(Best(2n, 12n), A.false_true(one_two(e)))
    case 13n:
      Empty.absurd(Best(2n, 13n), A.false_true(one_two(e)))
    case 14n:
      Empty.absurd(Best(2n, 14n), A.false_true(one_two(e)))
    case 15n:
      Empty.absurd(Best(2n, 15n), A.false_true(one_two(e)))
    case 16n:
      Empty.absurd(Best(2n, 16n), A.false_true(one_two(e)))
    case 17n:
      Empty.absurd(Best(2n, 17n), A.false_true(one_two(e)))
    case 18n:
      Empty.absurd(Best(2n, 18n), A.false_true(one_two(e)))
    case 19n:
      Empty.absurd(Best(2n, 19n), A.false_true(one_two(e)))
    case 20n:
      Empty.absurd(Best(2n, 20n), A.false_true(one_two(e)))
    case 21n:
      Empty.absurd(Best(2n, 21n), A.false_true(one_two(e)))
    case 22n:
      Empty.absurd(Best(2n, 22n), A.false_true(one_two(e)))
    case 23n:
      Empty.absurd(Best(2n, 23n), A.false_true(one_two(e)))
    case 24n:
      Empty.absurd(Best(2n, 24n), A.false_true(one_two(e)))
    case 25n:
      Empty.absurd(Best(2n, 25n), A.false_true(one_two(e)))
    case 26n:
      Empty.absurd(Best(2n, 26n), A.false_true(one_two(e)))
    case 27n:
      Empty.absurd(Best(2n, 27n), A.false_true(one_two(e)))
    case 28n:
      Empty.absurd(Best(2n, 28n), A.false_true(one_two(e)))
    case 29n:
      Empty.absurd(Best(2n, 29n), A.false_true(one_two(e)))
    case 30n:
      Empty.absurd(Best(2n, 30n), A.false_true(one_two(e)))
    case 31n:
      best_31()
    case 32n:
      best_32()
    case 33n:
      best_33()
    case 34n:
      best_34()
    case 35n:
      best_35()
    case 36n:
      best_36()
    case 37n:
      best_37()
    case 38n:
      best_38()
    case 39n:
      best_39()
    case 40n:
      best_40()
    case 41n:
      best_41()
    case 42n:
      best_42()
    case 43n:
      best_43()
    case 44n:
      best_44()
    case 45n:
      best_45()
    case 46n:
      best_46()
    case 47n:
      best_47()
    case 48n:
      best_48()
    case 49n:
      best_49()
    case 50n:
      best_50()
    case 51n:
      best_51()
    case 52n:
      best_52()
    case 53n:
      best_53()
    case 54n:
      best_54()
    case 55n:
      best_55()
    case 56n:
      best_56()
    case 57n:
      best_57()
    case 58n:
      best_58()
    case 59n:
      best_59()
    case 60n:
      best_60()
    case 61n+r:
      Empty.absurd(Best(2n, 61n+r), A.false_true(le))

# ---- The two laws ----

def units_are(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +k: Nat, need: {F.needed(F.ask(a, p, c, s)) == k : Nat}) ->
    {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == k : Nat}:
  +q = {F.ask(a, p, c, s) : R.Request}
  Equal.trans(Nat, F.ceil(F.units(q), 29n), F.needed(q), k, Equal.sym(Nat, F.needed(q), F.ceil(F.units(q), 29n), F.needed_units(a, p, c, s)), need)

def at_one(-k: Nat, +q: R.Request, e: {k == 1n : Nat}) -> Y.Wants(q) -> Supply.Fits(q) -> X.Runs(k, q):
  want => fit =>
    %Equal.sym(Nat, k, 1n, e) : X.Runs(_, q)
    Four.four_runs(q, want, fit)

def run_one(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}) -> Top.Run(F.ask(a, p, c, s)):
  +u = {F.units(F.ask(a, p, c, s)) : Nat}
  +e = {units_are(a, p, c, s, 1n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 1n : Nat}}
  at_one(X.place(Top.best_row(X.prints(), F.units(F.ask(a, p, c, s)))), F.ask(a, p, c, s), row_one(u, e, upto(1n, u, e)))

# Every request for something, up to 1.5 silicon a second, that fits: the 4x2 of 8 tiles.
law certain_one:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  F.Certain(F.loose, F.ask(a, p, c, s))

def certain_one(a, p, c, s, fit, need):
  Top.sure(F.ask(a, p, c, s), {==}, fit, run_one(a, p, c, s, need), Top.rooms_one(a, p, c, s, need))

def at_two(-k: Nat, +q: R.Request, e: {k == 2n : Nat}) -> Y.Wants(q) -> Supply.Fits(q) -> X.Runs(k, q):
  want => fit =>
    %Equal.sym(Nat, k, 2n, e) : X.Runs(_, q)
    Rows.runs_two(q, want, fit)

def run_two(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) -> Top.Run(F.ask(a, p, c, s)):
  +u = {F.units(F.ask(a, p, c, s)) : Nat}
  +e = {units_are(a, p, c, s, 2n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 2n : Nat}}
  at_two(X.place(Top.best_row(X.prints(), F.units(F.ask(a, p, c, s)))), F.ask(a, p, c, s), row_two(u, e, upto(2n, u, e)))

# Every request for more than 1.5 and up to 3 silicon a second that fits: the 2x6 of 12 tiles.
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
