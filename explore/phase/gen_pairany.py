# Writes src_bend/WeaverPairClose.bend (the claim for the 4x3 with two weavers, for any tables of belt rows that pass
# the check) and model/WeaverPairAny.bend (the same with the tables put in). Text taken over from gen_any.py.
from gen_pairruns import *
SRC = HEAD.replace('import ./WeaverPairWhole', "import ./GenUp.bend as U\nimport ../Inventory.bend as I\nimport ./GenLaw.bend as L\nimport ./WeaverClose.bend as Cl\nimport ./WeaverPairRuns.bend as Ru\nimport ./WeaverPairStart.bend as Ss\nimport ./WeaverPairWhole")
s = SRC + """# For any tables of belt rows that pass the check of PyraTable.bend (WeaverPairAny.bend puts
# them in): THE 4x3 FOR TWO PYRATITE MAKERS (12 tiles, cost 174) KEEPS UP AT EVERY RATE UP TO
# 3/2 PYRATITE A SECOND, whatever pattern lead, sand and coal come in, for every
# neighbour order: under Nominal timing it delivers the phase fabric, under Float the
# weavers do the work for it (AnyUp of GenUp.bend for the recipe phase fabric).
# Written by explore/phase/gen_pairany.py and fill.py.

# At most 3/2 a second keeps the weavers busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{3n, 1n})) -> T.Le(Nat.mul(80n, a), Nat.mul(2n, 1n+Cl.sixty(p))):
  %Equal.sym(Nat, 1n+Cl.sixty(p), Nat.mul(60n, 1n+p), Cl.sixty_is(p)) : T.Le(Nat.mul(80n, a), Nat.mul(2n, _))
  +l = {(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(3n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(3n, 1n+p))}
  @lin{{ 80*a <= 2*(60*(1+p)) ||| 2*a <= 3*(1+p) :: l }}

def slack_u(+a: Nat, +X: Nat, +U: Nat, +h: T.Le(Nat.mul(80n, a), Nat.mul(2n, X))) -> T.Le(Nat.mul(Nat.mul(80n, a), U), Nat.mul(2n, Nat.mul(X, U))):
  %A.mul_assoc(2n, X, U) : T.Le(Nat.mul(Nat.mul(80n, a), U), _)
  A.mul_le_mul_r(Nat.mul(80n, a), Nat.mul(2n, X), U, h)

"""
A_ = arg
QV = {'q': 'Nat.mul(40n, D)', 'qc': 'Nat.mul(80n, D)', 'C1': 'Nat.mul(680n, D)', 'C2': '0n', 'V': 'Nat.mul(80n, D)', 'top': 'Nat.mul(1598n, D)', 'mI': '15n', 'mO': '35n', 'late': 'True{}'}
L_ = lambda g_: '@lin{{ ' + g_ + ' ||| N <= 2*D :: fD }}'
L0 = lambda g_: '@lin{{ ' + g_ + ' }}'
QV.update(f5=L_('15*N <= 5*(40*D)'), f5C=L_('15*N <= 5*(80*D)'), f4=L_('1598*D + 2*D + 15*N <= 26*(40*D) + 680*D'), f4C=L_('1598*D + 2*D + 15*N <= 26*(80*D) + 0'),
          f9=L0('11*(40*D) + (8*(40*D) + (238*D + 680*D)) <= 1598*D'), f9C=L0('10*(80*D) + (8*(80*D) + (238*D + 0)) <= 1598*D'), fq=L0('2*(40*D) <= 80*D'), fc=L0('1*(80*D) <= 80*D'), fV=L0('80*D <= 80*D'), gV=L0('80*D <= 80*D'),
          hq=L_('N <= 40*D'), hqc=L_('N <= 80*D'), hmI=L_('15*N <= 40*D'), hmC=L_('15*N <= 80*D'), fN='fD')
