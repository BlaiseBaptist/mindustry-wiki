import Base
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/KilnRuns.bend as Q
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R

# The 4x2 with one kiln of KilnAny: legal, its size and its cost.

def print() -> G.Design:
  Q.p4x2(2n, 0n, 2n, 0n)

# 2 metaglass a second from 2 lead and 2 sand.
def ask() -> L.Request:
  L.Request{Rs.metaglass(), R.Rate{2n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}, R.Rate{2n, 0n}]}

def is_legal() -> M.Yes(L.legal(print(), ask())):
  {==}

# With less sand than that it isn't.
def short() -> {L.legal(print(), L.Request{Rs.metaglass(), R.Rate{2n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}, R.Rate{1n, 0n}]}) == False{} : Bool}:
  {==}

def cost_sum(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{G.Tile{b, x, y, rot, item, to, links}, r}:
      Nat.add(G.cost(b), cost_sum(r))

def costs() -> {cost_sum(G.tiles_of(print())) == 131n : Nat}:
  {==}
