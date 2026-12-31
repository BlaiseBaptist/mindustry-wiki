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
import ./RandSorted3F1.bend as F1
import ./RandSorted3F2.bend as F2
import ./RandSorted3N1.bend as N1
import ./RandSorted3N2.bend as N2
import ./RandOne.bend as O
import ./Rate.bend as R

# The sorted print for one separator, set to titanium (item 3), meets the law of RandLaw: for every
# arrival (it has only slag), every sequence of draws, every neighbour order and both timings it
# works at full speed, all it draws comes out, and titanium only by its own outlet.
# Written by explore/random/table/finals.py.

def plan() -> L.Plan:
  L.Plan{W.Wet{O.sorted(3n), [W.Laid{W.Conduit{}, 0n, 0n, Game.East{}, None{}}], [W.Source{0n, 0n, Game.West{}, R.Rate{4n, 0n}}]}, [L.Only{3n}, L.Rest{3n}]}

def sorts() -> +List<L.Sort>:
  [L.Only{3n}, L.Rest{3n}]

law legal:
  M.Yes(L.legal(O.ask(Some{3n}), plan(), 1n))
def legal():
  {==}

def all_runs(t: M.Timing, o: F.Two, +r: R.Rate, +n: Nat, +can: O.Can(r, n), +w: +List<L.Day>) -> L.Behind(r, n, O.late(r), w, L.total(w, O.sorted_start(t, o, 3n), sorts())):
  match t o:
    case M.Float{} F.T12{}:
      F1.runs(r, n, can, w)
    case M.Float{} F.T21{}:
      F2.runs(r, n, can, w)
    case M.Nominal{} F.T12{}:
      N1.runs(r, n, can, w)
    case M.Nominal{} F.T21{}:
      N2.runs(r, n, can, w)

def from_start(+t: M.Timing, +x: X.Live, s: O.Starts(x, o => O.sorted_start(t, o, 3n)), +r: R.Rate, +n: Nat, +can: O.Can(r, n), +w: +List<L.Day>) -> L.Behind(r, n, O.late(r), w, L.total(w, x, sorts())):
  (o, e) = s
  +p = o
  %Equal.sym(X.Live, x, O.sorted_start(t, p, 3n), e) : L.Behind(r, n, O.late(r), w, L.total(w, _, sorts()))
  all_runs(t, p, r, n, can, w)

# At every rate that n copies can do.
def keeps_at(+t: M.Timing, +l: B.Luck, +r: R.Rate, +n: Nat, +can: O.Can(r, n), +gs: +List<R.Rate>) -> L.Steady(r, n, gs, O.begin(O.sorted(3n), t, l), sorts()):
  (O.late(r), (+w => fair => from_start(t, O.begin(O.sorted(3n), t, l), O.sorted_started(t, 3n, l), r, n, can, w)))

law keeps:
  L.keeps(O.ask(Some{3n}), plan(), 1n)

def keeps():
  +rs => +gs => a => b => c => +l => +t =>
    keeps_at(t, l, L.work_rate(L.recipe_of(O.ask(Some{3n})), L.want_of(O.ask(Some{3n}))), 1n, {==}, GL.asked(GL.supplied(L.dry(plan()), gs)))

# The law of RandLaw for the sorted print.
law sorted_one:
  L.works(O.ask(Some{3n}), plan(), 1n)

def sorted_one():
  (legal(), keeps())
