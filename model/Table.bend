import Base
import ./Arith.bend as A
import ./BlockFile.bend as File
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Timing.bend as T
import ./Yield.bend as Y

# The table of prints for 1 to 10 smelters, and Final.Serves for it up to what
# only a run shows: Law.runs and Law.keeps of each print.
#
# A print is one row: a filed design with its area and cost (`Print`). The rates
# written in it don't count; `made` sets them. What has to be computed for a row
# is `Good`, and the same four terms prove it for every print (tiles_1, lit_1,
# sound_1, apart_1 and so on). All else follows for any print with Good, so to
# change a print, change its row and nothing else.
#
# The places 1 to 10 are for full prints: k smelters that all work, 1.5 silicon
# a second each. From 11 on a print has a largest rate of its own (units_at, in
# units of 0.15 a second). It needs `Core`, which leaves out that its ports are
# on different tiles.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Small facts about ports and requests
# ------------------------------------

def off(xs: +List<P.Inlet>, +x: Nat, +y: Nat, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Inlet{a, b, from, i, rate}, r}:
      Bool.not(M.same_item(i, item) && (Nat.is_eq(a, x) && Nat.is_eq(b, y))) && off(r, x, y, item)

def sand_off(xs: +List<P.Inlet>, +all: +List<P.Inlet>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Inlet{+a, +b, from, i, rate}, r}:
      (M.same_item(i, M.Coal{}) || off(all, a, b, M.Coal{})) && sand_off(r, all)

def outlets_off(xs: +List<P.Outlet>, +all: +List<P.Inlet>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{P.Outlet{+a, +b, dir}, r}:
      off(all, a, b, M.Coal{}) && (off(all, a, b, M.Sand{}) && outlets_off(r, all))

# No tile is an inlet for both items, or an inlet and an outlet.
def ports_apart(d: B.Design) -> Bool:
  match d:
    case B.Design{l, +ins, outs, grid}:
      sand_off(ins, ins) && outlets_off(outs, ins)

def not_below(+x: Nat) -> {Nat.is_lt(x, 0n) == False{} : Bool}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      {==}

def no_inlet(n: Nat, +c: R.Rate, z: {R.num(c) == 0n : Nat}) -> {B.minimal(n, c) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++j:
      %Equal.sym(Nat, R.num(c), 0n, z) : {Nat.is_lt(Nat.mul(30n, Nat.mul(j, R.den(c))), _) == False{} : Bool}
      not_below(Nat.mul(30n, Nat.mul(j, R.den(c))))

# An item with no supply has no inlet it may use.
def no_share(+c: R.Rate, +k: Nat, +n: Nat, e: Yes(Nat.is_eq(R.num(c), 0n))) -> {B.minimal(n, M.share(c, k)) == False{} : Bool}:
  match c:
    case R.Rate{+a, +p}:
      no_inlet(n, M.share(R.Rate{a, p}, k), A.eq_of_is_eq(a, 0n, e))

def refused(-b: Bool, ok: Yes(b), no: {b == False{} : Bool}) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, b, True{}, Equal.sym(Bool, b, False{}, no), ok))

# base has two inlets, coal first and sand second.
type Print is Data:
  Print{area: Nat, cost: Nat, base: B.Design}

# The prints of tests/model/law.bend
# ----------------------------------

# p_4x2
def one() -> Print:
  Print{8n, 66n, B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}}

# p_k2_cost127
def two() -> Print:
  Print{12n, 127n, B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}}

# p_k3_6x3
def three() -> Print:
  Print{18n, 192n, B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}}

# p_k4_6x4
def four() -> Print:
  Print{24n, 335n, B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 4n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 2n}]},
      B.Tile{B.Titanium{}, 5n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 4n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{3n, 3n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{5n, 3n, Game.East{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{2n, 3n, Game.North{}}],
    [Game.Link{4n, 2n}]}}

# p_k5_7x4
def five() -> Print:
  Print{28n, 442n, B.Design{B.Layout{7n, 4n, [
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
      B.Tile{B.Overflow{}, 4n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{3n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}]}}

# p_k6_7x5
def six() -> Print:
  Print{35n, 504n, B.Design{B.Layout{7n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}, Game.Link{5n, 3n}]},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []}]},
    [P.Inlet{4n, 4n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{3n, 4n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{6n, 2n, Game.East{}},
     P.Outlet{2n, 4n, Game.North{}}],
    [Game.Link{6n, 1n}]}}

