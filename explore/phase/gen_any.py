# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_runs.py.
# Writes WeaverClose.bend (the claim for the 4x2, for any tables of belt rows that pass the check) and
# WeaverAny.bend (the same with the tables put in).
import os
HERE = os.path.dirname(os.path.abspath(__file__))
ns = {'__file__': f'{HERE}/gen_runs.py'}
exec(open(f'{HERE}/gen_runs.py').read(), ns)
A, FX, GD, names = ns['A'], ns['FX'], ns['GD'], ns['names']
NUM = ns['NUM']; WHN = ns['g']['g']
s = open(f'{HERE}/src_bend/WeaverRuns.bend').read()
s = s[:s.index('# The 4x2 over any')].replace('import ./WeaverStep.bend as St\n', '').replace('import ./Rate', '''import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./WeaverRuns.bend as Ru
import ./WeaverStart.bend as St
import ./WeaverStep.bend as Sp
import ./WeaverClock.bend as Ck
import ./Rate''') + '''# For any tables of belt rows that pass the check of PyraTable.bend (WeaverAny.bend
# puts them in): THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO
# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in, for every
# neighbour order: under Nominal timing it delivers the phase fabric, under Float the
# weaver does the work for it (AnyUp of GenUp.bend for the recipe phase_fabric).
# Written by explore/phase/gen_any.py and fill.py.

# ---- Numbers ----

def cancel(+k: Nat, +a: Nat, +b: Nat, +le: T.Le(Nat.mul(1n+k, a), Nat.mul(1n+k, b)), o: {Nat.is_lt(b, a) == True{} : Bool} | {Nat.is_le(a, b) == True{} : Bool}) -> T.Le(a, b):
  match o:
    case Inl{h}:
      Empty.absurd(T.Le(a, b), A.lt_not_le(Nat.mul(1n+k, b), Nat.mul(1n+k, a), A.mul_lt_mul_l(k, b, a, h), le))
    case Inr{h}:
      h

def cancel_by(u: Nat, +a: Nat, +b: Nat, +pos: T.Le(1n, u), +le: T.Le(Nat.mul(u, a), Nat.mul(u, b))) -> T.Le(a, b):
  match u:
    case 0n:
      Empty.absurd(T.Le(a, b), M.clash(pos))
    case 1n++k:
      cancel(k, a, b, le, A.lt_or_ge(b, a))

# The last field of a rate in items a tick: per_tick(Rate{n, d}) is Rate{n, sixty(d)}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def sixty_is(+d: Nat) -> {1n+sixty(d) == Nat.mul(60n, 1n+d) : Nat}:
  A.le_antisym(1n+sixty(d), Nat.mul(60n, 1n+d), @lin{{ 1 + (d + 59*(1+d)) <= 60*(1+d) }}, @lin{{ 60*(1+d) <= 1 + (d + 59*(1+d)) }})

# k (X (P B)) = P (k (X B))
def turn(+k: Nat, +X: Nat, +P: Nat, +B: Nat) -> {Nat.mul(k, Nat.mul(X, Nat.mul(P, B))) == Nat.mul(P, Nat.mul(k, Nat.mul(X, B))) : Nat}:
  Equal.trans(Nat, Nat.mul(k, Nat.mul(X, Nat.mul(P, B))), Nat.mul(k, Nat.mul(P, Nat.mul(X, B))), Nat.mul(P, Nat.mul(k, Nat.mul(X, B))),
    Equal.cong(Nat, Nat, z => Nat.mul(k, z), Nat.mul(X, Nat.mul(P, B)), Nat.mul(P, Nat.mul(X, B)), R.mul_left(X, P, B)), R.mul_left(k, P, Nat.mul(X, B)))

# What a maker needs of an item that goes in m at a time is guaranteed: k = 120 / m
# (the item's worth in work steps). m a (1 + d) <= e (1 + p).
def supply.at(+K: Nat, +m: Nat, +k: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +h: T.Le(Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p)), +c: {K == Nat.mul(k, m) : Nat}) ->
    T.Le(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(k, 1n+sixty(p)))):
  %Equal.sym(Nat, 1n+sixty(d), Nat.mul(60n, 1n+d), sixty_is(d)) : T.Le(Nat.mul(Nat.mul(K, a), _), Nat.mul(e, Nat.mul(k, 1n+sixty(p))))
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(Nat.mul(K, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(k, _)))
  %Equal.sym(Nat, K, Nat.mul(k, m), c) : T.Le(Nat.mul(Nat.mul(_, a), Nat.mul(60n, 1n+d)), Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))))
  +l1 = {Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d)), Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))),
    R.mul_left(Nat.mul(Nat.mul(k, m), a), 60n, 1n+d), Equal.cong(Nat, Nat, z => Nat.mul(60n, z), Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d), Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)),
      Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), 1n+d), Nat.mul(Nat.mul(k, Nat.mul(m, a)), 1n+d), Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)), Equal.cong(Nat, Nat, z => Nat.mul(z, 1n+d), Nat.mul(Nat.mul(k, m), a), Nat.mul(k, Nat.mul(m, a)), A.mul_assoc(k, m, a)), A.mul_assoc(k, Nat.mul(m, a), 1n+d)))) :
    {Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)) == Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))) : Nat}}
  +l2 = {Equal.trans(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))), Nat.mul(e, Nat.mul(60n, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))),
    Equal.cong(Nat, Nat, z => Nat.mul(e, z), Nat.mul(k, Nat.mul(60n, 1n+p)), Nat.mul(60n, Nat.mul(k, 1n+p)), R.mul_left(k, 60n, 1n+p)),
    Equal.trans(Nat, Nat.mul(e, Nat.mul(60n, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(e, Nat.mul(k, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))), R.mul_left(e, 60n, Nat.mul(k, 1n+p)), Equal.cong(Nat, Nat, z => Nat.mul(60n, z), Nat.mul(e, Nat.mul(k, 1n+p)), Nat.mul(k, Nat.mul(e, 1n+p)), R.mul_left(e, k, 1n+p)))) :
    {Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))) == Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))) : Nat}}
  %Equal.sym(Nat, Nat.mul(Nat.mul(Nat.mul(k, m), a), Nat.mul(60n, 1n+d)), Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))), l1) : T.Le(_, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))))
  %Equal.sym(Nat, Nat.mul(e, Nat.mul(k, Nat.mul(60n, 1n+p))), Nat.mul(60n, Nat.mul(k, Nat.mul(e, 1n+p))), l2) : T.Le(Nat.mul(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d))), _)
  A.mul_le_mul_l(60n, Nat.mul(k, Nat.mul(Nat.mul(m, a), 1n+d)), Nat.mul(k, Nat.mul(e, 1n+p)), A.mul_le_mul_l(k, Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p), h))

# The same times B, the last fields of the other inlets.
def supply(+K: Nat, +m: Nat, +k: Nat, +a: Nat, +p: Nat, +e: Nat, +d: Nat, +B: Nat, +h: T.Le(Nat.mul(Nat.mul(m, a), 1n+d), Nat.mul(e, 1n+p)), +c: {K == Nat.mul(k, m) : Nat}) ->
    T.Le(Nat.mul(Nat.mul(K, a), Nat.mul(1n+sixty(d), B)), Nat.mul(e, Nat.mul(k, Nat.mul(1n+sixty(p), B)))):
  %A.mul_assoc(Nat.mul(K, a), 1n+sixty(d), B) : T.Le(_, Nat.mul(e, Nat.mul(k, Nat.mul(1n+sixty(p), B))))
  %A.mul_assoc(k, 1n+sixty(p), B) : T.Le(Nat.mul(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), B), Nat.mul(e, _))
  %A.mul_assoc(e, Nat.mul(k, 1n+sixty(p)), B) : T.Le(Nat.mul(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), B), _)
  A.mul_le_mul_r(Nat.mul(Nat.mul(K, a), 1n+sixty(d)), Nat.mul(e, Nat.mul(k, 1n+sixty(p))), B, supply.at(K, m, k, a, p, e, d, h, c))

# At most 1/2 a second keeps the weaver busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n})) -> T.Le(Nat.mul(120n, a), 1n+sixty(p)):
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(120n, a), _)
  +l = {(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(1n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(1n, 1n+p))}
  @lin{{ 120*a <= 60*(1+p) ||| 2*a <= 1*(1+p) :: l }}

'''
QV = {'q': 'Nat.mul(12n, D)', 'qc': 'Nat.mul(30n, D)', 'C1': 'Nat.mul(60n, D)', 'C2': '0n', 'V': 'Nat.mul(120n, D)', 'top': 'Nat.mul(449n, D)', 'mI': '15n', 'mS': '35n', 'mO': '29n', 'gI': '5n', 'gS': '12n',
      'late': 'True{}', 'fO': '{==}'}
