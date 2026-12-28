import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Files.bend as W
import ./Final.bend as F
import ./Law.bend as L
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Rate.bend as R
import ./SharedSize.bend as S
import ./Slope.bend as Sl
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Top
import ./Yield.bend as Y

# What is certain for one to five smelters, and what the least areas for three,
# four and five smelters (SharedSize.bend) give for every request.
#
# The named arguments, all about a copy whose share needs k smelters or more:
#   Flow(k)   a design that works and has exactly k smelters touches (S.touches).
#             A design with more smelters, idle ones too, is not asked.
#   Last()    a design that works is none of the ten drawings S.left_22 (k = 4).
# They enter only in need_three, need_four and need_five. All the rest takes
# Need(k, a), which does not speak of touching.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The arguments
# -------------

# What makes the share of k smelters or more covers a tiles.
def Need(+k: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_le(k, F.share_needs(q, n))) ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, F.area(d)))

def Flow(+k: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_le(k, F.share_needs(q, n))) ->
    L.works(q, d, n) -> Yes(Nat.is_eq(S.smelters_of(d), k)) -> Yes(S.touches(d))

def Last() -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_le(4n, F.share_needs(q, n))) ->
    L.works(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty

# A copy has power for the smelters its share needs
# -------------------------------------------------

law share_powered:
  for q: R.Request
  for +d: B.Design
  for n: Nat
  for want: Y.Wants(q)
  for pn: Yes(Nat.is_lt(0n, n))
  for w: L.works(q, d, n)
  Yes(Nat.is_le(F.share_needs(q, n), PF.powered(d)))

def share_powered(q, d, n, want, pn, w):
  match q n:
    case R.Request{R.Rate{0n, +p}, +c, +s} +n:
      Empty.absurd(Yes(Nat.is_le(F.share_needs(R.Request{R.Rate{0n, p}, c, s}, n), PF.powered(d))), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s} 0n:
      Empty.absurd(Yes(Nat.is_le(F.share_needs(F.ask(a, p, c, s), 0n), PF.powered(d))), A.false_true(pn))
    case R.Request{R.Rate{1n++a, +p}, +c, +s} 1n++k:
      %Equal.sym(Nat, PF.powered(d), Y.powered(d), F.powered_same(d)) : Yes(Nat.is_le(F.share_needs(F.ask(a, p, c, s), 1n+k), _))
      %Equal.sym(Nat, F.share_needs(F.ask(a, p, c, s), 1n+k), F.ceil(F.needed(F.ask(a, p, c, s)), k), F.share_exact(a, p, c, s, k)) :
        Yes(Nat.is_le(_, Y.powered(d)))
      F.ceil_least(F.needed(F.ask(a, p, c, s)), k, Y.powered(d),
        F.hold_of(a, p, c, s, Y.powered(d), 1n+k, Y.yield(F.ask(a, p, c, s), d, 1n+k, {==}, {==}, w)))

# The least areas for three, four and five
# ----------------------------------------
#
# L.works can be used once, and up to four facts are drawn from it. Each is a
# test, so it is computed, and L.works only refutes that it fails.

# A law of SharedSize for one design: shared_three and its like.
def Bound(+k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat) -> Type:
  Yes(Nat.is_le(k, PF.powered(d))) -> L.works(q, d, n) -> (Yes(Nat.is_eq(S.smelters_of(d), k)) -> Yes(S.touches(d))) -> Yes(Nat.is_le(a, PF.area(d)))

def need_touch(b: Bool, c: Bool, +k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    z: Yes(Nat.is_le(k, F.share_needs(q, n))), w: L.works(q, d, n), flow: Flow(k), bound: Bound(k, a, q, d, n), p: Yes(Nat.is_le(k, PF.powered(d))),
    +eb: {S.touches(d) == b : Bool}, +ec: {Nat.is_eq(S.smelters_of(d), k) == c : Bool}) -> Yes(Nat.is_le(a, PF.area(d))):
  match b c:
    case True{} _:
      bound(p, w, y => eb)
    case False{} False{}:
      bound(p, w, y => Empty.absurd(Yes(S.touches(d)), X.refused(Nat.is_eq(S.smelters_of(d), k), y, ec)))
    case False{} True{}:
      Empty.absurd(Yes(Nat.is_le(a, PF.area(d))), X.refused(S.touches(d), flow(q, d, n, want, pn, z, w, ec), eb))

def need_power(b: Bool, +k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    +z: Yes(Nat.is_le(k, F.share_needs(q, n))), w: L.works(q, d, n), flow: Flow(k), bound: Bound(k, a, q, d, n),
    +e: {Nat.is_le(k, PF.powered(d)) == b : Bool}) -> Yes(Nat.is_le(a, PF.area(d))):
  match b:
    case True{}:
      need_touch(S.touches(d), Nat.is_eq(S.smelters_of(d), k), k, a, q, d, n, want, pn, z, w, flow, bound, e, {==}, {==})
    case False{}:
      Empty.absurd(Yes(Nat.is_le(a, PF.area(d))), X.refused(Nat.is_le(k, PF.powered(d)),
        A.le_trans(k, F.share_needs(q, n), PF.powered(d), z, share_powered(q, d, n, want, pn, w)), e))

def need_of(+k: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    z: Yes(Nat.is_le(k, F.share_needs(q, n))), w: L.works(q, d, n), flow: Flow(k), bound: Bound(k, a, q, d, n)) -> Yes(Nat.is_le(a, F.area(d))):
  %F.area_same(d) : Yes(Nat.is_le(a, _))
  need_power(Nat.is_le(k, PF.powered(d)), k, a, q, d, n, want, pn, z, w, flow, bound, {==})

law need_three:
  for flow: Flow(3n)
  Need(3n, 18n)

def need_three(flow):
  +q => +d => +n => want => pn => z => w =>
    need_of(3n, 18n, q, d, n, want, pn, z, w, flow, p => v => t => S.shared_three(q, d, n, p, v, t))

def need_last(b: Bool, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), z: Yes(Nat.is_le(4n, F.share_needs(q, n))),
    w: L.works(q, d, n), flow: Flow(4n), last: Last(), +e: {S.listed(S.left_22(), S.drawing_of(d)) == b : Bool}) -> Yes(Nat.is_le(24n, F.area(d))):
  match b:
    case True{}:
      Empty.absurd(Yes(Nat.is_le(24n, F.area(d))), last(q, d, n, want, pn, z, w, e))
    case False{}:
      need_of(4n, 24n, q, d, n, want, pn, z, w, flow, p => v => t =>
        S.shared_four(q, d, n, p, v, t, y => X.refused(S.listed(S.left_22(), S.drawing_of(d)), y, e)))

