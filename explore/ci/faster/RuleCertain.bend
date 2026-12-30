import Base
import ../../../model/AnyUp.bend as Up
import ./RowPick.bend as C
import ../../../model/Files.bend as W
import ../../../model/Final.bend as F
import ../../../model/OneAny.bend as One
import ../../../model/Rate.bend as R
import ../../../model/RuleTop.bend as Top
import ../../../model/Supply.bend as Supply
import ../../../model/Table.bend as X
import ../../../model/Top.bend as Old
import ../../../model/TwoAny.bend as Two
import ../../../model/Yield.bend as Y

# The requests whose answer is certain under the official law (Rule.works) with
# nothing left to assume, up to 3 silicon a second: the print keeps the request
# however unevenly coal and sand arrive, and no other design that does so scores
# lower in any number of copies, or as low with fewer copies.

# The run is put together here and not handed over: the translator to the kernel
# walks through the whole type of every argument that is a function, and that of a
# running print is large. For the same reason the last step is made once for any q,
# and no def here gives a Run of an ask written out.
def one_at(-k: Nat, +q: R.Request, e: {k == 1n : Nat}) -> Y.Wants(q) -> Supply.Fits(q) -> Up.AnyUp(X.chosen(k), X.rate(X.units_at(k))):
  want => fit =>
    %Equal.sym(Nat, k, 1n, e) : Up.AnyUp(X.chosen(_), X.rate(X.units_at(_)))
    One.one_any()

def run_one_any(+q: R.Request, +e: {F.ceil(F.units(q), 29n) == 1n : Nat}) -> Top.Run(q):
  one_at(X.place(Old.best_row(X.prints(), F.units(q))), q, C.row_one(F.units(q), e, C.upto(1n, F.units(q), e)))

def certain_one_any(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), +e: {F.ceil(F.units(q), 29n) == 1n : Nat}, rooms: Old.Rooms(q)) -> F.Certain(Top.official, q):
  Top.sure(q, want, fit, run_one_any(q, e), Top.rooms_over(q, rooms))

def files_one_any(+m: W.Measure, +q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), +e: {F.ceil(F.units(q), 29n) == 1n : Nat}, rooms: Old.Rooms(q)) -> W.Certain(m, Top.official, q):
  Top.sure_files(m, q, want, fit, run_one_any(q, e), Top.rooms_over(q, rooms))

def two_at(-k: Nat, +q: R.Request, e: {k == 2n : Nat}) -> Y.Wants(q) -> Supply.Fits(q) -> Up.AnyUp(X.chosen(k), X.rate(X.units_at(k))):
  want => fit =>
    %Equal.sym(Nat, k, 2n, e) : Up.AnyUp(X.chosen(_), X.rate(X.units_at(_)))
    Two.two_any()

def run_two_any(+q: R.Request, +e: {F.ceil(F.units(q), 29n) == 2n : Nat}) -> Top.Run(q):
  two_at(X.place(Old.best_row(X.prints(), F.units(q))), q, C.row_two(F.units(q), e, C.upto(2n, F.units(q), e)))

def certain_two_any(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), +e: {F.ceil(F.units(q), 29n) == 2n : Nat}, rooms: Old.Rooms(q)) -> F.Certain(Top.official, q):
  Top.sure(q, want, fit, run_two_any(q, e), Top.rooms_over(q, rooms))

def files_two_any(+m: W.Measure, +q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), +e: {F.ceil(F.units(q), 29n) == 2n : Nat}, rooms: Old.Rooms(q)) -> W.Certain(m, Top.official, q):
  Top.sure_files(m, q, want, fit, run_two_any(q, e), Top.rooms_over(q, rooms))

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
  certain_one_any(F.ask(a, p, c, s), {==}, fit, C.units_are(a, p, c, s, 1n, need), Old.rooms_one(a, p, c, s, need))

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
  certain_two_any(F.ask(a, p, c, s), {==}, fit, C.units_are(a, p, c, s, 2n, need), Old.rooms_two(a, p, c, s, need))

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
  files_one_any(m, F.ask(a, p, c, s), {==}, fit, C.units_are(a, p, c, s, 1n, need), Old.rooms_one(a, p, c, s, need))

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
  files_two_any(m, F.ask(a, p, c, s), {==}, fit, C.units_are(a, p, c, s, 2n, need), Old.rooms_two(a, p, c, s, need))
