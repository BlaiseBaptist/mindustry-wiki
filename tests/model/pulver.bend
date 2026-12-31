import Base
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/PulvMade.bend as Q
import ../../model/Rate.bend as R

# The 3x1 with one pulverizer of PulvFirst: legal, its size and its cost.

# 3/2 sand a second from 3/2 scrap.
def ask() -> L.Request:
  L.Request{Rs.sand(), R.Rate{3n, 1n}, [R.Rate{0n, 0n}, R.Rate{3n, 1n}]}

def base() -> G.Design:
  L.supplied(Up.base_of(Q.print()), [R.Rate{3n, 1n}])

def is_legal() -> M.Yes(L.legal(base(), ask())):
  {==}

# With less scrap than that it isn't.
def short() -> {L.legal(base(), L.Request{Rs.sand(), R.Rate{3n, 1n}, [R.Rate{0n, 0n}, R.Rate{1n, 0n}]}) == False{} : Bool}:
  {==}

def tiles() -> {X.area(base()) == 3n : Nat}:
  {==}

def costs() -> {X.cost(base()) == 67n : Nat}:
  {==}
