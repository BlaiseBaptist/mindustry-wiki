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


# ---- The update list after a visit ----

def wake_same(b: Bool, +xs: +List<Nat>, +i: Nat, +k: Nat, +ne: {Or.one(i, k) == 0n : Nat}) -> {Or.tally(M.wake(b, i, xs), k) == Or.tally(xs, k) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Nat, Or.tally(M.wake(True{}, i, xs), k), Nat.add(Or.tally(xs, k), Or.one(i, k)), Or.tally(xs, k), Or.count_wake(xs, i, k),
        (%Equal.sym(Nat, Or.one(i, k), 0n, ne) : {Nat.add(Or.tally(xs, k), _) == Or.tally(xs, k) : Nat}
          A.add_zero(Or.tally(xs, k))))

def wake_more(b: Bool, +xs: +List<Nat>, +i: Nat, +ne: {Or.one(i, i) == 1n : Nat}) -> {Or.tally(M.wake(b, i, xs), i) == Nat.add(Or.tally(xs, i), M.ones(b)) : Nat}:
  match b:
    case False{}:
      Equal.sym(Nat, Nat.add(Or.tally(xs, i), 0n), Or.tally(xs, i), A.add_zero(Or.tally(xs, i)))
    case True{}:
      %ne : {Or.tally(M.wake(True{}, i, xs), i) == Nat.add(Or.tally(xs, i), _) : Nat}
      Or.count_wake(xs, i, i)

def wake_len(b: Bool, +xs: +List<Nat>, +i: Nat) -> {M.len(M.wake(b, i, xs)) == Nat.add(M.len(xs), M.ones(b)) : Nat}:
  match b:
    case False{}:
      Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs)))
    case True{}:
      Equal.trans(Nat, M.len(M.wake(True{}, i, xs)), 1n+M.len(xs), Nat.add(M.len(xs), 1n), Or.len_wake(xs, i), plus_one(M.len(xs)))

def wake_all(b: Bool, +xs: +List<Nat>, +i: Nat, +a: Or.All(~known, xs), +g: M.Yes(known(i))) -> Or.All(~known, M.wake(b, i, xs)):
  match b:
    case False{}:
      a
    case True{}:
      Or.all_wake(~known, xs, i, a, g)

def awake_8(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{8n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), s, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{8n, rest}, o), (ord_qa(1n+n, z, Con{8n, rest}, o), (ord_db(1n+n, z, Con{8n, rest}, o), (ord_qb(1n+n, z, Con{8n, rest}, o), (ord_dc(1n+n, z, Con{8n, rest}, o), (ord_qc(1n+n, z, Con{8n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 8n), Or.tally(z_done(z), 8n), nods(s_nap(s))], Unit{}, {==}), (ord_in_sand(1n+n, z, Con{8n, rest}, o), (ord_in_out(1n+n, z, Con{8n, rest}, o), (ord_in_side(1n+n, z, Con{8n, rest}, o), (M.snd(M.Yes(known(8n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{8n, rest}, o)), (({==}, ord_done(1n+n, z, Con{8n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{2n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), nods(s_nap(z_coal(z)))], (ord_len(1n+n, z, Con{8n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{8n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{0n}, T.K{0n}}], [nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), n, nods(s_nap(z_coal(z)))], (ord_fuel(1n+n, z, Con{8n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_8(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{8n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), s, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{8n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{8n, rest}, o)), (ord_db(1n+n, z, Con{8n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{8n, rest}, o)), (ord_dc(1n+n, z, Con{8n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 3n), Or.tally(rest, 3n), Or.count_swap(rest, 3n)) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{8n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 8n), Or.tally(z_done(z), 8n), nods(s_nap(s))], (one, Unit{}), {==}), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{8n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{8n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(8n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{8n, rest}, o))), (ord_done(1n+n, z, Con{8n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{9n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{8n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_coal(z)))], (ord_len(1n+n, z, Con{8n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{8n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{6n}, T.V{9n}}, T.Claim{T.V{6n}, T.V{9n}}], [nods(s_nap(s)), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(M.swap(rest)), n, nods(s_nap(z_coal(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{8n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_9(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{9n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), s, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{9n, rest}, o), (ord_qa(1n+n, z, Con{9n, rest}, o), (ord_db(1n+n, z, Con{9n, rest}, o), (ord_qb(1n+n, z, Con{9n, rest}, o), (ord_dc(1n+n, z, Con{9n, rest}, o), (ord_qc(1n+n, z, Con{9n, rest}, o), (ord_in_coal(1n+n, z, Con{9n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 9n), Or.tally(z_done(z), 9n), nods(s_nap(s))], Unit{}, {==}), (ord_in_out(1n+n, z, Con{9n, rest}, o), (ord_in_side(1n+n, z, Con{9n, rest}, o), (M.snd(M.Yes(known(9n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{9n, rest}, o)), (({==}, ord_done(1n+n, z, Con{9n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{3n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), nods(s_nap(z_sand(z)))], (ord_len(1n+n, z, Con{9n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{8n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{1n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), n, nods(s_nap(z_sand(z)))], (ord_fuel(1n+n, z, Con{9n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_9(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{9n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), s, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{9n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{9n, rest}, o)), (ord_db(1n+n, z, Con{9n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{9n, rest}, o)), (ord_dc(1n+n, z, Con{9n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 3n), Or.tally(rest, 3n), Or.count_swap(rest, 3n)) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{9n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{9n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 9n), Or.tally(z_done(z), 9n), nods(s_nap(s))], (one, Unit{}), {==}), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{9n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{9n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(9n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{9n, rest}, o))), (ord_done(1n+n, z, Con{9n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{9n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{8n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_sand(z)))], (ord_len(1n+n, z, Con{9n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{8n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{6n}, T.V{9n}}, T.Claim{T.V{6n}, T.V{9n}}], [nods(s_nap(z_coal(z))), nods(s_nap(s)), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(M.swap(rest)), n, nods(s_nap(z_sand(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{9n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_6(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{6n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), s, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{6n, rest}, o), (ord_qa(1n+n, z, Con{6n, rest}, o), (ord_db(1n+n, z, Con{6n, rest}, o), (ord_qb(1n+n, z, Con{6n, rest}, o), (ord_dc(1n+n, z, Con{6n, rest}, o), (ord_qc(1n+n, z, Con{6n, rest}, o), (ord_in_coal(1n+n, z, Con{6n, rest}, o), (ord_in_sand(1n+n, z, Con{6n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 6n), Or.tally(z_done(z), 6n), nods(s_nap(s))], Unit{}, {==}), (ord_in_side(1n+n, z, Con{6n, rest}, o), (M.snd(M.Yes(known(6n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{6n, rest}, o)), (({==}, ord_done(1n+n, z, Con{6n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{4n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), nods(s_nap(z_out(z)))], (ord_len(1n+n, z, Con{6n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{2n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), n, nods(s_nap(z_out(z)))], (ord_fuel(1n+n, z, Con{6n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_6(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{6n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), s, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{6n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{6n, rest}, o)), (ord_db(1n+n, z, Con{6n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{6n, rest}, o)), (ord_dc(1n+n, z, Con{6n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 3n), Or.tally(rest, 3n), Or.count_swap(rest, 3n)) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{6n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{6n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{6n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 6n), Or.tally(z_done(z), 6n), nods(s_nap(s))], (one, Unit{}), {==}), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{6n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(6n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{6n, rest}, o))), (ord_done(1n+n, z, Con{6n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{9n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{8n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_out(z)))], (ord_len(1n+n, z, Con{6n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{6n}, T.V{9n}}, T.Claim{T.V{6n}, T.V{9n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(M.swap(rest)), n, nods(s_nap(z_out(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{6n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_10(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{10n, rest}), +nn: T.Le(nods(s_nap(s)), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), s, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{10n, rest}, o), (ord_qa(1n+n, z, Con{10n, rest}, o), (ord_db(1n+n, z, Con{10n, rest}, o), (ord_qb(1n+n, z, Con{10n, rest}, o), (ord_dc(1n+n, z, Con{10n, rest}, o), (ord_qc(1n+n, z, Con{10n, rest}, o), (ord_in_coal(1n+n, z, Con{10n, rest}, o), (ord_in_sand(1n+n, z, Con{10n, rest}, o), (ord_in_out(1n+n, z, Con{10n, rest}, o), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [Or.tally(rest, 10n), Or.tally(z_done(z), 10n), nods(s_nap(s))], Unit{}, {==}), (M.snd(M.Yes(known(10n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{10n, rest}, o)), (({==}, ord_done(1n+n, z, Con{10n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{8n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{5n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(s)), nods(z_n11(z)), nods(z_n12(z)), nods(s_nap(z_side(z)))], (ord_len(1n+n, z, Con{10n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{3n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(s)), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), n, nods(s_nap(z_side(z)))], (ord_fuel(1n+n, z, Con{10n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_10(+n: Nat, +z: Z, +rest: +List<Nat>, +s: Strip, +o: Ord(1n+n, z, Con{10n, rest}), +one: T.Le(1n, nods(s_nap(s))), +top: T.Le(nods(s_nap(s)), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), s, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{10n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{10n, rest}, o)), (ord_db(1n+n, z, Con{10n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{10n, rest}, o)), (ord_dc(1n+n, z, Con{10n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 3n), Or.tally(rest, 3n), Or.count_swap(rest, 3n)) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{10n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{10n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{10n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{10n, rest}, o)), (T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [T.Claim{T.K{1n}, T.V{2n}}], [Or.tally(M.swap(rest), 10n), Or.tally(z_done(z), 10n), nods(s_nap(s))], (one, Unit{}), {==}), (Or.all_swap(~known, rest, M.snd(M.Yes(known(10n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{10n, rest}, o))), (ord_done(1n+n, z, Con{10n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{9n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{8n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(s)), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_side(z)))], (ord_len(1n+n, z, Con{10n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{6n}, T.V{9n}}, T.Claim{T.V{6n}, T.V{9n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(s)), nods(z_n11(z)), nods(z_n12(z)), M.len(M.swap(rest)), n, nods(s_nap(z_side(z))), M.len(rest)], (ord_fuel(1n+n, z, Con{10n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_11(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{11n, rest}), +nn: T.Le(nods(k), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), k, z_n12(z), Con{11n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{11n, rest}, o), (ord_qa(1n+n, z, Con{11n, rest}, o), (ord_db(1n+n, z, Con{11n, rest}, o), (ord_qb(1n+n, z, Con{11n, rest}, o), (ord_dc(1n+n, z, Con{11n, rest}, o), (ord_qc(1n+n, z, Con{11n, rest}, o), (ord_in_coal(1n+n, z, Con{11n, rest}, o), (ord_in_sand(1n+n, z, Con{11n, rest}, o), (ord_in_out(1n+n, z, Con{11n, rest}, o), (ord_in_side(1n+n, z, Con{11n, rest}, o), (M.snd(M.Yes(known(11n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{11n, rest}, o)), (({==}, ord_done(1n+n, z, Con{11n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{8n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{6n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(k), nods(z_n12(z)), nods(z_n11(z))], (ord_len(1n+n, z, Con{11n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{4n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(k), nods(z_n12(z)), M.len(rest), n, nods(z_n11(z))], (ord_fuel(1n+n, z, Con{11n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_11(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{11n, rest}), +one: T.Le(1n, nods(k)), +top: T.Le(nods(k), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), k, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{11n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{11n, rest}, o)), (ord_db(1n+n, z, Con{11n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{11n, rest}, o)), (ord_dc(1n+n, z, Con{11n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 3n), Or.tally(rest, 3n), Or.count_swap(rest, 3n)) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{11n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{11n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{11n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{11n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{11n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(11n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{11n, rest}, o))), (ord_done(1n+n, z, Con{11n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{9n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{8n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(k), nods(z_n12(z)), M.len(rest), nods(z_n11(z))], (ord_len(1n+n, z, Con{11n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{6n}, T.V{9n}}, T.Claim{T.V{6n}, T.V{9n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(k), nods(z_n12(z)), M.len(M.swap(rest)), n, nods(z_n11(z)), M.len(rest)], (ord_fuel(1n+n, z, Con{11n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

def awake_12(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{12n, rest}), +nn: T.Le(nods(k), 0n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), k, Con{12n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{12n, rest}, o), (ord_qa(1n+n, z, Con{12n, rest}, o), (ord_db(1n+n, z, Con{12n, rest}, o), (ord_qb(1n+n, z, Con{12n, rest}, o), (ord_dc(1n+n, z, Con{12n, rest}, o), (ord_qc(1n+n, z, Con{12n, rest}, o), (ord_in_coal(1n+n, z, Con{12n, rest}, o), (ord_in_sand(1n+n, z, Con{12n, rest}, o), (ord_in_out(1n+n, z, Con{12n, rest}, o), (ord_in_side(1n+n, z, Con{12n, rest}, o), (M.snd(M.Yes(known(12n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{12n, rest}, o)), (({==}, ord_done(1n+n, z, Con{12n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{8n}}}}}}}}, T.K{11n}}, T.Claim{T.V{7n}, T.K{0n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(k), nods(z_n12(z))], (ord_len(1n+n, z, Con{12n, rest}, o), (nn, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{8n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{5n}, T.K{0n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(k), M.len(rest), n, nods(z_n12(z))], (ord_fuel(1n+n, z, Con{12n, rest}, o), (nn, Unit{})), {==}))))))))))))))

def asleep_12(+n: Nat, +z: Z, +rest: +List<Nat>, +k: Nat, +o: Ord(1n+n, z, Con{12n, rest}), +one: T.Le(1n, nods(k)), +top: T.Le(nods(k), 1n)) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), k, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (ord_da(1n+n, z, Con{12n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 0n), Or.tally(rest, 0n), Or.count_swap(rest, 0n)) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{12n, rest}, o)), (ord_db(1n+n, z, Con{12n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 4n), Or.tally(rest, 4n), Or.count_swap(rest, 4n)) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{12n, rest}, o)), (ord_dc(1n+n, z, Con{12n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 3n), Or.tally(rest, 3n), Or.count_swap(rest, 3n)) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{12n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{12n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{12n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{12n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{12n, rest}, o)), (Or.all_swap(~known, rest, M.snd(M.Yes(known(12n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{12n, rest}, o))), (ord_done(1n+n, z, Con{12n, rest}, o), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{9n}}}}}}}}, T.K{11n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{0n}, T.V{8n}}], [M.len(M.swap(rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(k), M.len(rest), nods(z_n12(z))], (ord_len(1n+n, z, Con{12n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{8n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{6n}, T.V{9n}}, T.Claim{T.V{6n}, T.V{9n}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(k), M.len(M.swap(rest)), n, nods(z_n12(z)), M.len(rest)], (ord_fuel(1n+n, z, Con{12n, rest}, o), (top, (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), (A.le_of_eq(M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)), Unit{})))), {==}))))))))))))))

# It was listed, so it was not seen yet, and is not listed again.
def once_more(x: Nat, y: Nat, +h: {Nat.add(1n+x, y) == 1n : Nat}) -> {Nat.add(x, 1n) == 1n : Nat}:
  match x:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({Nat.add(1n+r, 1n) == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), Nat.add(2n+r, y), 1n, h)))

def once_seen(x: Nat, y: Nat, +d: Nat, +h: {Nat.add(1n+x, y) == 1n : Nat}, +k: {d == y : Nat}) -> {1n+d == 1n : Nat}:
  match x y:
    case 0n 0n:
      %Equal.sym(Nat, d, 0n, k) : {1n+_ == 1n : Nat}
      {==}
    case 0n 1n+r:
      Empty.absurd({1n+d == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), 2n+r, 1n, h)))
    case 1n+r +y2:
      Empty.absurd({1n+d == 1n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), Nat.add(2n+r, y2), 1n, h)))

# The nap of the smelter's belt went over to the list, if it woke.
def cooked_a(+n: Nat, +z: Z, +rest: +List<Nat>, +p: Pot, +s: Strip, +woke: Bool, +o: Ord(1n+n, z, Con{0n, rest}), +sp: {p_seen(p) == True{} : Bool},
  +fore: T.Le(Nat.add(nods(s_nap(s)), M.ones(woke)), nods(s_nap(z_out(z)))), +back: T.Le(nods(s_nap(z_out(z))), Nat.add(nods(s_nap(s)), M.ones(woke)))) -> Ord(n, Z{p, z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), s, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.wake(woke, 6n, rest)):
  ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {1n+Or.tally(z_done(z), 0n) == M.ones(_) : Nat}
    once_seen(Or.tally(rest, 0n), M.ones(p_seen(z_a(z))), Or.tally(z_done(z), 0n), ord_qa(1n+n, z, Con{0n, rest}, o), ord_da(1n+n, z, Con{0n, rest}, o))), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {Nat.add(Or.tally(M.wake(woke, 6n, rest), 0n), M.ones(_)) == 1n : Nat}
    %Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 0n), Or.tally(rest, 0n), wake_same(woke, rest, 6n, 0n, {==})) : {Nat.add(_, 1n) == 1n : Nat}
    once_more(Or.tally(rest, 0n), M.ones(p_seen(z_a(z))), ord_qa(1n+n, z, Con{0n, rest}, o))), (ord_db(1n+n, z, Con{0n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 4n), Or.tally(rest, 4n), wake_same(woke, rest, 6n, 4n, {==})) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{0n, rest}, o)), (ord_dc(1n+n, z, Con{0n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 3n), Or.tally(rest, 3n), wake_same(woke, rest, 6n, 3n, {==})) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 8n), Or.tally(rest, 8n), wake_same(woke, rest, 6n, 8n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 9n), Or.tally(rest, 9n), wake_same(woke, rest, 6n, 9n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{0n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 6n), Nat.add(Or.tally(rest, 6n), M.ones(woke)), wake_more(woke, rest, 6n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(s)))))
    T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{1n}}}], [Or.tally(rest, 6n), M.ones(woke), Or.tally(z_done(z), 6n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_in_out(1n+n, z, Con{0n, rest}, o), (back, Unit{})), {==})), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 10n), Or.tally(rest, 10n), wake_same(woke, rest, 6n, 10n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{0n, rest}, o)), (wake_all(woke, rest, 6n, M.snd(M.Yes(known(0n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{0n, rest}, o)), {==}), (({==}, ord_done(1n+n, z, Con{0n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{9n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.Plus{T.V{4n}, T.V{10n}}, T.V{9n}}, T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{10n}}}], [M.len(M.wake(woke, 6n, rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_out(z))), M.ones(woke)], (ord_len(1n+n, z, Con{0n, rest}, o), (fore, (A.le_of_eq(M.len(M.wake(woke, 6n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 6n)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{10n}}, T.V{8n}}, T.Claim{T.Plus{T.V{2n}, T.V{10n}}, T.V{8n}}, T.Claim{T.V{8n}, T.K{1n}}, T.Claim{T.V{6n}, T.Plus{T.V{9n}, T.V{10n}}}, T.Claim{T.V{6n}, T.Plus{T.V{9n}, T.V{10n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(M.wake(woke, 6n, rest)), n, nods(s_nap(z_out(z))), M.len(rest), M.ones(woke)], (ord_fuel(1n+n, z, Con{0n, rest}, o), (fore, (fore, (T.bit_le(Nat.is_eq(s_nap(z_out(z)), 60n)), (A.le_of_eq(M.len(M.wake(woke, 6n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 6n)), (A.le_of_eq(M.len(M.wake(woke, 6n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 6n)), Unit{})))))), {==}))))))))))))))

# The nap of the smelter's belt went over to the list, if it woke.
def cooked_b(+n: Nat, +z: Z, +rest: +List<Nat>, +p: Pot, +s: Strip, +woke: Bool, +o: Ord(1n+n, z, Con{4n, rest}), +sp: {p_seen(p) == True{} : Bool},
  +fore: T.Le(Nat.add(nods(s_nap(s)), M.ones(woke)), nods(s_nap(z_out(z)))), +back: T.Le(nods(s_nap(z_out(z))), Nat.add(nods(s_nap(s)), M.ones(woke)))) -> Ord(n, Z{z_a(z), p, z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), s, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.wake(woke, 6n, rest)):
  (ord_da(1n+n, z, Con{4n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 0n), Or.tally(rest, 0n), wake_same(woke, rest, 6n, 0n, {==})) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {1n+Or.tally(z_done(z), 4n) == M.ones(_) : Nat}
    once_seen(Or.tally(rest, 4n), M.ones(p_seen(z_b(z))), Or.tally(z_done(z), 4n), ord_qb(1n+n, z, Con{4n, rest}, o), ord_db(1n+n, z, Con{4n, rest}, o))), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {Nat.add(Or.tally(M.wake(woke, 6n, rest), 4n), M.ones(_)) == 1n : Nat}
    %Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 4n), Or.tally(rest, 4n), wake_same(woke, rest, 6n, 4n, {==})) : {Nat.add(_, 1n) == 1n : Nat}
    once_more(Or.tally(rest, 4n), M.ones(p_seen(z_b(z))), ord_qb(1n+n, z, Con{4n, rest}, o))), (ord_dc(1n+n, z, Con{4n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 3n), Or.tally(rest, 3n), wake_same(woke, rest, 6n, 3n, {==})) : {Nat.add(_, M.ones(p_seen(z_c(z)))) == 1n : Nat}
    ord_qc(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 8n), Or.tally(rest, 8n), wake_same(woke, rest, 6n, 8n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 9n), Or.tally(rest, 9n), wake_same(woke, rest, 6n, 9n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{4n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 6n), Nat.add(Or.tally(rest, 6n), M.ones(woke)), wake_more(woke, rest, 6n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(s)))))
    T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{1n}}}], [Or.tally(rest, 6n), M.ones(woke), Or.tally(z_done(z), 6n), nods(s_nap(s)), nods(s_nap(z_out(z)))], (ord_in_out(1n+n, z, Con{4n, rest}, o), (back, Unit{})), {==})), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 6n, rest), 10n), Or.tally(rest, 10n), wake_same(woke, rest, 6n, 10n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(z_side(z))))))
    ord_in_side(1n+n, z, Con{4n, rest}, o)), (wake_all(woke, rest, 6n, M.snd(M.Yes(known(4n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{4n, rest}, o)), {==}), (({==}, ord_done(1n+n, z, Con{4n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{9n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.Plus{T.V{4n}, T.V{10n}}, T.V{9n}}, T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{10n}}}], [M.len(M.wake(woke, 6n, rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_out(z))), M.ones(woke)], (ord_len(1n+n, z, Con{4n, rest}, o), (fore, (A.le_of_eq(M.len(M.wake(woke, 6n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 6n)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{8n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.Plus{T.V{2n}, T.V{10n}}, T.V{8n}}, T.Claim{T.Plus{T.V{2n}, T.V{10n}}, T.V{8n}}, T.Claim{T.V{8n}, T.K{1n}}, T.Claim{T.V{6n}, T.Plus{T.V{9n}, T.V{10n}}}, T.Claim{T.V{6n}, T.Plus{T.V{9n}, T.V{10n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(s)), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(M.wake(woke, 6n, rest)), n, nods(s_nap(z_out(z))), M.len(rest), M.ones(woke)], (ord_fuel(1n+n, z, Con{4n, rest}, o), (fore, (fore, (T.bit_le(Nat.is_eq(s_nap(z_out(z)), 60n)), (A.le_of_eq(M.len(M.wake(woke, 6n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 6n)), (A.le_of_eq(M.len(M.wake(woke, 6n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 6n)), Unit{})))))), {==}))))))))))))))

# The nap of the smelter's belt went over to the list, if it woke.
def cooked_c(+n: Nat, +z: Z, +rest: +List<Nat>, +p: Pot, +s: Strip, +woke: Bool, +o: Ord(1n+n, z, Con{3n, rest}), +sp: {p_seen(p) == True{} : Bool},
  +fore: T.Le(Nat.add(nods(s_nap(s)), M.ones(woke)), nods(s_nap(z_side(z)))), +back: T.Le(nods(s_nap(z_side(z))), Nat.add(nods(s_nap(s)), M.ones(woke)))) -> Ord(n, Z{z_a(z), z_b(z), p, z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), s, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.wake(woke, 10n, rest)):
  (ord_da(1n+n, z, Con{3n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 0n), Or.tally(rest, 0n), wake_same(woke, rest, 10n, 0n, {==})) : {Nat.add(_, M.ones(p_seen(z_a(z)))) == 1n : Nat}
    ord_qa(1n+n, z, Con{3n, rest}, o)), (ord_db(1n+n, z, Con{3n, rest}, o), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 4n), Or.tally(rest, 4n), wake_same(woke, rest, 10n, 4n, {==})) : {Nat.add(_, M.ones(p_seen(z_b(z)))) == 1n : Nat}
    ord_qb(1n+n, z, Con{3n, rest}, o)), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {1n+Or.tally(z_done(z), 3n) == M.ones(_) : Nat}
    once_seen(Or.tally(rest, 3n), M.ones(p_seen(z_c(z))), Or.tally(z_done(z), 3n), ord_qc(1n+n, z, Con{3n, rest}, o), ord_dc(1n+n, z, Con{3n, rest}, o))), ((%Equal.sym(Bool, p_seen(p), True{}, sp) : {Nat.add(Or.tally(M.wake(woke, 10n, rest), 3n), M.ones(_)) == 1n : Nat}
    %Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 3n), Or.tally(rest, 3n), wake_same(woke, rest, 10n, 3n, {==})) : {Nat.add(_, 1n) == 1n : Nat}
    once_more(Or.tally(rest, 3n), M.ones(p_seen(z_c(z))), ord_qc(1n+n, z, Con{3n, rest}, o))), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 8n), Or.tally(rest, 8n), wake_same(woke, rest, 10n, 8n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 8n), nods(s_nap(z_coal(z))))))
    ord_in_coal(1n+n, z, Con{3n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 9n), Or.tally(rest, 9n), wake_same(woke, rest, 10n, 9n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 9n), nods(s_nap(z_sand(z))))))
    ord_in_sand(1n+n, z, Con{3n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 10n, 6n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 6n), nods(s_nap(z_out(z))))))
    ord_in_out(1n+n, z, Con{3n, rest}, o)), ((%Equal.sym(Nat, Or.tally(M.wake(woke, 10n, rest), 10n), Nat.add(Or.tally(rest, 10n), M.ones(woke)), wake_more(woke, rest, 10n, {==})) : T.Le(1n, Nat.add(_, Nat.add(Or.tally(z_done(z), 10n), nods(s_nap(s)))))
    T.lin(T.Claim{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{1n}}}], [Or.tally(rest, 10n), M.ones(woke), Or.tally(z_done(z), 10n), nods(s_nap(s)), nods(s_nap(z_side(z)))], (ord_in_side(1n+n, z, Con{3n, rest}, o), (back, Unit{})), {==})), (wake_all(woke, rest, 10n, M.snd(M.Yes(known(3n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{3n, rest}, o)), {==}), (({==}, ord_done(1n+n, z, Con{3n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{9n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, T.Claim{T.Plus{T.V{5n}, T.V{10n}}, T.V{9n}}, T.Claim{T.V{0n}, T.Plus{T.V{8n}, T.V{10n}}}], [M.len(M.wake(woke, 10n, rest)), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(s)), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), nods(s_nap(z_side(z))), M.ones(woke)], (ord_len(1n+n, z, Con{3n, rest}, o), (fore, (A.le_of_eq(M.len(M.wake(woke, 10n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 10n)), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{9n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, T.Claim{T.Plus{T.V{3n}, T.V{10n}}, T.V{8n}}, T.Claim{T.Plus{T.V{3n}, T.V{10n}}, T.V{8n}}, T.Claim{T.V{8n}, T.K{1n}}, T.Claim{T.V{6n}, T.Plus{T.V{9n}, T.V{10n}}}, T.Claim{T.V{6n}, T.Plus{T.V{9n}, T.V{10n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(s)), nods(z_n11(z)), nods(z_n12(z)), M.len(M.wake(woke, 10n, rest)), n, nods(s_nap(z_side(z))), M.len(rest), M.ones(woke)], (ord_fuel(1n+n, z, Con{3n, rest}, o), (fore, (fore, (T.bit_le(Nat.is_eq(s_nap(z_side(z)), 60n)), (A.le_of_eq(M.len(M.wake(woke, 10n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 10n)), (A.le_of_eq(M.len(M.wake(woke, 10n, rest)), Nat.add(M.len(rest), M.ones(woke)), wake_len(woke, rest, 10n)), Unit{})))))), {==}))))))))))))))

def idle_13(+n: Nat, +z: Z, +rest: +List<Nat>, +o: Ord(1n+n, z, Con{13n, rest})) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{13n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{13n, rest}, o), (ord_qa(1n+n, z, Con{13n, rest}, o), (ord_db(1n+n, z, Con{13n, rest}, o), (ord_qb(1n+n, z, Con{13n, rest}, o), (ord_dc(1n+n, z, Con{13n, rest}, o), (ord_qc(1n+n, z, Con{13n, rest}, o), (ord_in_coal(1n+n, z, Con{13n, rest}, o), (ord_in_sand(1n+n, z, Con{13n, rest}, o), (ord_in_out(1n+n, z, Con{13n, rest}, o), (ord_in_side(1n+n, z, Con{13n, rest}, o), (M.snd(M.Yes(known(13n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{13n, rest}, o)), (({==}, ord_done(1n+n, z, Con{13n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z))], (ord_len(1n+n, z, Con{13n, rest}, o), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), n], (ord_fuel(1n+n, z, Con{13n, rest}, o), Unit{}), {==}))))))))))))))

def idle_14(+n: Nat, +z: Z, +rest: +List<Nat>, +o: Ord(1n+n, z, Con{14n, rest})) -> Ord(n, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{14n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (ord_da(1n+n, z, Con{14n, rest}, o), (ord_qa(1n+n, z, Con{14n, rest}, o), (ord_db(1n+n, z, Con{14n, rest}, o), (ord_qb(1n+n, z, Con{14n, rest}, o), (ord_dc(1n+n, z, Con{14n, rest}, o), (ord_qc(1n+n, z, Con{14n, rest}, o), (ord_in_coal(1n+n, z, Con{14n, rest}, o), (ord_in_sand(1n+n, z, Con{14n, rest}, o), (ord_in_out(1n+n, z, Con{14n, rest}, o), (ord_in_side(1n+n, z, Con{14n, rest}, o), (M.snd(M.Yes(known(14n)), Or.All(~known, rest), ord_todo(1n+n, z, Con{14n, rest}, o)), (({==}, ord_done(1n+n, z, Con{14n, rest}, o)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}}}}}}, T.K{11n}}], [M.len(rest), M.len(z_done(z)), nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z))], (ord_len(1n+n, z, Con{14n, rest}, o), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.V{6n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{6n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [nods(s_nap(z_coal(z))), nods(s_nap(z_sand(z))), nods(s_nap(z_out(z))), nods(s_nap(z_side(z))), nods(z_n11(z)), nods(z_n12(z)), M.len(rest), n], (ord_fuel(1n+n, z, Con{14n, rest}, o), Unit{}), {==}))))))))))))))


# ---- What a smelter's update does to the facts ----

def Honest(t: M.Timing, +x: Nat, +y: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(x, y)

# Belt 6 or 10 was visited or got an item: n came.
def gets(n: Nat, v: Bool) -> Bool:
  match n:
    case 0n:
      v
    case 1n+k:
      True{}

def lays(n: Nat, l: Nat) -> Nat:
  match n:
    case 0n:
      l
    case 1n+k:
      0n

def few(+u: Nat, m: Nat, +le: T.Le(30n, u), +h: T.Le(Nat.mul(u, m), 88n)) -> T.Le(m, 2n):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n++r:
      Empty.absurd(T.Le(3n+r, 2n), A.false_true(A.le_trans(90n, Nat.mul(u, 3n), 88n, A.mul_le_mul_r(30n, u, 3n, le), A.le_trans(Nat.mul(u, 3n), Nat.mul(u, 3n+r), 88n, A.mul_le_mul_l(u, 3n, 3n+r, A.zero_le(r)), h))))

def heavy_c(+x: Nat, +l: Nat, +h: T.Le(x, 23n), +k: T.Le(l, 117n)) -> T.Le(Nat.add(Nat.mul(40n, x), l), 1037n):
  A.add_le_add(Nat.mul(40n, x), 920n, l, 117n, A.mul_le_mul_l(40n, x, 23n, h), k)

def heavy_s(+x: Nat, +l: Nat, +h: T.Le(x, 24n), +k: T.Le(l, 117n)) -> T.Le(Nat.add(Nat.mul(20n, x), l), 597n):
  A.add_le_add(Nat.mul(20n, x), 480n, l, 117n, A.mul_le_mul_l(20n, x, 24n, h), k)

def cold(warm: Bool, +m: Nat, +cx: Nat, +e: {Bool.and(warm, Nat.is_lt(m, 10n)) == False{} : Bool}, +le: T.Le(m, 2n), w: St.OneOf({warm == True{} : Bool}, T.Le(cx, 1037n))) -> T.Le(cx, 1037n):
  match warm w:
    case False{} Inl{x}:
      Empty.absurd(T.Le(cx, 1037n), A.false_true(x))
    case False{} Inr{x}:
      x
    case True{} Inr{x}:
      x
    case True{} Inl{x}:
      Empty.absurd(T.Le(cx, 1037n), A.false_true(A.le_trans(10n, m, 2n, A.le_of_lt_false(m, 10n, e), le)))

def unseen(b: Bool, +x: Nat, +h: {Nat.add(1n+x, M.ones(b)) == 1n : Nat}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_trans(2n, 2n+x, 1n, A.zero_le(x), (%A.add_comm(x, 1n) : T.Le(1n+_, 1n)
        A.le_of_eq(1n+Nat.add(x, 1n), 1n, h)))))

def shift_start(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32, +no: {seen == False{} : Bool}, x: Shift(t, seen, did, p0, p)) -> M.Both({did == 0n : Nat}, {p == p0 : U32}):
  match seen:
    case False{}:
      x
    case True{}:
      Empty.absurd(M.Both({did == 0n : Nat}, {p == p0 : U32}), A.true_false(no))

def shift_go(+t: M.Timing, +did: Nat, +p0: U32, +p: U32, +q: U32, +e: {p == p0 : U32}, x: St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p) : U32}), M.Both({did == 0n : Nat}, {q == p : U32}))) -> Shift(t, True{}, did, p0, q):
  %e : Shift(t, True{}, did, _, q)
  x

def ones_le(+b: Bool) -> T.Le(M.ones(b), 1n):
  T.bit_le(b)

def bare_row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load), +none: {Dr.many(d) == 0n : Nat}) -> {load == M.Empty{} : M.Load}:
  match d load:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +w}:
      Empty.absurd({M.Three{a, p, b, q, k, w} == M.Empty{} : M.Load}, r)
    case Dr.D1{e} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, none)))
    case Dr.D2{e, f} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, none)))
    case Dr.D3{e, f, h} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, none)))

def draw_on(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +s: Strip, +ah: Nat, +ah2: Nat, +le: T.Le(y, y2), +at: T.Le(ah, ah2), x: Drawing(e, p, full, a, h, y, s, ah)) -> Drawing(e, p, full, a, h, y2, s, ah2):
  match x:
    case Inl{z}:
      (g, low) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s)), y2, le, g), low)}
    case Inr{z}:
      (g, some) = z
      Inr{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 8n, Dr.rear(s_due(s)), y2, le, g), A.le_trans(1n, ah, ah2, some, at))}

def timer_on(fire: Bool, seen: Bool, +made: Nat, +v: Bool, n: Nat, +r: Nat, +r2: Nat, +same: St.OneOf({r2 == r : Nat}, T.Le(1n, n)), x: Timer(fire, seen, made, v, r)) -> Timer(fire, seen, made, gets(n, v), r2):
  match fire seen n same:
    case True{} True{} 1n++k +y:
      Inr{Inl{{==}}}
    case True{} True{} 0n Inl{y}:
      %Equal.sym(Nat, r2, r, y) : Timer(True{}, True{}, made, v, _)
      x
    case True{} True{} 0n Inr{y}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.false_true(y))
    case True{} False{} +k +y:
      Unit{}
    case False{} True{} +k +y:
      Unit{}
    case False{} False{} +k +y:
      Unit{}

def timer_new(fire: Bool, +made: Nat, +v: Bool, n: Nat, +r: Nat, +r2: Nat, +same: St.OneOf({r2 == r : Nat}, T.Le(1n, n)), x: St.OneOf({fire == False{} : Bool}, St.OneOf({made == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, r))))) -> Timer(fire, True{}, made, gets(n, v), r2):
  match fire n same x:
    case False{} +k +y +w:
      Unit{}
    case True{} 1n++k +y +w:
      Inr{Inl{{==}}}
    case True{} 0n +y Inl{w}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.true_false(w))
    case True{} 0n +y Inr{Inl{w}}:
      Inl{w}
    case True{} 0n +y Inr{Inr{Inl{w}}}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.false_true(w))
    case True{} 0n Inl{y} Inr{Inr{Inr{w}}}:
      %Equal.sym(Nat, r2, r, y) : Timer(True{}, True{}, made, v, _)
      Inr{Inr{w}}
    case True{} 0n Inr{y} Inr{Inr{Inr{w}}}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.false_true(y))

def kept_on(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +did2: Nat, +left2: Nat, +si2: Nat, +fin: Nat, +a: Honest(t, Nat.add(did2, left2), Nat.add(Nat.add(did, left), Nat.mul(40n, fin))), +b: T.Le(Nat.add(si, fin), si2),
  +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did2, left2, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +m = {A.mul_le_mul_l(40n, Nat.add(si, fin), si2, b) : T.Le(Nat.mul(40n, Nat.add(si, fin)), Nat.mul(40n, si2))}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{40n, T.V{3n}}, T.K{117n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.V{5n}}}, T.Plus{T.Times{40n, T.V{6n}}, T.K{117n}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{40n, T.V{7n}}}}, T.Claim{T.Times{40n, T.Plus{T.V{6n}, T.V{7n}}}, T.Times{40n, T.V{3n}}}], [h0, did2, left2, si2, did, left, si, fin], (x, (a, (m, Unit{}))), {==})

def honest_le(t: M.Timing, +x: Nat, +y: Nat, +x2: Nat, +y2: Nat, +a: T.Le(Nat.add(x2, y), Nat.add(x, y2)), +h: Honest(t, x, y)) -> Honest(t, x2, y2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.V{2n}}], [x2, y2, y, x], (a, (h, Unit{})), {==})

def out_lane_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +la: Lane(o, v, 5n, 12n, M.Silicon{}, s0), +gr: OutGrew(o, v, n, s0, s, woke)) -> Lane(o, v, 5n, 12n, M.Silicon{}, s):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Lane(o, v, 5n, 12n, M.Silicon{}, _)
      la
    case 1n++m:
      outnew_lane(o, v, 1n+m, s0, s, woke, gr)

def out_many_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: OutGrew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(s_due(_)) == Nat.add(Dr.many(s_due(s0)), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(s_due(s0)), 0n), Dr.many(s_due(s0)), A.add_zero(Dr.many(s_due(s0))))
    case 1n++m:
      outnew_many(o, v, 1n+m, s0, s, woke, gr)

def out_nap_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: OutGrew(o, v, n, s0, s, woke)) -> {Nat.add(nods(s_nap(s)), M.ones(woke)) == nods(s_nap(s0)) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(_)), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(s0)), M.ones(_)) == nods(s_nap(s0)) : Nat}
      A.add_zero(nods(s_nap(s0)))
    case 1n++m:
      %Equal.sym(Nat, s_nap(s), 0n, outnew_nap(o, v, 1n+m, s0, s, woke, gr)) : {Nat.add(nods(_), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(s_nap(s0), 60n), outnew_woke(o, v, 1n+m, s0, s, woke, gr)) : {M.ones(_) == nods(s_nap(s0)) : Nat}
      {==}

def out_same(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: OutGrew(o, v, n, s0, s, woke)) -> St.OneOf({Dr.rear(s_due(s)) == Dr.rear(s_due(s0)) : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{Equal.cong(Strip, Nat, w => Dr.rear(s_due(w)), s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr))}
    case 1n++m:
      Inr{A.zero_le(m)}

def phase_late(+l: Nat, +many: Nat, +ah: Nat, +ah2: Nat, +at: T.Le(ah, ah2), x: St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ah)))) -> St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ah2))):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (z, some) = y
      Inr{(z, A.le_trans(1n, ah, ah2, some, at))}

def phase_on(v: Bool, +l: Nat, +many: Nat, +ah: Nat, +ah2: Nat, +at: T.Le(ah, ah2), x: Phase(v, l, many, ah)) -> Phase(v, l, many, ah2):
  match v:
    case True{}:
      x
    case False{}:
      phase_late(l, many, ah, ah2, at, x)

def out_come(+x: Nat, +y: Nat, +w: Nat, +e: {x == Nat.add(y, 1n+w) : Nat}) -> T.Le(1n, x):
  T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.V{0n}}], [x, y, w], (A.le_of_eq(Nat.add(y, 1n+w), x, Equal.sym(Nat, x, Nat.add(y, 1n+w), e)), Unit{}), {==})

def out_pot(+e: Env, +w: Nat, +s0: Strip, +s: Strip, +v: Bool, +l: Nat, +m: Nat, +sp: Nat, +ah: Nat, +m2: Nat, +sp2: Nat, +fin: Nat, +four: T.Le(e_lag(e), 4n),
  +flow: T.Le(Nat.mul(36n, Nat.add(m2, 1n+w)), Nat.mul(36n, Nat.add(m, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +old: Outlet(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah),
  rear: St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add(8n, Nat.mul(5n, 1n+w))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul(5n, 1n+w))))) ->
    T.Le(Nat.add(Nat.mul(2n, Dr.rear(s_due(s))), Nat.add(Nat.mul(36n, m2), Nat.mul(2n, 1n))), Nat.add(sp2, Nat.mul(2n, 0n))):
  match rear:
    case Inl{+g}:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{2n, T.K{1n}}}}, T.Plus{T.V{2n}, T.Times{2n, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Claim{T.V{0n}, T.Plus{T.K{8n}, T.Times{5n, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Claim{T.Times{36n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}}, T.Times{36n, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.Plus{T.V{6n}, T.Times{40n, T.V{5n}}}, T.V{2n}}, T.Claim{T.Plus{T.Times{2n, T.V{7n}}, T.Plus{T.Times{36n, T.V{4n}}, T.Times{2n, T.V{8n}}}}, T.Plus{T.V{6n}, T.Times{2n, T.V{9n}}}}, T.Claim{T.V{9n}, T.V{10n}}, T.Claim{T.V{9n}, T.V{10n}}, T.Claim{T.V{10n}, T.K{4n}}, T.Claim{T.V{10n}, T.K{4n}}], [Dr.rear(s_due(s)), m2, sp2, w, m, fin, sp, Dr.rear(s_due(s0)), M.ones(v), l, e_lag(e)], (g, (g, (flow, (grow, (outlet_pot(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (outlet_lag(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (outlet_lag(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (four, (four, Unit{}))))))))), {==})
    case Inr{+g}:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{2n, T.K{1n}}}}, T.Plus{T.V{2n}, T.Times{2n, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{5n, T.Plus{T.K{1n}, T.V{4n}}}}}, T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{5n, T.Plus{T.K{1n}, T.V{4n}}}}}, T.Claim{T.Times{36n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{4n}}}}, T.Times{36n, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{40n, T.V{6n}}}, T.V{2n}}, T.Claim{T.Plus{T.Times{2n, T.V{3n}}, T.Plus{T.Times{36n, T.V{5n}}, T.Times{2n, T.V{8n}}}}, T.Plus{T.V{7n}, T.Times{2n, T.V{9n}}}}, T.Claim{T.V{9n}, T.V{10n}}, T.Claim{T.V{9n}, T.V{10n}}, T.Claim{T.V{10n}, T.K{4n}}, T.Claim{T.V{10n}, T.K{4n}}], [Dr.rear(s_due(s)), m2, sp2, Dr.rear(s_due(s0)), w, m, fin, sp, M.ones(v), l, e_lag(e)], (g, (g, (flow, (grow, (outlet_pot(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (outlet_lag(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (outlet_lag(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (four, (four, Unit{}))))))))), {==})

def out_outlet(+e: Env, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +v: Bool, +l: Nat, +m: Nat, +sp: Nat, +ah: Nat, +m2: Nat, +sp2: Nat, +ah2: Nat, +fin: Nat, +gr: OutGrew(e_o(e), e_v(e), n, s0, s, woke), +four: T.Le(e_lag(e), 4n),
  +flow: T.Le(Nat.mul(36n, Nat.add(m2, n)), Nat.mul(36n, Nat.add(m, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +at: T.Le(ah, ah2), +old: Outlet(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah)) -> Outlet(e, 2n, s, gets(n, v), lays(n, l), Nat.mul(36n, m2), sp2, ah2):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Outlet(e, 2n, _, v, l, Nat.mul(36n, m2), sp2, ah2)
      (outlet_low(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), (T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.V{3n}, T.Times{2n, T.V{4n}}}}, [T.Claim{T.Times{36n, T.Plus{T.V{1n}, T.K{0n}}}, T.Times{36n, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{40n, T.V{6n}}}, T.V{3n}}, T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Plus{T.Times{36n, T.V{5n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.V{7n}, T.Times{2n, T.V{4n}}}}], [Dr.rear(s_due(s0)), m2, M.ones(v), sp2, l, m, fin, sp], (flow, (grow, (outlet_pot(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old), Unit{}))), {==}),
        (phase_on(v, l, Dr.many(s_due(s0)), ah, ah2, at, outlet_phase(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old)), outlet_lag(e, 2n, s0, v, l, Nat.mul(36n, m), sp, ah, old))))
    case 1n++w:
      (Inl{(out_come(Dr.many(s_due(s)), Dr.many(s_due(s0)), w, outnew_many(e_o(e), e_v(e), 1n+w, s0, s, woke, gr)), outnew_far(e_o(e), e_v(e), 1n+w, s0, s, woke, gr))},
        (out_pot(e, w, s0, s, v, l, m, sp, ah, m2, sp2, fin, four, flow, grow, old, outnew_rear(e_o(e), e_v(e), 1n+w, s0, s, woke, gr)), ({==}, A.zero_le(e_lag(e)))))

def side_lane_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +la: Lane(o, v, 12n, 28n, M.Silicon{}, s0), +gr: SideGrew(o, v, n, s0, s, woke)) -> Lane(o, v, 12n, 28n, M.Silicon{}, s):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Lane(o, v, 12n, 28n, M.Silicon{}, _)
      la
    case 1n++m:
      sidenew_lane(o, v, 1n+m, s0, s, woke, gr)

def side_many_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: SideGrew(o, v, n, s0, s, woke)) -> {Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Dr.many(s_due(_)) == Nat.add(Dr.many(s_due(s0)), 0n) : Nat}
      Equal.sym(Nat, Nat.add(Dr.many(s_due(s0)), 0n), Dr.many(s_due(s0)), A.add_zero(Dr.many(s_due(s0))))
    case 1n++m:
      sidenew_many(o, v, 1n+m, s0, s, woke, gr)

def side_nap_on(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: SideGrew(o, v, n, s0, s, woke)) -> {Nat.add(nods(s_nap(s)), M.ones(woke)) == nods(s_nap(s0)) : Nat}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(_)), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, False{}, M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : {Nat.add(nods(s_nap(s0)), M.ones(_)) == nods(s_nap(s0)) : Nat}
      A.add_zero(nods(s_nap(s0)))
    case 1n++m:
      %Equal.sym(Nat, s_nap(s), 0n, sidenew_nap(o, v, 1n+m, s0, s, woke, gr)) : {Nat.add(nods(_), M.ones(woke)) == nods(s_nap(s0)) : Nat}
      %Equal.sym(Bool, woke, Nat.is_eq(s_nap(s0), 60n), sidenew_woke(o, v, 1n+m, s0, s, woke, gr)) : {M.ones(_) == nods(s_nap(s0)) : Nat}
      {==}

def side_same(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +gr: SideGrew(o, v, n, s0, s, woke)) -> St.OneOf({Dr.rear(s_due(s)) == Dr.rear(s_due(s0)) : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{Equal.cong(Strip, Nat, w => Dr.rear(s_due(w)), s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr))}
    case 1n++m:
      Inr{A.zero_le(m)}

def side_come(+x: Nat, +y: Nat, +w: Nat, +e: {x == Nat.add(y, 1n+w) : Nat}) -> T.Le(1n, x):
  T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.V{0n}}], [x, y, w], (A.le_of_eq(Nat.add(y, 1n+w), x, Equal.sym(Nat, x, Nat.add(y, 1n+w), e)), Unit{}), {==})

def side_pot(+e: Env, +w: Nat, +s0: Strip, +s: Strip, +v: Bool, +l: Nat, +m: Nat, +sp: Nat, +ah: Nat, +m2: Nat, +sp2: Nat, +fin: Nat, +four: T.Le(e_lag(e), 4n),
  +flow: T.Le(Nat.mul(34n, Nat.add(m2, 1n+w)), Nat.mul(34n, Nat.add(m, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +old: Outlet(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah),
  rear: St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add(17n, Nat.mul(12n, 1n+w))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul(12n, 1n+w))))) ->
    T.Le(Nat.add(Nat.mul(1n, Dr.rear(s_due(s))), Nat.add(Nat.mul(34n, m2), Nat.mul(1n, 1n))), Nat.add(sp2, Nat.mul(1n, 0n))):
  match rear:
    case Inl{+g}:
      T.lin(T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{1n, T.K{1n}}}}, T.Plus{T.V{2n}, T.Times{1n, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Times{12n, T.Plus{T.K{1n}, T.V{3n}}}}}, T.Claim{T.Times{34n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{3n}}}}, T.Times{34n, T.Plus{T.V{4n}, T.V{5n}}}}, T.Claim{T.Plus{T.V{6n}, T.Times{40n, T.V{5n}}}, T.V{2n}}, T.Claim{T.Plus{T.Times{1n, T.V{7n}}, T.Plus{T.Times{34n, T.V{4n}}, T.Times{1n, T.V{8n}}}}, T.Plus{T.V{6n}, T.Times{1n, T.V{9n}}}}, T.Claim{T.V{9n}, T.V{10n}}, T.Claim{T.V{10n}, T.K{4n}}], [Dr.rear(s_due(s)), m2, sp2, w, m, fin, sp, Dr.rear(s_due(s0)), M.ones(v), l, e_lag(e)], (g, (flow, (grow, (outlet_pot(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old), (outlet_lag(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old), (four, Unit{})))))), {==})
    case Inr{+g}:
      T.lin(T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{1n, T.K{1n}}}}, T.Plus{T.V{2n}, T.Times{1n, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Times{12n, T.Plus{T.K{1n}, T.V{4n}}}}}, T.Claim{T.Times{34n, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{4n}}}}, T.Times{34n, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{40n, T.V{6n}}}, T.V{2n}}, T.Claim{T.Plus{T.Times{1n, T.V{3n}}, T.Plus{T.Times{34n, T.V{5n}}, T.Times{1n, T.V{8n}}}}, T.Plus{T.V{7n}, T.Times{1n, T.V{9n}}}}, T.Claim{T.V{9n}, T.V{10n}}, T.Claim{T.V{10n}, T.K{4n}}], [Dr.rear(s_due(s)), m2, sp2, Dr.rear(s_due(s0)), w, m, fin, sp, M.ones(v), l, e_lag(e)], (g, (flow, (grow, (outlet_pot(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old), (outlet_lag(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old), (four, Unit{})))))), {==})

