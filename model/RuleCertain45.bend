import Base
import ./AnyRuns.bend as Runs
import ./AnyUp.bend as Up
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Certain.bend as C
import ./Final.bend as F
import ./Flow.bend as Flow
import ./FourPrint.bend as Four
import ./FourSmelters.bend as Run
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./NoCross.bend as Rooms
import ./Ports.bend as P
import ./Rate.bend as R
import ./RuleCertain3.bend as C3
import ./RuleNamed.bend as N
import ./RuleTop.bend as Top
import ./Supply.bend as Supply
import ./Table.bend as X
import ./Top.bend as Old
import ./Yield.bend as Y

# The 6x4 with four smelters and the 7x4 with five are the best answers under the
# official law, as RuleCertain3 has it for the 6x3 with three.
#
#   best_6x4   9/2 < w <= 6 silicon a second: one 6x4, 24 tiles.
#   best_7x4   6 < w <= 15/2: one 7x4, 28 tiles.
#
# What is open stands in the arguments:
#   leak    Flow.NoLeak
#   last    Flow.Last: ten drawings of four smelters in 11x2 (best_6x4 only)
#   claim   AnyUp for the 7x4: it keeps up for every arrival pattern (best_7x4
#           only; for the 6x4 this is proved, FourSmelters.four_any)

# ---- The table's rows for 91 to 150 units ----

def best_91() -> C.Best(4n, 91n):
  {==}

def best_92() -> C.Best(4n, 92n):
  {==}

def best_93() -> C.Best(4n, 93n):
  {==}

def best_94() -> C.Best(4n, 94n):
  {==}

def best_95() -> C.Best(4n, 95n):
  {==}

def best_96() -> C.Best(4n, 96n):
  {==}

def best_97() -> C.Best(4n, 97n):
  {==}

def best_98() -> C.Best(4n, 98n):
  {==}

def best_99() -> C.Best(4n, 99n):
  {==}

def best_100() -> C.Best(4n, 100n):
  {==}

def best_101() -> C.Best(4n, 101n):
  {==}

def best_102() -> C.Best(4n, 102n):
  {==}

def best_103() -> C.Best(4n, 103n):
  {==}

def best_104() -> C.Best(4n, 104n):
  {==}

def best_105() -> C.Best(4n, 105n):
  {==}

def best_106() -> C.Best(4n, 106n):
  {==}

def best_107() -> C.Best(4n, 107n):
  {==}

def best_108() -> C.Best(4n, 108n):
  {==}

def best_109() -> C.Best(4n, 109n):
  {==}

def best_110() -> C.Best(4n, 110n):
  {==}

def best_111() -> C.Best(4n, 111n):
  {==}

def best_112() -> C.Best(4n, 112n):
  {==}

def best_113() -> C.Best(4n, 113n):
  {==}

def best_114() -> C.Best(4n, 114n):
  {==}

def best_115() -> C.Best(4n, 115n):
  {==}

def best_116() -> C.Best(4n, 116n):
  {==}

def best_117() -> C.Best(4n, 117n):
  {==}

def best_118() -> C.Best(4n, 118n):
  {==}

def best_119() -> C.Best(4n, 119n):
  {==}

def best_120() -> C.Best(4n, 120n):
  {==}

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

def zero_four(e: {0n == 4n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 0n), 4n, 0n, Equal.sym(Nat, 0n, 4n, e))

def one_four(e: {1n == 4n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 1n), 4n, 1n, Equal.sym(Nat, 1n, 4n, e))

def two_four(e: {2n == 4n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 2n), 4n, 2n, Equal.sym(Nat, 2n, 4n, e))

def three_four(e: {3n == 4n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 3n), 4n, 3n, Equal.sym(Nat, 3n, 4n, e))

