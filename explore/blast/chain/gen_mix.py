# Writes model/BlastChainMix.bend: the visits of the two mixers keep the invariant of BlastChainLoop.bend, and the whole loop.
from names import *
sys.path.insert(0, HERE)
import gen_loop as g
for k_, v_ in vars(g).items():
    if not k_.startswith('__') and k_ not in ('s',): globals()[k_] = v_
s = g.s[:g.s.index('# The invariant of the update loop')].replace('import ./BlastChainOrder.bend as Co\n', 'import ./BlastChainLoop.bend as Bp\nimport ./BlastChainOrder.bend as Co\n') + '''# The visits of the two mixers of the 4x3 keep the invariant of BlastChainLoop.bend, and
# with them the whole update loop. Written by explore/blast/chain/gen_mix.py.

'''
PW = 'Lo.power(late, t)'; FULL = 'Be.full(tm)'
AF = lambda X: f'Be.after(tm, p{X})'; ON = lambda X: f'M.lower({AF(X)}, Be.whole())'; OV = lambda X: f'M.lower(({AF(X)} - {FULL} : U32), Be.whole())'
IV = lambda i, **k: inv('1n+f', todo=f'{i}n <> todo', **k)
OG = lambda i, u: f"Co.ord_go({i}n, f, done, todo, {oa()}, {oa(**{u: '0n'})}, {AW()}, {NAPS()}, {SLO}, vo, {', '.join('o2' if n == u else '{==}' for n in UN_)}, {{==}})"
WB = lambda X, new, r2, old, pf: f"Lo.works_b({X}, {LN[X][1]}, N, {LN[X][4]}, {LN[X][5]}, {LN[X][6]}, Nat.mul({r2}, J), lag{LN[X][7]}, {new}, u{IDX[X]}, J, Nat.mul({old}, J), {LN[X][0]}, v{X}, {pf})"
COLD = lambda m: f'(%Equal.sym(Bool, {PW}, True{{}}, ep) : Lo.Cold(_, Nat.sub(lag{m}, J), top{m}); Unit{{}})'
FLAT = lambda m, u: f'Lo.flat({u}, N, Nat.sub(lag{m}, J), top{m}, Lo.less_top(lag{m}, J, N, top{m}, tt, fD))'
DIDON = lambda m: f'(%Lo.wind_yes(tm, {AF(m)}, el) : Lo.Did(0n, 1n, _, p0{m}, tm); Lo.did_step(w{m}, p{m}, p0{m}, tm, dd))'
DIDOV = lambda m: f'(%Lo.wind_no(tm, {AF(m)}, el) : Lo.Did(0n, 1n, _, p0{m}, tm); Lo.did_step(w{m}, p{m}, p0{m}, tm, dd))'
NON = lambda m, u: f'Lo.did_none(w{m}, p{m}, p0{m}, tm, (%o2 : Lo.Did(_, w{m}, p{m}, p0{m}, tm); vd{m}))'
s += get('cold_P', 'vhP', f'Lo.Cold({PW}, lagP, topP)') + get('cold_B', 'vhB', f'Lo.Cold({PW}, lagB, topB)')
s += get('did_P', 'vdP', 'Lo.Did(u0, wP, pP, p0P, tm)') + get('did_B', 'vdB', 'Lo.Did(u1, wB, pB, p0B, tm)')
s += get('ghost_P', 'vgP', 'Ck.Ghost(tm, nP, kP, pP, rP)') + get('ghost_B', 'vgB', 'Ck.Ghost(tm, nB, kB, pB, rB)')
s += get('left_P', 'Ck.ghost_left(tm, nP, kP, pP, rP, vgP)', 'Be.Left(tm, rP, pP)') + get('left_B', 'Ck.ghost_left(tm, nB, kB, pB, rB, vgB)', 'Be.Left(tm, rB, pB)')
s += get('dial_of', 'A.le_trans(g, gd, gd, Ws.dial_most(B.fire_of(t), u0, gd, g, vg), A.le_refl(gd))', 'T.Le(g, gd)')
s += get('at_P', 'veP', 'Ws.Behind(Sa, J, nP, lagP)') + get('at_B', 'veB', 'Ws.Behind(Sa, J, nB, lagB)') + get('cnt_of', 'vk', 'Ws.Cnt(kP, kB, y, e)') + get('pot_of', 'vp', 'Ws.Pot(y, e, rB, u1, g)')
ATF = f'{CTXA}, f, {SA}, inv'
# ---- how the two hang together ----
BEB = lambda: f'behind_B({CTXA}, f, {SA}, inv)'
s += f'''# ---- What each says about the other ----

# P is full: then it is at least 721 steps ahead of B, so not far behind.
def full_P({CTX}, {dc(FACT)}, +f: Nat, {SD}, +inv: {inv('f')}, +fy: {{Nat.is_lt(y, 10n) == False{{}} : Bool}}) -> T.Le(lagP, topP):
  +bb = {{Bp.{BEB()} : T.Le(lagB, Nat.add(topB, N))}}
  Ws.behind_less(Sa, J, nP, lagP, nB, lagB, 721n, topP, topB, N, at_P({ATF}), at_B({ATF}), bb,
    Ck.ahead(tm, nB, kB, pB, rB, nP, kP, pP, rP, ghost_B({ATF}), ghost_P({ATF}), Ws.cnt_ten(kP, kB, y, e, cnt_of({ATF}), Lo.not_ten(y, 10n, fy))), fF)

# B has no pyratite: then none waits in P, and P is at most 81 steps ahead.
def lack_B({CTX}, {dc(FACT)}, +f: Nat, {SD}, +inv: {inv('f')}, +gl: T.Le(g, 5n), +fe: {{Nat.is_le(1n, e) == False{{}} : Bool}}) -> T.Le(lagB, topB):
  +bb = {{Bp.behind_P({CTXA}, f, {SA}, inv) : T.Le(lagP, Nat.add(topP, N))}}
  +r9 = {{Be.left_most(tm, rB, pB, left_B({CTXA}, f, {SA}, inv)) : T.Le(rB, 79n)}}
  +e0 = {{Lo.few(0n, e, fe) : T.Le(e, 0n)}}
  Ws.behind_by(Sa, J, nB, lagB, nP, lagP, 81n, topB, topP, N, at_B({ATF}), at_P({ATF}), bb,
    Ck.near(tm, nB, kB, pB, rB, nP, kP, pP, rP, ghost_B({ATF}), ghost_P({ATF}), Ws.cnt_none(kP, kB, y, e, cnt_of({ATF}), Ws.pot_none(y, e, rB, u1, g, pot_of({ATF}), gl, r9, e0), e0)), fL)

'''
# a destructuring after a local statement is refused: helpers take what was proved as an argument
def curry(txt): return txt
# ---- P ----
NEWP = [('a2', 'Nat'), ('s2', 'Nat'), ('c2', 'Nat'), ('y2', 'Nat'), ('p2', 'U32'), ('t2', 'Nat'), ('e2', 'Nat')]
M2 = dict(a='a2', s='s2', c='c2', y='y2', pP='p2', tP='t2', e='e2'); OLD = [(n, q) for n, q in STL if n not in ('e', 'u0')]
W = work(); COOK = f'G.cook(Cs.ready_p(late, t, y, a, s, c), Rs.pyratite_mixer_in_blast_from_coal(), [a, s, c, 0n, 0n, y], pP, tP, Be.gain(tm), {FULL}, {PP}, t, 0n, B.permute(np, Cs.sides_p()), {W})'
MIXP = lambda y, t: f'Pl.mix_p(Pl.Mp{{a2, s2, c2, {y}, p2, {t}}})'
FROM = f'{{{COOK} == G.Moved{{{MIXP("y2", "t2")}, {work(e="e2")}}} : G.Moved}}'
s = s.replace('import ./GenBlocks.bend as G\n', 'import ./GenBlocks.bend as G\nimport ./GenRecipes.bend as Rs\n')
CORE2 = lambda **k: core('f', **{**M2, 'done': '0n <> done', 'u0': '0n', **k})
FINP = f'{CD}, +f: Nat, {dc(STL, ("u0",))}, {dc(NEWP)}'; FINA = f'{CA}, f, {sel("u0")}, {ar(NEWP)}'
SF = lambda **k: f"St{{{S_(**{**M2, 'done': '0n <> done', 'u0': '0n', **k})}}}"
MA2 = f'{MXA}'.replace(', d, e,', ', d, e2,')
DMP = lambda fn, y, x: f'Cs.{fn}({ENVA}, {MA2}, {ALLA}, a2, s2, c2, {y}, p2, t2, {x})'
VP = lambda y3, t3, e3, dm: f'Cs.visit_p({ENVA}, {MXA}, {ALLA}, a2, s2, c2, y2, p2, t2, e2, {y3}, {t3}, {e3}, h, {dm})'
DZ = f'(%Equal.sym(Bool, B.fire_of(t), True{{}}, ef) : Ws.Dial(_, 0n, gd, 0n); {{==}})'
VIS0 = vis(0)
s += f'''# ---- P's dump, whatever its craft gave ----

def give_P({FINP.replace('+y2: Nat', '+q: Nat')}, h: {FROM.replace('y2', '1n+q')}, cor: {CORE2(y='1n+q')}, +gl: T.Le(g, gd), +ef: {{B.fire_of(t) == True{{}} : Bool}},
  gv: Sigma<&2, &2, Nat, k => {{G.dump(B.fire_of(t), {PP}, t, 0n, B.permute(np, Cs.sides_p()), G.Moved{{{MIXP('1n+q', 't2')}, {work(e='e2')}}}) == G.Moved{{{MIXP('q', '1n+k')}, {work(e='1n+e2')}}} : G.Moved}}>) -> {RES(VIS0)}:
{splitc()}  (+i, +hd) = gv
  ({SF(y='q', e='1n+e2', tP='1n+i', g='0n')}, ({VP('q', '1n+i', '1n+e2', 'hd').replace('y2', '1n+q')},
    {pack(vg=DZ, vk='Ws.cnt_drop(kP, kB, q, e2, vk)', vp='Ws.pot_drop(q, e2, rB, u1, g, vp, A.le_trans(g, gd, 5n, gl, fg))')}))

def fin_P(fo: Bool, y2: Nat, ro: Bool, {FINP.replace(', +y2: Nat', '')}, h: {FROM}, cor: {CORE2()}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n), +ef: {{B.fire_of(t) == fo : Bool}}, +er: {{Nat.is_lt(e2, 10n) == ro : Bool}}) -> {RES(VIS0)}:
  match fo y2 ro:
    case False{{}} +y2 +ro:
      ({SF()}, ({VP('y2', 't2', 'e2', DMP('dump_calm', 'y2', 'ef'))}, (cor, (%Equal.sym(Bool, B.fire_of(t), False{{}}, ef) : Ws.Dial(_, 0n, gd, g); gl))))
    case True{{}} 0n +ro:
{splitc('      ')}      ({SF(y='0n', g='0n')}, ({VP('0n', 't2', 'e2', DMP('dump_empty', '0n', '').replace(', )', ')')).replace('y2', '0n')}, {pack(vg=DZ, vp='Unit{}')}))
    case True{{}} 1n++q True{{}}:
      give_P({FINA.replace('y2', 'q')}, h, cor, gl, ef, {DMP('dump_gives', 'q', 'ef, er')})
    case True{{}} 1n++q False{{}}:
{splitc('      ')}      ({SF(y='1n+q', g='0n')}, ({VP('1n+q', 't2', 'e2', DMP('dump_keeps', 'q', 'ef, er')).replace('y2', '1n+q')}, {pack(vg=DZ, vp='Ws.pot_full(1n+q, e2, rB, u1, 0n, Lo.not_ten(e2, 10n, er), g1)')}))

'''
FINC = lambda new, y2, e2, st, h, cc: f"fin_P(B.fire_of(t), {y2}, Nat.is_lt({e2}, 10n), {CA}, f, {ar([z for z in STL if z[0] != 'u0'], **st)}, {new}, {h}, {cc}, gl, g1, {{==}}, {{==}})"
RDP = lambda v: f'+rd: {{Cs.ready_p(late, t, y, a, s, c) == {v}{{}} : Bool}}'
ELP = lambda v: f'+el: {{U32.is_lt({AF("P")}, {FULL}) == {v}{{}} : Bool}}'
AL2 = f'+o2: {{u0 == 1n : Nat}}, +gl: T.Le(g, gd), +g1: T.Le(u1, 1n)'
TTP = '+ep: {%s == True{} : Bool}, +tt: T.Le(lagP, Nat.add(topP, N)), +dd: Lo.Did(1n, wP, pP, p0P, tm)' % PW
GHO = '(%o2 : Ck.Ghost; x)'
STP = dict(nP='1n+nP', lagP='Nat.sub(lagP, J)', wP='1n')
def cookargs(fn, extra): return f'Cs.{fn}({ENVA}, {MXA}, {ALLA}, {extra})'
upP = dict(veP='Ws.behind_on(Sa, J, nP, lagP, veP)', vtP=FLAT('P', 'u0'), vhP=COLD('P'), vnP='Ws.count_on(wP, pP, p0P, tm, nP, n0P, dd, vnP)')
PAY = {'S': ('Nat.sub(s, 2n)', 'hs', 2), 'K': ('Nat.sub(c, 1n)', 'hc', 1), 'L': ('Nat.sub(a, 2n)', 'ha', 2), 'D': ('Nat.sub(d, 1n)', 'hd', 1)}
def lines(ms, mode):
    if mode == 'on': return {f'v{X}': WB(X, LN[X][0], f'A.pred(r{LN[X][7]})', f'r{LN[X][7]}', f'Lo.step_on(r{LN[X][7]}, {LN[X][0]}, {LN[X][4]}, J)') for X in ms}
    return {f'v{X}': WB(X, PAY[X][0], '79n', '0n', f'Lo.pay({LN[X][0]}, {PAY[X][2]}n, {LN[X][4]}, J, {PAY[X][1]}, fq{X})') for X in ms}
