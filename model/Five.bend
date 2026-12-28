import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Files.bend as W
import ./Final.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./Rate.bend as R
import ./Slope.bend as Sl
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Top
import ./Yield.bend as Y

# What the least areas for 3 to 7 smelters give: 18, 24, 28, 32 and 36 tiles.
#
# Each is an argument Final.Need(loose, k, a). Needs.bend has the first three
# from Flow and Last. With a Need the Rooms of Top.bend that ask no more are
# closed: for three to five smelters, and for six up to 8 silicon a second, the
# picked print is certain.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Smelters needed, from units
# ---------------------------

# More than 30 h and up to 30 (1 + h) units need 1 + h smelters.
def needed_go(+K: Nat, +U: Nat, +h: Nat, lo: Yes(Nat.is_lt(Nat.mul(h, 30n), U)), +up: Yes(Nat.is_le(U, Nat.mul(K, 30n))),
    e: Yes(Nat.is_le(K, h)) | Yes(Nat.is_lt(h, K))) -> Yes(Nat.is_le(1n+h, K)):
  match e:
    case Inl{x}:
      Empty.absurd(Yes(Nat.is_le(1n+h, K)), X.refused(Nat.is_lt(U, U),
        A.le_lt_trans(U, Nat.mul(h, 30n), U, A.le_trans(U, Nat.mul(K, 30n), Nat.mul(h, 30n), up, A.mul_le_mul_r(K, h, 30n, x)), lo), A.lt_irrefl(U)))
    case Inr{x}:
      A.succ_le_of_lt(h, K, x)

def needed_is(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +h: Nat, lo: Yes(Nat.is_lt(Nat.mul(h, 30n), F.units(F.ask(a, p, c, s)))),
    hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), Nat.mul(1n+h, 30n)))) -> {F.needed(F.ask(a, p, c, s)) == 1n+h : Nat}:
  +U = {F.units(F.ask(a, p, c, s)) : Nat}
  %Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), F.ceil(U, 29n), F.needed_units(a, p, c, s)) : {_ == 1n+h : Nat}
  A.le_antisym(F.ceil(U, 29n), 1n+h, F.ceil_least(U, 29n, 1n+h, hi),
    needed_go(F.ceil(U, 29n), U, h, lo, F.ceil_enough(U, 29n), A.le_or_gt(F.ceil(U, 29n), h)))

def above(+x: Nat, +y: Nat, +no: {Nat.is_le(x, y) == False{} : Bool}, e: Yes(Nat.is_le(x, y)) | Yes(Nat.is_lt(y, x))) -> Yes(Nat.is_le(1n+y, x)):
  match e:
    case Inl{o}:
      Empty.absurd(Yes(Nat.is_le(1n+y, x)), X.refused(Nat.is_le(x, y), o, no))
    case Inr{o}:
      A.succ_le_of_lt(y, x, o)

def share_ask(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +h: Nat, u: Yes(Nat.is_le(1n+Nat.mul(h, 30n), F.units(F.ask(a, p, c, s))))) ->
    Yes(Nat.is_le(1n+h, F.needed(F.ask(a, p, c, s)))):
  +U = {F.units(F.ask(a, p, c, s)) : Nat}
  %Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), F.ceil(U, 29n), F.needed_units(a, p, c, s)) : Yes(Nat.is_le(1n+h, _))
  needed_go(F.ceil(U, 29n), U, h, A.lt_of_succ_le(Nat.mul(h, 30n), U, u), F.ceil_enough(U, 29n), A.le_or_gt(F.ceil(U, 29n), h))

# A share of more than 30 h units needs more than h smelters.
def share_from(q: R.Request, +n: Nat, +h: Nat, want: Y.Wants(q), u: Yes(Nat.is_le(1n+Nat.mul(h, 30n), F.units(M.split(q, Nat.sub(n, 1n)))))) ->
    Yes(Nat.is_le(1n+h, F.share_needs(q, n))):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      Empty.absurd(Yes(Nat.is_le(1n+h, F.share_needs(R.Request{R.Rate{0n, p}, c, s}, n))), A.false_true(want))
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      share_ask(a, Nat.add(p, Nat.mul(Nat.sub(n, 1n), 1n+p)), M.share(c, Nat.sub(n, 1n)), M.share(s, Nat.sub(n, 1n)), h, u)

