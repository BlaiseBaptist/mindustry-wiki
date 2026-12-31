# Writes model/BlastChainLoop.bend: the invariant of a tick's update loop of the 4x3 and that every visit keeps it.
# After explore/blast/gen_loop.py; J: the work of a step (D there; D is a belt here).
from names import *
PG = '+List<Ta.Page>'
STL = MP + MB + [(b, 'On.Bt') for b in BELTS] + [(x, 'Nat') for x in BARE] + [('done', '+List<Nat>'), ('todo', '+List<Nat>'), ('sold', 'Nat')] + \
  [(n, 'Nat') for n in 'rP rB nP nB kP kB lagP lagB g wP wB u0 u1 u3 u6 u7 u8 u9'.split()]
ENV = [('tm', 'M.Timing'), ('late', 'Bool'), ('np', '+List<Nat>'), ('nb', '+List<Nat>'), ('t', 'B.Tick')]
NUM = [('rsS', PG), ('rsK', PG), ('rsO', PG)] + [(n, 'Nat') for n in 'N J qh qk CC topP topB ES EK EL ED Sa m0 n0P n0B gd'.split()] + [('p0P', 'U32'), ('p0B', 'U32')]
ZI = 'Ta.Ix{0n, 0n}'
# supply belts: count, table, most wait, speed, worth, constant, credit, maker
LN = {'S': ('s', 'rsS', 'mS', 'On.slow()', 'qh', 'CC', 'ES', 'P'), 'K': ('c', 'rsK', 'mK', 'On.quick()', 'qk', '0n', 'EK', 'P'),
      'L': ('a', 'rsK', 'mK', 'On.quick()', 'qh', 'CC', 'EL', 'P'), 'D': ('d', 'rsK', 'mK', 'On.quick()', 'qk', '0n', 'ED', 'B')}
NEED = {'S': 2, 'K': 1, 'L': 2, 'D': 1}
FACT = [('mS', 'Nat'), ('mK', 'Nat'), ('mO', 'Nat')] + \
  [(f'ok{k}', f'M.Yes(Ta.pages_fine(rs{k}, rs{k}, On.{sp}(), m{k}, {j}{{}}))') for k, sp, j in (('S', 'slow', 'True'), ('K', 'quick', 'True'), ('O', 'slow', 'False'))] + \
  [(f'i{k}', f'M.Yes(Ta.at(rs{k}, {ZI}, Li.P0{{}}, M.one()))') for k in 'SKO'] + [(f'j{k}', f'{{Ta.wait(rs{k}, {ZI}) == 0n : Nat}}') for k in 'SKO'] + \
  [('fD', 'T.Le(N, J)')] + [(f'fE{X}', f'T.Le(E{X}, Nat.mul(5n, {LN[X][4]}))') for X in 'SKLD'] + \
  [(f'f5{X}', f'T.Le(Nat.mul({LN[X][2]}, N), Nat.mul(5n, {LN[X][4]}))') for X in 'SKLD'] + \
  [(f'f4{X}', f'T.Le(Nat.add(top{LN[X][7]}, Nat.add(N, Nat.mul({LN[X][2]}, N))), Nat.add(Nat.mul(16n, {LN[X][4]}), {LN[X][5]}))') for X in 'SKLD'] + \
  [(f'f9{X}', f'T.Le(Nat.add(Nat.mul({NEED[X]-1}n, {LN[X][4]}), Nat.add(Nat.mul(8n, {LN[X][4]}), Nat.add(Nat.mul(79n, J), {LN[X][5]}))), top{LN[X][7]})') for X in 'SKLD'] + \
  [(f'fq{X}', f'T.Le(Nat.mul({NEED[X]}n, {LN[X][4]}), Nat.mul(80n, J))') for X in 'SKLD'] + \
  [('fF', 'T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul(721n, J)))'), ('fL', 'T.Le(Nat.add(topP, Nat.add(N, Nat.mul(81n, J))), topB)'), ('fO', 'T.Le(mO, 79n)'), ('fg', 'T.Le(gd, 5n)')]
