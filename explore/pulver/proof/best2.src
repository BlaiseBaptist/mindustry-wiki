import Base
import ./FloorSand.bend as Fg
import ./FloorSideOne.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PulvFirst2.bend as Any
import ./PulvMade2.bend as Q
import ./PulvNeed.bend as N
import ./Rate.bend as R

# The best answer for sand from scrap from 3/2 to 3 a second, what needs two pulverizers: the
# 4x1 in one copy. It keeps up for every arrival pattern (PulvFirst2), and no print
# in any number of copies scores lower (FloorSand). Written by
# explore/pulver/proof/pre.py from best2.src, after PressBest2 of claude/bend2-graphite.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.sand(), w, bs}

# ---- The best ----

def core() -> C.Core(Rs.sand(), Q.print(), N.two()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.sand(), Q.print()):
  r => {==}

# THE BEST ANSWER FOR TWO PULVERIZERS. w: any rate above 3/2 and up to 3 sand a
# second. bs: what there is of each item a second, enough scrap for w. Then one copy
# of the 4x1 meets the request for every arrival pattern, luck and timing
# (GenLaw.works), and nothing that does scores lower, or the same with fewer copies.
law best_two:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, N.two())
  for +more: N.More(w)
  X.Best(ask(w, bs), C.design_of(Q.print(), ask(w, bs), 1n), 1n)

def best_two(w, bs, want, fit, le, more):
  X.best_for(~(m => Rows.one_limit(m)), ~(m => Rows.one_least(m)), Ta.speed(Fg.sand_kind()), {==}, Q.print(), N.two(), ask(w, bs), core(), still(), Any.two_pulverizers(), Fg.sand_size(),
    1n, want, fit, le, 2n, N.needs_two(w, le, more), {==})

def its_size() -> {X.area(U.base_of(Q.print())) == 4n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Q.print())) == 122n : Nat}:
  {==}
