import Base
import ../../model/BlastStart.bend as St
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R

# The 4x2 with one blast mixer of BlastAny: legal, its size and its cost.

def print() -> G.Design:
  St.p4x2(R.Rate{3n, 3n}, R.Rate{3n, 3n})

# 3/4 blast compound a second from 3/4 spore pods and 3/4 pyratite.
def ask() -> L.Request:
  L.Request{Rs.blast_compound(), R.Rate{3n, 3n}, [R.Rate{3n, 3n}, R.Rate{0n, 0n}, R.Rate{3n, 3n}]}

def is_legal() -> M.Yes(L.legal(print(), ask())):
  {==}

# With less pyratite than that it isn't.
def short() -> {L.legal(print(), L.Request{Rs.blast_compound(), R.Rate{3n, 3n}, [R.Rate{3n, 3n}, R.Rate{0n, 0n}, R.Rate{2n, 3n}]}) == False{} : Bool}:
  {==}

def tiles() -> {X.area(print()) == 8n : Nat}:
  {==}

def costs() -> {X.cost(print()) == 61n : Nat}:
  {==}