# Limits raised by a Need
# -----------------------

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

# a tiles where the share needs k smelters, and x elsewhere.
def raise(b: Bool, +k: Nat, -a: Nat, -x: Nat, +q: R.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n),
    need: F.Need(F.loose, k, a), rest: L.works(q, d, n) -> Yes(Nat.is_le(x, F.area(d))), e: {Nat.is_eq(F.share_needs(q, n), k) == b : Bool}) ->
    Yes(Nat.is_le(either(b, a, x), F.area(d))):
  match b:
    case True{}:
      need(q, d, n, want, pn, A.eq_of_is_eq(F.share_needs(q, n), k, e), w)
    case False{}:
      rest(w)

# Slope.top_limit with a tiles for k smelters.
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

def limit_6(m: Nat) -> Nat:
  raised(6n, 32n, m)

def least_6(m: Nat) -> Yes(Nat.is_le(limit_6(1n), limit_6(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 6n), 8n, 32n, Sl.top_limit(1n+k), {==}, Sl.top_least(k))

# All five: 8, 12, 18, 24, 28, 32, 36, 37, 41, 46 for 1 to 10 smelters.
def shared_limit(m: Nat) -> Nat:
  +k = m
  either(Nat.is_eq(k, 3n), 18n, either(Nat.is_eq(k, 4n), 24n, either(Nat.is_eq(k, 5n), 28n, either(Nat.is_eq(k, 6n), 32n, either(Nat.is_eq(k, 7n), 36n, Sl.top_limit(k))))))

def shared_least(m: Nat) -> Yes(Nat.is_le(shared_limit(1n), shared_limit(1n+m))):
  +k = m
  either_le(Nat.is_eq(1n+k, 3n), 8n, 18n, either(Nat.is_eq(1n+k, 4n), 24n, either(Nat.is_eq(1n+k, 5n), 28n, either(Nat.is_eq(1n+k, 6n), 32n, either(Nat.is_eq(1n+k, 7n), 36n, Sl.top_limit(1n+k))))), {==},
    either_le(Nat.is_eq(1n+k, 4n), 8n, 24n, either(Nat.is_eq(1n+k, 5n), 28n, either(Nat.is_eq(1n+k, 6n), 32n, either(Nat.is_eq(1n+k, 7n), 36n, Sl.top_limit(1n+k)))), {==},
    either_le(Nat.is_eq(1n+k, 5n), 8n, 28n, either(Nat.is_eq(1n+k, 6n), 32n, either(Nat.is_eq(1n+k, 7n), 36n, Sl.top_limit(1n+k))), {==},
    either_le(Nat.is_eq(1n+k, 6n), 8n, 32n, either(Nat.is_eq(1n+k, 7n), 36n, Sl.top_limit(1n+k)), {==},
    either_le(Nat.is_eq(1n+k, 7n), 8n, 36n, Sl.top_limit(1n+k), {==},
    Sl.top_least(k))))))

law shared_size:
  for three: F.Need(F.loose, 3n, 18n)
  for four: F.Need(F.loose, 4n, 24n)
  for five: F.Need(F.loose, 5n, 28n)
  for six: F.Need(F.loose, 6n, 32n)
  for seven: F.Need(F.loose, 7n, 36n)
  F.Size(F.loose, shared_limit)

def shared_size(three, four, five, six, seven):
  +q => +d => +n => +want => +pn => w =>
    raise(Nat.is_eq(F.share_needs(q, n), 3n), 3n, 18n, either(Nat.is_eq(F.share_needs(q, n), 4n), 24n, either(Nat.is_eq(F.share_needs(q, n), 5n), 28n, either(Nat.is_eq(F.share_needs(q, n), 6n), 32n, either(Nat.is_eq(F.share_needs(q, n), 7n), 36n, Sl.top_limit(F.share_needs(q, n)))))), q, d, n, want, pn, w, three,
      v0 => raise(Nat.is_eq(F.share_needs(q, n), 4n), 4n, 24n, either(Nat.is_eq(F.share_needs(q, n), 5n), 28n, either(Nat.is_eq(F.share_needs(q, n), 6n), 32n, either(Nat.is_eq(F.share_needs(q, n), 7n), 36n, Sl.top_limit(F.share_needs(q, n))))), q, d, n, want, pn, v0, four,
      v1 => raise(Nat.is_eq(F.share_needs(q, n), 5n), 5n, 28n, either(Nat.is_eq(F.share_needs(q, n), 6n), 32n, either(Nat.is_eq(F.share_needs(q, n), 7n), 36n, Sl.top_limit(F.share_needs(q, n)))), q, d, n, want, pn, v1, five,
      v2 => raise(Nat.is_eq(F.share_needs(q, n), 6n), 6n, 32n, either(Nat.is_eq(F.share_needs(q, n), 7n), 36n, Sl.top_limit(F.share_needs(q, n))), q, d, n, want, pn, v2, six,
      v3 => raise(Nat.is_eq(F.share_needs(q, n), 7n), 7n, 36n, Sl.top_limit(F.share_needs(q, n)), q, d, n, want, pn, v3, seven,
      v4 => Sl.size_top()(q, d, n, want, pn, v4), {==}), {==}), {==}), {==}), {==})

# More smelters need as much, so a Need is Top.From from its first unit on: more
# than 60, 90, 120, 150 and 180 units need 18, 24, 28, 32 and 36 tiles.
law from_need:
  for +h: Nat
  for +a: Nat
  for need: F.Need(F.loose, 1n+h, a)
  for +e: Yes(Nat.is_le(a, Sl.top_limit(2n+h)))
  Top.From(1n+Nat.mul(h, 30n), a)

def from_go(b: Bool, +h: Nat, +a: Nat, +q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n),
    need: F.Need(F.loose, 1n+h, a), +e: Yes(Nat.is_le(a, Sl.top_limit(2n+h))), +z: Yes(Nat.is_le(1n+h, F.share_needs(q, n))),
    +i: {Nat.is_le(F.share_needs(q, n), 1n+h) == b : Bool}) -> Yes(Nat.is_le(a, F.area(d))):
  match b:
    case True{}:
      need(q, d, n, want, pn, A.le_antisym(F.share_needs(q, n), 1n+h, i, z), w)
    case False{}:
      A.le_trans(a, Sl.top_limit(2n+h), F.area(d), e,
        A.le_trans(Sl.top_limit(2n+h), Sl.top_limit(F.share_needs(q, n)), F.area(d),
          F.rises_le(~Sl.top_limit, ~Sl.top_rises, 2n+h, F.share_needs(q, n), above(F.share_needs(q, n), 1n+h, i, A.le_or_gt(F.share_needs(q, n), 1n+h))),
          Sl.size_top()(q, d, n, want, pn, w)))