law need_four:
  for flow: Flow(4n)
  for last: Last()
  Need(4n, 24n)

def need_four(flow, last):
  +q => +d => +n => want => pn => z => w =>
    need_last(S.listed(S.left_22(), S.drawing_of(d)), q, d, n, want, pn, z, w, flow, last, {==})

law need_five:
  for flow: Flow(5n)
  Need(5n, 28n)

def need_five(flow):
  +q => +d => +n => want => pn => z => w =>
    need_of(5n, 28n, q, d, n, want, pn, z, w, flow, p => v => t => S.shared_five(q, d, n, p, v, t))

# Limits raised by them
# ---------------------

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

def at_least(+k: Nat, +m: Nat, e: {Nat.is_eq(m, k) == True{} : Bool}) -> Yes(Nat.is_le(k, m)):
  %Equal.sym(Nat, m, k, A.eq_of_is_eq(m, k, e)) : Yes(Nat.is_le(k, _))
  A.le_refl(k)

# a tiles where the share needs k smelters, and x elsewhere.
def raise(b: Bool, +k: Nat, -a: Nat, -x: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n),
    need: Need(k, a), rest: L.works(q, d, n) -> Yes(Nat.is_le(x, F.area(d))), e: {Nat.is_eq(F.share_needs(q, n), k) == b : Bool}) ->
    Yes(Nat.is_le(either(b, a, x), F.area(d))):
  match b:
    case True{}:
      need(q, d, n, want, pn, at_least(k, F.share_needs(q, n), e), w)
    case False{}:
      rest(w)

# Slope.top_limit with a tiles for k smelters.
def raised(+k: Nat, +a: Nat, +m: Nat) -> Nat:
  either(Nat.is_eq(m, k), a, Sl.top_limit(m))

