import Base
import ./Arith.bend as A
import ./BlockFile.bend as File
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Timing.bend as T
import ./Yield.bend as Y

# The table of prints for 1 to 10 smelters, and Final.Serves for it up to what
# only a run shows: Law.runs and Law.keeps of each print.
#
# The prints are those of tests/model/law.bend, with the inlet rates set to one
# copy's use for the request: as much coal as silicon, and twice as much sand.
# What depends on the tiles alone is computed with the rates left open, so it
# holds for every request.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The prints
# ----------

# p_4x2
def one() -> B.Layout:
  B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]}

def one_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{one(),
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, coal},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, sand}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

# p_k2_6x2
def two() -> B.Layout:
  B.Layout{6n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []}]}

def two_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{two(),
    [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, coal},
     P.Inlet{3n, 1n, Game.North{}, M.Sand{}, sand}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

# p_k3_6x3
def three() -> B.Layout:
  B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]}

def three_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{three(),
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, coal},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, sand}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

# p_k4_6x4
def four() -> B.Layout:
  B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 4n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 2n}]},
      B.Tile{B.Titanium{}, 5n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 4n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 3n, Game.East{}, None{}, None{}, []}]}

def four_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{four(),
    [P.Inlet{3n, 3n, Game.North{}, M.Coal{}, coal},
     P.Inlet{5n, 3n, Game.East{}, M.Sand{}, sand}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{2n, 3n, Game.North{}}],
    [Game.Link{4n, 2n}]}

# p_k5_7x4
def five() -> B.Layout:
  B.Layout{7n, 4n, [
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{5n, 0n}, Game.Link{3n, 1n}, Game.Link{0n, 2n}, Game.Link{5n, 2n}]},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 4n, 3n, Game.East{}, None{}, None{}, []}]}

def five_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{five(),
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, coal},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, sand}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{3n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}]}

# p_k6_7x5
def six() -> B.Layout:
  B.Layout{7n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}, Game.Link{5n, 3n}]},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []}]}

def six_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{six(),
    [P.Inlet{4n, 4n, Game.North{}, M.Coal{}, coal},
     P.Inlet{3n, 4n, Game.North{}, M.Sand{}, sand}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{6n, 2n, Game.East{}},
     P.Outlet{2n, 4n, Game.North{}}],
    [Game.Link{6n, 1n}]}

# p_k7_8x5
def seven() -> B.Layout:
  B.Layout{8n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Underflow{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 1n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 2n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{6n, 0n}, Game.Link{4n, 1n}, Game.Link{6n, 3n}]},
      B.Tile{B.Smelter{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []}]}

def seven_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{seven(),
    [P.Inlet{5n, 0n, Game.South{}, M.Coal{}, coal},
     P.Inlet{7n, 2n, Game.East{}, M.Sand{}, sand}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 4n, Game.North{}}],
    [Game.Link{2n, 3n}]}

# p_k8_9x5
def eight() -> B.Layout:
  B.Layout{9n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 5n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{7n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}]},
      B.Tile{B.Smelter{}, 7n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 4n, Game.North{}, None{}, None{}, []}]}

def eight_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{eight(),
    [P.Inlet{3n, 4n, Game.North{}, M.Coal{}, coal},
     P.Inlet{6n, 0n, Game.South{}, M.Sand{}, sand}],
    [P.Outlet{6n, 4n, Game.North{}},
     P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{8n, 2n, Game.East{}}],
    [Game.Link{6n, 3n}]}

# p_k9_9x6
def nine() -> B.Layout:
  B.Layout{9n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{7n, 0n}, Game.Link{2n, 1n}, Game.Link{7n, 2n}, Game.Link{0n, 3n}, Game.Link{2n, 3n}, Game.Link{4n, 4n}, Game.Link{6n, 4n}]},
      B.Tile{B.Sorter{}, 6n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Overflow{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 1n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 5n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Sorter{}, 3n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 8n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []}]}

def nine_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{nine(),
    [P.Inlet{4n, 0n, Game.South{}, M.Coal{}, coal},
     P.Inlet{1n, 5n, Game.North{}, M.Sand{}, sand}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{6n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{0n, 5n, Game.West{}},
     P.Outlet{3n, 5n, Game.North{}},
     P.Outlet{8n, 5n, Game.North{}},
     P.Outlet{0n, 5n, Game.North{}}],
    [Game.Link{5n, 0n}]}

# p_k10_10x6
def ten() -> B.Layout:
  B.Layout{10n, 6n, [
      B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Overflow{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Inverted{}, 9n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{2n, 0n}, Game.Link{0n, 1n}, Game.Link{8n, 1n}, Game.Link{2n, 3n}, Game.Link{8n, 3n}, Game.Link{0n, 4n}, Game.Link{4n, 4n}]},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 2n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 5n, Game.East{}, None{}, None{}, []}]}

