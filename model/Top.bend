import Base
import ./Arith.bend as A
import ./BlockFile.bend as Msch
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Files.bend as W
import ./Final.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Slope.bend as Sl
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Yield.bend as Y

# The top theorem: the answer for every silicon request, against every design
# (`top`) and every blueprint file (`top_files`) that meets Law.works.
#
# What is still open stands in its arguments, and nowhere else:
#   run     Run(q): if q wants something and has the coal and sand for it, the
#           one print the table picks for q runs, and goes on at every supply
#           (Law.runs and Law.keeps).
#   rooms   Rooms(q): for each number n of copies where the proved limit is too
#           low, nothing that serves q in n copies beats the picked print. This
#           is about q alone, not about all requests with as many smelters.
# With both the answer is Certain for every q that something serves. `plain`
# asks for no Room and gives a gap where one is open.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The print for q
# ---------------

# The row Final.answer chooses. The facts about it are proved for any table: a
# checker that unfolds choose on ten rows doubles its work with each.
def best_row(rows: +List<F.Row>, +K: Nat) -> F.Row:
  match rows:
    case Nil{}:
      F.row(1n, 8n)
    case Con{+r, t}:
      F.choose(t, K, r)

def some_row(rows: +List<F.Row>) -> Bool:
  match rows:
    case Nil{}:
      False{}
    case Con{r, t}:
      True{}

def best_in(rows: +List<F.Row>, +K: Nat, some: Yes(some_row(rows))) -> F.Member(best_row(rows, K), rows):
  match rows:
    case Nil{}:
      A.false_true(some)
    case Con{+r, +t}:
      F.choose_in(t, K, r)

def best_chosen(-Works: F.Rule(), +q: R.Request, rows: +List<F.Row>, s: F.Served(Works, q, best_row(rows, F.units(q)))) ->
    F.Chosen(Works, q, rows):
  match rows:
    case Nil{}:
      Unit{}
    case Con{+r, +t}:
      s

# The place of the row that is best for q (Final.best_known).
def pick(q: R.Request) -> Nat:
  X.place(best_row(X.prints(), F.units(q)))

def Run(+q: R.Request) -> Type:
  Y.Wants(q) -> Supply.Fits(q) -> X.Runs(X.place(best_row(X.prints(), F.units(q))), q)

