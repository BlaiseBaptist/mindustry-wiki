import Base
import ./BlockFile.bend as Msch
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M

# The bytes of the calculator's silicon files, and that BlockFile.encode writes
# them for the prints of RuleNamed and RuleCertain3.
#
# gen/prints/silicon.json holds these bytes; tests/prints.test.mjs compares.
#
# The file of the 6x4 says of its two phase conveyors that they are linked to a
# tile 1000 to the right and 1000 up. That is never a valid link, and keeps the
# game from linking them to the next phase conveyor a player builds in line
# with them. pasted_6x4: a paste of the file builds them without a link.
#
# The laws take no argument, on purpose: the kernel shares the work of a term
# only when nothing is in scope. With the rate in scope it runs out of fuel.

# ---- The bytes ----

def bytes_4x2() -> +List<U32>:
  [109, 115, 99, 104, 1, 120, 1, 1, 34, 1, 221, 254, 0, 4, 0, 2, 0, 17, 0, 15, 115, 105, 108, 105,
   99, 111, 110, 45, 115, 109, 101, 108, 116, 101, 114, 0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101, 0,
   8, 99, 111, 110, 118, 101, 121, 111, 114, 0, 17, 116, 105, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118,
   101, 121, 111, 114, 0, 16, 97, 114, 109, 111, 114, 101, 100, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 19,
   112, 108, 97, 115, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 8, 106, 117, 110,
   99, 116, 105, 111, 110, 0, 15, 98, 114, 105, 100, 103, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 14,
   112, 104, 97, 115, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 6, 115, 111, 114, 116, 101, 114, 0, 15,
   105, 110, 118, 101, 114, 116, 101, 100, 45, 115, 111, 114, 116, 101, 114, 0, 6, 114, 111, 117, 116, 101, 114, 0,
   11, 100, 105, 115, 116, 114, 105, 98, 117, 116, 111, 114, 0, 13, 111, 118, 101, 114, 102, 108, 111, 119, 45, 103,
   97, 116, 101, 0, 14, 117, 110, 100, 101, 114, 102, 108, 111, 119, 45, 103, 97, 116, 101, 0, 8, 117, 110, 108,
   111, 97, 100, 101, 114, 0, 11, 109, 97, 115, 115, 45, 100, 114, 105, 118, 101, 114, 0, 0, 0, 5, 0, 0,
   1, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 1, 0, 0, 2, 0, 3, 0, 0,
   0, 0, 1, 0, 3, 0, 1, 8, 1, 255, 254, 255, 255, 0, 74, 222, 90, 8]

def bytes_2x6() -> +List<U32>:
  [109, 115, 99, 104, 1, 120, 1, 1, 47, 1, 208, 254, 0, 2, 0, 6, 0, 17, 0, 15, 115, 105, 108, 105,
   99, 111, 110, 45, 115, 109, 101, 108, 116, 101, 114, 0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101, 0,
   8, 99, 111, 110, 118, 101, 121, 111, 114, 0, 17, 116, 105, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118,
   101, 121, 111, 114, 0, 16, 97, 114, 109, 111, 114, 101, 100, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 19,
   112, 108, 97, 115, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 8, 106, 117, 110,
   99, 116, 105, 111, 110, 0, 15, 98, 114, 105, 100, 103, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 14,
   112, 104, 97, 115, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 6, 115, 111, 114, 116, 101, 114, 0, 15,
   105, 110, 118, 101, 114, 116, 101, 100, 45, 115, 111, 114, 116, 101, 114, 0, 6, 114, 111, 117, 116, 101, 114, 0,
   11, 100, 105, 115, 116, 114, 105, 98, 117, 116, 111, 114, 0, 13, 111, 118, 101, 114, 102, 108, 111, 119, 45, 103,
   97, 116, 101, 0, 14, 117, 110, 100, 101, 114, 102, 108, 111, 119, 45, 103, 97, 116, 101, 0, 8, 117, 110, 108,
   111, 97, 100, 101, 114, 0, 11, 109, 97, 115, 115, 45, 100, 114, 105, 118, 101, 114, 0, 0, 0, 6, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 9, 0, 0, 0, 2, 5, 0, 0, 4, 0, 2, 0,
   1, 0, 2, 0, 0, 10, 0, 0, 0, 3, 5, 0, 0, 4, 0, 1, 0, 1, 0, 3, 8, 1, 255, 255,
   255, 253, 0, 175, 146, 90, 50]