# p_k7_8x5
def seven() -> Print:
  Print{40n, 667n, B.Design{B.Layout{8n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Underflow{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 1n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 2n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{6n, 0n}, Game.Link{4n, 1n}, Game.Link{6n, 3n}]},
      B.Tile{B.Smelter{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []}]},
    [P.Inlet{5n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{7n, 2n, Game.East{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 4n, Game.North{}}],
    [Game.Link{2n, 3n}]}}

# p_k8_9x5
def eight() -> Print:
  Print{45n, 804n, B.Design{B.Layout{9n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 5n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{7n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}]},
      B.Tile{B.Smelter{}, 7n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 4n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{3n, 4n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{6n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{6n, 4n, Game.North{}},
     P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{8n, 2n, Game.East{}}],
    [Game.Link{6n, 3n}]}}

# p_k9_9x6
def nine() -> Print:
  Print{54n, 990n, B.Design{B.Layout{9n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{7n, 0n}, Game.Link{2n, 1n}, Game.Link{7n, 2n}, Game.Link{0n, 3n}, Game.Link{2n, 3n}, Game.Link{4n, 4n}, Game.Link{6n, 4n}]},
      B.Tile{B.Sorter{}, 6n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Overflow{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 0n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 1n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 5n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Sorter{}, 3n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 8n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []}]},
    [P.Inlet{4n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{1n, 5n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{6n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{0n, 5n, Game.West{}},
     P.Outlet{3n, 5n, Game.North{}},
     P.Outlet{8n, 5n, Game.North{}},
     P.Outlet{0n, 5n, Game.North{}}],
    [Game.Link{5n, 0n}]}}

# p_k10_10x6
def ten() -> Print:
  Print{60n, 999n, B.Design{B.Layout{10n, 6n, [
      B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Overflow{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Inverted{}, 9n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{2n, 0n}, Game.Link{0n, 1n}, Game.Link{8n, 1n}, Game.Link{2n, 3n}, Game.Link{8n, 3n}, Game.Link{0n, 4n}, Game.Link{4n, 4n}]},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 2n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 5n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{6n, 5n, Game.North{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{5n, 0n, Game.South{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{9n, 5n, Game.East{}},
     P.Outlet{3n, 5n, Game.North{}},
     P.Outlet{9n, 0n, Game.East{}},
     P.Outlet{8n, 0n, Game.South{}},
     P.Outlet{0n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{6n, 2n}]}}

# k6_8x4 of tests/model/top.bend, by session small: six smelters, of which some
# wait, for at most 7.95 a second.
def six_low() -> Print:
  Print{32n, 497n, B.Design{B.Layout{8n, 4n, [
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
    [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, R.Rate{0n, 0n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{7n, 0n, Game.East{}}],
    [Game.Link{5n, 3n}]}}

# The print at place k: for k smelters up to 10. Where there is none the 4x2
# stands in.
def chosen(k: Nat) -> Print:
  match k:
    case 0n:
      one()
    case 1n:
      one()
    case 2n:
      two()
    case 3n:
      three()
    case 4n:
      four()
    case 5n:
      five()
    case 6n:
      six()
    case 7n:
      seven()
    case 8n:
      eight()
    case 9n:
      nine()
    case 10n:
      ten()
    case 11n:
      six_low()
    case 12n++r:
      one()

# Is there a print at place k?
def listed(k: Nat) -> Bool:
  match k:
    case 0n:
      False{}
    case 1n:
      True{}
    case 2n:
      True{}
    case 3n:
      True{}
    case 4n:
      True{}
    case 5n:
      True{}
    case 6n:
      True{}
    case 7n:
      True{}
    case 8n:
      True{}
    case 9n:
      True{}
    case 10n:
      True{}
    case 11n:
      True{}
    case 12n++r:
      False{}

# The largest rate of the print at place k, in units of 0.15 silicon a second.
def units_at(k: Nat) -> Nat:
  match k:
    case 11n:
      53n
    case +j:
      Nat.mul(j, 10n)

# Its smelters.
def smelters_at(k: Nat) -> Nat:
  match k:
    case 11n:
      6n
    case j:
      j

def full(+k: Nat) -> Bool:
  Nat.is_le(1n, k) && Nat.is_le(k, 10n)

# What a print says
# -----------------

def area_in(p: Print) -> Nat:
  match p:
    case Print{area, cost, base}:
      area

def cost_in(p: Print) -> Nat:
  match p:
    case Print{area, cost, base}:
      cost

def base_of(p: Print) -> B.Design:
  match p:
    case Print{area, cost, base}:
      base

def layout_in(p: Print) -> B.Layout:
  match p:
    case Print{area, cost, B.Design{layout, ins, outs, grid}}:
      layout

# The print with these rates at its inlets.
def made(p: Print, +coal: R.Rate, +sand: R.Rate) -> B.Design:
  L.supplied(base_of(p), [coal, sand])

def carried(s: Maybe<&2, B.Spot>) -> R.Rate:
  match s:
    case None{}:
      R.Rate{0n, 0n}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      B.carries(b)

# What the blocks under the first inlet and the second carry.
def first_cap(d: B.Design) -> R.Rate:
  match d:
    case B.Design{layout, Con{P.Inlet{+x, +y, from, item, rate}, r}, outs, grid}:
      carried(B.find(File.tiles(layout), 0n, x, y))
    case o:
      R.Rate{0n, 0n}

def second_cap(d: B.Design) -> R.Rate:
  match d:
    case B.Design{layout, Con{i, Con{P.Inlet{+x, +y, from, item, rate}, r}}, outs, grid}:
      carried(B.find(File.tiles(layout), 0n, x, y))
    case o:
      R.Rate{0n, 0n}

# Power, worked out one value at a time
# -------------------------------------
#
# Which smelters have power depends on the blocks, the nodes' links and the grid
# only.

def smelter(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case o:
      False{}

# The smelters among ps that have power: the k-th block of the site has it if
# the k-th entry of on says so.
def lit_count(ps: +List<B.Tile>, +k: Nat, +on: +List<Bool>) -> Nat:
  match ps:
    case Nil{}:
      0n
    case Con{t, rest}:
      Nat.add(M.ones(smelter(B.block_of(t)) && B.bool_at(on, k)), lit_count(rest, 1n+k, on))

def ovens_oven(t: M.Timing, on: Bool, -ws: +List<B.Way>, -ps: +List<B.Part>) ->
    {Y.lit_ovens(B.oven(t, on, ws) <> ps) == Nat.add(M.ones(on), Y.lit_ovens(ps)) : Nat}:
  match t on:
    case M.Float{} True{}:
      {==}
    case M.Float{} False{}:
      {==}
    case M.Nominal{} True{}:
      {==}
    case M.Nominal{} False{}:
      {==}

def no_oven_lifter(t: M.Timing, -item: Maybe<&2, M.Item>, -ps: +List<B.Part>) ->
    {Y.lit_ovens(B.lifter_part(t, item) <> ps) == Y.lit_ovens(ps) : Nat}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def ovens_part(b: B.Block, -rot: Game.Rot, -item: Maybe<&2, M.Item>, -t: B.Tile, timing: M.Timing, -places: +List<B.Tile>, -i: Nat,
  on: Bool, -ws: +List<B.Way>, -ps: +List<B.Part>) ->
    {Y.lit_ovens(B.part_of(b, rot, item, t, timing, places, i, on, ws) <> ps) ==
      Nat.add(M.ones(smelter(b) && on), Y.lit_ovens(ps)) : Nat}:
  match b:
    case B.Smelter{}:
      ovens_oven(timing, on, ws, ps)
    case B.Unloader{}:
      no_oven_lifter(timing, item, ps)
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Node{}:
      {==}
    case B.Void{}:
      {==}

law ovens_parts:
  for ps: +List<B.Tile>
  for +k: Nat
  for +places: +List<B.Tile>
  for +timing: M.Timing
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  {Y.lit_ovens(B.parts(ps, k, places, timing, on, orders)) == lit_count(ps, k, on) : Nat}

def ovens_parts(ps, k, places, timing, on, orders):
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +more = {B.parts(rest, 1n+k, places, timing, on, orders) : +List<B.Part>}
      Equal.trans(Nat, Y.lit_ovens(B.parts(t <> rest, k, places, timing, on, orders)),
        Nat.add(M.ones(smelter(B.block_of(t)) && B.bool_at(on, k)), Y.lit_ovens(more)),
        lit_count(t <> rest, k, on),
        ovens_part(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, places, k, B.bool_at(on, k),
          B.permute(B.row_at(orders, k), B.near(places, 0n, t)), more),
        Equal.cong(Nat, Nat, x => Nat.add(M.ones(smelter(B.block_of(t)) && B.bool_at(on, k)), x), Y.lit_ovens(more),
          lit_count(rest, 1n+k, on), ovens_parts(rest, 1n+k, places, timing, on, orders)))

def nodes_of(s: B.Site) -> +List<Nat>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      nodes

def own_of(s: B.Site) -> +List<Nat>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      own

def lit_site(s: B.Site, +timing: M.Timing, +orders: +List<B.Row>, -used: +List<B.Row>,
  no: {B.has_tray(B.places_of(s)) == False{} : Bool}) ->
    {Y.lit_plant(B.plant_of(s, timing, B.Luck{orders, used})) ==
      lit_count(B.places_of(s), 0n, B.power(B.places_of(s), nodes_of(s), own_of(s))) : Nat}:
  match s:
    case B.Site{+places, feeds, +nodes, +own}:
      +ps = {B.parts(places, 0n, places, timing, B.power(places, nodes, own), orders) : +List<B.Part>}
      %Equal.sym(Bool, B.has_tray(places), False{}, no) :
        {Y.lit_ovens(B.trays(_, ps, places, orders)) == lit_count(places, 0n, B.power(places, nodes, own)) : Nat}
      ovens_parts(places, 0n, places, timing, B.power(places, nodes, own), orders)

# The kernel copies what it has not worked out yet, so Final.powered of a print
# for eight smelters or more is out of its reach. These pass a value on only
# when it is worked out in full; by the _is lemmas that changes nothing.

def full_nat(n: Nat, f: @+x:Nat -> Nat) -> Nat:
  match n:
    case 0n:
      f(0n)
    case 1n+p:
      full_nat(p, x => f(1n+x))

def full_nat_is(n: Nat, -f: @+x:Nat -> Nat) -> {full_nat(n, f) == f(n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      full_nat_is(p, x => f(1n+x))

def full_bool(b: Bool, f: @+x:Bool -> Nat) -> Nat:
  match b:
    case True{}:
      f(True{})
    case False{}:
      f(False{})

def full_bool_is(b: Bool, -f: @+x:Bool -> Nat) -> {full_bool(b, f) == f(b) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def full_block(b: B.Block, f: @+x:B.Block -> Nat) -> Nat:
  match b:
    case B.Smelter{}:
      f(B.Smelter{})
    case B.Node{}:
      f(B.Node{})
    case B.Conveyor{}:
      f(B.Conveyor{})
    case B.Titanium{}:
      f(B.Titanium{})
    case B.Armored{}:
      f(B.Armored{})
    case B.Plastanium{}:
      f(B.Plastanium{})
    case B.Junction{}:
      f(B.Junction{})
    case B.Bridge{}:
      f(B.Bridge{})
    case B.Phase{}:
      f(B.Phase{})
    case B.Sorter{}:
      f(B.Sorter{})
    case B.Inverted{}:
      f(B.Inverted{})
    case B.Router{}:
      f(B.Router{})
    case B.Distributor{}:
      f(B.Distributor{})
    case B.Overflow{}:
      f(B.Overflow{})
    case B.Underflow{}:
      f(B.Underflow{})
    case B.Unloader{}:
      f(B.Unloader{})
    case B.Driver{}:
      f(B.Driver{})
    case B.Void{}:
      f(B.Void{})

def full_block_is(b: B.Block, -f: @+x:B.Block -> Nat) -> {full_block(b, f) == f(b) : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def full_nats(xs: +List<Nat>, f: @+x:+List<Nat> -> Nat) -> Nat:
  match xs:
    case Nil{}:
      f(Nil{})
    case Con{x, r}:
      full_nat(x, y => full_nats(r, t => f(y <> t)))

def full_nats_is(xs: +List<Nat>, -f: @+x:+List<Nat> -> Nat) -> {full_nats(xs, f) == f(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, full_nat(x, y => full_nats(r, t => f(y <> t))), full_nats(r, t => f(x <> t)), f(x <> r),
        full_nat_is(x, y => full_nats(r, t => f(y <> t))), full_nats_is(r, t => f(x <> t)))

def full_bools(xs: +List<Bool>, f: @+x:+List<Bool> -> Nat) -> Nat:
  match xs:
    case Nil{}:
      f(Nil{})
    case Con{x, r}:
      full_bool(x, y => full_bools(r, t => f(y <> t)))

def full_bools_is(xs: +List<Bool>, -f: @+x:+List<Bool> -> Nat) -> {full_bools(xs, f) == f(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, full_bool(x, y => full_bools(r, t => f(y <> t))), full_bools(r, t => f(x <> t)), f(x <> r),
        full_bool_is(x, y => full_bools(r, t => f(y <> t))), full_bools_is(r, t => f(x <> t)))

def full_row(r: B.Row, f: @+x:B.Row -> Nat) -> Nat:
  match r:
    case B.Row{xs}:
      full_nats(xs, y => f(B.Row{y}))

def full_row_is(r: B.Row, -f: @+x:B.Row -> Nat) -> {full_row(r, f) == f(r) : Nat}:
  match r:
    case B.Row{xs}:
      full_nats_is(xs, y => f(B.Row{y}))

def full_rows(xs: +List<B.Row>, f: @+x:+List<B.Row> -> Nat) -> Nat:
  match xs:
    case Nil{}:
      f(Nil{})
    case Con{x, r}:
      full_row(x, y => full_rows(r, t => f(y <> t)))

def full_rows_is(xs: +List<B.Row>, -f: @+x:+List<B.Row> -> Nat) -> {full_rows(xs, f) == f(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, full_row(x, y => full_rows(r, t => f(y <> t))), full_rows(r, t => f(x <> t)), f(x <> r),
        full_row_is(x, y => full_rows(r, t => f(y <> t))), full_rows_is(r, t => f(x <> t)))

def full_link(l: Game.Link, f: @+x:Game.Link -> Nat) -> Nat:
  match l:
    case Game.Link{x, y}:
      full_nat(x, a => full_nat(y, b => f(Game.Link{a, b})))

def full_link_is(l: Game.Link, -f: @+x:Game.Link -> Nat) -> {full_link(l, f) == f(l) : Nat}:
  match l:
    case Game.Link{+x, +y}:
      Equal.trans(Nat, full_nat(x, a => full_nat(y, b => f(Game.Link{a, b}))), full_nat(y, b => f(Game.Link{x, b})),
        f(Game.Link{x, y}), full_nat_is(x, a => full_nat(y, b => f(Game.Link{a, b}))), full_nat_is(y, b => f(Game.Link{x, b})))

def full_links(xs: +List<Game.Link>, f: @+x:+List<Game.Link> -> Nat) -> Nat:
  match xs:
    case Nil{}:
      f(Nil{})
    case Con{x, r}:
      full_link(x, y => full_links(r, t => f(y <> t)))

def full_links_is(xs: +List<Game.Link>, -f: @+x:+List<Game.Link> -> Nat) -> {full_links(xs, f) == f(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, full_link(x, y => full_links(r, t => f(y <> t))), full_links(r, t => f(x <> t)), f(x <> r),
        full_link_is(x, y => full_links(r, t => f(y <> t))), full_links_is(r, t => f(x <> t)))

def full_rot(v: Game.Rot, f: @+x:Game.Rot -> Nat) -> Nat:
  match v:
    case Game.East{}:
      f(Game.East{})
    case Game.North{}:
      f(Game.North{})
    case Game.West{}:
      f(Game.West{})
    case Game.South{}:
      f(Game.South{})

def full_rot_is(v: Game.Rot, -f: @+x:Game.Rot -> Nat) -> {full_rot(v, f) == f(v) : Nat}:
  match v:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def full_item(v: M.Item, f: @+x:M.Item -> Nat) -> Nat:
  match v:
    case M.Coal{}:
      f(M.Coal{})
    case M.Sand{}:
      f(M.Sand{})
    case M.Silicon{}:
      f(M.Silicon{})

def full_item_is(v: M.Item, -f: @+x:M.Item -> Nat) -> {full_item(v, f) == f(v) : Nat}:
  match v:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def full_set(v: Maybe<&2, M.Item>, f: @+x:Maybe<&2, M.Item> -> Nat) -> Nat:
  match v:
    case None{}:
      f(None{})
    case Some{x}:
      full_item(x, y => f(Some{y}))

def full_set_is(v: Maybe<&2, M.Item>, -f: @+x:Maybe<&2, M.Item> -> Nat) -> {full_set(v, f) == f(v) : Nat}:
  match v:
    case None{}:
      {==}
    case Some{x}:
      full_item_is(x, y => f(Some{y}))

def full_target(v: Maybe<&2, Game.Link>, f: @+x:Maybe<&2, Game.Link> -> Nat) -> Nat:
  match v:
    case None{}:
      f(None{})
    case Some{x}:
      full_link(x, y => f(Some{y}))

def full_target_is(v: Maybe<&2, Game.Link>, -f: @+x:Maybe<&2, Game.Link> -> Nat) -> {full_target(v, f) == f(v) : Nat}:
  match v:
    case None{}:
      {==}
    case Some{x}:
      full_link_is(x, y => f(Some{y}))

def full_tile(t: B.Tile, f: @+x:B.Tile -> Nat) -> Nat:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      full_block(b, c => full_nat(x, u => full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{c, u, v, r, i, o, l}))))))))

def full_tile_is(t: B.Tile, -f: @+x:B.Tile -> Nat) -> {full_tile(t, f) == f(t) : Nat}:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      %Equal.sym(Nat, full_block(b, c => full_nat(x, u => full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{c, u, v, r, i, o, l})))))))),
          full_nat(x, u => full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, u, v, r, i, o, l}))))))),
          full_block_is(b, c => full_nat(x, u => full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{c, u, v, r, i, o, l}))))))))) :
        {_ == f(B.Tile{b, x, y, rot, item, to, links}) : Nat}
      %Equal.sym(Nat, full_nat(x, u => full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, u, v, r, i, o, l}))))))),
          full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, v, r, i, o, l})))))),
          full_nat_is(x, u => full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, u, v, r, i, o, l})))))))) :
        {_ == f(B.Tile{b, x, y, rot, item, to, links}) : Nat}
      %Equal.sym(Nat, full_nat(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, v, r, i, o, l})))))),
          full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, r, i, o, l}))))),
          full_nat_is(y, v => full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, v, r, i, o, l}))))))) :
        {_ == f(B.Tile{b, x, y, rot, item, to, links}) : Nat}
      %Equal.sym(Nat, full_rot(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, r, i, o, l}))))),
          full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, rot, i, o, l})))),
          full_rot_is(rot, r => full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, r, i, o, l})))))) :
        {_ == f(B.Tile{b, x, y, rot, item, to, links}) : Nat}
      %Equal.sym(Nat, full_set(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, rot, i, o, l})))),
          full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, rot, item, o, l}))),
          full_set_is(item, i => full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, rot, i, o, l}))))) :
        {_ == f(B.Tile{b, x, y, rot, item, to, links}) : Nat}
      %Equal.sym(Nat, full_target(to, o => full_links(links, l => f(B.Tile{b, x, y, rot, item, o, l}))),
          full_links(links, l => f(B.Tile{b, x, y, rot, item, to, l})),
          full_target_is(to, o => full_links(links, l => f(B.Tile{b, x, y, rot, item, o, l})))) :
        {_ == f(B.Tile{b, x, y, rot, item, to, links}) : Nat}
      full_links_is(links, l => f(B.Tile{b, x, y, rot, item, to, l}))

