import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/LastBoard.bend as K
import ../../model/LastBright.bend as BR
import ../../model/LastCheck.bend as V
import ../../model/LastInlets.bend as IN
import ../../model/LastShape.bend as N
import ../../model/LastStep.bend as E
import ../../model/Machine.bend as M
import ../../model/OneInlet.bend as OI
import ../../model/PortFacts.bend as PF
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate
import ../../model/SharedSize.bend as S
import ../../model/TapGiven.bend as TG

# One print of 2 x 11 with four smelters, its tiles in no special order (d0 of last.bend): what the laws of
# LastColumns.bend ask of it, and what they read off its six free tiles.

def tiles() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 9n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 0n, 0n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 1n, 8n, Game.South{}, None{}, Some{Game.Link{0n, 8n}}, []},
    B.Tile{B.Node{}, 0n, 5n, Game.South{}, None{}, None{}, [Game.Link{0n, 9n}, Game.Link{0n, 6n}, Game.Link{0n, 3n}, Game.Link{0n, 0n}]},
    B.Tile{B.Smelter{}, 0n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 0n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 1n, 2n, Game.South{}, None{}, Some{Game.Link{1n, 8n}}, []},
    B.Tile{B.Smelter{}, 0n, 6n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 0n, 8n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 1n, 5n, Game.South{}, None{}, None{}, []}]

def ins(+a: Rate.Rate, +b: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{1n, 2n, Game.East{}, M.Sand{}, a}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, b}]

def outs() -> +List<P.Outlet>:
  [P.Outlet{0n, 8n, Game.West{}}]

def print(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{2n, 11n, tiles()}, ins(a, b), outs(), [Game.Link{0n, 5n}]}

def view(+ports: +List<P.Inlet>) -> +List<V.View>:
  E.view(N.env(N.CSwap{}, tiles(), ports, outs()))

def listed(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(S.listed(S.left_22(), S.drawing_of(print(a, b)))):
  {==}

def area(+a: Rate.Rate, +b: Rate.Rate) -> {PF.area(print(a, b)) == 22n : Nat}:
  {==}

def shaped() -> N.Shaped(N.CSwap{}, tiles()):
  ({==}, {==})

def single(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(OI.single(print(a, b))):
  {==}

def no_tap(+a: Rate.Rate, +b: Rate.Rate) -> {TG.tapped(print(a, b)) == False{} : Bool}:
  {==}

# Six tiles are free, and what the trees ask of them holds.
def six(+a: Rate.Rate, +b: Rate.Rate) -> {List.length(&2, V.View, view(ins(a, b))) == 6n : Nat}:
  {==}

def good(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(V.good(N.foot(N.CSwap{}), BR.lamps(N.CSwap{}), view(ins(a, b)))):
  {==}

def one_coal(+a: Rate.Rate, +b: Rate.Rate) -> {V.inlets(view(ins(a, b)), K.Coal{}) == 1n : Nat}:
  {==}

# With a second inlet for coal it is no longer good: the count is of the inlets, not of the items.
def two_coal(+a: Rate.Rate, +b: Rate.Rate) -> {V.inlets(view(P.Inlet{0n, 2n, Game.West{}, M.Coal{}, a} <> ins(a, b)), K.Coal{}) == 2n : Nat}:
  {==}

def not_good(+a: Rate.Rate, +b: Rate.Rate) -> {V.good(N.foot(N.CSwap{}), BR.lamps(N.CSwap{}), view(P.Inlet{0n, 2n, Game.West{}, M.Coal{}, a} <> ins(a, b))) == False{} : Bool}:
  {==}

# The inlet for coal, wherever it stands in the list.
def the_coal(+a: Rate.Rate, +b: Rate.Rate) -> {IN.pick(ins(a, b), M.Coal{}) == Some{P.Inlet{1n, 8n, Game.East{}, M.Coal{}, b}} : Maybe<&2, P.Inlet>}:
  {==}