GUD, EWD = dec(GU), dec(EW)
def subst(t, d): return re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, d)) + r')(?![\w(])', lambda m: d[m.group(1)], t)
GFD = subst(dec(GF), QV)
TBL = [('rsI', PG), ('rsO', PG)] + [(n, t.replace('mI, True', '15n, True').replace('mO, True', '35n, True')) for n, t in FACT if n in ('okI', 'okO', 'upO', 'iI', 'iO', 'jI', 'jO')]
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

def quiet_order() -> Od.Ord(56n, Nil{{}}, [0n, 1n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  {'(({==}, {==}), ' * 7}({{==}}, {{==}}){')' * 7}

def quiet({TB}, +t: M.Timing, +N: Nat, +D: Nat, {EWD}) -> Pw.Quiet_id(t, {NUMV}, ew0, ew1, ew2, 0n, 0n, 0n, 0n, Ss.fresh()):
  {tup(['quiet_order()', '(({==}, ({==}, {==})), ({==}, ({==}, {==})))'] + [f'Cl.quiet_belt(rsI, N, Nat.mul({q}n, D), {c}, ew{i}, {R238}, iI, jI)' for i, (q, c) in enumerate(((40, 'Nat.mul(680n, D)'), (40, 'Nat.mul(680n, D)'), (80, '0n')))]
    + ['(Cl.quiet_craft(t), Cl.quiet_craft(t))', '(({==}, {==}), Ex.way_empty(rsO, 0n, 0n, 0n, iO, jO))', '{==}', '(Unit{}, Unit{})', 'A.zero_le(Nat.mul(1598n, D))', 'quiet_sales(t, D, Nat.mul(80n, D))', 'A.zero_le(Nat.mul(5n, Nat.mul(40n, D)))', 'A.zero_le(Nat.mul(5n, Nat.mul(40n, D)))', 'A.zero_le(Nat.mul(5n, Nat.mul(80n, D)))'])}

"""
FXN = [n for n, _ in FXL if n not in ('tm',)]
call = ', '.join(QV.get(n, n) for n in FXN)
names = lambda t: ', '.join(re.findall(r'\+(\w+): ', t))
st = 'Pw.state_of(Ss.fresh(), 0n, False{})'
pl = lambda tm, nm: f'Ru.plant({tm}, True{{}}, ca, cb, ra, rb, rc, {nm})'
def allw(name, fn, tm, nm, out, unit, konst):
    es = ', '.join(f'+e{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in range(3))
    return f'''def {name}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul({unit}n, D), L.gained(~{out}, w, {pl(tm, nm)}, {st})), {konst})):
  Ru.{fn}(w, {call}, 0n, 0n, 0n, 0n, False{{}}, Ss.fresh(), quiet({TA_}, {tm}, N, D, ew0, ew1, ew2), @lin{{{{ N <= 1598*D ||| N <= 2*D :: fD }}}}, e0, e1, e2)

'''
XS = 'Nat.add(Nat.mul(1598n, D), Nat.add(Nat.mul(3n, Nat.mul(80n, D)), Nat.mul(187n, D)))'
s += '# ---- For all arrivals ----\n\n' + allw('all_sold', 'sells', 'M.Nominal{}', '0n', 'G.report', 80, XS)
s += allw('all_work', 'works', 'M.Float{}', '9n', '(q => L.work(q))', 1, 'Nat.mul(1598n, D)').replace('Nat.mul(Nat.mul(1n, D), ', 'Nat.mul(D, ')
# ---- the claim ----
X = '1n+Cl.sixty(p)'; P0, P1, P2 = '1n+Cl.sixty(d0)', '1n+Cl.sixty(d1)', '1n+Cl.sixty(d2)'
mul = lambda *a: a[0] if len(a) == 1 else f'Nat.mul({a[0]}, {mul(*a[1:])})'
UU = mul(P0, P1, P2); NN = f'Nat.mul(Nat.mul(80n, a), {UU})'; DD = mul(X, UU)
EWV = {'ew0': mul('40n', X, P1, P2), 'ew1': mul('40n', X, P0, P2), 'ew2': mul('80n', X, P0, P1)}
RT = '+a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat, +e2: Nat, +d2: Nat'
HY = '+h0: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d0), Nat.mul(e0, 1n+p)), +h1: T.Le(Nat.mul(Nat.mul(2n, a), 1n+d1), Nat.mul(e1, 1n+p)), +h2: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d2), Nat.mul(e2, 1n+p)), +le: R.Le(R.Rate{a, p}, R.Rate{3n, 1n})'
s += '# ---- The claim ----\n\n'
def q_eq(i):   # {k (X U) == P_i ew_i}
    k = '80n' if i == 2 else '40n'
    P, B = [(P0, mul(P1, P2)), (P1, mul(P0, P2)), (P2, mul(P0, P1))][i]
    t = f'Cl.turn({k}, {X}, {P}, {B})'
    if i == 0: return t
    sp = f'Cl.spin{i}({P0}, {P1}, {P2})'
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, {sp}) : {{Nat.mul({k}, Nat.mul({X}, _)) == Nat.mul({P}, {EWV[f"ew{i}"]}) : Nat}}; {t})'
def sup(i):
    m_, k = ('1n', '80n') if i == 2 else ('2n', '40n')
    P, B = [(P0, mul(P1, P2)), (P1, mul(P0, P2)), (P2, mul(P0, P1))][i]
    t = f'Cl.supply(80n, {m_}, {k}, a, p, e{i}, d{i}, {B}, h{i}, {{==}})'
    if i == 0: return t
    return f'(%Equal.sym(Nat, {UU}, {mul(P, B)}, Cl.spin{i}({P0}, {P1}, {P2})) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e{i}, {EWV[f"ew{i}"]})); {t})'
qk = lambda i: f'Nat.mul({"80n" if i == 2 else "40n"}, {DD})'
lets = ''.join(f'''  +q{i} = {{{q_eq(i)} : {{{qk(i)} == Nat.mul({[P0, P1, P2][i]}, {EWV[f'ew{i}']}) : Nat}}}}
''' for i in range(3))
gf = ', '.join(f"A.le_of_eq({qk(i)}, Nat.mul({[P0, P1, P2][i]}, {EWV[f'ew{i}']}), q{i}), A.le_of_eq(Nat.mul({[P0, P1, P2][i]}, {EWV[f'ew{i}']}), {qk(i)}, Equal.sym(Nat, {qk(i)}, Nat.mul({[P0, P1, P2][i]}, {EWV[f'ew{i}']}), q{i})), {sup(i)}" for i in range(3))
WD = '+w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, +ra: R.Rate, +rb: R.Rate, +rc: R.Rate'
def fin(name, base, tm, nm, out, num, den, c, tail):
    es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{e{i}, Cl.sixty(d{i})}}, 0n))' for i in range(3))
    ga = f'L.gained(~{out}, w, {pl(tm, nm)}, {st})'
    return f'''def {name}({TB}, {WD}, {RT}, {HY}, {es}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, {ga})), Nat.mul({c}n, {X}))):
{lets}  +f = {{slack_u(a, {X}, {UU}, slack(a, p, le)) : T.Le({NN}, Nat.mul(2n, {DD}))}}
  {tail}(a, {X}, {UU}, S.ticks(w), {ga}, Cl.above(Cl.sixty(d0), Cl.sixty(d1), Cl.sixty(d2)),
    {base}(w, {TA_}, ca, cb, {NN}, {DD}, {EWV['ew0']}, {EWV['ew1']}, {EWV['ew2']}, e0, Cl.sixty(d0), e1, Cl.sixty(d1), e2, Cl.sixty(d2), ra, rb, rc, f, {gf}, s0, s1, s2))

'''
s += f'''def end_sold(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(Nat.mul(Nat.mul(80n, Nat.mul(X, U)), g), {XS.replace('D)', 'Nat.mul(X, U))')}))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(26n, X))):
  +h1 = {{(%Cl.left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))), {XS.replace('D)', 'Nat.mul(X, U))')})); %Cl.out_of(80n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(_, {XS.replace('D)', 'Nat.mul(X, U))')})); h) : T.Le(Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))), {XS.replace('D)', 'Nat.mul(X, U))')}))}}
  +h2 = {{A.le_of_eq(Nat.mul(2080n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(2080n, X)), Equal.trans(Nat, Nat.mul(2080n, Nat.mul(X, U)), Nat.mul(2080n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(2080n, X)), Equal.cong(Nat, Nat, z => Nat.mul(2080n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(2080n, U, X))) : T.Le(Nat.mul(2080n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(2080n, X)))}}
  +h3 = {{Cl.cancel_by(U, Nat.mul(80n, Nat.mul(a, t)), Nat.add(Nat.mul(80n, Nat.mul(X, g)), Nat.mul(2080n, X)), pos, Cl.sum_out(U, Nat.mul(80n, Nat.mul(X, g)), Nat.mul(2080n, X), Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))),
    @lin{{{{ l <= m + k ||| l <= m + (1598*xu + (3*(80*xu) + 187*xu)) :: h1 ||| 2080*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul(2080n, X)) ||| xu := Nat.mul(X, U) }}}})) : T.Le(Nat.mul(80n, Nat.mul(a, t)), Nat.add(Nat.mul(80n, Nat.mul(X, g)), Nat.mul(2080n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(26n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(26n, X)), Cl.cancel(119n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(26n, X)), @lin{{{{ 80*z <= 80*(y + 26*X) ||| 80*z <= 80*y + 2080*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}}}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(26n, X)), Nat.mul(a, t))))

def end_work(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(1598n, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(1598n, X))):
  +g1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {{Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}}}
  +l1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(80n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(80n, a), U), Nat.mul(U, Nat.mul(80n, a)), A.mul_comm(Nat.mul(80n, a), U)), A.mul_assoc(U, Nat.mul(80n, a), t)) : {{Nat.mul(Nat.mul(Nat.mul(80n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)) : Nat}}}}
  +h1 = {{(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(1598n, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(_, Nat.mul(1598n, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(1598n, Nat.mul(X, U))))}}
  +h2 = {{A.le_of_eq(Nat.mul(1598n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1598n, X)), Equal.trans(Nat, Nat.mul(1598n, Nat.mul(X, U)), Nat.mul(1598n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(1598n, X)), Equal.cong(Nat, Nat, z => Nat.mul(1598n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(1598n, U, X))) : T.Le(Nat.mul(1598n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1598n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(1598n, X)))
  A.covers_of_le(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(1598n, X)), Cl.cancel_by(U, Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(1598n, X)), pos, Cl.sum_out(U, Nat.mul(X, g), Nat.mul(1598n, X), Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)),
    @lin{{{{ l <= m + k ||| l <= m + v :: h1 ||| v <= k :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)) ||| m := Nat.mul(U, Nat.mul(X, g)) ||| k := Nat.mul(U, Nat.mul(1598n, X)) ||| v := Nat.mul(1598n, Nat.mul(X, U)) }}}})))

'''
s += fin('sold_at', 'all_sold', 'M.Nominal{}', '0n', 'G.report', 'a', None, 26, 'end_sold')
s += fin('work_at', 'all_work', 'M.Float{}', '9n', '(q => L.work(q))', 'Nat.mul(80n, a)', None, 1598, 'end_work')

CD = '+c0: Nat, +b0: Nat, +b1: Nat, +c2: Nat, +b2: Nat'; IN = 'R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1}), R.per_tick(R.Rate{c2, b2})'
GS = '[' + ', '.join(f'R.Rate{{e{i}, Cl.sixty(d{i})}}' for i in range(3)) + ']'
def sure(name, at, tm, nm, out, num, c):
    pl_ = f'Ru.plant({tm}, True{{}}, ca, cb, {IN}, {nm})'
    fair = f'L.Fair({GS}, w, {pl_}, {st})'
    return f"""def {name}_by({TB}, +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, {CD}, {RT}, {HY}, z: M.Both(M.Yes(S.settles(L.seen(w, 0n, {pl_}, {st}), R.Rate{{e0, Cl.sixty(d0)}}, 0n)), M.Both(M.Yes(S.settles(L.seen(w, 1n, {pl_}, {st}), R.Rate{{e1, Cl.sixty(d1)}}, 0n)), M.Yes(S.settles(L.seen(w, 2n, {pl_}, {st}), R.Rate{{e2, Cl.sixty(d2)}}, 0n))))) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, L.gained(~{out}, w, {pl_}, {st}))), Nat.mul({c}n, {X}))):
  (s0, z1) = z
  (s1, s2) = z1
  {at}({TA_}, w, ca, cb, {IN}, {names(RT)}, h0, h1, h2, le, s0, s1, s2)

