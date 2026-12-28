import Base
import ../../model/Arith.bend as A
import ../../model/Blocks.bend as B
import ../../model/Files.bend as W
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Place.bend as Pl
import ../../model/PortFacts.bend as Pf
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as X
import ../../model/Top.bend as Top
import ../../model/Yield.bend as Y
import ./law.bend as Filed

# Checked by --verdict.

# Which limits are asked for
# --------------------------
#
# All of Top.plan and Top.open depends on q through U = F.units(q) alone.

def plan_at(+U: Nat) -> F.Plan:
  F.offer(Top.best_row(X.prints(), U), U)

# The least area that a rival in c copies may have, from a up.
def least(fuel: Nat, b: Bool, +a: Nat, +best: F.Plan, +c: Nat) -> Nat:
  match fuel b:
    case 0n _:
      a
    case 1n+f True{}:
      a
    case 1n+f False{}:
      least(f, F.wins(best, F.Plan{1n+a, c}), 1n+a, best, c)

def ask_one(b: Bool, +a: Nat, +best: F.Plan, +c: Nat, rest: +List<F.Plan>) -> +List<F.Plan>:
  match b:
    case True{}:
      F.Plan{least(60n, F.wins(best, F.Plan{a, c}), a, best, c), c} <> rest
    case False{}:
      rest

def asks_go(n: Nat, +k: Nat, +best: F.Plan, +K: Nat) -> +List<F.Plan>:
  match n:
    case 0n:
      []
    case 1n+m:
      ask_one(F.open(~F.tight, best, K, k), F.tight(F.ceil(K, k)), best, 1n+k, asks_go(m, 1n+k, best, K))

# The Rooms for U units, among 1 to n copies: Plan{a, c} for "in c copies, at
# least a tiles". With 4 or more copies nothing is open for U up to 110.
def asks_at(+U: Nat, +n: Nat) -> +List<F.Plan>:
  asks_go(n, 0n, plan_at(U), F.ceil(U, 9n))

def asks_10() -> {asks_at(10n, 4n) == [] : +List<F.Plan>}:
  {==}

def asks_20() -> {asks_at(20n, 4n) == [] : +List<F.Plan>}:
  {==}

def asks_30() -> {asks_at(30n, 4n) == [F.Plan{X.area_at(3n), 1n}] : +List<F.Plan>}:
  {==}

def asks_40() -> {asks_at(40n, 4n) == [F.Plan{X.area_at(4n), 1n}] : +List<F.Plan>}:
  {==}

def asks_50() -> {asks_at(50n, 4n) == [F.Plan{X.area_at(5n), 1n}] : +List<F.Plan>}:
  {==}

# Six smelters: 32 tiles up to 53 units (7.95 a second), and 35 from 54 on.
def asks_51() -> {asks_at(51n, 4n) == [F.Plan{X.area_at(11n), 1n}] : +List<F.Plan>}:
  {==}

def asks_53() -> {asks_at(53n, 4n) == [F.Plan{X.area_at(11n), 1n}] : +List<F.Plan>}:
  {==}

def asks_54() -> {asks_at(54n, 4n) == [F.Plan{X.area_at(6n), 1n}] : +List<F.Plan>}:
  {==}

def asks_60() -> {asks_at(60n, 4n) == [F.Plan{X.area_at(6n), 1n}] : +List<F.Plan>}:
  {==}

def asks_100() -> {asks_at(100n, 4n) == [F.Plan{X.area_at(10n), 1n}, F.Plan{25n, 2n}] : +List<F.Plan>}:
  {==}

# Two copies of the 8x4 for 106 units, 15.9 a second: 76.8 in all.
def plan_106() -> {plan_at(106n) == F.Plan{X.area_at(11n), 2n} : F.Plan}:
  {==}

def asks_106() -> {asks_at(106n, 4n) == [F.Plan{77n, 1n}, F.Plan{X.area_at(11n), 2n}] : +List<F.Plan>}:
  {==}

# What kind of answer
# -------------------

type Shape is Data:
  Sure{}
  Between{}
  Limit{}
  Never{}
  Nothing{}