def side_outlet(+e: Env, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +v: Bool, +l: Nat, +m: Nat, +sp: Nat, +ah: Nat, +m2: Nat, +sp2: Nat, +ah2: Nat, +fin: Nat, +gr: SideGrew(e_o(e), e_u(e), n, s0, s, woke), +four: T.Le(e_lag(e), 4n),
  +flow: T.Le(Nat.mul(34n, Nat.add(m2, n)), Nat.mul(34n, Nat.add(m, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +at: T.Le(ah, ah2), +old: Outlet(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah)) -> Outlet(e, 1n, s, gets(n, v), lays(n, l), Nat.mul(34n, m2), sp2, ah2):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)) : Outlet(e, 1n, _, v, l, Nat.mul(34n, m2), sp2, ah2)
      (outlet_low(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old), (T.lin(T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{1n, T.V{2n}}}}, T.Plus{T.V{3n}, T.Times{1n, T.V{4n}}}}, [T.Claim{T.Times{34n, T.Plus{T.V{1n}, T.K{0n}}}, T.Times{34n, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{40n, T.V{6n}}}, T.V{3n}}, T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.Plus{T.Times{34n, T.V{5n}}, T.Times{1n, T.V{2n}}}}, T.Plus{T.V{7n}, T.Times{1n, T.V{4n}}}}], [Dr.rear(s_due(s0)), m2, M.ones(v), sp2, l, m, fin, sp], (flow, (grow, (outlet_pot(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old), Unit{}))), {==}),
        (phase_on(v, l, Dr.many(s_due(s0)), ah, ah2, at, outlet_phase(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old)), outlet_lag(e, 1n, s0, v, l, Nat.mul(34n, m), sp, ah, old))))
    case 1n++w:
      (Inl{(side_come(Dr.many(s_due(s)), Dr.many(s_due(s0)), w, sidenew_many(e_o(e), e_u(e), 1n+w, s0, s, woke, gr)), sidenew_far(e_o(e), e_u(e), 1n+w, s0, s, woke, gr))},
        (side_pot(e, w, s0, s, v, l, m, sp, ah, m2, sp2, fin, four, flow, grow, old, sidenew_rear(e_o(e), e_u(e), 1n+w, s0, s, woke, gr)), ({==}, A.zero_le(e_lag(e)))))


# ---- A visit to a smelter ----

# What one update does: a, s, m, q and lf are the smelter's coal, sand, silicon, progress
# and steps left after it. fin: 1 if it ended a craft, did: 1 if it worked, n: silicon given.
def Books(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32) -> Data:
  M.Both(T.Le(a, p_coal(p)), M.Both(T.Le(s, p_sand(p)), M.Both(Cr.Craft(t, lf, q), M.Both(St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32})), M.Both(T.Le(Nat.add(m, n), Nat.add(p_made(p), fin)), M.Both(T.Le(Nat.add(p_made(p), fin), Nat.add(m, n)), M.Both(T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf), M.Both(T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did))), M.Both(T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p))), M.Both(T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did))), M.Both(T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p))), M.Both(Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin))), St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n))))))))))))))))

def books_ca(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(a, p_coal(p)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x0

def books_sa(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(s, p_sand(p)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x1

def books_craft(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> Cr.Craft(t, lf, q):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x2

def books_shift(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p_prog(p)) : U32}), M.Both({did == 0n : Nat}, {q == p_prog(p) : U32})):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x3

def books_out(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(m, n), Nat.add(p_made(p), fin)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x4

def books_all(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(p_made(p), fin), Nat.add(m, n)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x5

def books_grow(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(p_left(p), Nat.mul(40n, fin)), 1n+lf):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x6

def books_cx(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(40n, p_coal(p)), p_left(p)), Nat.add(Nat.mul(40n, a), Nat.add(lf, did))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x7

def books_cy(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(40n, a), lf), Nat.add(Nat.mul(40n, p_coal(p)), p_left(p))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x8

def books_sx(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(20n, p_sand(p)), p_left(p)), Nat.add(Nat.mul(20n, s), Nat.add(lf, did))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x9

def books_sy(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> T.Le(Nat.add(Nat.mul(20n, s), lf), Nat.add(Nat.mul(20n, p_sand(p)), p_left(p))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x10

def books_true(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> Honest(t, Nat.add(did, lf), Nat.add(p_left(p), Nat.mul(40n, fin))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x11

def books_stall(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +m: Nat, +q: U32, all: Books(t, p, ready, n, lf, did, fin, a, s, m, q)) -> St.OneOf({did == 1n : Nat}, St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(p_coal(p), 0n), T.Le(p_sand(p), 1n)))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, (x9, (x10, (x11, x12)))))))))))) = all
  x12

def honest_same(t: M.Timing, +l: Nat) -> Honest(t, Nat.add(0n, l), Nat.add(l, Nat.mul(40n, 0n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}}, [], [l], Unit{}, {==})

def honest_on(t: M.Timing, l: Nat, +ex: Cr.Exact(t, l)) -> Honest(t, Nat.add(1n, A.pred(l)), Nat.add(l, Nat.mul(40n, 0n))):
  match t l:
    case M.Float{} +r:
      Unit{}
    case M.Nominal{} 0n:
      Empty.absurd(T.Le(1n, 0n), A.false_true(ex))
    case M.Nominal{} 1n++r:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{40n, T.K{0n}}}}, [], [r], Unit{}, {==})

def honest_over(t: M.Timing, +l: Nat, +z: {l == 0n : Nat}) -> Honest(t, 40n, Nat.add(l, Nat.mul(40n, 1n))):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      %Equal.sym(Nat, l, 0n, z) : T.Le(40n, Nat.add(_, Nat.mul(40n, 1n)))
      {==}

def lacking(+ready: Bool, +x: Nat, +y: Nat, l: Ov.Lacks(ready, x, y)) -> St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n))):
  match l:
    case Inl{e}:
      Inl{e}
    case Inr{Inl{e}}:
      Inr{Inl{e}}
    case Inr{Inr{e}}:
      Inr{Inr{e}}

def books_lack(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +c: Cr.Craft(t, l, g), l0: Ov.Lacks(ready, x, y)) -> Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, l, 0n, 0n, x, y, k, g):
  +why = {lacking(ready, x, y, l0) : St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(x, 0n), T.Le(y, 1n)))}
  (A.le_refl(x), (A.le_refl(y), (c, (Inr{({==}, {==})}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}, T.Plus{T.K{1n}, T.V{0n}}}, [], [l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}}, [], [y, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_same(t, l), Inr{why}))))))))))))

def books_on(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.On(t, l, g, q)) -> Books(t, Pot{x, y, k, g, u, l, sn, dd}, ready, 0n, A.pred(l), 1n, 0n, x, y, k, q):
  +o2 = {M.snd(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o) : M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l))}
  +up = {St.pred_least(l) : T.Le(l, 1n+A.pred(l))}
  +dn = {Cr.pred_le(l) : T.Le(A.pred(l), l)}
  (A.le_refl(x), (A.le_refl(y), (M.fst(Cr.Craft(t, A.pred(l), q), M.Both({q == T.pace(t, g) : U32}, Cr.Exact(t, l)), o), (Inl{({==}, M.fst({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2))}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{0n}}}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [x, l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [x, A.pred(l), l], (dn, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [y, l, A.pred(l)], (up, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.V{2n}}], [y, A.pred(l), l], (dn, Unit{}), {==}), (honest_on(t, l, M.snd({q == T.pace(t, g) : U32}, Cr.Exact(t, l), o2)), Inl{{==}}))))))))))))

def books_gave(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, 1n, 39n, 1n, 1n, x, y, k, q):
  +z = {M.fst({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : {l == 0n : Nat}}
  +o2 = {M.snd({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32})}
  +lz = {A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}
  (A.le_succ(x), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{0n}}}, [], [y], Unit{}, {==}), (M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2), (Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{1n}}}, T.Plus{T.K{1n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [x, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [y, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_over(t, l, z), Inl{{==}}))))))))))))

def books_kept(+x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +t: M.Timing, +ready: Bool, +q: U32, +o: Cr.Ended(t, l, g, q)) -> Books(t, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, 0n, 39n, 1n, 1n, x, y, 1n+k, q):
  +z = {M.fst({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : {l == 0n : Nat}}
  +o2 = {M.snd({l == 0n : Nat}, M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}), o) : M.Both(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32})}
  +lz = {A.le_of_eq(l, 0n, z) : T.Le(l, 0n)}
  (A.le_succ(x), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{2n}, T.V{0n}}}, [], [y], Unit{}, {==}), (M.fst(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2), (Inl{({==}, M.snd(Cr.Craft(t, 39n, q), {q == T.pace(t, g) : U32}, o2))}, (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.K{1n}}}, T.Plus{T.K{1n}, T.K{39n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [x, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [x, l], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Times{20n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}}, [T.Claim{T.V{1n}, T.K{0n}}], [y, l], (lz, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.K{39n}}, T.Plus{T.Times{20n, T.Plus{T.K{2n}, T.V{0n}}}, T.V{1n}}}, [], [y, l], Unit{}, {==}), (honest_over(t, l, z), Inl{{==}}))))))))))))

def books_more(+t: M.Timing, +p: Pot, +ready: Bool, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +a: Nat, +s: Nat, +k: Nat, +q: U32, +b: Books(t, p, ready, n, lf, did, fin, a, s, 1n+k, q)) -> Books(t, p, ready, 1n+n, lf, did, fin, a, s, k, q):
  (books_ca(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sa(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_craft(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_shift(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}], [k, n, p_made(p), fin], (books_out(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}], [p_made(p), fin, k, n], (books_all(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), Unit{}), {==}), (books_grow(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_cx(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_cy(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sx(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_sy(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), (books_true(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b), books_stall(t, p, ready, n, lf, did, fin, a, s, 1n+k, q, b)))))))))))))

def ACooked(+h: Here, +p: Pot, +ready: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), OutWent(h, n, w))>>>>
    case o:
      Empty

def ADone(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(OutWent(h, n, w), St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), w))))))>>>>
    case o:
      Empty

def a_lacked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: Ov.Lacks(ready, x, y) & ({a == x : Nat} & ({s == y : Nat} & ({m == k : Nat} & ({q == g : U32} & OutWent(h, 0n, w)))))) -> ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  %Equal.sym(U32, q, g, eq) : ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, k, _, turn}, w})
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, c, why), i)))))

def a_worked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == True{} : Bool} & ({a == 1n+x : Nat} & ({s == 2n+y : Nat} & ({m == k : Nat} & ({q == M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))) : U32} & OutWent(h, 0n, w)))))) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, 2n+y, es) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, _, q, turn}, w})
  %Equal.sym(U32, q, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), eq) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, k, _, turn}, w})
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), Cr.craft_on(e_t(h_e(h)), l, g, c, lt)), i)))))

def a_sent(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), r: Ov.Kept(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), h, k, 0n, m, w)) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  match r:
    case Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), i)))))
    case Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), i)))))

def a_ended(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == False{} : Bool} & ({a == x : Nat} & ({s == y : Nat} & ({q == M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)) : U32} & Ov.Kept(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), h, k, 0n, m, w))))) -> ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(U32, q, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), eq) : ACooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, _, turn}, w})
  a_sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), c, Cr.craft_over(e_t(h_e(h)), l, g, c, lt), i)

def a_works(+h: Here, +ready: Bool, x: Nat, y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), r: Ov.Works(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), h, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), a, s, m, q, w)) -> ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x y r:
    case 1n++x1 2n++y1 Inl{z}:
      a_worked(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 1n++x1 2n++y1 Inr{z}:
      a_ended(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 0n +y1 z:
      Empty.absurd(ACooked(h, Pot{0n, y1, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 0n z:
      Empty.absurd(ACooked(h, Pot{1n+x1, 0n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 1n z:
      Empty.absurd(ACooked(h, Pot{1n+x1, 1n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)

def a_cooked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), r: B.Moved, x0: Ov.Cooked(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), r)) -> ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inl{z}:
      a_lacked(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inr{z}:
      a_works(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ACooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Still{}, w}), z)

def a_offers(+h: Here, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, fire: Bool, m0: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), x: Ov.Offers(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), h, fire, m0, n, m, w)) -> ADone(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match fire m0 x:
    case True{} 1n++k Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (1n+n, (lf, (did, (fin, (books_more(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, k, q, b), (i, Inr{Inr{Inl{A.zero_le(n)}}}))))))
    case True{} 1n++k Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inr{Inr{dry}}}))))))
    case True{} 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : ADone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inl{{==}}}))))))
    case False{} +k z:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : ADone(h, p, ready, False{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inl{{==}}))))))

