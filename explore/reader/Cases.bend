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


# k2-2x6-85 of the search: sim2 runs it at 3 and 6 a second, here silicon on the coal inlet belt is a fault.
def surplus(c: R.Rate, s: R.Rate) -> B.Design:
  B.Design{B.Layout{2n, 6n, [at(B.Smelter{}, 0n, 0n, Game.East{}), at(B.Smelter{}, 0n, 4n, Game.East{}),
      at(B.Sorter{}, 0n, 2n, Game.East{}), at(B.Titanium{}, 1n, 2n, Game.West{}), set(B.Inverted{}, 0n, 3n, M.Silicon{}),
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{1n, 2n, Game.East{}, M.Coal{}, c}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, s}],
    [P.Outlet{0n, 3n, Game.West{}}], [Game.Link{1n, 3n}]}

# One smelter with two coal inlets.
def two_coal() -> B.Design:
  B.Design{B.Layout{4n, 3n, [at(B.Smelter{}, 1n, 0n, Game.East{}), at(B.Conveyor{}, 0n, 0n, Game.East{}),
      at(B.Conveyor{}, 0n, 1n, Game.East{}), at(B.Conveyor{}, 3n, 1n, Game.West{}), at(B.Conveyor{}, 3n, 0n, Game.East{}),
      at(B.Node{}, 1n, 2n, Game.East{})]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, halves(2n)}, P.Inlet{0n, 1n, Game.West{}, M.Coal{}, halves(1n)},
     P.Inlet{3n, 1n, Game.East{}, M.Sand{}, halves(6n)}],
    [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{1n, 2n}]}

# The 4x2 with block b as the coal inlet; the header and the tiles besides are free.
def with_inlet(b: B.Block, w: Nat, h: Nat, more: +List<B.Tile>) -> B.Design:
  B.Design{B.Layout{w, h, List.append(&2, B.Tile, [at(B.Smelter{}, 1n, 0n, Game.East{}), at(b, 0n, 0n, Game.East{}),
      at(B.Conveyor{}, 0n, 1n, Game.East{}), at(B.Conveyor{}, 3n, 0n, Game.East{}), at(B.Node{}, 3n, 1n, Game.East{})], more)},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, halves(3n)}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, halves(6n)}],
    [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}]}

# Coal goes over a phase conveyor pair. links: what the node links.
def phases(links: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{5n, 2n, [at(B.Smelter{}, 2n, 0n, Game.East{}),
      B.Tile{B.Phase{}, 0n, 0n, Game.East{}, None{}, Some{Game.Link{1n, 0n}}, Nil{}}, at(B.Phase{}, 1n, 0n, Game.East{}),
      at(B.Conveyor{}, 4n, 1n, Game.West{}), at(B.Conveyor{}, 4n, 0n, Game.East{}),
      B.Tile{B.Node{}, 1n, 1n, Game.East{}, None{}, None{}, links}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, halves(3n)}, P.Inlet{4n, 1n, Game.East{}, M.Sand{}, halves(6n)}],
    [P.Outlet{4n, 0n, Game.East{}}], [Game.Link{1n, 1n}]}

# How many inlets B.minimal allows, tried up to 9.
def most(n: Nat, +b: R.Rate) -> Nat:
  match n:
    case 0n:
      0n
    case 1n++p:
      Nat.add(M.ones(B.minimal(1n+p, b)), most(p, b))

def dry_rate(yes: Bool, r: R.Rate) -> R.Rate:
  match yes r:
    case True{} R.Rate{n, p}:
      R.Rate{0n, p}
    case False{} s:
      s

# The same inlets with one item's rate at 0.
def dry(ins: +List<P.Inlet>, +item: M.Item) -> +List<P.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, +i, +r}, rest}:
      P.Inlet{x, y, from, i, dry_rate(M.same_item(i, item), r)} <> dry(rest, item)

def without_item(d: B.Design, +item: M.Item) -> B.Design:
  match d:
    case B.Design{l, ins, outs, grid}:
      B.Design{l, dry(ins, item), outs, grid}

def live_of(x: V.Tally<B.Live>) -> B.Live:
  match x:
    case V.Tally{a, b, c, s}:
      s

def switch(x: B.Live, y: B.Live) -> B.Live:
  match x y:
    case B.Live{m, s} B.Live{k, z}:
      B.Live{m, z}

# n ticks without the item, then 3000 more to settle, then count 2400.
def late(+name: String, +d: B.Design, +item: M.Item, +n: Nat) -> IO(Unit):
  +a = live_of(count(n, V.fresh(B.Live, B.init(B.Job{without_item(d, item), M.Float{}, B.no_luck()}))))
  +b = live_of(count(3000n, V.fresh(B.Live, switch(B.init(B.Job{d, M.Float{}, B.no_luck()}), a))))
  IO.print("late " ++ name ++ ": then 2400 ticks: " ++ told(count(2400n, V.fresh(B.Live, b))))

def main() -> IO(Unit):
  do IO<Unit>:
    show("silicon on an inlet belt, exact", surplus(halves(6n), halves(12n)), ask(6n, 6n, 12n), M.Float{}, 9600n)
    show("silicon on an inlet belt, 5 percent more", surplus(R.Rate{63n, 19n}, R.Rate{63n, 9n}), ask(6n, 8n, 14n), M.Float{}, 9600n)
    show("two coal inlets, budget 1.5 coal", two_coal(), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("two coal inlets, budget 31 coal", two_coal(), ask(3n, 62n, 6n), M.Float{}, 4800n)
    show("coal inlet is a bridge end", with_inlet(B.Bridge{}, 4n, 2n, Nil{}), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("coal inlet is a phase end, 1.5/s", with_inlet(B.Phase{}, 4n, 2n, Nil{}), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("header says 1x1", with_inlet(B.Conveyor{}, 1n, 1n, Nil{}), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("one more smelter without power", with_inlet(B.Conveyor{}, 4n, 4n, [at(B.Smelter{}, 0n, 2n, Game.East{})]),
      ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("phase pair, sender not linked to the node", phases(Nil{}), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("phase pair, sender linked", phases([Game.Link{0n, 0n}]), ask(3n, 3n, 6n), M.Float{}, 4800n)
    show("nothing wanted, budgets 1.5 and 3", with_inlet(B.Conveyor{}, 4n, 2n, Nil{}), ask(0n, 3n, 6n), M.Float{}, 0n)
    show("nothing wanted, no budget", with_inlet(B.Conveyor{}, 4n, 2n, Nil{}), ask(0n, 0n, 0n), M.Float{}, 0n)
    IO.print("inlets allowed, coal: k=10 " ++ Nat.show(most(9n, halves(30n))) ++ ", 11 " ++ Nat.show(most(9n, halves(33n))) ++
      ", 20 " ++ Nat.show(most(9n, halves(60n))) ++ ", 21 " ++ Nat.show(most(9n, halves(63n))))
    IO.print("inlets allowed, sand: k=10 " ++ Nat.show(most(9n, halves(60n))) ++ ", 11 " ++ Nat.show(most(9n, halves(66n))) ++
      ", 20 " ++ Nat.show(most(9n, halves(120n))) ++ ", 21 " ++ Nat.show(most(9n, halves(126n))))
