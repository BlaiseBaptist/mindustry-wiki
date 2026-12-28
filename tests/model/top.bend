import Base
import ../../model/Arith.bend as A
import ../../model/Blocks.bend as B
import ../../model/Files.bend as W
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as X
import ../../model/Top.bend as Top
import ../../model/Yield.bend as Y

# Checked by --verdict.

# Which limits are asked for
# --------------------------

def mark(b: Bool, x: Nat, xs: +List<Nat>) -> +List<Nat>:
  match b:
    case True{}:
      x <> xs
    case False{}:
      xs

def row_of(+K: Nat, n: Nat, +m: Nat) -> +List<Nat>:
  match n:
    case 0n:
      []
    case 1n++j:
      mark(Top.asked(K, m), Nat.add(Nat.mul(100n, m), Top.room(K, m)), row_of(K, j, 1n+m))

# 100 j + the area asked for, for j = 0 to 29.
def none_1() -> {row_of(1n, 30n, 0n) == [] : +List<Nat>}:
  {==}

def none_2() -> {row_of(2n, 30n, 0n) == [] : +List<Nat>}:
  {==}

def rooms_3() -> {row_of(3n, 30n, 0n) == [318n] : +List<Nat>}:
  {==}

def rooms_4() -> {row_of(4n, 30n, 0n) == [424n] : +List<Nat>}:
  {==}

def rooms_5() -> {row_of(5n, 30n, 0n) == [528n] : +List<Nat>}:
  {==}

def rooms_6() -> {row_of(6n, 30n, 0n) == [635n] : +List<Nat>}:
  {==}

def rooms_7() -> {row_of(7n, 30n, 0n) == [740n] : +List<Nat>}:
  {==}

def rooms_8() -> {row_of(8n, 30n, 0n) == [845n] : +List<Nat>}:
  {==}

def rooms_9() -> {row_of(9n, 30n, 0n) == [954n] : +List<Nat>}:
  {==}

def rooms_10() -> {row_of(10n, 30n, 0n) == [525n, 1060n] : +List<Nat>}:
  {==}

def none_11() -> {row_of(11n, 30n, 0n) == [] : +List<Nat>}:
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

# Of the limits asked for at K = 3, m = 3 is the only one.
def only_three(m: Nat, y: Top.Yes(Top.asked(3n, m)), three: Top.Room(3n, 18n)) -> Top.Room(m, Top.room(3n, m)):
  match m:
    case 0n:
      Empty.absurd(Top.Room(0n, Top.room(3n, 0n)), A.false_true(y))
    case 1n:
      Empty.absurd(Top.Room(1n, Top.room(3n, 1n)), A.false_true(y))
    case 2n:
      Empty.absurd(Top.Room(2n, Top.room(3n, 2n)), A.false_true(y))
    case 3n:
      three
    case 4n:
      Empty.absurd(Top.Room(4n, Top.room(3n, 4n)), A.false_true(y))
    case 5n:
      Empty.absurd(Top.Room(5n, Top.room(3n, 5n)), A.false_true(y))
    case 6n:
      Empty.absurd(Top.Room(6n, Top.room(3n, 6n)), A.false_true(y))
    case 7n:
      Empty.absurd(Top.Room(7n, Top.room(3n, 7n)), A.false_true(y))
    case 8n:
      Empty.absurd(Top.Room(8n, Top.room(3n, 8n)), A.false_true(y))
    case 9n:
      Empty.absurd(Top.Room(9n, Top.room(3n, 9n)), A.false_true(y))
    case 10n:
      Empty.absurd(Top.Room(10n, Top.room(3n, 10n)), A.false_true(y))
    case 11n:
      Empty.absurd(Top.Room(11n, Top.room(3n, 11n)), A.false_true(y))
    case 12n:
      Empty.absurd(Top.Room(12n, Top.room(3n, 12n)), A.false_true(y))
    case 13n:
      Empty.absurd(Top.Room(13n, Top.room(3n, 13n)), A.false_true(y))
    case 14n:
      Empty.absurd(Top.Room(14n, Top.room(3n, 14n)), A.false_true(y))
    case 15n+j:
      Empty.absurd(Top.Room(15n+j, Top.room(3n, 15n+j)), A.false_true(y))

def Rooms(+q: R.Request) -> Type:
  Top.Rooms(F.needed(q))

# Which print is picked when q needs K smelters.
def picks_3() -> {Top.best_row(F.prints(), 3n) == F.row(3n, 18n) : F.Row}:
  {==}

def picks_10() -> {Top.best_row(F.prints(), 10n) == F.row(10n, 60n) : F.Row}:
  {==}

# Two copies of the print for 6.
def picks_11() -> {Top.best_row(F.prints(), 11n) == F.row(6n, 35n) : F.Row}:
  {==}

# Any request that needs three smelters: certain, given its run and the one
# limit for 3. The kernel has no fuel for a whole verdict of a concrete request.
def three_sure(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, fit: Supply.Fits(F.ask(a, p, c, s)),
    +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}, run: X.Runs(3n, F.ask(a, p, c, s)), three: Top.Room(3n, 18n)) ->
    F.Certain(F.loose, F.ask(a, p, c, s)):
  Top.sure(3n, {==}, a, p, c, s, fit, need, run, m => y => only_three(m, y, three))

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