def raised_size(+k: Nat, +a: Nat, need: Need(k, a)) -> F.Size(F.loose, m => raised(k, a, m)):
  +q => +d => +n => +want => +pn => w =>
    raise(Nat.is_eq(F.share_needs(q, n), k), k, a, Sl.top_limit(F.share_needs(q, n)), q, d, n, want, pn, w, need,
      v => Sl.size_top()(q, d, n, want, pn, v), {==})

def limit_3(m: Nat) -> Nat:
  raised(3n, 18n, m)

def limit_4(m: Nat) -> Nat:
  raised(4n, 24n, m)

def limit_5(m: Nat) -> Nat:
  raised(5n, 28n, m)

def least_3(m: Nat) -> Yes(Nat.is_le(limit_3(1n), limit_3(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 3n), 8n, 18n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

def least_4(m: Nat) -> Yes(Nat.is_le(limit_4(1n), limit_4(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 4n), 8n, 24n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

def least_5(m: Nat) -> Yes(Nat.is_le(limit_5(1n), limit_5(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 5n), 8n, 28n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

# All three: 8, 12, 18, 24, 28, 28, 33, 37, 41, 46 for 1 to 10 smelters.
def shared_limit(m: Nat) -> Nat:
  +k = m
  either(Nat.is_eq(k, 3n), 18n, either(Nat.is_eq(k, 4n), 24n, limit_5(k)))

def shared_least(m: Nat) -> Yes(Nat.is_le(shared_limit(1n), shared_limit(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 3n), 8n, 18n, either(Nat.is_eq(1n+k, 4n), 24n, limit_5(1n+k)), {==},
    either_le(Nat.is_eq(1n+k, 4n), 8n, 24n, limit_5(1n+k), {==}, least_5(k)))

law shared_size:
  for three: Need(3n, 18n)
  for four: Need(4n, 24n)
  for five: Need(5n, 28n)
  F.Size(F.loose, shared_limit)

def shared_size(three, four, five):
  +q => +d => +n => +want => +pn => w =>
    raise(Nat.is_eq(F.share_needs(q, n), 3n), 3n, 18n, either(Nat.is_eq(F.share_needs(q, n), 4n), 24n, limit_5(F.share_needs(q, n))), q, d, n, want, pn, w, three,
      v => raise(Nat.is_eq(F.share_needs(q, n), 4n), 4n, 24n, limit_5(F.share_needs(q, n)), q, d, n, want, pn, v, four,
        u => raised_size(5n, 28n, five)(q, d, n, want, pn, u), {==}), {==})

# For every request
# -----------------

# The Rooms that stay open then (tests/model/rooms.bend lists them).
def Rooms(+q: R.Request) -> Type:
  F.Rooms(~shared_limit, F.loose, q, Top.plan(q))

# A floor under all rivals makes the picked print certain, as a design and as a file.
def certain(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), run: Top.Run(q), floor: F.Floor(F.loose, q, Top.plan(q))) -> F.Certain(F.loose, q):
  F.certain_row(F.loose, q, Top.best_row(X.prints(), F.units(q)), F.units_pos(q, want), Top.picked(q, want, fit, run), floor)

def certain_file(+m: W.Measure, +q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), run: Top.Run(q), floor: F.Floor(F.loose, q, Top.plan(q))) ->
    W.Certain(m, F.loose, q):
  W.certain_row(m, F.loose, q, Top.best_row(X.prints(), F.units(q)), F.units_pos(q, want), Top.picked_file(q, want, fit, run), floor)

def floor_all(+q: R.Request, want: Y.Wants(q), three: Need(3n, 18n), four: Need(4n, 24n), five: Need(5n, 28n), rooms: Rooms(q)) ->
    F.Floor(F.loose, q, Top.plan(q)):
  F.floor_rooms(~shared_limit, F.loose, q, want, shared_size(three, four, five), Top.plan(q), rooms)

# Top.top with these areas, and so with fewer Rooms.
law top:
  for +q: R.Request
  for run: Top.Run(q)
  for three: Need(3n, 18n)
  for four: Need(4n, 24n)
  for five: Need(5n, 28n)
  for rooms: Rooms(q)
  F.Verdict(F.loose, q)

def top(q, run, three, four, five, rooms):
  F.sorted(F.loose, F.loose_strict(), q, +want => fit => Inl{certain(q, want, fit, run, floor_all(q, want, three, four, five, rooms))})

law top_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Top.Run(q)
  for three: Need(3n, 18n)
  for four: Need(4n, 24n)
  for five: Need(5n, 28n)
  for rooms: Rooms(q)
  W.Verdict(m, F.loose, q)

def top_files(m, q, run, three, four, five, rooms):
  W.sorted(m, F.loose, F.loose_strict(), q, +want => fit => Inl{certain_file(m, q, want, fit, run, floor_all(q, want, three, four, five, rooms))})

# Top.plain with them: Certain, or a gap with the higher limit.
law plain:
  for +q: R.Request
  for run: Top.Run(q)
  for three: Need(3n, 18n)
  for four: Need(4n, 24n)
  for five: Need(5n, 28n)
  F.Verdict(F.loose, q)

def plain(q, run, three, four, five):
  F.answer(~shared_limit, ~shared_least, F.loose, F.loose_strict(), shared_size(three, four, five), q, X.prints(),
    +want => fit => Top.best_chosen(F.loose, q, X.prints(), Top.picked(q, want, fit, run)))

# One to five smelters
# --------------------

# More than 10 h and up to 10 (1 + h) units need 1 + h smelters.
def needed_go(+K: Nat, +U: Nat, +h: Nat, lo: Yes(Nat.is_lt(Nat.mul(h, 10n), U)), +up: Yes(Nat.is_le(U, Nat.mul(K, 10n))),
    e: Yes(Nat.is_le(K, h)) | Yes(Nat.is_lt(h, K))) -> Yes(Nat.is_le(1n+h, K)):
  match e:
    case Inl{x}:
      Empty.absurd(Yes(Nat.is_le(1n+h, K)), X.refused(Nat.is_lt(U, U),
        A.le_lt_trans(U, Nat.mul(h, 10n), U, A.le_trans(U, Nat.mul(K, 10n), Nat.mul(h, 10n), up, A.mul_le_mul_r(K, h, 10n, x)), lo), A.lt_irrefl(U)))
    case Inr{x}:
      A.succ_le_of_lt(h, K, x)

def needed_is(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +h: Nat, lo: Yes(Nat.is_lt(Nat.mul(h, 10n), F.units(F.ask(a, p, c, s)))),
    hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), Nat.mul(1n+h, 10n)))) -> {F.needed(F.ask(a, p, c, s)) == 1n+h : Nat}:
  +U = {F.units(F.ask(a, p, c, s)) : Nat}
  %Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), F.ceil(U, 9n), F.needed_units(a, p, c, s)) : {_ == 1n+h : Nat}
  A.le_antisym(F.ceil(U, 9n), 1n+h, F.ceil_least(U, 9n, 1n+h, hi),
    needed_go(F.ceil(U, 9n), U, h, lo, F.ceil_enough(U, 9n), A.le_or_gt(F.ceil(U, 9n), h)))

