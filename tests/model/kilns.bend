import Base
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/KilnFour.bend as Fr
import ../../model/KilnPair.bend as Pair
import ../../model/KilnTrio.bend as Tr
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R

# The prints for two, three and four kilns of KilnPairAny, KilnTrioAny and KilnFourAny: legal at their full rate, and what they cost.

def rate(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# So much metaglass a second from as much lead and sand.
def ask(+n: Nat) -> L.Request:
  L.Request{Rs.metaglass(), rate(n), [rate(n), rate(0n), rate(n)]}

def two() -> M.Yes(L.legal(Pair.two_fed(rate(4n), rate(4n)), ask(4n))):
  {==}

def three() -> M.Yes(L.legal(Tr.three_fed(rate(6n), rate(6n)), ask(6n))):
  {==}

def four() -> M.Yes(L.legal(Fr.four_fed(rate(8n), rate(8n)), ask(8n))):
  {==}

def cost_sum(ts: +List<G.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{G.Tile{b, x, y, rot, item, to, links}, r}:
      Nat.add(G.cost(b), cost_sum(r))

def costs() -> {[cost_sum(G.tiles_of(Pair.two_fed(rate(4n), rate(4n)))), cost_sum(G.tiles_of(Tr.three_fed(rate(6n), rate(6n)))), cost_sum(G.tiles_of(Fr.four_fed(rate(8n), rate(8n))))] == [257n, 382n, 512n] : List<&2, Nat>}:
  {==}