def dc(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def ar(l, **k): return ', '.join(k.get(n, n) for n, _ in l)
SD, SA = dc(STL), ar(STL)
def S_(**k):
    assert all(q in dict(STL) for q in k), k
    return ar(STL, **k)
CTX, CTXA = dc(ENV + NUM), ar(ENV + NUM); FA = ar(FACT); CD = f'{CTX}, {dc(FACT)}'; CA = f'{CTXA}, {FA}'; ENVA = ar(ENV); MXA = args(MIX)
def inv(f, **k): return f'Inv({CTXA}, {f}, {S_(**k)})'
def core(f, **k): return f'Core({CTXA}, {f}, {S_(**k)})'
RES = lambda w, f='f': f'Res({CTXA}, {f}, {w})'
def vis(i, **k): return f'Cs.visit({ENVA}, {i}n, {work(**k)})'
PP = 'Cs.parts(tm, late, np, nb)'
US = [('u0', 0), ('u1', 1), ('u3', 3), ('u6', 6), ('u7', 7), ('u8', 8), ('u9', 9)]; UN_ = [u for u, _ in US]; VS = ['v3', 'v6', 'v7', 'v8', 'v9']
IDX = {X: BLOCK[X][0] for X in BELTS}
SEQ = list(BELTS) + BARE
def oa(**k): return ', '.join(k.get(n, n) for n in UN_)
def AW(**k): return ', '.join(f'Or.awake(Lo.nap({k.get(X, X)}))' for X in BELTS)
def NAPS(**k): return f"naps({', '.join(k.get(n, n) for n in SEQ)})"
SLO = 'Or.slept(Lo.nap(O))'
def IN(X, h=None, u=None, x=None, lag=None):
    c, rs, m, sp, q, C, E, mk = LN[X]
    return f'Lo.In_b({x or X}, {rs}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), {lag or "lag" + mk}, {h or c}, {u or "u%d" % IDX[X]})'
COMP = [('vo', f'Co.Ord(f, done, todo, {oa()}, {AW()}, {NAPS()}, {SLO})')] + [(f'v{X}', IN(X)) for X in 'SKLD'] + \
  [('vgP', 'Ck.Ghost(tm, nP, kP, pP, rP)'), ('vgB', 'Ck.Ghost(tm, nB, kB, pB, rB)'), ('veP', 'Ws.Behind(Sa, J, nP, lagP)'), ('veB', 'Ws.Behind(Sa, J, nB, lagB)'),
   ('vtP', 'T.Le(lagP, Nat.add(topP, Nat.mul(u0, N)))'), ('vtB', 'T.Le(lagB, Nat.add(topB, Nat.mul(u1, N)))'),
   ('vhP', 'Lo.Cold(Lo.power(late, t), lagP, topP)'), ('vhB', 'Lo.Cold(Lo.power(late, t), lagB, topB)'),
   ('vc', 'T.Le(kB, Nat.add(m0, Nat.add(sold, Lo.held(O))))'), ('vk', 'Ws.Cnt(kP, kB, y, e)'), ('vp', 'Ws.Pot(y, e, rB, u1, g)'), ('vu', 'Lo.Out(O, rsO, rB, u1, u9)'),
   ('vnP', '{nP == Nat.add(wP, n0P) : Nat}'), ('vnB', '{nB == Nat.add(wB, n0B) : Nat}'), ('vdP', 'Lo.Did(u0, wP, pP, p0P, tm)'), ('vdB', 'Lo.Did(u1, wB, pB, p0B, tm)')]
CN = [n for n, _ in COMP]
DIAL = 'Ws.Dial(B.fire_of(t), u0, gd, g)'
def both(l): return l[0] if len(l) == 1 else f'M.Both({l[0]}, {both(l[1:])})'
def splitc(ind='  ', prev='cor', ns=CN):
    s = ''
    for j, n in enumerate(ns[:-1]):
        nx = ns[-1] if j == len(ns) - 2 else f'z{j}'
        s += f'{ind}({n}, {nx}) = {prev}\n'; prev = nx
    return s
def split(ind='  '): return f'{ind}(cor, vg) = inv\n' + splitc(ind)
def packc(**k):
    assert all(q in CN for q in k), k
    s = k.get(CN[-1], CN[-1])
    for n in reversed(CN[:-1]): s = f'({k.get(n, n)}, {s})'
    return s
def pack(vg='vg', **k): return f'({packc(**k)}, {vg})'
def get(name, comp, ty): return f"def {name}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> {ty}:\n{split()}  {comp}\n\n"
def su(X=None, new='Z'):
    l = [new if n == X else 'o' + n for n in SEQ]; e = l[-1]
    for q in reversed(l[:-1]): e = f'{q} + ({e})'
    return e
def atoms(**k): return ' ||| '.join(f"o{n} := Or.slept({'Lo.nap(%s)' % k.get(n, n) if n in BELTS else n})" for n in SEQ)
E6 = lambda n: ', '.join(['{==}'] * n)
s = '''import Base
import ./Arith.bend as A
import ./BlastChainClock.bend as Ck
import ./BlastChainOrder.bend as Co
import ./BlastChainPlant.bend as Pl
import ./BlastChainSteps.bend as Cs
import ./BlastChainStore.bend as Ws
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraOut.bend as Ou
import ./PyraSteps.bend as Ps
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

'''
s += f'''# The invariant of the update loop of the 4x3 of BlastChainPlant.bend, and that every visit
# keeps it, whatever the neighbour orders (np, nb) and the timing (tm).
# Written by explore/blast/chain/gen_loop.py.
#
# N: the work asked in a tick. J: the work of a step. Sa: all the work asked so far, for each mixer.
# nP, nB: the steps that P and B have made, kP, kB: their crafts, rP, rB: steps left of the craft.
# lagP, lagB: how far they are behind; at most topP and topB. g: see BlastChainStore.bend. wP, wB: the
# steps in this tick. m0: blast compound sold before it. u0 to u9: visits to come of the blocks 0 to 9.

def naps({', '.join(f'{X}: On.Bt' for X in BELTS)}, {', '.join(f'{x}: Nat' for x in BARE)}) -> Nat:
  {su().replace('oS', 'Or.slept(Lo.nap(S))').replace('oK', 'Or.slept(Lo.nap(K))').replace('oL', 'Or.slept(Lo.nap(L))').replace('oD', 'Or.slept(Lo.nap(D))').replace('oO', 'Or.slept(Lo.nap(O))')}

'''
nn = su()
def nadd(l): return l[0] if len(l) == 1 else f'Nat.add({l[0]}, {nadd(l[1:])})'
s = s[:s.rindex('  ' )] if False else s
i = s.rindex('-> Nat:\n'); s = s[:i] + '-> Nat:\n  ' + nadd([f'Or.slept(Lo.nap({n}))' if n in BELTS else f'Or.slept({n})' for n in SEQ]) + '\n\n'
s += f'''def Core({CTX}, +f: Nat, {SD}) -> Data:
  {both([c for _, c in COMP])}

def Inv({CTX}, +f: Nat, {SD}) -> Data:
  M.Both({core('f')}, {DIAL})

type St is Data:
  St{{{', '.join(f'{n}: {t}' for n, t in STL)}}}

def work_st(x: St) -> G.Work:
  match x:
    case St{{{SA}}}:
      {work()}

def Inv_st({CTX}, +f: Nat, x: St) -> Data:
  match x:
    case St{{{', '.join('+'+n for n, _ in STL)}}}:
      {inv('f')}

# After a visit there is a state in short form again.
def Res({CTX}, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, Inv_st({CTXA}, f, x))>

'''
HN = ['h0', 'h1', 'h3', 'h6', 'h7', 'h8', 'h9', 'hp', 'hr', 'hf']
UV = ', '.join(f'+{n}: Nat' for n in UN_ + VS); UVA = ', '.join(UN_ + VS)
def nest(l): return l[0] if len(l) == 1 else f'({l[0]}, {nest(l[1:])})'
s += f'''def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {UV}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Co.Ord(f, done, todo, {UVA}, s, o), +g1: T.Le(s2, s), +g2: T.Le(o2, o)) ->
    Co.Ord(f, done, todo, {UVA}, s2, o2):
{splitc('  ', 'h', HN)}  {nest(HN[:-2] + ['@lin{{ d + (e + s2) <= 12 ||| d + (e + s) <= 12 :: hr ||| s2 <= s :: g1 ||| d := Tu.tally(done, Tu.Each{}) ||| e := Tu.tally(todo, Tu.Each{}) }}', '@lin{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: g2 ||| e := Tu.tally(todo, Tu.Each{}) }}'])}

'''
BTA, XSA, LDA = args(BT), args(XS), args(LISTS)
ALLA = f'{BTA}, {XSA}, {LDA}'
# ---- blocks that do nothing ----
for i in (2, 4, 5, 14):
    s += f'''def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
{split()}  (St{{{S_(done=f'{i}n <> done')}}}, (Cs.still_{i}({ENVA}, {MXA}, {ALLA}),
    {pack(vo=f'Co.ord_go({i}n, f, done, todo, {oa()}, {oa()}, {AW()}, {NAPS()}, {SLO}, vo, {E6(8)})')}))

'''
for X, i in BACK.items():
    T_ = f'Ps.tire({X})'
    ln = lambda goal, hy: '@lin{{ ' + goal + ' ||| ' + hy + ' ||| ' + atoms() + f' ||| nw := Or.slept({T_}) }}}}'
    s += f'''def vis_{i}.at(cc: Bool, {CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +hg: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(vis(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (Cs.sleep_{X}({ENVA}, {MXA}, {ALLA}, hg),
        {pack(vo=f"Co.ord_nap({i}n, f, done, todo, {oa()}, {oa()}, {AW()}, {AW()}, {NAPS()}, {SLO}, {NAPS(**{X: T_})}, {SLO}, vo, {E6(15)}, " + ln(su(X, 'nw') + ' <= 1 + (' + su() + ')', f'nw <= 1 :: Lo.slept_most(Nat.is_eq({T_}, 60n))') + f', A.le_succ({SLO}))')}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (Cs.idle_{X}({ENVA}, {MXA}, {ALLA}, hg),
        {pack(vo=f"ord_less(f, {i}n <> done, todo, {oa()}, {AW()}, {NAPS()}, {SLO}, {NAPS(**{X: T_})}, {SLO}, Co.ord_go({i}n, f, done, todo, {oa()}, {oa()}, {AW()}, {NAPS()}, {SLO}, vo, {E6(8)}), " + ln(su(X, 'nw') + ' <= ' + su(), f'nw <= 0 :: Lo.ones_of(Nat.is_eq({T_}, 60n), False{{}}, hg, 0n, {{==}})') + f', A.le_refl({SLO}))')}))

def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''
# ---- what the order says ----
ORDD = f'+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {UV}, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, {UVA}, s, o)'
s += '# ---- What the order says ----\n\n'
for (u, i), v in zip(US, ['1n', '1n'] + VS):
    s += f'def seat_{i}({ORDD}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{splitc("  ", "h", HN)}  h{i}\n\n'
s += f'def ord_past({ORDD}) -> Or.Cnt(Tu.Past{{15n}}, done, todo, 0n):\n{splitc("  ", "h", HN[:8] + ["rest"])}  (g1, g2) = hp\n  g1\n\ndef ord_fuel({ORDD}) -> Or.Fuel(todo, o, f):\n{splitc("  ", "h", HN)}  hf\n\n'
OAL = f'f, done, todo, {oa()}, {AW()}, {NAPS()}, {SLO}, vo'
for i, w in ((0, 'topP'), (1, 'topB')):
    s += get(f'seat_of_{i}', f'seat_{i}({OAL})', f'Or.Seat(Tu.Of{{{i}n}}, done, todo, Or.awake(0n), u{i})')
one = lambda i: f'Lo.seat_most(Tu.Of{{{i}n}}, done, todo, 1n, u{i}, 1n, seat_{i}({OAL}), {{==}})'
s += get('one_1', one(1), 'T.Le(u1, 1n)')
for m, i in (('P', 0), ('B', 1)):
    s += get(f'behind_{m}', f'Lo.late_most(u{i}, N, lag{m}, top{m}, vt{m}, {one(i)})', f'T.Le(lag{m}, Nat.add(top{m}, N))')
def linnaps(X, new, le, fact, OPEN):
    return '@lin{{ ' + su(X, 'oZ') + ' <= ' + ('1 + (' + su() + ')' if le else su()) + f' ||| oZ <= {le} :: {fact} ||| {atoms(**{X: OPEN})} ||| oZ := Or.slept(Lo.nap({new})) }}}}'
sel = lambda *X: ar([z for z in STL if z[0] not in X])
noX = lambda *X: dc(STL, X)
def seq(i, X, OPEN, NEW, NF):
    """The order after a visit that leaves belt X (block i) awake; NF: NEW doesn't sleep."""
    u = f'u{i}'; awX = f'Or.awake(Lo.nap({OPEN}))'; oX = X == 'O'
    gs = ', '.join('o2' if n == u else '{==}' for n in UN_)
    o_, o2_ = (SLO, SLO) if not oX else (f'Or.slept(Lo.nap({OPEN}))', f'Or.slept(Lo.nap({NEW}))')
    last = f'A.le_refl({SLO})' if not oX else f'A.le_trans({o2_}, 0n, {o_}, Lo.ones_of(Nat.is_eq(Lo.nap({NEW}), 60n), False{{}}, {NF}, 0n, {{==}}), A.zero_le({o_}))'
    U2 = oa(**{u: '0n'})
    return f"(%Lo.awake_as(n, Lo.nap({NEW}), False{{}}, o1, {NF}) : Co.Ord(f, {i}n <> done, todo, {U2}, {AW(**{X: OPEN}).replace(awX, '_')}, {NAPS(**{X: NEW})}, {o2_}); ord_less(f, {i}n <> done, todo, {U2}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, {NAPS(**{X: NEW})}, {o2_}, Co.ord_go({i}n, f, done, todo, {oa()}, {U2}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, vo, {gs}, {{==}}), {linnaps(X, NEW, 0, f'Lo.ones_of(Nat.is_eq(Lo.nap({NEW}), 60n), False{{}}, {NF}, 0n, {{==}})', OPEN)}, {last}))"
oth = lambda X: ', '.join(k for k in BELTS if k != X)
def dry(X, i, inn, cm, leT, le, own):
    u = f'u{i}'; OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN})
    gs = ', '.join('o2' if n == u else '{==}' for n in UN_)
    es = '{==}, {==}, ' + ', '.join('Lo.awake_off(n, 1n+n, o1, hg)' if n == X else '{==}' for n in BELTS)
    oo, on = (SLO, SLO) if X != 'O' else ('Or.slept(n)', 'Or.slept(1n+n)')
    last = f'A.le_succ({SLO})' if X != 'O' else 'A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), Lo.slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n)))'
    OPA = f"{S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}"
    if X != 'O': c_, rs, m, sp, q, C, E, mk = LN[X]
    st = f'{ENVA}, {MXA}, {oth(X)}, {XSA}, {LDA}, low, n, A.lt_of_succ_le(n, 60n, le), hg'
    return f'''def dry_{i}.at(cc: Bool, {CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, +hg: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'todo': 'M.swap(todo)', u: '0n'})}}}, (Cs.sleep_{X}({st}),
        {pack(**{'vo': f"Co.ord_nap({i}n, f, done, todo, {oa()}, {oa(**{u: '0n'})}, {AW(**{X: OPEN})}, {AW(**{X: NEW})}, {NAPS(**{X: OPEN})}, {oo}, {NAPS(**{X: NEW})}, {on}, vo, {gs}, {{==}}, {es}, {linnaps(X, NEW, 1, 'Lo.slept_most(Nat.is_eq(1n+n, 60n))', OPEN)}, {last})", cm: inn})}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n'})}}}, (Cs.idle_{X}({st}),
        {pack(**{'vo': seq(i, X, OPEN, NEW, 'hg'), cm: inn})}))