HVP = '+ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c)'
IV0 = IV(0); IV0r = IV(0, rP='0n')
NP = f"Nat.sub(a, 2n), Nat.sub(s, 2n), Nat.sub(c, 1n)"
SR = noX('rP')
s += f'''# ---- P's craft ----

# It stands still in this tick.
def idle_P({CD}, +f: Nat, {SD}, inv: {IV0}, {AL2}, {RDP('False')}, +lw: T.Le(lagP, topP)) -> {RES(VIS0)}:
{split()}  {FINC(f'a, s, c, pP, tP, e', 'y', 'e', {}, cookargs('cook_rest', 'rd'), packc(vo=OG(0, 'u0'), vtP='Lo.flat(u0, N, lagP, topP, lw)', vdP=NON('P', 'u0')))}

# It works and the craft goes on.
def step_P({CD}, +f: Nat, {SD}, inv: {IV0}, {AL2}, {RDP('True')}, {ELP('True')}, {TTP}) -> {RES(VIS0)}:
{split()}  {FINC(f"a, s, c, {ON('P')}, tP, e", 'y', 'e', dict(STP, rP='A.pred(rP)'), cookargs('cook_on', 'rd, el'), packc(vo=OG(0, 'u0'), **lines('SKL', 'on'), **upP, vgP='Ck.ghost_on(tm, nP, kP, pP, rP, vgP, el)', vdP=DIDON('P')))}

# The craft ends and B takes the pyratite.
def over_P.go({CD}, +f: Nat, {SR}, inv: {IV0r}, {AL2}, {ELP('False')}, {TTP}, {HVP},
  ck: Sigma<&2, &2, Nat, k => {{{COOK} == G.Moved{{Pl.mix_p(Pl.Mp{{{NP}, y, {OV('P')}, 1n+k}}), {work(e='1n+e')}}} : G.Moved}}>) -> {RES(VIS0)}:
{split()}  (+i, +h) = ck
  {FINC(f"{NP}, {OV('P')}, 1n+i, 1n+e", 'y', '1n+e', dict(STP, rP='79n', kP='1n+kP'), 'h', packc(vo=OG(0, 'u0'), **lines('SKL', 'over'), **upP, vgP='Ck.ghost_over(tm, nP, kP, pP, 0n, vgP, el)', vk='Ws.cnt_give(kP, kB, y, e, vk)', vp='Ws.pot_more(y, e, rB, u1, g, vp)', vdP=DIDOV('P')))}

def over_P(ro: Bool, {CD}, +f: Nat, {SR}, inv: {IV0r}, {AL2}, {RDP('True')}, {ELP('False')}, {TTP}, {HVP}, +er: {{Nat.is_lt(e, 10n) == ro : Bool}}) -> {RES(VIS0)}:
  match ro:
    case True{{}}:
      over_P.go({CA}, f, {sel('rP')}, inv, o2, gl, g1, el, ep, tt, dd, ha, hs, hc, {cookargs('cook_gives', 'rd, el, er')})
    case False{{}}:
{split('      ')}      {FINC(f"{NP}, {OV('P')}, tP, e", '1n+y', 'e', dict(STP, rP='79n', kP='1n+kP'), cookargs('cook_keeps', 'rd, el, er'), packc(vo=OG(0, 'u0'), **lines('SKL', 'over'), **upP, vgP='Ck.ghost_over(tm, nP, kP, pP, 0n, vgP, el)', vk='Ws.cnt_keep(kP, kB, y, e, vk)', vp='Ws.pot_full(1n+y, e, rB, u1, g, Lo.not_ten(e, 10n, er), g1)', vdP=DIDOV('P')))}

'''
ATI = lambda i: f"{CTXA}, 1n+f, {S_(todo=f'{i}n <> todo')}, inv"
def rv(l, tail): return tail
RVP = lambda cp, cy, ca, cs, cc, z='True{}': f'(({cp} && {cy}) && ({ca} && ({cs} && ({cc} && (True{{}} && (True{{}} && ({z} && True{{}})))))))'
CONDP = [('ep', PW, 'cp'), ('ey', 'Nat.is_lt(y, 10n)', 'cy'), ('ea', 'Nat.is_le(2n, a)', 'ca'), ('es', 'Nat.is_le(2n, s)', 'cs'), ('ec', 'Nat.is_le(1n, c)', 'cc')]
CONDB = [('ep', PW, 'cp'), ('ed', 'Nat.is_le(1n, d)', 'cd'), ('ee', 'Nat.is_le(1n, e)', 'ce')]
RVB = lambda cp, cd, ce: f'(({cp} && True{{}}) && (True{{}} && (True{{}} && (True{{}} && ({cd} && (True{{}} && ({ce} && True{{}})))))))'
def readyis(nm, rdt, CO, RV, pre, post=''):
    ps = ', '.join(f'+{c}: Bool' for _, _, c in CO) + ', ' + ', '.join(f'+{h}: {{{t} == {c} : Bool}}' for h, t, c in CO)
    cs = [c for _, _, c in CO]; out = f'def {nm}({pre}, {ps}) ->\n    {{{rdt} == {RV(*cs)} : Bool}}:\n'
    for j, (h, t, c) in enumerate(CO):
        a = cs[:j] + ['_'] + [CO[z][1] for z in range(j + 1, len(CO))]
        out += f'  %Equal.sym(Bool, {t}, {c}, {h}) : {{{RV(*a, *([] if not post else ["Nat.is_le(0n, y)"]))} == {RV(*cs)} : Bool}}\n'
    if post: out += f'  %Equal.sym(Bool, Nat.is_le(0n, y), True{{}}, A.zero_le(y)) : {{{RV(*cs, "_")} == {RV(*cs)} : Bool}}\n'
    return out + '  {==}\n\n'