L_ = lambda g_: '@lin{{ ' + g_ + ' ||| N <= D :: fD }}'
L0 = lambda g_: '@lin{{ ' + g_ + ' }}'
QV.update(f5I=L_('15*N <= 5*(12*D)'), f5S=L_('35*N <= 5*(30*D)'), f4I=L_('449*D + (N + 15*N) <= 36*(12*D) + 60*D'), f4S=L_('449*D + (N + 35*N) <= 36*(30*D) + 0'),
          f9=L0('9*(12*D) + (8*(12*D) + (119*D + 60*D)) <= 449*D'), f9C=L0('3*(30*D) + (8*(30*D) + (119*D + 0)) <= 449*D'), fq=L0('10*(12*D) <= 120*D'), fc=L0('4*(30*D) <= 120*D'), fV=L0('120*D <= 120*D'),
          hq=L_('N <= 12*D'), hqc=L_('N <= 30*D'), hgI=L_('5*N <= 12*D'), hgS=L_('12*N <= 30*D'))
GU = ns['GU']; EW = ns['EW']; RD = '+r0: R.Rate, +r1: R.Rate'
def subst(t, d):
    import re
    return re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, d)) + r')(?![\w(])', lambda m: d[m.group(1)], t)
GF = subst(ns['GF'], QV)
TB = '+rsI: +List<Ta.Page>, +rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, ' + FX[FX.index('+okI'):FX.index(', +fD:')].replace('mI, True', '15n, True').replace('mS, True', '35n, True').replace('mO, False', '29n, False') + ', +skI: M.Yes(Sp.pages_step(rsI, rsI, 5n)), +skS: M.Yes(Sp.pages_step(rsS, rsS, 12n))'
TA_ = A(TB)
P_ = f'{TB}, +codes: +List<Nat>, +N: Nat, +D: Nat, {EW}, {GU}, {RD}, +fD: T.Le(N, D), {GF}'
PA = A(P_)
NUMV = ', '.join(QV.get(n, n) for n in names(NUM))
BT = 'M.Both(Ta.K(RS, Li.P0{}, M.one(), 0n), DRY)'
s += f'''# ---- The start ----

def quiet_belt(+rs: +List<Ta.Page>, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +j: {{Ta.wait(rs, Ta.Ix{{0n, 0n}}) == 0n : Nat}}) ->
    In.In(rs, N, q, C, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{{}}, M.one(), 0n):
  (0n, ((Ta.Ix{{0n, 0n}}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{{0n, 0n}}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({{==}}, {{==}}))))

def quiet_craft(t: M.Timing) -> Be.Left(t, 119n, 0):
  match t:
    case M.Nominal{{}}:
      ({{==}}, {{==}})
    case M.Float{{}}:
      ({{==}}, {{==}})

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Lo.Sell(t, 0n, 119n, D, 0n, 0n, V):
  match t:
    case M.Nominal{{}}:
      @lin{{{{ 119*D <= 0 + (0 + 119*D) }}}}
    case M.Float{{}}:
      Unit{{}}

def quiet_order() -> Or.Ord(32n, Nil{{}}, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  ((({{==}}, {{==}}), (({{==}}, {{==}}), (({{==}}, {{==}}), (({{==}}, {{==}}), (({{==}}, {{==}}), ({{==}}, {{==}})))))))

def quiet({TB}, +t: M.Timing, +N: Nat, +D: Nat, {EW}) -> Wh.Quiet_id(t, {NUMV}, ew0, ew1, 0n, 0n, St.fresh()):
  (quiet_order(), (quiet_belt(rsI, N, Nat.mul(12n, D), Nat.mul(60n, D), ew0, Nat.mul(119n, D), iI, jI), (quiet_belt(rsS, N, Nat.mul(30n, D), 0n, ew1, Nat.mul(119n, D), iS, jS), (quiet_craft(t), (({{==}}, {{==}}), (A.zero_le(Nat.mul(449n, D)), (quiet_sales(t, D, Nat.mul(120n, D)), (A.zero_le(Nat.mul(5n, Nat.mul(12n, D))), A.zero_le(Nat.mul(5n, Nat.mul(30n, D)))))))))))

'''
NAMES = [n for n in names(FX) if n != 'tm']
call = ', '.join(QV.get(n, n) for n in NAMES)
st = 'Wh.state_of(St.fresh(), 0n, False{})'
pl = lambda tm, nm: f'Ru.plant({tm}, True{{}}, codes, r0, r1, {nm})'
def allw(name, fn, tm, nm, out, unit, konst):
    es = ', '.join(f'+e{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in range(2))
    return f'''def {name}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul({unit}n, D), L.gained(~{out}, w, {pl(tm, nm)}, {st})), {konst})):
  Ru.{fn}(w, {call}, 0n, 0n, 0n, False{{}}, St.fresh(), quiet({TA_}, {tm}, N, D, ew0, ew1), @lin{{{{ N <= 449*D ||| N <= D :: fD }}}}, e0, e1)

'''
XS = 'Nat.add(Nat.mul(449n, D), Nat.add(Nat.mul(3n, Nat.mul(120n, D)), Nat.mul(119n, D)))'
s += '# ---- For all arrivals ----\n\n' + allw('all_sold', 'sells', 'M.Nominal{}', '0n', 'G.report', 120, XS)
s += allw('all_work', 'works', 'M.Float{}', '6n', '(q => L.work(q))', 1, 'Nat.mul(449n, D)').replace('Nat.mul(Nat.mul(1n, D), ', 'Nat.mul(D, ')
s += '''# Fair can be used once only, so the two counts are read off it by cases.
def two_settle(a: Bool, b: Bool, +r0: R.Rate, +r1: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e0: {S.settles(L.seen(w, 0n, m, s), r0, 0n) == a : Bool}, +e1: {S.settles(L.seen(w, 1n, m, s), r1, 0n) == b : Bool}, fair: L.Fair([r0, r1], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case False{} b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r0, L.seen(w, 0n, m, s), e0, fair(0n)))
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r1, L.seen(w, 1n, m, s), e1, fair(1n)))
    case True{} True{}:
      ({==}, {==})

'''
# ---- the claim ----
X = '1n+sixty(p)'; P0, P1 = '1n+sixty(d0)', '1n+sixty(d1)'
mul = lambda *a: a[0] if len(a) == 1 else f'Nat.mul({a[0]}, {mul(*a[1:])})'
UU = mul(P0, P1); NN = f'Nat.mul(Nat.mul(120n, a), {UU})'; DD = mul(X, UU)
EWV = {'ew0': mul('12n', X, P1), 'ew1': mul('30n', X, P0)}
RT = '+a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat'
HY = '+h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{1n, 1n})'
s += f'''# ---- The claim ----

def above(+x: Nat, +y: Nat) -> T.Le(1n, Nat.mul(1n+x, 1n+y)):
  A.zero_le(Nat.add(y, Nat.mul(x, 1n+y)))

'''
KK = ('12n', '30n'); MM = ('10n', '4n'); PB = [(P0, P1), (P1, P0)]
def q_eq(i):   # {k (X U) == P_i ew_i}
    k = KK[i]; P, B = PB[i]; t = f'turn({k}, {X}, {P}, {B})'
    if i == 0: return t
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, A.mul_comm({P0}, {P1})) : {{Nat.mul({k}, Nat.mul({X}, _)) == Nat.mul({P}, {EWV[f"ew{i}"]}) : Nat}}; {t})'
def sup(i):
    P, B = PB[i]; t = f'supply(120n, {MM[i]}, {KK[i]}, a, p, e{i}, d{i}, {B}, h{i}, {{==}})'
    if i == 0: return t
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, A.mul_comm({P0}, {P1})) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e{i}, {EWV[f"ew{i}"]})); {t})'
qk = lambda i: f'Nat.mul({KK[i]}, {DD})'
lets = ''.join(f'''  +q{i} = {{{q_eq(i)} : {{{qk(i)} == Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}) : Nat}}}}
''' for i in range(2))
gf = ', '.join(f"A.le_of_eq({qk(i)}, Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}), q{i}), A.le_of_eq(Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}), {qk(i)}, Equal.sym(Nat, {qk(i)}, Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}), q{i})), {sup(i)}" for i in range(2))
WD = '+w: +List<S.Haul>, +codes: +List<Nat>, +r0: R.Rate, +r1: R.Rate'
def fin(name, base, tm, nm, out, num, den, c, tail):
    es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{e{i}, sixty(d{i})}}, 0n))' for i in range(2))
    ga = f'L.gained(~{out}, w, {pl(tm, nm)}, {st})'
    return f'''def {name}({TB}, {WD}, {RT}, {HY}, {es}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, {ga})), Nat.mul({c}n, {X}))):
{lets}  +f = {{A.mul_le_mul_r(Nat.mul(120n, a), {X}, {UU}, slack(a, p, le)) : T.Le({NN}, {DD})}}
  {tail}(a, {X}, {UU}, S.ticks(w), {ga}, above(sixty(d0), sixty(d1)),
    {base}(w, {TA_}, codes, {NN}, {DD}, {EWV['ew0']}, {EWV['ew1']}, e0, sixty(d0), e1, sixty(d1), r0, r1, f, {gf}, s0, s1))

'''
s += f'''# U is taken out of what the runs say, and 120 as well for the sales.
def out_of(+c: Nat, +X: Nat, +U: Nat, +g: Nat) -> {{Nat.mul(Nat.mul(c, Nat.mul(X, U)), g) == Nat.mul(U, Nat.mul(c, Nat.mul(X, g))) : Nat}}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, Nat.mul(X, U)), g), Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))),
    Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(c, Nat.mul(X, U)), Nat.mul(U, Nat.mul(c, X)), Equal.trans(Nat, Nat.mul(c, Nat.mul(X, U)), Nat.mul(Nat.mul(c, X), U), Nat.mul(U, Nat.mul(c, X)), Equal.sym(Nat, Nat.mul(Nat.mul(c, X), U), Nat.mul(c, Nat.mul(X, U)), A.mul_assoc(c, X, U)), A.mul_comm(Nat.mul(c, X), U))),
    Equal.trans(Nat, Nat.mul(Nat.mul(U, Nat.mul(c, X)), g), Nat.mul(U, Nat.mul(Nat.mul(c, X), g)), Nat.mul(U, Nat.mul(c, Nat.mul(X, g))), A.mul_assoc(U, Nat.mul(c, X), g), Equal.cong(Nat, Nat, z => Nat.mul(U, z), Nat.mul(Nat.mul(c, X), g), Nat.mul(c, Nat.mul(X, g)), A.mul_assoc(c, X, g))))

def left_side(+a: Nat, +U: Nat, +t: Nat) -> {{Nat.mul(Nat.mul(Nat.mul(120n, a), U), t) == Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))) : Nat}}:
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.mul(Nat.mul(120n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(120n, a), U), Nat.mul(120n, Nat.mul(a, U)), A.mul_assoc(120n, a, U)), out_of(120n, a, U, t))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h

def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(120n, Nat.mul(X, U)), g), {XS.replace('D)', 'Nat.mul(X, U))')}))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(8n, X))):
  +h1 = {{(%left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), {XS.replace('D)', 'Nat.mul(X, U))')})); %out_of(120n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, {XS.replace('D)', 'Nat.mul(X, U))')})); h) : T.Le(Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), {XS.replace('D)', 'Nat.mul(X, U))')}))}}
  +h2 = {{A.le_of_eq(Nat.mul(960n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(960n, X)), Equal.trans(Nat, Nat.mul(960n, Nat.mul(X, U)), Nat.mul(960n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(960n, X)), Equal.cong(Nat, Nat, z => Nat.mul(960n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(960n, U, X))) : T.Le(Nat.mul(960n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(960n, X)))}}
  +h3 = {{cancel_by(U, Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(960n, X)), pos, sum_out(U, Nat.mul(120n, Nat.mul(X, g)), Nat.mul(960n, X), Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))),
    @lin{{{{ l <= m + k ||| l <= m + (449*xu + (3*(120*xu) + 119*xu)) :: h1 ||| 960*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(960n, X)) ||| xu := Nat.mul(X, U) }}}})) : T.Le(Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(960n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(8n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(8n, X)), cancel(119n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(8n, X)), @lin{{{{ 120*z <= 120*(y + 8*X) ||| 120*z <= 120*y + 960*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}}}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(8n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(449n, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(449n, X))):
  +g1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {{Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}}}
  +l1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(120n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(120n, a), U), Nat.mul(U, Nat.mul(120n, a)), A.mul_comm(Nat.mul(120n, a), U)), A.mul_assoc(U, Nat.mul(120n, a), t)) : {{Nat.mul(Nat.mul(Nat.mul(120n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) : Nat}}}}
  +h1 = {{(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(449n, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, Nat.mul(449n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(449n, Nat.mul(X, U))))}}
  +h2 = {{A.le_of_eq(Nat.mul(449n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(449n, X)), Equal.trans(Nat, Nat.mul(449n, Nat.mul(X, U)), Nat.mul(449n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(449n, X)), Equal.cong(Nat, Nat, z => Nat.mul(449n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(449n, U, X))) : T.Le(Nat.mul(449n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(449n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(449n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(449n, X)), cancel_by(U, Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(449n, X)), pos, sum_out(U, Nat.mul(X, g), Nat.mul(449n, X), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)),
    @lin{{{{ l <= m + k ||| l <= m + v :: h1 ||| v <= k :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) ||| m := Nat.mul(U, Nat.mul(X, g)) ||| k := Nat.mul(U, Nat.mul(449n, X)) ||| v := Nat.mul(449n, Nat.mul(X, U)) }}}})))

'''
s += fin('sold_at', 'all_sold', 'M.Nominal{}', '0n', 'G.report', 'a', None, 8, 'end_sold')
s += fin('work_at', 'all_work', 'M.Float{}', '6n', '(q => L.work(q))', 'Nat.mul(120n, a)', None, 449, 'end_work')

