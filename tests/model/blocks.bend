import Base
import ../../Inventory.bend as I
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V
import ../../model/Repeat.bend as Rep

# Bounds on the trusted block table of model/Game.bend, by cases on Block.

law size_positive:
  for b: Game.Block
  {Nat.is_le(1n, Game.size(b)) == True{} : Bool}

def size_positive(b):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

law cost_positive:
  for b: Game.Block
  {Nat.is_le(1n, Game.cost(b)) == True{} : Bool}

def cost_positive(b):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

law cost_dense:
  for +b: Game.Block
  {Nat.is_le(Game.cost(b), Nat.mul(55n, Nat.mul(Game.size(b), Game.size(b)))) == True{} : Bool}

def cost_dense(b):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

# 14 items per footprint tile cover every block, in the form Ceiling uses.
law per_tile:
  for +b: Game.Block
  I.covers(Game.cost(b), Nat.mul(Nat.mul(Game.size(b), Game.size(b)), 14n))

def per_tile(b):
  match b:
    case Game.Smelter{}:
      Unit{}
    case Game.Conveyor{}:
      Unit{}
    case Game.Titanium{}:
      Unit{}
    case Game.Node{}:
      Unit{}

# 13 do not: 14 is the smelter's 55 / 4 rounded up.
law thirteen_is_too_low:
  {Nat.is_le(Game.cost(Game.Smelter{}),
    Nat.mul(Nat.mul(Game.size(Game.Smelter{}), Game.size(Game.Smelter{})), 13n)) == False{} : Bool}

def thirteen_is_too_low():
  {==}

# ---- The tick model of model/Blocks.bend ----
# Running this file compiles main, which runs the prints and exits with an
# error if a count differs from the reference simulator's (explore/sim2 on
# t3/bend-laws-snapshot, itself equal to the game tick for tick).

def link(x: Nat, y: Nat) -> Game.Link:
  Game.Link{x, y}

def at(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, Nil{}}

def per_second(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# tests/fixtures/banks/tricks/k2-4x3.json: two smelters, 3 silicon a second.
def k2_4x3() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      at(B.Smelter{}, 0n, 0n, Game.East{}),
      at(B.Smelter{}, 2n, 1n, Game.East{}),
      at(B.Armored{}, 0n, 2n, Game.East{}),
      at(B.Overflow{}, 1n, 2n, Game.East{}),
      at(B.Titanium{}, 2n, 0n, Game.South{}),
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [link(0n, 0n)]}]},
    [P.Inlet{1n, 2n, Game.North{}, M.Coal{}, per_second(3n)},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, per_second(6n)}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [link(3n, 0n)]}

# The same print as the game trial has it (the fixture): the three belts
# outside are placed too, and the supply and the sink stand beyond them.
def k2_4x3_trial() -> B.Design:
  B.Design{B.Layout{6n, 5n, [
      at(B.Smelter{}, 1n, 1n, Game.East{}),
      at(B.Smelter{}, 3n, 2n, Game.East{}),
      at(B.Armored{}, 1n, 3n, Game.East{}),
      at(B.Overflow{}, 2n, 3n, Game.East{}),
      at(B.Titanium{}, 3n, 1n, Game.South{}),
      B.Tile{B.Node{}, 4n, 1n, Game.East{}, None{}, None{}, [link(1n, 1n)]},
      at(B.Conveyor{}, 2n, 4n, Game.South{}),
      at(B.Titanium{}, 0n, 3n, Game.East{}),
      at(B.Conveyor{}, 3n, 0n, Game.South{})]},
    [P.Inlet{2n, 4n, Game.North{}, M.Coal{}, per_second(3n)},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, per_second(6n)}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [link(4n, 1n)]}

# The other prints of tests/fixtures/banks on t3/bend-laws-snapshot, as explore/fable-flow/fixture.py writes
# them: every tile of the file is placed, the outside blocks too, and the grid connects to the first node.

# 4x2.json
def p4x2() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}


# tricks/k2-6x2.json
def k2_6x2() -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 1n}]},
      B.Tile{B.Conveyor{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 3n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 3n, Game.North{}}],
    [Game.Link{3n, 2n}]}


# tricks/k3-6x3.json
def k3_6x3() -> B.Design:
  B.Design{B.Layout{6n, 5n, [
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{4n, 1n}, Game.Link{2n, 2n}]},
      B.Tile{B.Titanium{}, 1n, 3n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 4n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 4n, 4n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{1n, 4n, Game.North{}},
     P.Outlet{4n, 4n, Game.North{}}],
    [Game.Link{0n, 3n}]}


