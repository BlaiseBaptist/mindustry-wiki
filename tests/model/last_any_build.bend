import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/LastAnyBuild.bend as X
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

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

# Ports: another order, an inlet with the other's item, and one with another rate.
def port(x: Nat, i: M.Item, r: Nat) -> P.Inlet:
  P.Inlet{x, 0n, Game.South{}, i, Rate.Rate{r, 0n}}

def ports_turned() -> {X.inlets_mixed([port(0n, M.Coal{}, 5n), port(8n, M.Sand{}, 10n)], [port(8n, M.Sand{}, 10n), port(0n, M.Coal{}, 5n)]) == True{} : Bool}:
  {==}

def items_swapped() -> {X.inlets_mixed([port(0n, M.Coal{}, 5n), port(8n, M.Sand{}, 10n)], [port(0n, M.Sand{}, 10n), port(8n, M.Coal{}, 5n)]) == False{} : Bool}:
  {==}

def other_rate() -> {X.inlets_mixed([port(0n, M.Coal{}, 5n)], [port(0n, M.Coal{}, 6n)]) == False{} : Bool}:
  {==}

def outs_turned() -> {X.outlets_mixed([P.Outlet{1n, 0n, Game.East{}}, P.Outlet{2n, 0n, Game.West{}}], [P.Outlet{2n, 0n, Game.West{}}, P.Outlet{1n, 0n, Game.East{}}]) == True{} : Bool}:
  {==}
