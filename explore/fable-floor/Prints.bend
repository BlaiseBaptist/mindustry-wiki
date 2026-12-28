import Base
import ../../model/Game.bend as Game
import ../../model/FloorTight.bend as F
import ../../model/Arith.bend as A
import ../../model/FloorSmall.bend as S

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

# The corrected port rule (F.floor_ports, F.floor_ported): every inlet and
# outlet is a tile of the print. These are footprints of prints that ran at
# full speed in the game, measured by the coordinator (tests/fixtures/banks/
# tricks on t3/bend-laws-snapshot); each tile that moves items is drawn as a
# conveyor. The list after the runs names a coal inlet, a sand inlet and an
# outlet.

# Two smelters, 6 by 2 (k2-6x2): the least, 12 tiles.
#   A A ^ N B B      ^ outlet   N node
#   A A 2 5 B B      2 sorter, the coal inlet   5 inverted sorter, the sand inlet
def ported_two() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, [Game.Link{0n, 0n}]}]

def ported_two_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []}]

def ported_two_ports() -> +List<Game.Tile>:
  [Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []}]

def ported_two_floor() -> F.Yes(Nat.is_le(F.ports_with(2n, 3n), F.area(ported_two()))):
  F.floor_ports(ported_two(), ported_two_runs(), ported_two_ports(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def ported_two_tight() -> {F.area(ported_two()) == F.ports_with(2n, 3n) : Nat}:
  {==}

# Two smelters, 4 by 3 (k2-4x3): also 12 tiles.
#   a g B B      a armored conveyor, the sand inlet   g overflow gate, the coal inlet
#   A A B B
#   A A v N      v outlet
def ported_two_tall() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 2n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 1n, 2n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []},
    Game.Tile{Game.Node{}, 3n, 0n, Game.East{}, [Game.Link{0n, 0n}]}]

def ported_two_tall_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []}]

def ported_two_tall_ports() -> +List<Game.Tile>:
  [Game.Tile{Game.Conveyor{}, 1n, 2n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 2n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []}]

def ported_two_tall_floor() -> F.Yes(Nat.is_le(F.ports_with(2n, 3n), F.area(ported_two_tall()))):
  F.floor_ports(ported_two_tall(), ported_two_tall_runs(), ported_two_tall_ports(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def ported_two_tall_tight() -> {F.area(ported_two_tall()) == F.ports_with(2n, 3n) : Nat}:
  {==}

# Three smelters, 9 by 2 (k3-9x2): 18 tiles, 2 above the port count.
#   A A ^ N B B s C C      s sorter set to silicon, a second outlet
#   A A 2 5 B B u C C      u unloader with no item set
def ported_three() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 7n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 6n, 1n, Game.North{}, []},
    Game.Tile{Game.Node{}, 3n, 1n, Game.East{}, [Game.Link{0n, 0n}, Game.Link{7n, 0n}]}]

def ported_three_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 7n, 0n, Game.East{}, []}]

def ported_three_ports() -> +List<Game.Tile>:
  [Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []}]

def ported_three_floor() -> F.Yes(Nat.is_le(F.ports_with(3n, 3n), F.area(ported_three()))):
  F.floor_ports(ported_three(), ported_three_runs(), ported_three_ports(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def ported_three_gap() -> {F.area(ported_three()) == 2n+F.ports_with(3n, 3n) : Nat}:
  {==}

# Three smelters, 6 by 3 (k3-6x3): 18 tiles, one of them empty.
#   N ^ C C w .      w inverted sorter
#   A A C C B B
#   A A g g B B      g underflow gates, the coal and the sand inlet
def ported_three_tall() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 1n, 2n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 4n, 2n, Game.West{}, []},
    Game.Tile{Game.Node{}, 0n, 2n, Game.East{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]}]

def ported_three_tall_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []}]

def ported_three_tall_ports() -> +List<Game.Tile>:
  [Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 1n, 2n, Game.North{}, []}]

def ported_three_tall_floor() -> F.Yes(Nat.is_le(F.ports_with(3n, 3n), F.area(ported_three_tall()))):
  F.floor_ports(ported_three_tall(), ported_three_tall_runs(), ported_three_tall_ports(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def ported_three_tall_gap() -> {F.area(ported_three_tall()) == 2n+F.ports_with(3n, 3n) : Nat}:
  {==}

# Four smelters, 6 by 4 (k4-6x4): 24 tiles, 4 above the port count.
#   D D 6 g < P      P phase conveyor, the sand inlet   g overflow gate, the coal inlet
#   D D C C N v      6 inverted sorters set to silicon, the outlets
#   A A C C B B
#   A A 6 u B B      u unloader
def ported_four() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 0n, 2n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 3n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 3n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 4n, 3n, Game.West{}, []},
    Game.Tile{Game.Conveyor{}, 5n, 3n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 5n, 2n, Game.South{}, []},
    Game.Tile{Game.Node{}, 4n, 2n, Game.East{}, [Game.Link{0n, 0n}, Game.Link{0n, 2n}]}]

