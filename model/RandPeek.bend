import Base
import ./FourRuns.bend as F
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandPair.bend as Pair
import ./RandQuiet.bend as Q

# What explore/random/table/table.mjs runs to write the tables; nothing here is a proof.
def first(t: M.Timing, o: F.Two, print: Bool, +g: Nat) -> X.Live:
  match print:
    case True{}:
      O.sorted_start(t, o, g)
    case False{}:
      O.mixed_start(t, o)

def once(+ss: +List<L.Sort>, x: X.Live) -> Q.Out:
  Q.play(1n, ss, Q.Out{x, L.zero(), True{}})

def quiet(+ss: +List<L.Sort>, x: X.Live) -> Q.Out:
  Q.play(34n, ss, Q.Out{x, L.zero(), True{}})

def tour(+ss: +List<L.Sort>, +rolls: +List<Nat>, o: Q.Out) -> Q.Out:
  Q.last(ss, rolls, o)

def pair(+t: M.Timing, o: F.Two) -> X.Live:
  Pair.start(t, o)

def main() -> X.Live:
  first(M.Float{}, F.T12{}, True{}, 0n)
