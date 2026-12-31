#!/usr/bin/env python3
"""Writes src/MultiCruClose.bend: from the sum over ticks to GenUp.AnyUp for the 3x4 with one crucible."""
import os
H = os.path.dirname(os.path.abspath(__file__))
I3 = range(3); j = ', '.join
IT = [(6, 60, 'U1', 'U2', 's', 'qs'), (4, 90, 'U0', 'U2', 'c', 'qc'), (1, 360, 'U0', 'U1', 'y', 'qy')]   # needs, what one is worth (q = c u)
FEW = {0: (6, 5, 2100), 1: (4, 3, 1800), 2: (1, 0, 0)}
TB = '+rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro))'
TA = 'rs, ro, okI, okN, iI, jI, okO, iO, jO, up'
DEN = '2n+Nat.add(Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 1n+Nat.add(p, 0n))))))), p)'
BIG = {2100: (35, 60), 1800: (20, 90), 3240: (36, 90), 3740: (44, 85), 7875: (75, 105)}
c_ = lambda k: f'Nat.mul({BIG[k][0]}n, Nat.mul({BIG[k][1]}n, u))' if k in BIG else f'Nat.mul({k}n, u)'
NUM = f'{c_(4)}, {c_(45)}, {c_(60)}, {c_(90)}, {c_(360)}, {c_(2100)}, {c_(1800)}, {c_(0)}, {c_(3240)}, {c_(3740)}'
o = ['''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./Machine.bend as M
import ./MultiClose.bend as Cl
import ./MultiCruRuns.bend as Ru
import ./MultiCruStart.bend as St
import ./MultiCruStock.bend as Sk
import ./MultiCruTick.bend as Tc
import ./MultiCruTurn.bend as Tn
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraPairExit.bend as Ex
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./Rate.bend as R
import ./Timing.bend as T

# From the sum over ticks to the official claim (GenUp.AnyUp) for the 3x4 with one
# crucible; the two tables come in as arguments. u is the unit all is counted in: a
# tick of the crucible is 4, a silicon 45, a sand 60, a coal 90, a pyratite 360.
# Written by explore/multi/gen_cru_close.py.

# ---- The numbers ----

def all_fit(+N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u))) -> Tc.All(N, Nat.mul(4n, u), Nat.mul(45n, u), Nat.mul(36n, Nat.mul(90n, u)), Nat.mul(44n, Nat.mul(85n, u))):''']
facts = ['N <= 4*u', '15*N <= 45*u', '90*(4*u) <= 8*(45*u)', '8*(45*u) <= 90*(4*u)', '44*(85*u) <= 23*(45*u) + 36*(90*u)', '30*(45*u) + (39*N + 90*(4*u)) <= 44*(85*u) + 4*u', '36*(90*u) + (39*N + 90*(4*u)) <= 44*(85*u) + 4*u']
lin = lambda f: f'@lin{{{{ {f} ||| N <= 3*u :: h }}}}'
def nest(fs): return lin(fs[0]) if len(fs) == 1 else f'({lin(fs[0])}, {nest(fs[1:])})'
o.append('  ' + nest(facts) + '\n')
for i in I3:
    m, c, *_ = IT[i]; a, b, C = FEW[i]; CC = f'{BIG[C][0]}*({BIG[C][1]}*u)' if C else '0*u'
    fs = [f'N <= {c}*u', f'10*N <= {c}*u', f'15*N <= 5*({c}*u)', f'36*(90*u) + (N + 15*N) <= 35*({c}*u) + {CC}', f'{a}*({c}*u) <= 90*(4*u)', f'{b}*({c}*u) + (8*({c}*u) + (90*(4*u) + {CC})) <= 36*(90*u)']
    o.append(f'''def per_{i}(+N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u))) -> Tc.Per(N, Nat.mul(4n, u), {c_(c)}, {c_(C)}, {c_(3240)}, {a}n, {b}n):
  {nest(fs)}
''')
o.append('''def by_60(+c: Nat, +y: Nat, +x: Nat, +h: T.Le(Nat.mul(45n, y), Nat.mul(c, x))) -> T.Le(Nat.mul(45n, Nat.mul(60n, y)), Nat.mul(c, Nat.mul(60n, x))):
  %R.mul_left(60n, 45n, y) : T.Le(_, Nat.mul(c, Nat.mul(60n, x)))
  %R.mul_left(60n, c, x) : T.Le(Nat.mul(60n, Nat.mul(45n, y)), _)
  A.mul_le_mul_l(60n, Nat.mul(45n, y), Nat.mul(c, x), h)
''')
o.append('''# (k a) (m y) = k (m (a y)) is Cl.pull, e (k (m x)) = k (m (e x)) Cl.push.
''')
for i in I3:
    m, c, *_ = IT[i]
    ax = 'a' if m == 1 else 'a'
    o.append(f'''# {m} of item {i} go into eight silicon: what is guaranteed is enough.
def enough_{i}(+a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul({m}n, a), 1n+d), Nat.mul(e, {DEN}))) -> T.Le(Nat.mul(Nat.mul(45n, a), 1n+Cl.sixty(d)), Nat.mul(e, Nat.mul({c}n, 1n+Cl.sixty(p)))):
  %Equal.sym(Nat, 1n+Cl.sixty(d), Nat.mul(60n, 1n+d), Cl.sixty_is(d)) : T.Le(Nat.mul(Nat.mul(45n, a), _), Nat.mul(e, Nat.mul({c}n, 1n+Cl.sixty(p))))
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul({c}n, _)))
  %Equal.sym(Nat, Nat.mul(Nat.mul(45n, a), Nat.mul(60n, 1n+d)), Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), Cl.pull(45n, a, 60n, 1n+d)) : T.Le(_, Nat.mul(e, Nat.mul({c}n, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul({c}n, Nat.mul(60n, 1n+p))), Nat.mul({c}n, Nat.mul(60n, Nat.mul(e, 1n+p))), Cl.push(e, {c}n, 60n, 1n+p)) : T.Le(Nat.mul(45n, Nat.mul(60n, Nat.mul(a, 1n+d))), _)
  +l = {{(%A.mul_assoc({m}n, a, 1n+d) : T.Le(_, Nat.mul(e, {DEN})); h) : T.Le(Nat.mul({m}n, Nat.mul(a, 1n+d)), Nat.mul(e, {DEN}))}}
  +k = {{A.mul_le_mul_l(e, {DEN}, Nat.mul(8n, 1n+p), @lin{{{{ 2 + ((p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + (1 + (p + 0))))))))))))) + p) <= 8*(1+p) }}}}) : T.Le(Nat.mul(e, {DEN}), Nat.mul(e, Nat.mul(8n, 1n+p)))}}
  +n = {{A.le_of_eq(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)), R.mul_left(e, 8n, 1n+p)) : T.Le(Nat.mul(e, Nat.mul(8n, 1n+p)), Nat.mul(8n, Nat.mul(e, 1n+p)))}}
  +z = {{Cl.cancel(3n, Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul({c}n, Nat.mul(e, 1n+p)), @lin{{{{ 4*(45*y) <= 4*({c}*x) ||| {m}*y <= w :: l ||| w <= v :: k ||| v <= 8*x :: n ||| y := Nat.mul(a, 1n+d) ||| x := Nat.mul(e, 1n+p) ||| w := Nat.mul(e, {DEN}) ||| v := Nat.mul(e, Nat.mul(8n, 1n+p)) }}}}, A.lt_or_ge(Nat.mul({c}n, Nat.mul(e, 1n+p)), Nat.mul(45n, Nat.mul(a, 1n+d)))) : T.Le(Nat.mul(45n, Nat.mul(a, 1n+d)), Nat.mul({c}n, Nat.mul(e, 1n+p)))}}
  by_60({c}n, Nat.mul(a, 1n+d), Nat.mul(e, 1n+p), z)
''')
o.append('''# c (X (U W)) = U (c (X W)): the unit has the last field of every feed's rate in it.
def rate_in(+c: Nat, +X: Nat, +V: Nat, +W: Nat) -> {Nat.mul(c, Nat.mul(X, Nat.mul(V, W))) == Nat.mul(V, Nat.mul(c, Nat.mul(X, W))) : Nat}:
  Equal.trans(Nat, Nat.mul(c, Nat.mul(X, Nat.mul(V, W))), Nat.mul(c, Nat.mul(V, Nat.mul(X, W))), Nat.mul(V, Nat.mul(c, Nat.mul(X, W))),
    Equal.cong(Nat, Nat, z => Nat.mul(c, z), Nat.mul(X, Nat.mul(V, W)), Nat.mul(V, Nat.mul(X, W)), R.mul_left(X, V, W)), R.mul_left(c, V, Nat.mul(X, W)))

def feed_in(+k: Nat, +c: Nat, +X: Nat, +V: Nat, +W: Nat, +e: Nat, +h: T.Le(Nat.mul(k, V), Nat.mul(e, Nat.mul(c, X)))) -> T.Le(Nat.mul(k, Nat.mul(V, W)), Nat.mul(e, Nat.mul(c, Nat.mul(X, W)))):
  +m = {A.mul_le_mul_r(Nat.mul(k, V), Nat.mul(e, Nat.mul(c, X)), W, h) : T.Le(Nat.mul(Nat.mul(k, V), W), Nat.mul(Nat.mul(e, Nat.mul(c, X)), W))}
  +l = {(%A.mul_assoc(k, V, W) : T.Le(_, Nat.mul(Nat.mul(e, Nat.mul(c, X)), W)); m) : T.Le(Nat.mul(k, Nat.mul(V, W)), Nat.mul(Nat.mul(e, Nat.mul(c, X)), W))}
  %A.mul_assoc(c, X, W) : T.Le(Nat.mul(k, Nat.mul(V, W)), Nat.mul(e, _))
  %A.mul_assoc(e, Nat.mul(c, X), W) : T.Le(Nat.mul(k, Nat.mul(V, W)), _)
  l

def fits(+a: Nat, +X: Nat, +dd: Nat, +W: Nat, +Q: Nat, +c: Nat, +e: Nat, +eq: {Q == Nat.mul(1n+dd, W) : Nat}, +h: T.Le(Nat.mul(Nat.mul(45n, a), 1n+dd), Nat.mul(e, Nat.mul(c, X)))) -> Tc.Fits(Nat.mul(Nat.mul(45n, a), Q), Nat.mul(c, Nat.mul(X, Q)), Nat.mul(c, Nat.mul(X, W)), e, dd):
  %Equal.sym(Nat, Q, Nat.mul(1n+dd, W), eq) : Tc.Fits(Nat.mul(Nat.mul(45n, a), _), Nat.mul(c, Nat.mul(X, _)), Nat.mul(c, Nat.mul(X, W)), e, dd)
  +r = {rate_in(c, X, 1n+dd, W) : {Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))) == Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))) : Nat}}
  (A.le_of_eq(Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))), Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))), r),
    (A.le_of_eq(Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))), Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))), Equal.sym(Nat, Nat.mul(c, Nat.mul(X, Nat.mul(1n+dd, W))), Nat.mul(1n+dd, Nat.mul(c, Nat.mul(X, W))), r)), feed_in(Nat.mul(45n, a), c, X, 1n+dd, W, e, h)))

# At most 4 a second keeps the crucible busy at most three quarters of the time.
def slack(+a: Nat, +X: Nat, +Q: Nat, +le: T.Le(Nat.mul(15n, a), X)) -> T.Le(Nat.mul(Nat.mul(45n, a), Q), Nat.mul(3n, Nat.mul(X, Q))):
  +m = {A.mul_le_mul_r(Nat.mul(45n, a), Nat.mul(3n, X), Q, @lin{{ 45*a <= 3*X ||| 15*a <= X :: le }}) : T.Le(Nat.mul(Nat.mul(45n, a), Q), Nat.mul(Nat.mul(3n, X), Q))}
  %A.mul_assoc(3n, X, Q) : T.Le(Nat.mul(Nat.mul(45n, a), Q), _)
  m
''')
def pack(l): return l[0] if len(l) == 1 else f'({l[0]}, {pack(l[1:])})'
E_ = '{==}'
qb = lambda i: f'Cl.quiet_belt(rs, N, {c_(IT[i][1])}, {c_(FEW[i][2])}, ew{i}, Nat.mul(90n, {c_(4)}), iI, jI)'
QT = pack([qb(0), qb(1), qb(2), pack([pack(['Ta.Ix{0n, 0n}', 'iO', '(%Equal.sym(Nat, Ta.wait(ro, Ta.Ix{0n, 0n}), 0n, jO) : T.Le(_, 4n); {==})']), pack([E_, E_])]), E_, pack(['Ck.wound_start(tm)', E_]), pack([E_] * 7), f'A.zero_le({c_(3240)})',
  '@lin{{ (0 + N) + ((0 + 4*N) + 90*(4*u)) <= 44*(85*u) + 90*(4*u) ||| N <= 3*u :: h }}'] + [f'A.zero_le(Nat.mul(5n, {c_(k)}))' for k in (60, 90, 360)])
