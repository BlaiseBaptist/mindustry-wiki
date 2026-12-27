import Base
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V
import ../../model/Repeat.bend as Rep

# Checked by --verdict: the facts at the top. Running this file compiles main,
# which runs the designs and exits with an error if any count is off.

def tile(b: G.Block, x: Nat, y: Nat, links: +List<G.Link>) -> G.Tile:
  G.Tile{b, x, y, G.East{}, links}

# The trial's 4x2 print: coal at (0,0), sand at (0,1), silicon out at (3,0).
def print4x2() -> +List<G.Tile>:
  [tile(G.Smelter{}, 1n, 0n, []), tile(G.Conveyor{}, 0n, 0n, []), tile(G.Conveyor{}, 0n, 1n, []),
    tile(G.Conveyor{}, 3n, 0n, []), tile(G.Node{}, 3n, 1n, [G.Link{1n, 0n}])]

def half() -> R.Rate:
  R.Rate{3n, 1n}

# w/2 silicon, c/2 coal and s/2 sand per second.
def ask(w: Nat, c: Nat, s: Nat) -> R.Request:
  R.Request{R.Rate{w, 1n}, R.Rate{c, 1n}, R.Rate{s, 1n}}

def old() -> P.Design:
  P.old_design(G.Layout{4n, 2n, print4x2()}, ask(3n, 3n, 6n))

# The same print with sand fed from the north side of its belt.
def side() -> P.Design:
  P.Design{G.Layout{4n, 2n, print4x2()},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, half()}, P.Inlet{0n, 1n, G.South{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, G.East{}}], [G.Link{3n, 1n}]}

# Sand fed head-on into the front of a west-facing belt: refused.
def head_on() -> P.Design:
  P.Design{G.Layout{4n, 2n, [tile(G.Smelter{}, 1n, 0n, []), tile(G.Conveyor{}, 0n, 0n, []),
      G.Tile{G.Conveyor{}, 0n, 1n, G.West{}, []}, tile(G.Conveyor{}, 3n, 0n, []),
      tile(G.Node{}, 3n, 1n, [G.Link{1n, 0n}])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, half()}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, G.East{}}], [G.Link{3n, 1n}]}

# Two 4x2 rows stacked. Node at (3,1) touches the lower smelter; the upper
# one is reached by a link (one node) or by a second node at (3,3).
def rows(top: +List<G.Tile>) -> +List<G.Tile>:
  List.append(&2, G.Tile, [tile(G.Smelter{}, 1n, 0n, []), tile(G.Conveyor{}, 0n, 0n, []),
    tile(G.Conveyor{}, 0n, 1n, []), tile(G.Conveyor{}, 3n, 0n, []),
    tile(G.Smelter{}, 1n, 2n, []), tile(G.Conveyor{}, 0n, 2n, []),
    tile(G.Conveyor{}, 0n, 3n, []), tile(G.Conveyor{}, 3n, 2n, [])], top)

def stacked(top: +List<G.Tile>) -> P.Design:
  P.Design{G.Layout{4n, 4n, rows(top)},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, half()}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, R.Rate{3n, 0n}},
      P.Inlet{0n, 2n, G.East{}, M.Coal{}, half()}, P.Inlet{0n, 3n, G.East{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, G.East{}}, P.Outlet{3n, 2n, G.East{}}], [G.Link{3n, 1n}]}

def one_node() -> P.Design:
  stacked([tile(G.Node{}, 3n, 1n, [G.Link{1n, 2n}])])

def two_nodes() -> P.Design:
  stacked([tile(G.Node{}, 3n, 1n, [G.Link{3n, 3n}]), tile(G.Node{}, 3n, 3n, [G.Link{3n, 1n}])])

# The second node lists nothing: its list replaces the link, so it stays dark.
def two_unlinked() -> P.Design:
  stacked([tile(G.Node{}, 3n, 1n, []), tile(G.Node{}, 3n, 3n, [])])

# Coal straight through to an outlet: a wrong item leaves, a fault.
def leak() -> P.Design:
  P.Design{G.Layout{2n, 1n, [tile(G.Conveyor{}, 0n, 0n, []), tile(G.Conveyor{}, 1n, 0n, [])]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, half()}], [P.Outlet{1n, 0n, G.East{}}], Nil{}}

# The 4x2 print with k extra nodes in rows above it, each linked both ways with
# the node at (3,1). With the smelter that node lists k+1 links: the grid
# attaches while that is at most 9 and nothing is powered at 10.
def spots(k: Nat, +i: Nat) -> +List<G.Link>:
  match k:
    case 0n:
      Nil{}
    case 1n+p:
      G.Link{Nat.mod(i, 4n), 2n+Nat.div(i, 4n)} <> spots(p, 1n+i)

