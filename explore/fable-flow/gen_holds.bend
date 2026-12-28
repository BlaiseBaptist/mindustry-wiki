import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

def fx() -> B.Design:
  B.Design{B.Layout{3n, 4n, [
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 1n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 3n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 2n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{0n, 3n, Game.North{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{2n, 1n, Game.East{}}],
    [Game.Link{2n, 2n}]}

def parcels(q: +List<B.Parcel>, +item: M.Item) -> Nat:
  match q:
    case Nil{}:
      0n
    case Con{B.Parcel{i, age}, rest}:
      Nat.add(M.ones(M.same_item(i, item)), parcels(rest, item))

# How many of an item a building holds.
def holds(c: B.Cell, +item: M.Item) -> Nat:
  match c:
    case B.Belt{load, low, nap}:
      B.belt_count(load, item)
    case B.Smelt{coal, sand, made, progress, turn}:
      B.pick3(item, sand, coal, made)
    case B.Held{held, from, gate, age, sand, coal, silicon}:
      B.held_count(held, item)
    case B.Lanes{seen, e, n, w, s}:
      Nat.add(parcels(e, item), Nat.add(parcels(n, item), Nat.add(parcels(w, item), parcels(s, item))))
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      Nat.add(B.pick3(item, sand, coal, silicon), parcels(buffer, item))
    case o:
      0n

def row(cs: +List<B.Cell>) -> String:
  match cs:
    case Nil{}:
      ""
    case Con{+c, rest}:
      " " ++ Nat.show(holds(c, M.Sand{})) ++ "." ++ Nat.show(holds(c, M.Coal{})) ++ "." ++
        Nat.show(holds(c, M.Silicon{})) ++ row(rest)

def cells_of(x: V.Tally<B.Live>) -> +List<B.Cell>:
  match x:
    case V.Tally{a, b, c, B.Live{m, B.State{cells, order, levels, clock, warm, fault}}}:
      cells

def loop(n: Nat, +t: Nat, +x: V.Tally<B.Live>) -> IO(Unit):
  match n:
    case 0n:
      IO.print(Nat.show(t) ++ row(cells_of(x)))
    case 1n+p:
      do IO<Unit>:
        IO.print(Nat.show(t) ++ row(cells_of(x)))
        loop(p, 1n+t, V.count(~B.Live, ~B.beat, 1n, x))

def main() -> IO(Unit):
  loop(2400n, 0n, V.fresh(B.Live, B.init(B.Job{fx(), M.Float{}, B.Luck{[B.Row{[2n, 3n, 0n, 1n, 0n]}, B.Row{[1n, 0n, 0n]}, B.Row{[1n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[1n, 0n]}, B.Row{[0n]}, B.Row{[0n]}, B.Row{[0n]}], []}})))

