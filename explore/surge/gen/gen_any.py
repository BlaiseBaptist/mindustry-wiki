# Writes src_bend/SurgeClose.bend (the claim for the 5x3, for any tables of belt rows that pass the check)
# and src_bend/SurgeAny.bend (the same with the tables put in).
from loopdefs import *
import re
from gen_tick import NUM, EW, EWA, GU, GUA, GF, IM, topnames
from gen_runs import FX, RAD, RAA
old = open(f'{HERE}/PyraClose.src').read()
K = {1: 100, 2: 75, 3: 150, 4: 100}
X, P, d_ = '1n+sixty(p)', {i: f'1n+sixty(d{i})' for i in I}, 'd'
mul = lambda *a: a[0] if len(a) == 1 else f'Nat.mul({a[0]}, {mul(*a[1:])})'
oth = lambda i: [P[j] for j in I if j != i]
D = 'Nat.mul(4n, d)'
s = imports(*IM, 'Tk', 'Wh', 'Ne', 'Rs', 'U', 'Ru', 'St') .replace('import ./Rate', 'import ../Inventory.bend as Iy\nimport ./Rate', 1) + '''
# For any tables of belt rows that pass the checks of PyraTable.bend and SurgeSoft.bend
# (SurgeAny.bend puts them in): THE 5x3 FOR ONE SURGE SMELTER (15 tiles, cost 243) KEEPS UP AT
# EVERY RATE UP TO 4/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and
# silicon come in, for every neighbour order: under Nominal timing it delivers the alloy,
# under Float the smelter does the work for it (AnyUp of GenUp.bend for the recipe surge alloy).
# Written by explore/surge/gen/gen_any.py and fill.py.

''' + old[old.index('# ---- Numbers ----'):old.index('# At most 3/4 a second')].replace('80 / m', '300 / m').replace("(the item's worth in work steps)", '(the item\'s worth in quarters of a work step)') + '''# At most 4/5 a second keeps the smelter busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n})) -> T.Le(Nat.mul(300n, a), Nat.mul(4n, 1n+sixty(p))):
  %Equal.sym(Nat, 1n+sixty(p), Nat.mul(60n, 1n+p), sixty_is(p)) : T.Le(Nat.mul(300n, a), Nat.mul(4n, _))
  +l = {(%A.mul_comm(a, 5n) : T.Le(_, Nat.mul(4n, 1n+p)); le) : T.Le(Nat.mul(5n, a), Nat.mul(4n, 1n+p))}
  +m = {A.mul_le_mul_l(60n, Nat.mul(5n, a), Nat.mul(4n, 1n+p), l) : T.Le(Nat.mul(60n, Nat.mul(5n, a)), Nat.mul(60n, Nat.mul(4n, 1n+p)))}
  @lin{{ 300*a <= 4*(60*(1+p)) ||| 5*a <= 4*(1+p) :: l }}

'''
s = s.replace("  +m = {A.mul_le_mul_l(60n, Nat.mul(5n, a), Nat.mul(4n, 1n+p), l) : T.Le(Nat.mul(60n, Nat.mul(5n, a)), Nat.mul(60n, Nat.mul(4n, 1n+p)))}\n", '')
Ld = lambda g_: '@lin{{ ' + g_ + ' ||| N <= 4*d :: fD }}'; L0 = lambda g_: '@lin{{ ' + g_ + ' }}'
QV = {'late': 'True{}', 'D': D, 'V': 'Nat.mul(300n, d)', 'top': 'Nat.mul(1648n, d)', 'mI': '35n', 'mO': '29n', 'step': '12n', 'fO': '{==}', 'fV': L0('75*(4*d) <= 300*d')}
for i in I:
    q = f'{K[i]}*d'
    QV.update({f'q{i}': f'Nat.mul({K[i]}n, d)', f'f5{i}': Ld(f'35*N <= 5*({q})'), f'f4{i}': Ld(f'1648*d + (N + 35*N) <= 26*({q}) + 0'), f'f9{i}': L0(f'{NEED[i] - 1}*({q}) + (8*({q}) + (74*(4*d) + 0)) <= 1648*d'),
               f'fq{i}': L0(f'{NEED[i]}*({q}) <= 75*(4*d)'), f'hN{i}': Ld(f'N <= {q}'), f'hS{i}': Ld(f'12*N <= {q}')})
