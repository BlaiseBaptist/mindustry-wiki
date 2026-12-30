import Base
import ../../model/Blocks.bend as B
import ../../model/Flow.bend as Flow
import ../../model/Game.bend as Game
import ../../model/LargeBest.bend as Best
import ../../model/LargeNode.bend as N
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate
import ../../model/RuleCertain3.bend as C3
import ../../model/RuleNamed.bend as Old

# ---- Ranges and links, on the site (4 tiles right of and above the layout) ----

def node(x: Nat, y: Nat, ls: +List<Game.Link>) -> B.Tile:
  B.Tile{B.Node{}, x, y, Game.East{}, None{}, None{}, ls}

def smelter(x: Nat, y: Nat) -> B.Tile:
  B.Tile{B.Smelter{}, x, y, Game.East{}, None{}, None{}, []}

# The four tiles of a large block at 0, 0 of the layout, and what else stands there.
def with_square(rest: +List<B.Tile>) -> +List<B.Tile>:
  node(4n, 4n, []) <> node(5n, 4n, []) <> node(4n, 5n, []) <> node(5n, 5n, []) <> rest

# Whether the fifth tile has power if the grid is linked to the block.
def fifth(on: +List<Bool>) -> Bool:
  match on:
    case Con{a, Con{b, Con{c, Con{d, Con{e, r}}}}}:
      e
    case o:
      False{}

def reaches(kind: N.Make, +x: Nat) -> Bool:
  fifth(N.power_of([N.Big{0n, 0n, kind, [Game.Link{x, 0n}]}], with_square([smelter(4n+x, 4n)]), [0n], []))

# From the middle of the block (1 tile in) to the edge of the smelter: less than 15.
def large_15() -> {reaches(N.Large{}, 15n) == True{} : Bool}:
  {==}

def large_16() -> {reaches(N.Large{}, 16n) == False{} : Bool}:
  {==}

def tower_40() -> {reaches(N.Tower{}, 40n) == True{} : Bool}:
  {==}

def tower_41() -> {reaches(N.Tower{}, 41n) == False{} : Bool}:
  {==}

# A small node 15 tiles away names the block; the block's range is enough for both.
def small_far(+x: Nat) -> Bool:
  fifth(N.power_of([N.Big{0n, 0n, N.Large{}, []}], with_square([node(4n+x, 4n, [Game.Link{4n, 4n}])]), [0n], []))

def mixed_15() -> {small_far(15n) == True{} : Bool}:
  {==}

def mixed_16() -> {small_far(16n) == False{} : Bool}:
  {==}

# The same four tiles as small nodes: 6 tiles and no further.
def four_small() -> {fifth(B.power(node(4n, 4n, [Game.Link{19n, 4n}]) <> node(5n, 4n, []) <> node(4n, 5n, []) <> node(5n, 5n, []) <> [smelter(19n, 4n)], [0n], [])) == False{} : Bool}:
  {==}

# No link, but it touches.
def touching() -> {fifth(N.power_of([N.Big{0n, 0n, N.Large{}, []}], with_square([smelter(6n, 5n)]), [3n], [])) == True{} : Bool}:
  {==}

# A tower has two links: with two in the print the grid's own finds no slot.
def tower_full() -> {fifth(N.power_of([N.Big{0n, 0n, N.Tower{}, [Game.Link{4n, 0n}, Game.Link{4n, 3n}]}], with_square([smelter(8n, 4n), smelter(8n, 7n)]), [0n], [])) == False{} : Bool}:
  {==}

# ---- A legal print with a large node ----

#   > S S . n n      > conveyors in, v out below, n the large node
#   > S S v n n
def wide() -> N.Wide:
  N.Wide{[N.Big{4n, 0n, N.Large{}, [Game.Link{1n, 0n}]}], B.Design{B.Layout{6n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.South{}, None{}, None{}, []},
      node(4n, 0n, []), node(5n, 0n, []), node(4n, 1n, []), node(5n, 1n, [])]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, Rate.Rate{1n, 0n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, Rate.Rate{2n, 0n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{4n, 0n}]}}

def ask() -> Rate.Request:
  Rate.Request{Rate.Rate{1n, 0n}, Rate.Rate{1n, 0n}, Rate.Rate{2n, 0n}}

def wide_legal() -> {L.legal(N.design_in(wide()), ask()) == True{} : Bool}:
  {==}

def wide_square() -> {N.squares_ok([N.Big{4n, 0n, N.Large{}, [Game.Link{1n, 0n}]}], N.tiles_in(N.design_in(wide()))) == True{} : Bool}:
  {==}

# A square that isn't all nodes is no large block.
def not_square() -> {N.squares_ok([N.Big{3n, 0n, N.Large{}, []}], N.tiles_in(N.design_in(wide()))) == False{} : Bool}:
  {==}

# Two blocks don't share a tile.
def not_twice() -> {N.squares_ok([N.Big{4n, 0n, N.Large{}, []}, N.Big{4n, 0n, N.Tower{}, []}], N.tiles_in(N.design_in(wide()))) == False{} : Bool}:
  {==}

def first_part(m: B.Plant) -> Bool:
  match m:
    case B.Plant{Con{B.Oven{on, g, f, ne}, r}, fs}:
      on
    case o:
      False{}

def lit(w: N.Wide) -> Bool:
  match w:
    case N.Wide{+bs, +d}:
      first_part(N.plant_of(bs, B.site(d), M.Nominal{}, B.no_luck()))

def wide_lit() -> {lit(wide()) == True{} : Bool}:
  {==}

# ---- The answers in numbers ----

def R1() -> Rate.Request:
  Rate.Request{Rate.Rate{3n, 1n}, Rate.Rate{3n, 1n}, Rate.Rate{3n, 0n}}

def R3() -> Rate.Request:
  Rate.Request{Rate.Rate{9n, 1n}, Rate.Rate{9n, 1n}, Rate.Rate{9n, 0n}}

def one() -> N.Best(R1(), Best.plain(Old.four_by_two(Rate.Rate{3n, 1n})), 8n, 1n):
  Best.best_one(Rate.Rate{3n, 1n}, Rate.Rate{3n, 1n}, Rate.Rate{3n, 0n}, {==}, {==}, {==}, {==})

def three(leak: Flow.NoLeak()) -> N.Best(R3(), Best.plain(C3.six_by_three(Rate.Rate{9n, 1n})), 18n, 1n):
  Best.best_6x3(leak, Rate.Rate{9n, 1n}, Rate.Rate{9n, 1n}, Rate.Rate{9n, 0n}, {==}, {==}, {==}, {==})
