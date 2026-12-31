"""Looks for lines that every step of a Model keeps. usage: lines.py [-v] name [item]
A line is   form <= c   where form is linear in the numbers of model.py; its direction comes from the net, its constant c is what this
program finds: the least fixpoint, from the empty print on. For each step and line it takes the greatest value the form can have after the
step, over all whole-number states that keep all lines so far, and raises c to it. Computed with HiGHS in floating point, not proved."""
import sys, time, os, json
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from scipy.optimize import milp, LinearConstraint, Bounds
from scipy.sparse import csr_matrix
from model import *

BIG = 20000            # guards of a line (but for l) are forms that are never above 0: below 0 the line says nothing
CELLS = [(0, 3), (4, 4), (5, 5)]
class Line:
    def __init__(s, name, form, when=(), l=(0, 5)): s.name, s.form, s.l = name, form, l; s.guard = tuple(when); s.when = tuple(when) + ((V('l') - l[0],) if l[0] else ()) + ((l[1] - V('l'),) if l[1] < 5 else ())     # when: forms >= 0, or it says nothing

def shifted(M):
    """the numbers as if everyone still to come in this tick had had an ordinary turn"""
    y = {m: M.q * V('n' + m) + V('w' + m) - V('f' + m) for m in M.M}
    return y, V('L') - sum((V('f' + m) for m in M.M), E()), {j: (V('k%d' % j) - 11 * V('u%d' % j)) * (1 / 11) + (60 / 11) * V('r%d' % j) for j, _, _ in M.U}

def structure(M):
    """what is always true of the head: (0/1 numbers that tell cases apart, forms >= 0 for the state before, the same as lines for the state after)"""
    bits = {'_full': (0, 1, True), '_some': (0, 1, True)}; b, l = V('b'), V('l')
    if M.kind == 'belt':
        t, f, W = V('t'), V('fb'), M.W; full, some = V('_full'), V('_some')      # _full: only if b = 3. _some: 1 if l or b is above 0
        bits['_wet'] = (0, 1, True); wet = V('_wet')
        pre = [W * b - t, 5 * (b + 1 - f) - l, b - 3 * full, 5 * wet - l, t - f + full + 1 - wet, 3 * some - b, b - some, V('e') - 1 - (M.J - 1) * (1 - some), t + M.Z - M.G * (b - 1) - V('e') + 2 * M.J * (1 - some)]
        post = [Line('dry', t - W * b), Line('in', l - 5 * (b + 1 - f)), Line('wet', 1 - t, (2 - b, l - 1, f - 1)), Line('first', V('e') - t - M.Z + M.G * (b - 1), (b - 1,)), Line('fresh', M.J - V('e'), (-b,))]
        return bits, pre, post
    o, f = V('o'), V('fo')
    return {'_full': (0, 1, True)}, [o - 10 * V('_full'), 5 * (1 - f) + 5 * V('_full') - l], [Line('in', l, (9 - o, f - 1))]

def subsets(xs): return [c for r in range(1, len(xs) + 1) for c in itertools.combinations(xs, r)]

def wrong_way(M, S, j):
    """flips of the gates beside unloader j that send the next item to a maker outside S although one in S would take it: a form, 1 for each"""
    b = [b for i, b, _ in M.U if i == j][0]; out = E()
    for x, dd in M.p.near[b]:
        if M.p.B[x].b not in GATES: continue
        for z in M.flips.values():
            to = {v: {c[2][0] for c in M.cases(x, dd) if c[2] and c[1].get(z) == v} for v in (0, 1)}
            for v in (0, 1):
                if to[v] and to[1 - v] and not to[v] & set(S) and to[1 - v] & set(S): out = out + (V(z) if v else 1 - V(z))
    return out

