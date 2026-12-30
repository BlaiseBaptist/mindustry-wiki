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
import ./Slope.bend as Sl
import ./Table.bend as X
import ./Tight.bend as Ti
import ./Top.bend as Top
import ./Yield.bend as Y

# From a size limit for the official law, Rule.works, to the Rooms of model/RuleTop.bend for requests that
# need six or seven smelters.

def to_loose() -> F.Stricter(RR.official):
  q => d => n => w =>
    +a = q
    +b = d
    +c = n
    RR.steady(a, b, c, w)

# ---- The law for one request ----

# What q makes in one copy is u units or more if that takes k smelters.
def Asked(+k: Nat, +u: Nat, +q: R.Request, +n: Nat) -> Data:
  D.Yes(Bool.not(Nat.is_eq(F.share_needs(q, n), k)) || Nat.is_le(u, Li.share(q, n)))

def Works(+k: Nat, +u: Nat, q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  RR.official(a, b, c) & Asked(k, u, a, c)

def raise(b: Bool, +k: Nat, +u: Nat, -a: Nat, -x: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: D.Yes(Nat.is_lt(0n, n)), w: RR.official(q, d, n), s: D.Yes(Bool.not(Nat.is_eq(F.share_needs(q, n), k)) || Nat.is_le(u, Li.share(q, n))),
    big: Li.From(RR.official, u, a), rest: L.works(q, d, n) -> D.Yes(Nat.is_le(x, F.area(d))), +e: {Nat.is_eq(F.share_needs(q, n), k) == b : Bool}) -> D.Yes(Nat.is_le(R3.either(b, a, x), F.area(d))):
  match b:
    case True{}:
      big(q, d, n, want, pn, (%e : D.Yes(Bool.not(_) || Nat.is_le(u, Li.share(q, n))) s), w)
    case False{}:
      rest(RR.steady(q, d, n, w))

def raised_go(+k: Nat, +u: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: D.Yes(Nat.is_lt(0n, n)), big: Li.From(RR.official, u, a), w: RR.official(q, d, n) & Asked(k, u, q, n)) -> D.Yes(Nat.is_le(R3.raised(k, a, F.share_needs(q, n)), F.area(d))):
  (o, s) = w
  raise(Nat.is_eq(F.share_needs(q, n), k), k, u, a, Sl.top_limit(F.share_needs(q, n)), q, d, n, want, pn, o, s, big, v => Sl.size_top()(q, d, n, want, pn, v), {==})

def raised_size(+k: Nat, +u: Nat, +a: Nat, big: Li.From(RR.official, u, a)) -> F.Size(q => d => n => Works(k, u, q, d, n), m => R3.raised(k, a, m)):
  +q => +d => +n => +want => +pn => w => raised_go(k, u, a, q, d, n, want, pn, big, w)

# ---- What the request asks of one copy ----

def one_copy(+x: Nat, +u: Nat, +lo: D.Yes(Nat.is_le(u, x))) -> D.Yes(Nat.is_le(u, F.ceil(x, 0n))):
  A.le_trans(u, x, F.ceil(x, 0n), lo, (%A.mul_one(F.ceil(x, 0n)) : D.Yes(Nat.is_le(x, _)) F.ceil_enough(x, 0n)))

# Two copies of what six smelters make in one need three each.
def half(+x: Nat, +j: Nat, +hi: D.Yes(Nat.is_le(x, 180n))) -> D.Yes(Nat.is_le(F.ceil(x, 1n+j), 90n)):
  F.ceil_least(x, 1n+j, 90n, A.le_trans(x, 180n, Nat.mul(90n, 2n+j), hi, A.mul_le_mul_l(90n, 2n, 2n+j, A.zero_le(j))))

def six_copies(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +u: Nat, +lo: D.Yes(Nat.is_le(u, F.units(F.ask(a, p, c, s)))), +hi: D.Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 180n)), n: Nat, pn: D.Yes(Nat.is_lt(0n, n)), +z: {F.share_needs(F.ask(a, p, c, s), n) == 6n : Nat}) -> D.Yes(Nat.is_le(u, Li.share(F.ask(a, p, c, s), n))):
  match n:
    case 0n:
      Empty.absurd(D.Yes(Nat.is_le(u, Li.share(F.ask(a, p, c, s), 0n))), A.false_true(pn))
    case 1n+0n:
      %Equal.sym(Nat, Li.share(F.ask(a, p, c, s), 1n), F.ceil(F.units(F.ask(a, p, c, s)), 0n), F.share_units(a, p, c, s, 0n)) : D.Yes(Nat.is_le(u, _))
      one_copy(F.units(F.ask(a, p, c, s)), u, lo)
    case 1n+1n++j:
      Empty.absurd(D.Yes(Nat.is_le(u, Li.share(F.ask(a, p, c, s), 2n+j))), A.false_true(A.le_trans(151n, F.ceil(F.units(F.ask(a, p, c, s)), 1n+j), 90n,
        (%F.share_units(a, p, c, s, 1n+j) : D.Yes(Nat.is_le(151n, _)) R3.low_share(F.ask(a, p, c, s), 2n+j, 5n, {==}, z)), half(F.units(F.ask(a, p, c, s)), j, hi))))

