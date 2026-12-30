import Base
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Rate.bend as R

# The 35-tile print with six smelters: what it compiles to for every neighbour
# order, timing and supply. (SixStart.bend proves it.)
#
#           21 18        22
#     4  4  14  7  5  5  13     0 to 5: the smelters A to F
#     4  4   3  3  5  5   9     6, 7: P and Q, the ends of phase conveyors for coal and sand
#  20 12 10  3  3 11  2   2     17, 18: the phase conveyors outside that send to them
#     0  0   8  1  1  2   2     8, 9: unloaders for sand; 10, 11: for coal; 12, 13: for silicon
#     0  0   6  1  1 15  16     14: inverted sorter for coal, 15: underflow gate, 16: node
#           17       19         19 to 22: the outlet belts, 25 to 28: what takes their items
#                               23, 24: the empty belts behind 17 and 18

# ---- Who stands beside whom ----

def ways0() -> +List<B.Way>:
  [B.Way{6n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{12n, Game.North{}}]

def ways1() -> +List<B.Way>:
  [B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{8n, Game.West{}}, B.Way{11n, Game.North{}}, B.Way{15n, Game.East{}}]

def ways2() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.North{}}, B.Way{11n, Game.West{}}, B.Way{15n, Game.South{}}, B.Way{16n, Game.South{}}]

def ways3() -> +List<B.Way>:
  [B.Way{1n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{8n, Game.South{}}, B.Way{10n, Game.West{}}, B.Way{11n, Game.East{}}, B.Way{14n, Game.North{}}]

def ways4() -> +List<B.Way>:
  [B.Way{3n, Game.East{}}, B.Way{10n, Game.South{}}, B.Way{12n, Game.South{}}, B.Way{14n, Game.East{}}]

def ways5() -> +List<B.Way>:
  [B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}, B.Way{13n, Game.East{}}]

def ways6() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{8n, Game.North{}}]

def ways7() -> +List<B.Way>:
  [B.Way{3n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{14n, Game.West{}}]

def ways8() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{6n, Game.South{}}]

def ways9() -> +List<B.Way>:
  [B.Way{2n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{13n, Game.North{}}]

def ways10() -> +List<B.Way>:
  [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.West{}}]

def ways11() -> +List<B.Way>:
  [B.Way{1n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{5n, Game.North{}}]

def ways12() -> +List<B.Way>:
  [B.Way{0n, Game.South{}}, B.Way{4n, Game.North{}}, B.Way{10n, Game.East{}}, B.Way{20n, Game.West{}}]

def ways13() -> +List<B.Way>:
  [B.Way{5n, Game.West{}}, B.Way{9n, Game.South{}}, B.Way{22n, Game.North{}}]

def ways14() -> +List<B.Way>:
  [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{21n, Game.North{}}]

def ways15() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.North{}}, B.Way{16n, Game.East{}}, B.Way{19n, Game.South{}}]

def ways16() -> +List<B.Way>:
  [B.Way{2n, Game.North{}}, B.Way{15n, Game.West{}}]

def ways17() -> +List<B.Way>:
  [B.Way{23n, Game.South{}}]

def ways18() -> +List<B.Way>:
  [B.Way{24n, Game.North{}}, B.Way{27n, Game.West{}}]

def ways19() -> +List<B.Way>:
  [B.Way{15n, Game.North{}}, B.Way{25n, Game.South{}}]

def ways20() -> +List<B.Way>:
  [B.Way{12n, Game.East{}}, B.Way{26n, Game.West{}}]

def ways21() -> +List<B.Way>:
  [B.Way{14n, Game.South{}}, B.Way{27n, Game.North{}}]

def ways22() -> +List<B.Way>:
  [B.Way{13n, Game.South{}}, B.Way{28n, Game.North{}}]

def ways23() -> +List<B.Way>:
  [B.Way{17n, Game.North{}}]

def ways24() -> +List<B.Way>:
  [B.Way{18n, Game.South{}}]

def ways25() -> +List<B.Way>:
  [B.Way{19n, Game.North{}}]

def ways26() -> +List<B.Way>:
  [B.Way{20n, Game.East{}}]

def ways27() -> +List<B.Way>:
  [B.Way{18n, Game.East{}}, B.Way{21n, Game.South{}}]

def ways28() -> +List<B.Way>:
  [B.Way{22n, Game.South{}}]

# ---- The parts ----

# The neighbours of block k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def oven(+t: M.Timing, +near: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near}

# All sides but the one the items come in from.
def open_down() -> B.Sides:
  B.Sides{True{}, False{}, True{}, True{}}

def end(+open: B.Sides, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, open, near}

def link(+to: B.Way, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{to}, B.Sides{True{}, True{}, True{}, True{}}, near}

def slow() -> U32:
  18790482