def turns_before(M, m, D):
    """how many items the belt gives to others before m gets one, when all behind it have room, as a form in the flips (0 if it isn't one)"""
    d = M.p.B[M.head].rot; k = M.p.at(M.head, d); zs = list(M.flips); rows = []
    for v in itertools.product((0, 1), repeat=len(zs)):
        f = dict(zip(zs, v)); n = 0
        while n < 9:
            who, turn = M.route(k, d, [], f)
            if who == m: break
            n += 1; f = {**f, **{z: 1 - f[z] for z in turn}}
        rows.append((v, n))
    if all(n == 0 for _, n in rows) or any(n == 9 for _, n in rows): return E()
    A = np.array([(1,) + v for v, _ in rows], float); x, *_ = np.linalg.lstsq(A, np.array([n for _, n in rows], float), rcond=None)
    if abs(A @ x - np.array([n for _, n in rows])).max() > 1e-6: return E()
    return sum((round(float(c), 6) * V(M.flips[z]) for z, c in zip(zs, x[1:])), e(round(float(x[0]), 6)))

def template(M, eps=()):
    y, L, clock = shifted(M); allm = sum(y.values(), E()); pi = V('b') + V('l') + (V('o') if M.kind == 'phase' else 0); R = []
    R.append(Line('top', L)); R.append(Line('count', L - allm - M.q * pi - V('g'), l=(0, 4)))
    if M.kind == 'belt': R += [Line('count%d' % j, L - allm - M.q * pi + M.k * (V('t') - V('fb' if M.kind == 'belt' else 'fo')), l=(j, 5)) for j in (4, 5)]
    else:                                             # what the near end holds counts for more: it can be given at once
        near = L - allm - M.q * V('b') + M.k * (V('t') - V('fo')); R.append(Line('near', near))
        for f, g in (('1', (-V('fb'), V('fo') - 1)), ('2', (-V('fb'), -V('t'))), ('3', (V('fo') - 1, -V('t')))): R.append(Line('jam ' + f, near, (V('b') - 10,) + g))     # still full after its turn: all behind it were full
    D = M.N['direct'][M.item]; only = [m for m in M.M if m not in D]
    for m in D:
        for ep in ((.2, .4) if M.kind == 'phase' else (.1,)):
            w = {x: 1 if x == m else ep for x in M.M}; tot = sum(w.values())
            wait = -tot * V('fb') if M.kind == 'phase' else tot * (V('e') - V('fb') + (M.J - 1) * turns_before(M, m, D))
            R.append(Line('D ' + m + ' +%.3g' % ep, L - sum((w[x] * y[x] for x in M.M), E()) + wait))
    serve = {j: {x for v in M.N['U'][j]['give'][M.item].values() for x in v} for j, _, _ in M.U}
    for S in subsets(only):
        for who in itertools.product(*[[j for j in serve if m in serve[j]] for m in S]):
            for ep in (0,) + tuple(eps):
                rest = [m for m in M.M if m not in S]; w = {**{m: 1 for m in S}, **{m: ep for m in rest}}; tot = sum(w.values())
                share = {j: who.count(j) * tot / len(S) for j in set(who)}
                turn = {j: clock[j] + (60 / 11) * (1 + {a: c for a, _, c in M.U}[j]) * wrong_way(M, S, j) for j in share}
                R.append(Line('S ' + ''.join(S) + (' by ' + ''.join(map(str, who)) if len(serve) > 1 else '') + (' +%.3g' % ep if ep else ''), L - sum((w[m] * y[m] for m in M.M), E()) + sum((share[j] * turn[j] for j in share), E())))
    return R