def ten_fed(+coal: R.Rate, +sand: R.Rate) -> B.Design:
  B.Design{ten(),
    [P.Inlet{6n, 5n, Game.North{}, M.Coal{}, coal},
     P.Inlet{5n, 0n, Game.South{}, M.Sand{}, sand}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{9n, 5n, Game.East{}},
     P.Outlet{3n, 5n, Game.North{}},
     P.Outlet{9n, 0n, Game.East{}},
     P.Outlet{8n, 0n, Game.South{}},
     P.Outlet{0n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{6n, 2n}]}

# The tables
# ----------

# Is there a print for k smelters?
def listed(k: Nat) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      True{}
    case 4n:
      True{}
    case 5n:
      True{}
    case 6n:
      True{}
    case 7n:
      True{}
    case 8n:
      True{}
    case 9n:
      True{}
    case 10n:
      True{}
    case 11n+r:
      False{}

# The print for k smelters. Outside 1 to 10 there is none; the 4x2 stands in.
def layout(k: Nat) -> B.Layout:
  match k:
    case 1n:
      one()
    case 2n:
      two()
    case 3n:
      three()
    case 4n:
      four()
    case 5n:
      five()
    case 6n:
      six()
    case 7n:
      seven()
    case 8n:
      eight()
    case 9n:
      nine()
    case 10n:
      ten()
    case o:
      one()

def fed(k: Nat, +coal: R.Rate, +sand: R.Rate) -> B.Design:
  match k:
    case 1n:
      one_fed(coal, sand)
    case 2n:
      two_fed(coal, sand)
    case 3n:
      three_fed(coal, sand)
    case 4n:
      four_fed(coal, sand)
    case 5n:
      five_fed(coal, sand)
    case 6n:
      six_fed(coal, sand)
    case 7n:
      seven_fed(coal, sand)
    case 8n:
      eight_fed(coal, sand)
    case 9n:
      nine_fed(coal, sand)
    case 10n:
      ten_fed(coal, sand)
    case o:
      one_fed(coal, sand)

def area_at(k: Nat) -> Nat:
  match k:
    case 1n:
      8n
    case 2n:
      12n
    case 3n:
      18n
    case 4n:
      24n
    case 5n:
      28n
    case 6n:
      35n
    case 7n:
      40n
    case 8n:
      45n
    case 9n:
      54n
    case 10n:
      60n
    case o:
      8n

def cost_at(k: Nat) -> Nat:
  match k:
    case 1n:
      66n
    case 2n:
      129n
    case 3n:
      192n
    case 4n:
      335n
    case 5n:
      442n
    case 6n:
      504n
    case 7n:
      667n
    case 8n:
      804n
    case 9n:
      990n
    case 10n:
      999n
    case o:
      66n

# What the inlet blocks carry, coal then sand (Blocks.carries).
def coal_cap(k: Nat) -> R.Rate:
  match k:
    case 1n:
      R.Rate{4n, 0n}
    case 2n:
      R.Rate{11n, 0n}
    case 3n:
      R.Rate{11n, 0n}
    case 4n:
      R.Rate{11n, 0n}
    case 5n:
      R.Rate{11n, 0n}
    case 6n:
      R.Rate{11n, 0n}
    case 7n:
      R.Rate{11n, 0n}
    case 8n:
      R.Rate{30n, 0n}
    case 9n:
      R.Rate{30n, 0n}
    case 10n:
      R.Rate{30n, 0n}
    case o:
      R.Rate{4n, 0n}

def sand_cap(k: Nat) -> R.Rate:
  match k:
    case 1n:
      R.Rate{4n, 0n}
    case 2n:
      R.Rate{11n, 0n}
    case 3n:
      R.Rate{11n, 0n}
    case 4n:
      R.Rate{30n, 0n}
    case 5n:
      R.Rate{30n, 0n}
    case 6n:
      R.Rate{30n, 0n}
    case 7n:
      R.Rate{30n, 0n}
    case 8n:
      R.Rate{30n, 0n}
    case 9n:
      R.Rate{30n, 0n}
    case 10n:
      R.Rate{30n, 0n}
    case o:
      R.Rate{4n, 0n}

# Power, one stage at a time
# --------------------------
#
# The kernel has no fuel for Final.powered of the larger prints, neighbour
# lists and all. Which smelters have power depends on the blocks, the nodes'
# links and the grid only.

def smelter(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case o:
      False{}

# The smelters among ps that have power: the k-th block of the site has it if
# the k-th entry of on says so.
def lit_count(ps: +List<B.Tile>, +k: Nat, +on: +List<Bool>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{t, rest}:
      Nat.add(M.ones(smelter(B.block_of(t)) && B.bool_at(on, k)), lit_count(rest, 1n+k, on))

def ovens_oven(t: M.Timing, on: Bool, -ws: +List<B.Way>, -ps: +List<B.Part>) ->
    {Y.lit_ovens(B.oven(t, on, ws) <> ps) == Nat.add(M.ones(on), Y.lit_ovens(ps)) : Nat}:
  match t on:
    case M.Float{} True{}:
      {==}
    case M.Float{} False{}:
      {==}
    case M.Nominal{} True{}:
      {==}
    case M.Nominal{} False{}:
      {==}

def no_oven_lifter(t: M.Timing, -item: Maybe<&2, M.Item>, -ps: +List<B.Part>) ->
    {Y.lit_ovens(B.lifter_part(t, item) <> ps) == Y.lit_ovens(ps) : Nat}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def ovens_part(b: B.Block, -rot: Game.Rot, -item: Maybe<&2, M.Item>, -t: B.Tile, timing: M.Timing, -places: +List<B.Tile>, -i: Nat,
  on: Bool, -ws: +List<B.Way>, -ps: +List<B.Part>) ->
    {Y.lit_ovens(B.part_of(b, rot, item, t, timing, places, i, on, ws) <> ps) ==
      Nat.add(M.ones(smelter(b) && on), Y.lit_ovens(ps)) : Nat}:
  match b:
    case B.Smelter{}:
      ovens_oven(timing, on, ws, ps)
    case B.Unloader{}:
      no_oven_lifter(timing, item, ps)
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Node{}:
      {==}
    case B.Void{}:
      {==}

law ovens_parts:
  for ps: +List<B.Tile>
  for +k: Nat
  for +places: +List<B.Tile>
  for +timing: M.Timing
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  {Y.lit_ovens(B.parts(ps, k, places, timing, on, orders)) == lit_count(ps, k, on) : Nat}

def ovens_parts(ps, k, places, timing, on, orders):
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +more = {B.parts(rest, 1n+k, places, timing, on, orders) : +List<B.Part>}
      Equal.trans(Nat, Y.lit_ovens(B.parts(t <> rest, k, places, timing, on, orders)),
        Nat.add(M.ones(smelter(B.block_of(t)) && B.bool_at(on, k)), Y.lit_ovens(more)),
        lit_count(t <> rest, k, on),
        ovens_part(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, places, k, B.bool_at(on, k),
          B.permute(B.row_at(orders, k), B.near(places, 0n, t)), more),
        Equal.cong(Nat, Nat, x => Nat.add(M.ones(smelter(B.block_of(t)) && B.bool_at(on, k)), x), Y.lit_ovens(more),
          lit_count(rest, 1n+k, on), ovens_parts(rest, 1n+k, places, timing, on, orders)))

def nodes_of(s: B.Site) -> +List<Nat>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      nodes

def own_of(s: B.Site) -> +List<Nat>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      own

def lit_site(s: B.Site, +timing: M.Timing, +orders: +List<B.Row>, -used: +List<B.Row>,
  no: {B.has_tray(B.places_of(s)) == False{} : Bool}) ->
    {Y.lit_plant(B.plant_of(s, timing, B.Luck{orders, used})) ==
      lit_count(B.places_of(s), 0n, B.power(B.places_of(s), nodes_of(s), own_of(s))) : Nat}:
  match s:
    case B.Site{+places, feeds, +nodes, +own}:
      +ps = {B.parts(places, 0n, places, timing, B.power(places, nodes, own), orders) : +List<B.Part>}
      %Equal.sym(Bool, B.has_tray(places), False{}, no) :
        {Y.lit_ovens(B.trays(_, ps, places, orders)) == lit_count(places, 0n, B.power(places, nodes, own)) : Nat}
      ovens_parts(places, 0n, places, timing, B.power(places, nodes, own), orders)

# Once a round changes nothing, no further one does.
def steady(f: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>,
  +e: {B.round(ps, on, 0n, ps, on, rs) == on : +List<Bool>}) -> {B.spread(f, ps, rs, on) == on : +List<Bool>}:
  match f:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(+List<Bool>, B.round(ps, on, 0n, ps, on, rs), on, e) : {B.spread(p, ps, rs, _) == on : +List<Bool>}
      steady(p, ps, rs, on, e)

# ps, ns, os: the site's blocks, the nodes on the grid, the blocks with power of
# their own. rs: the laser links. on0, on1: who has power before and after a round.
def staged(+d: B.Design, +ps: +List<B.Tile>, +ns: +List<Nat>, +os: +List<Nat>, +rs: +List<B.Row>, +on0: +List<Bool>,
  +on1: +List<Bool>, +m: Nat, +k: Nat, a: {B.places_of(B.site(d)) == ps : +List<B.Tile>}, b: {nodes_of(B.site(d)) == ns : +List<Nat>},
  c: {own_of(B.site(d)) == os : +List<Nat>}, no: {B.has_tray(ps) == False{} : Bool},
  w: {B.wire(ps, 0n, ps, B.no_rows(ps)) == rs : +List<B.Row>}, z: {B.lit_first(ps, 0n, ns, os, rs) == on0 : +List<Bool>},
  mm: {B.members(ps) == 1n+m : Nat}, r0: {B.round(ps, on0, 0n, ps, on0, rs) == on1 : +List<Bool>},
  r1: {B.round(ps, on1, 0n, ps, on1, rs) == on1 : +List<Bool>}, n: {lit_count(ps, 0n, on1) == k : Nat}) ->
    {Y.powered(d) == k : Nat}:
  +aa = a
  %Equal.sym(Nat, Y.powered(d), lit_count(B.places_of(B.site(d)), 0n,
      B.power(B.places_of(B.site(d)), nodes_of(B.site(d)), own_of(B.site(d)))),
      lit_site(B.site(d), M.Nominal{}, Nil{}, Nil{},
        %Equal.sym(+List<B.Tile>, B.places_of(B.site(d)), ps, aa) : {B.has_tray(_) == False{} : Bool}
        no)) : {_ == k : Nat}
  %Equal.sym(+List<B.Tile>, B.places_of(B.site(d)), ps, aa) :
    {lit_count(_, 0n, B.power(_, nodes_of(B.site(d)), own_of(B.site(d)))) == k : Nat}
  %Equal.sym(+List<Nat>, nodes_of(B.site(d)), ns, b) : {lit_count(ps, 0n, B.power(ps, _, own_of(B.site(d)))) == k : Nat}
  %Equal.sym(+List<Nat>, own_of(B.site(d)), os, c) : {lit_count(ps, 0n, B.power(ps, ns, _)) == k : Nat}
  %Equal.sym(+List<B.Row>, B.wire(ps, 0n, ps, B.no_rows(ps)), rs, w) :
    {lit_count(ps, 0n, B.spread(B.members(ps), ps, _, B.lit_first(ps, 0n, ns, os, _))) == k : Nat}
  %Equal.sym(+List<Bool>, B.lit_first(ps, 0n, ns, os, rs), on0, z) : {lit_count(ps, 0n, B.spread(B.members(ps), ps, rs, _)) == k : Nat}
  %Equal.sym(Nat, B.members(ps), 1n+m, mm) : {lit_count(ps, 0n, B.spread(_, ps, rs, on0)) == k : Nat}
  %Equal.sym(+List<Bool>, B.round(ps, on0, 0n, ps, on0, rs), on1, r0) : {lit_count(ps, 0n, B.spread(m, ps, rs, _)) == k : Nat}
  %Equal.sym(+List<Bool>, B.spread(m, ps, rs, on1), on1, steady(m, ps, rs, on1, r1)) : {lit_count(ps, 0n, _) == k : Nat}
  n

def lit_one(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(1n, coal, sand)) == 1n : Nat}:
  {==}

def lit_two(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(2n, coal, sand)) == 2n : Nat}:
  {==}

def lit_three(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(3n, coal, sand)) == 3n : Nat}:
  {==}

