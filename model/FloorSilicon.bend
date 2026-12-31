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

# THE SIZE LIMIT FOR SILICON IN SMELTERS, with nothing left open. Written by
# explore/floor/recipes.py. silicon_size: a copy that must do the work of m machines
# covers at least Rows.two_limit(m) tiles, whatever it is built of, large power
# nodes included. silicon_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 2x2 with power, two items from outside.
def silicon_kind() -> FF.Orb:
  FF.Orb{2n, 1n, 40n, 536870912}

def silicon_single() -> Yes(X.single(Re.silicon(), silicon_kind())):
  {==}

def silicon_even() -> Yes(O.even(silicon_kind())):
  {==}

def silicon_clock() -> Yes(FF.clock(silicon_kind())):
  {==}

law silicon_size:
  Best.Size(Re.silicon(), Ta.speed(silicon_kind()), m => Rows.two_limit(m))

def silicon_size():
  Ta.size_ports(Re.silicon(), silicon_kind(), [8n, 12n, 16n, 20n, 26n, 30n, 36n], [0n, 1n], {==}, 3n, {==}, 1n, True{}, silicon_single(), {==}, silicon_even(), silicon_clock(), {==}, {==}, Rows.two_from_1())

law silicon_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.silicon(), w, bs}, F.lowest(~(m => Rows.two_limit(m)), Best.makers_for(w, Ta.speed(silicon_kind()))))

def silicon_floor(w, bs, want):
  Best.floor(~(m => Rows.two_limit(m)), ~(m => Rows.two_least(m)), Ta.speed(silicon_kind()), {==}, L.Request{Re.silicon(), w, bs}, want, silicon_size())
