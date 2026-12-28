import Base
import ../Inventory.bend as I
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./Law.bend as L
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T

# The 6x4 print for four smelters without an unloader (SixByFour.four): what it
# compiles to, for every neighbour order, both timings and every supply.
#
#     T . C C E E . .   (row 2 and 3)     A 0, D 3, C 7, E 8: smelters, 2x2
#     < C C E E >                         1: armored conveyor, coal; 2: end of the phase link 11 -> 2, sand
#     A A 4 5 D D                         4, 5: underflow gates
#     A A 1 2 D D                         6, 9: conveyors west and east, silicon; 14, 15: sinks
#                                         12, 13: the outside belts that bring coal and sand; 10: the node

# ---- What it compiles to ----

def base_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{7n, Game.North{}}]

def base_d() -> +List<B.Way>:
  [B.Way{2n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{9n, Game.North{}}]

def base_c() -> +List<B.Way>:
  [B.Way{0n, Game.South{}}, B.Way{4n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.West{}}]

def base_e() -> +List<B.Way>:
  [B.Way{3n, Game.South{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.East{}}]

def base_two() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}]

def base_link() -> +List<B.Way>:
  [B.Way{13n, Game.South{}}]

# The neighbours of block k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def under(+x: B.Four) -> B.Part:
  B.Gate{B.Under{}, None{}, x}

def oven(+t: M.Timing, +ws: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), ws}

def receiver(+ws: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, B.Sides{True{}, True{}, True{}, False{}}, ws}

def sender(+ws: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{B.Way{2n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, ws}

def gate_four() -> B.Four:
  B.Four{Some{5n}, Some{7n}, Some{0n}, Some{1n}}

def gate_five() -> B.Four:
  B.Four{Some{3n}, Some{8n}, Some{4n}, Some{2n}}

# a, d, c, e, s, z: the neighbours of 0, 3, 7, 8, 2 and 11, in any order.
def parts(+t: M.Timing, +a: +List<B.Way>, +d: +List<B.Way>, +c: +List<B.Way>, +e: +List<B.Way>, +s: +List<B.Way>, +z: +List<B.Way>) -> +List<B.Part>:
  [oven(t, a), B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, receiver(s), oven(t, d), under(gate_four()), under(gate_five()),
   B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, c), oven(t, e), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}},
   B.Fixed{}, sender(z), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}},
   B.Sink{}, B.Sink{}]

def of_luck(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  parts(t, near(l, 0n, base_a()), near(l, 3n, base_d()), near(l, 7n, base_c()), near(l, 8n, base_e()), near(l, 2n, base_two()), near(l, 11n, base_link()))

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(of_luck(t, l), Some{1n}, Game.North{}, 12n, coal, Some{11n}, Game.North{}, 13n, sand)

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_stock() -> B.Cell:
  B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}

def new_state() -> B.State:
  B.State{[new_smelt(), new_belt(), new_stock(), new_smelt(), new_flips(), new_flips(), new_belt(), new_smelt(), new_smelt(), new_belt(),
     B.Still{}, new_stock(), new_belt(), new_belt(), B.Still{}, B.Still{}],
    [0n, 1n, 2n, 3n, 6n, 7n, 8n, 9n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def tile_0() -> B.Tile:
  B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}

def tile_1() -> B.Tile:
  B.Tile{B.Armored{}, 6n, 4n, Game.North{}, None{}, None{}, []}

def tile_2() -> B.Tile:
  B.Tile{B.Phase{}, 7n, 4n, Game.East{}, None{}, None{}, []}

def tile_3() -> B.Tile:
  B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []}

def tile_4() -> B.Tile:
  B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []}

def tile_5() -> B.Tile:
  B.Tile{B.Underflow{}, 7n, 5n, Game.East{}, None{}, None{}, []}

def tile_6() -> B.Tile:
  B.Tile{B.Conveyor{}, 4n, 6n, Game.West{}, None{}, None{}, []}

