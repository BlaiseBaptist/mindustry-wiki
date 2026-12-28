import Base
import ../../model/Game.bend as Game
import ../../model/FloorTight.bend as F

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

# The new block list (F.floor_shared). These are footprints: a tile drawn as
# a conveyor stands for any block that moves items (here an unloader). None
# of these has been run in the game.

# One smelter and a node, 3 by 2. Coal and sand are pushed into the smelter
# from outside and a belt outside takes the silicon.
#   A A .
#   A A n
def wide_one() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 2n, 0n, Game.East{}, []}]

def wide_one_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []}]

def wide_one_floor() -> F.Yes(Nat.is_le(F.shared_with(1n, 0n), F.area(wide_one()))):
  F.floor_shared(wide_one(), wide_one_runs(), [], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def wide_one_gap() -> {F.area(wide_one()) == 1n+F.shared_with(1n, 0n) : Nat}:
  {==}

# Two smelters, 5 by 2. Both inlets go into A; the unloader u passes coal and
# sand on to B; the node touches both.
#   A A n B B
#   A A u B B
def wide_two() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 2n, 1n, Game.East{}, []}]

def wide_two_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 3n, 0n, Game.East{}, []}]

def wide_two_inner() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 3n, 0n, Game.East{}, []}]

def wide_two_floor() -> F.Yes(Nat.is_le(F.shared_with(2n, 1n), F.area(wide_two()))):
  F.floor_shared(wide_two(), wide_two_runs(), wide_two_inner(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def wide_two_tight() -> {F.area(wide_two()) == F.shared_with(2n, 1n) : Nat}:
  {==}

# Three smelters in a chain, 8 by 2.
#   A A n B B n C C
#   A A u B B u C C
def wide_three() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 6n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 5n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Node{}, 5n, 1n, Game.East{}, []}]

def wide_three_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 6n, 0n, Game.East{}, []}]

def wide_three_inner() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 3n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 6n, 0n, Game.East{}, []}]

def wide_three_floor() -> F.Yes(Nat.is_le(F.shared_with(3n, 2n), F.area(wide_three()))):
  F.floor_shared(wide_three(), wide_three_runs(), wide_three_inner(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def wide_three_gap() -> {F.area(wide_three()) == 2n+F.shared_with(3n, 2n) : Nat}:
  {==}