def kind(-q: R.Request, v: F.Verdict(F.loose, q)) -> Shape:
  match v:
    case Inl{x}:
      Sure{}
    case Inr{Inl{x}}:
      Between{}
    case Inr{Inr{Inl{x}}}:
      Limit{}
    case Inr{Inr{Inr{Inl{x}}}}:
      Never{}
    case Inr{Inr{Inr{Inr{x}}}}:
      Nothing{}

def kind_file(-m: W.Measure, -q: R.Request, v: W.Verdict(m, F.loose, q)) -> Shape:
  match v:
    case Inl{x}:
      Sure{}
    case Inr{Inl{x}}:
      Between{}
    case Inr{Inr{Inl{x}}}:
      Limit{}
    case Inr{Inr{Inr{Inl{x}}}}:
      Never{}
    case Inr{Inr{Inr{Inr{x}}}}:
      Nothing{}

def Rooms(+q: R.Request) -> Type:
  Top.Rooms(q)

# Which print is picked for U units.
def picks_30() -> {X.place(Top.best_row(X.prints(), 30n)) == 3n : Nat}:
  {==}

def picks_53() -> {X.place(Top.best_row(X.prints(), 53n)) == 11n : Nat}:
  {==}

def picks_54() -> {X.place(Top.best_row(X.prints(), 54n)) == 6n : Nat}:
  {==}

def picks_100() -> {X.place(Top.best_row(X.prints(), 100n)) == 10n : Nat}:
  {==}

def short() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{1n, 0n}, R.Rate{3n, 0n}}

def never(run: Top.Run(short()), rooms: Rooms(short())) -> {kind(short(), Top.top(short(), run, rooms)) == Never{} : Shape}:
  {==}

def idle() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{4n, 0n}}

def nothing(run: Top.Run(idle()), rooms: Rooms(idle())) -> {kind(idle(), Top.top(idle(), run, rooms)) == Nothing{} : Shape}:
  {==}

def nothing_file(+m: W.Measure, run: Top.Run(idle()), rooms: Rooms(idle())) ->
    {kind_file(m, idle(), Top.top_files(m, idle(), run, rooms)) == Nothing{} : Shape}:
  {==}

# Idle smelters
# -------------
#
# These designs have more powered smelters than their request needs. They show
# that the Rooms are not refuted by them, not that the Rooms are true.

