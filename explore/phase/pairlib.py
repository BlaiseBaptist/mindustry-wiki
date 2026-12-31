# Names shared by the generators of the two-weaver files.
MX = [(n + i, t) for i in '01' for n, t in (('a','Nat'),('s','Nat'),('k','Nat'),('p','U32'),('tn','Nat'))]
BTS = [('L','On.Bt'),('S','On.Bt'),('O','On.Bt')]
NP = [('x','Nat'),('y','Nat')]
LISTS = [('done','+List<Nat>'),('todo','+List<Nat>'),('sold','Nat')]
WST = MX + BTS + NP + LISTS
ENV = [('tm','M.Timing'),('late','Bool'),('ca','+List<Nat>'),('cb','+List<Nat>'),('t','B.Tick')]
P = 'Pa.parts(tm, late, ca, cb)'
def dec(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def arg(l, skip=(), **k): return ', '.join(k.get(n, n) for n, _ in l if n not in skip)
def mx(i, **k): return 'Pa.Mx{%s}' % ', '.join(k.get(n + i, n + i) for n in ('a','s','k','p','tn'))
def work(**k):
    g = lambda n: k.get(n, n)
    return f"Pa.work({k.get('A', mx('0', **k))}, {k.get('B', mx('1', **k))}, {', '.join(g(n) for n in ('L','S','O','x','y','done','todo','sold'))})"
def cells(**k):
    g = lambda n: k.get(n, n)
    return f"Pa.cells({k.get('A', mx('0', **k))}, {k.get('B', mx('1', **k))}, {', '.join(g(n) for n in ('L','S','O','x','y'))})"
def vis(i, **k): return f'visit(tm, late, ca, cb, t, {i}n, {work(**k)})'
# letter, block, item, speed, front, direction
BELTS = [('L',6,0,'On.quick()',3,'South'),('S',7,1,'On.quick()',4,'South'),('O',8,2,'On.slow()',11,'South')]
IMP = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverPair.bend as Pa
import ./WeaverSteps.bend as Se
import ./Timing.bend as T
'''
# ---- The invariant (gen_pairinv.py and what follows) ----
PG = '+List<Ta.Page>'
ST = WST + [(n, 'Nat') for n in 'r0 r1 m lag lagS w0 w1 ua ub ul us uo'.split()]
NUM = [('rsI', PG), ('rsO', PG)] + [(n, 'Nat') for n in 'e N D q qc C1 C2 V top tq E0 E1'.split()] + [('g0','U32'),('g1','U32'),('sum0','Nat'),('lag0','Nat')]
Z = 'Ta.Ix{0n, 0n}'
FACT = [('mI','Nat'),('mO','Nat'),
  ('okI','M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{}))'),('okO','M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, True{}))'),('upO','M.Yes(Ex.rises(rsO, rsO))'),('paI','M.Yes(Pc.pages_pace(rsI, On.quick()))')] + \
  [(f'i{k}',f'M.Yes(Ta.at(rs{k}, {Z}, Li.P0{{}}, M.one()))') for k in 'IO'] + [(f'j{k}',f'{{Ta.wait(rs{k}, {Z}) == 0n : Nat}}') for k in 'IO'] + [
  ('fE0','T.Le(E0, Nat.mul(5n, q))'),('fE1','T.Le(E1, Nat.mul(5n, qc))'),
  ('f5','T.Le(Nat.mul(mI, N), Nat.mul(5n, q))'),('f5C','T.Le(Nat.mul(mI, N), Nat.mul(5n, qc))'),
  ('f4','T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, q), C1))'),('f4C','T.Le(Nat.add(Nat.add(top, Nat.mul(2n, D)), Nat.mul(mI, N)), Nat.add(Nat.mul(66n, qc), C2))'),
  ('f9','T.Le(Nat.add(Nat.mul(663n, D), Nat.add(Nat.mul(8n, q), C1)), top)'),('f9C','T.Le(Nat.add(Nat.mul(33n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(238n, D), C2))), tq)'),('ft','T.Le(Nat.add(tq, Nat.mul(121n, D)), top)'),('fA','T.Le(q, Nat.mul(12n, D))'),
  ('fq','T.Le(Nat.mul(10n, q), Nat.mul(120n, D))'),('fc','T.Le(Nat.mul(4n, qc), Nat.mul(120n, D))'),('fV','T.Le(Nat.mul(120n, D), V)'),('fF','{B.fire_of(t) == Nat.is_eq(e, 0n) : Bool}')]
SD, SA = dec(ST), arg(ST)
def S_(**k): return arg(ST, **k)
CTX, CTXA = dec(ENV + NUM), arg(ENV + NUM)
CD, CA = f'{CTX}, {dec(FACT)}', f'{CTXA}, {arg(FACT)}'
SL = lambda O='O': f'Or.slept(Lo.nap({O}))'
COMP = ['vo','vq','vl','vs','vk','vu','vp','vz','vw','vx','vh','ve','vm','vn','vd']
def inv(f, o=None, pre='', **k): return f'{pre}Inv({CTXA}, {f}, {o or SL(k.get("O", "O"))}, {S_(**k)})'
RES = lambda w, pre='': f'{pre}Res({CTXA}, f, {w})'
def split(ind='  ', plus=(), h='inv', **op):
    s, prev = '', h
    for j, n in enumerate(COMP[:-1]):
        nx = COMP[-1] if j == len(COMP) - 2 else f'r_{j}'
        s += f"{ind}({'+' if n in plus else ''}{n}, {'+' if nx in plus else ''}{nx}) = {prev}\n"; prev = nx
        if n in op: s += f"{ind}({', '.join(op[n])}) = {n}\n"
    return s
def pack(**k):
    s = k.get('vd', 'vd')
    for n in reversed(COMP[:-1]): s = f'({k.get(n, n)}, {s})'
    return s
UN = ['ua','ub','ul','us','uo']
def us(**k): return ', '.join(k.get(n, n) for n in UN)
def aw(**k): return ', '.join(f"Or.awake(Lo.nap({k.get(n, n)}))" for n in 'LSO')
def naps(pre='', **k): return f"{pre}naps({', '.join(k.get(n, n) for n in 'LSOxy')})"
RR = 'Nat.mul(Nat.add(r0, r1), D)'
IN = {'L': ('rsI','q','C1','E0','a','ul','vl','f5','f4','fE0'), 'S': ('rsI','qc','C2','E1','s','us','vs','f5C','f4C','fE1')}
def inb(X, R=RR, lag='lag', a=None, u=None, x=None, pre='Lo.'):
    rs, q, C, E, st, uu = IN[X][:6]
    return f"{pre}In_b({x or X}, {rs}, N, {q}, {C}, {E}, {R}, {lag}, {a or f'Nat.add({st}0, {st}1)'}, {u or uu})"
def linn(X, new, le, fact, pre=''):
    """The naps after X has become new: at most le more."""
    nm = 'LSOxy'
    at = lambda n: f"Or.slept({'Lo.nap(%s)' % n if n in 'LSO' else n})"
    su = lambda k: 'o%s + (o%s + (o%s + (o%s + o%s)))' % tuple('Z' if n == X and k else n for n in nm)
    return su, at
IMP2 = IMP + '''import ./PyraIn.bend as In
import ./WeaverLoop.bend as Lo
import ./WeaverOrder.bend as Or
import ./WeaverPace.bend as Pc
import ./WeaverPairExit.bend as Ex
import ./WeaverPairOrder.bend as Od
import ./WeaverPairSteps.bend as St
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
'''
def VIS(i, **k): return 'St.' + vis(i, **k)

def fresh(i, u, lag='lag', r=None, a=None, L='L', ul='ul'): return f"Pc.Fresh(D, tq, {lag}, {a or f'a{i}'}, {r or f'r{i}'}, Pc.lead_of({L}), {ul}, {u})"
def body(done='done', ua='ua', ub='ub', o='o', za=None, zb=None, pre='', lo='Lo.'):
    u = {'ua': ua, 'ub': ub}; P = pre
    za = za or f'Ex.Calm(m, e, {ua}, k0)'; zb = zb or f'Ex.Calm(m, e, {ub}, k1)'
    parts = [f"Od.Ord(f, {done}, todo, {us(**u)}, {aw()}, {naps(P)}, {o})", f'M.Both({P}Cap(a0, s0), {P}Cap(a1, s1))', inb('L'), inb('S'),
      'M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1))', 'Ex.Out(O, rsO, m, e, uo)', f'Ex.Pend(m, e, k0, k1, r0, r1, {ua}, {ub})', f'M.Both({za}, {zb})',
      f'T.Le(lag, Nat.add(top, Nat.mul(Nat.add({ua}, {ub}), D)))', f'M.Both({fresh(0, ua)}, {fresh(1, ub)})', 'Lo.Cold(Lo.power(late, t), lag, tq)',
      f'{P}Sell(tm, lagS, Nat.add(r0, r1), D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V)', 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))',
      'T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D)))', f'M.Both(Lo.Did({ua}, w0, p0, g0, tm), Lo.Did({ub}, w1, p1, g1, tm))']
    s = '  ' + parts[-1]
    for p in reversed(parts[:-1]): s = f'  M.Both({p},\n  {s.lstrip()})'
    return s
