import Base
import ../model/Game.bend as G
import ../model/Machine.bend as M
import ../model/Msch.bend as Msch
import ../model/Place.bend as P
import ../model/Rate.bend as R
import ../model/Runs.bend as Runs
import ../model/Cycle.bend as C

# Review counterexamples: legal files that the model can never count as
# serving, because Machine.trial (siliconTrial's interface) rejects them.
# boot() faults from tick 0 when trial is false, so they deliver nothing.

# 1.5 silicon, 1.5 coal, 3 sand per second.
def ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

# The 4x2 print of tests/model/machine.bend: area 8, cost 66.
def good() -> G.Layout:
  G.Layout{4n, 2n, [G.Tile{G.Smelter{}, 1n, 0n, G.East{}, []}, G.Tile{G.Conveyor{}, 0n, 0n, G.East{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, G.East{}, []}, G.Tile{G.Conveyor{}, 3n, 0n, G.East{}, []},
    G.Tile{G.Node{}, 3n, 1n, G.East{}, []}]}

# (A) The same print mirrored: fed from the east, silicon leaves west.
def mirror() -> G.Layout:
  G.Layout{4n, 2n, [G.Tile{G.Smelter{}, 1n, 0n, G.East{}, []}, G.Tile{G.Conveyor{}, 3n, 0n, G.West{}, []},
    G.Tile{G.Conveyor{}, 3n, 1n, G.West{}, []}, G.Tile{G.Conveyor{}, 0n, 0n, G.West{}, []},
    G.Tile{G.Node{}, 0n, 1n, G.East{}, []}]}

# (B) A powered smelter with no belts of its own: area 6, cost 63. In the game
# belts outside the print can feed it and take its silicon.
def bare() -> G.Layout:
  G.Layout{3n, 2n, [G.Tile{G.Smelter{}, 0n, 0n, G.East{}, []}, G.Tile{G.Node{}, 2n, 0n, G.East{}, []}]}

# (C) Two power nodes: siliconTrial throws "expected one grid connection".
def two_nodes() -> G.Layout:
  G.Layout{5n, 2n, [G.Tile{G.Smelter{}, 1n, 0n, G.East{}, []}, G.Tile{G.Conveyor{}, 0n, 0n, G.East{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, G.East{}, []}, G.Tile{G.Conveyor{}, 4n, 0n, G.East{}, []},
    G.Tile{G.Node{}, 3n, 1n, G.East{}, []}, G.Tile{G.Node{}, 3n, 0n, G.East{}, []}]}

# All four are legal files (Msch.valid, what generate_all's rivals must be).
def good_valid() -> {Msch.valid(good()) == True{} : Bool}:
  {==}

def mirror_valid() -> {Msch.valid(mirror()) == True{} : Bool}:
  {==}

def bare_valid() -> {Msch.valid(bare()) == True{} : Bool}:
  {==}

def two_valid() -> {Msch.valid(two_nodes()) == True{} : Bool}:
  {==}

# Their scores.
def good_area() -> {Nat.mul(P.w(good()), P.h(good())) == 8n : Nat}:
  {==}

def bare_area() -> {Nat.mul(P.w(bare()), P.h(bare())) == 6n : Nat}:
  {==}

def bare_items() -> {P.items(bare()) == 63n : Nat}:
  {==}

def good_items() -> {P.items(good()) == 66n : Nat}:
  {==}

# Only the first passes the trial.
def good_trial() -> {M.trial(good()) == True{} : Bool}:
  {==}

def mirror_trial() -> {M.trial(mirror()) == False{} : Bool}:
  {==}

def bare_trial() -> {M.trial(bare()) == False{} : Bool}:
  {==}

def two_trial() -> {M.trial(two_nodes()) == False{} : Bool}:
  {==}

# The other three are faulty from the first state, for any request and copies.
def mirror_faulty(+q: R.Request, +n: Nat) -> {M.faulty(M.init(Runs.job(q, mirror(), n))) == True{} : Bool}:
  {==}

def bare_faulty(+q: R.Request, +n: Nat) -> {M.faulty(M.init(Runs.job(q, bare(), n))) == True{} : Bool}:
  {==}

def two_faulty(+q: R.Request, +n: Nat) -> {M.faulty(M.init(Runs.job(q, two_nodes(), n))) == True{} : Bool}:
  {==}

# So each copy makes no silicon at any horizon.
def bare_never(t: Nat, +q: R.Request, +n: Nat) ->
    {C.made(~M.Live, ~M.step, ~M.silicon, t, M.init(Runs.job(q, bare(), n))) == 0n : Nat}:
  M.faulted_makes_none(t, M.init(Runs.job(q, bare(), n)), bare_faulty(q, n))

def main() -> {M.trial(bare()) == False{} : Bool}:
  bare_trial()
