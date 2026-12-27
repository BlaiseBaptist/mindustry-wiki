import Base
import ../../Generate.bend as G
import ../../model/Game.bend as Game
import ../../model/Lift.bend as Lift
import ../../model/Msch.bend as Msch
import ../../model/Place.bend as P
import ../../model/Rate.bend as R
import ../../model/Runs.bend as Runs
import ../../model/Same.bend as Same
import ../../model/Search.bend as S

# The checks below run in the kernel, so they are small. main runs the larger
# searches compiled.

# want/2 silicon, coal/2 coal and sand sand per second.
def ask(want: Nat, coal: Nat, sand: Nat) -> R.Request:
  R.Request{R.Rate{want, 1n}, R.Rate{coal, 1n}, R.Rate{sand, 0n}}

def finds(+r: R.Request, +a: Nat, +c: Nat) -> Bool:
  S.hit(S.Found(r, a, c), S.search(r, a, c))

# No silicon wanted: one conveyor does, and nothing is smaller.
def belt() -> Game.Layout:
  Game.Layout{1n, 1n, [Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []}]}

# Nothing is owed, and frugal covers the coal and the sand.
def belt_runs() -> Runs.runs(ask(0n, 3n, 3n), belt(), 1n):
  Same.frugal(ask(0n, 3n, 3n), belt(), 1n, (0n, t => Unit{}))

def idle_seed() -> S.Found(ask(0n, 3n, 3n), 1n, 1n):
  (belt(), {==}, 1n, {==}, Msch.normal_valid(belt(), {==}), belt_runs(), {==}, {==})

def lands(+r: R.Request, +a: Nat, +c: Nat, f: S.Found(r, a, c)) -> {finds(r, a, c) == True{} : Bool}:
  S.complete(r, a, c, f)

def idle_found() -> {finds(ask(0n, 3n, 3n), 1n, 1n) == True{} : Bool}:
  lands(ask(0n, 3n, 3n), 1n, 1n, idle_seed())

def idle_free() -> {finds(ask(0n, 3n, 3n), 1n, 0n) == False{} : Bool}:
  {==}

def idle_flat() -> {finds(ask(0n, 3n, 3n), 0n, 1n) == False{} : Bool}:
  {==}

# 1.5 silicon a second does not fit in seven cells, nor cost 65.
def small_refuted() -> {finds(ask(3n, 3n, 3n), 7n, 66n) == False{} : Bool}:
  {==}

def cheap_refuted() -> {finds(ask(3n, 3n, 3n), 8n, 65n) == False{} : Bool}:
  {==}

# A refutation is a proof about every normal layout.
def none_cheap(e: S.Found(ask(3n, 3n, 3n), 8n, 65n)) -> Empty:
  S.refuted(ask(3n, 3n, 3n), 8n, 65n, {==}, e)

# The consumer
# ------------

def possible(-r: R.Request, -a: Nat, -c: Nat) -> Type:
  Lift.possible(Game.Layout, R.Request, l => Msch.valid(l), r => l => n => Runs.runs(r, l, n), P.w, P.h, P.items, r, a, c)

def seed(-r: R.Request, -a: Nat, -c: Nat, f: S.Found(r, a, c)) -> possible(r, a, c):
  (l, normal, made) = f
  (l, made)

# The least blueprint for any request, given one of at most 128 cells.
def best(+r: R.Request, +area: Nat, +cost: Nat, positive: Msch.Yes(Nat.is_lt(0n, area)),
  small: Msch.Yes(Nat.is_le(area, 128n)), start: possible(r, area, cost)) ->
    Msch.Real(R.Request, r, r => l => n => Runs.runs(r, l, n)):
  Msch.generate_all(~R.Request, ~(r => l => n => Runs.runs(r, l, n)),
    ~(r => l => n => ok => x => Same.keep_runs(r, l, n, ok, x)), ~(+r => +a => +c => S.search(r, a, c)),
    r, area, cost, positive, small, start)

def idle_best() -> Msch.Real(R.Request, ask(0n, 3n, 3n), r => l => n => Runs.runs(r, l, n)):
  best(ask(0n, 3n, 3n), 1n, 1n, {==}, {==}, seed(ask(0n, 3n, 3n), 1n, 1n, idle_seed()))

# Compiled
# --------

def copies(-r: R.Request, b: Msch.Real(R.Request, r, r => l => n => Runs.runs(r, l, n))) -> +List<U32> & Nat:
  (x, n, least) = b
  (x, n)

def size(p: +List<U32> & Nat) -> String:
  (x, n) = p
  Nat.show(n) ++ " x " ++ Nat.show(List.length(&2, U32, x)) ++ " bytes"

def improve(+r: R.Request, +a: Nat, +c: Nat, pos: Msch.Yes(Nat.is_lt(0n, a)), small: Msch.Yes(Nat.is_le(a, 128n)),
  d: G.decide(S.Found(r, a, c))) -> String:
  match d:
    case Inl{f}:
      size(copies(r, best(r, a, c, pos, small, seed(r, a, c, f))))
    case Inr{no}:
      "no seed"

def expect.if(ok: Bool, +name: String) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name)
    case False{}:
      IO.die(Unit, 1, name ++ ": wrong answer")

def expect(name: String, want: Bool, got: Bool) -> IO(Unit):
  expect.if(Bool.not(Bool.xor(want, got)), name)

def main() -> IO(Unit):
  do IO<Unit>:
    expect("1.5/s found at 8 cells, 66 items", True{}, finds(ask(3n, 3n, 3n), 8n, 66n))
    expect("1.5/s refuted at 8 cells, 65 items", False{}, finds(ask(3n, 3n, 3n), 8n, 65n))
    expect("2/s refuted at 8 cells, 66 items", False{}, finds(ask(4n, 4n, 4n), 8n, 66n))
    expect("no silicon found at 1 cell, 1 item", True{}, finds(ask(0n, 3n, 3n), 1n, 1n))
    IO.print("least for 1.5/s: " ++ improve(ask(3n, 3n, 3n), 8n, 66n, {==}, {==}, S.search(ask(3n, 3n, 3n), 8n, 66n)))
