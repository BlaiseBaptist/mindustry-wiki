import Base
import ../../../model/AnyUp.bend as Up
import ../../../model/Arith.bend as A
import ../../../model/Blocks.bend as B
import ./RowPick.bend as C
import ../../../model/Final.bend as F
import ../../../model/FiveBelt.bend as Five
import ../../../model/Game.bend as Game
import ../../../model/KeepUp.bend as K
import ../../../model/Machine.bend as M
import ../../../model/Ports.bend as P
import ../../../model/Rate.bend as R
import ../../../model/Rooms3.bend as Rooms
import ./RuleBest.bend as N
import ./RuleStep.bend as S
import ../../../model/RuleTop.bend as Top
import ../../../model/Supply.bend as Supply
import ../../../model/Table.bend as X
import ../../../model/Tight.bend as Tight

# More than 6 and up to 7.5 silicon a second: one copy of a print of 28 tiles.
#
# best_five is about any print p of 28 tiles for five smelters; best_7x4 about
# the 7x4 of cost 440, written out. Of the table's row 5 only the area is used,
# which the size limit is measured against.
#
# What is still open stands in the arguments:
#   claim   AnyUp(p, 7.5 a second). It is open for the 7x4 too.
#   tight   Tight.NoTight, a fact about small rivals that need all their smelters.
#           With it, 28 tiles are the least (Tight.from_five).

# ---- The table's row for 121 to 150 units ----

def best_121() -> C.Best(5n, 121n):
  {==}

def best_122() -> C.Best(5n, 122n):
  {==}

def best_123() -> C.Best(5n, 123n):
  {==}

def best_124() -> C.Best(5n, 124n):
  {==}

def best_125() -> C.Best(5n, 125n):
  {==}

def best_126() -> C.Best(5n, 126n):
  {==}

def best_127() -> C.Best(5n, 127n):
  {==}

def best_128() -> C.Best(5n, 128n):
  {==}

def best_129() -> C.Best(5n, 129n):
  {==}

def best_130() -> C.Best(5n, 130n):
  {==}

def best_131() -> C.Best(5n, 131n):
  {==}

def best_132() -> C.Best(5n, 132n):
  {==}

def best_133() -> C.Best(5n, 133n):
  {==}

def best_134() -> C.Best(5n, 134n):
  {==}

def best_135() -> C.Best(5n, 135n):
  {==}

def best_136() -> C.Best(5n, 136n):
  {==}

def best_137() -> C.Best(5n, 137n):
  {==}

def best_138() -> C.Best(5n, 138n):
  {==}

def best_139() -> C.Best(5n, 139n):
  {==}

def best_140() -> C.Best(5n, 140n):
  {==}

def best_141() -> C.Best(5n, 141n):
  {==}

def best_142() -> C.Best(5n, 142n):
  {==}

def best_143() -> C.Best(5n, 143n):
  {==}

def best_144() -> C.Best(5n, 144n):
  {==}

def best_145() -> C.Best(5n, 145n):
  {==}

def best_146() -> C.Best(5n, 146n):
  {==}

def best_147() -> C.Best(5n, 147n):
  {==}

def best_148() -> C.Best(5n, 148n):
  {==}

def best_149() -> C.Best(5n, 149n):
  {==}

def best_150() -> C.Best(5n, 150n):
  {==}

def zero_five(e: {0n == 5n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 0n), 5n, 0n, Equal.sym(Nat, 0n, 5n, e))

def one_five(e: {1n == 5n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 1n), 5n, 1n, Equal.sym(Nat, 1n, 5n, e))

def two_five(e: {2n == 5n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 2n), 5n, 2n, Equal.sym(Nat, 2n, 5n, e))

def three_five(e: {3n == 5n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 3n), 5n, 3n, Equal.sym(Nat, 3n, 5n, e))

def four_five(e: {4n == 5n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 4n), 5n, 4n, Equal.sym(Nat, 4n, 5n, e))

