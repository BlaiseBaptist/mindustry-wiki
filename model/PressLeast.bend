import Base
import ./Final.bend as F
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PressBest.bend as Be
import ./PressCheap.bend as Ch
import ./PressMade.bend as Q
import ./Rate.bend as R

# The best answer for graphite up to 2/3 a second in the whole order: score, then
# copies, then total cost. Written by pre.py from least.src.


def area_is(+w: R.Rate, +bs: +List<R.Rate>) -> {6n == X.area(C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n)) : Nat}:
  Equal.sym(Nat, X.area(C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n)), 6n, X.print_area(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n))

def cost_is(+w: R.Rate, +bs: +List<R.Rate>) -> {107n == X.cost(C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n)) : Nat}:
  Equal.sym(Nat, X.cost(C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n)), 107n, X.print_cost(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n))

# THE BEST ANSWER FOR ONE PRESS, COST INCLUDED. w: any rate up to 2/3 graphite a second, not
# zero. bs: what there is of each item a second, enough coal for w. Then one copy of the 3x2
# meets the request (first part), and whatever meets it, in any number of copies, scores
# higher, or the same with more copies, or the same with as many and a total cost no lower.
law best_one_cost:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(L.Request{Rs.graphite(), w, bs})
  for +le: R.Le(w, Be.one())
  X.Best(L.Request{Rs.graphite(), w, bs}, C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n), 1n) & X.Least(L.Request{Rs.graphite(), w, bs}, C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n), 1n)

def best_one_cost(w, bs, want, fit, le):
  (Be.best_one(w, bs, want, fit, le),
    X.best_cost(L.Request{Rs.graphite(), w, bs}, C.design_of(Q.print(), L.Request{Rs.graphite(), w, bs}, 1n), 1n, {==}, (%area_is(w, bs) : X.Floor(L.Request{Rs.graphite(), w, bs}, F.Plan{_, 1n}); Be.floor(w, bs, want)),
      e => works => same => (%cost_is(w, bs) : {Nat.is_le(_, X.cost(e)) == True{} : Bool}; Ch.dearest(w, bs, want, e, works))))
