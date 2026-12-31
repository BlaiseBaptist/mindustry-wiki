import Base
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as U
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/WeaverBest.bend as One
import ../../model/WeaverClose.bend as Pa
import ../../model/WeaverPairBest.bend as Two
import ../../model/WeaverPairClose.bend as Pb

# Phase fabric in one and in two weavers: the laws used for a request each.

# 1/2 a second, with exactly the sand and thorium for it: 5 and 2 a second.
def half() -> L.Request:
  One.ask(R.Rate{1n, 1n}, [R.Rate{5n, 0n}, R.Rate{2n, 0n}])

def half_best() -> X.Best(half(), C.design_of(Pa.chosen(), half(), 1n), 1n):
  One.one_weaver(R.Rate{1n, 1n}, [R.Rate{5n, 0n}, R.Rate{2n, 0n}], {==}, {==}, {==})

# 1 a second: 10 sand and 4 thorium a second.
def full() -> L.Request:
  Two.ask(R.Rate{1n, 0n}, [R.Rate{10n, 0n}, R.Rate{4n, 0n}])

def full_best() -> X.Best(full(), C.design_of(Pb.chosen(), full(), 1n), 1n):
  Two.two_weavers(R.Rate{1n, 0n}, [R.Rate{10n, 0n}, R.Rate{4n, 0n}], {==}, {==}, {==}, {==})

# 3/4 a second needs two weavers as well.
def middle_best() -> X.Best(Two.ask(R.Rate{3n, 3n}, [R.Rate{15n, 1n}, R.Rate{3n, 0n}]), C.design_of(Pb.chosen(), Two.ask(R.Rate{3n, 3n}, [R.Rate{15n, 1n}, R.Rate{3n, 0n}]), 1n), 1n):
  Two.two_weavers(R.Rate{3n, 3n}, [R.Rate{15n, 1n}, R.Rate{3n, 0n}], {==}, {==}, {==}, {==})

# With less sand than that the request has no fitting supply.
def short_of_sand() -> {C.fits(G.kinds_of(Rs.phase_fabric()), 0n, One.ask(R.Rate{1n, 1n}, [R.Rate{4n, 0n}, R.Rate{2n, 0n}])) == False{} : Bool}:
  {==}

# Both prints are legal for what they are asked.
def legal_one() -> M.Yes(L.legal(U.base_of(Pa.chosen()), half())):
  {==}

def legal_two() -> M.Yes(L.legal(U.base_of(Pb.chosen()), full())):
  {==}
