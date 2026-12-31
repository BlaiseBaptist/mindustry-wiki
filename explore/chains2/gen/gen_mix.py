# Writes model/ChainGlassMix.bend: the visits of the two machines keep the invariant of ChainGlassLoop.bend, and the whole loop.
# After explore/blast/chain/gen_mix.py of claude/bend2-blast a4dbc9a1.
from names import *
import gen_loop as g
for k_, v_ in vars(g).items():
    if not k_.startswith('__') and k_ not in ('s',): globals()[k_] = v_
s = ''
PW = 'Lo.power(late, t)'; K_ = dict(P=KP, B=KB); LT = dict(P='1n', B='0n'); SH = dict(P='0n', B='1n')
AF = lambda X: f'Be.next(tm, {K_[X]}, p{X})'; FULL = lambda X: f'Be.full(tm, {K_[X]})'; GAIN = lambda X: f'Be.gain(tm, {K_[X]})'
ON = lambda X: f'Ti.on(tm, {K_[X]}, p{X})'; OV = lambda X: f'Ti.over(tm, {K_[X]}, p{X})'
IV = lambda i, **k: inv('1n+f', todo=f'{i}n <> todo', **k)
OG = lambda i, u, **k: f"Co.ord_go({i}n, f, done, todo, {oa()}, {oa(**{u: '0n'})}, {AW(**k)}, {NAPS(**k)}, {'Or.slept(0n)' if k else SLO}, vo, {', '.join('o2' if n == u else '{==}' for n in UN_)}, {{==}})"
WB = lambda X, new, r2, old, D, pf: f"Lo.works_b({X}, {LN[X][1]}, N, {LN[X][4]}, {LN[X][5]}, {LN[X][6]}, {r2}, lag{LN[X][7]}, {new}, u{IDX[X]}, {D}, {old}, {LN[X][0]}, v{X}, {pf})"
COLD = lambda m, lag: f'(%Equal.sym(Bool, {PW}, True{{}}, ep) : Lo.Cold(_, {lag}, {IDT[m]}); Unit{{}})'
get_ = get
def get(name, comp, ty): return get_(name, comp, ty)
CKN = {'P': 'clock_P', 'B': 'clock_B'}
s += f'''def clock_P() -> M.Yes(Be.clock_ok({KP}, {SH['P']}, {LT['P']})):
  {{==}}

def clock_B() -> M.Yes(Be.clock_ok({KB}, {SH['B']}, {LT['B']})):
  {{==}}

'''
s += ''.join(get(n, c, dict(COMP)[c]) for n, c in (('cold_P', 'vhP'), ('cold_B', 'vhB'), ('did_P', 'vdP'), ('time_P', 'vcP'), ('time_B', 'vcB'), ('left_P', 'vrP'), ('left_B', 'vrB'), ('more_B', 'vmB'), ('at_P', 'veP'), ('at_B', 'veB'), ('sums_P', 'vss'), ('row_of', 'vk'), ('pot_of', 'vp')))
s += get('dial_of', 'A.le_trans(g, gd, gd, Ws.dial_most(B.fire_of(t), u0, gd, g, vg), A.le_refl(gd))', 'T.Le(g, gd)')
ATF = f'{CTXA}, f, {SA}, inv'
# ---- how the two hang together ----
s += f'''# ---- What each says about the other ----

# P is full: then its last item is {10*TP} steps newer than the one that B used last, so P isn't far behind.
def full_P({CTX}, {dc(FACT)}, +f: Nat, {SD}, +inv: {inv('f')}, +fy: {{Nat.is_lt(y, 10n) == False{{}} : Bool}}) -> T.Le(lagP, topP):
  +bb = {{Bp.behind_B({ATF}) : T.Le(lagB, Nat.add(topB, N))}}
  +ss = {{A.le_of_eq(Nat.add(sP, vP), nP, Equal.sym(Nat, nP, Nat.add(sP, vP), sums_P({ATF}))) : T.Le(Nat.add(sP, vP), nP)}}
  +ll = {{Ti.row_long(Nat.add(y, e), tm, vB, vP, row_of({ATF})) : T.Le(Nat.add(Nat.mul(Nat.add(y, e), {TP}n), vB), vP)}}
  +mm = {{A.mul_le_mul_r(10n, Nat.add(y, e), {TP}n, @lin{{{{ 10 <= y + e ||| 10 <= y :: Lo.not_ten(y, 10n, fy) }}}}) : T.Le({10*TP}n, Nat.mul(Nat.add(y, e), {TP}n))}}
  Ws.behind_less(Sa, J, nP, lagP, vB, lagB, {10*TP}n, topP, topB, N, at_P({ATF}), at_B({ATF}), bb,
    @lin{{{{ {10*TP} + vB <= nP ||| sP + vP <= nP :: ss ||| x + vB <= vP :: ll ||| {10*TP} <= x :: mm ||| x := Nat.mul(Nat.add(y, e), {TP}n) }}}}, fF)

# B has no sand: then none waits in P, and P is at most {TP} steps past the item that B used last.
def lack_B({CTX}, {dc(FACT)}, +f: Nat, {SD}, +inv: {inv('f')}, +gl: T.Le(g, 5n), +fe: {{Nat.is_le(1n, e) == False{{}} : Bool}}) -> T.Le(lagB, idB):
  +bb = {{Bp.behind_P({ATF}) : T.Le(lagP, Nat.add(topP, N))}}
  +r9 = {{Ti.left_most({LB-1}n, sB, rB, left_B({ATF})) : T.Le(rB, {LB-1}n)}}
  +e0 = {{Lo.few(0n, e, fe) : T.Le(e, 0n)}}
  +y0 = {{Wp.pot_none(y, e, rB, u1, g, pot_of({ATF}), gl, r9, e0) : T.Le(y, 0n)}}
  +vv = {{A.le_of_eq(vP, vB, Equal.sym(Nat, vB, vP, Ti.row_none(Nat.add(y, e), tm, vB, vP, row_of({ATF}), @lin{{{{ y + e <= 0 ||| y <= 0 :: y0 ||| e <= 0 :: e0 }}}}))) : T.Le(vP, vB)}}
  +ss = {{A.le_of_eq(nP, Nat.add(sP, vP), sums_P({ATF})) : T.Le(nP, Nat.add(sP, vP))}}
  +tt = {{Ti.timed_most(tm, {KP}, 1n, sP, pP, time_P({ATF})) : T.Le(1n+sP, {TP+1}n)}}
  Ws.behind_by(Sa, J, vB, lagB, nP, lagP, {TP}n, idB, topP, N, at_B({ATF}), at_P({ATF}), bb,
    @lin{{{{ nP <= {TP} + vB ||| nP <= sP + vP :: ss ||| vP <= vB :: vv ||| 1 + sP <= {TP+1} :: tt }}}}, fL)

'''
# ---- P ----
NEWP = [('q2', 'Nat'), ('y2', 'Nat'), ('p2', 'U32'), ('t2', 'Nat'), ('e2', 'Nat')]
M2 = dict(q='q2', y='y2', pP='p2', tP='t2', e='e2')
W = work(); COOK = f'G.cook(Cs.ready_p(late, t, y, q), {KP}, {HP()}, pP, tP, {GAIN("P")}, {FULL("P")}, {PP}, t, 0n, B.permute(np, Cs.sides_p()), {W})'
MIXP = lambda y, t: f'Pl.mix_p(Pl.Mp{{q2, {y}, p2, {t}}})'
FROM = lambda y='y2': f'{{{COOK} == G.Moved{{{MIXP(y, "t2")}, {work(e="e2")}}} : G.Moved}}'
CORE2 = lambda **k: core('f', **{**M2, 'done': '0n <> done', 'u0': '0n', **k})
FINP = lambda y='y2': f'{CD}, +f: Nat, {dc(STL, ("u0",))}, {dc([(y if n == "y2" else n, t) for n, t in NEWP])}'
FINA = lambda y='y2': f'{CA}, f, {sel("u0")}, {ar([(y if n == "y2" else n, t) for n, t in NEWP])}'
SF = lambda **k: f"St{{{S_(**{**M2, 'done': '0n <> done', 'u0': '0n', **k})}}}"
MA2 = ', '.join('e2' if n == 'e' else n for n in names(MIX))
DMP = lambda fn, y, x: f'Cs.{fn}({ENVA}, {MA2}, {ALLA}, q2, {y}, p2, t2' + (f', {x})' if x else ')')
VP = lambda y2, y3, t3, e3, dm: f'Cs.visit_p({ENVA}, {MXA}, {ALLA}, q2, {y2}, p2, t2, e2, {y3}, {t3}, {e3}, h, {dm})'
DZ = '(%Equal.sym(Bool, B.fire_of(t), True{}, ef) : Ws.Dial(_, 0n, gd, 0n); {==})'
VIS0 = vis(0)
s += f'''# ---- P's dump, whatever its craft gave ----

def give_P({FINP('j0')}, h: {FROM('1n+j0')}, cor: {CORE2(y='1n+j0')}, +gl: T.Le(g, gd), +ef: {{B.fire_of(t) == True{{}} : Bool}},
  gv: Sigma<&2, &2, Nat, k => {{G.dump(B.fire_of(t), {PP}, t, 0n, B.permute(np, Cs.sides_p()), G.Moved{{{MIXP('1n+j0', 't2')}, {work(e='e2')}}}) == G.Moved{{{MIXP('j0', '1n+k')}, {work(e='1n+e2')}}} : G.Moved}}>) -> {RES(VIS0)}:
{splitc()}  (+i, hd) = gv
  ({SF(y='j0', e='1n+e2', tP='1n+i', g='0n')}, ({VP('1n+j0', 'j0', '1n+i', '1n+e2', 'hd')},
    {pack(vg=DZ, vk='Ti.row_give(tm, vB, vP, j0, e2, vk)', vp='Wp.pot_drop(j0, e2, rB, u1, g, vp, A.le_trans(g, gd, 5n, gl, fg))')}))

def fin_P(fo: Bool, y2: Nat, ro: Bool, {FINP().replace(', +y2: Nat', '')}, h: {FROM()}, cor: {CORE2()}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +ef: {{B.fire_of(t) == fo : Bool}}, +er: {{Nat.is_lt(e2, 10n) == ro : Bool}}) -> {RES(VIS0)}:
  match fo y2 ro:
    case False{{}} +y2 +ro:
      ({SF()}, ({VP('y2', 'y2', 't2', 'e2', DMP('dump_calm', 'y2', 'ef'))}, (cor, (%Equal.sym(Bool, B.fire_of(t), False{{}}, ef) : Ws.Dial(_, 0n, gd, g); gl))))
    case True{{}} 0n +ro:
{splitc('      ')}      ({SF(y='0n', g='0n')}, ({VP('0n', '0n', 't2', 'e2', DMP('dump_empty', '0n', ''))}, {pack(vg=DZ, vp='Unit{}')}))
    case True{{}} 1n++j0 True{{}}:
      give_P({FINA('j0')}, h, cor, gl, ef, {DMP('dump_gives', 'j0', 'ef, er')})
    case True{{}} 1n++j0 False{{}}:
{splitc('      ')}      ({SF(y='1n+j0', g='0n')}, ({VP('1n+j0', '1n+j0', 't2', 'e2', DMP('dump_keeps', 'j0', 'ef, er'))}, {pack(vg=DZ, vp='Wp.pot_full(1n+j0, e2, rB, u1, 0n, Lo.not_ten(e2, 10n, er), g1)')}))

'''
FINC = lambda new, y2, e2, st, h, cc: f"fin_P(B.fire_of(t), {y2}, Nat.is_lt({e2}, 10n), {CA}, f, {ar([z for z in STL if z[0] != 'u0'], **st)}, {new}, {h}, {cc}, gl, g1, {{==}}, {{==}})"
RDP = lambda v: f'+rd: {{Cs.ready_p(late, t, y, q) == {v}{{}} : Bool}}'
EL = lambda X, v: f'+el: {{U32.is_lt({AF(X)}, {FULL(X)}) == {v}{{}} : Bool}}'
AL2 = f'+o2: {{u0 == 1n : Nat}}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n)'
DDT = lambda u: f'Ti.Did({u}, wP, pP, p0P, tm, {KP})'
TTP = f'+ep: {{{PW} == True{{}} : Bool}}, +tt: T.Le(lagP, Nat.add(topP, N)), +dd: {DDT("1n")}'
STP = dict(nP='1n+nP', lagP='Nat.sub(lagP, J)', wP='1n')
def cookargs(fn, extra): return f'Cs.{fn}({ENVA}, {MXA}, {ALLA}, {extra})'
upP = dict(veP='Ws.behind_on(Sa, J, nP, lagP, veP)', vtP='Lo.flat(u0, N, Nat.sub(lagP, J), topP, Lo.less_top(lagP, J, N, topP, tt, fD))', vhP=COLD('P', 'Nat.sub(lagP, J)'), vnP=f'Ti.count_on(wP, pP, p0P, tm, {KP}, nP, n0P, dd, vnP)',
           vcP='gt', vdP=f'Ti.did_step(wP, pP, p0P, tm, {KP}, NEWPR, dd, gm)')