CD = '+c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat'; IN = 'R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1})'
GS = '[' + ', '.join(f'R.Rate{{e{i}, sixty(d{i})}}' for i in range(2)) + ']'
def sure(name, at, tm, nm, out, num, c):
    pl_ = f'Ru.plant({tm}, True{{}}, codes, {IN}, {nm})'
    fair = f'L.Fair({GS}, w, {pl_}, {st})'
    return f"""def {name}_by({TB}, +w: +List<S.Haul>, +codes: +List<Nat>, {CD}, {RT}, {HY}, z: M.Both(M.Yes(S.settles(L.seen(w, 0n, {pl_}, {st}), R.Rate{{e0, sixty(d0)}}, 0n)), M.Yes(S.settles(L.seen(w, 1n, {pl_}, {st}), R.Rate{{e1, sixty(d1)}}, 0n)))) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, L.gained(~{out}, w, {pl_}, {st}))), Nat.mul({c}n, {X}))):
  (s0, s1) = z
  {at}({TA_}, w, codes, {IN}, {A(RT)}, h0, h1, le, s0, s1)

def {name}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, sixty(p)}}, 1n, {GS}, G.Live{{{pl_.replace('codes', 'St.codes_of(l)')}, {st}}}):
  (Nat.mul({c}n, {X}), +w => fair => {name}_by({TA_}, w, St.codes_of(l), {A(CD)}, {A(RT)}, h0, h1, le,
    two_settle(S.settles(L.seen(w, 0n, {pl_.replace('codes', 'St.codes_of(l)')}, {st}), R.Rate{{e0, sixty(d0)}}, 0n), S.settles(L.seen(w, 1n, {pl_.replace('codes', 'St.codes_of(l)')}, {st}), R.Rate{{e1, sixty(d1)}}, 0n),
      R.Rate{{e0, sixty(d0)}}, R.Rate{{e1, sixty(d1)}}, w, {pl_.replace('codes', 'St.codes_of(l)')}, {st}, {{==}}, {{==}}, fair)))

"""
s += sure('sales', 'sold_at', 'M.Nominal{}', '0n', 'G.report', 'a', 8) + sure('toil', 'work_at', 'M.Float{}', '6n', '(q => L.work(q))', 'Nat.mul(120n, a)', 449)
JB = lambda tm: f'G.init(G.Job{{Rs.phase_fabric(), St.p4x2(R.Rate{{c0, b0}}, R.Rate{{c1, b1}}), {tm}, l}})'
LV = lambda tm: f'G.Live{{Ru.plant({tm}, True{{}}, St.codes_of(l), {IN}, 0n), {st}}}'
s += f"""# The 4x2: 8 tiles, cost 338.
def chosen() -> U.Print:
  U.Print{{8n, 338n, St.p4x2(R.Rate{{5n, 0n}}, R.Rate{{2n, 0n}})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.phase_fabric(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.phase_fabric(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.phase_fabric(), chosen(), rs, M.Nominal{{}}, l), U.begin(Rs.phase_fabric(), chosen(), rs, M.Float{{}}, l))

def held2({TB}, r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{1n, 1n}}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{{+a, +p}} R.Rate{{+c0, +b0}} R.Rate{{+c1, +b1}} R.Rate{{+e0, +d0}} R.Rate{{+e1, +d1}}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, St.begin_eq(M.Nominal{{}}, l, {A(CD)})) : L.sure_from(~G.report, R.Rate{{a, sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {A(CD)}, {A(RT)}, h0, h1, le)),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, St.begin_eq(M.Float{{}}, l, {A(CD)})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(120n, a), sixty(p)}}, 1n, {GS}, G.aim(6n, _))
        toil({TA_}, l, {A(CD)}, {A(RT)}, h0, h1, le)), Unit{{}}))

def no_way(-X: Type, e: {{True{{}} == False{{}} : Bool}}) -> X:
  Empty.absurd(X, A.true_false(e))

def held.gs({TB}, +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{1n, 1n}}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{{}}:
      no_way(Held([x0, x1], Nil{{}}, r, l), g)
    case Con{{y0, Nil{{}}}}:
      (+g1, +g2) = g
      no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{{y0, Con{{y1, Con{{z, more}}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      no_way(Held([x0, x1], Con{{y0, Con{{y1, Con{{z, more}}}}}}, r, l), g4)
    case Con{{y0, Con{{y1, Nil{{}}}}}}:
      held2({TA_}, r, x0, x1, y0, y1, l, le, h, g)

def held({TB}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{1n, 1n}}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x0, Nil{{}}}}:
      (+h1, +h2) = h
      no_way(Held([x0], gs, r, l), h2)
    case Con{{x0, Con{{x1, Con{{z, more}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held(Con{{x0, Con{{x1, Con{{z, more}}}}}}, gs, r, l), h4)
    case Con{{x0, Con{{x1, Nil{{}}}}}}:
      held.gs({TA_}, x0, x1, gs, r, l, le, h, g)
"""
def balance(line):
    d = line.count('(') - line.count(')')
    return line + ')' * d if d > 0 else line[:d] if d < 0 else line