# If a print of t tiles for 1 + j smelters is in the table and reaches the limit
# at 1 + h smelters, nothing beats the plan for q.
law floor_of:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for size: F.Size(F.loose, limit)
  for q: R.Request
  for want: Y.Wants(q)
  for +h: Nat
  for lo: Yes(Nat.is_lt(Nat.mul(h, 10n), F.units(q)))
  for hi: Yes(Nat.is_le(F.units(q), Nat.mul(1n+h, 10n)))
  for +j: Nat
  for +t: Nat
  for i: F.Member(F.row(1n+j, t), X.prints())
  for +e: Yes(F.wins(F.Plan{t, F.ceil(1n+h, j)}, F.lowest(~limit, 1n+h)))
  F.Floor(F.loose, q, Top.plan(q))

def floor_of(limit, least, size, q, want, h, lo, hi, j, t, i, e):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      Empty.absurd(F.Floor(F.loose, R.Request{R.Rate{0n, p}, c, s}, Top.plan(R.Request{R.Rate{0n, p}, c, s})), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      F.reaches(~limit, ~least, F.loose, size, a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(), j, t, i, 1n+h, needed_is(a, p, c, s, h, lo, hi), e)

# The place k is picked for len numbers of units from U on.
def picks(len: Nat, +U: Nat, +k: Nat) -> Bool:
  match len:
    case 0n:
      True{}
    case 1n+l:
      Nat.is_eq(X.place(Top.best_row(X.prints(), U)), k) && picks(l, 1n+U, k)

def picks_go(len: Nat, +V: Nat, +U: Nat, +k: Nat, +ok: Yes(picks(len, V, k)), hi: Yes(Nat.is_lt(U, Nat.add(V, len))),
    o: Yes(Nat.is_le(U, V)) | Yes(Nat.is_lt(V, U)), +lo: Yes(Nat.is_le(V, U))) -> {X.place(Top.best_row(X.prints(), U)) == k : Nat}:
  match len o:
    case 0n _:
      Empty.absurd({X.place(Top.best_row(X.prints(), U)) == k : Nat}, X.refused(Nat.is_lt(V, V),
        A.le_lt_trans(V, U, V, lo, (%A.add_zero(V) : Yes(Nat.is_lt(U, _)) hi)), A.lt_irrefl(V)))
    case 1n++l Inl{x}:
      %Equal.sym(Nat, U, V, A.le_antisym(U, V, x, lo)) : {X.place(Top.best_row(X.prints(), _)) == k : Nat}
      A.eq_of_is_eq(X.place(Top.best_row(X.prints(), V)), k, Pl.and_l(Nat.is_eq(X.place(Top.best_row(X.prints(), V)), k), picks(l, 1n+V, k), ok))
    case 1n++l Inr{x}:
      picks_go(l, 1n+V, U, k, Pl.and_r(Nat.is_eq(X.place(Top.best_row(X.prints(), V)), k), picks(l, 1n+V, k), ok),
        (%A.add_succ(V, l) : Yes(Nat.is_lt(U, _)) hi), A.le_or_gt(U, 1n+V), A.succ_le_of_lt(V, U, x))

# The run of the print at place k is Top.Run if place k is picked.
def run_of(+q: R.Request, +V: Nat, +k: Nat, +ok: Yes(picks(10n, V, k)), +lo: Yes(Nat.is_le(V, F.units(q))), hi: Yes(Nat.is_lt(F.units(q), Nat.add(V, 10n))),
    run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(k, q)) -> Top.Run(q):
  %Equal.sym(Nat, X.place(Top.best_row(X.prints(), F.units(q))), k, picks_go(10n, V, F.units(q), k, ok, hi, A.le_or_gt(F.units(q), V), lo)) :
    Y.Wants(q) -> Supply.Fits(q) -> X.Runs(_, q)
  run

# More than 0 and up to 10 units (0 to 1.5 silicon a second), from Runs of the print for one smelter.
law floor_one:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(0n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 10n))
  F.Floor(F.loose, q, Top.plan(q))

