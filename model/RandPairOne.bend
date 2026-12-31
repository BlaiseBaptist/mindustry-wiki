import Base
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandPair.bend as P
import ./RandPairF1.bend as F1
import ./RandPairF2.bend as F2
import ./RandPairN1.bend as N1
import ./RandPairN2.bend as N2
import ./Rate.bend as R

# The mixed print for two separators, 6x2, meets the law of RandLaw: for every arrival (it has
# only slag), every sequence of draws, every neighbour order and both timings both machines work
# at full speed and all they draw comes out.

def plan() -> L.Plan:
  L.Plan{W.Wet{P.pair(), [W.Laid{W.Hub{}, 2n, 0n, Game.East{}, None{}}], [W.Source{2n, 0n, Game.South{}, R.Rate{8n, 0n}}]}, [L.Any{}]}

def sorts() -> +List<L.Sort>:
  [L.Any{}]

# How far it may be behind.
def late(+r: R.Rate) -> Nat:
  C.lag(R.num(r), 35n, 1n, 18n)

law legal:
  M.Yes(L.legal(P.ask(), plan(), 1n))
def legal():
  {==}

def all_runs(t: M.Timing, o: F.Two, +r: R.Rate, +n: Nat, +can: P.Can(r, n), +w: +List<L.Day>) -> L.Behind(r, n, late(r), w, L.total(w, P.start(t, o), sorts())):
  match t o:
    case M.Float{} F.T12{}:
      F1.runs(r, n, can, w)
    case M.Float{} F.T21{}:
      F2.runs(r, n, can, w)
    case M.Nominal{} F.T12{}:
      N1.runs(r, n, can, w)
    case M.Nominal{} F.T21{}:
      N2.runs(r, n, can, w)

def from_start(+t: M.Timing, +x: X.Live, s: O.Starts(x, o => P.start(t, o)), +r: R.Rate, +n: Nat, +can: P.Can(r, n), +w: +List<L.Day>) -> L.Behind(r, n, late(r), w, L.total(w, x, sorts())):
  (o, e) = s
  +p = o
  %Equal.sym(X.Live, x, P.start(t, p), e) : L.Behind(r, n, late(r), w, L.total(w, _, sorts()))
  all_runs(t, p, r, n, can, w)

# At every rate that n copies can do.
def keeps_at(+t: M.Timing, +l: B.Luck, +r: R.Rate, +n: Nat, +can: P.Can(r, n), +gs: +List<R.Rate>) -> L.Steady(r, n, gs, P.begin(t, l), sorts()):
  (late(r), (+w => fair => from_start(t, P.begin(t, l), P.started(t, l), r, n, can, w)))

law keeps:
  L.keeps(P.ask(), plan(), 1n)

def keeps():
  +rs => +gs => a => b => c => +l => +t =>
    keeps_at(t, l, L.work_rate(L.recipe_of(P.ask()), L.want_of(P.ask())), 1n, {==}, GL.asked(GL.supplied(L.dry(plan()), gs)))

# The law of RandLaw for two separators at full speed: 24 crafts in 7 seconds.
law pair_one:
  L.works(P.ask(), plan(), 1n)

def pair_one():
  (legal(), keeps())
