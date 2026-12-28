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
#   sizes   Room(m, a) for the few m where the proved limit is too low for the
#           number K of smelters q needs (asked): designs with exactly m powered
#           smelters cover at least a tiles.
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

def layout_same(k: Nat, +c: R.Rate, +s: R.Rate, +ok: Yes(X.listed(k))) -> {X.layout(k) == Pl.layout(X.fed(k, c, s)) : B.Layout}:
  match k:
    case 0n:
      Empty.absurd({X.layout(0n) == Pl.layout(X.fed(0n, c, s)) : B.Layout}, A.false_true(ok))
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
      Empty.absurd({X.layout(11n+r) == Pl.layout(X.fed(11n+r, c, s)) : B.Layout}, A.false_true(ok))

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
  (X.design(k, q, n), X.area_is(k, c, s, ok),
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

# Whatever serves a request with exactly m powered smelters covers a tiles.
def Room(+m: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> {Y.powered(d) == m : Nat} ->
    L.works(q, d, n) -> Yes(Nat.is_le(a, F.area(d)))

# When q needs K smelters, a rival of m is open if the proved limit for m lies
# below the area of the print for K. For K = 10, two copies of 5 are open too.
#   K = 3: m = 3           K = 7: m = 7, 8, 9
#   K = 4: m = 4, 5        K = 8: m = 8, 9, 10
#   K = 5: m = 5, 6        K = 9: m = 9, 10, 11, 12
#   K = 6: m = 6, 7        K = 10: m = 5, 10, 11, 12, 13
def asked(+K: Nat, +m: Nat) -> Bool:
  Nat.is_lt(m, 14n) && ((X.listed(K) && (Nat.is_le(K, m) && Nat.is_lt(F.tight(m), X.area_at(K)))) ||
    (Nat.is_eq(K, 10n) && Nat.is_eq(m, 5n)))

def either(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      x
    case False{}:
      y

# The area asked for: that of the print for K, and 25 for the two copies of 5.
def room(+K: Nat, +m: Nat) -> Nat:
  either(Nat.is_le(K, m), X.area_at(K), 25n)

def Rooms(+K: Nat) -> Type:
  @m:Nat -> Yes(asked(K, m)) -> Room(m, room(K, m))

# The proved limit, raised where a Room is given.
def limit(+K: Nat, +m: Nat) -> Nat:
  either(asked(K, m), room(K, m), F.tight(m))

def raised(b: Bool, +K: Nat, +q: R.Request, +d: B.Design, +n: Nat, rooms: Rooms(K), want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)),
    pm: Yes(Nat.is_lt(0n, Y.powered(d))), w: L.works(q, d, n), +e: {asked(K, Y.powered(d)) == b : Bool}) ->
    Yes(Nat.is_le(either(b, room(K, Y.powered(d)), F.tight(Y.powered(d))), F.area(d))):
  match b:
    case True{}:
      rooms(Y.powered(d), e, q, d, n, want, pn, {==}, w)
    case False{}:
      F.tight_size()(q, d, n, want, pn, pm, w)

# limit(K) rises below n.
def steps(+K: Nat, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++p:
      Nat.is_le(limit(K, p), limit(K, 1n+p)) && steps(K, p)

def step_pick(+K: Nat, +p: Nat, +m: Nat, x: Yes(Nat.is_le(limit(K, p), limit(K, 1n+p))), o: Yes(Nat.is_lt(m, p)) | Yes(Nat.is_le(p, m)),
    le: Yes(Nat.is_le(m, p)), rest: Yes(Nat.is_lt(m, p)) -> Yes(Nat.is_le(limit(K, m), limit(K, 1n+m)))) ->
    Yes(Nat.is_le(limit(K, m), limit(K, 1n+m))):
  match o:
    case Inl{lt}:
      rest(lt)
    case Inr{ge}:
      %A.le_antisym(p, m, ge, le) : Yes(Nat.is_le(limit(K, _), limit(K, 1n+_)))
      x

def step_of(+K: Nat, n: Nat, +m: Nat, +y: Yes(steps(K, n)), lt: Yes(Nat.is_lt(m, n))) -> Yes(Nat.is_le(limit(K, m), limit(K, 1n+m))):
  match n:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(limit(K, m), limit(K, 1n+m))), A.lt_not_le(m, 0n, lt, A.zero_le(m)))
    case 1n++p:
      step_pick(K, p, m, F.both_l(Nat.is_le(limit(K, p), limit(K, 1n+p)), steps(K, p), y), A.lt_or_ge(m, p), A.succ_le_of_lt(m, 1n+p, lt),
        below => step_of(K, p, m, F.both_r(Nat.is_le(limit(K, p), limit(K, 1n+p)), steps(K, p), y), below))

# ok is computed for each K below. From 14 on the limit is the proved one.
def limit_rises(~K: Nat, ~ok: Yes(steps(K, 14n)), m: Nat) -> Yes(Nat.is_le(limit(K, m), limit(K, 1n+m))):
  match m:
    case 0n:
      step_of(K, 14n, 0n, ok, {==})
    case 1n:
      step_of(K, 14n, 1n, ok, {==})
    case 2n:
      step_of(K, 14n, 2n, ok, {==})
    case 3n:
      step_of(K, 14n, 3n, ok, {==})
    case 4n:
      step_of(K, 14n, 4n, ok, {==})
    case 5n:
      step_of(K, 14n, 5n, ok, {==})
    case 6n:
      step_of(K, 14n, 6n, ok, {==})
    case 7n:
      step_of(K, 14n, 7n, ok, {==})
    case 8n:
      step_of(K, 14n, 8n, ok, {==})
    case 9n:
      step_of(K, 14n, 9n, ok, {==})
    case 10n:
      step_of(K, 14n, 10n, ok, {==})
    case 11n:
      step_of(K, 14n, 11n, ok, {==})
    case 12n:
      step_of(K, 14n, 12n, ok, {==})
    case 13n:
      step_of(K, 14n, 13n, ok, {==})
    case 14n:
      F.tight_rises(14n)
    case 15n+j:
      F.tight_rises(15n+j)