s += readyis('ready_P', 'Cs.ready_p(late, t, y, a, s, c)', CONDP, RVP, '+late: Bool, +t: B.Tick, +y: Nat, +a: Nat, +s: Nat, +c: Nat', 'z')
s += readyis('ready_B', 'Cs.ready_b(late, t, d, e)', CONDB, RVB, '+late: Bool, +t: B.Tick, +d: Nat, +e: Nat')
Y, NO = 'True{}', 'False{}'
rdP = lambda *cs, v, hy=('ep', 'ey', 'ea', 'es', 'ec'): f"Equal.trans(Bool, Cs.ready_p(late, t, y, a, s, c), {v}, {v}, ready_P(late, t, y, a, s, c, {', '.join(cs)}, {', '.join(hy)}), {{==}})"
rdB = lambda *cs, v: f"Equal.trans(Bool, Cs.ready_b(late, t, d, e), {v}, {v}, ready_B(late, t, d, e, {', '.join(cs)}, ep, ed, ee), {{==}})"
def idl(X, i, e):
    c_, rs, m, sp, q, C, E, mk = LN[X]
    return f'Lo.idle_b({X}, {rs}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, {c_}, u{IDX[X]}, Bp.in_of_{IDX[X]}({ATI(i)}), fE{X}, {NEED[X]-1}n, top{mk}, Nat.mul(79n, J), Lo.few({NEED[X]-1}n, {c_}, {e}), A.mul_le_mul_r(r{mk}, 79n, J, Be.left_most(tm, r{mk}, p{mk}, left_{mk}({ATI(i)}))), f9{X})'
