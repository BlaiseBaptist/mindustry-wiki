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

# The 3x4 for one multi-press (tests/fixtures/banks/multi/press-k1-3x4.json):
# it is legal, pipes and all, and has 12 tiles and cost 288. Not that it keeps up.

def tile(b: G.Block, x: Nat, y: Nat, it: Maybe<&2, Nat>, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, it, None{}, links}

# The sorter lets coal down into the press and graphite out to the west.
def with(pipes: +List<W.Pipes>) -> Wet.Print:
  Wet.Print{Up.Print{12n, 287n, G.Design{G.Layout{3n, 4n, [tile(G.Factory{Ws.multi_press()}, 0n, 0n, None{}, []), tile(G.Sorter{}, 0n, 3n, Some{1n}, []),
      tile(G.Node{}, 1n, 3n, None{}, [Game.Link{1n, 1n}])]},
    [G.Inlet{0n, 3n, Game.North{}, 1n, R.Rate{6n, 0n}}], [Po.Outlet{0n, 3n, Game.West{}}], [Game.Link{1n, 3n}]}},
    pipes, [W.Source{2n, 3n, Game.North{}, R.Rate{6n, 0n}}]}

def pipe(x: Nat, y: Nat) -> W.Pipes:
  W.Laid{W.Conduit{}, x, y, Game.South{}, None{}}

def order() -> W.Order:
  W.Order{L.Request{Ws.graphite_with_water(), R.Rate{4n, 0n}, [R.Rate{0n, 0n}, R.Rate{6n, 0n}]}, Ws.graphite_with_water_drinks(), [R.Rate{6n, 0n}]}

def design() -> W.Wet:
  Wet.design_of(order(), with([pipe(2n, 3n)]), 1n)

def laid() -> Wet.Laid(Ws.graphite_with_water(), Ws.graphite_with_water_drinks(), with([pipe(2n, 3n)])):
  r => {==}

def placed() -> C.Placed(Ws.graphite_with_water(), Wet.dry_print(with([pipe(2n, 3n)]))):
  r => {==}

def core() -> C.Core(Ws.graphite_with_water(), Wet.dry_print(with([pipe(2n, 3n)])), R.Rate{4n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def legal() -> {L.legal(W.dry_of(design()), W.request_of(order())) == True{} : Bool}:
  {==}

def its_area() -> {Wet.area(design()) == 12n : Nat}:
  {==}

def its_cost() -> {Wet.cost(design()) == 288n : Nat}:
  {==}

# A second conduit on the sorter's tile, or on the press: refused.
def fine(pipes: +List<W.Pipes>) -> Bool:
  W.laid(Ws.graphite_with_water_drinks(), Wet.made(Ws.graphite_with_water(), Ws.graphite_with_water_drinks(), with(pipes), R.Rate{4n, 0n}))

def on_sorter() -> {fine([pipe(2n, 3n), pipe(0n, 3n)]) == False{} : Bool}:
  {==}

def on_press() -> {fine([pipe(2n, 3n), pipe(2n, 2n)]) == False{} : Bool}:
  {==}
