import Base
import ./AnySupply.bend as S
import ./FloorPhase.bend as Fp
import ./FloorSideTwo.bend as Rows
import ./FloorTable.bend as Ft
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./WeaverPairAny.bend as Pa
import ./WeaverPairClose.bend as Any
import ./Machine.bend as M
import ./Rate.bend as R

# The best answer for phase fabric over 1/2 and up to 1 a second, what two weavers make:
# the 4x3 with two weavers in one copy. It keeps up for every arrival pattern
# (WeaverPairAny), and no print in any number of copies scores lower: the size limit is
# FloorPhase.phase_fabric_size of session bend2-floor. The rivals may have small and
# large power nodes. Nothing is said about cost: a 6x2 of cost 667 is known that passed
# every test (tests/fixtures/banks/phase), but it isn't proved to keep up.

# What two weavers make a second: 1.
def top() -> R.Rate:
  R.Rate{2n, 1n}

def one() -> R.Rate:
  Ft.speed(Fp.phase_fabric_kind())

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.phase_fabric(), w, bs}

def core() -> C.Core(Rs.phase_fabric(), Any.chosen(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> C.Placed(Rs.phase_fabric(), Any.chosen()):
  r => {==}

# THE BEST ANSWER FOR TWO WEAVERS. w: any rate that needs two weavers (over 1/2 and up to
# 1 phase fabric a second). bs: what there is of each item a second, enough sand and
# thorium for w. Then one copy of the 4x3 meets the request for every arrival
# pattern, luck and timing (GenLaw.works), and nothing that does scores lower, or the
# same with fewer copies.
law two_weavers:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(ask(w, bs))
  for +le: R.Le(w, top())
  for +need: {X.makers_for(w, one()) == 2n : Nat}
  X.Best(ask(w, bs), C.design_of(Any.chosen(), ask(w, bs), 1n), 1n)

def two_weavers(w, bs, want, fit, le, need):
  X.best_for(~(m => Rows.two_limit(m)), ~(m => Rows.two_least(m)), one(), {==}, Any.chosen(), top(), ask(w, bs), core(), still(), Pa.weaver_pair_any(), Fp.phase_fabric_size(), 1n, want, fit, le, 2n, need, {==})

# Every rate over 1/2 and up to 1 needs two: the ends as examples.
def at_top() -> {X.makers_for(R.Rate{2n, 1n}, one()) == 2n : Nat}:
  {==}

def just_over() -> {X.makers_for(R.Rate{51n, 99n}, one()) == 2n : Nat}:
  {==}

def its_size() -> {X.area(U.base_of(Any.chosen())) == 12n : Nat}:
  {==}

def its_cost() -> {X.cost(U.base_of(Any.chosen())) == 674n : Nat}:
  {==}
