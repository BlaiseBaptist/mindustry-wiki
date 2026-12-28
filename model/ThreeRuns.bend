import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Cycle.bend as C
import ./Drift.bend as Dr
import ./Enter.bend as En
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

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def gate(+k: B.Valve, +near: B.Four) -> B.Part:
  B.Gate{k, None{}, near}

def belt(+s: U32, +to: Nat, +aligned: Bool) -> B.Part:
  B.Track{s, False{}, Game.North{}, Some{to}, aligned}

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())},
   gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}),
   gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}),
   B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())},
   B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())},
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
  B.Live{Be.fed_plant([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, gate(B.Under{}, x1), gate(B.Under{}, x2),
     B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, road(fast(), x6),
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

# ---- The state in the proof ----

# A smelter. left: the full steps before the last of its craft. seen: visited in
# this tick, did: 1 if it worked then.
type Pot is Data:
  Pot{coal: Nat, sand: Nat, made: Nat, prog: U32, turn: Nat, left: Nat, seen: Bool, did: Nat}

def p_coal(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      coal

def p_sand(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      sand

def p_made(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      made

def p_prog(x: Pot) -> U32:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      prog

def p_turn(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      turn

def p_left(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      left

def p_seen(x: Pot) -> Bool:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      seen

def p_did(x: Pot) -> Nat:
  match x:
    case Pot{coal, sand, made, prog, turn, left, seen, did}:
      did

# A belt and the deadlines of its items.
type Strip is Data:
  Strip{load: M.Load, low: U32, nap: Nat, due: Dr.Due}

def s_load(x: Strip) -> M.Load:
  match x:
    case Strip{load, low, nap, due}:
      load

def s_low(x: Strip) -> U32:
  match x:
    case Strip{load, low, nap, due}:
      low

def s_nap(x: Strip) -> Nat:
  match x:
    case Strip{load, low, nap, due}:
      nap

def s_due(x: Strip) -> Dr.Due:
  match x:
    case Strip{load, low, nap, due}:
      due

# The print in a tick. a, b, c: smelters 0, 4, 3. out, side: belts 6 and 10. v6: belt 6
# was visited or got an item, l6: the ticks it lay empty while silicon waited.
type Z is Data:
  Z{a: Pot, b: Pot, c: Pot, f1: B.Sides, f2: B.Sides, f7: B.Sides, coal: Strip, sand: Strip, out: Strip, side: Strip, n11: Nat, n12: Nat, done: +List<Nat>, sold: Nat, v6: Bool, l6: Nat, v10: Bool, l10: Nat}

def z_a(x: Z) -> Pot:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      a

def z_b(x: Z) -> Pot:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      b

def z_c(x: Z) -> Pot:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      c

def z_f1(x: Z) -> B.Sides:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      f1

def z_f2(x: Z) -> B.Sides:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      f2

def z_f7(x: Z) -> B.Sides:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      f7

def z_coal(x: Z) -> Strip:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      coal

def z_sand(x: Z) -> Strip:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      sand

def z_out(x: Z) -> Strip:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      out

def z_side(x: Z) -> Strip:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      side

def z_n11(x: Z) -> Nat:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      n11

def z_n12(x: Z) -> Nat:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      n12

def z_done(x: Z) -> +List<Nat>:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      done

def z_sold(x: Z) -> Nat:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      sold

def z_v6(x: Z) -> Bool:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      v6

def z_l6(x: Z) -> Nat:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      l6

def z_v10(x: Z) -> Bool:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      v10

def z_l10(x: Z) -> Nat:
  match x:
    case Z{a, b, c, f1, f2, f7, coal, sand, out, side, n11, n12, done, sold, v6, l6, v10, l10}:
      l10

# What stays the same in a tick. m, owed: see Stock.bend. ac, hc, as_, hs: its a and h for
# coal and sand. pa, pb, pc: the progress at the start. o, g: one belt, one gap.
type Env is Data:
  Env{t: M.Timing, l: B.Luck, k: B.Tick, m: Nat, owed: Nat, ac: Nat, hc: Nat, as_: Nat, hs: Nat, h0: Nat, pa: U32, pb: U32, pc: U32, o: U32, g: U32, v: Nat, u: Nat, lag: Nat}

def e_t(x: Env) -> M.Timing:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      t

def e_l(x: Env) -> B.Luck:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      l

def e_k(x: Env) -> B.Tick:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      k

def e_m(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      m

def e_owed(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      owed

def e_ac(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      ac

def e_hc(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      hc

def e_as_(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      as_

def e_hs(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      hs

def e_h0(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      h0

def e_pa(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      pa

def e_pb(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      pb

def e_pc(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      pc

def e_o(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      o

def e_g(x: Env) -> U32:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      g

def e_v(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      v

def e_u(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      u

def e_lag(x: Env) -> Nat:
  match x:
    case Env{t, l, k, m, owed, ac, hc, as_, hs, h0, pa, pb, pc, o, g, v, u, lag}:
      lag

def smelt(+p: Pot) -> B.Cell:
  B.Smelt{p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p)}

def flips(+f: B.Sides) -> B.Cell:
  B.Flips{B.bit(f, Game.East{}), B.bit(f, Game.North{}), B.bit(f, Game.West{}), B.bit(f, Game.South{})}

def belt_of(+s: Strip) -> B.Cell:
  B.Belt{s_load(s), s_low(s), s_nap(s)}

def bare(+n: Nat) -> B.Cell:
  B.Belt{M.Empty{}, M.one(), n}

def board(+a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat) -> +List<B.Cell>:
  [smelt(a), flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}]

def cells(+z: Z) -> +List<B.Cell>:
  board(z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z))

def work_at(+z: Z, +todo: +List<Nat>) -> B.Work:
  B.Work{cells(z), z_done(z), todo, z_sold(z), False{}, False{}}

def plan(+e: Env) -> +List<B.Part>:
  parts(e_t(e), e_l(e))

# ---- The facts ----

def three(+x: Nat, +y: Nat, +w: Nat) -> Nat:
  Nat.add(x, Nat.add(y, w))

def works(+z: Z) -> Nat:
  three(p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)))

def seens(+z: Z) -> Nat:
  three(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), M.ones(p_seen(z_c(z))))

def lefts(+z: Z) -> Nat:
  three(p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)))

def items(+x: Nat, +y: Nat, +w: Nat, +n: Nat) -> Nat:
  Nat.add(x, Nat.add(y, Nat.add(w, n)))

# The work the print holds as coal, and as sand.
def coal_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), lefts(z))

def sand_x(+z: Z) -> Nat:
  Nat.add(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), lefts(z))

# A smelter not yet seen stands as at the start; one seen made a full step or none.
def Shift(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32) -> Data:
  match seen:
    case False{}:
      M.Both({did == 0n : Nat}, {p == p0 : U32})
    case True{}:
      St.OneOf(M.Both({did == 1n : Nat}, {p == T.pace(t, p0) : U32}), M.Both({did == 0n : Nat}, {p == p0 : U32}))

def PotOk(+t: M.Timing, +p0: U32, +p: Pot) -> Data:
  M.Both(T.Le(p_coal(p), 10n), M.Both(T.Le(p_sand(p), 10n), M.Both(Cr.Craft(t, p_left(p), p_prog(p)), Shift(t, p_seen(p), p_did(p), p0, p_prog(p)))))

def potok_coal(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_coal(p), 10n):
  (x0, (x1, (x2, x3))) = all
  x0

def potok_sand(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> T.Le(p_sand(p), 10n):
  (x0, (x1, (x2, x3))) = all
  x1

def potok_craft(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> Cr.Craft(t, p_left(p), p_prog(p)):
  (x0, (x1, (x2, x3))) = all
  x2

def potok_shift(+t: M.Timing, +p0: U32, +p: Pot, all: PotOk(t, p0, p)) -> Shift(t, p_seen(p), p_did(p), p0, p_prog(p)):
  (x0, (x1, (x2, x3))) = all
  x3

# Every smelter seen so far worked, or the print is short of coal or of sand.
def Stall(+seen: Nat, +did: Nat, +cx: Nat, +sx: Nat) -> Data:
  St.OneOf(T.Le(seen, did), St.OneOf(T.Le(cx, 1037n), T.Le(sx, 597n)))

# A belt's own facts. v, c, j: Drift.bend's.
def Lane(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip) -> Data:
  M.Both(Dr.Row(o, v, c, it, s_due(s), s_load(s)), M.Both(T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c)), St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat})))

def lane_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> Dr.Row(o, v, c, it, s_due(s), s_load(s)):
  (x0, (x1, x2)) = all
  x0

def lane_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> T.Le(Dr.rear(s_due(s)), 1n+Dr.roof(Dr.many(s_due(s)), j, c)):
  (x0, (x1, x2)) = all
  x1

def lane_nap(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +s: Strip, all: Lane(o, v, c, j, it, s)) -> St.OneOf({Dr.many(s_due(s)) == 0n : Nat}, {s_nap(s) == 0n : Nat}):
  (x0, (x1, x2)) = all
  x2

# An inlet's belt: seen by this tick, or still to be seen. a, h, y: Stock.bend's.
def Drawing(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Strip, +ahead: Nat) -> Data:
  St.OneOf(M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s))), {s_low(s) == Dr.lowest(s_load(s)) : U32}),
    M.Both(St.Going(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 8n, Dr.rear(s_due(s))), T.Le(1n, ahead)))

def Phase(v: Bool, +l: Nat, +many: Nat, +ahead: Nat) -> Data:
  match v:
    case True{}:
      {l == 0n : Nat}
    case False{}:
      St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ahead)))

# An outlet's belt. held: what the silicon waiting for it weighs, spare: what the crafts leave.
def Outlet(+e: Env, +k: Nat, +s: Strip, +v: Bool, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat) -> Data:
  M.Both(St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(s))), T.Le(1n, Dr.rear(s_due(s)))), M.Both({Dr.many(s_due(s)) == 0n : Nat}, {s_low(s) == M.one() : U32})), M.Both(T.Le(Nat.add(Nat.mul(k, Dr.rear(s_due(s))), Nat.add(held, Nat.mul(k, M.ones(v)))), Nat.add(spare, Nat.mul(k, l))), M.Both(Phase(v, l, Dr.many(s_due(s)), ahead), T.Le(l, e_lag(e)))))

def outlet_low(+e: Env, +k: Nat, +s: Strip, +v: Bool, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat, all: Outlet(e, k, s, v, l, held, spare, ahead)) -> St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(s))), T.Le(1n, Dr.rear(s_due(s)))), M.Both({Dr.many(s_due(s)) == 0n : Nat}, {s_low(s) == M.one() : U32})):
  (x0, (x1, (x2, x3))) = all
  x0

def outlet_pot(+e: Env, +k: Nat, +s: Strip, +v: Bool, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat, all: Outlet(e, k, s, v, l, held, spare, ahead)) -> T.Le(Nat.add(Nat.mul(k, Dr.rear(s_due(s))), Nat.add(held, Nat.mul(k, M.ones(v)))), Nat.add(spare, Nat.mul(k, l))):
  (x0, (x1, (x2, x3))) = all
  x1

def outlet_phase(+e: Env, +k: Nat, +s: Strip, +v: Bool, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat, all: Outlet(e, k, s, v, l, held, spare, ahead)) -> Phase(v, l, Dr.many(s_due(s)), ahead):
  (x0, (x1, (x2, x3))) = all
  x2

def outlet_lag(+e: Env, +k: Nat, +s: Strip, +v: Bool, +l: Nat, +held: Nat, +spare: Nat, +ahead: Nat, all: Outlet(e, k, s, v, l, held, spare, ahead)) -> T.Le(l, e_lag(e)):
  (x0, (x1, (x2, x3))) = all
  x3

# On a tick of the timer a smelter seen has no silicon left, or its belt has some.
def Timer(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +rear: Nat) -> Data:
  match fire seen:
    case True{} True{}:
      St.OneOf({made == 0n : Nat}, St.OneOf({v == True{} : Bool}, T.Le(1n, rear)))
    case _ _:
      Unit

