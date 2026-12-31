import Base
import ./PulvManyUse.bend as Use
import ./Final.bend as F
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenFiles.bend as Gf
import ./GenLaw.bend as L
import ./GenUp.bend as Up
import ./PulvManyMade.bend as Md
import ./PulvManyFloor.bend as Fl
import ./PulvManyNeed.bend as N
import ./Rate.bend as R

# The best answer for sand from scrap from 9/2 to 6 a second, what needs four
# pulverizers: the 4x2 in one copy, and its blueprint file. One thing is left open and
# is an argument of both laws: that no print of 7 tiles does it (PulvManyFloor.NoSeven).

# THE BEST ANSWER FOR FOUR PULVERIZERS. w: any rate above 9/2 and up to 6 sand a second.
# bs: what there is of each item a second, enough scrap for w. open: see NoSeven. Then
# one copy of the 4x2 meets the request for every arrival pattern, luck and timing
# (GenLaw.works), and nothing that does scores lower, or the same with fewer copies.
law best_four:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Use.ask(w, bs))
  for +le: R.Le(w, N.four())
  for +more: N.More(w)
  for open: Fl.NoSeven(w, bs)
  X.Best(Use.ask(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n)

def best_four(w, bs, want, fit, le, more, open):
  ({==}, (Use.copies_of_four(w, bs, 1n, want, fit, le),
    %Equal.sym(Nat, X.area(C.design_of(Md.print(), Use.ask(w, bs), 1n)), 8n, X.print_area(Md.print(), Use.ask(w, bs), 1n)) : X.Floor(Use.ask(w, bs), F.Plan{_, 1n})
    Fl.floor_four(w, bs, want, le, more, open)))

def its_size() -> {X.area(Up.base_of(Md.print())) == 8n : Nat}:
  {==}

def its_cost() -> {X.cost(Up.base_of(Md.print())) == 242n : Nat}:
  {==}

# ---- The blueprint file ----

def ready(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(Use.ask(w, bs)), C.design_of(Md.print(), Use.ask(w, bs), 1n)):
  {==}

# The file of the 4x2 for the request.
def file(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Entry:
  Gf.entry(L.recipe_of(Use.ask(w, bs)), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n)

# NOTHING OPEN: the bytes read back as the print, and a paste of them meets the
# request, at every rate above zero and up to 6 a second.
law file_works:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Use.ask(w, bs))
  for +le: R.Le(w, N.four())
  Gf.Good(Use.ask(w, bs), file(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n))

def file_works(w, bs, want, fit, le):
  Gf.file_good(Use.ask(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n, ready(w, bs), {==}, Use.copies_of_four(w, bs, 1n, want, fit, le))

# And no file in any number of copies does better. m: rivals measured by the tiles in
# their file, or by what a paste of it builds.
law file_four:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Up.positive(w)
  for +fit: C.Fits(Use.ask(w, bs))
  for +le: R.Le(w, N.four())
  for +more: N.More(w)
  for open: Fl.NoSeven(w, bs)
  Gf.BestFile(m, Use.ask(w, bs), file(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n))

def file_four(m, w, bs, want, fit, le, more, open):
  Gf.best_file(m, Use.ask(w, bs), C.design_of(Md.print(), Use.ask(w, bs), 1n), 1n, ready(w, bs), best_four(w, bs, want, fit, le, more, open))
