import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

def seven() -> Tb.Print:
  Tb.Print{40n, 730n, B.Design{B.Layout{8n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 5n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 2n}, Game.Link{4n, 2n}, Game.Link{0n, 3n}, Game.Link{6n, 3n}]}]},
    [P.Inlet{3n, 4n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 4n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{7n, 2n, Game.East{}},
     P.Outlet{5n, 4n, Game.North{}},
     P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{5n, 0n}]}}

def tiles() -> Tb.Tiles(7n, seven()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(7n, seven()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(seven()):
  w => c => s => e => e

def apart() -> Tb.Apart(seven()):
  coal => sand => {==}

def good() -> Tb.Good(7n, seven()):
  (tiles(), (lit(), (sound(), apart())))

def ports() -> K.TwoPorts(seven()):
  ({==}, c => s => {==})
