import Base
import ../../model/Blocks.bend as B
import ../../model/Cycle.bend as C
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Timing.bend as T
import ../../model/Yield.bend as Y

# model/Yield.bend on small prints. main runs one and compares: a test, not a proof.

# One smelter, 4x2, with the grid's links given.
def one(grid: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    grid}

def lit() -> B.Design:
  one([Game.Link{3n, 1n}])

def dark() -> B.Design:
  one([])

def one_powered() -> {Y.powered(lit()) == 1n : Nat}:
  {==}

# Without the grid the smelter doesn't count.
def none_powered() -> {Y.powered(dark()) == 0n : Nat}:
  {==}

def clean() -> Y.CleanInlets(Y.inlets_in(lit())):
  ({==}, ({==}, Unit{}))

# At most one silicon per 40 ticks, whatever the timing, luck and time.
def lit_limit(+t: M.Timing, +l: B.Luck, +n: Nat) ->
    T.Le(Nat.mul(Y.made_s(n, B.init(B.Job{lit(), t, l})), 40n), Nat.mul(n, Y.powered(lit()))):
  Y.throughput(lit(), t, l, n, clean())

# Three silicon a second needs two powered smelters, so one copy can't serve it.
def three() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{100n, 0n}, R.Rate{100n, 0n}}

def too_few(works: L.works(three(), lit(), 1n)) -> Empty:
  M.clash(Y.yield(three(), lit(), 1n, {==}, {==}, works))

# Two silicon a second from one coal a second: no design at all.
def poor() -> R.Request:
  R.Request{R.Rate{2n, 0n}, R.Rate{1n, 0n}, R.Rate{100n, 0n}}

def no_design(+d: B.Design, +n: Nat, works: L.works(poor(), d, n)) -> Empty:
  Y.starved(poor(), Inl{{==}}, d, n, works)

# Silicon of 1200 ticks under Nominal and Float, then without power.
def main() -> +List<Nat>:
  [Y.made_s(1200n, B.init(B.Job{lit(), M.Nominal{}, B.no_luck()})),
   Y.made_s(1200n, B.init(B.Job{lit(), M.Float{}, B.no_luck()})),
   Y.made_s(1200n, B.init(B.Job{dark(), M.Nominal{}, B.no_luck()}))]