def silicon(+z: Z) -> Nat:
  Nat.add(three(p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z))), three(Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z)))

# Under Nominal: no work is lost.
def Kept(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 117n))

def known(k: Nat) -> Bool:
  match k:
    case 0n:
      True{}
    case 1n:
      False{}
    case 2n:
      False{}
    case 3n:
      True{}
    case 4n:
      True{}
    case 5n:
      False{}
    case 6n:
      True{}
    case 7n:
      False{}
    case 8n:
      True{}
    case 9n:
      True{}
    case 10n:
      True{}
    case 11n:
      True{}
    case 12n:
      True{}
    case 13n:
      True{}
    case 14n:
      True{}
    case o:
      False{}

def nods(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

def dozing(+z: Z) -> Nat:
  Nat.add(nods(s_nap(z_coal(z))), Nat.add(nods(s_nap(z_sand(z))), Nat.add(nods(s_nap(z_out(z))), Nat.add(nods(s_nap(z_side(z))), Nat.add(nods(z_n11(z)), nods(z_n12(z)))))))

# The update list: every smelter once, every belt listed or asleep, n visits enough.
def Ord(+n: Nat, +z: Z, +todo: +List<Nat>) -> Data:
  M.Both({Or.tally(z_done(z), 0n) == M.ones(p_seen(z_a(z))) : Nat}, M.Both({Nat.add(Or.tally(todo, 0n), M.ones(p_seen(z_a(z)))) == 1n : Nat}, M.Both({Or.tally(z_done(z), 4n) == M.ones(p_seen(z_b(z))) : Nat}, M.Both({Nat.add(Or.tally(todo, 4n), M.ones(p_seen(z_b(z)))) == 1n : Nat}, M.Both({Or.tally(z_done(z), 3n) == M.ones(p_seen(z_c(z))) : Nat}, M.Both({Nat.add(Or.tally(todo, 3n), M.ones(p_seen(z_c(z)))) == 1n : Nat}, M.Both(T.Le(1n, Nat.add(Or.tally(todo, 8n), Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z)))))), M.Both(T.Le(1n, Nat.add(Or.tally(todo, 9n), Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z)))))), M.Both(T.Le(1n, Nat.add(Or.tally(todo, 6n), Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z)))))), M.Both(T.Le(1n, Nat.add(Or.tally(todo, 10n), Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z)))))), M.Both(Or.All(~known, todo), M.Both(Or.All(~known, z_done(z)), M.Both(T.Le(Nat.add(M.len(todo), Nat.add(M.len(z_done(z)), dozing(z))), 11n), T.Le(Nat.add(dozing(z), Nat.mul(2n, M.len(todo))), n))))))))))))))

def ord_da(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Or.tally(z_done(z), 0n) == M.ones(p_seen(z_a(z))) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x0

def ord_qa(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Nat.add(Or.tally(todo, 0n), M.ones(p_seen(z_a(z)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x1

def ord_db(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Or.tally(z_done(z), 4n) == M.ones(p_seen(z_b(z))) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x2

def ord_qb(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Nat.add(Or.tally(todo, 4n), M.ones(p_seen(z_b(z)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x3

def ord_dc(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Or.tally(z_done(z), 3n) == M.ones(p_seen(z_c(z))) : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x4

def ord_qc(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> {Nat.add(Or.tally(todo, 3n), M.ones(p_seen(z_c(z)))) == 1n : Nat}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x5

def ord_in_coal(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 8n), Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x6

def ord_in_sand(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 9n), Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x7

def ord_in_out(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 6n), Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x8

def ord_in_side(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(1n, Nat.add(Or.tally(todo, 10n), Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z)))))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x9

def ord_todo(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> Or.All(~known, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x10

def ord_done(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> Or.All(~known, z_done(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x11

def ord_len(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(M.len(todo), Nat.add(M.len(z_done(z)), dozing(z))), 11n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x12

def ord_fuel(+n: Nat, +z: Z, +todo: +List<Nat>, all: Ord(n, z, todo)) -> T.Le(Nat.add(dozing(z), Nat.mul(2n, M.len(todo))), n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, x13))))))))))))) = all
  x13

# All that holds before every visit of a tick, with n visits enough for the rest.
def Facts(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>) -> Data:
  M.Both(PotOk(e_t(e), e_pa(e), z_a(z)), M.Both(PotOk(e_t(e), e_pb(e), z_b(z)), M.Both(PotOk(e_t(e), e_pc(e), z_c(z)), M.Both(Stall(seens(z), works(z), coal_x(z), sand_x(z)), M.Both(St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(z), 1037n)), M.Both(Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z)), M.Both(Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z)), M.Both(Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z)), M.Both(Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z)), M.Both(Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(todo, 8n)), M.Both(Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(todo, 9n)), M.Both(Outlet(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(todo, 6n)), M.Both(Outlet(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(todo, 10n)), M.Both(Timer(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v6(z), Dr.rear(s_due(z_out(z)))), M.Both(Timer(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v6(z), Dr.rear(s_due(z_out(z)))), M.Both(Timer(B.fire_of(e_k(e)), p_seen(z_c(z)), p_made(z_c(z)), z_v10(z), Dr.rear(s_due(z_side(z)))), M.Both(Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z)), Ord(n, z, todo))))))))))))))))))