def a_timed(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), r: B.Moved, x0: Ov.Timed(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), h, fire, a, s, m0, q, n, r)) -> ADone(h, p, ready, fire, r):
  match r x0:
    case B.Moved{B.Smelt{+a1, +s1, +m, +q1, +turn}, +w} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : ADone(h, p, ready, fire, B.Moved{B.Smelt{_, s1, m, q1, turn}, w})
      %Equal.sym(Nat, s1, s, es) : ADone(h, p, ready, fire, B.Moved{B.Smelt{a, _, m, q1, turn}, w})
      %Equal.sym(U32, q1, q, eq) : ADone(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, _, turn}, w})
      a_offers(h, p, ready, turn, w, a, s, m, q, n, lf, did, fin, fire, m0, b, i)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.Moved{B.Still{}, w}), z)

def a_tock(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: ACooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, i) = x4
  a_timed(h, p, ready, fire, a, s, m, q, n, lf, did, fin, b, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}),
    Ov.dump_is(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), ~+e => +n => +w => +h => a_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => a_pass(e, n, w, v, h, l), h, fire, a, s, m, q, turn, n, w, i))

def a_tick(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved, x0: ACooked(h, p, ready, r)) -> ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), r)):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      a_tock(h, p, ready, fire, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Belt{q0, q1, q2}, w})), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Lift{q0, q1, q2}, w})), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.Moved{B.Still{}, w})), z)

def a_burns(+h: Here, +ready: Bool, +fire: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), +w: B.Work, +i: OutWent(h, 0n, w)) ->
    ADone(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w))):
  a_tick(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w),
    a_cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w),
      Ov.cook_is(~Here, ~e => n => w => OutWent(e, n, w), ~e => a_oven(e), ~+e => +n => +w => +h => a_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => a_pass(e, n, w, v, h, l), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), u, w, i)))

def BCooked(+h: Here, +p: Pot, +ready: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), OutWent(h, n, w))>>>>
    case o:
      Empty

def BDone(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(OutWent(h, n, w), St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), w))))))>>>>
    case o:
      Empty

def b_lacked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: Ov.Lacks(ready, x, y) & ({a == x : Nat} & ({s == y : Nat} & ({m == k : Nat} & ({q == g : U32} & OutWent(h, 0n, w)))))) -> BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  %Equal.sym(U32, q, g, eq) : BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, k, _, turn}, w})
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, c, why), i)))))

def b_worked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == True{} : Bool} & ({a == 1n+x : Nat} & ({s == 2n+y : Nat} & ({m == k : Nat} & ({q == M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))) : U32} & OutWent(h, 0n, w)))))) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, 2n+y, es) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, _, q, turn}, w})
  %Equal.sym(U32, q, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), eq) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, k, _, turn}, w})
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), Cr.craft_on(e_t(h_e(h)), l, g, c, lt)), i)))))

def b_sent(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), r: Ov.Kept(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), h, k, 0n, m, w)) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  match r:
    case Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), i)))))
    case Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), i)))))

def b_ended(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == False{} : Bool} & ({a == x : Nat} & ({s == y : Nat} & ({q == M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)) : U32} & Ov.Kept(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), h, k, 0n, m, w))))) -> BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(U32, q, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), eq) : BCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, _, turn}, w})
  b_sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), c, Cr.craft_over(e_t(h_e(h)), l, g, c, lt), i)

def b_works(+h: Here, +ready: Bool, x: Nat, y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), r: Ov.Works(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), h, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), a, s, m, q, w)) -> BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x y r:
    case 1n++x1 2n++y1 Inl{z}:
      b_worked(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 1n++x1 2n++y1 Inr{z}:
      b_ended(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 0n +y1 z:
      Empty.absurd(BCooked(h, Pot{0n, y1, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 0n z:
      Empty.absurd(BCooked(h, Pot{1n+x1, 0n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 1n z:
      Empty.absurd(BCooked(h, Pot{1n+x1, 1n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)

def b_cooked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), r: B.Moved, x0: Ov.Cooked(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), r)) -> BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inl{z}:
      b_lacked(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inr{z}:
      b_works(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Still{}, w}), z)

def b_offers(+h: Here, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, fire: Bool, m0: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), x: Ov.Offers(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), h, fire, m0, n, m, w)) -> BDone(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match fire m0 x:
    case True{} 1n++k Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (1n+n, (lf, (did, (fin, (books_more(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, k, q, b), (i, Inr{Inr{Inl{A.zero_le(n)}}}))))))
    case True{} 1n++k Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inr{Inr{dry}}}))))))
    case True{} 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : BDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inl{{==}}}))))))
    case False{} +k z:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : BDone(h, p, ready, False{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inl{{==}}))))))

def b_timed(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), r: B.Moved, x0: Ov.Timed(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), h, fire, a, s, m0, q, n, r)) -> BDone(h, p, ready, fire, r):
  match r x0:
    case B.Moved{B.Smelt{+a1, +s1, +m, +q1, +turn}, +w} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : BDone(h, p, ready, fire, B.Moved{B.Smelt{_, s1, m, q1, turn}, w})
      %Equal.sym(Nat, s1, s, es) : BDone(h, p, ready, fire, B.Moved{B.Smelt{a, _, m, q1, turn}, w})
      %Equal.sym(U32, q1, q, eq) : BDone(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, _, turn}, w})
      b_offers(h, p, ready, turn, w, a, s, m, q, n, lf, did, fin, fire, m0, b, i)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.Moved{B.Still{}, w}), z)

def b_tock(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: BCooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, i) = x4
  b_timed(h, p, ready, fire, a, s, m, q, n, lf, did, fin, b, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}),
    Ov.dump_is(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), ~+e => +n => +w => +h => b_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => b_pass(e, n, w, v, h, l), h, fire, a, s, m, q, turn, n, w, i))

def b_tick(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved, x0: BCooked(h, p, ready, r)) -> BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), r)):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      b_tock(h, p, ready, fire, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Belt{q0, q1, q2}, w})), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Lift{q0, q1, q2}, w})), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.Moved{B.Still{}, w})), z)

def b_burns(+h: Here, +ready: Bool, +fire: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), +w: B.Work, +i: OutWent(h, 0n, w)) ->
    BDone(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w))):
  b_tick(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w),
    b_cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w),
      Ov.cook_is(~Here, ~e => n => w => OutWent(e, n, w), ~e => b_oven(e), ~+e => +n => +w => +h => b_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => b_pass(e, n, w, v, h, l), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), u, w, i)))

def CCooked(+h: Here, +p: Pot, +ready: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), SideWent(h, n, w))>>>>
    case o:
      Empty

def CDone(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +lf => Sigma<&2, &2, Nat, +did => Sigma<&2, &2, Nat, +fin => M.Both(Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m, q), M.Both(SideWent(h, n, w), St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(c_oven(h), w))))))>>>>
    case o:
      Empty

def c_lacked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: Ov.Lacks(ready, x, y) & ({a == x : Nat} & ({s == y : Nat} & ({m == k : Nat} & ({q == g : U32} & SideWent(h, 0n, w)))))) -> CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (why, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, x, ea) : CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
  %Equal.sym(U32, q, g, eq) : CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, k, _, turn}, w})
  (0n, (l, (0n, (0n, (books_lack(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, c, why), i)))))

def c_worked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == True{} : Bool} & ({a == 1n+x : Nat} & ({s == 2n+y : Nat} & ({m == k : Nat} & ({q == M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))) : U32} & SideWent(h, 0n, w)))))) -> CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (em, x4) = x3
  (eq, i) = x4
  %Equal.sym(Nat, a, 1n+x, ea) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, 2n+y, es) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, _, m, q, turn}, w})
  %Equal.sym(Nat, m, k, em) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, _, q, turn}, w})
  %Equal.sym(U32, q, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), eq) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{1n+x, 2n+y, k, _, turn}, w})
  (0n, (A.pred(l), (1n, (0n, (books_on(1n+x, 2n+y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, M.within(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32))), Cr.craft_on(e_t(h_e(h)), l, g, c, lt)), i)))))

def c_sent(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), +o: Cr.Ended(e_t(h_e(h)), l, g, q), r: Ov.Kept(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), h, k, 0n, m, w)) -> CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, q, turn}, w}):
  match r:
    case Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (1n, (39n, (1n, (1n, (books_gave(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), i)))))
    case Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, _, q, turn}, w})
      (0n, (39n, (1n, (1n, (books_kept(x, y, k, g, u, l, sn, dd, e_t(h_e(h)), ready, q, o), i)))))

def c_ended(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), x0: {U32.is_lt(M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)), Cr.full(e_t(h_e(h)))) == False{} : Bool} & ({a == x : Nat} & ({s == y : Nat} & ({q == M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)) : U32} & Ov.Kept(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), h, k, 0n, m, w))))) -> CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (lt, x1) = x0
  (ea, x2) = x1
  (es, x3) = x2
  (eq, i) = x3
  %Equal.sym(Nat, a, x, ea) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{_, s, m, q, turn}, w})
  %Equal.sym(Nat, s, y, es) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, _, m, q, turn}, w})
  %Equal.sym(U32, q, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), eq) : CCooked(h, Pot{1n+x, 2n+y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{x, y, m, _, turn}, w})
  c_sent(h, ready, x, y, k, g, u, l, sn, dd, turn, w, x, y, m, M.within((M.rounded((g + Cr.gain(e_t(h_e(h))) : U32)) - Cr.full(e_t(h_e(h))) : U32)), c, Cr.craft_over(e_t(h_e(h)), l, g, c, lt), i)

def c_works(+h: Here, +ready: Bool, x: Nat, y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +c: Cr.Craft(e_t(h_e(h)), l, g), r: Ov.Works(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), h, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), a, s, m, q, w)) -> CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x y r:
    case 1n++x1 2n++y1 Inl{z}:
      c_worked(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 1n++x1 2n++y1 Inr{z}:
      c_ended(h, ready, x1, y1, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case 0n +y1 z:
      Empty.absurd(CCooked(h, Pot{0n, y1, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 0n z:
      Empty.absurd(CCooked(h, Pot{1n+x1, 0n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)
    case 1n++x1 1n z:
      Empty.absurd(CCooked(h, Pot{1n+x1, 1n, k, g, u, l, sn, dd}, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w}), z)

def c_cooked(+h: Here, +ready: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), r: B.Moved, x0: Ov.Cooked(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), r)) -> CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, r):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inl{z}:
      c_lacked(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} Inr{z}:
      c_works(h, ready, x, y, k, g, u, l, sn, dd, turn, w, a, s, m, q, c, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(CCooked(h, Pot{x, y, k, g, u, l, sn, dd}, ready, B.Moved{B.Still{}, w}), z)

def c_offers(+h: Here, +p: Pot, +ready: Bool, +turn: Nat, +w: B.Work, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, fire: Bool, m0: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), x: Ov.Offers(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), h, fire, m0, n, m, w)) -> CDone(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match fire m0 x:
    case True{} 1n++k Inl{z}:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : CDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (1n+n, (lf, (did, (fin, (books_more(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, k, q, b), (i, Inr{Inr{Inl{A.zero_le(n)}}}))))))
    case True{} 1n++k Inr{z}:
      (em, z1) = z
      (i, dry) = z1
      %Equal.sym(Nat, m, 1n+k, em) : CDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inr{Inr{dry}}}))))))
    case True{} 0n z:
      (em, i) = z
      %Equal.sym(Nat, m, 0n, em) : CDone(h, p, ready, True{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inr{Inl{{==}}}))))))
    case False{} +k z:
      (em, i) = z
      %Equal.sym(Nat, m, k, em) : CDone(h, p, ready, False{}, B.Moved{B.Smelt{a, s, _, q, turn}, w})
      (n, (lf, (did, (fin, (b, (i, Inl{{==}}))))))

def c_timed(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m0: Nat, +q: U32, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(h_e(h)), p, ready, n, lf, did, fin, a, s, m0, q), r: B.Moved, x0: Ov.Timed(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), h, fire, a, s, m0, q, n, r)) -> CDone(h, p, ready, fire, r):
  match r x0:
    case B.Moved{B.Smelt{+a1, +s1, +m, +q1, +turn}, +w} z:
      (ea, z1) = z
      (es, z2) = z1
      (eq, i) = z2
      %Equal.sym(Nat, a1, a, ea) : CDone(h, p, ready, fire, B.Moved{B.Smelt{_, s1, m, q1, turn}, w})
      %Equal.sym(Nat, s1, s, es) : CDone(h, p, ready, fire, B.Moved{B.Smelt{a, _, m, q1, turn}, w})
      %Equal.sym(U32, q1, q, eq) : CDone(h, p, ready, fire, B.Moved{B.Smelt{a, s, m, _, turn}, w})
      c_offers(h, p, ready, turn, w, a, s, m, q, n, lf, did, fin, fire, m0, b, i)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Belt{q0, q1, q2}, w}), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Flips{q0, q1, q2, q3}, w}), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Lift{q0, q1, q2}, w}), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.Moved{B.Still{}, w}), z)

def c_tock(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x0: CCooked(h, p, ready, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x0
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, i) = x4
  c_timed(h, p, ready, fire, a, s, m, q, n, lf, did, fin, b, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}),
    Ov.dump_is(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), ~+e => +n => +w => +h => c_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => c_pass(e, n, w, v, h, l), h, fire, a, s, m, q, turn, n, w, i))

def c_tick(+h: Here, +p: Pot, +ready: Bool, +fire: Bool, r: B.Moved, x0: CCooked(h, p, ready, r)) -> CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), r)):
  match r x0:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} z:
      c_tock(h, p, ready, fire, a, s, m, q, turn, w, z)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Belt{q0, q1, q2}, w})), z)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), z)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), z)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), z)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), z)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Lift{q0, q1, q2}, w})), z)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), z)
    case B.Moved{B.Still{}, +w} z:
      Empty.absurd(CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.Moved{B.Still{}, w})), z)

def c_burns(+h: Here, +ready: Bool, +fire: Bool, +x: Nat, +y: Nat, +k: Nat, +g: U32, +u: Nat, +l: Nat, +sn: Bool, +dd: Nat, +c: Cr.Craft(e_t(h_e(h)), l, g), +w: B.Work, +i: SideWent(h, 0n, w)) ->
    CDone(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), w))):
  c_tick(h, Pot{x, y, k, g, u, l, sn, dd}, ready, fire, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), w),
    c_cooked(h, ready, x, y, k, g, u, l, sn, dd, c, B.cook(ready, x, y, k, g, u, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), w),
      Ov.cook_is(~Here, ~e => n => w => SideWent(e, n, w), ~e => c_oven(e), ~+e => +n => +w => +h => c_valves(e, n, w, h), ~+e => +n => +w => +v => +h => l => c_pass(e, n, w, v, h, l), h, ready, x, y, k, g, Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), u, w, i)))


# ---- A visit to a smelter keeps the facts ----

def warm_on(-W: Data, +x: Nat, +y: Nat, +le: T.Le(x, y), h: St.OneOf(W, T.Le(y, 1037n))) -> St.OneOf(W, T.Le(x, 1037n)):
  match h:
    case Inl{k}:
      Inl{k}
    case Inr{k}:
      Inr{A.le_trans(x, y, 1037n, le, k)}

def three_most(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load)) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def low_same(+x: Nat, +y: Nat, +b: Bool, +e: {x == Nat.add(y, M.ones(b)) : Nat}) -> T.Le(y, x):
  %Equal.sym(Nat, x, Nat.add(y, M.ones(b)), e) : T.Le(y, _)
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}, [], [y, M.ones(b)], Unit{}, {==})

def is_same(+x: Nat, +y: Nat, +e: {x == y : Nat}) -> T.Le(y, x):
  A.le_of_eq(y, x, Equal.sym(Nat, x, y, e))

def a_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest})) -> T.Le(p_made(z_a(z)), 2n):
  T.lin(T.Claim{T.V{0n}, T.K{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}], [p_made(z_a(z)), p_made(z_b(z))], (few(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z))), {==}, T.lin(T.Claim{T.Times{36n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{88n}}, [T.Claim{T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.Times{36n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}, T.Times{2n, T.V{8n}}}}, T.Claim{T.V{4n}, T.K{39n}}, T.Claim{T.V{5n}, T.K{39n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{8n}, T.V{9n}}, T.Claim{T.V{8n}, T.V{9n}}, T.Claim{T.V{9n}, T.K{4n}}, T.Claim{T.V{9n}, T.K{4n}}], [p_made(z_a(z)), p_made(z_b(z)), Dr.rear(s_due(z_out(z))), M.ones(z_v6(z)), p_left(z_a(z)), p_left(z_b(z)), M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), z_l6(z), e_lag(e)], (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{0n, rest}, 6n), facts_o6(e, 1n+f, z, Con{0n, rest}, facts)), (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), (ones_le(p_seen(z_a(z))), (ones_le(p_seen(z_b(z))), (outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{0n, rest}, 6n), facts_o6(e, 1n+f, z, Con{0n, rest}, facts)), (outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{0n, rest}, 6n), facts_o6(e, 1n+f, z, Con{0n, rest}, facts)), (gear_lag(e, gear), (gear_lag(e, gear), Unit{}))))))))), {==})), Unit{}), {==})

def a_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +did: Nat,
  why: St.OneOf({did == 1n : Nat}, St.OneOf({Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)) == False{} : Bool}, St.OneOf(T.Le(p_coal(z_a(z)), 0n), T.Le(p_sand(z_a(z)), 1n))))) -> Stall(1n, did, coal_x(z), sand_x(z)):
  match why:
    case Inl{h}:
      Inl{is_same(did, 1n, h)}
    case Inr{Inl{h}}:
      Inr{Inl{cold(B.warm_of(e_k(e)), p_made(z_a(z)), coal_x(z), h, a_few(e, f, z, rest, gear, facts), facts_warm(e, 1n+f, z, Con{0n, rest}, facts))}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inl{heavy_c(items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{23n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{3n}}], [p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))], (h, (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts)), (potok_coal(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{0n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{0n, rest}, facts))), Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{0n, rest}, facts))), Unit{}))), {==}))}}
    case Inr{Inr{Inr{h}}}:
      Inr{Inr{heavy_s(items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{24n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{3n}}], [p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))], (h, (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts)), (potok_sand(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{0n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{0n, rest}, facts))), Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{0n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{0n, rest}, facts))), Unit{}))), {==}))}}

def stall_a(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did(z_a(z)), 0n), +sz: T.Le(M.ones(p_seen(z_a(z))), 0n), +c: T.Le(cx2, coal_x(z)), +s: T.Le(sx2, sand_x(z)),
  one: Stall(1n, did, coal_x(z), sand_x(z)), all: Stall(seens(z), works(z), coal_x(z), sand_x(z))) -> Stall(three(1n, M.ones(p_seen(z_b(z))), M.ones(p_seen(z_c(z)))), three(did, p_did(z_b(z)), p_did(z_c(z))), cx2, sx2):
  match one all:
    case Inl{h} Inl{k}:
      Inl{T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{6n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.V{6n}, T.K{0n}}], [M.ones(p_seen(z_b(z))), M.ones(p_seen(z_c(z))), did, p_did(z_b(z)), p_did(z_c(z)), M.ones(p_seen(z_a(z))), p_did(z_a(z))], (k, (h, (dz, Unit{}))), {==})}
    case Inr{Inl{h}} k:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 1037n, c, h)}}
    case Inr{Inr{h}} k:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 597n, s, h)}}
    case Inl{h} Inr{Inl{k}}:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 1037n, c, k)}}
    case Inl{h} Inr{Inr{k}}:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 597n, s, k)}}

def a_new_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> PotOk(e_t(e), e_pa(e), z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  (A.le_trans(ca, p_coal(z_a(z)), 10n, books_ca(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (A.le_trans(sn, p_sand(z_a(z)), 10n, books_sa(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts))), (books_craft(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), shift_go(e_t(e), did, e_pa(e), p_prog(z_a(z)), qa, M.snd({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss), books_shift(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)))))

def a_new_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Stall(seens(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{7n}}, T.V{8n}}}], [ca, p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), lf, p_left(z_b(z)), p_left(z_c(z)), p_coal(z_a(z)), p_left(z_a(z))], (books_cy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{7n}}, T.V{8n}}}], [sn, p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), lf, p_left(z_b(z)), p_left(z_c(z)), p_sand(z_a(z)), p_left(z_a(z))], (books_sy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(z))}
  stall_a(z, did, coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), dz, sz, cdn, sdn, a_short(e, f, z, rest, gear, facts, did, books_stall(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), facts_stall(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), 1037n)):
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{7n}}, T.V{8n}}}], [ca, p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), lf, p_left(z_b(z)), p_left(z_c(z)), p_coal(z_a(z)), p_left(z_a(z))], (books_cy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{8n}, T.Plus{T.V{5n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{7n}}, T.V{8n}}}], [sn, p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), lf, p_left(z_b(z)), p_left(z_c(z)), p_sand(z_a(z)), p_left(z_a(z))], (books_sy(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(z))}
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(z), cdn, facts_warm(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  out_lane_on(e_o(e), e_v(e), n, z_out(z), st, woke, facts_out(e, 1n+f, z, Con{0n, rest}, facts), gr)

def a_new_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_coal(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Or.tally(M.wake(woke, 6n, rest), 8n)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_coal(z), Or.tally(Con{0n, rest}, 8n), Or.tally(M.wake(woke, 6n, rest), 8n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{10n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{11n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{12n}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{40n, T.V{10n}}, T.Plus{T.V{11n}, T.V{12n}}}}, T.Claim{T.V{7n}, T.K{0n}}], [p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)), p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)), ca, lf, did], (books_cx(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 6n, rest), 8n), Or.tally(rest, 8n), wake_same(woke, rest, 6n, 8n, {==})), facts_ci(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_sand(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Or.tally(M.wake(woke, 6n, rest), 9n)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_sand(z), Or.tally(Con{0n, rest}, 9n), Or.tally(M.wake(woke, 6n, rest), 9n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{10n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{11n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{12n}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{20n, T.V{10n}}, T.Plus{T.V{11n}, T.V{12n}}}}, T.Claim{T.V{7n}, T.K{0n}}], [p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)), p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)), sn, lf, did], (books_sx(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 6n, rest), 9n), Or.tally(rest, 9n), wake_same(woke, rest, 6n, 9n, {==})), facts_si(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Outlet(e, 2n, z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_v6(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_l6(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_made(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_left(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))))), Or.tally(M.wake(woke, 6n, rest), 6n)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  out_outlet(e, n, z_out(z), st, woke, z_v6(z), z_l6(z), Nat.add(p_made(z_a(z)), p_made(z_b(z))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{0n, rest}, 6n), Nat.add(ma, p_made(z_b(z))), Nat.add(Nat.add(lf, p_left(z_b(z))), Nat.add(1n, M.ones(p_seen(z_b(z))))), Or.tally(M.wake(woke, 6n, rest), 6n), fin, gr, gear_lag(e, gear), A.mul_le_mul_l(36n, Nat.add(Nat.add(ma, p_made(z_b(z))), n), Nat.add(Nat.add(p_made(z_a(z)), p_made(z_b(z))), fin), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}], [ma, p_made(z_b(z)), n, p_made(z_a(z)), fin], (books_out(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==})), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Times{40n, T.V{4n}}}, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{4n}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{2n}, T.K{0n}}], [p_left(z_a(z)), p_left(z_b(z)), M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), fin, lf], (books_grow(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (sz, Unit{})), {==}), low_same(Or.tally(M.wake(woke, 6n, rest), 6n), Or.tally(rest, 6n), woke, wake_more(woke, rest, 6n, {==})), facts_o6(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Outlet(e, 1n, z_side(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_v10(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_l10(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))), Or.tally(M.wake(woke, 6n, rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{0n, rest}, 10n), facts_o10(e, 1n+f, z, Con{0n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{0n, rest}, 10n), facts_o10(e, 1n+f, z, Con{0n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{0n, rest}, 10n), Or.tally(M.wake(woke, 6n, rest), 10n), is_same(Or.tally(M.wake(woke, 6n, rest), 10n), Or.tally(rest, 10n), wake_same(woke, rest, 6n, 10n, {==})), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{0n, rest}, 10n), facts_o10(e, 1n+f, z, Con{0n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{0n, rest}, 10n), facts_o10(e, 1n+f, z, Con{0n, rest}, facts)))))

def a_new_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Timer(B.fire_of(e_k(e)), p_seen(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_made(z_a(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_v6(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Dr.rear(s_due(z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))):
  timer_new(B.fire_of(e_k(e)), ma, z_v6(z), n, Dr.rear(s_due(z_out(z))), Dr.rear(s_due(st)), out_same(e_o(e), e_v(e), n, z_out(z), st, woke, gr), ev)

def a_new_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Timer(B.fire_of(e_k(e)), p_seen(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_made(z_b(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_v6(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Dr.rear(s_due(z_out(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))):
  timer_on(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), z_v6(z), n, Dr.rear(s_due(z_out(z))), Dr.rear(s_due(st)), out_same(e_o(e), e_v(e), n, z_out(z), st, woke, gr), facts_tb(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Kept(e_t(e), e_h0(e), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), lefts(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), silicon(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), lefts(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), silicon(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left(z_a(z)), Nat.mul(40n, fin)), Nat.add(works(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), lefts(Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Times{40n, T.V{7n}}}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{8n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{6n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Times{40n, T.V{7n}}}}}, [], [did, p_did(z_b(z)), p_did(z_c(z)), lf, p_left(z_b(z)), p_left(z_c(z)), p_left(z_a(z)), fin, p_did(z_a(z))], Unit{}, {==}), books_true(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}, T.Plus{T.Plus{T.V{7n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{3n}, T.V{9n}}, T.V{8n}}], [p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z)), Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z), fin, ma, Dr.many(s_due(st)), n], (books_all(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (A.le_of_eq(Nat.add(Dr.many(s_due(z_out(z))), n), Dr.many(s_due(st)), Equal.sym(Nat, Dr.many(s_due(st)), Nat.add(Dr.many(s_due(z_out(z))), n), out_many_on(e_o(e), e_v(e), n, z_out(z), st, woke, gr))), Unit{})), {==}), facts_kept(e, 1n+f, z, Con{0n, rest}, facts))

def a_new_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Ord(f, Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}, M.wake(woke, 6n, rest)):
  +od = {facts_ord(e, 1n+f, z, Con{0n, rest}, facts) : Ord(1n+f, z, Con{0n, rest})}
  +un = {unseen(p_seen(z_a(z)), Or.tally(rest, 0n), ord_qa(1n+f, z, Con{0n, rest}, od)) : {p_seen(z_a(z)) == False{} : Bool}}
  +pk = {facts_a(e, 1n+f, z, Con{0n, rest}, facts) : PotOk(e_t(e), e_pa(e), z_a(z))}
  +ss = {shift_start(e_t(e), p_seen(z_a(z)), p_did(z_a(z)), e_pa(e), p_prog(z_a(z)), un, potok_shift(e_t(e), e_pa(e), z_a(z), pk)) : M.Both({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_a(z)), 0n, M.fst({p_did(z_a(z)) == 0n : Nat}, {p_prog(z_a(z)) == e_pa(e) : U32}, ss)) : T.Le(p_did(z_a(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_a(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_a(z))), 0n)}
  cooked_a(f, z, rest, Pot{ca, sn, ma, qa, tu, lf, True{}, did}, st, woke, od, {==}, A.le_of_eq(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), out_nap_on(e_o(e), e_v(e), n, z_out(z), st, woke, gr)), is_same(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), out_nap_on(e_o(e), e_v(e), n, z_out(z), st, woke, gr)))

def a_facts(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Facts(e, f, Z{Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}, M.wake(woke, 6n, rest)):
  (a_new_a(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_b(e, 1n+f, z, Con{0n, rest}, facts), (facts_c(e, 1n+f, z, Con{0n, rest}, facts), (a_new_stall(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (a_new_warm(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_coal(e, 1n+f, z, Con{0n, rest}, facts), (facts_sand(e, 1n+f, z, Con{0n, rest}, facts), (a_new_out(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_side(e, 1n+f, z, Con{0n, rest}, facts), (a_new_ci(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (a_new_si(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (a_new_o6(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (a_new_o10(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (a_new_ta(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (a_new_tb(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_tc(e, 1n+f, z, Con{0n, rest}, facts), (a_new_kept(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), a_new_ord(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev))))))))))))))))))

def b_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest})) -> T.Le(p_made(z_b(z)), 2n):
  T.lin(T.Claim{T.V{0n}, T.K{2n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{2n}}], [p_made(z_b(z)), p_made(z_a(z))], (few(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z))), {==}, T.lin(T.Claim{T.Times{36n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{88n}}, [T.Claim{T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.Times{36n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}, T.Times{2n, T.V{8n}}}}, T.Claim{T.V{4n}, T.K{39n}}, T.Claim{T.V{5n}, T.K{39n}}, T.Claim{T.V{6n}, T.K{1n}}, T.Claim{T.V{7n}, T.K{1n}}, T.Claim{T.V{8n}, T.V{9n}}, T.Claim{T.V{8n}, T.V{9n}}, T.Claim{T.V{9n}, T.K{4n}}, T.Claim{T.V{9n}, T.K{4n}}], [p_made(z_a(z)), p_made(z_b(z)), Dr.rear(s_due(z_out(z))), M.ones(z_v6(z)), p_left(z_a(z)), p_left(z_b(z)), M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), z_l6(z), e_lag(e)], (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{4n, rest}, 6n), facts_o6(e, 1n+f, z, Con{4n, rest}, facts)), (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{4n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{4n, rest}, facts))), (ones_le(p_seen(z_a(z))), (ones_le(p_seen(z_b(z))), (outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{4n, rest}, 6n), facts_o6(e, 1n+f, z, Con{4n, rest}, facts)), (outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{4n, rest}, 6n), facts_o6(e, 1n+f, z, Con{4n, rest}, facts)), (gear_lag(e, gear), (gear_lag(e, gear), Unit{}))))))))), {==})), Unit{}), {==})

def b_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +did: Nat,
  why: St.OneOf({did == 1n : Nat}, St.OneOf({Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)) == False{} : Bool}, St.OneOf(T.Le(p_coal(z_b(z)), 0n), T.Le(p_sand(z_b(z)), 1n))))) -> Stall(1n, did, coal_x(z), sand_x(z)):
  match why:
    case Inl{h}:
      Inl{is_same(did, 1n, h)}
    case Inr{Inl{h}}:
      Inr{Inl{cold(B.warm_of(e_k(e)), p_made(z_b(z)), coal_x(z), h, b_few(e, f, z, rest, gear, facts), facts_warm(e, 1n+f, z, Con{4n, rest}, facts))}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inl{heavy_c(items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{23n}}, [T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{3n}}], [p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))], (h, (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{4n, rest}, facts)), (potok_coal(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{4n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{4n, rest}, facts))), Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{4n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{4n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{4n, rest}, facts))), Unit{}))), {==}))}}
    case Inr{Inr{Inr{h}}}:
      Inr{Inr{heavy_s(items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{24n}}, [T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{2n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{3n}}], [p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))], (h, (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{4n, rest}, facts)), (potok_sand(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{4n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{4n, rest}, facts))), Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{4n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{4n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{4n, rest}, facts))), Unit{}))), {==}))}}

