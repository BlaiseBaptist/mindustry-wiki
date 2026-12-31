import Base
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/PressMade.bend as Q
import ../../model/Rate.bend as R

# The 3x2 with one graphite press of PressFirst: legal, its size and its cost.

# 2/3 graphite a second from 4/3 coal.
def ask() -> L.Request:
  L.Request{Rs.graphite(), R.Rate{2n, 2n}, [R.Rate{0n, 0n}, R.Rate{4n, 2n}]}

def base() -> G.Design:
  L.supplied(Up.base_of(Q.print()), [R.Rate{4n, 2n}])

def is_legal() -> M.Yes(L.legal(base(), ask())):
  {==}

# With less coal than that it isn't.
def short() -> {L.legal(base(), L.Request{Rs.graphite(), R.Rate{2n, 2n}, [R.Rate{0n, 0n}, R.Rate{1n, 0n}]}) == False{} : Bool}:
  {==}

def tiles() -> {X.area(base()) == 6n : Nat}:
  {==}

def costs() -> {X.cost(base()) == 107n : Nat}:
  {==}