class Solver:
    def __init__(s, M, lines, base=()):
        s.M, s.lines = M, lines; s.vs = list(M.vars); s.bits, s.base, s.facts = structure(M)
        s.pre = {}
        for i, st in enumerate(M.steps): s.setup(i, st)
    def setup(s, i, st):
        names = s.vs + list(st.aux) + list(s.bits); at = {v: k for k, v in enumerate(names)}; n = len(names)
        lo = np.array([({**s.M.vars, **st.aux, **s.bits})[v][0] for v in names], float); hi = np.array([({**s.M.vars, **st.aux, **s.bits})[v][1] for v in names], float); whole = np.array([({**s.M.vars, **st.aux, **s.bits})[v][2] for v in names], int)
        rows, rhs = [], []
        def ge(f):
            r = np.zeros(n)
            for k, v in f.items():
                if k: r[at[k]] = v
            rows.append(r); rhs.append(-f.get('', 0))
        for f in st.pre + s.base: ge(f)
        for v, f in st.post.items():                  # the new numbers stay in their ranges: they do in the print
            a, b, _ = s.M.vars[v]
            if any(k for k in f) and v not in ('L',):
                if v == 'g': continue
                ge(f - a); ge(b - f)
        s.pre[i] = (at, n, lo, hi, whole, rows, rhs)
    def after(s, st, f):
        r = E({'': f.get('', 0)})
        for k, v in f.items():
            if k: r = r + v * (e(st.post[k]) if k in st.post else V(k))
        return r
    def best(s, i, j, c):
        """the greatest value of line j after step i, given all lines with the constants c"""
        st = s.M.steps[i]; at, n, lo, hi, whole, rows, rhs = s.pre[i]; ln = s.lines[j] if j >= 0 else s.facts[-1 - j]; obj = s.after(st, ln.form); top = -np.inf; arg = None
        o = np.zeros(n)
        for k, v in obj.items():
            if k: o[at[k]] = v
        for lo_l, hi_l in CELLS:
            R, B = list(rows), list(rhs)
            def ge(f):
                r = np.zeros(n)
                for k, v in f.items():
                    if k: r[at[k]] = v
                R.append(r); B.append(-f.get('', 0))
            ge(V('l') - lo_l); ge(hi_l - V('l'))
            for f in ln.when: ge(s.after(st, f))
            for jj, l2 in enumerate(s.lines):
                if c[jj] == np.inf: continue
                if not (l2.l[0] <= lo_l and hi_l <= l2.l[1]): continue
                ge(c[jj] - l2.form - sum((BIG * g for g in l2.guard), E()))
            con = LinearConstraint(csr_matrix(np.array(R)), np.array(B) - 1e-7, np.inf); bd = Bounds(lo, hi)
            x = milp(-o, constraints=con, bounds=bd)      # fractions first: often that is enough
            if x.status == 2 or x.x is not None and -x.fun + obj.get('', 0) <= (c[j] if j >= 0 else 0) + 1e-5: continue
            x = milp(-o, constraints=con, bounds=bd, integrality=whole, options=dict(mip_rel_gap=1e-6))
            if x.status == 2: continue
            if x.x is None: return np.inf, 'status %d %s' % (x.status, x.message)
            v = -x.fun + obj.get('', 0)
            if v > top: top, arg = v, {k: round(float(x.x[at[k]]), 2) for k in at}
        return top, arg

_S = None
def _init(M, lines, base): 
    global _S; _S = Solver(M, lines, base)
def _job(a): i, j, c = a; return (i, j) + _S.best(i, j, c)

