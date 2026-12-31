import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./NoTight.bend as Nt
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Rate.bend as R
import ./Rooms3.bend as R3
import ./RuleRooms3.bend as RR
import ./SizesDraw.bend as D
import ./SizesLimit.bend as Li
import ./SizesRooms.bend as Ro
import ./Slope.bend as Sl
import ./Table.bend as X
import ./Tight.bend as Ti
import ./Top.bend as Top
import ./Yield.bend as Y

# The Rooms of requests that need seven smelters, from a limit of 40 tiles.

# ---- Seven smelters: 40 tiles ----

def limit_7(m: Nat) -> Nat:
  R3.raised(7n, 40n, m)

def least_7(m: Nat) -> D.Yes(Nat.is_le(limit_7(1n), limit_7(1n+m))):
  +k = m
  R3.either_le(Nat.is_eq(1n+k, 7n), 8n, 40n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

# More than 9 and up to 10.5 silicon a second.
law seven_from:
  for big: Li.From(RR.official, 181n, 40n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 7n : Nat}
  RR.Rooms(F.ask(a, p, c, s))

def ask_7(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate) -> @+d:B.Design -> @+n:Nat -> D.Yes(Nat.is_lt(0n, n)) -> RR.official(F.ask(a, p, c, s), d, n) -> Ro.Works(7n, 181n, F.ask(a, p, c, s), d, n):
  +d => +n => pn => w => (w, Ro.asked_if(7n, 181n, F.ask(a, p, c, s), n, z => R3.low_share(F.ask(a, p, c, s), n, 6n, {==}, z), Pl.decide(Nat.is_eq(F.share_needs(F.ask(a, p, c, s), n), 7n))))

def seven_from(big, a, p, c, s, need):
  Ro.rooms_of(F.ask(a, p, c, s), Ro.told(q => e => m => Ro.Works(7n, 181n, q, e, m), RR.official, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)), ask_7(a, p, c, s),
    F.reaches(~limit_7, ~least_7, q => e => m => Ro.Works(7n, 181n, q, e, m), Ro.raised_size(7n, 181n, 40n, big), a, p, c, s,
      F.row(1n, X.area_at(1n)), X.more_prints(), 6n, X.area_at(7n), Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}, 7n, need, {==})))
