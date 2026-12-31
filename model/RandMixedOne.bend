import Base
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandLaw.bend as L
import ./RandMixedF1.bend as F1
import ./RandMixedF2.bend as F2
import ./RandMixedN1.bend as N1
import ./RandMixedN2.bend as N2
import ./RandOne.bend as O
import ./Rate.bend as R

# The mixed print for one separator meets the law of RandLaw: for every arrival (it has only
# slag), every sequence of draws, every neighbour order and both timings it works at full speed
# and all it draws comes out.

def plan() -> L.Plan:
  L.Plan{W.Wet{O.mixed(), [W.Laid{W.Conduit{}, 0n, 0n, Game.East{}, None{}}], [W.Source{0n, 0n, Game.West{}, R.Rate{4n, 0n}}]}, [L.Any{}]}

def sorts() -> +List<L.Sort>:
  [L.Any{}]

law legal:
  M.Yes(L.legal(O.ask(None{}), plan(), 1n))
def legal():
  {==}

def all_runs(t: M.Timing, o: F.Two, +r: R.Rate, +n: Nat, +can: O.Can(r, n), +w: +List<L.Day>) -> L.Behind(r, n, O.late(r), w, L.total(w, O.mixed_start(t, o), sorts())):
  match t o:
    case M.Float{} F.T12{}:
      F1.runs(r, n, can, w)
    case M.Float{} F.T21{}:
      F2.runs(r, n, can, w)
    case M.Nominal{} F.T12{}:
      N1.runs(r, n, can, w)
    case M.Nominal{} F.T21{}:
      N2.runs(r, n, can, w)

def from_start(+t: M.Timing, +x: X.Live, s: O.Starts(x, o => O.mixed_start(t, o)), +r: R.Rate, +n: Nat, +can: O.Can(r, n), +w: +List<L.Day>) -> L.Behind(r, n, O.late(r), w, L.total(w, x, sorts())):
  (o, e) = s
  +p = o
  %Equal.sym(X.Live, x, O.mixed_start(t, p), e) : L.Behind(r, n, O.late(r), w, L.total(w, _, sorts()))
  all_runs(t, p, r, n, can, w)

# At every rate that n copies can do.
def keeps_at(+t: M.Timing, +l: B.Luck, +r: R.Rate, +n: Nat, +can: O.Can(r, n), +gs: +List<R.Rate>) -> L.Steady(r, n, gs, O.begin(O.mixed(), t, l), sorts()):
  (O.late(r), (+w => fair => from_start(t, O.begin(O.mixed(), t, l), O.mixed_started(t, l), r, n, can, w)))

law keeps:
  L.keeps(O.ask(None{}), plan(), 1n)

def keeps():
  +rs => +gs => a => b => c => +l => +t =>
    keeps_at(t, l, L.work_rate(L.recipe_of(O.ask(None{})), L.want_of(O.ask(None{}))), 1n, {==}, GL.asked(GL.supplied(L.dry(plan()), gs)))

# The law of RandLaw for the mixed print.
law mixed_one:
  L.works(O.ask(None{}), plan(), 1n)

def mixed_one():
  (legal(), keeps())
