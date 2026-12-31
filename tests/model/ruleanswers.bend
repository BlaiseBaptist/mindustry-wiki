import Base
import ../../model/Rate.bend as R
import ../../model/RuleAnswers.bend as Q
import ../../model/RuleNamed.bend as N

# Which print, at and just past each border.

def at(a: Nat, p: Nat) -> R.Rate:
  R.Rate{a, p}

def one() -> {[Q.smelters(at(1n, 9n)), Q.smelters(at(3n, 1n)), Q.smelters(at(16n, 9n)), Q.smelters(at(3n, 0n))] == [1n, 1n, 2n, 2n] : +List<Nat>}:
  {==}

def three() -> {[Q.smelters(at(31n, 9n)), Q.smelters(at(9n, 1n)), Q.smelters(at(46n, 9n)), Q.smelters(at(6n, 0n))] == [3n, 3n, 4n, 4n] : +List<Nat>}:
  {==}

def five() -> {[Q.smelters(at(61n, 9n)), Q.smelters(at(15n, 1n))] == [5n, 5n] : +List<Nat>}:
  {==}

def tiles() -> {[Q.tiles_for(at(1n, 0n)), Q.tiles_for(at(2n, 0n)), Q.tiles_for(at(4n, 0n)), Q.tiles_for(at(5n, 0n)), Q.tiles_for(at(7n, 0n))] == [8n, 12n, 18n, 24n, 28n] : +List<Nat>}:
  {==}

# Up to 3 silicon a second nothing has to be given: 2 a second with 2 coal and 4 sand.
def two_free() -> N.Best(R.Request{at(2n, 0n), at(2n, 0n), at(4n, 0n)}, N.two_by_six(at(2n, 0n)), 12n, 1n):
  Q.answers(at(2n, 0n), at(2n, 0n), at(4n, 0n), {==}, {==}, {==}, {==}, Unit{})