def tile_7() -> B.Tile:
  B.Tile{B.Smelter{}, 5n, 6n, Game.East{}, None{}, None{}, []}

def tile_8() -> B.Tile:
  B.Tile{B.Smelter{}, 7n, 6n, Game.East{}, None{}, None{}, []}

def tile_9() -> B.Tile:
  B.Tile{B.Conveyor{}, 9n, 6n, Game.East{}, None{}, None{}, []}

def tile_10() -> B.Tile:
  B.Tile{B.Node{}, 4n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{8n, 4n}, Game.Link{7n, 6n}]}

def tile_11() -> B.Tile:
  B.Tile{B.Phase{}, 7n, 2n, Game.North{}, None{}, Some{Game.Link{7n, 4n}}, []}

def tile_12() -> B.Tile:
  B.Tile{B.Conveyor{}, 6n, 3n, Game.North{}, None{}, None{}, []}

def tile_13() -> B.Tile:
  B.Tile{B.Conveyor{}, 7n, 1n, Game.North{}, None{}, None{}, []}

def tile_14() -> B.Tile:
  B.Tile{B.Void{}, 3n, 6n, Game.West{}, None{}, None{}, []}

def tile_15() -> B.Tile:
  B.Tile{B.Void{}, 10n, 6n, Game.East{}, None{}, None{}, []}

def site() -> +List<B.Tile>:
  [tile_0(), tile_1(), tile_2(), tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()]

# The layout and the ports of SixByFour.four.
def fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, coal},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, sand}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}]}

def feeds(+coal: R.Rate, +sand: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{1n}, Game.North{}, 12n, M.Coal{}, coal}, B.Feed{Some{11n}, Game.North{}, 13n, M.Sand{}, sand}]

def site_is(+coal: R.Rate, +sand: R.Rate) -> {B.site(fed(coal, sand)) == B.Site{site(), feeds(R.per_tick(coal), R.per_tick(sand)), [10n], [11n]} : B.Site}:
  {==}

# Who has power: the smelters, and the bridge end outside.
def lit() -> +List<Bool>:
  [True{}, False{}, False{}, True{}, False{}, False{}, False{}, True{}, True{}, False{}, True{}, True{}, False{}, False{}, False{}, False{}]

def lit_is() -> {B.power(site(), [10n], [11n]) == lit() : +List<Bool>}:
  {==}

def part_at(+k: Nat, +tile: B.Tile, +t: M.Timing, +o: +List<B.Row>) -> B.Part:
  B.part_of(B.block_of(tile), B.rot_of(tile), B.set_of(tile), tile, t, site(), k, B.bool_at(lit(), k), B.permute(B.row_at(o, k), B.near(site(), 0n, tile)))

def cons_same(-x: B.Part, -y: B.Part, -xs: +List<B.Part>, -ys: +List<B.Part>, e: {x == y : B.Part}, f: {xs == ys : +List<B.Part>}) -> {x <> xs == y <> ys : +List<B.Part>}:
  %e : {x <> xs == _ <> ys : +List<B.Part>}
  %f : {x <> xs == x <> _ : +List<B.Part>}
  {==}

