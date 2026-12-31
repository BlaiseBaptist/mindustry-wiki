# Writes src_bend/WeaverPairClose.bend (the claim for the 4x3 with two weavers, for any tables of belt rows that pass
# the check) and model/WeaverPairAny.bend (the same with the tables put in). Text taken over from gen_any.py.
from gen_pairruns import *
SRC = HEAD.replace('import ./WeaverPairWhole', "import ./GenUp.bend as U\nimport ../Inventory.bend as I\nimport ./GenLaw.bend as L\nimport ./WeaverClose.bend as Cl\nimport ./WeaverPairRuns.bend as Ru\nimport ./WeaverPairStart.bend as Ss\nimport ./WeaverPairWhole")
s = SRC + """# For any tables of belt rows that pass the check of PyraTable.bend (WeaverPairAny.bend puts
# them in): THE 4x3 FOR TWO PHASE WEAVERS (12 tiles, cost 674) KEEPS UP AT EVERY RATE UP TO
# 1 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in, for every
# neighbour order: under Nominal timing it delivers the phase fabric, under Float the
# weavers do the work for it (AnyUp of GenUp.bend for the recipe phase fabric).
# Written by explore/phase/gen_pairany.py and fill.py.

# At most one a second keeps the weavers busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n})) -> T.Le(Nat.mul(120n, a), Nat.mul(2n, 1n+Cl.sixty(p))):
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(120n, a), Nat.mul(2n, _))
  +l = {(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(2n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(2n, 1n+p))}
  @lin{{ 120*a <= 2*(60*(1+p)) ||| 2*a <= 2*(1+p) :: l }}

def slack_u(+a: Nat, +X: Nat, +U: Nat, +h: T.Le(Nat.mul(120n, a), Nat.mul(2n, X))) -> T.Le(Nat.mul(Nat.mul(120n, a), U), Nat.mul(2n, Nat.mul(X, U))):
  %A.mul_assoc(2n, X, U) : T.Le(Nat.mul(Nat.mul(120n, a), U), _)
  A.mul_le_mul_r(Nat.mul(120n, a), Nat.mul(2n, X), U, h)

"""
A_ = arg
QV = {'q': 'Nat.mul(12n, D)', 'qc': 'Nat.mul(30n, D)', 'C1': 'Nat.mul(831n, D)', 'C2': '0n', 'V': 'Nat.mul(120n, D)', 'top': 'Nat.mul(1590n, D)', 'tq': 'Nat.mul(1468n, D)', 'mI': '15n', 'mO': '35n', 'gI': '5n', 'late': 'True{}'}
L_ = lambda g_: '@lin{{ ' + g_ + ' ||| N <= 2*D :: fD }}'
L0 = lambda g_: '@lin{{ ' + g_ + ' }}'
QV.update(f5=L_('15*N <= 5*(12*D)'), f5C=L_('15*N <= 5*(30*D)'), f4=L_('1590*D + 2*D + 15*N <= 66*(12*D) + 831*D'), f4C=L_('1590*D + 2*D + 15*N <= 66*(30*D) + 0'),
          f9=L0('663*D + (8*(12*D) + 831*D) <= 1590*D'), f9C=L0('33*(30*D) + (8*(30*D) + (238*D + 0)) <= 1468*D'), ft=L0('1468*D + 121*D <= 1590*D'), fA=L0('12*D <= 12*D'), fq=L0('10*(12*D) <= 120*D'), fc=L0('4*(30*D) <= 120*D'), fV=L0('120*D <= 120*D'),
          hq=L_('N <= 12*D'), hqc=L_('N <= 30*D'), hmI=L_('5*N <= 12*D'), hmC=L_('5*N <= 30*D'), fN='fD')
