import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PyraLine.bend as Li

# Three pulverizers in 7 by 1: the print and its states. Written by explore/pulver/proof/pre.py from tri.src.
#
#   n P s P u P c    s: unset sorter, scrap comes in from the north, sand leaves to the south
#                    u: unloader set to scrap. c: conveyor to the south. n: the node
#
# Blocks 0 to 2 are the pulverizers from the west, 3 is s, 4 u, 5 c, 6 n, 7 the belt
# outside that brings scrap, 8 the belt outside that takes sand from s, 9 the belt before 7
# (always empty: the feed holds the scrap itself), 10 and 11 take the sand of 8 and c.

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def near0() -> +List<B.Way>:
  [way(3n, Game.East{}), way(6n, Game.West{})]
def near1() -> +List<B.Way>:
  [way(3n, Game.West{}), way(4n, Game.East{})]
def near2() -> +List<B.Way>:
  [way(4n, Game.West{}), way(5n, Game.East{})]

def cook_part(+t: M.Timing, +ws: +List<B.Way>, +cs: +List<Nat>) -> G.Part:
  G.Oven{True{}, True{}, C.gain(t), C.full(t), B.permute(cs, ws)}

# What the unloader counts, and when it is due: each tick adds unit.
def unit(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      2097152
    case M.Nominal{}:
      11

def due(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      11439011
    case M.Nominal{}:
      60

def grain() -> G.Grain:
  G.grain_of(Rs.sand())

# c0 to c2: the orders in which the pulverizers ask their neighbours.
def parts(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>) -> +List<G.Part>:
  [cook_part(t, near0(), c0), cook_part(t, near1(), c1), cook_part(t, near2(), c2),
    G.Gate{B.Sort{}, None{}, B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}},
    G.Lifter{Some{1n}, 2n, grain(), unit(t), due(t)},
    G.Track{s2, False{}, Game.South{}, Some{11n}, False{}}, G.Fixed{},
    G.Track{sp, False{}, Game.South{}, Some{3n}, False{}}, G.Track{s2, False{}, Game.South{}, Some{10n}, False{}},
    G.Track{s2, False{}, Game.South{}, Some{7n}, True{}}, G.Sink{0n}, G.Sink{0n}]

# A pulverizer: its scrap, progress and next neighbour.
type Mill is Data:
  Mill{a: Nat, p: U32, turn: Nat}

# A belt: where its items are, the place of the last at the belt's last turn, and its rest.
type Band is Data:
  Band{b: Li.Pos, low: U32, nap: Nat}

# The unloader: its timer, and its two neighbours in the order of their last use. west: the
# one to the west comes first. u, v: their counters, in this order.
type Lift is Data:
  Lift{timer: U32, west: Bool, u: Nat, v: Nat}

def mill(s: Pa.Kept, x: Mill) -> G.Cell:
  match x:
    case Mill{+a, +p, +turn}:
      Co.oven(s, a, p, turn)

def band(+i: Nat, x: Band) -> G.Cell:
  match x:
    case Band{b, +low, +nap}:
      Ro.belt(i, b, low, nap)

def flips(x: B.Sides) -> G.Cell:
  match x:
    case B.Sides{e, n, w, s}:
      G.Flips{e, n, w, s}

def pals(west: Bool, u: Nat, v: Nat) -> +List<B.Partner>:
  match west:
    case True{}:
      [B.Partner{1n, Game.West{}, u}, B.Partner{2n, Game.East{}, v}]
    case False{}:
      [B.Partner{2n, Game.East{}, u}, B.Partner{1n, Game.West{}, v}]

def lift(x: Lift) -> G.Cell:
  match x:
    case Lift{timer, west, u, v}:
      G.Lift{timer, 1n, pals(west, u, v)}

def still(+nap: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), nap}

# ks: the sand kept by the first two, which share belt 8. The third never keeps any.
def cells(+m0: Mill, +m1: Mill, +m2: Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: Lift, +bc: Band, +bi: Band, +bs: Band, +nb: Nat) -> +List<G.Cell>:
  [mill(ks, m0), mill(Pa.flip(ks), m1), mill(Pa.Free{True{}}, m2), flips(fs), lift(lf), band(0n, bc), G.Still{}, band(1n, bi), band(0n, bs), still(nb), G.Still{}, G.Still{}]

def work(+m0: Mill, +m1: Mill, +m2: Mill, +ks: Pa.Kept, +fs: B.Sides, +lf: Lift, +bc: Band, +bi: Band, +bs: Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> G.Work:
  G.Work{cells(m0, m1, m2, ks, fs, lf, bc, bi, bs, nb), done, todo, sold, False{}, False{}}
