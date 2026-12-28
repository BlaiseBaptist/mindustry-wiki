import Base
import ../../Inventory.bend as I
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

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