def full_tiles(xs: +List<B.Tile>, f: @+x:+List<B.Tile> -> Nat) -> Nat:
  match xs:
    case Nil{}:
      f(Nil{})
    case Con{x, r}:
      full_tile(x, y => full_tiles(r, t => f(y <> t)))

def full_tiles_is(xs: +List<B.Tile>, -f: @+x:+List<B.Tile> -> Nat) -> {full_tiles(xs, f) == f(xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, full_tile(x, y => full_tiles(r, t => f(y <> t))), full_tiles(r, t => f(x <> t)), f(x <> r),
        full_tile_is(x, y => full_tiles(r, t => f(y <> t))), full_tiles_is(r, t => f(x <> t)))

def same_bools(xs: +List<Bool>, ys: +List<Bool>) -> Bool:
  match xs ys:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{y, t}:
      Bool.not(Bool.xor(x, y)) && same_bools(r, t)
    case _ _:
      False{}

def same_head(x: Bool, y: Bool, -r: +List<Bool>, -t: +List<Bool>, e: Yes(Bool.not(Bool.xor(x, y)) && same_bools(r, t)),
  more: Yes(same_bools(r, t)) -> {r == t : +List<Bool>}) -> {x <> r == y <> t : +List<Bool>}:
  match x y:
    case True{} True{}:
      Equal.cong(+List<Bool>, +List<Bool>, k => True{} <> k, r, t, more(e))
    case False{} False{}:
      Equal.cong(+List<Bool>, +List<Bool>, k => False{} <> k, r, t, more(e))
    case True{} False{}:
      Empty.absurd({True{} <> r == False{} <> t : +List<Bool>}, A.false_true(e))
    case False{} True{}:
      Empty.absurd({False{} <> r == True{} <> t : +List<Bool>}, A.false_true(e))

def same_sound(xs: +List<Bool>, ys: +List<Bool>, e: Yes(same_bools(xs, ys))) -> {xs == ys : +List<Bool>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Con{x, +r} Con{y, +t}:
      same_head(x, y, r, t, e, h => same_sound(r, t, h))
    case Nil{} Con{y, t}:
      Empty.absurd({Nil{} == y <> t : +List<Bool>}, A.false_true(e))
    case Con{x, r} Nil{}:
      Empty.absurd({x <> r == Nil{} : +List<Bool>}, A.false_true(e))

# Once a round changes nothing, no further one does.
def steady(f: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>,
  +e: {B.round(ps, on, 0n, ps, on, rs) == on : +List<Bool>}) -> {B.spread(f, ps, rs, on) == on : +List<Bool>}:
  match f:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(+List<Bool>, B.round(ps, on, 0n, ps, on, rs), on, e) : {B.spread(p, ps, rs, _) == on : +List<Bool>}
      steady(p, ps, rs, on, e)

def either(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      x
    case False{}:
      y

def either_is(b: Bool, -x: Nat, -y: Nat, -z: Nat, e: Yes(b) -> {x == z : Nat}, h: {y == z : Nat}) -> {either(b, x, y) == z : Nat}:
  match b:
    case True{}:
      e({==})
    case False{}:
      h

# If a round gives on back, the count is that of the power's end.
def ends(+p: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>,
  +e: {B.round(ps, on, 0n, ps, on, rs) == on : +List<Bool>}) ->
    {lit_count(ps, 0n, on) == lit_count(ps, 0n, B.spread(p, ps, rs, B.round(ps, on, 0n, ps, on, rs))) : Nat}:
  %Equal.sym(+List<Bool>, B.round(ps, on, 0n, ps, on, rs), on, e) : {lit_count(ps, 0n, on) == lit_count(ps, 0n, B.spread(p, ps, rs, _)) : Nat}
  %Equal.sym(+List<Bool>, B.spread(p, ps, rs, on), on, steady(p, ps, rs, on, e)) : {lit_count(ps, 0n, on) == lit_count(ps, 0n, _) : Nat}
  {==}

# Blocks.spread up to the round that changes nothing, then the count.
def lit_go(f: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>) -> Nat:
  match f:
    case 0n:
      lit_count(ps, 0n, on)
    case 1n+p:
      full_bools(B.round(ps, on, 0n, ps, on, rs), new => either(same_bools(new, on), lit_count(ps, 0n, on), lit_go(p, ps, rs, new)))

def lit_go_is(f: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>) ->
    {lit_go(f, ps, rs, on) == lit_count(ps, 0n, B.spread(f, ps, rs, on)) : Nat}:
  match f:
    case 0n:
      {==}
    case 1n++p:
      +new = {B.round(ps, on, 0n, ps, on, rs) : +List<Bool>}
      +end = {lit_count(ps, 0n, B.spread(p, ps, rs, new)) : Nat}
      %Equal.sym(Nat, full_bools(new, x => either(same_bools(x, on), lit_count(ps, 0n, on), lit_go(p, ps, rs, x))),
          either(same_bools(new, on), lit_count(ps, 0n, on), lit_go(p, ps, rs, new)),
          full_bools_is(new, x => either(same_bools(x, on), lit_count(ps, 0n, on), lit_go(p, ps, rs, x)))) : {_ == end : Nat}
      either_is(same_bools(new, on), lit_count(ps, 0n, on), lit_go(p, ps, rs, new), end,
        h => ends(p, ps, rs, on, same_sound(new, on, h)),
        lit_go_is(p, ps, rs, new))

# Blocks.node_links and Blocks.wire, with the rows worked out after every link
# and every block.
def linked(ks: +List<Game.Link>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, f: @+x:+List<B.Row> -> Nat) -> Nat:
  match ks:
    case Nil{}:
      f(rs)
    case Con{Game.Link{+tx, +ty}, rest}:
      full_rows(B.relink(B.find(places, 0n, tx, ty), rs, a, pa, tx, ty), new => linked(rest, places, new, a, pa, f))

def linked_is(ks: +List<Game.Link>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, -f: @+x:+List<B.Row> -> Nat) ->
    {linked(ks, places, rs, a, pa, f) == f(B.node_links(ks, places, rs, a, pa)) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+tx, +ty}, +rest}:
      +one = {B.relink(B.find(places, 0n, tx, ty), rs, a, pa, tx, ty) : +List<B.Row>}
      Equal.trans(Nat, full_rows(one, new => linked(rest, places, new, a, pa, f)), linked(rest, places, one, a, pa, f),
        f(B.node_links(rest, places, one, a, pa)), full_rows_is(one, new => linked(rest, places, new, a, pa, f)),
        linked_is(rest, places, one, a, pa, f))

def wired_one(ks: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile,
  f: @+x:+List<B.Row> -> Nat) -> Nat:
  match ks:
    case None{}:
      f(rs)
    case Some{links}:
      full_rows(B.clear(B.row_at(rs, k), rs, k), new => linked(links, places, new, k, t, f))

def wired_one_is(ks: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile,
  -f: @+x:+List<B.Row> -> Nat) -> {wired_one(ks, places, rs, k, t, f) == f(B.wire_one(ks, places, rs, k, t)) : Nat}:
  match ks:
    case None{}:
      {==}
    case Some{+links}:
      +one = {B.clear(B.row_at(rs, k), rs, k) : +List<B.Row>}
      Equal.trans(Nat, full_rows(one, new => linked(links, places, new, k, t, f)), linked(links, places, one, k, t, f),
        f(B.node_links(links, places, one, k, t)), full_rows_is(one, new => linked(links, places, new, k, t, f)),
        linked_is(links, places, one, k, t, f))

def wired(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, f: @+x:+List<B.Row> -> Nat) -> Nat:
  match ps:
    case Nil{}:
      f(rs)
    case Con{+t, rest}:
      wired_one(B.node_of(t), places, rs, k, t, new => wired(rest, 1n+k, places, new, f))

def wired_is(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, -f: @+x:+List<B.Row> -> Nat) ->
    {wired(ps, k, places, rs, f) == f(B.wire(ps, k, places, rs)) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +one = {B.wire_one(B.node_of(t), places, rs, k, t) : +List<B.Row>}
      Equal.trans(Nat, wired_one(B.node_of(t), places, rs, k, t, new => wired(rest, 1n+k, places, new, f)),
        wired(rest, 1n+k, places, one, f), f(B.wire(rest, 1n+k, places, one)),
        wired_one_is(B.node_of(t), places, rs, k, t, new => wired(rest, 1n+k, places, new, f)),
        wired_is(rest, 1n+k, places, one, f))

def lit_run(places: +List<B.Tile>, nodes: +List<Nat>, own: +List<Nat>) -> Nat:
  full_tiles(places, ps => full_nats(nodes, ns => full_nats(own, os => wired(ps, 0n, ps, B.no_rows(ps), rs =>
    full_bools(B.lit_first(ps, 0n, ns, os, rs), on => lit_go(B.members(ps), ps, rs, on))))))

def lit_run_is(+ps: +List<B.Tile>, +ns: +List<Nat>, +os: +List<Nat>) ->
    {lit_run(ps, ns, os) == lit_count(ps, 0n, B.power(ps, ns, os)) : Nat}:
  +rs = {B.wire(ps, 0n, ps, B.no_rows(ps)) : +List<B.Row>}
  +on = {B.lit_first(ps, 0n, ns, os, rs) : +List<Bool>}
  +end = {lit_count(ps, 0n, B.power(ps, ns, os)) : Nat}
  %Equal.sym(Nat, lit_run(ps, ns, os), full_nats(ns, b => full_nats(os, c => wired(ps, 0n, ps, B.no_rows(ps), d =>
      full_bools(B.lit_first(ps, 0n, b, c, d), e => lit_go(B.members(ps), ps, d, e))))),
      full_tiles_is(ps, a => full_nats(ns, b => full_nats(os, c => wired(a, 0n, a, B.no_rows(a), d =>
        full_bools(B.lit_first(a, 0n, b, c, d), e => lit_go(B.members(a), a, d, e))))))) : {_ == end : Nat}
  %Equal.sym(Nat, full_nats(ns, b => full_nats(os, c => wired(ps, 0n, ps, B.no_rows(ps), d =>
      full_bools(B.lit_first(ps, 0n, b, c, d), e => lit_go(B.members(ps), ps, d, e))))),
      full_nats(os, c => wired(ps, 0n, ps, B.no_rows(ps), d => full_bools(B.lit_first(ps, 0n, ns, c, d), e => lit_go(B.members(ps), ps, d, e)))),
      full_nats_is(ns, b => full_nats(os, c => wired(ps, 0n, ps, B.no_rows(ps), d =>
        full_bools(B.lit_first(ps, 0n, b, c, d), e => lit_go(B.members(ps), ps, d, e)))))) : {_ == end : Nat}
  %Equal.sym(Nat, full_nats(os, c => wired(ps, 0n, ps, B.no_rows(ps), d => full_bools(B.lit_first(ps, 0n, ns, c, d), e => lit_go(B.members(ps), ps, d, e)))),
      wired(ps, 0n, ps, B.no_rows(ps), d => full_bools(B.lit_first(ps, 0n, ns, os, d), e => lit_go(B.members(ps), ps, d, e))),
      full_nats_is(os, c => wired(ps, 0n, ps, B.no_rows(ps), d =>
        full_bools(B.lit_first(ps, 0n, ns, c, d), e => lit_go(B.members(ps), ps, d, e))))) : {_ == end : Nat}
  %Equal.sym(Nat, wired(ps, 0n, ps, B.no_rows(ps), d => full_bools(B.lit_first(ps, 0n, ns, os, d), e => lit_go(B.members(ps), ps, d, e))),
      full_bools(on, e => lit_go(B.members(ps), ps, rs, e)),
      wired_is(ps, 0n, ps, B.no_rows(ps), d => full_bools(B.lit_first(ps, 0n, ns, os, d), e => lit_go(B.members(ps), ps, d, e)))) : {_ == end : Nat}
  %Equal.sym(Nat, full_bools(on, e => lit_go(B.members(ps), ps, rs, e)), lit_go(B.members(ps), ps, rs, on),
      full_bools_is(on, e => lit_go(B.members(ps), ps, rs, e))) : {_ == end : Nat}
  lit_go_is(B.members(ps), ps, rs, on)

def lit_of(s: B.Site) -> Nat:
  match s:
    case B.Site{places, feeds, nodes, own}:
      lit_run(places, nodes, own)

def lit_of_is(s: B.Site) -> {lit_of(s) == lit_count(B.places_of(s), 0n, B.power(B.places_of(s), nodes_of(s), own_of(s))) : Nat}:
  match s:
    case B.Site{+places, feeds, +nodes, +own}:
      lit_run_is(places, nodes, own)

# What is computed for each print
# -------------------------------

# k smelters' silicon a second.
def most(k: Nat) -> R.Rate:
  R.Rate{Nat.mul(3n, k), 1n}

# What Law.legal asks of the rates: w is the silicon, c and s are the budgets,
# all for one copy.
def rates_ok(+cap_c: R.Rate, +cap_s: R.Rate, +w: R.Rate, +c: R.Rate, +s: R.Rate) -> Bool:
  +z = R.scale(2n, w)
  +ins = {[P.Inlet{0n, 0n, Game.East{}, M.Coal{}, w}, P.Inlet{0n, 0n, Game.East{}, M.Sand{}, z}] : +List<P.Inlet>}
  Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(z, cap_s), True{})),
    Bool.and(R.is_le(P.total(ins, M.Coal{}), c), Bool.and(R.is_le(P.total(ins, M.Sand{}), s),
      Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))) &&
    (L.enough(ins, M.Coal{}, w) && L.enough(ins, M.Sand{}, z))

