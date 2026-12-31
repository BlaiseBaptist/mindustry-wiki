import Base
import ./FloorGraphite.bend as Fg
import ./FloorSidePress.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PressFirst2.bend as Any
import ./PressMade2.bend as Q
import ./PressNeed.bend as N
import ./Rate.bend as R

# The best answer for graphite from 2/3 to 4/3 a second, what needs two presses: the
# 5x2 in one copy. It keeps up for every arrival pattern (PressFirst2), and no print
# in any number of copies scores lower (FloorGraphite). Written by pre.py from
# best2.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.graphite(), w, bs}

# ---- The best ----

def core() -> C.Core(Rs.graphite(), Q.print(), N.two()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.graphite(), Q.print()):
  r => {==}

# THE BEST ANSWER FOR TWO PRESSES. w: any rate above 2/3 and up to 4/3 graphite a
# second. bs: what there is of each item a second, enough coal for w. Then one copy
# of the 5x2 meets the request for every arrival pattern, luck and timing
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
  X.best_for(~(m => Rows.press_limit(m)), ~(m => Rows.press_least(m)), Ta.speed(Fg.graphite_kind()), {==}, Q.print(), N.two(), ask(w, bs), core(), still(), Any.two_presses(), Fg.graphite_size(),
    1n, want, fit, le, 2n, N.needs_two(w, le, more), {==})

def its_size() -> {X.area(U.base_of(Q.print())) == 10n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Q.print())) == 215n : Nat}:
  {==}
