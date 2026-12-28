import Base
import ../../model/Blocks.bend as B
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/PortFacts.bend as Pf
import ../../model/Rate.bend as R
import ../../model/Supply.bend as Supply
import ../../model/Table.bend as X
import ../../model/Yield.bend as Y
import ./law.bend as D

# Checked by --verdict.

# The order
# ---------

# 12 tiles once and 5 tiles twice both score 12: fewer copies win.
def tie() -> {F.wins(F.Plan{12n, 1n}, F.Plan{5n, 2n}) == True{} : Bool}:
  {==}

def tie_back() -> {F.wins(F.Plan{5n, 2n}, F.Plan{12n, 1n}) == False{} : Bool}:
  {==}

# 40 tiles twice score 96: better than 97 once, worse than 96 once.
def two_beat_one() -> {F.wins(F.Plan{40n, 2n}, F.Plan{97n, 1n}) == True{} : Bool}:
  {==}

def one_beats_two() -> {F.wins(F.Plan{40n, 2n}, F.Plan{96n, 1n}) == False{} : Bool}:
  {==}

# Weights near 10^20, in digits.
def far_apart() -> {F.wins(F.Plan{60n, 10n}, F.Plan{59n, 11n}) == True{} : Bool}:
  {==}

# Requests
# --------

# Silicon for exactly k smelters, 3k / 2 a second, from just enough coal and sand.
def fed(+k: Nat) -> R.Request:
  R.Request{R.Rate{Nat.mul(3n, k), 1n}, R.Rate{Nat.mul(3n, k), 1n}, R.Rate{Nat.mul(6n, k), 1n}}

def needs_one() -> {F.needed(fed(1n)) == 1n : Nat}:
  {==}

def needs_seven() -> {F.needed(fed(7n)) == 7n : Nat}:
  {==}

# 2 silicon a second is more than one smelter makes.
def needs_two() -> {F.needed(R.Request{R.Rate{2n, 0n}, R.Rate{2n, 0n}, R.Rate{4n, 0n}}) == 2n : Nat}:
  {==}

# The limits
# ----------

def not_rising() -> {Nat.is_le(F.searched(8n), F.searched(9n)) == False{} : Bool}:
  {==}

# The best prints measured by the box of their tiles
# --------------------------------------------------

def smelter_alone() -> B.Design:
  B.Design{B.Layout{9n, 9n, [B.Tile{B.Smelter{}, 3n, 4n, Game.East{}, None{}, None{}, []}]}, [], [], []}

# The layout's own 9 by 9 plays no part.
def measured() -> {F.area(smelter_alone()) == 4n : Nat}:
  {==}

def priced() -> {F.cost(smelter_alone()) == 55n : Nat}:
  {==}

def dark() -> {Y.powered(smelter_alone()) == 0n : Nat}:
  {==}

# The filed prints have the areas of the table. In 9x6 and 10x6 two outlets
# share a block. That the prints work is the argument of the main theorem.
def area_1() -> {F.area(D.p_4x2()) == 8n : Nat}:
  {==}

def ports_1() -> {Pf.ports_differ(D.p_4x2()) == True{} : Bool}:
  {==}

def area_2() -> {F.area(D.p_k2_4x3()) == 12n : Nat}:
  {==}

def ports_2() -> {Pf.ports_differ(D.p_k2_4x3()) == True{} : Bool}:
  {==}

def area_3() -> {F.area(D.p_k3_9x2()) == 18n : Nat}:
  {==}

def ports_3() -> {Pf.ports_differ(D.p_k3_9x2()) == True{} : Bool}:
  {==}

def area_4() -> {F.area(D.p_k4_6x4()) == 24n : Nat}:
  {==}

def ports_4() -> {Pf.ports_differ(D.p_k4_6x4()) == True{} : Bool}:
  {==}

def area_5() -> {F.area(D.p_k5_7x4()) == 28n : Nat}:
  {==}

def ports_5() -> {Pf.ports_differ(D.p_k5_7x4()) == True{} : Bool}:
  {==}

def area_6() -> {F.area(D.p_k6_7x5()) == 35n : Nat}:
  {==}

def ports_6() -> {Pf.ports_differ(D.p_k6_7x5()) == True{} : Bool}:
  {==}