s = '\n'.join(balance(l) if l.startswith('  (quiet_order()') or l.startswith('  (({==}, {==}), ((') or l.startswith('  (0n, ((Ta.Ix') else l for l in s.split('\n'))
open(f'{HERE}/src_bend/WeaverClose.bend', 'w').write(s)

open(f'{HERE}/../../model/WeaverAny.bend', 'w').write("""import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./PyraBelt.bend as Tb
import ./WeaverClose.bend as C
import ./Machine.bend as M
import ./PyraLast.bend as Tl
import ./PyraTable.bend as Ta
import ./WeaverOne.bend as On
import ./PyraSlow.bend as Ts
import ./WeaverQuick.bend as Q
import ./WeaverSlow.bend as W
import ./Rate.bend as R

# The tables are checked for the speeds as numbers. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speeds are
# exchanged by an equation.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def ins_ok() -> M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), _, 15n, True{}))
  Tb.ins_closed()

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x2 FOR ONE PHASE WEAVER (8 tiles, cost 338) KEEPS UP AT EVERY RATE UP TO
# 1/2 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the phase fabric, under Float the weaver does the work for it.
law weaver_any:
  U.AnyUp(Rs.phase_fabric(), C.chosen(), R.Rate{1n, 1n})

def weaver_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), Tl.outs(), ins_ok(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, {==}, {==}, Q.ins_step(), W.slow_step(), rs, gs, r, l, le, h, g)
""")