def lit_four(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(4n, coal, sand)) == 4n : Nat}:
  {==}

def lit_five(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(5n, coal, sand)) == 5n : Nat}:
  {==}

def lit_six(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(6n, coal, sand)) == 6n : Nat}:
  {==}

def lit_seven(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(7n, coal, sand)) == 7n : Nat}:
  {==}

# The blocks placed for eight: the print, then those outside.
def eight_places() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Sorter{}, 9n, 4n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Phase{}, 10n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 11n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 6n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 9n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Router{}, 4n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Junction{}, 5n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 8n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 11n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Sorter{}, 12n, 6n, Game.East{}, Some{M.Silicon{}}, None{}, []},
    B.Tile{B.Smelter{}, 4n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 8n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 10n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{11n, 4n}, Game.Link{6n, 6n}, Game.Link{4n, 7n}]},
    B.Tile{B.Smelter{}, 11n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 6n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 7n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Titanium{}, 10n, 8n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 7n, 10n, Game.South{}, None{}, Some{Game.Link{7n, 8n}}, []},
    B.Tile{B.Phase{}, 10n, 2n, Game.North{}, None{}, Some{Game.Link{10n, 4n}}, []},
    B.Tile{B.Conveyor{}, 9n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 3n, 6n, Game.West{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 13n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 7n, 11n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 10n, 1n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 10n, 9n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 9n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 2n, 6n, Game.West{}, None{}, None{}, []},
    B.Tile{B.Void{}, 14n, 6n, Game.East{}, None{}, None{}, []}]

def eight_rows() -> +List<B.Row>:
  [B.Row{[16n]}, B.Row{[]}, B.Row{[16n]}, B.Row{[]}, B.Row{[]}, B.Row{[16n]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[16n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[16n]}, B.Row{[]}, B.Row{[0n, 2n, 5n, 10n,
    14n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}]

def eight_on0() -> +List<Bool>:
  [False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}, True{}, True{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}]

def eight_on() -> +List<Bool>:
  [True{}, False{}, True{}, False{}, False{}, True{}, False{}, True{}, False{}, False{}, True{}, False{}, False{},
    False{}, True{}, True{}, True{}, True{}, False{}, False{}, False{}, True{}, True{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}]

def eight_at(+coal: R.Rate, +sand: R.Rate) ->
    {B.places_of(B.site(fed(8n, coal, sand))) == eight_places() : +List<B.Tile>}:
  {==}

def eight_wired() ->
    {B.wire(eight_places(), 0n, eight_places(), B.no_rows(eight_places())) == eight_rows() : +List<B.Row>}:
  {==}

def eight_first() ->
    {B.lit_first(eight_places(), 0n, [16n], [21n, 22n], eight_rows()) == eight_on0() : +List<Bool>}:
  {==}

def eight_round() ->
    {B.round(eight_places(), eight_on0(), 0n, eight_places(), eight_on0(), eight_rows()) == eight_on() : +List<Bool>}:
  {==}

def eight_still() ->
    {B.round(eight_places(), eight_on(), 0n, eight_places(), eight_on(), eight_rows()) == eight_on() : +List<Bool>}:
  {==}

def lit_eight(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(8n, coal, sand)) == 8n : Nat}:
  staged(fed(8n, coal, sand), eight_places(), [16n], [21n, 22n], eight_rows(), eight_on0(), eight_on(), 12n, 8n, eight_at(coal, sand), {==}, {==}, {==},
    eight_wired(), eight_first(), {==}, eight_round(), eight_still(), {==})

