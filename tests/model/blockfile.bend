import Base
import ../../model/BlockFile.bend as F
import ../../model/Blocks.bend as B
import ../../model/Bytes.bend as Y
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Schematic.bend as S

def plain(b: B.Block, x: Nat, y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}}

# Every block once, each with the setting it can have.
def all() -> B.Layout:
  B.Layout{12n, 8n, [plain(B.Smelter{}, 0n, 0n), B.Tile{B.Node{}, 2n, 0n, Game.West{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{5n, 5n}]},
    B.Tile{B.Conveyor{}, 3n, 0n, Game.North{}, None{}, None{}, Nil{}}, plain(B.Titanium{}, 4n, 0n), plain(B.Armored{}, 5n, 0n),
    plain(B.Plastanium{}, 6n, 0n), plain(B.Junction{}, 7n, 0n),
    B.Tile{B.Bridge{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 3n}}, Nil{}}, plain(B.Bridge{}, 8n, 3n),
    B.Tile{B.Phase{}, 11n, 0n, Game.South{}, None{}, Some{Game.Link{0n, 0n}}, Nil{}},
    B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Coal{}}, None{}, Nil{}},
    B.Tile{B.Inverted{}, 1n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, Nil{}},
    plain(B.Router{}, 2n, 2n), plain(B.Distributor{}, 3n, 2n), plain(B.Overflow{}, 5n, 2n), plain(B.Underflow{}, 6n, 2n),
    B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, Some{M.Sand{}}, None{}, Nil{}},
    B.Tile{B.Driver{}, 0n, 5n, Game.East{}, None{}, Some{Game.Link{10n, 6n}}, Nil{}}, plain(B.Driver{}, 9n, 5n)]}

def in_range() -> F.Yes(F.in_range(all())):
  {==}

# Through the law.
def law_applies() -> {F.decode(F.encode(all())) == Some{all()} : F.Print()}:
  F.round(all(), {==})

# Computed in full, not through the law.
def computed() -> {F.read_sheet(False{}, F.write_sheet(F.lift(all()))) == Some{F.lift(all())} : Maybe<&2, F.Sheet>}:
  {==}

# A layout that says what no file can is out of range.
def bad(t: B.Tile) -> Bool:
  Bool.not(F.in_range(B.Layout{1n, 1n, [t]}))

def void_out() -> F.Yes(bad(plain(B.Void{}, 0n, 0n))):
  {==}

def set_belt_out() -> F.Yes(bad(B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, Some{M.Coal{}}, None{}, Nil{}})):
  {==}

def aimed_sorter_out() -> F.Yes(bad(B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, None{}, Some{Game.Link{1n, 1n}}, Nil{}})):
  {==}

# {0:{coal:7}}
def renamed() -> +List<U32>:
  [123, 48, 58, 123, 99, 111, 97, 108, 58, 55, 125, 125]

def by_tag() -> {F.meaning(F.ids_of(renamed()), 7n) == F.Means{M.Coal{}} : F.Meant}:
  {==}

def not_in_tag() -> {F.meaning(F.ids_of(renamed()), 5n) == F.Null{} : F.Meant}:
  {==}

def nothing() -> {F.decode(Nil{}) == None{} : F.Print()}:
  {==}
