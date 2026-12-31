import Base
import ./AnySupply.bend as S
import ./FloorPyratite.bend as Fp
import ./FloorSideMixer.bend as Rows
import ./FloorTable.bend as Ft
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraPairAny.bend as Pa
import ./PyraPairClose.bend as Any
import ./Machine.bend as M
import ./Rate.bend as R

# The best answer for pyratite over 3/4 and up to 3/2 a second, what two mixers make:
# the 4x3 with two mixers in one copy. It keeps up for every arrival pattern
# (PyraPairAny), and no print in any number of copies scores lower: the size limit is
# FloorPyratite.pyratite_size of session bend2-floor. The rivals may have small and
# large power nodes. Nothing is said about cost: a 4x3 of cost 169 is known that
# passed every test (explore/pyratite/PRINTS.md), but it isn't proved to keep up.

# What two mixers make a second: 3/2.
def top() -> R.Rate:
  R.Rate{3n, 1n}

def one() -> R.Rate:
  Ft.speed(Fp.pyratite_kind())

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.pyratite(), w, bs}

def core() -> C.Core(Rs.pyratite(), Any.chosen(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.pyratite(), Any.chosen()):
  r => {==}

# THE BEST ANSWER FOR TWO MIXERS. w: any rate that needs two mixers (over 3/4 and up to
# 3/2 pyratite a second). bs: what there is of each item a second, enough lead, sand
# and coal for w. Then one copy of the 4x3 meets the request for every arrival
# pattern, luck and timing (GenLaw.works), and nothing that does scores lower, or the
# same with fewer copies.
law two_mixers:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, top())
  for +need: {X.makers_for(w, one()) == 2n : Nat}
  X.Best(ask(w, bs), C.design_of(Any.chosen(), ask(w, bs), 1n), 1n)

def two_mixers(w, bs, want, fit, le, need):
  X.best_for(~(m => Rows.mixer_limit(m)), ~(m => Rows.mixer_least(m)), one(), {==}, Any.chosen(), top(), ask(w, bs), core(), still(), Pa.pyra_pair_any(), Fp.pyratite_size(), 1n, want, fit, le, 2n, need, {==})

# Every rate over 3/4 and up to 3/2 needs two: the ends as examples.
def at_top() -> {X.makers_for(R.Rate{3n, 1n}, one()) == 2n : Nat}:
  {==}

def just_over() -> {X.makers_for(R.Rate{76n, 99n}, one()) == 2n : Nat}:
  {==}

def its_size() -> {X.area(U.base_of(Any.chosen())) == 12n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Any.chosen())) == 174n : Nat}:
  {==}