GUD, EWD = dec(GU), dec(EW)
def subst(t, d): return re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, d)) + r')(?![\w(])', lambda m: d[m.group(1)], t)
GFD = subst(dec(GF), QV)
TBL = [('rsI', PG), ('rsO', PG)] + [(n, t.replace('mI, True', '15n, True').replace('mO, True', '35n, True').replace('gI))', '5n))')) for n, t in FACT + HM if n in ('paI', 'skI', 'okI', 'okO', 'upO', 'iI', 'iO', 'jI', 'jO')]
TB = dec(TBL); TA_ = arg(TBL)
RD = dec(RA)
P_ = f'{TB}, +ca: +List<Nat>, +cb: +List<Nat>, +N: Nat, +D: Nat, {EWD}, {GUD}, {RD}, +fD: T.Le(N, Nat.mul(2n, D)), {GFD}'
NUMV = ', '.join(QV.get(n, n) for n, _ in NUMQ)
R238 = 'Nat.mul(Nat.add(119n, 119n), D)'
s += f"""# ---- The start ----

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Iv.Sell(t, 0n, Nat.add(119n, 119n), D, 0n, Nat.add(0n, Nat.add(0n, 0n)), V):
  match t:
    case M.Nominal{{}}:
      @lin{{{{ 238*D <= 0 + (0 + 238*D) }}}}
    case M.Float{{}}:
      Unit{{}}

def quiet_order() -> Od.Ord(48n, Nil{{}}, [0n, 1n, 6n, 7n, 8n, 9n, 10n, 11n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  {'(({==}, {==}), ' * 6}({{==}}, {{==}}){')' * 6}

def quiet({TB}, +t: M.Timing, +N: Nat, +D: Nat, {EWD}) -> Pw.Quiet_id(t, {NUMV}, ew0, ew1, 0n, 0n, 0n, Ss.fresh()):
  {tup(['quiet_order()', '(({==}, {==}), ({==}, {==}))'] + [f'Cl.quiet_belt(rsI, N, Nat.mul({q}n, D), {c}, ew{i}, {R238}, iI, jI)' for i, (q, c) in enumerate(((12, 'Nat.mul(831n, D)'), (30, '0n')))]
    + ['(Cl.quiet_craft(t), Cl.quiet_craft(t))', '(({==}, {==}), Ex.way_empty(rsO, 0n, 0n, 0n, iO, jO))', '{==}', '(Unit{}, Unit{})', 'A.zero_le(Nat.mul(1590n, D))', '((True{}, {==}), (True{}, {==}))', 'quiet_sales(t, D, Nat.mul(120n, D))', 'A.zero_le(Nat.mul(5n, Nat.mul(12n, D)))', 'A.zero_le(Nat.mul(5n, Nat.mul(30n, D)))'])}

"""
FXN = [n for n, _ in FXL if n not in ('tm',)]
call = ', '.join(QV.get(n, n) for n in FXN)
names = lambda t: ', '.join(re.findall(r'\+(\w+): ', t))
st = 'Pw.state_of(Ss.fresh(), 0n, False{})'
pl = lambda tm, nm: f'Ru.plant({tm}, True{{}}, ca, cb, ra, rb, {nm})'
def allw(name, fn, tm, nm, out, unit, konst):
    es = ', '.join(f'+e{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in range(2))
    return f'''def {name}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul({unit}n, D), L.gained(~{out}, w, {pl(tm, nm)}, {st})), {konst})):
  Ru.{fn}(w, {call}, 0n, 0n, 0n, False{{}}, Ss.fresh(), quiet({TA_}, {tm}, N, D, ew0, ew1), @lin{{{{ N <= 1468*D ||| N <= 2*D :: fD }}}}, e0, e1)

'''
XS = 'Nat.add(Nat.mul(1590n, D), Nat.add(Nat.mul(6n, Nat.mul(120n, D)), Nat.mul(238n, D)))'
s += '# ---- For all arrivals ----\n\n' + allw('all_sold', 'sells', 'M.Nominal{}', '0n', 'G.report', 120, XS)
s += allw('all_work', 'works', 'M.Float{}', '6n', '(q => L.work(q))', 1, 'Nat.mul(1590n, D)').replace('Nat.mul(Nat.mul(1n, D), ', 'Nat.mul(D, ')
# ---- the claim ----
X = '1n+Cl.sixty(p)'; P0, P1 = '1n+Cl.sixty(d0)', '1n+Cl.sixty(d1)'
mul = lambda *a: a[0] if len(a) == 1 else f'Nat.mul({a[0]}, {mul(*a[1:])})'
UU = mul(P0, P1); NN = f'Nat.mul(Nat.mul(120n, a), {UU})'; DD = mul(X, UU)
EWV = {'ew0': mul('12n', X, P1), 'ew1': mul('30n', X, P0)}
RT = '+a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat'
HY = '+h0: T.Le(Nat.mul(Nat.mul(10n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(4n, a), 1n+d1), Nat.mul(e1, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 1n})'
s += '# ---- The claim ----\n\n'
def q_eq(i):   # {k (X U) == P_i ew_i}
    k = ('12n', '30n')[i]
    P, B = [(P0, P1), (P1, P0)][i]
    t = f'Cl.turn({k}, {X}, {P}, {B})'
    if i == 0: return t
    sp = f'A.mul_comm({P0}, {P1})'
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, {sp}) : {{Nat.mul({k}, Nat.mul({X}, _)) == Nat.mul({P}, {EWV[f"ew{i}"]}) : Nat}}; {t})'
def sup(i):
    m_, k = (('10n', '12n'), ('4n', '30n'))[i]
    P, B = [(P0, P1), (P1, P0)][i]
    t = f'Cl.supply(120n, {m_}, {k}, a, p, e{i}, d{i}, {B}, h{i}, {{==}})'
    if i == 0: return t
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, A.mul_comm({P0}, {P1})) : T.Le(Nat.mul(Nat.mul(120n, a), _), Nat.mul(e{i}, {EWV[f"ew{i}"]})); {t})'
qk = lambda i: f'Nat.mul({("12n", "30n")[i]}, {DD})'
lets = ''.join(f'''  +q{i} = {{{q_eq(i)} : {{{qk(i)} == Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}) : Nat}}}}
''' for i in range(2))
gf = ', '.join(f"A.le_of_eq({qk(i)}, Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}), q{i}), A.le_of_eq(Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}), {qk(i)}, Equal.sym(Nat, {qk(i)}, Nat.mul({[P0, P1][i]}, {EWV[f'ew{i}']}), q{i})), {sup(i)}" for i in range(2))
WD = '+w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, +ra: R.Rate, +rb: R.Rate'
def fin(name, base, tm, nm, out, num, den, c, tail):
    es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{e{i}, Cl.sixty(d{i})}}, 0n))' for i in range(2))
    ga = f'L.gained(~{out}, w, {pl(tm, nm)}, {st})'
    return f'''def {name}({TB}, {WD}, {RT}, {HY}, {es}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, {ga})), Nat.mul({c}n, {X}))):
{lets}  +f = {{slack_u(a, {X}, {UU}, slack(a, p, le)) : T.Le({NN}, Nat.mul(2n, {DD}))}}
  {tail}(a, {X}, {UU}, S.ticks(w), {ga}, Cl.above(Cl.sixty(d0), Cl.sixty(d1)),
    {base}(w, {TA_}, ca, cb, {NN}, {DD}, {EWV['ew0']}, {EWV['ew1']}, e0, Cl.sixty(d0), e1, Cl.sixty(d1), ra, rb, f, {gf}, s0, s1))

'''
s += f'''def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(120n, Nat.mul(X, U)), g), {XS.replace('D)', 'Nat.mul(X, U))')}))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(22n, X))):
  +h1 = {{(%Cl.left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), {XS.replace('D)', 'Nat.mul(X, U))')})); %Cl.out_of(120n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, {XS.replace('D)', 'Nat.mul(X, U))')})); h) : T.Le(Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))), {XS.replace('D)', 'Nat.mul(X, U))')}))}}
  +h2 = {{A.le_of_eq(Nat.mul(2640n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(2640n, X)), Equal.trans(Nat, Nat.mul(2640n, Nat.mul(X, U)), Nat.mul(2640n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(2640n, X)), Equal.cong(Nat, Nat, z => Nat.mul(2640n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(2640n, U, X))) : T.Le(Nat.mul(2640n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(2640n, X)))}}
  +h3 = {{Cl.cancel_by(U, Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(2640n, X)), pos, Cl.sum_out(U, Nat.mul(120n, Nat.mul(X, g)), Nat.mul(2640n, X), Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))),
    @lin{{{{ l <= m + k ||| l <= m + (1590*xu + (6*(120*xu) + 238*xu)) :: h1 ||| 2640*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(120n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(120n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(2640n, X)) ||| xu := Nat.mul(X, U) }}}})) : T.Le(Nat.mul(120n, Nat.mul(a, t)), Nat.add(Nat.mul(120n, Nat.mul(X, g)), Nat.mul(2640n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(22n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(22n, X)), Cl.cancel(119n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(22n, X)), @lin{{{{ 120*z <= 120*(y + 22*X) ||| 120*z <= 120*y + 2640*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}}}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(22n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(1590n, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(1590n, X))):
  +g1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {{Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}}}
  +l1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(120n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(120n, a), U), Nat.mul(U, Nat.mul(120n, a)), A.mul_comm(Nat.mul(120n, a), U)), A.mul_assoc(U, Nat.mul(120n, a), t)) : {{Nat.mul(Nat.mul(Nat.mul(120n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) : Nat}}}}
  +h1 = {{(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(1590n, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(120n, a), U), t), Nat.add(_, Nat.mul(1590n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(1590n, Nat.mul(X, U))))}}
  +h2 = {{A.le_of_eq(Nat.mul(1590n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1590n, X)), Equal.trans(Nat, Nat.mul(1590n, Nat.mul(X, U)), Nat.mul(1590n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(1590n, X)), Equal.cong(Nat, Nat, z => Nat.mul(1590n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(1590n, U, X))) : T.Le(Nat.mul(1590n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1590n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(1590n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(1590n, X)), Cl.cancel_by(U, Nat.mul(Nat.mul(120n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(1590n, X)), pos, Cl.sum_out(U, Nat.mul(X, g), Nat.mul(1590n, X), Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)),
    @lin{{{{ l <= m + k ||| l <= m + v :: h1 ||| v <= k :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(120n, a), t)) ||| m := Nat.mul(U, Nat.mul(X, g)) ||| k := Nat.mul(U, Nat.mul(1590n, X)) ||| v := Nat.mul(1590n, Nat.mul(X, U)) }}}})))

'''
s += fin('sold_at', 'all_sold', 'M.Nominal{}', '0n', 'G.report', 'a', None, 22, 'end_sold')
s += fin('work_at', 'all_work', 'M.Float{}', '6n', '(q => L.work(q))', 'Nat.mul(120n, a)', None, 1590, 'end_work')

