import Base
import ../../model/Cycle.bend as C
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Runs.bend as Runs
import ../../model/Supply.bend as S

# Checked by --verdict.

# 1.5 silicon from 1 coal and 3 sand per second: too little coal.
def starved() -> R.Request:
  R.Request{R.Rate{15n, 9n}, R.Rate{1n, 0n}, R.Rate{3n, 0n}}

# 1.5 silicon from 1.5 coal and 3 sand per second: exactly enough of both.
def balanced() -> R.Request:
  R.Request{R.Rate{15n, 9n}, R.Rate{15n, 9n}, R.Rate{3n, 0n}}

# 1.5 silicon from 2 coal and 2.9 sand per second: too little sand.
def gritless() -> R.Request:
  R.Request{R.Rate{15n, 9n}, R.Rate{2n, 0n}, R.Rate{29n, 9n}}

# No layout and no number of copies serves the starved request.
def no_layout() -> S.Refuted(starved()):
  S.starved(starved(), Inl{{==}})

def no_sand_layout() -> S.Refuted(gritless()):
  S.starved(gritless(), Inr{{==}})

# The balanced request meets both inequalities (which does not mean it is served).
def enough() -> S.Fits(balanced()):
  ({==}, {==})

# The decision, run.
def fits(-q: R.Request, o: S.Fits(q) | S.Refuted(q)) -> Bool:
  match o:
    case Inl{x}:
      True{}
    case Inr{x}:
      False{}

def decides_starved() -> {fits(starved(), S.possible(starved())) == False{} : Bool}:
  {==}

def decides_gritless() -> {fits(gritless(), S.possible(gritless())) == False{} : Bool}:
  {==}

def decides_balanced() -> {fits(balanced(), S.possible(balanced())) == True{} : Bool}:
  {==}

# The refutation applies to a concrete print: the working 4x2 print of
# tests/model/machine.bend, here as 3 copies.
def print4x2() -> G.Layout:
  G.Layout{4n, 2n, [G.Tile{G.Smelter{}, 1n, 0n, G.East{}, []}, G.Tile{G.Conveyor{}, 0n, 0n, G.East{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, G.East{}, []}, G.Tile{G.Conveyor{}, 3n, 0n, G.East{}, []},
    G.Tile{G.Node{}, 3n, 1n, G.East{}, [G.Link{1n, 0n}]}]}

def three_copies(ok: Runs.runs(starved(), print4x2(), 3n)) -> Empty:
  no_layout()(print4x2(), 3n, ok)

# Conservation, instantiated for that print at both timings.
def nominal_coal() -> {Nat.is_le(
    C.made(~M.Live, ~M.step, ~M.silicon, 900n, M.init(M.Job{print4x2(), balanced(), M.Nominal{}})),
    C.made(~M.Live, ~M.step, ~M.coal, 900n, M.init(M.Job{print4x2(), balanced(), M.Nominal{}}))) == True{} : Bool}:
  S.silicon_le_coal(M.Job{print4x2(), balanced(), M.Nominal{}}, 900n)

def float_sand() -> {Nat.is_le(
    Nat.mul(2n, C.made(~M.Live, ~M.step, ~M.silicon, 900n, M.init(M.Job{print4x2(), balanced(), M.Float{}}))),
    C.made(~M.Live, ~M.step, ~M.sand, 900n, M.init(M.Job{print4x2(), balanced(), M.Float{}}))) == True{} : Bool}:
  S.silicon_le_sand(M.Job{print4x2(), balanced(), M.Float{}}, 900n)

# A machine starts with nothing in it.
def empty_at_start() -> {S.held(S.OfSand{}, M.init(M.Job{print4x2(), balanced(), M.Nominal{}})) == 0n : Nat}:
  S.init_empty(S.OfSand{}, M.Job{print4x2(), balanced(), M.Nominal{}})
