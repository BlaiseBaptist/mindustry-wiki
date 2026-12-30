import Base
import ../../model/Blocks.bend as B
import ../../model/CheapTest.bend as Test
import ../../model/AnySupply.bend as Any
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule

# Evidence from arrivals: full supply at both inlets until nothing moves any more, for requests over 1.5 and
# up to 2 a second.

def tile(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, []}

# A node that powers the smelters at 0, 0 and 2, 1.
def node(x: Nat, y: Nat) -> B.Tile:
  B.Tile{B.Node{}, x, y, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}]}

def inlet(x: Nat, y: Nat, from: Game.Rot, i: M.Item) -> P.Inlet:
  P.Inlet{x, y, from, i, R.Rate{0n, 0n}}

# Each smelter gets one of the two items: nothing is ever made. Cost 121.
def parted() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      tile(B.Smelter{}, 0n, 0n, Game.East{}),
      tile(B.Smelter{}, 2n, 1n, Game.East{}),
      node(3n, 0n),
      tile(B.Conveyor{}, 0n, 2n, Game.South{}),
      tile(B.Conveyor{}, 1n, 2n, Game.East{}),
      tile(B.Conveyor{}, 2n, 0n, Game.South{})]},
    [inlet(0n, 2n, Game.North{}, M.Coal{}), inlet(1n, 2n, Game.North{}, M.Sand{})],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

def two() -> R.Rate:
  R.Rate{2n, 0n}

def full(n: Nat) -> +List<Any.Haul>:
  match n:
    case 0n:
      []
    case 1n+k:
      Any.Haul{[True{}, True{}, True{}, True{}]} <> full(k)

def jam() -> Test.Proof:
  Test.Stops{B.no_luck(), [R.Rate{2n, 0n}, R.Rate{4n, 0n}], full(200n), full(20n)}

def jam_fails(+q: R.Request, +two_: Test.Needs_two(q), +u: Test.Upto(q, two()), +d: B.Design, +same: {d == parted() : B.Design}, w: Rule.works(q, d, 1n)) -> Empty:
  Test.shown_fails(jam(), q, d, two(), two_, u, (%Equal.sym(B.Design, d, parted(), same) : M.Yes(Test.shown(jam(), two(), _)); {==}), w)