def row_five(u: Nat, +e: {F.ceil(u, 29n) == 5n : Nat}, le: X.Yes(Nat.is_le(u, 150n))) -> C.Best(5n, u):
  match u:
    case 0n:
      Empty.absurd(C.Best(5n, 0n), A.false_true(zero_five(e)))
    case 1n:
      Empty.absurd(C.Best(5n, 1n), A.false_true(one_five(e)))
    case 2n:
      Empty.absurd(C.Best(5n, 2n), A.false_true(one_five(e)))
    case 3n:
      Empty.absurd(C.Best(5n, 3n), A.false_true(one_five(e)))
    case 4n:
      Empty.absurd(C.Best(5n, 4n), A.false_true(one_five(e)))
    case 5n:
      Empty.absurd(C.Best(5n, 5n), A.false_true(one_five(e)))
    case 6n:
      Empty.absurd(C.Best(5n, 6n), A.false_true(one_five(e)))
    case 7n:
      Empty.absurd(C.Best(5n, 7n), A.false_true(one_five(e)))
    case 8n:
      Empty.absurd(C.Best(5n, 8n), A.false_true(one_five(e)))
    case 9n:
      Empty.absurd(C.Best(5n, 9n), A.false_true(one_five(e)))
    case 10n:
      Empty.absurd(C.Best(5n, 10n), A.false_true(one_five(e)))
    case 11n:
      Empty.absurd(C.Best(5n, 11n), A.false_true(one_five(e)))
    case 12n:
      Empty.absurd(C.Best(5n, 12n), A.false_true(one_five(e)))
    case 13n:
      Empty.absurd(C.Best(5n, 13n), A.false_true(one_five(e)))
    case 14n:
      Empty.absurd(C.Best(5n, 14n), A.false_true(one_five(e)))
    case 15n:
      Empty.absurd(C.Best(5n, 15n), A.false_true(one_five(e)))
    case 16n:
      Empty.absurd(C.Best(5n, 16n), A.false_true(one_five(e)))
    case 17n:
      Empty.absurd(C.Best(5n, 17n), A.false_true(one_five(e)))
    case 18n:
      Empty.absurd(C.Best(5n, 18n), A.false_true(one_five(e)))
    case 19n:
      Empty.absurd(C.Best(5n, 19n), A.false_true(one_five(e)))
    case 20n:
      Empty.absurd(C.Best(5n, 20n), A.false_true(one_five(e)))
    case 21n:
      Empty.absurd(C.Best(5n, 21n), A.false_true(one_five(e)))
    case 22n:
      Empty.absurd(C.Best(5n, 22n), A.false_true(one_five(e)))
    case 23n:
      Empty.absurd(C.Best(5n, 23n), A.false_true(one_five(e)))
    case 24n:
      Empty.absurd(C.Best(5n, 24n), A.false_true(one_five(e)))
    case 25n:
      Empty.absurd(C.Best(5n, 25n), A.false_true(one_five(e)))
    case 26n:
      Empty.absurd(C.Best(5n, 26n), A.false_true(one_five(e)))
    case 27n:
      Empty.absurd(C.Best(5n, 27n), A.false_true(one_five(e)))
    case 28n:
      Empty.absurd(C.Best(5n, 28n), A.false_true(one_five(e)))
    case 29n:
      Empty.absurd(C.Best(5n, 29n), A.false_true(one_five(e)))
    case 30n:
      Empty.absurd(C.Best(5n, 30n), A.false_true(one_five(e)))
    case 31n:
      Empty.absurd(C.Best(5n, 31n), A.false_true(two_five(e)))
    case 32n:
      Empty.absurd(C.Best(5n, 32n), A.false_true(two_five(e)))
    case 33n:
      Empty.absurd(C.Best(5n, 33n), A.false_true(two_five(e)))
    case 34n:
      Empty.absurd(C.Best(5n, 34n), A.false_true(two_five(e)))
    case 35n:
      Empty.absurd(C.Best(5n, 35n), A.false_true(two_five(e)))
    case 36n:
      Empty.absurd(C.Best(5n, 36n), A.false_true(two_five(e)))
    case 37n:
      Empty.absurd(C.Best(5n, 37n), A.false_true(two_five(e)))
    case 38n:
      Empty.absurd(C.Best(5n, 38n), A.false_true(two_five(e)))
    case 39n:
      Empty.absurd(C.Best(5n, 39n), A.false_true(two_five(e)))
    case 40n:
      Empty.absurd(C.Best(5n, 40n), A.false_true(two_five(e)))
    case 41n:
      Empty.absurd(C.Best(5n, 41n), A.false_true(two_five(e)))
    case 42n:
      Empty.absurd(C.Best(5n, 42n), A.false_true(two_five(e)))
    case 43n:
      Empty.absurd(C.Best(5n, 43n), A.false_true(two_five(e)))
    case 44n:
      Empty.absurd(C.Best(5n, 44n), A.false_true(two_five(e)))
    case 45n:
      Empty.absurd(C.Best(5n, 45n), A.false_true(two_five(e)))
    case 46n:
      Empty.absurd(C.Best(5n, 46n), A.false_true(two_five(e)))
    case 47n:
      Empty.absurd(C.Best(5n, 47n), A.false_true(two_five(e)))
    case 48n:
      Empty.absurd(C.Best(5n, 48n), A.false_true(two_five(e)))
    case 49n:
      Empty.absurd(C.Best(5n, 49n), A.false_true(two_five(e)))
    case 50n:
      Empty.absurd(C.Best(5n, 50n), A.false_true(two_five(e)))
    case 51n:
      Empty.absurd(C.Best(5n, 51n), A.false_true(two_five(e)))
    case 52n:
      Empty.absurd(C.Best(5n, 52n), A.false_true(two_five(e)))
    case 53n:
      Empty.absurd(C.Best(5n, 53n), A.false_true(two_five(e)))
    case 54n:
      Empty.absurd(C.Best(5n, 54n), A.false_true(two_five(e)))
    case 55n:
      Empty.absurd(C.Best(5n, 55n), A.false_true(two_five(e)))
    case 56n:
      Empty.absurd(C.Best(5n, 56n), A.false_true(two_five(e)))
    case 57n:
      Empty.absurd(C.Best(5n, 57n), A.false_true(two_five(e)))
    case 58n:
      Empty.absurd(C.Best(5n, 58n), A.false_true(two_five(e)))
    case 59n:
      Empty.absurd(C.Best(5n, 59n), A.false_true(two_five(e)))
    case 60n:
      Empty.absurd(C.Best(5n, 60n), A.false_true(two_five(e)))
    case 61n:
      Empty.absurd(C.Best(5n, 61n), A.false_true(three_five(e)))
    case 62n:
      Empty.absurd(C.Best(5n, 62n), A.false_true(three_five(e)))
    case 63n:
      Empty.absurd(C.Best(5n, 63n), A.false_true(three_five(e)))
    case 64n:
      Empty.absurd(C.Best(5n, 64n), A.false_true(three_five(e)))
    case 65n:
      Empty.absurd(C.Best(5n, 65n), A.false_true(three_five(e)))
    case 66n:
      Empty.absurd(C.Best(5n, 66n), A.false_true(three_five(e)))
    case 67n:
      Empty.absurd(C.Best(5n, 67n), A.false_true(three_five(e)))
    case 68n:
      Empty.absurd(C.Best(5n, 68n), A.false_true(three_five(e)))
    case 69n:
      Empty.absurd(C.Best(5n, 69n), A.false_true(three_five(e)))
    case 70n:
      Empty.absurd(C.Best(5n, 70n), A.false_true(three_five(e)))
    case 71n:
      Empty.absurd(C.Best(5n, 71n), A.false_true(three_five(e)))
    case 72n:
      Empty.absurd(C.Best(5n, 72n), A.false_true(three_five(e)))
    case 73n:
      Empty.absurd(C.Best(5n, 73n), A.false_true(three_five(e)))
    case 74n:
      Empty.absurd(C.Best(5n, 74n), A.false_true(three_five(e)))
    case 75n:
      Empty.absurd(C.Best(5n, 75n), A.false_true(three_five(e)))
    case 76n:
      Empty.absurd(C.Best(5n, 76n), A.false_true(three_five(e)))
    case 77n:
      Empty.absurd(C.Best(5n, 77n), A.false_true(three_five(e)))
    case 78n:
      Empty.absurd(C.Best(5n, 78n), A.false_true(three_five(e)))
    case 79n:
      Empty.absurd(C.Best(5n, 79n), A.false_true(three_five(e)))
    case 80n:
      Empty.absurd(C.Best(5n, 80n), A.false_true(three_five(e)))
    case 81n:
      Empty.absurd(C.Best(5n, 81n), A.false_true(three_five(e)))
    case 82n:
      Empty.absurd(C.Best(5n, 82n), A.false_true(three_five(e)))
    case 83n:
      Empty.absurd(C.Best(5n, 83n), A.false_true(three_five(e)))
    case 84n:
      Empty.absurd(C.Best(5n, 84n), A.false_true(three_five(e)))
    case 85n:
      Empty.absurd(C.Best(5n, 85n), A.false_true(three_five(e)))
    case 86n:
      Empty.absurd(C.Best(5n, 86n), A.false_true(three_five(e)))
    case 87n:
      Empty.absurd(C.Best(5n, 87n), A.false_true(three_five(e)))
    case 88n:
      Empty.absurd(C.Best(5n, 88n), A.false_true(three_five(e)))
    case 89n:
      Empty.absurd(C.Best(5n, 89n), A.false_true(three_five(e)))
    case 90n:
      Empty.absurd(C.Best(5n, 90n), A.false_true(three_five(e)))
    case 91n:
      Empty.absurd(C.Best(5n, 91n), A.false_true(four_five(e)))
    case 92n:
      Empty.absurd(C.Best(5n, 92n), A.false_true(four_five(e)))
    case 93n:
      Empty.absurd(C.Best(5n, 93n), A.false_true(four_five(e)))
    case 94n:
      Empty.absurd(C.Best(5n, 94n), A.false_true(four_five(e)))
    case 95n:
      Empty.absurd(C.Best(5n, 95n), A.false_true(four_five(e)))
    case 96n:
      Empty.absurd(C.Best(5n, 96n), A.false_true(four_five(e)))
    case 97n:
      Empty.absurd(C.Best(5n, 97n), A.false_true(four_five(e)))
    case 98n:
      Empty.absurd(C.Best(5n, 98n), A.false_true(four_five(e)))
    case 99n:
      Empty.absurd(C.Best(5n, 99n), A.false_true(four_five(e)))
    case 100n:
      Empty.absurd(C.Best(5n, 100n), A.false_true(four_five(e)))
    case 101n:
      Empty.absurd(C.Best(5n, 101n), A.false_true(four_five(e)))
    case 102n:
      Empty.absurd(C.Best(5n, 102n), A.false_true(four_five(e)))
    case 103n:
      Empty.absurd(C.Best(5n, 103n), A.false_true(four_five(e)))
    case 104n:
      Empty.absurd(C.Best(5n, 104n), A.false_true(four_five(e)))
    case 105n:
      Empty.absurd(C.Best(5n, 105n), A.false_true(four_five(e)))
    case 106n:
      Empty.absurd(C.Best(5n, 106n), A.false_true(four_five(e)))
    case 107n:
      Empty.absurd(C.Best(5n, 107n), A.false_true(four_five(e)))
    case 108n:
      Empty.absurd(C.Best(5n, 108n), A.false_true(four_five(e)))
    case 109n:
      Empty.absurd(C.Best(5n, 109n), A.false_true(four_five(e)))
    case 110n:
      Empty.absurd(C.Best(5n, 110n), A.false_true(four_five(e)))
    case 111n:
      Empty.absurd(C.Best(5n, 111n), A.false_true(four_five(e)))
    case 112n:
      Empty.absurd(C.Best(5n, 112n), A.false_true(four_five(e)))
    case 113n:
      Empty.absurd(C.Best(5n, 113n), A.false_true(four_five(e)))
    case 114n:
      Empty.absurd(C.Best(5n, 114n), A.false_true(four_five(e)))
    case 115n:
      Empty.absurd(C.Best(5n, 115n), A.false_true(four_five(e)))
    case 116n:
      Empty.absurd(C.Best(5n, 116n), A.false_true(four_five(e)))
    case 117n:
      Empty.absurd(C.Best(5n, 117n), A.false_true(four_five(e)))
    case 118n:
      Empty.absurd(C.Best(5n, 118n), A.false_true(four_five(e)))
    case 119n:
      Empty.absurd(C.Best(5n, 119n), A.false_true(four_five(e)))
    case 120n:
      Empty.absurd(C.Best(5n, 120n), A.false_true(four_five(e)))
    case 121n:
      best_121()
    case 122n:
      best_122()
    case 123n:
      best_123()
    case 124n:
      best_124()
    case 125n:
      best_125()
    case 126n:
      best_126()
    case 127n:
      best_127()
    case 128n:
      best_128()
    case 129n:
      best_129()
    case 130n:
      best_130()
    case 131n:
      best_131()
    case 132n:
      best_132()
    case 133n:
      best_133()
    case 134n:
      best_134()
    case 135n:
      best_135()
    case 136n:
      best_136()
    case 137n:
      best_137()
    case 138n:
      best_138()
    case 139n:
      best_139()
    case 140n:
      best_140()
    case 141n:
      best_141()
    case 142n:
      best_142()
    case 143n:
      best_143()
    case 144n:
      best_144()
    case 145n:
      best_145()
    case 146n:
      best_146()
    case 147n:
      best_147()
    case 148n:
      best_148()
    case 149n:
      best_149()
    case 150n:
      best_150()
    case 151n+r:
      Empty.absurd(C.Best(5n, 151n+r), A.false_true(le))

