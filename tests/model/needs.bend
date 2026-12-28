import Base
import ../../model/Final.bend as F
import ../../model/Five.bend as V
import ../../model/Needs.bend as N
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as X
import ../../model/Yield.bend as Y

# Checked by --verdict. Three, four and five smelters are certain from the Runs
# of one print, Flow, and Last for four.

def three(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +lo: F.Yes(Nat.is_lt(60n, F.units(F.ask(a, p, c, s)))), +hi: F.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 90n)),
    fit: Supply.Fits(F.ask(a, p, c, s)), run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(3n, F.ask(a, p, c, s)), flow: N.Flow(3n)) ->
    F.Certain(F.loose, F.ask(a, p, c, s)):
  V.certain_three(a, p, c, s, lo, hi, fit, run, N.need_three(flow))

def four(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +lo: F.Yes(Nat.is_lt(90n, F.units(F.ask(a, p, c, s)))), +hi: F.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 120n)),
    fit: Supply.Fits(F.ask(a, p, c, s)), run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(4n, F.ask(a, p, c, s)), flow: N.Flow(4n), last: N.Last()) ->
    F.Certain(F.loose, F.ask(a, p, c, s)):
  V.certain_four(a, p, c, s, lo, hi, fit, run, N.need_four(flow, last))

def five(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +lo: F.Yes(Nat.is_lt(120n, F.units(F.ask(a, p, c, s)))), +hi: F.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 150n)),
    fit: Supply.Fits(F.ask(a, p, c, s)), run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(5n, F.ask(a, p, c, s)), flow: N.Flow(5n)) ->
    F.Certain(F.loose, F.ask(a, p, c, s)):
  V.certain_five(a, p, c, s, lo, hi, fit, run, N.need_five(flow))