# The blocks placed for nine: the print, then those outside.
def nine_places() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Inverted{}, 6n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
    B.Tile{B.Underflow{}, 7n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 8n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{11n, 4n}, Game.Link{6n, 5n}, Game.Link{11n, 6n}, Game.Link{4n, 7n}, Game.Link{6n, 7n}, Game.Link{8n, 8n}, Game.Link{10n, 8n}]},
    B.Tile{B.Sorter{}, 10n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
    B.Tile{B.Smelter{}, 11n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 8n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 10n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 4n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []},
    B.Tile{B.Unloader{}, 5n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 10n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 11n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 4n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 8n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 9n, 7n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Overflow{}, 10n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 8n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 10n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Overflow{}, 12n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 4n, 9n, Game.East{}, Some{M.Silicon{}}, None{}, []},
    B.Tile{B.Phase{}, 5n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Inverted{}, 6n, 9n, Game.East{}, Some{M.Coal{}}, None{}, []},
    B.Tile{B.Sorter{}, 7n, 9n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Inverted{}, 12n, 9n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Phase{}, 8n, 2n, Game.North{}, None{}, Some{Game.Link{8n, 4n}}, []},
    B.Tile{B.Phase{}, 5n, 11n, Game.South{}, None{}, Some{Game.Link{5n, 9n}}, []},
    B.Tile{B.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 10n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 6n, 10n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 3n, 9n, Game.West{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 7n, 10n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 12n, 10n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 4n, 10n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 8n, 1n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 5n, 12n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 10n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 6n, 11n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 2n, 9n, Game.West{}, None{}, None{}, []},
    B.Tile{B.Void{}, 7n, 11n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 12n, 11n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 4n, 11n, Game.North{}, None{}, None{}, []}]

def nine_rows() -> +List<B.Row>:
  [B.Row{[4n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[0n, 6n, 7n, 13n, 14n, 15n, 19n, 20n]}, B.Row{[]},
    B.Row{[4n]}, B.Row{[4n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[4n]}, B.Row{[4n]},
    B.Row{[4n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[4n]}, B.Row{[4n]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}]

def nine_on0() -> +List<Bool>:
  [False{}, False{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}]

def nine_on() -> +List<Bool>:
  [True{}, False{}, False{}, True{}, True{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}, False{},
    True{}, True{}, True{}, False{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}, False{}, False{},
    False{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, False{}]

def nine_at(+coal: R.Rate, +sand: R.Rate) ->
    {B.places_of(B.site(fed(9n, coal, sand))) == nine_places() : +List<B.Tile>}:
  {==}

def nine_wired() ->
    {B.wire(nine_places(), 0n, nine_places(), B.no_rows(nine_places())) == nine_rows() : +List<B.Row>}:
  {==}

def nine_first() ->
    {B.lit_first(nine_places(), 0n, [4n], [27n, 28n], nine_rows()) == nine_on0() : +List<Bool>}:
  {==}

def nine_round() ->
    {B.round(nine_places(), nine_on0(), 0n, nine_places(), nine_on0(), nine_rows()) == nine_on() : +List<Bool>}:
  {==}

def nine_still() ->
    {B.round(nine_places(), nine_on(), 0n, nine_places(), nine_on(), nine_rows()) == nine_on() : +List<Bool>}:
  {==}

def lit_nine(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(9n, coal, sand)) == 9n : Nat}:
  staged(fed(9n, coal, sand), nine_places(), [4n], [27n, 28n], nine_rows(), nine_on0(), nine_on(), 13n, 9n, nine_at(coal, sand), {==}, {==}, {==},
    nine_wired(), nine_first(), {==}, nine_round(), nine_still(), {==})

# The blocks placed for ten: the print, then those outside.
def ten_places() -> +List<B.Tile>:
  [B.Tile{B.Sorter{}, 4n, 4n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Overflow{}, 5n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Inverted{}, 8n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 9n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Sorter{}, 12n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
    B.Tile{B.Inverted{}, 13n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []},
    B.Tile{B.Smelter{}, 4n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 8n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 12n, 5n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Underflow{}, 6n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 7n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 10n, 6n, Game.East{}, None{}, None{}, [Game.Link{6n, 4n}, Game.Link{4n, 5n}, Game.Link{12n, 5n}, Game.Link{6n, 7n}, Game.Link{12n, 7n}, Game.Link{4n, 8n}, Game.Link{8n, 8n}]},
    B.Tile{B.Unloader{}, 11n, 6n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Titanium{}, 4n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 5n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 8n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 9n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 10n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 12n, 7n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 4n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 8n, 8n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Router{}, 6n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Titanium{}, 7n, 9n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 10n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 11n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Sorter{}, 12n, 9n, Game.East{}, Some{M.Silicon{}}, None{}, []},
    B.Tile{B.Overflow{}, 13n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 10n, 11n, Game.South{}, None{}, Some{Game.Link{10n, 9n}}, []},
    B.Tile{B.Phase{}, 9n, 2n, Game.North{}, None{}, Some{Game.Link{9n, 4n}}, []},
    B.Tile{B.Conveyor{}, 8n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 14n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 14n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 12n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 4n, 3n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 6n, 10n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 3n, 4n, Game.West{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 10n, 12n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 9n, 1n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 8n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 15n, 9n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Void{}, 7n, 10n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 15n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Void{}, 12n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 4n, 2n, Game.South{}, None{}, None{}, []},
    B.Tile{B.Void{}, 6n, 11n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Void{}, 2n, 4n, Game.West{}, None{}, None{}, []}]

def ten_rows() -> +List<B.Row>:
  [B.Row{[]}, B.Row{[]}, B.Row{[13n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[13n]},
    B.Row{[]}, B.Row{[13n]}, B.Row{[]}, B.Row{[]}, B.Row{[2n, 8n, 10n, 17n, 21n, 22n, 23n]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[13n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[13n]}, B.Row{[13n]}, B.Row{[13n]}, B.Row{[]},
    B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]},
    B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}]

def ten_on0() -> +List<Bool>:
  [False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}]

def ten_on() -> +List<Bool>:
  [False{}, False{}, True{}, False{}, False{}, True{}, False{}, False{}, True{}, True{}, True{}, False{}, False{},
    True{}, False{}, False{}, False{}, True{}, False{}, False{}, True{}, True{}, True{}, True{}, False{}, False{},
    False{}, False{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{},
    False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}]

def ten_at(+coal: R.Rate, +sand: R.Rate) ->
    {B.places_of(B.site(fed(10n, coal, sand))) == ten_places() : +List<B.Tile>}:
  {==}

def ten_wired() ->
    {B.wire(ten_places(), 0n, ten_places(), B.no_rows(ten_places())) == ten_rows() : +List<B.Row>}:
  {==}

def ten_first() ->
    {B.lit_first(ten_places(), 0n, [13n], [30n, 31n], ten_rows()) == ten_on0() : +List<Bool>}:
  {==}

def ten_round() ->
    {B.round(ten_places(), ten_on0(), 0n, ten_places(), ten_on0(), ten_rows()) == ten_on() : +List<Bool>}:
  {==}

def ten_still() ->
    {B.round(ten_places(), ten_on(), 0n, ten_places(), ten_on(), ten_rows()) == ten_on() : +List<Bool>}:
  {==}

def lit_ten(+coal: R.Rate, +sand: R.Rate) -> {Y.powered(fed(10n, coal, sand)) == 10n : Nat}:
  staged(fed(10n, coal, sand), ten_places(), [13n], [30n, 31n], ten_rows(), ten_on0(), ten_on(), 14n, 10n, ten_at(coal, sand), {==}, {==}, {==},
    ten_wired(), ten_first(), {==}, ten_round(), ten_still(), {==})

# k smelters' silicon a second.
def most(k: Nat) -> R.Rate:
  R.Rate{Nat.mul(3n, k), 1n}

# What Law.legal asks of the rates: w is the silicon, c and s are the budgets,
# all for one copy.
def rates_ok(+cap_c: R.Rate, +cap_s: R.Rate, +w: R.Rate, +c: R.Rate, +s: R.Rate) -> Bool:
  +z = R.scale(2n, w)
  +ins = {[P.Inlet{0n, 0n, Game.East{}, M.Coal{}, w}, P.Inlet{0n, 0n, Game.East{}, M.Sand{}, z}] : +List<P.Inlet>}
  Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(z, cap_s), True{})),
    Bool.and(R.is_le(P.total(ins, M.Coal{}), c), Bool.and(R.is_le(P.total(ins, M.Sand{}), s),
      Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))) &&
    (L.enough(ins, M.Coal{}, w) && L.enough(ins, M.Sand{}, z))

# The area of the tight box of its tiles, whatever the inlets bring.
def area_is(k: Nat, +coal: R.Rate, +sand: R.Rate, +ok: Yes(listed(k))) -> {F.area(fed(k, coal, sand)) == area_at(k) : Nat}:
  match k:
    case 0n:
      Empty.absurd({F.area(fed(0n, coal, sand)) == area_at(0n) : Nat}, A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd({F.area(fed(11n+r, coal, sand)) == area_at(11n+r) : Nat}, A.false_true(ok))

# The cost of its tiles.
def cost_is(k: Nat, +coal: R.Rate, +sand: R.Rate, +ok: Yes(listed(k))) -> {F.cost(fed(k, coal, sand)) == cost_at(k) : Nat}:
  match k:
    case 0n:
      Empty.absurd({F.cost(fed(0n, coal, sand)) == cost_at(0n) : Nat}, A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd({F.cost(fed(11n+r, coal, sand)) == cost_at(11n+r) : Nat}, A.false_true(ok))

# Every smelter has power.
def powered_is(k: Nat, +coal: R.Rate, +sand: R.Rate, +ok: Yes(listed(k))) -> {Y.powered(fed(k, coal, sand)) == k : Nat}:
  match k:
    case 0n:
      Empty.absurd({Y.powered(fed(0n, coal, sand)) == 0n : Nat}, A.false_true(ok))
    case 1n:
      lit_one(coal, sand)
    case 2n:
      lit_two(coal, sand)
    case 3n:
      lit_three(coal, sand)
    case 4n:
      lit_four(coal, sand)
    case 5n:
      lit_five(coal, sand)
    case 6n:
      lit_six(coal, sand)
    case 7n:
      lit_seven(coal, sand)
    case 8n:
      lit_eight(coal, sand)
    case 9n:
      lit_nine(coal, sand)
    case 10n:
      lit_ten(coal, sand)
    case 11n++r:
      Empty.absurd({Y.powered(fed(11n+r, coal, sand)) == 11n+r : Nat}, A.false_true(ok))

def off(xs: +List<P.Inlet>, +x: Nat, +y: Nat, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Inlet{a, b, from, i, rate}, r}:
      Bool.not(M.same_item(i, item) && (Nat.is_eq(a, x) && Nat.is_eq(b, y))) && off(r, x, y, item)

def sand_off(xs: +List<P.Inlet>, +all: +List<P.Inlet>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Inlet{+a, +b, from, i, rate}, r}:
      (M.same_item(i, M.Coal{}) || off(all, a, b, M.Coal{})) && sand_off(r, all)

def outlets_off(xs: +List<P.Outlet>, +all: +List<P.Inlet>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Outlet{+a, +b, dir}, r}:
      off(all, a, b, M.Coal{}) && (off(all, a, b, M.Sand{}) && outlets_off(r, all))

# No tile is an inlet for both items, or an inlet and an outlet.
def ports_apart(d: B.Design) -> Bool:
  match d:
    case B.Design{l, +ins, outs, grid}:
      sand_off(ins, ins) && outlets_off(outs, ins)

# The inlets are on different tiles, and none is an outlet.
def apart_is(k: Nat, +coal: R.Rate, +sand: R.Rate, +ok: Yes(listed(k))) -> Yes(ports_apart(fed(k, coal, sand))):
  match k:
    case 0n:
      Empty.absurd(Yes(ports_apart(fed(0n, coal, sand))), A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd(Yes(ports_apart(fed(11n+r, coal, sand))), A.false_true(ok))

# The file can say it.
def in_range(k: Nat, +ok: Yes(listed(k))) -> Yes(File.in_range(layout(k))):
  match k:
    case 0n:
      Empty.absurd(Yes(File.in_range(layout(0n))), A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd(Yes(File.in_range(layout(11n+r))), A.false_true(ok))

# Pasting the file builds this very print.
def clean(k: Nat, +ok: Yes(listed(k))) -> Yes(Pl.clean(layout(k))):
  match k:
    case 0n:
      Empty.absurd(Yes(Pl.clean(layout(0n))), A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd(Yes(Pl.clean(layout(11n+r))), A.false_true(ok))

# A smelter makes 1.5 silicon a second at most; the inlet blocks carry what k of them use.
def coal_carried(k: Nat, +ok: Yes(listed(k))) -> R.Le(most(k), coal_cap(k)):
  match k:
    case 0n:
      Empty.absurd(R.Le(most(0n), coal_cap(0n)), A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd(R.Le(most(11n+r), coal_cap(11n+r)), A.false_true(ok))

def sand_carried(k: Nat, +ok: Yes(listed(k))) -> R.Le(R.scale(2n, most(k)), sand_cap(k)):
  match k:
    case 0n:
      Empty.absurd(R.Le(R.scale(2n, most(0n)), sand_cap(0n)), A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd(R.Le(R.scale(2n, most(11n+r)), sand_cap(11n+r)), A.false_true(ok))

# The rest of Law.legal does not depend on the rates.
def legal_fed(k: Nat, +w: R.Rate, +c: R.Rate, +s: R.Rate, +ok: Yes(listed(k)), +e: Yes(rates_ok(coal_cap(k), sand_cap(k), w, c, s))) -> Yes(L.legal(fed(k, w, R.scale(2n, w)), R.Request{w, c, s})):
  match k:
    case 0n:
      Empty.absurd(Yes(L.legal(fed(0n, w, R.scale(2n, w)), R.Request{w, c, s})), A.false_true(ok))
    case 1n:
      e
    case 2n:
      e
    case 3n:
      e
    case 4n:
      e
    case 5n:
      e
    case 6n:
      e
    case 7n:
      e
    case 8n:
      e
    case 9n:
      e
    case 10n:
      e
    case 11n++r:
      Empty.absurd(Yes(L.legal(fed(11n+r, w, R.scale(2n, w)), R.Request{w, c, s})), A.false_true(ok))

def tiles_same(k: Nat, +coal: R.Rate, +sand: R.Rate, +ok: Yes(listed(k))) -> {B.tiles_of(fed(k, coal, sand)) == File.tiles(layout(k)) : +List<B.Tile>}:
  match k:
    case 0n:
      Empty.absurd({B.tiles_of(fed(0n, coal, sand)) == File.tiles(layout(0n)) : +List<B.Tile>}, A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++r:
      Empty.absurd({B.tiles_of(fed(11n+r, coal, sand)) == File.tiles(layout(11n+r)) : +List<B.Tile>}, A.false_true(ok))

# The rates, for every request
# ----------------------------

def add_nil(r: R.Rate) -> {R.add(r, R.Rate{0n, 0n}) == r : R.Rate}:
  match r:
    case R.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(p, 1n), p, A.mul_one(p)) :
        {R.Rate{Nat.add(Nat.mul(n, 1n), 0n), _} == R.Rate{n, p} : R.Rate}
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) :
        {R.Rate{Nat.add(_, 0n), p} == R.Rate{n, p} : R.Rate}
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {R.Rate{_, p} == R.Rate{n, p} : R.Rate}
      {==}

# Equal shares keep the order.
def share_le(a: R.Rate, b: R.Rate, +m: Nat, h: R.Le(a, b)) -> R.Le(M.share(a, m), M.share(b, m)):
  match a b:
    case R.Rate{+x, +p} R.Rate{+y, +q}:
      R.le_cast(Nat.mul(1n+m, Nat.mul(x, 1n+q)), Nat.mul(x, Nat.mul(1n+m, 1n+q)),
        Nat.mul(1n+m, Nat.mul(y, 1n+p)), Nat.mul(y, Nat.mul(1n+m, 1n+p)),
        R.mul_left(1n+m, x, 1n+q), R.mul_left(1n+m, y, 1n+p),
        R.le_mul_left(1n+m, Nat.mul(x, 1n+q), Nat.mul(y, 1n+p), h))

def positive(r: R.Rate) -> Data:
  Yes(Nat.is_lt(0n, R.num(r)))

def raised(a: R.Rate, b: R.Rate, pos: positive(a), h: R.Le(a, b)) -> positive(b):
  match a b:
    case R.Rate{+x, +p} R.Rate{+y, +q}:
      A.pos_of_mul_l(y, 1n+p, A.lt_le_trans(0n, Nat.mul(x, 1n+q), Nat.mul(y, 1n+p), A.mul_pos(x, 1n+q, pos, {==}), h))

def doubled(a: R.Rate, pos: positive(a)) -> positive(R.scale(2n, a)):
  match a:
    case R.Rate{+x, p}:
      A.mul_pos(2n, x, {==}, pos)

def shared_pos(a: R.Rate, -m: Nat, pos: positive(a)) -> positive(M.share(a, m)):
  match a:
    case R.Rate{x, p}:
      pos

def one_least(c: R.Rate, pos: positive(c)) -> Yes(B.minimal(1n, c)):
  match c:
    case R.Rate{x, p}:
      pos

def at_most_one(b: Bool) -> Yes(Nat.is_le(Nat.add(M.ones(b), 0n), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# One inlet that brings just what is used is enough (Law.enough).
def own(+w: R.Rate) -> Bool:
  Bool.and(R.is_le(w, w), Bool.and(B.minimal(1n, w), Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n)))

def own_ok(+w: R.Rate, pw: positive(w)) -> Yes(own(w)):
  %Equal.sym(Bool, R.is_le(w, w), True{}, R.refl(w)) :
    Yes(Bool.and(_, Bool.and(B.minimal(1n, w), Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))))
  %Equal.sym(Bool, B.minimal(1n, w), True{}, one_least(w, pw)) :
    Yes(Bool.and(_, Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n)))
  at_most_one(Bool.not(L.full(w)))

def rates_go(+cap_c: R.Rate, +cap_s: R.Rate, +w: R.Rate, +z: R.Rate, +c: R.Rate, +s: R.Rate,
  zz: {R.scale(2n, w) == z : R.Rate}, cc: R.Le(w, cap_c), cs: R.Le(z, cap_s), +pw: positive(w), +pz: positive(z), +wc: R.Le(w, c),
  +zs: R.Le(z, s)) -> Yes(rates_ok(cap_c, cap_s, w, c, s)):
  +ins = {[P.Inlet{0n, 0n, Game.East{}, M.Coal{}, w}, P.Inlet{0n, 0n, Game.East{}, M.Sand{}, z}] : +List<P.Inlet>}
  %Equal.sym(R.Rate, R.scale(2n, w), z, zz) :
    Yes(Bool.and(Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(_, cap_s), True{})),
      Bool.and(R.is_le(R.add(w, R.Rate{0n, 0n}), c), Bool.and(R.is_le(R.add(_, R.Rate{0n, 0n}), s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(Bool.and(R.is_le(w, R.add(w, R.Rate{0n, 0n})), Bool.and(B.minimal(1n, w),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))),
        Bool.and(R.is_le(_, R.add(_, R.Rate{0n, 0n})), Bool.and(B.minimal(1n, _),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(_))), 0n), 1n))))))
  %Equal.sym(R.Rate, R.add(w, R.Rate{0n, 0n}), w, add_nil(w)) :
    Yes(Bool.and(Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(z, cap_s), True{})),
      Bool.and(R.is_le(_, c), Bool.and(R.is_le(R.add(z, R.Rate{0n, 0n}), s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(Bool.and(R.is_le(w, _), Bool.and(B.minimal(1n, w),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))),
        Bool.and(R.is_le(z, R.add(z, R.Rate{0n, 0n})), Bool.and(B.minimal(1n, z),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(z))), 0n), 1n))))))
  %Equal.sym(R.Rate, R.add(z, R.Rate{0n, 0n}), z, add_nil(z)) :
    Yes(Bool.and(Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(z, cap_s), True{})),
      Bool.and(R.is_le(w, c), Bool.and(R.is_le(_, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(Bool.and(R.is_le(w, w), Bool.and(B.minimal(1n, w),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))),
        Bool.and(R.is_le(z, _), Bool.and(B.minimal(1n, z),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(z))), 0n), 1n))))))
  %Equal.sym(Bool, R.is_le(w, cap_c), True{}, cc) :
    Yes(Bool.and(Bool.and(Bool.and(_, Bool.and(R.is_le(z, cap_s), True{})),
      Bool.and(R.is_le(w, c), Bool.and(R.is_le(z, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(own(w), own(z))))
  %Equal.sym(Bool, R.is_le(z, cap_s), True{}, cs) :
    Yes(Bool.and(Bool.and(Bool.and(_, True{}),
      Bool.and(R.is_le(w, c), Bool.and(R.is_le(z, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(own(w), own(z))))
  %Equal.sym(Bool, R.is_le(w, c), True{}, wc) :
    Yes(Bool.and(Bool.and(_, Bool.and(R.is_le(z, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{})))),
      Bool.and(own(w), own(z))))
  %Equal.sym(Bool, R.is_le(z, s), True{}, zs) :
    Yes(Bool.and(Bool.and(_, Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))), Bool.and(own(w), own(z))))
  %Equal.sym(Bool, B.minimal(1n, c), True{}, one_least(c, raised(w, c, pw, wc))) :
    Yes(Bool.and(Bool.and(_, Bool.and(B.minimal(1n, s), True{})), Bool.and(own(w), own(z))))
  %Equal.sym(Bool, B.minimal(1n, s), True{}, one_least(s, raised(z, s, pz, zs))) :
    Yes(Bool.and(Bool.and(_, True{}), Bool.and(own(w), own(z))))
  %Equal.sym(Bool, own(w), True{}, own_ok(w, pw)) : Yes(Bool.and(_, own(z)))
  own_ok(z, pz)

def sixty(+k: Nat, +n: Nat, +b: Nat) ->
    {Nat.mul(Nat.mul(Nat.mul(3n, k), Nat.mul(n, b)), 20n) == Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)) : Nat}:
  +t = {Nat.mul(3n, k) : Nat}
  %A.mul_comm(20n, Nat.mul(t, Nat.mul(n, b))) : {_ == Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)) : Nat}
  %A.mul_assoc(20n, t, Nat.mul(n, b)) : {_ == Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)) : Nat}
  %A.mul_assoc(20n, 3n, k) : {Nat.mul(_, Nat.mul(n, b)) == Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)) : Nat}
  %A.mul_comm(k, 60n) : {Nat.mul(_, Nat.mul(n, b)) == Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)) : Nat}
  %A.mul_comm(k, n) : {Nat.mul(Nat.mul(k, 60n), Nat.mul(n, b)) == Nat.mul(_, Nat.mul(60n, b)) : Nat}
  R.mul_mid(k, 60n, n, b)