def facts_a(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pa(e), z_a(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x0

def facts_b(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pb(e), z_b(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x1

def facts_c(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> PotOk(e_t(e), e_pc(e), z_c(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x2

def facts_stall(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Stall(seens(z), works(z), coal_x(z), sand_x(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x3

def facts_warm(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(z), 1037n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x4

def facts_coal(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x5

def facts_sand(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x6

def facts_out(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x7

def facts_side(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x8

def facts_ci(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(todo, 8n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x9

def facts_si(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(todo, 9n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x10

def facts_o6(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Outlet(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(todo, 6n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x11

def facts_o10(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Outlet(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(todo, 10n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x12

def facts_ta(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Timer(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v6(z), Dr.rear(s_due(z_out(z)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x13

def facts_tb(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Timer(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v6(z), Dr.rear(s_due(z_out(z)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x14

def facts_tc(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Timer(B.fire_of(e_k(e)), p_seen(z_c(z)), p_made(z_c(z)), z_v10(z), Dr.rear(s_due(z_side(z)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x15

def facts_kept(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Kept(e_t(e), e_h0(e), works(z), lefts(z), silicon(z)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x16

def facts_ord(+e: Env, +n: Nat, +z: Z, +todo: +List<Nat>, all: Facts(e, n, z, todo)) -> Ord(n, z, todo):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, (x12, (x13, (x14, (x15, (x16, x17))))))))))))))))) = all
  x17

# The two speeds of belt, and the timer's wait.
def Gear(+e: Env) -> Data:
  M.Both(Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n), M.Both(Dr.Wide(e_o(e), e_v(e), 5n, 12n), M.Both(Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n), M.Both(Dr.Wide(e_o(e), e_u(e), 12n, 28n), M.Both(T.Le(e_lag(e), 4n), M.Both(St.Fits(e_m(e), e_owed(e), 40n, 1237n), St.Fits(e_m(e), e_owed(e), 20n, 697n)))))))

def gear_fast(+e: Env, all: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 43003360, e_v(e), 5n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x0

def gear_wide(+e: Env, all: Gear(e)) -> Dr.Wide(e_o(e), e_v(e), 5n, 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x1

def gear_slow(+e: Env, all: Gear(e)) -> Dr.Speed(e_o(e), e_g(e), 18790482, e_u(e), 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x2

def gear_broad(+e: Env, all: Gear(e)) -> Dr.Wide(e_o(e), e_u(e), 12n, 28n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x3

def gear_lag(+e: Env, all: Gear(e)) -> T.Le(e_lag(e), 4n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x4

def gear_fits_c(+e: Env, all: Gear(e)) -> St.Fits(e_m(e), e_owed(e), 40n, 1237n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x5

def gear_fits_s(+e: Env, all: Gear(e)) -> St.Fits(e_m(e), e_owed(e), 20n, 697n):
  (x0, (x1, (x2, (x3, (x4, (x5, x6)))))) = all
  x6

def Holds(+e: Env, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Z, +z => Sigma<&2, &2, +List<Nat>, +todo => M.Both({w == work_at(z, todo) : B.Work}, M.Both(Gear(e), Facts(e, n, z, todo)))>>


# ---- Flip bits ----

def Peeled(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, +ds: +List<B.Cell>) -> Type:
  &d:B.Cell -> &es:+List<B.Cell> -> ({ds == Con{d, es} : +List<B.Cell>} & M.Both(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es)))

def peel(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, ds: +List<B.Cell>, +a: Mo.Flipped(Con{p, ps}, Con{c, cs}, ds)) -> Peeled(p, ps, c, cs, ds):
  match ds:
    case Nil{}:
      Empty.absurd(Peeled(p, ps, c, cs, Nil{}), a)
    case Con{+d, +es}:
      (d, (es, ({==}, (M.fst(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es), a), M.snd(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es), a)))))

def cons_is(+ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {c == d : B.Cell}, +j: {es == cs : +List<B.Cell>}) ->
    {ds == Con{c, cs} : +List<B.Cell>}:
  %j : {ds == Con{c, _} : +List<B.Cell>}
  %Equal.sym(B.Cell, c, d, i) : {ds == Con{_, es} : +List<B.Cell>}
  h

def GateBits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def gate_bits(+k: B.Valve, +n: B.Four, d: B.Cell, +s: Mo.Sound(Some{gate(k, n)}, Some{d})) -> GateBits(d):
  match d:
    case B.Flips{+e, +n1, +w, +s1}:
      (B.Sides{e, n1, w, s1}, {==})
    case B.Belt{+y0, +y1, +y2}:
      Empty.absurd(GateBits(B.Belt{y0, y1, y2}), s)
    case B.Smelt{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(GateBits(B.Smelt{y0, y1, y2, y3, y4}), s)
    case B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}:
      Empty.absurd(GateBits(B.Held{y0, y1, y2, y3, y4, y5, y6}), s)
    case B.Lanes{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(GateBits(B.Lanes{y0, y1, y2, y3, y4}), s)
    case B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}:
      Empty.absurd(GateBits(B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}), s)
    case B.Lift{+y0, +y1, +y2}:
      Empty.absurd(GateBits(B.Lift{y0, y1, y2}), s)
    case B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}:
      Empty.absurd(GateBits(B.Tray{y0, y1, y2, y3, y4, y5}), s)
    case B.Still{}:
      Empty.absurd(GateBits(B.Still{}), s)

def Turned(+a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>) -> Data:
  Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == board(a, b, c, g1, g2, g7, s8, s9, s6, s10, n11, n12) : +List<B.Cell>}>>>

def join_14(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {B.Still{} == d : B.Cell},
  x: {es == [] : +List<B.Cell>}) ->
    {ds == [B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, B.Still{}, [], h, i, j)

def open_14(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(B.Sink{}, [], B.Still{}, [], ds)) ->
    {ds == [B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Sink{}, B.Still{}, d), Mo.Flipped([], [], es), w) : Mo.Alike(B.Sink{}, B.Still{}, d)}
  +rest = {M.snd(Mo.Alike(B.Sink{}, B.Still{}, d), Mo.Flipped([], [], es), w) : Mo.Flipped([], [], es)}
  join_14(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, Equal.sym(+List<B.Cell>, Nil{}, es, rest))

def turned_14(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Sink{}], [B.Still{}], ds)) ->
    {ds == [B.Still{}] : +List<B.Cell>}:
  open_14(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(B.Sink{}, [], B.Still{}, [], ds, fl))

def join_13(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {B.Still{} == d : B.Cell},
  x: {es == [B.Still{}] : +List<B.Cell>}) ->
    {ds == [B.Still{}, B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, B.Still{}, [B.Still{}], h, i, j)

def open_13(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(B.Sink{}, [B.Sink{}], B.Still{}, [B.Still{}], ds)) ->
    {ds == [B.Still{}, B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Sink{}, B.Still{}, d), Mo.Flipped([B.Sink{}], [B.Still{}], es), w) : Mo.Alike(B.Sink{}, B.Still{}, d)}
  +rest = {M.snd(Mo.Alike(B.Sink{}, B.Still{}, d), Mo.Flipped([B.Sink{}], [B.Still{}], es), w) : Mo.Flipped([B.Sink{}], [B.Still{}], es)}
  join_13(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_14(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_13(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Sink{}, B.Sink{}], [B.Still{}, B.Still{}], ds)) ->
    {ds == [B.Still{}, B.Still{}] : +List<B.Cell>}:
  open_13(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(B.Sink{}, [B.Sink{}], B.Still{}, [B.Still{}], ds, fl))

def join_12(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {bare(n12) == d : B.Cell},
  x: {es == [B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    {ds == [bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, bare(n12), [B.Still{}, B.Still{}], h, i, j)

def open_12(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), 9n, True{}), [B.Sink{}, B.Sink{}], bare(n12), [B.Still{}, B.Still{}], ds)) ->
    {ds == [bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), 9n, True{}), bare(n12), d), Mo.Flipped([B.Sink{}, B.Sink{}], [B.Still{}, B.Still{}], es), w) : Mo.Alike(belt(slow(), 9n, True{}), bare(n12), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), 9n, True{}), bare(n12), d), Mo.Flipped([B.Sink{}, B.Sink{}], [B.Still{}, B.Still{}], es), w) : Mo.Flipped([B.Sink{}, B.Sink{}], [B.Still{}, B.Still{}], es)}
  join_12(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_13(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_12(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  open_12(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(belt(slow(), 9n, True{}), [B.Sink{}, B.Sink{}], bare(n12), [B.Still{}, B.Still{}], ds, fl))

def join_11(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {bare(n11) == d : B.Cell},
  x: {es == [bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    {ds == [bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, bare(n11), [bare(n12), B.Still{}, B.Still{}], h, i, j)

def open_11(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), 8n, True{}), [belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], bare(n11), [bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), 8n, True{}), bare(n11), d), Mo.Flipped([belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(belt(slow(), 8n, True{}), bare(n11), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), 8n, True{}), bare(n11), d), Mo.Flipped([belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n12), B.Still{}, B.Still{}], es)}
  join_11(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_12(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_11(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  open_11(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(belt(slow(), 8n, True{}), [belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], bare(n11), [bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_10(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(s10) == d : B.Cell},
  x: {es == [bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    {ds == [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, belt_of(s10), [bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j)

def open_10(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(belt(slow(), 14n, False{}), [belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s10), [bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(slow(), 14n, False{}), belt_of(s10), d), Mo.Flipped([belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(belt(slow(), 14n, False{}), belt_of(s10), d)}
  +rest = {M.snd(Mo.Alike(belt(slow(), 14n, False{}), belt_of(s10), d), Mo.Flipped([belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_10(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_11(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_10(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  open_10(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(belt(slow(), 14n, False{}), [belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s10), [bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_9(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(s9) == d : B.Cell},
  x: {es == [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    {ds == [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, belt_of(s9), [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j)

def open_9(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(belt(fast(), 2n, False{}), [belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s9), [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(fast(), 2n, False{}), belt_of(s9), d), Mo.Flipped([belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(belt(fast(), 2n, False{}), belt_of(s9), d)}
  +rest = {M.snd(Mo.Alike(belt(fast(), 2n, False{}), belt_of(s9), d), Mo.Flipped([belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_9(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_10(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_9(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  open_9(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(belt(fast(), 2n, False{}), [belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s9), [belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_8(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(s8) == d : B.Cell},
  x: {es == [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    {ds == [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  +j = x
  cons_is(ds, d, es, belt_of(s8), [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j)

def open_8(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(belt(fast(), 1n, False{}), [belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s8), [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(fast(), 1n, False{}), belt_of(s8), d), Mo.Flipped([belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(belt(fast(), 1n, False{}), belt_of(s8), d)}
  +rest = {M.snd(Mo.Alike(belt(fast(), 1n, False{}), belt_of(s8), d), Mo.Flipped([belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_8(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_9(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_8(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    {ds == [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}:
  open_8(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(belt(fast(), 1n, False{}), [belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s8), [belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +q: B.Sides, +i: {flips(q) == d : B.Cell},
  x: {es == [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  +j = x
  (q, cons_is(ds, d, es, flips(q), [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))

def bits_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, gb: GateBits(d),
  x: {es == [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+q, i0) = gb
  +i = i0
  join_7(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, q, i, x)

def open_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), [belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], flips(f7), [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), flips(f7), d), Mo.Flipped([belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), flips(f7), d)}
  +rest = {M.snd(Mo.Alike(gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), flips(f7), d), Mo.Flipped([belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  bits_7(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, gate_bits(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}, d, M.snd(Mo.Sound(Some{gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}})}, Some{flips(f7)}), Mo.Sound(Some{gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}})}, Some{d}), one)), turned_8(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_7(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  open_7(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), [belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], flips(f7), [belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_6(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {belt_of(s6) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g7 => {es == [flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+g7, j0) = x
  +j = j0
  (g7, cons_is(ds, d, es, belt_of(s6), [flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))

def open_6(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(belt(fast(), 13n, False{}), [gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s6), [flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(belt(fast(), 13n, False{}), belt_of(s6), d), Mo.Flipped([gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(belt(fast(), 13n, False{}), belt_of(s6), d)}
  +rest = {M.snd(Mo.Alike(belt(fast(), 13n, False{}), belt_of(s6), d), Mo.Flipped([gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_6(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_7(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_6(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  open_6(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(belt(fast(), 13n, False{}), [gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], belt_of(s6), [flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_5(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {B.Still{} == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g7 => {es == [belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+g7, j0) = x
  +j = j0
  (g7, cons_is(ds, d, es, B.Still{}, [belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))

def open_5(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(B.Fixed{}, [belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], B.Still{}, [belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Fixed{}, B.Still{}, d), Mo.Flipped([belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(B.Fixed{}, B.Still{}, d)}
  +rest = {M.snd(Mo.Alike(B.Fixed{}, B.Still{}, d), Mo.Flipped([belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_5(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_6(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_5(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  open_5(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(B.Fixed{}, [belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], B.Still{}, [belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_4(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {smelt(b) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g7 => {es == [B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+g7, j0) = x
  +j = j0
  (g7, cons_is(ds, d, es, smelt(b), [B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))

def open_4(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, [B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], smelt(b), [B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, smelt(b), d), Mo.Flipped([B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, smelt(b), d)}
  +rest = {M.snd(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, smelt(b), d), Mo.Flipped([B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_4(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_5(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_4(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  open_4(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, [B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], smelt(b), [B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {smelt(c) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g7 => {es == [smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+g7, j0) = x
  +j = j0
  (g7, cons_is(ds, d, es, smelt(c), [smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))

def open_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], smelt(c), [smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, smelt(c), d), Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, smelt(c), d)}
  +rest = {M.snd(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, smelt(c), d), Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_3(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_4(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_3(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>:
  open_3(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], smelt(c), [smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +q: B.Sides, +i: {flips(q) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g7 => {es == [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>:
  (+g7, j0) = x
  +j = j0
  (q, (g7, cons_is(ds, d, es, flips(q), [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j)))

def bits_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, gb: GateBits(d),
  x: Sigma<&2, &2, B.Sides, +g7 => {es == [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>) ->
    Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>:
  (+q, i0) = gb
  +i = i0
  join_2(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, q, i, x)

def open_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], flips(f2), [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), flips(f2), d), Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), flips(f2), d)}
  +rest = {M.snd(Mo.Alike(gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), flips(f2), d), Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  bits_2(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, gate_bits(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}, d, M.snd(Mo.Sound(Some{gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}})}, Some{flips(f2)}), Mo.Sound(Some{gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}})}, Some{d}), one)), turned_3(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_2(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>:
  open_2(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), [B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], flips(f2), [smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +q: B.Sides, +i: {flips(q) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {es == [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  (+g2, x0) = x
  (+g7, j0) = x0
  +j = j0
  (q, (g2, (g7, cons_is(ds, d, es, flips(q), [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))))

def bits_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, gb: GateBits(d),
  x: Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {es == [flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  (+q, i0) = gb
  +i = i0
  join_1(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, q, i, x)

def open_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), [gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], flips(f1), [flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), flips(f1), d), Mo.Flipped([gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), flips(f1), d)}
  +rest = {M.snd(Mo.Alike(gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), flips(f1), d), Mo.Flipped([gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  bits_1(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, gate_bits(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}, d, M.snd(Mo.Sound(Some{gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}})}, Some{flips(f1)}), Mo.Sound(Some{gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}})}, Some{d}), one)), turned_2(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_1(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  open_1(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), [gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], flips(f1), [flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

def join_0(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {smelt(a) == d : B.Cell},
  x: Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {es == [flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(a), flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  (+g1, x0) = x
  (+g2, x1) = x0
  (+g7, j0) = x1
  +j = j0
  (g1, (g2, (g7, cons_is(ds, d, es, smelt(a), [flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], h, i, j))))

def open_0(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, x: Peeled(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, [gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], smelt(a), [flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(a), flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {M.fst(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, smelt(a), d), Mo.Flipped([gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, smelt(a), d)}
  +rest = {M.snd(Mo.Alike(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, smelt(a), d), Mo.Flipped([gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es), w) : Mo.Flipped([gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], es)}
  join_0(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, d, es, h, one, turned_1(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, es, rest))

def turned_0(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped([B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], [smelt(a), flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds)) ->
    Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => {ds == [smelt(a), flips(g1), flips(g2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(g7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}] : +List<B.Cell>}>>>:
  open_0(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, peel(B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}, [gate(B.Under{}, B.Four{Some{2n}, Some{4n}, Some{0n}, Some{8n}}), gate(B.Under{}, B.Four{Some{3n}, Some{4n}, Some{1n}, Some{9n}}), B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 3n, base_c())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 4n, base_b())}, B.Fixed{}, belt(fast(), 13n, False{}), gate(B.Invert{}, B.Four{None{}, Some{10n}, Some{4n}, Some{3n}}), belt(fast(), 1n, False{}), belt(fast(), 2n, False{}), belt(slow(), 14n, False{}), belt(slow(), 8n, True{}), belt(slow(), 9n, True{}), B.Sink{}, B.Sink{}], smelt(a), [flips(f1), flips(f2), smelt(c), smelt(b), B.Still{}, belt_of(s6), flips(f7), belt_of(s8), belt_of(s9), belt_of(s10), bare(n11), bare(n12), B.Still{}, B.Still{}], ds, fl))

# Other flip bits, and the same print.
def turned(+t: M.Timing, +l: B.Luck, +a: Pot, +b: Pot, +c: Pot, +f1: B.Sides, +f2: B.Sides, +f7: B.Sides, +s8: Strip, +s9: Strip, +s6: Strip, +s10: Strip, +n11: Nat, +n12: Nat, +ds: +List<B.Cell>, +fl: Mo.Flipped(parts(t, l), board(a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12), ds)) -> Turned(a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds):
  turned_0(t, l, a, b, c, f1, f2, f7, s8, s9, s6, s10, n11, n12, ds, fl)

# ---- A visit to an inlet's belt ----

# A visit: the print before it, and what is left to visit then.
type Here is Data:
  Here{e: Env, z: Z, rest: +List<Nat>}

def h_e(x: Here) -> Env:
  match x:
    case Here{e, z, rest}:
      e

def h_z(x: Here) -> Z:
  match x:
    case Here{e, z, rest}:
      z

def h_rest(x: Here) -> +List<Nat>:
  match x:
    case Here{e, z, rest}:
      rest

def yes_room(b: Bool, +c: B.Cell, h: {B.taken(B.guard(b, c)) == True{} : Bool}) -> {b == True{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({False{} == True{} : Bool}, A.false_true(h))

def ten_more(+x: Nat, +h: {Nat.is_lt(x, 10n) == True{} : Bool}) -> T.Le(1n+x, 10n):
  A.succ_le_of_lt(x, 10n, h)

def coal_to(+p: Pot, +x: Nat) -> Pot:
  Pot{x, p_sand(p), p_made(p), p_prog(p), p_turn(p), p_left(p), p_seen(p), p_did(p)}

def coal_all(+z: Z) -> Nat:
  items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))

def coal_board(+h: Here, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> +List<B.Cell>:
  board(coal_to(z_a(h_z(h)), x), coal_to(z_b(h_z(h)), y), coal_to(z_c(h_z(h)), u), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)))

def coal_work(+h: Here, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{coal_board(h, x, y, u, g1, g2, g7), z_done(h_z(h)), h_rest(h), z_sold(h_z(h)), False{}, False{}}

# n of the belt's items are still on it, the others are in the smelters.
def CoalSum(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat) -> Data:
  M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), M.Both(T.Le(u, 10n), M.Both(T.Le(coal_all(h_z(h)), items(x, y, u, n)), T.Le(items(x, y, u, n), coal_all(h_z(h)))))))

def coalsum_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: CoalSum(h, n, x, y, u)) -> T.Le(x, 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x0

def coalsum_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: CoalSum(h, n, x, y, u)) -> T.Le(y, 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x1

def coalsum_c(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: CoalSum(h, n, x, y, u)) -> T.Le(u, 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x2

def coalsum_up(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: CoalSum(h, n, x, y, u)) -> T.Le(coal_all(h_z(h)), items(x, y, u, n)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x3

def coalsum_down(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: CoalSum(h, n, x, y, u)) -> T.Le(items(x, y, u, n), coal_all(h_z(h))):
  (x0, (x1, (x2, (x3, x4)))) = all
  x4

def CoalOut(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +x => Sigma<&2, &2, Nat, +y => Sigma<&2, &2, Nat, +u => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => M.Both({w == coal_work(h, x, y, u, g1, g2, g7) : B.Work}, CoalSum(h, n, x, y, u))>>>>>>

def coal_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 8n, Some{1n}, Game.North{}, M.Coal{}}

def coal_in_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: CoalSum(h, 1n+n, x, y, u), +tk: {B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(h_z(h)), 1n+x)))) == True{} : Bool}) ->
    CoalOut(h, n, B.stored(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, coal_work(h, x, y, u, g1, g2, g7))):
  +e = {yes_room(Nat.is_lt(x, 10n), smelt(coal_to(z_a(h_z(h)), 1n+x)), tk) : {Nat.is_lt(x, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(x, 10n), True{}, e) : CoalOut(h, n, B.stored(B.guard(_, smelt(coal_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, coal_work(h, x, y, u, g1, g2, g7)))
  (1n+x, (y, (u, (g1, (g2, (g7, ({==}, (ten_more(x, e), (coalsum_b(h, 1n+n, x, y, u, s), (coalsum_c(h, 1n+n, x, y, u, s), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}], [p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), p_coal(z_c(h_z(h))), Dr.many(s_due(z_coal(h_z(h)))), x, y, u, n], (coalsum_up(h, 1n+n, x, y, u, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [x, y, u, n, p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), p_coal(z_c(h_z(h))), Dr.many(s_due(z_coal(h_z(h))))], (coalsum_down(h, 1n+n, x, y, u, s), Unit{}), {==}))))))))))))

def coal_in_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: CoalSum(h, 1n+n, x, y, u), +tk: {B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(h_z(h)), 1n+y)))) == True{} : Bool}) ->
    CoalOut(h, n, B.stored(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(h_z(h)), 1n+y))), False{}, Some{4n}, coal_work(h, x, y, u, g1, g2, g7))):
  +e = {yes_room(Nat.is_lt(y, 10n), smelt(coal_to(z_b(h_z(h)), 1n+y)), tk) : {Nat.is_lt(y, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(y, 10n), True{}, e) : CoalOut(h, n, B.stored(B.guard(_, smelt(coal_to(z_b(h_z(h)), 1n+y))), False{}, Some{4n}, coal_work(h, x, y, u, g1, g2, g7)))
  (x, (1n+y, (u, (g1, (g2, (g7, ({==}, (coalsum_a(h, 1n+n, x, y, u, s), (ten_more(y, e), (coalsum_c(h, 1n+n, x, y, u, s), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.K{1n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}], [p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), p_coal(z_c(h_z(h))), Dr.many(s_due(z_coal(h_z(h)))), x, y, u, n], (coalsum_up(h, 1n+n, x, y, u, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [x, y, u, n, p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), p_coal(z_c(h_z(h))), Dr.many(s_due(z_coal(h_z(h))))], (coalsum_down(h, 1n+n, x, y, u, s), Unit{}), {==}))))))))))))

def coal_in_c(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: CoalSum(h, 1n+n, x, y, u), +tk: {B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(h_z(h)), 1n+u)))) == True{} : Bool}) ->
    CoalOut(h, n, B.stored(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(h_z(h)), 1n+u))), False{}, Some{3n}, coal_work(h, x, y, u, g1, g2, g7))):
  +e = {yes_room(Nat.is_lt(u, 10n), smelt(coal_to(z_c(h_z(h)), 1n+u)), tk) : {Nat.is_lt(u, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(u, 10n), True{}, e) : CoalOut(h, n, B.stored(B.guard(_, smelt(coal_to(z_c(h_z(h)), 1n+u))), False{}, Some{3n}, coal_work(h, x, y, u, g1, g2, g7)))
  (x, (y, (1n+u, (g1, (g2, (g7, ({==}, (coalsum_a(h, 1n+n, x, y, u, s), (coalsum_b(h, 1n+n, x, y, u, s), (ten_more(u, e), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}], [p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), p_coal(z_c(h_z(h))), Dr.many(s_due(z_coal(h_z(h)))), x, y, u, n], (coalsum_up(h, 1n+n, x, y, u, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [x, y, u, n, p_coal(z_a(h_z(h))), p_coal(z_b(h_z(h))), p_coal(z_c(h_z(h))), Dr.many(s_due(z_coal(h_z(h))))], (coalsum_down(h, 1n+n, x, y, u, s), Unit{}), {==}))))))))))))

def coal_door(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: CoalSum(h, 1n+n, x, y, u), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{1n}, B.part_at(plan(h_e(h)), Some{1n}), Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}))) ->
    {Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, d) == True{} : Bool} -> CoalOut(h, n, Mo.land(d, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7)))
      (tk => coal_in_b(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inl{q}}:
      %q : {Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7)))
      (tk => coal_in_c(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7)))
      (tk => Empty.absurd(CoalOut(h, n, B.lose(coal_work(h, x, y, u, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : {Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7)))
      (tk => coal_in_b(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : {Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, _) == True{} : Bool} -> CoalOut(h, n, Mo.land(_, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7)))
      (tk => coal_in_a(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inr{Inr{Inr{Inr{q}}}}}:
      Empty.absurd({Mo.takes(coal_board(h, x, y, u, i1, i2, i7), M.Coal{}, d) == True{} : Bool} -> CoalOut(h, n, Mo.land(d, M.Coal{}, e_k(h_e(h)), coal_work(h, x, y, u, g1, g2, g7))), q)

def coal_turned(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: CoalSum(h, 1n+n, x, y, u), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  f: Turned(coal_to(z_a(h_z(h)), x), coal_to(z_b(h_z(h)), y), coal_to(z_c(h_z(h)), u), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds),
  i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{1n}, B.part_at(plan(h_e(h)), Some{1n}), Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, M.Coal{})), tk: {Mo.takes(coal_board(h, x, y, u, g1, g2, g7), M.Coal{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Coal{}, e_k(h_e(h)), Mo.recell(coal_work(h, x, y, u, g1, g2, g7), ds)) : B.Work}) -> CoalOut(h, n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Coal{}, e_k(h_e(h)), Mo.recell(coal_work(h, x, y, u, g1, g2, g7), ds)), end) : CoalOut(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, coal_board(h, x, y, u, j1, j2, j7), eq) : CoalOut(h, n, Mo.land(d, M.Coal{}, e_k(h_e(h)), Mo.recell(coal_work(h, x, y, u, g1, g2, g7), _)))
  coal_door(h, n, x, y, u, j1, j2, j7, s, g1, g2, g7, d, i, tk)

def coal_landed(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: CoalSum(h, 1n+n, x, y, u), +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Coal{}, Mo.outs(3n, plan(h_e(h)), Some{1n}, B.part_at(plan(h_e(h)), Some{1n}), Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}), coal_work(h, x, y, u, g1, g2, g7), v)) -> CoalOut(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  coal_turned(h, n, x, y, u, g1, g2, g7, s, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), coal_to(z_a(h_z(h)), x), coal_to(z_b(h_z(h)), y), coal_to(z_c(h_z(h)), u), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, tk, end)

def coal_valves(+h: Here, +n: Nat, +w: B.Work, +i: CoalOut(h, n, w)) -> Mo.Valves(Dr.parts_of(coal_site(h)), B.cells_of(w)):
  (+x, r0) = i
  (+y, r1) = r0
  (+u, r2) = r1
  (+g1, r3) = r2
  (+g2, r4) = r3
  (+g7, r5) = r4
  (eq0, s0) = r5
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, coal_work(h, x, y, u, g1, g2, g7), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))

def coal_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: CoalOut(h, 1n+n, w), l: Dr.Passes(coal_site(h), w, v)) -> CoalOut(h, n, v):
  (+x, r0) = i
  (+y, r1) = r0
  (+u, r2) = r1
  (+g1, r3) = r2
  (+g2, r4) = r3
  (+g7, r5) = r4
  (eq0, s0) = r5
  +eq = eq0
  +s = s0
  coal_landed(h, n, x, y, u, g1, g2, g7, s, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Coal{}, Mo.outs(3n, plan(h_e(h)), Some{1n}, B.part_at(plan(h_e(h)), Some{1n}), Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, M.Coal{}), _, v)
      l))

def sand_to(+p: Pot, +x: Nat) -> Pot:
  Pot{p_coal(p), x, p_made(p), p_prog(p), p_turn(p), p_left(p), p_seen(p), p_did(p)}

def sand_all(+z: Z) -> Nat:
  items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))

def sand_board(+h: Here, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> +List<B.Cell>:
  board(sand_to(z_a(h_z(h)), x), sand_to(z_b(h_z(h)), y), sand_to(z_c(h_z(h)), u), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)))

def sand_work(+h: Here, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{sand_board(h, x, y, u, g1, g2, g7), z_done(h_z(h)), h_rest(h), z_sold(h_z(h)), False{}, False{}}

# n of the belt's items are still on it, the others are in the smelters.
def SandSum(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat) -> Data:
  M.Both(T.Le(x, 10n), M.Both(T.Le(y, 10n), M.Both(T.Le(u, 10n), M.Both(T.Le(sand_all(h_z(h)), items(x, y, u, n)), T.Le(items(x, y, u, n), sand_all(h_z(h)))))))

def sandsum_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: SandSum(h, n, x, y, u)) -> T.Le(x, 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x0

def sandsum_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: SandSum(h, n, x, y, u)) -> T.Le(y, 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x1

def sandsum_c(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: SandSum(h, n, x, y, u)) -> T.Le(u, 10n):
  (x0, (x1, (x2, (x3, x4)))) = all
  x2

def sandsum_up(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: SandSum(h, n, x, y, u)) -> T.Le(sand_all(h_z(h)), items(x, y, u, n)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x3

def sandsum_down(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, all: SandSum(h, n, x, y, u)) -> T.Le(items(x, y, u, n), sand_all(h_z(h))):
  (x0, (x1, (x2, (x3, x4)))) = all
  x4

def SandOut(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +x => Sigma<&2, &2, Nat, +y => Sigma<&2, &2, Nat, +u => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => M.Both({w == sand_work(h, x, y, u, g1, g2, g7) : B.Work}, SandSum(h, n, x, y, u))>>>>>>

def sand_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 9n, Some{2n}, Game.North{}, M.Sand{}}

def sand_in_a(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: SandSum(h, 1n+n, x, y, u), +tk: {B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(h_z(h)), 1n+x)))) == True{} : Bool}) ->
    SandOut(h, n, B.stored(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, sand_work(h, x, y, u, g1, g2, g7))):
  +e = {yes_room(Nat.is_lt(x, 10n), smelt(sand_to(z_a(h_z(h)), 1n+x)), tk) : {Nat.is_lt(x, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(x, 10n), True{}, e) : SandOut(h, n, B.stored(B.guard(_, smelt(sand_to(z_a(h_z(h)), 1n+x))), False{}, Some{0n}, sand_work(h, x, y, u, g1, g2, g7)))
  (1n+x, (y, (u, (g1, (g2, (g7, ({==}, (ten_more(x, e), (sandsum_b(h, 1n+n, x, y, u, s), (sandsum_c(h, 1n+n, x, y, u, s), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}], [p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), p_sand(z_c(h_z(h))), Dr.many(s_due(z_sand(h_z(h)))), x, y, u, n], (sandsum_up(h, 1n+n, x, y, u, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [x, y, u, n, p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), p_sand(z_c(h_z(h))), Dr.many(s_due(z_sand(h_z(h))))], (sandsum_down(h, 1n+n, x, y, u, s), Unit{}), {==}))))))))))))

def sand_in_b(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: SandSum(h, 1n+n, x, y, u), +tk: {B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(h_z(h)), 1n+y)))) == True{} : Bool}) ->
    SandOut(h, n, B.stored(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(h_z(h)), 1n+y))), False{}, Some{4n}, sand_work(h, x, y, u, g1, g2, g7))):
  +e = {yes_room(Nat.is_lt(y, 10n), smelt(sand_to(z_b(h_z(h)), 1n+y)), tk) : {Nat.is_lt(y, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(y, 10n), True{}, e) : SandOut(h, n, B.stored(B.guard(_, smelt(sand_to(z_b(h_z(h)), 1n+y))), False{}, Some{4n}, sand_work(h, x, y, u, g1, g2, g7)))
  (x, (1n+y, (u, (g1, (g2, (g7, ({==}, (sandsum_a(h, 1n+n, x, y, u, s), (ten_more(y, e), (sandsum_c(h, 1n+n, x, y, u, s), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.K{1n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}], [p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), p_sand(z_c(h_z(h))), Dr.many(s_due(z_sand(h_z(h)))), x, y, u, n], (sandsum_up(h, 1n+n, x, y, u, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [x, y, u, n, p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), p_sand(z_c(h_z(h))), Dr.many(s_due(z_sand(h_z(h))))], (sandsum_down(h, 1n+n, x, y, u, s), Unit{}), {==}))))))))))))

def sand_in_c(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: SandSum(h, 1n+n, x, y, u), +tk: {B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(h_z(h)), 1n+u)))) == True{} : Bool}) ->
    SandOut(h, n, B.stored(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(h_z(h)), 1n+u))), False{}, Some{3n}, sand_work(h, x, y, u, g1, g2, g7))):
  +e = {yes_room(Nat.is_lt(u, 10n), smelt(sand_to(z_c(h_z(h)), 1n+u)), tk) : {Nat.is_lt(u, 10n) == True{} : Bool}}
  %Equal.sym(Bool, Nat.is_lt(u, 10n), True{}, e) : SandOut(h, n, B.stored(B.guard(_, smelt(sand_to(z_c(h_z(h)), 1n+u))), False{}, Some{3n}, sand_work(h, x, y, u, g1, g2, g7)))
  (x, (y, (1n+u, (g1, (g2, (g7, ({==}, (sandsum_a(h, 1n+n, x, y, u, s), (sandsum_b(h, 1n+n, x, y, u, s), (ten_more(u, e), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}}}}], [p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), p_sand(z_c(h_z(h))), Dr.many(s_due(z_sand(h_z(h)))), x, y, u, n], (sandsum_up(h, 1n+n, x, y, u, s), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}], [x, y, u, n, p_sand(z_a(h_z(h))), p_sand(z_b(h_z(h))), p_sand(z_c(h_z(h))), Dr.many(s_due(z_sand(h_z(h))))], (sandsum_down(h, 1n+n, x, y, u, s), Unit{}), {==}))))))))))))

def sand_door(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: SandSum(h, 1n+n, x, y, u), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{2n}, B.part_at(plan(h_e(h)), Some{2n}), Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}))) ->
    {Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, d) == True{} : Bool} -> SandOut(h, n, Mo.land(d, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7)))
      (tk => sand_in_b(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inl{q}}:
      %q : {Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7)))
      (tk => sand_in_c(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7)))
      (tk => sand_in_a(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : {Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7)))
      (tk => sand_in_b(h, n, x, y, u, g1, g2, g7, s, tk))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : {Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, _) == True{} : Bool} -> SandOut(h, n, Mo.land(_, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7)))
      (tk => Empty.absurd(SandOut(h, n, B.lose(sand_work(h, x, y, u, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inr{q}}}}}:
      Empty.absurd({Mo.takes(sand_board(h, x, y, u, i1, i2, i7), M.Sand{}, d) == True{} : Bool} -> SandOut(h, n, Mo.land(d, M.Sand{}, e_k(h_e(h)), sand_work(h, x, y, u, g1, g2, g7))), q)

def sand_turned(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: SandSum(h, 1n+n, x, y, u), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door,
  f: Turned(sand_to(z_a(h_z(h)), x), sand_to(z_b(h_z(h)), y), sand_to(z_c(h_z(h)), u), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds),
  i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{2n}, B.part_at(plan(h_e(h)), Some{2n}), Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, M.Sand{})), tk: {Mo.takes(sand_board(h, x, y, u, g1, g2, g7), M.Sand{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Sand{}, e_k(h_e(h)), Mo.recell(sand_work(h, x, y, u, g1, g2, g7), ds)) : B.Work}) -> SandOut(h, n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Sand{}, e_k(h_e(h)), Mo.recell(sand_work(h, x, y, u, g1, g2, g7), ds)), end) : SandOut(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, sand_board(h, x, y, u, j1, j2, j7), eq) : SandOut(h, n, Mo.land(d, M.Sand{}, e_k(h_e(h)), Mo.recell(sand_work(h, x, y, u, g1, g2, g7), _)))
  sand_door(h, n, x, y, u, j1, j2, j7, s, g1, g2, g7, d, i, tk)

def sand_landed(+h: Here, +n: Nat, +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +s: SandSum(h, 1n+n, x, y, u), +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Sand{}, Mo.outs(3n, plan(h_e(h)), Some{2n}, B.part_at(plan(h_e(h)), Some{2n}), Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}), sand_work(h, x, y, u, g1, g2, g7), v)) -> SandOut(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  sand_turned(h, n, x, y, u, g1, g2, g7, s, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), sand_to(z_a(h_z(h)), x), sand_to(z_b(h_z(h)), y), sand_to(z_c(h_z(h)), u), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, tk, end)

def sand_valves(+h: Here, +n: Nat, +w: B.Work, +i: SandOut(h, n, w)) -> Mo.Valves(Dr.parts_of(sand_site(h)), B.cells_of(w)):
  (+x, r0) = i
  (+y, r1) = r0
  (+u, r2) = r1
  (+g1, r3) = r2
  (+g2, r4) = r3
  (+g7, r5) = r4
  (eq0, s0) = r5
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, sand_work(h, x, y, u, g1, g2, g7), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))

def sand_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: SandOut(h, 1n+n, w), l: Dr.Passes(sand_site(h), w, v)) -> SandOut(h, n, v):
  (+x, r0) = i
  (+y, r1) = r0
  (+u, r2) = r1
  (+g1, r3) = r2
  (+g2, r4) = r3
  (+g7, r5) = r4
  (eq0, s0) = r5
  +eq = eq0
  +s = s0
  sand_landed(h, n, x, y, u, g1, g2, g7, s, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Sand{}, Mo.outs(3n, plan(h_e(h)), Some{2n}, B.part_at(plan(h_e(h)), Some{2n}), Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, M.Sand{}), _, v)
      l))


# ---- Silicon on its way out ----

def added_far(d: Dr.Due, +c: Nat, +j: Nat, +h: {Dr.many(En.added(d, c, j)) == 1n+Dr.many(d) : Nat}) -> T.Le(1n, Dr.rear(En.added(d, c, j))):
  match d:
    case Dr.D0{}:
      A.zero_le(j)
    case Dr.D1{+e}:
      A.le_trans(1n, 1n+j, En.greater(1n+j, Nat.add(e, c)), A.zero_le(j), En.over_a(1n+j, Nat.add(e, c), En.greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==})))
    case Dr.D2{+e, +f}:
      A.le_trans(1n, 1n+j, En.greater(1n+j, Nat.add(f, c)), A.zero_le(j), En.over_a(1n+j, Nat.add(f, c), En.greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==})))
    case Dr.D3{+e, +f, +h2}:
      Empty.absurd(T.Le(1n, h2), A.false_true(Equal.cong(Nat, Bool, x => Nat.is_eq(x, 4n), 3n, 4n, h)))

# A belt that says yes holds the item now.
def Taken(+free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, item, y) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(free, load, item, y, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>

def pushed(got: Maybe<&2, M.Load>, +low: U32, +h: {B.taken(B.belted(got, low)) == True{} : Bool}) ->
    Sigma<&2, &2, M.Load, +next => M.Both({got == Some{next} : Maybe<&2, M.Load>}, {B.belted(got, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>:
  match got:
    case None{}:
      Empty.absurd(Sigma<&2, &2, M.Load, +next => M.Both({None{} == Some{next} : Maybe<&2, M.Load>}, {B.belted(None{}, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>, A.false_true(h))
    case Some{+next}:
      (next, ({==}, {==}))

def belt_got(free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32, +h: {B.taken(B.belt_in(free, load, item, y, low)) == True{} : Bool}) -> Taken(free, load, item, y, low):
  match free:
    case False{}:
      Empty.absurd(Taken(False{}, load, item, y, low), A.false_true(h))
    case True{}:
      pushed(M.push(load, item, y), low, h)

def plus_one(+n: Nat) -> {1n+n == Nat.add(n, 1n) : Nat}:
  A.add_comm(1n, n)

def more_many(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +a: {x == 1n+y : Nat}, +b: {y == Nat.add(z, n) : Nat}) -> {x == Nat.add(z, 1n+n) : Nat}:
  Equal.trans(Nat, x, 1n+y, Nat.add(z, 1n+n), a, Equal.trans(Nat, 1n+y, 1n+Nat.add(z, n), Nat.add(z, 1n+n), Equal.cong(Nat, Nat, w => 1n+w, y, Nat.add(z, n), b),
    Equal.sym(Nat, Nat.add(z, 1n+n), 1n+Nat.add(z, n), A.add_succ(z, n))))

def got_row(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: En.Entered(o, v, c, j, it, d, load)) -> Dr.Row(o, v, c, it, En.added(d, c, j), load):
  (x0, (x1, (x2, x3))) = x
  x0

def got_many(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: En.Entered(o, v, c, j, it, d, load)) -> {Dr.many(En.added(d, c, j)) == 1n+Dr.many(d) : Nat}:
  (x0, (x1, (x2, x3))) = x
  x1

def got_tall(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: En.Entered(o, v, c, j, it, d, load)) -> T.Le(Dr.rear(En.added(d, c, j)), 1n+Dr.roof(Dr.many(En.added(d, c, j)), j, c)):
  (x0, (x1, (x2, x3))) = x
  x2

def got_grown(+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load, x: En.Entered(o, v, c, j, it, d, load)) -> En.Grown(c, j, Dr.rear(d), Dr.rear(En.added(d, c, j))):
  (x0, (x1, (x2, x3))) = x
  x3

# Belt 6 was s0 and is s after n items. woke: it is on the list again.
def OutNew(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  M.Both(Lane(o, v, 5n, 12n, M.Silicon{}, s), M.Both({Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}, M.Both(St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add(8n, Nat.mul(5n, n))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul(5n, n)))), M.Both(T.Le(1n, Dr.rear(s_due(s))), M.Both({s_nap(s) == 0n : Nat}, {woke == Nat.is_eq(s_nap(s0), 60n) : Bool})))))

def outnew_lane(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: OutNew(o, v, n, s0, s, woke)) -> Lane(o, v, 5n, 12n, M.Silicon{}, s):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x0

def outnew_many(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: OutNew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x1

def outnew_rear(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: OutNew(o, v, n, s0, s, woke)) -> St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add(8n, Nat.mul(5n, n))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul(5n, n)))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x2

def outnew_far(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: OutNew(o, v, n, s0, s, woke)) -> T.Le(1n, Dr.rear(s_due(s))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x3

def outnew_nap(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: OutNew(o, v, n, s0, s, woke)) -> {s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x4

def outnew_woke(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: OutNew(o, v, n, s0, s, woke)) -> {woke == Nat.is_eq(s_nap(s0), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x5

def OutGrew(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : Strip}, {woke == False{} : Bool})
    case 1n++m:
      OutNew(o, v, 1n+m, s0, s, woke)

def out_next(+s: Strip, +load: M.Load) -> Strip:
  Strip{load, s_low(s), 0n, En.added(s_due(s), 5n, 12n)}

# One item more, and the list with it.
def OutStep(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, rest)) == M.wake(w2, 6n, rest) : +List<Nat>}, OutGrew(o, v, 1n+n, s0, out_next(s, next), w2))>

def out_rear_a(+r: Nat, +r0: Nat, g: En.Grown(5n, 12n, r0, r)) -> St.OneOf(T.Le(r, Nat.add(8n, Nat.mul(5n, 1n))), T.Le(r, Nat.add(r0, Nat.mul(5n, 1n)))):
  match g:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{h}

def out_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown(5n, 12n, q, r), old: St.OneOf(T.Le(q, Nat.add(8n, Nat.mul(5n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul(5n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add(8n, Nat.mul(5n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul(5n, 2n+m)))):
  match g old:
    case Inl{h} x:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{12n}}}], [r, m], (h, Unit{}), {==})}
    case Inr{h} Inl{x}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{5n}}}, T.Claim{T.V{2n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{1n}, T.V{1n}}}}}], [r, m, q], (h, (x, Unit{})), {==})}
    case Inr{h} Inr{x}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.K{2n}, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{5n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Times{5n, T.Plus{T.K{1n}, T.V{2n}}}}}], [r, r0, m, q], (h, (x, Unit{})), {==})}

def out_put_a(+o: U32, +v: Nat, +s: Strip, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 5n, 12n, M.Silicon{}, s_due(s), next)) -> OutStep(o, v, 0n, s, s, False{}, rest, next):
  +row = got_row(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  (Nat.is_eq(s_nap(s), 60n), ({==}, ((row, (tall, Inr{{==}})), (Equal.trans(Nat, Dr.many(En.added(s_due(s), 5n, 12n)), 1n+Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s)), 1n), many, plus_one(Dr.many(s_due(s)))),
    (out_rear_a(Dr.rear(En.added(s_due(s), 5n, 12n)), Dr.rear(s_due(s)), gr), (added_far(s_due(s), 5n, 12n, many), ({==}, {==})))))))

def out_put_b(+o: U32, +v: Nat, +m: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 5n, 12n, M.Silicon{}, s_due(s), next), +was: OutNew(o, v, 1n+m, s0, s, woke)) -> OutStep(o, v, 1n+m, s0, s, woke, rest, next):
  +row = got_row(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 5n, 12n, M.Silicon{}, s_due(s), next, x)
  +nap = {outnew_nap(o, v, 1n+m, s0, s, woke, was) : {s_nap(s) == 0n : Nat}}
  (woke, ((%Equal.sym(Nat, s_nap(s), 0n, nap) : {M.wake(Nat.is_eq(_, 60n), 6n, M.wake(woke, 6n, rest)) == M.wake(woke, 6n, rest) : +List<Nat>}
      {==}), ((row, (tall, Inr{{==}})), (more_many(Dr.many(En.added(s_due(s), 5n, 12n)), Dr.many(s_due(s)), Dr.many(s_due(s0)), 1n+m, many, outnew_many(o, v, 1n+m, s0, s, woke, was)),
    (out_rear_b(m, Dr.rear(En.added(s_due(s), 5n, 12n)), Dr.rear(s_due(s)), Dr.rear(s_due(s0)), gr, outnew_rear(o, v, 1n+m, s0, s, woke, was)), (added_far(s_due(s), 5n, 12n, many), ({==}, outnew_woke(o, v, 1n+m, s0, s, woke, was))))))))

def out_put(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Wide(o, v, 5n, 12n), +ty: T.Below(y, M.one()),
  +la: Lane(o, v, 5n, 12n, M.Silicon{}, s0), +gr: OutGrew(o, v, n, s0, s, woke), +in: {M.push(s_load(s), M.Silicon{}, y) == Some{next} : Maybe<&2, M.Load>}) -> OutStep(o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {s == s0 : Strip}}
      +ew = {M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : OutStep(o, v, 0n, s0, s, _, rest, next)
      %es : OutStep(o, v, 0n, _, s, False{}, rest, next)
      out_put_a(o, v, s, rest, next, En.enter_is(s_load(s), s_due(s), next, o, v, 5n, 12n, M.Silicon{}, y, wide, ty,
        (%Equal.sym(Strip, s, s0, es) : Dr.Row(o, v, 5n, M.Silicon{}, s_due(_), s_load(_))
          lane_row(o, v, 5n, 12n, M.Silicon{}, s0, la)),
        (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), 1n+Dr.roof(Dr.many(s_due(_)), 12n, 5n))
          lane_tall(o, v, 5n, 12n, M.Silicon{}, s0, la)), in))
    case 1n++m:
      +ls = {outnew_lane(o, v, 1n+m, s0, s, woke, gr) : Lane(o, v, 5n, 12n, M.Silicon{}, s)}
      out_put_b(o, v, m, s0, s, woke, rest, next, En.enter_is(s_load(s), s_due(s), next, o, v, 5n, 12n, M.Silicon{}, y, wide, ty,
        lane_row(o, v, 5n, 12n, M.Silicon{}, s, ls), lane_tall(o, v, 5n, 12n, M.Silicon{}, s, ls), in), gr)

# Belt 10 was s0 and is s after n items. woke: it is on the list again.
def SideNew(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  M.Both(Lane(o, v, 12n, 28n, M.Silicon{}, s), M.Both({Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}, M.Both(St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add(17n, Nat.mul(12n, n))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul(12n, n)))), M.Both(T.Le(1n, Dr.rear(s_due(s))), M.Both({s_nap(s) == 0n : Nat}, {woke == Nat.is_eq(s_nap(s0), 60n) : Bool})))))

def sidenew_lane(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: SideNew(o, v, n, s0, s, woke)) -> Lane(o, v, 12n, 28n, M.Silicon{}, s):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x0

def sidenew_many(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: SideNew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x1

def sidenew_rear(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: SideNew(o, v, n, s0, s, woke)) -> St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add(17n, Nat.mul(12n, n))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul(12n, n)))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x2

def sidenew_far(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: SideNew(o, v, n, s0, s, woke)) -> T.Le(1n, Dr.rear(s_due(s))):
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x3

def sidenew_nap(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: SideNew(o, v, n, s0, s, woke)) -> {s_nap(s) == 0n : Nat}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x4

def sidenew_woke(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, all: SideNew(o, v, n, s0, s, woke)) -> {woke == Nat.is_eq(s_nap(s0), 60n) : Bool}:
  (x0, (x1, (x2, (x3, (x4, x5))))) = all
  x5

def SideGrew(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({s == s0 : Strip}, {woke == False{} : Bool})
    case 1n++m:
      SideNew(o, v, 1n+m, s0, s, woke)

def side_next(+s: Strip, +load: M.Load) -> Strip:
  Strip{load, s_low(s), 0n, En.added(s_due(s), 12n, 28n)}

# One item more, and the list with it.
def SideStep(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({M.wake(Nat.is_eq(s_nap(s), 60n), 10n, M.wake(woke, 10n, rest)) == M.wake(w2, 10n, rest) : +List<Nat>}, SideGrew(o, v, 1n+n, s0, side_next(s, next), w2))>

def side_rear_a(+r: Nat, +r0: Nat, g: En.Grown(12n, 28n, r0, r)) -> St.OneOf(T.Le(r, Nat.add(17n, Nat.mul(12n, 1n))), T.Le(r, Nat.add(r0, Nat.mul(12n, 1n)))):
  match g:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      Inr{h}

def side_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown(12n, 28n, q, r), old: St.OneOf(T.Le(q, Nat.add(17n, Nat.mul(12n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul(12n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add(17n, Nat.mul(12n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul(12n, 2n+m)))):
  match g old:
    case Inl{h} x:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.K{28n}}}], [r, m], (h, Unit{}), {==})}
    case Inr{h} Inl{x}:
      Inl{T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{2n}, T.V{1n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{12n}}}, T.Claim{T.V{2n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{1n}}}}}], [r, m, q], (h, (x, Unit{})), {==})}
    case Inr{h} Inr{x}:
      Inr{T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{12n, T.Plus{T.K{2n}, T.V{2n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.K{12n}}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.Times{12n, T.Plus{T.K{1n}, T.V{2n}}}}}], [r, r0, m, q], (h, (x, Unit{})), {==})}

def side_put_a(+o: U32, +v: Nat, +s: Strip, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 12n, 28n, M.Silicon{}, s_due(s), next)) -> SideStep(o, v, 0n, s, s, False{}, rest, next):
  +row = got_row(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  (Nat.is_eq(s_nap(s), 60n), ({==}, ((row, (tall, Inr{{==}})), (Equal.trans(Nat, Dr.many(En.added(s_due(s), 12n, 28n)), 1n+Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s)), 1n), many, plus_one(Dr.many(s_due(s)))),
    (side_rear_a(Dr.rear(En.added(s_due(s), 12n, 28n)), Dr.rear(s_due(s)), gr), (added_far(s_due(s), 12n, 28n, many), ({==}, {==})))))))

def side_put_b(+o: U32, +v: Nat, +m: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: En.Entered(o, v, 12n, 28n, M.Silicon{}, s_due(s), next), +was: SideNew(o, v, 1n+m, s0, s, woke)) -> SideStep(o, v, 1n+m, s0, s, woke, rest, next):
  +row = got_row(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +many = got_many(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +tall = got_tall(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +gr = got_grown(o, v, 12n, 28n, M.Silicon{}, s_due(s), next, x)
  +nap = {sidenew_nap(o, v, 1n+m, s0, s, woke, was) : {s_nap(s) == 0n : Nat}}
  (woke, ((%Equal.sym(Nat, s_nap(s), 0n, nap) : {M.wake(Nat.is_eq(_, 60n), 10n, M.wake(woke, 10n, rest)) == M.wake(woke, 10n, rest) : +List<Nat>}
      {==}), ((row, (tall, Inr{{==}})), (more_many(Dr.many(En.added(s_due(s), 12n, 28n)), Dr.many(s_due(s)), Dr.many(s_due(s0)), 1n+m, many, sidenew_many(o, v, 1n+m, s0, s, woke, was)),
    (side_rear_b(m, Dr.rear(En.added(s_due(s), 12n, 28n)), Dr.rear(s_due(s)), Dr.rear(s_due(s0)), gr, sidenew_rear(o, v, 1n+m, s0, s, woke, was)), (added_far(s_due(s), 12n, 28n, many), ({==}, sidenew_woke(o, v, 1n+m, s0, s, woke, was))))))))

def side_put(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Wide(o, v, 12n, 28n), +ty: T.Below(y, M.one()),
  +la: Lane(o, v, 12n, 28n, M.Silicon{}, s0), +gr: SideGrew(o, v, n, s0, s, woke), +in: {M.push(s_load(s), M.Silicon{}, y) == Some{next} : Maybe<&2, M.Load>}) -> SideStep(o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {s == s0 : Strip}}
      +ew = {M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr) : {woke == False{} : Bool}}
      %Equal.sym(Bool, woke, False{}, ew) : SideStep(o, v, 0n, s0, s, _, rest, next)
      %es : SideStep(o, v, 0n, _, s, False{}, rest, next)
      side_put_a(o, v, s, rest, next, En.enter_is(s_load(s), s_due(s), next, o, v, 12n, 28n, M.Silicon{}, y, wide, ty,
        (%Equal.sym(Strip, s, s0, es) : Dr.Row(o, v, 12n, M.Silicon{}, s_due(_), s_load(_))
          lane_row(o, v, 12n, 28n, M.Silicon{}, s0, la)),
        (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), 1n+Dr.roof(Dr.many(s_due(_)), 28n, 12n))
          lane_tall(o, v, 12n, 28n, M.Silicon{}, s0, la)), in))
    case 1n++m:
      +ls = {sidenew_lane(o, v, 1n+m, s0, s, woke, gr) : Lane(o, v, 12n, 28n, M.Silicon{}, s)}
      side_put_b(o, v, m, s0, s, woke, rest, next, En.enter_is(s_load(s), s_due(s), next, o, v, 12n, 28n, M.Silicon{}, y, wide, ty,
        lane_row(o, v, 12n, 28n, M.Silicon{}, s, ls), lane_tall(o, v, 12n, 28n, M.Silicon{}, s, ls), in), gr)

def out_board(+h: Here, +s: Strip, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> +List<B.Cell>:
  board(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), s, z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)))

def out_work(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{out_board(h, s, g1, g2, g7), z_done(h_z(h)), M.wake(woke, 6n, h_rest(h)), z_sold(h_z(h)), False{}, False{}}

# n silicon of the smelter's went to belt 6.
def OutAt(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> Data:
  M.Both({w == out_work(h, s, woke, g1, g2, g7) : B.Work}, M.Both(Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), M.Both(Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke))))

def outat_is(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: OutAt(h, n, w, s, woke, g1, g2, g7)) -> {w == out_work(h, s, woke, g1, g2, g7) : B.Work}:
  (x0, (x1, (x2, x3))) = all
  x0

def outat_wide(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: OutAt(h, n, w, s, woke, g1, g2, g7)) -> Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n):
  (x0, (x1, (x2, x3))) = all
  x1

def outat_lane(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: OutAt(h, n, w, s, woke, g1, g2, g7)) -> Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))):
  (x0, (x1, (x2, x3))) = all
  x2

def outat_grew(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: OutAt(h, n, w, s, woke, g1, g2, g7)) -> OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke):
  (x0, (x1, (x2, x3))) = all
  x3

def OutWent(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => OutAt(h, n, w, s, woke, g1, g2, g7)>>>>>

def out_back_go(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +next: M.Load, +in: {M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, +x: OutStep(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next)) ->
    OutWent(h, 1n+n, B.stored(Some{B.Belt{next, s_low(s), 0n}}, Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7))):
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, h_rest(h))) == M.wake(w2, 6n, h_rest(h)) : +List<Nat>}, OutGrew(e_o(h_e(h)), e_v(h_e(h)), 1n+n, z_out(h_z(h)), out_next(s, next), w2), y)
  +g = M.snd({M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, h_rest(h))) == M.wake(w2, 6n, h_rest(h)) : +List<Nat>}, OutGrew(e_o(h_e(h)), e_v(h_e(h)), 1n+n, z_out(h_z(h)), out_next(s, next), w2), y)
  (out_next(s, next), (w2, (g1, (g2, (g7, ((%eq : {B.Work{out_board(h, out_next(s, next), g1, g2, g7), z_done(h_z(h)), M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, h_rest(h))), z_sold(h_z(h)), False{}, False{}} == B.Work{out_board(h, out_next(s, next), g1, g2, g7), z_done(h_z(h)), _, z_sold(h_z(h)), False{}, False{}} : B.Work}
      {==}), (wide, (la, g))))))))

def out_back_in(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), x: Taken(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) -> OutWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7))):
  (+next, y0) = x
  +y = y0
  +in = M.fst({M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  +is0 = M.snd({M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Some{B.Belt{next, s_low(s), 0n}}, is0) : OutWent(h, 1n+n, B.stored(_, Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7)))
  out_back_go(h, n, s, woke, g1, g2, g7, wide, la, gr, next, in, out_put(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next, M.entry(False{}), wide, {==}, la, gr, in))

def out_back(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +tk: {B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) == True{} : Bool}) -> OutWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7))):
  out_back_in(h, n, s, woke, g1, g2, g7, wide, la, gr, belt_got(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s), tk))

def out_side_go(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +next: M.Load, +in: {M.push(s_load(s), M.Silicon{}, M.entry(True{})) == Some{next} : Maybe<&2, M.Load>}, +x: OutStep(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next)) ->
    OutWent(h, 1n+n, B.stored(Some{B.Belt{next, s_low(s), 0n}}, Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7))):
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, h_rest(h))) == M.wake(w2, 6n, h_rest(h)) : +List<Nat>}, OutGrew(e_o(h_e(h)), e_v(h_e(h)), 1n+n, z_out(h_z(h)), out_next(s, next), w2), y)
  +g = M.snd({M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, h_rest(h))) == M.wake(w2, 6n, h_rest(h)) : +List<Nat>}, OutGrew(e_o(h_e(h)), e_v(h_e(h)), 1n+n, z_out(h_z(h)), out_next(s, next), w2), y)
  (out_next(s, next), (w2, (g1, (g2, (g7, ((%eq : {B.Work{out_board(h, out_next(s, next), g1, g2, g7), z_done(h_z(h)), M.wake(Nat.is_eq(s_nap(s), 60n), 6n, M.wake(woke, 6n, h_rest(h))), z_sold(h_z(h)), False{}, False{}} == B.Work{out_board(h, out_next(s, next), g1, g2, g7), z_done(h_z(h)), _, z_sold(h_z(h)), False{}, False{}} : B.Work}
      {==}), (wide, (la, g))))))))

def out_side_in(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), x: Taken(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s))) -> OutWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7))):
  (+next, y0) = x
  +y = y0
  +in = M.fst({M.push(s_load(s), M.Silicon{}, M.entry(True{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  +is0 = M.snd({M.push(s_load(s), M.Silicon{}, M.entry(True{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)), Some{B.Belt{next, s_low(s), 0n}}, is0) : OutWent(h, 1n+n, B.stored(_, Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7)))
  out_side_go(h, n, s, woke, g1, g2, g7, wide, la, gr, next, in, out_put(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke, h_rest(h), next, M.entry(True{}), wide, {==}, la, gr, in))

def out_side(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +tk: {B.taken(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s))) == True{} : Bool}) -> OutWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{6n}, out_work(h, s, woke, g1, g2, g7))):
  out_side_in(h, n, s, woke, g1, g2, g7, wide, la, gr, belt_got(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s), tk))

def a_way_0(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{1n, Game.East{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inl{q}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inr{q}}}}}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def a_way_1(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{4n, Game.East{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def a_way_2(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{5n, Game.North{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def a_way_3(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, B.Way{6n, Game.North{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => out_back(h, n, s, woke, g1, g2, g7, wide, la, gr, tk))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def a_way(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_a())) -> Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match near:
    case Inl{q}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => a_way_0(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inl{q}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => a_way_1(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inl{q}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => a_way_2(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => a_way_3(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{Inr{q}}}}:
      Empty.absurd(Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def a_turned(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_a()), f: Turned(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), s, z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds),
  i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y)), tk: {Mo.takes(out_board(h, s, g1, g2, g7), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_work(h, s, woke, g1, g2, g7), ds)) : B.Work}) -> OutWent(h, 1n+n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_work(h, s, woke, g1, g2, g7), ds)), end) : OutWent(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, out_board(h, s, j1, j2, j7), eq) : OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_work(h, s, woke, g1, g2, g7), _)))
  a_way(h, n, s, woke, j1, j2, j7, wide, la, gr, g1, g2, g7, d, y, near, i, tk)

