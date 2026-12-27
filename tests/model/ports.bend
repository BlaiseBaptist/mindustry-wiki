import Base
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

def print4x2() -> +List<G.Tile>:
  [G.Tile{G.Smelter{}, 1n, 0n, G.East{}, []}, G.Tile{G.Conveyor{}, 0n, 0n, G.East{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, G.East{}, []}, G.Tile{G.Conveyor{}, 3n, 0n, G.East{}, []},
    G.Tile{G.Node{}, 3n, 1n, G.East{}, [G.Link{1n, 0n}]}]

def ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def design() -> P.Design:
  P.old_design(G.Layout{4n, 2n, print4x2()}, ask())

def count(n: Nat, t: V.Tally<P.Live>) -> V.Tally<P.Live>:
  V.count(~P.Live, ~P.beat, n, t)

def made(n: Nat, x: P.Live) -> Nat:
  V.silicon_of(P.Live, count(n, V.fresh(P.Live, x)))

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(Nat.show(made(2400n, P.init(P.job(design())))))