# The filed 4x2 and two smelters that have power and no input: explore/shared/idle.bend
# of session shared.
def idle_two() -> B.Design:
  B.Design{B.Layout{8n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{4n, 0n}, Game.Link{6n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

# The request of the filed 4x2: it needs k smelters for k = 1.
def meant(+k: Nat) -> R.Request:
  R.Request{R.Rate{Nat.mul(3n, k), 1n}, R.Rate{Nat.mul(3n, k), 1n}, R.Rate{Nat.mul(3n, k), 0n}}

def idle_two_legal() -> {L.legal(idle_two(), meant(1n)) == True{} : Bool}:
  {==}

def idle_two_powered() -> {Y.powered(idle_two()) == 3n : Nat}:
  {==}

def idle_two_area() -> {F.area(idle_two()) == 16n : Nat}:
  {==}

# The form Room had before, with only the legal part of L.works.
def Counted(+m: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> F.Yes(L.legal(d, q)) -> {Y.powered(d) == m : Nat} -> F.Yes(Nat.is_le(a, F.area(d)))

# It is false: 3 powered smelters on 16 tiles.
def counted_false(old: Counted(3n, 18n)) -> Empty:
  A.false_true(%idle_two_area() : F.Yes(Nat.is_le(18n, _))
    old(meant(1n), idle_two(), idle_two_legal(), idle_two_powered()))

# Next, for k = 1 to 5, the filed print with one idle smelter beside it, and with
# as many as fit below 60 tiles (found by hand; more may fit). Their requests
# need k smelters, so in one copy a Room asks for the area a of the filed print.
# Tiles beside a print never make its box smaller, so idle smelters never get
# below a.

# d with more tiles, in a box of w by h.
def beside(d: B.Design, +w: Nat, +h: Nat, +more: +List<B.Tile>) -> B.Design:
  match d:
    case B.Design{B.Layout{w0, h0, tiles}, ins, outs, grid}:
      B.Design{B.Layout{w, h, List.append(&2, B.Tile, more, tiles)}, ins, outs, grid}

def shrunk(+a: Nat, +b: Nat, +c: Nat, +d: Nat, x: F.Yes(Nat.is_le(a, b)), y: F.Yes(Nat.is_le(d, c))) ->
    F.Yes(Nat.is_le(Nat.sub(a, c), Nat.sub(b, d))):
  A.le_trans(Nat.sub(a, c), Nat.sub(b, c), Nat.sub(b, d), Pf.sub_le_l(a, b, c, x), Pf.sub_le_r(b, d, c, y))

def widened(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat) -> F.Yes(Nat.is_le(F.area_of(b), F.area_of(B.widen(b, x, y, s)))):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      A.mul_le_mul(Nat.sub(r, l), Nat.sub(Nat.max(r, Nat.add(x, s)), Nat.min(l, x)),
        Nat.sub(t, o), Nat.sub(Nat.max(t, Nat.add(y, s)), Nat.min(o, y)),
        shrunk(r, Nat.max(r, Nat.add(x, s)), l, Nat.min(l, x), Pl.max_ge_l(r, Nat.add(x, s)), Pl.min_le_l(l, x)),
        shrunk(t, Nat.max(t, Nat.add(y, s)), o, Nat.min(o, y), Pl.max_ge_l(t, Nat.add(y, s)), Pl.min_le_l(o, y)))

def one_more(t: B.Tile, ts: +List<B.Tile>) -> F.Yes(Nat.is_le(F.area_of(B.bounds(ts)), F.area_of(B.bounds(t <> ts)))):
  match t ts:
    case B.Tile{+b, +x, +y, rot, item, to, links} Nil{}:
      A.zero_le(F.area_of(B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}))
    case B.Tile{+b, +x, +y, rot, item, to, links} Con{+u, +r}:
      widened(B.bounds(u <> r), x, y, B.size(b))

def many_more(more: +List<B.Tile>, +ts: +List<B.Tile>) ->
    F.Yes(Nat.is_le(F.area_of(B.bounds(ts)), F.area_of(B.bounds(List.append(&2, B.Tile, more, ts))))):
  match more:
    case Nil{}:
      A.le_refl(F.area_of(B.bounds(ts)))
    case Con{+t, +r}:
      A.le_trans(F.area_of(B.bounds(ts)), F.area_of(B.bounds(List.append(&2, B.Tile, r, ts))),
        F.area_of(B.bounds(t <> List.append(&2, B.Tile, r, ts))), many_more(r, ts), one_more(t, List.append(&2, B.Tile, r, ts)))

# For any design that covers a tiles and any tiles beside it, whatever has power.
law beside_stands:
  for +a: Nat
  for d: B.Design
  for +w: Nat
  for +h: Nat
  for +more: +List<B.Tile>
  for big: F.Yes(Nat.is_le(a, F.area(d)))
  F.Yes(Nat.is_le(a, F.area(beside(d, w, h, more))))

def beside_stands(a, d, w, h, more, big):
  match d:
    case B.Design{B.Layout{w0, h0, +tiles}, ins, outs, grid}:
      A.le_trans(a, F.area_of(B.bounds(tiles)), F.area_of(B.bounds(List.append(&2, B.Tile, more, tiles))), big, many_more(more, tiles))

# d is legal for q, has p powered smelters and s tiles, and its share needs j.
def Shows(+d: B.Design, +q: R.Request, p: Nat, s: Nat, j: Nat) -> Type:
  F.Yes(L.legal(d, M.split(q, 0n))) & ({Y.powered(d) == p : Nat} & ({F.area(d) == s : Nat} & {F.share_needs(q, 1n) == j : Nat}))

# p_4x2 with 1 idle smelter: 2 powered smelters on 12 tiles.
def one_1_print() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

def one_1_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []}]

def one_1() -> B.Design:
  beside(one_1_print(), 6n, 2n, one_1_more())

def one_1_shows() -> Shows(one_1(), Filed.p_4x2_ask(), 2n, 12n, 1n):
  ({==}, ({==}, ({==}, {==})))

def one_1_stands() -> F.Yes(Nat.is_le(X.area_at(1n), F.area(one_1()))):
  beside_stands(X.area_at(1n), one_1_print(), 6n, 2n, one_1_more(), {==})

# p_4x2 with 11 idle smelters: 12 powered smelters on 56 tiles.
def most_1_print() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{0n, 2n}, Game.Link{4n, 2n}, Game.Link{6n, 0n}, Game.Link{6n, 2n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

def most_1_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 8n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 10n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 12n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 4n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 10n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 12n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 8n, 2n, Game.East{}, None{}, None{}, [Game.Link{6n, 2n}, Game.Link{8n, 0n}, Game.Link{10n, 0n}, Game.Link{12n, 0n}, Game.Link{10n, 2n}, Game.Link{12n, 2n}]}]