# tricks/k3-9x2.json
def k3_9x2() -> B.Design:
  B.Design{B.Layout{9n, 4n, [
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 1n}, Game.Link{7n, 1n}]},
      B.Tile{B.Titanium{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 3n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 6n, 3n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{2n, 3n, Game.North{}},
     P.Outlet{6n, 3n, Game.North{}}],
    [Game.Link{3n, 2n}]}


# tricks/k4-6x4.json
def k4_6x4() -> B.Design:
  B.Design{B.Layout{10n, 6n, [
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 4n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 1n}, Game.Link{0n, 3n}, Game.Link{7n, 2n}]},
      B.Tile{B.Titanium{}, 5n, 3n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 4n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 5n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 4n, Game.East{}, None{}, Some{Game.Link{5n, 4n}}, []},
      B.Tile{B.Titanium{}, 9n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 8n, 5n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 3n}, Game.Link{8n, 4n}]}]},
    [P.Inlet{3n, 5n, Game.North{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{9n, 4n, Game.East{}, M.Sand{}, R.Rate{6n, 0n}},
     P.Inlet{8n, 5n, Game.North{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}}],
    [Game.Link{7n, 2n}]}


# unloader/chain2.json
def chain2() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 3n, 2n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{4n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 2n, Game.North{}},
     P.Outlet{5n, 2n, Game.North{}}],
    [Game.Link{3n, 2n}]}


# unloader/chain3.json
def chain3() -> B.Design:
  B.Design{B.Layout{9n, 3n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 3n, 2n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{4n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{7n, 0n}]},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 8n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{2n, 2n, Game.North{}},
     P.Outlet{5n, 2n, Game.North{}},
     P.Outlet{8n, 2n, Game.North{}}],
    [Game.Link{3n, 2n}]}


# unloader/chain3-extra.json
def chain3_extra() -> B.Design:
  B.Design{B.Layout{9n, 3n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 3n, 2n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{4n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{7n, 0n}]},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 8n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{27n, 4n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{10n, 0n}}],
    [P.Outlet{2n, 2n, Game.North{}},
     P.Outlet{5n, 2n, Game.North{}},
     P.Outlet{8n, 2n, Game.North{}}],
    [Game.Link{3n, 2n}]}


# tricks/k5-7x4.json
def k5_7x4() -> B.Design:
  B.Design{B.Layout{9n, 9n, [
      B.Tile{B.Node{}, 2n, 1n, Game.East{}, None{}, None{}, [Game.Link{7n, 1n}, Game.Link{5n, 2n}, Game.Link{2n, 3n}, Game.Link{7n, 3n}, Game.Link{0n, 4n}]},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 6n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 5n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 5n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 7n, Game.East{}, None{}, Some{Game.Link{4n, 4n}}, []},
      B.Tile{B.Titanium{}, 4n, 8n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 7n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 6n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 4n, Game.East{}, None{}, None{}, [Game.Link{2n, 1n}, Game.Link{4n, 7n}]}]},
    [P.Inlet{6n, 5n, Game.North{}, M.Coal{}, R.Rate{15n, 1n}},
     P.Inlet{4n, 8n, Game.North{}, M.Sand{}, R.Rate{15n, 1n}},
     P.Inlet{3n, 7n, Game.West{}, M.Sand{}, R.Rate{15n, 1n}}],
    [P.Outlet{6n, 0n, Game.South{}},
     P.Outlet{1n, 2n, Game.West{}},
     P.Outlet{5n, 5n, Game.North{}}],
    [Game.Link{0n, 4n}]}


