import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/LastAnyBuild.bend as X
import ../../model/Machine.bend as M

def at(b: B.Block, x: Nat) -> B.Tile:
  B.Tile{b, x, 0n, Game.East{}, None{}, None{}, Nil{}}

def far(+x: Nat, to: Nat) -> B.Tile:
  B.Tile{B.Phase{}, x, 0n, Game.East{}, None{}, Some{Game.Link{to, 0n}}, Nil{}}

# Another order of the same tiles.
def turned() -> {X.rearranged([at(B.Router{}, 0n), far(1n, 4n), at(B.Router{}, 2n)], [at(B.Router{}, 2n), at(B.Router{}, 0n), far(1n, 4n)]) == True{} : Bool}:
  {==}

# A tile left out, a tile twice for two tiles, a tile too many, and a link to another place are not.
def left_out() -> {X.rearranged([at(B.Router{}, 0n), at(B.Router{}, 2n)], [at(B.Router{}, 2n)]) == False{} : Bool}:
  {==}

def twice() -> {X.rearranged([at(B.Router{}, 0n), at(B.Router{}, 2n)], [at(B.Router{}, 2n), at(B.Router{}, 2n)]) == False{} : Bool}:
  {==}

def too_many() -> {X.rearranged([at(B.Router{}, 0n)], [at(B.Router{}, 0n), at(B.Router{}, 2n)]) == False{} : Bool}:
  {==}

def other_link() -> {X.rearranged([far(1n, 4n), at(B.Router{}, 0n)], [at(B.Router{}, 0n), far(1n, 3n)]) == False{} : Bool}:
  {==}