def up_(new, **k): return {**{a: b.replace('NEWPR', new) for a, b in upP.items()}, **k}
HVP = '+hq: T.Le(1n, q)'
IV0 = IV(0); IV0r = IV(0, rP='0n'); SR = noX('rP')
STEP = lambda X, s_, q_: f'Ti.Step(tm, {K_[X]}, {LT[X]}, {s_}, p{X}, {q_})'
NONP = f'Ti.did_none(wP, pP, p0P, tm, {KP}, (%o2 : {DDT("_")}; vdP))'
LOV = f"{WB('L', 'Nat.sub(q, 1n)', f'Nat.mul({TP-1}n, J)', 'Nat.mul(0n, J)', 'J', 'Ti.pay_steps(q, qk, J, hq, fq)')}"
OVP = lambda **k: packc(vo=OG(0, 'u0'), vL=LOV, **up_(OV('P'), vrP='{==}', vss='{==}', **k))
RE_ = lambda y: f'Ti.row_end(tm, Nat.add(y, e), vB, vP, sP, nP, pP, vss, h40, vcP, vk)'
END_ = dict(STP, sP='0n', rP=f'{TP-1}n', vP='1n+nP')
s += f'''# ---- P's craft ----

# It stands still in this tick.
def idle_P({CD}, +f: Nat, {SD}, inv: {IV0}, {AL2}, {RDP('False')}, +lw: T.Le(lagP, topP)) -> {RES(VIS0)}:
{split()}  {FINC(f'q, pP, tP, e', 'y', 'e', {}, cookargs('cook_rest', 'rd'), packc(vo=OG(0, 'u0'), vtP='Lo.flat(u0, N, lagP, topP, lw)', vdP=NONP))}

# It works and the craft goes on.
def step_P({CD}, +f: Nat, {SD}, inv: {IV0}, {AL2}, {RDP('True')}, {EL('P', 'True')}, {TTP}, gs: {STEP('P', '1n+sP', ON('P'))}) -> {RES(VIS0)}:
{split()}  (gt, gm) = gs
  {FINC(f"q, {ON('P')}, tP, e", 'y', 'e', dict(STP, sP='1n+sP', rP='A.pred(rP)'), cookargs('cook_on', 'rd, el'), packc(vo=OG(0, 'u0'), vL=WB('L', 'q', 'Nat.mul(A.pred(rP), J)', 'Nat.mul(rP, J)', 'J', 'Lo.step_on(rP, q, qk, J)'), **up_(ON('P'), vrP=f'Ti.left_on({TP-1}n, sP, rP, vrP)', vss='Equal.cong(Nat, Nat, x => 1n+x, nP, Nat.add(sP, vP), vss)')))}

# The craft ends and B takes the sand.
def over_P.go({CD}, +f: Nat, {SR}, inv: {IV0r}, {AL2}, {TTP}, {HVP}, gs: {STEP('P', '0n', OV('P'))}, +h40: T.Le({TP}n, 1n+sP),
  ck: Sigma<&2, &2, Nat, k => {{{COOK} == G.Moved{{Pl.mix_p(Pl.Mp{{Nat.sub(q, 1n), y, {OV('P')}, 1n+k}}), {work(e='1n+e')}}} : G.Moved}}>) -> {RES(VIS0)}:
{split()}  (gt, gm) = gs
  (+i, h) = ck
  {FINC(f"Nat.sub(q, 1n), {OV('P')}, 1n+i, 1n+e", 'y', '1n+e', END_, 'h', OVP(vk=f'Ti.row_give(tm, vB, 1n+nP, y, e, {RE_(0)})', vp='Wp.pot_more(y, e, rB, u1, g, vp)'))}

# The craft ends and B is full.
def over_P.keep({CD}, +f: Nat, {SR}, inv: {IV0r}, {AL2}, {RDP('True')}, {EL('P', 'False')}, {TTP}, {HVP}, gs: {STEP('P', '0n', OV('P'))}, +h40: T.Le({TP}n, 1n+sP), +er: {{Nat.is_lt(e, 10n) == False{{}} : Bool}}) -> {RES(VIS0)}:
{split()}  (gt, gm) = gs
  {FINC(f"Nat.sub(q, 1n), {OV('P')}, tP, e", '1n+y', 'e', END_, cookargs('cook_keeps', 'rd, el, er'), OVP(vk=RE_(0), vp='Wp.pot_full(1n+y, e, rB, u1, g, Lo.not_ten(e, 10n, er), g1)'))}

def over_P(ro: Bool, {CD}, +f: Nat, {SR}, inv: {IV0r}, {AL2}, {RDP('True')}, {EL('P', 'False')}, {TTP}, {HVP}, gs: M.Both({STEP('P', '0n', OV('P'))}, T.Le({TP}n, 1n+sP)), +er: {{Nat.is_lt(e, 10n) == ro : Bool}}) -> {RES(VIS0)}:
  match ro:
    case True{{}}:
      (ga, gb) = gs
      over_P.go({CA}, f, {sel('rP')}, inv, o2, gl, g1, ep, tt, dd, hq, ga, gb, {cookargs('cook_gives', 'rd, el, er')})
    case False{{}}:
      (ga, gb) = gs
      over_P.keep({CA}, f, {sel('rP')}, inv, o2, gl, g1, rd, el, ep, tt, dd, hq, ga, gb, er)

'''
ATI = lambda i: f"{CTXA}, 1n+f, {S_(todo=f'{i}n <> todo')}, inv"
RVP = lambda cp, cy, cq, z='True{}': f'(({cp} && {cy}) && ({z} && ({cq} && True{{}})))'
CONDP = [('ep', PW, 'cp'), ('ey', 'Nat.is_lt(y, 10n)', 'cy'), ('eq', 'Nat.is_le(1n, q)', 'cq')]
CONDB = [('ep', PW, 'cp'), ('ea', 'Nat.is_le(1n, a)', 'ca'), ('ee', 'Nat.is_le(1n, e)', 'ce')]
RVB = lambda cp, ca, ce: f'(({cp} && True{{}}) && ({ca} && ({ce} && True{{}})))'
def readyis(nm, rdt, CO, RV, pre, post=''):
    ps = ', '.join(f'+{c}: Bool' for _, _, c in CO) + ', ' + ', '.join(f'+{h}: {{{t} == {c} : Bool}}' for h, t, c in CO)
    cs = [c for _, _, c in CO]; out = f'def {nm}({pre}, {ps}) ->\n    {{{rdt} == {RV(*cs)} : Bool}}:\n'
    for j, (h, t, c) in enumerate(CO):
        a_ = cs[:j] + ['_'] + [CO[z][1] for z in range(j + 1, len(CO))]
        out += f'  %Equal.sym(Bool, {t}, {c}, {h}) : {{{RV(*a_, *([] if not post else ["Nat.is_le(0n, y)"]))} == {RV(*cs)} : Bool}}\n'
    if post: out += f'  %Equal.sym(Bool, Nat.is_le(0n, y), True{{}}, A.zero_le(y)) : {{{RV(*cs, "_")} == {RV(*cs)} : Bool}}\n'
    return out + '  {==}\n\n'
