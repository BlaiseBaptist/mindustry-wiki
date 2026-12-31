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

# THE SIZE LIMIT FOR METAGLASS IN KILNS, with nothing left open. Written by
# explore/floor/recipes.py. metaglass_size: a copy that must do the work of m machines
# covers at least Rows.two_limit(m) tiles, whatever it is built of, large power
# nodes included. metaglass_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 2x2 with power, two items from outside.
def metaglass_kind() -> FF.Orb:
  FF.Orb{1n, 1n, 30n, 536870912}

def metaglass_single() -> Yes(X.single(Re.metaglass(), metaglass_kind())):
  {==}

def metaglass_even() -> Yes(O.even(metaglass_kind())):
  {==}

def metaglass_clock() -> Yes(FF.clock(metaglass_kind())):
  {==}

law metaglass_size:
  Best.Size(Re.metaglass(), Ta.speed(metaglass_kind()), m => Rows.two_limit(m))

def metaglass_size():
  Ta.size_ports(Re.metaglass(), metaglass_kind(), [8n, 12n, 16n, 20n, 26n, 30n, 36n], [0n, 2n], {==}, 3n, {==}, 1n, True{}, metaglass_single(), {==}, metaglass_even(), metaglass_clock(), {==}, {==}, Rows.two_from_1())

law metaglass_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.metaglass(), w, bs}, F.lowest(~(m => Rows.two_limit(m)), Best.makers_for(w, Ta.speed(metaglass_kind()))))

def metaglass_floor(w, bs, want):
  Best.floor(~(m => Rows.two_limit(m)), ~(m => Rows.two_least(m)), Ta.speed(metaglass_kind()), {==}, L.Request{Re.metaglass(), w, bs}, want, metaglass_size())