def value(f, x): return sum(v * (x[k] if k else 1) for k, v in f.items())
def search(M, lines, base=(), rounds=60, verbose=False, pool=None, limit=None, seconds=300, start=None):
    x0 = M.start(); c = np.array([value(l.form, x0) if start is None else start[i] for i, l in enumerate(lines)], float); limit = limit or (M.k + 2) * M.C * M.q + 40 * M.q; t = time.time(); why = {}
    S = Solver(M, lines, base); n = len(M.steps); touched = [[j for j, l in enumerate(lines) if (set(l.form) | {k for w in l.when for k in w}) & set(st.post)] for st in M.steps]
    for r in range(rounds):
        up = 0; jobs = [(i, j, c.copy()) for i in range(n) for j in touched[i]]; new = c.copy(); pushed = {}
        for i, j, v, arg in (pool.map(_job, jobs, chunksize=8) if pool else ((i, j) + S.best(i, j, cc) for i, j, cc in jobs)):
            if v > new[j] + 1e-4: new[j] = v; pushed[j] = (M.steps[i].name, arg)
        if verbose: print('  round %d, %ds: %s' % (r, time.time() - t, ', '.join('%s %.1f->%.1f (%s)' % (lines[j].name, c[j], new[j], pushed[j][0]) for j in list(pushed)[:6])), flush=True)
        why.update(pushed)
        if not pushed:
            bad = [(M.steps[i].name, S.facts[-1 - j].name, S.best(i, j, c)) for i in range(n) for j in range(-len(S.facts), 0)]; bad = [b for b in bad if b[2][0] > 1e-4]
            if bad: return dict(ok=False, c=c, rounds=r, seconds=time.time() - t, why=why, last={0: b for b in bad})
            return dict(ok=True, c=c, rounds=r, seconds=time.time() - t, why=why)
        if max(new) > limit or time.time() - t > seconds: return dict(ok=False, c=new, rounds=r, seconds=time.time() - t, why=why, last=pushed)
        grow = new - c; c = new + (0 if r < 3 else np.where(grow > 1e-4, np.maximum(1, grow * min(r - 2, 6) * .5), 0)); c[0] += 15 * (grow[0] > 1e-4)
    return dict(ok=False, c=c, rounds=rounds, seconds=time.time() - t, why=why, last=pushed)

def guess(M, lines, cnt=2, gap=0):
    """The constants that the argument on paper gives. When the inlet is jammed, what the line for S = all makers behind unloaders allows
    must lie below what the count allows. Each maker less in S gives gap more, to pay for turns that go elsewhere. cnt, gap: items"""
    C = []; q, k, x0 = M.q, M.k, M.start(); full = M.C * q; most = max((len(l.name.split()[1]) for l in lines if l.name[0] == 'S'), default=1); base = cnt * q
    if M.kind == 'belt': jam = 8 * q + base - k * M.W - k          # what a jammed inlet adds to the makers' stock
    else: near = base + q + 4 * k; low = near - 5 * k; jam = 10 * q + low
    for l in lines:
        n = l.name; ep = float(n.split('+')[1]) if '+' in n else 0
        if n[:5] == 'count': c = base + (q if n == 'count4' else 0)
        elif n == 'near': c = near
        elif n[:3] == 'jam': c = low
        elif n[0] == 'D': c = (k - 1) * (full + M.T) * (1 - ep) + (near + 2 * k if M.kind == 'phase' else base + q + 2 * M.J * (1 + ep * (k - 1)))
        elif n == 'top': c = k * (full + M.T) - full + (near + 2 * k if M.kind == 'phase' else base + q + 2 * M.J)
        else: S = n.split()[1]; c = (k - len(S)) * full * (1 - ep) + jam + gap * q * (most - len(S))
        C.append(max(c, value(l.form, x0)))
    return C

if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if a[0] != '-']; vb = '-v' in sys.argv
    for b, n, d in load(A[:1]):
        if study(d)['class_'][0] != '3': continue
        for i in A[1:] or list(net(d)['need']):
            M = Model(d, i); T = template(M, (.2,)); base = []
            with ProcessPoolExecutor(int(os.environ.get('CPUS', 4)), initializer=_init, initargs=(M, T, base)) as pool: r = search(M, T, base, verbose=vb, pool=pool, start=guess(M, T, float(os.environ.get('CNT', 2)), float(os.environ.get('GAP', .5))), seconds=float(os.environ.get('SEC', 50)))
            print(n, i, 'KEPT' if r['ok'] else 'not kept', 'after %d rounds, %ds' % (r['rounds'], r['seconds']))
            for l, c in zip(T, r['c']): print('    %-14s %.1f' % (l.name, c))
            if not r['ok']: [print('   ', T[j].name, w) for j, w in r['last'].items()]