# tricks/k6-7x5.json
def k6_7x5() -> B.Design:
  B.Design{B.Layout{9n, 10n, [
      B.Tile{B.Smelter{}, 1n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 5n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 1n}, Game.Link{3n, 1n}, Game.Link{5n, 2n}, Game.Link{3n, 3n}, Game.Link{1n, 4n}, Game.Link{6n, 4n}, Game.Link{7n, 7n}]},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Bridge{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 1n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 5n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 3n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 5n, 5n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 6n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 8n, Game.East{}, None{}, Some{Game.Link{4n, 5n}}, []},
      B.Tile{B.Titanium{}, 4n, 9n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 8n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 6n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 7n, Game.East{}, None{}, None{}, [Game.Link{7n, 1n}, Game.Link{4n, 8n}]}]},
    [P.Inlet{5n, 6n, Game.North{}, M.Coal{}, R.Rate{9n, 0n}},
     P.Inlet{4n, 9n, Game.North{}, M.Sand{}, R.Rate{9n, 0n}},
     P.Inlet{3n, 8n, Game.West{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{0n, 3n, Game.West{}},
     P.Outlet{8n, 3n, Game.East{}},
     P.Outlet{3n, 6n, Game.North{}}],
    [Game.Link{7n, 7n}]}


# tricks/k7-8x5.json
def k7_8x5() -> B.Design:
  B.Design{B.Layout{13n, 8n, [
      B.Tile{B.Smelter{}, 1n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 5n, 1n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Underflow{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 1n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 3n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 4n, Game.East{}, None{}, None{}, [Game.Link{1n, 1n}, Game.Link{3n, 1n}, Game.Link{7n, 1n}, Game.Link{5n, 2n}, Game.Link{7n, 4n}, Game.Link{8n, 7n}]},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 11n, 3n, Game.East{}, None{}, Some{Game.Link{8n, 3n}}, []},
      B.Tile{B.Titanium{}, 12n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 11n, 4n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 11n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 6n, 6n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 8n, 7n, Game.East{}, None{}, None{}, [Game.Link{3n, 4n}, Game.Link{11n, 3n}]}]},
    [P.Inlet{6n, 0n, Game.South{}, M.Coal{}, R.Rate{21n, 1n}},
     P.Inlet{12n, 3n, Game.East{}, M.Sand{}, R.Rate{7n, 0n}},
     P.Inlet{11n, 4n, Game.North{}, M.Sand{}, R.Rate{7n, 0n}},
     P.Inlet{11n, 2n, Game.South{}, M.Sand{}, R.Rate{7n, 0n}}],
    [P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{0n, 3n, Game.West{}},
     P.Outlet{6n, 6n, Game.North{}}],
    [Game.Link{8n, 7n}]}


# tricks/k8-8x6.json
def k8_8x6() -> B.Design:
  B.Design{B.Layout{10n, 14n, [
      B.Tile{B.Smelter{}, 1n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 5n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 1n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 6n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Sorter{}, 3n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Junction{}, 4n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 6n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 6n, Game.East{}, None{}, None{}, [Game.Link{1n, 1n}, Game.Link{3n, 1n}, Game.Link{5n, 2n}, Game.Link{7n, 2n}, Game.Link{2n, 3n}, Game.Link{4n, 4n}, Game.Link{1n, 5n}, Game.Link{7n, 9n}]},
      B.Tile{B.Inverted{}, 8n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 9n, Game.East{}, None{}, Some{Game.Link{5n, 6n}}, []},
      B.Tile{B.Titanium{}, 5n, 10n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 4n, 9n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 6n, 12n, Game.East{}, None{}, Some{Game.Link{6n, 6n}}, []},
      B.Tile{B.Titanium{}, 6n, 13n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 12n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 7n, 12n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 9n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 7n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 4n, 7n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 8n, 7n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 9n, Game.East{}, None{}, None{}, [Game.Link{7n, 6n}, Game.Link{5n, 9n}, Game.Link{6n, 12n}]}]},
    [P.Inlet{5n, 10n, Game.North{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{4n, 9n, Game.West{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{6n, 13n, Game.North{}, M.Sand{}, R.Rate{8n, 0n}},
     P.Inlet{5n, 12n, Game.West{}, M.Sand{}, R.Rate{8n, 0n}},
     P.Inlet{7n, 12n, Game.East{}, M.Sand{}, R.Rate{8n, 0n}}],
    [P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{9n, 1n, Game.East{}},
     P.Outlet{0n, 3n, Game.West{}},
     P.Outlet{3n, 7n, Game.North{}},
     P.Outlet{4n, 7n, Game.North{}},
     P.Outlet{8n, 7n, Game.North{}}],
    [Game.Link{7n, 9n}]}


# A random site of explore/sim2's generator (seed 236) with six plastanium conveyors, three of which
# carry stacks. The number is what every building holds after 600 ticks there, building k counted k times.
def tray_site() -> B.Site:
  B.Site{[
      B.Tile{B.Plastanium{}, 5n, 3n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 5n, 7n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 3n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Distributor{}, 3n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 5n, 5n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 4n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 3n, 3n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 6n, 7n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 5n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 7n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Void{}, 6n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 7n, 7n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 7n, 5n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Void{}, 1n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Void{}, 1n, 7n, Game.East{}, None{}, None{}, []}],
    [B.Feed{Some{8n}, Game.West{}, 15n, M.Sand{}, R.Rate{1n, 39n}},
     B.Feed{Some{9n}, Game.East{}, 16n, M.Coal{}, R.Rate{1n, 39n}},
     B.Feed{Some{10n}, Game.East{}, 17n, M.Sand{}, R.Rate{1n, 19n}},
     B.Feed{Some{11n}, Game.West{}, 18n, M.Silicon{}, R.Rate{1n, 3n}}],
    [2n], Nil{}}

def queued(q: +List<B.Parcel>) -> Nat:
  List.length(&2, B.Parcel, q)

def held(c: B.Cell) -> Nat:
  match c:
    case B.Belt{+load, low, nap}:
      Nat.add(B.belt_count(load, M.Sand{}), Nat.add(B.belt_count(load, M.Coal{}), B.belt_count(load, M.Silicon{})))
    case B.Smelt{coal, sand, made, progress, turn}:
      Nat.add(coal, Nat.add(sand, made))
    case B.Held{+item, from, gate, age, sand, coal, silicon}:
      Nat.add(B.held_count(item, M.Sand{}), Nat.add(B.held_count(item, M.Coal{}), B.held_count(item, M.Silicon{})))
    case B.Lanes{seen, e, n, w, s}:
      Nat.add(queued(e), Nat.add(queued(n), Nat.add(queued(w), queued(s))))
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      Nat.add(sand, Nat.add(coal, Nat.add(silicon, queued(buffer))))
    case B.Tray{last, count, full, cool, warm, turn}:
      count
    case o:
      0n

def weigh(cs: +List<B.Cell>, +k: Nat) -> Nat:
  match cs:
    case Nil{}:
      0n
    case Con{c, rest}:
      Nat.add(Nat.mul(k, held(c)), weigh(rest, 1n+k))

def weight(x: B.Live) -> Nat:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      weigh(cells, 1n)

def tray_run(n: Nat) -> Nat:
  weight(Rep.run(~B.Live, ~B.step, n,
    B.Live{B.plant_of(tray_site(), M.Nominal{}, B.no_luck()), B.start(tray_site(), B.no_luck(), False{})}))

def count(n: Nat, t: V.Tally<B.Live>) -> V.Tally<B.Live>:
  V.count(~B.Live, ~B.beat, n, t)

def made(n: Nat, d: B.Design) -> Nat:
  V.silicon_of(B.Live, count(n, V.fresh(B.Live, B.init(B.job(d)))))

def used(n: Nat, d: B.Design) -> Nat:
  V.sand_of(B.Live, count(n, V.fresh(B.Live, B.init(B.job(d)))))

def expect.if(ok: Bool, +name: String, +want: Nat, +got: Nat) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name ++ ": " ++ Nat.show(got))
    case False{}:
      IO.die(Unit, 1, name ++ ": expected " ++ Nat.show(want) ++ ", got " ++ Nat.show(got))

def expect(+name: String, +want: Nat, +got: Nat) -> IO(Unit):
  expect.if(Nat.is_eq(want, got), name, want, got)

def tallied(n: Nat, d: B.Design) -> V.Tally<B.Live>:
  count(n, V.fresh(B.Live, B.init(B.job(d))))

# Silicon, coal and sand after n ticks, as one number.
def totals.go(t: V.Tally<B.Live>) -> Nat:
  match t:
    case V.Tally{a, b, c, s}:
      Nat.add(Nat.mul(1000000n, a), Nat.add(Nat.mul(1000n, b), c))

def totals(n: Nat, d: B.Design) -> Nat:
  totals.go(tallied(n, d))

# A request in halves of an item a second: silicon wanted, coal and sand budgets.
def ask(w: Nat, c: Nat, s: Nat) -> R.Request:
  R.Request{R.Rate{w, 1n}, R.Rate{c, 1n}, R.Rate{s, 1n}}

def said(+q: R.Request, +d: B.Design, +n: Nat, a: (B.runs(q, d, n) | (B.runs(q, d, n) -> Empty)) | Unit) -> Nat:
  match a:
    case Inl{x}:
      M.ones(V.verdict(B.runs(q, d, n), x))
    case Inr{u}:
      2n

# 1: runs. 0: does not. 2: no repeat within 2^k ticks.
def answer(k: Nat, +q: R.Request, +d: B.Design, +n: Nat) -> Nat:
  said(q, d, n, B.decide(k, q, d, n))

# The total decision. 1: runs. 0: does not. 2: the state outgrows its room.
def said_all(+q: R.Request, +d: B.Design, +n: Nat, a: (B.runs(q, d, n) | (B.runs(q, d, n) -> Empty)) | B.Wild(d)) ->
    Nat:
  match a:
    case Inl{x}:
      M.ones(V.verdict(B.runs(q, d, n), x))
    case Inr{w}:
      2n

def answer_all(+q: R.Request, +d: B.Design, +n: Nat) -> Nat:
  said_all(q, d, n, B.decide_all(q, d, n))

# 1 if every state of the first n ticks fits its room.
def calm(n: Nat, d: B.Design) -> Nat:
  M.ones(B.calm(n, B.init(B.job(d))))

def period.go(r: Maybe<(Nat & Nat)>) -> Nat:
  match r:
    case None{}:
      0n
    case Some{(i, p)}:
      Nat.add(Nat.mul(1000n, i), 1n+p)

# 1000 * the first tick whose state comes back + the period, or 0.
def period(k: Nat, d: B.Design) -> Nat:
  period.go(Rep.search(~B.Live, ~B.step, ~B.same_live, k, B.init(B.job(d))))

# Expected numbers: explore/sim2 (count of delivered silicon and of coal and
# sand fed, Nominal timing, exact feed) after the same number of ticks.
def main() -> IO(Unit):
  do IO<Unit>:
    expect("4x3 for two smelters, 400 ticks", 7020039n, totals(400n, k2_4x3()))
    expect("4x3 for two smelters, 1200 ticks", 47060119n, totals(1200n, k2_4x3()))
    expect("4x3 for two smelters, 2400 ticks", 107120239n, totals(2400n, k2_4x3()))
    expect("4x3 as in the game trial, 400 ticks", 5020040n, totals(400n, k2_4x3_trial()))
    expect("4x3 as in the game trial, 1200 ticks", 45060120n, totals(1200n, k2_4x3_trial()))
    expect("4x3 as in the game trial, 2400 ticks", 105120240n, totals(2400n, k2_4x3_trial()))
    expect("the trial 4x2, 2400 ticks", 57060120n, totals(2400n, p4x2()))
    expect("6x2 for two smelters, 2400 ticks", 114120240n, totals(2400n, k2_6x2()))
    expect("6x3 for three smelters, 2400 ticks", 156180347n, totals(2400n, k3_6x3()))
    expect("9x2 for three smelters, 2400 ticks", 162180360n, totals(2400n, k3_9x2()))
    expect("6x4 for four smelters, 2400 ticks", 206240480n, totals(2400n, k4_6x4()))
    expect("unloader chain of 2, 2400 ticks", 115120240n, totals(2400n, chain2()))
    expect("unloader chain of 3, 2400 ticks", 172180360n, totals(2400n, chain3()))
    expect("unloader chain of 3, extra supply, 2400 ticks", 174207381n, totals(2400n, chain3_extra()))
    expect("7x4 for five smelters, 2400 ticks", 254300592n, totals(2400n, k5_7x4()))
    expect("7x5 for six smelters, 2400 ticks", 297360704n, totals(2400n, k6_7x5()))
    expect("8x5 for seven smelters, 2400 ticks", 368420838n, totals(2400n, k7_8x5()))
    expect("8x6 for eight smelters, 2400 ticks", 409480937n, totals(2400n, k8_8x6()))
    expect("plastanium conveyors, 600 ticks", 321n, tray_run(600n))
    expect("4x3 legal for 3/s", 1n, M.ones(B.legal(k2_4x3(), ask(6n, 6n, 12n))))
    expect("4x3, first repeated tick and period", 352040n, period(11n, k2_4x3()))
    expect("4x3 runs 3/s", 1n, answer(11n, ask(6n, 6n, 12n), k2_4x3(), 1n))
    expect("4x3 runs 3.5/s", 0n, answer(11n, ask(7n, 6n, 12n), k2_4x3(), 1n))
    expect("4x3, two copies run 6/s", 1n, answer(11n, ask(12n, 12n, 24n), k2_4x3(), 2n))
    expect("4x3 runs 3/s, total decision", 1n, answer_all(ask(6n, 6n, 12n), k2_4x3(), 1n))
    expect("4x3 runs 3.5/s, total decision", 0n, answer_all(ask(7n, 6n, 12n), k2_4x3(), 1n))
    expect("8x6 for eight smelters fits its room for 1200 ticks", 1n, calm(1200n, k8_8x6()))
    expect("4x3, no repeat within 256 ticks", 2n, answer(8n, ask(6n, 6n, 12n), k2_4x3(), 1n))
