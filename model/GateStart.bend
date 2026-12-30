import Base
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./GatePrint.bend as Gp
import ./GateRuns.bend as Gr
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb

# The print of GatePrint.bend starts as the plant and the state of GateRuns.bend, for every
# timing, luck and supply. Written by explore/gate/gen/ghead.py.

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def site() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 5n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 6n, 4n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 4n, 6n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Node{}, 4n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}]},
   B.Tile{B.Titanium{}, 7n, 5n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 8n, 5n, Game.West{}, None{}, None{}, []},
   B.Tile{B.Conveyor{}, 6n, 3n, Game.North{}, None{}, None{}, []},
   B.Tile{B.Void{}, 3n, 6n, Game.West{}, None{}, None{}, []}]

def road(+s: U32, +r: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{}, r, B.pick4(x, r), site())

# The start, with the sides of the gates and belts as they are looked up.
def raw(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +x2: B.Four, +x3: B.Four, +x4: B.Four, +x6: B.Four, +x7: B.Four, +x8: B.Four) -> B.Live:
  B.Live{Be.fed_plant([B.Oven{True{}, Cr.gain(t), Cr.full(t), Gr.near(l, 0n, Gr.base_a())}, B.Oven{True{}, Cr.gain(t), Cr.full(t), Gr.near(l, 1n, Gr.base_b())},
     road(Gr.slow(), Game.North{}, x2), Gr.gate(B.Under{}, x3), road(Gr.slow(), Game.West{}, x4), B.Fixed{}, road(Gr.fast(), Game.West{}, x6), road(Gr.slow(), Game.West{}, x7),
     road(Gr.slow(), Game.North{}, x8), B.Sink{}],
    Some{6n}, Game.West{}, 7n, c, Some{2n}, Game.North{}, 8n, s), Gr.new_state()}

def raw_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {raw(t, B.Luck{o, u}, c, s, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}])), B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}]))) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}:
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}]), Lu.sides_same(B.row_at(o, 2n), [B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, _, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}])), B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}]))) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}]))) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}])), B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}]))) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}])), B.four([B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}]), _, B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.West{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}]))) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [B.Way{6n, Game.West{}}])), B.four([B.Way{6n, Game.West{}}]), Lu.sides_same(B.row_at(o, 7n), [B.Way{6n, Game.West{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}]))) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}
  %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{2n, Game.North{}}])), B.four([B.Way{2n, Game.North{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{2n, Game.North{}}], {==})) :
    {raw(t, B.Luck{o, u}, c, s, B.four([B.Way{0n, Game.West{}}, B.Way{3n, Game.North{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}]), B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}]), B.four([B.Way{3n, Game.West{}}, B.Way{7n, Game.East{}}]), B.four([B.Way{6n, Game.West{}}]), _) == B.Live{Gr.plant(t, B.Luck{o, u}, c, s), Gr.new_state()} : B.Live}
  {==}

# The whole print at the start, for every timing, luck and supply.
def init_is(t: M.Timing, l: B.Luck, +coal: R.Rate, +sand: R.Rate) ->
    {B.init(B.Job{Tb.made(Gp.two(), coal, sand), t, l}) == B.Live{Gr.plant(t, l, R.per_tick(coal), R.per_tick(sand)), Gr.new_state()} : B.Live}:
  match t l:
    case M.Float{} B.Luck{+o, +u}:
      raw_is(M.Float{}, o, u, R.per_tick(coal), R.per_tick(sand))
    case M.Nominal{} B.Luck{+o, +u}:
      raw_is(M.Nominal{}, o, u, R.per_tick(coal), R.per_tick(sand))