def most_1() -> B.Design:
  beside(most_1_print(), 14n, 4n, most_1_more())

def most_1_shows() -> Shows(most_1(), Filed.p_4x2_ask(), 12n, 56n, 1n):
  ({==}, ({==}, ({==}, {==})))

def most_1_stands() -> F.Yes(Nat.is_le(X.area_at(1n), F.area(most_1()))):
  beside_stands(X.area_at(1n), most_1_print(), 14n, 4n, most_1_more(), {==})

# p_k2_cost127 with 1 idle smelter: 3 powered smelters on 16 tiles.
def one_2_print() -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 6n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

def one_2_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 6n, Game.East{}, None{}, None{}, []}]

def one_2() -> B.Design:
  beside(one_2_print(), 2n, 8n, one_2_more())

def one_2_shows() -> Shows(one_2(), Filed.p_k2_cost127_ask(), 3n, 16n, 2n):
  ({==}, ({==}, ({==}, {==})))

def one_2_stands() -> F.Yes(Nat.is_le(X.area_at(2n), F.area(one_2()))):
  beside_stands(X.area_at(2n), one_2_print(), 2n, 8n, one_2_more(), {==})

# p_k2_cost127 with 10 idle smelters: 12 powered smelters on 56 tiles.
def most_2_print() -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 6n}, Game.Link{0n, 8n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

def most_2_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 6n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 8n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 10n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 13n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 15n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 17n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 19n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 21n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 24n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 26n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 0n, 12n, Game.East{}, None{}, None{}, [Game.Link{0n, 8n}, Game.Link{0n, 10n}, Game.Link{0n, 13n}, Game.Link{0n, 15n}, Game.Link{0n, 17n}]},
   B.Tile{B.Node{}, 0n, 23n, Game.East{}, None{}, None{}, [Game.Link{0n, 17n}, Game.Link{0n, 19n}, Game.Link{0n, 21n}, Game.Link{0n, 24n}, Game.Link{0n, 26n}]}]

def most_2() -> B.Design:
  beside(most_2_print(), 2n, 28n, most_2_more())

def most_2_shows() -> Shows(most_2(), Filed.p_k2_cost127_ask(), 12n, 56n, 2n):
  ({==}, ({==}, ({==}, {==})))

def most_2_stands() -> F.Yes(Nat.is_le(X.area_at(2n), F.area(most_2()))):
  beside_stands(X.area_at(2n), most_2_print(), 2n, 28n, most_2_more(), {==})

# p_k3_6x3 with 1 idle smelter: 4 powered smelters on 24 tiles.
def one_3_print() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}, Game.Link{6n, 0n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

def one_3_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}]

def one_3() -> B.Design:
  beside(one_3_print(), 8n, 3n, one_3_more())

def one_3_shows() -> Shows(one_3(), Filed.p_k3_6x3_ask(), 4n, 24n, 3n):
  ({==}, ({==}, ({==}, {==})))

def one_3_stands() -> F.Yes(Nat.is_le(X.area_at(3n), F.area(one_3()))):
  beside_stands(X.area_at(3n), one_3_print(), 8n, 3n, one_3_more(), {==})

# p_k3_6x3 with 6 idle smelters: 9 powered smelters on 54 tiles.
def most_3_print() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}, Game.Link{6n, 0n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

def most_3_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 8n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 10n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 12n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 14n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 16n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 10n, 2n, Game.East{}, None{}, None{}, [Game.Link{6n, 0n}, Game.Link{8n, 0n}, Game.Link{10n, 0n}, Game.Link{12n, 0n}, Game.Link{14n, 0n}, Game.Link{16n, 0n}]}]