def area_7() -> {F.area(D.p_k7_8x5()) == 40n : Nat}:
  {==}

def ports_7() -> {Pf.ports_differ(D.p_k7_8x5()) == True{} : Bool}:
  {==}

def area_8() -> {F.area(D.p_k8_9x5()) == 45n : Nat}:
  {==}

def ports_8() -> {Pf.ports_differ(D.p_k8_9x5()) == True{} : Bool}:
  {==}

def area_9() -> {F.area(D.p_k9_10x5()) == 50n : Nat}:
  {==}

def ports_9() -> {Pf.ports_differ(D.p_k9_10x5()) == True{} : Bool}:
  {==}

def area_10() -> {F.area(D.p_k10_10x6()) == 60n : Nat}:
  {==}

def ports_10() -> {Pf.ports_differ(D.p_k10_10x6()) == False{} : Bool}:
  {==}

# What kind of answer
# -------------------

type Shape is Data:
  Sure{}
  Between{}
  Limit{}
  Never{}
  Nothing{}

def kind(-Works: F.Rule(), -q: R.Request, v: F.Verdict(Works, q)) -> Shape:
  match v:
    case Inl{x}:
      Sure{}
    case Inr{Inl{x}}:
      Between{}
    case Inr{Inr{Inl{x}}}:
      Limit{}
    case Inr{Inr{Inr{Inl{x}}}}:
      Never{}
    case Inr{Inr{Inr{Inr{x}}}}:
      Nothing{}

def Tables(+q: R.Request) -> Type:
  Y.Wants(q) -> Supply.Fits(q) -> F.Serves(F.loose, q, X.prints())

def shows(+q: R.Request, serve: Tables(q)) -> Shape:
  kind(F.loose, q, F.best(q, X.prints(), serve))

# Too little coal, and enough of it but too little sand: nothing serves them.
def short() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{1n, 0n}, R.Rate{3n, 0n}}

def never(s: Tables(short())) -> {shows(short(), s) == Never{} : Shape}:
  {==}

def dry() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{2n, 0n}, R.Rate{2n, 0n}}

def never_dry(s: Tables(dry())) -> {shows(dry(), s) == Never{} : Shape}:
  {==}

# Nothing wanted is Blank, with coal and sand or without.
def idle() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}

def nothing(s: Tables(idle())) -> {shows(idle(), s) == Nothing{} : Shape}:
  {==}

def no_coal() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{0n, 0n}, R.Rate{4n, 0n}}

def nothing_dry(s: Tables(no_coal())) -> {shows(no_coal(), s) == Nothing{} : Shape}:
  {==}

# Without a table only the limit is left.
def unknown(s: Y.Wants(fed(3n)) -> Supply.Fits(fed(3n)) -> F.Serves(F.loose, fed(3n), [])) ->
    {kind(F.loose, fed(3n), F.best(fed(3n), [], s)) == Limit{} : Shape}:
  {==}

# Which requests F.best_two is about.
def two_needs() -> {F.needed(F.ask(5n, 1n, R.Rate{6n, 1n}, R.Rate{12n, 1n})) == 2n : Nat}:
  {==}

# Every K up to 10
# ----------------
#
# Grade{certain, units of the chosen print's largest rate, its area and copies,
# the lowest possible area and copies}, for full requests of 1 to 10 smelters:
# thirty units (F.units) are a smelter.

def searched_1() -> {F.grade(~F.searched, X.prints(), 30n) ==
    F.Grade{True{}, 30n, F.Plan{X.area_at(1n), 1n}, F.Plan{8n, 1n}} : F.Grade}:
  {==}

def counted_1() -> {F.grade(~F.counted, X.prints(), 30n) ==
    F.Grade{True{}, 30n, F.Plan{X.area_at(1n), 1n}, F.Plan{8n, 1n}} : F.Grade}:
  {==}

def searched_2() -> {F.grade(~F.searched, X.prints(), 60n) ==
    F.Grade{True{}, 60n, F.Plan{X.area_at(2n), 1n}, F.Plan{12n, 1n}} : F.Grade}:
  {==}

def counted_2() -> {F.grade(~F.counted, X.prints(), 60n) ==
    F.Grade{True{}, 60n, F.Plan{X.area_at(2n), 1n}, F.Plan{12n, 1n}} : F.Grade}:
  {==}

