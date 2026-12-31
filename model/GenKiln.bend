import Base
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenFiles.bend as Gf
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./KilnAny.bend as Any
import ./KilnBest.bend as Best
import ./Rate.bend as R

# The best metaglass file up to 2 a second: KilnBest.one_kiln as a blueprint.
# With nothing open: the bytes read back as the 4x2, a paste of them meets
# GenLaw.works, and no file in any number of copies scores lower, or the same
# with fewer copies.

def ready(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(Best.ask(w, bs)), C.design_of(Any.chosen(), Best.ask(w, bs), 1n)):
  {==}

# m: rivals measured by the tiles in their file, or by what a paste of it builds.
law kiln_file:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Best.ask(w, bs))
  for +le: R.Le(w, Best.one())
  Gf.BestFile(m, Best.ask(w, bs), Gf.entry(L.recipe_of(Best.ask(w, bs)), C.design_of(Any.chosen(), Best.ask(w, bs), 1n), 1n), C.design_of(Any.chosen(), Best.ask(w, bs), 1n))

def kiln_file(m, w, bs, want, fit, le):
  Gf.best_file(m, Best.ask(w, bs), C.design_of(Any.chosen(), Best.ask(w, bs), 1n), 1n, ready(w, bs), Best.one_kiln(w, bs, want, fit, le))