# If 40 a <= n k 60 (1 + p), as Final.Enough has it, one of n copies makes at
# most 1.5 a second per smelter.
def capped(+a: Nat, +p: Nat, +m: Nat, +k: Nat,
  h: Yes(Nat.is_le(Nat.mul(a, 40n), Nat.mul(Nat.mul(1n+m, k), Nat.mul(60n, 1n+p))))) ->
    R.Le(M.share(R.Rate{a, p}, m), most(k)):
  +b = {1n+p : Nat}
  +n = {1n+m : Nat}
  +t = {Nat.mul(3n, k) : Nat}
  R.le_mul_cancel(Nat.mul(a, 2n), Nat.mul(t, Nat.mul(n, b)), 19n,
    R.le_cast(Nat.mul(a, 40n), Nat.mul(Nat.mul(a, 2n), 20n),
      Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)), Nat.mul(Nat.mul(t, Nat.mul(n, b)), 20n),
      Equal.sym(Nat, Nat.mul(Nat.mul(a, 2n), 20n), Nat.mul(a, 40n), A.mul_assoc(a, 2n, 20n)),
      Equal.sym(Nat, Nat.mul(Nat.mul(t, Nat.mul(n, b)), 20n), Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)),
        sixty(k, n, b)), h))

# The table's design for q
# ------------------------