def part_0(t: M.Timing, +o: +List<B.Row>) -> {part_at(0n, tile_0(), t, o) == oven(t, B.permute(B.row_at(o, 0n), base_a())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part_3(t: M.Timing, +o: +List<B.Row>) -> {part_at(3n, tile_3(), t, o) == oven(t, B.permute(B.row_at(o, 3n), base_d())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part_7(t: M.Timing, +o: +List<B.Row>) -> {part_at(7n, tile_7(), t, o) == oven(t, B.permute(B.row_at(o, 7n), base_c())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part_8(t: M.Timing, +o: +List<B.Row>) -> {part_at(8n, tile_8(), t, o) == oven(t, B.permute(B.row_at(o, 8n), base_e())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part_2(+t: M.Timing, +o: +List<B.Row>) -> {part_at(2n, tile_2(), t, o) == receiver(B.permute(B.row_at(o, 2n), base_two())) : B.Part}:
  {==}

def part_11(+t: M.Timing, +o: +List<B.Row>) -> {part_at(11n, tile_11(), t, o) == sender(B.permute(B.row_at(o, 11n), base_link())) : B.Part}:
  {==}

def part_10(+t: M.Timing, +o: +List<B.Row>) -> {part_at(10n, tile_10(), t, o) == B.Fixed{} : B.Part}:
  {==}

def part_14(+t: M.Timing, +o: +List<B.Row>) -> {part_at(14n, tile_14(), t, o) == B.Sink{} : B.Part}:
  {==}

def part_15(+t: M.Timing, +o: +List<B.Row>) -> {part_at(15n, tile_15(), t, o) == B.Sink{} : B.Part}:
  {==}

def part_1(+t: M.Timing, +o: +List<B.Row>) -> {part_at(1n, tile_1(), t, o) == B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}} : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}]), Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}], {==})) : {B.track(43003360, True{}, Game.North{}, B.pick4(_, Game.North{}), site()) == B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}} : B.Part}
  {==}

def part_4(+t: M.Timing, +o: +List<B.Row>) -> {part_at(4n, tile_4(), t, o) == under(gate_four()) : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}], {==})) : {under(_) == under(gate_four()) : B.Part}
  {==}

def part_5(+t: M.Timing, +o: +List<B.Row>) -> {part_at(5n, tile_5(), t, o) == under(gate_five()) : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}])), B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}], {==})) : {under(_) == under(gate_five()) : B.Part}
  {==}

def part_6(+t: M.Timing, +o: +List<B.Row>) -> {part_at(6n, tile_6(), t, o) == B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}} : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}], {==})) : {B.track(18790482, False{}, Game.West{}, B.pick4(_, Game.West{}), site()) == B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}} : B.Part}
  {==}

def part_9(+t: M.Timing, +o: +List<B.Row>) -> {part_at(9n, tile_9(), t, o) == B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}} : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}])), B.four([B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}], {==})) : {B.track(18790482, False{}, Game.East{}, B.pick4(_, Game.East{}), site()) == B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}} : B.Part}
  {==}

def part_12(+t: M.Timing, +o: +List<B.Row>) -> {part_at(12n, tile_12(), t, o) == B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}} : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 12n), [B.Way{1n, Game.North{}}])), B.four([B.Way{1n, Game.North{}}]), Lu.sides_same(B.row_at(o, 12n), [B.Way{1n, Game.North{}}], {==})) : {B.track(18790482, False{}, Game.North{}, B.pick4(_, Game.North{}), site()) == B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}} : B.Part}
  {==}

def part_13(+t: M.Timing, +o: +List<B.Row>) -> {part_at(13n, tile_13(), t, o) == B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}} : B.Part}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 13n), [B.Way{11n, Game.North{}}])), B.four([B.Way{11n, Game.North{}}]), Lu.sides_same(B.row_at(o, 13n), [B.Way{11n, Game.North{}}], {==})) : {B.track(18790482, False{}, Game.North{}, B.pick4(_, Game.North{}), site()) == B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}} : B.Part}
  {==}

def tail_15(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_15()], 15n, site(), t, lit(), o) == [B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(15n, tile_15(), t, o), B.Sink{}, B.parts([], 16n, site(), t, lit(), o), [], part_15(t, o), {==})

def tail_14(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_14(), tile_15()], 14n, site(), t, lit(), o) == [B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(14n, tile_14(), t, o), B.Sink{}, B.parts([tile_15()], 15n, site(), t, lit(), o), [B.Sink{}], part_14(t, o), tail_15(t, o))

def tail_13(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_13(), tile_14(), tile_15()], 13n, site(), t, lit(), o) == [B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(13n, tile_13(), t, o), B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.parts([tile_14(), tile_15()], 14n, site(), t, lit(), o), [B.Sink{}, B.Sink{}], part_13(t, o), tail_14(t, o))

