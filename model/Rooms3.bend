import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Flow.bend as Flow
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Slope.bend as Sl
import ./Table.bend as X
import ./Top.bend as Top
import ./Yield.bend as Y

# Top.Rooms for every request that needs three, four or five smelters, out of the
# size limits of Flow.bend. What those leave open stays open here, as named arguments.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# From is told in units of 0.05 silicon a second, Need in smelters
# ----------------------------------------------------------------

def low_units(+U: Nat, +h: Nat, +e: {F.ceil(U, 29n) == 1n+h : Nat}, o: Yes(Nat.is_le(U, Nat.mul(h, 30n))) | Yes(Nat.is_lt(Nat.mul(h, 30n), U))) ->
    Yes(Nat.is_le(1n+Nat.mul(h, 30n), U)):
  match o:
    case Inl{+x}:
      Empty.absurd(Yes(Nat.is_le(1n+Nat.mul(h, 30n), U)), X.refused(Nat.is_lt(h, h),
        A.lt_of_succ_le(h, h, (%e : Yes(Nat.is_le(_, h)) F.ceil_least(U, 29n, h, x))), A.lt_irrefl(h)))
    case Inr{x}:
      A.succ_le_of_lt(Nat.mul(h, 30n), U, x)

def low_ask(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +h: Nat, z: {F.needed(F.ask(a, p, c, s)) == 1n+h : Nat}) ->
    Yes(Nat.is_le(1n+Nat.mul(h, 30n), F.units(F.ask(a, p, c, s)))):
  +U = {F.units(F.ask(a, p, c, s)) : Nat}
  low_units(U, h, Equal.trans(Nat, F.ceil(U, 29n), F.needed(F.ask(a, p, c, s)), 1n+h,
    Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), F.ceil(U, 29n), F.needed_units(a, p, c, s)), z), A.le_or_gt(U, Nat.mul(h, 30n)))

def low_share(q: R.Request, +n: Nat, +h: Nat, want: Y.Wants(q), z: {F.share_needs(q, n) == 1n+h : Nat}) ->
    Yes(Nat.is_le(1n+Nat.mul(h, 30n), F.units(M.split(q, Nat.sub(n, 1n))))):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      Empty.absurd(Yes(Nat.is_le(1n+Nat.mul(h, 30n), F.units(M.split(R.Request{R.Rate{0n, p}, c, s}, Nat.sub(n, 1n))))), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      low_ask(a, Nat.add(p, Nat.mul(Nat.sub(n, 1n), 1n+p)), M.share(c, Nat.sub(n, 1n)), M.share(s, Nat.sub(n, 1n)), h, z)

law need_from:
  for +h: Nat
  for +a: Nat
  for big: Top.From(1n+Nat.mul(h, 30n), a)
  F.Need(F.loose, 1n+h, a)

def need_from(h, a, big):
  +q => +d => +n => +want => +pn => z => w => big(q, d, n, want, pn, low_share(q, n, h, want, z), w)

# The limit Slope.top_limit, with a tiles for k smelters
# ------------------------------------------------------

def either(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      x
    case False{}:
      y

def either_le(b: Bool, -c: Nat, -x: Nat, -y: Nat, f: Yes(Nat.is_le(c, x)), g: Yes(Nat.is_le(c, y))) -> Yes(Nat.is_le(c, either(b, x, y))):
  match b:
    case True{}:
      f
    case False{}:
      g

def raise(b: Bool, +k: Nat, -a: Nat, -x: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n),
    need: F.Need(F.loose, k, a), rest: L.works(q, d, n) -> Yes(Nat.is_le(x, F.area(d))), e: {Nat.is_eq(F.share_needs(q, n), k) == b : Bool}) ->
    Yes(Nat.is_le(either(b, a, x), F.area(d))):
  match b:
    case True{}:
      need(q, d, n, want, pn, A.eq_of_is_eq(F.share_needs(q, n), k, e), w)
    case False{}:
      rest(w)

def raised(+k: Nat, +a: Nat, +m: Nat) -> Nat:
  either(Nat.is_eq(m, k), a, Sl.top_limit(m))

def raised_size(+k: Nat, +a: Nat, need: F.Need(F.loose, k, a)) -> F.Size(F.loose, m => raised(k, a, m)):
  +q => +d => +n => +want => +pn => w =>
    raise(Nat.is_eq(F.share_needs(q, n), k), k, a, Sl.top_limit(F.share_needs(q, n)), q, d, n, want, pn, w, need,
      v => Sl.size_top()(q, d, n, want, pn, v), {==})

def limit_3(m: Nat) -> Nat:
  raised(3n, 18n, m)

def least_3(m: Nat) -> Yes(Nat.is_le(limit_3(1n), limit_3(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 3n), 8n, 18n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

def limit_4(m: Nat) -> Nat:
  raised(4n, 24n, m)

def least_4(m: Nat) -> Yes(Nat.is_le(limit_4(1n), limit_4(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 4n), 8n, 24n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

def limit_5(m: Nat) -> Nat:
  raised(5n, 28n, m)

def least_5(m: Nat) -> Yes(Nat.is_le(limit_5(1n), limit_5(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 5n), 8n, 28n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

# The Rooms
# ---------

# More than 3 and up to 4.5 silicon a second.
law three_from:
  for big: Top.From(61n, 18n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def three_from(big, a, p, c, s, need):
  Top.rooms_of(F.ask(a, p, c, s), F.reaches(~limit_3, ~least_3, F.loose, raised_size(3n, 18n, need_from(2n, 18n, big)), a, p, c, s,
    F.row(1n, X.area_at(1n)), X.more_prints(), 2n, X.area_at(3n), Inr{Inr{Inl{{==}}}}, 3n, need, {==}))

# More than 4.5 and up to 6 silicon a second.
law four_from:
  for big: Top.From(91n, 24n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def four_from(big, a, p, c, s, need):
  Top.rooms_of(F.ask(a, p, c, s), F.reaches(~limit_4, ~least_4, F.loose, raised_size(4n, 24n, need_from(3n, 24n, big)), a, p, c, s,
    F.row(1n, X.area_at(1n)), X.more_prints(), 3n, X.area_at(4n), Inr{Inr{Inr{Inl{{==}}}}}, 4n, need, {==}))

# More than 6 and up to 7.5 silicon a second.
law five_from:
  for big: Top.From(121n, 28n)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def five_from(big, a, p, c, s, need):
  Top.rooms_of(F.ask(a, p, c, s), F.reaches(~limit_5, ~least_5, F.loose, raised_size(5n, 28n, need_from(4n, 28n, big)), a, p, c, s,
    F.row(1n, X.area_at(1n)), X.more_prints(), 4n, X.area_at(5n), Inr{Inr{Inr{Inr{Inl{{==}}}}}}, 5n, need, {==}))

law rooms_three:
  for leak: Flow.NoLeak()
  for cross: Flow.NoCross()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def rooms_three(leak, cross, a, p, c, s, need):
  three_from(Flow.from_three(leak, cross), a, p, c, s, need)

law rooms_four:
  for leak: Flow.NoLeak()
  for cross: Flow.NoCross()
  for last: Flow.Last()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def rooms_four(leak, cross, last, a, p, c, s, need):
  four_from(Flow.from_four(leak, cross, last), a, p, c, s, need)

law rooms_five:
  for leak: Flow.NoLeak()
  for cross: Flow.NoCross()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  Top.Rooms(F.ask(a, p, c, s))

def rooms_five(leak, cross, a, p, c, s, need):
  five_from(Flow.from_five(leak, cross), a, p, c, s, need)