# The print for k smelters as one of n copies that share q equally: its inlets
# bring what one copy uses.
def design(k: Nat, +q: R.Request, +n: Nat) -> B.Design:
  fed(k, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}), L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}))

def twice_share(w: R.Rate, -m: Nat) -> {R.scale(2n, M.share(w, m)) == M.share(R.scale(2n, w), m) : R.Rate}:
  match w:
    case R.Rate{a, p}:
      {==}

def capped_rate(w: R.Rate, +c: R.Rate, +s: R.Rate, +m: Nat, +k: Nat, h: Y.Enough(R.Request{w, c, s}, Nat.mul(1n+m, k))) ->
    R.Le(M.share(w, m), most(k)):
  match w:
    case R.Rate{+a, +p}:
      capped(a, p, m, k, h)

def legal_at(+k: Nat, +w: R.Rate, +c: R.Rate, +s: R.Rate, +m: Nat, +ok: Yes(listed(k)), +pw: positive(w), +wc: R.Le(w, c),
  +zs: R.Le(R.scale(2n, w), s), +h: Y.Enough(R.Request{w, c, s}, Nat.mul(1n+m, k))) ->
    Yes(L.legal(fed(k, M.share(w, m), R.scale(2n, M.share(w, m))), R.Request{M.share(w, m), M.share(c, m), M.share(s, m)})):
  +v = {M.share(w, m) : R.Rate}
  +top = {capped_rate(w, c, s, m, k, h) : R.Le(M.share(w, m), most(k))}
  +pv = {shared_pos(w, m, pw) : positive(M.share(w, m))}
  legal_fed(k, v, M.share(c, m), M.share(s, m), ok,
    rates_go(coal_cap(k), sand_cap(k), v, R.scale(2n, v), M.share(c, m), M.share(s, m), {==},
      R.trans(v, most(k), coal_cap(k), top, coal_carried(k, ok)),
      R.trans(R.scale(2n, v), R.scale(2n, most(k)), sand_cap(k), R.scale_mono(2n, v, most(k), top), sand_carried(k, ok)),
      pv, doubled(v, pv), share_le(w, c, m, wc),
      %Equal.sym(R.Rate, R.scale(2n, M.share(w, m)), M.share(R.scale(2n, w), m), twice_share(w, m)) :
        R.Le(_, M.share(s, m))
      share_le(R.scale(2n, w), s, m, zs)))

