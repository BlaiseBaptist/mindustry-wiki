import Base
import ./GenCopies.bend as C
import ./GenFiles.bend as Gf
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./PulvBest.bend as One
import ./PulvBest2.bend as Two
import ./PulvMade.bend as Q1
import ./PulvMade2.bend as Q2
import ./PulvNeed.bend as N
import ./Rate.bend as R

# The best prints for sand from scrap as blueprint files, after GenKiln. The bytes read back as the
# print, a paste of them meets GenLaw.works, and no file in any number of copies scores
# lower, or the same with fewer copies. Written by explore/pulver/proof/pre.py from files.src.

def ready_one(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(One.ask(w, bs)), C.design_of(Q1.print(), One.ask(w, bs), 1n)):
  {==}

def ready_two(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(One.ask(w, bs)), C.design_of(Q2.print(), One.ask(w, bs), 1n)):
  {==}

# Up to 3/2 sand a second: the 3x1.
# m: rivals measured by the tiles in their file, or by what a paste of it builds.
law file_one:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(One.ask(w, bs))
  for +le: R.Le(w, One.one())
  Gf.BestFile(m, One.ask(w, bs), Gf.entry(L.recipe_of(One.ask(w, bs)), C.design_of(Q1.print(), One.ask(w, bs), 1n), 1n), C.design_of(Q1.print(), One.ask(w, bs), 1n))

def file_one(m, w, bs, want, fit, le):
  Gf.best_file(m, One.ask(w, bs), C.design_of(Q1.print(), One.ask(w, bs), 1n), 1n, ready_one(w, bs), One.best_one(w, bs, want, fit, le))

# Above that and up to 3 a second: the 4x1.
law file_two:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(One.ask(w, bs))
  for +le: R.Le(w, N.two())
  for +more: N.More(w)
  Gf.BestFile(m, One.ask(w, bs), Gf.entry(L.recipe_of(One.ask(w, bs)), C.design_of(Q2.print(), One.ask(w, bs), 1n), 1n), C.design_of(Q2.print(), One.ask(w, bs), 1n))

def file_two(m, w, bs, want, fit, le, more):
  Gf.best_file(m, One.ask(w, bs), C.design_of(Q2.print(), One.ask(w, bs), 1n), 1n, ready_two(w, bs), Two.best_two(w, bs, want, fit, le, more))
