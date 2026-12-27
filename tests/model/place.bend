import Base
import ../../model/Game.bend as Game
import ../../model/Place.bend as P

def tile(b: Game.Block, x: Nat, y: Nat) -> Game.Tile:
  Game.Tile{b, x, y, Game.East{}, Nil{}}

def node(x: Nat, y: Nat, links: +List<Game.Link>) -> Game.Tile:
  Game.Tile{Game.Node{}, x, y, Game.East{}, links}

# The working silicon print: tests/helpers/silicon-print.mjs, variant 'good'.
def print() -> Game.Layout:
  Game.Layout{4n, 2n, [tile(Game.Smelter{}, 1n, 0n), tile(Game.Conveyor{}, 0n, 0n),
    tile(Game.Conveyor{}, 0n, 1n), tile(Game.Conveyor{}, 3n, 0n),
    node(3n, 1n, [Game.Link{1n, 0n}])]}

def print_valid() -> {P.valid(print()) == True{} : Bool}:
  {==}

def print_scores() -> {(P.w(print()), (P.h(print()), P.items(print()))) == (4n, (2n, 66n)) :
    Nat & (Nat & Nat)}:
  {==}

# The print fills its box, so the packing bound is met with equality.
def print_full() -> {P.footprint(print()) == 8n : Nat}:
  {==}

def print_packs() -> {Nat.is_le(8n, 8n) == True{} : Bool}:
  P.packing(print(), print_valid())

def print_is_normal() -> {P.normal(print()) == print() : Game.Layout}:
  {==}

# A conveyor on the smelter's upper right cell.
def overlapping() -> Game.Layout:
  Game.Layout{4n, 2n, [tile(Game.Smelter{}, 1n, 0n), tile(Game.Conveyor{}, 2n, 1n)]}

def overlap_rejected() -> {P.valid(overlapping()) == False{} : Bool}:
  {==}

def overlap_unplaceable() -> {P.placeable(overlapping()) == False{} : Bool}:
  {==}

# A list may not repeat a tile either.
def repeated_rejected() ->
    {P.valid(Game.Layout{1n, 1n, [tile(Game.Node{}, 0n, 0n), tile(Game.Node{}, 0n, 0n)]}) ==
      False{} : Bool}:
  {==}

def outside() -> Game.Layout:
  Game.Layout{4n, 2n, [tile(Game.Smelter{}, 3n, 0n)]}

def outside_rejected() -> {P.valid(outside()) == False{} : Bool}:
  {==}

# The game ignores the header here, and so does the normal form.
def outside_normal() ->
    {P.normal(outside()) == Game.Layout{2n, 2n, [tile(Game.Smelter{}, 0n, 0n)]} : Game.Layout}:
  {==}

def outside_normal_valid() -> {P.valid(P.normal(outside())) == True{} : Bool}:
  P.placeable_normal(outside(), {==})

def empty_rejected() -> {P.valid(Game.Layout{1n, 1n, Nil{}}) == False{} : Bool}:
  {==}

def header_128() -> {P.valid(Game.Layout{128n, 128n, [tile(Game.Node{}, 127n, 127n)]}) ==
    True{} : Bool}:
  {==}

def header_129() -> {P.valid(Game.Layout{129n, 1n, [tile(Game.Node{}, 0n, 0n)]}) ==
    False{} : Bool}:
  {==}

# The print moved by (5, 3) under an oversized header. Its second link aims
# left of the box; truncation would turn it into a link to the conveyor at
# the origin.
def offset() -> Game.Layout:
  Game.Layout{20n, 10n, [tile(Game.Smelter{}, 6n, 3n), tile(Game.Conveyor{}, 5n, 3n),
    tile(Game.Conveyor{}, 5n, 4n), tile(Game.Conveyor{}, 8n, 3n),
    node(8n, 4n, [Game.Link{6n, 3n}, Game.Link{0n, 0n}])]}

def offset_valid() -> {P.valid(offset()) == True{} : Bool}:
  {==}

def offset_scores() -> {(P.w(offset()), (P.h(offset()), P.items(offset()))) == (4n, (2n, 66n)) :
    Nat & (Nat & Nat)}:
  {==}

def offset_normal() -> {P.normal(offset()) == print() : Game.Layout}:
  {==}

def offset_normal_valid() -> {P.valid(P.normal(offset())) == True{} : Bool}:
  P.normal_valid(offset(), offset_valid())

# A link right of the box, to no tile, is legal and moves with the tiles.
def dead_link_kept() -> {P.normal(Game.Layout{3n, 1n, [node(1n, 0n, [Game.Link{9n, 0n}])]}) ==
    Game.Layout{1n, 1n, [node(0n, 0n, [Game.Link{8n, 0n}])]} : Game.Layout}:
  {==}
