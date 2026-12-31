import Base
import ../../model/Flow.bend as Flow
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/RuleCertain4.bend as C
import ../../model/RuleNamed.bend as N
import ../../model/Tight.bend as Tight

# The 6x4 at 6 silicon a second and at 23/5, with what is still open as arguments.

def full(tight: Tight.NoTight(), last: Flow.Last()) ->
    N.Best(R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}, C.six_by_four(R.Rate{6n, 0n}), 24n, 1n):
  C.best_6x4(tight, last, R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}, {==}, {==}, {==}, {==})

def least(tight: Tight.NoTight(), last: Flow.Last()) ->
    N.Best(R.Request{R.Rate{23n, 4n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}}, C.six_by_four(R.Rate{23n, 4n}), 24n, 1n):
  C.best_6x4(tight, last, R.Rate{23n, 4n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}, {==}, {==}, {==}, {==})

# 9/2 is not more than 9/2.
def not_more(h: N.More(R.Rate{18n, 3n}, R.Rate{9n, 1n})) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, h))
