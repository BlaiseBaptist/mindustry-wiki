# Writes model/ChainGlassLoop.bend: the invariant of a tick's update loop of the 4x2 and that every visit keeps it.
# After explore/blast/chain/gen_loop.py of claude/bend2-blast a4dbc9a1. J: the work of a step (D there; D is a belt here).
from names import *
PG = '+List<Ta.Page>'
STL = MP + MB + [(b, 'On.Bt') for b in BELTS] + [(x, 'Nat') for x in BARE] + [('done', '+List<Nat>'), ('todo', '+List<Nat>'), ('sold', 'Nat')] + \
  [(n, 'Nat') for n in ('sP rP sB rB cB vB kB lagP lagB g wP nP vP u0 u1 ' + ' '.join(f'u{IDX[X]}' for X in BELTS)).split()]
ENV = [('tm', 'M.Timing'), ('late', 'Bool'), ('np', '+List<Nat>'), ('nb', '+List<Nat>'), ('t', 'B.Tick')]
NUM = [('rsK', PG), ('rsO', PG)] + [(n, 'Nat') for n in 'N J qk topP topB idB EL ED Sa m0 n0P gd'.split()] + [('p0P', 'U32')]
ZI = 'Ta.Ix{0n, 0n}'
# supply belts: count, table, most wait, speed, worth, constant, credit, maker
LN = {'L': ('q', 'rsK', 'mK', 'On.quick()', 'qk', '0n', 'EL', 'P'), 'D': ('a', 'rsK', 'mK', 'On.quick()', 'qk', '0n', 'ED', 'B')}
RR = {'L': 'Nat.mul(rP, J)', 'D': '0n'}; MAXR = {'L': f'Nat.mul({TP - 1}n, J)', 'D': '0n'}      # what the maker still works on, and the most of it
IDT = {'P': 'topP', 'B': 'idB'}        # a maker that stands still is at most so far behind
NEED = {'L': 1, 'D': 1}
FACT = [('mK', 'Nat'), ('mO', 'Nat')] + \
  [(f'ok{k}', f'M.Yes(Ta.pages_fine(rs{k}, rs{k}, On.{sp}(), m{k}, {j}{{}}))') for k, sp, j in (('K', 'quick', 'True'), ('O', 'slow', 'False'))] + \
  [(f'i{k}', f'M.Yes(Ta.at(rs{k}, {ZI}, Li.P0{{}}, M.one()))') for k in 'KO'] + [(f'j{k}', f'{{Ta.wait(rs{k}, {ZI}) == 0n : Nat}}') for k in 'KO'] + [('nO', 'M.Yes(Ot.nigh_all(rsO))')] + \
  [('fD', 'T.Le(N, J)')] + [(f'fE{X}', f'T.Le(E{X}, Nat.mul(5n, {LN[X][4]}))') for X in FEEDS] + \
  [(f'f5{X}', f'T.Le(Nat.mul({LN[X][2]}, N), Nat.mul(5n, {LN[X][4]}))') for X in FEEDS] + \
  [(f'f4{X}', f'T.Le(Nat.add(top{LN[X][7]}, Nat.add(N, Nat.mul({LN[X][2]}, N))), Nat.add(Nat.mul(16n, {LN[X][4]}), {LN[X][5]}))') for X in FEEDS] + \
  [(f'f9{X}', f'T.Le(Nat.add(Nat.mul({NEED[X]-1}n, {LN[X][4]}), Nat.add(Nat.mul(8n, {LN[X][4]}), Nat.add({MAXR[X]}, {LN[X][5]}))), {IDT[LN[X][7]]})') for X in FEEDS] + \
  [('fq', f'T.Le(qk, Nat.mul({TP}n, J))')] + \
  [('fF', f'T.Le(Nat.add(topB, N), Nat.add(topP, Nat.mul({10*TP}n, J)))'), ('fL', f'T.Le(Nat.add(topP, Nat.add(N, Nat.mul({TP}n, J))), idB)'), ('fT', f'T.Le(Nat.add(idB, Nat.mul({TB}n, J)), topB)'), ('fO', f'T.Le(mO, {LB}n)'), ('fg', 'T.Le(gd, 5n)')]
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
US = [(f'u{i}', i) for i in [0, 1] + [IDX[X] for X in BELTS]]; UN_ = [u for u, _ in US]; VS = [f'v{IDX[X]}' for X in BELTS]; OX = IDX['O']; UO = f'u{OX}'; NK = len(US)
SEQ = list(BELTS) + BARE
def oa(**k): return ', '.join(k.get(n, n) for n in UN_)
def AW(**k): return ', '.join(f'Or.awake(Lo.nap({k.get(X, X)}))' for X in BELTS)
def NAPS(**k): return f"naps({', '.join(k.get(n, n) for n in SEQ)})"
SLO = 'Or.slept(Lo.nap(O))'
def IN(X, h=None, u=None, x=None, lag=None):
    c, rs, m, sp, q, C, E, mk = LN[X]
    return f'Lo.In_b({x or X}, {rs}, N, {q}, {C}, {E}, {RR[X]}, {lag or "lag" + mk}, {h or c}, {u or "u%d" % IDX[X]})'
