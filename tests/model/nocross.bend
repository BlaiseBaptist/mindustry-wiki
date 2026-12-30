import Base
import ../../model/Arith.bend as A
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Flow.bend as Flow
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/NoCross.bend as N
import ../../model/Rate.bend as R
import ../../model/Top.bend as Top
import ../../model/Yield.bend as Y

# What model/NoCross.bend proves, said again in full. This file fails if a law there changes.

def Limit(+u: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> M.Yes(Nat.is_le(u, F.units(M.split(q, Nat.sub(n, 1n))))) ->
    L.works(q, d, n) -> M.Yes(Nat.is_le(a, F.area(d)))

law three_smelters:
  for leak: Flow.NoLeak()
  Limit(61n, 18n)

def three_smelters(leak):
  N.from_three(leak)

law four_smelters:
  for leak: Flow.NoLeak()
  for last: Flow.Last()
  Limit(91n, 24n)

def four_smelters(leak, last):
  N.from_four(leak, last)

law five_smelters:
  for leak: Flow.NoLeak()
  Limit(121n, 28n)

def five_smelters(leak):
  N.from_five(leak)

# They are Top's own limits.
def as_top(leak: Flow.NoLeak()) -> Top.From(61n, 18n):
  N.from_three(leak)

# The ends of the ranges: 3.1 and 4.5, 4.6 and 6, 6.1 and 7.5 silicon a second.
def three_least(leak: Flow.NoLeak()) -> Top.Rooms(F.ask(30n, 9n, R.Rate{10n, 0n}, R.Rate{20n, 0n})):
  N.rooms_three(leak, 30n, 9n, R.Rate{10n, 0n}, R.Rate{20n, 0n}, {==})

def three_most(leak: Flow.NoLeak()) -> Top.Rooms(F.ask(8n, 1n, R.Rate{10n, 0n}, R.Rate{20n, 0n})):
  N.rooms_three(leak, 8n, 1n, R.Rate{10n, 0n}, R.Rate{20n, 0n}, {==})

def four_least(leak: Flow.NoLeak(), last: Flow.Last()) -> Top.Rooms(F.ask(22n, 4n, R.Rate{10n, 0n}, R.Rate{20n, 0n})):
  N.rooms_four(leak, last, 22n, 4n, R.Rate{10n, 0n}, R.Rate{20n, 0n}, {==})

def four_most(leak: Flow.NoLeak(), last: Flow.Last()) -> Top.Rooms(F.ask(5n, 0n, R.Rate{10n, 0n}, R.Rate{20n, 0n})):
  N.rooms_four(leak, last, 5n, 0n, R.Rate{10n, 0n}, R.Rate{20n, 0n}, {==})

def five_least(leak: Flow.NoLeak()) -> Top.Rooms(F.ask(60n, 9n, R.Rate{10n, 0n}, R.Rate{20n, 0n})):
  N.rooms_five(leak, 60n, 9n, R.Rate{10n, 0n}, R.Rate{20n, 0n}, {==})

def five_most(leak: Flow.NoLeak()) -> Top.Rooms(F.ask(14n, 1n, R.Rate{10n, 0n}, R.Rate{20n, 0n})):
  N.rooms_five(leak, 14n, 1n, R.Rate{10n, 0n}, R.Rate{20n, 0n}, {==})

# 3 silicon a second needs two smelters, not three.
def not_three() -> {F.needed(F.ask(2n, 0n, R.Rate{10n, 0n}, R.Rate{20n, 0n})) == 2n : Nat}:
  {==}

def main() -> Unit:
  Unit{}
