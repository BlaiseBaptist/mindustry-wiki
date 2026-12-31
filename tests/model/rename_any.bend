import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/FourPrint.bend as Pr
import ../../model/LastAnyBuild.bend as Lb
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/SwapAny.bend as An
import ../../model/Table.bend as Tb

# What SwapAny.any_names asks of a print holds for the 6x4 and the 4x2, not for a
# print with a second node, and reversing the file is one of the orders it covers.

def back(-A: Data, xs: +List<A>, ys: +List<A>) -> +List<A>:
  match xs:
    case Nil{}:
      ys
    case Con{x, r}:
      back(A, r, x <> ys)

def big() -> B.Design:
  Tb.made(Pr.four(), R.Rate{3n, 0n}, R.Rate{6n, 0n})

def small() -> B.Design:
  Tb.made(Tb.one(), R.Rate{1n, 1n}, R.Rate{1n, 1n})

def big_simple() -> M.Yes(An.simple(B.tiles_of(big()))):
  {==}

def small_simple() -> M.Yes(An.simple(B.tiles_of(small()))):
  {==}

def two_nodes() -> {An.simple(B.Tile{B.Node{}, 0n, 9n, Game.East{}, None{}, None{}, []} <> B.tiles_of(big())) == False{} : Bool}:
  {==}

def reversed() -> M.Yes(Lb.rearranged(B.tiles_of(big()), back(B.Tile, B.tiles_of(big()), []))):
  {==}

def drains() -> M.Yes(Lb.outlets_mixed(Lb.outlets(big()), back(P.Outlet, Lb.outlets(big()), []))):
  {==}

# The law for the 4x2 with its file reversed.
def small_reversed(+q: R.Request, +n: Nat, b: L.works_built(q, small(), n)) ->
    L.works_built(q, Lb.laid(small(), back(B.Tile, B.tiles_of(small()), []), L.inlets(small()), Lb.outlets(small())), n):
  An.any_names(q, small(), n, back(B.Tile, B.tiles_of(small()), []), Lb.outlets(small()), {==}, {==}, {==}, b)
