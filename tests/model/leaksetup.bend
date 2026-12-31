import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/LeakGroup.bend as G
import ../../model/LeakSetup.bend as S
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# LeakSetup.Setup can be met: a legal print with such a leak meets it.
#
#   y2         U           U: unloader set to silicon, on an outlet
#   y1  A A N J J <        A: the smelter that only k serves, J: the other smelter, N: node
#   y0  A A k J J <        k: unset unloader, on an outlet; < belts with sand and coal

def at(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, Nil{}}

def leaky() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      at(B.Smelter{}, 0n, 0n, Game.East{}),
      at(B.Unloader{}, 2n, 0n, Game.East{}),
      at(B.Smelter{}, 3n, 0n, Game.East{}),
      at(B.Titanium{}, 5n, 0n, Game.West{}),
      at(B.Titanium{}, 5n, 1n, Game.West{}),
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, Nil{}},
      B.Tile{B.Node{}, 2n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}]}]},
    [P.Inlet{5n, 0n, Game.East{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{5n, 1n, Game.East{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{3n, 2n, Game.North{}}],
    [Game.Link{2n, 1n}]}

# The belt behind k's outlet was served longest ago.
def luck() -> B.Luck:
  B.Luck{[], [B.Row{[]}, B.Row{[0n, 0n, 0n, 1n]}]}

def spots() -> S.Spots:
  S.Spots{0n, 7n, Game.South{}, 2n, 11n, 1n,
    [B.Partner{0n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{6n, Game.North{}, 0n}, B.Partner{7n, Game.South{}, 3n}], [G.Mated{2n, [5n]}], [6n]}

law leaky_legal:
  {L.legal(leaky(), R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}) == True{} : Bool}

def leaky_legal():
  {==}

law leaky_meets:
  S.Setup(leaky(), luck(), spots())

def leaky_meets():
  (((((({==}, {==}), ({==}, {==})), ({==}, {==})), ((True{}, ([B.Way{1n, Game.East{}}, B.Way{6n, Game.East{}}], {==})), ({==}, {==}))),
    (({==}, ((((((Some{M.Silicon{}}, {==}), (({==}, {==}), Unit{})), {==}), ((True{}, ([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}], {==})), {==})), Unit{}), (False{}, ({==}, (False{}, ({==}, (False{}, ({==}, (True{}, ({==}, {==})))))))))), (({==}, {==}), ({==}, {==})))),
   ({==}, ((({==}, {==}), (({==}, {==}), ({==}, {==}))), (({==}, {==}), ((((({==}, {==}), ((M.Silicon{}, ([B.Partner{2n, Game.South{}, 0n}, B.Partner{8n, Game.North{}, 0n}], ({==}, {==}))), Unit{})), {==}), Unit{}), ({==}, Unit{}))))))