def dry_{i}.go({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), {leT}) -> {RES(vv)}:
  (+o1, +o2) = own
{le}  dry_{i}.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sel(X)}, low, n, inv, {{==}}, o1, o2, Lo.below(n, 60n, l2, o1))

''' + get(f'seat_of_{i}', f'seat_{i}({OAL})', f'Or.Seat(Tu.Of{{{i}n}}, done, todo, Or.awake(Lo.nap({X})), {u})') + own + f'''def dry_{i}({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_{i}.go({CA}, f, {sel(X)}, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {OPA}, inv), {{==}}),
    ''' + (f'''Lo.dry_le({rs}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, {c_}, {u}, low, n, in_of_{i}({CTXA}, 1n+f, {OPA}, inv)))''' if X != 'O' else f'out_of({CTXA}, 1n+f, {OPA}, inv))') + '\n\n'
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
def visit(i, X):
    return f'''def vis_{i}({CD}, +f: Nat, {SD.replace('+' + X + ': On.Bt', X + ': On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
s += f'''# ---- The supply's belts ----

def offer_K(room: Bool, {MIX}, +S: On.Bt, +K: On.Bt, L: On.Bt, +D: On.Bt, +O: On.Bt, {XS}, +late: Bool, +gain: U32, +full: U32, +nearP: +List<B.Way>, +nearB: +List<B.Way>, +t: B.Tick, {LISTS}, +ee: {{Nat.is_lt(c, 10n) == room : Bool}}) ->
    {{Li.offer(2n, Pl.parts(late, gain, full, nearP, nearB), t, On.lane(6n, 2n, Game.East{{}}), {work()}) == On.gave(room, {work(c='1n+c')}) : Maybe<&2, G.Work>}}:
  match L:
    case On.Bt{{+lb, +ll, +ln}}:
      Pl.offer_K(room, {MXA}, S, K, lb, ll, ln, D, O, {XSA}, late, gain, full, nearP, nearB, t, {LDA}, ee)

'''
for X in 'SKLD':
    i, it, fr, rot, st = BLOCK[X]; c_, rs, m, sp, q, C, E, mk = LN[X]; u = f'u{i}'; cm = f'v{X}'; fE = f'fE{X}'; tk = rs[-1]
    nums = f'{rs}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, {st}'
    s += f'# ---- Block {i} ----\n\n' + dry(X, i, f'In.in_nap({nums}, 0n, low, n, 1n+n, {fE}, (%o2 : In.In({nums}, _, Li.P0{{}}, low, n); {cm}), i{tk}, j{tk}, le)', cm, '+l2: T.Le(n, 60n)', '',
        get(f'in_of_{i}', cm, IN(X)))
    OPEN = 'On.Bt{b, low, n}'; NEW = 'Ps.bt(v)'; OPA = S_(**{X: OPEN, 'todo': f'{i}n <> todo'})
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN})
    LNE = f'On.lane({i}n, {fr}n, Game.{rot}{{}})'; W0 = work(**{X: OPEN})
    roll = f'G.roll(Li.load({it}n, b), n, {sp}, M.one(), {PP}, t, {LNE}, {W0})'
    INT = lambda uu: f'In.In({nums}, {uu}, b, low, n)'
    m2 = ', '.join('st2' if k == st else k for k in ('a', 's', 'c', 'd'))
    OF = f'Li.offer({it}n, {PP}, t, {LNE}, {W0})'; of = 'offer_K' if X == 'K' else f'Pl.offer_{X}'
    ofa = f"{of}(ROOM, {MXA}, {', '.join(OPEN if k == X else k for k in BELTS)}, {XSA}, late, Be.gain(tm), Be.full(tm), B.permute(np, Cs.sides_p()), B.permute(nb, Cs.sides_b()), t, {LDA}, e2)"
    ins = f'{rs}, {sp}, {m}, ok{tk}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, {st}, 0n, b, low, n'
    base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
    nostay = f'Li.roll_stay(b, {it}n, n, {sp}, {PP}, t, {LNE}, {W0}, so, HH)'
    s += f'''def wet_{i}.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +v: Li.Slid, +st2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {work(**{X: OPEN, st: 'st2'})}}} : G.Moved}},
  +i2: In.In_s(v, {rs}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, st2, 0n)) -> {RES(vv)}:
{split()}  (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', st: 'st2'})}}}, (Cs.rolls_{X}({ENVA}, {MXA}, {oth(X)}, {XSA}, {LDA}, b, low, n, v, {m2}, sold, h),
    {pack(**{'vo': seq(i, X, OPEN, NEW, 'Lo.slid_nap(v)'), cm: f'Lo.slid_b(v, {rs}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, st2, 0n, i2)'})}))

def wet_{i}.at(c1: Bool, c2: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +e2: {{Nat.is_lt({st}, 10n) == c2 : Bool}}, +tt: T.Le(lag{mk}, Nat.add(top{mk}, N))) -> {RES(vv)}:
  match c1 c2:
    case False{{}} c2:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay.replace('HH', f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})')},
        In.in_on({ins}, {fE}, ii, e1))
    case True{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay.replace('HH', f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa.replace("ROOM", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        In.in_held({ins}, ii, so, Lo.not_ten({st}, 10n, e2), top{mk}, tt, f5{X}, f4{X}))
    case True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), 1n+{st}, Li.roll_pass(b, {it}n, n, {sp}, {PP}, t, {LNE}, {W0}, {work(**{X: OPEN, st: '1n+' + st})}, so, Lo.two_of({rs}, {sp}, {m}, True{{}}, ok{tk}, N, {q}, {C}, {E}, Nat.mul(r{mk}, J), lag{mk}, {st}, 1n, b, low, n, ii), e1, {ofa.replace('ROOM', 'True{}')}),
        In.in_pass({ins}, {fE}, ii, so, e1))

def wet_{i}.go({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +so: M.Yes(Li.some(b)), +ii: {INT(u)}) -> {RES(vv)}:
  (+o1, +o2) = own
  wet_{i}.at(Li.at_end(b, {sp}), Nat.is_lt({st}, 10n), {base}, so, (%o2 : {INT('_')}; ii), {{==}}, {{==}}, behind_{mk}({CTXA}, 1n+f, {OPA}, inv))

def wet_{i}({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_{i}.go({CA}, f, {sel(X)}, b, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {OPA}, inv), {{==}}), so, in_of_{i}({CTXA}, 1n+f, {OPA}, inv))

''' + visit(i, X)
# ---- The outlet belt ----
s += '# ---- The outlet belt ----\n\n' + get('sold_of', 'vc', COMP[CN.index('vc')][1])
s += dry('O', 9, '({==}, le)', 'vu', '+le: M.Both({low == M.one() : U32}, T.Le(n, 60n))', '  (l1, +l2) = le\n', get('out_of', 'vu', 'Lo.Out(O, rsO, rB, u1, u9)'))
OPEN = 'On.Bt{b, low, n}'; NEW = 'Ps.bt(v)'; SA3 = S_(O=OPEN, todo='9n <> todo'); INV = inv('1n+f', O=OPEN, todo='9n <> todo'); vv = vis(9, O=OPEN)
LNE = 'On.lane(9n, 14n, Game.East{})'; W0 = work(O=OPEN); sp = 'On.slow()'
roll = f'G.roll(Li.load(4n, b), n, {sp}, M.one(), {PP}, t, {LNE}, {W0})'; OF = f'Li.offer(4n, {PP}, t, {LNE}, {W0})'
base = f'{CA}, f, {sel("O")}, b, low, n, inv, o1, o2'
SIG = 'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, b, low, v), T.Le(Nat.add(v, u1), Nat.add(rB, u9)))>'
KA = f'rsO, {sp}, mO, False{{}}, okO, b, low, v, k'
SO = lambda so, x: f'T.Le(kB, Nat.add(m0, Nat.add({so}, {x})))'
s += f'''def wet_9.end({CD}, +f: Nat, {noX('O')}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u9 == 1n : Nat}}, +v: Li.Slid, +sold2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of(4n, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Lo.Out({NEW}, rsO, rB, u1, 0n), +sc: {SO('sold2', f'Lo.held({NEW})')}) -> {RES(vv)}:
{split()}  (St{{{S_(O=NEW, done='9n <> done', u9='0n', sold='sold2')}}}, (Cs.rolls_O({ENVA}, {MXA}, S, K, L, D, {XSA}, {LDA}, b, low, n, v, a, s, c, d, sold2, h),
    {pack(vo=seq(9, 'O', OPEN, NEW, 'Lo.slid_nap(v)'), vu='ou', vc='sc')}))

def wet_9.at(c1: Bool, {CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u9 == 1n : Nat}}, +so: M.Yes(Li.some(b)), +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +v: Nat, +k: Ta.K(rsO, b, low, v), +hv: T.Le(Nat.add(v, u1), Nat.add(rB, 1n))) -> {RES(vv)}:
  match c1:
    case False{{}}:
      wet_9.end({base}, Li.stay(b, {sp}), sold, Li.roll_stay(b, 4n, n, {sp}, {PP}, t, {LNE}, {W0}, so, (%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})),
        Lo.out_slid(Li.stay(b, {sp}), rsO, rB, u1, 0n, Nat.sub(v, 1n), Ta.k_on({KA}, e1), In.clear_stay(b, {sp}), Lo.one_less(v, u1, rB, Ta.k_shut({KA}, Lo.waits(b, low, so)), hv)),
        (%Lo.held_left(Li.stay(b, {sp})) : {SO('sold', '_')}; %In.stay_left(b, {sp}) : {SO('sold', '_')}; sold_of({CTXA}, 1n+f, {SA3}, inv)))
    case True{{}}:
      +ho = {{(%In.full_count(b, so) : {SO('sold', '_')}; sold_of({CTXA}, 1n+f, {SA3}, inv)) : {SO('sold', '1n+A.pred(Li.count(b))')}}}
      wet_9.end({base}, Li.pass(b, {sp}), 1n+sold, Li.roll_pass(b, 4n, n, {sp}, {PP}, t, {LNE}, {W0}, {work(O=OPEN, sold='1n+sold')}, so, Ta.k_two({KA}), e1, {{==}}),
        Lo.out_slid(Li.pass(b, {sp}), rsO, rB, u1, 0n, Nat.sub(v, 1n), Ta.k_pass({KA}, e1), In.clear_pass(b, {sp}), Lo.one_less(v, u1, rB, Ta.k_shut({KA}, Lo.waits(b, low, so)), hv)),
        (%Lo.held_left(Li.pass(b, {sp})) : {SO('1n+sold', '_')}; %In.pass_left(b, {sp}) : {SO('1n+sold', '_')}; @lin{{{{ kB <= m0 + (1 + sold + x) ||| kB <= m0 + (sold + (1 + x)) :: ho ||| x := A.pred(Li.count(b)) }}}}))

def wet_9.go2({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u9 == 1n : Nat}}, +so: M.Yes(Li.some(b)), sg: {SIG}) -> {RES(vv)}:
  (+v, kg) = sg
  (+k, +hv) = kg
  wet_9.at(Li.at_end(b, {sp}), {base}, so, {{==}}, v, k, (%o2 : T.Le(Nat.add(v, u1), Nat.add(rB, _)); hv))

def wet_9.go({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{u9 == 1n : Nat}}), +so: M.Yes(Li.some(b)), op: M.Both({{n == 0n : Nat}}, {SIG})) -> {RES(vv)}:
  (+o1, +o2) = own
  (z0, sg) = op
  wet_9.go2({base}, so, sg)

def wet_9({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_9.go({CA}, f, {sel('O')}, b, low, n, inv, Or.seat_own(9n, done, todo, n, u9, seat_of_9({CTXA}, 1n+f, {SA3}, inv), {{==}}), so,
    Lo.out_open(b, low, n, rsO, rB, u1, u9, so, out_of({CTXA}, 1n+f, {SA3}, inv)))

''' + visit(9, 'O')
if __name__ == '__main__': write('BlastChainLoop', s)
