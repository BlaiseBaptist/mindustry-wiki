import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

# Another 7x4 of 28 tiles and cost 543, for five smelters, beside FiveBelt of claude/bend2-three:
#
#     i B B P D D s     Coal comes in from the east at the sorter s, only to D.
#     1 B B 2 D D N     Sand comes in from the north at the phase conveyor's end P,
#     A A C C 3 E E     which gives it to B and D in turns. 1, 2 and 3 are unloaders
#     A A C C w E E     with no item set: 1 shares between A and B, 2 among B, C and
#                       D, 3 among C, D and E.
#
# The silicon of A and B leaves at i through 1, that of C and E through w, and D
# hands its own to s, which lets it out to the north.
#
# It keeps up in every hostile run that was tried (explore/other), but it can't
# stand in the table: s is a coal inlet and a way out for silicon at once, which
# Table.Apart, a part of Table.Good, forbids. Proved here: it is not Good, though
# its tiles, its power, its rates and its two ports are in order.

def penta() -> Tb.Print:
  Tb.Print{28n, 543n, B.Design{B.Layout{7n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{1n, 2n}]},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 3n, Game.East{}, Some{M.Coal{}}, None{}, []}]},
    [P.Inlet{6n, 3n, Game.East{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 3n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 3n, Game.West{}},
     P.Outlet{6n, 3n, Game.North{}}],
    [Game.Link{6n, 2n}]}}

# ---- Good ----
# The kernel's fuel is per def, so each check has its own.

def tiles() -> Tb.Tiles(5n, penta()):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit() -> Tb.Lit(5n, penta()):
  coal => sand => ({==}, {==})

def sound() -> Tb.Sound(penta()):
  w => c => s => e => e

def none() -> R.Rate:
  R.Rate{0n, 0n}

def at_port(g: Tb.Good(5n, penta())) -> Empty:
  match g:
    case (tiles, rest):
      match rest:
        case (lit, more):
          match more:
            case (sound, apart):
              A.false_true(apart(none(), none()))

law not_good:
  @g:Tb.Good(5n, penta()) -> Empty

def not_good():
  g => at_port(g)

law ports:
  K.TwoPorts(penta())

def ports():
  ({==}, c => s => {==})