def tail_12(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_12(), tile_13(), tile_14(), tile_15()], 12n, site(), t, lit(), o) == [B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(12n, tile_12(), t, o), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.parts([tile_13(), tile_14(), tile_15()], 13n, site(), t, lit(), o), [B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_12(t, o), tail_13(t, o))

def tail_11(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 11n, site(), t, lit(), o) == [sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(11n, tile_11(), t, o), sender(B.permute(B.row_at(o, 11n), base_link())), B.parts([tile_12(), tile_13(), tile_14(), tile_15()], 12n, site(), t, lit(), o), [B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_11(t, o), tail_12(t, o))

def tail_10(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 10n, site(), t, lit(), o) == [B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(10n, tile_10(), t, o), B.Fixed{}, B.parts([tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 11n, site(), t, lit(), o), [sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_10(t, o), tail_11(t, o))

def tail_9(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 9n, site(), t, lit(), o) == [B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(9n, tile_9(), t, o), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.parts([tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 10n, site(), t, lit(), o), [B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_9(t, o), tail_10(t, o))

def tail_8(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 8n, site(), t, lit(), o) == [oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(8n, tile_8(), t, o), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.parts([tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 9n, site(), t, lit(), o), [B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_8(t, o), tail_9(t, o))

def tail_7(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 7n, site(), t, lit(), o) == [oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(7n, tile_7(), t, o), oven(t, B.permute(B.row_at(o, 7n), base_c())), B.parts([tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 8n, site(), t, lit(), o), [oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_7(t, o), tail_8(t, o))

def tail_6(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 6n, site(), t, lit(), o) == [B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(6n, tile_6(), t, o), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, B.parts([tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 7n, site(), t, lit(), o), [oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_6(t, o), tail_7(t, o))

def tail_5(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 5n, site(), t, lit(), o) == [under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(5n, tile_5(), t, o), under(gate_five()), B.parts([tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 6n, site(), t, lit(), o), [B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_5(t, o), tail_6(t, o))

def tail_4(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 4n, site(), t, lit(), o) == [under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(4n, tile_4(), t, o), under(gate_four()), B.parts([tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 5n, site(), t, lit(), o), [under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_4(t, o), tail_5(t, o))

def tail_3(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 3n, site(), t, lit(), o) == [oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(3n, tile_3(), t, o), oven(t, B.permute(B.row_at(o, 3n), base_d())), B.parts([tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 4n, site(), t, lit(), o), [under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_3(t, o), tail_4(t, o))

def tail_2(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_2(), tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 2n, site(), t, lit(), o) == [receiver(B.permute(B.row_at(o, 2n), base_two())), oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(2n, tile_2(), t, o), receiver(B.permute(B.row_at(o, 2n), base_two())), B.parts([tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 3n, site(), t, lit(), o), [oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_2(t, o), tail_3(t, o))

def tail_1(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_1(), tile_2(), tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 1n, site(), t, lit(), o) == [B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, receiver(B.permute(B.row_at(o, 2n), base_two())), oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(1n, tile_1(), t, o), B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, B.parts([tile_2(), tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 2n, site(), t, lit(), o), [receiver(B.permute(B.row_at(o, 2n), base_two())), oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_1(t, o), tail_2(t, o))

def tail_0(+t: M.Timing, +o: +List<B.Row>) -> {B.parts([tile_0(), tile_1(), tile_2(), tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 0n, site(), t, lit(), o) == [oven(t, B.permute(B.row_at(o, 0n), base_a())), B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, receiver(B.permute(B.row_at(o, 2n), base_two())), oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}] : +List<B.Part>}:
  cons_same(part_at(0n, tile_0(), t, o), oven(t, B.permute(B.row_at(o, 0n), base_a())), B.parts([tile_1(), tile_2(), tile_3(), tile_4(), tile_5(), tile_6(), tile_7(), tile_8(), tile_9(), tile_10(), tile_11(), tile_12(), tile_13(), tile_14(), tile_15()], 1n, site(), t, lit(), o), [B.Track{43003360, True{}, Game.North{}, Some{4n}, False{}}, receiver(B.permute(B.row_at(o, 2n), base_two())), oven(t, B.permute(B.row_at(o, 3n), base_d())), under(gate_four()), under(gate_five()), B.Track{18790482, False{}, Game.West{}, Some{14n}, False{}}, oven(t, B.permute(B.row_at(o, 7n), base_c())), oven(t, B.permute(B.row_at(o, 8n), base_e())), B.Track{18790482, False{}, Game.East{}, Some{15n}, False{}}, B.Fixed{}, sender(B.permute(B.row_at(o, 11n), base_link())), B.Track{18790482, False{}, Game.North{}, Some{1n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}, B.Sink{}], part_0(t, o), tail_1(t, o))

def plant_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +coal: R.Rate, +sand: R.Rate) ->
    {B.compile(B.Job{fed(coal, sand), t, B.Luck{o, u}}) == plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)) : B.Plant}:
  %Equal.sym(B.Site, B.site(fed(coal, sand)), B.Site{site(), feeds(R.per_tick(coal), R.per_tick(sand)), [10n], [11n]}, site_is(coal, sand)) :
    {B.plant_of(_, t, B.Luck{o, u}) == plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)) : B.Plant}
  %Equal.sym(+List<Bool>, B.power(site(), [10n], [11n]), lit(), lit_is()) :
    {B.Plant{B.trays(B.has_tray(site()), B.parts(site(), 0n, site(), t, _, o), site(), o), feeds(R.per_tick(coal), R.per_tick(sand))} == plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)) : B.Plant}
  %Equal.sym(+List<B.Part>, B.parts(site(), 0n, site(), t, lit(), o), parts(t, near(B.Luck{o, u}, 0n, base_a()), near(B.Luck{o, u}, 3n, base_d()), near(B.Luck{o, u}, 7n, base_c()), near(B.Luck{o, u}, 8n, base_e()), near(B.Luck{o, u}, 2n, base_two()), near(B.Luck{o, u}, 11n, base_link())), tail_0(t, o)) :
    {B.Plant{B.trays(B.has_tray(site()), _, site(), o), feeds(R.per_tick(coal), R.per_tick(sand))} == plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)) : B.Plant}
  {==}

def begun(+o: +List<B.Row>, +u: +List<B.Row>, +coal: R.Rate, +sand: R.Rate) ->
    {B.start(B.site(fed(coal, sand)), B.Luck{o, u}, Bool.not(B.placed(fed(coal, sand))) || B.dock_short(B.site(fed(coal, sand)), B.Luck{o, u})) == new_state() : B.State}:
  {==}

# The whole print at the start, for every timing, luck and supply.
def init_is(+t: M.Timing, l: B.Luck, +coal: R.Rate, +sand: R.Rate) ->
    {B.init(B.Job{fed(coal, sand), t, l}) == B.Live{plant(t, l, R.per_tick(coal), R.per_tick(sand)), new_state()} : B.Live}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(B.Plant, B.compile(B.Job{fed(coal, sand), t, B.Luck{o, u}}), plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)), plant_is(t, o, u, coal, sand)) :
        {B.Live{_, B.start(B.site(fed(coal, sand)), B.Luck{o, u}, Bool.not(B.placed(fed(coal, sand))) || B.dock_short(B.site(fed(coal, sand)), B.Luck{o, u}))} == B.Live{plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)), new_state()} : B.Live}
      %Equal.sym(B.State, B.start(B.site(fed(coal, sand)), B.Luck{o, u}, Bool.not(B.placed(fed(coal, sand))) || B.dock_short(B.site(fed(coal, sand)), B.Luck{o, u})), new_state(), begun(o, u, coal, sand)) :
        {B.Live{plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)), _} == B.Live{plant(t, B.Luck{o, u}, R.per_tick(coal), R.per_tick(sand)), new_state()} : B.Live}
      {==}
