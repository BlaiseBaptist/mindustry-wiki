import Base
import ../../model/Arith.bend as A
import ../../model/Behind.bend as H
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/SevenRuns.bend as Z
import ../../model/Table.bend as Tb
import ../../model/Timing.bend as T

# ---- A machine that only the third count explains ----
#
# It stands still for x ticks and then works for ever. Coal and sand are always
# at their marks (5), so by them alone nothing may stand still.

def next(x: Nat) -> Nat:
  match x:
    case 0n:
      0n
    case 1n+p:
      p

def work(x: Nat) -> Nat:
  match x:
    case 0n:
      1n
    case 1n+p:
      0n

def group(x: Nat) -> Nat:
  Nat.sub(3n, x)

def Small(x: Nat) -> Data:
  T.Le(x, 3n)

def turn(x: Nat, +i: Small(x)) ->
    Z.Turn3(~Nat, ~next, ~work, ~Unit, ~Unit, ~(e => g => x => Small(x)), ~(e => g => x => 5n), ~(e => g => x => 5n), ~(e => g => x => group(x)),
      ~(e => 1n), ~(e => 1n), ~(e => 5n), ~(e => 5n), ~(e => 4n), Unit{}, Unit{}, x):
  match x:
    case 0n:
      (Unit{}, ({==}, (Inr{{==}}, (Inr{{==}}, (Inl{Inl{{==}}}, Inl{Inl{{==}}})))))
    case 1n:
      (Unit{}, ({==}, (Inr{{==}}, (Inr{{==}}, (Inl{Inl{{==}}}, Inr{{==}})))))
    case 2n:
      (Unit{}, ({==}, (Inr{{==}}, (Inr{{==}}, (Inl{Inl{{==}}}, Inr{{==}})))))
    case 3n:
      (Unit{}, ({==}, (Inr{{==}}, (Inr{{==}}, (Inl{Inl{{==}}}, Inr{{==}})))))
    case 4n+p:
      Empty.absurd(Z.Turn3(~Nat, ~next, ~work, ~Unit, ~Unit, ~(e => g => x => Small(x)), ~(e => g => x => 5n), ~(e => g => x => 5n), ~(e => g => x => group(x)),
        ~(e => 1n), ~(e => 1n), ~(e => 5n), ~(e => 5n), ~(e => 4n), Unit{}, Unit{}, 4n+p), A.false_true(i))

def slow_start() -> H.Behind(~Nat, ~next, ~work, 1n, 1n, 5n, 3n):
  Z.three_marks(~Nat, ~next, ~work, ~Unit, ~Unit, ~(e => g => x => Small(x)), ~(e => g => x => 5n), ~(e => g => x => 5n), ~(e => g => x => group(x)),
    ~(e => 1n), ~(e => 1n), ~(e => 5n), ~(e => 5n), ~(e => 4n), ~(e => 5n),
    ~(+e => +g => +x => +i => turn(x, i)), ~(+e => {==}), ~(+e => {==}), ~(+e => {==}), Unit{}, Unit{}, 3n, {==})

# By coal and sand alone the first tick has no reason to stand still.
def no_reason(r: H.Reason(1n, 0n, 5n, 5n, 5n, 5n)) -> Empty:
  match r:
    case Inl{x}:
      A.false_true(x)
    case Inr{Inl{x}}:
      A.false_true(x)
    case Inr{Inr{x}}:
      A.false_true(x)

# ---- Feeds ----

def idle() -> B.Work:
  B.Work{[], [], [], 0n, False{}, False{}}

# A feed that brings nothing doesn't pass for one that brings 1.
def too_little(h: Z.Brought(60n, B.fill(B.Feed{None{}, Game.North{}, 0n, M.Coal{}, R.Rate{0n, 59n}}, [], B.tick_of(1n, True{}), 0n, idle()), 0n, 1n)) -> Empty:
  match h:
    case Inl{x}:
      A.false_true(x)
    case Inr{x}:
      A.false_true(x)

# Nobody takes the coal: at the cap the rest is lost, and the lemma says so.
def at_the_cap() -> Z.Brought(60n, B.fill(B.Feed{None{}, Game.North{}, 0n, M.Coal{}, R.Rate{10n, 59n}}, [], B.tick_of(1n, True{}), 300n, idle()), 300n, 10n):
  Inr{{==}}

# ---- The print ----

# The full rate of one copy, and a hundredth of a silicon a second.
def full() -> R.Request:
  R.Request{R.Rate{21n, 1n}, R.Rate{21n, 1n}, R.Rate{21n, 0n}}

def trickle() -> R.Request:
  R.Request{R.Rate{1n, 99n}, R.Rate{5n, 0n}, R.Rate{5n, 0n}}

def full_runs(a: Z.AllKeepUp(), b: Z.AllKeepUp()) -> Tb.Runs(7n, full()):
  Z.seven_runs(a, b, full(), {==}, ({==}, {==}))

def trickle_runs(a: Z.AllKeepUp(), b: Z.AllKeepUp()) -> Tb.Runs(7n, trickle()):
  Z.seven_runs(a, b, trickle(), {==}, ({==}, {==}))

# What must be shown covers no supply below the use.
def not_below(h: Z.Enough7(R.Rate{21n, 1n}, R.Rate{10n, 0n}, R.Rate{30n, 0n})) -> Empty:
  (a, b) = h
  (c, d) = a
  A.false_true(c)

def main() -> Unit:
  Unit{}