def row_four(u: Nat, +e: {F.ceil(u, 29n) == 4n : Nat}, le: X.Yes(Nat.is_le(u, 120n))) -> C.Best(4n, u):
  match u:
    case 0n:
      Empty.absurd(C.Best(4n, 0n), A.false_true(zero_four(e)))
    case 1n:
      Empty.absurd(C.Best(4n, 1n), A.false_true(one_four(e)))
    case 2n:
      Empty.absurd(C.Best(4n, 2n), A.false_true(one_four(e)))
    case 3n:
      Empty.absurd(C.Best(4n, 3n), A.false_true(one_four(e)))
    case 4n:
      Empty.absurd(C.Best(4n, 4n), A.false_true(one_four(e)))
    case 5n:
      Empty.absurd(C.Best(4n, 5n), A.false_true(one_four(e)))
    case 6n:
      Empty.absurd(C.Best(4n, 6n), A.false_true(one_four(e)))
    case 7n:
      Empty.absurd(C.Best(4n, 7n), A.false_true(one_four(e)))
    case 8n:
      Empty.absurd(C.Best(4n, 8n), A.false_true(one_four(e)))
    case 9n:
      Empty.absurd(C.Best(4n, 9n), A.false_true(one_four(e)))
    case 10n:
      Empty.absurd(C.Best(4n, 10n), A.false_true(one_four(e)))
    case 11n:
      Empty.absurd(C.Best(4n, 11n), A.false_true(one_four(e)))
    case 12n:
      Empty.absurd(C.Best(4n, 12n), A.false_true(one_four(e)))
    case 13n:
      Empty.absurd(C.Best(4n, 13n), A.false_true(one_four(e)))
    case 14n:
      Empty.absurd(C.Best(4n, 14n), A.false_true(one_four(e)))
    case 15n:
      Empty.absurd(C.Best(4n, 15n), A.false_true(one_four(e)))
    case 16n:
      Empty.absurd(C.Best(4n, 16n), A.false_true(one_four(e)))
    case 17n:
      Empty.absurd(C.Best(4n, 17n), A.false_true(one_four(e)))
    case 18n:
      Empty.absurd(C.Best(4n, 18n), A.false_true(one_four(e)))
    case 19n:
      Empty.absurd(C.Best(4n, 19n), A.false_true(one_four(e)))
    case 20n:
      Empty.absurd(C.Best(4n, 20n), A.false_true(one_four(e)))
    case 21n:
      Empty.absurd(C.Best(4n, 21n), A.false_true(one_four(e)))
    case 22n:
      Empty.absurd(C.Best(4n, 22n), A.false_true(one_four(e)))
    case 23n:
      Empty.absurd(C.Best(4n, 23n), A.false_true(one_four(e)))
    case 24n:
      Empty.absurd(C.Best(4n, 24n), A.false_true(one_four(e)))
    case 25n:
      Empty.absurd(C.Best(4n, 25n), A.false_true(one_four(e)))
    case 26n:
      Empty.absurd(C.Best(4n, 26n), A.false_true(one_four(e)))
    case 27n:
      Empty.absurd(C.Best(4n, 27n), A.false_true(one_four(e)))
    case 28n:
      Empty.absurd(C.Best(4n, 28n), A.false_true(one_four(e)))
    case 29n:
      Empty.absurd(C.Best(4n, 29n), A.false_true(one_four(e)))
    case 30n:
      Empty.absurd(C.Best(4n, 30n), A.false_true(one_four(e)))
    case 31n:
      Empty.absurd(C.Best(4n, 31n), A.false_true(two_four(e)))
    case 32n:
      Empty.absurd(C.Best(4n, 32n), A.false_true(two_four(e)))
    case 33n:
      Empty.absurd(C.Best(4n, 33n), A.false_true(two_four(e)))
    case 34n:
      Empty.absurd(C.Best(4n, 34n), A.false_true(two_four(e)))
    case 35n:
      Empty.absurd(C.Best(4n, 35n), A.false_true(two_four(e)))
    case 36n:
      Empty.absurd(C.Best(4n, 36n), A.false_true(two_four(e)))
    case 37n:
      Empty.absurd(C.Best(4n, 37n), A.false_true(two_four(e)))
    case 38n:
      Empty.absurd(C.Best(4n, 38n), A.false_true(two_four(e)))
    case 39n:
      Empty.absurd(C.Best(4n, 39n), A.false_true(two_four(e)))
    case 40n:
      Empty.absurd(C.Best(4n, 40n), A.false_true(two_four(e)))
    case 41n:
      Empty.absurd(C.Best(4n, 41n), A.false_true(two_four(e)))
    case 42n:
      Empty.absurd(C.Best(4n, 42n), A.false_true(two_four(e)))
    case 43n:
      Empty.absurd(C.Best(4n, 43n), A.false_true(two_four(e)))
    case 44n:
      Empty.absurd(C.Best(4n, 44n), A.false_true(two_four(e)))
    case 45n:
      Empty.absurd(C.Best(4n, 45n), A.false_true(two_four(e)))
    case 46n:
      Empty.absurd(C.Best(4n, 46n), A.false_true(two_four(e)))
    case 47n:
      Empty.absurd(C.Best(4n, 47n), A.false_true(two_four(e)))
    case 48n:
      Empty.absurd(C.Best(4n, 48n), A.false_true(two_four(e)))
    case 49n:
      Empty.absurd(C.Best(4n, 49n), A.false_true(two_four(e)))
    case 50n:
      Empty.absurd(C.Best(4n, 50n), A.false_true(two_four(e)))
    case 51n:
      Empty.absurd(C.Best(4n, 51n), A.false_true(two_four(e)))
    case 52n:
      Empty.absurd(C.Best(4n, 52n), A.false_true(two_four(e)))
    case 53n:
      Empty.absurd(C.Best(4n, 53n), A.false_true(two_four(e)))
    case 54n:
      Empty.absurd(C.Best(4n, 54n), A.false_true(two_four(e)))
    case 55n:
      Empty.absurd(C.Best(4n, 55n), A.false_true(two_four(e)))
    case 56n:
      Empty.absurd(C.Best(4n, 56n), A.false_true(two_four(e)))
    case 57n:
      Empty.absurd(C.Best(4n, 57n), A.false_true(two_four(e)))
    case 58n:
      Empty.absurd(C.Best(4n, 58n), A.false_true(two_four(e)))
    case 59n:
      Empty.absurd(C.Best(4n, 59n), A.false_true(two_four(e)))
    case 60n:
      Empty.absurd(C.Best(4n, 60n), A.false_true(two_four(e)))
    case 61n:
      Empty.absurd(C.Best(4n, 61n), A.false_true(three_four(e)))
    case 62n:
      Empty.absurd(C.Best(4n, 62n), A.false_true(three_four(e)))
    case 63n:
      Empty.absurd(C.Best(4n, 63n), A.false_true(three_four(e)))
    case 64n:
      Empty.absurd(C.Best(4n, 64n), A.false_true(three_four(e)))
    case 65n:
      Empty.absurd(C.Best(4n, 65n), A.false_true(three_four(e)))
    case 66n:
      Empty.absurd(C.Best(4n, 66n), A.false_true(three_four(e)))
    case 67n:
      Empty.absurd(C.Best(4n, 67n), A.false_true(three_four(e)))
    case 68n:
      Empty.absurd(C.Best(4n, 68n), A.false_true(three_four(e)))
    case 69n:
      Empty.absurd(C.Best(4n, 69n), A.false_true(three_four(e)))
    case 70n:
      Empty.absurd(C.Best(4n, 70n), A.false_true(three_four(e)))
    case 71n:
      Empty.absurd(C.Best(4n, 71n), A.false_true(three_four(e)))
    case 72n:
      Empty.absurd(C.Best(4n, 72n), A.false_true(three_four(e)))
    case 73n:
      Empty.absurd(C.Best(4n, 73n), A.false_true(three_four(e)))
    case 74n:
      Empty.absurd(C.Best(4n, 74n), A.false_true(three_four(e)))
    case 75n:
      Empty.absurd(C.Best(4n, 75n), A.false_true(three_four(e)))
    case 76n:
      Empty.absurd(C.Best(4n, 76n), A.false_true(three_four(e)))
    case 77n:
      Empty.absurd(C.Best(4n, 77n), A.false_true(three_four(e)))
    case 78n:
      Empty.absurd(C.Best(4n, 78n), A.false_true(three_four(e)))
    case 79n:
      Empty.absurd(C.Best(4n, 79n), A.false_true(three_four(e)))
    case 80n:
      Empty.absurd(C.Best(4n, 80n), A.false_true(three_four(e)))
    case 81n:
      Empty.absurd(C.Best(4n, 81n), A.false_true(three_four(e)))
    case 82n:
      Empty.absurd(C.Best(4n, 82n), A.false_true(three_four(e)))
    case 83n:
      Empty.absurd(C.Best(4n, 83n), A.false_true(three_four(e)))
    case 84n:
      Empty.absurd(C.Best(4n, 84n), A.false_true(three_four(e)))
    case 85n:
      Empty.absurd(C.Best(4n, 85n), A.false_true(three_four(e)))
    case 86n:
      Empty.absurd(C.Best(4n, 86n), A.false_true(three_four(e)))
    case 87n:
      Empty.absurd(C.Best(4n, 87n), A.false_true(three_four(e)))
    case 88n:
      Empty.absurd(C.Best(4n, 88n), A.false_true(three_four(e)))
    case 89n:
      Empty.absurd(C.Best(4n, 89n), A.false_true(three_four(e)))
    case 90n:
      Empty.absurd(C.Best(4n, 90n), A.false_true(three_four(e)))
    case 91n:
      best_91()
    case 92n:
      best_92()
    case 93n:
      best_93()
    case 94n:
      best_94()
    case 95n:
      best_95()
    case 96n:
      best_96()
    case 97n:
      best_97()
    case 98n:
      best_98()
    case 99n:
      best_99()
    case 100n:
      best_100()
    case 101n:
      best_101()
    case 102n:
      best_102()
    case 103n:
      best_103()
    case 104n:
      best_104()
    case 105n:
      best_105()
    case 106n:
      best_106()
    case 107n:
      best_107()
    case 108n:
      best_108()
    case 109n:
      best_109()
    case 110n:
      best_110()
    case 111n:
      best_111()
    case 112n:
      best_112()
    case 113n:
      best_113()
    case 114n:
      best_114()
    case 115n:
      best_115()
    case 116n:
      best_116()
    case 117n:
      best_117()
    case 118n:
      best_118()
    case 119n:
      best_119()
    case 120n:
      best_120()
    case 121n+r:
      Empty.absurd(C.Best(4n, 121n+r), A.false_true(le))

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

