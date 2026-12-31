import Base
import ../../model/Rate.bend as R
import ../../model/RuleClosed.bend as C
import ../../model/RuleCertain3.bend as Three
import ../../model/RuleNamed.bend as N

# 4.5 silicon a second from 4.5 coal and 9 sand: the 6x3, one copy, with nothing given.
def full() -> N.Best(R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}, Three.six_by_three(R.Rate{9n, 1n}), 18n, 1n):
  C.best_6x3(R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}, {==}, {==}, {==}, {==})

# The same from the law for all rates.
def full_again() -> N.Best(R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}, Three.six_by_three(R.Rate{9n, 1n}), 18n, 1n):
  C.answers_free(R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}, {==}, {==}, {==}, {==})