s += readyis('ready_P', 'Cs.ready_p(late, t, y, q)', CONDP, RVP, '+late: Bool, +t: B.Tick, +y: Nat, +q: Nat', 'z')
s += readyis('ready_B', 'Cs.ready_b(late, t, a, e)', CONDB, RVB, '+late: Bool, +t: B.Tick, +a: Nat, +e: Nat')
Y, NO = 'True{}', 'False{}'
rdP = lambda *cs, v: f"Equal.trans(Bool, Cs.ready_p(late, t, y, q), {v}, {v}, ready_P(late, t, y, q, {', '.join(cs)}, ep, ey, eq), {{==}})"
rdB = lambda *cs, v: f"Equal.trans(Bool, Cs.ready_b(late, t, a, e), {v}, {v}, ready_B(late, t, a, e, {', '.join(cs)}, ep, ea, ee), {{==}})"
def idl(X, i, e):
    c_, rs, m, sp, q, C, E, mk = LN[X]
    hr = '{==}' if RR[X] == '0n' else f'A.mul_le_mul_r(r{mk}, {TP-1}n, J, Ti.left_most({TP-1}n, s{mk}, r{mk}, left_{mk}({ATI(i)})))'
    return f'Lo.idle_b({X}, {rs}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, {c_}, u{IDX[X]}, Bp.in_of_{IDX[X]}({ATI(i)}), fE{X}, 0n, {IDT[mk]}, {MAXR[X]}, Lo.few(0n, {c_}, {e}), {hr}, f9{X})'