def from_need(h, a, need, e):
  +q => +d => +n => +want => +pn => u => w =>
    from_go(Nat.is_le(F.share_needs(q, n), 1n+h), h, a, q, d, n, want, pn, w, need, e, share_from(q, n, h, want, u), {==})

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

def floor_all(+q: R.Request, want: Y.Wants(q), three: F.Need(F.loose, 3n, 18n), four: F.Need(F.loose, 4n, 24n), five: F.Need(F.loose, 5n, 28n), six: F.Need(F.loose, 6n, 32n), seven: F.Need(F.loose, 7n, 36n), rooms: Rooms(q)) ->
    F.Floor(F.loose, q, Top.plan(q)):
  F.floor_rooms(~shared_limit, F.loose, q, want, shared_size(three, four, five, six, seven), Top.plan(q), rooms)

# Top.top with these areas, and so with fewer Rooms.
law top:
  for +q: R.Request
  for run: Top.Run(q)
  for three: F.Need(F.loose, 3n, 18n)
  for four: F.Need(F.loose, 4n, 24n)
  for five: F.Need(F.loose, 5n, 28n)
  for six: F.Need(F.loose, 6n, 32n)
  for seven: F.Need(F.loose, 7n, 36n)
  for rooms: Rooms(q)
  F.Verdict(F.loose, q)

def top(q, run, three, four, five, six, seven, rooms):
  F.sorted(F.loose, F.loose_strict(), q, +want => fit => Inl{certain(q, want, fit, run, floor_all(q, want, three, four, five, six, seven, rooms))})