def {name}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, Cl.sixty(p)}}, 1n, {GS}, G.Live{{{pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}}}):
  (Nat.mul({c}n, {X}), +w => fair => {name}_by({TA_}, w, Ss.codes_0(l), Ss.codes_1(l), {names(CD)}, {names(RT)}, h0, h1, h2, le,
    Cl.three_settle(S.settles(L.seen(w, 0n, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}), R.Rate{{e0, Cl.sixty(d0)}}, 0n), S.settles(L.seen(w, 1n, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}), R.Rate{{e1, Cl.sixty(d1)}}, 0n), S.settles(L.seen(w, 2n, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}), R.Rate{{e2, Cl.sixty(d2)}}, 0n),
      R.Rate{{e0, Cl.sixty(d0)}}, R.Rate{{e1, Cl.sixty(d1)}}, R.Rate{{e2, Cl.sixty(d2)}}, w, {pl_.replace('ca, cb', 'Ss.codes_0(l), Ss.codes_1(l)')}, {st}, {{==}}, {{==}}, {{==}}, fair)))

"""
s += sure('sales', 'sold_at', 'M.Nominal{}', '0n', 'G.report', 'a', 26) + sure('toil', 'work_at', 'M.Float{}', '9n', '(q => L.work(q))', 'Nat.mul(80n, a)', 1598)
JB = lambda tm: f'G.init(G.Job{{Rs.phase_fabric(), Ss.p4x3(R.Rate{{c0, b0}}, R.Rate{{c1, b1}}, R.Rate{{c2, b2}}), {tm}, l}})'
LV = lambda tm: f'G.Live{{Ru.plant({tm}, True{{}}, Ss.codes_0(l), Ss.codes_1(l), {IN}, 0n), {st}}}'
s += f"""# The 4x3: 12 tiles, cost 174.
def chosen() -> U.Print:
  U.Print{{12n, 174n, Ss.p4x3(R.Rate{{3n, 0n}}, R.Rate{{3n, 0n}}, R.Rate{{3n, 1n}})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.phase_fabric(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.phase_fabric(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.phase_fabric(), chosen(), rs, M.Nominal{{}}, l), U.begin(Rs.phase_fabric(), chosen(), rs, M.Float{{}}, l))

def held3({TB}, r: R.Rate, x0: R.Rate, x1: R.Rate, x2: R.Rate, y0: R.Rate, y1: R.Rate, y2: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 1n}}), +h: Fits([x0, x1, x2], r), +g: Fits([y0, y1, y2], r)) -> Held([x0, x1, x2], [y0, y1, y2], r, l):
  match r x0 x1 x2 y0 y1 y2:
    case R.Rate{{+a, +p}} R.Rate{{+c0, +b0}} R.Rate{{+c1, +b1}} R.Rate{{+c2, +b2}} R.Rate{{+e0, +d0}} R.Rate{{+e1, +d1}} R.Rate{{+e2, +d2}}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      (+g5, +g6) = g4
      (+h2, +k2) = g5
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, Ss.begin_eq(M.Nominal{{}}, l, {names(CD)})) : L.sure_from(~G.report, R.Rate{{a, Cl.sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {names(CD)}, {names(RT)}, h0, h1, h2, le)),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, Ss.begin_eq(M.Float{{}}, l, {names(CD)})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(80n, a), Cl.sixty(p)}}, 1n, {GS}, G.aim(9n, _))
        toil({TA_}, l, {names(CD)}, {names(RT)}, h0, h1, h2, le)), Unit{{}}))