FACP = f'{AL2}, +dd: {DDT("1n")}'
ENDS = lambda X, i: f'Ti.ends(tm, {K_[X]}, {SH[X]}, {LT[X]}, s{X}, p{X}, {CKN[X]}(), time_{X}({ATI(i)}), el)'
GOES = lambda X, i: f'Ti.goes(tm, {K_[X]}, {SH[X]}, {LT[X]}, s{X}, p{X}, {CKN[X]}(), time_{X}({ATI(i)}), el)'
s += f'''# At its end no step is left.
def none_left(+m: Nat, +s: Nat, +r: Nat, -A1: Data, g: M.Both(A1, T.Le(1n+m, 1n+s)), +e: {{r == Nat.sub(m, s) : Nat}}) -> {{r == 0n : Nat}}:
  (a, b) = g
  Ti.left_none(m, s, r, e, b)

def works_P(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {IV0}, {FACP}, +ep: {{{PW} == True{{}} : Bool}}, {RDP('True')}, {HVP}, +el: {{U32.is_lt({AF('P')}, {FULL('P')}) == cl : Bool}}) -> {RES(VIS0)}:
  match cl:
    case True{{}}:
      step_P({CA}, f, {SA}, inv, o2, gl, g1, rd, el, ep, Bp.behind_P({ATI(0)}), dd, {GOES('P', 0)})
    case False{{}}:
      +ge = {{{ENDS('P', 0)} : M.Both({STEP('P', '0n', OV('P'))}, T.Le({TP}n, 1n+sP))}}
      over_P(Nat.is_lt(e, 10n), {CA}, f, {sel('rP')}, (%none_left({TP-1}n, sP, rP, {STEP('P', '0n', OV('P'))}, ge, left_P({ATI(0)})) : {IV(0, rP='_')}; inv), o2, gl, g1, rd, el, ep, Bp.behind_P({ATI(0)}), dd, hq, ge, {{==}})

def choose_P(cp: Bool, cy: Bool, cq: Bool, {CD}, +f: Nat, {SD}, +inv: {IV0}, {FACP}, {', '.join(f'+{h}: {{{t} == {c} : Bool}}' for h, t, c in CONDP)}) -> {RES(VIS0)}:
  match cp cy cq:
    case False{{}} +cy +cq:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(NO, 'cy', 'cq', v=NO)}, (%ep : Lo.Cold(_, lagP, topP); cold_P({ATI(0)})))
    case True{{}} False{{}} +cq:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(Y, NO, 'cq', v=NO)}, full_P({CTXA}, {FA}, 1n+f, {S_(todo='0n <> todo')}, inv, ey))
    case True{{}} True{{}} False{{}}:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(Y, Y, NO, v=NO)}, {idl('L', 0, 'eq')})
    case True{{}} True{{}} True{{}}:
      works_P(U32.is_lt({AF('P')}, {FULL('P')}), {CA}, f, {SA}, inv, o2, gl, g1, dd, ep, {rdP(Y, Y, Y, v=Y)}, eq, {{==}})

def vis_0.on({CD}, +f: Nat, {SD}, +inv: {IV0}, +o2: {{u0 == 1n : Nat}}) -> {RES(VIS0)}:
  choose_P({', '.join(t for _, t, _ in CONDP)}, {CA}, f, {SA}, inv, o2, dial_of({ATI(0)}), Bp.one_1({ATI(0)}), (%o2 : {DDT('_')}; did_P({ATI(0)})), {E6(3)})

def vis_0.go({CD}, +f: Nat, {SD}, +inv: {IV0}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u0 == 1n : Nat}})) -> {RES(VIS0)}:
  (o1, o2) = own
  vis_0.on({CA}, f, {SA}, inv, o2)

def vis_0({CD}, +f: Nat, {SD}, +inv: {IV0}) -> {RES(VIS0)}:
  vis_0.go({CA}, f, {SA}, inv, Or.seat_own(0n, done, todo, 0n, u0, Bp.seat_of_0({ATI(0)}), {{==}}))

'''
# ---- B ----
VIS1 = vis(1); IV1 = IV(1); o2B = '+o2: {u1 == 1n : Nat}'
RDB = lambda v: f'+rd: {{Cs.ready_b(late, t, a, e) == {v}{{}} : Bool}}'
TTB = '+ep: {%s == True{} : Bool}' % PW
OUTU = lambda z, h: f'Ot.out_done(O, rsO, rB, {UO}, (%o2 : Ot.Out(O, rsO, rB, _, {UO}); vu), {z}, {h})'
POT1 = lambda r='rB': f'(%o2 : Wp.Pot(y, e, {r}, _, g); vp)'
TOP1 = '(%o2 : T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(_, N))); vtB)'
C1 = f'Ti.left_some({TB}n, sB, cB, vmB, Ti.timed_most(tm, {KB}, 0n, sB, pB, TIMED))'
IDLB = f'(St{{{S_(done="1n <> done", u1="0n")}}}'
_split = split
def split(ind='  '):       # B's pieces that are used twice
    x = _split(ind)
    for n in ('vmB', 'vq'): x = x.replace(f'({n}, ', f'(+{n}, ')
    return x