def limit_size(~K: Nat, rooms: Rooms(K)) -> F.Size(F.loose, m => limit(K, m)):
  +q => +d => +n => want => pn => pm => w =>
    raised(asked(K, Y.powered(d)), K, q, d, n, rooms, want, pn, pm, w, {==})

# The theorems
# ------------

# K only selects the limit: the answer is right for any K, and sure for the K
# that q needs.
def by_need(K: Nat, +q: R.Request, serve: Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(F.loose, q, F.prints()), rooms: Rooms(K)) ->
    F.Verdict(F.loose, q):
  match K:
    case 0n:
      F.answer(~F.tight, ~F.tight_rises, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 1n:
      F.answer(~F.tight, ~F.tight_rises, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 2n:
      F.answer(~F.tight, ~F.tight_rises, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 3n:
      F.answer(~(m => limit(3n, m)), ~(m => limit_rises(~3n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~3n, rooms), q, F.prints(), serve)
    case 4n:
      F.answer(~(m => limit(4n, m)), ~(m => limit_rises(~4n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~4n, rooms), q, F.prints(), serve)
    case 5n:
      F.answer(~(m => limit(5n, m)), ~(m => limit_rises(~5n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~5n, rooms), q, F.prints(), serve)
    case 6n:
      F.answer(~(m => limit(6n, m)), ~(m => limit_rises(~6n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~6n, rooms), q, F.prints(), serve)
    case 7n:
      F.answer(~(m => limit(7n, m)), ~(m => limit_rises(~7n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~7n, rooms), q, F.prints(), serve)
    case 8n:
      F.answer(~(m => limit(8n, m)), ~(m => limit_rises(~8n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~8n, rooms), q, F.prints(), serve)
    case 9n:
      F.answer(~(m => limit(9n, m)), ~(m => limit_rises(~9n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~9n, rooms), q, F.prints(), serve)
    case 10n:
      F.answer(~(m => limit(10n, m)), ~(m => limit_rises(~10n, ~{==}, m)), F.loose, F.loose_strict(), limit_size(~10n, rooms), q, F.prints(), serve)
    case 11n+j:
      F.answer(~F.tight, ~F.tight_rises, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)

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
  F.answer(~F.tight, ~F.tight_rises, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), picked(q, run))

# The same for files
# ------------------

def files_by_need(K: Nat, +m: W.Measure, +q: R.Request,
    serve: Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(W.Filing(F.loose), q, F.prints()), rooms: Rooms(K)) -> W.Verdict(m, F.loose, q):
  match K:
    case 0n:
      W.answer(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 1n:
      W.answer(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 2n:
      W.answer(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)
    case 3n:
      W.answer(~(m => limit(3n, m)), ~(m => limit_rises(~3n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~3n, rooms), q, F.prints(), serve)
    case 4n:
      W.answer(~(m => limit(4n, m)), ~(m => limit_rises(~4n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~4n, rooms), q, F.prints(), serve)
    case 5n:
      W.answer(~(m => limit(5n, m)), ~(m => limit_rises(~5n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~5n, rooms), q, F.prints(), serve)
    case 6n:
      W.answer(~(m => limit(6n, m)), ~(m => limit_rises(~6n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~6n, rooms), q, F.prints(), serve)
    case 7n:
      W.answer(~(m => limit(7n, m)), ~(m => limit_rises(~7n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~7n, rooms), q, F.prints(), serve)
    case 8n:
      W.answer(~(m => limit(8n, m)), ~(m => limit_rises(~8n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~8n, rooms), q, F.prints(), serve)
    case 9n:
      W.answer(~(m => limit(9n, m)), ~(m => limit_rises(~9n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~9n, rooms), q, F.prints(), serve)
    case 10n:
      W.answer(~(m => limit(10n, m)), ~(m => limit_rises(~10n, ~{==}, m)), m, F.loose, F.loose_strict(), limit_size(~10n, rooms), q, F.prints(), serve)
    case 11n+j:
      W.answer(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), serve)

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
  W.answer(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(), picked_file(q, run))

# Certain for 1 to 10 smelters
# ----------------------------
#
# The same arguments, and the case Certain itself: for every request that wants
# something, has the coal and sand, and needs K = 1 to 10 smelters.

def Sure(+K: Nat, +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate) -> Type:
  X.Runs(K, F.ask(a, p, c, s)) -> Rooms(K) -> F.Certain(F.loose, F.ask(a, p, c, s))

def sure_at(~K: Nat, ~up: Yes(steps(K, 14n)), +ok: Yes(X.listed(K)), +a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, fit: Supply.Fits(F.ask(a, p, c, s)),
    +need: {F.needed(F.ask(a, p, c, s)) == K : Nat},
    +e: Yes(F.wins(F.offer(F.choose(Nil{}, K, F.row(K, X.area_at(K))), K), F.lowest(~(m => limit(K, m)), K)))) -> Sure(K, a, p, c, s):
  run => rooms => F.certain_for(~(m => limit(K, m)), ~(m => limit_rises(~K, ~up, m)), F.loose, F.loose_strict(), limit_size(~K, rooms),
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