FACP = f'{AL2}, +dd: Lo.Did(1n, wP, pP, p0P, tm)'
s += f'''def over_Pr({CD}, +f: Nat, {SD}, +inv: {IV0}, {AL2}, {RDP('True')}, {ELP('False')}, {TTP}, {HVP}, bb: M.Both({{rP == 0n : Nat}}, Be.Left(tm, 79n, {OV('P')}))) -> {RES(VIS0)}:
  (+re, bl) = bb
  over_P(Nat.is_lt(e, 10n), {CA}, f, {sel('rP')}, (%re : {IV(0, rP='_')}; inv), o2, gl, g1, rd, el, ep, tt, dd, ha, hs, hc, {{==}})

def works_P(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {IV0}, {FACP}, +ep: {{{PW} == True{{}} : Bool}}, {RDP('True')}, {HVP}, +el: {{U32.is_lt({AF('P')}, {FULL}) == cl : Bool}}) -> {RES(VIS0)}:
  match cl:
    case True{{}}:
      step_P({CA}, f, {SA}, inv, o2, gl, g1, rd, el, ep, Bp.behind_P({ATI(0)}), dd)
    case False{{}}:
      over_Pr({CA}, f, {SA}, inv, o2, gl, g1, rd, el, ep, Bp.behind_P({ATI(0)}), dd, ha, hs, hc, Be.beat_over(tm, rP, pP, left_P({ATI(0)}), el))

def choose_P(cp: Bool, cy: Bool, ca: Bool, cs: Bool, cc: Bool, {CD}, +f: Nat, {SD}, +inv: {IV0}, {FACP}, {', '.join(f'+{h}: {{{t} == {c} : Bool}}' for h, t, c in CONDP)}) -> {RES(VIS0)}:
  match cp cy ca cs cc:
    case False{{}} +cy +ca +cs +cc:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(NO, 'cy', 'ca', 'cs', 'cc', v=NO)}, (%ep : Lo.Cold(_, lagP, topP); cold_P({ATI(0)})))
    case True{{}} False{{}} +ca +cs +cc:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(Y, NO, 'ca', 'cs', 'cc', v=NO)}, full_P({CTXA}, {FA}, 1n+f, {S_(todo='0n <> todo')}, inv, ey))
    case True{{}} True{{}} False{{}} +cs +cc:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(Y, Y, NO, 'cs', 'cc', v=NO)}, {idl('L', 0, 'ea')})
    case True{{}} True{{}} True{{}} False{{}} +cc:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(Y, Y, Y, NO, 'cc', v=NO)}, {idl('S', 0, 'es')})
    case True{{}} True{{}} True{{}} True{{}} False{{}}:
      idle_P({CA}, f, {SA}, inv, o2, gl, g1, {rdP(Y, Y, Y, Y, NO, v=NO)}, {idl('K', 0, 'ec')})
    case True{{}} True{{}} True{{}} True{{}} True{{}}:
      works_P(U32.is_lt({AF('P')}, {FULL}), {CA}, f, {SA}, inv, o2, gl, g1, dd, ep, {rdP(Y, Y, Y, Y, Y, v=Y)}, ea, es, ec, {{==}})

def vis_0.go({CD}, +f: Nat, {SD}, +inv: {IV0}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u0 == 1n : Nat}})) -> {RES(VIS0)}:
  (o1, +o2) = own
  choose_P({', '.join(t for _, t, _ in CONDP)}, {CA}, f, {SA}, inv, o2, dial_of({ATI(0)}), Bp.one_1({ATI(0)}), (%o2 : Lo.Did(_, wP, pP, p0P, tm); did_P({ATI(0)})), {E6(5)})

def vis_0({CD}, +f: Nat, {SD}, +inv: {IV0}) -> {RES(VIS0)}:
  vis_0.go({CA}, f, {SA}, inv, Or.seat_own(0n, done, todo, 0n, u0, Bp.seat_of_0({ATI(0)}), {{==}}))

'''
# ---- B ----
VIS1 = vis(1); IV1 = IV(1); o2B = '+o2: {u1 == 1n : Nat}'
RDB = lambda v: f'+rd: {{Cs.ready_b(late, t, d, e) == {v}{{}} : Bool}}'
ELB = lambda v: f'+el: {{U32.is_lt({AF("B")}, {FULL}) == {v}{{}} : Bool}}'
TTB = '+ep: {%s == True{} : Bool}, +tt: T.Le(lagB, Nat.add(topB, N)), +dd: Lo.Did(1n, wB, pB, p0B, tm)' % PW
OUTU = lambda z, h: f'Lo.out_done(O, rsO, rB, u9, (%o2 : Lo.Out(O, rsO, rB, _, u9); vu), {z}, {h})'
POT1 = lambda r='rB': f'(%o2 : Ws.Pot(y, e, {r}, _, g); vp)'
SB = dict(nB='1n+nB', lagB='Nat.sub(lagB, J)', wB='1n', done='1n <> done', u1='0n')
upB = dict(veB='Ws.behind_on(Sa, J, nB, lagB, veB)', vtB=FLAT('B', 'u1'), vhB=COLD('B'), vnB='Ws.count_on(wB, pB, p0B, tm, nB, n0B, dd, vnB)')
OPE = 'On.Bt{Li.P0{}, M.one(), n}'; NW = 'On.Bt{Li.P1{0}, M.one(), 0n}'; WK = 'Nat.is_eq(n, 60n)'
WKT = f'M.wake({WK}, 9n, todo)'
LG = '@lin{{ ' + su('O', 'oO + (0') .replace('oO + (0 + (', 'oO + (0 + (') + ' <= 0 }}'
nmo = ['oS', 'oK', 'oL', 'oD', 'oO', 'ox0', 'ox1', 'ox2', 'ox3']
def sm(l): return l[0] if len(l) == 1 else f'{l[0]} + ({sm(l[1:])})'
LG = '@lin{{ oO + (' + sm([q if q != 'oO' else '0' for q in nmo]) + ') <= ' + sm(nmo) + ' ||| ' + ' ||| '.join(f'o{q} := ' + (f'M.ones({WK})' if q == 'O' else f'Or.slept(Lo.nap({q}))' if q in BELTS else f'Or.slept({q})') for q in SEQ) + ' }}'
INVE = IV(1, O=OPE, rB='0n'); VISE = vis(1, O=OPE); SEO = noX('O', 'rB'); nOr = sel('O', 'rB')
FINB = f"{work(d='Nat.sub(d, 1n)', e='Nat.sub(e, 1n)', pB=OV('B'), tB='1n+k', O=NW, done='1n <> done', todo=WKT)}"
BT_O = args(BT).replace(' O', ' ' + OPE); COA = f"{MXA}, S, K, L, D, n, {XSA}, {LDA}"
HVB = '+hd: T.Le(1n, d), +he: T.Le(1n, e)'
s += f'''# ---- B ----

def idle_B({CD}, +f: Nat, {SD}, inv: {IV1}, {o2B}, {RDB('False')}, +lw: T.Le(lagB, topB)) -> {RES(VIS1)}:
{split()}  (St{{{S_(done='1n <> done', u1='0n')}}}, (Cs.rest_b({ENVA}, {MXA}, {ALLA}, rd),
    {pack(vo=OG(1, 'u1'), vtB='Lo.flat(u1, N, lagB, topB, lw)', vp=f'Ws.pot_rest(y, e, rB, g, {POT1()})', vu=OUTU('rB', 'A.le_succ(rB)'), vdB=NON('B', 'u1'))}))

def step_B({CD}, +f: Nat, {SD}, inv: {IV1}, {o2B}, {RDB('True')}, {ELB('True')}, {TTB}) -> {RES(VIS1)}:
{split()}  (St{{{S_(**SB, pB=ON('B'), rB='A.pred(rB)')}}}, (Cs.on_b({ENVA}, {MXA}, {ALLA}, rd, el),
    {pack(vo=OG(1, 'u1'), **lines('D', 'on'), **upB, vgB='Ck.ghost_on(tm, nB, kB, pB, rB, vgB, el)', vp=f'Ws.pot_on(y, e, rB, g, {POT1()})', vu=OUTU('A.pred(rB)', 'Lo.pred_up(rB)'), vdB=DIDON('B'))}))

# The craft ends: its item goes to the outlet belt, which is empty.
def over_B({CD}, +f: Nat, {SEO}, +n: Nat, inv: {INVE}, {o2B}, {ELB('False')}, {TTB}, {HVB}, ov: Sigma<&2, &2, Nat, k => {{{VISE} == {FINB} : G.Work}}>) -> {RES(VISE)}:
{split()}  (+i, +h) = ov
  (St{{{S_(**SB, d='Nat.sub(d, 1n)', e='Nat.sub(e, 1n)', pB=OV('B'), tB='1n+i', O=NW, todo=WKT, rB='79n', kB='1n+kB', u9=f'Nat.add(u9, M.ones({WK}))')}}}, (h,
    {pack(vo=f"(%Lo.ones_two({WK}) : Co.Ord(f, 1n <> done, {WKT}, u0, 0n, u3, u6, u7, u8, Nat.add(u9, M.ones({WK})), {AW(O='ZZ').replace('Or.awake(Lo.nap(ZZ))', '_')}, {NAPS(O=NW)}, 0n); Co.ord_give({WK}, f, done, todo, {oa()}, 0n, {AW(O=OPE)}, {NAPS(O=OPE)}, Or.slept(n), {NAPS(O=NW)}, vo, o2, {LG}, A.le_refl(Or.slept(n))))",
          **lines('D', 'over'), **upB, vgB='Ck.ghost_over(tm, nB, kB, pB, 0n, vgB, el)',
          vc='@lin{{ 1 + kB <= m0 + (sold + 1) ||| kB <= m0 + (sold + 0) :: vc }}', vk='Ws.cnt_use(kP, kB, y, e, he, vk)', vp=f'Ws.pot_over(y, e, g, {POT1("0n")}, he)',
          vu=f'({{==}}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{{}}, okO, Li.P0{{}}, M.one(), 0n, ({ZI}, (iO, A.le_of_eq(Ta.wait(rsO, {ZI}), 0n, jO))), {{==}}), Lo.full_wait(mO, Nat.add(u9, M.ones({WK})), fO))))', vdB=DIDOV('B'))}))

'''
SAe = lambda o: S_(O=o, todo='1n <> todo', rB='0n'); iv1 = lambda o: IV(1, O=o, rB='0n')
VO = lambda o: RES(vis(1, O=o))
EMPL = 'On.Bt{Li.P0{}, low, n}'
AR = 'o2, el, ep, tt, dd, hd, he'
s += f'''def over_B0({CD}, +f: Nat, {SEO}, +low: U32, +n: Nat, +inv: {iv1(EMPL)}, {o2B}, {RDB('True')}, {ELB('False')}, {TTB}, {HVB}, +lo: {{M.one() == low : U32}}) -> {VO(EMPL)}:
  %lo : {VO('On.Bt{Li.P0{}, _, n}')}
  over_B({CA}, f, {nOr}, n, (%Equal.sym(U32, M.one(), low, lo) : {iv1('On.Bt{Li.P0{}, _, n}')}; inv), {AR}, Cs.over_b({ENVA}, {COA}, rd, el))

''' + get('one_9', f'Lo.seat_most(Tu.Of{{9n}}, done, todo, Or.awake(Lo.nap(O)), u9, 1n, Bp.seat_9({OAL}), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))', 'T.Le(u9, 1n)') + f'''def over_Bo({CD}, +f: Nat, {SEO}, O: On.Bt, +inv: {IV(1, rB='0n')}, {o2B}, {RDB('True')}, {ELB('False')}, {TTB}, {HVB}) -> {RES(VIS1)}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      over_B0({CA}, f, {nOr}, low, n, inv, o2, rd, el, ep, tt, dd, hd, he, Lo.low_one(low, n, Bp.out_of({CTXA}, 1n+f, {SAe(EMPL)}, inv)))
''' + ''.join(f'''    case On.Bt{{{Pk_}, +low, +n}}:
      Empty.absurd({VO('On.Bt{%s, low, n}' % Pn_)}, Lo.jam_no2(rsO, {Pn_}, low, n, u9, mO, okO, {{==}}, one_9({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv), (%o2 : Lo.Out(On.Bt{{{Pn_}, low, n}}, rsO, 0n, _, u9); Bp.out_of({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv))))
''' for k in (1, 2, 3) for Pk_, Pn_ in [('Li.P%d{%s}' % (k, ', '.join('+h%d' % j for j in range(k))), 'Li.P%d{%s}' % (k, ', '.join('h%d' % j for j in range(k))))]) + '\n'
FACB = f'{o2B}, +dd: Lo.Did(1n, wB, pB, p0B, tm)'
s += f'''def over_Br({CD}, +f: Nat, {SD}, +inv: {IV1}, {o2B}, {RDB('True')}, {ELB('False')}, {TTB}, {HVB}, bb: M.Both({{rB == 0n : Nat}}, Be.Left(tm, 79n, {OV('B')}))) -> {RES(VIS1)}:
  (+re, bl) = bb
  over_Bo({CA}, f, {nOr}, O, (%re : {IV(1, rB='_')}; inv), o2, rd, el, ep, tt, dd, hd, he)

def works_B(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {IV1}, {FACB}, +ep: {{{PW} == True{{}} : Bool}}, {RDB('True')}, {HVB}, +el: {{U32.is_lt({AF('B')}, {FULL}) == cl : Bool}}) -> {RES(VIS1)}:
  match cl:
    case True{{}}:
      step_B({CA}, f, {SA}, inv, o2, rd, el, ep, Bp.behind_B({ATI(1)}), dd)
    case False{{}}:
      over_Br({CA}, f, {SA}, inv, o2, rd, el, ep, Bp.behind_B({ATI(1)}), dd, hd, he, Be.beat_over(tm, rB, pB, left_B({ATI(1)}), el))

def choose_B(cp: Bool, cd: Bool, ce: Bool, {CD}, +f: Nat, {SD}, +inv: {IV1}, {FACB}, {', '.join(f'+{h}: {{{t} == {c} : Bool}}' for h, t, c in CONDB)}) -> {RES(VIS1)}:
  match cp cd ce:
    case False{{}} +cd +ce:
      idle_B({CA}, f, {SA}, inv, o2, {rdB(NO, 'cd', 'ce', v=NO)}, (%ep : Lo.Cold(_, lagB, topB); cold_B({ATI(1)})))
    case True{{}} False{{}} +ce:
      idle_B({CA}, f, {SA}, inv, o2, {rdB(Y, NO, 'ce', v=NO)}, {idl('D', 1, 'ed')})
    case True{{}} True{{}} False{{}}:
      idle_B({CA}, f, {SA}, inv, o2, {rdB(Y, Y, NO, v=NO)}, lack_B({CTXA}, {FA}, 1n+f, {S_(todo='1n <> todo')}, inv, A.le_trans(g, gd, 5n, dial_of({ATI(1)}), fg), ee))
    case True{{}} True{{}} True{{}}:
      works_B(U32.is_lt({AF('B')}, {FULL}), {CA}, f, {SA}, inv, o2, dd, ep, {rdB(Y, Y, Y, v=Y)}, ed, ee, {{==}})

def vis_1.go({CD}, +f: Nat, {SD}, +inv: {IV1}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u1 == 1n : Nat}})) -> {RES(VIS1)}:
  (o1, +o2) = own
  choose_B({', '.join(t for _, t, _ in CONDB)}, {CA}, f, {SA}, inv, o2, (%o2 : Lo.Did(_, wB, pB, p0B, tm); did_B({ATI(1)})), {E6(3)})

def vis_1({CD}, +f: Nat, {SD}, +inv: {IV1}) -> {RES(VIS1)}:
  vis_1.go({CA}, f, {SA}, inv, Or.seat_own(1n, done, todo, 0n, u1, Bp.seat_of_1({ATI(1)}), {{==}}))

# ---- The loop ----

''' + get('past_of', f'Bp.ord_past({OAL})', 'Or.Cnt(Tu.Past{15n}, done, todo, 0n)') + get('fuel_of', f'Bp.ord_fuel({OAL})', f'Or.Fuel(todo, {SLO}, f)') + f'''# Whichever block is next.
def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {inv('1n+f', todo='Con{i, todo}')}) -> Res({CTXA}, f, Cs.visit({ENVA}, i, {W})):
  match i:
''' + ''.join(f'''    case {i}n:
      {'' if i < 2 else 'Bp.'}vis_{i}({CA if i in (0, 1, 3, 6, 7, 8, 9) else CTXA}, f, {SA}, inv)
''' for i in range(15)) + f'''    case 15n++j:
      Empty.absurd(Res({CTXA}, f, Cs.visit({ENVA}, 15n+j, {W})), Or.in_range(15n+j, 15n, done, todo, past_of({CTXA}, 1n+f, {S_(todo='Con{15n+j, todo}')}, inv), A.zero_le(j)))

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{{SA}}}:
      todo

# At the end of the loop nothing is left to visit.
def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, M.Both(M.Yes(Lo.empty(todo_of(x))), Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: Res({CTXA}, f, w), k: @+x: St -> @+h: Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {PP}, t, work_st(x)))) -> End({CTXA}, G.run(f, {PP}, t, w)):
  (+x, eh) = rs2
  (+e1, +h) = eh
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
if __name__ == '__main__': write('BlastChainMix', s)