# ---- Nothing beats 24 and 28 tiles in one copy ----

def once_four(-n: Nat, +q: R.Request, e: {X.copies(4n, q) == n : Nat}, h: N.FloorRow(q, 4n)) -> C3.FloorOf(q, 24n, n):
  %e : C3.FloorOf(q, 24n, _)
  h

law floor_four:
  for leak: Flow.NoLeak()
  for last: Flow.Last()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  F.Floor(Top.official, F.ask(a, p, c, s), F.Plan{24n, 1n})

def floor_four(leak, last, a, p, c, s, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 4n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 4n : Nat}}
  once_four(1n, q, N.one_enough(u, 119n, F.units_pos(q, {==}), C.upto(4n, u, e)),
    C3.floor_at(X.place(Old.best_row(X.prints(), F.units(q))), 4n, q, row_four(u, e, C.upto(4n, u, e)),
      C3.floor_in(q, X.prints(), {==}, r => i => X.find(r, i),
        N.floor_of(q, {==}, Top.rooms_over(q, Rooms.rooms_four(leak, last, a, p, c, s, need))))))

def once_five(-n: Nat, +q: R.Request, e: {X.copies(5n, q) == n : Nat}, h: N.FloorRow(q, 5n)) -> C3.FloorOf(q, 28n, n):
  %e : C3.FloorOf(q, 28n, _)
  h

