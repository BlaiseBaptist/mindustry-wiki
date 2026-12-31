import Base
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as K
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/PulvManyMade.bend as Md
import ../../model/PulvManyUse.bend as U
import ../../model/Rate.bend as R

# How a session uses PulvManyUse: the 4x2 for four pulverizers.

# 6 sand a second from 6 scrap: one copy, 8 tiles.
def six() -> L.Request:
  L.Request{Rs.sand(), R.Rate{6n, 0n}, [R.Rate{0n, 0n}, R.Rate{6n, 0n}]}

def six_one() -> L.works(six(), K.design_of(Md.print(), six(), 1n), 1n):
  U.copies_of_four(R.Rate{6n, 0n}, [R.Rate{0n, 0n}, R.Rate{6n, 0n}], 1n, {==}, {==}, {==})

# 10 a second: two copies, with 5 each.
def ten() -> L.Request:
  L.Request{Rs.sand(), R.Rate{10n, 0n}, [R.Rate{0n, 0n}, R.Rate{10n, 0n}]}

def ten_two() -> L.works(ten(), K.design_of(Md.print(), ten(), 2n), 2n):
  U.copies_of_four(R.Rate{10n, 0n}, [R.Rate{0n, 0n}, R.Rate{10n, 0n}], 2n, {==}, {==}, {==})

def ten_size() -> {X.area(K.design_of(Md.print(), ten(), 2n)) == 8n : Nat}:
  {==}
