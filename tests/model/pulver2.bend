import Base
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/PulvMade2.bend as Q
import ../../model/PulvNeed.bend as N
import ../../model/Rate.bend as R

# The 4x1 with two pulverizers of PulvFirst2: legal, its size and its cost.

# 3 sand a second from 3 scrap.
def ask() -> L.Request:
  L.Request{Rs.sand(), R.Rate{3n, 0n}, [R.Rate{0n, 0n}, R.Rate{3n, 0n}]}

def base() -> G.Design:
  L.supplied(Up.base_of(Q.print()), [R.Rate{3n, 0n}])

def is_legal() -> M.Yes(L.legal(base(), ask())):
  {==}

# With less scrap than that it isn't.
def short() -> {L.legal(base(), L.Request{Rs.sand(), R.Rate{3n, 0n}, [R.Rate{0n, 0n}, R.Rate{2n, 0n}]}) == False{} : Bool}:
  {==}

def tiles() -> {X.area(base()) == 4n : Nat}:
  {==}

def costs() -> {X.cost(base()) == 122n : Nat}:
  {==}

# 2 a second lies in the range where two are needed.
def in_range() -> N.More(R.Rate{2n, 0n}):
  {==}

def two_there() -> {X.makers_for(R.Rate{2n, 0n}, N.each()) == 2n : Nat}:
  N.needs_two(R.Rate{2n, 0n}, {==}, {==})
