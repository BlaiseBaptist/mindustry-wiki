import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./PulvManyRoll.bend as Ro
import ./PyraGate.bend as Ga
import ./PyraLine.bend as Li

# Four pulverizers in 4 by 2: the print and its states. Written by
# explore/pulver/many/proof/pre.py from ManyFour.src.
#
#   P g i P     g: the underflow gate that takes the scrap from the north
#   P s P n     i: inverted sorter set to sand, sand leaves to the north
#               s: unset sorter, sand leaves to the south. n: the node
#
# Blocks 0 to 3 are the pulverizers (two below, two above), 4 is s, 5 n, 6 g,
# 7 i, 8 the belt outside that brings scrap, 9 and 10 the belts outside that
# take sand to the south and the north, 11 the belt before 8 (always empty: the
# feed holds the scrap itself), 12 and 13 take the sand.

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def near0() -> +List<B.Way>:
  [way(4n, Game.East{}), way(2n, Game.North{})]
def near1() -> +List<B.Way>:
  [way(4n, Game.West{}), way(5n, Game.East{}), way(7n, Game.North{})]
def near2() -> +List<B.Way>:
  [way(6n, Game.East{}), way(0n, Game.South{})]
def near3() -> +List<B.Way>:
  [way(7n, Game.West{}), way(5n, Game.South{})]

def cook_part(+t: M.Timing, +ws: +List<B.Way>, +cs: +List<Nat>) -> G.Part:
  G.Oven{True{}, True{}, C.gain(t), C.full(t), B.permute(cs, ws)}

# c0 to c3: the orders in which the pulverizers ask their neighbours.
def parts(+t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>) -> +List<G.Part>:
  [cook_part(t, near0(), c0), cook_part(t, near1(), c1), cook_part(t, near2(), c2), cook_part(t, near3(), c3),
    G.Gate{B.Sort{}, None{}, B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}}, G.Fixed{},
    G.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}},
    G.Gate{B.Invert{}, Some{0n}, B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}},
    G.Track{sp, False{}, Game.South{}, Some{6n}, False{}}, G.Track{s2, False{}, Game.South{}, Some{12n}, False{}}, G.Track{s2, False{}, Game.North{}, Some{13n}, False{}},
    G.Track{s2, False{}, Game.South{}, Some{8n}, True{}}, G.Sink{0n}, G.Sink{0n}]

# A pulverizer: its scrap, progress and next neighbour.
type Mill is Data:
  Mill{a: Nat, p: U32, turn: Nat}

# A belt: where its items are, the place of the last at the belt's last turn, and its rest.
type Band is Data:
  Band{b: Li.Pos, low: U32, nap: Nat}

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

def still(+nap: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), nap}

# ks, kn: the sand kept in the pair below and above.
def cells(+m0: Mill, +m1: Mill, +m2: Mill, +m3: Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: Band, +bs: Band, +bn: Band, +nb: Nat) -> +List<G.Cell>:
  [mill(ks, m0), mill(Pa.flip(ks), m1), mill(kn, m2), mill(Pa.flip(kn), m3), flips(fs), G.Still{}, flips(fg), flips(fi), band(1n, bi), band(0n, bs), band(0n, bn), still(nb), G.Still{}, G.Still{}]

def work(+m0: Mill, +m1: Mill, +m2: Mill, +m3: Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: Band, +bs: Band, +bn: Band, +nb: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> G.Work:
  G.Work{cells(m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb), done, todo, sold, False{}, False{}}
