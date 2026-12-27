import Base
import ../../model/Floor.bend as F
import ../../model/Game.bend as G
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# The 7x2 print with two smelters: its area is the counting floor for two.
# tests/fixtures/banks/pair-7x2.json is the same print, for the real game.
#   D S S N S S D
#   C S S O S S C
def tile(b: G.Block, x: Nat, y: Nat, r: G.Rot) -> G.Tile:
  G.Tile{b, x, y, r, []}

def pair() -> P.Design:
  P.Design{G.Layout{7n, 2n, [tile(G.Smelter{}, 1n, 0n, G.East{}), tile(G.Smelter{}, 4n, 0n, G.East{}),
      tile(G.Conveyor{}, 0n, 0n, G.East{}), tile(G.Conveyor{}, 0n, 1n, G.East{}),
      tile(G.Conveyor{}, 6n, 0n, G.West{}), tile(G.Conveyor{}, 6n, 1n, G.West{}),
      tile(G.Conveyor{}, 3n, 0n, G.South{}), tile(G.Node{}, 3n, 1n, G.East{})]},
    [P.Inlet{0n, 0n, G.East{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 1n, G.East{}, M.Sand{}, R.Rate{3n, 0n}},
      P.Inlet{6n, 0n, G.West{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{6n, 1n, G.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, G.South{}}], [G.Link{3n, 1n}]}

# w/2 silicon, c/2 coal and s/2 sand per second.
def ask(w: Nat, c: Nat, s: Nat) -> R.Request:
  R.Request{R.Rate{w, 1n}, R.Rate{c, 1n}, R.Rate{s, 1n}}

def pair_legal() -> {P.legal(pair(), ask(6n, 6n, 12n)) == True{} : Bool}:
  {==}

def pair_area() -> {F.floor(2n) == Nat.mul(7n, 2n) : Nat}:
  {==}

def answer(+q: R.Request, +n: Nat) -> Nat:
  M.ones(V.verdict(P.runs(q, pair(), n), P.decide(q, pair(), n)))

def expect.if(ok: Bool, +name: String, +got: Nat) -> IO(Unit):
  match ok:
    case True{}:
      IO.print(name ++ ": " ++ Nat.show(got))
    case False{}:
      IO.die(Unit, 1, name ++ ": got " ++ Nat.show(got))

def expect(+name: String, +want: Nat, +got: Nat) -> IO(Unit):
  expect.if(Nat.is_eq(want, got), name, got)

def main() -> IO(Unit):
  do IO<Unit>:
    expect("7x2 runs 3/s", 1n, answer(ask(6n, 6n, 12n), 1n))
    expect("7x2 runs 3.5/s", 0n, answer(ask(7n, 6n, 12n), 1n))
    expect("two 7x2 run 6/s", 1n, answer(ask(12n, 12n, 24n), 2n))
