import Base
import ../../../model/AnyRuns.bend as Runs
import ../../../model/AnyUp.bend as Up
import ../../../model/Arith.bend as A
import ../../../model/Blocks.bend as B
import ./RowPick.bend as C
import ../../../model/Final.bend as F
import ../../../model/Flow.bend as Flow
import ../../../model/Game.bend as Game
import ../../../model/KeepUp.bend as K
import ../../../model/Law.bend as L
import ../../../model/Machine.bend as M
import ../../../model/NoCross.bend as Rooms
import ../../../model/Ports.bend as P
import ../../../model/Rate.bend as R
import ./RuleBest.bend as N
import ../../../model/RuleTop.bend as Top
import ../../../model/Supply.bend as Supply
import ../../../model/Table.bend as X
import ../../../model/ThreeAny.bend as Run
import ../../../model/ThreeGood.bend as Three
import ../../../model/Top.bend as Old
import ../../../model/Yield.bend as Y

# More than 3 and up to 4.5 silicon a second: one copy of a print of 18 tiles.
#
# best_three is about any print p of 18 tiles for three smelters; best_6x3 about
# the 6x3 of cost 192 (ThreeGood.three), written out. Table.chosen(3n) is another
# print of 18 tiles and is not used: only its area is, which the size limit is
# measured against.
#
# What is still open stands in the arguments:
#   claim   (best_three only) AnyUp(p, 4.5 a second): p keeps up for every
#           arrival pattern. For the 6x3 it is proved: ThreeAny.three_any.
#   leak    Flow.NoLeak, a fact about rivals that need all their smelters. With
#           it, 18 tiles are the least (NoCross.rooms_three).

# ---- The table's row for 61 to 90 units ----

def best_61() -> C.Best(3n, 61n):
  {==}

def best_62() -> C.Best(3n, 62n):
  {==}

def best_63() -> C.Best(3n, 63n):
  {==}

def best_64() -> C.Best(3n, 64n):
  {==}

def best_65() -> C.Best(3n, 65n):
  {==}

def best_66() -> C.Best(3n, 66n):
  {==}

def best_67() -> C.Best(3n, 67n):
  {==}

def best_68() -> C.Best(3n, 68n):
  {==}

def best_69() -> C.Best(3n, 69n):
  {==}

def best_70() -> C.Best(3n, 70n):
  {==}

def best_71() -> C.Best(3n, 71n):
  {==}

def best_72() -> C.Best(3n, 72n):
  {==}

def best_73() -> C.Best(3n, 73n):
  {==}

def best_74() -> C.Best(3n, 74n):
  {==}

def best_75() -> C.Best(3n, 75n):
  {==}

def best_76() -> C.Best(3n, 76n):
  {==}

def best_77() -> C.Best(3n, 77n):
  {==}

def best_78() -> C.Best(3n, 78n):
  {==}

def best_79() -> C.Best(3n, 79n):
  {==}

def best_80() -> C.Best(3n, 80n):
  {==}

def best_81() -> C.Best(3n, 81n):
  {==}

def best_82() -> C.Best(3n, 82n):
  {==}

def best_83() -> C.Best(3n, 83n):
  {==}

def best_84() -> C.Best(3n, 84n):
  {==}

def best_85() -> C.Best(3n, 85n):
  {==}

def best_86() -> C.Best(3n, 86n):
  {==}

def best_87() -> C.Best(3n, 87n):
  {==}

def best_88() -> C.Best(3n, 88n):
  {==}

def best_89() -> C.Best(3n, 89n):
  {==}

def best_90() -> C.Best(3n, 90n):
  {==}

def zero_three(e: {0n == 3n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 0n), 3n, 0n, Equal.sym(Nat, 0n, 3n, e))

def one_three(e: {1n == 3n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 1n), 3n, 1n, Equal.sym(Nat, 1n, 3n, e))

def two_three(e: {2n == 3n : Nat}) -> {False{} == True{} : Bool}:
  Equal.cong(Nat, Bool, x => Nat.is_eq(x, 2n), 3n, 2n, Equal.sym(Nat, 2n, 3n, e))