COMP = [('vo', f'Co.Ord(f, done, todo, {oa()}, {AW()}, {NAPS()}, {SLO})')] + [(f'v{X}', IN(X)) for X in FEEDS] + \
  [('vcP', f'Be.Timed(tm, {KP}, 1n, sP, pP)'), ('vrP', f'{{rP == Nat.sub({TP - 1}n, sP) : Nat}}'), ('vcB', f'Be.Timed(tm, {KB}, 0n, sB, pB)'), ('vrB', f'{{rB == Nat.sub({LB - 1}n, sB) : Nat}}'), ('vmB', f'{{cB == Nat.sub({TB}n, sB) : Nat}}'),
   ('veP', 'Ws.Behind(Sa, J, nP, lagP)'), ('veB', 'Ws.Behind(Sa, J, vB, lagB)'), ('vss', '{nP == Nat.add(sP, vP) : Nat}'),
   ('vtP', 'T.Le(lagP, Nat.add(topP, Nat.mul(u0, N)))'), ('vtB', 'T.Le(Nat.add(lagB, Nat.mul(cB, J)), Nat.add(topB, Nat.mul(u1, N)))'),
   ('vhP', 'Lo.Cold(Lo.power(late, t), lagP, topP)'), ('vhB', 'Lo.Cold(Lo.power(late, t), lagB, idB)'),
   ('vc', 'T.Le(kB, Nat.add(m0, Nat.add(sold, Lo.held(O))))'), ('vk', 'Ti.Row(tm, vB, vP, Nat.add(y, e))'), ('vq', 'T.Le(vB, Nat.mul(kB, Ti.most(tm)))'), ('vp', 'Wp.Pot(y, e, rB, u1, g)'), ('vu', f'Ot.Out(O, rsO, rB, u1, {UO})'),
   ('vnP', '{nP == Nat.add(wP, n0P) : Nat}'), ('vdP', f'Ti.Did(u0, wP, pP, p0P, tm, {KP})')]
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
s = ''
s += f'''def naps({', '.join(f'{X}: On.Bt' for X in BELTS)}, {', '.join(f'{x}: Nat' for x in BARE)}) -> Nat:
  {su()}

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
HN = [f'h{i}' for _, i in US] + ['hp', 'hr', 'hf']; TOPN = 2 + len(BELTS) + len(BARE) + len(ENDS)
UV = ', '.join(f'+{n}: Nat' for n in UN_ + VS); UVA = ', '.join(UN_ + VS)
def nest(l): return l[0] if len(l) == 1 else f'({l[0]}, {nest(l[1:])})'
s += f'''def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {UV}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Co.Ord(f, done, todo, {UVA}, s, o), +g1: T.Le(s2, s), +g2: T.Le(o2, o)) ->
    Co.Ord(f, done, todo, {UVA}, s2, o2):
{splitc('  ', 'h', HN)}  {nest(HN[:-2] + ['@lin{{ d + (e + s2) <= %d ||| d + (e + s) <= %d :: hr ||| s2 <= s :: g1 ||| d := Tu.tally(done, Tu.Each{}) ||| e := Tu.tally(todo, Tu.Each{}) }}' % (TOPN, TOPN), '@lin{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: g2 ||| e := Tu.tally(todo, Tu.Each{}) }}'])}

