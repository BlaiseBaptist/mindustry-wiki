import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# A print with two kinds of maker: a pulverizer makes the sand of a kiln (3x3,
# from session chains). Scrap comes in above, lead below, metaglass leaves above.

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

def glass() -> G.Design:
  G.Design{G.Layout{3n, 3n, [tile(G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 0n, 0n, Game.East{}, []),
      tile(G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 2n, 1n, Game.East{}, []), tile(G.Conveyor{}, 2n, 2n, Game.South{}, []),
      tile(G.Armored{}, 2n, 0n, Game.West{}, []), tile(G.Conveyor{}, 0n, 2n, Game.North{}, []),
      tile(G.Node{}, 1n, 2n, Game.East{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}])]},
    [G.Inlet{2n, 2n, Game.North{}, 3n, R.Rate{3n, 1n}}, G.Inlet{2n, 0n, Game.South{}, 0n, R.Rate{3n, 1n}}], [P.Outlet{0n, 2n, Game.North{}}], [Game.Link{1n, 2n}]}

# 1.5 metaglass a second, what one pulverizer has sand for.
def ask(sand: R.Rate) -> L.Request:
  L.Request{Rs.metaglass_from_scrap(), R.Rate{3n, 1n}, [R.Rate{3n, 1n}, R.Rate{0n, 0n}, sand, R.Rate{3n, 1n}]}

# The sand is made inside, so none has to be there.
def glass_legal() -> M.Yes(L.legal(glass(), ask(R.Rate{0n, 0n}))):
  {==}

# An inlet can't bring sand.
def no_sand() -> {L.is_input(Rs.metaglass_from_scrap(), 2n) == False{} : Bool}:
  {==}

# GenCopies takes such prints as they are.
def print() -> Up.Print:
  Up.Print{9n, 0n, glass()}

def print_core() -> C.Core(Rs.metaglass_from_scrap(), print(), R.Rate{3n, 1n}):
  ({==}, ({==}, ({==}, {==})))

def print_placed() -> C.Placed(Rs.metaglass_from_scrap(), print()):
  r => {==}

# What is asked under Float: the pulverizers' work, 40 ticks for each metaglass.
def glass_asks(+w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +x: G.Live, +y: G.Live, a: L.sure_from(~G.report, R.per_tick(w), n, gs, x),
  b: L.sure_from(~(z => L.work(z)), R.per_tick(L.times(R.Rate{40n, 0n}, w)), n, gs, G.aim(15n, y))) -> L.Steady(Rs.metaglass_from_scrap(), w, n, gs, x, y):
  (a, (b, Unit{}))
