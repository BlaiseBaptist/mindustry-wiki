# Writes src_bend/SurgePairClose.bend (the claim for the 6x4 with two smelters, for any tables of belt rows that pass
# the checks) and src_bend/SurgePairAny.bend (the same with the tables put in).
from gen_pairruns import *
K, NE = [100, 75, 150, 100], [NEED[X] for X in LET]; CC = [470, 1620, 0, 470]
TOP, WAITS = 4942, 4942 + 900 + 177 * 4
CS, CW = -(-WAITS // 300), -(-TOP // 4)          # what is lost at most, in surge alloy and in work steps
D = 'Nat.mul(4n, d)'
Ld = lambda g_: '@lin{{ ' + g_ + ' ||| N <= 2*(4*d) :: fD }}'; L0 = lambda g_: '@lin{{ ' + g_ + ' }}'
cst = lambda i: f'Nat.mul({CC[i]}n, d)' if CC[i] else '0n'
QV = {'late': 'True{}', 'D': D, 'V': 'Nat.mul(300n, d)', 'top': f'Nat.mul({TOP}n, d)', 'mI': '15n', 'mO': '35n', 'step': '5n', 'fV': L0('75*(4*d) <= 300*d'), 'gV': L0('300*d <= 75*(4*d)'), 'fN': 'fD'}
for i, X in enumerate(LET):
    q = f'{K[i]}*d'; c = f'{CC[i]}*d' if CC[i] else '0'
    QV.update({f'q{X}': f'Nat.mul({K[i]}n, d)', f'C{X}': cst(i), f'f5{X}': Ld(f'15*N <= 5*({q})'), f'f4{X}': Ld(f'({TOP}*d + 2*(4*d)) + 15*N <= 46*({q}) + {c}'), f'f9{X}': L0(f'{NE[i] + 19}*({q}) + (8*({q}) + (148*(4*d) + {c})) <= {TOP}*d'),
               f'fq{X}': L0(f'{NE[i]}*({q}) <= 75*(4*d)'), f'hN{i}': Ld(f'N <= {q}'), f'hS{i}': Ld(f'5*N <= {q}')})
def subst(t, d): return re.sub(r'(?<![\w.])(' + '|'.join(sorted(map(re.escape, d), key=len, reverse=True)) + r')(?![\w(])', lambda m: d[m.group(1)], t)
GFq = subst(dec(GF), {k: v for k, v in QV.items() if re.fullmatch('q[CLIS]', k)})
TBL = [('rsI', PG), ('rsO', PG)] + [(n, t.replace('mI, True', '15n, True').replace('mO, True', '35n, True')) for n, t in FACT if n in ('okI', 'okO', 'upO', 'iI', 'iO', 'jI', 'jO')] + [('sf', 'M.Yes(Sf.pages_soft(rsI, rsI, 5n))')]
TB, TA_ = dec(TBL), arg(TBL)
RD, RAA = dec(RA), arg(RA)
P_ = f'{TB}, +ca: +List<Nat>, +cb: +List<Nat>, +N: Nat, +d: Nat, {dec(EW)}, {dec(GU)}, {RD}, +fD: T.Le(N, Nat.mul(2n, {D})), {GFq}'
NUMV = ', '.join(QV.get(n, n) for n, _ in NUMQ)
R0 = f'Nat.mul(Nat.add(74n, 74n), {D})'; q = [f'Nat.mul({K[i]}n, d)' for i in I4]
ORD0 = '[' + ', '.join(f'{i}n' for i in [0, 1] + list(range(7, 17))) + ']'
s = f'''# ---- The start ----

def quiet_belt(+rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +ew: Nat, +R: Nat, +i: M.Yes(Ta.at(rs, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +j: {{Ta.wait(rs, Ta.Ix{{0n, 0n}}) == 0n : Nat}}) ->
    In.In(rs, N, q, C, Cr.credit(0n, 0n, q, ew), R, 0n, 0n, 0n, Li.P0{{}}, M.one(), 0n):
  (0n, ((Ta.Ix{{0n, 0n}}, (i, A.le_of_eq(Ta.wait(rs, Ta.Ix{{0n, 0n}}), 0n, j))), ((A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Cr.credit(0n, 0n, q, ew))), (A.zero_le(Nat.add(Su.worth(q, C, R, 0n, 0n), Nat.add(Nat.mul(5n, q), 0n))), A.zero_le(Nat.mul(5n, q)))), ({{==}}, {{==}}))))

def quiet_sales(t: M.Timing, +D: Nat, +V: Nat) -> Iv.Sell(t, 0n, Nat.add(74n, 74n), D, 0n, Nat.add(0n, Nat.add(0n, 0n)), V):
  match t:
    case M.Nominal{{}}:
      @lin{{{{ 148*D <= 0 + (0 + 148*D) }}}}
    case M.Float{{}}:
      Unit{{}}

def quiet_order() -> Od.Ord(68n, Nil{{}}, {ORD0}, {', '.join(['1n'] * 12)}, 0n, 0n):
  {nest1(['({==}, {==})'] * 9)}

def quiet({TB}, +t: M.Timing, +N: Nat, +d: Nat, {dec(EW)}) -> Pw.Quiet_id(t, {NUMV}, {EWA}, 0n, 0n, 0n, 0n, 0n, Ss.fresh()):
  {nest1(['quiet_order()', '((@Z4), (@Z4))'.replace('(@Z4)', nest1(['{==}'] * 4))] + [f'quiet_belt(rsI, N, {q[i]}, {cst(i)}, ew{i}, {R0}, iI, jI)' for i in I4]
    + ['(Q.quiet_craft(t), Q.quiet_craft(t))', '(({==}, {==}), Ex.way_empty(rsO, 0n, 0n, 0n, iO, jO))', '{==}', '(Unit{}, Unit{})', f'A.zero_le(Nat.mul({TOP}n, d))', f'quiet_sales(t, {D}, Nat.mul(300n, d))'] + [f'A.zero_le(Nat.mul(5n, {q[i]}))' for i in I4])}

# ---- For all arrivals ----

'''
call = ', '.join(QV.get(n, n) for n, _ in FXL if n != 'tm')
st = 'Pw.state_of(Ss.fresh(), 0n, False{})'
pl = lambda tm, nm, c='ca, cb', r=RAA: f'Pr.plant({tm}, True{{}}, {c}, {r}, {nm})'
def allw(name, fn, tm, nm, out, unit, konst):
    es = ', '.join(f'+e{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in I4)
    return f'''def {name}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul(Nat.mul({unit}n, d), L.gained(~{out}, w, {pl(tm, nm)}, {st})), {konst})):
  Pr.{fn}(w, {call}, 0n, 0n, 0n, 0n, 0n, False{{}}, Ss.fresh(), quiet({TA_}, {tm}, N, d, {EWA}), @lin{{{{ N <= {TOP}*d ||| N <= 2*(4*d) :: fD }}}}, e0, e1, e2, e3)

'''
XSd = lambda d='d': f'Nat.add(Nat.mul({TOP}n, {d}), Nat.add(Nat.mul(3n, Nat.mul(300n, {d})), Nat.mul(177n, Nat.mul(4n, {d}))))'
s += allw('all_sold', 'sells', 'M.Nominal{}', '0n', 'G.report', 300, XSd()) + allw('all_work', 'works', 'M.Float{}', '7n', '(q => L.work(q))', 4, f'Nat.mul({TOP}n, d)')
# ---- the claim ----
mul = lambda *a: a[0] if len(a) == 1 else f'Nat.mul({a[0]}, {mul(*a[1:])})'
X = '1n+Q.sixty(p)'; P = [f'1n+Q.sixty(d{i})' for i in I4]; oth = lambda i: [P[j] for j in I4 if j != i]
UU = mul(*P); NN = f'Nat.mul(Nat.mul(300n, a), {UU})'; DD = mul(X, UU); XUs = 'Nat.mul(X, U)'
EWV = [mul(f'{K[i]}n', X, *oth(i)) for i in I4]
RTL = [('a', 'Nat'), ('p', 'Nat')] + [z for i in I4 for z in ((f'e{i}', 'Nat'), (f'd{i}', 'Nat'))]; RT, RTA = dec(RTL), arg(RTL)
HY = ', '.join(f'+h{i}: T.Le(Nat.mul(Nat.mul({NE[i]}n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))' for i in I4) + ', +le: R.Le(R.Rate{a, p}, R.Rate{8n, 4n})'; HYA = 'h0, h1, h2, h3, le'
s += '''# ---- The claim ----

# At most 8/5 a second keeps the two smelters busy at most all the time.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{8n, 4n})) -> T.Le(Nat.mul(300n, a), Nat.mul(8n, 1n+Q.sixty(p))):
  %Equal.sym(Nat, 1n+Q.sixty(p), Nat.mul(60n, 1n+p), Q.sixty_is(p)) : T.Le(Nat.mul(300n, a), Nat.mul(8n, _))
  +l = {(%A.mul_comm(a, 5n) : T.Le(_, Nat.mul(8n, 1n+p)); le) : T.Le(Nat.mul(5n, a), Nat.mul(8n, 1n+p))}
  @lin{{ 300*a <= 8*(60*(1+p)) ||| 5*a <= 8*(1+p) :: l }}

'''
def spun(i, t, m_):
    if i == 0: return t
    return f"(%Equal.sym(Nat, {UU}, {mul(P[i], *oth(i))}, Q.spin{i + 1}({', '.join(P)})) : {m_}; {t})"
q_eq = lambda i: spun(i, f'Q.turn({K[i]}n, {X}, {P[i]}, {mul(*oth(i))})', f'{{Nat.mul({K[i]}n, Nat.mul({X}, _)) == Nat.mul({P[i]}, {EWV[i]}) : Nat}}')
sup = lambda i: spun(i, f'Q.supply(300n, {NE[i]}n, {K[i]}n, a, p, e{i}, d{i}, {mul(*oth(i))}, h{i}, {{==}})', f'T.Le(Nat.mul(Nat.mul(300n, a), _), Nat.mul(e{i}, {EWV[i]}))')
qk = lambda i: f'Nat.mul({K[i]}n, {DD})'
lets = ''.join(f"  +q{i} = {{{q_eq(i)} : {{{qk(i)} == Nat.mul({P[i]}, {EWV[i]}) : Nat}}}}\n" for i in I4)
gf = ', '.join(f'A.le_of_eq({qk(i)}, Nat.mul({P[i]}, {EWV[i]}), q{i}), A.le_of_eq(Nat.mul({P[i]}, {EWV[i]}), {qk(i)}, Equal.sym(Nat, {qk(i)}, Nat.mul({P[i]}, {EWV[i]}), q{i})), {sup(i)}' for i in I4)
WD = f'+w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, {RD}'
def ending(nm, unit, konst, kl, k_all, c, div, num, zdef):
    """300 a U t <= unit X U g + konst: U out, then div out. k_all: konst at most k_all X U."""
    return f'''def {nm}(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(Nat.mul(Nat.mul({unit}n, {XUs}), g), {konst}))) ->
    Iy.covers(Nat.mul({num}, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul({c}n, X))):
  +h1 = {{(%Q.left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul({unit}n, Nat.mul(X, g))), {konst})); %Q.out_of({unit}n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(300n, a), U), t), Nat.add(_, {konst})); h) : T.Le(Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul({unit}n, Nat.mul(X, g))), {konst}))}}
  +h2 = {{A.le_of_eq(Nat.mul({k_all}n, {XUs}), Nat.mul(U, Nat.mul({k_all}n, X)), Equal.trans(Nat, Nat.mul({k_all}n, {XUs}), Nat.mul({k_all}n, Nat.mul(U, X)), Nat.mul(U, Nat.mul({k_all}n, X)), Equal.cong(Nat, Nat, z => Nat.mul({k_all}n, z), {XUs}, Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left({k_all}n, U, X))) : T.Le(Nat.mul({k_all}n, {XUs}), Nat.mul(U, Nat.mul({k_all}n, X)))}}
  +h3 = {{Q.cancel_by(U, Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul({unit}n, Nat.mul(X, g)), Nat.mul({k_all}n, X)), pos, Q.sum_out(U, Nat.mul({unit}n, Nat.mul(X, g)), Nat.mul({k_all}n, X), Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))),
    @lin{{{{ l <= m + k ||| l <= m + {kl} :: h1 ||| {k_all}*xu <= k :: h2 ||| l := Nat.mul(U, Nat.mul(300n, Nat.mul(a, t))) ||| m := Nat.mul(U, Nat.mul({unit}n, Nat.mul(X, g))) ||| k := Nat.mul(U, Nat.mul({k_all}n, X)) ||| xu := {XUs} }}}})) : T.Le(Nat.mul(300n, Nat.mul(a, t)), Nat.add(Nat.mul({unit}n, Nat.mul(X, g)), Nat.mul({k_all}n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : Iy.covers(Nat.mul({num}, t), Nat.add(Nat.mul(X, _), Nat.mul({c}n, X)))
  A.covers_of_le(Nat.mul({num}, t), Nat.add(Nat.mul(X, g), Nat.mul({c}n, X)), Q.cancel({div - 1}n, Nat.mul({num}, t), Nat.add(Nat.mul(X, g), Nat.mul({c}n, X)), {zdef}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul({c}n, X)), Nat.mul({num}, t))))

'''
s += ending('end_sold', 300, XSd(XUs), f'({TOP}*xu + (3*(300*xu) + 177*(4*xu)))', 300 * CS, CS, 300, 'a', f'@lin{{{{ 300*z <= 300*(y + {CS}*X) ||| 300*z <= 300*y + {300 * CS}*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}}}')
s += ending('end_work', 4, f'Nat.mul({TOP}n, {XUs})', f'{TOP}*xu', 4 * CW, CW, 4, 'Nat.mul(75n, a)', f'(%Equal.sym(Nat, Nat.mul(Nat.mul(75n, a), t), Nat.mul(75n, Nat.mul(a, t)), A.mul_assoc(75n, a, t)) : T.Le(Nat.mul(4n, _), Nat.mul(4n, Nat.add(Nat.mul(X, g), Nat.mul({CW}n, X)))); @lin{{{{ 4*(75*z) <= 4*(y + {CW}*X) ||| 300*z <= 4*y + {4 * CW}*X :: h3 ||| z := Nat.mul(a, t) ||| y := Nat.mul(X, g) }}}})')
def fin(name, base, tm, nm, out, num, c, tail):
    es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{e{i}, Q.sixty(d{i})}}, 0n))' for i in I4)
    ga = f'L.gained(~{out}, w, {pl(tm, nm)}, {st})'
    return f'''def {name}({TB}, {WD}, {RT}, {HY}, {es}) ->
    Iy.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, {ga})), Nat.mul({c}n, {X}))):
{lets}  +f8 = {{(%A.mul_assoc(8n, {X}, {UU}) : T.Le({NN}, _); A.mul_le_mul_r(Nat.mul(300n, a), Nat.mul(8n, {X}), {UU}, slack(a, p, le))) : T.Le({NN}, Nat.mul(8n, {DD}))}}
  +f = {{@lin{{{{ n <= 2*(4*x) ||| n <= 8*x :: f8 ||| n := {NN} ||| x := {DD} }}}} : T.Le({NN}, Nat.mul(2n, Nat.mul(4n, {DD})))}}
  {tail}(a, {X}, {UU}, S.ticks(w), {ga}, Q.above({', '.join(f'Q.sixty(d{i})' for i in I4)}),
    {base}(w, {TA_}, ca, cb, {NN}, {DD}, {', '.join(EWV)}, {', '.join(f'e{i}, Q.sixty(d{i})' for i in I4)}, {RAA}, f, {gf}, s0, s1, s2, s3))

'''
s += fin('sold_at', 'all_sold', 'M.Nominal{}', '0n', 'G.report', 'a', CS, 'end_sold') + fin('work_at', 'all_work', 'M.Float{}', '7n', '(q => L.work(q))', 'Nat.mul(75n, a)', CW, 'end_work')
CDL_ = [z for i in I4 for z in ((f'c{i}', 'Nat'), (f'b{i}', 'Nat'))]; CD, CDA_ = dec(CDL_), arg(CDL_); IN_ = ', '.join(f'R.per_tick(R.Rate{{c{i}, b{i}}})' for i in I4)
GS = '[' + ', '.join(f'R.Rate{{e{i}, Q.sixty(d{i})}}' for i in I4) + ']'; CO2 = 'Ss.codes_0(l), Ss.codes_1(l)'
def sure(name, at, tm, nm, out, num, c):
    p1 = pl(tm, nm, 'ca, cb', IN_); p2 = pl(tm, nm, CO2, IN_)
    sy = lambda i, x: f'M.Yes(S.settles(L.seen(w, {i}n, {x}, {st}), R.Rate{{e{i}, Q.sixty(d{i})}}, 0n))'
    return f'''def {name}_by({TB}, +w: +List<S.Haul>, +ca: +List<Nat>, +cb: +List<Nat>, {CD}, {RT}, {HY}, z: {both1([sy(i, p1) for i in I4])}) ->
    Iy.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, L.gained(~{out}, w, {p1}, {st}))), Nat.mul({c}n, {X}))):
  (s0, z1) = z
  (s1, z2) = z1
  (s2, s3) = z2
  {at}({TA_}, w, ca, cb, {IN_}, {RTA}, {HYA}, s0, s1, s2, s3)

def {name}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, Q.sixty(p)}}, 1n, {GS}, G.Live{{{p2}, {st}}}):
  (Nat.mul({c}n, {X}), +w => fair => {name}_by({TA_}, w, {CO2}, {CDA_}, {RTA}, {HYA},
    Q.four_settle({', '.join(f'S.settles(L.seen(w, {i}n, {p2}, {st}), R.Rate{{e{i}, Q.sixty(d{i})}}, 0n)' for i in I4)},
      {', '.join(f'R.Rate{{e{i}, Q.sixty(d{i})}}' for i in I4)}, w, {p2}, {st}, {{==}}, {{==}}, {{==}}, {{==}}, fair)))

'''
s += sure('sales', 'sold_at', 'M.Nominal{}', '0n', 'G.report', 'a', CS) + sure('toil', 'work_at', 'M.Float{}', '7n', '(q => L.work(q))', 'Nat.mul(75n, a)', CW)
JB = lambda tm: f"G.init(G.Job{{Rs.surge_alloy(), Ss.p6x4({', '.join(f'R.Rate{{c{i}, b{i}}}' for i in I4)}), {tm}, l}})"
LV = lambda tm: f'G.Live{{{pl(tm, "0n", CO2, IN_)}, {st}}}'
two = 'R.Rate{8n, 4n}'
xs, ys = [f'm{i}' for i in I4], [f'y{i}' for i in I4]
s += f'''# The 6x4: 24 tiles, cost 491. The rates are what two smelters need a second.
def chosen() -> U.Print:
  U.Print{{24n, 491n, Ss.p6x4({', '.join(f'R.Rate{{{8 * n}n, 4n}}' for n in NE)})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.surge_alloy(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.surge_alloy(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.surge_alloy(), chosen(), rs, M.Nominal{{}}, l), U.begin(Rs.surge_alloy(), chosen(), rs, M.Float{{}}, l))

def held4({TB}, r: R.Rate, {', '.join(f'{x}: R.Rate' for x in xs + ys)}, +l: B.Luck, +le: R.Le(r, {two}), +h: Fits([{', '.join(xs)}], r), +g: Fits([{', '.join(ys)}], r)) -> Held([{', '.join(xs)}], [{', '.join(ys)}], r, l):
  match r {' '.join(xs + ys)}:
    case R.Rate{{+a, +p}} {' '.join(f'R.Rate{{+c{i}, +b{i}}}' for i in I4)} {' '.join(f'R.Rate{{+e{i}, +d{i}}}' for i in I4)}:
      (+f0, +g0) = g
      (+h0, +k0) = f0
      (+f1, +g1) = g0
      (+h1, +k1) = f1
      (+f2, +g2) = g1
      (+h2, +k2) = f2
      (+f3, +g3) = g2
      (+h3, +k3) = f3
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, Ss.begin_eq(M.Nominal{{}}, l, {CDA_})) : L.sure_from(~G.report, R.Rate{{a, Q.sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {CDA_}, {RTA}, {HYA})),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, Ss.begin_eq(M.Float{{}}, l, {CDA_})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(75n, a), Q.sixty(p)}}, 1n, {GS}, G.aim(7n, _))
        toil({TA_}, l, {CDA_}, {RTA}, {HYA})), Unit{{}}))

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
        t += f'      Q.no_way({goal(ls)}, {pv})\n'
    return t
MXs = '[' + ', '.join(xs) + ']'
s += f'''def held.gs({TB}, {', '.join(f'+{x}: R.Rate' for x in xs)}, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, {two}), +h: Fits({MXs}, r), +g: Fits(gs, r)) -> Held({MXs}, gs, r, l):
  match gs:
{lens(ys, 'g', lambda l_: f'Held({MXs}, {l_}, r, l)', f"held4({TA_}, r, {', '.join(xs + ys)}, l, le, h, g)")}
def held({TB}, rs_: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, {two}), +h: Fits(rs_, r), +g: Fits(gs, r)) -> Held(rs_, gs, r, l):
  match rs_:
{lens(xs, 'h', lambda l_: f'Held({l_}, gs, r, l)', f"held.gs({TA_}, {', '.join(xs)}, gs, r, l, le, h, g)")}'''
XC = {'Pw': 'SurgePairWhole', 'Pr': 'SurgePairRuns', 'Ss': 'SurgePairStart', 'Q': 'SurgeClose', 'Iy': '../Inventory'}
if __name__ == '__main__':
    write('SurgePairClose', '''