# ---- Nothing beats 28 tiles in one copy ----

law floor_five:
  for tight: Tight.NoTight()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  F.Floor(Top.official, F.ask(a, p, c, s), F.Plan{28n, 1n})

def floor_five(tight, a, p, c, s, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 5n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 5n : Nat}}
  S.floor_step(q, {==}, 5n, row_five(u, e, C.upto(5n, u, e)), N.one_enough(u, 149n, F.units_pos(q, {==}), C.upto(5n, u, e)),
    Top.rooms_over(q, Rooms.five_from(Tight.from_five(tight), a, p, c, s, need)))

# ---- Any print of 28 tiles ----

law named_five:
  for +t: X.Print
  for +tiles: {X.area_in(t) == 28n : Nat}
  for good: X.Good(5n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(150n))
  for tight: Tight.NoTight()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  N.Best(F.ask(a, p, c, s), X.design_of(t, F.ask(a, p, c, s), 1n), 28n, 1n)

def named_five(t, tiles, good, two, claim, tight, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 5n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 5n : Nat}}
  S.step(5n, t, 28n, tiles, good, two, claim, q, {==}, fit, {==}, N.one_enough(u, 149n, F.units_pos(q, {==}), C.upto(5n, u, e)),
    floor_five(tight, a, p, c, s, need))