CD = '+c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat'; IN = 'R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1})'
GS = '[' + ', '.join(f'R.Rate{{e{i}, Cl.sixty(d{i})}}' for i in range(2)) + ']'
def sure(name, at, tm, nm, out, num, c):
    pl_ = f'Ru.plant({tm}, True{{}}, ca, cb, {IN}, {nm})'
    fair = f'L.Fair({GS}, w, {pl_}, {st})'
    return f"""def {name}_by({TB}, +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, {CD}, {RT}, {HY}, z: M.Both(M.Yes(S.settles(L.seen(w, 0n, {pl_}, {st}), R.Rate{{e0, Cl.sixty(d0)}}, 0n)), M.Yes(S.settles(L.seen(w, 1n, {pl_}, {st}), R.Rate{{e1, Cl.sixty(d1)}}, 0n)))) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, L.gained(~{out}, w, {pl_}, {st}))), Nat.mul({c}n, {X}))):
  (s0, s1) = z
  {at}({TA_}, w, ca, cb, {IN}, {names(RT)}, h0, h1, le, s0, s1)

def {name}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, Cl.sixty(p)}}, 1n, {GS}, G.Live{{{pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}}}):
  (Nat.mul({c}n, {X}), +w => fair => {name}_by({TA_}, w, Ss.codes_0(l), Ss.codes_1(l), {names(CD)}, {names(RT)}, h0, h1, le,
    Cl.two_settle(S.settles(L.seen(w, 0n, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}), R.Rate{{e0, Cl.sixty(d0)}}, 0n), S.settles(L.seen(w, 1n, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}), R.Rate{{e1, Cl.sixty(d1)}}, 0n),
      R.Rate{{e0, Cl.sixty(d0)}}, R.Rate{{e1, Cl.sixty(d1)}}, w, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}, {{==}}, {{==}}, fair)))

"""
s += sure('sales', 'sold_at', 'M.Nominal{}', '0n', 'G.report', 'a', 22) + sure('toil', 'work_at', 'M.Float{}', '6n', '(q => L.work(q))', 'Nat.mul(120n, a)', 1590)
JB = lambda tm: f'G.init(G.Job{{Rs.phase_fabric(), Ss.p4x3(R.Rate{{c0, b0}}, R.Rate{{c1, b1}}), {tm}, l}})'
LV = lambda tm: f'G.Live{{Ru.plant({tm}, True{{}}, Ss.codes_0(l), Ss.codes_1(l), {IN}, 0n), {st}}}'
s += f"""# The 4x3: 12 tiles, cost 674.
def chosen() -> U.Print:
  U.Print{{12n, 674n, Ss.p4x3(R.Rate{{10n, 0n}}, R.Rate{{4n, 0n}})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.phase_fabric(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.phase_fabric(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.phase_fabric(), chosen(), rs, M.Nominal{{}}, l), U.begin(Rs.phase_fabric(), chosen(), rs, M.Float{{}}, l))

def held2({TB}, r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{2n, 1n}}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{{+a, +p}} R.Rate{{+c0, +b0}} R.Rate{{+c1, +b1}} R.Rate{{+e0, +d0}} R.Rate{{+e1, +d1}}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, Ss.begin_eq(M.Nominal{{}}, l, {names(CD)})) : L.sure_from(~G.report, R.Rate{{a, Cl.sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {names(CD)}, {names(RT)}, h0, h1, le)),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, Ss.begin_eq(M.Float{{}}, l, {names(CD)})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(120n, a), Cl.sixty(p)}}, 1n, {GS}, G.aim(6n, _))
        toil({TA_}, l, {names(CD)}, {names(RT)}, h0, h1, le)), Unit{{}}))

def held.gs({TB}, +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{2n, 1n}}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{{}}:
      Cl.no_way(Held([x0, x1], Nil{{}}, r, l), g)
    case Con{{y0, Nil{{}}}}:
      (+g1, +g2) = g
      Cl.no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{{y0, Con{{y1, Con{{z, more}}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      Cl.no_way(Held([x0, x1], Con{{y0, Con{{y1, Con{{z, more}}}}}}, r, l), g4)
    case Con{{y0, Con{{y1, Nil{{}}}}}}:
      held2({TA_}, r, x0, x1, y0, y1, l, le, h, g)

def held({TB}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{2n, 1n}}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      Cl.no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x0, Nil{{}}}}:
      (+h1, +h2) = h
      Cl.no_way(Held([x0], gs, r, l), h2)
    case Con{{x0, Con{{x1, Con{{z, more}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      Cl.no_way(Held(Con{{x0, Con{{x1, Con{{z, more}}}}}}, gs, r, l), h4)
    case Con{{x0, Con{{x1, Nil{{}}}}}}:
      held.gs({TA_}, x0, x1, gs, r, l, le, h, g)
"""

