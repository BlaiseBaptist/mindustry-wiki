import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# The 6x3 of 18 tiles and cost 192 for three smelters, as a print for row 3 of
# the table: it is placed as it says, its inlets carry what three smelters use,
# all three have power, and it has one coal inlet and then one sand inlet. That
# it runs is proved in ThreeAny.bend.
#
#     N O . . I .     two underflow gates take coal and sand from below
#     A A B B C C
#     A A 1 2 C C

def three() -> Tb.Print:
  Tb.Print{18n, 192n, B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}}

# ---- Good ----
# The kernel's fuel is per def, so each check has its own.

def tiles() -> Tb.Tiles(3n, three()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(3n, three()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(three()):
  w => c => s => e => e

def apart() -> Tb.Apart(three()):
  coal => sand => {==}

def good() -> Tb.Good(3n, three()):
  (tiles(), (lit(), (sound(), apart())))

def core() -> Tb.Core(90n, 3n, three()):
  Tb.core_of(3n, three(), good())

# ---- The ports ----

def ports() -> K.TwoPorts(three()):
  ({==}, c => s => {==})
