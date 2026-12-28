import Base
import ../../model/Final.bend as F
import ../../model/Handover.bend as H
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Strips.bend as S
import ../../explore/strips/designs/dry_4.bend as Dry
import ../../explore/strips/designs/leak_0.bend as Leak

# The laws of model/Strips.bend on two designs in 11x2, as they are meant to be read. The other 26 are
# in explore/strips/designs. a and b are the rates of the coal and the sand inlet.

# One that lets coal or sand out serves nothing at all.
law leak_never:
  for +q: R.Request
  for +n: Nat
  for +a: R.Rate
  for +b: R.Rate
  for +want: H.Wanted(q)
  for w: L.works(q, Leak.leak_0(a, b), n)
  Empty

def leak_never(q, n, a, b, want, w):
  Leak.leak_0_fails(q, n, a, b, want, w)

# One that never delivers serves no share of 31 units (of 0.15 silicon a second) or more.
law dry_never:
  for +q: R.Request
  for +n: Nat
  for +a: R.Rate
  for +b: R.Rate
  for +want: H.Wanted(q)
  for +pos: M.Yes(Nat.is_lt(0n, n))
  for +u: M.Yes(Nat.is_le(31n, F.units(M.split(q, Nat.sub(n, 1n)))))
  for w: L.works(q, Dry.dry_4(a, b), n)
  Empty

def dry_never(q, n, a, b, want, pos, u, w):
  Dry.dry_4_fails(q, n, a, b, S.share_four(q, n, want, pos, u), w)

# 4.5 silicon a second does not need four smelters, 4.65 does, and 9 in two copies does not.
def ask(num: Nat, less: Nat) -> R.Request:
  R.Request{R.Rate{num, less}, R.Rate{30n, 0n}, R.Rate{30n, 0n}}

def three_do() -> {H.ample(R.per_tick(R.Rate{9n, 1n}), 1n, 3n) == True{} : Bool}:
  {==}

def four_needed() -> S.Needs_four(ask(93n, 19n), 1n):
  {==}

def two_copies() -> {H.ample(R.per_tick(R.Rate{9n, 0n}), 2n, 3n) == True{} : Bool}:
  {==}
