import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Law.bend as L
import ../../model/Calm.bend as C

# ---- The laws of model/Calm.bend, as another file uses them ----

# Two answers for every request, design and number of copies.
law decided:
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  B.runs(q, d, n) | (B.runs(q, d, n) -> Empty)

def decided(q, d, n):
  C.decide(q, d, n)

# Both timings, every order of the neighbours, every start of the counters.
law decided_job:
  for +j: B.Job
  for +q: R.Request
  for +n: Nat
  B.serves(j, q, n) | (B.serves(j, q, n) -> Empty)

def decided_job(j, q, n):
  C.decide_job(j, q, n)

# In any order the blocks may have been built.
law decided_built:
  for +o: L.Order
  for +j: B.Job
  for +q: R.Request
  for +n: Nat
  for ok: M.Yes(L.is_order(o, j))
  L.serves(L.start(o, j), q, n) | (L.serves(L.start(o, j), q, n) -> Empty)

def decided_built(o, j, q, n, ok):
  C.decide_serves(o, j, q, n, ok)

# decide_all's third answer never comes for a design that can be placed.
law not_wild:
  for +d: B.Design
  for +ok: M.Yes(B.placed(d))
  B.Wild(d) -> Empty

def not_wild(d, ok):
  C.never_wild(d, ok)

law calm:
  for +n: Nat
  for +j: B.Job
  for ok: M.Yes(B.placed(B.design_of(j)))
  M.Yes(B.calm(n, B.init(j)))

def calm(n, j, ok):
  C.calm_placed(n, j, ok)

# ---- Designs that can't be placed may outgrow their room ----

def pile(k: Nat, +x: Nat, rest: +List<B.Tile>) -> +List<B.Tile>:
  match k:
    case 0n:
      rest
    case 1n+j:
      B.Tile{B.Unloader{}, x, 0n, Game.East{}, None{}, None{}, Nil{}} <> pile(j, x, rest)

# a unloaders on one tile, b on the next: each unloader has a partner per unloader on the other tile.
def towers(a: Nat, b: Nat) -> B.Design:
  B.Design{B.Layout{2n, 1n, pile(a, 0n, pile(b, 1n, Nil{}))}, Nil{}, Nil{}, Nil{}}

def upto(k: Nat, +i: Nat) -> +List<Nat>:
  match k:
    case 0n:
      Nil{}
    case 1n+j:
      i <> upto(j, 1n+i)

def rows(k: Nat, +r: +List<Nat>) -> +List<B.Row>:
  match k:
    case 0n:
      Nil{}
    case 1n+j:
      B.Row{r} <> rows(j, r)

# Every counter of an unloader starts elsewhere.
def spread(+k: Nat) -> B.Luck:
  B.Luck{Nil{}, rows(k, upto(k, 0n))}

def state_size(x: B.Live) -> Nat:
  M.blen(B.state_bits(B.live_state(x)))

def state_room(x: B.Live) -> Nat:
  B.room(B.live_plant(x))

# ---- The replay of plastanium conveyors ----

def tray(x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{B.Plastanium{}, x, y, rot, None{}, None{}, Nil{}}

# The hardest 3x3 and 4x4 found by a random search outside Bend (480,000 layouts tried for each).
def hard3() -> +List<B.Tile>:
  [tray(0n, 2n, Game.West{}),
    tray(1n, 0n, Game.South{}),
    tray(0n, 1n, Game.East{}),
    tray(2n, 0n, Game.East{}),
    tray(0n, 0n, Game.West{}),
    tray(2n, 2n, Game.East{}),
    tray(1n, 2n, Game.North{}),
    tray(1n, 1n, Game.East{}),
    tray(2n, 1n, Game.South{})]

def hard4() -> +List<B.Tile>:
  [tray(1n, 2n, Game.East{}),
    tray(0n, 0n, Game.West{}),
    tray(3n, 1n, Game.East{}),
    tray(2n, 0n, Game.North{}),
    tray(1n, 3n, Game.West{}),
    tray(3n, 3n, Game.East{}),
    tray(1n, 0n, Game.South{}),
    tray(2n, 3n, Game.North{}),
    tray(2n, 1n, Game.North{}),
    tray(3n, 0n, Game.South{}),
    tray(1n, 1n, Game.West{}),
    tray(2n, 2n, Game.East{}),
    tray(0n, 2n, Game.East{}),
    tray(3n, 2n, Game.North{}),
    tray(0n, 3n, Game.South{}),
    tray(0n, 1n, Game.East{})]

# The replay with a limit of `fuel` steps for each placement: 1 if it comes to its end.
def ends(fuel: Nat, +ps: +List<B.Tile>) -> Nat:
  M.ones(Bool.not(B.short_of(B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, Nil{}), fuel, B.Net{B.hauls(ps), B.idle(ps), False{}}))))

def dock_number(d: B.Dock) -> Nat:
  match d:
    case B.Hauls{}:
      0n
    case B.Loads{}:
      1n
    case B.Unloads{}:
      2n

# The docks as digits of base 3, the first block's last.
def docks_number(ds: +List<B.Dock>) -> Nat:
  match ds:
    case Nil{}:
      0n
    case Con{d, rest}:
      Nat.add(dock_number(d), Nat.mul(3n, docks_number(rest)))

def expect.if(ok: Bool, +name: String, +want: Nat, +got: Nat) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name ++ ": " ++ Nat.show(got))
    case False{}:
      IO.die(Unit, 1, name ++ ": expected " ++ Nat.show(want) ++ ", got " ++ Nat.show(got))

def expect(+name: String, +want: Nat, +got: Nat) -> IO(Unit):
  expect.if(Nat.is_eq(want, got), name, want, got)

def main() -> IO(Unit):
  do IO<Unit>:
    expect("40 stacked unloaders, bits of the state", 22146n, state_size(B.init(B.job(towers(20n, 20n)))))
    expect("40 stacked unloaders, room", 220422n, state_room(B.init(B.job(towers(20n, 20n)))))
    expect("40 stacked unloaders, counters spread, bits of the state", 29746n,
      state_size(B.init(B.Job{towers(20n, 20n), M.Nominal{}, spread(40n)})))
    expect("hardest 3x3 replay, 34 steps", 0n, ends(34n, hard3()))
    expect("hardest 3x3 replay, 35 steps", 1n, ends(35n, hard3()))
    expect("hardest 3x3 replay, docks", 9n, docks_number(B.docks_of(B.docks(hard3(), Nil{}))))
    expect("hardest 4x4 replay, 66 steps", 0n, ends(66n, hard4()))
    expect("hardest 4x4 replay, 67 steps", 1n, ends(67n, hard4()))
    expect("hardest 4x4 replay, docks", 108n, docks_number(B.docks_of(B.docks(hard4(), Nil{}))))