def extras(ls: +List<G.Link>) -> +List<G.Tile>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{G.Link{x, y}, rest}:
      tile(G.Node{}, x, y, [G.Link{3n, 1n}]) <> extras(rest)

def crowded(+k: Nat) -> P.Design:
  P.Design{G.Layout{4n, 5n, List.append(&2, G.Tile, [tile(G.Smelter{}, 1n, 0n, []),
      tile(G.Conveyor{}, 0n, 0n, []), tile(G.Conveyor{}, 0n, 1n, []), tile(G.Conveyor{}, 3n, 0n, []),
      tile(G.Node{}, 3n, 1n, G.Link{1n, 0n} <> spots(k, 0n))], extras(spots(k, 0n)))},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, half()}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, G.East{}}], [G.Link{3n, 1n}]}

def crowded_legal() -> {P.legal(crowded(8n), ask(3n, 3n, 6n)) == True{} : Bool}:
  {==}

def overfull_illegal() -> {P.legal(crowded(9n), ask(3n, 3n, 6n)) == False{} : Bool}:
  {==}

# Kernel-checked: the old print compiles to the machine the old model builds.
def old_legal() -> {P.legal(old(), ask(3n, 3n, 6n)) == True{} : Bool}:
  {==}

def side_legal() -> {P.legal(side(), ask(3n, 3n, 6n)) == True{} : Bool}:
  {==}

def head_on_illegal() -> {P.legal(head_on(), ask(3n, 3n, 6n)) == False{} : Bool}:
  {==}

def leak_illegal() -> {P.legal(leak(), ask(3n, 3n, 6n)) == False{} : Bool}:
  {==}

def stacked_legal() -> {P.legal(two_nodes(), ask(6n, 6n, 12n)) == True{} : Bool}:
  {==}

def count(n: Nat, t: V.Tally<P.Live>) -> V.Tally<P.Live>:
  V.count(~P.Live, ~P.beat, n, t)

def made(n: Nat, d: P.Design) -> Nat:
  V.silicon_of(P.Live, count(n, V.fresh(P.Live, P.init(P.job(d)))))

def faulted(n: Nat, x: P.Live) -> Nat:
  match n:
    case 0n:
      match x:
        case P.Live{m, P.State{c, o, l, k, f}}:
          M.ones(f)
    case 1n+p:
      faulted(p, P.step(x))

def answer(+q: R.Request, +d: P.Design, +n: Nat) -> Nat:
  M.ones(V.verdict(P.runs(q, d, n), P.decide(q, d, n)))

def start_of(-j: P.Job, c: Rep.cycle(~P.Live, ~P.step, P.init(j))) -> Nat:
  (i, p, pos, e) = c
  i

def length_of(-j: P.Job, c: Rep.cycle(~P.Live, ~P.step, P.init(j))) -> Nat:
  (i, p, pos, e) = c
  p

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
    expect("old print, silicon in 2400 ticks", 57n, made(2400n, old()))
    expect("old print, first repeated tick", 108n, start_of(P.job(old()), P.repeat(P.job(old()))))
    expect("old print, period", 40n, length_of(P.job(old()), P.repeat(P.job(old()))))
    expect("old print runs 1.5/s", 1n, answer(ask(3n, 3n, 6n), old(), 1n))
    expect("old print runs 2/s", 0n, answer(ask(4n, 3n, 6n), old(), 1n))
    expect("old print, 2 copies run 3/s", 1n, answer(ask(6n, 6n, 12n), old(), 2n))
    expect("sand from the north runs 1.5/s", 1n, answer(ask(3n, 3n, 6n), side(), 1n))
    expect("head-on sand runs 1.5/s", 0n, answer(ask(3n, 3n, 6n), head_on(), 1n))
    expect("4x4, one node, runs 3/s", 1n, answer(ask(6n, 6n, 12n), one_node(), 1n))
    expect("4x4, two linked nodes, runs 3/s", 1n, answer(ask(6n, 6n, 12n), two_nodes(), 1n))
    expect("4x4, two unlinked nodes, legal", 1n, M.ones(P.legal(two_unlinked(), ask(6n, 6n, 12n))))
    expect("4x4, two unlinked nodes, silicon in 2400 ticks", 57n, made(2400n, two_unlinked()))
    expect("4x4, two unlinked nodes, runs 3/s", 0n, answer(ask(6n, 6n, 12n), two_unlinked(), 1n))
    expect("9 links and the grid runs 1.5/s", 1n, answer(ask(3n, 3n, 6n), crowded(8n), 1n))
    expect("10 links and the grid runs 1.5/s", 0n, answer(ask(3n, 3n, 6n), crowded(9n), 1n))
    expect("leak faults by tick 100", 1n, faulted(100n, P.init(P.job(leak()))))
    expect("leak runs", 0n, answer(ask(3n, 3n, 6n), leak(), 1n))
