WAYS={2:'0W 3N 8S',3:'0W 1N 2S 6E',4:'0S 1E 5N 9W',6:'3W 7E',7:'6W',8:'2N'}
NM=dict(N='North',S='South',E='East',W='West')
ways=lambda s:'['+', '.join(f"B.Way{{{x[:-1]}n, Game.{NM[x[-1]]}{{}}}}" for x in s.split())+']'
o='''import Base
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
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GateStock.bend as St
import ./Law.bend as L
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x3 print for two smelters (GatePrint.bend) runs and keeps running from 30/19
# to 2 silicon a second. Written by explore/gate/gen, along the print for three.
#
#     O N B B       smelters: 0 (A) bottom left, 1 (B) top middle
#     A A B B  <- K 2: conveyor north, sand; 3: underflow gate (G); 4: conveyor west (O)
#     A A C G K     6: titanium west, coal; 7, 8: empty conveyors behind 6 and 2; 9: sink
#         ^
# (The rows are drawn loosely: see GatePrint.two for the places.)

# ---- What it compiles to ----

'''
o+=f'''def base_a() -> +List<B.Way>:
  {ways('1N 2E 3E 4N')}

def base_b() -> +List<B.Way>:
  {ways('0S 3S 4W 5W')}

# The neighbours of smelter k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def gate(+k: B.Valve, +near: B.Four) -> B.Part:
  B.Gate{{k, None{{}}, near}}

def belt(+s: U32, +r: Game.Rot, +to: Nat, +aligned: Bool) -> B.Part:
  B.Track{{s, False{{}}, r, Some{{to}}, aligned}}

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [B.Oven{{True{{}}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}}, B.Oven{{True{{}}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}},
   belt(slow(), Game.North{{}}, 3n, False{{}}), gate(B.Under{{}}, B.Four{{Some{{6n}}, Some{{1n}}, Some{{0n}}, Some{{2n}}}}), belt(slow(), Game.West{{}}, 9n, False{{}}), B.Fixed{{}},
   belt(fast(), Game.West{{}}, 3n, False{{}}), belt(slow(), Game.West{{}}, 6n, True{{}}), belt(slow(), Game.North{{}}, 2n, True{{}}), B.Sink{{}}]

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(parts(t, l), Some{{6n}}, Game.West{{}}, 7n, coal, Some{{2n}}, Game.North{{}}, 8n, sand)

def new_smelt() -> B.Cell:
  B.Smelt{{0n, 0n, 0n, 0, 0n}}

def new_flips() -> B.Cell:
  B.Flips{{False{{}}, False{{}}, False{{}}, False{{}}}}

def new_belt() -> B.Cell:
  B.Belt{{M.Empty{{}}, M.one(), 0n}}

def new_state() -> B.State:
  B.State{{[new_smelt(), new_smelt(), new_belt(), new_flips(), new_belt(), B.Still{{}}, new_belt(), new_belt(), new_belt(), B.Still{{}}],
    [0n, 1n, 2n, 4n, 6n, 7n, 8n, 9n], [0n, 0n], 0n, False{{}}, False{{}}}}
'''
start='''import Base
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

'''
start+=f'''# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def site() -> +List<B.Tile>:
  [B.Tile{{B.Smelter{{}}, 4n, 4n, Game.East{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Smelter{{}}, 5n, 6n, Game.East{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Conveyor{{}}, 6n, 4n, Game.North{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Underflow{{}}, 6n, 5n, Game.East{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Conveyor{{}}, 4n, 6n, Game.West{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Node{{}}, 4n, 7n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{4n, 4n}}]}},
   B.Tile{{B.Titanium{{}}, 7n, 5n, Game.West{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Conveyor{{}}, 8n, 5n, Game.West{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Conveyor{{}}, 6n, 3n, Game.North{{}}, None{{}}, None{{}}, []}},
   B.Tile{{B.Void{{}}, 3n, 6n, Game.West{{}}, None{{}}, None{{}}, []}}]

def road(+s: U32, +r: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{{}}, r, B.pick4(x, r), site())

# The start, with the sides of the gates and belts as they are looked up.
def raw(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate, +x2: B.Four, +x3: B.Four, +x4: B.Four, +x6: B.Four, +x7: B.Four, +x8: B.Four) -> B.Live:
  B.Live{{Be.fed_plant([B.Oven{{True{{}}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}}, B.Oven{{True{{}}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}},
     road(slow(), Game.North{{}}, x2), gate(B.Under{{}}, x3), road(slow(), Game.West{{}}, x4), B.Fixed{{}}, road(fast(), Game.West{{}}, x6), road(slow(), Game.West{{}}, x7),
     road(slow(), Game.North{{}}, x8), B.Sink{{}}],
    Some{{6n}}, Game.West{{}}, 7n, c, Some{{2n}}, Game.North{{}}, 8n, s), new_state()}}

def raw_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
'''
ks=[2,3,4,6,7,8]
out,o=o,start
lk=lambda k:f"B.four(B.permute(B.row_at(o, {k}n), {ways(WAYS[k])}))"
dn=lambda k:f"B.four({ways(WAYS[k])})"
def st(i,hole=None): return '    {raw(t, B.Luck{o, u}, c, s, '+', '.join(('_' if j==hole else (dn(k) if j<i else lk(k))) for j,k in enumerate(ks))+') == B.Live{plant(t, B.Luck{o, u}, c, s), new_state()} : B.Live}'
o+=st(0)+':\n'
for i,k in enumerate(ks):
    o+=f"  %Equal.sym(B.Four, {lk(k)}, {dn(k)}, Lu.sides_same(B.row_at(o, {k}n), {ways(WAYS[k])}, {{==}})) :\n{st(i,i)}\n"
o+='''  {==}

# The whole print at the start, for every timing, luck and supply.
def init_is(t: M.Timing, l: B.Luck, +coal: R.Rate, +sand: R.Rate) ->
    {B.init(B.Job{Tb.made(Gp.two(), coal, sand), t, l}) == B.Live{plant(t, l, R.per_tick(coal), R.per_tick(sand)), new_state()} : B.Live}:
  match t l:
    case M.Float{} B.Luck{+o, +u}:
      raw_is(M.Float{}, o, u, R.per_tick(coal), R.per_tick(sand))
    case M.Nominal{} B.Luck{+o, +u}:
      raw_is(M.Nominal{}, o, u, R.per_tick(coal), R.per_tick(sand))
'''
open('ghead.bend','w').write(out)
import re
for n in ('near','base_a','base_b','gate','slow','fast','plant','new_state'): o=re.sub(r'(?<![\w.])'+n+r'\(','Gr.'+n+'(',o)
open('gstart.bend','w').write(o)
