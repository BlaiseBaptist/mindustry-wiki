import Base
import ../../Objective.bend as Obj
import ../../model/Blocks.bend as B
import ../../model/Cheapest.bend as Ch
import ../../model/Final.bend as F
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/Table.bend as X

# The last tie-break (model/Cheapest.bend) on the prints of the table.

def size_one() -> {[F.area(X.base_of(X.one())), F.cost(X.base_of(X.one()))] == [8n, 66n] : +List<Nat>}:
  {==}

def size_two() -> {[F.area(X.base_of(X.two())), F.cost(X.base_of(X.two()))] == [12n, 127n] : +List<Nat>}:
  {==}

# 1.5 silicon a second from 1.5 coal and 3 sand: one smelter.
def full() -> R.Request:
  F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n})

def at_full(+e: B.Design, +k: Nat, +pk: M.Yes(Nat.is_lt(0n, k)), w: Rule.works(full(), e, k), again: Rule.works(full(), e, k)) ->
    Obj.no_worse(8n, 1n, 66n, F.area(e), k, Nat.mul(k, F.cost(e))):
  Ch.best_one(2n, 1n, R.Rate{3n, 1n}, R.Rate{3n, 0n}, {==}, e, k, pk, w, again)

# A smaller request, 0.25 a second: the floor is the same.
def at_quarter(+e: B.Design, w: Rule.works(F.ask(0n, 3n, R.Rate{1n, 0n}, R.Rate{1n, 0n}), e, 1n)) -> M.Yes(Nat.is_le(66n, F.cost(e))):
  Ch.least_cost(F.ask(0n, 3n, R.Rate{1n, 0n}, R.Rate{1n, 0n}), e, 1n, Ch.one_modest(0n, 3n, R.Rate{1n, 0n}, R.Rate{1n, 0n}, {==}), {==}, w)