def stall_b(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did(z_b(z)), 0n), +sz: T.Le(M.ones(p_seen(z_b(z))), 0n), +c: T.Le(cx2, coal_x(z)), +s: T.Le(sx2, sand_x(z)),
  one: Stall(1n, did, coal_x(z), sand_x(z)), all: Stall(seens(z), works(z), coal_x(z), sand_x(z))) -> Stall(three(M.ones(p_seen(z_a(z))), 1n, M.ones(p_seen(z_c(z)))), three(p_did(z_a(z)), did, p_did(z_c(z))), cx2, sx2):
  match one all:
    case Inl{h} Inl{k}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{5n}, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{6n}, T.V{4n}}}}, T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.V{6n}, T.K{0n}}], [M.ones(p_seen(z_a(z))), M.ones(p_seen(z_c(z))), p_did(z_a(z)), did, p_did(z_c(z)), M.ones(p_seen(z_b(z))), p_did(z_b(z))], (k, (h, (dz, Unit{}))), {==})}
    case Inr{Inl{h}} k:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 1037n, c, h)}}
    case Inr{Inr{h}} k:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 597n, s, h)}}
    case Inl{h} Inr{Inl{k}}:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 1037n, c, k)}}
    case Inl{h} Inr{Inr{k}}:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 597n, s, k)}}

def b_new_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> PotOk(e_t(e), e_pb(e), z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{4n, rest}, facts) : Ord(1n+f, z, Con{4n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 4n), ord_qb(1n+f, z, Con{4n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{4n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  (A.le_trans(ca, p_coal(z_b(z)), 10n, books_ca(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{4n, rest}, facts))), (A.le_trans(sn, p_sand(z_b(z)), 10n, books_sa(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{4n, rest}, facts))), (books_craft(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), shift_go(e_t(e), did, e_pb(e), p_prog(z_b(z)), qa, M.snd({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss), books_shift(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)))))

def b_new_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Stall(seens(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  +od = {facts_ord(e, 1n+f, z, Con{4n, rest}, facts) : Ord(1n+f, z, Con{4n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 4n), ord_qb(1n+f, z, Con{4n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{4n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{8n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{40n, T.V{7n}}, T.V{8n}}}], [p_coal(z_a(z)), ca, p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), lf, p_left(z_c(z)), p_coal(z_b(z)), p_left(z_b(z))], (books_cy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{8n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{20n, T.V{7n}}, T.V{8n}}}], [p_sand(z_a(z)), sn, p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), lf, p_left(z_c(z)), p_sand(z_b(z)), p_left(z_b(z))], (books_sy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(z))}
  stall_b(z, did, coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), dz, sz, cdn, sdn, b_short(e, f, z, rest, gear, facts, did, books_stall(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), facts_stall(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), 1037n)):
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{8n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{40n, T.V{7n}}, T.V{8n}}}], [p_coal(z_a(z)), ca, p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), lf, p_left(z_c(z)), p_coal(z_b(z)), p_left(z_b(z))], (books_cy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{8n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{20n, T.V{7n}}, T.V{8n}}}], [p_sand(z_a(z)), sn, p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), lf, p_left(z_c(z)), p_sand(z_b(z)), p_left(z_b(z))], (books_sy(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), sand_x(z))}
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), coal_x(z), cdn, facts_warm(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  out_lane_on(e_o(e), e_v(e), n, z_out(z), st, woke, facts_out(e, 1n+f, z, Con{4n, rest}, facts), gr)

def b_new_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Or.tally(M.wake(woke, 6n, rest), 8n)):
  +od = {facts_ord(e, 1n+f, z, Con{4n, rest}, facts) : Ord(1n+f, z, Con{4n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 4n), ord_qb(1n+f, z, Con{4n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{4n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_coal(z), Or.tally(Con{4n, rest}, 8n), Or.tally(M.wake(woke, 6n, rest), 8n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{10n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{11n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{12n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{40n, T.V{10n}}, T.Plus{T.V{11n}, T.V{12n}}}}, T.Claim{T.V{8n}, T.K{0n}}], [p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)), p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)), ca, lf, did], (books_cx(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 6n, rest), 8n), Or.tally(rest, 8n), wake_same(woke, rest, 6n, 8n, {==})), facts_ci(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Or.tally(M.wake(woke, 6n, rest), 9n)):
  +od = {facts_ord(e, 1n+f, z, Con{4n, rest}, facts) : Ord(1n+f, z, Con{4n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 4n), ord_qb(1n+f, z, Con{4n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{4n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_sand(z), Or.tally(Con{4n, rest}, 9n), Or.tally(M.wake(woke, 6n, rest), 9n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{10n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{11n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{12n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{1n}}, T.V{5n}}, T.Plus{T.Times{20n, T.V{10n}}, T.Plus{T.V{11n}, T.V{12n}}}}, T.Claim{T.V{8n}, T.K{0n}}], [p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)), p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)), sn, lf, did], (books_sx(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 6n, rest), 9n), Or.tally(rest, 9n), wake_same(woke, rest, 6n, 9n, {==})), facts_si(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Outlet(e, 2n, z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))))), Or.tally(M.wake(woke, 6n, rest), 6n)):
  +od = {facts_ord(e, 1n+f, z, Con{4n, rest}, facts) : Ord(1n+f, z, Con{4n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 4n), ord_qb(1n+f, z, Con{4n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{4n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  out_outlet(e, n, z_out(z), st, woke, z_v6(z), z_l6(z), Nat.add(p_made(z_a(z)), p_made(z_b(z))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{4n, rest}, 6n), Nat.add(p_made(z_a(z)), ma), Nat.add(Nat.add(p_left(z_a(z)), lf), Nat.add(M.ones(p_seen(z_a(z))), 1n)), Or.tally(M.wake(woke, 6n, rest), 6n), fin, gr, gear_lag(e, gear), A.mul_le_mul_l(36n, Nat.add(Nat.add(p_made(z_a(z)), ma), n), Nat.add(Nat.add(p_made(z_a(z)), p_made(z_b(z))), fin), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}], [p_made(z_a(z)), ma, n, p_made(z_b(z)), fin], (books_out(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==})), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Times{40n, T.V{4n}}}, T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{2n}, T.K{1n}}}}, [T.Claim{T.Plus{T.V{1n}, T.Times{40n, T.V{4n}}}, T.Plus{T.K{1n}, T.V{5n}}}, T.Claim{T.V{3n}, T.K{0n}}], [p_left(z_a(z)), p_left(z_b(z)), M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), fin, lf], (books_grow(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (sz, Unit{})), {==}), low_same(Or.tally(M.wake(woke, 6n, rest), 6n), Or.tally(rest, 6n), woke, wake_more(woke, rest, 6n, {==})), facts_o6(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Outlet(e, 1n, z_side(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))), Or.tally(M.wake(woke, 6n, rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{4n, rest}, 10n), facts_o10(e, 1n+f, z, Con{4n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{4n, rest}, 10n), facts_o10(e, 1n+f, z, Con{4n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{4n, rest}, 10n), Or.tally(M.wake(woke, 6n, rest), 10n), is_same(Or.tally(M.wake(woke, 6n, rest), 10n), Or.tally(rest, 10n), wake_same(woke, rest, 6n, 10n, {==})), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{4n, rest}, 10n), facts_o10(e, 1n+f, z, Con{4n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{4n, rest}, 10n), facts_o10(e, 1n+f, z, Con{4n, rest}, facts)))))

def b_new_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Timer(B.fire_of(e_k(e)), p_seen(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_made(z_a(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_v6(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Dr.rear(s_due(z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))):
  timer_on(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), z_v6(z), n, Dr.rear(s_due(z_out(z))), Dr.rear(s_due(st)), out_same(e_o(e), e_v(e), n, z_out(z), st, woke, gr), facts_ta(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Timer(B.fire_of(e_k(e)), p_seen(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), z_v6(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), Dr.rear(s_due(z_out(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})))):
  timer_new(B.fire_of(e_k(e)), ma, z_v6(z), n, Dr.rear(s_due(z_out(z))), Dr.rear(s_due(st)), out_same(e_o(e), e_v(e), n, z_out(z), st, woke, gr), ev)

def b_new_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Kept(e_t(e), e_h0(e), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), lefts(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), silicon(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})):
  kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), lefts(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), silicon(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left(z_b(z)), Nat.mul(40n, fin)), Nat.add(works(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}), lefts(Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Times{40n, T.V{7n}}}}, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{8n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{6n}, T.V{5n}}}}, T.Times{40n, T.V{7n}}}}}, [], [p_did(z_a(z)), did, p_did(z_c(z)), p_left(z_a(z)), lf, p_left(z_c(z)), p_left(z_b(z)), fin, p_did(z_b(z))], Unit{}, {==}), books_true(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{7n}, T.V{2n}}}, T.Plus{T.V{8n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{1n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{3n}, T.V{9n}}, T.V{8n}}], [p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z)), Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z), fin, ma, Dr.many(s_due(st)), n], (books_all(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (A.le_of_eq(Nat.add(Dr.many(s_due(z_out(z))), n), Dr.many(s_due(st)), Equal.sym(Nat, Dr.many(s_due(st)), Nat.add(Dr.many(s_due(z_out(z))), n), out_many_on(e_o(e), e_v(e), n, z_out(z), st, woke, gr))), Unit{})), {==}), facts_kept(e, 1n+f, z, Con{4n, rest}, facts))

def b_new_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Ord(f, Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}, M.wake(woke, 6n, rest)):
  +od = {facts_ord(e, 1n+f, z, Con{4n, rest}, facts) : Ord(1n+f, z, Con{4n, rest})}
  +un = {unseen(p_seen(z_b(z)), Or.tally(rest, 4n), ord_qb(1n+f, z, Con{4n, rest}, od)) : {p_seen(z_b(z)) == False{} : Bool}}
  +pk = {facts_b(e, 1n+f, z, Con{4n, rest}, facts) : PotOk(e_t(e), e_pb(e), z_b(z))}
  +ss = {shift_start(e_t(e), p_seen(z_b(z)), p_did(z_b(z)), e_pb(e), p_prog(z_b(z)), un, potok_shift(e_t(e), e_pb(e), z_b(z), pk)) : M.Both({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_b(z)), 0n, M.fst({p_did(z_b(z)) == 0n : Nat}, {p_prog(z_b(z)) == e_pb(e) : U32}, ss)) : T.Le(p_did(z_b(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_b(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_b(z))), 0n)}
  cooked_b(f, z, rest, Pot{ca, sn, ma, qa, tu, lf, True{}, did}, st, woke, od, {==}, A.le_of_eq(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), out_nap_on(e_o(e), e_v(e), n, z_out(z), st, woke, gr)), is_same(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_out(z))), out_nap_on(e_o(e), e_v(e), n, z_out(z), st, woke, gr)))

def b_facts(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(z)))))))) -> Facts(e, f, Z{z_a(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}, M.wake(woke, 6n, rest)):
  (facts_a(e, 1n+f, z, Con{4n, rest}, facts), (b_new_b(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_c(e, 1n+f, z, Con{4n, rest}, facts), (b_new_stall(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (b_new_warm(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_coal(e, 1n+f, z, Con{4n, rest}, facts), (facts_sand(e, 1n+f, z, Con{4n, rest}, facts), (b_new_out(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_side(e, 1n+f, z, Con{4n, rest}, facts), (b_new_ci(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (b_new_si(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (b_new_o6(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (b_new_o10(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (b_new_ta(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (b_new_tb(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_tc(e, 1n+f, z, Con{4n, rest}, facts), (b_new_kept(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), b_new_ord(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev))))))))))))))))))

def c_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest})) -> T.Le(p_made(z_c(z)), 2n):
  few(34n, p_made(z_c(z)), {==}, T.lin(T.Claim{T.Times{34n, T.V{0n}}, T.K{88n}}, [T.Claim{T.Plus{T.Times{1n, T.V{1n}}, T.Plus{T.Times{34n, T.V{0n}}, T.Times{1n, T.V{2n}}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{1n, T.V{5n}}}}, T.Claim{T.V{3n}, T.K{39n}}, T.Claim{T.V{4n}, T.K{1n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.K{4n}}], [p_made(z_c(z)), Dr.rear(s_due(z_side(z))), M.ones(z_v10(z)), p_left(z_c(z)), M.ones(p_seen(z_c(z))), z_l10(z), e_lag(e)], (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{3n, rest}, 10n), facts_o10(e, 1n+f, z, Con{3n, rest}, facts)), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{3n, rest}, facts))), (ones_le(p_seen(z_c(z))), (outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{3n, rest}, 10n), facts_o10(e, 1n+f, z, Con{3n, rest}, facts)), (gear_lag(e, gear), Unit{}))))), {==}))

def c_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +did: Nat,
  why: St.OneOf({did == 1n : Nat}, St.OneOf({Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)) == False{} : Bool}, St.OneOf(T.Le(p_coal(z_c(z)), 0n), T.Le(p_sand(z_c(z)), 1n))))) -> Stall(1n, did, coal_x(z), sand_x(z)):
  match why:
    case Inl{h}:
      Inl{is_same(did, 1n, h)}
    case Inr{Inl{h}}:
      Inr{Inl{cold(B.warm_of(e_k(e)), p_made(z_c(z)), coal_x(z), h, c_few(e, f, z, rest, gear, facts), facts_warm(e, 1n+f, z, Con{3n, rest}, facts))}}
    case Inr{Inr{Inl{h}}}:
      Inr{Inl{heavy_c(items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{23n}}, [T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{3n}}], [p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))], (h, (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{3n, rest}, facts)), (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{3n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{3n, rest}, facts))), Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{3n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{3n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{3n, rest}, facts))), Unit{}))), {==}))}}
    case Inr{Inr{Inr{h}}}:
      Inr{Inr{heavy_s(items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), lefts(z), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.K{24n}}, [T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{10n}}, T.Claim{T.V{1n}, T.K{10n}}, T.Claim{T.V{3n}, T.K{3n}}], [p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))], (h, (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{3n, rest}, facts)), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{3n, rest}, facts)), (three_most(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{3n, rest}, facts))), Unit{})))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{117n}}, [T.Claim{T.V{0n}, T.K{39n}}, T.Claim{T.V{1n}, T.K{39n}}, T.Claim{T.V{2n}, T.K{39n}}], [p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z))], (Cr.craft_most(e_t(e), p_left(z_a(z)), p_prog(z_a(z)), potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{3n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_b(z)), p_prog(z_b(z)), potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{3n, rest}, facts))), (Cr.craft_most(e_t(e), p_left(z_c(z)), p_prog(z_c(z)), potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{3n, rest}, facts))), Unit{}))), {==}))}}

def stall_c(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did(z_c(z)), 0n), +sz: T.Le(M.ones(p_seen(z_c(z))), 0n), +c: T.Le(cx2, coal_x(z)), +s: T.Le(sx2, sand_x(z)),
  one: Stall(1n, did, coal_x(z), sand_x(z)), all: Stall(seens(z), works(z), coal_x(z), sand_x(z))) -> Stall(three(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), 1n), three(p_did(z_a(z)), p_did(z_b(z)), did), cx2, sx2):
  match one all:
    case Inl{h} Inl{k}:
      Inl{T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{6n}}}}, T.Claim{T.K{1n}, T.V{4n}}, T.Claim{T.V{6n}, T.K{0n}}], [M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))), p_did(z_a(z)), p_did(z_b(z)), did, M.ones(p_seen(z_c(z))), p_did(z_c(z))], (k, (h, (dz, Unit{}))), {==})}
    case Inr{Inl{h}} k:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 1037n, c, h)}}
    case Inr{Inr{h}} k:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 597n, s, h)}}
    case Inl{h} Inr{Inl{k}}:
      Inr{Inl{A.le_trans(cx2, coal_x(z), 1037n, c, k)}}
    case Inl{h} Inr{Inr{k}}:
      Inr{Inr{A.le_trans(sx2, sand_x(z), 597n, s, k)}}

def c_new_c(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> PotOk(e_t(e), e_pc(e), z_c(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})):
  +od = {facts_ord(e, 1n+f, z, Con{3n, rest}, facts) : Ord(1n+f, z, Con{3n, rest})}
  +un = {unseen(p_seen(z_c(z)), Or.tally(rest, 3n), ord_qc(1n+f, z, Con{3n, rest}, od)) : {p_seen(z_c(z)) == False{} : Bool}}
  +pk = {facts_c(e, 1n+f, z, Con{3n, rest}, facts) : PotOk(e_t(e), e_pc(e), z_c(z))}
  +ss = {shift_start(e_t(e), p_seen(z_c(z)), p_did(z_c(z)), e_pc(e), p_prog(z_c(z)), un, potok_shift(e_t(e), e_pc(e), z_c(z), pk)) : M.Both({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_c(z)), 0n, M.fst({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss)) : T.Le(p_did(z_c(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_c(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_c(z))), 0n)}
  (A.le_trans(ca, p_coal(z_c(z)), 10n, books_ca(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_coal(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{3n, rest}, facts))), (A.le_trans(sn, p_sand(z_c(z)), 10n, books_sa(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), potok_sand(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{3n, rest}, facts))), (books_craft(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), shift_go(e_t(e), did, e_pc(e), p_prog(z_c(z)), qa, M.snd({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss), books_shift(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)))))

def c_new_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Stall(seens(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), sand_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})):
  +od = {facts_ord(e, 1n+f, z, Con{3n, rest}, facts) : Ord(1n+f, z, Con{3n, rest})}
  +un = {unseen(p_seen(z_c(z)), Or.tally(rest, 3n), ord_qc(1n+f, z, Con{3n, rest}, od)) : {p_seen(z_c(z)) == False{} : Bool}}
  +pk = {facts_c(e, 1n+f, z, Con{3n, rest}, facts) : PotOk(e_t(e), e_pc(e), z_c(z))}
  +ss = {shift_start(e_t(e), p_seen(z_c(z)), p_did(z_c(z)), e_pc(e), p_prog(z_c(z)), un, potok_shift(e_t(e), e_pc(e), z_c(z), pk)) : M.Both({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_c(z)), 0n, M.fst({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss)) : T.Le(p_did(z_c(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_c(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_c(z))), 0n)}
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{8n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{40n, T.V{7n}}, T.V{8n}}}], [p_coal(z_a(z)), p_coal(z_b(z)), ca, Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), lf, p_coal(z_c(z)), p_left(z_c(z))], (books_cy(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{8n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{20n, T.V{7n}}, T.V{8n}}}], [p_sand(z_a(z)), p_sand(z_b(z)), sn, Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), lf, p_sand(z_c(z)), p_left(z_c(z))], (books_sy(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), sand_x(z))}
  stall_c(z, did, coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), sand_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), dz, sz, cdn, sdn, c_short(e, f, z, rest, gear, facts, did, books_stall(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), facts_stall(e, 1n+f, z, Con{3n, rest}, facts))

def c_new_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), 1037n)):
  +cdn = {T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{8n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{40n, T.V{7n}}, T.V{8n}}}], [p_coal(z_a(z)), p_coal(z_b(z)), ca, Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), lf, p_coal(z_c(z)), p_left(z_c(z))], (books_cy(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), coal_x(z))}
  +sdn = {T.lin(T.Claim{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{7n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{8n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{20n, T.V{7n}}, T.V{8n}}}], [p_sand(z_a(z)), p_sand(z_b(z)), sn, Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), lf, p_sand(z_c(z)), p_left(z_c(z))], (books_sy(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), Unit{}), {==}) : T.Le(sand_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), sand_x(z))}
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), coal_x(z), cdn, facts_warm(e, 1n+f, z, Con{3n, rest}, facts))

def c_new_side(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})):
  side_lane_on(e_o(e), e_u(e), n, z_side(z), st, woke, facts_side(e, 1n+f, z, Con{3n, rest}, facts), gr)

def c_new_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), z_coal(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), Or.tally(M.wake(woke, 10n, rest), 8n)):
  +od = {facts_ord(e, 1n+f, z, Con{3n, rest}, facts) : Ord(1n+f, z, Con{3n, rest})}
  +un = {unseen(p_seen(z_c(z)), Or.tally(rest, 3n), ord_qc(1n+f, z, Con{3n, rest}, od)) : {p_seen(z_c(z)) == False{} : Bool}}
  +pk = {facts_c(e, 1n+f, z, Con{3n, rest}, facts) : PotOk(e_t(e), e_pc(e), z_c(z))}
  +ss = {shift_start(e_t(e), p_seen(z_c(z)), p_did(z_c(z)), e_pc(e), p_prog(z_c(z)), un, potok_shift(e_t(e), e_pc(e), z_c(z), pk)) : M.Both({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_c(z)), 0n, M.fst({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss)) : T.Le(p_did(z_c(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_c(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_c(z))), 0n)}
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), z_coal(z), Or.tally(Con{3n, rest}, 8n), Or.tally(M.wake(woke, 10n, rest), 8n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{10n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{11n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{12n}}}}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{40n, T.V{10n}}, T.Plus{T.V{11n}, T.V{12n}}}}, T.Claim{T.V{9n}, T.K{0n}}], [p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))), p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)), p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)), ca, lf, did], (books_cx(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 10n, rest), 8n), Or.tally(rest, 8n), wake_same(woke, rest, 10n, 8n, {==})), facts_ci(e, 1n+f, z, Con{3n, rest}, facts))

def c_new_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), z_sand(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), Or.tally(M.wake(woke, 10n, rest), 9n)):
  +od = {facts_ord(e, 1n+f, z, Con{3n, rest}, facts) : Ord(1n+f, z, Con{3n, rest})}
  +un = {unseen(p_seen(z_c(z)), Or.tally(rest, 3n), ord_qc(1n+f, z, Con{3n, rest}, od)) : {p_seen(z_c(z)) == False{} : Bool}}
  +pk = {facts_c(e, 1n+f, z, Con{3n, rest}, facts) : PotOk(e_t(e), e_pc(e), z_c(z))}
  +ss = {shift_start(e_t(e), p_seen(z_c(z)), p_did(z_c(z)), e_pc(e), p_prog(z_c(z)), un, potok_shift(e_t(e), e_pc(e), z_c(z), pk)) : M.Both({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_c(z)), 0n, M.fst({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss)) : T.Le(p_did(z_c(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_c(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_c(z))), 0n)}
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), z_sand(z), Or.tally(Con{3n, rest}, 9n), Or.tally(M.wake(woke, 10n, rest), 9n), T.lin(T.Claim{T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{9n}}}}, T.Plus{T.Plus{T.Times{20n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{10n}, T.V{3n}}}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{11n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.V{12n}}}}}, [T.Claim{T.Plus{T.Times{20n, T.V{2n}}, T.V{6n}}, T.Plus{T.Times{20n, T.V{10n}}, T.Plus{T.V{11n}, T.V{12n}}}}, T.Claim{T.V{9n}, T.K{0n}}], [p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))), p_left(z_a(z)), p_left(z_b(z)), p_left(z_c(z)), p_did(z_a(z)), p_did(z_b(z)), p_did(z_c(z)), sn, lf, did], (books_sx(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (dz, Unit{})), {==}), is_same(Or.tally(M.wake(woke, 10n, rest), 9n), Or.tally(rest, 9n), wake_same(woke, rest, 10n, 9n, {==})), facts_si(e, 1n+f, z, Con{3n, rest}, facts))

def c_new_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), z_v6(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), z_l6(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), p_made(z_b(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), p_left(z_b(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}))))), Or.tally(M.wake(woke, 10n, rest), 6n)):
  (outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{3n, rest}, 6n), facts_o6(e, 1n+f, z, Con{3n, rest}, facts)), (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{3n, rest}, 6n), facts_o6(e, 1n+f, z, Con{3n, rest}, facts)), (phase_on(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{3n, rest}, 6n), Or.tally(M.wake(woke, 10n, rest), 6n), is_same(Or.tally(M.wake(woke, 10n, rest), 6n), Or.tally(rest, 6n), wake_same(woke, rest, 10n, 6n, {==})), outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{3n, rest}, 6n), facts_o6(e, 1n+f, z, Con{3n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{3n, rest}, 6n), facts_o6(e, 1n+f, z, Con{3n, rest}, facts)))))

def c_new_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), z_v10(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), z_l10(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})))), Or.tally(M.wake(woke, 10n, rest), 10n)):
  +od = {facts_ord(e, 1n+f, z, Con{3n, rest}, facts) : Ord(1n+f, z, Con{3n, rest})}
  +un = {unseen(p_seen(z_c(z)), Or.tally(rest, 3n), ord_qc(1n+f, z, Con{3n, rest}, od)) : {p_seen(z_c(z)) == False{} : Bool}}
  +pk = {facts_c(e, 1n+f, z, Con{3n, rest}, facts) : PotOk(e_t(e), e_pc(e), z_c(z))}
  +ss = {shift_start(e_t(e), p_seen(z_c(z)), p_did(z_c(z)), e_pc(e), p_prog(z_c(z)), un, potok_shift(e_t(e), e_pc(e), z_c(z), pk)) : M.Both({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_c(z)), 0n, M.fst({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss)) : T.Le(p_did(z_c(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_c(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_c(z))), 0n)}
  side_outlet(e, n, z_side(z), st, woke, z_v10(z), z_l10(z), p_made(z_c(z)), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{3n, rest}, 10n), ma, Nat.add(lf, 1n), Or.tally(M.wake(woke, 10n, rest), 10n), fin, gr, gear_lag(e, gear), A.mul_le_mul_l(34n, Nat.add(ma, n), Nat.add(p_made(z_c(z)), fin), books_out(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{40n, T.V{2n}}}, T.Plus{T.V{3n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{40n, T.V{2n}}}, T.Plus{T.K{1n}, T.V{3n}}}, T.Claim{T.V{1n}, T.K{0n}}], [p_left(z_c(z)), M.ones(p_seen(z_c(z))), fin, lf], (books_grow(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (sz, Unit{})), {==}), low_same(Or.tally(M.wake(woke, 10n, rest), 10n), Or.tally(rest, 10n), woke, wake_more(woke, rest, 10n, {==})), facts_o10(e, 1n+f, z, Con{3n, rest}, facts))

def c_new_tc(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Timer(B.fire_of(e_k(e)), p_seen(z_c(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), p_made(z_c(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), z_v10(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), Dr.rear(s_due(z_side(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})))):
  timer_new(B.fire_of(e_k(e)), ma, z_v10(z), n, Dr.rear(s_due(z_side(z))), Dr.rear(s_due(st)), side_same(e_o(e), e_u(e), n, z_side(z), st, woke, gr), ev)

def c_new_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Kept(e_t(e), e_h0(e), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), lefts(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), silicon(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})):
  kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), lefts(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), silicon(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left(z_c(z)), Nat.mul(40n, fin)), Nat.add(works(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}), lefts(Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.Times{40n, T.V{7n}}}}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{8n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{6n}}}}, T.Times{40n, T.V{7n}}}}}, [], [p_did(z_a(z)), p_did(z_b(z)), did, p_left(z_a(z)), p_left(z_b(z)), lf, p_left(z_c(z)), fin, p_did(z_c(z))], Unit{}, {==}), books_true(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b)), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.V{6n}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{7n}}}, T.Plus{T.V{3n}, T.Plus{T.V{8n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{2n}, T.V{6n}}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.Plus{T.V{4n}, T.V{9n}}, T.V{8n}}], [p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z)), Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z), fin, ma, Dr.many(s_due(st)), n], (books_all(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa, b), (A.le_of_eq(Nat.add(Dr.many(s_due(z_side(z))), n), Dr.many(s_due(st)), Equal.sym(Nat, Dr.many(s_due(st)), Nat.add(Dr.many(s_due(z_side(z))), n), side_many_on(e_o(e), e_u(e), n, z_side(z), st, woke, gr))), Unit{})), {==}), facts_kept(e, 1n+f, z, Con{3n, rest}, facts))

def c_new_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Ord(f, Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}, M.wake(woke, 10n, rest)):
  +od = {facts_ord(e, 1n+f, z, Con{3n, rest}, facts) : Ord(1n+f, z, Con{3n, rest})}
  +un = {unseen(p_seen(z_c(z)), Or.tally(rest, 3n), ord_qc(1n+f, z, Con{3n, rest}, od)) : {p_seen(z_c(z)) == False{} : Bool}}
  +pk = {facts_c(e, 1n+f, z, Con{3n, rest}, facts) : PotOk(e_t(e), e_pc(e), z_c(z))}
  +ss = {shift_start(e_t(e), p_seen(z_c(z)), p_did(z_c(z)), e_pc(e), p_prog(z_c(z)), un, potok_shift(e_t(e), e_pc(e), z_c(z), pk)) : M.Both({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32})}
  +dz = {A.le_of_eq(p_did(z_c(z)), 0n, M.fst({p_did(z_c(z)) == 0n : Nat}, {p_prog(z_c(z)) == e_pc(e) : U32}, ss)) : T.Le(p_did(z_c(z)), 0n)}
  +sz = {(%Equal.sym(Bool, p_seen(z_c(z)), False{}, un) : T.Le(M.ones(_), 0n)
    {==}) : T.Le(M.ones(p_seen(z_c(z))), 0n)}
  cooked_c(f, z, rest, Pot{ca, sn, ma, qa, tu, lf, True{}, did}, st, woke, od, {==}, A.le_of_eq(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_side(z))), side_nap_on(e_o(e), e_u(e), n, z_side(z), st, woke, gr)), is_same(Nat.add(nods(s_nap(st)), M.ones(woke)), nods(s_nap(z_side(z))), side_nap_on(e_o(e), e_u(e), n, z_side(z), st, woke, gr)))

def c_facts(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, ca, sn, ma, qa), +gr: SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke),
  +ev: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({ma == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(z)))))))) -> Facts(e, f, Z{z_a(z), z_b(z), Pot{ca, sn, ma, qa, tu, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}, M.wake(woke, 10n, rest)):
  (facts_a(e, 1n+f, z, Con{3n, rest}, facts), (facts_b(e, 1n+f, z, Con{3n, rest}, facts), (c_new_c(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_stall(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_warm(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_coal(e, 1n+f, z, Con{3n, rest}, facts), (facts_sand(e, 1n+f, z, Con{3n, rest}, facts), (facts_out(e, 1n+f, z, Con{3n, rest}, facts), (c_new_side(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_ci(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_si(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_o6(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_o10(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (facts_ta(e, 1n+f, z, Con{3n, rest}, facts), (facts_tb(e, 1n+f, z, Con{3n, rest}, facts), (c_new_tc(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), (c_new_kept(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev), c_new_ord(e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7, gear, facts, b, gr, ev))))))))))))))))))


# ---- Visits to the belts ----

# The print before a visit.
def set_out(+e: Env, +z: Z, +rest: +List<Nat>) -> Here:
  Here{e, z, rest}

def none_or(d: Dr.Due) -> St.OneOf({Dr.many(d) == 0n : Nat}, T.Le(1n, Dr.many(d))):
  match d:
    case Dr.D0{}:
      Inl{{==}}
    case Dr.D1{e}:
      Inr{{==}}
    case Dr.D2{e, f}:
      Inr{{==}}
    case Dr.D3{e, f, h}:
      Inr{{==}}

def none_rear(d: Dr.Due, +no: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      Empty.absurd({e == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, no)))
    case Dr.D2{e, f}:
      Empty.absurd({f == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, no)))
    case Dr.D3{e, f, h}:
      Empty.absurd({h == 0n : Nat}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, no)))