def ported_four_runs() -> +List<Game.Tile>:
  [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 0n, 2n, Game.East{}, []}]

def ported_four_ports() -> +List<Game.Tile>:
  [Game.Tile{Game.Conveyor{}, 3n, 3n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 5n, 3n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []}]

def ported_four_floor() -> F.Yes(Nat.is_le(F.ports_with(4n, 3n), F.area(ported_four()))):
  F.floor_ports(ported_four(), ported_four_runs(), ported_four_ports(),
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def ported_four_gap() -> {F.area(ported_four()) == 4n+F.ports_with(4n, 3n) : Nat}:
  {==}

# The 6 by 2 again with each tile turned to where its sand comes from, for
# the stronger law F.floor_ported (no load counted).
def ported_two_served() -> F.Yes(Nat.is_le(F.ported_with(2n, 3n, 0n, 0n), F.area(ported_two()))):
  F.floor_ported(ported_two(), ported_two_runs(), ported_two_ports(), 0n, 0n,
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def ported_two_served_tight() -> {F.area(ported_two()) == F.ported_with(2n, 3n, 0n, 0n) : Nat}:
  {==}

# The checked statement "two running smelters need 12 tiles", used here.
def ported_two_least() -> F.Yes(Nat.is_le(12n, F.area(ported_two()))):
  F.two_need_twelve(ported_two(),
    Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []},
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

# The 4 by 2 under the corrected port rule: its three belts are the ports.
def one_ports() -> +List<Game.Tile>:
  [Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []}]

def one_ported() -> F.Yes(Nat.is_le(F.ports_with(1n, 3n), F.area(one()))):
  F.floor_ports(one(), one_runs(), one_ports(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def one_ported_tight() -> {F.area(one()) == F.ports_with(1n, 3n) : Nat}:
  {==}

# model/FloorSmall.bend on these footprints.

# In the 4 by 2 each port touches the smelter: the empty route serves.
def one_served() -> F.Yes(S.served(one_runs(), [[]], one(),
    Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 0n, 1n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.East{}, []})):
  {==}

# A route with a step: from the tile at (0, 1) over the tile at (0, 0).
def one_route() -> F.Yes(S.path([S.At{0n, 0n}], one(), 1n, 0n, 0n, 1n)):
  {==}

# The 9 by 2 passes every argument of three_need_eighteen. It has five tiles
# that move items, so the flow fact asks nothing of it.
def ported_three_least() -> F.Yes(Nat.is_le(18n, F.area(ported_three()))):
  S.three_need_eighteen(ported_three(),
    Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 7n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []},
    [], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==},
    e => Empty.absurd(F.Yes(S.served(ported_three_runs(), [], ported_three(),
      Game.Tile{Game.Conveyor{}, 2n, 0n, Game.East{}, []},
      Game.Tile{Game.Conveyor{}, 3n, 0n, Game.South{}, []},
      Game.Tile{Game.Conveyor{}, 2n, 1n, Game.North{}, []})), A.false_true(e)))

def ported_three_exact() -> {F.area(ported_three()) == 18n : Nat}:
  {==}

# The 6 by 4 passes every argument of four_need_twenty_two: its ports stand in
# the first and last row, and it has seven tiles that move items.
def ported_four_least() -> F.Yes(Nat.is_le(22n, F.area(ported_four()))):
  S.four_need_twenty_two(ported_four(),
    Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 4n, 0n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 2n, 1n, Game.East{}, []},
    Game.Tile{Game.Smelter{}, 0n, 2n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 3n, 3n, Game.North{}, []},
    Game.Tile{Game.Conveyor{}, 5n, 3n, Game.East{}, []},
    Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []},
    [], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==},
    e => Empty.absurd(F.Yes(S.served(ported_four_runs(), [], ported_four(),
      Game.Tile{Game.Conveyor{}, 3n, 3n, Game.North{}, []},
      Game.Tile{Game.Conveyor{}, 5n, 3n, Game.East{}, []},
      Game.Tile{Game.Conveyor{}, 2n, 0n, Game.South{}, []})), A.false_true(e)))