s += f'''# ---- B ----

def idle_B({CD}, +f: Nat, {SD}, inv: {IV1}, {o2B}, {RDB('False')}, +lw: T.Le(lagB, idB)) -> {RES(VIS1)}:
{split()}  (St{{{S_(done='1n <> done', u1='0n')}}}, (Cs.rest_b({ENVA}, {MXA}, {ALLA}, rd),
    {pack(vo=OG(1, 'u1'), vtB=f'Ti.top_rest(lagB, cB, J, N, idB, topB, {TB}n, lw, Ti.left_most({TB}n, sB, cB, vmB), fT)', vp=f'Wp.pot_rest(y, e, rB, g, {POT1()})', vu=OUTU('rB', 'A.le_succ(rB)'))}))

def step_B({CD}, +f: Nat, {SD}, inv: {IV1}, {o2B}, {RDB('True')}, {EL('B', 'True')}, {TTB}, +c1: T.Le(1n, cB), gs: {STEP('B', '1n+sB', ON('B'))}) -> {RES(VIS1)}:
{split()}  (gt, gm) = gs
  (St{{{S_(done='1n <> done', u1='0n', pB=ON('B'), sB='1n+sB', rB='A.pred(rB)', cB='A.pred(cB)')}}}, (Cs.on_b({ENVA}, {MXA}, {ALLA}, rd, el),
    {pack(vo=OG(1, 'u1'), vcB='gt', vrB=f'Ti.left_on({LB-1}n, sB, rB, vrB)', vmB=f'Ti.left_on({TB}n, sB, cB, vmB)', vtB=f'Ti.top_step(lagB, cB, J, N, topB, {TOP1}, c1, fD)', vhB=COLD('B', 'lagB'), vp=f'Wp.pot_on(y, e, rB, g, {POT1()})', vu=OUTU('A.pred(rB)', 'Lo.pred_up(rB)'))}))

'''
LAG2 = 'Nat.sub(Sa, Nat.mul(Nat.add(vB, gp), J))'; D40 = f'Nat.mul({TP}n, J)'
HVB = '+ha: T.Le(1n, a), +he: T.Le(1n, e)'
# the end of a craft of B, for the two states of the outlet belt: its state before, after, and how it is woken
EMPO, LASTO = 'On.Bt{Li.P0{}, M.one(), n}', f'On.Bt{{Li.P1{{{HALF}}}, {HALF}, 0n}}'
NW, PRO = 'On.Bt{Li.P1{0}, M.one(), 0n}', f'On.Bt{{Li.P2{{{HALF}, 0}}, {HALF}, 0n}}'
WK = 'Nat.is_eq(n, 60n)'; WKT = f'M.wake({WK}, {OX}n, todo)'
nmo = [f'o{q}' for q in SEQ]
def sm(l): return l[0] if len(l) == 1 else f'{l[0]} + ({sm(l[1:])})'
LG = '@lin{{ oO + (' + sm([q if q != 'oO' else '0' for q in nmo]) + ') <= ' + sm(nmo) + ' ||| ' + ' ||| '.join(f'o{q} := ' + (f'M.ones({WK})' if q == 'O' else f'Or.slept(Lo.nap({q}))' if q in BELTS else f'Or.slept({q})') for q in SEQ) + ' }}'
SEO = noX('O', 'rB'); nOr = sel('O', 'rB')
ROWG = f'Sigma<&2, &2, Nat, gp => M.Both(M.Both(T.Le({TP}n, gp), T.Le(gp, Ti.most(tm))), Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))))>'
FAR = f'Ws.behind_far(Sa, J, vB, lagB, {TP}n, gp, veB, ga)'
def over_(tag, old, new, wkt, u_, vo, vu, n_, ho, extra=''):
    fin = f"{work(a='Nat.sub(a, 1n)', e='Nat.sub(e, 1n)', pB=OV('B'), tB='1n+k', O=new, done='1n <> done', todo=wkt)}"
    ve = vis(1, O=old)
    pt = f'{{{ve} == {fin} : G.Work}}'
    return f'''def over_B{tag}.go({CD}, +f: Nat, {SEO}{n_}, inv: {IV(1, O=old, rB='0n')}, {o2B}, {TTB}, {HVB}, +c1: T.Le(1n, cB){extra}, gs: {STEP('B', '0n', OV('B'))}, +gp: Nat, +ga: T.Le({TP}n, gp), +gb: T.Le(gp, Ti.most(tm)), gr: Ti.Row(tm, Nat.add(vB, gp), vP, Nat.add(y, Nat.sub(e, 1n))), ov: Sigma<&2, &2, Nat, k => {pt}>) -> {RES(ve)}:
{split()}  (gt, gm) = gs
  (+i, h) = ov
  +fa = {{{FAR} : T.Le({LAG2}, Nat.sub(lagB, {D40}))}}
  (St{{{S_(**{'a': 'Nat.sub(a, 1n)', 'e': 'Nat.sub(e, 1n)', 'pB': OV('B'), 'tB': '1n+i', 'O': new, 'done': '1n <> done', 'todo': wkt, 'sB': '0n', 'rB': f'{LB-1}n', 'cB': f'{TB}n', 'vB': 'Nat.add(vB, gp)', 'kB': '1n+kB', 'lagB': LAG2, 'u1': '0n', UO: u_})}}}, (h,
    {pack(vo=vo, vD=f"Ws.in_less(D, {LN['D'][1]}, N, qk, 0n, ED, 0n, Nat.sub(lagB, {D40}), {LAG2}, Nat.sub(a, 1n), u{IDX['D']}, {WB('D', 'Nat.sub(a, 1n)', '0n', '0n', D40, f'Ti.pay_all(a, qk, {D40}, ha, fq)')}, fa)",
          vcB='gt', vrB='{==}', vmB='{==}', veB='{==}', vtB=f'Ti.top_over(lagB, cB, {LAG2}, J, N, idB, topB, {D40}, {TB}n, {TOP1}, c1, fD, fa, A.mul_le_mul_r({TB}n, {TP}n, J, {{==}}), fT)', vhB=COLD('B', LAG2),
          vc=f'@lin{{{{ 1 + kB <= m0 + (sold + {ho + 1}) ||| kB <= m0 + (sold + {ho}) :: vc }}}}', vk='gr', vq='@lin{{ vB + gp <= x + w ||| vB <= w :: vq ||| gp <= x :: gb ||| w := Nat.mul(kB, Ti.most(tm)) ||| x := Ti.most(tm) }}',
          vp=f'Wp.pot_over(y, e, g, {POT1("0n")}, he)', vu=vu)}))

def over_B{tag}({CD}, +f: Nat, {SEO}{n_}, inv: {IV(1, O=old, rB='0n')}, {o2B}, {RDB('True')}, {EL('B', 'False')}, {TTB}, {HVB}, +c1: T.Le(1n, cB){extra}, gs: {STEP('B', '0n', OV('B'))}, rw: {ROWG}) -> {RES(ve)}:
  (+gp, r1) = rw
  (r2, gr) = r1
  (ga, gb) = r2
  over_B{tag}.go({CA}, f, {nOr}{', n' if n_ else ''}, inv, o2, ep, ha, he, c1{', o7' if extra else ''}, gs, gp, ga, gb, gr, Cs.over_b{tag}({ENVA}, {MXA}, {', '.join(('n' if n_ else '0n') if b == 'O' else b for b in BELTS)}, {XSA}, {LDA}, rd, el))

'''
AWN = AW(O='ZZ').replace('Or.awake(Lo.nap(ZZ))', '_'); UW = f'Nat.add({UO}, M.ones({WK}))'
s += '# The craft ends: its item goes to the outlet belt, which is empty.\n' + over_('', EMPO, NW, WKT, UW,
  f"(%Lo.ones_two({WK}) : Co.Ord(f, 1n <> done, {WKT}, {oa(u1='0n', **{UO: UW})}, {AWN}, {NAPS(O=NW)}, 0n); Co.ord_give({WK}, f, done, todo, {oa()}, 0n, {AW(O=EMPO)}, {NAPS(O=EMPO)}, Or.slept(n), {NAPS(O=NW)}, vo, o2, {LG}, A.le_refl(Or.slept(n))))",
  f'Ot.out_new(rsO, {UW}, mO, okO, iO, jO, {LB-1}n, fO)', ', +n: Nat', 0)
