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



# Two k5-7x4 prints, one mirrored, as one print for k = 10: two inlets of each item.
def joined() -> B.Design:
  B.Design{B.Layout{14n, 4n, [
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
      B.Tile{B.Overflow{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 13n, 0n, Game.East{}, None{}, None{}, [Game.Link{7n, 0n}, Game.Link{9n, 1n}, Game.Link{12n, 2n}, Game.Link{7n, 2n}]},
      B.Tile{B.Smelter{}, 11n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 10n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 9n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 13n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 12n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 11n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 11n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 10n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, halves(15n)},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, halves(30n)},
     P.Inlet{9n, 3n, Game.North{}, M.Coal{}, halves(15n)},
     P.Inlet{11n, 3n, Game.North{}, M.Sand{}, halves(30n)}],
    [P.Outlet{4n, 0n, Game.South{}}, P.Outlet{0n, 1n, Game.West{}}, P.Outlet{3n, 3n, Game.North{}}, P.Outlet{9n, 0n, Game.South{}}, P.Outlet{13n, 1n, Game.East{}}, P.Outlet{10n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}, Game.Link{13n, 0n}]}

# k1-2x4-145 of the search: runs for ever at 1.5 and 3 a second, jams at 5 percent more.
def tight(c: R.Rate, s: R.Rate) -> B.Design:
  B.Design{B.Layout{2n, 4n, [at(B.Smelter{}, 0n, 1n, Game.East{}), set(B.Inverted{}, 0n, 0n, M.Coal{}),
      at(B.Router{}, 1n, 0n, Game.East{}), at(B.Conveyor{}, 0n, 3n, Game.East{}), at(B.Node{}, 1n, 3n, Game.East{})]},
    [P.Inlet{1n, 0n, Game.South{}, M.Coal{}, c}, P.Inlet{0n, 0n, Game.South{}, M.Sand{}, s}],
    [P.Outlet{0n, 0n, Game.West{}}], [Game.Link{1n, 3n}]}

def main() -> IO(Unit):
  do IO<Unit>:
    show("joined 14x4, budgets 15 and 30", joined(), ask(30n, 30n, 60n), M.Float{}, 2400n)
    show("joined 14x4, budgets 31 and 31", joined(), ask(30n, 62n, 62n), M.Nominal{}, 2400n)
    show("joined 14x4, budgets 31 and 31, twice as long", joined(), ask(30n, 62n, 62n), M.Nominal{}, 4800n)
    show("joined 14x4 under Float", joined(), ask(30n, 62n, 62n), M.Float{}, 4800n)
    show("P11 print at 1.5 and 3", tight(halves(3n), halves(6n)), ask(3n, 3n, 6n), M.Float{}, 9600n)
    show("P11 print at 5 percent more", tight(R.Rate{63n, 39n}, R.Rate{63n, 19n}), ask(3n, 4n, 7n), M.Float{}, 9600n)
