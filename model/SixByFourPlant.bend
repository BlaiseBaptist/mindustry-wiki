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
def site() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Armored{}, 6n, 4n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Phase{}, 7n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Underflow{}, 7n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 4n, 6n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 5n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 7n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 9n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 4n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{8n, 4n}, Game.Link{7n, 6n}]},
   B.Tile{B.Phase{}, 7n, 2n, Game.North{}, None{}, Some{Game.Link{7n, 4n}}, []},
   B.Tile{B.Conveyor{}, 6n, 3n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 7n, 1n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Void{}, 3n, 6n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Void{}, 10n, 6n, Game.East{}, None{}, None{}, []}]

def road(+s: U32, +armored: Bool, +rot: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, armored, rot, B.pick4(x, rot), site())

# The start, with the sides of the gates and belts as they are looked up.
def raw(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +x1: B.Four, +x4: B.Four, +x5: B.Four, +x6: B.Four, +x9: B.Four, +x12: B.Four, +x13: B.Four) -> B.Live:
  B.Live{Be.fed_plant([oven(t, near(l, 0n, base_a())), road(fast(), True{}, Game.North{}, x1), receiver(near(l, 2n, base_two())),
     oven(t, near(l, 3n, base_d())), under(x4), under(x5), road(slow(), False{}, Game.West{}, x6), oven(t, near(l, 7n, base_c())),
     oven(t, near(l, 8n, base_e())), road(slow(), False{}, Game.East{}, x9), B.Fixed{}, sender(near(l, 11n, base_link())),
     road(slow(), False{}, Game.North{}, x12), road(slow(), False{}, Game.North{}, x13), B.Sink{}, B.Sink{}],
    Some{1n}, Game.North{}, 12n, c, Some{11n}, Game.North{}, 13n, s), new_state()}

def raw_same(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +x1: B.Four, +x4: B.Four, +x5: B.Four, +x6: B.Four, +x9: B.Four, +x12: B.Four, +x13: B.Four, +y1: B.Four, +y4: B.Four, +y5: B.Four, +y6: B.Four, +y9: B.Four, +y12: B.Four, +y13: B.Four,
  +e1: {x1 == y1 : B.Four}, +e4: {x4 == y4 : B.Four}, +e5: {x5 == y5 : B.Four}, +e6: {x6 == y6 : B.Four}, +e9: {x9 == y9 : B.Four}, +e12: {x12 == y12 : B.Four}, +e13: {x13 == y13 : B.Four}) ->
    {raw(t, l, c, s, x1, x4, x5, x6, x9, x12, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}:
  %Equal.sym(B.Four, x1, y1, e1) : {raw(t, l, c, s, _, x4, x5, x6, x9, x12, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  %Equal.sym(B.Four, x4, y4, e4) : {raw(t, l, c, s, y1, _, x5, x6, x9, x12, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  %Equal.sym(B.Four, x5, y5, e5) : {raw(t, l, c, s, y1, y4, _, x6, x9, x12, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  %Equal.sym(B.Four, x6, y6, e6) : {raw(t, l, c, s, y1, y4, y5, _, x9, x12, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  %Equal.sym(B.Four, x9, y9, e9) : {raw(t, l, c, s, y1, y4, y5, y6, _, x12, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  %Equal.sym(B.Four, x12, y12, e12) : {raw(t, l, c, s, y1, y4, y5, y6, y9, _, x13) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  %Equal.sym(B.Four, x13, y13, e13) : {raw(t, l, c, s, y1, y4, y5, y6, y9, y12, _) == raw(t, l, c, s, y1, y4, y5, y6, y9, y12, y13) : B.Live}
  {==}

def raw_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {raw(t, B.Luck{o, u}, c, s,
      B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}])),
      B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])),
      B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}])),
      B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}])),
      B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}])),
      B.four(B.permute(B.row_at(o, 12n), [B.Way{1n, Game.North{}}])),
      B.four(B.permute(B.row_at(o, 13n), [B.Way{11n, Game.North{}}]))) ==
      B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}:
  raw_same(t, B.Luck{o, u}, c, s,
    B.four(B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}])),
    B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])),
    B.four(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}])),
    B.four(B.permute(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}])),
    B.four(B.permute(B.row_at(o, 9n), [B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}])),
    B.four(B.permute(B.row_at(o, 12n), [B.Way{1n, Game.North{}}])),
    B.four(B.permute(B.row_at(o, 13n), [B.Way{11n, Game.North{}}])),
    B.four([B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}]),
    B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}]),
    B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}]),
    B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}]),
    B.four([B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}]),
    B.four([B.Way{1n, Game.North{}}]),
    B.four([B.Way{11n, Game.North{}}]),
    Lu.sides_same(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{12n, Game.South{}}], {==}),
    Lu.sides_same(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}], {==}),
    Lu.sides_same(B.row_at(o, 5n), [B.Way{2n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.North{}}], {==}),
    Lu.sides_same(B.row_at(o, 6n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{14n, Game.West{}}], {==}),
    Lu.sides_same(B.row_at(o, 9n), [B.Way{3n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{15n, Game.East{}}], {==}),
    Lu.sides_same(B.row_at(o, 12n), [B.Way{1n, Game.North{}}], {==}),
    Lu.sides_same(B.row_at(o, 13n), [B.Way{11n, Game.North{}}], {==}))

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

# The whole print at the start, for every timing, luck and supply.
def init_is(t: M.Timing, l: B.Luck, +coal: R.Rate, +sand: R.Rate) ->
    {B.init(B.Job{fed(coal, sand), t, l}) == B.Live{plant(t, l, R.per_tick(coal), R.per_tick(sand)), new_state()} : B.Live}:
  match t l:
    case M.Float{} B.Luck{+o, +u}:
      raw_is(M.Float{}, o, u, R.per_tick(coal), R.per_tick(sand))
    case M.Nominal{} B.Luck{+o, +u}:
      raw_is(M.Nominal{}, o, u, R.per_tick(coal), R.per_tick(sand))