law floor_five:
  for leak: Flow.NoLeak()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  F.Floor(Top.official, F.ask(a, p, c, s), F.Plan{28n, 1n})

def floor_five(leak, a, p, c, s, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 5n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 5n : Nat}}
  once_five(1n, q, N.one_enough(u, 149n, F.units_pos(q, {==}), C.upto(5n, u, e)),
    C3.floor_at(X.place(Old.best_row(X.prints(), F.units(q))), 5n, q, row_five(u, e, C.upto(5n, u, e)),
      C3.floor_in(q, X.prints(), {==}, r => i => X.find(r, i),
        N.floor_of(q, {==}, Top.rooms_over(q, Rooms.rooms_five(leak, a, p, c, s, need))))))

# ---- The prints ----

# FourPrint.four, written out.
def six_by_four(+w: R.Rate) -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}]}

def design_four(+w: R.Rate) -> {six_by_four(w) == X.made(Four.four(), w, R.scale(2n, w)) : B.Design}:
  {==}

# Table.chosen(5n), connected for w coal and 2 w sand.
def seven_by_four(+w: R.Rate) -> B.Design:
  X.made(X.chosen(5n), w, R.scale(2n, w))

def five_ports() -> K.TwoPorts(X.chosen(5n)):
  ({==}, c => s => {==})

