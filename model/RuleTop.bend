import Base
import ./AnyRuns.bend as Runs
import ./AnySupply.bend as S
import ./AnyUp.bend as Up
import ./BlockFile.bend as Msch
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Files.bend as W
import ./Final.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./Slope.bend as Sl
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Top
import ./Yield.bend as Y

# The top theorem for the official law, Rule.works: a design has to keep the
# request however unevenly coal and sand arrive. It is Top.bend with that law in
# the place of Law.works.
#
# What is still open stands in the arguments, and nowhere else:
#   run     Run(q): if q wants something and has the coal and sand for it, the
#           print the table picks for q meets AnyUp.AnyUp up to its largest rate.
#   rooms   Rooms(q): for each number of copies where the proved size limit is
#           too low, nothing that meets the official law for q beats the picked
#           print. Top.Rooms, about the older law, is enough (rooms_over).

# ---- The rule ----

def official(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Rule.works(a, b, c)

def steady_by(+q: R.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))), h: S.keeps_any(L.Filed{}, q, d, n),
  known: S.keeps_any(L.Filed{}, q, d, n) | (S.keeps_any(L.Filed{}, q, d, n) -> Empty)) -> L.works(q, d, n):
  match known:
    case Inl{k}:
      Rule.works_steady(q, d, n, (ok, h), (ok, k))
    case Inr{no}:
      Empty.absurd(L.works(q, d, n), no(h))

# Rule.works_steady with the fact asked for once. AnySupply.any_decided shows for
# every design that it keeps the request or doesn't. Here it does, so that is a
# second copy of the fact.
law steady_once:
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for w: Rule.works(q, d, n)
  L.works(q, d, n)

def steady_once(q, d, n, w):
  (+ok, h) = w
  steady_by(q, d, n, ok, h, S.any_decided(q, d, n))

# So every limit for the older law holds for the official one.
def official_strict() -> F.Stricter(official):
  q => d => n => w =>
    +a = q
    +b = d
    +c = n
    steady_once(a, b, c, w)

def size_any() -> F.Size(official, Sl.top_limit):
  +q => +d => +n => want => pn => w => Sl.size_top()(q, d, n, want, pn, steady_once(q, d, n, w))

# ---- The print for q ----

# The claim about the print that is picked for q.
def claim(+q: R.Request) -> Type:
  Up.AnyUp(X.chosen(X.place(Top.best_row(X.prints(), F.units(q)))), X.rate(X.units_at(X.place(Top.best_row(X.prints(), F.units(q))))))

def Run(+q: R.Request) -> Type:
  Y.Wants(q) -> Supply.Fits(q) -> claim(q)

# Row k serves q, and can be handed over as a file.
def filed(+k: Nat, +q: R.Request, +ok: X.Yes(X.listed(k)), +want: Y.Wants(q), fit: Supply.Fits(q),
  run: Up.AnyUp(X.chosen(k), X.rate(X.units_at(k)))) -> F.Served(W.Filing(official), q, X.row_at(k)):
  +n = {X.copies(k, q) : Nat}
  +c = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +s = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  (X.design(k, q, n), X.area_core(X.units_at(k), X.smelters_at(k), X.chosen(k), X.core(k, ok), c, s),
    Runs.row_any(k, run, q, ok, want, fit),
    %Top.layout_same(k, c, s, ok) : X.Yes(W.ready(_))
    Top.both(Msch.in_range(X.layout(k)), Pl.clean(X.layout(k)), X.in_range(k, ok), X.clean(k, ok)))

def filed_row(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), -r: F.Row, found: X.Found(r),
  run: Up.AnyUp(X.chosen(X.place(r)), X.rate(X.units_at(X.place(r))))) -> F.Served(W.Filing(official), q, r):
  (+k, good) = found
  (+ok, +same) = good
  %same : F.Served(W.Filing(official), q, _)
  filed(k, q, ok, want, fit,
    %X.place_back(k, ok) : Up.AnyUp(X.chosen(_), X.rate(X.units_at(_)))
    %Equal.sym(F.Row, X.row_at(k), r, same) : Up.AnyUp(X.chosen(X.place(_)), X.rate(X.units_at(X.place(_))))
    run)

def unfile(-q: R.Request, -r: F.Row, s: F.Served(W.Filing(official), q, r)) -> F.Served(official, q, r):
  (+d, rest) = s
  (same, rest) = rest
  (works, ready) = rest
  (d, (same, works))

