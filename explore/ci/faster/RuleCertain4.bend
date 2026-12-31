import Base
import ../../../model/AnyUp.bend as Up
import ../../../model/Arith.bend as A
import ../../../model/Blocks.bend as B
import ./RowPick.bend as C
import ../../../model/Final.bend as F
import ../../../model/Flow.bend as Flow
import ../../../model/FourPrint.bend as Four
import ../../../model/FourSmelters.bend as Run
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

# More than 4.5 and up to 6 silicon a second: one copy of a print of 24 tiles.
#
# best_four is about any print p of 24 tiles for four smelters; best_6x4 about
# the 6x4 of cost 310, written out. Of the table's row 4 only the area is used,
# which the size limit is measured against.
#
# What is still open stands in the arguments:
#   claim   (best_four only) AnyUp(p, 6 a second). For the 6x4 it is proved:
#           FourSmelters.four_any.
#   tight   Tight.NoTight, a fact about small rivals that need all their smelters.
#   last    Flow.Last, that none of ten drawings of four smelters in a strip of
#           two rows works. With both, 24 tiles are the least (Tight.from_four).

# ---- The table's row for 91 to 120 units ----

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

# ---- Nothing beats 24 tiles in one copy ----

law floor_four:
  for tight: Tight.NoTight()
  for last: Flow.Last()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  F.Floor(Top.official, F.ask(a, p, c, s), F.Plan{24n, 1n})

def floor_four(tight, last, a, p, c, s, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 4n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 4n : Nat}}
  S.floor_step(q, {==}, 4n, row_four(u, e, C.upto(4n, u, e)), N.one_enough(u, 119n, F.units_pos(q, {==}), C.upto(4n, u, e)),
    Top.rooms_over(q, Rooms.four_from(Tight.from_four(tight, last), a, p, c, s, need)))

# ---- Any print of 24 tiles ----

law named_four:
  for +t: X.Print
  for +tiles: {X.area_in(t) == 24n : Nat}
  for good: X.Good(4n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(120n))
  for tight: Tight.NoTight()
  for last: Flow.Last()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  N.Best(F.ask(a, p, c, s), X.design_of(t, F.ask(a, p, c, s), 1n), 24n, 1n)

def named_four(t, tiles, good, two, claim, tight, last, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 4n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 4n : Nat}}
  S.step(4n, t, 24n, tiles, good, two, claim, q, {==}, fit, {==}, N.one_enough(u, 119n, F.units_pos(q, {==}), C.upto(4n, u, e)),
    floor_four(tight, last, a, p, c, s, need))

# ---- In plain numbers ----

# A request wants w silicon a second, 9/2 < w <= 6, and has c coal and s sand a
# second, which are enough. The print is connected for w coal and 2 w sand.
law best_four:
  for +t: X.Print
  for +tiles: {X.area_in(t) == 24n : Nat}
  for good: X.Good(4n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(120n))
  for tight: Tight.NoTight()
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, X.made(t, w, R.scale(2n, w)), 24n, 1n)

def best_four(t, tiles, good, two, claim, tight, last, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, X.made(t, R.Rate{0n, p}, R.scale(2n, R.Rate{0n, p})), 24n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      N.best_as(X.made(t, v, R.scale(2n, v)), X.design_of(t, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 24n, 1n, N.one_copy(t, v, c, s),
        named_four(t, tiles, good, two, claim, tight, last, a, p, c, s, (coal, sand), N.smelters(a, p, c, s, 3n, more, R.trans(v, R.Rate{6n, 0n}, R.Rate{12n, 1n}, le, {==}))))

# ---- The 6x4 of cost 310 ----

#   N B B D D .     N power node, O titanium conveyors that let silicon out
#   O B B D D O     left and right, two phase conveyors (1, 2) take coal and
#   A A u v C C     sand from below, u and v are underflow gates
#   A A 1 2 C C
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

law best_6x4:
  for tight: Tight.NoTight()
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, six_by_four(w), 24n, 1n)

def best_6x4(tight, last, w, c, s, more, le, coal, sand):
  N.best_as(six_by_four(w), X.made(Four.four(), w, R.scale(2n, w)), R.Request{w, c, s}, 24n, 1n, design_four(w),
    best_four(Four.four(), {==}, Four.good(), Four.ports(), Run.four_any(), tight, last, w, c, s, more, le, coal, sand))