def up_one(+a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(a, 1n+b):
  A.le_trans(a, b, 1n+b, h, A.le_succ(b))

def not_none(+n: Nat, -R: Data, +some: T.Le(1n, n), +no: {n == 0n : Nat}) -> R:
  Empty.absurd(R, A.false_true((%no : T.Le(1n, _)
    some)))

def alive_far(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, +row: Dr.Row(o, v, c, it, d, load), +cc: T.Le(1n, c), +al: Dr.Alive(d), +some: T.Le(1n, Dr.many(d))) -> T.Le(1n, Dr.rear(d)):
  match d load:
    case Dr.D0{} l:
      Empty.absurd(T.Le(1n, 0n), A.false_true(some))
    case Dr.D1{+e} l:
      al
    case Dr.D2{+e, +f} M.Two{+a, +p, +b, +q}:
      +g = {Dr.gap2(o, v, c, it, a, p, b, q, e, f, row) : T.Le(Nat.add(e, c), f)}
      T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{2n}}], [f, e, c], (g, (cc, Unit{})), {==})
    case Dr.D3{+e, +f, +h} M.Three{+a, +p, +b, +q, +k, +r}:
      +g = {Dr.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row) : T.Le(Nat.add(f, c), h)}
      T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}, T.Claim{T.K{1n}, T.V{2n}}], [h, f, c], (g, (cc, Unit{})), {==})
    case Dr.D2{+e, +f} M.Empty{}:
      Empty.absurd(T.Le(1n, f), row)
    case Dr.D2{+e, +f} M.One{a, p}:
      Empty.absurd(T.Le(1n, f), row)
    case Dr.D2{+e, +f} M.Three{a, p, b, q, k, r}:
      Empty.absurd(T.Le(1n, f), row)
    case Dr.D3{+e, +f, +h} M.Empty{}:
      Empty.absurd(T.Le(1n, h), row)
    case Dr.D3{+e, +f, +h} M.One{a, p}:
      Empty.absurd(T.Le(1n, h), row)
    case Dr.D3{+e, +f, +h} M.Two{a, p, b, q}:
      Empty.absurd(T.Le(1n, h), row)

def turn_sum(+x: Nat, +j: Nat, +c: Nat) -> {Nat.add(Nat.add(x, j), c) == Nat.add(Nat.add(c, x), j) : Nat}:
  A.le_antisym(Nat.add(Nat.add(x, j), c), Nat.add(Nat.add(c, x), j), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{1n}}}, [], [x, j, c], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{0n}}}, [], [c, x, j], Unit{}, {==}))

def roof_is(n: Nat, +j: Nat, +c: Nat) -> {Dr.roof(1n+n, j, c) == Nat.add(Nat.mul(n, c), j) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      Equal.trans(Nat, Nat.add(Dr.roof(1n+m, j, c), c), Nat.add(Nat.add(Nat.mul(m, c), j), c), Nat.add(Nat.add(c, Nat.mul(m, c)), j),
        Equal.cong(Nat, Nat, w => Nat.add(w, c), Dr.roof(1n+m, j, c), Nat.add(Nat.mul(m, c), j), roof_is(m, j, c)),
        turn_sum(Nat.mul(m, c), j, c))

def roof_five(+n: Nat, +f: Nat, +le: T.Le(f, Dr.roof(1n+n, 12n, 5n))) -> T.Le(f, Nat.add(12n, Nat.mul(5n, n))):
  A.le_trans(f, Nat.add(Nat.mul(n, 5n), 12n), Nat.add(12n, Nat.mul(5n, n)), (%roof_is(n, 12n, 5n) : T.Le(f, _)
      le), (%A.mul_comm(5n, n) : T.Le(Nat.add(_, 12n), Nat.add(12n, Nat.mul(5n, n)))
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{12n}}, T.Plus{T.K{12n}, T.V{0n}}}, [], [Nat.mul(5n, n)], Unit{}, {==})))

def or_left(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

def or_right(a: Bool, -b: Bool, +h: {Bool.or(a, b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case False{}:
      h
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.true_false(h))

def guard_no(+x: Nat, b: Bool, -c: B.Cell, +e: {Nat.is_lt(x, 10n) == b : Bool}, +h: {B.taken(B.guard(b, c)) == False{} : Bool}) -> T.Le(10n, x):
  match b:
    case False{}:
      A.le_of_lt_false(x, 10n, e)
    case True{}:
      Empty.absurd(T.Le(10n, x), A.true_false(h))

def kept_same(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +si2: Nat, +le: T.Le(si, si2), +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did, left, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(h0, Nat.add(did, left)), Nat.add(Nat.mul(40n, si), 117n), Nat.add(Nat.mul(40n, si2), 117n), x,
        A.add_le_add_r(Nat.mul(40n, si), Nat.mul(40n, si2), 117n, A.mul_le_mul_l(40n, si, si2, le)))

def timer_yes(fire: Bool, seen: Bool, +made: Nat, -r: Nat) -> Timer(fire, seen, made, True{}, r):
  match fire seen:
    case True{} True{}:
      Inr{Inl{{==}}}
    case True{} False{}:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

def stall_on(+s: Nat, +w: Nat, +cx: Nat, +sx: Nat, +cx2: Nat, +sx2: Nat, +c: T.Le(cx2, cx), +d: T.Le(sx2, sx), x: Stall(s, w, cx, sx)) -> Stall(s, w, cx2, sx2):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{A.le_trans(cx2, cx, 1037n, c, y)}}
    case Inr{Inr{y}}:
      Inr{Inr{A.le_trans(sx2, sx, 597n, d, y)}}

def phase_no2(+l: Nat, +many: Nat, +ah: Nat, +some: T.Le(1n, many), x: St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ah)))) -> {l == 0n : Nat}:
  match x:
    case Inl{y}:
      not_none(many, {l == 0n : Nat}, some, y)
    case Inr{y}:
      (z, w) = y
      z

def phase_no(v: Bool, +l: Nat, +many: Nat, +ah: Nat, +some: T.Le(1n, many), x: Phase(v, l, many, ah)) -> {l == 0n : Nat}:
  match v:
    case True{}:
      x
    case False{}:
      phase_no2(l, many, ah, some, x)

def phase_none(v: Bool, +l: Nat, +many: Nat, +ah: Nat, -ah2: Nat, +no: {many == 0n : Nat}, x: Phase(v, l, many, ah)) -> Phase(v, l, many, ah2):
  match v:
    case True{}:
      x
    case False{}:
      Inl{no}

# Seen by the tick: the deadline of the last item is one less, or was for this one.
def draw_seen(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +far: T.Le(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s)))), +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32},
  x: Drawing(e, p, full, a, h, y, s, ah)) -> Drawing(e, p, full, a, h, y2, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s2)), y2, le,
        St.line_less(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), A.le_trans(Dr.rear(s_due(s2)), A.pred(Dr.rear(s_due(s))), Dr.rear(s_due(s)), far, Cr.pred_le(Dr.rear(s_due(s)))), g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s2)), y2, le,
        St.line_seen(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, Dr.rear(s_due(s)), Dr.rear(s_due(s2)), far, g)), low)}

# A stuck belt with 1 + n items, and 30 in the smelters.
def draw_jams(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +s: Strip, +s2: Strip, +ah: Nat, -ah2: Nat, +le: T.Le(y, y2), +n: Nat, +fits: St.Fits(e_m(e), e_owed(e), p, full), +top: T.Le(Dr.rear(s_due(s2)), Nat.add(12n, Nat.mul(5n, n))), +much: T.Le(Nat.mul(p, Nat.add(31n, n)), y2),
  +low: {s_low(s2) == Dr.lowest(s_load(s2)) : U32}, x: Drawing(e, p, full, a, h, y, s, ah)) -> Drawing(e, p, full, a, h, y2, s2, ah2):
  match x:
    case Inl{z}:
      (g, old) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, 7n, Dr.rear(s_due(s)), n, Dr.rear(s_due(s2)), fits, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s)), y2, le, g)), low)}
    case Inr{z}:
      (g, some) = z
      Inl{(St.line_jams(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y2, 8n, Dr.rear(s_due(s)), n, Dr.rear(s_due(s2)), fits, top, much,
        St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 8n, Dr.rear(s_due(s)), y2, le, g)), low)}

def coal_up_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), Inl{no}))

def coal_up_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(rest, 8n)):
  draw_seen(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, Or.tally(Con{8n, rest}, 8n), Or.tally(rest, 8n), A.le_refl(Nat.add(coal_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_coal(z))), 0n, none_rear(s_due(z_coal(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_ci(e, 1n+f, z, Con{8n, rest}, facts))

def coal_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_8(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, facts_ord(e, 1n+f, z, Con{8n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def coal_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{8n, rest}, facts), (facts_b(e, 1n+f, z, Con{8n, rest}, facts), (facts_c(e, 1n+f, z, Con{8n, rest}, facts), (facts_stall(e, 1n+f, z, Con{8n, rest}, facts), (facts_warm(e, 1n+f, z, Con{8n, rest}, facts), (coal_up_coal(e, f, z, rest, facts, no, dz, zz), (facts_sand(e, 1n+f, z, Con{8n, rest}, facts), (facts_out(e, 1n+f, z, Con{8n, rest}, facts), (facts_side(e, 1n+f, z, Con{8n, rest}, facts), (coal_up_ci(e, f, z, rest, facts, no, dz, zz), (facts_si(e, 1n+f, z, Con{8n, rest}, facts), (facts_o6(e, 1n+f, z, Con{8n, rest}, facts), (facts_o10(e, 1n+f, z, Con{8n, rest}, facts), (facts_ta(e, 1n+f, z, Con{8n, rest}, facts), (facts_tb(e, 1n+f, z, Con{8n, rest}, facts), (facts_tc(e, 1n+f, z, Con{8n, rest}, facts), (facts_kept(e, 1n+f, z, Con{8n, rest}, facts), coal_up_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def coal_nap_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), Inl{no}))

def coal_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 8n)):
  draw_seen(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, Or.tally(Con{8n, rest}, 8n), Or.tally(M.swap(rest), 8n), A.le_refl(Nat.add(coal_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_coal(z))), 0n, none_rear(s_due(z_coal(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_ci(e, 1n+f, z, Con{8n, rest}, facts))

def coal_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 9n)):
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(Con{8n, rest}, 9n), Or.tally(M.swap(rest), 9n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)), facts_si(e, 1n+f, z, Con{8n, rest}, facts))

def coal_nap_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(M.swap(rest), 6n)):
  (outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{8n, rest}, 6n), facts_o6(e, 1n+f, z, Con{8n, rest}, facts)), (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{8n, rest}, 6n), facts_o6(e, 1n+f, z, Con{8n, rest}, facts)), (phase_on(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{8n, rest}, 6n), Or.tally(M.swap(rest), 6n), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{8n, rest}, 6n), facts_o6(e, 1n+f, z, Con{8n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{8n, rest}, 6n), facts_o6(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_nap_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(M.swap(rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{8n, rest}, 10n), facts_o10(e, 1n+f, z, Con{8n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{8n, rest}, 10n), facts_o10(e, 1n+f, z, Con{8n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{8n, rest}, 10n), Or.tally(M.swap(rest), 10n), is_same(Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{8n, rest}, 10n), facts_o10(e, 1n+f, z, Con{8n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{8n, rest}, 10n), facts_o10(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  asleep_8(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, facts_ord(e, 1n+f, z, Con{8n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def coal_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{8n, rest}, facts), (facts_b(e, 1n+f, z, Con{8n, rest}, facts), (facts_c(e, 1n+f, z, Con{8n, rest}, facts), (facts_stall(e, 1n+f, z, Con{8n, rest}, facts), (facts_warm(e, 1n+f, z, Con{8n, rest}, facts), (coal_nap_coal(e, f, z, rest, facts, no, dz, zz), (facts_sand(e, 1n+f, z, Con{8n, rest}, facts), (facts_out(e, 1n+f, z, Con{8n, rest}, facts), (facts_side(e, 1n+f, z, Con{8n, rest}, facts), (coal_nap_ci(e, f, z, rest, facts, no, dz, zz), (coal_nap_si(e, f, z, rest, facts, no, dz, zz), (coal_nap_o6(e, f, z, rest, facts, no, dz, zz), (coal_nap_o10(e, f, z, rest, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{8n, rest}, facts), (facts_tb(e, 1n+f, z, Con{8n, rest}, facts), (facts_tc(e, 1n+f, z, Con{8n, rest}, facts), (facts_kept(e, 1n+f, z, Con{8n, rest}, facts), coal_nap_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def coal_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, coal_up(e, f, z, rest, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), Strip{M.Empty{}, M.one(), dz, s_due(z_coal(z))}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (M.swap(rest), ({==}, (gear, coal_nap(e, f, z, rest, facts, no, dz, zz)))))

def sand_up_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), Inl{no}))

def sand_up_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(rest, 9n)):
  draw_seen(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, Or.tally(Con{9n, rest}, 9n), Or.tally(rest, 9n), A.le_refl(Nat.add(sand_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_sand(z))), 0n, none_rear(s_due(z_sand(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_si(e, 1n+f, z, Con{9n, rest}, facts))

def sand_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_9(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, facts_ord(e, 1n+f, z, Con{9n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def sand_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{9n, rest}, facts), (facts_b(e, 1n+f, z, Con{9n, rest}, facts), (facts_c(e, 1n+f, z, Con{9n, rest}, facts), (facts_stall(e, 1n+f, z, Con{9n, rest}, facts), (facts_warm(e, 1n+f, z, Con{9n, rest}, facts), (facts_coal(e, 1n+f, z, Con{9n, rest}, facts), (sand_up_sand(e, f, z, rest, facts, no, dz, zz), (facts_out(e, 1n+f, z, Con{9n, rest}, facts), (facts_side(e, 1n+f, z, Con{9n, rest}, facts), (facts_ci(e, 1n+f, z, Con{9n, rest}, facts), (sand_up_si(e, f, z, rest, facts, no, dz, zz), (facts_o6(e, 1n+f, z, Con{9n, rest}, facts), (facts_o10(e, 1n+f, z, Con{9n, rest}, facts), (facts_ta(e, 1n+f, z, Con{9n, rest}, facts), (facts_tb(e, 1n+f, z, Con{9n, rest}, facts), (facts_tc(e, 1n+f, z, Con{9n, rest}, facts), (facts_kept(e, 1n+f, z, Con{9n, rest}, facts), sand_up_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def sand_nap_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), Inl{no}))

def sand_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 8n)):
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(Con{9n, rest}, 8n), Or.tally(M.swap(rest), 8n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)), facts_ci(e, 1n+f, z, Con{9n, rest}, facts))

def sand_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 9n)):
  draw_seen(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, Or.tally(Con{9n, rest}, 9n), Or.tally(M.swap(rest), 9n), A.le_refl(Nat.add(sand_x(z), works(z))), (%Equal.sym(Nat, Dr.rear(s_due(z_sand(z))), 0n, none_rear(s_due(z_sand(z)), no)) : T.Le(_, A.pred(_))
    {==}), {==}, facts_si(e, 1n+f, z, Con{9n, rest}, facts))

def sand_nap_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(M.swap(rest), 6n)):
  (outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{9n, rest}, 6n), facts_o6(e, 1n+f, z, Con{9n, rest}, facts)), (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{9n, rest}, 6n), facts_o6(e, 1n+f, z, Con{9n, rest}, facts)), (phase_on(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{9n, rest}, 6n), Or.tally(M.swap(rest), 6n), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{9n, rest}, 6n), facts_o6(e, 1n+f, z, Con{9n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{9n, rest}, 6n), facts_o6(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_nap_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(M.swap(rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{9n, rest}, 10n), facts_o10(e, 1n+f, z, Con{9n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{9n, rest}, 10n), facts_o10(e, 1n+f, z, Con{9n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{9n, rest}, 10n), Or.tally(M.swap(rest), 10n), is_same(Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{9n, rest}, 10n), facts_o10(e, 1n+f, z, Con{9n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{9n, rest}, 10n), facts_o10(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  asleep_9(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, facts_ord(e, 1n+f, z, Con{9n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def sand_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{9n, rest}, facts), (facts_b(e, 1n+f, z, Con{9n, rest}, facts), (facts_c(e, 1n+f, z, Con{9n, rest}, facts), (facts_stall(e, 1n+f, z, Con{9n, rest}, facts), (facts_warm(e, 1n+f, z, Con{9n, rest}, facts), (facts_coal(e, 1n+f, z, Con{9n, rest}, facts), (sand_nap_sand(e, f, z, rest, facts, no, dz, zz), (facts_out(e, 1n+f, z, Con{9n, rest}, facts), (facts_side(e, 1n+f, z, Con{9n, rest}, facts), (sand_nap_ci(e, f, z, rest, facts, no, dz, zz), (sand_nap_si(e, f, z, rest, facts, no, dz, zz), (sand_nap_o6(e, f, z, rest, facts, no, dz, zz), (sand_nap_o10(e, f, z, rest, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{9n, rest}, facts), (facts_tb(e, 1n+f, z, Con{9n, rest}, facts), (facts_tc(e, 1n+f, z, Con{9n, rest}, facts), (facts_kept(e, 1n+f, z, Con{9n, rest}, facts), sand_nap_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def sand_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 9n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, sand_up(e, f, z, rest, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), Strip{M.Empty{}, M.one(), dz, s_due(z_sand(z))}, z_out(z), z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (M.swap(rest), ({==}, (gear, sand_nap(e, f, z, rest, facts, no, dz, zz)))))

def out_up_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Silicon{}, s_due(z_out(z)), s_load(z_out(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, s_due(z_out(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), Inl{no}))

def out_up_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(rest, 6n)):
  (Inr{(no, {==})}, (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)), (phase_none(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{6n, rest}, 6n), Or.tally(rest, 6n), no, outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)))))

def out_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_6(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def out_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{6n, rest}, facts), (facts_b(e, 1n+f, z, Con{6n, rest}, facts), (facts_c(e, 1n+f, z, Con{6n, rest}, facts), (facts_stall(e, 1n+f, z, Con{6n, rest}, facts), (facts_warm(e, 1n+f, z, Con{6n, rest}, facts), (facts_coal(e, 1n+f, z, Con{6n, rest}, facts), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (out_up_out(e, f, z, rest, facts, no, dz, zz), (facts_side(e, 1n+f, z, Con{6n, rest}, facts), (facts_ci(e, 1n+f, z, Con{6n, rest}, facts), (facts_si(e, 1n+f, z, Con{6n, rest}, facts), (out_up_o6(e, f, z, rest, facts, no, dz, zz), (facts_o10(e, 1n+f, z, Con{6n, rest}, facts), (facts_ta(e, 1n+f, z, Con{6n, rest}, facts), (facts_tb(e, 1n+f, z, Con{6n, rest}, facts), (facts_tc(e, 1n+f, z, Con{6n, rest}, facts), (facts_kept(e, 1n+f, z, Con{6n, rest}, facts), out_up_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def out_nap_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_v(e), 5n, M.Silicon{}, s_due(z_out(z)), s_load(z_out(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), no) : Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, s_due(z_out(z)), _)
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts))), (lane_tall(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), Inl{no}))

def out_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 8n)):
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(Con{6n, rest}, 8n), Or.tally(M.swap(rest), 8n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)), facts_ci(e, 1n+f, z, Con{6n, rest}, facts))

def out_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 9n)):
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(Con{6n, rest}, 9n), Or.tally(M.swap(rest), 9n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)), facts_si(e, 1n+f, z, Con{6n, rest}, facts))

def out_nap_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(M.swap(rest), 6n)):
  (Inr{(no, {==})}, (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)), (phase_none(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{6n, rest}, 6n), Or.tally(M.swap(rest), 6n), no, outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)))))

def out_nap_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(M.swap(rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{6n, rest}, 10n), facts_o10(e, 1n+f, z, Con{6n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{6n, rest}, 10n), facts_o10(e, 1n+f, z, Con{6n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{6n, rest}, 10n), Or.tally(M.swap(rest), 10n), is_same(Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{6n, rest}, 10n), facts_o10(e, 1n+f, z, Con{6n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{6n, rest}, 10n), facts_o10(e, 1n+f, z, Con{6n, rest}, facts)))))

def out_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  asleep_6(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def out_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{6n, rest}, facts), (facts_b(e, 1n+f, z, Con{6n, rest}, facts), (facts_c(e, 1n+f, z, Con{6n, rest}, facts), (facts_stall(e, 1n+f, z, Con{6n, rest}, facts), (facts_warm(e, 1n+f, z, Con{6n, rest}, facts), (facts_coal(e, 1n+f, z, Con{6n, rest}, facts), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (out_nap_out(e, f, z, rest, facts, no, dz, zz), (facts_side(e, 1n+f, z, Con{6n, rest}, facts), (out_nap_ci(e, f, z, rest, facts, no, dz, zz), (out_nap_si(e, f, z, rest, facts, no, dz, zz), (out_nap_o6(e, f, z, rest, facts, no, dz, zz), (out_nap_o10(e, f, z, rest, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{6n, rest}, facts), (facts_tb(e, 1n+f, z, Con{6n, rest}, facts), (facts_tc(e, 1n+f, z, Con{6n, rest}, facts), (facts_kept(e, 1n+f, z, Con{6n, rest}, facts), out_nap_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def out_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, out_up(e, f, z, rest, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), Strip{M.Empty{}, M.one(), dz, s_due(z_out(z))}, z_side(z), z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (M.swap(rest), ({==}, (gear, out_nap(e, f, z, rest, facts, no, dz, zz)))))

def side_up_side(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_side(z)), s_load(z_side(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), no) : Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_side(z)), _)
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts))), (lane_tall(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), Inl{no}))

def side_up_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(rest, 10n)):
  (Inr{(no, {==})}, (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)), (phase_none(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{10n, rest}, 10n), Or.tally(rest, 10n), no, outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)))))

def side_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_10(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, facts_ord(e, 1n+f, z, Con{10n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def side_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{10n, rest}, facts), (facts_b(e, 1n+f, z, Con{10n, rest}, facts), (facts_c(e, 1n+f, z, Con{10n, rest}, facts), (facts_stall(e, 1n+f, z, Con{10n, rest}, facts), (facts_warm(e, 1n+f, z, Con{10n, rest}, facts), (facts_coal(e, 1n+f, z, Con{10n, rest}, facts), (facts_sand(e, 1n+f, z, Con{10n, rest}, facts), (facts_out(e, 1n+f, z, Con{10n, rest}, facts), (side_up_side(e, f, z, rest, facts, no, dz, zz), (facts_ci(e, 1n+f, z, Con{10n, rest}, facts), (facts_si(e, 1n+f, z, Con{10n, rest}, facts), (facts_o6(e, 1n+f, z, Con{10n, rest}, facts), (side_up_o10(e, f, z, rest, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{10n, rest}, facts), (facts_tb(e, 1n+f, z, Con{10n, rest}, facts), (facts_tc(e, 1n+f, z, Con{10n, rest}, facts), (facts_kept(e, 1n+f, z, Con{10n, rest}, facts), side_up_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def side_nap_side(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  ((%bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_side(z)), s_load(z_side(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), no) : Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_side(z)), _)
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts))), (lane_tall(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), Inl{no}))

def side_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 8n)):
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(Con{10n, rest}, 8n), Or.tally(M.swap(rest), 8n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)), facts_ci(e, 1n+f, z, Con{10n, rest}, facts))

def side_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 9n)):
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(Con{10n, rest}, 9n), Or.tally(M.swap(rest), 9n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)), facts_si(e, 1n+f, z, Con{10n, rest}, facts))

def side_nap_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(M.swap(rest), 6n)):
  (outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{10n, rest}, 6n), facts_o6(e, 1n+f, z, Con{10n, rest}, facts)), (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{10n, rest}, 6n), facts_o6(e, 1n+f, z, Con{10n, rest}, facts)), (phase_on(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{10n, rest}, 6n), Or.tally(M.swap(rest), 6n), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{10n, rest}, 6n), facts_o6(e, 1n+f, z, Con{10n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{10n, rest}, 6n), facts_o6(e, 1n+f, z, Con{10n, rest}, facts)))))

def side_nap_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(M.swap(rest), 10n)):
  (Inr{(no, {==})}, (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)), (phase_none(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{10n, rest}, 10n), Or.tally(M.swap(rest), 10n), no, outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)))))

def side_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  asleep_10(f, z, rest, Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, facts_ord(e, 1n+f, z, Con{10n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def side_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{10n, rest}, facts), (facts_b(e, 1n+f, z, Con{10n, rest}, facts), (facts_c(e, 1n+f, z, Con{10n, rest}, facts), (facts_stall(e, 1n+f, z, Con{10n, rest}, facts), (facts_warm(e, 1n+f, z, Con{10n, rest}, facts), (facts_coal(e, 1n+f, z, Con{10n, rest}, facts), (facts_sand(e, 1n+f, z, Con{10n, rest}, facts), (facts_out(e, 1n+f, z, Con{10n, rest}, facts), (side_nap_side(e, f, z, rest, facts, no, dz, zz), (side_nap_ci(e, f, z, rest, facts, no, dz, zz), (side_nap_si(e, f, z, rest, facts, no, dz, zz), (side_nap_o6(e, f, z, rest, facts, no, dz, zz), (side_nap_o10(e, f, z, rest, facts, no, dz, zz), (facts_ta(e, 1n+f, z, Con{10n, rest}, facts), (facts_tb(e, 1n+f, z, Con{10n, rest}, facts), (facts_tc(e, 1n+f, z, Con{10n, rest}, facts), (facts_kept(e, 1n+f, z, Con{10n, rest}, facts), side_nap_ord(e, f, z, rest, facts, no, dz, zz))))))))))))))))))

def side_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}, +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 10n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, side_up(e, f, z, rest, facts, no, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), Strip{M.Empty{}, M.one(), dz, s_due(z_side(z))}, z_n11(z), z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (M.swap(rest), ({==}, (gear, side_nap(e, f, z, rest, facts, no, dz, zz)))))

def n11_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), Con{11n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_11(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{11n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def n11_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), Con{11n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{11n, rest}, facts), (facts_b(e, 1n+f, z, Con{11n, rest}, facts), (facts_c(e, 1n+f, z, Con{11n, rest}, facts), (facts_stall(e, 1n+f, z, Con{11n, rest}, facts), (facts_warm(e, 1n+f, z, Con{11n, rest}, facts), (facts_coal(e, 1n+f, z, Con{11n, rest}, facts), (facts_sand(e, 1n+f, z, Con{11n, rest}, facts), (facts_out(e, 1n+f, z, Con{11n, rest}, facts), (facts_side(e, 1n+f, z, Con{11n, rest}, facts), (facts_ci(e, 1n+f, z, Con{11n, rest}, facts), (facts_si(e, 1n+f, z, Con{11n, rest}, facts), (facts_o6(e, 1n+f, z, Con{11n, rest}, facts), (facts_o10(e, 1n+f, z, Con{11n, rest}, facts), (facts_ta(e, 1n+f, z, Con{11n, rest}, facts), (facts_tb(e, 1n+f, z, Con{11n, rest}, facts), (facts_tc(e, 1n+f, z, Con{11n, rest}, facts), (facts_kept(e, 1n+f, z, Con{11n, rest}, facts), n11_up_ord(e, f, z, rest, facts, dz, zz))))))))))))))))))

def n11_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 8n)):
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(Con{11n, rest}, 8n), Or.tally(M.swap(rest), 8n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)), facts_ci(e, 1n+f, z, Con{11n, rest}, facts))

def n11_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 9n)):
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(Con{11n, rest}, 9n), Or.tally(M.swap(rest), 9n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)), facts_si(e, 1n+f, z, Con{11n, rest}, facts))

def n11_nap_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(M.swap(rest), 6n)):
  (outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{11n, rest}, 6n), facts_o6(e, 1n+f, z, Con{11n, rest}, facts)), (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{11n, rest}, 6n), facts_o6(e, 1n+f, z, Con{11n, rest}, facts)), (phase_on(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{11n, rest}, 6n), Or.tally(M.swap(rest), 6n), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{11n, rest}, 6n), facts_o6(e, 1n+f, z, Con{11n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{11n, rest}, 6n), facts_o6(e, 1n+f, z, Con{11n, rest}, facts)))))

def n11_nap_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(M.swap(rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{11n, rest}, 10n), facts_o10(e, 1n+f, z, Con{11n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{11n, rest}, 10n), facts_o10(e, 1n+f, z, Con{11n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{11n, rest}, 10n), Or.tally(M.swap(rest), 10n), is_same(Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{11n, rest}, 10n), facts_o10(e, 1n+f, z, Con{11n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{11n, rest}, 10n), facts_o10(e, 1n+f, z, Con{11n, rest}, facts)))))

def n11_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  asleep_11(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{11n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def n11_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{11n, rest}, facts), (facts_b(e, 1n+f, z, Con{11n, rest}, facts), (facts_c(e, 1n+f, z, Con{11n, rest}, facts), (facts_stall(e, 1n+f, z, Con{11n, rest}, facts), (facts_warm(e, 1n+f, z, Con{11n, rest}, facts), (facts_coal(e, 1n+f, z, Con{11n, rest}, facts), (facts_sand(e, 1n+f, z, Con{11n, rest}, facts), (facts_out(e, 1n+f, z, Con{11n, rest}, facts), (facts_side(e, 1n+f, z, Con{11n, rest}, facts), (n11_nap_ci(e, f, z, rest, facts, dz, zz), (n11_nap_si(e, f, z, rest, facts, dz, zz), (n11_nap_o6(e, f, z, rest, facts, dz, zz), (n11_nap_o10(e, f, z, rest, facts, dz, zz), (facts_ta(e, 1n+f, z, Con{11n, rest}, facts), (facts_tb(e, 1n+f, z, Con{11n, rest}, facts), (facts_tc(e, 1n+f, z, Con{11n, rest}, facts), (facts_kept(e, 1n+f, z, Con{11n, rest}, facts), n11_nap_ord(e, f, z, rest, facts, dz, zz))))))))))))))))))

def n11_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{11n, rest}), +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 11n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), Con{11n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, n11_up(e, f, z, rest, facts, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), dz, z_n12(z), z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (M.swap(rest), ({==}, (gear, n11_nap(e, f, z, rest, facts, dz, zz)))))

def n12_up_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, Con{12n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_12(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{12n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), False{}, zz) : T.Le(M.ones(_), 0n)
    {==}))

def n12_up(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == False{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, Con{12n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{12n, rest}, facts), (facts_b(e, 1n+f, z, Con{12n, rest}, facts), (facts_c(e, 1n+f, z, Con{12n, rest}, facts), (facts_stall(e, 1n+f, z, Con{12n, rest}, facts), (facts_warm(e, 1n+f, z, Con{12n, rest}, facts), (facts_coal(e, 1n+f, z, Con{12n, rest}, facts), (facts_sand(e, 1n+f, z, Con{12n, rest}, facts), (facts_out(e, 1n+f, z, Con{12n, rest}, facts), (facts_side(e, 1n+f, z, Con{12n, rest}, facts), (facts_ci(e, 1n+f, z, Con{12n, rest}, facts), (facts_si(e, 1n+f, z, Con{12n, rest}, facts), (facts_o6(e, 1n+f, z, Con{12n, rest}, facts), (facts_o10(e, 1n+f, z, Con{12n, rest}, facts), (facts_ta(e, 1n+f, z, Con{12n, rest}, facts), (facts_tb(e, 1n+f, z, Con{12n, rest}, facts), (facts_tc(e, 1n+f, z, Con{12n, rest}, facts), (facts_kept(e, 1n+f, z, Con{12n, rest}, facts), n12_up_ord(e, f, z, rest, facts, dz, zz))))))))))))))))))

def n12_nap_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 8n)):
  draw_on(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(z), works(z)), z_coal(z), Or.tally(Con{12n, rest}, 8n), Or.tally(M.swap(rest), 8n), A.le_refl(Nat.add(coal_x(z), works(z))), is_same(Or.tally(M.swap(rest), 8n), Or.tally(rest, 8n), Or.count_swap(rest, 8n)), facts_ci(e, 1n+f, z, Con{12n, rest}, facts))

def n12_nap_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(M.swap(rest), 9n)):
  draw_on(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(z), works(z)), z_sand(z), Or.tally(Con{12n, rest}, 9n), Or.tally(M.swap(rest), 9n), A.le_refl(Nat.add(sand_x(z), works(z))), is_same(Or.tally(M.swap(rest), 9n), Or.tally(rest, 9n), Or.count_swap(rest, 9n)), facts_si(e, 1n+f, z, Con{12n, rest}, facts))

def n12_nap_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(M.swap(rest), 6n)):
  (outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{12n, rest}, 6n), facts_o6(e, 1n+f, z, Con{12n, rest}, facts)), (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{12n, rest}, 6n), facts_o6(e, 1n+f, z, Con{12n, rest}, facts)), (phase_on(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{12n, rest}, 6n), Or.tally(M.swap(rest), 6n), is_same(Or.tally(M.swap(rest), 6n), Or.tally(rest, 6n), Or.count_swap(rest, 6n)), outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{12n, rest}, 6n), facts_o6(e, 1n+f, z, Con{12n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{12n, rest}, 6n), facts_o6(e, 1n+f, z, Con{12n, rest}, facts)))))

def n12_nap_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})))), Or.tally(M.swap(rest), 10n)):
  (outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{12n, rest}, 10n), facts_o10(e, 1n+f, z, Con{12n, rest}, facts)), (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{12n, rest}, 10n), facts_o10(e, 1n+f, z, Con{12n, rest}, facts)), (phase_on(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{12n, rest}, 10n), Or.tally(M.swap(rest), 10n), is_same(Or.tally(M.swap(rest), 10n), Or.tally(rest, 10n), Or.count_swap(rest, 10n)), outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{12n, rest}, 10n), facts_o10(e, 1n+f, z, Con{12n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{12n, rest}, 10n), facts_o10(e, 1n+f, z, Con{12n, rest}, facts)))))

def n12_nap_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  asleep_12(f, z, rest, dz, facts_ord(e, 1n+f, z, Con{12n, rest}, facts), (%Equal.sym(Bool, Nat.is_eq(dz, 60n), True{}, zz) : T.Le(1n, M.ones(_))
    {==}), ones_le(Nat.is_eq(dz, 60n)))

def n12_nap(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, +zz: {Nat.is_eq(dz, 60n) == True{} : Bool}) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, M.swap(rest)):
  (facts_a(e, 1n+f, z, Con{12n, rest}, facts), (facts_b(e, 1n+f, z, Con{12n, rest}, facts), (facts_c(e, 1n+f, z, Con{12n, rest}, facts), (facts_stall(e, 1n+f, z, Con{12n, rest}, facts), (facts_warm(e, 1n+f, z, Con{12n, rest}, facts), (facts_coal(e, 1n+f, z, Con{12n, rest}, facts), (facts_sand(e, 1n+f, z, Con{12n, rest}, facts), (facts_out(e, 1n+f, z, Con{12n, rest}, facts), (facts_side(e, 1n+f, z, Con{12n, rest}, facts), (n12_nap_ci(e, f, z, rest, facts, dz, zz), (n12_nap_si(e, f, z, rest, facts, dz, zz), (n12_nap_o6(e, f, z, rest, facts, dz, zz), (n12_nap_o10(e, f, z, rest, facts, dz, zz), (facts_ta(e, 1n+f, z, Con{12n, rest}, facts), (facts_tb(e, 1n+f, z, Con{12n, rest}, facts), (facts_tc(e, 1n+f, z, Con{12n, rest}, facts), (facts_kept(e, 1n+f, z, Con{12n, rest}, facts), n12_nap_ord(e, f, z, rest, facts, dz, zz))))))))))))))))))

def n12_empty(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{12n, rest}), +dz: Nat, b: Bool, +zz: {Nat.is_eq(dz, 60n) == b : Bool}) -> Holds(e, f, B.requeue(b, B.Belt{M.Empty{}, M.one(), dz}, 12n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match b:
    case False{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, Con{12n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, n12_up(e, f, z, rest, facts, dz, zz)))))
    case True{}:
      (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), dz, z_done(z), z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (M.swap(rest), ({==}, (gear, n12_nap(e, f, z, rest, facts, dz, zz)))))

def more_yet(+x: Nat, +l: Nat, +w: Nat) -> T.Le(x, Nat.add(Nat.add(x, l), w)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [], [x, l, w], Unit{}, {==})

def coal_go_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> PotOk(e_t(e), e_pa(e), z_a(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (coalsum_a(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_go_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> PotOk(e_t(e), e_pb(e), z_b(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (coalsum_b(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_go_c(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> PotOk(e_t(e), e_pc(e), z_c(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (coalsum_c(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_sand(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)), (potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)), potok_shift(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_go_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Stall(seens(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), A.add_le_add_r(Nat.mul(40n, items(x, y, u, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, u, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, u, s))), A.le_refl(sand_x(z)), facts_stall(e, 1n+f, z, Con{8n, rest}, facts))

def coal_go_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), 1037n)):
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), coal_x(z), A.add_le_add_r(Nat.mul(40n, items(x, y, u, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, u, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, u, s))), facts_warm(e, 1n+f, z, Con{8n, rest}, facts))

def coal_go_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def coal_go_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(rest, 8n)):
  draw_seen(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z)), z_coal(z), Strip{load, low, nap, d}, Or.tally(Con{8n, rest}, 8n), Or.tally(rest, 8n), A.add_le_add_r(coal_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z), A.add_le_add_r(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), Nat.mul(40n, items(x, y, u, Dr.many(d))), lefts(z), A.mul_le_mul_l(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), items(x, y, u, Dr.many(d)), coalsum_up(set_out(e, z, rest), Dr.many(d), x, y, u, s)))), far, lw, facts_ci(e, 1n+f, z, Con{8n, rest}, facts))

def coal_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Ord(f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_8(f, z, rest, Strip{load, low, nap, d}, facts_ord(e, 1n+f, z, Con{8n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def coal_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z)))))) -> Facts(e, f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (coal_go_a(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (coal_go_b(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (coal_go_c(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (coal_go_stall(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (coal_go_warm(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (coal_go_coal(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (facts_sand(e, 1n+f, z, Con{8n, rest}, facts), (facts_out(e, 1n+f, z, Con{8n, rest}, facts), (facts_side(e, 1n+f, z, Con{8n, rest}, facts), (coal_go_ci(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (facts_si(e, 1n+f, z, Con{8n, rest}, facts), (facts_o6(e, 1n+f, z, Con{8n, rest}, facts), (facts_o10(e, 1n+f, z, Con{8n, rest}, facts), (facts_ta(e, 1n+f, z, Con{8n, rest}, facts), (facts_tb(e, 1n+f, z, Con{8n, rest}, facts), (facts_tc(e, 1n+f, z, Con{8n, rest}, facts), (facts_kept(e, 1n+f, z, Con{8n, rest}, facts), coal_go_ord(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far))))))))))))))))))

def coal_jam_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> PotOk(e_t(e), e_pa(e), z_a(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (coalsum_a(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_jam_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> PotOk(e_t(e), e_pb(e), z_b(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (coalsum_b(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_jam_c(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> PotOk(e_t(e), e_pc(e), z_c(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (coalsum_c(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_sand(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)), (potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)), potok_shift(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)))))

def coal_jam_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Stall(seens(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), A.add_le_add_r(Nat.mul(40n, items(x, y, u, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, u, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, u, s))), A.le_refl(sand_x(z)), facts_stall(e, 1n+f, z, Con{8n, rest}, facts))

def coal_jam_warm(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> St.OneOf({B.warm_of(e_k(e)) == True{} : Bool}, T.Le(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), 1037n)):
  warm_on({B.warm_of(e_k(e)) == True{} : Bool}, coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), coal_x(z), A.add_le_add_r(Nat.mul(40n, items(x, y, u, Dr.many(d))), Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), lefts(z), A.mul_le_mul_l(40n, items(x, y, u, Dr.many(d)), items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), coalsum_down(set_out(e, z, rest), Dr.many(d), x, y, u, s))), facts_warm(e, 1n+f, z, Con{8n, rest}, facts))

def coal_jam_coal(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def coal_jam_ci(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Drawing(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_coal(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(rest, 8n)):
  draw_jams(e, 40n, 1237n, e_ac(e), e_hc(e), Nat.add(coal_x(z), works(z)), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z)), z_coal(z), Strip{load, low, nap, d}, Or.tally(Con{8n, rest}, 8n), Or.tally(rest, 8n), A.add_le_add_r(coal_x(z), coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z), A.add_le_add_r(Nat.mul(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), Nat.mul(40n, items(x, y, u, Dr.many(d))), lefts(z), A.mul_le_mul_l(40n, items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z)))), items(x, y, u, Dr.many(d)), coalsum_up(set_out(e, z, rest), Dr.many(d), x, y, u, s)))), n, gear_fits_c(e, gear), roof_five(n, Dr.rear(d), (%mn : T.Le(Dr.rear(d), Dr.roof(_, 12n, 5n))
    top)), A.le_trans(Nat.mul(40n, Nat.add(31n, n)), Nat.mul(40n, items(x, y, u, Dr.many(d))), Nat.add(coal_x(Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z)), A.mul_le_mul_l(40n, Nat.add(31n, n), items(x, y, u, Dr.many(d)), T.lin(T.Claim{T.Plus{T.K{31n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{3n}}], [n, x, y, u, Dr.many(d)], (is_same(Dr.many(d), 1n+n, mn), (ax, (ay, (au, Unit{})))), {==})), more_yet(Nat.mul(40n, items(x, y, u, Dr.many(d))), lefts(z), works(z))), lw, facts_ci(e, 1n+f, z, Con{8n, rest}, facts))

def coal_jam_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Ord(f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_8(f, z, rest, Strip{load, low, nap, d}, facts_ord(e, 1n+f, z, Con{8n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def coal_jam(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Facts(e, f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (coal_jam_a(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (coal_jam_b(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (coal_jam_c(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (coal_jam_stall(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (coal_jam_warm(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (coal_jam_coal(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (facts_sand(e, 1n+f, z, Con{8n, rest}, facts), (facts_out(e, 1n+f, z, Con{8n, rest}, facts), (facts_side(e, 1n+f, z, Con{8n, rest}, facts), (coal_jam_ci(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (facts_si(e, 1n+f, z, Con{8n, rest}, facts), (facts_o6(e, 1n+f, z, Con{8n, rest}, facts), (facts_o10(e, 1n+f, z, Con{8n, rest}, facts), (facts_ta(e, 1n+f, z, Con{8n, rest}, facts), (facts_tb(e, 1n+f, z, Con{8n, rest}, facts), (facts_tc(e, 1n+f, z, Con{8n, rest}, facts), (facts_kept(e, 1n+f, z, Con{8n, rest}, facts), coal_jam_ord(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au))))))))))))))))))

def sand_go_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> PotOk(e_t(e), e_pa(e), z_a(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)), (sandsum_a(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_go_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> PotOk(e_t(e), e_pb(e), z_b(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)), (sandsum_b(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_go_c(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> PotOk(e_t(e), e_pc(e), z_c(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (potok_coal(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)), (sandsum_c(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)), potok_shift(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_go_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Stall(seens(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), A.le_refl(coal_x(z)), A.add_le_add_r(Nat.mul(20n, items(x, y, u, Dr.many(d))), Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), lefts(z), A.mul_le_mul_l(20n, items(x, y, u, Dr.many(d)), items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), sandsum_down(set_out(e, z, rest), Dr.many(d), x, y, u, s))), facts_stall(e, 1n+f, z, Con{9n, rest}, facts))

def sand_go_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def sand_go_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(rest, 9n)):
  draw_seen(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z)), z_sand(z), Strip{load, low, nap, d}, Or.tally(Con{9n, rest}, 9n), Or.tally(rest, 9n), A.add_le_add_r(sand_x(z), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z), A.add_le_add_r(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), Nat.mul(20n, items(x, y, u, Dr.many(d))), lefts(z), A.mul_le_mul_l(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), items(x, y, u, Dr.many(d)), sandsum_up(set_out(e, z, rest), Dr.many(d), x, y, u, s)))), far, lw, facts_si(e, 1n+f, z, Con{9n, rest}, facts))

def sand_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Ord(f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_9(f, z, rest, Strip{load, low, nap, d}, facts_ord(e, 1n+f, z, Con{9n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def sand_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +far: T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z)))))) -> Facts(e, f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (sand_go_a(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (sand_go_b(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (sand_go_c(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (sand_go_stall(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (facts_warm(e, 1n+f, z, Con{9n, rest}, facts), (facts_coal(e, 1n+f, z, Con{9n, rest}, facts), (sand_go_sand(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (facts_out(e, 1n+f, z, Con{9n, rest}, facts), (facts_side(e, 1n+f, z, Con{9n, rest}, facts), (facts_ci(e, 1n+f, z, Con{9n, rest}, facts), (sand_go_si(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far), (facts_o6(e, 1n+f, z, Con{9n, rest}, facts), (facts_o10(e, 1n+f, z, Con{9n, rest}, facts), (facts_ta(e, 1n+f, z, Con{9n, rest}, facts), (facts_tb(e, 1n+f, z, Con{9n, rest}, facts), (facts_tc(e, 1n+f, z, Con{9n, rest}, facts), (facts_kept(e, 1n+f, z, Con{9n, rest}, facts), sand_go_ord(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far))))))))))))))))))

def sand_jam_a(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> PotOk(e_t(e), e_pa(e), z_a(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)), (sandsum_a(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)), potok_shift(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_jam_b(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> PotOk(e_t(e), e_pb(e), z_b(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)), (sandsum_b(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)), potok_shift(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_jam_c(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> PotOk(e_t(e), e_pc(e), z_c(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (potok_coal(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)), (sandsum_c(set_out(e, z, rest), Dr.many(d), x, y, u, s), (potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)), potok_shift(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)))))

def sand_jam_stall(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Stall(seens(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  stall_on(seens(z), works(z), coal_x(z), sand_x(z), coal_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), A.le_refl(coal_x(z)), A.add_le_add_r(Nat.mul(20n, items(x, y, u, Dr.many(d))), Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), lefts(z), A.mul_le_mul_l(20n, items(x, y, u, Dr.many(d)), items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), sandsum_down(set_out(e, z, rest), Dr.many(d), x, y, u, s))), facts_stall(e, 1n+f, z, Con{9n, rest}, facts))

def sand_jam_sand(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def sand_jam_si(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Drawing(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)})), z_sand(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), Or.tally(rest, 9n)):
  draw_jams(e, 20n, 697n, e_as_(e), e_hs(e), Nat.add(sand_x(z), works(z)), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z)), z_sand(z), Strip{load, low, nap, d}, Or.tally(Con{9n, rest}, 9n), Or.tally(rest, 9n), A.add_le_add_r(sand_x(z), sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z), A.add_le_add_r(Nat.mul(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), Nat.mul(20n, items(x, y, u, Dr.many(d))), lefts(z), A.mul_le_mul_l(20n, items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z)))), items(x, y, u, Dr.many(d)), sandsum_up(set_out(e, z, rest), Dr.many(d), x, y, u, s)))), n, gear_fits_s(e, gear), roof_five(n, Dr.rear(d), (%mn : T.Le(Dr.rear(d), Dr.roof(_, 12n, 5n))
    top)), A.le_trans(Nat.mul(20n, Nat.add(31n, n)), Nat.mul(20n, items(x, y, u, Dr.many(d))), Nat.add(sand_x(Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}), works(z)), A.mul_le_mul_l(20n, Nat.add(31n, n), items(x, y, u, Dr.many(d)), T.lin(T.Claim{T.Plus{T.K{31n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.K{10n}, T.V{2n}}, T.Claim{T.K{10n}, T.V{3n}}], [n, x, y, u, Dr.many(d)], (is_same(Dr.many(d), 1n+n, mn), (ax, (ay, (au, Unit{})))), {==})), more_yet(Nat.mul(20n, items(x, y, u, Dr.many(d))), lefts(z), works(z))), lw, facts_si(e, 1n+f, z, Con{9n, rest}, facts))

def sand_jam_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Ord(f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_9(f, z, rest, Strip{load, low, nap, d}, facts_ord(e, 1n+f, z, Con{9n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def sand_jam(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +gear: Gear(e), +n: Nat, +mn: {Dr.many(d) == 1n+n : Nat}, +ax: T.Le(10n, x), +ay: T.Le(10n, y), +au: T.Le(10n, u)) -> Facts(e, f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (sand_jam_a(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (sand_jam_b(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (sand_jam_c(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (sand_jam_stall(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (facts_warm(e, 1n+f, z, Con{9n, rest}, facts), (facts_coal(e, 1n+f, z, Con{9n, rest}, facts), (sand_jam_sand(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (facts_out(e, 1n+f, z, Con{9n, rest}, facts), (facts_side(e, 1n+f, z, Con{9n, rest}, facts), (facts_ci(e, 1n+f, z, Con{9n, rest}, facts), (sand_jam_si(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au), (facts_o6(e, 1n+f, z, Con{9n, rest}, facts), (facts_o10(e, 1n+f, z, Con{9n, rest}, facts), (facts_ta(e, 1n+f, z, Con{9n, rest}, facts), (facts_tb(e, 1n+f, z, Con{9n, rest}, facts), (facts_tc(e, 1n+f, z, Con{9n, rest}, facts), (facts_kept(e, 1n+f, z, Con{9n, rest}, facts), sand_jam_ord(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au))))))))))))))))))

def out_sale(+h: Here, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{board(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h))), z_done(h_z(h)), h_rest(h), sd, False{}, False{}}

def out_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 6n, Some{13n}, Game.North{}, M.Silicon{}}

# What the outlet's belt handed to the outside is sold.
def OutSold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +sd => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => M.Both({w == out_sale(h, sd, g1, g2, g7) : B.Work}, {Nat.add(sd, n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat})>>>>

def out_gone(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{13n}, B.part_at(plan(h_e(h)), Some{13n}), Game.North{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}))) -> OutSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_sale(h, sd, g1, g2, g7))):
  match i:
    case Inl{e}:
      %e : OutSold(h, n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), out_sale(h, sd, g1, g2, g7)))
      (1n+sd, (g1, (g2, (g7, ({==}, (%A.add_succ(sd, n) : {_ == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}
        q))))))
    case Inr{e}:
      Empty.absurd(OutSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), out_sale(h, sd, g1, g2, g7))), e)

def out_flip(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, f: Turned(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds), i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{13n}, B.part_at(plan(h_e(h)), Some{13n}), Game.North{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{})), end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_sale(h, sd, g1, g2, g7), ds)) : B.Work}) -> OutSold(h, n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_sale(h, sd, g1, g2, g7), ds)), end) : OutSold(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, board(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), j1, j2, j7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h))), eq) : OutSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(out_sale(h, sd, g1, g2, g7), _)))
  out_gone(h, n, sd, j1, j2, j7, q, d, i)

def out_landed(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_out(h_z(h))))) : Nat}, +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.outs(3n, plan(h_e(h)), Some{13n}, B.part_at(plan(h_e(h)), Some{13n}), Game.North{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}), out_sale(h, sd, g1, g2, g7), v)) -> OutSold(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  out_flip(h, n, sd, g1, g2, g7, q, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, end)

def out_doors(+h: Here, +n: Nat, +w: B.Work, i: OutSold(h, n, w)) -> Mo.Valves(Dr.parts_of(out_site(h)), B.cells_of(w)):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq, u) = i4
  %Equal.sym(B.Work, w, out_sale(h, sd, g1, g2, g7), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))

def out_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: OutSold(h, 1n+n, w), l: Dr.Passes(out_site(h), w, v)) -> OutSold(h, n, v):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq, q) = i4
  out_landed(h, n, sd, g1, g2, g7, q, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.outs(3n, plan(h_e(h)), Some{13n}, B.part_at(plan(h_e(h)), Some{13n}), Game.North{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}), _, v)
      l))

def out_low(+e: Env, +load: M.Load, +low: U32, +d: Dr.Due, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +al: Dr.Alive(d), x: St.OneOf({Dr.many(d) == 0n : Nat}, T.Le(1n, Dr.many(d)))) ->
    St.OneOf(M.Both(T.Le(1n, Dr.many(d)), T.Le(1n, Dr.rear(d))), M.Both({Dr.many(d) == 0n : Nat}, {low == M.one() : U32})):
  match x:
    case Inl{+y}:
      Inr{(y, (%Equal.sym(U32, low, Dr.lowest(load), lw) : {_ == M.one() : U32}
        %Equal.sym(M.Load, load, M.Empty{}, bare_row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load, row, y)) : {Dr.lowest(_) == M.one() : U32}
        {==}))}
    case Inr{+y}:
      Inl{(y, alive_far(e_o(e), e_v(e), 5n, M.Silicon{}, d, load, row, {==}, al, y))}

def out_go_out(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Lane(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), Inr{nz}))

def out_go_o6(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Outlet(e, 2n, z_out(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), z_v6(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), z_l6(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), Nat.mul(36n, Nat.add(p_made(z_a(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})))), Nat.add(Nat.add(p_left(z_a(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})), p_left(z_b(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}))), Nat.add(M.ones(p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}))), M.ones(p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}))))), Or.tally(rest, 6n)):
  (out_low(e, load, low, d, row, lw, al, none_or(d)), (T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Plus{T.V{1n}, T.Times{2n, T.K{1n}}}}, T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{1n}, T.Times{2n, T.V{5n}}}}, T.Plus{T.V{2n}, T.Times{2n, T.V{3n}}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [Dr.rear(d), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), z_l6(z), Dr.rear(s_due(z_out(z))), M.ones(z_v6(z))], (outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)), (step, (step, Unit{}))), {==}), (phase_no(z_v6(z), z_l6(z), Dr.many(s_due(z_out(z))), Or.tally(Con{6n, rest}, 6n), some, outlet_phase(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts))), outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)))))

