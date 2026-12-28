import Base
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Blocks.bend as B
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

def fx() -> B.Site:
  B.Site{[
      B.Tile{B.Unloader{}, 8n, 5n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Node{}, 5n, 8n, Game.East{}, None{}, None{}, [Game.Link{5n, 8n}, Game.Link{3n, 4n}, Game.Link{7n, 7n}, Game.Link{3n, 6n}]},
      B.Tile{B.Unloader{}, 5n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 8n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 3n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 7n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 7n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 6n, Game.North{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 4n, Game.West{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 7n, 5n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 6n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 8n, Game.West{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Titanium{}, 7n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 8n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 9n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 9n, 8n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 4n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 8n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 10n, 4n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Void{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Void{}, 10n, 8n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Void{}, 4n, 1n, Game.East{}, None{}, None{}, []}],
    [B.Feed{Some{22n}, Game.East{}, 27n, M.Sand{}, R.Rate{1n, 39n}},
     B.Feed{Some{23n}, Game.West{}, 28n, M.Coal{}, R.Rate{9n, 99n}}],
    [1n], Nil{}}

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
  loop(1500n, 0n, V.fresh(B.Live, B.Live{B.plant_of(fx(), M.Nominal{}, B.Luck{[B.Row{[0n, 0n]}, B.Row{[0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n]}, B.Row{[0n]}, B.Row{[0n, 0n]}, B.Row{[0n]}, B.Row{[0n, 0n]}], Nil{}}),
    B.start(fx(), B.Luck{[B.Row{[0n, 0n]}, B.Row{[0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n, 0n]}, B.Row{[0n, 0n, 0n]}, B.Row{[0n]}, B.Row{[0n]}, B.Row{[0n, 0n]}, B.Row{[0n]}, B.Row{[0n, 0n]}], Nil{}}, False{})}))
