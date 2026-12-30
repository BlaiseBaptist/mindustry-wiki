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

# ---- overflow gate, coal at the gate: 481 ticks, then for ever in rounds of 20 ----

def over_coal() -> Any.Run:
  machine(B.Over{}, M.Sand{}, M.Coal{}, R.Rate{22n, 419n}, R.Rate{11n, 419n})

def over_coal_at0() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{},
  536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}, [0n, 0n]}

def over_coal_at1() -> Any.Track:
  Any.Track{B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Three{M.Sand{}, 526133664, M.Sand{}, 311385120, M.Sand{},
  93952408}, 93952408, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}, B.Belt{M.One{M.Coal{},
  430033600}, 430033600, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [4n,
  0n], 0n, True{}, False{}}, [110n, 99n]}

def over_coal_at2() -> Any.Track:
  Any.Track{B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.One{M.Coal{}, 430033600}, 430033600, 0n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [3n, 0n], 0n, True{}, False{}}, [152n, 99n]}

def over_coal_at3() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{1n, 8n, 0n, 7, 0n}, B.Belt{M.Three{M.Sand{}, 469762176, M.Sand{}, 244276256, M.Sand{},
  18790482}, 18790482, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.One{M.Coal{},
  430033600}, 430033600, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [1n, 0n], 0n,
  True{}, False{}}, [264n, 99n]}

def over_coal_at4() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{4n, 9n, 0n, 7, 3n}, B.Belt{M.Two{M.Sand{}, 319438208, M.Sand{}, 93952408}, 93952408, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Still{}, B.Belt{M.One{M.Coal{}, 430033600},
  430033600, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [1n, 0n], 0n, True{},
  False{}}, [130n, 99n]}

def over_coal_at5() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 2n, 0n, 16, 0n}, B.Smelt{7n, 9n, 0n, 7, 3n}, B.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Still{}, B.Belt{M.One{M.Coal{}, 430033600},
  430033600, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 0n], 0n, True{},
  False{}}, [264n, 99n]}

def over_coal_at6() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 2n, 0n, 8, 2n}, B.Smelt{10n, 8n, 0n, 7, 3n}, B.Belt{M.Three{M.Sand{}, 319438208, M.Silicon{}, 268435456, M.Sand{},
  53687088}, 53687088, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Still{},
  B.Belt{M.Two{M.Coal{}, 430302048, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at7() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 7n, 0n, 7, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Silicon{}, 437549920, M.Silicon{}, 150323856}, 150323856,
  0n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at8() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 5n, 0n, 7, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Still{},
  B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at9() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Still{},
  B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at10() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Still{},
  B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{},
  536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at11() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 19n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at12() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 59n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_coal_at13() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 0n, 0n, 0, 4n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n], [5n, 5n], 1n, True{}, False{}}, [0n, 0n]}