def row_three(u: Nat, +e: {F.ceil(u, 29n) == 3n : Nat}, le: X.Yes(Nat.is_le(u, 90n))) -> C.Best(3n, u):
  match u:
    case 0n:
      Empty.absurd(C.Best(3n, 0n), A.false_true(zero_three(e)))
    case 1n:
      Empty.absurd(C.Best(3n, 1n), A.false_true(one_three(e)))
    case 2n:
      Empty.absurd(C.Best(3n, 2n), A.false_true(one_three(e)))
    case 3n:
      Empty.absurd(C.Best(3n, 3n), A.false_true(one_three(e)))
    case 4n:
      Empty.absurd(C.Best(3n, 4n), A.false_true(one_three(e)))
    case 5n:
      Empty.absurd(C.Best(3n, 5n), A.false_true(one_three(e)))
    case 6n:
      Empty.absurd(C.Best(3n, 6n), A.false_true(one_three(e)))
    case 7n:
      Empty.absurd(C.Best(3n, 7n), A.false_true(one_three(e)))
    case 8n:
      Empty.absurd(C.Best(3n, 8n), A.false_true(one_three(e)))
    case 9n:
      Empty.absurd(C.Best(3n, 9n), A.false_true(one_three(e)))
    case 10n:
      Empty.absurd(C.Best(3n, 10n), A.false_true(one_three(e)))
    case 11n:
      Empty.absurd(C.Best(3n, 11n), A.false_true(one_three(e)))
    case 12n:
      Empty.absurd(C.Best(3n, 12n), A.false_true(one_three(e)))
    case 13n:
      Empty.absurd(C.Best(3n, 13n), A.false_true(one_three(e)))
    case 14n:
      Empty.absurd(C.Best(3n, 14n), A.false_true(one_three(e)))
    case 15n:
      Empty.absurd(C.Best(3n, 15n), A.false_true(one_three(e)))
    case 16n:
      Empty.absurd(C.Best(3n, 16n), A.false_true(one_three(e)))
    case 17n:
      Empty.absurd(C.Best(3n, 17n), A.false_true(one_three(e)))
    case 18n:
      Empty.absurd(C.Best(3n, 18n), A.false_true(one_three(e)))
    case 19n:
      Empty.absurd(C.Best(3n, 19n), A.false_true(one_three(e)))
    case 20n:
      Empty.absurd(C.Best(3n, 20n), A.false_true(one_three(e)))
    case 21n:
      Empty.absurd(C.Best(3n, 21n), A.false_true(one_three(e)))
    case 22n:
      Empty.absurd(C.Best(3n, 22n), A.false_true(one_three(e)))
    case 23n:
      Empty.absurd(C.Best(3n, 23n), A.false_true(one_three(e)))
    case 24n:
      Empty.absurd(C.Best(3n, 24n), A.false_true(one_three(e)))
    case 25n:
      Empty.absurd(C.Best(3n, 25n), A.false_true(one_three(e)))
    case 26n:
      Empty.absurd(C.Best(3n, 26n), A.false_true(one_three(e)))
    case 27n:
      Empty.absurd(C.Best(3n, 27n), A.false_true(one_three(e)))
    case 28n:
      Empty.absurd(C.Best(3n, 28n), A.false_true(one_three(e)))
    case 29n:
      Empty.absurd(C.Best(3n, 29n), A.false_true(one_three(e)))
    case 30n:
      Empty.absurd(C.Best(3n, 30n), A.false_true(one_three(e)))
    case 31n:
      Empty.absurd(C.Best(3n, 31n), A.false_true(two_three(e)))
    case 32n:
      Empty.absurd(C.Best(3n, 32n), A.false_true(two_three(e)))
    case 33n:
      Empty.absurd(C.Best(3n, 33n), A.false_true(two_three(e)))
    case 34n:
      Empty.absurd(C.Best(3n, 34n), A.false_true(two_three(e)))
    case 35n:
      Empty.absurd(C.Best(3n, 35n), A.false_true(two_three(e)))
    case 36n:
      Empty.absurd(C.Best(3n, 36n), A.false_true(two_three(e)))
    case 37n:
      Empty.absurd(C.Best(3n, 37n), A.false_true(two_three(e)))
    case 38n:
      Empty.absurd(C.Best(3n, 38n), A.false_true(two_three(e)))
    case 39n:
      Empty.absurd(C.Best(3n, 39n), A.false_true(two_three(e)))
    case 40n:
      Empty.absurd(C.Best(3n, 40n), A.false_true(two_three(e)))
    case 41n:
      Empty.absurd(C.Best(3n, 41n), A.false_true(two_three(e)))
    case 42n:
      Empty.absurd(C.Best(3n, 42n), A.false_true(two_three(e)))
    case 43n:
      Empty.absurd(C.Best(3n, 43n), A.false_true(two_three(e)))
    case 44n:
      Empty.absurd(C.Best(3n, 44n), A.false_true(two_three(e)))
    case 45n:
      Empty.absurd(C.Best(3n, 45n), A.false_true(two_three(e)))
    case 46n:
      Empty.absurd(C.Best(3n, 46n), A.false_true(two_three(e)))
    case 47n:
      Empty.absurd(C.Best(3n, 47n), A.false_true(two_three(e)))
    case 48n:
      Empty.absurd(C.Best(3n, 48n), A.false_true(two_three(e)))
    case 49n:
      Empty.absurd(C.Best(3n, 49n), A.false_true(two_three(e)))
    case 50n:
      Empty.absurd(C.Best(3n, 50n), A.false_true(two_three(e)))
    case 51n:
      Empty.absurd(C.Best(3n, 51n), A.false_true(two_three(e)))
    case 52n:
      Empty.absurd(C.Best(3n, 52n), A.false_true(two_three(e)))
    case 53n:
      Empty.absurd(C.Best(3n, 53n), A.false_true(two_three(e)))
    case 54n:
      Empty.absurd(C.Best(3n, 54n), A.false_true(two_three(e)))
    case 55n:
      Empty.absurd(C.Best(3n, 55n), A.false_true(two_three(e)))
    case 56n:
      Empty.absurd(C.Best(3n, 56n), A.false_true(two_three(e)))
    case 57n:
      Empty.absurd(C.Best(3n, 57n), A.false_true(two_three(e)))
    case 58n:
      Empty.absurd(C.Best(3n, 58n), A.false_true(two_three(e)))
    case 59n:
      Empty.absurd(C.Best(3n, 59n), A.false_true(two_three(e)))
    case 60n:
      Empty.absurd(C.Best(3n, 60n), A.false_true(two_three(e)))
    case 61n:
      best_61()
    case 62n:
      best_62()
    case 63n:
      best_63()
    case 64n:
      best_64()
    case 65n:
      best_65()
    case 66n:
      best_66()
    case 67n:
      best_67()
    case 68n:
      best_68()
    case 69n:
      best_69()
    case 70n:
      best_70()
    case 71n:
      best_71()
    case 72n:
      best_72()
    case 73n:
      best_73()
    case 74n:
      best_74()
    case 75n:
      best_75()
    case 76n:
      best_76()
    case 77n:
      best_77()
    case 78n:
      best_78()
    case 79n:
      best_79()
    case 80n:
      best_80()
    case 81n:
      best_81()
    case 82n:
      best_82()
    case 83n:
      best_83()
    case 84n:
      best_84()
    case 85n:
      best_85()
    case 86n:
      best_86()
    case 87n:
      best_87()
    case 88n:
      best_88()
    case 89n:
      best_89()
    case 90n:
      best_90()
    case 91n+r:
      Empty.absurd(C.Best(3n, 91n+r), A.false_true(le))