def layout_same(k: Nat, +c: R.Rate, +s: R.Rate, +ok: Yes(X.listed(k))) -> {X.layout(k) == Pl.layout(X.made(X.chosen(k), c, s)) : B.Layout}:
  match k:
    case 0n:
      Empty.absurd({X.layout(0n) == Pl.layout(X.made(X.chosen(0n), c, s)) : B.Layout}, A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({X.layout(10n) == Pl.layout(X.made(X.chosen(10n), c, s)) : B.Layout}, A.false_true(ok))
    case 11n:
      {==}
    case 12n+r:
      Empty.absurd({X.layout(12n+r) == Pl.layout(X.made(X.chosen(12n+r), c, s)) : B.Layout}, A.false_true(ok))

def both(a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(Bool.and(a, b)):
  match a:
    case False{}:
      Empty.absurd(Yes(False{}), A.false_true(x))
    case True{}:
      y

# Table.served, with the check that the print can be handed over as a file.
def filed(+k: Nat, +q: R.Request, +ok: Yes(X.listed(k)), +want: Y.Wants(q), fit: Supply.Fits(q), run: X.Runs(k, q)) ->
    F.Served(W.Filing(F.loose), q, X.row_at(k)):
  +n = {X.copies(k, q) : Nat}
  +c = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +s = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  (X.design(k, q, n), X.area_core(X.units_at(k), X.smelters_at(k), X.chosen(k), X.core(k, ok), c, s),
    (X.legal(k, q, n, ok, want, fit, X.copies_enough(k, q, ok, want)), run),
    %layout_same(k, c, s, ok) : Yes(W.ready(_))
    both(Msch.in_range(X.layout(k)), Pl.clean(X.layout(k)), X.in_range(k, ok), X.clean(k, ok)))

def filed_row(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), -r: F.Row, found: X.Found(r), run: X.Runs(X.place(r), q)) ->
    F.Served(W.Filing(F.loose), q, r):
  (+k, good) = found
  (+ok, +same) = good
  %same : F.Served(W.Filing(F.loose), q, _)
  filed(k, q, ok, want, fit,
    %X.place_back(k, ok) : X.Runs(_, q)
    %Equal.sym(F.Row, X.row_at(k), r, same) : X.Runs(X.place(_), q)
    run)

def unfile(-q: R.Request, -r: F.Row, s: F.Served(W.Filing(F.loose), q, r)) -> F.Served(F.loose, q, r):
  (+d, rest) = s
  (same, rest) = rest
  (works, ready) = rest
  (d, (same, works))

def twice(q: R.Request, fit: Supply.Fits(q)) -> Supply.Fits(q) & Supply.Fits(q):
  match q:
    case R.Request{w, c, s}:
      (+coal, +sand) = fit
      ((coal, sand), (coal, sand))

def filed_run(+q: R.Request, +want: Y.Wants(q), fits: Supply.Fits(q) & Supply.Fits(q), +r: F.Row, found: X.Found(r),
    run: Supply.Fits(q) -> X.Runs(X.place(r), q)) -> F.Served(W.Filing(F.loose), q, r):
  (one, two) = fits
  filed_row(q, want, one, r, found, run(two))

# The picked row, served once its print runs.
def file_row(+q: R.Request, +rows: +List<F.Row>, +some: Yes(some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
    +want: Y.Wants(q), fit: Supply.Fits(q), run: Supply.Fits(q) -> X.Runs(X.place(best_row(rows, F.units(q))), q)) ->
    F.Served(W.Filing(F.loose), q, best_row(rows, F.units(q))):
  filed_run(q, want, twice(q, fit), best_row(rows, F.units(q)), ours(best_row(rows, F.units(q)), best_in(rows, F.units(q), some)), run)

def picked_file(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), run: Run(q)) ->
    F.Served(W.Filing(F.loose), q, best_row(X.prints(), F.units(q))):
  file_row(q, X.prints(), {==}, r => i => X.find(r, i), want, fit, run(want))

def picked(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), run: Run(q)) -> F.Served(F.loose, q, best_row(X.prints(), F.units(q))):
  unfile(q, best_row(X.prints(), F.units(q)), picked_file(q, want, fit, run))

# The size limits that are open
# -----------------------------

# The area and copies of the answer: the best row by score among all rows, each
# in the least number of copies that makes what q wants.
def plan(q: R.Request) -> F.Plan:
  +p = q
  F.offer(best_row(X.prints(), F.units(p)), F.units(p))

# Final.Rooms at Law.works and the proved limit Slope.top_limit: for each k where
# open(q, k), nothing that serves q in 1 + k copies beats plan(q).
def open(+q: R.Request, +k: Nat) -> Bool:
  F.open(~Sl.top_limit, plan(q), F.needed(q), k)

def Rooms(+q: R.Request) -> Type:
  F.Rooms(~Sl.top_limit, F.loose, q, plan(q))

# How to give one: a tiles are enough for a Room in n copies if plan(q) wins
# against them, which is computed.
def room_of(+q: R.Request, +n: Nat, +a: Nat, +e: Yes(F.wins(plan(q), F.Plan{a, n})), big: F.Area(F.loose, q, n, a)) ->
    F.Room(F.loose, q, plan(q), n):
  F.room_of(F.loose, q, plan(q), n, a, e, big)

# A law for many requests at once: what makes a share of u units or more (0.05
# silicon a second each) covers at least a tiles.
def From(+u: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Yes(Nat.is_le(u, F.units(M.split(q, Nat.sub(n, 1n))))) ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, F.area(d)))

# It gives the area for each q whose share in 1 + k copies is as large.
def area_from(q: R.Request, +k: Nat, +u: Nat, +a: Nat, +want: Y.Wants(q), +e: Yes(Nat.is_le(u, F.ceil(F.units(q), k))), big: From(u, a)) ->
    F.Area(F.loose, q, 1n+k, a):
  match q:
    case R.Request{R.Rate{0n, p}, c, s}:
      Empty.absurd(F.Area(F.loose, R.Request{R.Rate{0n, p}, c, s}, 1n+k, a), A.false_true(want))
    case R.Request{R.Rate{1n++b, +p}, +c, +s}:
      +d => w => big(F.ask(b, p, c, s), d, 1n+k, {==}, {==},
        (%Equal.sym(Nat, F.units(M.split(F.ask(b, p, c, s), Nat.sub(1n+k, 1n))), F.ceil(F.units(F.ask(b, p, c, s)), k), F.share_units(b, p, c, s, k)) :
            Yes(Nat.is_le(u, _))
         e), w)

