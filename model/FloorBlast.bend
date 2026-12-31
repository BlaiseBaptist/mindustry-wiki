import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSideTwo.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR BLAST COMPOUND IN MIXERS, with nothing left open. Written by
# explore/floor/recipes.py. blast_compound_size: a copy that must do the work of m machines
# covers at least Rows.two_limit(m) tiles, whatever it is built of, large power
# nodes included. blast_compound_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 2x2 with power, two items from outside.
def blast_compound_kind() -> FF.Orb:
  FF.Orb{1n, 1n, 80n, 1073741824}

def blast_compound_single() -> Yes(X.single(Re.blast_compound(), blast_compound_kind())):
  {==}

def blast_compound_even() -> Yes(O.even(blast_compound_kind())):
  {==}

def blast_compound_clock() -> Yes(FF.clock(blast_compound_kind())):
  {==}

law blast_compound_size:
  Best.Size(Re.blast_compound(), Ta.speed(blast_compound_kind()), m => Rows.two_limit(m))

def blast_compound_size():
  Ta.size_ports(Re.blast_compound(), blast_compound_kind(), [8n, 12n, 16n, 20n, 26n, 30n, 36n], [0n, 2n], {==}, 3n, {==}, 1n, True{}, blast_compound_single(), {==}, blast_compound_even(), blast_compound_clock(), {==}, {==}, Rows.two_from_1())

law blast_compound_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.blast_compound(), w, bs}, F.lowest(~(m => Rows.two_limit(m)), Best.makers_for(w, Ta.speed(blast_compound_kind()))))

def blast_compound_floor(w, bs, want):
  Best.floor(~(m => Rows.two_limit(m)), ~(m => Rows.two_least(m)), Ta.speed(blast_compound_kind()), {==}, L.Request{Re.blast_compound(), w, bs}, want, blast_compound_size())
