# The invariant's names for the generators of the loop and the tick.
from lib import *
PG = '+List<Ta.Page>'; J5 = (1, 2, 3, 4, 5)
ST = [(a, 'Nat') for a in AS] + [('p', 'U32'), ('tn', 'Nat')] + [(b, 'On.Bt') for b in BS + ['O']] + [(x, 'Nat') for x in XS] + \
     [('done', '+List<Nat>'), ('todo', '+List<Nat>')] + [(n, 'Nat') for n in ['sold', 'r', 'lag', 'lagS', 'wk', 'u0', 'u1', 'u2', 'u3', 'u4', 'u5']]
ENVL = [('tm', 'M.Timing'), ('late', 'Bool'), ('codes', '+List<Nat>'), ('t', 'B.Tick')]
NUML = [('rs', PG), ('rsO', PG)] + [(n, 'Nat') for n in ['N', 'D'] + L('q') + ['V', 'top'] + L('E')] + [('p0', 'U32'), ('sum0', 'Nat'), ('lag0', 'Nat')]
Z0 = 'Ta.Ix{0n, 0n}'
OKS = [('mI', 'Nat'), ('mO', 'Nat'), ('ok', 'M.Yes(Ta.pages_fine(rs, rs, On.slow(), mI, True{}))'), ('okO', 'M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{}))')] + \
      [(f'i{k}', f'M.Yes(Ta.at(rs{e}, {Z0}, Li.P0{{}}, M.one()))') for k, e in (('I', ''), ('O', 'O'))] + [(f'j{k}', f'{{Ta.wait(rs{e}, {Z0}) == 0n : Nat}}') for k, e in (('I', ''), ('O', 'O'))]
FES = [(f'fE{i}', f'T.Le(E{i}, Nat.mul(5n, q{i}))') for i in I]
NUMF = [('fD', 'T.Le(N, D)')] + [(f'f5{i}', f'T.Le(Nat.mul(mI, N), Nat.mul(5n, q{i}))') for i in I] + \
       [(f'f4{i}', f'T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(26n, q{i}), 0n))') for i in I] + \
       [(f'f9{i}', f'T.Le(Nat.add(Nat.mul({NEED[i] - 1}n, q{i}), Nat.add(Nat.mul(8n, q{i}), Nat.add(Nat.mul(74n, D), 0n))), top)') for i in I] + \
       [(f'fq{i}', f'T.Le(Nat.mul({NEED[i]}n, q{i}), Nat.mul(75n, D))') for i in I] + [('fV', 'T.Le(Nat.mul(75n, D), V)'), ('fO', 'T.Le(mO, 74n)')]
FACT = OKS + FES + NUMF
def dec(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def arg(l, **k): return ', '.join(k.get(n, n) for n, _ in l)
SD, SA = dec(ST), arg(ST)
def S_(**k): return arg(ST, **k)
def sel(*X): return arg([z for z in ST if z[0] not in X])
CTX, CTXA = dec(ENVL + NUML), arg(ENVL + NUML)
FA = arg(FACT); CD = f'{CTX}, {dec(FACT)}'; CA = f'{CTXA}, {FA}'
PP = 'Se.parts(tm, late, codes)'
def vis(i, **k): return f'Se.visit({ENVA}, {i}n, {work(**k)})'
# ---- after SurgeInv.bend, whose names start with Iv in the other files ----
def mk(v):
    """The invariant's texts, with v in front of names of SurgeInv.bend."""
    class T: pass
    o = T()
    o.v = v
    o.inv = lambda f, **k: f'{v}Inv({CTXA}, {f}, {S_(**k)})'
    o.RES = lambda w: f'{v}Res({CTXA}, f, {w})'
    o.nap = lambda x: f'{v}nap({x})'
    o.NAPS = lambda **k: f"{v}naps({', '.join(k.get(n, n) for n in BS + ['O'] + XS)})"
    o.AWL = lambda **k: [f"Oc.awake({v}nap({k.get(n, n)}))" for n in BS + ['O']]
    o.AW = lambda **k: ', '.join(o.AWL(**k))
    o.SO = lambda **k: f"Oc.slept({v}nap({k.get('O', 'O')}))"
    def ORD(f='f', done='done', todo='todo', us=None, **k):
        us = us or {}
        return f"Or.Ord({f}, {done}, {todo}, {uargs(**us)}, {o.AW(**k)}, {o.NAPS(**k)}, {o.SO(**k)})"
    o.ORD = ORD
    o.INb = lambda i, x=None, u=None, **k: f"{v}In_b({x or f'B{i}'}, rs, N, q{i}, {k.get('E', f'E{i}')}, {k.get('R', 'Nat.mul(r, D)')}, {k.get('lag', 'lag')}, {k.get('a', f'a{i}')}, {u or f'u{i}'})"
    return o
def uargs(**k): return ', '.join(k.get(f'u{j}', f'u{j}') for j in range(6))
COMP = ['vo', 'i1', 'i2', 'i3', 'i4', 'vk', 'vu', 'vw', 'vh', 've', 'vm', 'vn', 'vd']
def split(ind='  ', prev='inv'):
    s = ''
    for j, n in enumerate(COMP[:-1]):
        nx = COMP[-1] if j == len(COMP) - 2 else f'y{j}'
        s += f'{ind}({n}, {nx}) = {prev}\n'; prev = nx
    return s
def pack(**k): return nest([k.get(n, n) for n in COMP], '')
def naplin(X, new, le, fact, OPEN, v):
    """The sleepers after the nap of X (a belt or a supply's belt) changed to `new`."""
    nm = BS + ['O'] + XS
    t = lambda n: f'{v}nap({OPEN if n == X else n})' if n[0] in 'BO' else n
    at = ' ||| '.join(f'o{n} := Oc.slept({t(n)})' for n in nm)
    su = lambda k: ' + ('.join('oZ' if n == X and k else f'o{n}' for n in nm) + ')' * (len(nm) - 1)
    nz = f'{v}nap({new})' if X[0] in 'BO' else new
    return '@lin{{ ' + su(1) + ' <= ' + ('1 + (' + su(0) + ')' if le else su(0)) + f' ||| oZ <= {le} :: {fact} ||| {at} ||| oZ := Oc.slept({nz}) }}}}'
