import Base
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as U
import ../../model/GenBest.bend as X
import ../../model/PyraPairStart.bend as Pp
import ../../model/PyraStart.bend as Ps
import ../../model/Rate.bend as R

# The prints for one and two pyratite mixers keep the rules for the rates they are
# meant for, and not with less supply or for more.

def r(+a: Nat, +b: Nat) -> R.Rate:
  R.Rate{a, b}

def ask(+w: R.Rate, +l: R.Rate, +s: R.Rate, +c: R.Rate) -> L.Request:
  L.Request{Rs.pyratite(), w, [l, s, c]}

def one() -> G.Design:
  Ps.p4x2(R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 3n})

def two() -> G.Design:
  Pp.p4x3(R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{3n, 1n})

# 3/4 a second from 3/2 lead, 3/2 sand and 3/4 coal.
def one_fits() -> {L.legal(one(), ask(R.Rate{3n, 3n}, R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 3n})) == True{} : Bool}:
  {==}

def one_no_coal() -> {L.legal(one(), ask(R.Rate{3n, 3n}, R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{1n, 1n})) == False{} : Bool}:
  {==}

# 3/2 a second from 3 lead, 3 sand and 3/2 coal.
def two_fits() -> {L.legal(two(), ask(R.Rate{3n, 1n}, R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{3n, 1n})) == True{} : Bool}:
  {==}

def two_no_lead() -> {L.legal(two(), ask(R.Rate{3n, 1n}, R.Rate{2n, 0n}, R.Rate{3n, 0n}, R.Rate{3n, 1n})) == False{} : Bool}:
  {==}

def one_cost() -> {X.cost(one()) == 89n : Nat}:
  {==}

def two_cost() -> {X.cost(two()) == 174n : Nat}:
  {==}

def two_size() -> {X.area(two()) == 12n : Nat}:
  {==}
