import Base
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenFiles.bend as Gf
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./PyraBest.bend as Best
import ./PyraClose.bend as Any
import ./PyraPairBest.bend as Two
import ./PyraPairClose.bend as Pair
import ./Rate.bend as R

# The best pyratite files: PyraBest.one_mixer (up to 3/4 a second) and
# PyraPairBest.two_mixers (over 3/4 and up to 3/2) as blueprints. The bytes read back as
# the print, a paste of them meets GenLaw.works, and no file in any number of copies
# scores lower, or the same with fewer copies. After GenKiln.bend.

def ready_one(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(Best.ask(w, bs)), C.design_of(Any.chosen(), Best.ask(w, bs), 1n)):
  {==}

# m: rivals measured by the tiles in their file, or by what a paste of it builds.
law one_file:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Best.ask(w, bs))
  for +le: R.Le(w, Best.one())
  Gf.BestFile(m, Best.ask(w, bs), Gf.entry(L.recipe_of(Best.ask(w, bs)), C.design_of(Any.chosen(), Best.ask(w, bs), 1n), 1n), C.design_of(Any.chosen(), Best.ask(w, bs), 1n))

def one_file(m, w, bs, want, fit, le):
  Gf.best_file(m, Best.ask(w, bs), C.design_of(Any.chosen(), Best.ask(w, bs), 1n), 1n, ready_one(w, bs), Best.one_mixer(w, bs, want, fit, le))

def ready_two(+w: R.Rate, +bs: +List<R.Rate>) -> Gf.Ready(L.recipe_of(Two.ask(w, bs)), C.design_of(Pair.chosen(), Two.ask(w, bs), 1n)):
  {==}

# m: rivals measured by the tiles in their file, or by what a paste of it builds.
law two_file:
  for +m: Gf.Measure
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Two.ask(w, bs))
  for +le: R.Le(w, Two.top())
  for +need: {X.makers_for(w, Two.one()) == 2n : Nat}
  Gf.BestFile(m, Two.ask(w, bs), Gf.entry(L.recipe_of(Two.ask(w, bs)), C.design_of(Pair.chosen(), Two.ask(w, bs), 1n), 1n), C.design_of(Pair.chosen(), Two.ask(w, bs), 1n))

def two_file(m, w, bs, want, fit, le, need):
  Gf.best_file(m, Two.ask(w, bs), C.design_of(Pair.chosen(), Two.ask(w, bs), 1n), 1n, ready_two(w, bs), Two.two_mixers(w, bs, want, fit, le, need))
