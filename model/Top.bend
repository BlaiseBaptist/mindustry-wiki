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
#   rooms   Room(j, a) for the one or two j where the proved limit is too low for
#           the number K of smelters q needs (asked): a design whose share of a
#           request needs j smelters covers at least a tiles.
# K = 1, 2 and K > 10 ask for no Room. `plain` asks for none at all and then
# gives a gap for K >= 3.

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

def best_chosen(-Works: F.Rule(), +q: R.Request, rows: +List<F.Row>, s: F.Served(Works, q, best_row(rows, F.needed(q)))) ->
    F.Chosen(Works, q, rows):
  match rows:
    case Nil{}:
      Unit{}
    case Con{+r, +t}:
      s

# The smelters of the row that is best for q (Final.best_known): 1 to 10.
def pick(q: R.Request) -> Nat:
  F.holds(best_row(F.prints(), F.needed(q)))

def Run(+q: R.Request) -> Type:
  Y.Wants(q) -> Supply.Fits(q) -> X.Runs(F.holds(best_row(F.prints(), F.needed(q))), q)

def held_back(k: Nat, +a: Nat, ok: Yes(X.listed(k))) -> {F.holds(F.row(k, a)) == k : Nat}:
  match k:
    case 0n:
      Empty.absurd({F.holds(F.row(0n, a)) == 0n : Nat}, A.false_true(ok))
    case 1n+j:
      {==}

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
      {==}
    case 11n+r:
      Empty.absurd({X.layout(11n+r) == Pl.layout(X.made(X.chosen(11n+r), c, s)) : B.Layout}, A.false_true(ok))

def both(a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(Bool.and(a, b)):
  match a:
    case False{}:
      Empty.absurd(Yes(False{}), A.false_true(x))
    case True{}:
      y

# Table.served, with the check that the print can be handed over as a file.
def filed(+k: Nat, +q: R.Request, +ok: Yes(X.listed(k)), +want: Y.Wants(q), fit: Supply.Fits(q), run: X.Runs(k, q)) ->
    F.Served(W.Filing(F.loose), q, F.row(k, X.area_at(k))):
  +n = {X.copies(k, q) : Nat}
  +c = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +s = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  (X.design(k, q, n), X.area_good(k, X.chosen(k), X.good(k, ok), c, s),
    (X.legal(k, q, n, ok, want, fit, X.copies_enough(k, q, ok, want)), run),
    %layout_same(k, c, s, ok) : Yes(W.ready(_))
    both(Msch.in_range(X.layout(k)), Pl.clean(X.layout(k)), X.in_range(k, ok), X.clean(k, ok)))

def filed_row(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), -r: F.Row, found: X.Found(r), run: X.Runs(F.holds(r), q)) ->
    F.Served(W.Filing(F.loose), q, r):
  (+k, good) = found
  (+ok, +same) = good
  %same : F.Served(W.Filing(F.loose), q, _)
  filed(k, q, ok, want, fit,
    %held_back(k, X.area_at(k), ok) : X.Runs(_, q)
    %Equal.sym(F.Row, F.row(k, X.area_at(k)), r, same) : X.Runs(F.holds(_), q)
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
    run: Supply.Fits(q) -> X.Runs(F.holds(r), q)) -> F.Served(W.Filing(F.loose), q, r):
  (one, two) = fits
  filed_row(q, want, one, r, found, run(two))

