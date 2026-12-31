import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./SurgeBeat.bend as Be
import ./SurgeOne.bend as On

# The 6x4 for two surge smelters on the tick model of GenBlocks.bend.
#
#     N L V . . .      A, B  smelters (blocks 0 and 1), A on the left
#     A A A B B B      G  overflow gate (2): silicon from the south
#     A A A B B B      T  sorter for titanium (3): copper from the south, titanium from the east
#     A A A B B B      V  overflow gate (4): lead from the north, and both smelters' way out
#     . . . G T <      L  sorter for lead (5): the outlet, to the north.  N  power node (6)
#                      <  armored conveyor (7) with the titanium, part of the print
#
# (In the print the two rows of gates share the smelters' rows: A is at (0,0), B at (3,1).)
# Blocks 8, 9 and 10 are the titanium belts outside with copper, lead and silicon, 11
# the conveyor behind L, 12 to 15 the belts that the supply stands on, 16 the sink.
# Copper, lead and titanium go to A while it takes them, else to B; silicon to B first.
# Written by explore/surge/gen/gen_pair.py.

# A smelter: copper, lead, titanium, silicon, finished surge alloy, the craft's progress, the turn.
type Mx is Data:
  Mx{c: Nat, a: Nat, d: Nat, s: Nat, k: Nat, p: U32, tn: Nat}

def quick() -> U32:
  43003360

def four(e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>) -> B.Four:
  B.Four{e, n, w, s}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{c, a, d, s, k, p, tn}:
      G.Craft{Rs.surge_smelter(), [c, a, d, s, k], p, tn}

def flips() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(X0: Mx, X1: Mx, C: On.Bt, L: On.Bt, I: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, j: Nat) -> +List<G.Cell>:
  [mix(X0), mix(X1), flips(), flips(), flips(), flips(), G.Still{}, On.belt(2n, I), On.belt(0n, C), On.belt(1n, L), On.belt(3n, S), On.belt(4n, O), On.bare(x), On.bare(y), On.bare(z), On.bare(j), G.Still{}]

def work(X0: Mx, X1: Mx, C: On.Bt, L: On.Bt, I: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat, z: Nat, j: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(X0, X1, C, L, I, S, O, x, y, z, j), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.North{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.South{}}]

def near(+cs: +List<Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(cs, ws)

# ca, cb: the neighbour orders of the two smelters.
def parts(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>) -> +List<G.Part>:
  [G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(ca, sides_a())},
   G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(cb, sides_b())},
   G.Gate{B.Over{}, None{}, four(Some{3n}, Some{1n}, Some{0n}, Some{10n})},
   G.Gate{B.Sort{}, Some{2n}, four(Some{7n}, Some{1n}, Some{2n}, Some{8n})},
   G.Gate{B.Over{}, None{}, four(Some{1n}, Some{9n}, Some{5n}, Some{0n})},
   G.Gate{B.Sort{}, Some{1n}, four(Some{4n}, Some{11n}, Some{6n}, Some{0n})},
   G.Fixed{},
   G.Track{quick(), True{}, Game.West{}, Some{3n}, False{}},
   G.Track{quick(), False{}, Game.North{}, Some{3n}, False{}},
   G.Track{quick(), False{}, Game.South{}, Some{4n}, False{}},
   G.Track{quick(), False{}, Game.North{}, Some{2n}, False{}},
   G.Track{On.slow(), False{}, Game.North{}, Some{16n}, False{}},
   G.Track{On.slow(), False{}, Game.North{}, Some{8n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{9n}, True{}},
   G.Track{On.slow(), False{}, Game.West{}, Some{7n}, True{}},
   G.Track{On.slow(), False{}, Game.North{}, Some{10n}, True{}},
   G.Sink{4n}]
