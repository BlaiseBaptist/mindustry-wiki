import Base
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Flow.bend as Flow
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/RuleRooms3.bend as RR
import ../../model/Tight.bend as Ti
import ../../model/Top.bend as Top
import ../../model/Slope.bend as Sl
import ../../model/Yield.bend as Y

# What model/Tight.bend and model/RuleRooms3.bend prove, said again in full. This file fails if a law
# there changes.

def Limit(+u: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> M.Yes(Nat.is_le(u, F.units(M.split(q, Nat.sub(n, 1n))))) ->
    L.works(q, d, n) -> M.Yes(Nat.is_le(a, F.area(d)))

law weaker:
  for leak: Flow.NoLeak()
  Ti.NoTight()

def weaker(leak):
  Ti.no_tight(leak)

law three_smelters:
  for leak: Ti.NoTight()
  Limit(61n, 18n)

def three_smelters(leak):
  Ti.from_three(leak)

law four_smelters:
  for leak: Ti.NoTight()
  for last: Flow.Last()
  Limit(91n, 24n)

def four_smelters(leak, last):
  Ti.from_four(leak, last)

law five_smelters:
  for leak: Ti.NoTight()
  Limit(121n, 28n)

def five_smelters(leak):
  Ti.from_five(leak)

law official_three:
  for leak: Ti.NoTight()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  F.Rooms(~Sl.top_limit, RR.official, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)))

def official_three(leak, a, p, c, s, need):
  RR.rooms_three(leak, a, p, c, s, need)