# The theorems
# ------------

# What wants something, has the coal and sand, and has its Rooms: certain.
law sure:
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Run(q)
  for rooms: Rooms(q)
  F.Certain(F.loose, q)

def sure(q, want, fit, run, rooms):
  F.certain_row(F.loose, q, best_row(X.prints(), F.units(q)), F.units_pos(q, want), picked(q, want, fit, run),
    F.floor_rooms(~Sl.top_limit, F.loose, q, want, Sl.size_top(), plan(q), rooms))

# THE TOP THEOREM. For every request q: a design and a number of copies that
# meet Law.works and that no design in any number of copies beats (Certain), or a
# proof that nothing serves q (Unserved), or the empty answer for a request of
# nothing (Blank).
law top:
  for +q: R.Request
  for run: Run(q)
  for rooms: Rooms(q)
  F.Verdict(F.loose, q)

def top(q, run, rooms):
  F.sorted(F.loose, F.loose_strict(), q, +want => fit => Inl{sure(q, want, fit, run, rooms)})

# Without any size limit as argument: Certain, or a design with a lower limit on
# all others (Gap).
law plain:
  for +q: R.Request
  for run: Run(q)
  F.Verdict(F.loose, q)

def plain(q, run):
  F.answer(~Sl.top_limit, ~Sl.top_least, F.loose, F.loose_strict(), Sl.size_top(), q, X.prints(),
    +want => fit => best_chosen(F.loose, q, X.prints(), picked(q, want, fit, run)))

# The same about blueprint files: the answer is the bytes of a file with its
# ports, grid links and copies, and the rivals are all files with any.
law sure_files:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Run(q)
  for rooms: Rooms(q)
  W.Certain(m, F.loose, q)

def sure_files(m, q, want, fit, run, rooms):
  W.certain_row(m, F.loose, q, best_row(X.prints(), F.units(q)), F.units_pos(q, want), picked_file(q, want, fit, run),
    F.floor_rooms(~Sl.top_limit, F.loose, q, want, Sl.size_top(), plan(q), rooms))

law top_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Run(q)
  for rooms: Rooms(q)
  W.Verdict(m, F.loose, q)

def top_files(m, q, run, rooms):
  W.sorted(m, F.loose, F.loose_strict(), q, +want => fit => Inl{sure_files(m, q, want, fit, run, rooms)})

law plain_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Run(q)
  W.Verdict(m, F.loose, q)

def plain_files(m, q, run):
  W.answer(~Sl.top_limit, ~Sl.top_least, m, F.loose, F.loose_strict(), Sl.size_top(), q, X.prints(),
    +want => fit => best_chosen(W.Filing(F.loose), q, X.prints(), picked_file(q, want, fit, run)))

# One smelter and two
# -------------------
#
# For every request that needs one smelter or two, the Rooms are proved.

def rooms_of(+q: R.Request, floor: F.Floor(F.loose, q, plan(q))) -> Rooms(q):
  +k => o => +d => w => floor(d, 1n+k, {==}, w)

law rooms_one:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  Rooms(F.ask(a, p, c, s))

def rooms_one(a, p, c, s, need):
  rooms_of(F.ask(a, p, c, s), F.reaches(~Sl.top_limit, ~Sl.top_least, F.loose, Sl.size_top(), a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(),
    0n, X.area_at(1n), Inl{{==}}, 1n, need, {==}))

law rooms_two:
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  Rooms(F.ask(a, p, c, s))

def rooms_two(a, p, c, s, need):
  rooms_of(F.ask(a, p, c, s), F.reaches(~Sl.top_limit, ~Sl.top_least, F.loose, Sl.size_top(), a, p, c, s, F.row(1n, X.area_at(1n)), X.more_prints(),
    1n, X.area_at(2n), Inr{Inl{{==}}}, 2n, need, {==}))
