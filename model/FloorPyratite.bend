import Base
import ./Final.bend as F
import ./FloorFine.bend as FF
import ./FloorFlood.bend as X
import ./FloorFlow.bend as O
import ./FloorSideMixer.bend as Rows
import ./FloorTable.bend as Ta
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Re
import ./GenUp.bend as Up
import ./Rate.bend as Rate

# THE SIZE LIMIT FOR PYRATITE IN MIXERS, with nothing left open. Written by
# explore/floor/recipes.py. pyratite_size: a copy that must do the work of m machines
# covers at least Rows.mixer_limit(m) tiles, whatever it is built of, large power
# nodes included. pyratite_floor: what no answer to a request can score under, over
# all numbers of copies.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 2x2 with power, three items from outside.
def pyratite_kind() -> FF.Orb:
  FF.Orb{3n, 1n, 80n, 1073741824}

def pyratite_single() -> Yes(X.single(Re.pyratite(), pyratite_kind())):
  {==}

def pyratite_even() -> Yes(O.even(pyratite_kind())):
  {==}

def pyratite_clock() -> Yes(FF.clock(pyratite_kind())):
  {==}

law pyratite_size:
  Best.Size(Re.pyratite(), Ta.speed(pyratite_kind()), m => Rows.mixer_limit(m))

def pyratite_size():
  Ta.size_ports(Re.pyratite(), pyratite_kind(), [8n, 12n, 16n, 20n, 26n, 30n, 36n], [0n, 1n, 2n], {==}, 4n, {==}, 1n, True{}, pyratite_single(), {==}, pyratite_even(), pyratite_clock(), {==}, {==}, Rows.mixer_from_1())

law pyratite_floor:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for want: Up.positive(w)
  Best.Floor(L.Request{Re.pyratite(), w, bs}, F.lowest(~(m => Rows.mixer_limit(m)), Best.makers_for(w, Ta.speed(pyratite_kind()))))

def pyratite_floor(w, bs, want):
  Best.floor(~(m => Rows.mixer_limit(m)), ~(m => Rows.mixer_least(m)), Ta.speed(pyratite_kind()), {==}, L.Request{Re.pyratite(), w, bs}, want, pyratite_size())
