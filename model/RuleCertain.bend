import Base
import ./AnyUp.bend as Up
import ./Certain.bend as C
import ./Files.bend as W
import ./Final.bend as F
import ./OneAny.bend as One
import ./Rate.bend as R
import ./RuleTop.bend as Top
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Old
import ./TwoAny.bend as Two
import ./Yield.bend as Y

# The requests whose answer is certain under the official law (Rule.works) with
# nothing left to assume, up to 3 silicon a second: the print keeps the request
# however unevenly coal and sand arrive, and no other design that does so scores
# lower in any number of copies, or as low with fewer copies.

def at_place(-k: Nat, -j: Nat, +q: R.Request, e: {k == j : Nat}, up: Up.AnyUp(X.chosen(j), X.rate(X.units_at(j)))) ->
    Y.Wants(q) -> Supply.Fits(q) -> Up.AnyUp(X.chosen(k), X.rate(X.units_at(k))):
  want => fit =>
    %Equal.sym(Nat, k, j, e) : Up.AnyUp(X.chosen(_), X.rate(X.units_at(_)))
    up

def run_one(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}) -> Top.Run(F.ask(a, p, c, s)):
  +u = {F.units(F.ask(a, p, c, s)) : Nat}
  +e = {C.units_are(a, p, c, s, 1n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 1n : Nat}}
  at_place(X.place(Old.best_row(X.prints(), F.units(F.ask(a, p, c, s)))), 1n, F.ask(a, p, c, s), C.row_one(u, e, C.upto(1n, u, e)), One.one_any())

def run_two(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}) -> Top.Run(F.ask(a, p, c, s)):
  +u = {F.units(F.ask(a, p, c, s)) : Nat}
  +e = {C.units_are(a, p, c, s, 2n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 2n : Nat}}
  at_place(X.place(Old.best_row(X.prints(), F.units(F.ask(a, p, c, s)))), 2n, F.ask(a, p, c, s), C.row_two(u, e, C.upto(2n, u, e)), Two.two_any())

# Every request for something, up to 1.5 silicon a second, that fits: the 4x2 of 8 tiles.
law certain_one:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  F.Certain(Top.official, F.ask(a, p, c, s))

def certain_one(a, p, c, s, fit, need):
  Top.sure(F.ask(a, p, c, s), {==}, fit, run_one(a, p, c, s, need), Top.rooms_over(F.ask(a, p, c, s), Old.rooms_one(a, p, c, s, need)))

# Every request for more than 1.5 and up to 3 silicon a second that fits: the 2x6 of 12 tiles.
law certain_two:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  F.Certain(Top.official, F.ask(a, p, c, s))

def certain_two(a, p, c, s, fit, need):
  Top.sure(F.ask(a, p, c, s), {==}, fit, run_two(a, p, c, s, need), Top.rooms_over(F.ask(a, p, c, s), Old.rooms_two(a, p, c, s, need)))

# The same about blueprint files: no file with any ports, grid links and copies is better.
law files_one:
  for +m: W.Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  W.Certain(m, Top.official, F.ask(a, p, c, s))

def files_one(m, a, p, c, s, fit, need):
  Top.sure_files(m, F.ask(a, p, c, s), {==}, fit, run_one(a, p, c, s, need), Top.rooms_over(F.ask(a, p, c, s), Old.rooms_one(a, p, c, s, need)))

law files_two:
  for +m: W.Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  W.Certain(m, Top.official, F.ask(a, p, c, s))

def files_two(m, a, p, c, s, fit, need):
  Top.sure_files(m, F.ask(a, p, c, s), {==}, fit, run_two(a, p, c, s, need), Top.rooms_over(F.ask(a, p, c, s), Old.rooms_two(a, p, c, s, need)))