def over_coal_in0() -> +List<Any.Haul>:
  hauls([3n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 3n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 3n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_coal_ok0() -> M.Yes(Any.gets(over_coal(), over_coal_in0(), over_coal_at0(), over_coal_at1())):
  {==}

def over_coal_in1() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_coal_ok1() -> M.Yes(Any.gets(over_coal(), over_coal_in1(), over_coal_at1(), over_coal_at2())):
  {==}

def over_coal_in2() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_coal_ok2() -> M.Yes(Any.gets(over_coal(), over_coal_in2(), over_coal_at2(), over_coal_at3())):
  {==}

def over_coal_in3() -> +List<Any.Haul>:
  hauls([2n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n])

def over_coal_ok3() -> M.Yes(Any.gets(over_coal(), over_coal_in3(), over_coal_at3(), over_coal_at4())):
  {==}

def over_coal_in4() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_coal_ok4() -> M.Yes(Any.gets(over_coal(), over_coal_in4(), over_coal_at4(), over_coal_at5())):
  {==}

def over_coal_in5() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 1n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok5() -> M.Yes(Any.gets(over_coal(), over_coal_in5(), over_coal_at5(), over_coal_at6())):
  {==}

def over_coal_in6() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok6() -> M.Yes(Any.gets(over_coal(), over_coal_in6(), over_coal_at6(), over_coal_at7())):
  {==}

def over_coal_in7() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok7() -> M.Yes(Any.gets(over_coal(), over_coal_in7(), over_coal_at7(), over_coal_at8())):
  {==}

def over_coal_in8() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok8() -> M.Yes(Any.gets(over_coal(), over_coal_in8(), over_coal_at8(), over_coal_at9())):
  {==}

def over_coal_in9() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok9() -> M.Yes(Any.gets(over_coal(), over_coal_in9(), over_coal_at9(), over_coal_at10())):
  {==}

def over_coal_in10() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok10() -> M.Yes(Any.gets(over_coal(), over_coal_in10(), over_coal_at10(), over_coal_at11())):
  {==}

def over_coal_in11() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_coal_ok11() -> M.Yes(Any.gets(over_coal(), over_coal_in11(), over_coal_at11(), over_coal_at12())):
  {==}

def over_coal_in12() -> +List<Any.Haul>:
  hauls([3n])

def over_coal_ok12() -> M.Yes(Any.gets(over_coal(), over_coal_in12(), over_coal_at12(), over_coal_at13())):
  {==}

def over_coal_back() -> M.Yes(Any.gets(over_coal(), both(20n), over_coal_at13(), over_coal_at13())):
  {==}

def over_coal_quiet() -> M.Yes(Any.quiet(~B.silicon, over_coal(), both(20n), over_coal_at13())):
  {==}

def over_coal_stops13(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at13(), 1n+a, d):
  Any.starves(over_coal(), over_coal_at13(), 1n+a, d, both(20n), over_coal_back(), over_coal_quiet(), some_asked(a, d, 19n))

def over_coal_stops12(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at12(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in12(), over_coal_at12(), over_coal_at13(), 1n+a, d, over_coal_ok12(), over_coal_stops13(a, d))

def over_coal_stops11(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at11(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in11(), over_coal_at11(), over_coal_at12(), 1n+a, d, over_coal_ok11(), over_coal_stops12(a, d))

def over_coal_stops10(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at10(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in10(), over_coal_at10(), over_coal_at11(), 1n+a, d, over_coal_ok10(), over_coal_stops11(a, d))

def over_coal_stops9(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at9(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in9(), over_coal_at9(), over_coal_at10(), 1n+a, d, over_coal_ok9(), over_coal_stops10(a, d))

def over_coal_stops8(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at8(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in8(), over_coal_at8(), over_coal_at9(), 1n+a, d, over_coal_ok8(), over_coal_stops9(a, d))

def over_coal_stops7(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at7(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in7(), over_coal_at7(), over_coal_at8(), 1n+a, d, over_coal_ok7(), over_coal_stops8(a, d))

def over_coal_stops6(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at6(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in6(), over_coal_at6(), over_coal_at7(), 1n+a, d, over_coal_ok6(), over_coal_stops7(a, d))

def over_coal_stops5(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at5(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in5(), over_coal_at5(), over_coal_at6(), 1n+a, d, over_coal_ok5(), over_coal_stops6(a, d))

def over_coal_stops4(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at4(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in4(), over_coal_at4(), over_coal_at5(), 1n+a, d, over_coal_ok4(), over_coal_stops5(a, d))

def over_coal_stops3(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at3(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in3(), over_coal_at3(), over_coal_at4(), 1n+a, d, over_coal_ok3(), over_coal_stops4(a, d))

def over_coal_stops2(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at2(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in2(), over_coal_at2(), over_coal_at3(), 1n+a, d, over_coal_ok2(), over_coal_stops3(a, d))

def over_coal_stops1(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at1(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in1(), over_coal_at1(), over_coal_at2(), 1n+a, d, over_coal_ok1(), over_coal_stops2(a, d))

def over_coal_stops0(+a: Nat, +d: Nat) -> Any.Starves(over_coal(), over_coal_at0(), 1n+a, d):
  Any.starves_from(over_coal(), over_coal_in0(), over_coal_at0(), over_coal_at1(), 1n+a, d, over_coal_ok0(), over_coal_stops1(a, d))

# ---- underflow gate, coal at the gate: 257 ticks, then for ever in rounds of 20 ----

def under_coal() -> Any.Run:
  machine(B.Under{}, M.Sand{}, M.Coal{}, R.Rate{22n, 419n}, R.Rate{11n, 419n})

def under_coal_at0() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{},
  536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}, [0n, 0n]}

def under_coal_at1() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Belt{M.One{M.Sand{}, 375809696}, 375809696, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n},
  B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 5n], 0n, True{}, False{}},
  [418n, 0n]}

def under_coal_at2() -> Any.Track:
  Any.Track{B.State{[B.Smelt{4n, 3n, 0n, 17, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 488552672, M.Sand{}, 263066736}, 263066736, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800},
  215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [0n, 5n], 0n, True{},
  False{}}, [308n, 0n]}

def under_coal_at3() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 4n, 0n, 17, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Sand{}, 338228704, M.Silicon{}, 268435456, M.Sand{},
  53687088}, 53687088, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_coal_at4() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 3n, 0n, 17, 4n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_coal_at5() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 1n, 0n, 0, 4n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_coal_at6() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 1n, 0n, 0, 4n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 43n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_coal_at7() -> Any.Track:
  Any.Track{B.State{[B.Smelt{10n, 1n, 0n, 0, 4n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Sand{}, 322122560, M.Sand{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Three{M.Coal{},
  536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n], [5n, 5n], 17n, True{}, False{}}, [0n, 0n]}

def under_coal_in0() -> +List<Any.Haul>:
  hauls([2n, 2n, 2n, 3n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 3n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n])

def under_coal_ok0() -> M.Yes(Any.gets(under_coal(), under_coal_in0(), under_coal_at0(), under_coal_at1())):
  {==}

def under_coal_in1() -> +List<Any.Haul>:
  hauls([3n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 3n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 3n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n])

def under_coal_ok1() -> M.Yes(Any.gets(under_coal(), under_coal_in1(), under_coal_at1(), under_coal_at2())):
  {==}

def under_coal_in2() -> +List<Any.Haul>:
  hauls([2n, 2n, 3n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 2n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_coal_ok2() -> M.Yes(Any.gets(under_coal(), under_coal_in2(), under_coal_at2(), under_coal_at3())):
  {==}

def under_coal_in3() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_coal_ok3() -> M.Yes(Any.gets(under_coal(), under_coal_in3(), under_coal_at3(), under_coal_at4())):
  {==}

def under_coal_in4() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_coal_ok4() -> M.Yes(Any.gets(under_coal(), under_coal_in4(), under_coal_at4(), under_coal_at5())):
  {==}

def under_coal_in5() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_coal_ok5() -> M.Yes(Any.gets(under_coal(), under_coal_in5(), under_coal_at5(), under_coal_at6())):
  {==}

def under_coal_in6() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_coal_ok6() -> M.Yes(Any.gets(under_coal(), under_coal_in6(), under_coal_at6(), under_coal_at7())):
  {==}

def under_coal_back() -> M.Yes(Any.gets(under_coal(), both(20n), under_coal_at7(), under_coal_at7())):
  {==}

def under_coal_quiet() -> M.Yes(Any.quiet(~B.silicon, under_coal(), both(20n), under_coal_at7())):
  {==}

def under_coal_stops7(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at7(), 1n+a, d):
  Any.starves(under_coal(), under_coal_at7(), 1n+a, d, both(20n), under_coal_back(), under_coal_quiet(), some_asked(a, d, 19n))

def under_coal_stops6(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at6(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in6(), under_coal_at6(), under_coal_at7(), 1n+a, d, under_coal_ok6(), under_coal_stops7(a, d))

def under_coal_stops5(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at5(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in5(), under_coal_at5(), under_coal_at6(), 1n+a, d, under_coal_ok5(), under_coal_stops6(a, d))

def under_coal_stops4(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at4(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in4(), under_coal_at4(), under_coal_at5(), 1n+a, d, under_coal_ok4(), under_coal_stops5(a, d))

def under_coal_stops3(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at3(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in3(), under_coal_at3(), under_coal_at4(), 1n+a, d, under_coal_ok3(), under_coal_stops4(a, d))

def under_coal_stops2(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at2(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in2(), under_coal_at2(), under_coal_at3(), 1n+a, d, under_coal_ok2(), under_coal_stops3(a, d))

def under_coal_stops1(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at1(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in1(), under_coal_at1(), under_coal_at2(), 1n+a, d, under_coal_ok1(), under_coal_stops2(a, d))

def under_coal_stops0(+a: Nat, +d: Nat) -> Any.Starves(under_coal(), under_coal_at0(), 1n+a, d):
  Any.starves_from(under_coal(), under_coal_in0(), under_coal_at0(), under_coal_at1(), 1n+a, d, under_coal_ok0(), under_coal_stops1(a, d))

# ---- overflow gate, sand at the gate: 846 ticks, then for ever in rounds of 20 ----

def over_sand() -> Any.Run:
  machine(B.Over{}, M.Coal{}, M.Sand{}, R.Rate{3n, 59n}, R.Rate{6n, 59n})

def over_sand_at0() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{},
  536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}, [0n, 0n]}

def over_sand_at1() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 413390688, M.Coal{}, 93952408}, 93952408, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080},
  129010080, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n,
  True{}, False{}}, [12n, 36n]}

def over_sand_at2() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{3n, 2n, 0n, 2, 0n}, B.Belt{M.Two{M.Coal{}, 488552672, M.Coal{}, 150323856}, 150323856, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 172013440},
  172013440, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [0n, 1n], 0n, True{},
  False{}}, [21n, 12n]}

def over_sand_at3() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{5n, 7n, 0n, 2, 3n}, B.Belt{M.One{M.Coal{}, 225485776}, 225485776, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 258020160},
  258020160, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 0n], 0n, True{},
  False{}}, [33n, 54n]}

def over_sand_at4() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 9n, 0n, 2, 3n}, B.Belt{M.One{M.Coal{}, 319438208}, 319438208, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272},
  236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 4n], 0n, True{},
  False{}}, [48n, 30n]}

def over_sand_at5() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 9n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 432181184, M.Coal{}, 112742888}, 112742888, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640,
  M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n],
  [0n, 5n], 0n, True{}, False{}}, [15n, 0n]}

