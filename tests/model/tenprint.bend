import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Table.bend as Table

# Made by explore/check/row.py from explore/check/prints/k10-10x6.json. All that Table asks of a row but the run (Law.runs, Law.keeps).
def row() -> Table.Print:
  Table.Print{60n, 1092n, B.Design{B.Layout{10n, 6n, [
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 3n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 6n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 7n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 3n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 9n, 3n, Game.East{}, None{}, None{}, [Game.Link{6n, 3n}, Game.Link{4n, 4n}, Game.Link{4n, 1n}, Game.Link{6n, 0n}]},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{0n, 4n}, Game.Link{2n, 3n}, Game.Link{2n, 0n}]},
      B.Tile{B.Conveyor{}, 1n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 8n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{3n, 5n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{5n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{9n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{7n, 5n, Game.North{}},
     P.Outlet{1n, 0n, Game.South{}},
     P.Outlet{8n, 0n, Game.South{}}],
    [Game.Link{9n, 3n}]}}

def tiles_fit() -> Table.Tiles(10n, row()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Table.Lit(10n, row()):
  coal => sand => ({==}, {==})

def sound() -> Table.Sound(row()):
  w => c => s => e => e

def apart() -> Table.Apart(row()):
  coal => sand => {==}
