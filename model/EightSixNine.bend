import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# Eight smelters in 6x9 without an unloader: 54 tiles, cost 620. Two 6x4
# (FourPrint.bend) back to back, with armored belts in place of their phase ends:
#
#     . C C D D N
#     < C C D D >
#     A A w w B B     w  underflow gate
#     A A n n B B     n u  armored belt, up and down
#     S % w w / P     S sand, P coal: phase ends, supplied from the sides
#     E E u u F F     % / inverted sorters set to coal and to sand
#     E E w w F F
#     < G G H H >
#     N G G H H e
#
# e is a phase conveyor that does nothing. When a phase conveyor is built, the
# game links the one built just before it, if the two are in line. So S would be
# linked to P. e is built between them and isn't in line with S. Its own link
# leads to a smelter, so it works as one without a link and takes nothing.
#
# Proved here: it is placed as it says, its inlets carry what eight smelters
# use, all eight have power, and it has one coal inlet and then one sand inlet.
# That it keeps up isn't proved here.
# explore/designs/k8-6x9.json is the same print.

def eight() -> Tb.Print:
  Tb.Print{54n, 620n, B.Design{B.Layout{6n, 9n, [
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{3n, 0n}, Game.Link{0n, 2n}, Game.Link{4n, 2n}, Game.Link{0n, 5n}, Game.Link{4n, 5n}]},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 3n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 3n, 3n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, Some{Game.Link{3n, 0n}}, []},
      B.Tile{B.Inverted{}, 1n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 4n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 5n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 3n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 7n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 7n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 7n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 7n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 8n, Game.East{}, None{}, None{}, [Game.Link{0n, 2n}, Game.Link{1n, 7n}]}]},
    [P.Inlet{5n, 4n, Game.East{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{0n, 4n, Game.West{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{5n, 1n, Game.East{}},
     P.Outlet{0n, 7n, Game.West{}},
     P.Outlet{5n, 7n, Game.East{}}],
    [Game.Link{0n, 0n}]}}

# ---- Good ----
# The kernel's fuel is per def, so each check has its own.

def tiles() -> Tb.Tiles(8n, eight()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(8n, eight()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(eight()):
  w => c => s => e => e

def apart() -> Tb.Apart(eight()):
  coal => sand => {==}

law good:
  Tb.Good(8n, eight())

def good():
  (tiles(), (lit(), (sound(), apart())))

law core:
  Tb.Core(240n, 8n, eight())

def core():
  Tb.core_of(8n, eight(), good())

# ---- The ports ----

law ports:
  K.TwoPorts(eight())

def ports():
  ({==}, c => s => {==})