def site() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 9n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 6n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 4n, 7n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 8n, 7n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Phase{}, 7n, 8n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Unloader{}, 6n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
   B.Tile{B.Unloader{}, 10n, 7n, Game.East{}, Some{M.Sand{}}, None{}, []},
   B.Tile{B.Unloader{}, 5n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []},
   B.Tile{B.Unloader{}, 8n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []},
   B.Tile{B.Unloader{}, 4n, 6n, Game.East{}, Some{M.Silicon{}}, None{}, []},
   B.Tile{B.Unloader{}, 10n, 8n, Game.East{}, Some{M.Silicon{}}, None{}, []},
   B.Tile{B.Inverted{}, 6n, 8n, Game.East{}, Some{M.Coal{}}, None{}, []},
   B.Tile{B.Underflow{}, 9n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 10n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{6n, 6n}, Game.Link{4n, 7n}, Game.Link{8n, 7n}]},
   B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []},
   B.Tile{B.Phase{}, 7n, 10n, Game.South{}, None{}, Some{Game.Link{7n, 8n}}, []},
   B.Tile{B.Conveyor{}, 9n, 3n, Game.South{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 3n, 6n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 6n, 9n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 10n, 9n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 7n, 11n, Game.South{}, None{}, None{}, []},
   B.Tile{B.Void{}, 9n, 2n, Game.South{}, None{}, None{}, []},
   B.Tile{B.Void{}, 2n, 6n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Void{}, 6n, 10n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Void{}, 10n, 10n, Game.North{}, None{}, None{}, []}]

def road(+s: U32, +d: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{}, d, B.pick4(x, d), site())

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [oven(t, near(l, 0n, ways0())), oven(t, near(l, 1n, ways1())), oven(t, near(l, 2n, ways2())),
   oven(t, near(l, 3n, ways3())), oven(t, near(l, 4n, ways4())), oven(t, near(l, 5n, ways5())),
   end(En.open3(), near(l, 6n, ways6())), end(open_down(), near(l, 7n, ways7())), B.lifter_part(t, Some{M.Sand{}}),
   B.lifter_part(t, Some{M.Sand{}}), B.lifter_part(t, Some{M.Coal{}}), B.lifter_part(t, Some{M.Coal{}}),
   B.lifter_part(t, Some{M.Silicon{}}), B.lifter_part(t, Some{M.Silicon{}}), B.Gate{B.Invert{}, Some{M.Coal{}}, B.four(ways14())},
   B.Gate{B.Under{}, None{}, B.four(ways15())}, B.Fixed{}, link(B.Way{6n, Game.North{}}, near(l, 17n, ways17())),
   link(B.Way{7n, Game.South{}}, near(l, 18n, ways18())), road(slow(), Game.South{}, B.four(ways19())), road(slow(), Game.West{}, B.four(ways20())),
   road(slow(), Game.North{}, B.four(ways21())), road(slow(), Game.North{}, B.four(ways22())), road(slow(), Game.North{}, B.four(ways23())),
   road(slow(), Game.South{}, B.four(ways24())), B.Sink{}, B.Sink{},
   B.Sink{}, B.Sink{}]

def plant_of(+ps: +List<B.Part>, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  B.Plant{ps, [B.Feed{Some{17n}, Game.North{}, 23n, M.Coal{}, coal}, B.Feed{Some{18n}, Game.South{}, 24n, M.Sand{}, sand}]}

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  plant_of(parts(t, l), coal, sand)

# ---- The start ----

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_span() -> B.Cell:
  B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}

# Which neighbours an unloader served last is luck too.
def new_lift(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> B.Cell:
  match l:
    case B.Luck{+o, +u}:
      B.Lift{0, M.Silicon{}, B.ranks(B.partners(B.permute(B.row_at(o, k), ws), B.row_at(u, k)))}

def new_cells(+l: B.Luck) -> +List<B.Cell>:
  [new_smelt(), new_smelt(), new_smelt(),
   new_smelt(), new_smelt(), new_smelt(),
   new_span(), new_span(), new_lift(l, 8n, ways8()),
   new_lift(l, 9n, ways9()), new_lift(l, 10n, ways10()), new_lift(l, 11n, ways11()),
   new_lift(l, 12n, ways12()), new_lift(l, 13n, ways13()), new_flips(),
   new_flips(), B.Still{}, new_span(),
   new_span(), new_belt(), new_belt(),
   new_belt(), new_belt(), new_belt(),
   new_belt(), B.Still{}, B.Still{},
   B.Still{}, B.Still{}]

def new_order() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 17n, 18n, 19n, 20n, 21n, 22n, 23n, 24n, 25n, 26n, 27n, 28n]

def new_state(+l: B.Luck) -> B.State:
  B.State{new_cells(l), new_order(), [0n, 0n], 0n, False{}, False{}}