# For every request that wants something, has the coal and sand for it, and any
# number of copies that holds enough smelters: the design is legal.
law legal:
  for +k: Nat
  for +q: R.Request
  for +n: Nat
  for +ok: Yes(listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Y.Enough(q, Nat.mul(n, k))
  Yes(L.legal(design(k, q, n), M.split(q, Nat.sub(n, 1n))))

# No copies hold no smelters.
def no_copies(w: R.Rate, -c: R.Rate, -s: R.Rate, pw: positive(w), h: Y.Enough(R.Request{w, c, s}, 0n)) -> Empty:
  match w:
    case R.Rate{0n, p}:
      A.false_true(pw)
    case R.Rate{1n+a, p}:
      A.false_true(h)

def pred_of(+m: Nat) -> {Nat.sub(1n+m, 1n) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      {==}

def legal(k, q, n, ok, want, fit, enough):
  match q n:
    case R.Request{+w, +c, +s} 0n:
      Empty.absurd(Yes(L.legal(design(k, R.Request{w, c, s}, 0n), M.split(R.Request{w, c, s}, Nat.sub(0n, 1n)))),
        no_copies(w, c, s, want, enough))
    case R.Request{+w, +c, +s} 1n++m:
      (+wc, +zs) = fit
      %Equal.sym(Nat, Nat.sub(1n+m, 1n), m, pred_of(m)) :
        Yes(L.legal(fed(k, L.use(M.split(R.Request{w, c, s}, _), M.Coal{}), L.use(M.split(R.Request{w, c, s}, _), M.Sand{})),
          M.split(R.Request{w, c, s}, _)))
      legal_at(k, w, c, s, m, ok, want, wc, zs, enough)

def not_below(+x: Nat) -> {Nat.is_lt(x, 0n) == False{} : Bool}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      {==}

def no_inlet(n: Nat, +c: R.Rate, z: {R.num(c) == 0n : Nat}) -> {B.minimal(n, c) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++j:
      %Equal.sym(Nat, R.num(c), 0n, z) : {Nat.is_lt(Nat.mul(30n, Nat.mul(j, R.den(c))), _) == False{} : Bool}
      not_below(Nat.mul(30n, Nat.mul(j, R.den(c))))

# An item with no supply has no inlet it may use.
def no_share(+c: R.Rate, +k: Nat, +n: Nat, e: Yes(Nat.is_eq(R.num(c), 0n))) -> {B.minimal(n, M.share(c, k)) == False{} : Bool}:
  match c:
    case R.Rate{+a, +p}:
      no_inlet(n, M.share(R.Rate{a, p}, k), A.eq_of_is_eq(a, 0n, e))

def refused(-b: Bool, ok: Yes(b), no: {b == False{} : Bool}) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, no), ok))

# A request for nothing has no legal design at all, whatever the copies, so
# Wants can't be dropped above, and nothing meets Law.works for it.
law idle_never:
  for +q: R.Request
  for +d: B.Design
  for +m: Nat
  for none: Yes(Nat.is_eq(R.num(Y.wanted(q)), 0n))
  for ok: Yes(L.legal(d, M.split(q, m)))
  Empty