# The inlet blocks carry what k smelters use.
def Carried(+k: Nat, +p: Print) -> Type:
  R.Le(most(k), first_cap(base_of(p))) & R.Le(R.scale(2n, most(k)), second_cap(base_of(p)))

# The tiles alone: area, cost, a file can say it, pasting the file builds this
# very print, and the inlet blocks carry enough.
def Tiles(+k: Nat, +p: Print) -> Type:
  {F.area(base_of(p)) == area_in(p) : Nat} & ({F.cost(base_of(p)) == cost_in(p) : Nat} &
    (Yes(File.in_range(layout_in(p))) & (Yes(Pl.clean(layout_in(p))) & Carried(k, p))))

# All k smelters have power, whatever the inlets bring.
def Lit(+k: Nat, +p: Print) -> Type:
  @+coal:R.Rate -> @+sand:R.Rate ->
    {B.has_tray(B.places_of(B.site(made(p, coal, sand)))) == False{} : Bool} & {lit_of(B.site(made(p, coal, sand))) == k : Nat}

# Law.legal comes down to the rates.
def Sound(+p: Print) -> Type:
  @+w:R.Rate -> @+c:R.Rate -> @+s:R.Rate -> Yes(rates_ok(first_cap(base_of(p)), second_cap(base_of(p)), w, c, s)) ->
    Yes(L.legal(made(p, w, R.scale(2n, w)), R.Request{w, c, s}))

# The inlets are on different tiles, and none is an outlet.
def Apart(+p: Print) -> Type:
  @+coal:R.Rate -> @+sand:R.Rate -> Yes(ports_apart(made(p, coal, sand)))

def Good(+k: Nat, +p: Print) -> Type:
  Tiles(k, p) & (Lit(k, p) & (Sound(p) & Apart(p)))

# u units of silicon a second.
def rate(u: Nat) -> R.Rate:
  R.Rate{Nat.mul(3n, u), 19n}

# What a print with m powered smelters needs to serve requests of up to u units
# a copy, but for its run.
def Core(+u: Nat, +m: Nat, +p: Print) -> Type:
  {F.area(base_of(p)) == area_in(p) : Nat} & ({F.cost(base_of(p)) == cost_in(p) : Nat} &
    (Yes(File.in_range(layout_in(p))) & (Yes(Pl.clean(layout_in(p))) &
      ((R.Le(rate(u), first_cap(base_of(p))) & R.Le(R.scale(2n, rate(u)), second_cap(base_of(p)))) & (Lit(m, p) & Sound(p))))))