def most_3() -> B.Design:
  beside(most_3_print(), 18n, 3n, most_3_more())

def most_3_shows() -> Shows(most_3(), Filed.p_k3_6x3_ask(), 9n, 54n, 3n):
  ({==}, ({==}, ({==}, {==})))

def most_3_stands() -> F.Yes(Nat.is_le(X.area_at(3n), F.area(most_3()))):
  beside_stands(X.area_at(3n), most_3_print(), 18n, 3n, most_3_more(), {==})

# p_k4_6x4 with 1 idle smelter: 5 powered smelters on 32 tiles.
def one_4_print() -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{2n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 0n}]},
      B.Tile{B.Titanium{}, 7n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 7n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{5n, 3n, Game.North{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{7n, 3n, Game.East{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{4n, 3n, Game.North{}}],
    [Game.Link{6n, 2n}]}

def one_4_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}]

def one_4() -> B.Design:
  beside(one_4_print(), 8n, 4n, one_4_more())

def one_4_shows() -> Shows(one_4(), Filed.p_k4_6x4_ask(), 5n, 32n, 4n):
  ({==}, ({==}, ({==}, {==})))

def one_4_stands() -> F.Yes(Nat.is_le(X.area_at(4n), F.area(one_4()))):
  beside_stands(X.area_at(4n), one_4_print(), 8n, 4n, one_4_more(), {==})

# p_k4_6x4 with 7 idle smelters: 11 powered smelters on 56 tiles.
def most_4_print() -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 10n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 11n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 12n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 10n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 12n, 2n, Game.East{}, None{}, None{}, [Game.Link{8n, 0n}, Game.Link{8n, 2n}]},
      B.Tile{B.Titanium{}, 13n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 10n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 11n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 12n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 13n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{11n, 3n, Game.North{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{13n, 3n, Game.East{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{10n, 0n, Game.South{}},
     P.Outlet{10n, 3n, Game.North{}}],
    [Game.Link{12n, 2n}]}

def most_4_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 4n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 7n, 1n, Game.East{}, None{}, None{}, [Game.Link{8n, 0n}, Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{4n, 0n}, Game.Link{0n, 2n}, Game.Link{2n, 2n}, Game.Link{4n, 2n}, Game.Link{6n, 2n}]}]

def most_4() -> B.Design:
  beside(most_4_print(), 14n, 4n, most_4_more())

def most_4_shows() -> Shows(most_4(), Filed.p_k4_6x4_ask(), 11n, 56n, 4n):
  ({==}, ({==}, ({==}, {==})))

def most_4_stands() -> F.Yes(Nat.is_le(X.area_at(4n), F.area(most_4()))):
  beside_stands(X.area_at(4n), most_4_print(), 14n, 4n, most_4_more(), {==})

# p_k5_7x4 with 1 idle smelter: 6 powered smelters on 36 tiles.
def one_5_print() -> B.Design:
  B.Design{B.Layout{7n, 4n, [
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
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, R.Rate{15n, 1n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{15n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{3n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}]}

def one_5_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{5n, 0n}, Game.Link{7n, 1n}]}]

def one_5() -> B.Design:
  beside(one_5_print(), 9n, 4n, one_5_more())

def one_5_shows() -> Shows(one_5(), Filed.p_k5_7x4_ask(), 6n, 36n, 5n):
  ({==}, ({==}, ({==}, {==})))

def one_5_stands() -> F.Yes(Nat.is_le(X.area_at(5n), F.area(one_5()))):
  beside_stands(X.area_at(5n), one_5_print(), 9n, 4n, one_5_more(), {==})

# p_k5_7x4 with 5 idle smelters: 10 powered smelters on 52 tiles.
def most_5_print() -> B.Design:
  B.Design{B.Layout{7n, 4n, [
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
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, R.Rate{15n, 1n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{15n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{3n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}]}

def most_5_more() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 7n, 1n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 11n, 0n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 9n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Smelter{}, 11n, 2n, Game.East{}, None{}, None{}, []},
   B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{5n, 0n}, Game.Link{7n, 1n}, Game.Link{9n, 0n}, Game.Link{11n, 0n}, Game.Link{9n, 2n}, Game.Link{11n, 2n}]}]