def held.gs({TB}, +x0: R.Rate, +x1: R.Rate, +x2: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 1n}}), +h: Fits([x0, x1, x2], r), +g: Fits(gs, r)) -> Held([x0, x1, x2], gs, r, l):
  match gs:
    case Nil{{}}:
      Cl.no_way(Held([x0, x1, x2], Nil{{}}, r, l), g)
    case Con{{y0, Nil{{}}}}:
      (+g1, +g2) = g
      Cl.no_way(Held([x0, x1, x2], [y0], r, l), g2)
    case Con{{y0, Con{{y1, Nil{{}}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      Cl.no_way(Held([x0, x1, x2], [y0, y1], r, l), g4)
    case Con{{y0, Con{{y1, Con{{y2, Con{{z, more}}}}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      (+g5, +g6) = g4
      Cl.no_way(Held([x0, x1, x2], Con{{y0, Con{{y1, Con{{y2, Con{{z, more}}}}}}}}, r, l), g6)
    case Con{{y0, Con{{y1, Con{{y2, Nil{{}}}}}}}}:
      held3({TA_}, r, x0, x1, x2, y0, y1, y2, l, le, h, g)

def held({TB}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 1n}}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      Cl.no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x0, Nil{{}}}}:
      (+h1, +h2) = h
      Cl.no_way(Held([x0], gs, r, l), h2)
    case Con{{x0, Con{{x1, Nil{{}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      Cl.no_way(Held([x0, x1], gs, r, l), h4)
    case Con{{x0, Con{{x1, Con{{x2, Con{{z, more}}}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      (+h5, +h6) = h4
      Cl.no_way(Held(Con{{x0, Con{{x1, Con{{x2, Con{{z, more}}}}}}}}, gs, r, l), h6)
    case Con{{x0, Con{{x1, Con{{x2, Nil{{}}}}}}}}:
      held.gs({TA_}, x0, x1, x2, gs, r, l, le, h, g)
"""

open('explore/phase/src_bend/WeaverPairClose.bend', 'w').write(s)

open('model/WeaverPairAny.bend', 'w').write("""import Base
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./WeaverAny.bend as An
import ./PyraBelt.bend as Tb
import ./WeaverOne.bend as On
import ./WeaverPairClose.bend as C
import ./WeaverPairExit.bend as Ex
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The rows of the slow table never move on by more than the way out allows.
def slow_rises() -> M.Yes(Ex.rises(Ts.slow(), Ts.slow())):
  {==}

# THE 4x3 FOR TWO PYRATITE MAKERS (12 tiles, cost 174) KEEPS UP AT EVERY RATE UP TO
# 3/2 PYRATITE A SECOND, whatever pattern lead, sand and coal come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the phase fabric, under Float the weavers do the work for it.
law pyra_pair_any:
  U.AnyUp(Rs.phase_fabric(), C.chosen(), R.Rate{3n, 1n})

def pyra_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Tb.ins(), Ts.slow(), An.ins_ok(), An.slow_ok(), slow_rises(), {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
""")
