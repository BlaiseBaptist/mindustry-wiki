import Base
import ./FloorSideSurge.bend as Rows
import ./FloorSurge.bend as Z
import ./FloorTable.bend as Ft
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Rate.bend as R
import ./SurgePairAny.bend as Any
import ./SurgePairClose.bend as Q

# The best answer for surge alloy over 4/5 and up to 8/5 a second, what two smelters make:
# the 6x4 with two smelters in one copy. It keeps up for every arrival pattern
# (SurgePairAny), and no print in any number of copies scores lower: the size limit is
# FloorSurge.surge_alloy_size of claude/bend2-floor. The rivals may have small and large
# power nodes. Nothing is said about cost: a 6x4 of cost 488 is known that passed every
# test (tests/fixtures/banks/surge/k2-6x4-cheap.json), but it isn't proved to keep up.

# What two smelters make a second: 8/5.
def top() -> R.Rate:
  R.Rate{8n, 4n}

# What one smelter makes a second: 4/5.
def one() -> R.Rate:
  Ft.speed(Z.surge_alloy_kind())

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.surge_alloy(), w, bs}

def core() -> C.Core(Rs.surge_alloy(), Q.chosen(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.surge_alloy(), Q.chosen()):
  r => {==}

# THE BEST ANSWER FOR TWO SMELTERS. w: any rate that needs two smelters (over 4/5 and up
# to 8/5 surge alloy a second). bs: what there is of each item a second, enough copper,
# lead, titanium and silicon for w. Then one copy of the 6x4 meets the request for every
# arrival pattern, luck and timing (GenLaw.works), and nothing that does scores lower, or
# the same with fewer copies.
law best_two:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, top())
  for +need: {X.makers_for(w, one()) == 2n : Nat}
  X.Best(ask(w, bs), C.design_of(Q.chosen(), ask(w, bs), 1n), 1n)

def best_two(w, bs, want, fit, le, need):
  X.best_for(~(m => Rows.surge_limit(m)), ~(m => Rows.surge_least(m)), one(), {==}, Q.chosen(), top(), ask(w, bs), core(), still(), Any.surge_pair_any(), Z.surge_alloy_size(), 1n, want, fit, le, 2n, need, {==})

# n copies of it serve n times as much.
law pairs_keep_up:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +n: Nat
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +enough: C.Shared(ask(w, bs), n, top())
  L.works(ask(w, bs), C.design_of(Q.chosen(), ask(w, bs), n), n)

def pairs_keep_up(w, bs, n, want, fit, enough):
  C.copies_work(Q.chosen(), top(), ask(w, bs), core(), still(), Any.surge_pair_any(), n, want, fit, enough)

# Every rate over 4/5 and up to 8/5 needs two: the ends as examples.
def at_top() -> {X.makers_for(R.Rate{8n, 4n}, one()) == 2n : Nat}:
  {==}

def just_over() -> {X.makers_for(R.Rate{81n, 99n}, one()) == 2n : Nat}:
  {==}

def its_size() -> {X.area(U.base_of(Q.chosen())) == 24n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Q.chosen())) == 491n : Nat}:
  {==}
