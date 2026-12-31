import Base
import ./BlastPairAny.bend as Pa
import ./Final.bend as F
import ./FloorBlast.bend as Fl
import ./FloorSideTwo.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Rate.bend as R

# The best answer for a request that needs two blast mixers, more than 0.75 and up to 1.5
# blast compound a second: one copy of the 2x6 (BlastPairAny.pair_any) against the size
# limit of FloorBlast.bend.

def top() -> R.Rate:
  R.Rate{3n, 1n}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.blast_compound(), w, bs}

# What one mixer makes a second, as in FloorBlast.
def per() -> R.Rate:
  Ta.speed(Fl.blast_compound_kind())

def core() -> C.Core(Rs.blast_compound(), Pa.pair(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.blast_compound(), Pa.pair()):
  r => {==}

# w: the rate that is asked for. bs: what there is of each item a second. two: w needs two mixers.
# Then one copy of the 2x6 meets the request for every arrival pattern, luck and timing
# (GenLaw.works), and nothing that does scores lower, or the same with fewer copies.
law two_mixers:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, top())
  for +two: {X.makers_for(w, per()) == 2n : Nat}
  X.Best(ask(w, bs), C.design_of(Pa.pair(), ask(w, bs), 1n), 1n)

def two_mixers(w, bs, want, fit, le, two):
  X.best_for(~(m => Rows.two_limit(m)), ~(m => Rows.two_least(m)), per(), {==}, Pa.pair(), top(), ask(w, bs), core(), still(), Pa.pair_any(), Fl.blast_compound_size(), 1n, want, fit, le, 2n, two, {==})

# 1.5 a second is such a request.
def at_full() -> {X.makers_for(top(), per()) == 2n : Nat}:
  {==}

def its_size() -> {X.area(U.base_of(Pa.pair())) == 12n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Pa.pair())) == 117n : Nat}:
  {==}
