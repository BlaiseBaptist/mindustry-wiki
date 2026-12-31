import Base
import ../../model/BlastChainBest.bend as Bc
import ../../model/Chain.bend as Ch
import ../../model/FloorFlood.bend as FL
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as U
import ../../model/Rate.bend as R

# Chain.bend on the recipes there are: each of these is a chain, a recipe with one machine isn't.

def silicon_from_scrap() -> Ch.Chain(Rs.silicon_from_scrap()):
  {==}

def metaglass_from_scrap() -> Ch.Chain(Rs.metaglass_from_scrap()):
  {==}

def pyratite_from_scrap() -> Ch.Chain(Rs.pyratite_from_scrap()):
  {==}

def phase_from_scrap() -> Ch.Chain(Rs.phase_from_scrap()):
  {==}

def surge_from_coal() -> Ch.Chain(Rs.surge_from_coal()):
  {==}

def blast_from_coal() -> Ch.Chain(Rs.blast_from_coal()):
  {==}

def not_one() -> {Ch.two_or_more([Rs.blast_mixer()]) == False{} : Bool}:
  {==}

# What works for a chain unfolds to a machine of every kind.
def both(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), h: L.works(Ch.ask(Rs.blast_from_coal(), w, bs), d, n)) -> Ch.Yes(Ch.kinds_in(G.toils_of(Rs.blast_from_coal()), G.tiles_of(d))):
  Ch.every_kind(Rs.blast_from_coal(), w, bs, d, n, want, h)

# The pyratite can't come from outside.
def no_pyratite(+w: R.Rate, +bs: +List<R.Rate>, +d: G.Design, legal: Ch.Yes(L.legal(d, Ch.ask(Rs.blast_from_coal(), w, bs)))) -> Ch.Yes(FL.ins_other(L.inlets(d), 5n)):
  Ch.inside(Rs.blast_from_coal(), w, bs, d, 5n, {==}, legal)

# The 4x3 of BlastChainBest.bend holds both kinds.
def holds_both() -> Ch.Yes(Ch.kinds_in(G.toils_of(Rs.blast_from_coal()), G.tiles_of(U.base_of(Bc.chain())))):
  {==}
