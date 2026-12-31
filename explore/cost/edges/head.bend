import Base
import ../Objective.bend as Obj
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Every.bend as E
import ./Final.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./Timing.bend as T

# The one kind of print for two smelters that costs less than the 2x6 (126
# against 127) and could meet the official law, and the requests for which it
# doesn't. Written by explore/cost/edges.py; the runs come from explore/cost.
#
#     N .      N  node, O  the outlet belt (west)
#     O S S    S  the smelters: S2 at (1,2), S1 at (0,0)
#     . S S    G  an overflow or underflow gate: one item comes in here from the east
#     S S G    C  a conveyor north to the gate: the other item comes in here
#     S S C
#
# Coal at the gate and sand on the conveyor: it stops for good if the request is
# at most 11/7 a second (1.571) (coal_low), and isn't legal above 2 (coal_high).
# Between, from 30/19 to 2, no arrivals were found that break it.
# Sand at the gate and coal on the conveyor: it stops at every rate (sand_all).
#
# An inlet may guarantee more than the request needs, so one run is enough for
# every request up to the rate that its arrivals keep.

def print(+g: B.Block, +behind: M.Item, +at: M.Item, +r: R.Rate, +t: R.Rate) -> B.Design:
  B.Design{B.Layout{3n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{g, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, behind, r},
     P.Inlet{2n, 1n, Game.East{}, at, t}],
    [P.Outlet{0n, 2n, Game.West{}}],
    [Game.Link{0n, 3n}]}

def costs_less() -> {[F.cost(print(B.Overflow{}, M.Sand{}, M.Coal{}, R.Rate{4n, 0n}, R.Rate{2n, 0n})), F.cost(print(B.Underflow{}, M.Sand{}, M.Coal{}, R.Rate{4n, 0n}, R.Rate{2n, 0n}))] == [126n, 126n] : +List<Nat>}:
  {==}

# r and t: items a tick.
def machine(+g: B.Valve, +behind: M.Item, +at: M.Item, +r: R.Rate, +t: R.Rate) -> Any.Run:
  Any.Run{B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}]}, B.Oven{True{}, 1, 40,
  [B.Way{0n, Game.South{}}, B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}]}, B.Track{18790482, False{}, Game.North{}, Some{3n}, False{}},
  B.Gate{g, None{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}}}, B.Track{18790482, False{}, Game.West{}, Some{9n}, False{}}, B.Fixed{}, B.Track{43003360,
  False{}, Game.West{}, Some{3n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{2n}, True{}}, B.Track{18790482, False{}, Game.West{}, Some{6n}, True{}},
  B.Sink{}], [B.Feed{Some{2n}, Game.North{}, 7n, behind, r}, B.Feed{Some{6n}, Game.West{}, 8n, at, t}]}, [r, t], 4n, 10n}

# What comes in each tick: 0 nothing, 1 on the conveyor, 2 at the gate, 3 both.
# The rows have a place for each feed and each rate.
def haul(c: Nat) -> Any.Haul:
  match c:
    case 0n:
      Any.Haul{[False{}, False{}, False{}, False{}]}
    case 1n:
      Any.Haul{[True{}, False{}, False{}, False{}]}
    case 2n:
      Any.Haul{[False{}, True{}, False{}, False{}]}
    case 3n+k:
      Any.Haul{[True{}, True{}, False{}, False{}]}

def hauls(cs: +List<Nat>) -> +List<Any.Haul>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      haul(c) <> hauls(r)

def both(k: Nat) -> +List<Any.Haul>:
  match k:
    case 0n:
      Nil{}
    case 1n+r:
      haul(3n) <> both(r)

# Something is asked for in every round.
def some_asked(+a: Nat, +d: Nat, +k: Nat) -> M.Yes(Nat.is_lt(Nat.mul(d, 0n), Nat.mul(1n+a, 1n+k))):
  %Equal.sym(Nat, Nat.mul(d, 0n), 0n, A.mul_zero(d)) : M.Yes(Nat.is_lt(_, Nat.mul(1n+a, 1n+k)))
  {==}