# ---- Nothing beats 18 tiles in one copy ----

# For any table, as in RuleNamed.best_of.
def floor_in(+q: R.Request, +rows: +List<F.Row>, +some: X.Yes(Old.some_row(rows)), ours: @r:F.Row -> F.Member(r, rows) -> X.Found(r),
  floor: F.Floor(Top.official, q, F.offer(Old.best_row(rows, F.units(q)), F.units(q)))) -> N.FloorRow(q, X.place(Old.best_row(rows, F.units(q)))):
  N.floor_row(q, Old.best_row(rows, F.units(q)), ours(Old.best_row(rows, F.units(q)), Old.best_in(rows, F.units(q), some)), floor)

def floor_at(-k: Nat, -j: Nat, +q: R.Request, e: {k == j : Nat}, h: N.FloorRow(q, k)) -> N.FloorRow(q, j):
  %e : N.FloorRow(q, _)
  h

def FloorOf(+q: R.Request, +a: Nat, +n: Nat) -> Type:
  F.Floor(Top.official, q, F.Plan{a, n})

def floor_once(-n: Nat, +q: R.Request, e: {X.copies(3n, q) == n : Nat}, h: N.FloorRow(q, 3n)) -> FloorOf(q, 18n, n):
  %e : FloorOf(q, 18n, _)
  h

