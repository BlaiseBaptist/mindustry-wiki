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

# The Rooms of requests that need six smelters, from a limit of 35 or 32 tiles.

# ---- Six smelters: 35 tiles ----

def limit_6(m: Nat) -> Nat:
  R3.raised(6n, 35n, m)

def least_6(m: Nat) -> D.Yes(Nat.is_le(limit_6(1n), limit_6(1n+m))):
  +k = m
  R3.either_le(Nat.is_eq(1n+k, 6n), 8n, 35n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

# From u units on, as far as six smelters go (9 silicon a second).
law six_from:
  for +u: Nat
  for big: Li.From(RR.official, u, 35n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 6n : Nat}
  for +lo: D.Yes(Nat.is_le(u, F.units(F.ask(a, p, c, s))))
  for +hi: D.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 180n))
  RR.Rooms(F.ask(a, p, c, s))

def ask_6(+u: Nat, +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +lo: D.Yes(Nat.is_le(u, F.units(F.ask(a, p, c, s)))), +hi: D.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 180n))) ->
    @+d:B.Design -> @+n:Nat -> D.Yes(Nat.is_lt(0n, n)) -> RR.official(F.ask(a, p, c, s), d, n) -> Ro.Works(6n, u, F.ask(a, p, c, s), d, n):
  +d => +n => +pn => w => (w, Ro.asked_if(6n, u, F.ask(a, p, c, s), n, z => Ro.six_copies(a, p, c, s, u, lo, hi, n, pn, z), Pl.decide(Nat.is_eq(F.share_needs(F.ask(a, p, c, s), n), 6n))))

def six_from(u, big, a, p, c, s, need, lo, hi):
  Ro.rooms_of(F.ask(a, p, c, s), Ro.told(q => e => m => Ro.Works(6n, u, q, e, m), RR.official, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)), ask_6(u, a, p, c, s, lo, hi),
    F.reaches(~limit_6, ~least_6, q => e => m => Ro.Works(6n, u, q, e, m), Ro.raised_size(6n, u, 35n, big), a, p, c, s,
      F.row(1n, X.area_at(1n)), X.more_prints(), 5n, X.area_at(6n), Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}, 6n, need, {==})))

# ---- Six smelters: 32 tiles for up to 7.95 silicon a second ----

def limit_32(m: Nat) -> Nat:
  R3.raised(6n, 32n, m)

def least_32(m: Nat) -> D.Yes(Nat.is_le(limit_32(1n), limit_32(1n+m))):
  +k = m
  R3.either_le(Nat.is_eq(1n+k, 6n), 8n, 32n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

def once(+x: Nat, +po: D.Yes(Nat.is_lt(0n, x)), +hi: D.Yes(Nat.is_le(x, 159n))) -> {1n == F.ceil(x, 158n) : Nat}:
  A.le_antisym(1n, F.ceil(x, 158n), A.succ_le_of_lt(0n, F.ceil(x, 158n), F.ceil_pos(x, 158n, po)), F.ceil_least(x, 158n, 1n, hi))

# For any rows: a checker that unfolds the ten rows of the table is slow.
def one_row(+K: Nat, +best: F.Row, +rows: +List<F.Row>, +t: Nat, i: F.Member(F.Row{158n, t}, best <> rows), +po: D.Yes(Nat.is_lt(0n, K)), +hi: D.Yes(Nat.is_le(K, 159n))) -> F.Beats(F.offer(F.choose(rows, K, best), K), F.Plan{t, 1n}):
  %Equal.sym(Nat, 1n, F.ceil(K, 158n), once(K, po, hi)) : F.Beats(F.offer(F.choose(rows, K, best), K), F.Plan{t, _})
  F.choose_any(K, best, rows, F.Row{158n, t}, i)

def plan_32(+q: R.Request, +po: D.Yes(Nat.is_lt(0n, F.units(q))), +hi: D.Yes(Nat.is_le(F.units(q), 159n))) -> F.Beats(Top.plan(q), F.Plan{32n, 1n}):
  one_row(F.units(q), F.row(1n, X.area_at(1n)), X.more_prints(), 32n, Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}, po, hi)

def low_32(+k: Nat, +e: {k == 6n : Nat}) -> F.Beats(F.Plan{32n, 1n}, F.lowest(~limit_32, k)):
  %Equal.sym(Nat, k, 6n, e) : F.Beats(F.Plan{32n, 1n}, F.lowest(~limit_32, _))
  F.wins_true(F.Plan{32n, 1n}, F.lowest(~limit_32, 6n), {==})

law six_32:
  for big: Li.From(RR.official, 151n, 32n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 6n : Nat}
  for +hi: D.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 159n))
  RR.Rooms(F.ask(a, p, c, s))

def ask_32(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate) -> @+d:B.Design -> @+n:Nat -> D.Yes(Nat.is_lt(0n, n)) -> RR.official(F.ask(a, p, c, s), d, n) -> Ro.Works(6n, 151n, F.ask(a, p, c, s), d, n):
  +d => +n => pn => w => (w, Ro.asked_if(6n, 151n, F.ask(a, p, c, s), n, z => R3.low_share(F.ask(a, p, c, s), n, 5n, {==}, z), Pl.decide(Nat.is_eq(F.share_needs(F.ask(a, p, c, s), n), 6n))))

def six_32(big, a, p, c, s, need, hi):
  Ro.rooms_of(F.ask(a, p, c, s), Ro.told(q => e => m => Ro.Works(6n, 151n, q, e, m), RR.official, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)), ask_32(a, p, c, s),
    Ro.lower(q => e => m => Ro.Works(6n, 151n, q, e, m), F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)), F.Plan{32n, 1n}, plan_32(F.ask(a, p, c, s), F.units_pos(F.ask(a, p, c, s), {==}), hi),
      Ro.lower(q => e => m => Ro.Works(6n, 151n, q, e, m), F.ask(a, p, c, s), F.Plan{32n, 1n}, F.lowest(~limit_32, F.needed(F.ask(a, p, c, s))), low_32(F.needed(F.ask(a, p, c, s)), need),
        F.floor_holds(~limit_32, ~least_32, q => e => m => Ro.Works(6n, 151n, q, e, m), a, p, c, s, Ro.raised_size(6n, 151n, 32n, big))))))
