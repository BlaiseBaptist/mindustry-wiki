import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# Designs for the review of model/Law.bend. main prints B.legal (1 yes, 0 no)
# and what a run delivers; nothing here is a proof.

def at(b: B.Block, x: Nat, y: Nat, rot: Game.Rot) -> B.Tile:
  B.Tile{b, x, y, rot, None{}, None{}, Nil{}}

def set(b: B.Block, x: Nat, y: Nat, i: M.Item) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, Some{i}, None{}, Nil{}}

def halves(n: Nat) -> R.Rate:
  R.Rate{n, 1n}

# rates in halves: silicon, coal, sand
def ask(w: Nat, c: Nat, s: Nat) -> R.Request:
  R.Request{halves(w), halves(c), halves(s)}

# One sorter(coal) on the corner takes coal from the west and sand from the south.
def both() -> B.Design:
  B.Design{B.Layout{4n, 2n, [at(B.Smelter{}, 1n, 0n, Game.East{}), set(B.Sorter{}, 0n, 0n, M.Coal{}),
      at(B.Conveyor{}, 3n, 0n, Game.East{}), at(B.Node{}, 3n, 1n, Game.East{})]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, halves(3n)}, P.Inlet{0n, 0n, Game.South{}, M.Sand{}, halves(6n)}],
    [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}]}

# One sorter(coal) is the coal inlet (from the west) and the outlet (south).
def inout() -> B.Design:
  B.Design{B.Layout{4n, 2n, [at(B.Smelter{}, 1n, 0n, Game.East{}), set(B.Sorter{}, 0n, 0n, M.Coal{}),
      at(B.Conveyor{}, 3n, 0n, Game.West{}), at(B.Node{}, 3n, 1n, Game.East{})]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, halves(3n)}, P.Inlet{3n, 0n, Game.East{}, M.Sand{}, halves(6n)}],
    [P.Outlet{0n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def count(n: Nat, t: V.Tally<B.Live>) -> V.Tally<B.Live>:
  V.count(~B.Live, ~B.beat, n, t)

def fault_of(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def told(x: V.Tally<B.Live>) -> String:
  match x:
    case V.Tally{a, b, c, s}:
      Nat.show(a) ++ " silicon, " ++ Nat.show(b) ++ " coal, " ++ Nat.show(c) ++ " sand, fault " ++
        Nat.show(M.ones(fault_of(s)))

def show(+name: String, +d: B.Design, +q: R.Request, +t: M.Timing, +n: Nat) -> IO(Unit):
  IO.print(name ++ ": legal " ++ Nat.show(M.ones(B.legal(d, q))) ++ "; " ++ Nat.show(n) ++ " ticks: " ++
    told(count(n, V.fresh(B.Live, B.init(B.Job{d, t, B.no_luck()})))))

def main() -> IO(Unit):
  do IO<Unit>:
    show("coal and sand in one block, Nominal", both(), ask(3n, 3n, 6n), M.Nominal{}, 4800n)
    show("coal and sand in one block, Float", both(), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("coal in and silicon out in one block, Nominal", inout(), ask(3n, 3n, 6n), M.Nominal{}, 4800n)
    show("coal in and silicon out in one block, Float", inout(), ask(3n, 3n, 6n), M.Float{}, 4800n)