law floor_three:
  for leak: Flow.NoLeak()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  F.Floor(Top.official, F.ask(a, p, c, s), F.Plan{18n, 1n})

def floor_three(leak, a, p, c, s, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 3n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 3n : Nat}}
  floor_once(1n, q, N.one_enough(u, 89n, F.units_pos(q, {==}), C.upto(3n, u, e)),
    floor_at(X.place(Old.best_row(X.prints(), F.units(q))), 3n, q, row_three(u, e, C.upto(3n, u, e)),
      floor_in(q, X.prints(), {==}, r => i => X.find(r, i),
        N.floor_of(q, {==}, Top.rooms_over(q, Rooms.rooms_three(leak, a, p, c, s, need))))))

# ---- Any print of 18 tiles ----

# What the inlets carry, in KeepUp's words (which can be used twice) and back.
def caps_of(+u: Nat, +p: X.Print, h: X.Carries(u, p)) -> K.Caps(p, X.rate(u)):
  (a, b) = h
  (a, b)

def carries_of(+u: Nat, +p: X.Print, h: K.Caps(p, X.rate(u))) -> X.Carries(u, p):
  (a, b) = h
  (a, b)

# n copies of a print with Core that keeps up serve q, if n u units are enough.
def one_serves(+u: Nat, +m: Nat, +p: X.Print, g: X.Core(u, m, p), claim: Up.AnyUp(p, X.rate(u)), two: K.TwoPorts(p), +q: R.Request, +n: Nat,
  +want: Y.Wants(q), fit: Supply.Fits(q), +enough: X.Covers(q, Nat.mul(n, u)), +a: Nat, +tiles: {X.area_in(p) == a : Nat}, floor: FloorOf(q, a, n)) ->
    N.Best(q, X.design_of(p, q, n), a, n):
  (+same, t1) = g
  (cost, t2) = t1
  (range, t3) = t2
  (clean, t4) = t3
  (caps, t5) = t4
  (lit, sound) = t5
  +cap = {caps_of(u, p, caps) : K.Caps(p, X.rate(u))}
  +coal = {L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{}) : R.Rate}
  +sand = {L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{}) : R.Rate}
  ((X.legal_from(u, p, carries_of(u, p, cap), sound, q, n, want, fit, enough),
      Runs.copies_any(p, X.rate(u), claim, two, cap, q, n, want, K.shared_enough(q, n, u, want, enough))),
    (Equal.trans(Nat, F.area(X.made(p, coal, sand)), X.area_in(p), a, X.area_from(p, same, coal, sand), tiles), floor))

def once(-n: Nat, +q: R.Request, +u: Nat, e: {X.times(u, q) == n : Nat}, h: X.Covers(q, Nat.mul(X.times(u, q), u))) -> X.Covers(q, Nat.mul(n, u)):
  %e : X.Covers(q, Nat.mul(_, u))
  h

law named_three:
  for +t: X.Print
  for +tiles: {X.area_in(t) == 18n : Nat}
  for good: X.Good(3n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(90n))
  for leak: Flow.NoLeak()
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for fit: Supply.Fits(F.ask(a, p, c, s))
  for +need: {F.needed(F.ask(a, p, c, s)) == 3n : Nat}
  N.Best(F.ask(a, p, c, s), X.design_of(t, F.ask(a, p, c, s), 1n), 18n, 1n)

