import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorRows.bend as Rows
import ./FloorTable.bend as Ta
import ./FloorTouch.bend as T
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./Rate.bend as Rate

# How many tiles a print needs that makes graphite in multi-presses: an instance
# of FloorTable.size (session bend2-floor) for a 3x3 machine with power and one
# item from outside. Pipes only make the box larger (GenWet.dry_area).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What one makes: item 0, two at a time, every 30 ticks.
def kind() -> FF.Orb:
  FF.Orb{0n, 2n, 30n, 536870912}

# 12, 21, 33, 42, 54 and 63 tiles for one to six presses, then 9.25 a press.
def limit(m: Nat) -> Nat:
  match m:
    case +m:
      Ta.limit([12n, 21n, 33n, 42n, 54n, 63n], 2n, True{}, m)

def scan_1() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 1n, 12n):
  {==}

def scan_2() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 2n, 21n):
  {==}

def scan_3() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 3n, 33n):
  {==}

def scan_4() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 4n, 42n):
  {==}

def scan_5() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 5n, 54n):
  {==}

def scan_6() -> T.Clean(T.Job{2n, True{}, 2n, False{}}, 6n, 63n):
  {==}

def from_6() -> Yes(Ta.scanned([63n], T.Job{2n, True{}, 2n, False{}}, 6n)):
  Rows.row_add(63n, [], T.Job{2n, True{}, 2n, False{}}, 6n, scan_6(), Rows.no_row(T.Job{2n, True{}, 2n, False{}}, 7n))

def from_5() -> Yes(Ta.scanned([54n, 63n], T.Job{2n, True{}, 2n, False{}}, 5n)):
  Rows.row_add(54n, [63n], T.Job{2n, True{}, 2n, False{}}, 5n, scan_5(), from_6())

def from_4() -> Yes(Ta.scanned([42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 4n)):
  Rows.row_add(42n, [54n, 63n], T.Job{2n, True{}, 2n, False{}}, 4n, scan_4(), from_5())

def from_3() -> Yes(Ta.scanned([33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 3n)):
  Rows.row_add(33n, [42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 3n, scan_3(), from_4())

def from_2() -> Yes(Ta.scanned([21n, 33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 2n)):
  Rows.row_add(21n, [33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 2n, scan_2(), from_3())

def from_1() -> Yes(Ta.scanned([12n, 21n, 33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 1n)):
  Rows.row_add(12n, [21n, 33n, 42n, 54n, 63n], T.Job{2n, True{}, 2n, False{}}, 1n, scan_1(), from_2())

def table() -> {[limit(1n), limit(2n), limit(3n), limit(4n), limit(5n), limit(6n), limit(7n), limit(8n)] == [12n, 21n, 33n, 42n, 54n, 63n, 66n, 75n] : +List<Nat>}:
  {==}

def least(m: Nat) -> Yes(Nat.is_le(limit(1n), limit(1n+m))):
  Rows.rises(m, [12n, 21n, 33n, 42n, 54n, 63n], 2n, True{}, {==})

law dry_size:
  Best.Size(Ws.graphite_with_water(), Ta.speed(kind()), m => limit(m))

def dry_size():
  Ta.size(Ws.graphite_with_water(), kind(), [12n, 21n, 33n, 42n, 54n, 63n], [1n], {==}, 2n, True{}, {==}, {==}, {==}, {==}, {==}, {==}, from_1())

# THE LEAST SCORE of any answer to a request for w graphite a second, over all
# numbers of copies, pipes and all.
law floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +ds: +List<W.Drink>
  for +there: +List<Rate.Rate>
  for +want: Up.positive(w)
  Wet.Floor(W.Order{L.Request{Ws.graphite_with_water(), w, bs}, ds, there}, F.lowest(~(m => limit(m)), Best.makers_for(w, Ta.speed(kind()))))

def floor(w, bs, ds, there, want):
  Wet.dry_floor(W.Order{L.Request{Ws.graphite_with_water(), w, bs}, ds, there}, F.lowest(~(m => limit(m)), Best.makers_for(w, Ta.speed(kind()))),
    Best.floor(~(m => limit(m)), ~(m => least(m)), Ta.speed(kind()), {==}, L.Request{Ws.graphite_with_water(), w, bs}, want, dry_size()))
