import Base
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/GenBest.bend as Best
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenPour.bend as Pour
import ../../model/GenUp.bend as Up
import ../../model/GenWet.bend as Wet
import ../../model/GenWetRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# Prints whose goal is a liquid.

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

# Slag in 2x2: a melter lower left, scrap comes in at the right, slag leaves above, a node.
def slag_dry() -> G.Design:
  G.Design{G.Layout{2n, 2n, [tile(G.Factory{Rs.melter()}, 0n, 0n, Game.East{}, []), tile(G.Titanium{}, 1n, 0n, Game.West{}, []), tile(G.Node{}, 1n, 1n, Game.East{}, [Game.Link{0n, 0n}])]},
    [G.Inlet{1n, 0n, Game.East{}, 0n, R.Rate{6n, 0n}}], [], [Game.Link{1n, 1n}]}

def slag_with(pipes: +List<W.Pipes>) -> Pour.Print:
  Pour.Print{Wet.Print{Up.Print{4n, 122n, slag_dry()}, pipes, []}, P.Outlet{0n, 1n, Game.North{}}}

def pipe(k: W.Pipe, rot: Game.Rot) -> W.Pipes:
  W.Laid{k, 0n, 1n, rot, None{}}

def slag_laid() -> Pour.Laid(Rs.slag(), Rs.slag_drinks(), slag_with([pipe(W.Conduit{}, Game.North{})])):
  r => {==}

def slag_core() -> Pour.Core(Rs.slag(), Up.Print{4n, 122n, slag_dry()}, R.Rate{12n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def slag_placed() -> C.Placed(Rs.slag(), Up.Print{4n, 122n, slag_dry()}):
  r => {==}

def slag_area() -> {Pour.print_area(slag_with([pipe(W.Conduit{}, Game.North{})])) == 4n : Nat}:
  {==}

def fine(pipes: +List<W.Pipes>) -> Bool:
  Pour.drained(Pour.made(Rs.slag(), Rs.slag_drinks(), slag_with(pipes), R.Rate{12n, 0n}))

def router() -> {fine([pipe(W.Hub{}, Game.East{})]) == True{} : Bool}:
  {==}

# Pointing away from the drain, into the melter, and no pipe at all.
def sideways() -> {fine([pipe(W.Conduit{}, Game.West{})]) == False{} : Bool}:
  {==}

def inwards() -> {fine([pipe(W.Conduit{}, Game.South{})]) == False{} : Bool}:
  {==}

def nothing() -> {fine([]) == False{} : Bool}:
  {==}

# Cryofluid in 2x4: titanium below left and the node, water above left, cryofluid leaves above right.
def cryo_with(top: W.Pipe) -> Pour.Print:
  Pour.Print{Wet.Print{Up.Print{8n, 176n, G.Design{G.Layout{2n, 4n, [tile(G.Factory{Rs.cryofluid_mixer()}, 0n, 1n, Game.East{}, []), tile(G.Conveyor{}, 0n, 0n, Game.North{}, []),
      tile(G.Node{}, 1n, 0n, Game.East{}, [Game.Link{0n, 1n}])]}, [G.Inlet{0n, 0n, Game.South{}, 0n, R.Rate{1n, 1n}}], [], [Game.Link{1n, 0n}]}},
    [W.Laid{top, 0n, 3n, Game.South{}, None{}}, W.Laid{W.Conduit{}, 1n, 3n, Game.North{}, None{}}], [W.Source{0n, 3n, Game.North{}, R.Rate{12n, 0n}}]}, P.Outlet{1n, 3n, Game.North{}}}

def cryo() -> Pour.Print:
  cryo_with(W.Conduit{})

def cryo_laid() -> Pour.Laid(Rs.cryofluid(), Rs.cryofluid_drinks(), cryo()):
  r => {==}

# Water through a router: it would also run into the drain, and cryofluid into the router.
def cryo_mixed() -> {Pour.drained(Pour.made(Rs.cryofluid(), Rs.cryofluid_drinks(), cryo_with(W.Hub{}), R.Rate{12n, 0n})) == False{} : Bool}:
  {==}

def cryo_core() -> Pour.Core(Rs.cryofluid(), Pour.dry_print(cryo()), R.Rate{12n, 0n}):
  ({==}, ({==}, ({==}, {==})))

# The crafts of the melter in n ticks. The kernel can't follow 120 ticks; longer runs are in tests/gen-traces.mjs.
def melted(n: Nat, +x: G.Live) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      Nat.add(Pour.crafts(x), melted(p, G.step(x)))

def melts() -> {Nat.is_le(3n, melted(60n, G.aim(11n, L.start(G.Job{Rs.slag(), slag_dry(), M.Float{}, B.no_luck()})))) == True{} : Bool}:
  {==}

# Pour.floor is a template: the kernel checks it only where it is used, as here,
# with 8 tiles for a maker and 4 more for each other.
def room(k: Nat) -> Nat:
  Nat.add(4n, Nat.mul(k, 4n))

def room_least(m: Nat) -> Pour.Yes(Nat.is_le(room(1n), room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def limit_used(+one: R.Rate, +some: Up.positive(one), o: W.Order, want: Up.positive(L.wanted_of(W.request_of(o))),
  size: Pour.Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), one, room)) -> Pour.Floor(o, F.lowest(~room, Best.makers_for(L.wanted_of(W.request_of(o)), one))):
  Pour.floor(~room, ~room_least, one, some, o, want, size)
