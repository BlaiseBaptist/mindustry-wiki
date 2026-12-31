# Names shared by the generators of the two-smelter files (after explore/pyratite/pairlib.py of claude/bend2-pyratite).
# The 6x4 print k2-6x4.json. Items by letter: C copper, L lead, I titanium, S silicon; O is the way out of the surge.
import os
HERE = os.path.dirname(os.path.abspath(__file__)); MODEL = HERE + '/../../../model'
LET = 'CLIS'                                   # belts in the order of the items
STK = dict(C='c', L='a', I='d', S='s')         # a smelter's stock of it
NEED = dict(C=3, L=4, I=2, S=3); ITEM = dict(C=0, L=1, I=2, S=3)
FIRST = dict(C='0', L='0', I='0', S='1')       # the smelter that gets it first
BLK = dict(C=8, L=9, I=7, S=10, O=11); FRONT = dict(C=3, L=4, I=3, S=2, O=16); ROT = dict(C='North', L='South', I='West', S='North', O='North')
BACK = dict(C=12, L=13, I=14, S=15); BARE = dict(C='x', L='y', I='z', S='j'); BROT = dict(C='North', L='South', I='West', S='North')
SINK = 16; U = {'A': 'ua', 'B': 'ub', 'C': 'uc', 'L': 'ul', 'I': 'ui', 'S': 'us', 'O': 'uo'}
MF = [('c','Nat'),('a','Nat'),('d','Nat'),('s','Nat'),('k','Nat'),('p','U32'),('tn','Nat')]
MX = [(n + i, t) for i in '01' for n, t in MF]
BTS = [(b,'On.Bt') for b in LET + 'O']
NP = [(n,'Nat') for n in 'xyzj']
NAPN = LET + 'O' + 'xyzj'
LISTS = [('done','+List<Nat>'),('todo','+List<Nat>'),('sold','Nat')]
WST = MX + BTS + NP + LISTS
ENV = [('tm','M.Timing'),('late','Bool'),('ca','+List<Nat>'),('cb','+List<Nat>'),('t','B.Tick')]
P = 'Pa.parts(tm, late, ca, cb)'
def dec(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def arg(l, skip=(), **k): return ', '.join(k.get(n, n) for n, _ in l if n not in skip)
def each(f, sep=', ', l=LET): return sep.join(f(X) for X in l)
def tup(xs, op=''):
    s = xs[-1]
    for x in reversed(xs[:-1]): s = f'{op}({x}, {s})'
    return s
def mx(i, **k): return 'Pa.Mx{%s}' % ', '.join(k.get(n + i, n + i) for n, _ in MF)
def stock(i, **k): return '[' + ', '.join(k.get(n + i, n + i) for n in 'cadsk') + ']'
WN = list(NAPN) + ['done', 'todo', 'sold']
def work(**k): return f"Pa.work({k.get('A', mx('0', **k))}, {k.get('B', mx('1', **k))}, {', '.join(k.get(n, n) for n in WN)})"
def cells(**k): return f"Pa.cells({k.get('A', mx('0', **k))}, {k.get('B', mx('1', **k))}, {', '.join(k.get(n, n) for n in NAPN)})"
def vis(i, **k): return f'visit(tm, late, ca, cb, t, {i}n, {work(**k)})'
def speed(X): return 'On.slow()' if X == 'O' else 'Pa.quick()'
BELTS = [(X, BLK[X], ITEM.get(X, 4), speed(X), FRONT[X], ROT[X]) for X in LET + 'O']
MOD = dict(A='Arith', B='Blocks', Game='Game', G='GenBlocks', L='GenLaw', Rs='GenRecipes', M='Machine', T='Timing', R='Rate', S='AnySupply', Lu='Luck', P='Ports', U='GenUp', I='Invariant',
  Li='PyraLine', Ta='PyraTable', Su='PyraSums', In='PyraIn', Tu='PyraTurns', Cr='PyraCredit', Or='PyraOrder', Ou='PyraOut', Ga='PyraGate', Sl='PyraSlow', Tl='PyraLast',
  Be='SurgeBeat', On='SurgeOne', Se='SurgeSteps', Sf='SurgeSoft', Io='SurgeInv', Sx='SurgeExit', Co='SurgeCook', Ov='SurgeOver', Lp='SurgeLoop', Fe='SurgeFeed', Fi='SurgeFill', Tk='SurgeTick', Wh='SurgeWhole', Ne='SurgeNext', Ru='SurgeRuns', Cl='SurgeClose',
  Pa='SurgePair', Pt='SurgePairTake', St='SurgePairSteps', Od='SurgePairOrder', Ex='SurgePairExit', Iv='SurgePairInv', Du='SurgePairDump', La='SurgePairLaws', Ot='SurgePairOut')
import re
def imports(text, own=(), extra=None):
    """The import lines a text needs, by the prefixes it uses."""
    d = dict(MOD); d.update(extra or {})
    body = '\n'.join(l for l in text.split('\n') if not l.startswith('#'))
    if '@lin{{' in body: body += ' T.x A.x'
    use = [m for m in d if m not in own and re.search(rf'(?<![\w.]){m}\.[a-zA-Z_]', body)]
    return 'import Base\n' + ''.join(f'import {"" if d[m].startswith("..") else "./"}{d[m]}.bend as {m}\n' for m in sorted(use, key=lambda m: d[m]))
# Where the small facts of pyratite's PyraLoop.bend are in the surge files.
_where = {}
for m, f in (('Io', 'SurgeInv'), ('Sx', 'SurgeExit'), ('Co', 'SurgeCook'), ('Ov', 'SurgeOver'), ('Lp', 'SurgeLoop')):
    for n in re.findall(r'^(?:def|law|type) ([\w.]+)', open(f'{MODEL}/{f}.bend').read(), flags=re.M): _where.setdefault(n, m)
for n in ('In_b', 'slid_b', 'works_b', 'idle_b'): _where[n] = 'Iv'      # with the constant C, in SurgePairInv.bend
def lo(s): return re.sub(r'(?<![\w.])Lo\.([\w]+)', lambda m: f'{_where[m.group(1)]}.{m.group(1)}', s)
def write(name, head, text, own=(), extra=None, tmpl=True):
    text = lo(text)
    for m in own: text = re.sub(rf'(?<![\w.]){m}\.(?=[a-zA-Z_])', '', text)
    open(f'{HERE}/src_bend/{name}.bend' if tmpl else f'{MODEL}/{name}.bend', 'w').write(imports(text, own, extra) + '\n' + head.strip('\n') + '\n\n' + text.lstrip('\n').rstrip() + '\n')

# ---- The invariant (gen_pairinv.py and what follows) ----
PG = '+List<Ta.Page>'
ST = WST + [(n, 'Nat') for n in 'r0 r1 m lag lagS w0 w1 ua ub uc ul ui us uo'.split()]
NUM = [('rsI', PG), ('rsO', PG)] + [(n, 'Nat') for n in ['e', 'N', 'D'] + ['q' + X for X in LET] + ['C' + X for X in LET] + ['V', 'top'] + ['E' + X for X in LET]] + [('g0','U32'),('g1','U32'),('sum0','Nat'),('lag0','Nat')]
Z = 'Ta.Ix{0n, 0n}'
FACT = [('mI','Nat'),('mO','Nat'),
  ('okI','M.Yes(Ta.pages_fine(rsI, rsI, Pa.quick(), mI, True{}))'),('okO','M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{}))'),('upO','M.Yes(Ex.rises(rsO, rsO))')] + \
  [(f'i{k}',f'M.Yes(Ta.at(rs{k}, {Z}, Li.P0{{}}, M.one()))') for k in 'IO'] + [(f'j{k}',f'{{Ta.wait(rs{k}, {Z}) == 0n : Nat}}') for k in 'IO'] + \
  [(f'fE{X}',f'T.Le(E{X}, Nat.mul(5n, q{X}))') for X in LET] + [(f'f5{X}',f'T.Le(Nat.mul(mI, N), Nat.mul(5n, q{X}))') for X in LET] + \
  [(f'f4{X}',f'T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(46n, q{X}), C{X}))') for X in LET] + \
  [(f'f9{X}',f'T.Le(Nat.add(Nat.mul({NEED[X] + 19}n, q{X}), Nat.add(Nat.mul(8n, q{X}), Nat.add(Nat.mul(148n, D), C{X}))), top)') for X in LET] + \
  [(f'fq{X}',f'T.Le(Nat.mul({NEED[X]}n, q{X}), Nat.mul(75n, D))') for X in LET] + [('fV','T.Le(Nat.mul(75n, D), V)'),('fF','{B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}')]
SD, SA = dec(ST), arg(ST)
def S_(**k): return arg(ST, **k)
CTX, CTXA = dec(ENV + NUM), arg(ENV + NUM)
CD, CA = f'{CTX}, {dec(FACT)}', f'{CTXA}, {arg(FACT)}'
SL = lambda O='O': f'Or.slept(Lo.nap({O}))'
COMP = ['vo','vq','vc','vl','vi','vs','vk','vu','vp','vz','vw','vh','ve','vm','vn','vd']
def inv(f, o=None, pre='Iv.', **k): return f'{pre}Inv({CTXA}, {f}, {o or SL(k.get("O", "O"))}, {S_(**k)})'
RES = lambda w, pre='Iv.': f'{pre}Res({CTXA}, f, {w})'
def split(ind='  ', plus=(), h='inv', **op):
    s, prev = '', h
    for i, n in enumerate(COMP[:-1]):
        nx = COMP[-1] if i == len(COMP) - 2 else f'r_{i}'
        s += f"{ind}({'+' if n in plus else ''}{n}, {'+' if nx in plus else ''}{nx}) = {prev}\n"; prev = nx
        if n in op: s += f"{ind}({', '.join(op[n])}) = {n}\n"
    return s
def pack(**k):
    s = k.get('vd', 'vd')
    for n in reversed(COMP[:-1]): s = f'({k.get(n, n)}, {s})'
    return s
UN = ['ua','ub','uc','ul','ui','us','uo']
def us(**k): return ', '.join(k.get(n, n) for n in UN)
def awl(**k): return [f"Or.awake(Lo.nap({k.get(n, n)}))" for n in LET + 'O']
def aw(**k): return ', '.join(awl(**k))
def naps(pre='Iv.', **k): return f"{pre}naps({', '.join(k.get(n, n) for n in NAPN)})"
RR = 'Nat.mul(Nat.add(r0, r1), D)'
def SS(X, r0=None, r1=None): return f"Nat.add({r0 or STK[X] + '0'}, {r1 or STK[X] + '1'})"
IN = {X: ('rsI', 'q' + X, 'C' + X, 'E' + X, STK[X], U[X], 'v' + X.lower(), 'f5' + X, 'f4' + X, 'fE' + X) for X in LET}
def inb(X, R=RR, lag='lag', a=None, u=None, x=None):
    rs, q, C, E, st, uu = IN[X][:6]
    return f"Lo.In_b({x or X}, {rs}, N, {q}, {C}, {E}, {R}, {lag}, {a or SS(X)}, {u or uu})"
def VIS(i, **k): return 'St.' + vis(i, **k)
def cap(i, pre='Iv.', **k): return f"{pre}Cap({', '.join(k.get(STK[X] + i, STK[X] + i) for X in LET)})"
def lin(goal, *hy, **at): return '@lin{{ ' + ' ||| '.join([goal] + [f'{h} :: {p}' for h, p in hy] + [f'{k} := {v}' for k, v in at.items()]) + ' }}'
def body(done='done', ua='ua', ub='ub', o='o', za=None, zb=None):
    u = {'ua': ua, 'ub': ub}
    za = za or f'Ex.Calm(m, e, {ua}, k0)'; zb = zb or f'Ex.Calm(m, e, {ub}, k1)'
    parts = [f"Od.Ord(f, {done}, todo, {us(**u)}, {aw()}, {naps()}, {o})", f"M.Both({cap('0')}, {cap('1')})"] + [inb(X) for X in LET] + [
      'M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1))', 'Ex.Out(O, rsO, m, e, uo)', f'Ex.Pend(m, e, k0, k1, r0, r1, {ua}, {ub})', f'M.Both({za}, {zb})',
      f'T.Le(lag, Nat.add(top, Nat.mul(Nat.add({ua}, {ub}), D)))', 'Lo.Cold(Lo.power(late, t), lag, top)',
      'Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V)', 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))',
      'T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D)))', f'M.Both(Lo.Did({ua}, w0, p0, g0, tm), Lo.Did({ub}, w1, p1, g1, tm))']
    s = '  ' + parts[-1]
    for p in reversed(parts[:-1]): s = f'  M.Both({p},\n  {s.lstrip()})'
    return s
def fillrun(*names):
    import subprocess
    subprocess.run(['python3', f'{HERE}/fill.py', *names], check=True)