def asked_if(+k: Nat, +u: Nat, +q: R.Request, +n: Nat, f: {F.share_needs(q, n) == k : Nat} -> D.Yes(Nat.is_le(u, Li.share(q, n))), d: D.Yes(Nat.is_eq(F.share_needs(q, n), k)) | D.Yes(Bool.not(Nat.is_eq(F.share_needs(q, n), k)))) -> Asked(k, u, q, n):
  match d:
    case Inl{y}:
      PF.or_r(Bool.not(Nat.is_eq(F.share_needs(q, n), k)), Nat.is_le(u, Li.share(q, n)), f(A.eq_of_is_eq(F.share_needs(q, n), k, y)))
    case Inr{y}:
      PF.or_l(Bool.not(Nat.is_eq(F.share_needs(q, n), k)), Nat.is_le(u, Li.share(q, n)), y)

def rooms_of(+q: R.Request, floor: F.Floor(RR.official, q, Top.plan(q))) -> RR.Rooms(q):
  +k => o => +d => w => floor(d, 1n+k, {==}, w)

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

def seven_from(big, a, p, c, s, need):
  rooms_of(F.ask(a, p, c, s), +d => +n => pn => w => F.reaches(~limit_7, ~least_7, q => e => m => Works(7n, 181n, q, e, m), raised_size(7n, 181n, 40n, big), a, p, c, s,
    F.row(1n, X.area_at(1n)), X.more_prints(), 6n, X.area_at(7n), Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}, 7n, need, {==})(d, n, pn,
      (w, asked_if(7n, 181n, F.ask(a, p, c, s), n, z => R3.low_share(F.ask(a, p, c, s), n, 6n, {==}, z), Pl.decide(Nat.is_eq(F.share_needs(F.ask(a, p, c, s), n), 7n))))))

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

def six_from(u, big, a, p, c, s, need, lo, hi):
  rooms_of(F.ask(a, p, c, s), +d => +n => +pn => w => F.reaches(~limit_6, ~least_6, q => e => m => Works(6n, u, q, e, m), raised_size(6n, u, 35n, big), a, p, c, s,
    F.row(1n, X.area_at(1n)), X.more_prints(), 5n, X.area_at(6n), Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}, 6n, need, {==})(d, n, pn,
      (w, asked_if(6n, u, F.ask(a, p, c, s), n, z => six_copies(a, p, c, s, u, lo, hi, n, pn, z), Pl.decide(Nat.is_eq(F.share_needs(F.ask(a, p, c, s), n), 6n))))))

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

def six_32(big, a, p, c, s, need, hi):
  rooms_of(F.ask(a, p, c, s), +d => +n => pn => w => F.beats_trans(Top.plan(F.ask(a, p, c, s)), F.Plan{32n, 1n}, F.Plan{F.area(d), n}, plan_32(F.ask(a, p, c, s), F.units_pos(F.ask(a, p, c, s), {==}), hi),
    F.beats_trans(F.Plan{32n, 1n}, F.lowest(~limit_32, F.needed(F.ask(a, p, c, s))), F.Plan{F.area(d), n}, low_32(F.needed(F.ask(a, p, c, s)), need),
      F.rival(~limit_32, ~least_32, q => e => m => Works(6n, 151n, q, e, m), a, p, c, s, raised_size(6n, 151n, 32n, big), d, n, pn,
        (w, asked_if(6n, 151n, F.ask(a, p, c, s), n, z => R3.low_share(F.ask(a, p, c, s), n, 5n, {==}, z), Pl.decide(Nat.is_eq(F.share_needs(F.ask(a, p, c, s), n), 6n))))))))
