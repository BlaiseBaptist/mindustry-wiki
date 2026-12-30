import Base
import ../../model/Final.bend as F
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/RuleNamed.bend as N

# The named answers at the ends of their ranges, with exactly the coal and sand
# that is used.

def at(a: Nat, p: Nat) -> R.Rate:
  R.Rate{a, p}

# 3/2 a second: one 4x2.
def one_full() -> N.Best(R.Request{at(3n, 1n), at(3n, 1n), at(3n, 0n)}, N.four_by_two(at(3n, 1n)), 8n, 1n):
  N.best_one(at(3n, 1n), at(3n, 1n), at(3n, 0n), {==}, {==}, {==}, {==})

# 8/5 and 3 a second: one 2x6.
def two_least() -> N.Best(R.Request{at(8n, 4n), at(8n, 4n), at(16n, 4n)}, N.two_by_six(at(8n, 4n)), 12n, 1n):
  N.best_two(at(8n, 4n), at(8n, 4n), at(16n, 4n), {==}, {==}, {==}, {==})

def two_full() -> N.Best(R.Request{at(3n, 0n), at(3n, 0n), at(6n, 0n)}, N.two_by_six(at(3n, 0n)), 12n, 1n):
  N.best_two(at(3n, 0n), at(3n, 0n), at(6n, 0n), {==}, {==}, {==}, {==})

# 3/2 is not more than 3/2, however it is written.
def not_more(h: N.More(at(6n, 3n), at(3n, 1n))) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, h))
