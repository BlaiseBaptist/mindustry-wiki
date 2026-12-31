import Base
import ../../model/Final.bend as F
import ../../model/Final46Low.bend as Low
import ../../model/LastAnyBuild.bend as Lb
import ../../model/Rate.bend as R
import ../../model/RuleAnswers.bend as Q
import ../../model/RuleCertain4.bend as Four
import ../../model/RuleNamed.bend as N
import ../../model/SwapFourBuilt.bend as Sf

# Final46 at single requests: what it promises of its own prints, with nothing left open.

def want(+w: R.Rate) -> R.Request:
  R.Request{w, w, R.scale(2n, w)}

# 5 silicon a second: the 6x4 meets the official law in every order.
def at_five() -> Lb.BuiltRule(want(R.Rate{5n, 0n}), Four.six_by_four(R.Rate{5n, 0n}), 1n):
  Sf.six_rule(R.Rate{5n, 0n}, R.Rate{5n, 0n}, R.Rate{10n, 0n}, {==}, {==}, {==}, {==})

# 6 a second, the most it is for.
def at_six() -> Lb.BuiltRule(want(R.Rate{6n, 0n}), Four.six_by_four(R.Rate{6n, 0n}), 1n):
  Sf.six_rule(R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}, {==}, {==}, {==}, {==})

# The bounds: 4.5 is not above 4.5, 6.5 is above 6.
def not_low() -> {R.is_le(R.Rate{9n, 1n}, R.Rate{9n, 1n}) == True{} : Bool}:
  {==}

def not_high() -> {R.is_le(R.Rate{13n, 1n}, R.Rate{6n, 0n}) == False{} : Bool}:
  {==}

# 1 and 4.5 a second, by the same test.
def at_one() -> Lb.BuiltRule(want(R.Rate{1n, 0n}), N.four_by_two(R.Rate{1n, 0n}), 1n):
  Low.low_rule(R.Rate{1n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}, {==}, {==}, {==}, {==})

def at_top() -> Lb.BuiltRule(want(R.Rate{9n, 1n}), Q.print_of(3n, R.Rate{9n, 1n}), 1n):
  Low.low_rule(R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.scale(2n, R.Rate{9n, 1n}), {==}, {==}, {==}, {==})

def tiles() -> {[Q.tiles_for(R.Rate{1n, 0n}), Q.tiles_for(R.Rate{3n, 0n}), Q.tiles_for(R.Rate{9n, 1n}), Q.tiles_for(R.Rate{5n, 0n}), Q.tiles_for(R.Rate{6n, 0n})] == [8n, 12n, 18n, 24n, 24n] : +List<Nat>}:
  {==}

def area() -> {F.area(Four.six_by_four(R.Rate{5n, 0n})) == 24n : Nat}:
  {==}