law top_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Top.Run(q)
  for three: F.Need(F.loose, 3n, 18n)
  for four: F.Need(F.loose, 4n, 24n)
  for five: F.Need(F.loose, 5n, 28n)
  for six: F.Need(F.loose, 6n, 32n)
  for seven: F.Need(F.loose, 7n, 36n)
  for rooms: Rooms(q)
  W.Verdict(m, F.loose, q)

def top_files(m, q, run, three, four, five, six, seven, rooms):
  W.sorted(m, F.loose, F.loose_strict(), q, +want => fit => Inl{certain_file(m, q, want, fit, run, floor_all(q, want, three, four, five, six, seven, rooms))})

# Top.plain with them: Certain, or a gap with the higher limit.
law plain:
  for +q: R.Request
  for run: Top.Run(q)
  for three: F.Need(F.loose, 3n, 18n)
  for four: F.Need(F.loose, 4n, 24n)
  for five: F.Need(F.loose, 5n, 28n)
  for six: F.Need(F.loose, 6n, 32n)
  for seven: F.Need(F.loose, 7n, 36n)
  F.Verdict(F.loose, q)

def plain(q, run, three, four, five, six, seven):
  F.answer(~shared_limit, ~shared_least, F.loose, F.loose_strict(), shared_size(three, four, five, six, seven), q, X.prints(),
    +want => fit => Top.best_chosen(F.loose, q, X.prints(), Top.picked(q, want, fit, run)))

# Three to six smelters
# ---------------------
#
# One and two are Top.rooms_one and Top.rooms_two.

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
def run_of(+q: R.Request, +V: Nat, +k: Nat, +len: Nat, +ok: Yes(picks(len, V, k)), +lo: Yes(Nat.is_le(V, F.units(q))), hi: Yes(Nat.is_lt(F.units(q), Nat.add(V, len))),
    run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(k, q)) -> Top.Run(q):
  %Equal.sym(Nat, X.place(Top.best_row(X.prints(), F.units(q))), k, picks_go(len, V, F.units(q), k, ok, hi, A.le_or_gt(F.units(q), V), lo)) :
    Y.Wants(q) -> Supply.Fits(q) -> X.Runs(_, q)
  run

# Final.reaches for one copy of a print with a largest rate of its own.
def reaches_one(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), size: F.Size(F.loose, limit),
    +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +best: F.Row, +rows: +List<F.Row>, +x: F.Row, i: F.Member(x, best <> rows),
    +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), Nat.mul(1n, F.holds(x)))), +K: Nat, +need: {F.needed(F.ask(a, p, c, s)) == K : Nat},
    +e: Yes(F.wins(F.Plan{F.tiles(x), 1n}, F.lowest(~limit, K)))) ->
    F.Floor(F.loose, F.ask(a, p, c, s), F.offer(F.choose(rows, F.units(F.ask(a, p, c, s)), best), F.units(F.ask(a, p, c, s)))):
  +U = {F.units(F.ask(a, p, c, s)) : Nat}
  +got = {F.offer(F.choose(rows, F.units(F.ask(a, p, c, s)), best), F.units(F.ask(a, p, c, s))) : F.Plan}
  +one = {F.Plan{F.tiles(x), 1n} : F.Plan}
  +low = {F.lowest(~limit, F.needed(F.ask(a, p, c, s))) : F.Plan}
  first = {F.beats_trans(got, F.offer(x, U), one, F.choose_any(U, best, rows, x, i), F.enough_copies(U, x, 1n, hi)) :
    F.Beats(F.offer(F.choose(rows, F.units(F.ask(a, p, c, s)), best), F.units(F.ask(a, p, c, s))), F.Plan{F.tiles(x), 1n})}
  next = {F.wins_true(one, low, (%Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), K, need) : Yes(F.wins(F.Plan{F.tiles(x), 1n}, F.lowest(~limit, _))) e)) :
    F.Beats(F.Plan{F.tiles(x), 1n}, F.lowest(~limit, F.needed(F.ask(a, p, c, s))))}
  +d => +n => pn => w => F.beats_trans(got, one, F.Plan{F.area(d), n}, first,
    F.beats_trans(one, low, F.Plan{F.area(d), n}, next, F.rival(~limit, ~least, F.loose, a, p, c, s, size, d, n, pn, w)))

