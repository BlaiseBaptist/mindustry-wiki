import Base
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/GenBest.bend as Best
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenUp.bend as Up
import ../../model/GenWet.bend as Wet
import ../../model/GenWetRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# Prints with a liquid: what GenWet.best_print needs of them besides the claim.

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

# Plastanium in 2x4. Titanium comes in below, plastanium leaves below, oil comes in above.
def plast() -> Wet.Print:
  Wet.Print{Up.Print{8n, 345n, G.Design{G.Layout{2n, 4n, [tile(G.Factory{Rs.plastanium_compressor()}, 0n, 1n, Game.East{}, []),
      tile(G.Conveyor{}, 0n, 0n, Game.North{}, []), tile(G.Conveyor{}, 1n, 0n, Game.East{}, []), tile(G.Node{}, 1n, 3n, Game.East{}, [Game.Link{0n, 1n}])]},
    [G.Inlet{0n, 0n, Game.South{}, 0n, R.Rate{2n, 0n}}], [P.Outlet{1n, 0n, Game.East{}}], [Game.Link{1n, 3n}]}},
    [W.Laid{W.Conduit{}, 0n, 3n, Game.South{}, None{}}], [W.Source{0n, 3n, Game.North{}, R.Rate{15n, 0n}}]}

def plast_laid() -> Wet.Laid(Rs.plastanium(), Rs.plastanium_drinks(), plast()):
  r => {==}

def plast_placed() -> C.Placed(Rs.plastanium(), Wet.dry_print(plast())):
  r => {==}

def plast_core() -> C.Core(Rs.plastanium(), Wet.dry_print(plast()), R.Rate{1n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def plast_area() -> {Wet.print_area(plast()) == 8n : Nat}:
  {==}

# One plastanium a second from 2 titanium and 15 oil.
def order() -> W.Order:
  W.Order{L.Request{Rs.plastanium(), R.Rate{1n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}]}, Rs.plastanium_drinks(), [R.Rate{15n, 0n}]}

# The compressor 335, the node 8, two conveyors and a conduit.
def plast_cost() -> {Wet.cost(Wet.design_of(order(), plast(), 1n)) == 346n : Nat}:
  {==}

def plast_best(claim: Up.AnyUp(Rs.plastanium(), Wet.dry_print(plast()), R.Rate{1n, 0n}), floor: Wet.Floor(order(), F.Plan{8n, 1n})) ->
    Wet.Best(order(), Wet.design_of(order(), plast(), 1n), 1n):
  Wet.best_print(plast(), R.Rate{1n, 0n}, order(), plast_core(), plast_placed(), plast_laid(), claim, 1n, {==}, {==}, ({==}, ({==}, Unit{})), {==}, F.Plan{8n, 1n}, {==}, floor)

# Graphite with water in 3x5: coal in on the left, graphite out on the right, water from above through two conduits.
def press_with(pipes: +List<W.Pipes>) -> Wet.Print:
  Wet.Print{Up.Print{15n, 287n, G.Design{G.Layout{3n, 5n, [tile(G.Factory{Rs.multi_press()}, 0n, 0n, Game.East{}, []),
      tile(G.Titanium{}, 0n, 3n, Game.South{}, []), tile(G.Conveyor{}, 2n, 3n, Game.East{}, []), tile(G.Node{}, 0n, 4n, Game.East{}, [Game.Link{1n, 1n}])]},
    [G.Inlet{0n, 3n, Game.West{}, 1n, R.Rate{6n, 0n}}], [P.Outlet{2n, 3n, Game.East{}}], [Game.Link{0n, 4n}]}},
    pipes, [W.Source{1n, 4n, Game.North{}, R.Rate{6n, 0n}}]}

def pipe(k: W.Pipe, x: Nat, y: Nat, rot: Game.Rot) -> W.Pipes:
  W.Laid{k, x, y, rot, None{}}

def press_laid() -> Wet.Laid(Rs.graphite_with_water(), Rs.graphite_with_water_drinks(), press_with([pipe(W.Conduit{}, 1n, 3n, Game.South{}), pipe(W.Conduit{}, 1n, 4n, Game.South{})])):
  r => {==}

# With other pipes on the same two tiles: is that in order?
def fine(pipes: +List<W.Pipes>) -> Bool:
  W.laid(Rs.graphite_with_water_drinks(), Wet.made(Rs.graphite_with_water(), Rs.graphite_with_water_drinks(), press_with(pipes), R.Rate{4n, 0n}))

def routers() -> {fine([pipe(W.Hub{}, 1n, 3n, Game.East{}), pipe(W.Cross{}, 1n, 4n, Game.East{})]) == True{} : Bool}:
  {==}

def bridges() -> {fine([W.Laid{W.Near{}, 1n, 4n, Game.East{}, Some{Game.Link{1n, 3n}}}, pipe(W.Near{}, 1n, 3n, Game.East{})]) == True{} : Bool}:
  {==}

# The first conduit points to the empty tile at its right, and spills.
def spills() -> {fine([pipe(W.Conduit{}, 1n, 3n, Game.South{}), pipe(W.Conduit{}, 1n, 4n, Game.East{})]) == False{} : Bool}:
  {==}

# The second conduit points up, so nothing gets to the press.
def dry() -> {fine([pipe(W.Conduit{}, 1n, 3n, Game.North{}), pipe(W.Conduit{}, 1n, 4n, Game.South{})]) == False{} : Bool}:
  {==}

# On the coal's tile.
def crowded() -> {fine([pipe(W.Conduit{}, 0n, 3n, Game.South{}), pipe(W.Conduit{}, 1n, 4n, Game.South{})]) == False{} : Bool}:
  {==}

# A second pipe on the compressor, on the node, on a belt: refused.
def also_in(p: Wet.Print, x: Nat, y: Nat) -> Bool:
  match p:
    case Wet.Print{dry, ps, ss}:
      W.laid(Rs.plastanium_drinks(), W.Wet{Up.base_of(dry), W.Laid{W.Hub{}, x, y, Game.East{}, None{}} <> ps, ss})

def also(x: Nat, y: Nat) -> Bool:
  also_in(plast(), x, y)

def on_maker() -> {also(1n, 2n) == False{} : Bool}:
  {==}

def on_node() -> {also(1n, 3n) == False{} : Bool}:
  {==}

def on_belt() -> {also(0n, 0n) == False{} : Bool}:
  {==}

# Wet.floor is a template: the kernel checks it only where it is used, as here,
# with 8 tiles for a maker and 4 more for each other.
def room(k: Nat) -> Nat:
  Nat.add(4n, Nat.mul(k, 4n))

def room_least(m: Nat) -> Wet.Yes(Nat.is_le(room(1n), room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def limit_used(+one: R.Rate, +some: Up.positive(one), o: W.Order, want: Up.positive(L.wanted_of(W.request_of(o))),
  size: Wet.Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), one, room)) -> Wet.Floor(o, F.lowest(~room, Best.makers_for(L.wanted_of(W.request_of(o)), one))):
  Wet.floor(~room, ~room_least, one, some, o, want, size)
