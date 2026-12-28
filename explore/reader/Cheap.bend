import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V
import ../../tests/model/blocks.bend as T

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


# k2-cost126.json at coal and sand rates of 3x and 6x.
def cheap(c: R.Rate, s: R.Rate) -> B.Design:
  B.Design{B.Layout{3n, 4n, [at(B.Smelter{}, 0n, 0n, Game.East{}), at(B.Smelter{}, 1n, 2n, Game.East{}),
      at(B.Conveyor{}, 2n, 0n, Game.North{}), at(B.Overflow{}, 2n, 1n, Game.East{}), at(B.Conveyor{}, 0n, 2n, Game.West{}),
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, c}, P.Inlet{2n, 1n, Game.East{}, M.Sand{}, s}],
    [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def main() -> IO(Unit):
  do IO<Unit>:
    show("cost 126, supply x1", cheap(halves(6n), halves(12n)), ask(6n, 8n, 16n), M.Float{}, 9600n)
    show("cost 126, supply x1.02", cheap(R.Rate{153n, 49n}, R.Rate{153n, 24n}), ask(6n, 8n, 16n), M.Float{}, 24000n)
    show("cost 126, supply x1.2, Float", cheap(R.Rate{18n, 4n}, R.Rate{36n, 4n}), ask(6n, 8n, 16n), M.Float{}, 9600n)
    show("cost 126, supply x1.2, Nominal", cheap(R.Rate{18n, 4n}, R.Rate{36n, 4n}), ask(6n, 8n, 16n), M.Nominal{}, 9600n)
