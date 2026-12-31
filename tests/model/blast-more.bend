import Base
import ../../model/BlastPair.bend as P2
import ../../model/BlastTrio.bend as P3
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R

# The 2x6 with two blast mixers of BlastPairAny and the 6x3 with three of BlastTrioAny: legal,
# their sizes and costs.

def two() -> G.Design:
  P2.two_fed(R.Rate{3n, 1n}, R.Rate{3n, 1n})

def three() -> G.Design:
  P3.three_fed(R.Rate{9n, 3n}, R.Rate{9n, 3n})

# c: what there is of spore pods and of pyratite a second.
def ask(+w: R.Rate, +c: R.Rate) -> L.Request:
  L.Request{Rs.blast_compound(), w, [c, R.Rate{0n, 0n}, c]}

def two_legal() -> M.Yes(L.legal(two(), ask(R.Rate{3n, 1n}, R.Rate{3n, 1n}))):
  {==}

def three_legal() -> M.Yes(L.legal(three(), ask(R.Rate{9n, 3n}, R.Rate{9n, 3n}))):
  {==}

# With less than that they aren't.
def two_short() -> {L.legal(two(), ask(R.Rate{3n, 1n}, R.Rate{1n, 0n})) == False{} : Bool}:
  {==}

def three_short() -> {L.legal(three(), ask(R.Rate{9n, 3n}, R.Rate{2n, 0n})) == False{} : Bool}:
  {==}

def tiles() -> {[X.area(two()), X.area(three())] == [12n, 18n] : +List<Nat>}:
  {==}

def costs() -> {[X.cost(two()), X.cost(three())] == [117n, 172n] : +List<Nat>}:
  {==}
