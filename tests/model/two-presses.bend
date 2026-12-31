import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenUp.bend as Up
import ../../model/GenWet.bend as Wet
import ../../model/GenWetRecipes.bend as Ws
import ../../model/Ports.bend as Po
import ../../model/Rate.bend as R

# The 6x4 for two multi-presses (tests/fixtures/banks/multi/press-k2-6x4.json):
# it is legal at 22/3 graphite a second, pipes and all, and has 24 tiles and cost
# 572. Not that it keeps up.

def tile(b: G.Block, x: Nat, y: Nat, d: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, d, None{}, None{}, links}

# Coal comes in from the north through the gate between the presses. Each press has
# its own conveyor out; the liquid router between them gives both their water.
def print() -> Wet.Print:
  Wet.Print{Up.Print{24n, 566n, G.Design{G.Layout{6n, 4n, [tile(G.Factory{Ws.multi_press()}, 0n, 0n, Game.East{}, []), tile(G.Factory{Ws.multi_press()}, 3n, 1n, Game.East{}, []), tile(G.Overflow{}, 2n, 3n, Game.East{}, []),
      tile(G.Node{}, 1n, 3n, Game.East{}, [Game.Link{1n, 1n}, Game.Link{4n, 2n}]), tile(G.Conveyor{}, 0n, 3n, Game.North{}, []), tile(G.Conveyor{}, 4n, 0n, Game.South{}, [])]},
    [G.Inlet{2n, 3n, Game.North{}, 1n, R.Rate{11n, 0n}}], [Po.Outlet{0n, 3n, Game.North{}}, Po.Outlet{4n, 0n, Game.South{}}], [Game.Link{1n, 3n}]}},
    [W.Laid{W.Hub{}, 3n, 0n, Game.East{}, None{}}], [W.Source{3n, 0n, Game.South{}, R.Rate{11n, 0n}}]}

def order() -> W.Order:
  W.Order{L.Request{Ws.graphite_with_water(), R.Rate{22n, 2n}, [R.Rate{0n, 0n}, R.Rate{11n, 0n}]}, Ws.graphite_with_water_drinks(), [R.Rate{11n, 0n}]}

def design() -> W.Wet:
  Wet.design_of(order(), print(), 1n)

def laid() -> Wet.Laid(Ws.graphite_with_water(), Ws.graphite_with_water_drinks(), print()):
  r => {==}

def placed() -> C.Placed(Ws.graphite_with_water(), Wet.dry_print(print())):
  r => {==}

def core() -> C.Core(Ws.graphite_with_water(), Wet.dry_print(print()), R.Rate{22n, 2n}):
  ({==}, ({==}, ({==}, {==})))

def legal() -> {L.legal(W.dry_of(design()), W.request_of(order())) == True{} : Bool}:
  {==}

def its_area() -> {Wet.area(design()) == 24n : Nat}:
  {==}

def its_cost() -> {Wet.cost(design()) == 572n : Nat}:
  {==}