def searched_3() -> {F.grade(~F.searched, X.prints(), 90n) ==
    F.Grade{True{}, 90n, F.Plan{X.area_at(3n), 1n}, F.Plan{18n, 1n}} : F.Grade}:
  {==}

def counted_3() -> {F.grade(~F.counted, X.prints(), 90n) ==
    F.Grade{False{}, 90n, F.Plan{X.area_at(3n), 1n}, F.Plan{16n, 1n}} : F.Grade}:
  {==}

def searched_4() -> {F.grade(~F.searched, X.prints(), 120n) ==
    F.Grade{True{}, 120n, F.Plan{X.area_at(4n), 1n}, F.Plan{24n, 1n}} : F.Grade}:
  {==}

def counted_4() -> {F.grade(~F.counted, X.prints(), 120n) ==
    F.Grade{False{}, 120n, F.Plan{X.area_at(4n), 1n}, F.Plan{20n, 1n}} : F.Grade}:
  {==}

def searched_5() -> {F.grade(~F.searched, X.prints(), 150n) ==
    F.Grade{True{}, 150n, F.Plan{X.area_at(5n), 1n}, F.Plan{28n, 1n}} : F.Grade}:
  {==}

def counted_5() -> {F.grade(~F.counted, X.prints(), 150n) ==
    F.Grade{False{}, 150n, F.Plan{X.area_at(5n), 1n}, F.Plan{24n, 1n}} : F.Grade}:
  {==}

def searched_6() -> {F.grade(~F.searched, X.prints(), 180n) ==
    F.Grade{False{}, 180n, F.Plan{X.area_at(6n), 1n}, F.Plan{32n, 1n}} : F.Grade}:
  {==}

def counted_6() -> {F.grade(~F.counted, X.prints(), 180n) ==
    F.Grade{False{}, 180n, F.Plan{X.area_at(6n), 1n}, F.Plan{28n, 1n}} : F.Grade}:
  {==}