def idle_never(q, d, m, none, ok):
  match q:
    case R.Request{+w, +c, +s}:
      +a = {M.split(R.Request{w, c, s}, m) : R.Request}
      +ins = {L.inlets(d) : +List<P.Inlet>}
      +u = {M.share(w, m) : R.Rate}
      +rest = Bool.and(B.minimal(B.inlets_of(ins, M.Coal{}), u), Nat.is_le(L.slack(ins, M.Coal{}), 1n))
      refused(B.minimal(B.inlets_of(ins, M.Coal{}), u),
        M.left(B.minimal(B.inlets_of(ins, M.Coal{}), u), Nat.is_le(L.slack(ins, M.Coal{}), 1n),
          M.right(R.is_le(u, P.total(ins, M.Coal{})), rest,
            M.left(L.enough(ins, M.Coal{}, u), L.enough(ins, M.Sand{}, L.use(a, M.Sand{})),
              M.right(B.legal(d, a), Bool.and(L.enough(ins, M.Coal{}, u), L.enough(ins, M.Sand{}, L.use(a, M.Sand{}))), ok)))),
        no_share(w, m, B.inlets_of(ins, M.Coal{}), none))

# The file
# --------

# The file holds the print's tiles exactly, and pasting it on clear ground
# builds them, with no link added, dropped or turned (BlockPlace.clean).
law file:
  for +k: Nat
  for +ok: Yes(listed(k))
  {File.decode(File.encode(layout(k))) == Some{layout(k)} : File.Print()} & {Pl.built(layout(k)) == layout(k) : B.Layout}

def file(k, ok):
  (File.round(layout(k), in_range(k, ok)), Pl.built_same(layout(k), clean(k, ok)))

law file_tiles:
  for +k: Nat
  for +q: R.Request
  for +n: Nat
  for +ok: Yes(listed(k))
  {B.tiles_of(design(k, q, n)) == File.tiles(layout(k)) : +List<B.Tile>}

def file_tiles(k, q, n, ok):
  tiles_same(k, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}), L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}), ok)

# The numbers of the table, for every request and number of copies.
law numbers:
  for +k: Nat
  for +q: R.Request
  for +n: Nat
  for +ok: Yes(listed(k))
  {F.area(design(k, q, n)) == area_at(k) : Nat} & ({F.cost(design(k, q, n)) == cost_at(k) : Nat} &
    {Y.powered(design(k, q, n)) == k : Nat})

def numbers(k, q, n, ok):
  +c = L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})
  +s = L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})
  (area_is(k, c, s, ok), cost_is(k, c, s, ok), powered_is(k, c, s, ok))

# Serves
# ------

# The least number of copies of the print for k that holds the smelters q needs.
def copies(+k: Nat, +q: R.Request) -> Nat:
  F.times_used(F.row(k, area_at(k)), F.needed(q))

def held(w: R.Rate, -c: R.Rate, -s: R.Rate, +j: Nat, pw: positive(w)) ->
    Y.Enough(R.Request{w, c, s}, Nat.mul(F.ceil(F.needed(R.Request{w, c, s}), j), 1n+j)):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Y.Enough(R.Request{R.Rate{0n, p}, c, s},
        Nat.mul(F.ceil(F.needed(R.Request{R.Rate{0n, p}, c, s}), j), 1n+j)), A.false_true(pw))
    case R.Rate{1n++a, +p}:
      +x = {Nat.mul(1n+a, 40n) : Nat}
      +K = {F.ceil(x, F.tick(p)) : Nat}
      A.le_trans(x, Nat.mul(K, 1n+F.tick(p)), Nat.mul(Nat.mul(F.ceil(K, j), 1n+j), 1n+F.tick(p)),
        F.ceil_enough(x, F.tick(p)),
        A.mul_le_mul_r(K, Nat.mul(F.ceil(K, j), 1n+j), 1n+F.tick(p), F.ceil_enough(K, j)))

law copies_enough:
  for k: Nat
  for q: R.Request
  for ok: Yes(listed(k))
  for want: Y.Wants(q)
  Y.Enough(q, Nat.mul(copies(k, q), k))

def copies_enough(k, q, ok, want):
  match k q:
    case 0n _:
      Empty.absurd(Y.Enough(q, Nat.mul(copies(0n, q), 0n)), A.false_true(ok))
    case 1n++j R.Request{w, c, s}:
      held(w, c, s, j, want)

# What is left to prove of the print for k: it runs, and it goes on at every
# supply the outside may offer.
def Runs(+k: Nat, +q: R.Request) -> Type:
  L.runs(L.Filed{}, q, design(k, q, copies(k, q)), copies(k, q)) &
    L.keeps(L.Filed{}, q, design(k, q, copies(k, q)), copies(k, q))

# A rule that asks at most Law.works and separate port tiles. Final.loose is one.
# Final.spread is not: it wants the ports on separate blocks, and the prints for
# 9 and 10 have two outlets on one block.
def Milder(-Works: F.Rule()) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> L.works(q, d, n) -> Yes(ports_apart(d)) -> Works(q, d, n)

def loose_milder() -> Milder(F.loose):
  q => d => n => w => apart => w

law served:
  for -Works: F.Rule()
  for mild: Milder(Works)
  for +k: Nat
  for +q: R.Request
  for +ok: Yes(listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Runs(k, q)
  F.Served(Works, q, F.row(k, area_at(k)))

def served(Works, mild, k, q, ok, want, fit, run):
  +n = {copies(k, q) : Nat}
  +c = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +s = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  (design(k, q, n), area_is(k, c, s, ok),
    mild(q, design(k, q, n), n, (legal(k, q, n, ok, want, fit, copies_enough(k, q, ok, want)), run), apart_is(k, c, s, ok)))

def Found(-r: F.Row) -> Type:
  &k:Nat -> Yes(listed(k)) & {F.row(k, area_at(k)) == r : F.Row}

def back(+k: Nat, ok: Yes(listed(k)), -r: F.Row, e: {r == F.row(k, area_at(k)) : F.Row}) -> Found(r):
  (k, ok, Equal.sym(F.Row, r, F.row(k, area_at(k)), e))

# Every row of Final.prints is one of ours.
def find(-r: F.Row, i: F.Member(r, F.prints())) -> Found(r):
  match i:
    case Inl{e}:
      back(1n, {==}, r, e)
    case Inr{Inl{e}}:
      back(2n, {==}, r, e)
    case Inr{Inr{Inl{e}}}:
      back(3n, {==}, r, e)
    case Inr{Inr{Inr{Inl{e}}}}:
      back(4n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inl{e}}}}}:
      back(5n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}:
      back(6n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}:
      back(7n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}:
      back(8n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}}:
      back(9n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}}}:
      back(10n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{no}}}}}}}}}}:
      Empty.absurd(Found(r), no)

def serve_row(-Works: F.Rule(), mild: Milder(Works), +q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q),
  runs: @k:Nat -> Yes(listed(k)) -> Runs(k, q), -r: F.Row, found: Found(r)) -> F.Served(Works, q, r):
  (+k, good) = found
  (+ok, same) = good
  %same : F.Served(Works, q, _)
  served(Works, mild, k, q, ok, want, fit, runs(k, ok))

# Final.Serves for the table, from Runs of each print alone.
law serves:
  for -Works: F.Rule()
  for mild: Milder(Works)
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for runs: @k:Nat -> Yes(listed(k)) -> Runs(k, q)
  F.Serves(Works, q, F.prints())

def serves(Works, mild, q, want, fit, runs):
  r => i => serve_row(Works, mild, q, want, fit, runs, r, find(r, i))
