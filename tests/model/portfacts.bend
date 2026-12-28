import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/PortFacts.bend as F
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# Three prints of 4 x 2 with one smelter: every port on a block of its own, one
# sorter that takes both coal and sand, one sorter that takes coal and gives
# silicon. The law takes all three. main runs the last two: a test, not a proof.

def apart_4x2() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

# The sorter is set to coal: coal from the west goes straight on into the
# smelter, sand from the south turns into it.
def two_inlets() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 0n, Game.South{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

# Coal from the west goes straight on, silicon from the smelter turns south.
def in_and_out() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{3n, 0n, Game.East{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{0n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

def ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

# ---- What the laws say of them ----

def apart_legal() -> {L.legal(apart_4x2(), ask()) == True{} : Bool}:
  {==}

def two_inlets_legal() -> {L.legal(two_inlets(), ask()) == True{} : Bool}:
  {==}

def in_and_out_legal() -> {L.legal(in_and_out(), ask()) == True{} : Bool}:
  {==}

def apart_differ() -> {F.ports_differ(apart_4x2()) == True{} : Bool}:
  {==}

def two_inlets_share() -> {F.ports_differ(two_inlets()) == False{} : Bool}:
  {==}

def in_and_out_share() -> {F.ports_differ(in_and_out()) == False{} : Bool}:
  {==}

def apart_held() -> {F.held(apart_4x2()) == 3n : Nat}:
  {==}

def two_inlets_held() -> {F.held(two_inlets()) == 2n : Nat}:
  {==}

def in_and_out_held() -> {F.held(in_and_out()) == 2n : Nat}:
  {==}

def one_powered() -> {F.powered(two_inlets()) == 1n : Nat}:
  {==}

def area_eight() -> {F.area(two_inlets()) == 8n : Nat}:
  {==}

# The laws at these prints, from Blocks.legal alone: 7 tiles and 8.
def shared_floor() -> F.Laws(two_inlets()):
  F.laws(two_inlets(), ask(), {==}, {==})

def apart_floor() -> F.Yes(Nat.is_le(F.floor(1n, 3n), F.area(apart_4x2()))):
  F.third_law(apart_4x2(), F.laws(apart_4x2(), ask(), {==}, {==}), {==})

# 4 m + p + ceil((m + 1) / 14) at a few sizes.
def floor_1() -> {F.floor(1n, 3n) == 8n : Nat}:
  {==}

def floor_13() -> {F.floor(13n, 3n) == 56n : Nat}:
  {==}

def floor_14() -> {F.floor(14n, 3n) == 61n : Nat}:
  {==}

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

# name, 1 if the law asks for this supply, silicon in n ticks after as many to start, fault
def show(+name: String, +d: B.Design, +rs: +List<R.Rate>, +t: M.Timing, +n: Nat) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(M.ones(L.offers(d, rs, ask()))) ++ (" " ++
    later(upto(n, V.fresh(B.Live, B.init(B.Job{L.supplied(d, rs), t, B.no_luck()}))), n)))))

# Each should make 90 in 3600 ticks.
def main() -> IO(Unit):
  do IO<Unit>:
    show("two_inlets x1 Nominal", two_inlets(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("two_inlets x1 Float", two_inlets(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("two_inlets x1.02 Nominal", two_inlets(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], M.Nominal{}, 3600n)
    show("two_inlets x1.02 Float", two_inlets(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], M.Float{}, 3600n)
    show("two_inlets x1.2 Nominal", two_inlets(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], M.Nominal{}, 3600n)
    show("two_inlets x1.2 Float", two_inlets(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], M.Float{}, 3600n)
    show("two_inlets coal-max Nominal", two_inlets(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("two_inlets coal-max Float", two_inlets(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("two_inlets sand-max Nominal", two_inlets(), [R.Rate{3n, 1n}, R.Rate{11n, 0n}], M.Nominal{}, 3600n)
    show("two_inlets sand-max Float", two_inlets(), [R.Rate{3n, 1n}, R.Rate{11n, 0n}], M.Float{}, 3600n)
    show("two_inlets both-max Nominal", two_inlets(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], M.Nominal{}, 3600n)
    show("two_inlets both-max Float", two_inlets(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], M.Float{}, 3600n)
    show("in_and_out x1 Nominal", in_and_out(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("in_and_out x1 Float", in_and_out(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("in_and_out x1.02 Nominal", in_and_out(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], M.Nominal{}, 3600n)
    show("in_and_out x1.02 Float", in_and_out(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], M.Float{}, 3600n)
    show("in_and_out x1.2 Nominal", in_and_out(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], M.Nominal{}, 3600n)
    show("in_and_out x1.2 Float", in_and_out(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], M.Float{}, 3600n)
    show("in_and_out coal-max Nominal", in_and_out(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Nominal{}, 3600n)
    show("in_and_out coal-max Float", in_and_out(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], M.Float{}, 3600n)
    show("in_and_out sand-max Nominal", in_and_out(), [R.Rate{3n, 1n}, R.Rate{4n, 0n}], M.Nominal{}, 3600n)
    show("in_and_out sand-max Float", in_and_out(), [R.Rate{3n, 1n}, R.Rate{4n, 0n}], M.Float{}, 3600n)
    show("in_and_out both-max Nominal", in_and_out(), [R.Rate{11n, 0n}, R.Rate{4n, 0n}], M.Nominal{}, 3600n)
    show("in_and_out both-max Float", in_and_out(), [R.Rate{11n, 0n}, R.Rate{4n, 0n}], M.Float{}, 3600n)