def a_landed(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +y: B.Way, near: Mo.Near(y, base_a()), l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y), out_work(h, s, woke, g1, g2, g7), v)) -> OutWent(h, 1n+n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  a_turned(h, n, s, woke, g1, g2, g7, wide, la, gr, v, ds, d, y, near, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), s, z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, tk, end)

def a_oven(h: Here) -> Ov.Oven:
  +y = h
  Ov.Oven{plan(h_e(y)), e_k(h_e(y)), 0n, near(e_l(h_e(y)), 0n, base_a())}

def out_sound(+h: Here, +n: Nat, +w: B.Work, +i: OutWent(h, n, w)) -> Mo.Valves(plan(h_e(h)), B.cells_of(w)):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g1, r2) = r1
  (+g2, r3) = r2
  (+g7, r4) = r3
  +f = r4
  +eq = {outat_is(h, n, w, s, woke, g1, g2, g7, f) : {w == out_work(h, s, woke, g1, g2, g7) : B.Work}}
  +wide = {outat_wide(h, n, w, s, woke, g1, g2, g7, f) : Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n)}
  +la = {outat_lane(h, n, w, s, woke, g1, g2, g7, f) : Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h)))}
  +gr = {outat_grew(h, n, w, s, woke, g1, g2, g7, f) : OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke)}
  %Equal.sym(B.Work, w, out_work(h, s, woke, g1, g2, g7), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))