# The kernel's fuel is per def, so each check has its own.
def tiles_1() -> Tiles(1n, chosen(1n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_1() -> Lit(1n, chosen(1n)):
  coal => sand => ({==}, {==})

def sound_1() -> Sound(chosen(1n)):
  w => c => s => e => e

def apart_1() -> Apart(chosen(1n)):
  coal => sand => {==}

def tiles_2() -> Tiles(2n, chosen(2n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_2() -> Lit(2n, chosen(2n)):
  coal => sand => ({==}, {==})

def sound_2() -> Sound(chosen(2n)):
  w => c => s => e => e

def apart_2() -> Apart(chosen(2n)):
  coal => sand => {==}

def tiles_3() -> Tiles(3n, chosen(3n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_3() -> Lit(3n, chosen(3n)):
  coal => sand => ({==}, {==})

def sound_3() -> Sound(chosen(3n)):
  w => c => s => e => e

def apart_3() -> Apart(chosen(3n)):
  coal => sand => {==}

def tiles_4() -> Tiles(4n, chosen(4n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_4() -> Lit(4n, chosen(4n)):
  coal => sand => ({==}, {==})

def sound_4() -> Sound(chosen(4n)):
  w => c => s => e => e

def apart_4() -> Apart(chosen(4n)):
  coal => sand => {==}

def tiles_5() -> Tiles(5n, chosen(5n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_5() -> Lit(5n, chosen(5n)):
  coal => sand => ({==}, {==})

def sound_5() -> Sound(chosen(5n)):
  w => c => s => e => e

def apart_5() -> Apart(chosen(5n)):
  coal => sand => {==}

def tiles_6() -> Tiles(6n, chosen(6n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_6() -> Lit(6n, chosen(6n)):
  coal => sand => ({==}, {==})

def sound_6() -> Sound(chosen(6n)):
  w => c => s => e => e

def apart_6() -> Apart(chosen(6n)):
  coal => sand => {==}

def tiles_7() -> Tiles(7n, chosen(7n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_7() -> Lit(7n, chosen(7n)):
  coal => sand => ({==}, {==})

def sound_7() -> Sound(chosen(7n)):
  w => c => s => e => e

def apart_7() -> Apart(chosen(7n)):
  coal => sand => {==}

def tiles_8() -> Tiles(8n, chosen(8n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_8() -> Lit(8n, chosen(8n)):
  coal => sand => ({==}, {==})

def sound_8() -> Sound(chosen(8n)):
  w => c => s => e => e

def apart_8() -> Apart(chosen(8n)):
  coal => sand => {==}

def tiles_9() -> Tiles(9n, chosen(9n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_9() -> Lit(9n, chosen(9n)):
  coal => sand => ({==}, {==})

def sound_9() -> Sound(chosen(9n)):
  w => c => s => e => e

def apart_9() -> Apart(chosen(9n)):
  coal => sand => {==}

def tiles_10() -> Tiles(10n, chosen(10n)):
  ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))

def lit_10() -> Lit(10n, chosen(10n)):
  coal => sand => ({==}, {==})

def sound_10() -> Sound(chosen(10n)):
  w => c => s => e => e

def apart_10() -> Apart(chosen(10n)):
  coal => sand => {==}

def good(k: Nat, +ok: Yes(full(k))) -> Good(k, chosen(k)):
  match k:
    case 0n:
      Empty.absurd(Good(0n, chosen(0n)), A.false_true(ok))
    case 1n:
      (tiles_1(), (lit_1(), (sound_1(), apart_1())))
    case 2n:
      (tiles_2(), (lit_2(), (sound_2(), apart_2())))
    case 3n:
      (tiles_3(), (lit_3(), (sound_3(), apart_3())))
    case 4n:
      (tiles_4(), (lit_4(), (sound_4(), apart_4())))
    case 5n:
      (tiles_5(), (lit_5(), (sound_5(), apart_5())))
    case 6n:
      (tiles_6(), (lit_6(), (sound_6(), apart_6())))
    case 7n:
      (tiles_7(), (lit_7(), (sound_7(), apart_7())))
    case 8n:
      (tiles_8(), (lit_8(), (sound_8(), apart_8())))
    case 9n:
      (tiles_9(), (lit_9(), (sound_9(), apart_9())))
    case 10n:
      (tiles_10(), (lit_10(), (sound_10(), apart_10())))
    case 11n++r:
      Empty.absurd(Good(11n+r, chosen(11n+r)), A.false_true(ok))

# 15 k / 10 is 3 k / 2.
def full_rate(+k: Nat) -> R.Le(rate(Nat.mul(k, 10n)), most(k)):
  +t = {Nat.mul(3n, k) : Nat}
  %A.mul_assoc(3n, k, 10n) : Yes(Nat.is_le(Nat.mul(_, 2n), Nat.mul(t, 20n)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(t, 10n), 2n), Nat.mul(t, 20n), A.mul_assoc(t, 10n, 2n)) : Yes(Nat.is_le(_, Nat.mul(t, 20n)))
  A.le_refl(Nat.mul(t, 20n))

def core_of(+k: Nat, +p: Print, g: Good(k, p)) -> Core(Nat.mul(k, 10n), k, p):
  (t, more) = g
  (a, t1) = t
  (b, t2) = t1
  (r, t3) = t2
  (l, caps) = t3
  (cc, cs) = caps
  (lit, rest) = more
  (sound, apart) = rest
  +le = {full_rate(k) : R.Le(rate(Nat.mul(k, 10n)), most(k))}
  (a, (b, (r, (l, ((R.trans(rate(Nat.mul(k, 10n)), most(k), first_cap(base_of(p)), le, cc),
    R.trans(R.scale(2n, rate(Nat.mul(k, 10n))), R.scale(2n, most(k)), second_cap(base_of(p)), R.scale_mono(2n, rate(Nat.mul(k, 10n)), most(k), le), cs)),
    (lit, sound))))))

def lit_11() -> Lit(6n, chosen(11n)):
  coal => sand => ({==}, {==})

def sound_11() -> Sound(chosen(11n)):
  w => c => s => e => e

def core_11() -> Core(53n, 6n, chosen(11n)):
  ({==}, ({==}, ({==}, ({==}, (({==}, {==}), (lit_11(), sound_11()))))))

def core(k: Nat, +ok: Yes(listed(k))) -> Core(units_at(k), smelters_at(k), chosen(k)):
  match k:
    case 0n:
      Empty.absurd(Core(units_at(0n), smelters_at(0n), chosen(0n)), A.false_true(ok))
    case 1n:
      core_of(1n, chosen(1n), good(1n, {==}))
    case 2n:
      core_of(2n, chosen(2n), good(2n, {==}))
    case 3n:
      core_of(3n, chosen(3n), good(3n, {==}))
    case 4n:
      core_of(4n, chosen(4n), good(4n, {==}))
    case 5n:
      core_of(5n, chosen(5n), good(5n, {==}))
    case 6n:
      core_of(6n, chosen(6n), good(6n, {==}))
    case 7n:
      core_of(7n, chosen(7n), good(7n, {==}))
    case 8n:
      core_of(8n, chosen(8n), good(8n, {==}))
    case 9n:
      core_of(9n, chosen(9n), good(9n, {==}))
    case 10n:
      core_of(10n, chosen(10n), good(10n, {==}))
    case 11n:
      core_11()
    case 12n++r:
      Empty.absurd(Core(units_at(12n+r), smelters_at(12n+r), chosen(12n+r)), A.false_true(ok))

# What follows for any print with Core
# ------------------------------------

def tiles_free(p: Print, -coal: R.Rate, -sand: R.Rate) -> {B.tiles_of(made(p, coal, sand)) == B.tiles_of(base_of(p)) : +List<B.Tile>}:
  match p:
    case Print{area, cost, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}}:
      {==}

def tiles_held(p: Print) -> {B.tiles_of(base_of(p)) == File.tiles(layout_in(p)) : +List<B.Tile>}:
  match p:
    case Print{area, cost, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}}:
      {==}

def area_same(-a: B.Design, -b: B.Design, e: {B.tiles_of(a) == B.tiles_of(b) : +List<B.Tile>}) -> {F.area(a) == F.area(b) : Nat}:
  Equal.cong(+List<B.Tile>, Nat, ts => F.area_of(B.bounds(ts)), B.tiles_of(a), B.tiles_of(b), e)

def cost_same(-a: B.Design, -b: B.Design, e: {B.tiles_of(a) == B.tiles_of(b) : +List<B.Tile>}) -> {F.cost(a) == F.cost(b) : Nat}:
  Equal.cong(+List<B.Tile>, Nat, ts => F.cost_sum(ts), B.tiles_of(a), B.tiles_of(b), e)

def area_from(+p: Print, a: {F.area(base_of(p)) == area_in(p) : Nat}, +coal: R.Rate, +sand: R.Rate) ->
    {F.area(made(p, coal, sand)) == area_in(p) : Nat}:
  Equal.trans(Nat, F.area(made(p, coal, sand)), F.area(base_of(p)), area_in(p),
    area_same(made(p, coal, sand), base_of(p), tiles_free(p, coal, sand)), a)

def area_core(+u: Nat, +m: Nat, +p: Print, g: Core(u, m, p), +coal: R.Rate, +sand: R.Rate) -> {F.area(made(p, coal, sand)) == area_in(p) : Nat}:
  (a, rest) = g
  area_from(p, a, coal, sand)

def cost_core(+u: Nat, +m: Nat, +p: Print, g: Core(u, m, p), +coal: R.Rate, +sand: R.Rate) -> {F.cost(made(p, coal, sand)) == cost_in(p) : Nat}:
  (a, rest) = g
  (c, end) = rest
  Equal.trans(Nat, F.cost(made(p, coal, sand)), F.cost(base_of(p)), cost_in(p),
    cost_same(made(p, coal, sand), base_of(p), tiles_free(p, coal, sand)), c)

def lit_powered(+k: Nat, +d: B.Design, r: {B.has_tray(B.places_of(B.site(d))) == False{} : Bool} & {lit_of(B.site(d)) == k : Nat}) ->
    {Y.powered(d) == k : Nat}:
  (no, n) = r
  +s = {B.site(d) : B.Site}
  +mid = {lit_count(B.places_of(s), 0n, B.power(B.places_of(s), nodes_of(s), own_of(s))) : Nat}
  Equal.trans(Nat, Y.powered(d), mid, k, lit_site(s, M.Nominal{}, Nil{}, Nil{}, no),
    Equal.trans(Nat, mid, lit_of(s), k, Equal.sym(Nat, lit_of(s), mid, lit_of_is(s)), n))

def powered_core(+u: Nat, +m: Nat, +p: Print, g: Core(u, m, p), +coal: R.Rate, +sand: R.Rate) -> {Y.powered(made(p, coal, sand)) == m : Nat}:
  (a, t1) = g
  (c, t2) = t1
  (r, t3) = t2
  (b, t4) = t3
  (caps, t5) = t4
  (lit, sound) = t5
  lit_powered(m, made(p, coal, sand), lit(coal, sand))

def in_range_core(+u: Nat, +m: Nat, +p: Print, g: Core(u, m, p)) -> Yes(File.in_range(layout_in(p))):
  (a, t1) = g
  (c, t2) = t1
  (r, t3) = t2
  r

def clean_core(+u: Nat, +m: Nat, +p: Print, g: Core(u, m, p)) -> Yes(Pl.clean(layout_in(p))):
  (a, t1) = g
  (c, t2) = t1
  (r, t3) = t2
  (b, t4) = t3
  b

# The same from Good, for a print that is not in the table.
def area_good(+k: Nat, +p: Print, g: Good(k, p), +coal: R.Rate, +sand: R.Rate) -> {F.area(made(p, coal, sand)) == area_in(p) : Nat}:
  area_core(Nat.mul(k, 10n), k, p, core_of(k, p, g), coal, sand)

def cost_good(+k: Nat, +p: Print, g: Good(k, p), +coal: R.Rate, +sand: R.Rate) -> {F.cost(made(p, coal, sand)) == cost_in(p) : Nat}:
  cost_core(Nat.mul(k, 10n), k, p, core_of(k, p, g), coal, sand)

def powered_good(+k: Nat, +p: Print, g: Good(k, p), +coal: R.Rate, +sand: R.Rate) -> {Y.powered(made(p, coal, sand)) == k : Nat}:
  powered_core(Nat.mul(k, 10n), k, p, core_of(k, p, g), coal, sand)

def in_range_good(+k: Nat, +p: Print, g: Good(k, p)) -> Yes(File.in_range(layout_in(p))):
  in_range_core(Nat.mul(k, 10n), k, p, core_of(k, p, g))

def clean_good(+k: Nat, +p: Print, g: Good(k, p)) -> Yes(Pl.clean(layout_in(p))):
  clean_core(Nat.mul(k, 10n), k, p, core_of(k, p, g))

# The rates, for every request
# ----------------------------

def add_nil(r: R.Rate) -> {R.add(r, R.Rate{0n, 0n}) == r : R.Rate}:
  match r:
    case R.Rate{+n, +p}:
      %Equal.sym(Nat, Nat.mul(p, 1n), p, A.mul_one(p)) :
        {R.Rate{Nat.add(Nat.mul(n, 1n), 0n), _} == R.Rate{n, p} : R.Rate}
      %Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)) :
        {R.Rate{Nat.add(_, 0n), p} == R.Rate{n, p} : R.Rate}
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {R.Rate{_, p} == R.Rate{n, p} : R.Rate}
      {==}

# Equal shares keep the order.
def share_le(a: R.Rate, b: R.Rate, +m: Nat, h: R.Le(a, b)) -> R.Le(M.share(a, m), M.share(b, m)):
  match a b:
    case R.Rate{+x, +p} R.Rate{+y, +q}:
      R.le_cast(Nat.mul(1n+m, Nat.mul(x, 1n+q)), Nat.mul(x, Nat.mul(1n+m, 1n+q)),
        Nat.mul(1n+m, Nat.mul(y, 1n+p)), Nat.mul(y, Nat.mul(1n+m, 1n+p)),
        R.mul_left(1n+m, x, 1n+q), R.mul_left(1n+m, y, 1n+p),
        R.le_mul_left(1n+m, Nat.mul(x, 1n+q), Nat.mul(y, 1n+p), h))

def positive(r: R.Rate) -> Data:
  Yes(Nat.is_lt(0n, R.num(r)))

def raised(a: R.Rate, b: R.Rate, pos: positive(a), h: R.Le(a, b)) -> positive(b):
  match a b:
    case R.Rate{+x, +p} R.Rate{+y, +q}:
      A.pos_of_mul_l(y, 1n+p, A.lt_le_trans(0n, Nat.mul(x, 1n+q), Nat.mul(y, 1n+p), A.mul_pos(x, 1n+q, pos, {==}), h))

def doubled(a: R.Rate, pos: positive(a)) -> positive(R.scale(2n, a)):
  match a:
    case R.Rate{+x, p}:
      A.mul_pos(2n, x, {==}, pos)

def shared_pos(a: R.Rate, -m: Nat, pos: positive(a)) -> positive(M.share(a, m)):
  match a:
    case R.Rate{x, p}:
      pos

def one_least(c: R.Rate, pos: positive(c)) -> Yes(B.minimal(1n, c)):
  match c:
    case R.Rate{x, p}:
      pos

def at_most_one(b: Bool) -> Yes(Nat.is_le(Nat.add(M.ones(b), 0n), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# One inlet that brings just what is used is enough (Law.enough).
def own(+w: R.Rate) -> Bool:
  Bool.and(R.is_le(w, w), Bool.and(B.minimal(1n, w), Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n)))

def own_ok(+w: R.Rate, pw: positive(w)) -> Yes(own(w)):
  %Equal.sym(Bool, R.is_le(w, w), True{}, R.refl(w)) :
    Yes(Bool.and(_, Bool.and(B.minimal(1n, w), Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))))
  %Equal.sym(Bool, B.minimal(1n, w), True{}, one_least(w, pw)) :
    Yes(Bool.and(_, Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n)))
  at_most_one(Bool.not(L.full(w)))

def rates_go(+cap_c: R.Rate, +cap_s: R.Rate, +w: R.Rate, +z: R.Rate, +c: R.Rate, +s: R.Rate,
  zz: {R.scale(2n, w) == z : R.Rate}, cc: R.Le(w, cap_c), cs: R.Le(z, cap_s), +pw: positive(w), +pz: positive(z), +wc: R.Le(w, c),
  +zs: R.Le(z, s)) -> Yes(rates_ok(cap_c, cap_s, w, c, s)):
  +ins = {[P.Inlet{0n, 0n, Game.East{}, M.Coal{}, w}, P.Inlet{0n, 0n, Game.East{}, M.Sand{}, z}] : +List<P.Inlet>}
  %Equal.sym(R.Rate, R.scale(2n, w), z, zz) :
    Yes(Bool.and(Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(_, cap_s), True{})),
      Bool.and(R.is_le(R.add(w, R.Rate{0n, 0n}), c), Bool.and(R.is_le(R.add(_, R.Rate{0n, 0n}), s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(Bool.and(R.is_le(w, R.add(w, R.Rate{0n, 0n})), Bool.and(B.minimal(1n, w),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))),
        Bool.and(R.is_le(_, R.add(_, R.Rate{0n, 0n})), Bool.and(B.minimal(1n, _),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(_))), 0n), 1n))))))
  %Equal.sym(R.Rate, R.add(w, R.Rate{0n, 0n}), w, add_nil(w)) :
    Yes(Bool.and(Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(z, cap_s), True{})),
      Bool.and(R.is_le(_, c), Bool.and(R.is_le(R.add(z, R.Rate{0n, 0n}), s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(Bool.and(R.is_le(w, _), Bool.and(B.minimal(1n, w),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))),
        Bool.and(R.is_le(z, R.add(z, R.Rate{0n, 0n})), Bool.and(B.minimal(1n, z),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(z))), 0n), 1n))))))
  %Equal.sym(R.Rate, R.add(z, R.Rate{0n, 0n}), z, add_nil(z)) :
    Yes(Bool.and(Bool.and(Bool.and(R.is_le(w, cap_c), Bool.and(R.is_le(z, cap_s), True{})),
      Bool.and(R.is_le(w, c), Bool.and(R.is_le(_, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(Bool.and(R.is_le(w, w), Bool.and(B.minimal(1n, w),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(w))), 0n), 1n))),
        Bool.and(R.is_le(z, _), Bool.and(B.minimal(1n, z),
          Nat.is_le(Nat.add(M.ones(Bool.not(L.full(z))), 0n), 1n))))))
  %Equal.sym(Bool, R.is_le(w, cap_c), True{}, cc) :
    Yes(Bool.and(Bool.and(Bool.and(_, Bool.and(R.is_le(z, cap_s), True{})),
      Bool.and(R.is_le(w, c), Bool.and(R.is_le(z, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(own(w), own(z))))
  %Equal.sym(Bool, R.is_le(z, cap_s), True{}, cs) :
    Yes(Bool.and(Bool.and(Bool.and(_, True{}),
      Bool.and(R.is_le(w, c), Bool.and(R.is_le(z, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))))),
      Bool.and(own(w), own(z))))
  %Equal.sym(Bool, R.is_le(w, c), True{}, wc) :
    Yes(Bool.and(Bool.and(_, Bool.and(R.is_le(z, s),
        Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{})))),
      Bool.and(own(w), own(z))))
  %Equal.sym(Bool, R.is_le(z, s), True{}, zs) :
    Yes(Bool.and(Bool.and(_, Bool.and(B.minimal(1n, c), Bool.and(B.minimal(1n, s), True{}))), Bool.and(own(w), own(z))))
  %Equal.sym(Bool, B.minimal(1n, c), True{}, one_least(c, raised(w, c, pw, wc))) :
    Yes(Bool.and(Bool.and(_, Bool.and(B.minimal(1n, s), True{})), Bool.and(own(w), own(z))))
  %Equal.sym(Bool, B.minimal(1n, s), True{}, one_least(s, raised(z, s, pz, zs))) :
    Yes(Bool.and(Bool.and(_, True{}), Bool.and(own(w), own(z))))
  %Equal.sym(Bool, own(w), True{}, own_ok(w, pw)) : Yes(Bool.and(_, own(z)))
  own_ok(z, pz)

# m copies' worth of units make what q wants: 20 a <= m 3 (1 + p).
def Covers(+q: R.Request, +m: Nat) -> Data:
  Yes(Nat.is_le(Nat.mul(R.num(Y.wanted(q)), 20n), Nat.mul(m, Nat.mul(3n, R.den(Y.wanted(q))))))

# If n copies of u units make it, one of n copies makes at most u units.
def capped(+a: Nat, +p: Nat, +m: Nat, +u: Nat,
  h: Yes(Nat.is_le(Nat.mul(a, 20n), Nat.mul(Nat.mul(1n+m, u), Nat.mul(3n, 1n+p))))) -> R.Le(M.share(R.Rate{a, p}, m), rate(u)):
  +b = {1n+p : Nat}
  +n = {1n+m : Nat}
  +mid = {Nat.mul(Nat.mul(3n, n), Nat.mul(u, b)) : Nat}
  R.le_cast(Nat.mul(a, 20n), Nat.mul(a, 20n), Nat.mul(Nat.mul(n, u), Nat.mul(3n, b)), Nat.mul(Nat.mul(3n, u), Nat.mul(n, b)), {==},
    Equal.trans(Nat, Nat.mul(Nat.mul(n, u), Nat.mul(3n, b)), mid, Nat.mul(Nat.mul(3n, u), Nat.mul(n, b)),
      (%A.mul_comm(n, 3n) : {Nat.mul(Nat.mul(n, u), Nat.mul(3n, b)) == Nat.mul(_, Nat.mul(u, b)) : Nat}
       R.mul_mid(n, u, 3n, b)),
      Equal.sym(Nat, Nat.mul(Nat.mul(3n, u), Nat.mul(n, b)), mid, R.mul_mid(3n, u, n, b))), h)

# Smelters are ten units each: 40 a <= n k 60 b, as Yield.Enough has it.
def tens(+n: Nat, +k: Nat, +b: Nat) -> {Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)) == Nat.mul(Nat.mul(Nat.mul(n, Nat.mul(k, 10n)), Nat.mul(3n, b)), 2n) : Nat}:
  +x = {Nat.mul(n, k) : Nat}
  %A.mul_assoc(n, k, 10n) : {Nat.mul(x, Nat.mul(60n, b)) == Nat.mul(Nat.mul(_, Nat.mul(3n, b)), 2n) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(x, 10n), Nat.mul(3n, b)), Nat.mul(x, Nat.mul(10n, Nat.mul(3n, b))), A.mul_assoc(x, 10n, Nat.mul(3n, b))) :
    {Nat.mul(x, Nat.mul(60n, b)) == Nat.mul(_, 2n) : Nat}
  %A.mul_assoc(10n, 3n, b) : {Nat.mul(x, Nat.mul(60n, b)) == Nat.mul(Nat.mul(x, _), 2n) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(x, Nat.mul(30n, b)), 2n), Nat.mul(x, Nat.mul(Nat.mul(30n, b), 2n)), A.mul_assoc(x, Nat.mul(30n, b), 2n)) :
    {Nat.mul(x, Nat.mul(60n, b)) == _ : Nat}
  %A.mul_comm(2n, Nat.mul(30n, b)) : {Nat.mul(x, Nat.mul(60n, b)) == Nat.mul(x, _) : Nat}
  %A.mul_assoc(2n, 30n, b) : {Nat.mul(x, Nat.mul(60n, b)) == Nat.mul(x, _) : Nat}
  {==}

