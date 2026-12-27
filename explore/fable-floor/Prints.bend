import Base
import ../../model/Game.bend as Game
import ../../model/Floor.bend as F

# Hand-built prints, checked against the floor. Each satisfies the arguments
# of F.floor by computation, so the floor applies to it, and its area is
# compared with the bound. That a print passes these checks does not show
# that it runs in the game: the checks are the necessary conditions only.

# One smelter, 4 by 2 (the print of model/Best.bend).
def one() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, [Game.Link{1n, 0n}]}]

def one_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []}]

def one_floor() -> F.Yes(Nat.is_le(F.floor_with(2n, 1n), F.area(one()))):
  F.floor_tap(one(), one_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def one_tight() -> {F.area(one()) == F.floor_with(2n, 1n) : Nat}:
  {==}

# Two smelters, 7 by 2. Coal and sand enter at both ends; the belt between
# the smelters takes silicon from both and points out of the bottom edge; the
# node above it touches both.
#   s . . n . . s      s, c: sand and coal inlets   o: outlet, pointing down
#   c . . o . . c      n: node
def two() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 1n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, []}]

def two_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []}]

def two_floor() -> F.Yes(Nat.is_le(F.floor_with(2n, 2n), F.area(two()))):
  F.floor_tap(two(), two_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def two_tight() -> {F.area(two()) == F.floor_with(2n, 2n) : Nat}:
  {==}
