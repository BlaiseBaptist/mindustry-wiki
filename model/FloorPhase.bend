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

# THE SIZE LIMIT FOR PHASE FABRIC IN WEAVERS, with nothing left open. Written by
# explore/floor/recipes.py. phase_fabric_size: a copy that must do the work of m machines
# covers at least Rows.two_limit(m) tiles, whatever it is built of, large power
# nodes included. phase_fabric_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 2x2 with power, two items from outside.
def phase_fabric_kind() -> FF.Orb:
  FF.Orb{2n, 1n, 120n, 1073741824}

def phase_fabric_single() -> Yes(X.single(Re.phase_fabric(), phase_fabric_kind())):
  {==}

def phase_fabric_even() -> Yes(O.even(phase_fabric_kind())):
  {==}

def phase_fabric_clock() -> Yes(FF.clock(phase_fabric_kind())):
  {==}

law phase_fabric_size:
  Best.Size(Re.phase_fabric(), Ta.speed(phase_fabric_kind()), m => Rows.two_limit(m))

def phase_fabric_size():
  Ta.size_ports(Re.phase_fabric(), phase_fabric_kind(), [8n, 12n, 16n, 20n, 26n, 30n, 36n], [0n, 1n], {==}, 3n, {==}, 1n, True{}, phase_fabric_single(), {==}, phase_fabric_even(), phase_fabric_clock(), {==}, {==}, Rows.two_from_1())

law phase_fabric_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.phase_fabric(), w, bs}, F.lowest(~(m => Rows.two_limit(m)), Best.makers_for(w, Ta.speed(phase_fabric_kind()))))

def phase_fabric_floor(w, bs, want):
  Best.floor(~(m => Rows.two_limit(m)), ~(m => Rows.two_least(m)), Ta.speed(phase_fabric_kind()), {==}, L.Request{Re.phase_fabric(), w, bs}, want, phase_fabric_size())
