import Base
import ./BlockFile.bend as File
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as X

def low() -> X.Print:
  X.Print{32n, 497n, B.Design{B.Layout{8n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 1n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{0n, 2n}]}]},
    [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{7n, 1n, Game.East{}}],
    [Game.Link{5n, 3n}]}}

def top() -> X.Print:
  X.Print{32n, 548n, B.Design{B.Layout{8n, 4n, [
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{0n, 2n}, Game.Link{3n, 2n}, Game.Link{6n, 2n}]},
      B.Tile{B.Overflow{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{5n, 3n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{7n, 1n, Game.East{}}],
    [Game.Link{7n, 0n}]}}

# ---- The row checks ----

def low_tiles() -> X.Tiles(6n, low()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def low_lit() -> X.Lit(6n, low()):
  coal => sand => ({==}, {==})

def low_sound() -> X.Sound(low()):
  w => c => s => e => e

def low_apart() -> X.Apart(low()):
  coal => sand => {==}

def low_good() -> X.Good(6n, low()):
  (low_tiles(), (low_lit(), (low_sound(), low_apart())))

def top_tiles() -> X.Tiles(6n, top()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def top_lit() -> X.Lit(6n, top()):
  coal => sand => ({==}, {==})

def top_sound() -> X.Sound(top()):
  w => c => s => e => e

def top_apart() -> X.Apart(top()):
  coal => sand => {==}

def top_good() -> X.Good(6n, top()):
  (top_tiles(), (top_lit(), (top_sound(), top_apart())))