def subst(t, d):
    return re.sub(r'(?<![\w.])(' + '|'.join(sorted(map(re.escape, d), key=len, reverse=True)) + r')(?![\w(])', lambda m: d[m.group(1)], t)
GFq = subst(GF, {k: v for k, v in QV.items() if k[0] in 'q'})
TB = f'+rs: {PG}, +rsO: {PG}, ' + dec(OKS[2:]).replace('mI, True', '35n, True').replace('mO, False', '29n, False') + ', +sf: M.Yes(Sf.pages_soft(rs, rs, 12n))'
TA_ = ', '.join(topnames(TB))
P_ = f'{TB}, +codes: +List<Nat>, +N: Nat, +d: Nat, {EW}, {GU}, {RAD}, +fD: T.Le(N, {D}), {GFq}'
NUMV = ', '.join(QV.get(n, n) for n in topnames(NUM))
R0 = f'Nat.mul(74n, {D})'; q = {i: f'Nat.mul({K[i]}n, d)' for i in I}
ORDER = '[0n, 1n, 2n, 3n, 4n, 5n, 7n, 8n, 9n, 10n, 11n]'
s += f'''# ---- The start ----

def quiet_belt(+rs: {PG}, +N: Nat, +q: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +j: {{Ta.wait(rs, Ta.Ix{{0n, 0n}}) == 0n : Nat}}) ->
    In.In(rs, N, q, 0n, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{{}}, M.one(), 0n):
  (0n, ((Ta.Ix{{0n, 0n}}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{{0n, 0n}}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, 0n, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, 0n, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({{==}}, {{==}}))))

def quiet_craft(t: M.Timing) -> Be.Left(t, 74n, 0):
  match t:
    case M.Nominal{{}}:
      ({{==}}, {{==}})
    case M.Float{{}}:
      ({{==}}, {{==}})

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Iv.Sell(t, 0n, 74n, D, 0n, 0n, V):
  match t:
    case M.Nominal{{}}:
      @lin{{{{ 74*D <= 0 + (0 + 74*D) }}}}
    case M.Float{{}}:
      Unit{{}}

def quiet_order() -> Or.Ord(48n, Nil{{}}, {ORDER}, 1n, {', '.join(['1n'] * 10)}, 0n, 0n):
  {nest(['({==}, {==})'] * 8, '')}

def quiet({TB}, +t: M.Timing, +N: Nat, +d: Nat, {EW}) -> Wh.Quiet_id(t, {NUMV}, {EWA}, 0n, 0n, 0n, 0n, St.fresh()):
  {nest(['quiet_order()'] + [f'quiet_belt(rs, N, {q[i]}, ew{i}, {R0}, iI, jI)' for i in I] + ['quiet_craft(t)', '({==}, {==})', 'A.zero_le(Nat.mul(1648n, d))', f'quiet_sales(t, {D}, Nat.mul(300n, d))'] + [f'A.zero_le(Nat.mul(5n, {q[i]}))' for i in I], '')}

# ---- For all arrivals ----

'''
call = ', '.join(QV.get(n, n) for n in topnames(FX))
st = 'Wh.state_of(St.fresh(), 0n, False{})'
pl = lambda tm, nm, c='codes', r=RAA: f'Ru.plant({tm}, True{{}}, {c}, {r}, {nm})'
def allw(name, fn, tm, nm, out, unit, konst):
    es = ', '.join(f'+e{i}: M.Yes(S.settles(L.seen(w, {i - 1}n, {pl(tm, nm)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in I)
    return f'''def {name}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul({unit}n, d), L.gained(~{out}, w, {pl(tm, nm)}, {st})), {konst})):
  Ru.{fn}(w, {call}, 0n, 0n, 0n, 0n, 0n, False{{}}, St.fresh(), quiet({TA_}, {tm}, N, d, {EWA}), @lin{{{{ N <= 1648*d ||| N <= 4*d :: fD }}}}, e1, e2, e3, e4)

'''
XS = lambda d='d': f'Nat.add(Nat.mul(1648n, {d}), Nat.add(Nat.mul(3n, Nat.mul(300n, {d})), Nat.mul(74n, Nat.mul(4n, {d}))))'
s += allw('all_sold', 'sells', 'M.Nominal{}', '0n', 'G.report', 300, XS()) + allw('all_work', 'works', 'M.Float{}', '7n', '(q => L.work(q))', 4, 'Nat.mul(1648n, d)')
bs = L('b'); res = lambda v: nest([f'M.Yes({x})' for x in v])
s += f'''# Fair can be used once only, so the four counts are read off it by cases.
def four_settle({', '.join(f'b{i}: Bool' for i in I)}, {RAD}, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  {', '.join(f'+e{i}: {{S.settles(L.seen(w, {i - 1}n, m, s), ra{i}, 0n) == b{i} : Bool}}' for i in I)}, fair: L.Fair([{RAA}], w, m, s)) -> {res(bs)}:
  match {' '.join(bs)}:
'''
for i in I:
    v = ['True{}'] * (i - 1) + ['False{}'] + bs[i:]
    s += f"    case {' '.join(v)}:\n      Empty.absurd({res(v)}, S.broke_never(ra{i}, L.seen(w, {i - 1}n, m, s), e{i}, fair({i - 1}n)))\n"
s += f"    case {' '.join(['True{}'] * 4)}:\n      {nest(['{==}'] * 4, '')}\n\n"
# ---- the claim ----
UU = mul(*[P[i] for i in I]); NN = f'Nat.mul(Nat.mul(300n, a), {UU})'; DD = mul(X, UU)
EWV = {i: mul(f'{K[i]}n', X, *oth(i)) for i in I}
RT = nat(['a', 'p'] + [x for i in I for x in (f'e{i}', f'd{i}')]); RTA = ', '.join(names(RT))
HY = ', '.join(f'+h{i}: T.Le(Nat.mul(Nat.mul({NEED[i]}n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))' for i in I) + ', +le: R.Le(R.Rate{a, p}, R.Rate{4n, 4n})'; HYA = 'h1, h2, h3, h4, le'
s += '''# ---- The claim ----

def pos_mul(+x: Nat, +y: Nat, +h: T.Le(1n, x), +g: T.Le(1n, y)) -> T.Le(1n, Nat.mul(x, y)):
  A.le_trans(1n, x, Nat.mul(x, y), h, (%A.mul_one(x) : T.Le(_, Nat.mul(x, y)); A.mul_le_mul_l(x, 1n, y, g)))

def above(+x: Nat, +y: Nat, +z: Nat, +v: Nat) -> T.Le(1n, Nat.mul(1n+x, Nat.mul(1n+y, Nat.mul(1n+z, 1n+v)))):
  pos_mul(1n+x, Nat.mul(1n+y, Nat.mul(1n+z, 1n+v)), A.zero_le(x), pos_mul(1n+y, Nat.mul(1n+z, 1n+v), A.zero_le(y), pos_mul(1n+z, 1n+v, A.zero_le(z), A.zero_le(v))))

def swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(b, Nat.mul(a, c)) : Nat}:
  R.mul_left(a, b, c)

def last(+a: Nat, +b: Nat, +c: Nat) -> {Nat.mul(a, Nat.mul(b, c)) == Nat.mul(c, Nat.mul(a, b)) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, c)), Nat.mul(Nat.mul(a, b), c), Nat.mul(c, Nat.mul(a, b)), Equal.sym(Nat, Nat.mul(Nat.mul(a, b), c), Nat.mul(a, Nat.mul(b, c)), A.mul_assoc(a, b, c)), A.mul_comm(Nat.mul(a, b), c))

# The product of four, with any one of them in front.
def spin2(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(b, Nat.mul(a, Nat.mul(c, d))) : Nat}:
  swap(a, b, Nat.mul(c, d))

def spin3(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(c, Nat.mul(a, Nat.mul(b, d))) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(c, Nat.mul(b, d))), Nat.mul(c, Nat.mul(a, Nat.mul(b, d))),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, Nat.mul(c, d)), Nat.mul(c, Nat.mul(b, d)), swap(b, c, d)), swap(a, c, Nat.mul(b, d)))

def spin4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(d, Nat.mul(a, Nat.mul(b, c))) : Nat}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(d, Nat.mul(b, c))), Nat.mul(d, Nat.mul(a, Nat.mul(b, c))),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, Nat.mul(c, d)), Nat.mul(d, Nat.mul(b, c)), last(b, c, d)), swap(a, d, Nat.mul(b, c)))

'''
def spun(i, t, m_):
    if i == 1: return t
    return f"(%Equal.sym(Nat, {UU}, {mul(P[i], *oth(i))}, spin{i}({', '.join(P[j] for j in I)})) : {m_}; {t})"
q_eq = lambda i: spun(i, f'turn({K[i]}n, {X}, {P[i]}, {mul(*oth(i))})', f'{{Nat.mul({K[i]}n, Nat.mul({X}, _)) == Nat.mul({P[i]}, {EWV[i]}) : Nat}}')
sup = lambda i: spun(i, f'supply(300n, {NEED[i]}n, {K[i]}n, a, p, e{i}, d{i}, {mul(*oth(i))}, h{i}, {{==}})', f'T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e{i}, {EWV[i]}))')
s = s.replace('SUPX', '')
qk = lambda i: f'Nat.mul({K[i]}n, {DD})'
lets = ''.join(f"  +q{i} = {{{q_eq(i)} : {{{qk(i)} == Nat.mul({P[i]}, {EWV[i]}) : Nat}}}}\n" for i in I)
gf = ', '.join(f'A.le_of_eq({qk(i)}, Nat.mul({P[i]}, {EWV[i]}), q{i}), A.le_of_eq(Nat.mul({P[i]}, {EWV[i]}), {qk(i)}, Equal.sym(Nat, {qk(i)}, Nat.mul({P[i]}, {EWV[i]}), q{i})), {sup(i)}' for i in I)
WD = f'+w: +List<S.Haul>, +codes: +List<Nat>, {RAD}'
# supply gives k (P B) with P the rate's field; the worth has X in it, so its text is taken apart in the same way.
XUs = 'Nat.mul(X, U)'
gp = open(f'{HERE}/pyra_any.src').read()
h = gp[gp.index('# U is taken out of what the runs say'):gp.index('def left_side(')].replace('{{', '{').replace('}}', '}').replace(', and 80 as well for the sales', ', and the common factor as well')
s += h + '''def left_side(+a: Nat, +U: Nat, +t: Nat) -> {Nat.mul(Nat.mul(Nat.mul(300n, a), U), t) == Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.mul(Nat.mul(300n, Nat.mul(a, U)), t), Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(300n, a), U), Nat.mul(300n, Nat.mul(a, U)), A.mul_assoc(300n, a, U)), out_of(300n, a, U, t))

def sum_out(+U: Nat, +x: Nat, +y: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(U, x), Nat.mul(U, y)))) -> T.Le(l, Nat.mul(U, Nat.add(x, y))):
  %Equal.sym(Nat, Nat.mul(U, Nat.add(x, y)), Nat.add(Nat.mul(U, x), Nat.mul(U, y)), A.mul_add(U, x, y)) : T.Le(l, _)
  h

'''
def ending(nm, unit, konst, kl, k_all, c, div, num, zdef):
    """300 a U t <= unit X U g + konst: U out, then div out. k_all: konst at most k_all X U."""
    return f'''def {nm}(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(Nat.mul(Nat.mul({unit}n, {XUs}), g), {konst}))) ->
    Iy.covers(Nat.mul({num}, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul({c}n, X))):
  +h1 = {{(%left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul({unit}n, Nat.mul(X, g))), {konst})); %out_of({unit}n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(_, {konst})); h) : T.Le(Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul({unit}n, Nat.mul(X, g))), {konst}))}}
  +h2 = {{A.le_of_eq(Nat.mul({k_all}n, {XUs}), Nat.mul(U, Nat.mul({k_all}n, X)), Equal.trans(Nat, Nat.mul({k_all}n, {XUs}), Nat.mul({k_all}n, Nat.mul(U, X)), Nat.mul(U, Nat.mul({k_all}n, X)), Equal.cong(Nat, Nat, z => Nat.mul({k_all}n, z), {XUs}, Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left({k_all}n, U, X))) : T.Le(Nat.mul({k_all}n, {XUs}), Nat.mul(U, Nat.mul({k_all}n, X)))}}
  +h3 = {{cancel_by(U, Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul({unit}n, Nat.mul(X, g)), Nat.mul({k_all}n, X)), pos, sum_out(U, Nat.mul({unit}n, Nat.mul(X, g)), Nat.mul({k_all}n, X), Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))),
    @lin{{{{ l <= m + k ||| l <= m + {kl} :: h1 ||| {k_all}*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul({unit}n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul({k_all}n, X)) ||| xu := {XUs} }}}})) : T.Le(Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul({unit}n, Nat.mul(X, g)), Nat.mul({k_all}n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : Iy.covers(Nat.mul({num}, t), Nat.add(Nat.mul(X, _), Nat.mul({c}n, X)))
  A.covers_of_le(Nat.mul({num}, t), Nat.add(Nat.mul(X, g), Nat.mul({c}n, X)), cancel({div - 1}n, Nat.mul({num}, t), Nat.add(Nat.mul(X, g), Nat.mul({c}n, X)), {zdef}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul({c}n, X)), Nat.mul({num}, t))))

'''
s += ending('end_sold', 300, XS(XUs), '(1648*xu + (3*(300*xu) + 74*(4*xu)))', 3000, 10, 300, 'a', '@lin{{ 300*z <= 300*(y + 10*X) ||| 300*z <= 300*y + 3000*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}')
s += ending('end_work', 4, f'Nat.mul(1648n, {XUs})', '1648*xu', 1648, 412, 4, 'Nat.mul(75n, a)', '(%Equal.sym(Nat, Nat.mul(Nat.mul(75n, a), t), Nat.mul(75n, Nat.mul(a, t)), A.mul_assoc(75n, a, t)) : T.Le(Nat.mul(4n, _), Nat.mul(4n, Nat.add(Nat.mul(X, g), Nat.mul(412n, X)))); @lin{{ 4*(75*z) <= 4*(y + 412*X) ||| 300*z <= 4*y + 1648*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }})')
def fin(name, base, tm, nm, out, num, c, tail):
    es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i - 1}n, {pl(tm, nm)}, {st}), R.Rate{{e{i}, sixty(d{i})}}, 0n))' for i in I)
    ga = f'L.gained(~{out}, w, {pl(tm, nm)}, {st})'
    return f'''def {name}({TB}, {WD}, {RT}, {HY}, {es}) ->
    Iy.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, {ga})), Nat.mul({c}n, {X}))):
{lets}  +f = {{(%A.mul_assoc(4n, {X}, {UU}) : T.Le({NN}, _); A.mul_le_mul_r(Nat.mul(300n, a), Nat.mul(4n, {X}), {UU}, slack(a, p, le))) : T.Le({NN}, Nat.mul(4n, {DD}))}}
  {tail}(a, {X}, {UU}, S.ticks(w), {ga}, above({', '.join(f'sixty(d{i})' for i in I)}),
    {base}(w, {TA_}, codes, {NN}, {DD}, {', '.join(EWV[i] for i in I)}, {', '.join(f'e{i}, sixty(d{i})' for i in I)}, {RAA}, f, {gf}, s1, s2, s3, s4))

'''
s += fin('sold_at', 'all_sold', 'M.Nominal{}', '0n', 'G.report', 'a', 10, 'end_sold') + fin('work_at', 'all_work', 'M.Float{}', '7n', '(q => L.work(q))', 'Nat.mul(75n, a)', 412, 'end_work')
CDn = [x for i in I for x in (f'c{i}', f'b{i}')]; CD = nat(CDn); CDA = ', '.join(CDn); IN = ', '.join(f'R.per_tick(R.Rate{{c{i}, b{i}}})' for i in I)
GS = '[' + ', '.join(f'R.Rate{{e{i}, sixty(d{i})}}' for i in I) + ']'
def sure(name, at, tm, nm, out, num, c):
    p1 = pl(tm, nm, 'codes', IN); p2 = pl(tm, nm, 'St.codes_of(l)', IN)
    sy = lambda i, x: f'M.Yes(S.settles(L.seen(w, {i - 1}n, {x}, {st}), R.Rate{{e{i}, sixty(d{i})}}, 0n))'
    return f'''def {name}_by({TB}, +w: +List<S.Haul>, +codes: +List<Nat>, {CD}, {RT}, {HY}, z: {nest([sy(i, p1) for i in I])}) ->
    Iy.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, L.gained(~{out}, w, {p1}, {st}))), Nat.mul({c}n, {X}))):
  (s1, z1) = z
  (s2, z2) = z1
  (s3, s4) = z2
  {at}({TA_}, w, codes, {IN}, {RTA}, {HYA}, s1, s2, s3, s4)

def {name}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, sixty(p)}}, 1n, {GS}, G.Live{{{p2}, {st}}}):
  (Nat.mul({c}n, {X}), +w => fair => {name}_by({TA_}, w, St.codes_of(l), {CDA}, {RTA}, {HYA},
    four_settle({', '.join(f'S.settles(L.seen(w, {i - 1}n, {p2}, {st}), R.Rate{{e{i}, sixty(d{i})}}, 0n)' for i in I)},
      {', '.join(f'R.Rate{{e{i}, sixty(d{i})}}' for i in I)}, w, {p2}, {st}, {{==}}, {{==}}, {{==}}, {{==}}, fair)))

'''
s += sure('sales', 'sold_at', 'M.Nominal{}', '0n', 'G.report', 'a', 10) + sure('toil', 'work_at', 'M.Float{}', '7n', '(q => L.work(q))', 'Nat.mul(75n, a)', 412)
JB = lambda tm: f"G.init(G.Job{{Rs.surge_alloy(), St.p5x3({', '.join(f'R.Rate{{c{i}, b{i}}}' for i in I)}), {tm}, l}})"
LV = lambda tm: f'G.Live{{{pl(tm, "0n", "St.codes_of(l)", IN)}, {st}}}'
one = 'R.Rate{4n, 4n}'
xs, ys = L('m'), L('y')
s += f'''# The 5x3: 15 tiles, cost 243. The rates are what one smelter needs a second.
def chosen() -> U.Print:
  U.Print{{15n, 243n, St.p5x3(R.Rate{{12n, 4n}}, R.Rate{{16n, 4n}}, R.Rate{{8n, 4n}}, R.Rate{{12n, 4n}})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.surge_alloy(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.surge_alloy(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.surge_alloy(), chosen(), rs, M.Nominal{{}}, l), U.begin(Rs.surge_alloy(), chosen(), rs, M.Float{{}}, l))

def held4({TB}, r: R.Rate, {', '.join(f'{x}: R.Rate' for x in xs + ys)}, +l: B.Luck, +le: R.Le(r, {one}), +h: Fits([{', '.join(xs)}], r), +g: Fits([{', '.join(ys)}], r)) -> Held([{', '.join(xs)}], [{', '.join(ys)}], r, l):
  match r {' '.join(xs + ys)}:
    case R.Rate{{+a, +p}} {' '.join(f'R.Rate{{+c{i}, +b{i}}}' for i in I)} {' '.join(f'R.Rate{{+e{i}, +d{i}}}' for i in I)}:
      (+f1, +g1) = g
      (+h1, +k1) = f1
      (+f2, +g2) = g1
      (+h2, +k2) = f2
      (+f3, +g3) = g2
      (+h3, +k3) = f3
      (+f4, +g4) = g3
      (+h4, +k4) = f4
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, St.begin_eq(M.Nominal{{}}, l, {CDA})) : L.sure_from(~G.report, R.Rate{{a, sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {CDA}, {RTA}, {HYA})),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, St.begin_eq(M.Float{{}}, l, {CDA})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(75n, a), sixty(p)}}, 1n, {GS}, G.aim(7n, _))
        toil({TA_}, l, {CDA}, {RTA}, {HYA})), Unit{{}}))

def no_way(-X: Type, e: {{True{{}} == False{{}} : Bool}}) -> X:
  Empty.absurd(X, A.true_false(e))

'''
def lens(v, h, goal, hit):
    t = ''
    for n in (0, 1, 2, 3, 5, 4):
        c = 'Nil{}' if n != 5 else 'Con{z, more}'
        for x in reversed(v[:min(n, 4)]): c = f'Con{{{x}, {c}}}'
        t += f'    case {c}:\n'
        if n == 4: t += f'      {hit}\n'; continue
        ls = c if n == 5 else 'Nil{}' if n == 0 else '[' + ', '.join(v[:n]) + ']'
        pv = h
        for j in range(1, min(n, 4) + 1): t += f'      (+{h}{2 * j - 1}, +{h}{2 * j}) = {pv}\n'; pv = f'{h}{2 * j}'
        t += f'      no_way({goal(ls)}, {pv})\n'
    return t
