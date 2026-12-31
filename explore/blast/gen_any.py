# Writes explore/blast/src_bend/BlastClose.bend (the claim for the 4x2, for any tables of belt rows that pass
# the check) and model/BlastAny.bend (the same with the tables put in).
import os, re
HERE = os.path.dirname(os.path.abspath(__file__))
ns = {'__file__': f'{HERE}/gen_runs.py'}; exec(open(f'{HERE}/gen_runs.py').read(), ns)
A, FX, GD, names, NUM, EW, GU, RD = (ns[k] for k in ('A', 'FX', 'GD', 'names', 'NUM', 'EW', 'GU', 'RD'))
s = ns['HEAD'].replace('IMPORTS', '''import ./BlastRuns.bend as Ru
import ./BlastStart.bend as St
import ./BlastWhole.bend as Wh''').replace('import ./GenLaw', '''import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./GenLaw''').replace('import ./PyraCredit', 'import ./PyraClose.bend as C\nimport ./PyraCredit') + '''# For any tables of belt rows that pass the check of PyraTable.bend (BlastAny.bend puts
# them in): THE 4x2 FOR ONE BLAST MIXER (8 tiles, cost 61) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern spore pods and pyratite come in, for every
# neighbour order: under Nominal timing it delivers the blast compound, under Float the
# mixer does the work for it (AnyUp of GenUp.bend for the recipe blast_compound).
# Written by explore/blast/gen_any.py and fill.py.

'''
QV = {'q': 'Nat.mul(80n, D)', 'C1': '0n', 'V': 'Nat.mul(80n, D)', 'top': 'Nat.mul(719n, D)', 'mS': '35n', 'mO': '29n', 'late': 'True{}', 'fO': '{==}'}
L_ = lambda t: '@lin{{ ' + t + ' ||| N <= D :: fD }}'; L0 = lambda t: '@lin{{ ' + t + ' }}'
QV.update(f5=L_('35*N <= 5*(80*D)'), f4=L_('719*D + (N + 35*N) <= 16*(80*D) + 0'), f9=L0('0*(80*D) + (8*(80*D) + (79*D + 0)) <= 719*D'), fq=L0('1*(80*D) <= 80*D'), fV=L0('80*D <= 80*D'), hq=L_('N <= 80*D'), hm=L_('35*N <= 80*D'))
def subst(t, d): return re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, d)) + r')(?![\w(])', lambda m: d[m.group(1)], t)
GF = subst(ns['GF'], QV)
TB = '+rsS: +List<Ta.Page>, +rsO: +List<Ta.Page>, ' + FX[FX.index('+okS'):FX.index(', +fD:')].replace('mS, True', '35n, True').replace('mO, False', '29n, False')
TA_ = A(TB)
P_ = f'{TB}, +codes: +List<Nat>, +N: Nat, +D: Nat, {EW}, {GU}, {RD}, +fD: T.Le(N, D), {GF}'
NUMV = ', '.join(QV.get(n, n) for n in names(NUM))
qb = lambda i: f'C.quiet_belt(rsS, N, Nat.mul(80n, D), 0n, ew{i}, Nat.mul(79n, D), iS, jS)'
s += f'''# ---- The start ----

def quiet_order() -> Bo.Ord(32n, Nil{{}}, [0n, 1n, 2n, 3n, 5n, 6n, 7n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n):
  {ns['g']['nest'](['({==}, {==})'] * 5 + ['{==}', '{==}'])}

def quiet({TB}, +t: M.Timing, +N: Nat, +D: Nat, {EW}) -> Wh.Quiet_id(t, {NUMV}, ew0, ew1, 0n, 0n, St.fresh()):
  {ns['g']['nest'](['quiet_order()', qb(0), qb(1), 'C.quiet_craft(t)', '({==}, {==})', 'A.zero_le(Nat.mul(719n, D))', 'C.quiet_sales(t, D, Nat.mul(80n, D))', 'A.zero_le(Nat.mul(5n, Nat.mul(80n, D)))', 'A.zero_le(Nat.mul(5n, Nat.mul(80n, D)))'])}

'''
call = ', '.join(QV.get(n, n) for n in names(FX) if n != 'tm')
st = 'Wh.state_of(St.fresh(), 0n, False{})'
pl = lambda tm, nm: f'Ru.plant({tm}, True{{}}, codes, r0, r1, {nm})'
def allw(name, fn, tm, nm, out, unit, konst):
    es = ', '.join(f'+e{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in range(2))
    return f'''def {name}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul({unit}, L.gained(~{out}, w, {pl(tm, nm)}, {st})), {konst})):
  Ru.{fn}(w, {call}, 0n, 0n, 0n, False{{}}, St.fresh(), quiet({TA_}, {tm}, N, D, ew0, ew1), @lin{{{{ N <= 719*D ||| N <= D :: fD }}}}, e0, e1)

'''
XS = 'Nat.add(Nat.mul(719n, D), Nat.add(Nat.mul(3n, Nat.mul(80n, D)), Nat.mul(79n, D)))'
s += '# ---- For all arrivals ----\n\n' + allw('all_sold', 'sells', 'M.Nominal{}', '0n', 'G.report', 'Nat.mul(80n, D)', XS)
s += allw('all_work', 'works', 'M.Float{}', '10n', '(q => L.work(q))', 'D', 'Nat.mul(719n, D)')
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
X = '1n+C.sixty(p)'; PP = ['1n+C.sixty(d0)', '1n+C.sixty(d1)']
UU = f'Nat.mul({PP[0]}, {PP[1]})'; UB = f'Nat.mul({PP[1]}, {PP[0]})'; NN = f'Nat.mul(Nat.mul(80n, a), {UU})'; DD = f'Nat.mul({X}, {UU})'
EWV = [f'Nat.mul(80n, Nat.mul({X}, {PP[1]}))', f'Nat.mul(80n, Nat.mul({X}, {PP[0]}))']
RT = '+a: Nat, +p: Nat, +e0: Nat, +d0: Nat, +e1: Nat, +d1: Nat'
HY = ', '.join(f'+h{i}: T.Le(Nat.mul(Nat.mul(1n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))' for i in range(2)) + ', +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})'
com = f'A.mul_comm({PP[0]}, {PP[1]})'
QE = [f'C.turn(80n, {X}, {PP[0]}, {PP[1]})', f'(%Equal.sym(Nat, {UU}, {UB}, {com}) : {{Nat.mul(80n, Nat.mul({X}, _)) == Nat.mul({PP[1]}, {EWV[1]}) : Nat}}; C.turn(80n, {X}, {PP[1]}, {PP[0]}))']
SU = [f'C.supply(80n, 1n, 80n, a, p, e0, d0, {PP[1]}, h0, {{==}})', f'(%Equal.sym(Nat, {UU}, {UB}, {com}) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e1, {EWV[1]})); C.supply(80n, 1n, 80n, a, p, e1, d1, {PP[0]}, h1, {{==}}))']
QK = f'Nat.mul(80n, {DD})'; PE = [f'Nat.mul({PP[i]}, {EWV[i]})' for i in range(2)]
s += '''# ---- The claim ----

def above(+x: Nat, +y: Nat) -> T.Le(1n, Nat.mul(1n+x, 1n+y)):
  A.zero_le(Nat.add(y, Nat.mul(x, 1n+y)))

'''
lets = ''.join(f'  +q{i} = {{{QE[i]} : {{{QK} == {PE[i]} : Nat}}}}\n' for i in range(2))
gf = ', '.join(f'A.le_of_eq({QK}, {PE[i]}, q{i}), A.le_of_eq({PE[i]}, {QK}, Equal.sym(Nat, {QK}, {PE[i]}, q{i})), {SU[i]}' for i in range(2))
def fin(name, base, tm, nm, out, num, c, tail):
    es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(tm, nm)}, {st}), R.Rate{{e{i}, C.sixty(d{i})}}, 0n))' for i in range(2))
    ga = f'L.gained(~{out}, w, {pl(tm, nm)}, {st})'
    return f'''def {name}({TB}, +w: +List<S.Haul>, +codes: +List<Nat>, {RD}, {RT}, {HY}, {es}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, {ga})), Nat.mul({c}n, {X}))):
{lets}  +f = {{A.mul_le_mul_r(Nat.mul(80n, a), {X}, {UU}, C.slack(a, p, le)) : T.Le({NN}, {DD})}}
  C.{tail}(a, {X}, {UU}, S.ticks(w), {ga}, above(C.sixty(d0), C.sixty(d1)),
    {base}(w, {TA_}, codes, {NN}, {DD}, {EWV[0]}, {EWV[1]}, e0, C.sixty(d0), e1, C.sixty(d1), r0, r1, f, {gf}, s0, s1))

'''
s += fin('sold_at', 'all_sold', 'M.Nominal{}', '0n', 'G.report', 'a', 13, 'end_sold') + fin('work_at', 'all_work', 'M.Float{}', '10n', '(q => L.work(q))', 'Nat.mul(80n, a)', 719, 'end_work')
CD = '+c0: Nat, +b0: Nat, +c1: Nat, +b1: Nat'; IN = 'R.per_tick(R.Rate{c0, b0}), R.per_tick(R.Rate{c1, b1})'
GS = '[R.Rate{e0, C.sixty(d0)}, R.Rate{e1, C.sixty(d1)}]'; CL = 'St.codes_of(l)'
def sure(name, at, tm, nm, out, num, c):
    pl_ = f'Ru.plant({tm}, True{{}}, codes, {IN}, {nm})'; pc = pl_.replace('codes', CL, 1)
    ok = lambda i, q: f'S.settles(L.seen(w, {i}n, {q}, {st}), R.Rate{{e{i}, C.sixty(d{i})}}, 0n)'
    return f'''def {name}_by({TB}, +w: +List<S.Haul>, +codes: +List<Nat>, {CD}, {RT}, {HY}, z: M.Both(M.Yes({ok(0, pl_)}), M.Yes({ok(1, pl_)}))) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X}, Nat.mul(1n, L.gained(~{out}, w, {pl_}, {st}))), Nat.mul({c}n, {X}))):
  (s0, s1) = z
  {at}({TA_}, w, codes, {IN}, {A(RT)}, h0, h1, le, s0, s1)

def {name}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, C.sixty(p)}}, 1n, {GS}, G.Live{{{pc}, {st}}}):
  (Nat.mul({c}n, {X}), +w => fair => {name}_by({TA_}, w, {CL}, {A(CD)}, {A(RT)}, h0, h1, le,
    two_settle({ok(0, pc)}, {ok(1, pc)}, R.Rate{{e0, C.sixty(d0)}}, R.Rate{{e1, C.sixty(d1)}}, w, {pc}, {st}, {{==}}, {{==}}, fair)))

'''
s += sure('sales', 'sold_at', 'M.Nominal{}', '0n', 'G.report', 'a', 13) + sure('toil', 'work_at', 'M.Float{}', '10n', '(q => L.work(q))', 'Nat.mul(80n, a)', 719)
RC = 'Rs.blast_compound()'
JB = lambda tm: f'G.init(G.Job{{{RC}, St.p4x2(R.Rate{{c0, b0}}, R.Rate{{c1, b1}}), {tm}, l}})'
LV = lambda tm: f'G.Live{{Ru.plant({tm}, True{{}}, {CL}, {IN}, 0n), {st}}}'
def bad(n, side, hh):   # the lists that don't have two rates
    return n
