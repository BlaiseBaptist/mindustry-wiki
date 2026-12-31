import Base
import ../../model/BlastChainBest.bend as Bc
import ../../model/ChainLaw.bend as Ch
import ../../model/ChainWays.bend as W
import ../../model/FloorFlood.bend as FL
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as U
import ../../model/Rate.bend as R

# The shared law for chains (ChainLaw) on blast compound with its own pyratite.

# Who serves such a request has enough blast mixers and enough pyratite mixers.
def enough(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, h: L.works(L.Request{Rs.blast_from_coal(), w, bs}, d, n)) ->
    Ch.Crewed(G.toils_of(Rs.blast_from_coal()), w, n, G.tiles_of(d)):
  Ch.crews(L.Request{Rs.blast_from_coal(), w, bs}, d, n, h)

# The recipe lists every machine that can take part.
def all_listed() -> W.Yes(W.same(W.names(W.ways(W.dry(), [5n, 1n, 4n, 13n], 14n)), W.called(G.makers_of(Rs.blast_from_coal())))):
  W.blast_from_coal_all()

# The pyratite can't come from outside.
def no_pyratite(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, legal: FL.Yes(L.legal(d, L.Request{Rs.blast_from_coal(), w, bs}))) -> FL.Yes(FL.ins_other(L.inlets(d), 5n)):
  FL.legal_other(d, L.Request{Rs.blast_from_coal(), w, bs}, 5n, legal, {==})

# The 4x3 has one of each.
def one_each() -> Ch.Yes(Nat.is_eq(Ch.crew(G.tiles_of(U.base_of(Bc.chain())), 10n), 1n) && Nat.is_eq(Ch.crew(G.tiles_of(U.base_of(Bc.chain())), 9n), 1n)):
  {==}
