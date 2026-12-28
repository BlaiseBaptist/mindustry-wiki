import Base
import ../../model/Files.bend as W
import ../../model/Final.bend as F
import ../../model/Rate.bend as R
import ../../model/Table.bend as X
import ../../model/Top.bend as Top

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

# At its rate, 53 units, the Room asks for the 8x4's own area (tests/model/idle.bend).
def stands_53() -> {F.wins(plan_at(53n), F.Plan{X.area_at(11n), 1n}) == True{} : Bool}:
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
