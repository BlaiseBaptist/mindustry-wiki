import Base
import ../../model/FloorSurge.bend as Z
import ../../model/FloorTable.bend as Ft
import ../../model/GenBest.bend as X
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/Rate.bend as R
import ../../model/SurgePairStart.bend as Sp
import ../../model/SurgeStart.bend as Ss

# The prints for one and two surge smelters keep the rules for the rates they are meant
# for, and not with less supply or for more. A rate R.Rate{n, p} is n / (p + 1).

def ask(+w: R.Rate, +c: R.Rate, +l: R.Rate, +t: R.Rate, +s: R.Rate) -> L.Request:
  L.Request{Rs.surge_alloy(), w, [c, l, t, s]}

def one() -> G.Design:
  Ss.p5x3(R.Rate{12n, 4n}, R.Rate{16n, 4n}, R.Rate{8n, 4n}, R.Rate{12n, 4n})

def two() -> G.Design:
  Sp.p6x4(R.Rate{24n, 4n}, R.Rate{32n, 4n}, R.Rate{16n, 4n}, R.Rate{24n, 4n})

# 4/5 a second from 12/5 copper, 16/5 lead, 8/5 titanium and 12/5 silicon.
def one_fits() -> {L.legal(one(), ask(R.Rate{4n, 4n}, R.Rate{12n, 4n}, R.Rate{16n, 4n}, R.Rate{8n, 4n}, R.Rate{12n, 4n})) == True{} : Bool}:
  {==}

def one_no_titanium() -> {L.legal(one(), ask(R.Rate{4n, 4n}, R.Rate{12n, 4n}, R.Rate{16n, 4n}, R.Rate{7n, 4n}, R.Rate{12n, 4n})) == False{} : Bool}:
  {==}

# 8/5 a second from twice as much.
def two_fits() -> {L.legal(two(), ask(R.Rate{8n, 4n}, R.Rate{24n, 4n}, R.Rate{32n, 4n}, R.Rate{16n, 4n}, R.Rate{24n, 4n})) == True{} : Bool}:
  {==}

def two_no_lead() -> {L.legal(two(), ask(R.Rate{8n, 4n}, R.Rate{24n, 4n}, R.Rate{31n, 4n}, R.Rate{16n, 4n}, R.Rate{24n, 4n})) == False{} : Bool}:
  {==}

def one_size() -> {X.area(one()) == 15n : Nat}:
  {==}

def one_cost() -> {X.cost(one()) == 243n : Nat}:
  {==}

def two_size() -> {X.area(two()) == 24n : Nat}:
  {==}

def two_cost() -> {X.cost(two()) == 491n : Nat}:
  {==}

# Two rates that need two smelters (SurgePairBest.best_two): 8/5 and 1 a second.
def at_top() -> {X.makers_for(R.Rate{8n, 4n}, Ft.speed(Z.surge_alloy_kind())) == 2n : Nat}:
  {==}

def one_a_second() -> {X.makers_for(R.Rate{1n, 0n}, Ft.speed(Z.surge_alloy_kind())) == 2n : Nat}:
  {==}