# The kernel compares closed numbers well, but not inside a test on units(q).
def below(+x: Nat, +y: Nat, -U: Nat, e: {x == y : Nat}, h: Yes(Nat.is_lt(x, U))) -> Yes(Nat.is_lt(y, U)):
  %e : Yes(Nat.is_lt(_, U))
  h

def up_to(+x: Nat, +y: Nat, -U: Nat, e: {x == y : Nat}, h: Yes(Nat.is_le(U, x))) -> Yes(Nat.is_le(U, y)):
  %e : Yes(Nat.is_le(U, _))
  h

def low_row() -> F.Row:
  F.part(160n, X.area_at(11n))

def low_in() -> F.Member(low_row(), F.row(1n, X.area_at(1n)) <> X.more_prints()):
  Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}

def low_wins() -> Yes(F.wins(F.Plan{F.tiles(low_row()), 1n}, F.lowest(~limit_6, 6n))):
  {==}

def low_needs(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, lo: Yes(Nat.is_lt(150n, F.units(F.ask(a, p, c, s)))),
    hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 160n))) -> {F.needed(F.ask(a, p, c, s)) == 6n : Nat}:
  needed_is(a, p, c, s, 5n, below(150n, Nat.mul(5n, 30n), F.units(F.ask(a, p, c, s)), {==}, lo),
    A.le_trans(F.units(F.ask(a, p, c, s)), 160n, Nat.mul(6n, 30n), hi, {==}))

def low_one(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 160n))) ->
    Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), Nat.mul(1n, F.holds(low_row())))):
  up_to(160n, Nat.mul(1n, F.holds(low_row())), F.units(F.ask(a, p, c, s)), {==}, hi)

# The print at place 11 in one copy.
def low_ask(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, lo: Yes(Nat.is_lt(150n, F.units(F.ask(a, p, c, s)))),
    +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 160n)), need: F.Need(F.loose, 6n, 32n)) ->
    F.Floor(F.loose, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s))):
  reaches_one(~limit_6, ~least_6, raised_size(6n, 32n, need), a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(), low_row(), low_in(),
    low_one(a, p, c, s, hi), 6n, low_needs(a, p, c, s, lo, hi), low_wins())

def ask_three(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, lo: Yes(Nat.is_lt(60n, F.units(F.ask(a, p, c, s)))),
    hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 90n)), need: F.Need(F.loose, 3n, 18n)) -> F.Floor(F.loose, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s))):
  F.reaches(~limit_3, ~least_3, F.loose, raised_size(3n, 18n, need), a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(), 2n, X.area_at(3n), Inr{Inr{Inl{{==}}}}, 3n,
    needed_is(a, p, c, s, 2n, below(60n, Nat.mul(2n, 30n), F.units(F.ask(a, p, c, s)), {==}, lo),
      up_to(90n, Nat.mul(3n, 30n), F.units(F.ask(a, p, c, s)), {==}, hi)), {==})

# More than 60 and up to 90 units: 3 to 4.5 silicon a second.
law certain_three:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(60n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 90n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(3n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 3n, 18n)
  F.Certain(F.loose, F.ask(a, p, c, s))

def certain_three(a, p, c, s, lo, hi, fit, run, need):
  certain(F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 61n, 3n, 30n, {==}, A.succ_le_of_lt(60n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 91n, hi), run),
    ask_three(a, p, c, s, lo, hi, need))

law file_three:
  for +m: W.Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(60n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 90n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(3n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 3n, 18n)
  W.Certain(m, F.loose, F.ask(a, p, c, s))

def file_three(m, a, p, c, s, lo, hi, fit, run, need):
  certain_file(m, F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 61n, 3n, 30n, {==}, A.succ_le_of_lt(60n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 91n, hi), run),
    ask_three(a, p, c, s, lo, hi, need))

def ask_four(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, lo: Yes(Nat.is_lt(90n, F.units(F.ask(a, p, c, s)))),
    hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 120n)), need: F.Need(F.loose, 4n, 24n)) -> F.Floor(F.loose, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s))):
  F.reaches(~limit_4, ~least_4, F.loose, raised_size(4n, 24n, need), a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(), 3n, X.area_at(4n), Inr{Inr{Inr{Inl{{==}}}}}, 4n,
    needed_is(a, p, c, s, 3n, below(90n, Nat.mul(3n, 30n), F.units(F.ask(a, p, c, s)), {==}, lo),
      up_to(120n, Nat.mul(4n, 30n), F.units(F.ask(a, p, c, s)), {==}, hi)), {==})

