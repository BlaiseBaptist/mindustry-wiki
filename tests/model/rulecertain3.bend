import Base
import ../../model/Flow.bend as Flow
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/RuleCertain3.bend as C
import ../../model/RuleNamed.bend as N

# The 6x3 at 4.5 silicon a second and at 31/10, with what is still open as arguments.

def full(leak: Flow.NoLeak(), cross: Flow.NoCross()) ->
    N.Best(R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}, C.six_by_three(R.Rate{9n, 1n}), 18n, 1n):
  C.best_6x3(leak, cross, R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}, {==}, {==}, {==}, {==})

def least(leak: Flow.NoLeak(), cross: Flow.NoCross()) ->
    N.Best(R.Request{R.Rate{31n, 9n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}}, C.six_by_three(R.Rate{31n, 9n}), 18n, 1n):
  C.best_6x3(leak, cross, R.Rate{31n, 9n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}, {==}, {==}, {==}, {==})

# 3 a second is not more than 3.
def not_more(h: N.More(R.Rate{6n, 1n}, R.Rate{3n, 0n})) -> Empty:
  M.clash(Equal.sym(Bool, True{}, False{}, h))