def covers_of(q: R.Request, +n: Nat, +k: Nat, h: Y.Enough(q, Nat.mul(n, k))) -> Covers(q, Nat.mul(n, Nat.mul(k, 10n))):
  match q:
    case R.Request{R.Rate{+a, +p}, c, s}:
      +b = {1n+p : Nat}
      R.le_mul_cancel(Nat.mul(a, 20n), Nat.mul(Nat.mul(n, Nat.mul(k, 10n)), Nat.mul(3n, b)), 1n,
        R.le_cast(Nat.mul(a, 40n), Nat.mul(Nat.mul(a, 20n), 2n), Nat.mul(Nat.mul(n, k), Nat.mul(60n, b)),
          Nat.mul(Nat.mul(Nat.mul(n, Nat.mul(k, 10n)), Nat.mul(3n, b)), 2n),
          Equal.sym(Nat, Nat.mul(Nat.mul(a, 20n), 2n), Nat.mul(a, 40n), A.mul_assoc(a, 20n, 2n)), tens(n, k, b), h))

# The design for q
# ----------------

# A print as one of n copies that share q equally: its inlets bring what one
# copy uses.
def design_of(p: Print, +q: R.Request, +n: Nat) -> B.Design:
  made(p, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}), L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}))

# The print at place k.
def design(k: Nat, +q: R.Request, +n: Nat) -> B.Design:
  design_of(chosen(k), q, n)