'''
BTA, XSA, LDA = args(BT), args(XS), args(LISTS)
ALLA = f'{BTA}, {XSA}, {LDA}'
# ---- blocks that do nothing ----
for i in STILL:
    s += f'''def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
{split()}  (St{{{S_(done=f'{i}n <> done')}}}, (Cs.still_{i}({ENVA}, {MXA}, {ALLA}),
    {pack(vo=f'Co.ord_go({i}n, f, done, todo, {oa()}, {oa()}, {AW()}, {NAPS()}, {SLO}, vo, {E6(NK + 1)})')}))

'''
for X, i in BACK.items():
    T_ = f'Ps.tire({X})'
    ln = lambda goal, hy: '@lin{{ ' + goal + ' ||| ' + hy + ' ||| ' + atoms() + f' ||| nw := Or.slept({T_}) }}}}'
    s += f'''def vis_{i}.at(cc: Bool, {CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +hg: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(vis(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (Cs.sleep_{X}({ENVA}, {MXA}, {ALLA}, hg),
        {pack(vo=f"Co.ord_nap({i}n, f, done, todo, {oa()}, {oa()}, {AW()}, {AW()}, {NAPS()}, {SLO}, {NAPS(**{X: T_})}, {SLO}, vo, {E6(NK + 3 + len(BELTS))}, " + ln(su(X, 'nw') + ' <= 1 + (' + su() + ')', f'nw <= 1 :: Lo.slept_most(Nat.is_eq({T_}, 60n))') + f', A.le_succ({SLO}))')}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (Cs.idle_{X}({ENVA}, {MXA}, {ALLA}, hg),
        {pack(vo=f"ord_less(f, {i}n <> done, todo, {oa()}, {AW()}, {NAPS()}, {SLO}, {NAPS(**{X: T_})}, {SLO}, Co.ord_go({i}n, f, done, todo, {oa()}, {oa()}, {AW()}, {NAPS()}, {SLO}, vo, {E6(NK + 1)}), " + ln(su(X, 'nw') + ' <= ' + su(), f'nw <= 0 :: Lo.ones_of(Nat.is_eq({T_}, 60n), False{{}}, hg, 0n, {{==}})') + f', A.le_refl({SLO}))')}))

def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''
# ---- what the order says ----
ORDD = f'+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {UV}, +s: Nat, +o: Nat, h: Co.Ord(f, done, todo, {UVA}, s, o)'
s += '# ---- What the order says ----\n\n'
for (u, i), v in zip(US, ['1n', '1n'] + VS):
    s += f'def seat_{i}({ORDD}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{splitc("  ", "h", HN)}  h{i}\n\n'
s += f'def ord_past({ORDD}) -> Or.Cnt(Tu.Past{{{NBL}n}}, done, todo, 0n):\n{splitc("  ", "h", HN[:NK + 1] + ["rest"])}  (g1, g2) = hp\n  g1\n\ndef ord_fuel({ORDD}) -> Or.Fuel(todo, o, f):\n{splitc("  ", "h", HN)}  hf\n\n'
OAL = f'f, done, todo, {oa()}, {AW()}, {NAPS()}, {SLO}, vo'
for i, w in ((0, 'topP'), (1, 'topB')):
    s += get(f'seat_of_{i}', f'seat_{i}({OAL})', f'Or.Seat(Tu.Of{{{i}n}}, done, todo, Or.awake(0n), u{i})')
one = lambda i: f'Lo.seat_most(Tu.Of{{{i}n}}, done, todo, 1n, u{i}, 1n, seat_{i}({OAL}), {{==}})'
s += get('one_1', one(1), 'T.Le(u1, 1n)')
s += get('behind_P', f'Lo.late_most(u0, N, lagP, topP, vtP, {one(0)})', 'T.Le(lagP, Nat.add(topP, N))')
s += '''def less_far(+l: Nat, +x: Nat, +top: Nat, +u: Nat, +N: Nat, +h: T.Le(Nat.add(l, x), Nat.add(top, Nat.mul(u, N))), +u1: T.Le(u, 1n)) -> T.Le(l, Nat.add(top, N)):
  +m = {A.mul_le_mul_r(u, 1n, N, u1) : T.Le(Nat.mul(u, N), Nat.mul(1n, N))}
  @lin{{ l <= top + N ||| l + x <= top + z :: h ||| z <= N + 0 :: m ||| z := Nat.mul(u, N) }}

'''
s += get('behind_B', f'less_far(lagB, Nat.mul(cB, J), topB, u1, N, vtB, {one(1)})', 'T.Le(lagB, Nat.add(topB, N))')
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
    ''' + (f'''Lo.dry_le({rs}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, {c_}, {u}, low, n, in_of_{i}({CTXA}, 1n+f, {OPA}, inv)))''' if X != 'O' else f'out_of({CTXA}, 1n+f, {OPA}, inv))') + '\n\n'
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
def visit(i, X):
    return f'''def vis_{i}({CD}, +f: Nat, {SD.replace('+' + X + ': On.Bt', X + ': On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
s += "# ---- The supply's belts ----\n\n"
for X in FEEDS:
    i, it, fr, rot, st = BLOCK[X]; c_, rs, m, sp, q, C, E, mk = LN[X]; u = f'u{i}'; cm = f'v{X}'; fE = f'fE{X}'; tk = rs[-1]
    nums = f'{rs}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, {st}'
    s += f'# ---- Block {i} ----\n\n' + dry(X, i, f'In.in_nap({nums}, 0n, low, n, 1n+n, {fE}, (%o2 : In.In({nums}, _, Li.P0{{}}, low, n); {cm}), i{tk}, j{tk}, le)', cm, '+l2: T.Le(n, 60n)', '',
        get(f'in_of_{i}', cm, IN(X)))
    OPEN = 'On.Bt{b, low, n}'; NEW = 'Lo.bt(v)'; OPA = S_(**{X: OPEN, 'todo': f'{i}n <> todo'})
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN})
    LNE = f'On.lane({i}n, {fr}n, Game.{rot}{{}})'; W0 = work(**{X: OPEN})
    roll = f'G.roll(Li.load({it}n, b), n, {sp}, M.one(), {PP}, t, {LNE}, {W0})'
    INT = lambda uu: f'In.In({nums}, {uu}, b, low, n)'
    m2 = ', '.join('st2' if k == st else k for k in ('q', 'a'))
    OF = f'Li.offer({it}n, {PP}, t, {LNE}, {W0})'; of = f'Pl.offer_{X}'
    ofa = f"{of}(ROOM, {MXA}, {', '.join(OPEN if k == X else k for k in BELTS)}, {XSA}, late, Be.gain(tm, {KP}), Be.full(tm, {KP}), Be.gain(tm, {KB}), Be.full(tm, {KB}), B.permute(np, Cs.sides_p()), B.permute(nb, Cs.sides_b()), t, {LDA}, e2)"
    ins = f'{rs}, {sp}, {m}, ok{tk}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, {st}, 0n, b, low, n'
    base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
    nostay = f'Li.roll_stay(b, {it}n, n, {sp}, {PP}, t, {LNE}, {W0}, so, HH)'
    s += f'''def wet_{i}.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +v: Li.Slid, +st2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {work(**{X: OPEN, st: 'st2'})}}} : G.Moved}},
  +i2: In.In_s(v, {rs}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, st2, 0n)) -> {RES(vv)}:
{split()}  (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', st: 'st2'})}}}, (Cs.rolls_{X}({ENVA}, {MXA}, {oth(X)}, {XSA}, {LDA}, b, low, n, v, {m2}, sold, h),
    {pack(**{'vo': seq(i, X, OPEN, NEW, 'Lo.slid_nap(v)'), cm: f'Lo.slid_b(v, {rs}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, st2, 0n, i2)'})}))

def wet_{i}.at(c1: Bool, c2: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +e2: {{Nat.is_lt({st}, 10n) == c2 : Bool}}, +tt: T.Le(lag{mk}, Nat.add(top{mk}, N))) -> {RES(vv)}:
  match c1 c2:
    case False{{}} c2:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay.replace('HH', f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})')},
        In.in_on({ins}, {fE}, ii, e1))
    case True{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay.replace('HH', f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa.replace("ROOM", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        In.in_held({ins}, ii, so, Lo.not_ten({st}, 10n, e2), top{mk}, tt, f5{X}, f4{X}))
    case True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), 1n+{st}, Li.roll_pass(b, {it}n, n, {sp}, {PP}, t, {LNE}, {W0}, {work(**{X: OPEN, st: '1n+' + st})}, so, Lo.two_of({rs}, {sp}, {m}, True{{}}, ok{tk}, N, {q}, {C}, {E}, {RR[X]}, lag{mk}, {st}, 1n, b, low, n, ii), e1, {ofa.replace('ROOM', 'True{}')}),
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
s += dry('O', OX, '({==}, le)', 'vu', '+le: M.Both({low == M.one() : U32}, T.Le(n, 60n))', '  (l1, +l2) = le\n', get('out_of', 'vu', f'Ot.Out(O, rsO, rB, u1, {UO})'))
NEW = 'Lo.bt(v)'; sp = 'On.slow()'
LNE = f"On.lane({OX}n, {BLOCK['O'][2]}n, Game.{BLOCK['O'][3]}{{}})"; GO = f'{GOAL}n'
SO = lambda so, x: f'T.Le(kB, Nat.add(m0, Nat.add({so}, {x})))'
OWN = f'+o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{UO} == 1n : Nat}}'
def out_(b): return f'On.Bt{{{b}, low, n}}'
def at_(o):      # the state, the invariant and the goal when the outlet belt is o
    return S_(O=o, todo=f'{OX}n <> todo'), inv('1n+f', O=o, todo=f'{OX}n <> todo'), RES(vis(OX, O=o))
def roll_(b, n='n', o=None): return f'G.roll(Li.load({GO}, {b}), {n}, {sp}, M.one(), {PP}, t, {LNE}, {work(O=o or out_(b))})'
OPEN = out_('b'); SA3, INV, vv = at_(OPEN)
P1 = 'Li.P1{h0}'; O1 = out_(P1); SA1, INV1, V1 = at_(O1); W1 = work(O=O1); OF = f'Li.offer({GO}, {PP}, t, {LNE}, {W1})'
D1 = f'{CD}, +f: Nat, {noX("O")}, +h0: U32, +low: U32, +n: Nat, +inv: {INV1}'; A1 = f'{CA}, f, {sel("O")}, h0, low, n, inv'; END1 = f'wet_{OX}.end({CA}, f, {sel("O")}, {P1}, low, n, inv, o1, o2'
SIG = f'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, {P1}, low, v), T.Le(Nat.add(v, u1), Nat.add(1n+rB, {UO})))>'
KA = f'rsO, {sp}, mO, False{{}}, okO, {P1}, low, v, k'
s += f"""def wet_{OX}.end({CD}, +f: Nat, {noX('O')}, {BLN}, inv: {INV}, {OWN}, +v: Li.Slid, +sold2: Nat, +h: {{{roll_('b')} == G.Moved{{Li.cell_of({GO}, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Ot.Out({NEW}, rsO, rB, u1, 0n), +sc: {SO('sold2', f'Lo.held({NEW})')}) -> {RES(vis(OX, O=OPEN))}:
{split()}  (St{{{S_(**{'O': NEW, 'done': f'{OX}n <> done', UO: '0n', 'sold': 'sold2'})}}}, (Cs.rolls_O({ENVA}, {MXA}, {oth('O')}, {XSA}, {LDA}, b, low, n, v, q, a, sold2, h),
    {pack(vo=seq(OX, 'O', OPEN, NEW, 'Lo.slid_nap(v)'), vu='ou', vc='sc')}))

def wet_{OX}.at(c1: Bool, {D1}, {OWN}, +e1: {{Li.at_end({P1}, {sp}) == c1 : Bool}}, +v: Nat, +k: Ta.K(rsO, {P1}, low, v), +hv: T.Le(Nat.add(v, u1), Nat.add(1n+rB, 1n))) -> {V1}:
  match c1:
    case False{{}}:
      {END1}, Li.stay({P1}, {sp}), sold, Li.roll_stay({P1}, {GO}, n, {sp}, {PP}, t, {LNE}, {W1}, {{==}}, (%Equal.sym(Bool, Li.at_end({P1}, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})),
        Lo.out_slid(Li.stay({P1}, {sp}), rsO, 1n+rB, u1, 0n, Nat.sub(v, 1n), Ta.k_on({KA}, e1), In.clear_stay({P1}, {sp}), Lo.one_less(v, u1, 1n+rB, Ta.k_shut({KA}, Lo.waits({P1}, low, {{==}})), hv)),
        sold_of({CTXA}, 1n+f, {SA1}, inv))
    case True{{}}:
      {END1}, Li.pass({P1}, {sp}), 1n+sold, Li.roll_pass({P1}, {GO}, n, {sp}, {PP}, t, {LNE}, {W1}, {work(O=O1, sold='1n+sold')}, {{==}}, Ta.k_two({KA}), e1, {{==}}),
        Lo.out_slid(Li.pass({P1}, {sp}), rsO, 1n+rB, u1, 0n, Nat.sub(v, 1n), Ta.k_pass({KA}, e1), In.clear_pass({P1}, {sp}), Lo.one_less(v, u1, 1n+rB, Ta.k_shut({KA}, Lo.waits({P1}, low, {{==}})), hv)),
        @lin{{{{ kB <= m0 + (1 + sold + 0) ||| kB <= m0 + (sold + 1) :: sold_of({CTXA}, 1n+f, {SA1}, inv) }}}})

def wet_{OX}.go2({D1}, {OWN}, sg: {SIG}) -> {V1}:
  (+v, kg) = sg
  (k, hv) = kg
  wet_{OX}.at(Li.at_end({P1}, {sp}), {A1}, o1, o2, {{==}}, v, k, (%o2 : T.Le(Nat.add(v, u1), Nat.add(1n+rB, _)); hv))

def wet_{OX}.go({D1}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{UO} == 1n : Nat}}), op: M.Both({{n == 0n : Nat}}, {SIG})) -> {V1}:
  (o1, o2) = own
  (z0, sg) = op
  wet_{OX}.go2({A1}, o1, o2, sg)

def wet_{OX}({D1}) -> {V1}:
  wet_{OX}.go({A1}, Or.seat_own({OX}n, done, todo, n, {UO}, seat_of_{OX}({CTXA}, 1n+f, {SA1}, inv), {{==}}), out_of({CTXA}, 1n+f, {SA1}, inv))

"""
P2 = f'Li.P2{{{HALF}, 0}}'; PR = f'On.Bt{{{P2}, {HALF}, 0n}}'; SA2, INV2, V2 = at_(PR); O2 = out_('Li.P2{h0, h1}'); SA4, INV4, V4 = at_(O2)
OPP = lambda o: f'M.Both({{{o} == Ot.pair() : On.Bt}}, M.Both({{{UO} == 1n : Nat}}, M.Both({{u1 == 0n : Nat}}, T.Le(28n, rB))))'
O3 = out_('Li.P3{h0, h1, h2}'); SA5, INV5, V5 = at_(O3)
s += f"""# It holds two: the first leaves.
def pair_{OX}({CD}, +f: Nat, {noX('O')}, +inv: {INV2}, +o2: {{{UO} == 1n : Nat}}, +o3: {{u1 == 0n : Nat}}, +o4: T.Le(28n, rB)) -> {V2}:
  wet_{OX}.end({CA}, f, {sel('O')}, {P2}, {HALF}, 0n, inv, {{==}}, o2, Li.pass({P2}, {sp}), 1n+sold,
    Li.roll_pass({P2}, {GO}, 0n, {sp}, {PP}, t, {LNE}, {work(O=PR)}, {work(O=PR, sold='1n+sold')}, {{==}}, {{==}}, {{==}}, {{==}}),
    (%Equal.sym(Nat, u1, 0n, o3) : Ot.Out(Lo.bt(Li.pass({P2}, {sp})), rsO, rB, _, 0n); Ot.pair_goes(rsO, mO, okO, iO, jO, rB, A.le_trans(mO, {LB}n, 1n+rB, fO, @lin{{{{ {LB} <= 1 + rB ||| 28 <= rB :: o4 }}}}))),
    @lin{{{{ kB <= m0 + (1 + sold + 1) ||| kB <= m0 + (sold + 2) :: sold_of({CTXA}, 1n+f, {SA2}, inv) }}}})

def pair_{OX}.go({CD}, +f: Nat, {noX('O')}, +h0: U32, +h1: U32, +low: U32, +n: Nat, +inv: {INV4}, op: {OPP(O2)}) -> {V4}:
  (+eq, r1) = op
  (o2, r2) = r1
  (o3, o4) = r2
  %Equal.sym(On.Bt, {O2}, {PR}, eq) : {at_('_')[2]}
  pair_{OX}({CA}, f, {sel('O')}, (%eq : {at_('_')[1]}; inv), o2, o3, o4)

def vis_{OX}({CD}, +f: Nat, {SD.replace('+O: On.Bt', 'O: On.Bt')}, +inv: {inv('1n+f', todo=f'{OX}n <> todo')}) -> {RES(vis(OX))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{OX}({CA}, f, {sel('O')}, low, n, inv)
    case On.Bt{{Li.P1{{+h0}}, +low, +n}}:
      wet_{OX}({CA}, f, {sel('O')}, h0, low, n, inv)
    case On.Bt{{Li.P2{{+h0, +h1}}, +low, +n}}:
      pair_{OX}.go({CA}, f, {sel('O')}, h0, h1, low, n, inv, out_of({CTXA}, 1n+f, {SA4}, inv))
    case On.Bt{{Li.P3{{+h0, +h1, +h2}}, +low, +n}}:
      Empty.absurd({V5}, out_of({CTXA}, 1n+f, {SA5}, inv))
"""
if __name__ == '__main__': write(F_ + 'Loop', """The invariant of the update loop of the 4x2 of ChainGlassPlant.bend, and that every visit keeps it, whatever the
neighbour orders (np, nb) and the timing (tm). Written by explore/chains2/gen/gen_loop.py.

N: the work asked in a tick. J: the work of a step of P, qk: of an item. Sa: all the work asked so far.
sP, sB: the steps of the craft that P and B are at, rP, rB: at least so many are left, cB: at most so many.
nP: the steps that P has made, vP: those up to its last item, vB: those up to the item of B's last craft.
kB: B's crafts. lagP, lagB: how far P is behind with its steps, and B with P's steps for the items that it used.
g: see ChainGlassPot.bend. wP: P's steps in this tick. m0: metaglass sold before it. u0 to u7: visits to come.""", s, 'Bp')
