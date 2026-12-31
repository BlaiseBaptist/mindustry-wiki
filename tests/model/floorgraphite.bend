import Base
import ../../model/FloorGraphite.bend as Gr
import ../../model/GenBest.bend as Best
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Re
import ../../model/Rate.bend as Rate

# What FloorGraphite.graphite_size says for requests: 10/3 graphite a second, the
# work of five presses. floorreached.bend has prints of these sizes.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def ask(+bs: +List<Rate.Rate>) -> L.Request:
  L.Request{Re.graphite(), Rate.Rate{10n, 2n}, bs}

# In one copy it needs 24 tiles or more.
def one_copy(+bs: +List<Rate.Rate>, +d: G.Design, h: L.works(ask(bs), d, 1n)) -> Yes(Nat.is_le(24n, Best.area(d))):
  Gr.graphite_size(Rate.Rate{10n, 2n}, bs, d, 1n, {==}, {==}, h)

# In two copies each needs 16.
def two_copies(+bs: +List<Rate.Rate>, +d: G.Design, h: L.works(ask(bs), d, 2n)) -> Yes(Nat.is_le(16n, Best.area(d))):
  Gr.graphite_size(Rate.Rate{10n, 2n}, bs, d, 2n, {==}, {==}, h)
