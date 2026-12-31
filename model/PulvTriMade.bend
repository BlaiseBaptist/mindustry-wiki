import Base
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Ports.bend as Po
import ./PulvClock.bend as C
import ./PulvManyPair.bend as Pa
import ./PulvTri.bend as F
import ./PyraLine.bend as Li
import ./Rate.bend as R

# The compiled 7x1 for three pulverizers, for every order of neighbours.
# Written by explore/pulver/proof/pre.py from triMade.src.

def tile(b: G.Block, x: Nat, i: Maybe<&2, Nat>, r: Game.Rot, l: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, 0n, r, i, None{}, l}

# From the west: the node, a pulverizer, an unset sorter, a pulverizer, an unloader set
# to scrap, a pulverizer, a conveyor to the south.
def print() -> Up.Print:
  Up.Print{7n, 233n, G.Design{G.Layout{7n, 1n, [tile(G.Factory{Rs.pulverizer()}, 1n, None{}, Game.East{}, []), tile(G.Factory{Rs.pulverizer()}, 3n, None{}, Game.East{}, []), tile(G.Factory{Rs.pulverizer()}, 5n, None{}, Game.East{}, []),
    tile(G.Sorter{}, 2n, None{}, Game.East{}, []), tile(G.Unloader{}, 4n, Some{1n}, Game.East{}, []), tile(G.Conveyor{}, 6n, None{}, Game.South{}, []), tile(G.Node{}, 0n, None{}, Game.East{}, [Game.Link{3n, 0n}, Game.Link{5n, 0n}])]},
    [G.Inlet{2n, 0n, Game.North{}, 1n, R.Rate{9n, 1n}}], [Po.Outlet{2n, 0n, Game.South{}}, Po.Outlet{6n, 0n, Game.South{}}], [Game.Link{0n, 0n}]}}

def dawn() -> G.State:
  G.State{F.cells(F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, F.Mill{0n, 0, 0n}, Pa.Free{True{}}, B.Sides{False{}, False{}, False{}, False{}}, F.Lift{0, True{}, 0n, 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, F.Band{Li.P0{}, M.one(), 0n}, 0n), [0n, 1n, 2n, 4n, 5n, 7n, 8n, 9n, 10n, 11n], [0n], 0n, False{}, False{}}

def trial(+n: Nat, +d: Nat) -> {G.Live{G.Plant{F.parts(M.Nominal{}, 43003360, 18790482, [], [], []), [G.Feed{Some{7n}, Game.South{}, 9n, 1n, R.per_tick(R.Rate{n, d})}], 0n}, dawn()} == Up.begin(Rs.sand(), print(), [R.Rate{n, d}], M.Nominal{}, B.Luck{Nil{}, Nil{}}) : G.Live}:
  {==}
