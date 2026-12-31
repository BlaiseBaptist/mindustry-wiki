import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T

# The 4x3 for two pyratite mixers on the tick model of GenBlocks.bend.
#
#     S G A A      A, B  mixers (blocks 0 and 1)
#     B B A A      S  sorter for coal (3): lead from the north, coal from the west
#     B B V N      G  overflow gate (4): sand from the north. V  overflow gate (2): both mixers' way out
#
# Blocks 6, 7 and 8 are the titanium belts outside with lead, sand and coal, 9 the
# conveyor behind V, 10 to 12 the belts that the supply stands on, 13 the sink.
# Lead and coal go to A while it takes them, else to B; sand to B first.
# Written by explore/pyratite/gen_pair.py.

# A mixer: lead, sand, coal, finished pyratite, the craft's progress, the turn.
type Mx is Data:
  Mx{a: Nat, s: Nat, c: Nat, k: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a, s, c, k, p, tn}:
      G.Craft{Rs.pyratite_mixer(), [a, s, c, k], p, tn}

def flips() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat) -> +List<G.Cell>:
  [mix(X), mix(Y), flips(), flips(), flips(), G.Still{}, On.belt(0n, L), On.belt(1n, S), On.belt(2n, C), On.belt(3n, O), On.bare(x), On.bare(y), On.bare(z), G.Still{}]

def work(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(X, Y, L, S, C, O, x, y, z), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]

def near(+cs: +List<Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(cs, ws)

# ca, cb: the neighbour orders of the two mixers.
def parts(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>) -> +List<G.Part>:
  [G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(ca, sides_a())},
   G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(cb, sides_b())},
   G.Gate{B.Over{}, None{}, On.four(Some{5n}, Some{0n}, Some{1n}, Some{9n})},
   G.Gate{B.Sort{}, Some{2n}, On.four(Some{4n}, Some{6n}, Some{8n}, Some{1n})},
   G.Gate{B.Over{}, None{}, On.four(Some{0n}, Some{7n}, Some{3n}, Some{1n})},
   G.Fixed{},
   G.Track{On.quick(), False{}, Game.South{}, Some{3n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{4n}, False{}},
   G.Track{On.quick(), False{}, Game.East{}, Some{3n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{13n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{6n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{7n}, True{}},
   G.Track{On.slow(), False{}, Game.East{}, Some{8n}, True{}},
   G.Sink{3n}]