def over_sand_at6() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 9n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 507343168, M.Coal{}, 150323856}, 150323856, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640,
  M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n],
  [0n, 5n], 0n, True{}, False{}}, [21n, 0n]}

def over_sand_at7() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 9n, 0n, 2, 3n}, B.Belt{M.One{M.Coal{}, 244276256}, 244276256, 0n}, B.Flips{False{},
  False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272},
  236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 5n], 0n, True{},
  False{}}, [36n, 0n]}

def over_sand_at8() -> Any.Track:
  Any.Track{B.State{[B.Smelt{2n, 10n, 0n, 24, 0n}, B.Smelt{9n, 9n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 18790482}, 18790482, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640,
  M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n],
  [0n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at9() -> Any.Track:
  Any.Track{B.State{[B.Smelt{2n, 10n, 0n, 24, 2n}, B.Smelt{9n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Coal{}, 394600192, M.Silicon{}, 268435456, M.Coal{},
  18790482}, 18790482, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at10() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 10n, 0n, 24, 4n}, B.Smelt{9n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [1n, 5n], 0n, True{}, False{}}, [12n, 0n]}

def over_sand_at11() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{8n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [3n, 5n], 0n, True{}, False{}}, [27n, 0n]}

def over_sand_at12() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{7n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at13() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{6n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at14() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{5n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at15() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{4n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at16() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{3n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at17() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{2n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at18() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{1n, 9n, 0n, 2, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at19() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 9n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at20() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 14n}, B.Still{}, B.Belt{M.Three{M.Sand{},
  536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at21() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 54n}, B.Still{}, B.Belt{M.Three{M.Sand{},
  536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def over_sand_at22() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 3n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Three{M.Sand{},
  536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n], [5n, 5n], 6n, True{}, False{}}, [0n, 0n]}

def over_sand_in0() -> +List<Any.Haul>:
  hauls([3n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 1n, 0n, 0n, 0n, 0n])

def over_sand_ok0() -> M.Yes(Any.gets(over_sand(), over_sand_in0(), over_sand_at0(), over_sand_at1())):
  {==}

def over_sand_in1() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 3n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 2n, 2n, 0n, 0n])

def over_sand_ok1() -> M.Yes(Any.gets(over_sand(), over_sand_in1(), over_sand_at1(), over_sand_at2())):
  {==}

def over_sand_in2() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok2() -> M.Yes(Any.gets(over_sand(), over_sand_in2(), over_sand_at2(), over_sand_at3())):
  {==}

def over_sand_in3() -> +List<Any.Haul>:
  hauls([2n, 2n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 3n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok3() -> M.Yes(Any.gets(over_sand(), over_sand_in3(), over_sand_at3(), over_sand_at4())):
  {==}

def over_sand_in4() -> +List<Any.Haul>:
  hauls([1n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 2n, 0n, 0n, 0n])

def over_sand_ok4() -> M.Yes(Any.gets(over_sand(), over_sand_in4(), over_sand_at4(), over_sand_at5())):
  {==}

def over_sand_in5() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 2n, 0n, 0n])

def over_sand_ok5() -> M.Yes(Any.gets(over_sand(), over_sand_in5(), over_sand_at5(), over_sand_at6())):
  {==}

def over_sand_in6() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n])

def over_sand_ok6() -> M.Yes(Any.gets(over_sand(), over_sand_in6(), over_sand_at6(), over_sand_at7())):
  {==}

def over_sand_in7() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 3n])

def over_sand_ok7() -> M.Yes(Any.gets(over_sand(), over_sand_in7(), over_sand_at7(), over_sand_at8())):
  {==}

def over_sand_in8() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n])

def over_sand_ok8() -> M.Yes(Any.gets(over_sand(), over_sand_in8(), over_sand_at8(), over_sand_at9())):
  {==}

def over_sand_in9() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n])

