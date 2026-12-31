import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

def two() -> Tb.Print:
  Tb.Print{40n, 627n, B.Design{B.Layout{8n, 5n, [
      B.Tile{B.Phase{}, 0n, 0n, Game.East{}, None{}, Some{Game.Link{7n, 0n}}, []},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 1n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 4n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{5n, 0n}, Game.Link{3n, 1n}, Game.Link{6n, 2n}, Game.Link{2n, 3n}, Game.Link{4n, 3n}, Game.Link{0n, 0n}]}]},
    [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 4n, Game.North{}},
     P.Outlet{6n, 4n, Game.North{}},
     P.Outlet{4n, 0n, Game.South{}}],
    [Game.Link{0n, 4n}]}}

def tiles() -> Tb.Tiles(7n, two()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(7n, two()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(two()):
  w => c => s => e => e

def apart() -> Tb.Apart(two()):
  coal => sand => {==}

def good() -> Tb.Good(7n, two()):
  (tiles(), (lit(), (sound(), apart())))

def ports() -> K.TwoPorts(two()):
  ({==}, c => s => {==})
