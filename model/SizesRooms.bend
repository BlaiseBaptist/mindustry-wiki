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

# ---- Floors, for any plan: a checker that compares two ways of writing the table's plan runs out of memory ----

def told(-One: F.Rule(), -Two: F.Rule(), +q: R.Request, +best: F.Plan, f: @+d:B.Design -> @+n:Nat -> D.Yes(Nat.is_lt(0n, n)) -> Two(q, d, n) -> One(q, d, n), floor: F.Floor(One, q, best)) -> F.Floor(Two, q, best):
  +d => +n => +pn => w => floor(d, n, pn, f(d, n, pn, w))

def lower(-One: F.Rule(), +q: R.Request, +best: F.Plan, +mid: F.Plan, b: F.Beats(best, mid), floor: F.Floor(One, q, mid)) -> F.Floor(One, q, best):
  +d => +n => pn => w => F.beats_trans(best, mid, F.Plan{F.area(d), n}, b, floor(d, n, pn, w))