def over_sand_ok9() -> M.Yes(Any.gets(over_sand(), over_sand_in9(), over_sand_at9(), over_sand_at10())):
  {==}

def over_sand_in10() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 3n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok10() -> M.Yes(Any.gets(over_sand(), over_sand_in10(), over_sand_at10(), over_sand_at11())):
  {==}

def over_sand_in11() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok11() -> M.Yes(Any.gets(over_sand(), over_sand_in11(), over_sand_at11(), over_sand_at12())):
  {==}

def over_sand_in12() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok12() -> M.Yes(Any.gets(over_sand(), over_sand_in12(), over_sand_at12(), over_sand_at13())):
  {==}

def over_sand_in13() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok13() -> M.Yes(Any.gets(over_sand(), over_sand_in13(), over_sand_at13(), over_sand_at14())):
  {==}

def over_sand_in14() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok14() -> M.Yes(Any.gets(over_sand(), over_sand_in14(), over_sand_at14(), over_sand_at15())):
  {==}

def over_sand_in15() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 3n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n])

def over_sand_ok15() -> M.Yes(Any.gets(over_sand(), over_sand_in15(), over_sand_at15(), over_sand_at16())):
  {==}

def over_sand_in16() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n])

def over_sand_ok16() -> M.Yes(Any.gets(over_sand(), over_sand_in16(), over_sand_at16(), over_sand_at17())):
  {==}

def over_sand_in17() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n])

def over_sand_ok17() -> M.Yes(Any.gets(over_sand(), over_sand_in17(), over_sand_at17(), over_sand_at18())):
  {==}

def over_sand_in18() -> +List<Any.Haul>:
  hauls([2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 1n, 0n, 0n, 0n, 0n, 3n, 3n, 3n])

def over_sand_ok18() -> M.Yes(Any.gets(over_sand(), over_sand_in18(), over_sand_at18(), over_sand_at19())):
  {==}

def over_sand_in19() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_sand_ok19() -> M.Yes(Any.gets(over_sand(), over_sand_in19(), over_sand_at19(), over_sand_at20())):
  {==}

def over_sand_in20() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def over_sand_ok20() -> M.Yes(Any.gets(over_sand(), over_sand_in20(), over_sand_at20(), over_sand_at21())):
  {==}

def over_sand_in21() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n])

def over_sand_ok21() -> M.Yes(Any.gets(over_sand(), over_sand_in21(), over_sand_at21(), over_sand_at22())):
  {==}

def over_sand_back() -> M.Yes(Any.gets(over_sand(), both(20n), over_sand_at22(), over_sand_at22())):
  {==}

def over_sand_quiet() -> M.Yes(Any.quiet(~B.silicon, over_sand(), both(20n), over_sand_at22())):
  {==}

def over_sand_stops22(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at22(), 1n+a, d):
  Any.starves(over_sand(), over_sand_at22(), 1n+a, d, both(20n), over_sand_back(), over_sand_quiet(), some_asked(a, d, 19n))

