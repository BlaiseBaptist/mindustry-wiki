import Base
import ../../model/Game.bend as Game
import ../../model/Floor.bend as F

# Prints checked against the floor. Each satisfies the arguments of F.floor
# by computation, so the floor applies to it, and its area is compared with
# the bound. That a print passes these checks does not show that it runs in
# the game: the arguments are necessary conditions only. REPORT.md says which
# of these prints are known to run.

# One smelter, 4 by 2 (the print of model/Best.bend).
def one() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, [Game.Link{1n, 0n}]}]

def one_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []}]

def one_floor() -> F.Yes(Nat.is_le(F.floor_with(1n, 1n), F.area(one()))):
  F.floor(one(), one_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def one_tight() -> {F.area(one()) == F.floor_with(1n, 1n) : Nat}:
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

def two_floor() -> F.Yes(Nat.is_le(F.floor_with(1n, 2n), F.area(two()))):
  F.floor(two(), two_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def two_tight() -> {F.area(two()) == F.floor_with(1n, 2n) : Nat}:
  {==}

# Three smelters, 7 by 3, found by fill_search.py. It meets every argument
# of the floor with no tile to spare, so the counting cannot give more than
# 21 for k = 3. It is not a working print: the coal belt of A runs under C,
# and C hands it silicon.
#   v ^ C C < v n      y = 2
#   A A C C B B <      y = 1
#   A A < ^ B B >      y = 0
def three() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 2n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 4n, 2n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 5n, 2n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 1n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 1n, 2n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 6n, 2n, Game.East{},
      [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{2n, 1n}]}]

def three_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []}]

def three_floor() -> F.Yes(Nat.is_le(F.floor_with(1n, 3n), F.area(three()))):
  F.floor(three(), three_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def three_tight() -> {F.area(three()) == F.floor_with(1n, 3n) : Nat}:
  {==}

# Three smelters, 11 by 2: the 7 by 2 and the 4 by 2 side by side. No belt
# passes a smelter it does not feed or drain.
#   s . . n . . s s . . n
#   c . . o . . c c . . o
def three_wide() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 8n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 1n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 7n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 7n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 10n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, []},
    Game.Tile{Game.Node{}, 10n, 1n, Game.East{}, []}]

def three_wide_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 8n, 0n, Game.East{}, []}]

def three_wide_floor() -> F.Yes(Nat.is_le(F.floor_with(1n, 3n), F.area(three_wide()))):
  F.floor(three_wide(), three_wide_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def three_wide_gap() -> {F.area(three_wide()) == 1n+F.floor_with(1n, 3n) : Nat}:
  {==}

# Four smelters, 14 by 2: the 7 by 2 twice.
#   s . . n . . s s . . n . . s
#   c . . o . . c c . . o . . c
def four() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 8n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 11n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 1n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 7n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 7n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 13n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 13n, 1n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 10n, 0n, Game.South{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, []},
    Game.Tile{Game.Node{}, 10n, 1n, Game.East{}, []}]

def four_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 1n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 8n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 11n, 0n, Game.East{}, []}]

def four_floor() -> F.Yes(Nat.is_le(F.floor_with(1n, 4n), F.area(four()))):
  F.floor(four(), four_runs(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def four_gap() -> {F.area(four()) == 1n+F.floor_with(1n, 4n) : Nat}:
  {==}
