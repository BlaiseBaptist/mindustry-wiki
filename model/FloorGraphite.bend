import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSidePress.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR GRAPHITE IN PRESSES, with nothing left open. Written by
# explore/floor/recipes.py. graphite_size: a copy that must do the work of m machines
# covers at least Rows.press_limit(m) tiles, whatever it is built of, large power
# nodes included. graphite_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 2x2 without power, one item from outside.
def graphite_kind() -> FF.Orb:
  FF.Orb{0n, 1n, 90n, 1073741824}

def graphite_single() -> Yes(X.single(Re.graphite(), graphite_kind())):
  {==}

def graphite_even() -> Yes(O.even(graphite_kind())):
  {==}

def graphite_clock() -> Yes(FF.clock(graphite_kind())):
  {==}

law graphite_size:
  Best.Size(Re.graphite(), Ta.speed(graphite_kind()), m => Rows.press_limit(m))

def graphite_size():
  Ta.size_ports(Re.graphite(), graphite_kind(), [6n, 10n, 16n, 20n, 24n, 30n, 36n], [1n], {==}, 2n, {==}, 1n, False{}, graphite_single(), {==}, graphite_even(), graphite_clock(), {==}, {==}, Rows.press_from_1())

law graphite_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.graphite(), w, bs}, F.lowest(~(m => Rows.press_limit(m)), Best.makers_for(w, Ta.speed(graphite_kind()))))

def graphite_floor(w, bs, want):
  Best.floor(~(m => Rows.press_limit(m)), ~(m => Rows.press_least(m)), Ta.speed(graphite_kind()), {==}, L.Request{Re.graphite(), w, bs}, want, graphite_size())