MXs = '[' + ', '.join(xs) + ']'
s += f'''def held.gs({TB}, {', '.join(f'+{x}: R.Rate' for x in xs)}, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, {one}), +h: Fits({MXs}, r), +g: Fits(gs, r)) -> Held({MXs}, gs, r, l):
  match gs:
{lens(ys, 'g', lambda l_: f'Held({MXs}, {l_}, r, l)', f"held4({TA_}, r, {', '.join(xs + ys)}, l, le, h, g)")}
def held({TB}, rs_: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, {one}), +h: Fits(rs_, r), +g: Fits(gs, r)) -> Held(rs_, gs, r, l):
  match rs_:
{lens(xs, 'h', lambda l_: f'Held({l_}, gs, r, l)', f"held.gs({TA_}, {', '.join(xs)}, gs, r, l, le, h, g)")}'''
write('SurgeClose', s)
write('SurgeAny', imports('Rs', 'U', 'C', 'Tl', 'Sl', 'R', 'M', 'On', 'Ta').replace('import ./SurgeClose', 'import ./SurgeClimb.bend as Cl\nimport ./SurgeClose') + '''
# THE 5x3 FOR ONE SURGE SMELTER (15 tiles, cost 243) KEEPS UP AT EVERY RATE UP TO
# 4/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and silicon come in
# as long as they keep the guarantee, and for every neighbour order: under Nominal timing
# it delivers the alloy, under Float the smelter does the work for it.
# Written by explore/surge/gen/gen_any.py and fill.py.

def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

# The tables with the speed by its name. (The kernel must not compare the name with its
# number inside the check of a table: it would run the whole check.)
def slow_ok() -> M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), _, 35n, True{}))
  Sl.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

law surge_any:
  U.AnyUp(Rs.surge_alloy(), C.chosen(), R.Rate{4n, 4n})

def surge_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Sl.slow(), Tl.outs(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, Cl.slow_soft(), rs, gs, r, l, le, h, g)
''')