def out_go_ta(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Timer(B.fire_of(e_k(e)), p_seen(z_a(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})), p_made(z_a(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})), z_v6(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), Dr.rear(s_due(z_out(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})))):
  timer_yes(B.fire_of(e_k(e)), p_seen(z_a(z)), p_made(z_a(z)), Dr.rear(d))

def out_go_tb(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Timer(B.fire_of(e_k(e)), p_seen(z_b(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})), p_made(z_b(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})), z_v6(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), Dr.rear(s_due(z_out(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})))):
  timer_yes(B.fire_of(e_k(e)), p_seen(z_b(z)), p_made(z_b(z)), Dr.rear(d))

def out_go_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Kept(e_t(e), e_h0(e), works(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), lefts(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), silicon(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)})):
  kept_same(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), silicon(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.V{2n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.Plus{T.V{5n}, T.V{4n}}}], [three(p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z))), Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z), Dr.many(d), sd], (is_same(Nat.add(sd, Dr.many(d)), Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))), q), Unit{}), {==}), facts_kept(e, 1n+f, z, Con{6n, rest}, facts))

def out_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}, rest):
  awake_6(f, z, rest, Strip{load, low, nap, d}, facts_ord(e, 1n+f, z, Con{6n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def out_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_out(z)))), +al: Dr.Alive(d)) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{6n, rest}, facts), (facts_b(e, 1n+f, z, Con{6n, rest}, facts), (facts_c(e, 1n+f, z, Con{6n, rest}, facts), (facts_stall(e, 1n+f, z, Con{6n, rest}, facts), (facts_warm(e, 1n+f, z, Con{6n, rest}, facts), (facts_coal(e, 1n+f, z, Con{6n, rest}, facts), (facts_sand(e, 1n+f, z, Con{6n, rest}, facts), (out_go_out(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (facts_side(e, 1n+f, z, Con{6n, rest}, facts), (facts_ci(e, 1n+f, z, Con{6n, rest}, facts), (facts_si(e, 1n+f, z, Con{6n, rest}, facts), (out_go_o6(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (facts_o10(e, 1n+f, z, Con{6n, rest}, facts), (out_go_ta(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (out_go_tb(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (facts_tc(e, 1n+f, z, Con{6n, rest}, facts), (out_go_kept(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), out_go_ord(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al))))))))))))))))))

def side_sale(+h: Here, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{board(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h))), z_done(h_z(h)), h_rest(h), sd, False{}, False{}}

def side_site(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{plan(h_e(y)), e_k(h_e(y)), 10n, Some{14n}, Game.North{}, M.Silicon{}}

# What the outlet's belt handed to the outside is sold.
def SideSold(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +sd => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => Sigma<&2, &2, B.Sides, +g7 => M.Both({w == side_sale(h, sd, g1, g2, g7) : B.Work}, {Nat.add(sd, n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_side(h_z(h))))) : Nat})>>>>

def side_gone(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_side(h_z(h))))) : Nat}, +d: Mo.Door, i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{14n}, B.part_at(plan(h_e(h)), Some{14n}), Game.North{}, B.From{10n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}))) -> SideSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_sale(h, sd, g1, g2, g7))):
  match i:
    case Inl{e}:
      %e : SideSold(h, n, Mo.land(_, M.Silicon{}, e_k(h_e(h)), side_sale(h, sd, g1, g2, g7)))
      (1n+sd, (g1, (g2, (g7, ({==}, (%A.add_succ(sd, n) : {_ == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_side(h_z(h))))) : Nat}
        q))))))
    case Inr{e}:
      Empty.absurd(SideSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), side_sale(h, sd, g1, g2, g7))), e)

def side_flip(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_side(h_z(h))))) : Nat}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, f: Turned(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds), i: Mo.In(d, Mo.outs(3n, plan(h_e(h)), Some{14n}, B.part_at(plan(h_e(h)), Some{14n}), Game.North{}, B.From{10n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{})), end: {v == Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(side_sale(h, sd, g1, g2, g7), ds)) : B.Work}) -> SideSold(h, n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(side_sale(h, sd, g1, g2, g7), ds)), end) : SideSold(h, n, _)
  %Equal.sym(+List<B.Cell>, ds, board(z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), j1, j2, j7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h))), eq) : SideSold(h, n, Mo.land(d, M.Silicon{}, e_k(h_e(h)), Mo.recell(side_sale(h, sd, g1, g2, g7), _)))
  side_gone(h, n, sd, j1, j2, j7, q, d, i)

def side_landed(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +q: {Nat.add(sd, 1n+n) == Nat.add(z_sold(h_z(h)), Dr.many(s_due(z_side(h_z(h))))) : Nat}, +v: B.Work, l: Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.outs(3n, plan(h_e(h)), Some{14n}, B.part_at(plan(h_e(h)), Some{14n}), Game.North{}, B.From{10n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}), side_sale(h, sd, g1, g2, g7), v)) -> SideSold(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  side_flip(h, n, sd, g1, g2, g7, q, v, ds, d, turned(e_t(h_e(h)), e_l(h_e(h)), z_a(h_z(h)), z_b(h_z(h)), z_c(h_z(h)), g1, g2, g7, z_coal(h_z(h)), z_sand(h_z(h)), z_out(h_z(h)), z_side(h_z(h)), z_n11(h_z(h)), z_n12(h_z(h)), ds, fl), i, end)

def side_doors(+h: Here, +n: Nat, +w: B.Work, i: SideSold(h, n, w)) -> Mo.Valves(Dr.parts_of(side_site(h)), B.cells_of(w)):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq, u) = i4
  %Equal.sym(B.Work, w, side_sale(h, sd, g1, g2, g7), eq) : Mo.Valves(plan(h_e(h)), B.cells_of(_))
  (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))))))))))

def side_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: SideSold(h, 1n+n, w), l: Dr.Passes(side_site(h), w, v)) -> SideSold(h, n, v):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq, q) = i4
  side_landed(h, n, sd, g1, g2, g7, q, v,
    (%eq : Mo.Landing(plan(h_e(h)), e_k(h_e(h)), M.Silicon{}, Mo.outs(3n, plan(h_e(h)), Some{14n}, B.part_at(plan(h_e(h)), Some{14n}), Game.North{}, B.From{10n, True{}, False{}, False{}, False{}, False{}}, M.Silicon{}), _, v)
      l))

def side_low(+e: Env, +load: M.Load, +low: U32, +d: Dr.Due, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +al: Dr.Alive(d), x: St.OneOf({Dr.many(d) == 0n : Nat}, T.Le(1n, Dr.many(d)))) ->
    St.OneOf(M.Both(T.Le(1n, Dr.many(d)), T.Le(1n, Dr.rear(d))), M.Both({Dr.many(d) == 0n : Nat}, {low == M.one() : U32})):
  match x:
    case Inl{+y}:
      Inr{(y, (%Equal.sym(U32, low, Dr.lowest(load), lw) : {_ == M.one() : U32}
        %Equal.sym(M.Load, load, M.Empty{}, bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load, row, y)) : {Dr.lowest(_) == M.one() : U32}
        {==}))}
    case Inr{+y}:
      Inl{(y, alive_far(e_o(e), e_u(e), 12n, M.Silicon{}, d, load, row, {==}, al, y))}

def side_go_side(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_side(z)))), +al: Dr.Alive(d)) -> Lane(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})):
  (row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n), top), Inr{nz}))

def side_go_o10(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_side(z)))), +al: Dr.Alive(d)) -> Outlet(e, 1n, z_side(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), z_v10(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), z_l10(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), Nat.mul(34n, p_made(z_c(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}))), Nat.add(p_left(z_c(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})), M.ones(p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})))), Or.tally(rest, 10n)):
  (side_low(e, load, low, d, row, lw, al, none_or(d)), (T.lin(T.Claim{T.Plus{T.Times{1n, T.V{0n}}, T.Plus{T.V{1n}, T.Times{1n, T.K{1n}}}}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, [T.Claim{T.Plus{T.Times{1n, T.V{4n}}, T.Plus{T.V{1n}, T.Times{1n, T.V{5n}}}}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{4n}}], [Dr.rear(d), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), z_l10(z), Dr.rear(s_due(z_side(z))), M.ones(z_v10(z))], (outlet_pot(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)), (step, Unit{})), {==}), (phase_no(z_v10(z), z_l10(z), Dr.many(s_due(z_side(z))), Or.tally(Con{10n, rest}, 10n), some, outlet_phase(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts))), outlet_lag(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)))))

def side_go_tc(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_side(z)))), +al: Dr.Alive(d)) -> Timer(B.fire_of(e_k(e)), p_seen(z_c(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})), p_made(z_c(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})), z_v10(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), Dr.rear(s_due(z_side(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})))):
  timer_yes(B.fire_of(e_k(e)), p_seen(z_c(z)), p_made(z_c(z)), Dr.rear(d))

def side_go_kept(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_side(z)))), +al: Dr.Alive(d)) -> Kept(e_t(e), e_h0(e), works(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), lefts(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), silicon(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)})):
  kept_same(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), silicon(Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{3n}, T.V{2n}}, T.Plus{T.V{5n}, T.V{4n}}}], [three(p_made(z_a(z)), p_made(z_b(z)), p_made(z_c(z))), Dr.many(s_due(z_out(z))), Dr.many(s_due(z_side(z))), z_sold(z), Dr.many(d), sd], (is_same(Nat.add(sd, Dr.many(d)), Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))), q), Unit{}), {==}), facts_kept(e, 1n+f, z, Con{10n, rest}, facts))

def side_go_ord(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_side(z)))), +al: Dr.Alive(d)) -> Ord(f, Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}, rest):
  awake_10(f, z, rest, Strip{load, low, nap, d}, facts_ord(e, 1n+f, z, Con{10n, rest}, facts), (%Equal.sym(Nat, nap, 0n, nz) : T.Le(nods(_), 0n)
    {==}))

