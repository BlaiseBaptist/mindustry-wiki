import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSideOne.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR SAND IN PULVERIZERS, with nothing left open. Written by
# explore/floor/recipes.py. sand_size: a copy that must do the work of m machines
# covers at least Rows.one_limit(m) tiles, whatever it is built of, large power
# nodes included. sand_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 1x1 with power, one item from outside.
def sand_kind() -> FF.Orb:
  FF.Orb{0n, 1n, 40n, 536870912}

def sand_single() -> Yes(X.single(Re.sand(), sand_kind())):
  {==}

def sand_even() -> Yes(O.even(sand_kind())):
  {==}

def sand_clock() -> Yes(FF.clock(sand_kind())):
  {==}

law sand_size:
  Best.Size(Re.sand(), Ta.speed(sand_kind()), m => Rows.one_limit(m))

def sand_size():
  Ta.size_ports(Re.sand(), sand_kind(), [3n, 4n, 6n, 7n, 8n, 10n, 12n], [1n], {==}, 2n, {==}, 0n, True{}, sand_single(), {==}, sand_even(), sand_clock(), {==}, {==}, Rows.one_from_1())

law sand_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.sand(), w, bs}, F.lowest(~(m => Rows.one_limit(m)), Best.makers_for(w, Ta.speed(sand_kind()))))

def sand_floor(w, bs, want):
  Best.floor(~(m => Rows.one_limit(m)), ~(m => Rows.one_least(m)), Ta.speed(sand_kind()), {==}, L.Request{Re.sand(), w, bs}, want, sand_size())