def bytes_6x3() -> +List<U32>:
  [109, 115, 99, 104, 1, 120, 1, 1, 59, 1, 196, 254, 0, 6, 0, 3, 0, 17, 0, 15, 115, 105, 108, 105,
   99, 111, 110, 45, 115, 109, 101, 108, 116, 101, 114, 0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101, 0,
   8, 99, 111, 110, 118, 101, 121, 111, 114, 0, 17, 116, 105, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118,
   101, 121, 111, 114, 0, 16, 97, 114, 109, 111, 114, 101, 100, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 19,
   112, 108, 97, 115, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 8, 106, 117, 110,
   99, 116, 105, 111, 110, 0, 15, 98, 114, 105, 100, 103, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 14,
   112, 104, 97, 115, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 6, 115, 111, 114, 116, 101, 114, 0, 15,
   105, 110, 118, 101, 114, 116, 101, 100, 45, 115, 111, 114, 116, 101, 114, 0, 6, 114, 111, 117, 116, 101, 114, 0,
   11, 100, 105, 115, 116, 114, 105, 98, 117, 116, 111, 114, 0, 13, 111, 118, 101, 114, 102, 108, 111, 119, 45, 103,
   97, 116, 101, 0, 14, 117, 110, 100, 101, 114, 102, 108, 111, 119, 45, 103, 97, 116, 101, 0, 8, 117, 110, 108,
   111, 97, 100, 101, 114, 0, 11, 109, 97, 115, 115, 45, 100, 114, 105, 118, 101, 114, 0, 0, 0, 8, 0, 0,
   0, 0, 0, 0, 0, 14, 0, 2, 0, 0, 0, 0, 14, 0, 3, 0, 0, 0, 0, 0, 0, 4, 0, 0,
   0, 0, 0, 0, 2, 0, 1, 0, 0, 1, 0, 0, 0, 2, 8, 2, 0, 4, 255, 254, 0, 2, 255, 255,
   0, 3, 0, 1, 0, 2, 0, 1, 10, 0, 4, 0, 2, 0, 0, 249, 85, 90, 71]

def bytes_6x4() -> +List<U32>:
  [109, 115, 99, 104, 1, 120, 1, 1, 100, 1, 155, 254, 0, 6, 0, 4, 0, 17, 0, 15, 115, 105, 108, 105,
   99, 111, 110, 45, 115, 109, 101, 108, 116, 101, 114, 0, 10, 112, 111, 119, 101, 114, 45, 110, 111, 100, 101, 0,
   8, 99, 111, 110, 118, 101, 121, 111, 114, 0, 17, 116, 105, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118,
   101, 121, 111, 114, 0, 16, 97, 114, 109, 111, 114, 101, 100, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 19,
   112, 108, 97, 115, 116, 97, 110, 105, 117, 109, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 8, 106, 117, 110,
   99, 116, 105, 111, 110, 0, 15, 98, 114, 105, 100, 103, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 14,
   112, 104, 97, 115, 101, 45, 99, 111, 110, 118, 101, 121, 111, 114, 0, 6, 115, 111, 114, 116, 101, 114, 0, 15,
   105, 110, 118, 101, 114, 116, 101, 100, 45, 115, 111, 114, 116, 101, 114, 0, 6, 114, 111, 117, 116, 101, 114, 0,
   11, 100, 105, 115, 116, 114, 105, 98, 117, 116, 111, 114, 0, 13, 111, 118, 101, 114, 102, 108, 111, 119, 45, 103,
   97, 116, 101, 0, 14, 117, 110, 100, 101, 114, 102, 108, 111, 119, 45, 103, 97, 116, 101, 0, 8, 117, 110, 108,
   111, 97, 100, 101, 114, 0, 11, 109, 97, 115, 115, 45, 100, 114, 105, 118, 101, 114, 0, 0, 0, 11, 0, 0,
   0, 0, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 3, 0, 2,
   0, 0, 8, 0, 2, 0, 0, 7, 0, 0, 3, 232, 0, 0, 3, 232, 0, 8, 0, 3, 0, 0, 7, 0,
   0, 3, 232, 0, 0, 3, 232, 0, 14, 0, 2, 0, 1, 0, 0, 14, 0, 3, 0, 1, 0, 0, 3, 0,
   0, 0, 2, 0, 2, 3, 0, 5, 0, 2, 0, 0, 1, 0, 0, 0, 3, 8, 3, 0, 0, 255, 253, 0,
   4, 255, 253, 0, 3, 255, 255, 0, 133, 85, 96, 25]

# ---- The layouts ----

def layout_4x2() -> B.Layout:
  B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]}

def layout_2x6() -> B.Layout:
  B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]}

def layout_6x3() -> B.Layout:
  B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]}

# As the file stores it.
def layout_6x4() -> B.Layout:
  B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{1002n, 1000n}}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, Some{Game.Link{1003n, 1000n}}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]}

# As it is built.
def built_6x4() -> B.Layout:
  B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]}

# ---- What the writer makes of them ----

law encoded_4x2:
  {Msch.encode(layout_4x2()) == bytes_4x2() : +List<U32>}

def encoded_4x2():
  {==}

law encoded_2x6:
  {Msch.encode(layout_2x6()) == bytes_2x6() : +List<U32>}

def encoded_2x6():
  {==}

law encoded_6x3:
  {Msch.encode(layout_6x3()) == bytes_6x3() : +List<U32>}

def encoded_6x3():
  {==}

law encoded_6x4:
  {Msch.encode(layout_6x4()) == bytes_6x4() : +List<U32>}

def encoded_6x4():
  {==}

# ---- What a paste of the 6x4 builds ----

law pasted_6x4:
  {Pl.built(layout_6x4()) == built_6x4() : B.Layout}

def pasted_6x4():
  {==}
