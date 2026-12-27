import Base
import ../../model/Best.bend as B
import ../../model/Msch.bend as Msch
import ../../model/Place.bend as P
import ../../model/Rate.bend as R

# Checked by --verdict.

# w silicon per second, from exactly enough coal (w) and sand (2 w).
def fed(w: R.Rate) -> R.Request:
  match w:
    case R.Rate{+n, +p}:
      R.Request{R.Rate{n, p}, R.Rate{n, p}, R.Rate{Nat.mul(2n, n), p}}

def one_and_half() -> R.Rate:
  R.Rate{3n, 1n}

def two() -> R.Rate:
  R.Rate{2n, 0n}

def three() -> R.Rate:
  R.Rate{3n, 0n}

def nothing() -> R.Rate:
  R.Rate{0n, 0n}

# 1.5 silicon from 1 coal and 3 sand per second: too little coal.
def starved() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{1n, 0n}, R.Rate{3n, 0n}}

# The least counts: one smelter makes 1.5 silicon per second.
def copies_one_and_half() -> {B.copies(fed(one_and_half())) == 1n : Nat}:
  {==}

def copies_two() -> {B.copies(fed(two())) == 2n : Nat}:
  {==}

def copies_three() -> {B.copies(fed(three())) == 2n : Nat}:
  {==}

def copies_nothing() -> {B.copies(fed(nothing())) == 1n : Nat}:
  {==}

# The counts meet the bound 40 num <= n den, and one fewer copy does not.
def enough_two() -> B.Enough(fed(two()), 2n):
  {==}

def short_two() -> {Nat.is_le(Nat.mul(R.num(R.per_tick(two())), 40n), Nat.mul(1n, R.den(R.per_tick(two())))) == False{} : Bool}:
  {==}

def enough_three() -> B.Enough(fed(three()), 2n):
  {==}

def short_three() -> {Nat.is_le(Nat.mul(R.num(R.per_tick(three())), 40n), Nat.mul(1n, R.den(R.per_tick(three())))) == False{} : Bool}:
  {==}

# The theorem, instantiated with the facts as parameters.
def best(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound(), +q: R.Request) -> B.Answer(q) | B.Unserved(q):
  B.best(one_oven, seed, bound, q)

# How many copies the answer deploys; None when nothing serves q.
def count(-q: R.Request, r: B.Answer(q) | B.Unserved(q)) -> Maybe<&2, Nat>:
  match r:
    case Inl{a}:
      (x, rest) = a
      (n, more) = rest
      Some{n}
    case Inr{no}:
      None{}

def best_one_and_half(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound()) ->
    {count(fed(one_and_half()), best(one_oven, seed, bound, fed(one_and_half()))) == Some{1n} : Maybe<&2, Nat>}:
  {==}

def best_two(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound()) ->
    {count(fed(two()), best(one_oven, seed, bound, fed(two()))) == Some{2n} : Maybe<&2, Nat>}:
  {==}

def best_three(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound()) ->
    {count(fed(three()), best(one_oven, seed, bound, fed(three()))) == Some{2n} : Maybe<&2, Nat>}:
  {==}

def best_nothing(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound()) ->
    {count(fed(nothing()), best(one_oven, seed, bound, fed(nothing()))) == Some{1n} : Maybe<&2, Nat>}:
  {==}

def best_starved(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound()) ->
    {count(starved(), best(one_oven, seed, bound, starved())) == None{} : Maybe<&2, Nat>}:
  {==}

# The 0 silicon answer needs no fact at all: a single conveyor, area 1, cost 1.
def zero_answer() -> B.Answer(fed(nothing())):
  B.zero(0n, R.Rate{0n, 0n}, R.Rate{0n, 0n})

# The bytes it answers with are the encoded print, and they decode back to it.
def answer_bytes(-q: R.Request, r: B.Answer(q) | B.Unserved(q)) -> Maybe<&2, +List<U32>>:
  match r:
    case Inl{a}:
      (x, rest) = a
      Some{x}
    case Inr{no}:
      None{}

def bytes_two(one_oven: B.OneOven(), seed: B.Seed(), bound: B.TrialBound()) ->
    {answer_bytes(fed(two()), best(one_oven, seed, bound, fed(two()))) == Some{Msch.encode(B.oven())} : Maybe<&2, +List<U32>>}:
  {==}

def oven_round() -> {Msch.seen(Msch.encode(B.oven())) == Some{B.oven()} : Msch.Print()}:
  Msch.seen_round(B.oven(), {==})

def belt_round() -> {Msch.seen(Msch.encode(B.belt())) == Some{B.belt()} : Msch.Print()}:
  Msch.seen_round(B.belt(), {==})

# The prints' measures.
def oven_area() -> {Nat.mul(P.w(B.oven()), P.h(B.oven())) == 8n : Nat}:
  {==}

def oven_cost() -> {P.items(B.oven()) == 66n : Nat}:
  {==}

def belt_area() -> {Nat.mul(P.w(B.belt()), P.h(B.belt())) == 1n : Nat}:
  {==}

def belt_cost() -> {P.items(B.belt()) == 1n : Nat}:
  {==}