# For any tables of belt rows that pass the checks of PyraTable.bend and SurgeSoft.bend
# (SurgePairAny.bend puts them in): THE 6x4 FOR TWO SURGE SMELTERS (24 tiles, cost 491) KEEPS
# UP AT EVERY RATE UP TO 8/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium
# and silicon come in, for every neighbour order: under Nominal timing it delivers the
# alloy, under Float the smelters do the work for it (AnyUp of GenUp.bend).
# Written by explore/surge/gen/gen_pairany.py and fill.py.''', s.replace('0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n', '0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n'), extra=XC)
    write('SurgePairAny', '''
# THE 6x4 FOR TWO SURGE SMELTERS (24 tiles, cost 491) KEEPS UP AT EVERY RATE UP TO
# 8/5 SURGE ALLOY A SECOND, whatever pattern copper, lead, titanium and silicon come in
# as long as they keep the guarantee, and for every neighbour order: under Nominal timing
# it delivers the alloy, under Float the smelters do the work for it.
# Written by explore/surge/gen/gen_pairany.py and fill.py.''', '''# The rows of the slow table never move on by more than the way out allows.
def slow_rises() -> M.Yes(Ex.rises(Sl.slow(), Sl.slow())):
  {==}

def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {Pa.quick() == 43003360 : U32}:
  {==}

# The tables with the speed by its name. (The kernel must not compare the name with its
# number inside the check of a table: it would run the whole check.)
def ins_ok() -> M.Yes(Ta.pages_fine(Bq.ins(), Bq.ins(), Pa.quick(), 15n, True{})):
  %Equal.sym(U32, Pa.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Bq.ins(), Bq.ins(), _, 15n, True{}))
  Bq.ins_closed()

def slow_ok() -> M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Sl.slow(), Sl.slow(), _, 35n, True{}))
  Sl.slow_closed()

law surge_pair_any:
  U.AnyUp(Rs.surge_alloy(), Pc.chosen(), R.Rate{8n, 4n})

def surge_pair_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    Pc.held(Bq.ins(), Sl.slow(), ins_ok(), slow_ok(), slow_rises(), {==}, {==}, {==}, {==}, Ps.ins_soft(), rs, gs, r, l, le, h, g)
''', extra={'Pc': 'SurgePairClose', 'Ps': 'SurgePairSoft', 'Bq': 'PyraBelt'})