def most_5() -> B.Design:
  beside(most_5_print(), 13n, 4n, most_5_more())

def most_5_shows() -> Shows(most_5(), Filed.p_k5_7x4_ask(), 10n, 52n, 5n):
  ({==}, ({==}, ({==}, {==})))

def most_5_stands() -> F.Yes(Nat.is_le(X.area_at(5n), F.area(most_5()))):
  beside_stands(X.area_at(5n), most_5_print(), 13n, 4n, most_5_more(), {==})

# A design with p powered smelters on fewer than a tiles refutes the old form.
def refutes(+d: B.Design, +q: R.Request, -p: Nat, -s: Nat, -j: Nat, -a: Nat, shows: Shows(d, q, p, s, j),
    no: {Nat.is_le(a, s) == False{} : Bool}, old: Counted(p, a)) -> Empty:
  (ok, rest) = shows
  (lit, rest) = rest
  (size, needs) = rest
  X.refused(Nat.is_le(a, s), (%size : F.Yes(Nat.is_le(a, _))
    old(M.split(q, 0n), d, ok, lit)), no)

# It is false for ten smelters too: 10 powered smelters on 52 tiles.
def counted_false_10() -> Counted(10n, 60n) -> Empty:
  refutes(most_5(), Filed.p_k5_7x4_ask(), 10n, 52n, 5n, 60n, most_5_shows(), {==})

# Six smelters on 32 tiles for 7.95 silicon a second, by session small
# (tests/model/smallsize.bend on claude/bend-small). It needs six smelters.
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

def k6_8x4_shows() -> Shows(k6_8x4(), k6_8x4_ask(), 6n, 32n, 6n):
  ({==}, ({==}, ({==}, {==})))

# It refutes the old form for six smelters.
def counted_false_6() -> Counted(6n, 35n) -> Empty:
  refutes(k6_8x4(), k6_8x4_ask(), 6n, 32n, 6n, 35n, k6_8x4_shows(), {==})

# Before this, Top asked for a tiles from every request that needs j smelters
# (claude/bend-final). That form is false for j = 6, a = 35 if the 8x4 works for
# its request: this with k6_8x4_shows. That it works is not proved.
def Every(+j: Nat, +a: Nat) -> Type:
  @q:R.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> F.Yes(Nat.is_lt(0n, n)) -> {F.share_needs(q, n) == j : Nat} ->
    L.works(q, d, n) -> F.Yes(Nat.is_le(a, F.area(d)))

def every_against(+d: B.Design, +q: R.Request, -p: Nat, -s: Nat, -j: Nat, -a: Nat, shows: Shows(d, q, p, s, j),
    want: Y.Wants(q), no: {Nat.is_le(a, s) == False{} : Bool}, works: L.works(q, d, 1n), every: Every(j, a)) -> Empty:
  (ok, rest) = shows
  (lit, rest) = rest
  (size, needs) = rest
  X.refused(Nat.is_le(a, s), (%size : F.Yes(Nat.is_le(a, _))
    every(q, d, 1n, want, {==}, needs, works)), no)

# The new form is not refuted by it: at its rate the Room asks for its own area.
def k6_8x4_units() -> {F.units(k6_8x4_ask()) == 53n : Nat}:
  {==}

def k6_8x4_stands() -> {F.wins(plan_at(53n), F.Plan{F.area(k6_8x4()), 1n}) == True{} : Bool}:
  {==}

# How Rooms are given: for a request of 60 units, one law about large shares, if
# only one copy is open.
def room_60(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.units(F.ask(a, p, c, s)) == 60n : Nat},
    big: Top.From(54n, X.area_at(6n)), +e: F.Yes(F.wins(Top.plan(F.ask(a, p, c, s)), F.Plan{X.area_at(6n), 1n}))) ->
    F.Room(F.loose, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)), 1n):
  Top.room_of(F.ask(a, p, c, s), 1n, X.area_at(6n), e,
    Top.area_from(F.ask(a, p, c, s), 0n, 54n, X.area_at(6n), {==},
      (%Equal.sym(Nat, F.units(F.ask(a, p, c, s)), 60n, need) : F.Yes(Nat.is_le(54n, F.ceil(_, 0n)))
       {==}), big))
