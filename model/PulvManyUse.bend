import Base
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenCopies.bend as K
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./PulvManyFirst.bend as Fi
import ./PulvManyMade.bend as Md
import ./Rate.bend as R

# The 4x2 for four pulverizers, in any number of copies. Written by
# explore/pulver/many/proof/pre.py from ManyUse.src.

# What four pulverizers make a second: 6.
def top() -> R.Rate:
  R.Rate{12n, 1n}

def ask(+w: R.Rate, +bs: +List<R.Rate>) -> L.Request:
  L.Request{Rs.sand(), w, bs}

def core() -> K.Core(Rs.sand(), Md.print(), top()):
  ({==}, ({==}, ({==}, {==})))

def still() -> K.Placed(Rs.sand(), Md.print()):
  r => {==}

# w: any rate above zero that n copies can make, 6 a second each. bs: what there is
# of each item a second, enough scrap for w. Then n copies of the 4x2 meet the
# request for every arrival pattern, luck and timing (GenLaw.works).
law copies_of_four:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +n: Nat
  for +want: Up.positive(w)
  for +fit: K.Fits(ask(w, bs))
  for +enough: R.Le(w, R.scale(n, top()))
  L.works(ask(w, bs), K.design_of(Md.print(), ask(w, bs), n), n)

def copies_of_four(w, bs, n, want, fit, enough):
  K.copies_work(Md.print(), top(), ask(w, bs), core(), still(), Fi.four_pulverizers(), n, want, fit, enough)

def its_size() -> {X.area(Up.base_of(Md.print())) == 8n : Nat}:
  {==}

def its_cost() -> {X.cost(Up.base_of(Md.print())) == 242n : Nat}:
  {==}
