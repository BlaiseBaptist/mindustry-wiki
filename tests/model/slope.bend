import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Handover.bend as H
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/PortFacts.bend as F
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V
import ../../model/Slope.bend as S

# One phase conveyor is the coal inlet and the sand inlet, at a corner.
def double_port() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Phase{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 0n, Game.South{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

# The same on one side: the two outside feeders overlap, so the law refuses it.
def one_side() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Phase{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 0n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

# Eight smelters with power in 9 x 4, of which one gets anything.
def idle_lit() -> B.Design:
  B.Design{B.Layout{9n, 4n, [
      B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Node{}, 4n, 2n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{7n, 0n}, Game.Link{0n, 2n}, Game.Link{2n, 2n}, Game.Link{5n, 2n}, Game.Link{7n, 2n}]},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 0n, Game.South{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{0n, 1n, Game.West{}}],
    [Game.Link{4n, 2n}]}

# tests/fixtures/banks/tricks/k2-4x3.json: two smelters, 3 silicon a second.
def two_4x3() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{1n, 2n, Game.North{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

def ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

# ---- What the laws say of them ----

def double_legal() -> {L.legal(double_port(), ask()) == True{} : Bool}:
  {==}

def one_side_refused() -> {L.legal(one_side(), ask()) == False{} : Bool}:
  {==}

def idle_legal() -> {L.legal(idle_lit(), ask()) == True{} : Bool}:
  {==}

def idle_powered() -> {F.powered(idle_lit()) == 8n : Nat}:
  {==}

def idle_usable() -> {S.usable(idle_lit()) == 1n : Nat}:
  {==}

def idle_area() -> {F.area(idle_lit()) == 36n : Nat}:
  {==}

def double_usable() -> {S.usable(double_port()) == 1n : Nat}:
  {==}

def idle_certified() -> {H.certifies(B.init(B.job(idle_lit())), S.marks(idle_lit())) == True{} : Bool}:
  {==}

def double_certified() -> {H.certifies(B.init(B.job(double_port())), S.marks(double_port())) == True{} : Bool}:
  {==}

# A known print: both smelters count, and 12 tiles against a limit of 11.
def two_usable() -> {S.usable(two_4x3()) == 2n : Nat}:
  {==}

def two_area() -> {F.area(two_4x3()) == 12n : Nat}:
  {==}

def two_certified() -> {H.certifies(B.init(B.job(two_4x3())), S.marks(two_4x3())) == True{} : Bool}:
  {==}

# The limit for 1 to 14 usable smelters.
def limits() -> {[S.best_limit(1n), S.best_limit(2n), S.best_limit(3n), S.best_limit(4n), S.best_limit(5n), S.best_limit(6n), S.best_limit(7n), S.best_limit(8n), S.best_limit(9n), S.best_limit(10n), S.best_limit(11n), S.best_limit(12n), S.best_limit(13n), S.best_limit(14n)] == [7n, 11n, 15n, 19n, 24n, 28n, 33n, 37n, 41n, 46n, 50n, 55n, 59n, 65n] : +List<Nat>}:
  {==}

# The larger of it and Final.tight, for 1 to 10.
def top_limits() -> {[S.top_limit(1n), S.top_limit(2n), S.top_limit(3n), S.top_limit(4n), S.top_limit(5n), S.top_limit(6n), S.top_limit(7n), S.top_limit(8n), S.top_limit(9n), S.top_limit(10n)] == [8n, 12n, 15n, 19n, 24n, 28n, 33n, 37n, 41n, 46n] : +List<Nat>}:
  {==}

# ---- The limit by the rate ----

# 6, 7.5, 7.95 and 13.5 silicon a second for one copy.
def rate_limits() -> {[S.rate_limit(R.Rate{6n, 0n}), S.rate_limit(R.Rate{15n, 1n}), S.rate_limit(R.Rate{159n, 19n}), S.rate_limit(R.Rate{27n, 1n})] == [19n, 24n, 28n, 41n] : +List<Nat>}:
  {==}

# None is above a print known for that rate.
def below_prints() -> {[Nat.is_le(S.rate_limit(R.Rate{6n, 0n}), 24n), Nat.is_le(S.rate_limit(R.Rate{15n, 1n}), 28n), Nat.is_le(S.rate_limit(R.Rate{159n, 19n}), 32n), Nat.is_le(S.rate_limit(R.Rate{27n, 1n}), 50n)] == [True{}, True{}, True{}, True{}] : +List<Bool>}:
  {==}

# tricks/k3-9x2.json
def k3_9x2() -> B.Design:
  B.Design{B.Layout{9n, 4n, [
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 1n}, Game.Link{7n, 1n}]},
      B.Tile{B.Titanium{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 3n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 6n, 3n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{2n, 3n, Game.North{}},
     P.Outlet{6n, 3n, Game.North{}}],
    [Game.Link{3n, 2n}]}

# ---- Running ----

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

def show(+name: String, +d: B.Design, +rs: +List<R.Rate>, +t: M.Timing, +n: Nat) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(M.ones(L.offers(d, rs, ask()))) ++ (" " ++
    later(upto(n, V.fresh(B.Live, B.init(B.Job{L.supplied(d, rs), t, B.no_luck()}))), n)))))

def same_visits(n: Nat, +v: S.Visit) -> +List<S.Visit>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      Con{v, same_visits(p, v)}

def cell_of(c: Maybe<&2, B.Cell>) -> B.Cell:
  match c:
    case None{}:
      B.Still{}
    case Some{o}:
      o

# The items the unloader of k3-9x2 (part 5) moves in n updates, if it finds the plant as x is every time.
def pulls(x: B.Live, +n: Nat) -> Nat:
  match x:
    case B.Live{B.Plant{+parts, feeds}, B.State{+cells, order, levels, clock, warm, fault}}:
      S.pass_count(same_visits(n, S.Visit{B.Tick{False{}, False{}, False{}, True{}}, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}),
        None{}, 11, 60, parts, 5n, B.Lift{0, M.Silicon{}, S.near_of(cell_of(B.cell_at(cells, Some{5n})))})

def live_of(t: V.Tally<B.Live>) -> B.Live:
  match t:
    case V.Tally{a, b, c, s}:
      s

def pulled(+from: Nat) -> IO(Unit):
  IO.print("unloader of k3-9x2 as at tick " ++ (Nat.show(from) ++ (": moves in 3600 updates " ++
    Nat.show(pulls(live_of(upto(from, V.fresh(B.Live, B.init(B.job(k3_9x2()))))), 3600n)))))

# name, 1 if the law asks for this supply, silicon in 3600 ticks after 3600 to start (90 is full), fault
def main() -> IO(Unit):
  do IO<Unit>:
    show("idle_lit x1 Nominal", idle_lit(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("idle_lit x1 Float", idle_lit(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("idle_lit coal-max Nominal", idle_lit(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("idle_lit coal-max Float", idle_lit(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("idle_lit sand-max Nominal", idle_lit(), [R.Rate{3n, 1n}, R.Rate{11n, 0n}], M.Nominal{}, 3600n)
    show("idle_lit sand-max Float", idle_lit(), [R.Rate{3n, 1n}, R.Rate{11n, 0n}], M.Float{}, 3600n)
    show("idle_lit both-max Nominal", idle_lit(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], M.Nominal{}, 3600n)
    show("idle_lit both-max Float", idle_lit(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], M.Float{}, 3600n)
    show("double_port x1 Nominal", double_port(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("double_port x1 Float", double_port(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("double_port coal-max Nominal", double_port(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("double_port coal-max Float", double_port(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("double_port sand-max Nominal", double_port(), [R.Rate{3n, 1n}, R.Rate{11n, 0n}], M.Nominal{}, 3600n)
    show("double_port sand-max Float", double_port(), [R.Rate{3n, 1n}, R.Rate{11n, 0n}], M.Float{}, 3600n)
    show("double_port both-max Nominal", double_port(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], M.Nominal{}, 3600n)
    show("double_port both-max Float", double_port(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], M.Float{}, 3600n)
    pulled(60n)
    pulled(1200n)
    pulled(1234n)
    pulled(1277n)