s += f'''# The 4x2: 8 tiles, cost 61.
def chosen() -> U.Print:
  U.Print{{8n, 61n, St.p4x2(R.Rate{{3n, 3n}}, R.Rate{{3n, 3n}})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, {RC}, r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady({RC}, r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin({RC}, chosen(), rs, M.Nominal{{}}, l), U.begin({RC}, chosen(), rs, M.Float{{}}, l))

def held2({TB}, r: R.Rate, x0: R.Rate, x1: R.Rate, y0: R.Rate, y1: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 3n}}), +h: Fits([x0, x1], r), +g: Fits([y0, y1], r)) -> Held([x0, x1], [y0, y1], r, l):
  match r x0 x1 y0 y1:
    case R.Rate{{+a, +p}} R.Rate{{+c0, +b0}} R.Rate{{+c1, +b1}} R.Rate{{+e0, +d0}} R.Rate{{+e1, +d1}}:
      (+g1, +g2) = g
      (+h0, +k0) = g1
      (+g3, +g4) = g2
      (+h1, +k1) = g3
      ((%Equal.sym(G.Live, {JB('M.Nominal{}')}, {LV('M.Nominal{}')}, St.begin_eq(M.Nominal{{}}, l, {A(CD)})) : L.sure_from(~G.report, R.Rate{{a, C.sixty(p)}}, 1n, {GS}, _)
        sales({TA_}, l, {A(CD)}, {A(RT)}, h0, h1, le)),
       ((%Equal.sym(G.Live, {JB('M.Float{}')}, {LV('M.Float{}')}, St.begin_eq(M.Float{{}}, l, {A(CD)})) : L.sure_from(~(q => L.work(q)), R.Rate{{Nat.mul(80n, a), C.sixty(p)}}, 1n, {GS}, G.aim(10n, _))
        toil({TA_}, l, {A(CD)}, {A(RT)}, h0, h1, le)), Unit{{}}))

def held.gs({TB}, +x0: R.Rate, +x1: R.Rate, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 3n}}), +h: Fits([x0, x1], r), +g: Fits(gs, r)) -> Held([x0, x1], gs, r, l):
  match gs:
    case Nil{{}}:
      C.no_way(Held([x0, x1], Nil{{}}, r, l), g)
    case Con{{y0, Nil{{}}}}:
      (+g1, +g2) = g
      C.no_way(Held([x0, x1], [y0], r, l), g2)
    case Con{{y0, Con{{y1, Con{{z, more}}}}}}:
      (+g1, +g2) = g
      (+g3, +g4) = g2
      C.no_way(Held([x0, x1], Con{{y0, Con{{y1, Con{{z, more}}}}}}, r, l), g4)
    case Con{{y0, Con{{y1, Nil{{}}}}}}:
      held2({TA_}, r, x0, x1, y0, y1, l, le, h, g)

def held({TB}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 3n}}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{{}}:
      C.no_way(Held(Nil{{}}, gs, r, l), h)
    case Con{{x0, Nil{{}}}}:
      (+h1, +h2) = h
      C.no_way(Held([x0], gs, r, l), h2)
    case Con{{x0, Con{{x1, Con{{z, more}}}}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      C.no_way(Held(Con{{x0, Con{{x1, Con{{z, more}}}}}}, gs, r, l), h4)
    case Con{{x0, Con{{x1, Nil{{}}}}}}:
      held.gs({TA_}, x0, x1, gs, r, l, le, h, g)
'''
open(f'{HERE}/src_bend/BlastClose.bend', 'w').write(s)
open(f'{HERE}/../../model/BlastAny.bend', 'w').write('''import Base
import ./BlastClose.bend as C
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraLast.bend as Tl
import ./PyraOne.bend as On
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The tables are checked for the speed as a number. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speed is
# exchanged by an equation.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x2 FOR ONE BLAST MIXER (8 tiles, cost 61) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern spore pods and pyratite come in as long
# as they keep the guarantee, and for every neighbour order: under Nominal timing it
# delivers the blast compound, under Float the mixer does the work for it.
law blast_any:
  U.AnyUp(Rs.blast_compound(), C.chosen(), R.Rate{3n, 3n})

def blast_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Ts.slow(), Tl.outs(), slow_ok(), outs_ok(), {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
''')