def side_go(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +q: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), +step: T.Le(1n+Dr.rear(d), Dr.rear(s_due(z_side(z)))), +al: Dr.Alive(d)) -> Facts(e, f, Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}, rest):
  (facts_a(e, 1n+f, z, Con{10n, rest}, facts), (facts_b(e, 1n+f, z, Con{10n, rest}, facts), (facts_c(e, 1n+f, z, Con{10n, rest}, facts), (facts_stall(e, 1n+f, z, Con{10n, rest}, facts), (facts_warm(e, 1n+f, z, Con{10n, rest}, facts), (facts_coal(e, 1n+f, z, Con{10n, rest}, facts), (facts_sand(e, 1n+f, z, Con{10n, rest}, facts), (facts_out(e, 1n+f, z, Con{10n, rest}, facts), (side_go_side(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (facts_ci(e, 1n+f, z, Con{10n, rest}, facts), (facts_si(e, 1n+f, z, Con{10n, rest}, facts), (facts_o6(e, 1n+f, z, Con{10n, rest}, facts), (side_go_o10(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (facts_ta(e, 1n+f, z, Con{10n, rest}, facts), (facts_tb(e, 1n+f, z, Con{10n, rest}, facts), (side_go_tc(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), (side_go_kept(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al), side_go_ord(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, q, row, lw, nz, top, some, step, al))))))))))))))))))


# ---- Visits to the smelters ----

def going_no(b: Bool, +h: {B.going(B.or_front(B.Stay{}, b, Game.North{})) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      h

# An empty belt would take the silicon.
def a_refused(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +same: {s == z_out(h_z(h)) : Strip}, +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +dry: Ov.Stuck(a_oven(h), out_work(h, s, woke, g1, g2, g7)), low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), M.Both({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32}))) -> T.Le(1n, Dr.rear(s_due(z_out(h_z(h))))):
  match low:
    case Inl{x}:
      (m, r) = x
      r
    case Inr{+x}:
      +none = {M.fst({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32}, x) : {Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}}
      +one = {M.snd({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32}, x) : {s_low(z_out(h_z(h))) == M.one() : U32}}
      +bare = {bare_row(e_o(h_e(h)), e_v(h_e(h)), 5n, M.Silicon{}, s_due(z_out(h_z(h))), s_load(z_out(h_z(h))), lane_row(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h)), la), none) : {s_load(z_out(h_z(h))) == M.Empty{} : M.Load}}
      +no = {Lu.not_one(B.Way{6n, Game.North{}}, near(e_l(h_e(h)), 0n, base_a()), plan(h_e(h)), B.cells_of(out_work(h, s, woke, g1, g2, g7)), B.plain(0n), M.Silicon{},
        Lu.in_order(B.Way{6n, Game.North{}}, B.row_at(B.orders_of(e_l(h_e(h))), 0n), base_a(), Inr{Inr{Inr{Inl{{==}}}}}), dry) : {B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) == False{} : Bool}}
      +no1 = {(%same : {B.taken(B.belt_in(Bool.and(M.open(s_low(_), False{}), True{}), s_load(_), M.Silicon{}, M.entry(False{}), s_low(_))) == False{} : Bool}
        no) : {B.taken(B.belt_in(Bool.and(M.open(s_low(z_out(h_z(h))), False{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(False{}), s_low(z_out(h_z(h))))) == False{} : Bool}}
      +no2 = {(%one : {B.taken(B.belt_in(Bool.and(M.open(_, False{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(False{}), _)) == False{} : Bool}
        no1) : {B.taken(B.belt_in(Bool.and(M.open(M.one(), False{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(False{}), M.one())) == False{} : Bool}}
      Empty.absurd(T.Le(1n, Dr.rear(s_due(z_out(h_z(h))))), A.true_false((%bare : {B.taken(B.belt_in(Bool.and(M.open(M.one(), False{}), True{}), _, M.Silicon{}, M.entry(False{}), M.one())) == False{} : Bool}
        no2)))

def a_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), M.Both({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32})), dry: St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), out_work(h, s, woke, g1, g2, g7)))) -> St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))):
  match n dry:
    case 0n Inl{x}:
      Empty.absurd(St.OneOf(T.Le(1n, 0n), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), A.false_true(x))
    case 0n Inr{+x}:
      Inr{a_refused(h, s, woke, g1, g2, g7, M.fst({s == z_out(h_z(h)) : Strip}, {woke == False{} : Bool}, gr), la, x, low)}
    case 1n++m x:
      Inl{A.zero_le(m)}

def a_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), M.Both({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32})), +fire: Bool, +m: Nat,
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(h), out_work(h, s, woke, g1, g2, g7)))))) -> St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))))):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{a_held(h, n, s, woke, g1, g2, g7, gr, la, low, y)}}

def a_closes(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(e), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), n, lf, did, fin, a, s, m, q), i: OutWent(set_out(e, z, rest), n, w), +wait: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(set_out(e, z, rest)), w))))) -> Holds(e, f, B.settle(0n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+st, i1) = i
  (+woke, i2) = i1
  (+g1, i3) = i2
  (+g2, i4) = i3
  (+g7, x0) = i4
  +x = x0
  +ew = {outat_is(set_out(e, z, rest), n, w, st, woke, g1, g2, g7, x) : {w == out_work(set_out(e, z, rest), st, woke, g1, g2, g7) : B.Work}}
  +gr = {outat_grew(set_out(e, z, rest), n, w, st, woke, g1, g2, g7, x) : OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke)}
  +wait1 = {(%ew : St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(set_out(e, z, rest)), _))))
    wait) : St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(a_oven(set_out(e, z, rest)), out_work(set_out(e, z, rest), st, woke, g1, g2, g7)))))}
  %Equal.sym(B.Work, w, out_work(set_out(e, z, rest), st, woke, g1, g2, g7), ew) : Holds(e, f, B.settle(0n, B.Moved{B.Smelt{a, s, m, q, turn}, _}))
  (Z{Pot{a, s, m, q, turn, lf, True{}, did}, z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{0n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}, (M.wake(woke, 6n, rest), ({==}, (gear, a_facts(e, f, z, rest, n, lf, did, fin, a, s, m, q, turn, st, woke, g1, g2, g7, gear, facts, b, gr,
    a_wait(set_out(e, z, rest), n, st, woke, g1, g2, g7, gr, facts_out(e, 1n+f, z, Con{0n, rest}, facts), outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{0n, rest}, 6n), facts_o6(e, 1n+f, z, Con{0n, rest}, facts)), B.fire_of(e_k(e)), m, wait1))))))

def a_opens(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x: ADone(set_out(e, z, rest), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), B.fire_of(e_k(e)), B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Holds(e, f, B.settle(0n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  a_closes(e, f, z, rest, gear, facts, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def a_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest}), r: B.Moved, x: ADone(set_out(e, z, rest), z_a(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle(0n, r)):
  match r x:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} y:
      a_opens(e, f, z, rest, gear, facts, a, s, m, q, turn, w, y)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Belt{q0, q1, q2}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(0n, B.Moved{B.Still{}, w})), y)

def a_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft(e_t(h_e(h)), p_left(p), p_prog(p)), +w: B.Work, +i: OutWent(h, 0n, w)) ->
    ADone(h, p, ready, fire, B.dump(fire, Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(a_oven(h)), Ov.tick_of(a_oven(h)), Ov.me_of(a_oven(h)), Ov.near_of(a_oven(h)), w))):
  match p:
    case Pot{+x, +y, +k, +g, +u, +l, +sn, +dd}:
      a_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def a_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(0n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))) == B.visit(List.get(&2, B.Cell, cells(z), 0n), List.get(&2, B.Part, plan(e), 0n), plan(e), e_k(e), 0n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def a_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{0n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 0n), List.get(&2, B.Part, plan(e), 0n), plan(e), e_k(e), 0n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %a_seen(e, f, z, rest) : Holds(e, f, _)
  a_ends(e, f, z, rest, gear, facts, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), p_coal(z_a(z)), p_sand(z_a(z)), p_made(z_a(z)), p_prog(z_a(z)), p_turn(z_a(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 0n, near(e_l(e), 0n, base_a()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})),
    a_fires(set_out(e, z, rest), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_a(z)), 10n)), B.fire_of(e_k(e)), z_a(z),
      potok_craft(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{0n, rest}, facts)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}},
      (z_out(z), (False{}, (z_f1(z), (z_f2(z), (z_f7(z), ({==}, (gear_wide(e, gear), (facts_out(e, 1n+f, z, Con{0n, rest}, facts), ({==}, {==})))))))))))

# An empty belt would take the silicon.
def b_refused(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +same: {s == z_out(h_z(h)) : Strip}, +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +dry: Ov.Stuck(b_oven(h), out_work(h, s, woke, g1, g2, g7)), low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), M.Both({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32}))) -> T.Le(1n, Dr.rear(s_due(z_out(h_z(h))))):
  match low:
    case Inl{x}:
      (m, r) = x
      r
    case Inr{+x}:
      +none = {M.fst({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32}, x) : {Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}}
      +one = {M.snd({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32}, x) : {s_low(z_out(h_z(h))) == M.one() : U32}}
      +bare = {bare_row(e_o(h_e(h)), e_v(h_e(h)), 5n, M.Silicon{}, s_due(z_out(h_z(h))), s_load(z_out(h_z(h))), lane_row(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h)), la), none) : {s_load(z_out(h_z(h))) == M.Empty{} : M.Load}}
      +no = {Lu.not_one(B.Way{6n, Game.West{}}, near(e_l(h_e(h)), 4n, base_b()), plan(h_e(h)), B.cells_of(out_work(h, s, woke, g1, g2, g7)), B.plain(4n), M.Silicon{},
        Lu.in_order(B.Way{6n, Game.West{}}, B.row_at(B.orders_of(e_l(h_e(h))), 4n), base_b(), Inr{Inr{Inr{Inr{Inl{{==}}}}}}), dry) : {B.taken(B.belt_in(Bool.and(M.open(s_low(s), True{}), True{}), s_load(s), M.Silicon{}, M.entry(True{}), s_low(s))) == False{} : Bool}}
      +no1 = {(%same : {B.taken(B.belt_in(Bool.and(M.open(s_low(_), True{}), True{}), s_load(_), M.Silicon{}, M.entry(True{}), s_low(_))) == False{} : Bool}
        no) : {B.taken(B.belt_in(Bool.and(M.open(s_low(z_out(h_z(h))), True{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(True{}), s_low(z_out(h_z(h))))) == False{} : Bool}}
      +no2 = {(%one : {B.taken(B.belt_in(Bool.and(M.open(_, True{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(True{}), _)) == False{} : Bool}
        no1) : {B.taken(B.belt_in(Bool.and(M.open(M.one(), True{}), True{}), s_load(z_out(h_z(h))), M.Silicon{}, M.entry(True{}), M.one())) == False{} : Bool}}
      Empty.absurd(T.Le(1n, Dr.rear(s_due(z_out(h_z(h))))), A.true_false((%bare : {B.taken(B.belt_in(Bool.and(M.open(M.one(), True{}), True{}), _, M.Silicon{}, M.entry(True{}), M.one())) == False{} : Bool}
        no2)))

def b_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), M.Both({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32})), dry: St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), out_work(h, s, woke, g1, g2, g7)))) -> St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))):
  match n dry:
    case 0n Inl{x}:
      Empty.absurd(St.OneOf(T.Le(1n, 0n), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), A.false_true(x))
    case 0n Inr{+x}:
      Inr{b_refused(h, s, woke, g1, g2, g7, M.fst({s == z_out(h_z(h)) : Strip}, {woke == False{} : Bool}, gr), la, x, low)}
    case 1n++m x:
      Inl{A.zero_le(m)}

def b_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: OutGrew(e_o(h_e(h)), e_v(h_e(h)), n, z_out(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_v(h_e(h)), 5n, 12n, M.Silicon{}, z_out(h_z(h))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_out(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))), M.Both({Dr.many(s_due(z_out(h_z(h)))) == 0n : Nat}, {s_low(z_out(h_z(h))) == M.one() : U32})), +fire: Bool, +m: Nat,
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(h), out_work(h, s, woke, g1, g2, g7)))))) -> St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_out(h_z(h)))))))):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{b_held(h, n, s, woke, g1, g2, g7, gr, la, low, y)}}

def b_closes(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(e), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), n, lf, did, fin, a, s, m, q), i: OutWent(set_out(e, z, rest), n, w), +wait: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(set_out(e, z, rest)), w))))) -> Holds(e, f, B.settle(4n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+st, i1) = i
  (+woke, i2) = i1
  (+g1, i3) = i2
  (+g2, i4) = i3
  (+g7, x0) = i4
  +x = x0
  +ew = {outat_is(set_out(e, z, rest), n, w, st, woke, g1, g2, g7, x) : {w == out_work(set_out(e, z, rest), st, woke, g1, g2, g7) : B.Work}}
  +gr = {outat_grew(set_out(e, z, rest), n, w, st, woke, g1, g2, g7, x) : OutGrew(e_o(e), e_v(e), n, z_out(z), st, woke)}
  +wait1 = {(%ew : St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(set_out(e, z, rest)), _))))
    wait) : St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(b_oven(set_out(e, z, rest)), out_work(set_out(e, z, rest), st, woke, g1, g2, g7)))))}
  %Equal.sym(B.Work, w, out_work(set_out(e, z, rest), st, woke, g1, g2, g7), ew) : Holds(e, f, B.settle(4n, B.Moved{B.Smelt{a, s, m, q, turn}, _}))
  (Z{z_a(z), Pot{a, s, m, q, turn, lf, True{}, did}, z_c(z), g1, g2, g7, z_coal(z), z_sand(z), st, z_side(z), z_n11(z), z_n12(z), Con{4n, z_done(z)}, z_sold(z), gets(n, z_v6(z)), lays(n, z_l6(z)), z_v10(z), z_l10(z)}, (M.wake(woke, 6n, rest), ({==}, (gear, b_facts(e, f, z, rest, n, lf, did, fin, a, s, m, q, turn, st, woke, g1, g2, g7, gear, facts, b, gr,
    b_wait(set_out(e, z, rest), n, st, woke, g1, g2, g7, gr, facts_out(e, 1n+f, z, Con{4n, rest}, facts), outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{4n, rest}, 6n), facts_o6(e, 1n+f, z, Con{4n, rest}, facts)), B.fire_of(e_k(e)), m, wait1))))))

def b_opens(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x: BDone(set_out(e, z, rest), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), B.fire_of(e_k(e)), B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Holds(e, f, B.settle(4n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  b_closes(e, f, z, rest, gear, facts, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def b_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest}), r: B.Moved, x: BDone(set_out(e, z, rest), z_b(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle(4n, r)):
  match r x:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} y:
      b_opens(e, f, z, rest, gear, facts, a, s, m, q, turn, w, y)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Belt{q0, q1, q2}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(4n, B.Moved{B.Still{}, w})), y)

def b_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft(e_t(h_e(h)), p_left(p), p_prog(p)), +w: B.Work, +i: OutWent(h, 0n, w)) ->
    BDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(b_oven(h)), Ov.tick_of(b_oven(h)), Ov.me_of(b_oven(h)), Ov.near_of(b_oven(h)), w))):
  match p:
    case Pot{+x, +y, +k, +g, +u, +l, +sn, +dd}:
      b_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def b_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(4n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 4n, near(e_l(e), 4n, base_b()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), p_coal(z_b(z)), p_sand(z_b(z)), p_made(z_b(z)), p_prog(z_b(z)), p_turn(z_b(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 4n, near(e_l(e), 4n, base_b()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))) == B.visit(List.get(&2, B.Cell, cells(z), 4n), List.get(&2, B.Part, plan(e), 4n), plan(e), e_k(e), 4n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def b_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{4n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 4n), List.get(&2, B.Part, plan(e), 4n), plan(e), e_k(e), 4n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %b_seen(e, f, z, rest) : Holds(e, f, _)
  b_ends(e, f, z, rest, gear, facts, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 4n, near(e_l(e), 4n, base_b()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), p_coal(z_b(z)), p_sand(z_b(z)), p_made(z_b(z)), p_prog(z_b(z)), p_turn(z_b(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 4n, near(e_l(e), 4n, base_b()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})),
    b_fires(set_out(e, z, rest), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_b(z)), 10n)), B.fire_of(e_k(e)), z_b(z),
      potok_craft(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{4n, rest}, facts)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}},
      (z_out(z), (False{}, (z_f1(z), (z_f2(z), (z_f7(z), ({==}, (gear_wide(e, gear), (facts_out(e, 1n+f, z, Con{4n, rest}, facts), ({==}, {==})))))))))))

# An empty belt would take the silicon.
def c_refused(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +same: {s == z_side(h_z(h)) : Strip}, +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +dry: Ov.Stuck(c_oven(h), side_work(h, s, woke, g1, g2, g7)), low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_side(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_side(h_z(h)))))), M.Both({Dr.many(s_due(z_side(h_z(h)))) == 0n : Nat}, {s_low(z_side(h_z(h))) == M.one() : U32}))) -> T.Le(1n, Dr.rear(s_due(z_side(h_z(h))))):
  match low:
    case Inl{x}:
      (m, r) = x
      r
    case Inr{+x}:
      +none = {M.fst({Dr.many(s_due(z_side(h_z(h)))) == 0n : Nat}, {s_low(z_side(h_z(h))) == M.one() : U32}, x) : {Dr.many(s_due(z_side(h_z(h)))) == 0n : Nat}}
      +one = {M.snd({Dr.many(s_due(z_side(h_z(h)))) == 0n : Nat}, {s_low(z_side(h_z(h))) == M.one() : U32}, x) : {s_low(z_side(h_z(h))) == M.one() : U32}}
      +bare = {bare_row(e_o(h_e(h)), e_u(h_e(h)), 12n, M.Silicon{}, s_due(z_side(h_z(h))), s_load(z_side(h_z(h))), lane_row(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h)), la), none) : {s_load(z_side(h_z(h))) == M.Empty{} : M.Load}}
      +no = {going_no(B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))), Lu.not_one(B.Way{7n, Game.North{}}, near(e_l(h_e(h)), 3n, base_c()), plan(h_e(h)), B.cells_of(side_work(h, s, woke, g1, g2, g7)), B.plain(3n), M.Silicon{},
        Lu.in_order(B.Way{7n, Game.North{}}, B.row_at(B.orders_of(e_l(h_e(h))), 3n), base_c(), Inr{Inr{Inl{{==}}}}), dry)) : {B.taken(B.belt_in(Bool.and(M.open(s_low(s), False{}), True{}), s_load(s), M.Silicon{}, M.entry(False{}), s_low(s))) == False{} : Bool}}
      +no1 = {(%same : {B.taken(B.belt_in(Bool.and(M.open(s_low(_), False{}), True{}), s_load(_), M.Silicon{}, M.entry(False{}), s_low(_))) == False{} : Bool}
        no) : {B.taken(B.belt_in(Bool.and(M.open(s_low(z_side(h_z(h))), False{}), True{}), s_load(z_side(h_z(h))), M.Silicon{}, M.entry(False{}), s_low(z_side(h_z(h))))) == False{} : Bool}}
      +no2 = {(%one : {B.taken(B.belt_in(Bool.and(M.open(_, False{}), True{}), s_load(z_side(h_z(h))), M.Silicon{}, M.entry(False{}), _)) == False{} : Bool}
        no1) : {B.taken(B.belt_in(Bool.and(M.open(M.one(), False{}), True{}), s_load(z_side(h_z(h))), M.Silicon{}, M.entry(False{}), M.one())) == False{} : Bool}}
      Empty.absurd(T.Le(1n, Dr.rear(s_due(z_side(h_z(h))))), A.true_false((%bare : {B.taken(B.belt_in(Bool.and(M.open(M.one(), False{}), True{}), _, M.Silicon{}, M.entry(False{}), M.one())) == False{} : Bool}
        no2)))

def c_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_side(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_side(h_z(h)))))), M.Both({Dr.many(s_due(z_side(h_z(h)))) == 0n : Nat}, {s_low(z_side(h_z(h))) == M.one() : U32})), dry: St.OneOf(T.Le(1n, n), Ov.Stuck(c_oven(h), side_work(h, s, woke, g1, g2, g7)))) -> St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(h_z(h)))))):
  match n dry:
    case 0n Inl{x}:
      Empty.absurd(St.OneOf(T.Le(1n, 0n), T.Le(1n, Dr.rear(s_due(z_side(h_z(h)))))), A.false_true(x))
    case 0n Inr{+x}:
      Inr{c_refused(h, s, woke, g1, g2, g7, M.fst({s == z_side(h_z(h)) : Strip}, {woke == False{} : Bool}, gr), la, x, low)}
    case 1n++m x:
      Inl{A.zero_le(m)}

def c_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: SideGrew(e_o(h_e(h)), e_u(h_e(h)), n, z_side(h_z(h)), s, woke), +la: Lane(e_o(h_e(h)), e_u(h_e(h)), 12n, 28n, M.Silicon{}, z_side(h_z(h))), +low: St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(z_side(h_z(h))))), T.Le(1n, Dr.rear(s_due(z_side(h_z(h)))))), M.Both({Dr.many(s_due(z_side(h_z(h)))) == 0n : Nat}, {s_low(z_side(h_z(h))) == M.one() : U32})), +fire: Bool, +m: Nat,
  x: St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(c_oven(h), side_work(h, s, woke, g1, g2, g7)))))) -> St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due(z_side(h_z(h)))))))):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{Inl{y}}:
      Inr{Inl{y}}
    case Inr{Inr{y}}:
      Inr{Inr{c_held(h, n, s, woke, g1, g2, g7, gr, la, low, y)}}

def c_closes(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: Books(e_t(e), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), n, lf, did, fin, a, s, m, q), i: SideWent(set_out(e, z, rest), n, w), +wait: St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(c_oven(set_out(e, z, rest)), w))))) -> Holds(e, f, B.settle(3n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+st, i1) = i
  (+woke, i2) = i1
  (+g1, i3) = i2
  (+g2, i4) = i3
  (+g7, x0) = i4
  +x = x0
  +ew = {sideat_is(set_out(e, z, rest), n, w, st, woke, g1, g2, g7, x) : {w == side_work(set_out(e, z, rest), st, woke, g1, g2, g7) : B.Work}}
  +gr = {sideat_grew(set_out(e, z, rest), n, w, st, woke, g1, g2, g7, x) : SideGrew(e_o(e), e_u(e), n, z_side(z), st, woke)}
  +wait1 = {(%ew : St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(c_oven(set_out(e, z, rest)), _))))
    wait) : St.OneOf({B.fire_of(e_k(e)) == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), Ov.Stuck(c_oven(set_out(e, z, rest)), side_work(set_out(e, z, rest), st, woke, g1, g2, g7)))))}
  %Equal.sym(B.Work, w, side_work(set_out(e, z, rest), st, woke, g1, g2, g7), ew) : Holds(e, f, B.settle(3n, B.Moved{B.Smelt{a, s, m, q, turn}, _}))
  (Z{z_a(z), z_b(z), Pot{a, s, m, q, turn, lf, True{}, did}, g1, g2, g7, z_coal(z), z_sand(z), z_out(z), st, z_n11(z), z_n12(z), Con{3n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), gets(n, z_v10(z)), lays(n, z_l10(z))}, (M.wake(woke, 10n, rest), ({==}, (gear, c_facts(e, f, z, rest, n, lf, did, fin, a, s, m, q, turn, st, woke, g1, g2, g7, gear, facts, b, gr,
    c_wait(set_out(e, z, rest), n, st, woke, g1, g2, g7, gr, facts_side(e, 1n+f, z, Con{3n, rest}, facts), outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{3n, rest}, 10n), facts_o10(e, 1n+f, z, Con{3n, rest}, facts)), B.fire_of(e_k(e)), m, wait1))))))

def c_opens(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, x: CDone(set_out(e, z, rest), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), B.fire_of(e_k(e)), B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Holds(e, f, B.settle(3n, B.Moved{B.Smelt{a, s, m, q, turn}, w})):
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  c_closes(e, f, z, rest, gear, facts, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def c_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest}), r: B.Moved, x: CDone(set_out(e, z, rest), z_c(z), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle(3n, r)):
  match r x:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w} y:
      c_opens(e, f, z, rest, gear, facts, a, s, m, q, turn, w, y)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Belt{q0, q1, q2}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(3n, B.Moved{B.Still{}, w})), y)

def c_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft(e_t(h_e(h)), p_left(p), p_prog(p)), +w: B.Work, +i: SideWent(h, 0n, w)) ->
    CDone(h, p, ready, fire, B.dump(fire, Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain(e_t(h_e(h))), Cr.full(e_t(h_e(h))), Ov.parts_of(c_oven(h)), Ov.tick_of(c_oven(h)), Ov.me_of(c_oven(h)), Ov.near_of(c_oven(h)), w))):
  match p:
    case Pot{+x, +y, +k, +g, +u, +l, +sn, +dd}:
      c_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def c_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(3n, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 3n, near(e_l(e), 3n, base_c()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), p_coal(z_c(z)), p_sand(z_c(z)), p_made(z_c(z)), p_prog(z_c(z)), p_turn(z_c(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 3n, near(e_l(e), 3n, base_c()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))) == B.visit(List.get(&2, B.Cell, cells(z), 3n), List.get(&2, B.Part, plan(e), 3n), plan(e), e_k(e), 3n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def c_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{3n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 3n), List.get(&2, B.Part, plan(e), 3n), plan(e), e_k(e), 3n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %c_seen(e, f, z, rest) : Holds(e, f, _)
  c_ends(e, f, z, rest, gear, facts, B.dump(B.fire_of(e_k(e)), plan(e), e_k(e), 3n, near(e_l(e), 3n, base_c()), B.cook(Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), p_coal(z_c(z)), p_sand(z_c(z)), p_made(z_c(z)), p_prog(z_c(z)), p_turn(z_c(z)), Cr.gain(e_t(e)), Cr.full(e_t(e)), plan(e), e_k(e), 3n, near(e_l(e), 3n, base_c()), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})),
    c_fires(set_out(e, z, rest), Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made(z_c(z)), 10n)), B.fire_of(e_k(e)), z_c(z),
      potok_craft(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{3n, rest}, facts)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}},
      (z_side(z), (False{}, (z_f1(z), (z_f2(z), (z_f7(z), ({==}, (gear_broad(e, gear), (facts_side(e, 1n+f, z, Con{3n, rest}, facts), ({==}, {==})))))))))))


# ---- From what a belt's update leaves to the next facts ----

def awake_no(+nap: Nat, +nz: {nap == 0n : Nat}) -> {Nat.is_eq(nap, 60n) == False{} : Bool}:
  %Equal.sym(Nat, nap, 0n, nz) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

def belt_set(+i: Nat, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work) -> {B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, i, w) == B.settle(i, B.Moved{B.Belt{load, low, nap}, w}) : B.Work}:
  {==}

def one_more(n: Nat, +some: T.Le(1n, n)) -> Sigma<&2, &2, Nat, +k => {n == 1n+k : Nat}>:
  match n:
    case 0n:
      Empty.absurd(Sigma<&2, &2, Nat, +k => {0n == 1n+k : Nat}>, A.false_true(some))
    case 1n++k:
      (k, {==})

def step_down(r: Nat, +q: Nat, +far: T.Le(q, A.pred(r)), +some: T.Le(1n, r)) -> T.Le(1n+q, r):
  match r:
    case 0n:
      Empty.absurd(T.Le(1n+q, 0n), A.false_true(some))
    case 1n+k:
      far

def rear_some(+many: Nat, -low: U32, +r: Nat, +some: T.Le(1n, many), x: St.OneOf(M.Both(T.Le(1n, many), T.Le(1n, r)), M.Both({many == 0n : Nat}, {low == M.one() : U32}))) -> T.Le(1n, r):
  match x:
    case Inl{y}:
      (a, b) = y
      b
    case Inr{y}:
      (a, b) = y
      not_none(many, T.Le(1n, r), some, a)

def coal_stuck(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), k: Sigma<&2, &2, Nat, +k => {Dr.many(d) == 1n+k : Nat}>, +no: {Mo.any(Dr.doors(coal_site(set_out(e, z, rest))), B.cells_of(coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7)), M.Coal{}) == False{} : Bool}) -> Facts(e, f, Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (+n, mn) = k
  +no0 = {no : {Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{})))) == False{} : Bool}}
  +no1 = {or_right(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{}))), no0) : {Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{}))) == False{} : Bool}}
  +no2 = {or_right(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{})), no1) : {Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{})) == False{} : Bool}}
  +no3 = {or_right(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{}), no2) : {Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{}) == False{} : Bool}}
  +ax = {guard_no(x, Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)), {==}, or_left(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{}, no3)) : T.Le(10n, x)}
  +ay = {guard_no(y, Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)), {==}, or_left(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{}))), no0)) : T.Le(10n, y)}
  +au = {guard_no(u, Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)), {==}, or_left(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(coal_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(coal_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(coal_to(z_a(z), 1n+x)))), False{})), no1)) : T.Le(10n, u)}
  coal_jam(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au)

def coal_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 8n, coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, coal_go(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far)))))
    case Inr{h}:
      (dj, h1) = h
      (+one, no) = h1
      (Z{coal_to(z_a(z), x), coal_to(z_b(z), y), coal_to(z_c(z), u), g1, g2, g7, Strip{load, low, nap, d}, z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{8n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, coal_stuck(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, one_more(Dr.many(d), one), no)))))

def coal_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: CoalSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 8n, coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7)))
  coal_fin(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, x0)

def coal_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Coal{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_coal(z)))), i: CoalOut(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, w)):
  (+x, i1) = i
  (+y, i2) = i1
  (+u, i3) = i2
  (+g1, i4) = i3
  (+g2, i5) = i4
  (+g7, i6) = i5
  (eq0, s0) = i6
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, coal_work(set_out(e, z, rest), x, y, u, g1, g2, g7), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 8n, _))
  coal_end(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_coal(z))))), Dr.Alive(d)), Dr.Held(coal_site(set_out(e, z, rest)), 5n, 12n, d, _)>
      x0))

def coal_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_coal(z)))), x: Dr.Left(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_coal(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Holds(e, f, B.settle(8n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(8n, load, low, nap, w) : Holds(e, f, _)
  coal_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, some, i, x6)

def coal_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +some: T.Le(1n, Dr.many(s_due(z_coal(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_coal(z)))), r)) -> Holds(e, f, B.settle(8n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      coal_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(8n, B.Moved{B.Still{}, w})), y)

def coal_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z)))}, 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(8n, B.roll(M.Empty{}, s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def coal_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +no: {Dr.many(s_due(z_coal(z))) == 0n : Nat}) -> Holds(e, f, B.settle(8n, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_coal(z)), M.Empty{}, bare_row(e_o(e), e_v(e), 5n, M.Coal{}, s_due(z_coal(z)), s_load(z_coal(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), no)) : Holds(e, f, B.settle(8n, B.roll(_, s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %coal_bare(e, z, rest) : Holds(e, f, _)
  coal_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_coal(z)), 60n), s_nap(z_coal(z))), 60n), {==})

def coal_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest})) -> CoalOut(set_out(e, z, rest), Dr.many(s_due(z_coal(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (p_coal(z_a(z)), (p_coal(z_b(z)), (p_coal(z_c(z)), (z_f1(z), (z_f2(z), (z_f7(z), ({==}, (potok_coal(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{8n, rest}, facts)), (potok_coal(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{8n, rest}, facts)), (potok_coal(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{8n, rest}, facts)), (A.le_refl(items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))), A.le_refl(items(p_coal(z_a(z)), p_coal(z_b(z)), p_coal(z_c(z)), Dr.many(s_due(z_coal(z))))))))))))))))

def coal_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), +some: T.Le(1n, Dr.many(s_due(z_coal(z))))) -> Dr.Left(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_coal(z)))), B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => CoalOut(h, n, w), ~h => coal_site(h), ~+h => +n => +w => +i => coal_valves(h, n, w, i), ~+h => +n => +w => +v => +i => l => coal_pass(h, n, w, v, i, l), s_load(z_coal(z)), s_due(z_coal(z)), e_o(e), e_g(e), 43003360, e_v(e), 5n, 12n, gear_fast(e, gear), gear_wide(e, gear), set_out(e, z, rest), s_nap(z_coal(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), lane_tall(e_o(e), e_v(e), 5n, 12n, M.Coal{}, z_coal(z), facts_coal(e, 1n+f, z, Con{8n, rest}, facts)), coal_start(e, f, z, rest, gear, facts))

