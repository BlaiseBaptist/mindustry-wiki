import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./PyraOut.bend as Ou
import ./Timing.bend as T

# The 4x3 for two phase fabric weavers on the tick model of GenBlocks.bend.
#
#     S G A A      A, B  weavers (blocks 0 and 1)
#     B B A A      S  sorter set to phase fabric (3): sand from the north
#     B B V N      G  overflow gate (4): thorium from the north. V  overflow gate (2): both weavers' way out
#
# Blocks 6 and 7 are the titanium belts outside with sand and thorium, 8 the
# conveyor behind V, 9 and 10 the belts that the supply stands on, 11 the sink.
# Sand goes to A while it takes it, else to B; thorium to B first.
# Written by explore/phase/gen_pair.py.

# A weaver: sand, thorium, finished phase fabric, the craft's progress, the turn.
type Mx is Data:
  Mx{a: Nat, s: Nat, k: Nat, p: U32, tn: Nat}

def mix(x: Mx) -> G.Cell:
  match x:
    case Mx{a, s, k, p, tn}:
      G.Craft{Rs.phase_weaver(), [a, s, k], p, tn}

def four(e: Maybe<&2, Nat>, n: Maybe<&2, Nat>, w: Maybe<&2, Nat>, s: Maybe<&2, Nat>) -> B.Four:
  B.Four{e, n, w, s}

def flips() -> G.Cell:
  G.Flips{False{}, False{}, False{}, False{}}

def cells(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat) -> +List<G.Cell>:
  [mix(X), mix(Y), flips(), flips(), flips(), G.Still{}, On.belt(0n, L), On.belt(1n, S), On.belt(2n, O), On.bare(x), On.bare(y), G.Still{}]

def work(X: Mx, Y: Mx, L: On.Bt, S: On.Bt, O: On.Bt, x: Nat, y: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat) -> G.Work:
  G.Work{cells(X, Y, L, S, O, x, y), done, todo, sold, False{}, False{}}

def sides_a() -> +List<B.Way>:
  [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{4n, Game.North{}}]

def near(+cs: +List<Nat>, ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(cs, ws)

# ca, cb: the neighbour orders of the two weavers.
def parts(+tm: M.Timing, +late: Bool, +ca: +List<Nat>, +cb: +List<Nat>) -> +List<G.Part>:
  [G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(ca, sides_a())},
   G.Oven{True{}, late, Be.gain(tm), Be.full(tm), near(cb, sides_b())},
   G.Gate{B.Over{}, None{}, four(Some{5n}, Some{0n}, Some{1n}, Some{8n})},
   G.Gate{B.Sort{}, Some{2n}, four(Some{4n}, Some{6n}, None{}, Some{1n})},
   G.Gate{B.Over{}, None{}, four(Some{0n}, Some{7n}, Some{3n}, Some{1n})},
   G.Fixed{},
   G.Track{On.quick(), False{}, Game.South{}, Some{3n}, False{}},
   G.Track{On.quick(), False{}, Game.South{}, Some{4n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{11n}, False{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{6n}, True{}},
   G.Track{On.slow(), False{}, Game.South{}, Some{7n}, True{}},
   G.Sink{2n}]
