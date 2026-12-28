# The laws of model/Replay.bend as they are meant to be read, and replays counted by running them.
#   ~/tc/bend/bend/bin/bend tests/model/replay.bend --verdict
#   ~/tc/bend/bend/bin/bend tests/model/replay.bend -o replay && ./replay

import Base
import ../../Inventory.bend as I
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Rate.bend as Rate
import ../../model/Timing.bend as T
import ../../model/Blocks.bend as B
import ../../model/Law.bend as L
import ../../model/Calm.bend as C
import ../../model/Replay.bend as R

# ---- The laws ----

# The limit is never reached.
law never_short:
  for +d: B.Design
  for +l: B.Luck
  for ok: M.Yes(B.placed(d))
  M.No(B.dock_short(B.site(d), l))

def never_short(d, l, ok):
  R.never_short(d, l, ok)

# A print faults at its start only if the design can't be placed.
law init_fault:
  for +j: B.Job
  {R.stopped(B.init(j)) == Bool.not(B.placed(B.design_of(j))) : Bool}

def init_fault(j):
  R.init_fault(j)

# 16 * (1 + n) steps for each block are enough.
law enough_steps:
  for +fuel: Nat
  for +ps: +List<B.Tile>
  for +os: +List<B.Row>
  for +ok: M.Yes(B.apart(ps))
  for +le: I.covers(Nat.mul(16n, 1n+B.tlen(ps)), fuel)
  M.No(B.short_of(B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, os), fuel, B.Net{B.hauls(ps), B.idle(ps), False{}})))

def enough_steps(fuel, ps, os, ok, le):
  R.enough_steps(fuel, ps, os, ok, le)

# A larger limit gives the same docks.
law same_docks:
  for +x: Nat
  for +ps: +List<B.Tile>
  for +os: +List<B.Row>
  for +ok: M.Yes(B.apart(ps))
  {C.replay(x, ps, os) == B.docked(True{}, ps, os) : B.Net}

def same_docks(x, ps, os, ok):
  R.same_docks(x, ps, os, ok)

# Whatever the limit, a start marked as cut short delivers nothing: a reached limit could only make a design fail.
law cut_fails:
  for +m: B.Plant
  for +s: B.Site
  for +l: B.Luck
  for +q: Rate.Request
  for +n: Nat
  for pos: M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q))))
  for w: L.delivers(B.Live{m, B.start(s, l, True{})}, q, n)
  Empty

def cut_fails(m, s, l, q, n, pos, w):
  R.cut_fails(m, s, l, q, n, pos, w)

# So a design that works was never cut short. The proof reads the law alone, not never_short.
law works_whole:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +l: B.Luck
  for pos: M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q))))
  for w: L.works(q, d, n)
  M.No(B.dock_short(B.site(d), l))

def works_whole(q, d, n, l, pos, w):
  R.works_whole(q, d, n, l, pos, w)

# ---- Replays ----

def tray(x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{B.Plastanium{}, x, y, rot, None{}, None{}, Nil{}}

# A closed ring of four, and one of eight around a ninth.
def ring4() -> +List<B.Tile>:
  [tray(0n, 0n, Game.East{}), tray(1n, 0n, Game.North{}), tray(1n, 1n, Game.West{}), tray(0n, 1n, Game.South{})]

def ring8() -> +List<B.Tile>:
  [tray(0n, 0n, Game.East{}), tray(1n, 0n, Game.East{}), tray(2n, 0n, Game.North{}), tray(2n, 1n, Game.North{}), tray(2n, 2n, Game.West{}),
    tray(1n, 2n, Game.West{}), tray(0n, 2n, Game.South{}), tray(0n, 1n, Game.South{}), tray(1n, 1n, Game.East{})]

# The hardest 3x3 found by a random search outside Bend.
def hard3() -> +List<B.Tile>:
  [tray(0n, 2n, Game.West{}), tray(1n, 0n, Game.South{}), tray(0n, 1n, Game.East{}), tray(2n, 0n, Game.East{}), tray(0n, 0n, Game.West{}),
    tray(2n, 2n, Game.East{}), tray(1n, 2n, Game.North{}), tray(1n, 1n, Game.East{}), tray(2n, 1n, Game.South{})]

# The fewest steps for each block, from k on, with which the replay comes to its end.
def needs.go(tries: Nat, short: Bool, +k: Nat, +ps: +List<B.Tile>) -> Nat:
  match tries short:
    case 0n _:
      k
    case 1n+t False{}:
      k
    case 1n+t True{}:
      needs.go(t, B.short_of(B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, Nil{}), 1n+k, B.Net{B.hauls(ps), B.idle(ps), False{}})), 1n+k, ps)

def needs(+ps: +List<B.Tile>) -> Nat:
  needs.go(200n, True{}, 0n, ps)

def design(ts: +List<B.Tile>) -> B.Design:
  B.Design{B.Layout{3n, 3n, ts}, Nil{}, Nil{}, Nil{}}

# 1 if the print of a design has faulted at its start.
def faults(+d: B.Design) -> Nat:
  M.ones(R.stopped(B.init(B.job(d))))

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
    expect("ring of 4, steps needed for a block", 7n, needs(ring4()))
    expect("ring of 8 around one, steps needed for a block", 12n, needs(ring8()))
    expect("hardest 3x3, steps needed for a block", 35n, needs(hard3()))
    expect("ring of 4 faults", 0n, faults(design(ring4())))
    expect("ring of 8 around one faults", 0n, faults(design(ring8())))
    expect("hardest 3x3 faults", 0n, faults(design(hard3())))
    expect("two blocks on one tile fault", 1n, faults(design([tray(0n, 0n, Game.East{}), tray(0n, 0n, Game.West{})])))
