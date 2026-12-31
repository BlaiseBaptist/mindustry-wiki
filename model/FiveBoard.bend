import Base
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as R

# The 28-tile print with five smelters (FiveBelt.bend): what it compiles to for
# every neighbour order, timing and supply.
#
#     L L i g P E E     smelters: 0 = A, 3 = R, 5 = H, 7 = L, 9 = E (2x2 each)
#     L L H H 8 E E     2, 8: the unloaders 6 and 8     1, 10: the sorters j and i, for all but silicon
#     A A H H R R c     11: the underflow gate g     12: the phase end P     6: the conveyor c     4: the node N
#     A A j 6 R R N     13: the coal belt above g     14: the phase conveyor outside, to P, with the sand
#                       15, 6, 16: the ways out below j, right of c and above i, to the sinks 19, 20, 21
#                       17, 18: the empty belts behind 13 and 14

def base_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}]

def base_six() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}]

def base_r() -> +List<B.Way>:
  [B.Way{2n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{9n, Game.North{}}]

def base_h() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{11n, Game.North{}}]

def base_l() -> +List<B.Way>:
  [B.Way{0n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{10n, Game.East{}}]

def base_eight() -> +List<B.Way>:
  [B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{12n, Game.North{}}]

def base_e() -> +List<B.Way>:
  [B.Way{3n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{12n, Game.West{}}]

def base_p() -> +List<B.Way>:
  [B.Way{8n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.West{}}]

def base_y() -> +List<B.Way>:
  [B.Way{17n, Game.West{}}, B.Way{18n, Game.North{}}]

# The neighbours of block k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def oven(+t: M.Timing, +near: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near}

# The phase end takes from the north only, and hands to the other sides.
def end(+near: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, B.Sides{True{}, False{}, True{}, True{}}, near}

def link(+to: Nat, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{B.Way{to, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, near}

def gate(+e: Nat, +n: Nat, +w: Nat, +s: Nat) -> B.Part:
  B.Gate{B.Under{}, None{}, B.Four{Some{e}, Some{n}, Some{w}, Some{s}}}

def sorter(+e: Nat, +n: Nat, +w: Nat, +s: Nat) -> B.Part:
  B.Gate{B.Invert{}, Some{M.Silicon{}}, B.Four{Some{e}, Some{n}, Some{w}, Some{s}}}

def belt(+speed: U32, +rot: Game.Rot, +to: Nat, +even: Bool) -> B.Part:
  B.Track{speed, False{}, rot, Some{to}, even}

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

# What a visit adds to an unloader's timer, and a full one.
def unit(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      2097152
    case M.Nominal{}:
      11

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      11439011
    case M.Nominal{}:
      60

def lifter(+t: M.Timing) -> B.Part:
  B.Lifter{None{}, unit(t), full(t)}

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [oven(t, near(l, 0n, base_a())), sorter(2n, 5n, 0n, 15n), lifter(t), oven(t, near(l, 3n, base_r())), B.Fixed{}, oven(t, near(l, 5n, base_h())),
   belt(slow(), Game.East{}, 20n, False{}), oven(t, near(l, 7n, base_l())), lifter(t), oven(t, near(l, 9n, base_e())), sorter(11n, 16n, 7n, 5n),
   gate(12n, 13n, 10n, 5n), end(near(l, 12n, base_p())), belt(fast(), Game.South{}, 11n, False{}), link(12n, near(l, 14n, base_y())),
   belt(slow(), Game.South{}, 19n, False{}), belt(slow(), Game.North{}, 21n, False{}), belt(slow(), Game.South{}, 13n, True{}),
   belt(slow(), Game.South{}, 14n, False{}), B.Sink{}, B.Sink{}, B.Sink{}]

def plant_of(+ps: +List<B.Part>, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(ps, Some{13n}, Game.South{}, 17n, coal, Some{14n}, Game.South{}, 18n, sand)

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  plant_of(parts(t, l), coal, sand)

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_span() -> B.Cell:
  B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}

def used_of(l: B.Luck) -> +List<B.Row>:
  match l:
    case B.Luck{orders, used}:
      used

# An unloader starts as if it had moved silicon last; luck says how long each neighbour is unused.
def new_lift(+l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> B.Cell:
  B.Lift{0, M.Silicon{}, B.ranks(B.partners(near(l, k, ws), B.row_at(used_of(l), k)))}

def new_cells(+l: B.Luck) -> +List<B.Cell>:
  [new_smelt(), new_flips(), new_lift(l, 2n, base_six()), new_smelt(), B.Still{}, new_smelt(), new_belt(), new_smelt(), new_lift(l, 8n, base_eight()),
   new_smelt(), new_flips(), new_flips(), new_span(), new_belt(), new_span(), new_belt(), new_belt(), new_belt(), new_belt(), B.Still{}, B.Still{},
   B.Still{}]

def new_state(+l: B.Luck) -> B.State:
  B.State{new_cells(l), [0n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n, 20n, 21n], [0n, 0n], 0n, False{}, False{}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def site() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Inverted{}, 6n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
   B.Tile{B.Unloader{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 10n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{6n, 5n}, Game.Link{4n, 6n}, Game.Link{9n, 6n}]},
   B.Tile{B.Smelter{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 10n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 4n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 8n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 9n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Inverted{}, 6n, 7n, Game.East{}, Some{M.Silicon{}}, None{}, []},
   B.Tile{B.Underflow{}, 7n, 7n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 7n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Titanium{}, 7n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 9n, Game.South{}, None{}, Some{Game.Link{8n, 7n}}, []},
   B.Tile{B.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 8n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 7n, 9n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 8n, 10n, Game.South{}, None{}, None{}, []},
   B.Tile{B.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 11n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Void{}, 6n, 9n, Game.North{}, None{}, None{}, []}]

def road(+s: U32, +d: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{}, d, B.pick4(x, d), site())