def a_valves(+h: Here, +n: Nat, +w: B.Work, +i: OutWent(h, n, w)) -> Mo.Valves(Ov.parts_of(a_oven(h)), B.cells_of(w)):
  out_sound(h, n, w, i)

def a_pass_on(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: OutWent(h, n, w), +y: B.Way, near: Mo.Near(y, Ov.near_of(a_oven(h))), land: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y), w, v)) -> OutWent(h, 1n+n, v):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g1, r2) = r1
  (+g2, r3) = r2
  (+g7, r4) = r3
  +f = r4
  +eq = {outat_is(h, n, w, s, woke, g1, g2, g7, f) : {w == out_work(h, s, woke, g1, g2, g7) : B.Work}}
  +wide = {outat_wide(h, n, w, s, woke, g1, g2, g7, f) : Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n)}
  +la = {outat_lane(h, n, w, s, woke, g1, g2, g7, f) : Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h)))}
  +gr = {outat_grew(h, n, w, s, woke, g1, g2, g7, f) : OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke)}
  a_landed(h, n, s, woke, g1, g2, g7, wide, la, gr, v, y, Lu.from_order(y, B.row_at(B.orders_of(e_l(h_e(h))), 0n), base_a(), near),
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(0n), M.Silicon{}, y), _, v)
      land))