# From the run of the picked print to what Files and Final ask of the table.
def file_rows(+q: R.Request, +rows: +List<F.Row>, +some: Yes(some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
    run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(F.holds(best_row(rows, F.needed(q))), q)) ->
    Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(W.Filing(F.loose), q, rows):
  +want => fit => best_chosen(W.Filing(F.loose), q, rows,
    filed_run(q, want, twice(q, fit), best_row(rows, F.needed(q)), ours(best_row(rows, F.needed(q)), best_in(rows, F.needed(q), some)), run(want)))

def design_rows(+q: R.Request, +rows: +List<F.Row>, +some: Yes(some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
    run: Y.Wants(q) -> Supply.Fits(q) -> X.Runs(F.holds(best_row(rows, F.needed(q))), q)) ->
    Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(F.loose, q, rows):
  +want => fit => best_chosen(F.loose, q, rows, unfile(q, best_row(rows, F.needed(q)),
    filed_run(q, want, twice(q, fit), best_row(rows, F.needed(q)), ours(best_row(rows, F.needed(q)), best_in(rows, F.needed(q), some)), run(want))))

def picked_file(+q: R.Request, run: Run(q)) -> Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(W.Filing(F.loose), q, F.prints()):
  file_rows(q, F.prints(), {==}, r => i => X.find(r, i), run)

def picked(+q: R.Request, run: Run(q)) -> Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(F.loose, q, F.prints()):
  design_rows(q, F.prints(), {==}, r => i => X.find(r, i), run)

# The size limits that are open
# -----------------------------

# A design that serves a request in n copies, where the share of one copy needs
# exactly j smelters, covers at least a tiles. The smelters it holds are not
# counted: it may have idle ones beside those that work.
def Room(+j: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> {F.share_needs(q, n) == j : Nat} ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, F.area(d)))

# When q needs K smelters, a rival in one copy has j = K, and in c copies
# j = ceil(K / c). The proved limit is too low for these only:
#   K = 3: Room(3, 18)     K = 7: Room(7, 40)
#   K = 4: Room(4, 24)     K = 8: Room(8, 45)
#   K = 5: Room(5, 28)     K = 9: Room(9, 54)
#   K = 6: Room(6, 35)     K = 10: Room(10, 60), and Room(5, 25) for two copies
# where the first area is the print's, X.area_at(K). Room(6, 35) is false if
# k6_8x4 of tests/model/top.bend works, and Room(9, 54) if the 10x5 for nine
# smelters does: neither is proved to work, but both do in the tick model.
def asked(+K: Nat, +j: Nat) -> Bool:
  (Nat.is_eq(j, K) && (Nat.is_le(3n, K) && Nat.is_le(K, 10n))) || (Nat.is_eq(K, 10n) && Nat.is_eq(j, 5n))

def either(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      x
    case False{}:
      y

# The area asked for: that of the print for K, and 25 for the two copies of 5.
def room(+K: Nat, +j: Nat) -> Nat:
  either(Nat.is_eq(j, K), X.area_at(K), 25n)

def Rooms(+K: Nat) -> Type:
  @j:Nat -> Yes(asked(K, j)) -> Room(j, room(K, j))

# The proved limit, raised where a Room is given.
def limit(+K: Nat, +j: Nat) -> Nat:
  either(asked(K, j), room(K, j), F.tight(j))

def raised(b: Bool, +K: Nat, +q: R.Request, +d: B.Design, +n: Nat, rooms: Rooms(K), want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    w: L.works(q, d, n), +e: {asked(K, F.share_needs(q, n)) == b : Bool}) ->
    Yes(Nat.is_le(either(b, room(K, F.share_needs(q, n)), F.tight(F.share_needs(q, n))), F.area(d))):
  match b:
    case True{}:
      rooms(F.share_needs(q, n), e, q, d, n, want, pn, {==}, w)
    case False{}:
      F.tight_size()(q, d, n, want, pn, w)

def area_eight(k: Nat) -> Yes(Nat.is_le(8n, X.area_at(k))):
  match k:
    case 0n:
      {==}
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
      {==}
    case 11n+j:
      {==}

def room_eight(b: Bool, +K: Nat) -> Yes(Nat.is_le(8n, either(b, X.area_at(K), 25n))):
  match b:
    case True{}:
      area_eight(K)
    case False{}:
      {==}

def limit_eight(b: Bool, +K: Nat, +m: Nat) -> Yes(Nat.is_le(8n, either(b, room(K, 1n+m), F.tight(1n+m)))):
  match b:
    case True{}:
      room_eight(Nat.is_eq(1n+m, K), K)
    case False{}:
      F.tight_least(m)

# limit(K) is least at 1: one is computed for each K below.
def limit_least(~K: Nat, ~one: Yes(Nat.is_le(limit(K, 1n), 8n)), m: Nat) -> Yes(Nat.is_le(limit(K, 1n), limit(K, 1n+m))):
  +j = m
  A.le_trans(limit(K, 1n), 8n, limit(K, 1n+j), one, limit_eight(asked(K, 1n+j), K, j))

def limit_size(~K: Nat, rooms: Rooms(K)) -> F.Size(F.loose, m => limit(K, m)):
  +q => +d => +n => want => pn => w => raised(asked(K, F.share_needs(q, n)), K, q, d, n, rooms, want, pn, w, {==})

# The theorems
# ------------

# K only selects the limit: the answer is right for any K, and sure for the K
# that q needs.
def by_need(K: Nat, +q: R.Request, serve: Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(F.loose, q, F.prints()), rooms: Rooms(K)) ->
    F.Verdict(F.loose, q):
  match K:
    case 0n:
      F.answer(~F.tight, ~F.tight_least, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 1n:
      F.answer(~F.tight, ~F.tight_least, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 2n:
      F.answer(~F.tight, ~F.tight_least, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 3n:
      F.answer(~(m => limit(3n, m)), ~(m => limit_least(~3n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~3n, rooms), q, F.prints(), serve)
    case 4n:
      F.answer(~(m => limit(4n, m)), ~(m => limit_least(~4n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~4n, rooms), q, F.prints(), serve)
    case 5n:
      F.answer(~(m => limit(5n, m)), ~(m => limit_least(~5n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~5n, rooms), q, F.prints(), serve)
    case 6n:
      F.answer(~(m => limit(6n, m)), ~(m => limit_least(~6n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~6n, rooms), q, F.prints(), serve)
    case 7n:
      F.answer(~(m => limit(7n, m)), ~(m => limit_least(~7n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~7n, rooms), q, F.prints(), serve)
    case 8n:
      F.answer(~(m => limit(8n, m)), ~(m => limit_least(~8n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~8n, rooms), q, F.prints(), serve)
    case 9n:
      F.answer(~(m => limit(9n, m)), ~(m => limit_least(~9n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~9n, rooms), q, F.prints(), serve)
    case 10n:
      F.answer(~(m => limit(10n, m)), ~(m => limit_least(~10n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~10n, rooms), q, F.prints(), serve)
    case 11n+j:
      F.answer(~F.tight, ~F.tight_least, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)

# THE TOP THEOREM. For every request q: a design and a number of copies that
# meet Law.works and that no design in any number of copies beats (Certain), or
# such a design with a lower limit on all others (Gap), or a proof that nothing
# serves q (Unserved), or the empty answer for a request of nothing (Blank).
law top:
  for +q: R.Request
  for run: Run(q)
  for rooms: Rooms(F.needed(q))
  F.Verdict(F.loose, q)

def top(q, run, rooms):
  by_need(F.needed(q), q, picked(q, run), rooms)

# Without any size limit as argument.
law plain:
  for +q: R.Request
  for run: Run(q)
  F.Verdict(F.loose, q)

def plain(q, run):
  F.answer(~F.tight, ~F.tight_least, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), picked(q, run))

# The same for files
# ------------------

def files_by_need(K: Nat, +m: W.Measure, +q: R.Request,
    serve: Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(W.Filing(F.loose), q, F.prints()), rooms: Rooms(K)) -> W.Verdict(m, F.loose, q):
  match K:
    case 0n:
      W.answer(~F.tight, ~F.tight_least, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 1n:
      W.answer(~F.tight, ~F.tight_least, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 2n:
      W.answer(~F.tight, ~F.tight_least, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 3n:
      W.answer(~(m => limit(3n, m)), ~(m => limit_least(~3n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~3n, rooms), q, F.prints(), serve)
    case 4n:
      W.answer(~(m => limit(4n, m)), ~(m => limit_least(~4n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~4n, rooms), q, F.prints(), serve)
    case 5n:
      W.answer(~(m => limit(5n, m)), ~(m => limit_least(~5n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~5n, rooms), q, F.prints(), serve)
    case 6n:
      W.answer(~(m => limit(6n, m)), ~(m => limit_least(~6n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~6n, rooms), q, F.prints(), serve)
    case 7n:
      W.answer(~(m => limit(7n, m)), ~(m => limit_least(~7n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~7n, rooms), q, F.prints(), serve)
    case 8n:
      W.answer(~(m => limit(8n, m)), ~(m => limit_least(~8n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~8n, rooms), q, F.prints(), serve)
    case 9n:
      W.answer(~(m => limit(9n, m)), ~(m => limit_least(~9n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~9n, rooms), q, F.prints(), serve)
    case 10n:
      W.answer(~(m => limit(10n, m)), ~(m => limit_least(~10n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~10n, rooms), q, F.prints(), serve)
    case 11n+j:
      W.answer(~F.tight, ~F.tight_least, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)

# The top theorem about blueprint files: the answer is the bytes of a file with
# its ports, grid links and copies, and the rivals are all files with any.
law top_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Run(q)
  for rooms: Rooms(F.needed(q))
  W.Verdict(m, F.loose, q)

def top_files(m, q, run, rooms):
  files_by_need(F.needed(q), m, q, picked_file(q, run), rooms)

law plain_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Run(q)
  W.Verdict(m, F.loose, q)

def plain_files(m, q, run):
  W.answer(~F.tight, ~F.tight_least, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), picked_file(q, run))

# Certain for 1 to 10 smelters
# ----------------------------
#
# The same arguments, and the case Certain itself: for every request that wants
# something, has the coal and sand, and needs K = 1 to 10 smelters.

def Sure(+K: Nat, +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate) -> Type:
  X.Runs(K, F.ask(a, p, c, s)) -> Rooms(K) -> F.Certain(F.loose, F.ask(a, p, c, s))

def sure_at(~K: Nat, ~one: Yes(Nat.is_le(limit(K, 1n), 8n)), +ok: Yes(X.listed(K)), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, fit: Supply.Fits(F.ask(a, p, c, s)),
    +need: {F.needed(F.ask(a, p, c, s)) == K : Nat},
    +e: Yes(F.wins(F.offer(F.choose(Nil{}, K, F.row(K, X.area_at(K))), K), F.lowest(~(m => limit(K, m)), K)))) -> Sure(K, a, p, c, s):
  run => rooms => F.certain_for(~(m => limit(K, m)), ~(m => limit_least(~K, ~one, m)), F.loose, F.loose_strict(), limit_size(~K, rooms),
    a, p, c, s, F.row(K, X.area_at(K)), Nil{}, K, need, e,
    X.served(F.loose, X.loose_milder(), K, F.ask(a, p, c, s), ok, {==}, fit, run))

law sure:
  for K: Nat
  for +ok: Yes(X.listed(K))
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == K : Nat}
  Sure(K, a, p, c, s)

def sure(K, ok, a, p, c, s, fit, need):
  match K:
    case 0n:
      Empty.absurd(Sure(0n, a, p, c, s), A.false_true(ok))
    case 1n:
      sure_at(~1n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 2n:
      sure_at(~2n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 3n:
      sure_at(~3n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 4n:
      sure_at(~4n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 5n:
      sure_at(~5n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 6n:
      sure_at(~6n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 7n:
      sure_at(~7n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 8n:
      sure_at(~8n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 9n:
      sure_at(~9n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 10n:
      sure_at(~10n, ~{==}, {==}, a, p, c, s, fit, need, {==})
    case 11n+r:
      Empty.absurd(Sure(11n+r, a, p, c, s), A.false_true(ok))
