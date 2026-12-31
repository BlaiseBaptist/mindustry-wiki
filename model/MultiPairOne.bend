import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenWetRecipes.bend as Ws
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiCruOne.bend as Cu
import ./MultiOne.bend as On
import ./PyraLine.bend as Li

# The 6x4 for two multi-presses (tests/model/two-presses.bend) on the tick model of
# GenBlocks.bend, in short form. Written by explore/multi/gen_pair_one.py.
#
#     O N U B B B      A, B  multi-presses (blocks 0 and 1)
#     A A A B B B      U  overflow gate (2): coal from the north
#     A A A B B B      N  node (3)
#     A A A w Q        O  conveyor north (4): A's graphite.   Q  conveyor south (5): B's
#                      w  liquid router, not in the item model
#
# Block 6 is the titanium belt outside that brings coal, 7 the belt the supply
# stands on, 8 and 9 the sinks behind O and Q. Coal goes to A while it has less
# than 20, else to B. Items: 0 graphite, 1 coal.

# Coal in the press, progress, where it looks first for a way out.
type Kt is Data:
  Kt{a: Nat, p: U32, tn: Nat}

def pot(x: Kt) -> G.Cell:
  match x:
    case Kt{a, p, tn}:
      G.Craft{Ws.multi_press(), [0n, a], p, tn}

def cells(a: Kt, b: Kt, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat) -> +List<G.Cell>:
  [pot(a), pot(b), G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, On.belt(0n, O), On.belt(0n, Q), On.belt(1n, C), Cu.bare(z), G.Still{}, G.Still{}]

def work(a: Kt, b: Kt, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(a, b, O, Q, C, z), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{5n, Game.South{}}]

def round2() -> B.Four:
  On.four(Some{1n}, Some{6n}, Some{3n}, Some{0n})

# late: whether power comes with the second tick only. ca, cb: the presses' neighbour orders.
def parts(tm: M.Timing, +late: Bool, ca: +List<Nat>, cb: +List<Nat>) -> +List<G.Part>:
  +tm = tm
  [G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(ca, sides_a())}, G.Oven{True{}, late, Ck.gain(tm), Ck.full(tm), B.permute(cb, sides_b())}, G.Gate{B.Over{}, None{}, round2()}, G.Fixed{},
   G.Track{On.slow(), False{}, Game.North{}, Some{8n}, False{}}, G.Track{On.slow(), False{}, Game.South{}, Some{9n}, False{}}, G.Track{On.quick(), False{}, Game.South{}, Some{2n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{6n}, True{}}, G.Sink{0n}, G.Sink{0n}]