def twice_share(w: R.Rate, -m: Nat) -> {R.scale(2n, M.share(w, m)) == M.share(R.scale(2n, w), m) : R.Rate}:
  match w:
    case R.Rate{a, p}:
      {==}

def capped_rate(w: R.Rate, +c: R.Rate, +s: R.Rate, +m: Nat, +u: Nat, h: Covers(R.Request{w, c, s}, Nat.mul(1n+m, u))) ->
    R.Le(M.share(w, m), rate(u)):
  match w:
    case R.Rate{+a, +p}:
      capped(a, p, m, u, h)

def Carries(+u: Nat, +p: Print) -> Type:
  R.Le(rate(u), first_cap(base_of(p))) & R.Le(R.scale(2n, rate(u)), second_cap(base_of(p)))

def legal_at(+u: Nat, +p: Print, caps: Carries(u, p), sound: Sound(p), +w: R.Rate, +c: R.Rate, +s: R.Rate, +m: Nat, +pw: positive(w), +wc: R.Le(w, c),
  +zs: R.Le(R.scale(2n, w), s), +h: Covers(R.Request{w, c, s}, Nat.mul(1n+m, u))) ->
    Yes(L.legal(made(p, M.share(w, m), R.scale(2n, M.share(w, m))), R.Request{M.share(w, m), M.share(c, m), M.share(s, m)})):
  (cc, cs) = caps
  +v = {M.share(w, m) : R.Rate}
  +top = {capped_rate(w, c, s, m, u, h) : R.Le(M.share(w, m), rate(u))}
  +pv = {shared_pos(w, m, pw) : positive(M.share(w, m))}
  +c1 = {first_cap(base_of(p)) : R.Rate}
  +c2 = {second_cap(base_of(p)) : R.Rate}
  sound(v, M.share(c, m), M.share(s, m),
    rates_go(c1, c2, v, R.scale(2n, v), M.share(c, m), M.share(s, m), {==}, R.trans(v, rate(u), c1, top, cc),
      R.trans(R.scale(2n, v), R.scale(2n, rate(u)), c2, R.scale_mono(2n, v, rate(u), top), cs),
      pv, doubled(v, pv), share_le(w, c, m, wc),
      %Equal.sym(R.Rate, R.scale(2n, M.share(w, m)), M.share(R.scale(2n, w), m), twice_share(w, m)) :
        R.Le(_, M.share(s, m))
      share_le(R.scale(2n, w), s, m, zs)))

# No copies make nothing.
def no_copies(w: R.Rate, -c: R.Rate, -s: R.Rate, pw: positive(w), h: Covers(R.Request{w, c, s}, 0n)) -> Empty:
  match w:
    case R.Rate{0n, p}:
      A.false_true(pw)
    case R.Rate{1n+a, p}:
      A.false_true(h)

def pred_of(+m: Nat) -> {Nat.sub(1n+m, 1n) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      {==}

def legal_from(+u: Nat, +p: Print, caps: Carries(u, p), sound: Sound(p), q: R.Request, n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q),
  +enough: Covers(q, Nat.mul(n, u))) -> Yes(L.legal(design_of(p, q, n), M.split(q, Nat.sub(n, 1n)))):
  match q n:
    case R.Request{+w, +c, +s} 0n:
      Empty.absurd(Yes(L.legal(design_of(p, R.Request{w, c, s}, 0n), M.split(R.Request{w, c, s}, Nat.sub(0n, 1n)))),
        no_copies(w, c, s, want, enough))
    case R.Request{+w, +c, +s} 1n++m:
      (+wc, +zs) = fit
      %Equal.sym(Nat, Nat.sub(1n+m, 1n), m, pred_of(m)) :
        Yes(L.legal(made(p, L.use(M.split(R.Request{w, c, s}, _), M.Coal{}), L.use(M.split(R.Request{w, c, s}, _), M.Sand{})),
          M.split(R.Request{w, c, s}, _)))
      legal_at(u, p, caps, sound, w, c, s, m, want, wc, zs, enough)

# For any print with Core, every request that wants something and has the coal
# and sand for it, and any number of copies that makes enough.
law legal_core:
  for +u: Nat
  for +m: Nat
  for +p: Print
  for g: Core(u, m, p)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Covers(q, Nat.mul(n, u))
  Yes(L.legal(design_of(p, q, n), M.split(q, Nat.sub(n, 1n))))

def legal_core(u, m, p, g, q, n, want, fit, enough):
  (a, t1) = g
  (c, t2) = t1
  (r, t3) = t2
  (b, t4) = t3
  (caps, t5) = t4
  (lit, sound) = t5
  legal_from(u, p, caps, sound, q, n, want, fit, enough)

# With Good: any number of copies that holds enough smelters.
law legal_good:
  for +k: Nat
  for +p: Print
  for g: Good(k, p)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Y.Enough(q, Nat.mul(n, k))
  Yes(L.legal(design_of(p, q, n), M.split(q, Nat.sub(n, 1n))))

def legal_good(k, p, g, q, n, want, fit, enough):
  legal_core(Nat.mul(k, 10n), k, p, core_of(k, p, g), q, n, want, fit, covers_of(q, n, k, enough))

