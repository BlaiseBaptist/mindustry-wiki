import Base
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandTable.bend as T
import ./Rate.bend as R

# Written by explore/random/table/table.mjs. The states in which the mixed print for one separator can be one tick after a craft has ended, and where each draw takes it 35 ticks later.
# Timing Nominal, neighbour order T12.

def draws() -> +List<+List<Nat>>:
  O.draws([[], [], []])

def among(+rs: +List<Nat>) -> T.Among(draws(), X.dealt(draws(), rs), O.rolls()):
  O.one_of_four([[], [], []], {==}, rs)

def at(cells: +List<G.Cell>, order: +List<Nat>, clock: Nat, got: +List<+List<Nat>>) -> X.Live:
  X.Live{draws(), O.mixed_plant(M.Nominal{}, O.ways(F.T12{}, Game.East{}), Some{3n}), O.state(cells, order, clock, True{}), got}

def sorts() -> +List<L.Sort>:
  [L.Any{}]

def st(k: Nat) -> X.Live:
  match k:
    case 0n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 0n), G.Belt{G.Empty{}, 536870912, 1n}, G.Still{}, O.empty()], [0n, 1n, 3n], 1n, [[0n, 0n, 0n, 0n]])
    case 1n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 16n, [[0n, 0n, 0n, 0n]])
    case 2n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{1n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 16n, [[0n, 0n, 0n, 0n]])
    case 3n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{2n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 16n, [[0n, 0n, 0n, 0n]])
    case 4n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{3n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 16n, [[0n, 0n, 0n, 0n]])
    case 5n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 11n, [[0n, 0n, 0n, 0n]])
    case 6n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{1n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 11n, [[0n, 0n, 0n, 0n]])
    case 7n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{2n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 11n, [[0n, 0n, 0n, 0n]])
    case 8n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{3n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 11n, [[0n, 0n, 0n, 0n]])
    case 9n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 6n, [[0n, 0n, 0n, 0n]])
    case 10n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{1n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 6n, [[0n, 0n, 0n, 0n]])
    case 11n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{2n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 6n, [[0n, 0n, 0n, 0n]])
    case 12n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{3n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 6n, [[0n, 0n, 0n, 0n]])
    case 13n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 1n, [[0n, 0n, 0n, 0n]])
    case 14n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{1n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 1n, [[0n, 0n, 0n, 0n]])
    case 15n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{2n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 1n, [[0n, 0n, 0n, 0n]])
    case 16n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), G.Belt{G.One{3n, 18790482}, 18790482, 0n}, G.Still{}, O.empty()], [0n, 1n, 3n], 1n, [[0n, 0n, 0n, 0n]])
    case 17n+j:
      at([O.craft([0n, 0n, 0n, 0n], 0, 0n), G.Belt{G.Empty{}, 536870912, 1n}, G.Still{}, O.empty()], [0n, 1n, 3n], 1n, [[0n, 0n, 0n, 0n]])

# What is on its way in each state.
def pend(k: Nat) -> +List<Nat>:
  match k:
    case 0n:
      [0n, 0n, 0n, 0n]
    case 1n:
      [1n, 0n, 0n, 0n]
    case 2n:
      [0n, 1n, 0n, 0n]
    case 3n:
      [0n, 0n, 1n, 0n]
    case 4n:
      [0n, 0n, 0n, 1n]
    case 5n:
      [1n, 0n, 0n, 0n]
    case 6n:
      [0n, 1n, 0n, 0n]
    case 7n:
      [0n, 0n, 1n, 0n]
    case 8n:
      [0n, 0n, 0n, 1n]
    case 9n:
      [1n, 0n, 0n, 0n]
    case 10n:
      [0n, 1n, 0n, 0n]
    case 11n:
      [0n, 0n, 1n, 0n]
    case 12n:
      [0n, 0n, 0n, 1n]
    case 13n:
      [1n, 0n, 0n, 0n]
    case 14n:
      [0n, 1n, 0n, 0n]
    case 15n:
      [0n, 0n, 1n, 0n]
    case 16n:
      [0n, 0n, 0n, 1n]
    case 17n+j:
      []

def steps(k: Nat) -> +List<T.Step>:
  match k:
    case 0n:
      [T.Step{1n, [1n], [0n, 0n, 0n, 0n]}, T.Step{2n, [0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{3n, [0n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{4n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 0n]}]
    case 1n:
      [T.Step{5n, [1n], [1n, 0n, 0n, 0n]}, T.Step{6n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 2n:
      [T.Step{5n, [1n], [0n, 1n, 0n, 0n]}, T.Step{6n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 3n:
      [T.Step{5n, [1n], [0n, 0n, 1n, 0n]}, T.Step{6n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{7n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 4n:
      [T.Step{5n, [1n], [0n, 0n, 0n, 1n]}, T.Step{6n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{7n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{8n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 5n:
      [T.Step{9n, [1n], [1n, 0n, 0n, 0n]}, T.Step{10n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{11n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 6n:
      [T.Step{9n, [1n], [0n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 7n:
      [T.Step{9n, [1n], [0n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 8n:
      [T.Step{9n, [1n], [0n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 9n:
      [T.Step{13n, [1n], [1n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 10n:
      [T.Step{13n, [1n], [0n, 1n, 0n, 0n]}, T.Step{14n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 11n:
      [T.Step{13n, [1n], [0n, 0n, 1n, 0n]}, T.Step{14n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{15n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 12n:
      [T.Step{13n, [1n], [0n, 0n, 0n, 1n]}, T.Step{14n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{15n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{16n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 13n:
      [T.Step{1n, [1n], [1n, 0n, 0n, 0n]}, T.Step{2n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{3n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{4n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 14n:
      [T.Step{1n, [1n], [0n, 1n, 0n, 0n]}, T.Step{2n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{3n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{4n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 15n:
      [T.Step{1n, [1n], [0n, 0n, 1n, 0n]}, T.Step{2n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{3n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{4n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 16n:
      [T.Step{1n, [1n], [0n, 0n, 0n, 1n]}, T.Step{2n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{3n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{4n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 17n+j:
      []

# The last line first. Each is one computation without unknowns.
def lines() -> T.Lines(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 17n, 34n, 35n, 9n, 17n):
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  (({==}, ((({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), (({==}, ({==}, {==})), Unit{})))), ({==}, {==}))),
  Unit{})))))))))))))))))

def start() -> X.Live:
  O.mixed_start(M.Nominal{}, F.T12{})

def dawn(+v: C.Days(1n)) -> C.Dawn(st, pend, 17n, 1n, 9n, sorts(), start(), v):
  T.dawn_of(~st, ~pend, 17n, 1n, 9n, sorts(), start(), v, 0n, 0n, [0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n], {==}, {==}, {==}, {==})

# For every arrival and every sequence of draws, at every rate r that n copies can do.
law runs:
  for +r: R.Rate
  for +n: Nat
  for +can: O.Can(r, n)
  for +w: +List<L.Day>
  L.Behind(r, n, O.late(r), w, L.total(w, start(), sorts()))

def runs(r, n, can, w):
  T.steady(~st, ~pend, ~steps, ~draws(), ~O.rolls(), ~among, sorts(), 17n, 34n, 35n, 9n, lines(), 1n, start(), +v => dawn(v), r, n, can, w)
