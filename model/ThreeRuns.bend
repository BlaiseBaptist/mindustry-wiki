import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Law.bend as L
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./Ports.bend as P
import ./Rate.bend as R
import ./Stock.bend as St
import ./Timing.bend as T

# The 6x3 print for three smelters runs and keeps running, for every request up
# to its full 4.5 silicon a second, every supply at or above what the request
# uses, every neighbour order, and both timings.
#
#     N O . . I .     smelters: 0 left, 4 top middle, 3 right (2x2 each)
#     A A B B C C     1, 2: underflow gates; coal comes up into 1, sand into 2
#     A A 1 2 C C     6: titanium conveyor north, for 0 and 4
#                     7: inverted sorter (I), 10: the belt behind it, for 3
#     8, 9: the belts outside that bring coal and sand; 11, 12: empty; 13, 14: sinks

# ---- The print ----

# The layout and the ports are Table.bend's three_fed.
def three_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, coal},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, sand}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

# ---- What it compiles to ----

def way(+k: Nat, +d: Game.Rot) -> B.Way:
  B.Way{k, d}

def base_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.North{}}]

def base_c() -> +List<B.Way>:
  [B.Way{2n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}]

def base_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]

# The neighbours of smelter k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def gain(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      536870912
    case M.Nominal{}:
      40

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def gate(+k: B.Valve, +near: B.Four) -> B.Part:
  B.Gate{k, None{}, near}

def belt(+s: U32, +to: Nat, +aligned: Bool) -> B.Part:
  B.Track{s, False{}, Game.North{}, Some{to}, aligned}

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [B.Oven{True{}, gain(t), full(t), near(l, 0n, base_a())},
   gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}),
   gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}),
   B.Oven{True{}, gain(t), full(t), near(l, 3n, base_c())},
   B.Oven{True{}, gain(t), full(t), near(l, 4n, base_b())},
   B.Fixed{},
   belt(fast(), 13n, False{}),
   gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}),
   belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}),
   belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}]

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(parts(t, l), Some{8n}, Game.North{}, 11n, coal, Some{9n}, Game.North{}, 12n, sand)

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_state() -> B.State:
  B.State{[new_smelt(), new_flips(), new_flips(), new_smelt(), new_smelt(), B.Still{}, new_belt(), new_flips(),
     new_belt(), new_belt(), new_belt(), new_belt(), new_belt(), B.Still{}, B.Still{}],
    [0n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n], [0n, 0n], 0n, False{}, False{}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def site() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Underflow{}, 6n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Underflow{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 6n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 4n, 6n, Game.East{}, None{}, None{}, [Game.Link{8n, 4n}, Game.Link{6n, 5n}]},
   B.Tile{B.Titanium{}, 5n, 6n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Inverted{}, 8n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Titanium{}, 6n, 3n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Titanium{}, 7n, 3n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 8n, 7n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 6n, 2n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 7n, 2n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Void{}, 5n, 7n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Void{}, 8n, 8n, Game.North{}, None{}, None{}, []}]

def road(+s: U32, +x: B.Four) -> B.Part:
  B.track(s, False{}, Game.North{}, B.pick4(x, Game.North{}), site())

# The start, with the sides of the gates and belts as they are looked up.
def raw(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +x1: B.Four, +x2: B.Four, +x6: B.Four, +x7: B.Four, +x8: B.Four, +x9: B.Four, +x10: B.Four, +x11: B.Four, +x12: B.Four) -> B.Live:
  B.Live{Be.fed_plant([B.Oven{True{}, gain(t), full(t), near(l, 0n, base_a())}, gate(B.Under{}, x1), gate(B.Under{}, x2),
     B.Oven{True{}, gain(t), full(t), near(l, 3n, base_c())}, B.Oven{True{}, gain(t), full(t), near(l, 4n, base_b())}, B.Fixed{}, road(fast(), x6),
     gate(B.Invert{}, x7), road(fast(), x8), road(fast(), x9), road(slow(), x10), road(slow(), x11), road(slow(), x12), B.Sink{}, B.Sink{}],
    Some{8n}, Game.North{}, 11n, c, Some{9n}, Game.North{}, 12n, s), new_state()}

def raw_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {raw(t, B.Luck{o, u}, c, s, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, _, B.four(B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}])), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}])), B.four([B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}])), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}])), B.four([B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}]), Lu.sides_same(B.row_at(o, 10n), [B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}])), B.four([B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}]), Lu.sides_same(B.row_at(o, 11n), [B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}]), B.four([B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]))) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four([B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}]), Lu.sides_same(B.row_at(o, 12n), [B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{10n, Game.North{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{2n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.South{}}]), B.four([B.Way{7n, Game.South{}}, B.Way{14n, Game.North{}}]), B.four([B.Way{8n, Game.North{}}, B.Way{12n, Game.East{}}]), _) == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}
  {==}

# The whole print at the start, for every timing, luck and supply.
def init_is(t: M.Timing, l: B.Luck, +coal: R.Rate, +sand: R.Rate) ->
    {B.init(B.Job{three_fed(coal, sand), t, l}) == B.Live{plant(t, l, R.per_tick(coal), R.per_tick(sand)), new_state()} : B.Live}:
  match t l:
    case M.Float{} B.Luck{+o, +u}:
      raw_is(M.Float{}, o, u, R.per_tick(coal), R.per_tick(sand))
    case M.Nominal{} B.Luck{+o, +u}:
      raw_is(M.Nominal{}, o, u, R.per_tick(coal), R.per_tick(sand))
