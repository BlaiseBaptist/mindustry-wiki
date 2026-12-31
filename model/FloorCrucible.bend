import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSideCrucible.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR SILICON IN CRUCIBLES, WITHOUT HEAT, with nothing left open. Written by
# explore/floor/recipes.py. crucible_silicon_size: a copy that must do the work of m machines
# covers at least Rows.crucible_limit(m) tiles, whatever it is built of, large power
# nodes included. crucible_silicon_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 3x3 with power, three items from outside.
def crucible_silicon_kind() -> FF.Orb:
  FF.Orb{2n, 8n, 90n, 1073741824}

def crucible_silicon_single() -> Yes(X.single(Re.crucible_silicon(), crucible_silicon_kind())):
  {==}

def crucible_silicon_even() -> Yes(O.even(crucible_silicon_kind())):
  {==}

def crucible_silicon_clock() -> Yes(FF.clock(crucible_silicon_kind())):
  {==}

law crucible_silicon_size:
  Best.Size(Re.crucible_silicon(), Ta.speed(crucible_silicon_kind()), m => Rows.crucible_limit(m))

def crucible_silicon_size():
  Ta.size_ports(Re.crucible_silicon(), crucible_silicon_kind(), [12n, 24n, 33n, 42n, 54n], [0n, 1n, 3n], {==}, 4n, {==}, 2n, True{}, crucible_silicon_single(), {==}, crucible_silicon_even(), crucible_silicon_clock(), {==}, {==}, Rows.crucible_from_1())

law crucible_silicon_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.crucible_silicon(), w, bs}, F.lowest(~(m => Rows.crucible_limit(m)), Best.makers_for(w, Ta.speed(crucible_silicon_kind()))))

def crucible_silicon_floor(w, bs, want):
  Best.floor(~(m => Rows.crucible_limit(m)), ~(m => Rows.crucible_least(m)), Ta.speed(crucible_silicon_kind()), {==}, L.Request{Re.crucible_silicon(), w, bs}, want, crucible_silicon_size())