law named_four:
  for leak: Flow.NoLeak()
  for last: Flow.Last()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  N.Best(F.ask(a, p, c, s), X.design_of(Four.four(), F.ask(a, p, c, s), 1n), 24n, 1n)

def named_four(leak, last, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 4n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 4n : Nat}}
  C3.one_serves(120n, 4n, Four.four(), X.core_of(4n, Four.four(), Four.good()), Run.four_any(), Four.ports(), q, 1n, {==}, fit,
    C3.once(1n, q, 120n, N.one_enough(u, 119n, F.units_pos(q, {==}), C.upto(4n, u, e)), X.times_enough(120n, q, {==}, {==})),
    24n, {==}, floor_four(leak, last, a, p, c, s, need))

law named_five:
  for claim: Up.AnyUp(X.chosen(5n), X.rate(150n))
  for leak: Flow.NoLeak()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 5n : Nat}
  N.Best(F.ask(a, p, c, s), X.design_of(X.chosen(5n), F.ask(a, p, c, s), 1n), 28n, 1n)

def named_five(claim, leak, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 5n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 5n : Nat}}
  C3.one_serves(150n, 5n, X.chosen(5n), X.core(5n, {==}), claim, five_ports(), q, 1n, {==}, fit,
    C3.once(1n, q, 150n, N.one_enough(u, 149n, F.units_pos(q, {==}), C.upto(5n, u, e)), X.times_enough(150n, q, {==}, {==})),
    28n, {==}, floor_five(leak, a, p, c, s, need))

# r is less than t, so what is more than t is more than r.
def more_than(+w: R.Rate, +r: R.Rate, +t: R.Rate, b: Bool, +e: {R.is_le(w, r) == b : Bool}, +le: R.Le(r, t), +more: N.More(w, t)) -> N.More(w, r):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(N.More(w, r), A.true_false(Equal.trans(Bool, True{}, R.is_le(w, t), False{}, Equal.sym(Bool, R.is_le(w, t), True{}, R.trans(w, r, t, e, le)), more)))

# ---- In plain numbers ----

law best_6x4:
  for leak: Flow.NoLeak()
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, six_by_four(w), 24n, 1n)

def best_6x4(leak, last, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, six_by_four(R.Rate{0n, p}), 24n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      N.best_as(six_by_four(v), X.made(Four.four(), v, R.scale(2n, v)), F.ask(a, p, c, s), 24n, 1n, design_four(R.Rate{1n+a, p}),
        N.best_as(X.made(Four.four(), v, R.scale(2n, v)), X.design_of(Four.four(), F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 24n, 1n, N.one_copy(Four.four(), v, c, s),
          named_four(leak, last, a, p, c, s, (coal, sand),
            N.smelters(a, p, c, s, 3n, more_than(v, N.rate_of(3n), R.Rate{9n, 1n}, R.is_le(v, N.rate_of(3n)), {==}, {==}, more), R.trans(v, R.Rate{6n, 0n}, N.rate_of(4n), le, {==})))))

law best_7x4:
  for claim: Up.AnyUp(X.chosen(5n), X.rate(150n))
  for leak: Flow.NoLeak()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{6n, 0n})
  for +le: R.Le(w, R.Rate{15n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, seven_by_four(w), 28n, 1n)

def best_7x4(claim, leak, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, seven_by_four(R.Rate{0n, p}), 28n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      N.best_as(seven_by_four(v), X.made(X.chosen(5n), v, R.scale(2n, v)), F.ask(a, p, c, s), 28n, 1n, {==},
        N.best_as(X.made(X.chosen(5n), v, R.scale(2n, v)), X.design_of(X.chosen(5n), F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 28n, 1n, N.one_copy(X.chosen(5n), v, c, s),
          named_five(claim, leak, a, p, c, s, (coal, sand),
            N.smelters(a, p, c, s, 4n, more_than(v, N.rate_of(4n), R.Rate{6n, 0n}, R.is_le(v, N.rate_of(4n)), {==}, {==}, more), R.trans(v, R.Rate{15n, 1n}, N.rate_of(5n), le, {==})))))
