import Base
import ../../model/FiveTurns.bend as F
import ../../model/Machine.bend as M
import ../../model/Timing.bend as T

# The numbers of the real unloader meet what the laws ask, in both timings:
# 17 visits for three items, 11 for two, and a rest after a move.

def exact_three() -> T.Le(Nat.mul(3n, T.val(60)), Nat.mul(17n, T.val(11))):
  F.round_three(11, 60, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==}, {==})

def exact_two() -> T.Le(Nat.mul(2n, T.val(60)), Nat.mul(11n, T.val(11))):
  F.round_two(11, 60, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==})

def exact_rest() -> T.Le(1n+Nat.mul(5n, T.val(11)), T.val(60)):
  F.round_rest(11, 60, ({==}, ({==}, ({==}, {==}))), {==})

def float_three() -> T.Le(Nat.mul(1n+F.top(True{}), T.val(11439011)), Nat.mul(17n, T.val(2097152))):
  F.round_three(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==}, {==})

def float_two() -> T.Le(Nat.mul(1n+F.top(False{}), T.val(11439011)), Nat.mul(11n, T.val(2097152))):
  F.round_two(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==}, {==}, {==})

def float_rest() -> T.Le(1n+Nat.mul(5n, T.val(2097152)), T.val(11439011)):
  F.round_rest(2097152, 11439011, ({==}, ({==}, ({==}, {==}))), {==})

# One visit fewer isn't enough for three steps, so 17 is the least.
def sixteen_short() -> T.Le(1n+Nat.mul(16n, T.val(11)), Nat.mul(3n, T.val(60))):
  {==}