# More than 90 and up to 120 units: 4.5 to 6 silicon a second.
law certain_four:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(90n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 120n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(4n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 4n, 24n)
  F.Certain(F.loose, F.ask(a, p, c, s))

def certain_four(a, p, c, s, lo, hi, fit, run, need):
  certain(F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 91n, 4n, 30n, {==}, A.succ_le_of_lt(90n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 121n, hi), run),
    ask_four(a, p, c, s, lo, hi, need))

law file_four:
  for +m: W.Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(90n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 120n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(4n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 4n, 24n)
  W.Certain(m, F.loose, F.ask(a, p, c, s))

def file_four(m, a, p, c, s, lo, hi, fit, run, need):
  certain_file(m, F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 91n, 4n, 30n, {==}, A.succ_le_of_lt(90n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 121n, hi), run),
    ask_four(a, p, c, s, lo, hi, need))

def ask_five(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, lo: Yes(Nat.is_lt(120n, F.units(F.ask(a, p, c, s)))),
    hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 150n)), need: F.Need(F.loose, 5n, 28n)) -> F.Floor(F.loose, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s))):
  F.reaches(~limit_5, ~least_5, F.loose, raised_size(5n, 28n, need), a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(), 4n, X.area_at(5n), Inr{Inr{Inr{Inr{Inl{{==}}}}}}, 5n,
    needed_is(a, p, c, s, 4n, below(120n, Nat.mul(4n, 30n), F.units(F.ask(a, p, c, s)), {==}, lo),
      up_to(150n, Nat.mul(5n, 30n), F.units(F.ask(a, p, c, s)), {==}, hi)), {==})

# More than 120 and up to 150 units: 6 to 7.5 silicon a second.
law certain_five:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(120n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 150n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(5n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 5n, 28n)
  F.Certain(F.loose, F.ask(a, p, c, s))

def certain_five(a, p, c, s, lo, hi, fit, run, need):
  certain(F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 121n, 5n, 30n, {==}, A.succ_le_of_lt(120n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 151n, hi), run),
    ask_five(a, p, c, s, lo, hi, need))

law file_five:
  for +m: W.Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(120n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 150n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(5n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 5n, 28n)
  W.Certain(m, F.loose, F.ask(a, p, c, s))

def file_five(m, a, p, c, s, lo, hi, fit, run, need):
  certain_file(m, F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 121n, 5n, 30n, {==}, A.succ_le_of_lt(120n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 151n, hi), run),
    ask_five(a, p, c, s, lo, hi, need))

# More than 150 and up to 160 units: 7.5 to 8 silicon a second.
law certain_six:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(150n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 160n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(11n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 6n, 32n)
  F.Certain(F.loose, F.ask(a, p, c, s))

def certain_six(a, p, c, s, lo, hi, fit, run, need):
  certain(F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 151n, 11n, 10n, {==}, A.succ_le_of_lt(150n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 161n, hi), run),
    low_ask(a, p, c, s, lo, hi, need))

law file_six:
  for +m: W.Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +lo: Yes(Nat.is_lt(150n, F.units(F.ask(a, p, c, s))))
  for +hi: Yes(Nat.is_le(F.units(F.ask(a, p, c, s)), 160n))
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for run: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> X.Runs(11n, F.ask(a, p, c, s))
  for need: F.Need(F.loose, 6n, 32n)
  W.Certain(m, F.loose, F.ask(a, p, c, s))

def file_six(m, a, p, c, s, lo, hi, fit, run, need):
  certain_file(m, F.ask(a, p, c, s), {==}, fit, run_of(F.ask(a, p, c, s), 151n, 11n, 10n, {==}, A.succ_le_of_lt(150n, F.units(F.ask(a, p, c, s)), lo), A.lt_of_succ_le(F.units(F.ask(a, p, c, s)), 161n, hi), run),
    low_ask(a, p, c, s, lo, hi, need))
