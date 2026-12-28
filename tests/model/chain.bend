import Base
import ../../model/Blocks.bend as B
import ../../model/Chain.bend as C
import ../../model/Game.bend as Game
import ../../model/Handover.bend as H
import ../../model/Machine.bend as M
import ./law.bend as K
import ./handover.bend as Hand

def digit(b: Bool) -> String:
  Nat.show(M.ones(b))

def row(ts: +List<B.Tile>, +i: Nat, +d: B.Design) -> String:
  match ts:
    case Nil{}:
      ""
    case Con{B.Tile{B.Smelter{}, x, y, r, s, to, links}, rest}:
      " " ++ (digit(C.brought(d, M.Coal{}, i, C.coal_list(d, i))) ++ (digit(C.brought(d, M.Sand{}, i, C.sand_list(d, i))) ++
        (digit(C.carried(d, i, C.way_out(d, i))) ++ row(rest, 1n+i, d))))
    case Con{t, rest}:
      row(rest, 1n+i, d)

# name, then per smelter: 1 for a coal list, a sand list, a list out
def show(+name: String, +d: B.Design) -> IO(Unit):
  IO.print(name ++ row(B.tiles_of(d), 0n, d))

def main() -> IO(Unit):
  do IO<Unit>:
    show("p_4x2", K.p_4x2())
    show("p_k2_4x3", K.p_k2_4x3())
    show("p_k2_6x2", K.p_k2_6x2())
    show("p_k3_9x2", K.p_k3_9x2())
    show("p_k3_6x3", K.p_k3_6x3())
    show("p_k4_6x4", K.p_k4_6x4())
    show("p_k5_7x4", K.p_k5_7x4())
    show("p_k6_7x5", K.p_k6_7x5())
    show("p_k7_8x5", K.p_k7_8x5())
    show("p_k2_cost126", K.p_k2_cost126())
    show("p_k2_cost127", K.p_k2_cost127())
    show("p_bridge_end", K.p_bridge_end())
    show("p_joined", K.p_joined())
    show("no_sand", Hand.no_sand())
    show("no_way_out", Hand.no_way_out())
    show("no_power", Hand.no_power())
    show("bridged", Hand.bridged())
    show("quick", Hand.quick())