# ---- In plain numbers ----

# A request wants w silicon a second, 6 < w <= 15/2, and has c coal and s sand a
# second, which are enough. The print is connected for w coal and 2 w sand.
law best_five:
  for +t: X.Print
  for +tiles: {X.area_in(t) == 28n : Nat}
  for good: X.Good(5n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(150n))
  for tight: Tight.NoTight()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{6n, 0n})
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, X.made(t, w, R.scale(2n, w)), 28n, 1n)

def best_five(t, tiles, good, two, claim, tight, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, X.made(t, R.Rate{0n, p}, R.scale(2n, R.Rate{0n, p})), 28n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      N.best_as(X.made(t, v, R.scale(2n, v)), X.design_of(t, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 28n, 1n, N.one_copy(t, v, c, s),
        named_five(t, tiles, good, two, claim, tight, a, p, c, s, (coal, sand), N.smelters(a, p, c, s, 4n, S.more_than(v, R.Rate{6n, 0n}, R.Rate{12n, 1n}, {==}, more), le)))

# ---- The 7x4 of cost 440 ----

#   L L i g P E E     g underflow gate for coal and P phase conveyor for sand,
#   L L H H 8 E E     both from above; 6 and 8 unloaders, N power node;
#   A A H H R R c     i and j inverted sorters and the conveyor c let silicon
#   A A j 6 R R N     out above, below and to the right
def seven_by_four(+w: R.Rate) -> B.Design:
  B.Design{B.Layout{7n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 1n}, Game.Link{0n, 2n}, Game.Link{5n, 2n}]},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 6n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 4n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{3n, 3n, Game.North{}, M.Coal{}, w},
     P.Inlet{4n, 3n, Game.North{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{6n, 1n, Game.East{}},
     P.Outlet{2n, 3n, Game.North{}}],
    [Game.Link{6n, 0n}]}

def design_five(+w: R.Rate) -> {seven_by_four(w) == X.made(Five.five(), w, R.scale(2n, w)) : B.Design}:
  {==}

law best_7x4:
  for claim: Up.AnyUp(Five.five(), X.rate(150n))
  for tight: Tight.NoTight()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{6n, 0n})
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, seven_by_four(w), 28n, 1n)

def best_7x4(claim, tight, w, c, s, more, le, coal, sand):
  N.best_as(seven_by_four(w), X.made(Five.five(), w, R.scale(2n, w)), R.Request{w, c, s}, 28n, 1n, design_five(w),
    best_five(Five.five(), {==}, Five.good(), Five.ports(), claim, tight, w, c, s, more, le, coal, sand))