def a_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: OutWent(h, n, w), l: Ov.Sends(a_oven(h), w, v)) -> OutWent(h, 1n+n, v):
  (+y, l1) = l
  (near, land) = l1
  a_pass_on(h, n, w, v, i, y, near, land)

def b_way_0(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, B.Way{0n, Game.West{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_way_1(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, B.Way{1n, Game.South{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inl{q}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inr{q}}}}}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_way_2(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, B.Way{2n, Game.South{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inl{q}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inr{q}}}}}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_way_3(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, B.Way{3n, Game.East{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_way_4(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, B.Way{6n, Game.West{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => out_side(h, n, s, woke, g1, g2, g7, wide, la, gr, tk))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_way_5(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, B.Way{7n, Game.East{}}))) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(OutWent(h, 1n+n, B.lose(out_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_way(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_b())) -> Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, y)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))):
  match near:
    case Inl{q}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => b_way_0(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inl{q}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => b_way_1(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inl{q}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => b_way_2(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => b_way_3(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => b_way_4(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{Inr{Inr{Inl{q}}}}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, _)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7)))
      (i => b_way_5(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{Inr{Inr{Inr{q}}}}}}:
      Empty.absurd(Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, y)) -> {Mo.takes(out_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_work(h, s, woke, g1, g2, g7))), q)

def b_turned(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_b()), f: Turned(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), s, z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds),
  i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, y)), tk: {Mo.takes(out_board(h, s, g1, g2, g7), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_work(h, s, woke, g1, g2, g7), ds)) : B.Work}) -> OutWent(h, 1n+n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_work(h, s, woke, g1, g2, g7), ds)), end) : OutWent(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, out_board(h, s, j1, j2, j7), eq) : OutWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_work(h, s, woke, g1, g2, g7), _)))
  b_way(h, n, s, woke, j1, j2, j7, wide, la, gr, g1, g2, g7, d, y, near, i, tk)