s += "# The same when the item before it leaves at the belt's next visit.\n" + over_('2', LASTO, PRO, 'todo', UO, OG(1, 'u1', O=LASTO), '({==}, (o7, ({==}, {==})))', '', 1, f', +o7: {{{UO} == 1n : Nat}}')
SAe = lambda o: S_(O=o, todo='1n <> todo', rB='0n'); iv1 = lambda o: IV(1, O=o, rB='0n'); VO = lambda o: RES(vis(1, O=o))
EMPL, ANY = 'On.Bt{Li.P0{}, low, n}', 'On.Bt{b, low, n}'
ARD = f'{o2B}, {RDB("True")}, {EL("B", "False")}, {TTB}, {HVB}, +c1: T.Le(1n, cB), gs: {STEP("B", "0n", OV("B"))}, rw: {ROWG}'; AR = 'o2, rd, el, ep, ha, he, c1'
s += f'''def over_B0({CD}, +f: Nat, {SEO}, +low: U32, +n: Nat, +inv: {iv1(EMPL)}, {ARD}, +lo: {{M.one() == low : U32}}) -> {VO(EMPL)}:
  %lo : {VO('On.Bt{Li.P0{}, _, n}')}
  over_B({CA}, f, {nOr}, n, (%Equal.sym(U32, M.one(), low, lo) : {iv1('On.Bt{Li.P0{}, _, n}')}; inv), {AR}, gs, rw)

def over_B1({CD}, +f: Nat, {SEO}, +b: Li.Pos, +low: U32, +n: Nat, +inv: {iv1(ANY)}, {ARD}, fr: Ot.Free(b, low, n, {UO})) -> {VO(ANY)}:
  (+eq, o7) = fr
  %Equal.sym(On.Bt, {ANY}, {LASTO}, eq) : {VO('_')}
  over_B2({CA}, f, {nOr}, (%eq : {iv1('_')}; inv), {AR}, o7, gs, rw)

''' + get(f'one_{OX}', f'Lo.seat_most(Tu.Of{{{OX}n}}, done, todo, Or.awake(Lo.nap(O)), {UO}, 1n, Bp.seat_{OX}({OAL}), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))', f'T.Le({UO}, 1n)') + f'''def over_Bo({CD}, +f: Nat, {SEO}, O: On.Bt, +inv: {IV(1, rB='0n')}, {ARD}) -> {RES(VIS1)}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      over_B0({CA}, f, {nOr}, low, n, inv, {AR}, gs, rw, Ot.empty_most(low, n, Bp.out_of({CTXA}, 1n+f, {SAe(EMPL)}, inv)))
''' + ''.join(f'''    case On.Bt{{{Pk_}, +low, +n}}:
      over_B1({CA}, f, {nOr}, {Pn_}, low, n, inv, {AR}, gs, rw, Ot.free({Pn_}, low, n, rsO, {UO}, mO, okO, nO, {{==}}, one_{OX}({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv), (%o2 : Ot.Out(On.Bt{{{Pn_}, low, n}}, rsO, 0n, _, {UO}); Bp.out_of({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv))))
''' for k in (1, 2, 3) for Pk_, Pn_ in [('Li.P%d{%s}' % (k, ', '.join('+h%d' % j for j in range(k))), 'Li.P%d{%s}' % (k, ', '.join('h%d' % j for j in range(k))))]) + '\n'
FACB = f'{o2B}'
C1A = f'Ti.left_some({TB}n, sB, cB, more_B({ATI(1)}), Ti.timed_most(tm, {KB}, 0n, sB, pB, time_B({ATI(1)})))'
s += f'''def over_Br({CD}, +f: Nat, {SD}, +inv: {IV1}, {o2B}, {RDB('True')}, {EL('B', 'False')}, {TTB}, {HVB}, +ge: M.Both({STEP('B', '0n', OV('B'))}, T.Le({LB}n, 1n+sB))) -> {RES(VIS1)}:
  over_Bo({CA}, f, {nOr}, O, (%none_left({LB-1}n, sB, rB, {STEP('B', '0n', OV('B'))}, ge, left_B({ATI(1)})) : {IV(1, rB='_')}; inv), {AR.replace('c1', C1A)}, M.fst({STEP('B', '0n', OV('B'))}, T.Le({LB}n, 1n+sB), ge), Ti.row_use(e, tm, vB, vP, y, he, row_of({ATI(1)})))

def works_B(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {IV1}, {FACB}, +ep: {{{PW} == True{{}} : Bool}}, {RDB('True')}, {HVB}, +el: {{U32.is_lt({AF('B')}, {FULL('B')}) == cl : Bool}}) -> {RES(VIS1)}:
  match cl:
    case True{{}}:
      step_B({CA}, f, {SA}, inv, o2, rd, el, ep, {C1A}, {GOES('B', 1)})
    case False{{}}:
      over_Br({CA}, f, {SA}, inv, o2, rd, el, ep, ha, he, {ENDS('B', 1)})

def choose_B(cp: Bool, ca: Bool, ce: Bool, {CD}, +f: Nat, {SD}, +inv: {IV1}, {FACB}, {', '.join(f'+{h}: {{{t} == {c} : Bool}}' for h, t, c in CONDB)}) -> {RES(VIS1)}:
  match cp ca ce:
    case False{{}} +ca +ce:
      idle_B({CA}, f, {SA}, inv, o2, {rdB(NO, 'ca', 'ce', v=NO)}, (%ep : Lo.Cold(_, lagB, idB); cold_B({ATI(1)})))
    case True{{}} False{{}} +ce:
      idle_B({CA}, f, {SA}, inv, o2, {rdB(Y, NO, 'ce', v=NO)}, {idl('D', 1, 'ea')})
    case True{{}} True{{}} False{{}}:
      idle_B({CA}, f, {SA}, inv, o2, {rdB(Y, Y, NO, v=NO)}, lack_B({CTXA}, {FA}, 1n+f, {S_(todo='1n <> todo')}, inv, A.le_trans(g, gd, 5n, dial_of({ATI(1)}), fg), ee))
    case True{{}} True{{}} True{{}}:
      works_B(U32.is_lt({AF('B')}, {FULL('B')}), {CA}, f, {SA}, inv, o2, ep, {rdB(Y, Y, Y, v=Y)}, ea, ee, {{==}})

def vis_1.go({CD}, +f: Nat, {SD}, +inv: {IV1}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u1 == 1n : Nat}})) -> {RES(VIS1)}:
  (o1, o2) = own
  choose_B({', '.join(t for _, t, _ in CONDB)}, {CA}, f, {SA}, inv, o2, {E6(3)})

def vis_1({CD}, +f: Nat, {SD}, +inv: {IV1}) -> {RES(VIS1)}:
  vis_1.go({CA}, f, {SA}, inv, Or.seat_own(1n, done, todo, 0n, u1, Bp.seat_of_1({ATI(1)}), {{==}}))

# ---- The loop ----

''' + get('past_of', f'Bp.ord_past({OAL})', f'Or.Cnt(Tu.Past{{{NBL}n}}, done, todo, 0n)') + get('fuel_of', f'Bp.ord_fuel({OAL})', f'Or.Fuel(todo, {SLO}, f)') + f'''# Whichever block is next.
def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {inv('1n+f', todo='Con{i, todo}')}) -> Res({CTXA}, f, Cs.visit({ENVA}, i, {W})):
  match i:
''' + ''.join(f'''    case {i}n:
      {'' if i < 2 else 'Bp.'}vis_{i}({CA if i < 2 or i in IDX.values() else CTXA}, f, {SA}, inv)
''' for i in range(NBL)) + f'''    case {NBL}n++j:
      Empty.absurd(Res({CTXA}, f, Cs.visit({ENVA}, {NBL}n+j, {W})), Or.in_range({NBL}n+j, {NBL}n, done, todo, past_of({CTXA}, 1n+f, {S_(todo='Con{%dn+j, todo}' % NBL)}, inv), A.zero_le(j)))

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{{SA}}}:
      todo

# At the end of the loop nothing is left to visit.
def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, M.Both(M.Yes(Lo.empty(todo_of(x))), Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: Res({CTXA}, f, w), k: @+x: St -> @+h: Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {PP}, t, work_st(x)))) -> End({CTXA}, G.run(f, {PP}, t, w)):
  (+x, eh) = rs2
  (+e1, h) = eh
  %Equal.sym(G.Work, w, work_st(x), e1) : End({CTXA}, G.run(f, {PP}, t, _))
  k(x, h)

def loop(f: Nat, {CD}, x: St, +inv: Inv_st({CTXA}, f, x)) -> End({CTXA}, G.run(f, {PP}, t, work_st(x))):
  match f x:
    case 0n St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in STL)}}}:
      (0n, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 0n St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in STL)}}}:
      Empty.absurd(End({CTXA}, G.run(0n, {PP}, t, {work(todo='Con{i, rest}')})), M.clash(fuel_of({CTXA}, 0n, {S_(todo='Con{i, rest}')}, inv)))
    case 1n++j St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in STL)}}}:
      (1n+j, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 1n++j St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in STL)}}}:
      onward({CTXA}, j, Cs.visit({ENVA}, i, {work(todo='rest')}), any_visit(i, {CA}, j, {S_(todo='rest')}, inv), x2 => h => loop(j, {CA}, x2, h))
'''
# names that live in the loop file
for n in ('Inv(', 'Core(', 'Res(', 'St{', 'Inv_st(', 'work_st(', 'naps('): s = re.sub(r'(?<![\w.])' + re.escape(n), 'Bp.' + n, s)
s = re.sub(r'(?<![\w.])St(?=[,)>:]| ->)', 'Bp.St', s)
if __name__ == '__main__': write(F_ + 'Mix', '''The visits of P and B of the 4x2 of ChainGlassPlant.bend keep the invariant of ChainGlassLoop.bend, and with them
the whole update loop. Written by explore/chains2/gen/gen_mix.py.''', s, 'Bm')
