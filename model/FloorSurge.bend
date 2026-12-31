import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSideSurge.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR SURGE ALLOY IN SMELTERS, with nothing left open. Written by
# explore/floor/recipes.py. surge_alloy_size: a copy that must do the work of m machines
# covers at least Rows.surge_limit(m) tiles, whatever it is built of, large power
# nodes included. surge_alloy_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 3x3 with power, four items from outside.
def surge_alloy_kind() -> FF.Orb:
  FF.Orb{4n, 1n, 75n, 536870912}

def surge_alloy_single() -> Yes(X.single(Re.surge_alloy(), surge_alloy_kind())):
  {==}

def surge_alloy_even() -> Yes(O.even(surge_alloy_kind())):
  {==}

def surge_alloy_clock() -> Yes(FF.clock(surge_alloy_kind())):
  {==}

law surge_alloy_size:
  Best.Size(Re.surge_alloy(), Ta.speed(surge_alloy_kind()), m => Rows.surge_limit(m))

def surge_alloy_size():
  Ta.size_ports(Re.surge_alloy(), surge_alloy_kind(), [15n, 24n, 33n, 42n, 54n], [0n, 1n, 2n, 3n], {==}, 5n, {==}, 2n, True{}, surge_alloy_single(), {==}, surge_alloy_even(), surge_alloy_clock(), {==}, {==}, Rows.surge_from_1())

law surge_alloy_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.surge_alloy(), w, bs}, F.lowest(~(m => Rows.surge_limit(m)), Best.makers_for(w, Ta.speed(surge_alloy_kind()))))

def surge_alloy_floor(w, bs, want):
  Best.floor(~(m => Rows.surge_limit(m)), ~(m => Rows.surge_least(m)), Ta.speed(surge_alloy_kind()), {==}, L.Request{Re.surge_alloy(), w, bs}, want, surge_alloy_size())