GSN = j(f'+gs{i}: R.Rate' for i in I3)
YES3 = 'M.Both(M.Yes(a), M.Both(M.Yes(b), M.Yes(c)))'
def y3(a, b, c): return f'M.Both(M.Yes({a}), M.Both(M.Yes({b}), M.Yes({c})))'
o.append(f'''# ---- The start ----

def quiet(+tm: M.Timing, +codes: +List<Nat>, {TB}, +N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u)), {j(f'+ew{i}: Nat, +gn{i}: Nat, +gp{i}: Nat' for i in I3)}) ->
    Tc.Quiet(St.fresh(), tm, True{{}}, codes, 0n, rs, ro, N, {NUM}, {j(f'ew{i}, gn{i}, gp{i}' for i in I3)}, 4n, 0n, 0n, 0n):
  {QT}

# Fair can be used once only, so the counts are read off it by cases.
def settle3(a: Bool, b: Bool, c: Bool, {GSN}, +w: +List<S.Haul>, +m: G.Plant, +s: G.State, {j(f"+e{i}: {{S.settles(L.seen(w, {i}n, m, s), gs{i}, 0n) == {x} : Bool}}" for i, x in enumerate('abc'))}, fair: L.Fair([gs0, gs1, gs2], w, m, s)) -> {YES3}:
  match a b c:
    case False{{}} b c:
      Empty.absurd({y3('False{}', 'b', 'c')}, S.broke_never(gs0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{{}} False{{}} c:
      Empty.absurd({y3('True{}', 'False{}', 'c')}, S.broke_never(gs1, L.seen(w, 1n, m, s), e1, fair(1n)))
    case True{{}} True{{}} False{{}}:
      Empty.absurd({y3('True{}', 'True{}', 'False{}')}, S.broke_never(gs2, L.seen(w, 2n, m, s), e2, fair(2n)))
    case True{{}} True{{}} True{{}}:
      ({{==}}, ({{==}}, {{==}}))
''')
PR = f'Ru.plant(tm, True{{}}, codes, 0n, r0, r1, r2)'; S0 = 'Tc.state_of(St.fresh(), 0n, False{})'
Zt = f'Nat.add({c_(3240)}, Nat.add(Nat.add({c_(3740)}, Nat.mul(90n, {c_(4)})), Nat.mul(3n, {c_(45)})))'
WW = ['Nat.mul(U1, U2)', 'Nat.mul(U0, U2)', 'Nat.mul(U0, U1)']
Q = 'Nat.mul(U0, Nat.mul(U1, U2))'
o.append(f'''@def GA = L.gained(~G.report, w, {PR}, {S0})
@def YY = {j(f"+y{i}: M.Yes(S.settles(L.seen(w, {i}n, {PR}, {S0}), R.Rate{{e{i}, dd{i}}}, 0n))" for i in I3)}
def all_sold(+w: +List<S.Haul>, +tm: M.Timing, +codes: +List<Nat>, {TB}, +N: Nat, +u: Nat, +h: T.Le(N, Nat.mul(3n, u)), +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, {j(f"+ew{i}: Nat, +e{i}: Nat, +dd{i}: Nat, +fi{i}: Tc.Fits(N, {c_(IT[i][1])}, ew{i}, e{i}, dd{i})" for i in I3)}, @YY) ->
    T.Le(Nat.add(Nat.mul(N, S.ticks(w)), Nat.mul(0n, {c_(45)})), Nat.add(Nat.mul({c_(45)}, @GA), Nat.add(Nat.mul(90n, {c_(4)}), {Zt}))):
  Ru.sells(w, tm, True{{}}, codes, 0n, rs, ro, N, {NUM}, {j(f'ew{i}, e{i}, dd{i}' for i in I3)}, okI, okN, iI, jI, okO, iO, jO, up, all_fit(N, u, h), per_0(N, u, h), per_1(N, u, h), per_2(N, u, h), fi0, fi1, fi2,
    r0, r1, r2, 0n, 0n, 0n, St.fresh(), 0n, False{{}}, @lin{{{{ 0 + N <= 36*(90*u) ||| N <= 3*u :: h }}}}, y0, y1, y2, quiet(tm, codes, {TA}, N, u, h, {j(f'ew{i}, e{i}, dd{i}' for i in I3)}))

# ---- The claim ----

def big_in(+X: Nat, +Q: Nat) -> {{Nat.mul(75n, Nat.mul(105n, Nat.mul(X, Q))) == Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))) : Nat}}:
  %Equal.sym(Nat, Nat.mul(X, Q), Nat.mul(Q, X), A.mul_comm(X, Q)) : {{Nat.mul(75n, Nat.mul(105n, _)) == Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))) : Nat}}
  Equal.sym(Nat, Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))), Nat.mul(75n, Nat.mul(105n, Nat.mul(Q, X))), Cl.push(Q, 75n, 105n, X))

# Q and 45 are taken out of what the sum says.
def end_sold(+a: Nat, +X: Nat, +Q: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, Q), +h: T.Le(Nat.add(Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Nat.mul(0n, Nat.mul(45n, Nat.mul(X, Q)))), Nat.add(Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g), Nat.add(Nat.mul(90n, Nat.mul(4n, Nat.mul(X, Q))), {Zt.replace(', u)', ', Nat.mul(X, Q))')})))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(175n, X))):
  +l1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Nat.mul(Nat.mul(45n, Nat.mul(a, Q)), t), Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(45n, a), Q), Nat.mul(45n, Nat.mul(a, Q)), A.mul_assoc(45n, a, Q)), Cl.out_of(45n, a, Q, t)) : {{Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t) == Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))) : Nat}}}}
  +k1 = {{A.le_of_eq(Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t), Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), l1)) : T.Le(Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))), Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t))}}
  +k2 = {{A.le_of_eq(Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g), Nat.mul(Q, Nat.mul(45n, Nat.mul(X, g))), Cl.out_of(45n, X, Q, g)) : T.Le(Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g), Nat.mul(Q, Nat.mul(45n, Nat.mul(X, g))))}}
  +k3 = {{A.le_of_eq(Nat.mul(75n, Nat.mul(105n, Nat.mul(X, Q))), Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))), big_in(X, Q)) : T.Le(Nat.mul(75n, Nat.mul(105n, Nat.mul(X, Q))), Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))))}}
  +h3 = {{Cl.cancel_by(Q, Nat.mul(45n, Nat.mul(a, t)), Nat.add(Nat.mul(45n, Nat.mul(X, g)), Nat.mul(75n, Nat.mul(105n, X))), pos, Cl.sum_out(Q, Nat.mul(45n, Nat.mul(X, g)), Nat.mul(75n, Nat.mul(105n, X)), Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))),
    @lin{{{{ l <= m + k ||| n + 0 <= v + (90*(4*xu) + (36*(90*xu) + ((44*(85*xu) + 90*(4*xu)) + 3*(45*xu)))) :: h ||| l <= n :: k1 ||| v <= m :: k2 ||| 75*(105*xu) <= k :: k3 ||| l := Nat.mul(Q, Nat.mul(45n, Nat.mul(a, t))) ||| m := Nat.mul(Q, Nat.mul(45n, Nat.mul(X, g))) ||| k := Nat.mul(Q, Nat.mul(75n, Nat.mul(105n, X))) ||| xu := Nat.mul(X, Q) ||| n := Nat.mul(Nat.mul(Nat.mul(45n, a), Q), t) ||| v := Nat.mul(Nat.mul(45n, Nat.mul(X, Q)), g) }}}})) : T.Le(Nat.mul(45n, Nat.mul(a, t)), Nat.add(Nat.mul(45n, Nat.mul(X, g)), Nat.mul(75n, Nat.mul(105n, X))))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(175n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(175n, X)), Cl.cancel(44n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(175n, X)), @lin{{{{ 45*z <= 45*(y + 175*X) ||| 45*z <= 45*y + 75*(105*X) :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}}}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(175n, X)), Nat.mul(a, t))))

def q_one(+a: Nat, +b: Nat, +c: Nat) -> {{Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}}:
  R.mul_left(a, b, c)

def q_two(+a: Nat, +b: Nat, +c: Nat) -> {{Nat.mul(a, Nat.mul(b, c)) == Nat.mul(c, Nat.mul(a, b)) : Nat}}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(c, Nat.mul(a, b)), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)), A.mul_comm(Nat.mul(a, b), c))
''')
RC = '+a: Nat, +p: Nat, ' + j(f'+e{i}: Nat, +d{i}: Nat' for i in I3) + ', ' + j(f'+h{i}: T.Le(Nat.mul(Nat.mul({IT[i][0]}n, a), 1n+d{i}), Nat.mul(e{i}, {DEN}))' for i in I3) + ', +le: R.Le(R.Rate{a, p}, R.Rate{4n, 0n})'
RCA = 'a, p, ' + j(f'e{i}, d{i}' for i in I3) + ', h0, h1, h2, le'
UU = [f'1n+Cl.sixty(d{i})' for i in I3]
sub = lambda s: s.replace('U0', UU[0]).replace('U1', UU[1]).replace('U2', UU[2])
o.append(f'''@def U0 = {UU[0]}
@def U1 = {UU[1]}
@def U2 = {UU[2]}
@def X = 1n+Cl.sixty(p)
@def Q = Nat.mul(@U0, Nat.mul(@U1, @U2))
@def YS = {j(f"+y{i}: M.Yes(S.settles(L.seen(w, {i}n, {PR}, {S0}), R.Rate{{e{i}, Cl.sixty(d{i})}}, 0n))" for i in I3)}
def pos3(+a: Nat, +b: Nat, +c: Nat) -> T.Le(1n, Nat.mul(1n+a, Nat.mul(1n+b, 1n+c))):
  A.mul_le_mul(1n, 1n+a, 1n, Nat.mul(1n+b, 1n+c), A.zero_le(a), A.mul_le_mul(1n, 1n+b, 1n, 1n+c, A.zero_le(b), A.zero_le(c)))

def sold_at(+w: +List<S.Haul>, +tm: M.Timing, +codes: +List<Nat>, {TB}, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, {RC}, @YS) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(@X, Nat.mul(1n, @GA)), Nat.mul(175n, @X))):
  end_sold(a, @X, @Q, S.ticks(w), @GA, pos3(Cl.sixty(d0), Cl.sixty(d1), Cl.sixty(d2)),
    all_sold(w, tm, codes, {TA}, Nat.mul(Nat.mul(45n, a), @Q), Nat.mul(@X, @Q), slack(a, @X, @Q, Cl.slack(a, p, le)), r0, r1, r2,
''' + ',\n'.join(f'''      Nat.mul({IT[i][1]}n, Nat.mul(@X, {['Nat.mul(@U1, @U2)', 'Nat.mul(@U0, @U2)', 'Nat.mul(@U0, @U1)'][i]})), e{i}, Cl.sixty(d{i}), fits(a, @X, Cl.sixty(d{i}), {['Nat.mul(@U1, @U2)', 'Nat.mul(@U0, @U2)', 'Nat.mul(@U0, @U1)'][i]}, @Q, {IT[i][1]}n, e{i}, {['{==}', 'q_one(@U0, @U1, @U2)', 'q_two(@U0, @U1, @U2)'][i]}, enough_{i}(a, p, e{i}, d{i}, h{i}))''' for i in I3) + ''',
      y0, y1, y2))
''')
XB = j(f'+x{i}: Nat, +b{i}: Nat' for i in I3); XBN = j(f'x{i}, b{i}' for i in I3)
PT = j(f'R.per_tick(R.Rate{{x{i}, b{i}}})' for i in I3)
PRL = f'Ru.plant(tm, True{{}}, St.codes_of(l), 0n, {PT})'
GSR = '[' + j(f'R.Rate{{e{i}, Cl.sixty(d{i})}}' for i in I3) + ']'
JOB = f'G.Job{{Rs.crucible_silicon(), St.p3x4({j(f"R.Rate{{x{i}, b{i}}}" for i in I3)}), tm, l}}'
YT = lambda i: f'M.Yes(S.settles(L.seen(w, {i}n, {PRL}, {S0}), R.Rate{{e{i}, Cl.sixty(d{i})}}, 0n))'
o.append(f'''def sold_by(+w: +List<S.Haul>, +tm: M.Timing, {TB}, +l: B.Luck, {XB}, {RC}, ys: M.Both({YT(0)}, M.Both({YT(1)}, {YT(2)}))) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(@X, Nat.mul(1n, L.gained(~G.report, w, {PRL}, {S0}))), Nat.mul(175n, @X))):
  (y0, r) = ys
  (y1, y2) = r
  sold_at(w, tm, St.codes_of(l), {TA}, {PT}, {RCA}, y0, y1, y2)

def sales(+tm: M.Timing, {TB}, +l: B.Luck, {XB}, {RC}) ->
    L.sure_from(~G.report, R.Rate{{a, Cl.sixty(p)}}, 1n, {GSR}, G.Live{{{PRL}, {S0}}}):
  (Nat.mul(175n, @X), +w => fair => sold_by(w, tm, {TA}, l, {XBN}, {RCA},
    settle3({j(f"S.settles(L.seen(w, {i}n, {PRL}, {S0}), R.Rate{{e{i}, Cl.sixty(d{i})}}, 0n)" for i in I3)}, {j(f"R.Rate{{e{i}, Cl.sixty(d{i})}}" for i in I3)}, w, {PRL}, {S0}, {{==}}, {{==}}, {{==}}, fair)))

# THE PRINT: 12 tiles, cost 311.
def chosen() -> U.Print:
  U.Print{{12n, 311n, St.p3x4(R.Rate{{6n, 0n}}, R.Rate{{4n, 0n}}, R.Rate{{1n, 0n}})}}

def Fits(+cs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), cs, Rs.crucible_silicon(), r, G.tiles_of(U.base_of(chosen())))

def Held(+cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.crucible_silicon(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.crucible_silicon(), chosen(), cs, M.Nominal{{}}, l), U.begin(Rs.crucible_silicon(), chosen(), cs, M.Float{{}}, l))

def begins(+tm: M.Timing, {TB}, +l: B.Luck, {XB}, {RC}) ->
    L.sure_from(~G.report, R.Rate{{a, Cl.sixty(p)}}, 1n, {GSR}, G.init({JOB})):
  %Equal.sym(G.Live, G.init({JOB}), G.Live{{{PRL}, {S0}}}, St.begin_eq(tm, l, {XBN})) : L.sure_from(~G.report, R.Rate{{a, Cl.sixty(p)}}, 1n, {GSR}, _)
  sales(tm, {TA}, l, {XBN}, {RCA})

def held3({TB}, r: R.Rate, {j(f"x{i}: R.Rate" for i in I3)}, {j(f"y{i}: R.Rate" for i in I3)}, +l: B.Luck, +le: R.Le(r, R.Rate{{4n, 0n}}), g: Fits([y0, y1, y2], r)) -> Held([x0, x1, x2], [y0, y1, y2], r, l):
  match r x0 x1 x2 y0 y1 y2:
    case R.Rate{{+a, +p}} {' '.join(f'R.Rate{{+x{i}, +b{i}}}' for i in I3)} {' '.join(f'R.Rate{{+e{i}, +d{i}}}' for i in I3)}:
      (g1, g2) = g
      (+h0, k0) = g1
      (g3, g4) = g2
      (+h1, k1) = g3
      (g5, g6) = g4
      (+h2, k2) = g5
      (begins(M.Nominal{{}}, {TA}, l, {XBN}, {RCA}), begins(M.Float{{}}, {TA}, l, {XBN}, {RCA}))
''')
def shape(fn, sig, nm, other, arg, final):
    H_ = (lambda l: f'Held({l}, gs, r, l)') if nm == 'cs' else (lambda l: f'Held([x0, x1, x2], {l}, r, l)')
    b = 'x' if nm == 'cs' else 'y'; g = arg
    return f'''def {fn}({sig}:
  match {nm}:
    case Nil{{}}:
      Cl.no_way({H_('Nil{}')}, {g})
    case Con{{+{b}0, Nil{{}}}}:
      ({g}1, {g}2) = {g}
      Cl.no_way({H_(f'[{b}0]')}, {g}2)
    case Con{{+{b}0, Con{{+{b}1, Nil{{}}}}}}:
      ({g}1, {g}2) = {g}
      ({g}3, {g}4) = {g}2
      Cl.no_way({H_(f'[{b}0, {b}1]')}, {g}4)
    case Con{{+{b}0, Con{{+{b}1, Con{{+{b}2, Con{{+z, +more}}}}}}}}:
      ({g}1, {g}2) = {g}
      ({g}3, {g}4) = {g}2
      ({g}5, {g}6) = {g}4
      Cl.no_way({H_(f'Con{{{b}0, Con{{{b}1, Con{{{b}2, Con{{z, more}}}}}}}}')}, {g}6)
    case Con{{+{b}0, Con{{+{b}1, Con{{+{b}2, Nil{{}}}}}}}}:
      {final}
'''
o.append(shape('held.gs', f'{TB}, +x0: R.Rate, +x1: R.Rate, +x2: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{4n, 0n}}), g: Fits(gs, r)) -> Held([x0, x1, x2], gs, r, l)', 'gs', '', 'g', f'held3({TA}, r, x0, x1, x2, y0, y1, y2, l, le, g)'))
o.append(shape('held', f'{TB}, cs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{4n, 0n}}), h: Fits(cs, r), g: Fits(gs, r)) -> Held(cs, gs, r, l)', 'cs', '', 'h', f'held.gs({TA}, x0, x1, x2, gs, r, l, le, g)'))
open(f'{H}/src/MultiCruClose.bend', 'w').write('\n'.join(o))
