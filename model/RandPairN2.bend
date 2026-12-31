import Base
import ./Arith.bend as A
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L
import ./RandOne.bend as O
import ./RandPair.bend as P
import ./RandTable.bend as T
import ./Rate.bend as R

# Written by explore/random/table/table.mjs. The states in which the mixed print for two separators can be one tick after a craft has ended, and where each draw takes it 35 ticks later.
# Timing Nominal, neighbour order T21.

def draws() -> +List<+List<Nat>>:
  P.draws()

def among(+rs: +List<Nat>) -> T.Among(draws(), X.dealt(draws(), rs), P.rolls()):
  P.among(rs)

def at(cells: +List<G.Cell>, order: +List<Nat>, clock: Nat, got: +List<+List<Nat>>) -> X.Live:
  X.Live{draws(), P.plant(M.Nominal{}, P.ways(F.T21{}), Some{4n}), O.state(cells, order, clock, True{}), got}

def sorts() -> +List<L.Sort>:
  [L.Any{}]

def st(k: Nat) -> X.Live:
  match k:
    case 0n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 0n), O.craft([0n, 0n, 0n, 0n], 0, 0n), G.Belt{G.Empty{}, 536870912, 1n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 1n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 2n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 3n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 4n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 5n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 6n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 7n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 8n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 9n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 10n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 11n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 12n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 13n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 14n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 15n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 16n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 16n, [[0n, 0n, 0n, 0n]])
    case 17n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 18n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 19n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 20n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 21n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 22n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 23n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 24n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 25n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 26n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 27n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 28n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 29n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 30n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 31n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 32n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 11n, [[0n, 0n, 0n, 0n]])
    case 33n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 34n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 35n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 36n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 37n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 38n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 39n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 40n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 41n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 42n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 43n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 44n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 45n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 46n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 47n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 48n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 6n, [[0n, 0n, 0n, 0n]])
    case 49n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 50n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 51n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 52n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{0n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 53n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 54n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 55n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 56n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{1n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 57n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 58n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 59n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 60n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{2n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 61n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 0n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 62n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 1n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 63n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 2n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 64n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 1n), O.craft([0n, 0n, 0n, 0n], 0, 2n), G.Belt{G.Two{3n, 287225952, 3n, 268435456}, 268435456, 0n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])
    case 65n+j:
      at([O.craft([0n, 0n, 0n, 0n], 0, 0n), O.craft([0n, 0n, 0n, 0n], 0, 0n), G.Belt{G.Empty{}, 536870912, 1n}, G.Still{}, O.empty()], [0n, 1n, 2n, 4n], 1n, [[0n, 0n, 0n, 0n]])

# What is on its way in each state.
def pend(k: Nat) -> +List<Nat>:
  match k:
    case 0n:
      [0n, 0n, 0n, 0n]
    case 1n:
      [2n, 0n, 0n, 0n]
    case 2n:
      [1n, 1n, 0n, 0n]
    case 3n:
      [1n, 0n, 1n, 0n]
    case 4n:
      [1n, 0n, 0n, 1n]
    case 5n:
      [1n, 1n, 0n, 0n]
    case 6n:
      [0n, 2n, 0n, 0n]
    case 7n:
      [0n, 1n, 1n, 0n]
    case 8n:
      [0n, 1n, 0n, 1n]
    case 9n:
      [1n, 0n, 1n, 0n]
    case 10n:
      [0n, 1n, 1n, 0n]
    case 11n:
      [0n, 0n, 2n, 0n]
    case 12n:
      [0n, 0n, 1n, 1n]
    case 13n:
      [1n, 0n, 0n, 1n]
    case 14n:
      [0n, 1n, 0n, 1n]
    case 15n:
      [0n, 0n, 1n, 1n]
    case 16n:
      [0n, 0n, 0n, 2n]
    case 17n:
      [2n, 0n, 0n, 0n]
    case 18n:
      [1n, 1n, 0n, 0n]
    case 19n:
      [1n, 0n, 1n, 0n]
    case 20n:
      [1n, 0n, 0n, 1n]
    case 21n:
      [1n, 1n, 0n, 0n]
    case 22n:
      [0n, 2n, 0n, 0n]
    case 23n:
      [0n, 1n, 1n, 0n]
    case 24n:
      [0n, 1n, 0n, 1n]
    case 25n:
      [1n, 0n, 1n, 0n]
    case 26n:
      [0n, 1n, 1n, 0n]
    case 27n:
      [0n, 0n, 2n, 0n]
    case 28n:
      [0n, 0n, 1n, 1n]
    case 29n:
      [1n, 0n, 0n, 1n]
    case 30n:
      [0n, 1n, 0n, 1n]
    case 31n:
      [0n, 0n, 1n, 1n]
    case 32n:
      [0n, 0n, 0n, 2n]
    case 33n:
      [2n, 0n, 0n, 0n]
    case 34n:
      [1n, 1n, 0n, 0n]
    case 35n:
      [1n, 0n, 1n, 0n]
    case 36n:
      [1n, 0n, 0n, 1n]
    case 37n:
      [1n, 1n, 0n, 0n]
    case 38n:
      [0n, 2n, 0n, 0n]
    case 39n:
      [0n, 1n, 1n, 0n]
    case 40n:
      [0n, 1n, 0n, 1n]
    case 41n:
      [1n, 0n, 1n, 0n]
    case 42n:
      [0n, 1n, 1n, 0n]
    case 43n:
      [0n, 0n, 2n, 0n]
    case 44n:
      [0n, 0n, 1n, 1n]
    case 45n:
      [1n, 0n, 0n, 1n]
    case 46n:
      [0n, 1n, 0n, 1n]
    case 47n:
      [0n, 0n, 1n, 1n]
    case 48n:
      [0n, 0n, 0n, 2n]
    case 49n:
      [2n, 0n, 0n, 0n]
    case 50n:
      [1n, 1n, 0n, 0n]
    case 51n:
      [1n, 0n, 1n, 0n]
    case 52n:
      [1n, 0n, 0n, 1n]
    case 53n:
      [1n, 1n, 0n, 0n]
    case 54n:
      [0n, 2n, 0n, 0n]
    case 55n:
      [0n, 1n, 1n, 0n]
    case 56n:
      [0n, 1n, 0n, 1n]
    case 57n:
      [1n, 0n, 1n, 0n]
    case 58n:
      [0n, 1n, 1n, 0n]
    case 59n:
      [0n, 0n, 2n, 0n]
    case 60n:
      [0n, 0n, 1n, 1n]
    case 61n:
      [1n, 0n, 0n, 1n]
    case 62n:
      [0n, 1n, 0n, 1n]
    case 63n:
      [0n, 0n, 1n, 1n]
    case 64n:
      [0n, 0n, 0n, 2n]
    case 65n+j:
      []

def steps(k: Nat) -> +List<T.Step>:
  match k:
    case 0n:
      [T.Step{1n, [2n], [0n, 0n, 0n, 0n]}, T.Step{2n, [1n, 1n], [0n, 0n, 0n, 0n]}, T.Step{3n, [1n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{5n, [1n, 1n], [0n, 0n, 0n, 0n]}, T.Step{6n, [0n, 2n], [0n, 0n, 0n, 0n]}, T.Step{7n, [0n, 1n, 1n], [0n, 0n, 0n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{9n, [1n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{10n, [0n, 1n, 1n], [0n, 0n, 0n, 0n]}, T.Step{11n, [0n, 0n, 2n], [0n, 0n, 0n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 0n, 0n, 0n]}]
    case 1n:
      [T.Step{17n, [2n], [2n, 0n, 0n, 0n]}, T.Step{18n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{19n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{21n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{22n, [0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{23n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{25n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{26n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{27n, [0n, 0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [2n, 0n, 0n, 0n]}]
    case 2n:
      [T.Step{17n, [2n], [1n, 1n, 0n, 0n]}, T.Step{18n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{19n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{21n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{22n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{23n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{25n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{26n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{27n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 3n:
      [T.Step{17n, [2n], [1n, 0n, 1n, 0n]}, T.Step{18n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{19n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{21n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{22n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{23n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{25n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{26n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{27n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 4n:
      [T.Step{17n, [2n], [1n, 0n, 0n, 1n]}, T.Step{18n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{19n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{20n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{21n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{22n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{23n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{24n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{25n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{26n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{27n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{28n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{29n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{30n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{31n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{32n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 5n:
      [T.Step{17n, [2n], [1n, 1n, 0n, 0n]}, T.Step{18n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{19n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{21n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{22n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{23n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{25n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{26n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{27n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 6n:
      [T.Step{17n, [2n], [0n, 2n, 0n, 0n]}, T.Step{18n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{19n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{21n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{22n, [0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{23n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{25n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{26n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{27n, [0n, 0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 2n, 0n, 0n]}]
    case 7n:
      [T.Step{17n, [2n], [0n, 1n, 1n, 0n]}, T.Step{18n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{19n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{21n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{22n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{23n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{25n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{26n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{27n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 8n:
      [T.Step{17n, [2n], [0n, 1n, 0n, 1n]}, T.Step{18n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{19n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{21n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{22n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{23n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{25n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{26n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{27n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 9n:
      [T.Step{17n, [2n], [1n, 0n, 1n, 0n]}, T.Step{18n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{19n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{21n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{22n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{23n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{25n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{26n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{27n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 10n:
      [T.Step{17n, [2n], [0n, 1n, 1n, 0n]}, T.Step{18n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{19n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{21n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{22n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{23n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{25n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{26n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{27n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 11n:
      [T.Step{17n, [2n], [0n, 0n, 2n, 0n]}, T.Step{18n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{19n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{21n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{22n, [0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{23n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{25n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{26n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{27n, [0n, 0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 0n, 2n, 0n]}]
    case 12n:
      [T.Step{17n, [2n], [0n, 0n, 1n, 1n]}, T.Step{18n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{19n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{21n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{22n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{23n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{25n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{26n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{27n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 13n:
      [T.Step{17n, [2n], [1n, 0n, 0n, 1n]}, T.Step{18n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{19n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{20n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{21n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{22n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{23n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{24n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{25n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{26n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{27n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{28n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{29n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{30n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{31n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{32n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 14n:
      [T.Step{17n, [2n], [0n, 1n, 0n, 1n]}, T.Step{18n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{19n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{21n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{22n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{23n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{25n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{26n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{27n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 15n:
      [T.Step{17n, [2n], [0n, 0n, 1n, 1n]}, T.Step{18n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{19n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{21n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{22n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{23n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{25n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{26n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{27n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 16n:
      [T.Step{17n, [2n], [0n, 0n, 0n, 2n]}, T.Step{18n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{19n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{20n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{21n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{22n, [0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{23n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{24n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{25n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{26n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{27n, [0n, 0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{28n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{29n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{30n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{31n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{32n, [0n, 0n, 0n, 2n], [0n, 0n, 0n, 2n]}]
    case 17n:
      [T.Step{33n, [2n], [2n, 0n, 0n, 0n]}, T.Step{34n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{35n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{37n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{38n, [0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{39n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{41n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{42n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{43n, [0n, 0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [2n, 0n, 0n, 0n]}]
    case 18n:
      [T.Step{33n, [2n], [1n, 1n, 0n, 0n]}, T.Step{34n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{35n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{37n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{38n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{39n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{41n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{42n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{43n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 19n:
      [T.Step{33n, [2n], [1n, 0n, 1n, 0n]}, T.Step{34n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{35n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{37n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{38n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{39n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{41n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{42n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{43n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 20n:
      [T.Step{33n, [2n], [1n, 0n, 0n, 1n]}, T.Step{34n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{35n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{36n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{37n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{38n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{39n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{40n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{41n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{42n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{43n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{44n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{45n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{46n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{47n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{48n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 21n:
      [T.Step{33n, [2n], [1n, 1n, 0n, 0n]}, T.Step{34n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{35n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{37n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{38n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{39n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{41n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{42n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{43n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 22n:
      [T.Step{33n, [2n], [0n, 2n, 0n, 0n]}, T.Step{34n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{35n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{37n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{38n, [0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{39n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{41n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{42n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{43n, [0n, 0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 2n, 0n, 0n]}]
    case 23n:
      [T.Step{33n, [2n], [0n, 1n, 1n, 0n]}, T.Step{34n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{35n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{37n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{38n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{39n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{41n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{42n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{43n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 24n:
      [T.Step{33n, [2n], [0n, 1n, 0n, 1n]}, T.Step{34n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{35n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{37n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{38n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{39n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{41n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{42n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{43n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 25n:
      [T.Step{33n, [2n], [1n, 0n, 1n, 0n]}, T.Step{34n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{35n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{37n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{38n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{39n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{41n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{42n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{43n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 26n:
      [T.Step{33n, [2n], [0n, 1n, 1n, 0n]}, T.Step{34n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{35n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{37n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{38n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{39n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{41n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{42n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{43n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 27n:
      [T.Step{33n, [2n], [0n, 0n, 2n, 0n]}, T.Step{34n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{35n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{37n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{38n, [0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{39n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{41n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{42n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{43n, [0n, 0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 0n, 2n, 0n]}]
    case 28n:
      [T.Step{33n, [2n], [0n, 0n, 1n, 1n]}, T.Step{34n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{35n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{37n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{38n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{39n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{41n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{42n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{43n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 29n:
      [T.Step{33n, [2n], [1n, 0n, 0n, 1n]}, T.Step{34n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{35n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{36n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{37n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{38n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{39n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{40n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{41n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{42n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{43n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{44n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{45n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{46n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{47n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{48n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 30n:
      [T.Step{33n, [2n], [0n, 1n, 0n, 1n]}, T.Step{34n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{35n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{37n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{38n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{39n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{41n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{42n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{43n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 31n:
      [T.Step{33n, [2n], [0n, 0n, 1n, 1n]}, T.Step{34n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{35n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{37n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{38n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{39n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{41n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{42n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{43n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 32n:
      [T.Step{33n, [2n], [0n, 0n, 0n, 2n]}, T.Step{34n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{35n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{36n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{37n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{38n, [0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{39n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{40n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{41n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{42n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{43n, [0n, 0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{44n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{45n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{46n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{47n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{48n, [0n, 0n, 0n, 2n], [0n, 0n, 0n, 2n]}]
    case 33n:
      [T.Step{49n, [2n], [2n, 0n, 0n, 0n]}, T.Step{50n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{51n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{53n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{54n, [0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{55n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{57n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{58n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{59n, [0n, 0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [2n, 0n, 0n, 0n]}]
    case 34n:
      [T.Step{49n, [2n], [1n, 1n, 0n, 0n]}, T.Step{50n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{51n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{53n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{54n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{55n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{57n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{58n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{59n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 35n:
      [T.Step{49n, [2n], [1n, 0n, 1n, 0n]}, T.Step{50n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{51n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{53n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{54n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{55n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{57n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{58n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{59n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 36n:
      [T.Step{49n, [2n], [1n, 0n, 0n, 1n]}, T.Step{50n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{51n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{52n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{53n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{54n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{55n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{56n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{57n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{58n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{59n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{60n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{61n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{62n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{63n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{64n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 37n:
      [T.Step{49n, [2n], [1n, 1n, 0n, 0n]}, T.Step{50n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{51n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{53n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{54n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{55n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{57n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{58n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{59n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 38n:
      [T.Step{49n, [2n], [0n, 2n, 0n, 0n]}, T.Step{50n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{51n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{53n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{54n, [0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{55n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{57n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{58n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{59n, [0n, 0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 2n, 0n, 0n]}]
    case 39n:
      [T.Step{49n, [2n], [0n, 1n, 1n, 0n]}, T.Step{50n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{51n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{53n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{54n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{55n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{57n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{58n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{59n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 40n:
      [T.Step{49n, [2n], [0n, 1n, 0n, 1n]}, T.Step{50n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{51n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{53n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{54n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{55n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{57n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{58n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{59n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 41n:
      [T.Step{49n, [2n], [1n, 0n, 1n, 0n]}, T.Step{50n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{51n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{53n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{54n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{55n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{57n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{58n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{59n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 42n:
      [T.Step{49n, [2n], [0n, 1n, 1n, 0n]}, T.Step{50n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{51n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{53n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{54n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{55n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{57n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{58n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{59n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 43n:
      [T.Step{49n, [2n], [0n, 0n, 2n, 0n]}, T.Step{50n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{51n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{53n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{54n, [0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{55n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{57n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{58n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{59n, [0n, 0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 0n, 2n, 0n]}]
    case 44n:
      [T.Step{49n, [2n], [0n, 0n, 1n, 1n]}, T.Step{50n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{51n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{53n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{54n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{55n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{57n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{58n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{59n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 45n:
      [T.Step{49n, [2n], [1n, 0n, 0n, 1n]}, T.Step{50n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{51n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{52n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{53n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{54n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{55n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{56n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{57n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{58n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{59n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{60n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{61n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{62n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{63n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{64n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 46n:
      [T.Step{49n, [2n], [0n, 1n, 0n, 1n]}, T.Step{50n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{51n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{53n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{54n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{55n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{57n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{58n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{59n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 47n:
      [T.Step{49n, [2n], [0n, 0n, 1n, 1n]}, T.Step{50n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{51n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{53n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{54n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{55n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{57n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{58n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{59n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 48n:
      [T.Step{49n, [2n], [0n, 0n, 0n, 2n]}, T.Step{50n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{51n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{52n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{53n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{54n, [0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{55n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{56n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{57n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{58n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{59n, [0n, 0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{60n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{61n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{62n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{63n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{64n, [0n, 0n, 0n, 2n], [0n, 0n, 0n, 2n]}]
    case 49n:
      [T.Step{1n, [2n], [2n, 0n, 0n, 0n]}, T.Step{2n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{3n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{5n, [1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{6n, [0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{7n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{9n, [1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{10n, [0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{11n, [0n, 0n, 2n], [2n, 0n, 0n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [2n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [2n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [2n, 0n, 0n, 0n]}]
    case 50n:
      [T.Step{1n, [2n], [1n, 1n, 0n, 0n]}, T.Step{2n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{3n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{5n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{6n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{7n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{9n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 51n:
      [T.Step{1n, [2n], [1n, 0n, 1n, 0n]}, T.Step{2n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{3n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{5n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{6n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{7n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{9n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 52n:
      [T.Step{1n, [2n], [1n, 0n, 0n, 1n]}, T.Step{2n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{3n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{4n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{5n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{6n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{7n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{8n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{9n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{13n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{14n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{15n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{16n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 53n:
      [T.Step{1n, [2n], [1n, 1n, 0n, 0n]}, T.Step{2n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{3n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{5n, [1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{6n, [0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{7n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{9n, [1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 2n], [1n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [1n, 1n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [1n, 1n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [1n, 1n, 0n, 0n]}]
    case 54n:
      [T.Step{1n, [2n], [0n, 2n, 0n, 0n]}, T.Step{2n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{3n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{5n, [1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{6n, [0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{7n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{9n, [1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{10n, [0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{11n, [0n, 0n, 2n], [0n, 2n, 0n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 2n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 2n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 2n, 0n, 0n]}]
    case 55n:
      [T.Step{1n, [2n], [0n, 1n, 1n, 0n]}, T.Step{2n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{3n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{5n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{6n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{7n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{9n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{10n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{11n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 56n:
      [T.Step{1n, [2n], [0n, 1n, 0n, 1n]}, T.Step{2n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{3n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{5n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{6n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{7n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{9n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{10n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{11n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 57n:
      [T.Step{1n, [2n], [1n, 0n, 1n, 0n]}, T.Step{2n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{3n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{5n, [1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{6n, [0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{7n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{9n, [1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 2n], [1n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [1n, 0n, 1n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [1n, 0n, 1n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [1n, 0n, 1n, 0n]}]
    case 58n:
      [T.Step{1n, [2n], [0n, 1n, 1n, 0n]}, T.Step{2n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{3n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{5n, [1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{6n, [0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{7n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{9n, [1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{10n, [0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{11n, [0n, 0n, 2n], [0n, 1n, 1n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 1n, 1n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 1n, 1n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 1n, 1n, 0n]}]
    case 59n:
      [T.Step{1n, [2n], [0n, 0n, 2n, 0n]}, T.Step{2n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{3n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{5n, [1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{6n, [0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{7n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{9n, [1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{10n, [0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{11n, [0n, 0n, 2n], [0n, 0n, 2n, 0n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 0n, 2n, 0n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 0n, 2n, 0n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 0n, 2n, 0n]}]
    case 60n:
      [T.Step{1n, [2n], [0n, 0n, 1n, 1n]}, T.Step{2n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{3n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{5n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{6n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{7n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{9n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{10n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{11n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 61n:
      [T.Step{1n, [2n], [1n, 0n, 0n, 1n]}, T.Step{2n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{3n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{4n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{5n, [1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{6n, [0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{7n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{8n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{9n, [1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 2n], [1n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{13n, [1n, 0n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{14n, [0n, 1n, 0n, 1n], [1n, 0n, 0n, 1n]}, T.Step{15n, [0n, 0n, 1n, 1n], [1n, 0n, 0n, 1n]}, T.Step{16n, [0n, 0n, 0n, 2n], [1n, 0n, 0n, 1n]}]
    case 62n:
      [T.Step{1n, [2n], [0n, 1n, 0n, 1n]}, T.Step{2n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{3n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{5n, [1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{6n, [0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{7n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{9n, [1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{10n, [0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{11n, [0n, 0n, 2n], [0n, 1n, 0n, 1n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 1n, 0n, 1n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 1n, 0n, 1n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 1n, 0n, 1n]}]
    case 63n:
      [T.Step{1n, [2n], [0n, 0n, 1n, 1n]}, T.Step{2n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{3n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{5n, [1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{6n, [0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{7n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{9n, [1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{10n, [0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{11n, [0n, 0n, 2n], [0n, 0n, 1n, 1n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 0n, 1n, 1n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 0n, 1n, 1n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 0n, 1n, 1n]}]
    case 64n:
      [T.Step{1n, [2n], [0n, 0n, 0n, 2n]}, T.Step{2n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{3n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{4n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{5n, [1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{6n, [0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{7n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{8n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{9n, [1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{10n, [0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{11n, [0n, 0n, 2n], [0n, 0n, 0n, 2n]}, T.Step{12n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{13n, [1n, 0n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{14n, [0n, 1n, 0n, 1n], [0n, 0n, 0n, 2n]}, T.Step{15n, [0n, 0n, 1n, 1n], [0n, 0n, 0n, 2n]}, T.Step{16n, [0n, 0n, 0n, 2n], [0n, 0n, 0n, 2n]}]
    case 65n+j:
      []

def page0() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 0n):
  {==}

def page1() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 1n):
  {==}

def page2() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 2n):
  {==}

def page3() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 3n):
  {==}

def page4() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 4n):
  {==}

def page5() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 5n):
  {==}

def page6() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 6n):
  {==}

def page7() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 7n):
  {==}

def page8() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 8n):
  {==}

def page9() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 9n):
  {==}

def page10() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 10n):
  {==}

def page11() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 11n):
  {==}

def page12() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 12n):
  {==}

def page13() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 13n):
  {==}

def page14() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 14n):
  {==}

def page15() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 15n):
  {==}

def page16() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 16n):
  {==}

def page17() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 17n):
  {==}

def page18() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 18n):
  {==}

def page19() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 19n):
  {==}

def page20() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 20n):
  {==}

def page21() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 21n):
  {==}

def page22() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 22n):
  {==}

def page23() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 23n):
  {==}

def page24() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 24n):
  {==}

def page25() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 25n):
  {==}

def page26() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 26n):
  {==}

def page27() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 27n):
  {==}

def page28() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 28n):
  {==}

def page29() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 29n):
  {==}

def page30() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 30n):
  {==}

def page31() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 31n):
  {==}

def page32() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 32n):
  {==}

def page33() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 33n):
  {==}

def page34() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 34n):
  {==}

def page35() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 35n):
  {==}

def page36() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 36n):
  {==}

def page37() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 37n):
  {==}

def page38() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 38n):
  {==}

def page39() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 39n):
  {==}

def page40() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 40n):
  {==}

def page41() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 41n):
  {==}

def page42() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 42n):
  {==}

def page43() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 43n):
  {==}

def page44() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 44n):
  {==}

def page45() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 45n):
  {==}

def page46() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 46n):
  {==}

def page47() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 47n):
  {==}

def page48() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 48n):
  {==}

def page49() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 49n):
  {==}

def page50() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 50n):
  {==}

def page51() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 51n):
  {==}

def page52() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 52n):
  {==}

def page53() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 53n):
  {==}

def page54() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 54n):
  {==}

def page55() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 55n):
  {==}

def page56() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 56n):
  {==}

def page57() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 57n):
  {==}

def page58() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 58n):
  {==}

def page59() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 59n):
  {==}

def page60() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 60n):
  {==}

def page61() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 61n):
  {==}

def page62() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 62n):
  {==}

def page63() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 63n):
  {==}

def page64() -> T.Page(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 64n):
  {==}

def none_past(+lo: Nat, +i: Nat, lt: M.Yes(Nat.is_lt(i, 0n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(i, lo)):
  Empty.absurd(T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(i, lo)), A.not_lt_zero(i, lt))

def from64(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 1n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 64n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 0n, 64n, page64(), +i => l => none_past(65n, i, l), k, lt, A.lt_or_ge(k, 1n))

def from63(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 2n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 63n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 1n, 63n, page63(), +i => l => from64(i, l), k, lt, A.lt_or_ge(k, 1n))

def from62(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 3n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 62n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 2n, 62n, page62(), +i => l => from63(i, l), k, lt, A.lt_or_ge(k, 1n))

def from61(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 4n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 61n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 3n, 61n, page61(), +i => l => from62(i, l), k, lt, A.lt_or_ge(k, 1n))

def from60(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 5n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 60n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 4n, 60n, page60(), +i => l => from61(i, l), k, lt, A.lt_or_ge(k, 1n))

def from59(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 6n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 59n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 5n, 59n, page59(), +i => l => from60(i, l), k, lt, A.lt_or_ge(k, 1n))

def from58(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 7n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 58n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 6n, 58n, page58(), +i => l => from59(i, l), k, lt, A.lt_or_ge(k, 1n))

def from57(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 8n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 57n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 7n, 57n, page57(), +i => l => from58(i, l), k, lt, A.lt_or_ge(k, 1n))

def from56(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 9n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 56n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 8n, 56n, page56(), +i => l => from57(i, l), k, lt, A.lt_or_ge(k, 1n))

def from55(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 10n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 55n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 9n, 55n, page55(), +i => l => from56(i, l), k, lt, A.lt_or_ge(k, 1n))

def from54(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 11n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 54n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 10n, 54n, page54(), +i => l => from55(i, l), k, lt, A.lt_or_ge(k, 1n))

def from53(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 12n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 53n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 11n, 53n, page53(), +i => l => from54(i, l), k, lt, A.lt_or_ge(k, 1n))

def from52(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 13n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 52n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 12n, 52n, page52(), +i => l => from53(i, l), k, lt, A.lt_or_ge(k, 1n))

def from51(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 14n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 51n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 13n, 51n, page51(), +i => l => from52(i, l), k, lt, A.lt_or_ge(k, 1n))

def from50(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 15n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 50n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 14n, 50n, page50(), +i => l => from51(i, l), k, lt, A.lt_or_ge(k, 1n))

def from49(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 16n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 49n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 15n, 49n, page49(), +i => l => from50(i, l), k, lt, A.lt_or_ge(k, 1n))

def from48(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 17n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 48n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 16n, 48n, page48(), +i => l => from49(i, l), k, lt, A.lt_or_ge(k, 1n))

def from47(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 18n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 47n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 17n, 47n, page47(), +i => l => from48(i, l), k, lt, A.lt_or_ge(k, 1n))

def from46(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 19n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 46n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 18n, 46n, page46(), +i => l => from47(i, l), k, lt, A.lt_or_ge(k, 1n))

def from45(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 20n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 45n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 19n, 45n, page45(), +i => l => from46(i, l), k, lt, A.lt_or_ge(k, 1n))

def from44(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 21n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 44n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 20n, 44n, page44(), +i => l => from45(i, l), k, lt, A.lt_or_ge(k, 1n))

def from43(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 22n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 43n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 21n, 43n, page43(), +i => l => from44(i, l), k, lt, A.lt_or_ge(k, 1n))

def from42(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 23n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 42n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 22n, 42n, page42(), +i => l => from43(i, l), k, lt, A.lt_or_ge(k, 1n))

def from41(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 24n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 41n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 23n, 41n, page41(), +i => l => from42(i, l), k, lt, A.lt_or_ge(k, 1n))

def from40(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 25n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 40n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 24n, 40n, page40(), +i => l => from41(i, l), k, lt, A.lt_or_ge(k, 1n))

def from39(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 26n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 39n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 25n, 39n, page39(), +i => l => from40(i, l), k, lt, A.lt_or_ge(k, 1n))

def from38(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 27n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 38n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 26n, 38n, page38(), +i => l => from39(i, l), k, lt, A.lt_or_ge(k, 1n))

def from37(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 28n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 37n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 27n, 37n, page37(), +i => l => from38(i, l), k, lt, A.lt_or_ge(k, 1n))

def from36(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 29n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 36n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 28n, 36n, page36(), +i => l => from37(i, l), k, lt, A.lt_or_ge(k, 1n))

def from35(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 30n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 35n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 29n, 35n, page35(), +i => l => from36(i, l), k, lt, A.lt_or_ge(k, 1n))

def from34(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 31n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 34n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 30n, 34n, page34(), +i => l => from35(i, l), k, lt, A.lt_or_ge(k, 1n))

def from33(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 32n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 33n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 31n, 33n, page33(), +i => l => from34(i, l), k, lt, A.lt_or_ge(k, 1n))

def from32(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 33n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 32n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 32n, 32n, page32(), +i => l => from33(i, l), k, lt, A.lt_or_ge(k, 1n))

def from31(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 34n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 31n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 33n, 31n, page31(), +i => l => from32(i, l), k, lt, A.lt_or_ge(k, 1n))

def from30(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 35n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 30n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 34n, 30n, page30(), +i => l => from31(i, l), k, lt, A.lt_or_ge(k, 1n))

def from29(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 36n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 29n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 35n, 29n, page29(), +i => l => from30(i, l), k, lt, A.lt_or_ge(k, 1n))

def from28(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 37n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 28n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 36n, 28n, page28(), +i => l => from29(i, l), k, lt, A.lt_or_ge(k, 1n))

def from27(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 38n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 27n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 37n, 27n, page27(), +i => l => from28(i, l), k, lt, A.lt_or_ge(k, 1n))

def from26(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 39n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 26n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 38n, 26n, page26(), +i => l => from27(i, l), k, lt, A.lt_or_ge(k, 1n))

def from25(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 40n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 25n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 39n, 25n, page25(), +i => l => from26(i, l), k, lt, A.lt_or_ge(k, 1n))

def from24(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 41n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 24n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 40n, 24n, page24(), +i => l => from25(i, l), k, lt, A.lt_or_ge(k, 1n))

def from23(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 42n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 23n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 41n, 23n, page23(), +i => l => from24(i, l), k, lt, A.lt_or_ge(k, 1n))

def from22(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 43n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 22n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 42n, 22n, page22(), +i => l => from23(i, l), k, lt, A.lt_or_ge(k, 1n))

def from21(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 44n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 21n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 43n, 21n, page21(), +i => l => from22(i, l), k, lt, A.lt_or_ge(k, 1n))

def from20(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 45n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 20n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 44n, 20n, page20(), +i => l => from21(i, l), k, lt, A.lt_or_ge(k, 1n))

def from19(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 46n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 19n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 45n, 19n, page19(), +i => l => from20(i, l), k, lt, A.lt_or_ge(k, 1n))

def from18(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 47n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 18n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 46n, 18n, page18(), +i => l => from19(i, l), k, lt, A.lt_or_ge(k, 1n))

def from17(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 48n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 17n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 47n, 17n, page17(), +i => l => from18(i, l), k, lt, A.lt_or_ge(k, 1n))

def from16(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 49n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 16n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 48n, 16n, page16(), +i => l => from17(i, l), k, lt, A.lt_or_ge(k, 1n))

def from15(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 50n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 15n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 49n, 15n, page15(), +i => l => from16(i, l), k, lt, A.lt_or_ge(k, 1n))

def from14(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 51n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 14n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 50n, 14n, page14(), +i => l => from15(i, l), k, lt, A.lt_or_ge(k, 1n))

def from13(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 52n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 13n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 51n, 13n, page13(), +i => l => from14(i, l), k, lt, A.lt_or_ge(k, 1n))

def from12(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 53n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 12n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 52n, 12n, page12(), +i => l => from13(i, l), k, lt, A.lt_or_ge(k, 1n))

def from11(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 54n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 11n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 53n, 11n, page11(), +i => l => from12(i, l), k, lt, A.lt_or_ge(k, 1n))

def from10(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 55n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 10n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 54n, 10n, page10(), +i => l => from11(i, l), k, lt, A.lt_or_ge(k, 1n))

def from9(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 56n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 9n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 55n, 9n, page9(), +i => l => from10(i, l), k, lt, A.lt_or_ge(k, 1n))

def from8(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 57n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 8n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 56n, 8n, page8(), +i => l => from9(i, l), k, lt, A.lt_or_ge(k, 1n))

def from7(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 58n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 7n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 57n, 7n, page7(), +i => l => from8(i, l), k, lt, A.lt_or_ge(k, 1n))

def from6(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 59n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 6n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 58n, 6n, page6(), +i => l => from7(i, l), k, lt, A.lt_or_ge(k, 1n))

def from5(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 60n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 5n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 59n, 5n, page5(), +i => l => from6(i, l), k, lt, A.lt_or_ge(k, 1n))

def from4(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 61n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 4n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 60n, 4n, page4(), +i => l => from5(i, l), k, lt, A.lt_or_ge(k, 1n))

def from3(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 62n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 3n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 61n, 3n, page3(), +i => l => from4(i, l), k, lt, A.lt_or_ge(k, 1n))

def from2(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 63n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 2n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 62n, 2n, page2(), +i => l => from3(i, l), k, lt, A.lt_or_ge(k, 1n))

def from1(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 64n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 1n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 63n, 1n, page1(), +i => l => from2(i, l), k, lt, A.lt_or_ge(k, 1n))

def from0(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 65n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, Nat.add(k, 0n)):
  T.turn(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, 1n, 64n, 0n, page0(), +i => l => from1(i, l), k, lt, A.lt_or_ge(k, 1n))

def line(+k: Nat, lt: M.Yes(Nat.is_lt(k, 65n))) -> T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, k):
  %A.add_zero(k) : T.Line(~st, ~pend, ~steps, draws(), P.rolls(), sorts(), 65n, 34n, 70n, 18n, _)
  from0(k, lt)

def start() -> X.Live:
  P.start(M.Nominal{}, F.T21{})

def dawn(+v: C.Days(1n)) -> C.Dawn(st, pend, 65n, 1n, 18n, sorts(), start(), v):
  T.dawn_of(~st, ~pend, 65n, 1n, 18n, sorts(), start(), v, 0n, 0n, [0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n], {==}, {==}, {==}, {==})

# For every arrival and every sequence of draws, at every rate r that n copies can do.
law runs:
  for +r: R.Rate
  for +n: Nat
  for +can: P.Can(r, n)
  for +w: +List<L.Day>
  L.Behind(r, n, C.lag(R.num(r), 35n, 1n, 18n), w, L.total(w, start(), sorts()))

def runs(r, n, can, w):
  T.steady(~st, ~pend, ~steps, ~draws(), ~P.rolls(), ~among, ~sorts(), ~65n, ~34n, ~70n, ~18n, ~line, 1n, start(), +v => dawn(v), r, n, can, w)
