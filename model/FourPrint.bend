import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

def four() -> Tb.Print:
  Tb.Print{24n, 310n, B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}]}}

def tiles() -> Tb.Tiles(4n, four()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(4n, four()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(four()):
  w => c => s => e => e

def apart() -> Tb.Apart(four()):
  coal => sand => {==}

def good() -> Tb.Good(4n, four()):
  (tiles(), (lit(), (sound(), apart())))

def ports() -> K.TwoPorts(four()):
  ({==}, c => s => {==})
