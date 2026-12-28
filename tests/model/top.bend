import Base
import ../../model/Files.bend as W
import ../../model/Final.bend as F
import ../../model/Rate.bend as R
import ../../model/Table.bend as X
import ../../model/Top.bend as Top

# Checked by --verdict.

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
def picks_90() -> {X.place(Top.best_row(X.prints(), 90n)) == 3n : Nat}:
  {==}

def picks_151() -> {X.place(Top.best_row(X.prints(), 151n)) == 11n : Nat}:
  {==}

def picks_159() -> {X.place(Top.best_row(X.prints(), 159n)) == 11n : Nat}:
  {==}

def picks_160() -> {X.place(Top.best_row(X.prints(), 160n)) == 6n : Nat}:
  {==}

def picks_180() -> {X.place(Top.best_row(X.prints(), 180n)) == 6n : Nat}:
  {==}

def picks_300() -> {X.place(Top.best_row(X.prints(), 300n)) == 5n : Nat}:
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

# For 159 units, 7.95 a second, the Room asks for the 8x4's own area.
def stands_159() -> {F.wins(F.offer(Top.best_row(X.prints(), 159n), 159n), F.Plan{X.area_at(11n), 1n}) == True{} : Bool}:
  {==}

# How a Room is given: for a request of 180 units, a law about large shares.
def room_180(+a: Nat, +p: Nat, +c: R.Rate, +s: R.Rate, +need: {F.units(F.ask(a, p, c, s)) == 180n : Nat},
    big: Top.From(160n, X.area_at(6n)), +e: F.Yes(F.wins(Top.plan(F.ask(a, p, c, s)), F.Plan{X.area_at(6n), 1n}))) ->
    F.Room(F.loose, F.ask(a, p, c, s), Top.plan(F.ask(a, p, c, s)), 1n):
  Top.room_of(F.ask(a, p, c, s), 1n, X.area_at(6n), e,
    Top.area_from(F.ask(a, p, c, s), 0n, 160n, X.area_at(6n), {==},
      (%Equal.sym(Nat, F.units(F.ask(a, p, c, s)), 180n, need) : F.Yes(Nat.is_le(160n, F.ceil(_, 0n)))
       {==}), big))