def filed_run(+q: R.Request, +want: Y.Wants(q), fits: Supply.Fits(q) & Supply.Fits(q), +r: F.Row, found: X.Found(r),
  run: Supply.Fits(q) -> Up.AnyUp(X.chosen(X.place(r)), X.rate(X.units_at(X.place(r))))) -> F.Served(W.Filing(official), q, r):
  (one, two) = fits
  filed_row(q, want, one, r, found, run(two))

# For any table, as in Top.file_row: a checker that unfolds ten rows is slow.
def file_row(+q: R.Request, +rows: +List<F.Row>, +some: X.Yes(Top.some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
  +want: Y.Wants(q), fit: Supply.Fits(q),
  run: Supply.Fits(q) -> Up.AnyUp(X.chosen(X.place(Top.best_row(rows, F.units(q)))), X.rate(X.units_at(X.place(Top.best_row(rows, F.units(q))))))) ->
    F.Served(W.Filing(official), q, Top.best_row(rows, F.units(q))):
  filed_run(q, want, Top.twice(q, fit), Top.best_row(rows, F.units(q)), ours(Top.best_row(rows, F.units(q)), Top.best_in(rows, F.units(q), some)), run)

def picked_file(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), run: Run(q)) ->
    F.Served(W.Filing(official), q, Top.best_row(X.prints(), F.units(q))):
  file_row(q, X.prints(), {==}, r => i => X.find(r, i), want, fit, run(want))

def picked(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), run: Run(q)) -> F.Served(official, q, Top.best_row(X.prints(), F.units(q))):
  unfile(q, Top.best_row(X.prints(), F.units(q)), picked_file(q, want, fit, run))

# ---- The size limits that are open ----

def Rooms(+q: R.Request) -> Type:
  F.Rooms(~Sl.top_limit, official, q, Top.plan(q))

# What is proved about the older law's rivals covers the official law's.
law rooms_over:
  for +q: R.Request
  for rooms: Top.Rooms(q)
  Rooms(q)

def rooms_over(q, rooms):
  +k => o => +d => w => rooms(k, o, d, steady_once(q, d, 1n+k, w))

# ---- The theorems ----

# What wants something, has the coal and sand, and has its Rooms: certain.
law sure:
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Run(q)
  for rooms: Rooms(q)
  F.Certain(official, q)

def sure(q, want, fit, run, rooms):
  F.certain_row(official, q, Top.best_row(X.prints(), F.units(q)), F.units_pos(q, want), picked(q, want, fit, run),
    F.floor_rooms(~Sl.top_limit, official, q, want, size_any(), Top.plan(q), rooms))

# For every request q: a design and a number of copies that meet the official law
# and that no design in any number of copies beats (Certain), or a proof that
# nothing serves q (Unserved), or the empty answer for a request of nothing (Blank).
law top:
  for +q: R.Request
  for run: Run(q)
  for rooms: Rooms(q)
  F.Verdict(official, q)

def top(q, run, rooms):
  F.sorted(official, official_strict(), q, +want => fit => Inl{sure(q, want, fit, run, rooms)})

# Without a size limit as argument: Certain, or a design with a lower limit on
# all others (Gap).
law plain:
  for +q: R.Request
  for run: Run(q)
  F.Verdict(official, q)

def plain(q, run):
  F.answer(~Sl.top_limit, ~Sl.top_least, official, official_strict(), size_any(), q, X.prints(),
    +want => fit => Top.best_chosen(official, q, X.prints(), picked(q, want, fit, run)))

# The same about blueprint files.
law sure_files:
  for +m: W.Measure
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Run(q)
  for rooms: Rooms(q)
  W.Certain(m, official, q)

def sure_files(m, q, want, fit, run, rooms):
  W.certain_row(m, official, q, Top.best_row(X.prints(), F.units(q)), F.units_pos(q, want), picked_file(q, want, fit, run),
    F.floor_rooms(~Sl.top_limit, official, q, want, size_any(), Top.plan(q), rooms))

law top_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Run(q)
  for rooms: Rooms(q)
  W.Verdict(m, official, q)

def top_files(m, q, run, rooms):
  W.sorted(m, official, official_strict(), q, +want => fit => Inl{sure_files(m, q, want, fit, run, rooms)})

law plain_files:
  for +m: W.Measure
  for +q: R.Request
  for run: Run(q)
  W.Verdict(m, official, q)

def plain_files(m, q, run):
  W.answer(~Sl.top_limit, ~Sl.top_least, m, official, official_strict(), size_any(), q, X.prints(),
    +want => fit => Top.best_chosen(W.Filing(official), q, X.prints(), picked_file(q, want, fit, run)))
