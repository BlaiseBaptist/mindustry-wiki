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
import ./RandTable.bend as T
import ./Rate.bend as R

# Written by explore/random/table/table.mjs. The states in which the sorted print for one separator, set to
# item 0, can be one tick after a craft has ended, and where each draw takes it 35 ticks later.
# Timing Nominal, neighbour order T21.

def draws() -> +List<+List<Nat>>:
  O.draws([[], [], [], [], [], []])

def among(+rs: +List<Nat>) -> T.Among(draws(), X.dealt(draws(), rs), O.rolls()):
  O.one_of_four([[], [], [], [], [], []], {==}, rs)

def at(cells: +List<G.Cell>, order: +List<Nat>, clock: Nat, got: +List<+List<Nat>>) -> X.Live:
  X.Live{draws(), O.sorted_plant(M.Nominal{}, O.ways(F.T21{}, Game.West{}), O.four_of(), 0n, Some{5n}, Some{6n}), O.state(cells, order, clock, True{}), got}

def sorts() -> +List<L.Sort>:
  [L.Only{0n}, L.Rest{0n}]

def st(k: Nat) -> X.Live:
  match k:
    case 0n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 0n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 1n}, G.Belt{G.Empty{}, 536870912, 1n}, O.empty(), O.empty()], [0n, 3n, 4n, 5n, 6n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 1n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 36n}, O.empty(), O.empty()], [0n, 3n, 4n, 5n, 6n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 2n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 36n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 4n, 5n, 6n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 3n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 36n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 4n, 5n, 6n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 4n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 36n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 4n, 5n, 6n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 5n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 6n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 7n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 8n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 9n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 10n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 11n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 12n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 13n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 14n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 15n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 16n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 17n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 18n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 19n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 20n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 21n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 22n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 23n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 24n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 25n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 26n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 27n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 28n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 29n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 30n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 31n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 32n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 33n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 34n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 35n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 36n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 37n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 38n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 39n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 40n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 41n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 42n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 43n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 44n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 45n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 46n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 47n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 48n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 49n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 50n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 51n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 52n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 53n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 54n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 55n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 56n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 57n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 58n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 59n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 60n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 61n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 62n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 63n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 64n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 65n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 66n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 67n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 68n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 69n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 70n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 71n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 72n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 73n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 74n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 75n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 76n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 77n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 78n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 79n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 80n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 81n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 82n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 83n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 84n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 85n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 86n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 87n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 88n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 89n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 90n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 91n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 92n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 93n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 94n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 95n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 96n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 97n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 98n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 99n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 100n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 101n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 102n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 103n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 104n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 105n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 106n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 107n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 108n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 109n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 110n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 111n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 112n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 113n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 114n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 115n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 116n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 117n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 118n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 119n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 120n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 121n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 122n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 123n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 124n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 11n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 125n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 3n, 6n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 126n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 127n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 128n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 129n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 60n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 130n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 131n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 132n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 133n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 134n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 135n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 136n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 137n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 60n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 138n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 139n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 140n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 141n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 142n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 143n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 144n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 145n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 146n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 147n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 148n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 4n, 5n, 3n], 6n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 149n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 150n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 151n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 152n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 7n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 153n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 154n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 155n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 156n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 7n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 157n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 158n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 159n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 160n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 161n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{1n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 162n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{2n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 163n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 42n}, G.Belt{G.One{3n, 18790482}, 18790482, 0n}, O.empty(), O.empty()], [0n, 4n, 6n, 5n, 3n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 164n:
      at([O.craft([0n, 0n, 0n, 0n], 0, 2n), O.flips(), G.Still{}, G.Belt{G.One{0n, 18790482}, 18790482, 0n}, G.Belt{G.Empty{}, 536870912, 42n}, O.empty(), O.empty()], [0n, 6n, 3n, 5n, 4n], 16n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])
    case 165n+j:
      at([O.craft([0n, 0n, 0n, 0n], 0, 0n), O.flips(), G.Still{}, G.Belt{G.Empty{}, 536870912, 1n}, G.Belt{G.Empty{}, 536870912, 1n}, O.empty(), O.empty()], [0n, 3n, 4n, 5n, 6n], 1n, [[0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n]])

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
    case 17n:
      [1n, 0n, 0n, 0n]
    case 18n:
      [0n, 1n, 0n, 0n]
    case 19n:
      [0n, 0n, 1n, 0n]
    case 20n:
      [0n, 0n, 0n, 1n]
    case 21n:
      [1n, 0n, 0n, 0n]
    case 22n:
      [0n, 1n, 0n, 0n]
    case 23n:
      [0n, 0n, 1n, 0n]
    case 24n:
      [0n, 0n, 0n, 1n]
    case 25n:
      [1n, 0n, 0n, 0n]
    case 26n:
      [0n, 1n, 0n, 0n]
    case 27n:
      [0n, 0n, 1n, 0n]
    case 28n:
      [0n, 0n, 0n, 1n]
    case 29n:
      [1n, 0n, 0n, 0n]
    case 30n:
      [0n, 1n, 0n, 0n]
    case 31n:
      [0n, 0n, 1n, 0n]
    case 32n:
      [0n, 0n, 0n, 1n]
    case 33n:
      [1n, 0n, 0n, 0n]
    case 34n:
      [0n, 1n, 0n, 0n]
    case 35n:
      [0n, 0n, 1n, 0n]
    case 36n:
      [0n, 0n, 0n, 1n]
    case 37n:
      [1n, 0n, 0n, 0n]
    case 38n:
      [1n, 0n, 0n, 0n]
    case 39n:
      [0n, 1n, 0n, 0n]
    case 40n:
      [0n, 0n, 1n, 0n]
    case 41n:
      [0n, 0n, 0n, 1n]
    case 42n:
      [1n, 0n, 0n, 0n]
    case 43n:
      [0n, 1n, 0n, 0n]
    case 44n:
      [0n, 0n, 1n, 0n]
    case 45n:
      [0n, 0n, 0n, 1n]
    case 46n:
      [1n, 0n, 0n, 0n]
    case 47n:
      [0n, 1n, 0n, 0n]
    case 48n:
      [0n, 0n, 1n, 0n]
    case 49n:
      [0n, 0n, 0n, 1n]
    case 50n:
      [1n, 0n, 0n, 0n]
    case 51n:
      [0n, 1n, 0n, 0n]
    case 52n:
      [0n, 0n, 1n, 0n]
    case 53n:
      [0n, 0n, 0n, 1n]
    case 54n:
      [0n, 1n, 0n, 0n]
    case 55n:
      [0n, 0n, 1n, 0n]
    case 56n:
      [0n, 0n, 0n, 1n]
    case 57n:
      [1n, 0n, 0n, 0n]
    case 58n:
      [0n, 1n, 0n, 0n]
    case 59n:
      [0n, 0n, 1n, 0n]
    case 60n:
      [0n, 0n, 0n, 1n]
    case 61n:
      [1n, 0n, 0n, 0n]
    case 62n:
      [0n, 1n, 0n, 0n]
    case 63n:
      [0n, 0n, 1n, 0n]
    case 64n:
      [0n, 0n, 0n, 1n]
    case 65n:
      [1n, 0n, 0n, 0n]
    case 66n:
      [1n, 0n, 0n, 0n]
    case 67n:
      [0n, 1n, 0n, 0n]
    case 68n:
      [0n, 0n, 1n, 0n]
    case 69n:
      [0n, 0n, 0n, 1n]
    case 70n:
      [1n, 0n, 0n, 0n]
    case 71n:
      [0n, 1n, 0n, 0n]
    case 72n:
      [0n, 0n, 1n, 0n]
    case 73n:
      [0n, 0n, 0n, 1n]
    case 74n:
      [1n, 0n, 0n, 0n]
    case 75n:
      [0n, 1n, 0n, 0n]
    case 76n:
      [0n, 0n, 1n, 0n]
    case 77n:
      [0n, 0n, 0n, 1n]
    case 78n:
      [1n, 0n, 0n, 0n]
    case 79n:
      [0n, 1n, 0n, 0n]
    case 80n:
      [0n, 0n, 1n, 0n]
    case 81n:
      [0n, 0n, 0n, 1n]
    case 82n:
      [1n, 0n, 0n, 0n]
    case 83n:
      [0n, 1n, 0n, 0n]
    case 84n:
      [0n, 0n, 1n, 0n]
    case 85n:
      [0n, 0n, 0n, 1n]
    case 86n:
      [1n, 0n, 0n, 0n]
    case 87n:
      [0n, 1n, 0n, 0n]
    case 88n:
      [0n, 0n, 1n, 0n]
    case 89n:
      [0n, 0n, 0n, 1n]
    case 90n:
      [0n, 1n, 0n, 0n]
    case 91n:
      [0n, 0n, 1n, 0n]
    case 92n:
      [0n, 0n, 0n, 1n]
    case 93n:
      [1n, 0n, 0n, 0n]
    case 94n:
      [0n, 1n, 0n, 0n]
    case 95n:
      [0n, 0n, 1n, 0n]
    case 96n:
      [0n, 0n, 0n, 1n]
    case 97n:
      [1n, 0n, 0n, 0n]
    case 98n:
      [1n, 0n, 0n, 0n]
    case 99n:
      [0n, 1n, 0n, 0n]
    case 100n:
      [0n, 0n, 1n, 0n]
    case 101n:
      [0n, 0n, 0n, 1n]
    case 102n:
      [1n, 0n, 0n, 0n]
    case 103n:
      [0n, 1n, 0n, 0n]
    case 104n:
      [0n, 0n, 1n, 0n]
    case 105n:
      [0n, 0n, 0n, 1n]
    case 106n:
      [0n, 1n, 0n, 0n]
    case 107n:
      [0n, 0n, 1n, 0n]
    case 108n:
      [0n, 0n, 0n, 1n]
    case 109n:
      [1n, 0n, 0n, 0n]
    case 110n:
      [0n, 1n, 0n, 0n]
    case 111n:
      [0n, 0n, 1n, 0n]
    case 112n:
      [0n, 0n, 0n, 1n]
    case 113n:
      [1n, 0n, 0n, 0n]
    case 114n:
      [0n, 1n, 0n, 0n]
    case 115n:
      [0n, 0n, 1n, 0n]
    case 116n:
      [0n, 0n, 0n, 1n]
    case 117n:
      [1n, 0n, 0n, 0n]
    case 118n:
      [0n, 1n, 0n, 0n]
    case 119n:
      [0n, 0n, 1n, 0n]
    case 120n:
      [0n, 0n, 0n, 1n]
    case 121n:
      [1n, 0n, 0n, 0n]
    case 122n:
      [0n, 1n, 0n, 0n]
    case 123n:
      [0n, 0n, 1n, 0n]
    case 124n:
      [0n, 0n, 0n, 1n]
    case 125n:
      [1n, 0n, 0n, 0n]
    case 126n:
      [1n, 0n, 0n, 0n]
    case 127n:
      [0n, 1n, 0n, 0n]
    case 128n:
      [0n, 0n, 1n, 0n]
    case 129n:
      [0n, 0n, 0n, 1n]
    case 130n:
      [1n, 0n, 0n, 0n]
    case 131n:
      [0n, 1n, 0n, 0n]
    case 132n:
      [0n, 0n, 1n, 0n]
    case 133n:
      [0n, 0n, 0n, 1n]
    case 134n:
      [0n, 1n, 0n, 0n]
    case 135n:
      [0n, 0n, 1n, 0n]
    case 136n:
      [0n, 0n, 0n, 1n]
    case 137n:
      [1n, 0n, 0n, 0n]
    case 138n:
      [0n, 1n, 0n, 0n]
    case 139n:
      [0n, 0n, 1n, 0n]
    case 140n:
      [0n, 0n, 0n, 1n]
    case 141n:
      [1n, 0n, 0n, 0n]
    case 142n:
      [0n, 1n, 0n, 0n]
    case 143n:
      [0n, 0n, 1n, 0n]
    case 144n:
      [0n, 0n, 0n, 1n]
    case 145n:
      [1n, 0n, 0n, 0n]
    case 146n:
      [0n, 1n, 0n, 0n]
    case 147n:
      [0n, 0n, 1n, 0n]
    case 148n:
      [0n, 0n, 0n, 1n]
    case 149n:
      [1n, 0n, 0n, 0n]
    case 150n:
      [0n, 1n, 0n, 0n]
    case 151n:
      [0n, 0n, 1n, 0n]
    case 152n:
      [0n, 0n, 0n, 1n]
    case 153n:
      [0n, 1n, 0n, 0n]
    case 154n:
      [0n, 0n, 1n, 0n]
    case 155n:
      [0n, 0n, 0n, 1n]
    case 156n:
      [1n, 0n, 0n, 0n]
    case 157n:
      [0n, 1n, 0n, 0n]
    case 158n:
      [0n, 0n, 1n, 0n]
    case 159n:
      [0n, 0n, 0n, 1n]
    case 160n:
      [1n, 0n, 0n, 0n]
    case 161n:
      [0n, 1n, 0n, 0n]
    case 162n:
      [0n, 0n, 1n, 0n]
    case 163n:
      [0n, 0n, 0n, 1n]
    case 164n:
      [1n, 0n, 0n, 0n]
    case 165n+j:
      []

