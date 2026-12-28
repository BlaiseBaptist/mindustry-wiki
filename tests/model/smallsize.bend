import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/PortFacts.bend as PF
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# Six smelters in 8 x 4 = 32 tiles for 7.95 silicon a second, more than five
# smelters make. The kernel checks that the print is legal and its size; main
# runs it in the tick model (a test, not a proof).
def k6_8x4() -> B.Design:
  B.Design{B.Layout{8n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{0n, 2n}]}]},
    [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, R.Rate{159n, 19n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{159n, 9n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{7n, 0n, Game.East{}}],
    [Game.Link{5n, 3n}]}

def k6_8x4_ask() -> R.Request:
  R.Request{R.Rate{159n, 19n}, R.Rate{159n, 19n}, R.Rate{159n, 9n}}

def k6_8x4_legal() -> {L.legal(k6_8x4(), k6_8x4_ask()) == True{} : Bool}:
  {==}

def k6_8x4_area() -> {PF.area(k6_8x4()) == 32n : Nat}:
  {==}

def k6_8x4_powered() -> {PF.powered(k6_8x4()) == 6n : Nat}:
  {==}

# The law asks for a full supply too.
def k6_8x4_rich() -> {L.offers(k6_8x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], k6_8x4_ask()) == True{} : Bool}:
  {==}

# The same place for each smelter, other blocks at four places: 8 silicon a second.
def k6_8x4_eight() -> B.Design:
  B.Design{B.Layout{8n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 1n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{0n, 2n}]}]},
    [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, R.Rate{8n, 0n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{16n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{7n, 1n, Game.East{}}],
    [Game.Link{5n, 3n}]}

def k6_8x4_eight_ask() -> R.Request:
  R.Request{R.Rate{8n, 0n}, R.Rate{8n, 0n}, R.Rate{16n, 0n}}

def k6_8x4_eight_legal() -> {L.legal(k6_8x4_eight(), k6_8x4_eight_ask()) == True{} : Bool}:
  {==}

def k6_8x4_eight_area() -> {PF.area(k6_8x4_eight()) == 32n : Nat}:
  {==}

def k6_8x4_eight_powered() -> {PF.powered(k6_8x4_eight()) == 6n : Nat}:
  {==}

def upto(n: Nat, t: V.Tally<B.Live>) -> V.Tally<B.Live>:
  V.count(~B.Live, ~B.beat, n, t)

def fault_of(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def silicon_of(t: V.Tally<B.Live>) -> Nat:
  match t:
    case V.Tally{a, b, c, s}:
      a

def told(+before: Nat, x: V.Tally<B.Live>) -> String:
  match x:
    case V.Tally{+a, b, c, s}:
      Nat.show(Nat.sub(a, before)) ++ (" " ++ Nat.show(M.ones(fault_of(s))))

def later(+t: V.Tally<B.Live>, +n: Nat) -> String:
  told(silicon_of(t), upto(n, t))

# name, supply, 1 if the law asks for this supply, silicon in n ticks after as many to start, fault
def show(+name: String, +d: B.Design, +rs: +List<R.Rate>, +q: R.Request, +t: M.Timing, +n: Nat) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(M.ones(L.offers(d, rs, q))) ++ (" " ++
    later(upto(n, V.fresh(B.Live, B.init(B.Job{L.supplied(d, rs), t, B.no_luck()}))), n)))))

def main() -> IO(Unit):
  do IO<Unit>:
    show("exact Nominal want 4770", k6_8x4(), [R.Rate{159n, 19n}, R.Rate{159n, 9n}], k6_8x4_ask(), M.Nominal{}, 36000n)
    show("exact Float want 4770", k6_8x4(), [R.Rate{159n, 19n}, R.Rate{159n, 9n}], k6_8x4_ask(), M.Float{}, 36000n)
    show("full Nominal want 4770", k6_8x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], k6_8x4_ask(), M.Nominal{}, 36000n)
    show("full Float want 4770", k6_8x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], k6_8x4_ask(), M.Float{}, 36000n)
    show("eight, exact Nominal want 4800", k6_8x4_eight(), [R.Rate{8n, 0n}, R.Rate{16n, 0n}], k6_8x4_eight_ask(), M.Nominal{}, 36000n)
    show("eight, exact Float want 4800", k6_8x4_eight(), [R.Rate{8n, 0n}, R.Rate{16n, 0n}], k6_8x4_eight_ask(), M.Float{}, 36000n)
    show("eight, full Nominal want 4800", k6_8x4_eight(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], k6_8x4_eight_ask(), M.Nominal{}, 36000n)
    show("eight, full Float want 4800", k6_8x4_eight(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], k6_8x4_eight_ask(), M.Float{}, 36000n)