def searched_7() -> {F.grade(~F.searched, X.prints(), 210n) ==
    F.Grade{True{}, 210n, F.Plan{X.area_at(7n), 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def counted_7() -> {F.grade(~F.counted, X.prints(), 210n) ==
    F.Grade{False{}, 210n, F.Plan{X.area_at(7n), 1n}, F.Plan{32n, 1n}} : F.Grade}:
  {==}

def searched_8() -> {F.grade(~F.searched, X.prints(), 240n) ==
    F.Grade{False{}, 240n, F.Plan{X.area_at(8n), 1n}, F.Plan{42n, 1n}} : F.Grade}:
  {==}

def counted_8() -> {F.grade(~F.counted, X.prints(), 240n) ==
    F.Grade{False{}, 240n, F.Plan{X.area_at(8n), 1n}, F.Plan{36n, 1n}} : F.Grade}:
  {==}

def searched_9() -> {F.grade(~F.searched, X.prints(), 270n) ==
    F.Grade{False{}, 270n, F.Plan{X.area_at(9n), 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def counted_9() -> {F.grade(~F.counted, X.prints(), 270n) ==
    F.Grade{False{}, 270n, F.Plan{X.area_at(9n), 1n}, F.Plan{40n, 1n}} : F.Grade}:
  {==}

def searched_10() -> {F.grade(~F.searched, X.prints(), 300n) ==
    F.Grade{False{}, 150n, F.Plan{X.area_at(5n), 2n}, F.Plan{44n, 1n}} : F.Grade}:
  {==}

def counted_10() -> {F.grade(~F.counted, X.prints(), 300n) ==
    F.Grade{False{}, 150n, F.Plan{X.area_at(5n), 2n}, F.Plan{44n, 1n}} : F.Grade}:
  {==}

# Law.works as it stands: the main theorem's limit, and what it was before 7 and
# 11 were ruled out.
def tight_1() -> {F.grade(~F.tight, X.prints(), 30n) ==
    F.Grade{True{}, 30n, F.Plan{X.area_at(1n), 1n}, F.Plan{8n, 1n}} : F.Grade}:
  {==}

def tight_2() -> {F.grade(~F.tight, X.prints(), 60n) ==
    F.Grade{True{}, 60n, F.Plan{X.area_at(2n), 1n}, F.Plan{12n, 1n}} : F.Grade}:
  {==}

def tight_3() -> {F.grade(~F.tight, X.prints(), 90n) ==
    F.Grade{False{}, 90n, F.Plan{X.area_at(3n), 1n}, F.Plan{15n, 1n}} : F.Grade}:
  {==}

def tight_4() -> {F.grade(~F.tight, X.prints(), 120n) ==
    F.Grade{False{}, 120n, F.Plan{X.area_at(4n), 1n}, F.Plan{19n, 1n}} : F.Grade}:
  {==}

def tight_5() -> {F.grade(~F.tight, X.prints(), 150n) ==
    F.Grade{False{}, 150n, F.Plan{X.area_at(5n), 1n}, F.Plan{23n, 1n}} : F.Grade}:
  {==}

def tight_6() -> {F.grade(~F.tight, X.prints(), 180n) ==
    F.Grade{False{}, 180n, F.Plan{X.area_at(6n), 1n}, F.Plan{27n, 1n}} : F.Grade}:
  {==}

def tight_7() -> {F.grade(~F.tight, X.prints(), 210n) ==
    F.Grade{False{}, 210n, F.Plan{X.area_at(7n), 1n}, F.Plan{31n, 1n}} : F.Grade}:
  {==}

def tight_8() -> {F.grade(~F.tight, X.prints(), 240n) ==
    F.Grade{False{}, 240n, F.Plan{X.area_at(8n), 1n}, F.Plan{35n, 1n}} : F.Grade}:
  {==}

def tight_9() -> {F.grade(~F.tight, X.prints(), 270n) ==
    F.Grade{False{}, 270n, F.Plan{X.area_at(9n), 1n}, F.Plan{39n, 1n}} : F.Grade}:
  {==}

def tight_10() -> {F.grade(~F.tight, X.prints(), 300n) ==
    F.Grade{False{}, 150n, F.Plan{X.area_at(5n), 2n}, F.Plan{43n, 1n}} : F.Grade}:
  {==}

def shared_1() -> {F.grade(~F.shared, X.prints(), 30n) ==
    F.Grade{False{}, 30n, F.Plan{X.area_at(1n), 1n}, F.Plan{7n, 1n}} : F.Grade}:
  {==}

# Between full steps: just above five smelters the 8x4 of 159 units is taken, in
# one copy up to 159 units (7.95 a second) and in two up to 318 (15.9).
def step_151() -> {F.grade(~F.tight, X.prints(), 151n) == F.Grade{False{}, 159n, F.Plan{X.area_at(11n), 1n}, F.Plan{27n, 1n}} : F.Grade}:
  {==}

def step_159() -> {F.grade(~F.tight, X.prints(), 159n) == F.Grade{False{}, 159n, F.Plan{X.area_at(11n), 1n}, F.Plan{27n, 1n}} : F.Grade}:
  {==}

def step_160() -> {F.grade(~F.tight, X.prints(), 160n) == F.Grade{False{}, 180n, F.Plan{X.area_at(6n), 1n}, F.Plan{27n, 1n}} : F.Grade}:
  {==}

def step_318() -> {F.grade(~F.tight, X.prints(), 318n) == F.Grade{False{}, 159n, F.Plan{X.area_at(11n), 2n}, F.Plan{47n, 1n}} : F.Grade}:
  {==}

def step_319() -> {F.grade(~F.tight, X.prints(), 319n) == F.Grade{False{}, 180n, F.Plan{X.area_at(6n), 2n}, F.Plan{47n, 1n}} : F.Grade}:
  {==}

# 7.95 a second is 159 units, 8 is 160, and the units round up.
def units_159() -> {F.units(R.Request{R.Rate{159n, 19n}, R.Rate{159n, 19n}, R.Rate{318n, 19n}}) == 159n : Nat}:
  {==}

def units_160() -> {F.units(R.Request{R.Rate{8n, 0n}, R.Rate{8n, 0n}, R.Rate{16n, 0n}}) == 160n : Nat}:
  {==}

def units_up() -> {F.units(R.Request{R.Rate{1n, 0n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}) == 20n : Nat}:
  {==}

def units_third() -> {F.units(R.Request{R.Rate{1n, 2n}, R.Rate{1n, 0n}, R.Rate{2n, 0n}}) == 7n : Nat}:
  {==}