def floor_one(q, want, lo, hi):
  floor_of(~Sl.top_limit, ~Sl.top_least, Sl.size_top(), q, want, 0n, lo, hi, 0n, X.area_at(1n), Inl{{==}}, {==})

law certain_one:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(0n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 10n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(1n, q)
  F.Certain(F.loose, q)

def certain_one(q, want, lo, hi, fit, run):
  certain(q, want, fit, run_of(q, 1n, 1n, {==}, A.succ_le_of_lt(0n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 11n, hi), run),
    floor_one(q, want, lo, hi))

law file_one:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(0n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 10n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(1n, q)
  W.Certain(m, F.loose, q)

def file_one(m, q, want, lo, hi, fit, run):
  certain_file(m, q, want, fit, run_of(q, 1n, 1n, {==}, A.succ_le_of_lt(0n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 11n, hi), run),
    floor_one(q, want, lo, hi))

# More than 10 and up to 20 units (1.5 to 3 silicon a second), from Runs of the print for two smelters.
law floor_two:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(10n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 20n))
  F.Floor(F.loose, q, Top.plan(q))

def floor_two(q, want, lo, hi):
  floor_of(~Sl.top_limit, ~Sl.top_least, Sl.size_top(), q, want, 1n, lo, hi, 1n, X.area_at(2n), Inr{Inl{{==}}}, {==})

law certain_two:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(10n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 20n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(2n, q)
  F.Certain(F.loose, q)

def certain_two(q, want, lo, hi, fit, run):
  certain(q, want, fit, run_of(q, 11n, 2n, {==}, A.succ_le_of_lt(10n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 21n, hi), run),
    floor_two(q, want, lo, hi))

law file_two:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(10n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 20n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(2n, q)
  W.Certain(m, F.loose, q)

def file_two(m, q, want, lo, hi, fit, run):
  certain_file(m, q, want, fit, run_of(q, 11n, 2n, {==}, A.succ_le_of_lt(10n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 21n, hi), run),
    floor_two(q, want, lo, hi))

# More than 20 and up to 30 units (3 to 4.5 silicon a second), from Runs at place 3 and Flow(3).
law floor_three:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(20n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 30n))
  for flow: Flow(3n)
  F.Floor(F.loose, q, Top.plan(q))

def floor_three(q, want, lo, hi, flow):
  floor_of(~limit_3, ~least_3, raised_size(3n, 18n, need_three(flow)), q, want, 2n, lo, hi, 2n, X.area_at(3n), Inr{Inr{Inl{{==}}}}, {==})

law certain_three:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(20n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 30n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(3n, q)
  for flow: Flow(3n)
  F.Certain(F.loose, q)

def certain_three(q, want, lo, hi, fit, run, flow):
  certain(q, want, fit, run_of(q, 21n, 3n, {==}, A.succ_le_of_lt(20n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 31n, hi), run),
    floor_three(q, want, lo, hi, flow))

law file_three:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(20n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 30n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(3n, q)
  for flow: Flow(3n)
  W.Certain(m, F.loose, q)

def file_three(m, q, want, lo, hi, fit, run, flow):
  certain_file(m, q, want, fit, run_of(q, 21n, 3n, {==}, A.succ_le_of_lt(20n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 31n, hi), run),
    floor_three(q, want, lo, hi, flow))

# More than 30 and up to 40 units (4.5 to 6 silicon a second), from Runs at place 4, Flow(4) and Last.
law floor_four:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(30n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 40n))
  for flow: Flow(4n)
  for last: Last()
  F.Floor(F.loose, q, Top.plan(q))

def floor_four(q, want, lo, hi, flow, last):
  floor_of(~limit_4, ~least_4, raised_size(4n, 24n, need_four(flow, last)), q, want, 3n, lo, hi, 3n, X.area_at(4n), Inr{Inr{Inr{Inl{{==}}}}}, {==})

law certain_four:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(30n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 40n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(4n, q)
  for flow: Flow(4n)
  for last: Last()
  F.Certain(F.loose, q)

def certain_four(q, want, lo, hi, fit, run, flow, last):
  certain(q, want, fit, run_of(q, 31n, 4n, {==}, A.succ_le_of_lt(30n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 41n, hi), run),
    floor_four(q, want, lo, hi, flow, last))

law file_four:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(30n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 40n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(4n, q)
  for flow: Flow(4n)
  for last: Last()
  W.Certain(m, F.loose, q)

def file_four(m, q, want, lo, hi, fit, run, flow, last):
  certain_file(m, q, want, fit, run_of(q, 31n, 4n, {==}, A.succ_le_of_lt(30n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 41n, hi), run),
    floor_four(q, want, lo, hi, flow, last))

# More than 40 and up to 50 units (6 to 7.5 silicon a second), from Runs at place 5 and Flow(5).
law floor_five:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(40n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 50n))
  for flow: Flow(5n)
  F.Floor(F.loose, q, Top.plan(q))

def floor_five(q, want, lo, hi, flow):
  floor_of(~limit_5, ~least_5, raised_size(5n, 28n, need_five(flow)), q, want, 4n, lo, hi, 4n, X.area_at(5n), Inr{Inr{Inr{Inr{Inl{{==}}}}}}, {==})

law certain_five:
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(40n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 50n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(5n, q)
  for flow: Flow(5n)
  F.Certain(F.loose, q)

def certain_five(q, want, lo, hi, fit, run, flow):
  certain(q, want, fit, run_of(q, 41n, 5n, {==}, A.succ_le_of_lt(40n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 51n, hi), run),
    floor_five(q, want, lo, hi, flow))

law file_five:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for +lo: Yes(Nat.is_lt(40n, F.units(q)))
  for +hi: Yes(Nat.is_le(F.units(q), 50n))
  for fit: Supply.Fits(q)
  for run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(5n, q)
  for flow: Flow(5n)
  W.Certain(m, F.loose, q)

def file_five(m, q, want, lo, hi, fit, run, flow):
  certain_file(m, q, want, fit, run_of(q, 41n, 5n, {==}, A.succ_le_of_lt(40n, F.units(q), lo), A.lt_of_succ_le(F.units(q), 51n, hi), run),
    floor_five(q, want, lo, hi, flow))