def named_three(t, tiles, good, two, claim, leak, a, p, c, s, fit, need):
  +q = {F.ask(a, p, c, s) : R.Request}
  +u = {F.units(q) : Nat}
  +e = {C.units_are(a, p, c, s, 3n, need) : {F.ceil(F.units(F.ask(a, p, c, s)), 29n) == 3n : Nat}}
  one_serves(90n, 3n, t, X.core_of(3n, t, good), claim, two, q, 1n, {==}, fit,
    once(1n, q, 90n, N.one_enough(u, 89n, F.units_pos(q, {==}), C.upto(3n, u, e)), X.times_enough(90n, q, {==}, {==})),
    18n, tiles, floor_three(leak, a, p, c, s, need))

# ---- In plain numbers ----

# A request wants w silicon a second, 3 < w <= 9/2, and has c coal and s sand a
# second, which are enough. The print is connected for w coal and 2 w sand.
law best_three:
  for +t: X.Print
  for +tiles: {X.area_in(t) == 18n : Nat}
  for good: X.Good(3n, t)
  for two: K.TwoPorts(t)
  for claim: Up.AnyUp(t, X.rate(90n))
  for leak: Flow.NoLeak()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, X.made(t, w, R.scale(2n, w)), 18n, 1n)

# 6/2 as it is, for a rate w that is more than 3/1.
def more_six(+w: R.Rate, b: Bool, +e: {R.is_le(w, R.Rate{6n, 1n}) == b : Bool}, +more: N.More(w, R.Rate{3n, 0n})) -> N.More(w, R.Rate{6n, 1n}):
  match b:
    case False{}:
      e
    case True{}:
      Empty.absurd(N.More(w, R.Rate{6n, 1n}), A.true_false(Equal.trans(Bool, True{}, R.is_le(w, R.Rate{3n, 0n}), False{},
        Equal.sym(Bool, R.is_le(w, R.Rate{3n, 0n}), True{}, R.trans(w, R.Rate{6n, 1n}, R.Rate{3n, 0n}, e, {==})), more)))

def best_three(t, tiles, good, two, claim, leak, w, c, s, more, le, coal, sand):
  match w:
    case R.Rate{0n, p}:
      Empty.absurd(N.Best(R.Request{R.Rate{0n, p}, c, s}, X.made(t, R.Rate{0n, p}, R.scale(2n, R.Rate{0n, p})), 18n, 1n), A.true_false(more))
    case R.Rate{1n++a, +p}:
      +v = {R.Rate{1n+a, p} : R.Rate}
      N.best_as(X.made(t, v, R.scale(2n, v)), X.design_of(t, F.ask(a, p, c, s), 1n), F.ask(a, p, c, s), 18n, 1n, N.one_copy(t, v, c, s),
        named_three(t, tiles, good, two, claim, leak, a, p, c, s, (coal, sand),
          N.smelters(a, p, c, s, 2n, more_six(v, R.is_le(v, R.Rate{6n, 1n}), {==}, more), le)))

# ---- The 6x3 of cost 192 ----

#   N O . . I .     O conveyor and I inverted sorter let silicon out above,
#   A A B B C C     two underflow gates (1, 2) take coal and sand from below
#   A A 1 2 C C
def six_by_three(+w: R.Rate) -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

def design_three(+w: R.Rate) -> {six_by_three(w) == X.made(Three.three(), w, R.scale(2n, w)) : B.Design}:
  {==}

law best_6x3:
  for leak: Flow.NoLeak()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  N.Best(R.Request{w, c, s}, six_by_three(w), 18n, 1n)

def best_6x3(leak, w, c, s, more, le, coal, sand):
  N.best_as(six_by_three(w), X.made(Three.three(), w, R.scale(2n, w)), R.Request{w, c, s}, 18n, 1n, design_three(w),
    best_three(Three.three(), {==}, Three.good(), Three.ports(), Run.three_any(), leak, w, c, s, more, le, coal, sand))