def coal_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest}), x: St.OneOf({Dr.many(s_due(z_coal(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_coal(z)))))) -> Holds(e, f, B.settle(8n, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      coal_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      coal_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), coal_left(e, f, z, rest, gear, facts, some))

def coal_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(8n, B.roll(s_load(z_coal(z)), s_nap(z_coal(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{8n, Some{1n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 8n), List.get(&2, B.Part, plan(e), 8n), plan(e), e_k(e), 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def coal_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{8n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 8n), List.get(&2, B.Part, plan(e), 8n), plan(e), e_k(e), 8n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %coal_seen(e, f, z, rest) : Holds(e, f, _)
  coal_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_coal(z))))

def sand_stuck(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), k: Sigma<&2, &2, Nat, +k => {Dr.many(d) == 1n+k : Nat}>, +no: {Mo.any(Dr.doors(sand_site(set_out(e, z, rest))), B.cells_of(sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7)), M.Sand{}) == False{} : Bool}) -> Facts(e, f, Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest):
  (+n, mn) = k
  +no0 = {no : {Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{})))) == False{} : Bool}}
  +no1 = {or_right(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{}))), no0) : {Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{}))) == False{} : Bool}}
  +no2 = {or_right(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{})), no1) : {Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{})) == False{} : Bool}}
  +no3 = {or_right(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{}), no2) : {Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{}) == False{} : Bool}}
  +ax = {guard_no(x, Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)), {==}, or_left(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{}), no2)) : T.Le(10n, x)}
  +ay = {guard_no(y, Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)), {==}, or_left(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), Bool.or(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{}))), no0)) : T.Le(10n, y)}
  +au = {guard_no(u, Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)), {==}, or_left(B.taken(B.guard(Nat.is_lt(u, 10n), smelt(sand_to(z_c(z), 1n+u)))), Bool.or(B.taken(B.guard(Nat.is_lt(x, 10n), smelt(sand_to(z_a(z), 1n+x)))), Bool.or(B.taken(B.guard(Nat.is_lt(y, 10n), smelt(sand_to(z_b(z), 1n+y)))), False{})), no1)) : T.Le(10n, u)}
  sand_jam(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, gear, n, mn, ax, ay, au)

def sand_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 5n, 12n, d, sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 9n, sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, sand_go(e, f, z, rest, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, far)))))
    case Inr{h}:
      (dj, h1) = h
      (+one, no) = h1
      (Z{sand_to(z_a(z), x), sand_to(z_b(z), y), sand_to(z_c(z), u), g1, g2, g7, z_coal(z), Strip{load, low, nap, d}, z_out(z), z_side(z), z_n11(z), z_n12(z), Con{9n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, sand_stuck(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, one_more(Dr.many(d), one), no)))))

def sand_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +x: Nat, +y: Nat, +u: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: SandSum(set_out(e, z, rest), Dr.many(d), x, y, u), +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 5n, 12n, d, sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 9n, sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7)))
  sand_fin(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, x0)

def sand_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Sand{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_sand(z)))), i: SandOut(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 5n, 12n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, w)):
  (+x, i1) = i
  (+y, i2) = i1
  (+u, i3) = i2
  (+g1, i4) = i3
  (+g2, i5) = i4
  (+g7, i6) = i5
  (eq0, s0) = i6
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, sand_work(set_out(e, z, rest), x, y, u, g1, g2, g7), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 9n, _))
  sand_end(e, f, z, rest, gear, facts, x, y, u, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_sand(z))))), Dr.Alive(d)), Dr.Held(sand_site(set_out(e, z, rest)), 5n, 12n, d, _)>
      x0))

def sand_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_sand(z)))), x: Dr.Left(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_sand(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Holds(e, f, B.settle(9n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(9n, load, low, nap, w) : Holds(e, f, _)
  sand_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, some, i, x6)

def sand_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +some: T.Le(1n, Dr.many(s_due(z_sand(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_sand(z)))), r)) -> Holds(e, f, B.settle(9n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      sand_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(9n, B.Moved{B.Still{}, w})), y)

def sand_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z)))}, 9n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(9n, B.roll(M.Empty{}, s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def sand_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +no: {Dr.many(s_due(z_sand(z))) == 0n : Nat}) -> Holds(e, f, B.settle(9n, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_sand(z)), M.Empty{}, bare_row(e_o(e), e_v(e), 5n, M.Sand{}, s_due(z_sand(z)), s_load(z_sand(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), no)) : Holds(e, f, B.settle(9n, B.roll(_, s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %sand_bare(e, z, rest) : Holds(e, f, _)
  sand_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_sand(z)), 60n), s_nap(z_sand(z))), 60n), {==})

def sand_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest})) -> SandOut(set_out(e, z, rest), Dr.many(s_due(z_sand(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (p_sand(z_a(z)), (p_sand(z_b(z)), (p_sand(z_c(z)), (z_f1(z), (z_f2(z), (z_f7(z), ({==}, (potok_sand(e_t(e), e_pa(e), z_a(z), facts_a(e, 1n+f, z, Con{9n, rest}, facts)), (potok_sand(e_t(e), e_pb(e), z_b(z), facts_b(e, 1n+f, z, Con{9n, rest}, facts)), (potok_sand(e_t(e), e_pc(e), z_c(z), facts_c(e, 1n+f, z, Con{9n, rest}, facts)), (A.le_refl(items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))), A.le_refl(items(p_sand(z_a(z)), p_sand(z_b(z)), p_sand(z_c(z)), Dr.many(s_due(z_sand(z))))))))))))))))

def sand_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), +some: T.Le(1n, Dr.many(s_due(z_sand(z))))) -> Dr.Left(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_sand(z)))), B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => SandOut(h, n, w), ~h => sand_site(h), ~+h => +n => +w => +i => sand_valves(h, n, w, i), ~+h => +n => +w => +v => +i => l => sand_pass(h, n, w, v, i, l), s_load(z_sand(z)), s_due(z_sand(z)), e_o(e), e_g(e), 43003360, e_v(e), 5n, 12n, gear_fast(e, gear), gear_wide(e, gear), set_out(e, z, rest), s_nap(z_sand(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), lane_tall(e_o(e), e_v(e), 5n, 12n, M.Sand{}, z_sand(z), facts_sand(e, 1n+f, z, Con{9n, rest}, facts)), sand_start(e, f, z, rest, gear, facts))

def sand_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest}), x: St.OneOf({Dr.many(s_due(z_sand(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_sand(z)))))) -> Holds(e, f, B.settle(9n, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      sand_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      sand_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), sand_left(e, f, z, rest, gear, facts, some))

def sand_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(9n, B.roll(s_load(z_sand(z)), s_nap(z_sand(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{9n, Some{2n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 9n), List.get(&2, B.Part, plan(e), 9n), plan(e), e_k(e), 9n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def sand_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{9n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 9n), List.get(&2, B.Part, plan(e), 9n), plan(e), e_k(e), 9n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %sand_seen(e, f, z, rest) : Holds(e, f, _)
  sand_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_sand(z))))

def out_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 5n, 12n, d, out_sale(set_out(e, z, rest), sd, g1, g2, g7))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 6n, out_sale(set_out(e, z, rest), sd, g1, g2, g7))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), Strip{load, low, nap, d}, z_side(z), z_n11(z), z_n12(z), Con{6n, z_done(z)}, sd, True{}, z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, out_go(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some, step_down(Dr.rear(s_due(z_out(z))), Dr.rear(d), far, rear_some(Dr.many(s_due(z_out(z))), s_low(z_out(z)), Dr.rear(s_due(z_out(z))), some, outlet_low(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally(Con{6n, rest}, 6n), facts_o6(e, 1n+f, z, Con{6n, rest}, facts)))), al)))))
    case Inr{h}:
      (dj, h1) = h
      (one, no) = h1
      Empty.absurd(Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 6n, out_sale(set_out(e, z, rest), sd, g1, g2, g7))), A.true_false(no))

def out_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_out(z)))) : Nat}, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 5n, 12n, d, out_sale(set_out(e, z, rest), sd, g1, g2, g7))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 6n, out_sale(set_out(e, z, rest), sd, g1, g2, g7))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 6n, out_sale(set_out(e, z, rest), sd, g1, g2, g7)))
  out_fin(e, f, z, rest, gear, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some, x0)

def out_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_v(e), 5n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n)), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), i: OutSold(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 5n, 12n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 6n, w)):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq0, s0) = i4
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, out_sale(set_out(e, z, rest), sd, g1, g2, g7), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 6n, _))
  out_end(e, f, z, rest, gear, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_out(z))))), Dr.Alive(d)), Dr.Held(out_site(set_out(e, z, rest)), 5n, 12n, d, _)>
      x0))

def out_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_out(z)))), x: Dr.Left(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_out(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Holds(e, f, B.settle(6n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(6n, load, low, nap, w) : Holds(e, f, _)
  out_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, some, i, x6)

def out_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +some: T.Le(1n, Dr.many(s_due(z_out(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_out(z)))), r)) -> Holds(e, f, B.settle(6n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      out_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(6n, B.Moved{B.Still{}, w})), y)

def out_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z)))}, 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(6n, B.roll(M.Empty{}, s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def out_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +no: {Dr.many(s_due(z_out(z))) == 0n : Nat}) -> Holds(e, f, B.settle(6n, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_out(z)), M.Empty{}, bare_row(e_o(e), e_v(e), 5n, M.Silicon{}, s_due(z_out(z)), s_load(z_out(z)), lane_row(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), no)) : Holds(e, f, B.settle(6n, B.roll(_, s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %out_bare(e, z, rest) : Holds(e, f, _)
  out_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_out(z)), 60n), s_nap(z_out(z))), 60n), {==})

def out_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest})) -> OutSold(set_out(e, z, rest), Dr.many(s_due(z_out(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (z_sold(z), (z_f1(z), (z_f2(z), (z_f7(z), ({==}, {==})))))

def out_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), +some: T.Le(1n, Dr.many(s_due(z_out(z))))) -> Dr.Left(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), set_out(e, z, rest), e_o(e), e_v(e), 5n, 12n, A.pred(Dr.rear(s_due(z_out(z)))), B.roll(s_load(z_out(z)), s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => OutSold(h, n, w), ~h => out_site(h), ~+h => +n => +w => +i => out_doors(h, n, w, i), ~+h => +n => +w => +v => +i => l => out_pass(h, n, w, v, i, l), s_load(z_out(z)), s_due(z_out(z)), e_o(e), e_g(e), 43003360, e_v(e), 5n, 12n, gear_fast(e, gear), gear_wide(e, gear), set_out(e, z, rest), s_nap(z_out(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), lane_tall(e_o(e), e_v(e), 5n, 12n, M.Silicon{}, z_out(z), facts_out(e, 1n+f, z, Con{6n, rest}, facts)), out_start(e, f, z, rest, gear, facts))

def out_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest}), x: St.OneOf({Dr.many(s_due(z_out(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_out(z)))))) -> Holds(e, f, B.settle(6n, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      out_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      out_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), out_left(e, f, z, rest, gear, facts, some))

def out_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(6n, B.roll(s_load(z_out(z)), s_nap(z_out(z)), 43003360, M.one(), plan(e), e_k(e), B.Lane{6n, Some{13n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 6n), List.get(&2, B.Part, plan(e), 6n), plan(e), e_k(e), 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def out_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{6n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 6n), List.get(&2, B.Part, plan(e), 6n), plan(e), e_k(e), 6n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %out_seen(e, f, z, rest) : Holds(e, f, _)
  out_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_out(z))))

def side_fin(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_side(z))))), Dr.Alive(d)), Dr.Held(side_site(set_out(e, z, rest)), 12n, 28n, d, side_sale(set_out(e, z, rest), sd, g1, g2, g7))>) -> Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 10n, side_sale(set_out(e, z, rest), sd, g1, g2, g7))):
  match x0:
    case Inl{h}:
      (far, al) = h
      (Z{z_a(z), z_b(z), z_c(z), g1, g2, g7, z_coal(z), z_sand(z), z_out(z), Strip{load, low, nap, d}, z_n11(z), z_n12(z), Con{10n, z_done(z)}, sd, z_v6(z), z_l6(z), True{}, z_l10(z)}, (rest, ({==}, (gear, side_go(e, f, z, rest, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some, step_down(Dr.rear(s_due(z_side(z))), Dr.rear(d), far, rear_some(Dr.many(s_due(z_side(z))), s_low(z_side(z)), Dr.rear(s_due(z_side(z))), some, outlet_low(e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally(Con{10n, rest}, 10n), facts_o10(e, 1n+f, z, Con{10n, rest}, facts)))), al)))))
    case Inr{h}:
      (dj, h1) = h
      (one, no) = h1
      Empty.absurd(Holds(e, f, B.requeue(False{}, B.Belt{load, low, nap}, 10n, side_sale(set_out(e, z, rest), sd, g1, g2, g7))), A.true_false(no))

def side_end(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +sd: Nat, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +s: {Nat.add(sd, Dr.many(d)) == Nat.add(z_sold(z), Dr.many(s_due(z_side(z)))) : Nat}, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_side(z))))), Dr.Alive(d)), Dr.Held(side_site(set_out(e, z, rest)), 12n, 28n, d, side_sale(set_out(e, z, rest), sd, g1, g2, g7))>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 10n, side_sale(set_out(e, z, rest), sd, g1, g2, g7))):
  %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, awake_no(nap, nz)) : Holds(e, f, B.requeue(_, B.Belt{load, low, nap}, 10n, side_sale(set_out(e, z, rest), sd, g1, g2, g7)))
  side_fin(e, f, z, rest, gear, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some, x0)

def side_open(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +w: B.Work, +row: Dr.Row(e_o(e), e_u(e), 12n, M.Silicon{}, d, load), +lw: {low == Dr.lowest(load) : U32}, +nz: {nap == 0n : Nat}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 28n, 12n)), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), i: SideSold(set_out(e, z, rest), Dr.many(d), w), x0: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_side(z))))), Dr.Alive(d)), Dr.Held(side_site(set_out(e, z, rest)), 12n, 28n, d, w)>) -> Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 10n, w)):
  (+sd, i1) = i
  (+g1, i2) = i1
  (+g2, i3) = i2
  (+g7, i4) = i3
  (eq0, s0) = i4
  +eq = eq0
  +s = s0
  %Equal.sym(B.Work, w, side_sale(set_out(e, z, rest), sd, g1, g2, g7), eq) : Holds(e, f, B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, 10n, _))
  side_end(e, f, z, rest, gear, facts, sd, g1, g2, g7, load, low, nap, d, s, row, lw, nz, top, some,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(s_due(z_side(z))))), Dr.Alive(d)), Dr.Held(side_site(set_out(e, z, rest)), 12n, 28n, d, _)>
      x0))

def side_split(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, +some: T.Le(1n, Dr.many(s_due(z_side(z)))), x: Dr.Left(~Here, ~h => n => w => SideSold(h, n, w), ~h => side_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_side(z)))), B.Moved{B.Belt{load, low, nap}, w})) -> Holds(e, f, B.settle(10n, B.Moved{B.Belt{load, low, nap}, w})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set(10n, load, low, nap, w) : Holds(e, f, _)
  side_open(e, f, z, rest, gear, facts, load, low, nap, d, w, row, lw, nz, top, some, i, x6)

def side_ends(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +some: T.Le(1n, Dr.many(s_due(z_side(z)))), r: B.Moved, x: Dr.Left(~Here, ~h => n => w => SideSold(h, n, w), ~h => side_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_side(z)))), r)) -> Holds(e, f, B.settle(10n, r)):
  match r x:
    case B.Moved{B.Belt{+load, +low, +nap}, +w} y:
      side_split(e, f, z, rest, gear, facts, load, low, nap, w, some, y)
    case B.Moved{B.Smelt{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Smelt{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), y)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), y)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), y)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Flips{q0, q1, q2, q3}, w})), y)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Lift{q0, q1, q2}, w})), y)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), y)
    case B.Moved{B.Still{}, +w} y:
      Empty.absurd(Holds(e, f, B.settle(10n, B.Moved{B.Still{}, w})), y)

def side_bare(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_side(z)), 60n), s_nap(z_side(z))), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(s_nap(z_side(z)), 60n), s_nap(z_side(z)))}, 10n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.settle(10n, B.roll(M.Empty{}, s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) : B.Work}:
  {==}

def side_still(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +no: {Dr.many(s_due(z_side(z))) == 0n : Nat}) -> Holds(e, f, B.settle(10n, B.roll(s_load(z_side(z)), s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  %Equal.sym(M.Load, s_load(z_side(z)), M.Empty{}, bare_row(e_o(e), e_u(e), 12n, M.Silicon{}, s_due(z_side(z)), s_load(z_side(z)), lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), no)) : Holds(e, f, B.settle(10n, B.roll(_, s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})))
  %side_bare(e, z, rest) : Holds(e, f, _)
  side_empty(e, f, z, rest, gear, facts, no, M.doze(Nat.is_lt(s_nap(z_side(z)), 60n), s_nap(z_side(z))), Nat.is_eq(M.doze(Nat.is_lt(s_nap(z_side(z)), 60n), s_nap(z_side(z))), 60n), {==})

def side_start(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest})) -> SideSold(set_out(e, z, rest), Dr.many(s_due(z_side(z))), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}):
  (z_sold(z), (z_f1(z), (z_f2(z), (z_f7(z), ({==}, {==})))))

def side_left(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), +some: T.Le(1n, Dr.many(s_due(z_side(z))))) -> Dr.Left(~Here, ~h => n => w => SideSold(h, n, w), ~h => side_site(h), set_out(e, z, rest), e_o(e), e_u(e), 12n, 28n, A.pred(Dr.rear(s_due(z_side(z)))), B.roll(s_load(z_side(z)), s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  Dr.roll_is(~Here, ~h => n => w => SideSold(h, n, w), ~h => side_site(h), ~+h => +n => +w => +i => side_doors(h, n, w, i), ~+h => +n => +w => +v => +i => l => side_pass(h, n, w, v, i, l), s_load(z_side(z)), s_due(z_side(z)), e_o(e), e_g(e), 18790482, e_u(e), 12n, 28n, gear_slow(e, gear), gear_broad(e, gear), set_out(e, z, rest), s_nap(z_side(z)), B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}, some,
    lane_row(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), lane_tall(e_o(e), e_u(e), 12n, 28n, M.Silicon{}, z_side(z), facts_side(e, 1n+f, z, Con{10n, rest}, facts)), side_start(e, f, z, rest, gear, facts))

def side_rolls(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest}), x: St.OneOf({Dr.many(s_due(z_side(z))) == 0n : Nat}, T.Le(1n, Dr.many(s_due(z_side(z)))))) -> Holds(e, f, B.settle(10n, B.roll(s_load(z_side(z)), s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}))):
  match x:
    case Inl{+no}:
      side_still(e, f, z, rest, gear, facts, no)
    case Inr{+some}:
      side_ends(e, f, z, rest, gear, facts, some, B.roll(s_load(z_side(z)), s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}), side_left(e, f, z, rest, gear, facts, some))

def side_seen(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>) -> {B.settle(10n, B.roll(s_load(z_side(z)), s_nap(z_side(z)), 18790482, M.one(), plan(e), e_k(e), B.Lane{10n, Some{14n}, Game.North{}}, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})) == B.visit(List.get(&2, B.Cell, cells(z), 10n), List.get(&2, B.Part, plan(e), 10n), plan(e), e_k(e), 10n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def side_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{10n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 10n), List.get(&2, B.Part, plan(e), 10n), plan(e), e_k(e), 10n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %side_seen(e, f, z, rest) : Holds(e, f, _)
  side_rolls(e, f, z, rest, gear, facts, none_or(s_due(z_side(z))))

def n11_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(z_n11(z), 60n), z_n11(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(z_n11(z), 60n), z_n11(z))}, 11n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.visit(List.get(&2, B.Cell, cells(z), 11n), List.get(&2, B.Part, plan(e), 11n), plan(e), e_k(e), 11n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def n11_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{11n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 11n), List.get(&2, B.Part, plan(e), 11n), plan(e), e_k(e), 11n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %n11_seen(e, z, rest) : Holds(e, f, _)
  n11_empty(e, f, z, rest, gear, facts, M.doze(Nat.is_lt(z_n11(z), 60n), z_n11(z)), Nat.is_eq(M.doze(Nat.is_lt(z_n11(z), 60n), z_n11(z)), 60n), {==})

def n12_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {B.requeue(Nat.is_eq(M.doze(Nat.is_lt(z_n12(z), 60n), z_n12(z)), 60n), B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(z_n12(z), 60n), z_n12(z))}, 12n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == B.visit(List.get(&2, B.Cell, cells(z), 12n), List.get(&2, B.Part, plan(e), 12n), plan(e), e_k(e), 12n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def n12_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{12n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 12n), List.get(&2, B.Part, plan(e), 12n), plan(e), e_k(e), 12n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %n12_seen(e, z, rest) : Holds(e, f, _)
  n12_empty(e, f, z, rest, gear, facts, M.doze(Nat.is_lt(z_n12(z), 60n), z_n12(z)), Nat.is_eq(M.doze(Nat.is_lt(z_n12(z), 60n), z_n12(z)), 60n), {==})

def sink13_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {work_at(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{13n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest) == B.visit(List.get(&2, B.Cell, cells(z), 13n), List.get(&2, B.Part, plan(e), 13n), plan(e), e_k(e), 13n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def sink13_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{13n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 13n), List.get(&2, B.Part, plan(e), 13n), plan(e), e_k(e), 13n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %sink13_seen(e, z, rest) : Holds(e, f, _)
  (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{13n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, (facts_a(e, 1n+f, z, Con{13n, rest}, facts), (facts_b(e, 1n+f, z, Con{13n, rest}, facts), (facts_c(e, 1n+f, z, Con{13n, rest}, facts), (facts_stall(e, 1n+f, z, Con{13n, rest}, facts), (facts_warm(e, 1n+f, z, Con{13n, rest}, facts), (facts_coal(e, 1n+f, z, Con{13n, rest}, facts), (facts_sand(e, 1n+f, z, Con{13n, rest}, facts), (facts_out(e, 1n+f, z, Con{13n, rest}, facts), (facts_side(e, 1n+f, z, Con{13n, rest}, facts), (facts_ci(e, 1n+f, z, Con{13n, rest}, facts), (facts_si(e, 1n+f, z, Con{13n, rest}, facts), (facts_o6(e, 1n+f, z, Con{13n, rest}, facts), (facts_o10(e, 1n+f, z, Con{13n, rest}, facts), (facts_ta(e, 1n+f, z, Con{13n, rest}, facts), (facts_tb(e, 1n+f, z, Con{13n, rest}, facts), (facts_tc(e, 1n+f, z, Con{13n, rest}, facts), (facts_kept(e, 1n+f, z, Con{13n, rest}, facts), idle_13(f, z, rest, facts_ord(e, 1n+f, z, Con{13n, rest}, facts)))))))))))))))))))))))

def sink14_seen(+e: Env, +z: Z, +rest: +List<Nat>) -> {work_at(Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{14n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, rest) == B.visit(List.get(&2, B.Cell, cells(z), 14n), List.get(&2, B.Part, plan(e), 14n), plan(e), e_k(e), 14n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) : B.Work}:
  {==}

def sink14_visit(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{14n, rest})) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 14n), List.get(&2, B.Part, plan(e), 14n), plan(e), e_k(e), 14n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  %sink14_seen(e, z, rest) : Holds(e, f, _)
  (Z{z_a(z), z_b(z), z_c(z), z_f1(z), z_f2(z), z_f7(z), z_coal(z), z_sand(z), z_out(z), z_side(z), z_n11(z), z_n12(z), Con{14n, z_done(z)}, z_sold(z), z_v6(z), z_l6(z), z_v10(z), z_l10(z)}, (rest, ({==}, (gear, (facts_a(e, 1n+f, z, Con{14n, rest}, facts), (facts_b(e, 1n+f, z, Con{14n, rest}, facts), (facts_c(e, 1n+f, z, Con{14n, rest}, facts), (facts_stall(e, 1n+f, z, Con{14n, rest}, facts), (facts_warm(e, 1n+f, z, Con{14n, rest}, facts), (facts_coal(e, 1n+f, z, Con{14n, rest}, facts), (facts_sand(e, 1n+f, z, Con{14n, rest}, facts), (facts_out(e, 1n+f, z, Con{14n, rest}, facts), (facts_side(e, 1n+f, z, Con{14n, rest}, facts), (facts_ci(e, 1n+f, z, Con{14n, rest}, facts), (facts_si(e, 1n+f, z, Con{14n, rest}, facts), (facts_o6(e, 1n+f, z, Con{14n, rest}, facts), (facts_o10(e, 1n+f, z, Con{14n, rest}, facts), (facts_ta(e, 1n+f, z, Con{14n, rest}, facts), (facts_tb(e, 1n+f, z, Con{14n, rest}, facts), (facts_tc(e, 1n+f, z, Con{14n, rest}, facts), (facts_kept(e, 1n+f, z, Con{14n, rest}, facts), idle_14(f, z, rest, facts_ord(e, 1n+f, z, Con{14n, rest}, facts)))))))))))))))))))))))


# ---- The update list ----

def visit_at(+e: Env, +f: Nat, +z: Z, i: Nat, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, Con{i, rest}), +kn: {known(i) == True{} : Bool}) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), i), List.get(&2, B.Part, plan(e), i), plan(e), e_k(e), i, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})):
  match i:
    case 0n:
      a_visit(e, f, z, rest, gear, facts)
    case 1n:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 1n), List.get(&2, B.Part, plan(e), 1n), plan(e), e_k(e), 1n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))
    case 2n:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 2n), List.get(&2, B.Part, plan(e), 2n), plan(e), e_k(e), 2n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))
    case 3n:
      c_visit(e, f, z, rest, gear, facts)
    case 4n:
      b_visit(e, f, z, rest, gear, facts)
    case 5n:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 5n), List.get(&2, B.Part, plan(e), 5n), plan(e), e_k(e), 5n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))
    case 6n:
      out_visit(e, f, z, rest, gear, facts)
    case 7n:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 7n), List.get(&2, B.Part, plan(e), 7n), plan(e), e_k(e), 7n, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))
    case 8n:
      coal_visit(e, f, z, rest, gear, facts)
    case 9n:
      sand_visit(e, f, z, rest, gear, facts)
    case 10n:
      side_visit(e, f, z, rest, gear, facts)
    case 11n:
      n11_visit(e, f, z, rest, gear, facts)
    case 12n:
      n12_visit(e, f, z, rest, gear, facts)
    case 13n:
      sink13_visit(e, f, z, rest, gear, facts)
    case 14n:
      sink14_visit(e, f, z, rest, gear, facts)
    case 15n++r:
      Empty.absurd(Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), 15n+r), List.get(&2, B.Part, plan(e), 15n+r), plan(e), e_k(e), 15n+r, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}})), A.false_true(kn))

def hall(e: Env) -> Or.Hall:
  +y = e
  Or.Hall{plan(y), e_k(y)}

def next_is(+e: Env, +z: Z, +i: Nat, +rest: +List<Nat>) -> {B.visit(List.get(&2, B.Cell, cells(z), i), List.get(&2, B.Part, plan(e), i), plan(e), e_k(e), i, B.Work{cells(z), z_done(z), rest, z_sold(z), False{}, False{}}) == Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, Con{i, rest})) : B.Work}:
  {==}

def turn_at(+e: Env, +n: Nat, +z: Z, todo: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+n, z, todo), +m: {Or.more(work_at(z, todo)) == True{} : Bool}) -> Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, todo))):
  match todo:
    case Nil{}:
      Empty.absurd(Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), work_at(z, Nil{}))), A.false_true(m))
    case Con{+i, +rest}:
      %next_is(e, z, i, rest) : Holds(e, n, _)
      visit_at(e, n, z, i, rest, gear, facts, M.fst(M.Yes(known(i)), Or.All(~known, rest), ord_todo(1n+n, z, Con{i, rest}, facts_ord(e, 1n+n, z, Con{i, rest}, facts))))

def turn_in(+e: Env, +n: Nat, +w: B.Work, h: Holds(e, 1n+n, w), +m: {Or.more(w) == True{} : Bool}) -> Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  %Equal.sym(B.Work, w, work_at(z, todo), eq) : Holds(e, n, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), _))
  turn_at(e, n, z, todo, gear, facts, (%eq : {Or.more(_) == True{} : Bool}
    m))

# When the list is empty.
def Over(+e: Env, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Z, +z => M.Both({w == work_at(z, Nil{}) : B.Work}, M.Both(Gear(e), Facts(e, n, z, Nil{})))>>

def over_at(+e: Env, +n: Nat, +z: Z, todo: +List<Nat>, +gear: Gear(e), +facts: Facts(e, n, z, todo), +m: {Or.more(work_at(z, todo)) == False{} : Bool}) -> Over(e, work_at(z, todo)):
  match todo:
    case Nil{}:
      (n, (z, ({==}, (gear, facts))))
    case Con{+i, +rest}:
      Empty.absurd(Over(e, work_at(z, Con{i, rest})), A.true_false(m))

def over_in(+e: Env, +n: Nat, +w: B.Work, h: Holds(e, n, w), +m: {Or.more(w) == False{} : Bool}) -> Over(e, w):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  %Equal.sym(B.Work, w, work_at(z, todo), eq) : Over(e, _)
  over_at(e, n, z, todo, gear, facts, (%eq : {Or.more(_) == False{} : Bool}
    m))

def short_at(+e: Env, +z: Z, todo: +List<Nat>, +facts: Facts(e, 0n, z, todo), +m: {Or.more(work_at(z, todo)) == True{} : Bool}) -> Empty:
  match todo:
    case Nil{}:
      A.false_true(m)
    case Con{+i, +rest}:
      A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, T.K{0n}}], [dozing(z), M.len(rest)], (ord_fuel(0n, z, Con{i, rest}, facts_ord(e, 0n, z, Con{i, rest}, facts)), Unit{}), {==}))

def short_in(+e: Env, +w: B.Work, h: Holds(e, 0n, w), +m: {Or.more(w) == True{} : Bool}, +v: B.Work) -> Over(e, v):
  (+z, h1) = h
  (+todo, h2) = h1
  (eq0, h3) = h2
  (gear, facts) = h3
  +eq = eq0
  Empty.absurd(Over(e, v), short_at(e, z, todo, facts, (%eq : {Or.more(_) == True{} : Bool}
    m)))

# One round: the list is empty, or a visit and then the rest.
def loop_step(b: Bool, +f: Nat, +e: Env, +w: B.Work, +h: Holds(e, 1n+f, w), +m: {Or.more(w) == b : Bool},
  then: @+h1:Holds(e, f, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)) -> Over(e, B.run(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)))) -> Over(e, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), w, Or.run_stops(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      over_in(e, 1n+f, w, h, m)
    case True{}:
      %Equal.sym(B.Work, B.run(1n+f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), B.run(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)), Or.run_next(f, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      then(turn_in(e, f, w, h, m))

def loop_end(b: Bool, +e: Env, +w: B.Work, +h: Holds(e, 0n, w), +m: {Or.more(w) == b : Bool}) -> Over(e, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match b:
    case False{}:
      %Equal.sym(B.Work, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), w, Or.run_dry(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w, m)) : Over(e, _)
      over_in(e, 0n, w, h, m)
    case True{}:
      short_in(e, w, h, m, B.run(0n, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w))

# The whole update loop: from the facts after the feeds to the facts at its end.
def loop_is(fuel: Nat, +e: Env, +w: B.Work, +h: Holds(e, fuel, w)) -> Over(e, B.run(fuel, Or.parts_of(hall(e)), Or.tick_of(hall(e)), w)):
  match fuel:
    case 0n:
      loop_end(Or.more(w), e, w, h, {==})
    case 1n++f:
      loop_step(Or.more(w), f, e, w, h, {==}, +h1 => loop_is(f, e, Or.next(Or.parts_of(hall(e)), Or.tick_of(hall(e)), w), h1))