def over_sand_stops21(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at21(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in21(), over_sand_at21(), over_sand_at22(), 1n+a, d, over_sand_ok21(), over_sand_stops22(a, d))

def over_sand_stops20(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at20(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in20(), over_sand_at20(), over_sand_at21(), 1n+a, d, over_sand_ok20(), over_sand_stops21(a, d))

def over_sand_stops19(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at19(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in19(), over_sand_at19(), over_sand_at20(), 1n+a, d, over_sand_ok19(), over_sand_stops20(a, d))

def over_sand_stops18(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at18(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in18(), over_sand_at18(), over_sand_at19(), 1n+a, d, over_sand_ok18(), over_sand_stops19(a, d))

def over_sand_stops17(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at17(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in17(), over_sand_at17(), over_sand_at18(), 1n+a, d, over_sand_ok17(), over_sand_stops18(a, d))

def over_sand_stops16(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at16(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in16(), over_sand_at16(), over_sand_at17(), 1n+a, d, over_sand_ok16(), over_sand_stops17(a, d))

def over_sand_stops15(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at15(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in15(), over_sand_at15(), over_sand_at16(), 1n+a, d, over_sand_ok15(), over_sand_stops16(a, d))

def over_sand_stops14(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at14(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in14(), over_sand_at14(), over_sand_at15(), 1n+a, d, over_sand_ok14(), over_sand_stops15(a, d))

def over_sand_stops13(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at13(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in13(), over_sand_at13(), over_sand_at14(), 1n+a, d, over_sand_ok13(), over_sand_stops14(a, d))

def over_sand_stops12(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at12(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in12(), over_sand_at12(), over_sand_at13(), 1n+a, d, over_sand_ok12(), over_sand_stops13(a, d))

def over_sand_stops11(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at11(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in11(), over_sand_at11(), over_sand_at12(), 1n+a, d, over_sand_ok11(), over_sand_stops12(a, d))

def over_sand_stops10(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at10(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in10(), over_sand_at10(), over_sand_at11(), 1n+a, d, over_sand_ok10(), over_sand_stops11(a, d))

def over_sand_stops9(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at9(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in9(), over_sand_at9(), over_sand_at10(), 1n+a, d, over_sand_ok9(), over_sand_stops10(a, d))

def over_sand_stops8(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at8(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in8(), over_sand_at8(), over_sand_at9(), 1n+a, d, over_sand_ok8(), over_sand_stops9(a, d))

def over_sand_stops7(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at7(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in7(), over_sand_at7(), over_sand_at8(), 1n+a, d, over_sand_ok7(), over_sand_stops8(a, d))

def over_sand_stops6(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at6(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in6(), over_sand_at6(), over_sand_at7(), 1n+a, d, over_sand_ok6(), over_sand_stops7(a, d))

def over_sand_stops5(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at5(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in5(), over_sand_at5(), over_sand_at6(), 1n+a, d, over_sand_ok5(), over_sand_stops6(a, d))

def over_sand_stops4(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at4(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in4(), over_sand_at4(), over_sand_at5(), 1n+a, d, over_sand_ok4(), over_sand_stops5(a, d))

def over_sand_stops3(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at3(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in3(), over_sand_at3(), over_sand_at4(), 1n+a, d, over_sand_ok3(), over_sand_stops4(a, d))

def over_sand_stops2(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at2(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in2(), over_sand_at2(), over_sand_at3(), 1n+a, d, over_sand_ok2(), over_sand_stops3(a, d))

def over_sand_stops1(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at1(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in1(), over_sand_at1(), over_sand_at2(), 1n+a, d, over_sand_ok1(), over_sand_stops2(a, d))

def over_sand_stops0(+a: Nat, +d: Nat) -> Any.Starves(over_sand(), over_sand_at0(), 1n+a, d):
  Any.starves_from(over_sand(), over_sand_in0(), over_sand_at0(), over_sand_at1(), 1n+a, d, over_sand_ok0(), over_sand_stops1(a, d))

# ---- underflow gate, sand at the gate: 432 ticks, then for ever in rounds of 20 ----

def under_sand() -> Any.Run:
  machine(B.Under{}, M.Coal{}, M.Sand{}, R.Rate{3n, 59n}, R.Rate{6n, 59n})

def under_sand_at0() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Flips{False{}, False{}, False{},
  False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{},
  536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{}, False{}}, [0n, 0n]}

def under_sand_at1() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 375809696, M.Coal{}, 37580964}, 37580964, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080},
  129010080, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n,
  True{}, False{}}, [3n, 36n]}

def under_sand_at2() -> Any.Track:
  Any.Track{B.State{[B.Smelt{3n, 2n, 0n, 2, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 413390688, M.Coal{}, 56371448}, 56371448, 0n},
  B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 172013440},
  172013440, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n, 6n], [0n, 1n], 0n, True{},
  False{}}, [6n, 12n]}

def under_sand_at3() -> Any.Track:
  Any.Track{B.State{[B.Smelt{4n, 7n, 0n, 2, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 432181184, M.Coal{}, 56371448, M.Silicon{},
  268435456}, 56371448, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Two{M.Sand{},
  473036960, M.Sand{}, 258020160}, 258020160, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 9n,
  6n], [0n, 0n], 0n, True{}, False{}}, [6n, 54n]}

def under_sand_at4() -> Any.Track:
  Any.Track{B.State{[B.Smelt{5n, 9n, 0n, 2, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 324806944}, 324806944, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [0n, 4n], 0n, True{}, False{}}, [24n, 30n]}

def under_sand_at5() -> Any.Track:
  Any.Track{B.State{[B.Smelt{4n, 9n, 0n, 2, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 324806944}, 324806944, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [2n, 5n], 0n, True{}, False{}}, [36n, 0n]}

def under_sand_at6() -> Any.Track:
  Any.Track{B.State{[B.Smelt{3n, 9n, 0n, 2, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 324806944}, 324806944, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [4n, 5n], 0n, True{}, False{}}, [39n, 0n]}

def under_sand_at7() -> Any.Track:
  Any.Track{B.State{[B.Smelt{2n, 9n, 0n, 2, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 324806944}, 324806944, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_sand_at8() -> Any.Track:
  Any.Track{B.State{[B.Smelt{1n, 9n, 0n, 2, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 324806944}, 324806944, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_sand_at9() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 9n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.One{M.Silicon{}, 324806944}, 324806944, 0n}, B.Still{},
  B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_sand_at10() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 28n}, B.Still{}, B.Belt{M.Three{M.Sand{},
  536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n, 4n], [5n, 5n], 0n, True{}, False{}}, [0n, 0n]}

def under_sand_at11() -> Any.Track:
  Any.Track{B.State{[B.Smelt{0n, 10n, 0n, 0, 4n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Silicon{}, 536870912, M.Coal{}, 322122560, M.Coal{},
  107374192}, 107374192, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Belt{M.Three{M.Sand{},
  536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n},
  B.Still{}], [0n, 1n, 2n, 9n, 6n], [5n, 5n], 12n, True{}, False{}}, [0n, 0n]}

def under_sand_in0() -> +List<Any.Haul>:
  hauls([3n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 1n, 0n])

def under_sand_ok0() -> M.Yes(Any.gets(under_sand(), under_sand_in0(), under_sand_at0(), under_sand_at1())):
  {==}

def under_sand_in1() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 3n, 0n, 0n])

def under_sand_ok1() -> M.Yes(Any.gets(under_sand(), under_sand_in1(), under_sand_at1(), under_sand_at2())):
  {==}

def under_sand_in2() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 0n])

def under_sand_ok2() -> M.Yes(Any.gets(under_sand(), under_sand_in2(), under_sand_at2(), under_sand_at3())):
  {==}

def under_sand_in3() -> +List<Any.Haul>:
  hauls([2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n])

def under_sand_ok3() -> M.Yes(Any.gets(under_sand(), under_sand_in3(), under_sand_at3(), under_sand_at4())):
  {==}

def under_sand_in4() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 1n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n, 0n])

def under_sand_ok4() -> M.Yes(Any.gets(under_sand(), under_sand_in4(), under_sand_at4(), under_sand_at5())):
  {==}

def under_sand_in5() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 0n, 0n, 0n, 3n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 0n, 0n])

def under_sand_ok5() -> M.Yes(Any.gets(under_sand(), under_sand_in5(), under_sand_at5(), under_sand_at6())):
  {==}

def under_sand_in6() -> +List<Any.Haul>:
  hauls([0n, 0n, 0n, 1n, 0n, 0n, 0n, 2n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 2n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_sand_ok6() -> M.Yes(Any.gets(under_sand(), under_sand_in6(), under_sand_at6(), under_sand_at7())):
  {==}

def under_sand_in7() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_sand_ok7() -> M.Yes(Any.gets(under_sand(), under_sand_in7(), under_sand_at7(), under_sand_at8())):
  {==}

def under_sand_in8() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_sand_ok8() -> M.Yes(Any.gets(under_sand(), under_sand_in8(), under_sand_at8(), under_sand_at9())):
  {==}

def under_sand_in9() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_sand_ok9() -> M.Yes(Any.gets(under_sand(), under_sand_in9(), under_sand_at9(), under_sand_at10())):
  {==}

def under_sand_in10() -> +List<Any.Haul>:
  hauls([3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n, 3n])

def under_sand_ok10() -> M.Yes(Any.gets(under_sand(), under_sand_in10(), under_sand_at10(), under_sand_at11())):
  {==}

def under_sand_back() -> M.Yes(Any.gets(under_sand(), both(20n), under_sand_at11(), under_sand_at11())):
  {==}

def under_sand_quiet() -> M.Yes(Any.quiet(~B.silicon, under_sand(), both(20n), under_sand_at11())):
  {==}

def under_sand_stops11(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at11(), 1n+a, d):
  Any.starves(under_sand(), under_sand_at11(), 1n+a, d, both(20n), under_sand_back(), under_sand_quiet(), some_asked(a, d, 19n))

def under_sand_stops10(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at10(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in10(), under_sand_at10(), under_sand_at11(), 1n+a, d, under_sand_ok10(), under_sand_stops11(a, d))

def under_sand_stops9(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at9(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in9(), under_sand_at9(), under_sand_at10(), 1n+a, d, under_sand_ok9(), under_sand_stops10(a, d))

def under_sand_stops8(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at8(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in8(), under_sand_at8(), under_sand_at9(), 1n+a, d, under_sand_ok8(), under_sand_stops9(a, d))

def under_sand_stops7(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at7(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in7(), under_sand_at7(), under_sand_at8(), 1n+a, d, under_sand_ok7(), under_sand_stops8(a, d))

def under_sand_stops6(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at6(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in6(), under_sand_at6(), under_sand_at7(), 1n+a, d, under_sand_ok6(), under_sand_stops7(a, d))

def under_sand_stops5(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at5(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in5(), under_sand_at5(), under_sand_at6(), 1n+a, d, under_sand_ok5(), under_sand_stops6(a, d))

def under_sand_stops4(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at4(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in4(), under_sand_at4(), under_sand_at5(), 1n+a, d, under_sand_ok4(), under_sand_stops5(a, d))

def under_sand_stops3(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at3(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in3(), under_sand_at3(), under_sand_at4(), 1n+a, d, under_sand_ok3(), under_sand_stops4(a, d))

def under_sand_stops2(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at2(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in2(), under_sand_at2(), under_sand_at3(), 1n+a, d, under_sand_ok2(), under_sand_stops3(a, d))

def under_sand_stops1(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at1(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in1(), under_sand_at1(), under_sand_at2(), 1n+a, d, under_sand_ok1(), under_sand_stops2(a, d))

def under_sand_stops0(+a: Nat, +d: Nat) -> Any.Starves(under_sand(), under_sand_at0(), 1n+a, d):
  Any.starves_from(under_sand(), under_sand_in0(), under_sand_at0(), under_sand_at1(), 1n+a, d, under_sand_ok0(), under_sand_stops1(a, d))

# ---- From one run to every request it covers ----

# top: the largest request, in silicon a second.
def Upto(+q: R.Request, +top: R.Rate) -> Data:
  M.Both(M.Yes(Nat.is_lt(0n, R.num(T.wanted_of(q)))), R.Le(T.wanted_of(q), top))

def coal_use(q: R.Request, +top: R.Rate, +w: R.Le(T.wanted_of(q), top)) -> R.Le(L.use(M.split(q, 0n), M.Coal{}), top):
  match q:
    case R.Request{+w0, c, s}:
      E.share_small(w0, top, 0n, w)

def sand_use(q: R.Request, +top: R.Rate, +w: R.Le(T.wanted_of(q), top)) -> R.Le(L.use(M.split(q, 0n), M.Sand{}), R.scale(2n, top)):
  match q:
    case R.Request{+w0, c, s}:
      R.scale_mono(2n, M.share(w0, 0n), top, E.share_small(w0, top, 0n, w))

def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

# Both inlets may bring a rate that is enough: a and b say so.
def offered(+a: Bool, +b: Bool, +x: Bool, +y: Bool, ha: M.Yes(a), hb: M.Yes(b)) -> M.Yes((x || a) && ((y || b) && True{})):
  M.joined(x || a, (y || b) && True{}, or_right(x, a, ha), M.joined(y || b, True{}, or_right(y, b, hb), {==}))

def both_ways(+o: Bool, +h: M.Yes(o)) -> M.Yes(o && (o && True{})):
  M.joined(o, o && True{}, h, M.joined(o, True{}, h, {==}))

type Gate is Data:
  Over{}
  Under{}

def gate(g: Gate) -> B.Block:
  match g:
    case Over{}:
      B.Overflow{}
    case Under{}:
      B.Underflow{}

# ---- Above 2 a second: a plain conveyor carries 4 items ----

# A legal design's inlets bring no more than their blocks carry.
def ins_carried(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, q: R.Request,
  +ok: M.Yes(B.legal(B.Design{B.Layout{w, h, ts}, ins, outs, grid}, q))) -> M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))):
  match q:
    case R.Request{wanted, +cb, +sb}:
      +b = B.bounds(ts)
      +rest = B.outlets_ok(outs, ts, b) && (R.is_le(P.total(ins, M.Coal{}), cb) && (R.is_le(P.total(ins, M.Sand{}), sb) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) &&
        (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))))
      +i = B.inlets_ok(ins, ts, b)
      +o = B.some_outlet(outs)
      +m = Nat.is_lt(0n, B.smelters(ts))
      M.left(i, rest, M.right(o, i && rest, M.right(m, o && (i && rest), M.right(B.box_ok(b), m && (o && (i && rest)),
        M.right(B.placed(B.Design{B.Layout{w, h, ts}, ins, outs, grid}), B.box_ok(b) && (m && (o && (i && rest))), ok)))))

def halved(+x: Nat, +y: Nat, +h: M.Yes(Nat.is_le(Nat.mul(2n, x), Nat.mul(4n, y)))) -> M.Yes(Nat.is_le(x, Nat.mul(2n, y))):
  Obj.cancel_le(x, Nat.mul(2n, y), 2n, {==},
    (%Equal.sym(Nat, Nat.mul(Nat.mul(2n, y), 2n), Nat.mul(2n, Nat.mul(2n, y)), A.mul_comm(Nat.mul(2n, y), 2n)) : M.Yes(Nat.is_le(Nat.mul(x, 2n), _));
     %A.mul_assoc(2n, 2n, y) : M.Yes(Nat.is_le(Nat.mul(x, 2n), _));
     %A.mul_comm(2n, x) : M.Yes(Nat.is_le(_, Nat.mul(4n, y)));
     h))

def two_at_most(q: R.Request, +h: R.Le(L.use(M.split(q, 0n), M.Sand{}), R.Rate{4n, 0n})) -> R.Le(T.wanted_of(q), R.Rate{2n, 0n}):
  match q:
    case R.Request{R.Rate{+n, +p}, c, s}:
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) : M.Yes(Nat.is_le(_, Nat.mul(2n, 1n+p)))
      halved(n, 1n+p, (%A.add_zero(p) : M.Yes(Nat.is_le(Nat.mul(2n, n), Nat.mul(4n, 1n+_)));
        %A.mul_one(Nat.mul(2n, n)) : M.Yes(Nat.is_le(_, Nat.mul(4n, 1n+Nat.add(p, 0n)))); h))

def sand_on_belt(+g: B.Block, +q: R.Request, +r: R.Rate, +t: R.Rate, +ok: M.Yes(L.legal(print(g, M.Sand{}, M.Coal{}, r, t), M.split(q, 0n))),
  +c: M.Yes(R.is_le(r, R.Rate{4n, 0n}))) -> R.Le(T.wanted_of(q), R.Rate{2n, 0n}):
  +d = print(g, M.Sand{}, M.Coal{}, r, t)
  +u = L.use(M.split(q, 0n), M.Sand{})
  +all = P.total(L.inlets(d), M.Sand{})
  +few = B.minimal(B.inlets_of(L.inlets(d), M.Sand{}), u) && Nat.is_le(L.slack(L.inlets(d), M.Sand{}), 1n)
  +en = L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, 0n), M.Coal{}))
  +e = {M.left(R.is_le(u, all), few, M.right(en, R.is_le(u, all) && few, M.right(B.legal(d, M.split(q, 0n)), en && (R.is_le(u, all) && few), ok))) : M.Yes(R.is_le(u, all))}
  +e2 = {(%E.add_none(r) : R.Le(u, _); e) : R.Le(u, r)}
  two_at_most(q, R.trans(u, r, R.Rate{4n, 0n}, e2, c))

def belt_carries(g: Gate, +q: R.Request, +r: R.Rate, +t: R.Rate, +ok: M.Yes(L.legal(print(gate(g), M.Sand{}, M.Coal{}, r, t), M.split(q, 0n)))) -> M.Yes(R.is_le(r, R.Rate{4n, 0n})):
  match g:
    case Over{}:
      M.left(R.is_le(r, R.Rate{4n, 0n}), R.is_le(t, R.Rate{11n, 0n}) && True{},
        ins_carried(3n, 4n, B.tiles_of(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), L.inlets(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}], M.split(q, 0n),
          M.left(B.legal(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), M.split(q, 0n)),
            (L.enough(L.inlets(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), M.Coal{}, L.use(M.split(q, 0n), M.Coal{})) && L.enough(L.inlets(print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t)), M.Sand{}, L.use(M.split(q, 0n), M.Sand{}))), ok)))
    case Under{}:
      M.left(R.is_le(r, R.Rate{4n, 0n}), R.is_le(t, R.Rate{11n, 0n}) && True{},
        ins_carried(3n, 4n, B.tiles_of(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), L.inlets(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}], M.split(q, 0n),
          M.left(B.legal(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), M.split(q, 0n)),
            (L.enough(L.inlets(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), M.Coal{}, L.use(M.split(q, 0n), M.Coal{})) && L.enough(L.inlets(print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t)), M.Sand{}, L.use(M.split(q, 0n), M.Sand{}))), ok)))

# Coal at an overflow gate: up to 11/7 silicon a second.
def over_low_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{11n, 6n})) -> Any.Fails(q, print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{22n, 6n}, R.Rate{11n, 6n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{22n, 6n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{11n, 6n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{22n, 6n}) || u0) && ((R.is_le(t, R.Rate{11n, 6n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{22n, 6n}), R.is_le(t, R.Rate{11n, 6n}), sand_use(w, R.Rate{11n, 6n}, y), coal_use(w, R.Rate{11n, 6n}, y))),
              (B.no_luck(), Inl{over_coal_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

# Coal at an underflow gate: up to 11/7 silicon a second.
def under_low_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{11n, 6n})) -> Any.Fails(q, print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{22n, 6n}, R.Rate{11n, 6n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{22n, 6n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{11n, 6n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{22n, 6n}) || u0) && ((R.is_le(t, R.Rate{11n, 6n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{22n, 6n}), R.is_le(t, R.Rate{11n, 6n}), sand_use(w, R.Rate{11n, 6n}, y), coal_use(w, R.Rate{11n, 6n}, y))),
              (B.no_luck(), Inl{under_coal_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

# Sand at an overflow gate: every request of one or two smelters.
def over_sand_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{3n, 0n})) -> Any.Fails(q, print(B.Overflow{}, M.Coal{}, M.Sand{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Overflow{}, M.Coal{}, M.Sand{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{3n, 0n}, R.Rate{6n, 0n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{3n, 0n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{6n, 0n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{3n, 0n}) || u0) && ((R.is_le(t, R.Rate{6n, 0n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{3n, 0n}), R.is_le(t, R.Rate{6n, 0n}), coal_use(w, R.Rate{3n, 0n}, y), sand_use(w, R.Rate{3n, 0n}, y))),
              (B.no_luck(), Inl{over_sand_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

# Sand at an underflow gate: every request of one or two smelters.
def under_sand_fails(q: R.Request, +r: R.Rate, +t: R.Rate, +h: Upto(q, R.Rate{3n, 0n})) -> Any.Fails(q, print(B.Underflow{}, M.Coal{}, M.Sand{}, r, t), 1n):
  match q:
    case R.Request{R.Rate{+a, +p}, +c, +s}:
      match a:
        case 0n:
          (x, y) = h
          Empty.absurd(Any.Fails(R.Request{R.Rate{0n, p}, c, s}, print(B.Underflow{}, M.Coal{}, M.Sand{}, r, t), 1n), M.clash(x))
        case 1n+b:
          (+x, +y) = h
          +w = {R.Request{R.Rate{1n+b, p}, c, s} : R.Request}
          +rs = {[R.Rate{3n, 0n}, R.Rate{6n, 0n}] : +List<R.Rate>}
          +u0 = R.is_le(L.use(M.split(w, 0n), M.Coal{}), R.Rate{3n, 0n})
          +u1 = R.is_le(L.use(M.split(w, 0n), M.Sand{}), R.Rate{6n, 0n})
          (rs, (rs, (both_ways((R.is_le(r, R.Rate{3n, 0n}) || u0) && ((R.is_le(t, R.Rate{6n, 0n}) || u1) && True{}),
            offered(u0, u1, R.is_le(r, R.Rate{3n, 0n}), R.is_le(t, R.Rate{6n, 0n}), coal_use(w, R.Rate{3n, 0n}, y), sand_use(w, R.Rate{3n, 0n}, y))),
              (B.no_luck(), Inl{under_sand_stops0(b, Nat.mul(1n+Nat.add(p, Nat.mul(59n, 1n+p)), 1n))}))))

# Coal at the gate: no request up to 11/7 silicon a second is met, whatever
# rates r and t the inlets are connected for.
law coal_low:
  for g: Gate
  for +q: R.Request
  for +r: R.Rate
  for +t: R.Rate
  for +h: Upto(q, R.Rate{11n, 6n})
  for w: Rule.works(q, print(gate(g), M.Sand{}, M.Coal{}, r, t), 1n)
  Empty

def coal_low(g, q, r, t, h, w):
  match g:
    case Over{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Overflow{}, M.Sand{}, M.Coal{}, r, t), 1n, over_low_fails(q, r, t, h), k)
    case Under{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Underflow{}, M.Sand{}, M.Coal{}, r, t), 1n, under_low_fails(q, r, t, h), k)

# Sand at the gate: no request up to 3 silicon a second is met.
law sand_all:
  for g: Gate
  for +q: R.Request
  for +r: R.Rate
  for +t: R.Rate
  for +h: Upto(q, R.Rate{3n, 0n})
  for w: Rule.works(q, print(gate(g), M.Coal{}, M.Sand{}, r, t), 1n)
  Empty

def sand_all(g, q, r, t, h, w):
  match g:
    case Over{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Overflow{}, M.Coal{}, M.Sand{}, r, t), 1n, over_sand_fails(q, r, t, h), k)
    case Under{}:
      (ok, k) = w
      Any.fails_not(q, print(B.Underflow{}, M.Coal{}, M.Sand{}, r, t), 1n, under_sand_fails(q, r, t, h), k)

# Coal at the gate: a request that is met is at most 2 silicon a second.
law coal_high:
  for +g: Gate
  for +q: R.Request
  for +r: R.Rate
  for +t: R.Rate
  for w: Rule.works(q, print(gate(g), M.Sand{}, M.Coal{}, r, t), 1n)
  R.Le(T.wanted_of(q), R.Rate{2n, 0n})

def coal_high(g, q, r, t, w):
  (+ok, k) = w
  sand_on_belt(gate(g), q, r, t, ok, belt_carries(g, q, r, t, ok))