def steps(k: Nat) -> +List<T.Step>:
  match k:
    case 0n:
      [T.Step{1n, [1n], [0n, 0n, 0n, 0n]}, T.Step{2n, [0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{3n, [0n, 0n, 1n], [0n, 0n, 0n, 0n]}, T.Step{4n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 0n]}]
    case 1n:
      [T.Step{5n, [1n], [1n, 0n, 0n, 0n]}, T.Step{6n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 2n:
      [T.Step{9n, [1n], [0n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 3n:
      [T.Step{9n, [1n], [0n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 4n:
      [T.Step{9n, [1n], [0n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 5n:
      [T.Step{13n, [1n], [1n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 6n:
      [T.Step{17n, [1n], [0n, 1n, 0n, 0n]}, T.Step{18n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{19n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{20n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 7n:
      [T.Step{17n, [1n], [0n, 0n, 1n, 0n]}, T.Step{18n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{19n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{20n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 8n:
      [T.Step{17n, [1n], [0n, 0n, 0n, 1n]}, T.Step{18n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{19n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{20n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 9n:
      [T.Step{21n, [1n], [1n, 0n, 0n, 0n]}, T.Step{22n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{23n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{24n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 10n:
      [T.Step{25n, [1n], [0n, 1n, 0n, 0n]}, T.Step{26n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{27n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 11n:
      [T.Step{25n, [1n], [0n, 0n, 1n, 0n]}, T.Step{26n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{27n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 12n:
      [T.Step{25n, [1n], [0n, 0n, 0n, 1n]}, T.Step{26n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{27n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 13n:
      [T.Step{29n, [1n], [1n, 0n, 0n, 0n]}, T.Step{30n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 14n:
      [T.Step{33n, [1n], [0n, 1n, 0n, 0n]}, T.Step{34n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{35n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{36n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 15n:
      [T.Step{33n, [1n], [0n, 0n, 1n, 0n]}, T.Step{34n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{35n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{36n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 16n:
      [T.Step{33n, [1n], [0n, 0n, 0n, 1n]}, T.Step{34n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{35n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{36n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 17n:
      [T.Step{37n, [1n], [1n, 0n, 0n, 0n]}, T.Step{30n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 18n:
      [T.Step{38n, [1n], [0n, 1n, 0n, 0n]}, T.Step{39n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{40n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 19n:
      [T.Step{38n, [1n], [0n, 0n, 1n, 0n]}, T.Step{39n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{40n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 20n:
      [T.Step{38n, [1n], [0n, 0n, 0n, 1n]}, T.Step{39n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{40n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 21n:
      [T.Step{42n, [1n], [1n, 0n, 0n, 0n]}, T.Step{43n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{45n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 22n:
      [T.Step{46n, [1n], [0n, 1n, 0n, 0n]}, T.Step{47n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{48n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{49n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 23n:
      [T.Step{46n, [1n], [0n, 0n, 1n, 0n]}, T.Step{47n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{48n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{49n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 24n:
      [T.Step{46n, [1n], [0n, 0n, 0n, 1n]}, T.Step{47n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{48n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{49n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 25n:
      [T.Step{50n, [1n], [1n, 0n, 0n, 0n]}, T.Step{51n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{52n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{53n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 26n:
      [T.Step{46n, [1n], [0n, 1n, 0n, 0n]}, T.Step{54n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{55n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 27n:
      [T.Step{46n, [1n], [0n, 0n, 1n, 0n]}, T.Step{54n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{55n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 28n:
      [T.Step{46n, [1n], [0n, 0n, 0n, 1n]}, T.Step{54n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{55n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 29n:
      [T.Step{57n, [1n], [1n, 0n, 0n, 0n]}, T.Step{58n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{59n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{60n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 30n:
      [T.Step{61n, [1n], [0n, 1n, 0n, 0n]}, T.Step{62n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{63n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{64n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 31n:
      [T.Step{61n, [1n], [0n, 0n, 1n, 0n]}, T.Step{62n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{63n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{64n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 32n:
      [T.Step{61n, [1n], [0n, 0n, 0n, 1n]}, T.Step{62n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{63n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{64n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 33n:
      [T.Step{65n, [1n], [1n, 0n, 0n, 0n]}, T.Step{58n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{59n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{60n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 34n:
      [T.Step{66n, [1n], [0n, 1n, 0n, 0n]}, T.Step{67n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{68n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 35n:
      [T.Step{66n, [1n], [0n, 0n, 1n, 0n]}, T.Step{67n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{68n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 36n:
      [T.Step{66n, [1n], [0n, 0n, 0n, 1n]}, T.Step{67n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{68n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 37n:
      [T.Step{57n, [1n], [1n, 0n, 0n, 0n]}, T.Step{58n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{59n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{60n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 38n:
      [T.Step{70n, [1n], [1n, 0n, 0n, 0n]}, T.Step{71n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{72n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{73n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 39n:
      [T.Step{66n, [1n], [0n, 1n, 0n, 0n]}, T.Step{67n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{68n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 40n:
      [T.Step{66n, [1n], [0n, 0n, 1n, 0n]}, T.Step{67n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{68n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 41n:
      [T.Step{66n, [1n], [0n, 0n, 0n, 1n]}, T.Step{67n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{68n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 42n:
      [T.Step{74n, [1n], [1n, 0n, 0n, 0n]}, T.Step{75n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{76n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{77n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 43n:
      [T.Step{78n, [1n], [0n, 1n, 0n, 0n]}, T.Step{79n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{80n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{81n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 44n:
      [T.Step{78n, [1n], [0n, 0n, 1n, 0n]}, T.Step{79n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{80n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{81n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 45n:
      [T.Step{78n, [1n], [0n, 0n, 0n, 1n]}, T.Step{79n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{80n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{81n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 46n:
      [T.Step{82n, [1n], [1n, 0n, 0n, 0n]}, T.Step{83n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{84n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{85n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 47n:
      [T.Step{86n, [1n], [0n, 1n, 0n, 0n]}, T.Step{87n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{88n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 48n:
      [T.Step{86n, [1n], [0n, 0n, 1n, 0n]}, T.Step{87n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{88n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 49n:
      [T.Step{86n, [1n], [0n, 0n, 0n, 1n]}, T.Step{87n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{88n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 50n:
      [T.Step{74n, [1n], [1n, 0n, 0n, 0n]}, T.Step{75n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{76n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{77n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 51n:
      [T.Step{86n, [1n], [0n, 1n, 0n, 0n]}, T.Step{90n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{91n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{92n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 52n:
      [T.Step{86n, [1n], [0n, 0n, 1n, 0n]}, T.Step{90n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{91n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{92n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 53n:
      [T.Step{86n, [1n], [0n, 0n, 0n, 1n]}, T.Step{90n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{91n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{92n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 54n:
      [T.Step{86n, [1n], [0n, 1n, 0n, 0n]}, T.Step{87n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{88n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 55n:
      [T.Step{86n, [1n], [0n, 0n, 1n, 0n]}, T.Step{87n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{88n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 56n:
      [T.Step{86n, [1n], [0n, 0n, 0n, 1n]}, T.Step{87n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{88n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 57n:
      [T.Step{5n, [1n], [1n, 0n, 0n, 0n]}, T.Step{6n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 58n:
      [T.Step{93n, [1n], [0n, 1n, 0n, 0n]}, T.Step{94n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{95n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{96n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 59n:
      [T.Step{93n, [1n], [0n, 0n, 1n, 0n]}, T.Step{94n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{95n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{96n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 60n:
      [T.Step{93n, [1n], [0n, 0n, 0n, 1n]}, T.Step{94n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{95n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{96n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 61n:
      [T.Step{97n, [1n], [1n, 0n, 0n, 0n]}, T.Step{6n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 62n:
      [T.Step{98n, [1n], [0n, 1n, 0n, 0n]}, T.Step{99n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{100n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 63n:
      [T.Step{98n, [1n], [0n, 0n, 1n, 0n]}, T.Step{99n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{100n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 64n:
      [T.Step{98n, [1n], [0n, 0n, 0n, 1n]}, T.Step{99n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{100n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 65n:
      [T.Step{5n, [1n], [1n, 0n, 0n, 0n]}, T.Step{6n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 66n:
      [T.Step{102n, [1n], [1n, 0n, 0n, 0n]}, T.Step{103n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{104n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{105n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 67n:
      [T.Step{98n, [1n], [0n, 1n, 0n, 0n]}, T.Step{99n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{100n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 68n:
      [T.Step{98n, [1n], [0n, 0n, 1n, 0n]}, T.Step{99n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{100n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 69n:
      [T.Step{98n, [1n], [0n, 0n, 0n, 1n]}, T.Step{99n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{100n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 70n:
      [T.Step{5n, [1n], [1n, 0n, 0n, 0n]}, T.Step{6n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{7n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{8n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 71n:
      [T.Step{98n, [1n], [0n, 1n, 0n, 0n]}, T.Step{106n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{107n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{108n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 72n:
      [T.Step{98n, [1n], [0n, 0n, 1n, 0n]}, T.Step{106n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{107n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{108n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 73n:
      [T.Step{98n, [1n], [0n, 0n, 0n, 1n]}, T.Step{106n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{107n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{108n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 74n:
      [T.Step{109n, [1n], [1n, 0n, 0n, 0n]}, T.Step{110n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{111n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{112n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 75n:
      [T.Step{113n, [1n], [0n, 1n, 0n, 0n]}, T.Step{114n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{115n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{116n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 76n:
      [T.Step{113n, [1n], [0n, 0n, 1n, 0n]}, T.Step{114n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{115n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{116n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 77n:
      [T.Step{113n, [1n], [0n, 0n, 0n, 1n]}, T.Step{114n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{115n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{116n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 78n:
      [T.Step{117n, [1n], [1n, 0n, 0n, 0n]}, T.Step{110n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{111n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{112n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 79n:
      [T.Step{9n, [1n], [0n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 80n:
      [T.Step{9n, [1n], [0n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 81n:
      [T.Step{9n, [1n], [0n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 82n:
      [T.Step{109n, [1n], [1n, 0n, 0n, 0n]}, T.Step{110n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{111n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{112n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 83n:
      [T.Step{9n, [1n], [0n, 1n, 0n, 0n]}, T.Step{118n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{119n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{120n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 84n:
      [T.Step{9n, [1n], [0n, 0n, 1n, 0n]}, T.Step{118n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{119n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{120n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 85n:
      [T.Step{9n, [1n], [0n, 0n, 0n, 1n]}, T.Step{118n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{119n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{120n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 86n:
      [T.Step{121n, [1n], [1n, 0n, 0n, 0n]}, T.Step{122n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{123n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{124n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 87n:
      [T.Step{9n, [1n], [0n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 88n:
      [T.Step{9n, [1n], [0n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 89n:
      [T.Step{9n, [1n], [0n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 90n:
      [T.Step{9n, [1n], [0n, 1n, 0n, 0n]}, T.Step{10n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 91n:
      [T.Step{9n, [1n], [0n, 0n, 1n, 0n]}, T.Step{10n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 92n:
      [T.Step{9n, [1n], [0n, 0n, 0n, 1n]}, T.Step{10n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{11n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{12n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 93n:
      [T.Step{125n, [1n], [1n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 94n:
      [T.Step{126n, [1n], [0n, 1n, 0n, 0n]}, T.Step{127n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{128n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 95n:
      [T.Step{126n, [1n], [0n, 0n, 1n, 0n]}, T.Step{127n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{128n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 96n:
      [T.Step{126n, [1n], [0n, 0n, 0n, 1n]}, T.Step{127n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{128n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 97n:
      [T.Step{13n, [1n], [1n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 98n:
      [T.Step{130n, [1n], [1n, 0n, 0n, 0n]}, T.Step{131n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{132n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{133n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 99n:
      [T.Step{126n, [1n], [0n, 1n, 0n, 0n]}, T.Step{127n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{128n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 100n:
      [T.Step{126n, [1n], [0n, 0n, 1n, 0n]}, T.Step{127n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{128n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 101n:
      [T.Step{126n, [1n], [0n, 0n, 0n, 1n]}, T.Step{127n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{128n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 102n:
      [T.Step{13n, [1n], [1n, 0n, 0n, 0n]}, T.Step{14n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{15n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{16n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 103n:
      [T.Step{126n, [1n], [0n, 1n, 0n, 0n]}, T.Step{134n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{135n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{136n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 104n:
      [T.Step{126n, [1n], [0n, 0n, 1n, 0n]}, T.Step{134n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{135n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{136n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 105n:
      [T.Step{126n, [1n], [0n, 0n, 0n, 1n]}, T.Step{134n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{135n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{136n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 106n:
      [T.Step{126n, [1n], [0n, 1n, 0n, 0n]}, T.Step{127n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{128n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 107n:
      [T.Step{126n, [1n], [0n, 0n, 1n, 0n]}, T.Step{127n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{128n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 108n:
      [T.Step{126n, [1n], [0n, 0n, 0n, 1n]}, T.Step{127n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{128n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{129n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 109n:
      [T.Step{137n, [1n], [1n, 0n, 0n, 0n]}, T.Step{138n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{139n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{140n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 110n:
      [T.Step{141n, [1n], [0n, 1n, 0n, 0n]}, T.Step{142n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{143n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{144n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 111n:
      [T.Step{141n, [1n], [0n, 0n, 1n, 0n]}, T.Step{142n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{143n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{144n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 112n:
      [T.Step{141n, [1n], [0n, 0n, 0n, 1n]}, T.Step{142n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{143n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{144n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 113n:
      [T.Step{145n, [1n], [1n, 0n, 0n, 0n]}, T.Step{138n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{139n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{140n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 114n:
      [T.Step{25n, [1n], [0n, 1n, 0n, 0n]}, T.Step{26n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{27n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 115n:
      [T.Step{25n, [1n], [0n, 0n, 1n, 0n]}, T.Step{26n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{27n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 116n:
      [T.Step{25n, [1n], [0n, 0n, 0n, 1n]}, T.Step{26n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{27n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 117n:
      [T.Step{137n, [1n], [1n, 0n, 0n, 0n]}, T.Step{138n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{139n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{140n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 118n:
      [T.Step{25n, [1n], [0n, 1n, 0n, 0n]}, T.Step{26n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{27n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 119n:
      [T.Step{25n, [1n], [0n, 0n, 1n, 0n]}, T.Step{26n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{27n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 120n:
      [T.Step{25n, [1n], [0n, 0n, 0n, 1n]}, T.Step{26n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{27n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{28n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 121n:
      [T.Step{137n, [1n], [1n, 0n, 0n, 0n]}, T.Step{138n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{139n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{140n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 122n:
      [T.Step{25n, [1n], [0n, 1n, 0n, 0n]}, T.Step{146n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{147n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{148n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 123n:
      [T.Step{25n, [1n], [0n, 0n, 1n, 0n]}, T.Step{146n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{147n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{148n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 124n:
      [T.Step{25n, [1n], [0n, 0n, 0n, 1n]}, T.Step{146n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{147n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{148n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 125n:
      [T.Step{29n, [1n], [1n, 0n, 0n, 0n]}, T.Step{30n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 126n:
      [T.Step{149n, [1n], [1n, 0n, 0n, 0n]}, T.Step{150n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{151n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{152n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 127n:
      [T.Step{38n, [1n], [0n, 1n, 0n, 0n]}, T.Step{39n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{40n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 128n:
      [T.Step{38n, [1n], [0n, 0n, 1n, 0n]}, T.Step{39n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{40n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 129n:
      [T.Step{38n, [1n], [0n, 0n, 0n, 1n]}, T.Step{39n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{40n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 130n:
      [T.Step{29n, [1n], [1n, 0n, 0n, 0n]}, T.Step{30n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{31n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{32n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 131n:
      [T.Step{38n, [1n], [0n, 1n, 0n, 0n]}, T.Step{153n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{154n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{155n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 132n:
      [T.Step{38n, [1n], [0n, 0n, 1n, 0n]}, T.Step{153n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{154n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{155n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 133n:
      [T.Step{38n, [1n], [0n, 0n, 0n, 1n]}, T.Step{153n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{154n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{155n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 134n:
      [T.Step{38n, [1n], [0n, 1n, 0n, 0n]}, T.Step{39n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{40n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 135n:
      [T.Step{38n, [1n], [0n, 0n, 1n, 0n]}, T.Step{39n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{40n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 136n:
      [T.Step{38n, [1n], [0n, 0n, 0n, 1n]}, T.Step{39n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{40n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{41n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 137n:
      [T.Step{42n, [1n], [1n, 0n, 0n, 0n]}, T.Step{43n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{45n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 138n:
      [T.Step{156n, [1n], [0n, 1n, 0n, 0n]}, T.Step{157n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{158n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{159n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 139n:
      [T.Step{156n, [1n], [0n, 0n, 1n, 0n]}, T.Step{157n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{158n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{159n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 140n:
      [T.Step{156n, [1n], [0n, 0n, 0n, 1n]}, T.Step{157n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{158n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{159n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 141n:
      [T.Step{160n, [1n], [1n, 0n, 0n, 0n]}, T.Step{43n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{45n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 142n:
      [T.Step{46n, [1n], [0n, 1n, 0n, 0n]}, T.Step{54n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{55n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 143n:
      [T.Step{46n, [1n], [0n, 0n, 1n, 0n]}, T.Step{54n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{55n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 144n:
      [T.Step{46n, [1n], [0n, 0n, 0n, 1n]}, T.Step{54n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{55n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 145n:
      [T.Step{42n, [1n], [1n, 0n, 0n, 0n]}, T.Step{43n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{44n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{45n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 146n:
      [T.Step{46n, [1n], [0n, 1n, 0n, 0n]}, T.Step{54n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{55n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 147n:
      [T.Step{46n, [1n], [0n, 0n, 1n, 0n]}, T.Step{54n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{55n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 148n:
      [T.Step{46n, [1n], [0n, 0n, 0n, 1n]}, T.Step{54n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{55n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{56n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 149n:
      [T.Step{57n, [1n], [1n, 0n, 0n, 0n]}, T.Step{58n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{59n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{60n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 150n:
      [T.Step{66n, [1n], [0n, 1n, 0n, 0n]}, T.Step{161n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{162n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{163n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 151n:
      [T.Step{66n, [1n], [0n, 0n, 1n, 0n]}, T.Step{161n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{162n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{163n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 152n:
      [T.Step{66n, [1n], [0n, 0n, 0n, 1n]}, T.Step{161n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{162n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{163n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 153n:
      [T.Step{66n, [1n], [0n, 1n, 0n, 0n]}, T.Step{67n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{68n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 154n:
      [T.Step{66n, [1n], [0n, 0n, 1n, 0n]}, T.Step{67n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{68n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 155n:
      [T.Step{66n, [1n], [0n, 0n, 0n, 1n]}, T.Step{67n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{68n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{69n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 156n:
      [T.Step{164n, [1n], [1n, 0n, 0n, 0n]}, T.Step{75n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{76n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{77n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 157n:
      [T.Step{86n, [1n], [0n, 1n, 0n, 0n]}, T.Step{87n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{88n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 158n:
      [T.Step{86n, [1n], [0n, 0n, 1n, 0n]}, T.Step{87n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{88n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 159n:
      [T.Step{86n, [1n], [0n, 0n, 0n, 1n]}, T.Step{87n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{88n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{89n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 160n:
      [T.Step{74n, [1n], [1n, 0n, 0n, 0n]}, T.Step{75n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{76n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{77n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 161n:
      [T.Step{98n, [1n], [0n, 1n, 0n, 0n]}, T.Step{99n, [0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{100n, [0n, 0n, 1n], [0n, 1n, 0n, 0n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 1n, 0n, 0n]}]
    case 162n:
      [T.Step{98n, [1n], [0n, 0n, 1n, 0n]}, T.Step{99n, [0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{100n, [0n, 0n, 1n], [0n, 0n, 1n, 0n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 0n, 1n, 0n]}]
    case 163n:
      [T.Step{98n, [1n], [0n, 0n, 0n, 1n]}, T.Step{99n, [0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{100n, [0n, 0n, 1n], [0n, 0n, 0n, 1n]}, T.Step{101n, [0n, 0n, 0n, 1n], [0n, 0n, 0n, 1n]}]
    case 164n:
      [T.Step{109n, [1n], [1n, 0n, 0n, 0n]}, T.Step{110n, [0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{111n, [0n, 0n, 1n], [1n, 0n, 0n, 0n]}, T.Step{112n, [0n, 0n, 0n, 1n], [1n, 0n, 0n, 0n]}]
    case 165n+j:
      []

def page0() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 0n):
  {==}

def page4() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 4n):
  {==}

def page8() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 8n):
  {==}

def page12() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 12n):
  {==}

def page16() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 16n):
  {==}

def page20() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 20n):
  {==}

def page24() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 24n):
  {==}

def page28() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 28n):
  {==}

def page32() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 32n):
  {==}

def page36() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 36n):
  {==}

def page40() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 40n):
  {==}

def page44() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 44n):
  {==}

def page48() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 48n):
  {==}

def page52() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 52n):
  {==}

def page56() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 56n):
  {==}

def page60() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 60n):
  {==}

def page64() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 64n):
  {==}

def page68() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 68n):
  {==}

def page72() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 72n):
  {==}

def page76() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 76n):
  {==}

def page80() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 80n):
  {==}

def page84() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 84n):
  {==}

def page88() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 88n):
  {==}

def page92() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 92n):
  {==}

def page96() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 96n):
  {==}

def page100() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 100n):
  {==}

def page104() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 104n):
  {==}

def page108() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 108n):
  {==}

def page112() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 112n):
  {==}

def page116() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 116n):
  {==}

def page120() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 120n):
  {==}

def page124() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 124n):
  {==}

def page128() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 128n):
  {==}

def page132() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 132n):
  {==}

def page136() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 136n):
  {==}

def page140() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 140n):
  {==}

def page144() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 144n):
  {==}

def page148() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 148n):
  {==}

def page152() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 152n):
  {==}

def page156() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 156n):
  {==}

def page160() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 160n):
  {==}

def page164() -> T.Page(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 1n, 164n):
  {==}

def none_past(+lo: Nat, +i: Nat, lt: M.Yes(Nat.is_lt(i, 0n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(i, lo)):
  Empty.absurd(T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(i, lo)), A.not_lt_zero(i, lt))

def from164(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 1n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 164n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 1n, 0n, 164n, page164(), +i => l => none_past(165n, i, l), k, lt, A.lt_or_ge(k, 1n))

def from160(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 5n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 160n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 1n, 160n, page160(), +i => l => from164(i, l), k, lt, A.lt_or_ge(k, 4n))

def from156(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 9n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 156n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 5n, 156n, page156(), +i => l => from160(i, l), k, lt, A.lt_or_ge(k, 4n))

def from152(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 13n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 152n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 9n, 152n, page152(), +i => l => from156(i, l), k, lt, A.lt_or_ge(k, 4n))

def from148(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 17n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 148n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 13n, 148n, page148(), +i => l => from152(i, l), k, lt, A.lt_or_ge(k, 4n))

def from144(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 21n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 144n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 17n, 144n, page144(), +i => l => from148(i, l), k, lt, A.lt_or_ge(k, 4n))

def from140(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 25n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 140n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 21n, 140n, page140(), +i => l => from144(i, l), k, lt, A.lt_or_ge(k, 4n))

def from136(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 29n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 136n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 25n, 136n, page136(), +i => l => from140(i, l), k, lt, A.lt_or_ge(k, 4n))

def from132(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 33n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 132n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 29n, 132n, page132(), +i => l => from136(i, l), k, lt, A.lt_or_ge(k, 4n))

def from128(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 37n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 128n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 33n, 128n, page128(), +i => l => from132(i, l), k, lt, A.lt_or_ge(k, 4n))

def from124(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 41n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 124n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 37n, 124n, page124(), +i => l => from128(i, l), k, lt, A.lt_or_ge(k, 4n))

def from120(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 45n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 120n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 41n, 120n, page120(), +i => l => from124(i, l), k, lt, A.lt_or_ge(k, 4n))

def from116(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 49n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 116n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 45n, 116n, page116(), +i => l => from120(i, l), k, lt, A.lt_or_ge(k, 4n))

def from112(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 53n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 112n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 49n, 112n, page112(), +i => l => from116(i, l), k, lt, A.lt_or_ge(k, 4n))

def from108(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 57n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 108n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 53n, 108n, page108(), +i => l => from112(i, l), k, lt, A.lt_or_ge(k, 4n))

def from104(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 61n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 104n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 57n, 104n, page104(), +i => l => from108(i, l), k, lt, A.lt_or_ge(k, 4n))

def from100(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 65n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 100n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 61n, 100n, page100(), +i => l => from104(i, l), k, lt, A.lt_or_ge(k, 4n))

def from96(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 69n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 96n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 65n, 96n, page96(), +i => l => from100(i, l), k, lt, A.lt_or_ge(k, 4n))

def from92(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 73n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 92n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 69n, 92n, page92(), +i => l => from96(i, l), k, lt, A.lt_or_ge(k, 4n))

def from88(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 77n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 88n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 73n, 88n, page88(), +i => l => from92(i, l), k, lt, A.lt_or_ge(k, 4n))

def from84(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 81n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 84n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 77n, 84n, page84(), +i => l => from88(i, l), k, lt, A.lt_or_ge(k, 4n))

def from80(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 85n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 80n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 81n, 80n, page80(), +i => l => from84(i, l), k, lt, A.lt_or_ge(k, 4n))

def from76(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 89n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 76n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 85n, 76n, page76(), +i => l => from80(i, l), k, lt, A.lt_or_ge(k, 4n))

def from72(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 93n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 72n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 89n, 72n, page72(), +i => l => from76(i, l), k, lt, A.lt_or_ge(k, 4n))

def from68(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 97n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 68n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 93n, 68n, page68(), +i => l => from72(i, l), k, lt, A.lt_or_ge(k, 4n))

def from64(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 101n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 64n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 97n, 64n, page64(), +i => l => from68(i, l), k, lt, A.lt_or_ge(k, 4n))

def from60(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 105n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 60n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 101n, 60n, page60(), +i => l => from64(i, l), k, lt, A.lt_or_ge(k, 4n))

def from56(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 109n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 56n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 105n, 56n, page56(), +i => l => from60(i, l), k, lt, A.lt_or_ge(k, 4n))

def from52(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 113n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 52n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 109n, 52n, page52(), +i => l => from56(i, l), k, lt, A.lt_or_ge(k, 4n))

def from48(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 117n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 48n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 113n, 48n, page48(), +i => l => from52(i, l), k, lt, A.lt_or_ge(k, 4n))

def from44(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 121n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 44n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 117n, 44n, page44(), +i => l => from48(i, l), k, lt, A.lt_or_ge(k, 4n))

def from40(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 125n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 40n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 121n, 40n, page40(), +i => l => from44(i, l), k, lt, A.lt_or_ge(k, 4n))

def from36(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 129n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 36n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 125n, 36n, page36(), +i => l => from40(i, l), k, lt, A.lt_or_ge(k, 4n))

def from32(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 133n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 32n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 129n, 32n, page32(), +i => l => from36(i, l), k, lt, A.lt_or_ge(k, 4n))

def from28(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 137n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 28n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 133n, 28n, page28(), +i => l => from32(i, l), k, lt, A.lt_or_ge(k, 4n))

def from24(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 141n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 24n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 137n, 24n, page24(), +i => l => from28(i, l), k, lt, A.lt_or_ge(k, 4n))

def from20(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 145n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 20n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 141n, 20n, page20(), +i => l => from24(i, l), k, lt, A.lt_or_ge(k, 4n))

def from16(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 149n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 16n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 145n, 16n, page16(), +i => l => from20(i, l), k, lt, A.lt_or_ge(k, 4n))

def from12(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 153n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 12n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 149n, 12n, page12(), +i => l => from16(i, l), k, lt, A.lt_or_ge(k, 4n))

def from8(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 157n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 8n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 153n, 8n, page8(), +i => l => from12(i, l), k, lt, A.lt_or_ge(k, 4n))

def from4(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 161n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 4n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 157n, 4n, page4(), +i => l => from8(i, l), k, lt, A.lt_or_ge(k, 4n))

def from0(+k: Nat, +lt: M.Yes(Nat.is_lt(k, 165n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, Nat.add(k, 0n)):
  T.turn(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, 4n, 161n, 0n, page0(), +i => l => from4(i, l), k, lt, A.lt_or_ge(k, 4n))

def line(+k: Nat, lt: M.Yes(Nat.is_lt(k, 165n))) -> T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, k):
  %A.add_zero(k) : T.Line(~st, ~pend, ~steps, draws(), O.rolls(), sorts(), 165n, 34n, 35n, 9n, _)
  from0(k, lt)

def start() -> X.Live:
  O.sorted_start(M.Nominal{}, F.T21{}, 0n)

def dawn(+v: C.Days(1n)) -> C.Dawn(st, pend, 165n, 1n, 9n, sorts(), start(), v):
  T.dawn_of(~st, ~pend, 165n, 1n, 9n, sorts(), start(), v, 0n, 0n, [0n, 0n, 0n, 0n], [0n, 0n, 0n, 0n], {==}, {==}, {==}, {==})

# For every arrival and every sequence of draws, at every rate r that n copies can do.
law runs:
  for +r: R.Rate
  for +n: Nat
  for +can: O.Can(r, n)
  for +w: +List<L.Day>
  L.Behind(r, n, C.lag(R.num(r), 35n, 1n, 9n), w, L.total(w, start(), sorts()))

def runs(r, n, can, w):
  T.steady(~st, ~pend, ~steps, ~draws(), ~O.rolls(), ~among, ~sorts(), ~165n, ~34n, ~35n, ~9n, ~line, 1n, start(), +v => dawn(v), r, n, can, w)