# The same for the table.
law legal:
  for +k: Nat
  for +q: R.Request
  for +n: Nat
  for +ok: Yes(listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +enough: Covers(q, Nat.mul(n, units_at(k)))
  Yes(L.legal(design(k, q, n), M.split(q, Nat.sub(n, 1n))))

def legal(k, q, n, ok, want, fit, enough):
  legal_core(units_at(k), smelters_at(k), chosen(k), core(k, ok), q, n, want, fit, enough)

# A request for nothing has no legal design at all, whatever the copies, so
# Wants can't be dropped above, and nothing meets Law.works for it.
law idle_never:
  for +q: R.Request
  for +d: B.Design
  for +m: Nat
  for none: Yes(Nat.is_eq(R.num(Y.wanted(q)), 0n))
  for ok: Yes(L.legal(d, M.split(q, m)))
  Empty

def idle_never(q, d, m, none, ok):
  match q:
    case R.Request{+w, +c, +s}:
      +a = {M.split(R.Request{w, c, s}, m) : R.Request}
      +ins = {L.inlets(d) : +List<P.Inlet>}
      +u = {M.share(w, m) : R.Rate}
      +rest = Bool.and(B.minimal(B.inlets_of(ins, M.Coal{}), u), Nat.is_le(L.slack(ins, M.Coal{}), 1n))
      refused(B.minimal(B.inlets_of(ins, M.Coal{}), u),
        M.left(B.minimal(B.inlets_of(ins, M.Coal{}), u), Nat.is_le(L.slack(ins, M.Coal{}), 1n),
          M.right(R.is_le(u, P.total(ins, M.Coal{})), rest,
            M.left(L.enough(ins, M.Coal{}, u), L.enough(ins, M.Sand{}, L.use(a, M.Sand{})),
              M.right(B.legal(d, a), Bool.and(L.enough(ins, M.Coal{}, u), L.enough(ins, M.Sand{}, L.use(a, M.Sand{}))), ok)))),
        no_share(w, m, B.inlets_of(ins, M.Coal{}), none))

# The numbers and the file
# ------------------------

def layout(k: Nat) -> B.Layout:
  layout_in(chosen(k))

def area_at(k: Nat) -> Nat:
  area_in(chosen(k))

def cost_at(k: Nat) -> Nat:
  cost_in(chosen(k))

def in_range(+k: Nat, +ok: Yes(listed(k))) -> Yes(File.in_range(layout(k))):
  in_range_core(units_at(k), smelters_at(k), chosen(k), core(k, ok))

def clean(+k: Nat, +ok: Yes(listed(k))) -> Yes(Pl.clean(layout(k))):
  clean_core(units_at(k), smelters_at(k), chosen(k), core(k, ok))

# The file holds the print's tiles exactly, and pasting it on clear ground
# builds them, with no link added, dropped or turned (BlockPlace.clean).
law file:
  for +k: Nat
  for +ok: Yes(listed(k))
  {File.decode(File.encode(layout(k))) == Some{layout(k)} : File.Print()} & {Pl.built(layout(k)) == layout(k) : B.Layout}

def file(k, ok):
  (File.round(layout(k), in_range(k, ok)), Pl.built_same(layout(k), clean(k, ok)))

law file_tiles:
  for +k: Nat
  for +q: R.Request
  for +n: Nat
  for +ok: Yes(listed(k))
  {B.tiles_of(design(k, q, n)) == File.tiles(layout(k)) : +List<B.Tile>}

def file_tiles(k, q, n, ok):
  +c = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +s = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  Equal.trans(+List<B.Tile>, B.tiles_of(made(chosen(k), c, s)), B.tiles_of(base_of(chosen(k))), File.tiles(layout_in(chosen(k))),
    tiles_free(chosen(k), c, s), tiles_held(chosen(k)))

# The numbers of the table, for every request and number of copies.
law numbers:
  for +k: Nat
  for +q: R.Request
  for +n: Nat
  for +ok: Yes(listed(k))
  {F.area(design(k, q, n)) == area_at(k) : Nat} & ({F.cost(design(k, q, n)) == cost_at(k) : Nat} &
    {Y.powered(design(k, q, n)) == smelters_at(k) : Nat})

def numbers(k, q, n, ok):
  +c = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +s = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  (area_core(units_at(k), smelters_at(k), chosen(k), core(k, ok), c, s), (cost_core(units_at(k), smelters_at(k), chosen(k), core(k, ok), c, s),
    powered_core(units_at(k), smelters_at(k), chosen(k), core(k, ok), c, s)))

# Serves
# ------

# The row of place k. For k up to 10 it is F.row(k, area_at(k)).
def row_at(k: Nat) -> F.Row:
  +j = k
  F.part(units_at(j), area_at(j))

# The table in use. At equal score and copies the earlier row is taken.
def more_prints() -> +List<F.Row>:
  [F.row(2n, area_at(2n)), F.row(3n, area_at(3n)), F.row(4n, area_at(4n)), F.row(5n, area_at(5n)),
    F.row(6n, area_at(6n)), F.row(7n, area_at(7n)), F.row(8n, area_at(8n)), F.row(9n, area_at(9n)), F.row(10n, area_at(10n)),
    F.part(53n, area_at(11n))]

def prints() -> +List<F.Row>:
  F.row(1n, area_at(1n)) <> more_prints()

# The place of the print with u units: no two have the same.
def place_go(n: Nat, +k: Nat, +u: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+m:
      either(Nat.is_eq(u, units_at(k)), k, place_go(m, 1n+k, u))

def place(r: F.Row) -> Nat:
  place_go(11n, 1n, F.holds(r))

def place_back(k: Nat, ok: Yes(listed(k))) -> {place(row_at(k)) == k : Nat}:
  match k:
    case 0n:
      Empty.absurd({place(row_at(0n)) == 0n : Nat}, A.false_true(ok))
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n+r:
      Empty.absurd({place(row_at(12n+r)) == 12n+r : Nat}, A.false_true(ok))

# The least number of copies of a print of u units that makes what q wants.
def times(+u: Nat, +q: R.Request) -> Nat:
  F.ceil(F.units(q), A.pred(u))

def copies(+k: Nat, +q: R.Request) -> Nat:
  times(units_at(k), q)

def held(w: R.Rate, -c: R.Rate, -s: R.Rate, +j: Nat, pw: positive(w)) ->
    Covers(R.Request{w, c, s}, Nat.mul(F.ceil(F.units(R.Request{w, c, s}), j), 1n+j)):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(Covers(R.Request{R.Rate{0n, p}, c, s},
        Nat.mul(F.ceil(F.units(R.Request{R.Rate{0n, p}, c, s}), j), 1n+j)), A.false_true(pw))
    case R.Rate{1n++a, +p}:
      +x = {Nat.mul(1n+a, 20n) : Nat}
      +K = {F.ceil(x, F.thrice(p)) : Nat}
      A.le_trans(x, Nat.mul(K, 1n+F.thrice(p)), Nat.mul(Nat.mul(F.ceil(K, j), 1n+j), 1n+F.thrice(p)),
        F.ceil_enough(x, F.thrice(p)),
        A.mul_le_mul_r(K, Nat.mul(F.ceil(K, j), 1n+j), 1n+F.thrice(p), F.ceil_enough(K, j)))

def times_enough(u: Nat, q: R.Request, pu: Yes(Nat.is_lt(0n, u)), want: Y.Wants(q)) -> Covers(q, Nat.mul(times(u, q), u)):
  match u q:
    case 0n _:
      Empty.absurd(Covers(q, Nat.mul(times(0n, q), 0n)), A.false_true(pu))
    case 1n++j R.Request{w, c, s}:
      held(w, c, s, j, want)

def units_pos(k: Nat, ok: Yes(listed(k))) -> Yes(Nat.is_lt(0n, units_at(k))):
  match k:
    case 0n:
      ok
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n+r:
      {==}

law copies_enough:
  for +k: Nat
  for q: R.Request
  for ok: Yes(listed(k))
  for want: Y.Wants(q)
  Covers(q, Nat.mul(copies(k, q), units_at(k)))

def copies_enough(k, q, ok, want):
  times_enough(units_at(k), q, units_pos(k, ok), want)

# What is left to prove of a print of u units: it runs, and it goes on at every
# supply the outside may offer.
def RunsAt(+u: Nat, +p: Print, +q: R.Request) -> Type:
  L.runs(L.Filed{}, q, design_of(p, q, times(u, q)), times(u, q)) &
    L.keeps(L.Filed{}, q, design_of(p, q, times(u, q)), times(u, q))

# For the print at place k.
def Runs(+k: Nat, +q: R.Request) -> Type:
  RunsAt(units_at(k), chosen(k), q)

# For any full print of k smelters.
def RunsOf(+k: Nat, +p: Print, +q: R.Request) -> Type:
  RunsAt(Nat.mul(k, 10n), p, q)

# Any print with Core serves q as the row for its rate and area, once it runs.
# It need not be the table's.
law served_core:
  for +u: Nat
  for +m: Nat
  for +p: Print
  for g: Core(u, m, p)
  for +pu: Yes(Nat.is_lt(0n, u))
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: RunsAt(u, p, q)
  F.Served(F.loose, q, F.part(u, area_in(p)))

def served_core(u, m, p, g, pu, q, want, fit, run):
  (a, t1) = g
  (c, t2) = t1
  (r, t3) = t2
  (b, t4) = t3
  (caps, t5) = t4
  (lit, sound) = t5
  +n = {times(u, q) : Nat}
  +coal = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +sand = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  (design_of(p, q, n), (area_from(p, a, coal, sand),
    (legal_from(u, p, caps, sound, q, n, want, fit, times_enough(u, q, pu, want)), run)))

# The same for a full print with Good.
law served_good:
  for +k: Nat
  for +p: Print
  for g: Good(k, p)
  for +pk: Yes(Nat.is_lt(0n, k))
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: RunsOf(k, p, q)
  F.Served(F.loose, q, F.row(k, area_in(p)))

def served_good(k, p, g, pk, q, want, fit, run):
  served_core(Nat.mul(k, 10n), k, p, core_of(k, p, g), A.mul_pos(k, 10n, pk, {==}), q, want, fit, run)

law served:
  for +k: Nat
  for +q: R.Request
  for +ok: Yes(listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for run: Runs(k, q)
  F.Served(F.loose, q, row_at(k))

def served(k, q, ok, want, fit, run):
  served_core(units_at(k), smelters_at(k), chosen(k), core(k, ok), units_pos(k, ok), q, want, fit, run)

def Found(-r: F.Row) -> Type:
  &k:Nat -> Yes(listed(k)) & {row_at(k) == r : F.Row}

def back(+k: Nat, ok: Yes(listed(k)), -r: F.Row, e: {r == row_at(k) : F.Row}) -> Found(r):
  (k, ok, Equal.sym(F.Row, r, row_at(k), e))

# Every row of the table is one of the places.
def find(-r: F.Row, i: F.Member(r, prints())) -> Found(r):
  match i:
    case Inl{e}:
      back(1n, {==}, r, e)
    case Inr{Inl{e}}:
      back(2n, {==}, r, e)
    case Inr{Inr{Inl{e}}}:
      back(3n, {==}, r, e)
    case Inr{Inr{Inr{Inl{e}}}}:
      back(4n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inl{e}}}}}:
      back(5n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}:
      back(6n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}:
      back(7n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}:
      back(8n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}}:
      back(9n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}}}:
      back(10n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{e}}}}}}}}}}}:
      back(11n, {==}, r, e)
    case Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{no}}}}}}}}}}}:
      Empty.absurd(Found(r), no)

def serve_row(-Works: F.Rule(), +q: R.Request, each: @k:Nat -> Yes(listed(k)) -> F.Served(Works, q, row_at(k)),
  -r: F.Row, found: Found(r)) -> F.Served(Works, q, r):
  (+k, good) = found
  (+ok, same) = good
  %same : F.Served(Works, q, _)
  each(k, ok)

# Final.Serves from each row by itself, so a row may be served by a print that
# is not the table's (served_core) if its rate and area are the same.
law serves_each:
  for -Works: F.Rule()
  for +q: R.Request
  for each: @k:Nat -> Yes(listed(k)) -> F.Served(Works, q, row_at(k))
  F.Serves(Works, q, prints())

def serves_each(Works, q, each):
  r => i => serve_row(Works, q, each, r, find(r, i))

# Final.Serves for the table, from Runs of each print alone.
law serves:
  for +q: R.Request
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for runs: @k:Nat -> Yes(listed(k)) -> Runs(k, q)
  F.Serves(F.loose, q, prints())

def row_run(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q), runs: @k:Nat -> Yes(listed(k)) -> Runs(k, q),
  +k: Nat, +ok: Yes(listed(k))) -> F.Served(F.loose, q, row_at(k)):
  served(k, q, ok, want, fit, runs(k, ok))

def serves(q, want, fit, runs):
  serves_each(F.loose, q, k => ok => row_run(q, want, fit, runs, k, ok))