def b_landed(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +v: B.Work, +y: B.Way, near: Mo.Near(y, base_b()), l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, y), out_work(h, s, woke, g1, g2, g7), v)) -> OutWent(h, 1n+n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  b_turned(h, n, s, woke, g1, g2, g7, wide, la, gr, v, ds, d, y, near, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), s, z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, tk, end)

def b_oven(h: Here) -> Ov.Oven:
  +y = h
  Ov.Oven{plan(h_e(y)), e_k(h_e(y)), 4n, near(e_l(h_e(y)), 4n, base_b())}

def b_valves(+h: Here, +n: Nat, +w: B.Work, +i: OutWent(h, n, w)) -> Mo.Valves(Ov.parts_of(b_oven(h)), B.cells_of(w)):
  out_sound(h, n, w, i)

def b_pass_on(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: OutWent(h, n, w), +y: B.Way, near: Mo.Near(y, Ov.near_of(b_oven(h))), land: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, y), w, v)) -> OutWent(h, 1n+n, v):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g1, r2) = r1
  (+g2, r3) = r2
  (+g7, r4) = r3
  +f = r4
  +eq = {outat_is(h, n, w, s, woke, g1, g2, g7, f) : {w == out_work(h, s, woke, g1, g2, g7) : B.Work}}
  +wide = {outat_wide(h, n, w, s, woke, g1, g2, g7, f) : Dr.Wide(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n)}
  +la = {outat_lane(h, n, w, s, woke, g1, g2, g7, f) : Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h)))}
  +gr = {outat_grew(h, n, w, s, woke, g1, g2, g7, f) : OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke)}
  b_landed(h, n, s, woke, g1, g2, g7, wide, la, gr, v, y, Lu.from_order(y, B.row_at(B.orders_of(e_l(h_e(h))), 4n), base_b(), near),
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(4n), M.Silicon{}, y), _, v)
      land))