open('explore/phase/src_bend/WeaverPairClose.bend', 'w').write(s)

open('model/WeaverPairAny.bend', 'w').write("""import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./WeaverAny.bend as An
import ./PyraBelt.bend as Tb
import ./WeaverOne.bend as On
import ./WeaverPace.bend as Pc
import ./WeaverPairClose.bend as C
import ./WeaverPairExit.bend as Ex
import ./WeaverQuick.bend as Q
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The rows of the slow table never move on by more than the way out allows.
def slow_rises() -> M.Yes(Ex.rises(Ts.slow(), Ts.slow())):
  {==}

# The rows of the quick table keep to the pace of WeaverPace.bend. The rows are given as
# an equation, so that nothing has to run the check to compare its types.
def ins_pace() -> M.Yes(Pc.pages_pace(Tb.ins(), On.quick())):
  {==}

# THE 4x3 FOR TWO PHASE WEAVERS (12 tiles, cost 674) KEEPS UP AT EVERY RATE UP TO
# 1 PHASE FABRIC A SECOND, whatever pattern sand and thorium come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the phase fabric, under Float the weavers do the work for it.
law weaver_pair_any:
  U.AnyUp(Rs.phase_fabric(), C.chosen(), R.Rate{2n, 1n})

def weaver_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(TABLES_, rs, gs, r, l, le, h, g)
""".replace('TABLES_', ', '.join({'rsI': 'Tb.ins()', 'rsO': 'Ts.slow()', 'okI': 'An.ins_ok()', 'okO': 'An.slow_ok()', 'upO': 'slow_rises()', 'paI': 'ins_pace()', 'skI': 'Q.ins_step()'}.get(n, '{==}') for n, _ in TBL)))