def b_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: OutWent(h, n, w), l: Ov.Sends(b_oven(h), w, v)) -> OutWent(h, 1n+n, v):
  (+y, l1) = l
  (near, land) = l1
  b_pass_on(h, n, w, v, i, y, near, land)

def side_board(+h: Here, +s: Strip, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> +List<B.Cell>:
  board(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), s, z_n11(h_z(h)), z_n12(h_z(h)))

def side_work(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{side_board(h, s, g1, g2, g7), z_done(h_z(h)), M.wake(woke, 10n, h_rest(h)), z_sold(h_z(h)), False{}, False{}}

# n silicon of the smelter's went to belt 10.
def SideAt(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> Data:
  M.Both({w == side_work(h, s, woke, g1, g2, g7) : B.Work}, M.Both(Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), M.Both(Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke))))

def sideat_is(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: SideAt(h, n, w, s, woke, g1, g2, g7)) -> {w == side_work(h, s, woke, g1, g2, g7) : B.Work}:
  (x0, (x1, (x2, x3))) = all
  x0

def sideat_wide(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: SideAt(h, n, w, s, woke, g1, g2, g7)) -> Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n):
  (x0, (x1, (x2, x3))) = all
  x1

def sideat_lane(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: SideAt(h, n, w, s, woke, g1, g2, g7)) -> Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))):
  (x0, (x1, (x2, x3))) = all
  x2

def sideat_grew(+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, all: SideAt(h, n, w, s, woke, g1, g2, g7)) -> SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke):
  (x0, (x1, (x2, x3))) = all
  x3

def SideWent(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Strip, +s => Sigma<&2, &2, Bool, +woke => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => SideAt(h, n, w, s, woke, g1, g2, g7)>>>>>

def side_back_go(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +next: M.Load, +in: {M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, +x: SideStep(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke, h_rest(h), next)) ->
    SideWent(h, 1n+n, B.stored(Some{B.Belt{next, s_low(s), 0n}}, Nat.is_eq(s_nap(s), 60n), Some{10n}, side_work(h, s, woke, g1, g2, g7))):
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({M.wake(Nat.is_eq(s_nap(s), 60n), 10n, M.wake(woke, 10n, h_rest(h))) == M.wake(w2, 10n, h_rest(h)) : +List<Nat>}, SideGrew(e_o(h_e(h)), e_u(h_e(h)), 1n+n, z_side(h_z(h)), side_next(s, next), w2), y)
  +g = M.snd({M.wake(Nat.is_eq(s_nap(s), 60n), 10n, M.wake(woke, 10n, h_rest(h))) == M.wake(w2, 10n, h_rest(h)) : +List<Nat>}, SideGrew(e_o(h_e(h)), e_u(h_e(h)), 1n+n, z_side(h_z(h)), side_next(s, next), w2), y)
  (side_next(s, next), (w2, (g1, (g2, (g7, ((%eq : {B.Work{side_board(h, side_next(s, next), g1, g2, g7), z_done(h_z(h)), M.wake(Nat.is_eq(s_nap(s), 60n), 10n, M.wake(woke, 10n, h_rest(h))), z_sold(h_z(h)), False{}, False{}} == B.Work{side_board(h, side_next(s, next), g1, g2, g7), z_done(h_z(h)), _, z_sold(h_z(h)), False{}, False{}} : B.Work}
      {==}), (wide, (la, g))))))))

def side_back_in(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), x: Taken(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) -> SideWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{10n}, side_work(h, s, woke, g1, g2, g7))):
  (+next, y0) = x
  +y = y0
  +in = M.fst({M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  +is0 = M.snd({M.push(s_load(s), M.Silicon{}, M.entry(False{})) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)) == Some{B.Belt{next, s_low(s), 0n}} : Maybe<&2, B.Cell>}, y)
  %Equal.sym(Maybe<&2, B.Cell>, B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Some{B.Belt{next, s_low(s), 0n}}, is0) : SideWent(h, 1n+n, B.stored(_, Nat.is_eq(s_nap(s), 60n), Some{10n}, side_work(h, s, woke, g1, g2, g7)))
  side_back_go(h, n, s, woke, g1, g2, g7, wide, la, gr, next, in, side_put(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke, h_rest(h), next, M.entry(False{}), wide, {==}, la, gr, in))

def side_back(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +tk: {B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) == True{} : Bool}) -> SideWent(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s)), Nat.is_eq(s_nap(s), 60n), Some{10n}, side_work(h, s, woke, g1, g2, g7))):
  side_back_in(h, n, s, woke, g1, g2, g7, wide, la, gr, belt_got(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s), tk))

def c_way_0(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, B.Way{2n, Game.West{}}))) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(SideWent(h, 1n+n, B.lose(side_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inl{q}}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(SideWent(h, 1n+n, B.lose(side_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inl{q}}}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(SideWent(h, 1n+n, B.lose(side_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inl{q}}}}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(SideWent(h, 1n+n, B.lose(side_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inl{q}}}}}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(SideWent(h, 1n+n, B.lose(side_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{Inr{Inr{Inr{Inr{q}}}}}:
      Empty.absurd({Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))), q)

def c_way_1(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, B.Way{4n, Game.West{}}))) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => Empty.absurd(SideWent(h, 1n+n, B.lose(side_work(h, s, woke, g1, g2, g7))), A.false_true(tk)))
    case Inr{q}:
      Empty.absurd({Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))), q)

def c_way_2(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, B.Way{7n, Game.North{}}))) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))):
  match i:
    case Inl{q}:
      %q : {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, _) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (tk => side_back(h, n, s, woke, g1, g2, g7, wide, la, gr, tk))
    case Inr{q}:
      Empty.absurd({Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))), q)

def c_way(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +i1: B.Sides, +i2: B.Sides, +i7: B.Sides, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_c())) -> Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, y)) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))):
  match near:
    case Inl{q}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, _)) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (i => c_way_0(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inl{q}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, _)) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (i => c_way_1(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inl{q}}}:
      %q : Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, _)) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7)))
      (i => c_way_2(h, n, s, woke, g1, g2, g7, wide, la, gr, i1, i2, i7, d, i))
    case Inr{Inr{Inr{q}}}:
      Empty.absurd(Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, y)) -> {Mo.takes(side_board(h, s, i1, i2, i7), M.Silicon{}, d) == True{} : Bool} -> SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_work(h, s, woke, g1, g2, g7))), q)

def c_turned(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_c()), f: Turned(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), s, z_n11(h_z(h)), z_n12(h_z(h)), ds),
  i: Mo.In(d, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, y)), tk: {Mo.takes(side_board(h, s, g1, g2, g7), M.Silicon{}, d) == True{} : Bool}, end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(side_work(h, s, woke, g1, g2, g7), ds)) : B.Work}) -> SideWent(h, 1n+n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(side_work(h, s, woke, g1, g2, g7), ds)), end) : SideWent(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, side_board(h, s, j1, j2, j7), eq) : SideWent(h, 1n+n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(side_work(h, s, woke, g1, g2, g7), _)))
  c_way(h, n, s, woke, j1, j2, j7, wide, la, gr, g1, g2, g7, d, y, near, i, tk)

def c_landed(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +v: B.Work, +y: B.Way, near: Mo.Near(y, base_c()), l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, y), side_work(h, s, woke, g1, g2, g7), v)) -> SideWent(h, 1n+n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  c_turned(h, n, s, woke, g1, g2, g7, wide, la, gr, v, ds, d, y, near, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), s, z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, tk, end)

def c_oven(h: Here) -> Ov.Oven:
  +y = h
  Ov.Oven{plan(h_e(y)), e_k(h_e(y)), 3n, near(e_l(h_e(y)), 3n, base_c())}

def side_sound(+h: Here, +n: Nat, +w: B.Work, +i: SideWent(h, n, w)) -> Mo.Valves(plan(h_e(h)), B.cells_of(w)):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g1, r2) = r1
  (+g2, r3) = r2
  (+g7, r4) = r3
  +f = r4
  +eq = {sideat_is(h, n, w, s, woke, g1, g2, g7, f) : {w == side_work(h, s, woke, g1, g2, g7) : B.Work}}
  +wide = {sideat_wide(h, n, w, s, woke, g1, g2, g7, f) : Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n)}
  +la = {sideat_lane(h, n, w, s, woke, g1, g2, g7, f) : Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h)))}
  +gr = {sideat_grew(h, n, w, s, woke, g1, g2, g7, f) : SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke)}
  %Equal.sym(B.Work, w, side_work(h, s, woke, g1, g2, g7), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))

def c_valves(+h: Here, +n: Nat, +w: B.Work, +i: SideWent(h, n, w)) -> Mo.Valves(Ov.parts_of(c_oven(h)), B.cells_of(w)):
  side_sound(h, n, w, i)

def c_pass_on(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: SideWent(h, n, w), +y: B.Way, near: Mo.Near(y, Ov.near_of(c_oven(h))), land: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, y), w, v)) -> SideWent(h, 1n+n, v):
  (+s, r0) = i
  (+woke, r1) = r0
  (+g1, r2) = r1
  (+g2, r3) = r2
  (+g7, r4) = r3
  +f = r4
  +eq = {sideat_is(h, n, w, s, woke, g1, g2, g7, f) : {w == side_work(h, s, woke, g1, g2, g7) : B.Work}}
  +wide = {sideat_wide(h, n, w, s, woke, g1, g2, g7, f) : Dr.Wide(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n)}
  +la = {sideat_lane(h, n, w, s, woke, g1, g2, g7, f) : Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h)))}
  +gr = {sideat_grew(h, n, w, s, woke, g1, g2, g7, f) : SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke)}
  c_landed(h, n, s, woke, g1, g2, g7, wide, la, gr, v, y, Lu.from_order(y, B.row_at(B.orders_of(e_l(h_e(h))), 3n), base_c(), near),
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.beyond(plan(h_e(h)), B.plain(3n), M.Silicon{}, y), _, v)
      land))

def c_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: SideWent(h, n, w), l: Ov.Sends(c_oven(h), w, v)) -> SideWent(h, 1n+n, v):
  (+y, l1) = l
  (near, land) = l1
  c_pass_on(h, n, w, v, i, y, near, land)

