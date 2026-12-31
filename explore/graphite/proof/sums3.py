"""The sums behind three presses (the 8x2): the bounds, the steps, and certificates for the kernel.

  python3 explore/graphite/proof/sums3.py check     z3: does every step keep every bound, for all numbers?
  python3 explore/graphite/proof/sums3.py certs     finds the certificates, writes sums3.json (needs z3-solver)
  python3 explore/graphite/proof/sums3.py bend      writes the Bend file from sums3.json

a b c: coal in the presses. n: coal on the belt, l: waiting for it. w: the belt takes the next coal
after w of its visits, e: its first coal gets in at the e-th visit (both at most). y: 1 if the first sorter
gives press A the next coal, z: 1 if the second sorter gives it to C. s: 1 if the unloader moved a coal
last. u: it acts at its u-th visit (at most). LA LB LC: ticks the crafts have left (at most). fa .. f6: 1 if
the block still has its turn in this tick. Y: what the three owe together, in ticks of work, plus B
at the start. V: the same less what the supply owes.
"""
import itertools
import json
import multiprocessing as mp
import os
import sys
import time
from fractions import Fraction
from math import lcm

HERE = os.path.dirname(os.path.abspath(__file__))
NAMES = 'a b c n l w e y z s u LA LB LC Y V fa fb fc f4 f6'.split()
B, PER = 1400, 6
K0 = 45 * 24 + 270 + 12          # line: V + K0 <= B + 45 (all coal) + LA + LB + LC
X1, X3, X4, M = 7, 80, 31, 60


class L(dict):
    """A linear form: {atom or '': number}."""
    def __add__(s, o):
        o = lf(o)
        return L({k: v for k in {**s, **o} if (v := s.get(k, 0) + o.get(k, 0))})
    __radd__ = __add__
    def __mul__(s, k): return L({x: v * k for x, v in s.items() if v * k})
    __rmul__ = __mul__
    def __neg__(s): return s * -1
    def __sub__(s, o): return s + -lf(o)
    def __rsub__(s, o): return lf(o) - s


def lf(x): return x if isinstance(x, L) else L({'': x} if x else {})
def le(p, q):
    """p <= q with nothing negative on either side."""
    d = lf(q) - p
    return (L({k: -v for k, v in d.items() if v < 0}), L({k: v for k, v in d.items() if v > 0}))
def var(n): return L({n: 1})


def inv(x):
    """name -> clause: one of these inequalities holds."""
    a, b, c, n, l, w, e, y, z, s, u, LA, LB, LC, Y, V, fa, fb, fc, f4, f6 = (x[k] for k in NAMES)
    r = {}
    for k in 'abc':
        r[k + ' top'] = [le(x[k], 10)]
    r['n top'] = [le(n, 3)]
    r['l top'] = [le(l, 5)]
    r['w top'] = [le(w, 11)]
    r['e low'], r['e top'] = [le(1, e)], [le(e, 13)]
    r['u low'], r['u top'] = [le(1, u)], [le(u, PER)]
    for k in ('LA', 'LB', 'LC'):
        r[k + ' low'], r[k + ' top'] = [le(1, x[k])], [le(x[k], 90)]
    for k in 'y z s fa fb fc f4 f6'.split():
        r[k + ' bit'] = [le(x[k], 1)]
    # after two coal in one tick (n = 3) the last waits behind the second
    r['two n'], r['two e'] = [le(w, 6), le(3, n)], [le(w, 6), le(w, e + 4)]
    r['e3'] = [le(n, 2), le(e + 3, w)]
    r['e2'] = [le(n, 1), le(e, w + 2)]
    r['e1'] = [le(n, 0), le(e, w + 7)]
    r['w0'] = [le(1, n), le(w, 0)]
    r['l0'] = [le(1, n), le(l, 0)]
    r['wet'] = [le(f4, 0), le(l, 0), le(3, n), le(1, w)]
    r['LA whole'] = [le(2, a), le(90, LA)]
    base = 45 * (a + b + c + n + l) + LA + LB + LC
    F = fa + fb + fc
    r['cap'] = [le(Y, B + F)]
    r['yv'] = [le(Y, V + 45)]
    r['line'] = [le(5, l), le(V + K0, B + base)]
    # not while A and B are full and three coal stand on the belt: three clauses each
    for k, t in (('a', le(a, 9)), ('b', le(b, 9)), ('n', le(n, 2))):
        no = {'a': le(10, a), 'b': le(10, b), 'n': le(3, n)}[k]
        r['line4' + k] = [le(l, 3), le(5, l), no, le(Y + K0 + 3 * w, B + base + 45 + 3 * f4)]
        r['line5' + k] = [le(l, 4), no, le(Y + K0 + 3 * w, B + base + 3 * f4)]
    r['line4t'] = [le(l, 3), le(5, l), le(w, 6), le(Y + K0 + 3 * w, B + base + 45 + 3 * f4)]
    r['line5t'] = [le(l, 4), le(w, 6), le(Y + K0 + 3 * w, B + base + 3 * f4)]
    q = 1 - y
    for k, some in (('n', le(n, 0)), ('l', le(l, 0))):
        r['A1' + k] = [some, le(2, a), le(Y + e + 13 * q + 26 * (1 - a), B + fb + fc + f4)]
        r['A2' + k] = [some, le(a, 1), le(4, a), le(Y + e + 13 * q + 26 * (3 - a), B + fb + fc + f4 + LA)]
    for nm, p, o, zz, LL, fo in (('C', c, b, z, LC, fb), ('B', b, c, 1 - z, LB, fc)):
        N = lambda t: 2 * (2 - zz + 2 * (t - p)) - 2 + s
        on = [le(o, p)]
        rhs = B + fa + fo + f6
        r[nm + '1'] = on + [le(p + o, 3), le(2, p), le(Y + u + PER * N(1), rhs)]
        if nm == 'C':
            r['C0'] = on + [le(p + o, 3), le(1, p), le(Y + u + PER * N(1) + X1, rhs)]
        r[nm + '3'] = on + [le(p + o, 3), le(2, p), le(90, LL), le(Y + u + PER * N(3) + (X3 if nm == 'C' else 0), rhs + LL)]
        r[nm + '2'] = on + [le(p + o, 5), le(p, 1), le(4, p), le(Y + u + PER * N(3), rhs + LL)]
    r['C4'] = [le(b, 2), le(c, 1), le(3, c), le(u + PER * (2 * (2 - z) - 2 + s) + fc + X4, LC + f6), le(Y + M, B + F)]
    return r


def pred(old, new, by=1):
    """new is old less by, but not below 0."""
    return [[le(old, new + by)], [le(new, 0), le(new + by, old)]]


def steps(sys_=''):
    if sys_ == 'held': return held_steps()
    return sum_steps()


HELD = 'mb mc wb wc w u s fb fc f6 f8'.split()


def held(x):
    """Graphite that B and C hold, until the unloader sells it: three at most.
    wb wc: ticks until the press can end a craft, at least. w: the belt behind the second sorter
    takes a graphite after w of its visits, at most. The others as above."""
    mb, mc, wb, wc, w, u, s, fb, fc, f6, f8 = (x[k] for k in HELD)
    r = {'mb top': [le(mb, 3)], 'mc top': [le(mc, 3)], 'wb top': [le(wb, 40)], 'wc top': [le(wc, 40)], 'w top': [le(w, 12)],
         'u low': [le(1, u)], 'u top': [le(u, PER)]}
    for k in 's fb fc f6 f8'.split(): r[k + ' bit'] = [le(x[k], 1)]
    m = 40 * (mb + mc) + 80 + fb + fc
    r['soon'] = [le(mb + mc, 0), le(m + 2 * (u + PER * (1 - s)), 120 + wb + wc + 2 * f6)]
    r['room'] = [le(mb + mc, 0), le(w, 0), le(m + 2 * (w + PER + 1), 120 + wb + wc + 2 * f8)]
    return r


def held_steps():
    out = {}
    v = {k: var(k) for k in HELD}

    def step(name, before, after, conds=()):
        old = {**v, **{k: lf(x) for k, x in before.items()}}
        out[name] = (old, {**old, **{k: lf(x) for k, x in after.items()}}, list(conds))
    step('held_tick', dict(fb=0, fc=0, f6=0, f8=0), dict(fb=1, fc=1, f6=1, f8=1))
    for p in 'bc':
        f, m, w, w2 = 'f' + p, 'm' + p, 'w' + p, var('w2')
        step(f'held_{p}_rests', {f: 1}, {f: 0})
        step(f'held_{p}_works', {f: 1}, {f: 0, w: w2}, pred(v[w], w2))
        step(f'held_{p}_makes', {f: 1, w: 0}, {f: 0, w: 40, m: 1 + v[m]})
        step(f'held_{p}_gives', {f: 1, w: 0}, {f: 0, w: 40})
        step(f'held_{p}_hands', {m: 1 + v[m]}, {m: v[m]})
        step(f'held_{p}_sells', dict([(m, 1 + v[m])], f6=1, w=0), dict([(m, v[m])], f6=0, w=12, u=PER, s=0))
    unsold = [[le(1, v['w']), le(v[m], 0)] for m in ('mb', 'mc')]
    step('held_waits', dict(f6=1, u=1 + v['u']), dict(f6=0, u=v['u']), [[le(1, v['u'])]])
    step('held_none', dict(f6=1), dict(f6=0, u=1), unsold)
    step('held_coal', dict(f6=1), dict(f6=0, u=PER, s=1), [[le(v['s'], 0)] + x for x in unsold])
    step('held_belt', dict(f8=1), dict(f8=0, w=var('w2')), pred(v['w'], var('w2')))
    return out


SYSTEMS = {'': (NAMES, inv), 'held': (HELD, held)}


def sum_steps():
    """name -> (values before, values after, conditions as clauses); atoms: NAMES and others."""
    out = {}
    v = {k: var(k) for k in NAMES}

    def step(name, before, after, conds=()):
        old = {**v, **{k: lf(x) for k, x in before.items()}}
        out[name] = (old, {**old, **{k: lf(x) for k, x in after.items()}}, list(conds))
    Y2, V2, w2, e2 = map(var, ('Y2', 'V2', 'w2', 'e2'))
    zero = dict(fa=0, fb=0, fc=0, f4=0, f6=0)
    ones = dict.fromkeys(zero, 1)
    for came in (0, 1):
        for fed in (0, 1, 2):         # minitem is stale within a tick: a second coal may follow at once, from behind the first
            for hi in (0, 1):
                l1 = v['l'] + came
                cs = [[le(fed, l1)], [le(v['n'], 3 - fed)], [le(v['w'], 1)]] if fed else [[le(l1, 0), le(3, v['n']), le(1, v['w'])]]
                cs += [[le(5, l1 - fed)]] if hi else [[le(l1 - fed, 4)]]
                new = dict(ones, n=v['n'] + fed, l=5 if hi else var('l2'), w=1 + 5 * fed if fed else v['w'], Y=Y2)
                cs += [[le(Y2, v['Y'] + 3)]]
                if hi:
                    new['V'] = Y2
                else:
                    new['V'] = V2
                    cs += [[le(var('l2') + fed, l1)], [le(l1, var('l2') + fed)], [le(Y2, V2 + 45)], [le(5, v['l']), le(V2, v['V'] + 45 * came)], [le(v['l'], 4), le(V2, v['Y'] + 45 * came)]]
                if fed == 2: cs += [[le(1, v['l'])], [le(7, v['e'])]]
                step(f'tick_{"came" if came else "none"}_{("kept", "fed", "two")[fed]}_{"high" if hi else "low"}', zero, new, cs)
    for p in 'abc':
        f, T = 'f' + p, 'L' + p.upper()
        step(f'{p}_idle', {f: 1}, {f: 0}, [[le(v[p], 1)]])
        step(f'{p}_works', {f: 1, p: 2 + v[p], T: 1 + v[T]}, {f: 0, T: v[T], 'Y': Y2, 'V': V2}, [[le(1, v[T])], *pred(v['Y'], Y2), *pred(v['V'], V2)])
        step(f'{p}_ends', {f: 1, p: 2 + v[p]}, {f: 0, p: v[p], T: 90, 'Y': Y2, 'V': V2}, [*pred(v['Y'], Y2, v[T]), *pred(v['V'], V2, v[T])])
    # the belt has room now, whatever was counted: w and the first coal's e can be put lower
    for n, far in ((1, 8), (2, 3)):
        step(f'belt_ready{n}', dict(zero, n=n), dict(w=w2, e=e2), [[le(w2, 1)], [le(w2, v['w'])], [le(1, w2), le(v['w'], 0)], [le(1, e2)], [le(e2, far)], [le(e2, v['e'])]])
    step('belt_empty', dict(f4=1, n=0), dict(f4=0))
    step('belt_moves', dict(f4=1, e=1 + v['e']), dict(f4=0, e=v['e'], w=w2), [[le(1, v['n'])], [le(1, v['e'])], *pred(v['w'], w2)])
    stuck = [[le(10, v['a'])], [le(10, v['b'])]]
    step('belt_stuck', dict(f4=1), dict(f4=0, w=w2, e=1), stuck + [[le(1, v['n'])], [le(v['n'], 2)], *pred(v['w'], w2)])
    step('belt_stuck3', dict(f4=1, n=3), dict(f4=0, w=w2, e=1), stuck + [[le(4, w2)], [le(w2, 6)]])
    for k in (1, 2, 3):
        for to in 'ab':
            for both in (0, 1):
                other = 'ab'.replace(to, '')
                cs = [[le(v[to], 9)], [le(v[other], 9)] if both else [le(10, v[other])]]
                # the next coal, if there is one, moves on in the same visit: that is a step of its own
                new = {'f4': 0 if k == 1 else 1, 'n': k - 1, 'w': 0 if k == 1 else v['w'], 'e': 13 if k == 1 else v['w'] + (7 if k == 2 else 2), to: 1 + v[to]}
                old = {'f4': 1, 'n': k}
                if both:
                    old['y'], new['y'] = (1, 0) if to == 'a' else (0, 1)
                late = [[le(v['w'], 6)]] if k == 3 else [[le(v['l'], 0)]] if k == 1 else []
                step(f'belt_{to}_{k}_{"both" if both else "only"}', old, new, cs + late)
                if k == 3: step(f'belt_{to}_two_{"both" if both else "only"}', old, {**new, 'w': 5, 'e': 6}, cs + [[le(7, v['w'])]])
    step('lift_waits', dict(f6=1, u=1 + v['u']), dict(f6=0, u=v['u']), [[le(1, v['u'])]])
    b, c = v['b'], v['c']
    nocoal = [[le(10, b), le(b, 0)], [le(10, b), le(c, 0)], [le(10, c), le(b, 0)], [le(10, c), le(c, 0)]]
    step('lift_rests', dict(f6=1), dict(f6=0, u=1), nocoal)
    step('lift_sells', dict(f6=1), dict(f6=0, u=PER, s=0), [[le(1, v['s'])] + x for x in nocoal])
    done = dict(f6=0, u=PER, s=1)
    step('lift_bb', dict(f6=1, z=0), dict(done, z=1), [[le(c, b)], [le(1, b)]])
    step('lift_cc', dict(f6=1, z=1), dict(done, z=0), [[le(b, c)], [le(1, c)]])
    step('lift_bc_turns', dict(f6=1, z=1, b=1 + b), dict(done, z=0, b=b, c=1 + c), [[le(c, 1 + b)], [le(c, 9)]])
    step('lift_bc_stays', dict(f6=1, b=1 + b), dict(done, b=b, c=1 + c), [[le(c, 1 + b)], [le(c, 9)], [le(9, b), le(c, 0)]])
    step('lift_cb_turns', dict(f6=1, z=0, c=1 + c), dict(done, z=1, c=c, b=1 + b), [[le(b, 1 + c)], [le(b, 9)]])
    step('lift_cb_stays', dict(f6=1, c=1 + c), dict(done, c=c, b=1 + b), [[le(b, 1 + c)], [le(b, 9)], [le(9, c), le(b, 0)]])
    return out


# ---- z3 ----

def z_le(cl):
    import z3
    t = lambda d: z3.Sum([z3.IntVal(v) if k == '' else v * z3.Int(k) for k, v in d.items()] + [z3.IntVal(0)])
    return t(cl[0]) <= t(cl[1])


ALL = {}


def look(name):
    if not ALL: ALL.update({**steps(), **steps('held')})
    return ALL[name]


def of(name): return SYSTEMS['held' if name.startswith('held') else '']


def hyps(name):
    old, new, cs = look(name)
    return [('inv ' + k, cl) for k, cl in of(name)[1](old).items()] + [(f'cond {i}', cl) for i, cl in enumerate(cs)]


def atoms_of(name):
    old, new, cs = look(name)
    out = [k for k in of(name)[0] if any(k in x for x in [*old.values()])]
    for x in [*new.values(), *(s for cl in cs for f in cl for s in f)]:
        out += [k for k in x if k and k not in out]
    return out


def job(name):
    import z3
    old, new, cs = look(name)
    bad = []
    for g, cl in of(name)[1](new).items():
        s = z3.Solver(); s.set('timeout', 60000)
        for k in atoms_of(name): s.add(z3.Int(k) >= 0)
        for _, h in hyps(name): s.add(z3.Or([z_le(f) for f in h]))
        for f in cl: s.add(z3.Not(z_le(f)))
        r = s.check()
        if r != z3.unsat:
            m = s.model() if r == z3.sat else None
            bad.append((name, g, str(r), {k: str(m.eval(z3.Int(k))) for k in atoms_of(name)} if m else None))
    return bad


if __name__ == '__main__' and sys.argv[1] == 'check':
    t = time.time(); names = [*steps(), *steps('held')]
    with mp.Pool(4) as p:
        bad = [b for o in p.imap(job, names) for b in o]
    for b in bad: print(*b)
    print(len(names), 'steps,', [len(f({k: var(k) for k in ns})) for ns, f in SYSTEMS.values()], 'bounds,', len(bad), 'not kept,', round(time.time() - t), 's')


# ---- Certificates ----

class Search:
    def __init__(self, name, goal):
        import z3
        self.z = z3
        self.name, self.goal = name, goal
        old, new, _ = look(name)
        self.atoms = atoms_of(name)
        self.hs = [cl for _, cl in hyps(name)]
        self.cl = of(name)[1](new)[goal]
        self.memo = {}
        self.core = self.find_core()

    def fact(self, f): return L({k: v for k, v in (lf(f[1]) - f[0]).items()})     # >= 0

    def find_core(self):
        z3 = self.z
        s = z3.Solver()
        for k in self.atoms: s.add(z3.Int(k) >= 0)
        for f in self.cl: s.add(z3.Not(z_le(f)))
        ps = []
        for i, h in enumerate(self.hs):
            p = z3.Bool(f'h{i}'); ps.append(p); s.add(z3.Implies(p, z3.Or([z_le(f) for f in h])))
        assert s.check(ps) == z3.unsat
        core = [i for i, p in enumerate(ps) if any(p.eq(q) for q in s.unsat_core())]
        for i in list(core):                              # as few as possible
            rest = [j for j in core if j != i]
            if s.check([ps[j] for j in rest]) == z3.unsat: core = rest
        return core

    def weights(self, facts):
        """Whole numbers that make the facts contradict each other, or None."""
        z3 = self.z
        key = tuple(tuple(sorted(f.items())) for f in facts)
        if key in self.memo: return self.memo[key]
        s = z3.Solver()
        lam = [z3.Real(f'w{i}') for i in range(len(facts))]
        for x in lam: s.add(x >= 0)
        for k in self.atoms:
            s.add(z3.Sum([f.get(k, 0) * x for f, x in zip(facts, lam)] + [z3.RealVal(0)]) <= 0)
        s.add(z3.Sum([f.get('', 0) * x for f, x in zip(facts, lam)] + [z3.RealVal(0)]) <= -1)
        r = None
        if s.check() == z3.sat:
            m = s.model()
            q = [Fraction(str(m.eval(x, model_completion=True))) for x in lam]
            d = lcm(*(x.denominator for x in q))
            r = [int(x * d) for x in q]
        self.memo[key] = r
        return r

    def model(self, facts):
        z3 = self.z
        s = z3.Solver()
        for k in self.atoms: s.add(z3.Int(k) >= 0)
        for f in facts: s.add(z3.Sum([z3.IntVal(v) if k == '' else v * z3.Int(k) for k, v in f.items()] + [z3.IntVal(0)]) >= 0)
        if s.check() != z3.sat: return None
        m = s.model()
        return {k: m.eval(z3.Int(k), model_completion=True).as_long() for k in self.atoms} | {'': 1}

    def solve(self, facts, left, depth=0):
        """facts: newest first. left: conditions still unused."""
        w = self.weights(facts)
        if w is not None:
            while w and not w[-1]: w.pop()
            return ['s', w]
        assert depth < 40, (self.name, self.goal)
        best = None
        for i in left:
            kids = [self.fact(f) for f in self.hs[i]]
            open_ = sum(self.weights([k] + facts) is None for k in kids)
            if best is None or (open_, len(kids)) < best[:2]: best = (open_, len(kids), i, kids)
            if open_ == 0: break
        mod = self.model(facts)
        if best is None or best[0] > 1 or mod is None:
            # split on a condition that a state meeting the facts breaks, or cut a number in two
            if mod is None:
                return self.cut(facts, left, depth)
            good = lambda f: sum(v * mod[k] for k, v in f.items()) >= 0
            hurt = [i for i in left if not any(good(self.fact(f)) for f in self.hs[i])]
            assert hurt, (self.name, self.goal, mod)
            best = min(((sum(self.weights([self.fact(f)] + facts) is None for f in self.hs[i]), len(self.hs[i]), i, [self.fact(f) for f in self.hs[i]]) for i in hurt), key=lambda t: t[:3])
        _, _, i, kids = best
        rest = [j for j in left if j != i]
        return ['o', i, [self.solve([k] + facts, rest, depth + 1) for k in kids]]

    def cut(self, facts, left, depth):
        """The facts have fractions as values, but no whole numbers."""
        z3 = self.z
        s = z3.Solver()
        for k in self.atoms: s.add(z3.Real(k) >= 0)
        for f in facts: s.add(z3.Sum([z3.RealVal(v) if k == '' else v * z3.Real(k) for k, v in f.items()] + [z3.RealVal(0)]) >= 0)
        assert s.check() == z3.sat
        m = s.model()
        for k in self.atoms:
            x = Fraction(str(m.eval(z3.Real(k), model_completion=True)))
            if x.denominator > 1:
                n = x.numerator // x.denominator
                yes, no = L({'': n, k: -1} if n else {k: -1}), L({k: 1, '': -n - 1})
                return ['c', k, n, self.solve([yes] + facts, left, depth + 1), self.solve([no] + facts, left, depth + 1)]
        raise AssertionError('no fraction')

    def run(self):
        start = []
        for f in self.cl:
            d = lf(f[0]) - f[1]
            start.append(d + -1)
        return self.solve(start, self.core)


def leaves(c): return 1 if c[0] == 's' else sum(map(leaves, c[2] if c[0] == 'o' else c[3:]))


def cert_job(t):
    return t, Search(*t).run()


if __name__ == '__main__' and sys.argv[1] == 'certs':
    t0 = time.time()
    every = [*steps(), *steps('held')]
    todo = [(n, g) for n in every for g in of(n)[1]({k: var(k) for k in of(n)[0]})]
    if len(sys.argv) > 2: todo = [t for t in todo if t[0] == sys.argv[2]]
    res = {}
    with mp.Pool(4) as p:
        for (n, g), c in p.imap_unordered(cert_job, todo, chunksize=4):
            res.setdefault(n, {})[g] = c
    if len(sys.argv) == 2:
        json.dump({n: res[n] for n in every}, open(os.path.join(HERE, 'sums3.json'), 'w'), separators=(',', ':'))
    for n in every:
        if n in res: print(n, sum(map(leaves, res[n].values())), max(map(leaves, res[n].values())))
    print(round(time.time() - t0), 's')


# ---- Bend ----

def term(d):
    """A Nat for a linear form, built as value() builds it."""
    parts = ([f'{d[""]}n'] if d.get('') else []) + [k if v == 1 else f'Nat.mul({v}n, {k})' for k, v in d.items() if k]
    if not parts: return '0n'
    if len(parts) == 2 and d.get('') and d[[k for k in d if k][0]] == 1: return f'{parts[0]}+{parts[1]}'
    r = parts[-1]
    for p in reversed(parts[:-1]): r = f'Nat.add({p}, {r})'
    return r


def expr(d, idx):
    parts = ([f'T.K{{{d[""]}n}}'] if d.get('') else []) + [f'T.V{{{idx[k]}n}}' if v == 1 else f'T.Times{{{v}n, T.V{{{idx[k]}n}}}}' for k, v in d.items() if k]
    if not parts: return 'T.K{0n}'
    r = parts[-1]
    for p in reversed(parts[:-1]): r = f'T.Plus{{{p}, {r}}}'
    return r


def claim(f, idx): return f'T.Claim{{{expr(lf(f[0]), idx)}, {expr(lf(f[1]), idx)}}}'


def cert(c, shift, atoms):
    if c[0] == 's': return 'S.Sum{[' + ', '.join(f'{x}n' for x in c[1]) + ']}'
    if c[0] == 'c':
        row = ['0n'] * (atoms.index(c[1]) + 1) + ['1n']
        return f'S.Cut{{S.Row{{[{", ".join(row)}], [{c[2]}n]}}, {cert(c[3], shift, atoms)}, {cert(c[4], shift, atoms)}}}'
    kids = 'S.Last{}'
    for k in reversed(c[2]): kids = f'S.Next{{{cert(k, shift, atoms)}, {kids}}}'
    return f'S.Open{{{shift(c[1])}n, {kids}}}'


GROUPS = {'': None, 'Tick': 'tick', 'Press': ('a_', 'b_', 'c_'), 'Belt': 'belt', 'Lift': 'lift', 'Held': 'held'}
LOW = {k: k if k[0] != 'L' and k not in 'YV' else {'LA': 'la', 'LB': 'lb', 'LC': 'lc', 'Y': 'yy', 'V': 'vv'}[k] for k in NAMES} | {'Y2': 'yy2', 'V2': 'vv2'}


def low(d): return L({LOW.get(k, k): v for k, v in lf(d).items()})


def base_file():
    o = ['''import Base
import ./PressSift.bend as S
import ./Timing.bend as T

# The bounds behind three presses that share a belt, a sorter and an unloader (the 8x2),
# without the machine. Written by explore/graphite/proof/sums3.py; what the letters mean is said there.
''']
    for (ns, f), fn, ty in zip(SYSTEMS.values(), ('bounds', 'held_bounds'), ('Sums', 'Held')):
        idx = {k: i for i, k in enumerate(ns)}
        r = f({k: var(k) for k in ns})
        o.append(f'def {fn}() -> +List<+List<T.Claim>>:\n  [' + ',\n    '.join('[' + ', '.join(claim(q, idx) for q in cl) + ']' for cl in r.values()) + ']')
        o.append('\n# ' + ', '.join(r) + '.')
        ps = ', '.join(f'+{LOW.get(k, k)}: Nat' for k in ns)
        o.append(f'''def {ty}({ps}) -> Data:
  S.Each({fn}(), [{", ".join(LOW.get(k, k) for k in ns)}])
''')
    o.append('''def sure(b: Bool, h: S.Yes(b)) -> S.Yes(b || False{}):
  match b:
    case True{}:
      {==}
    case False{}:
      h
''')
    return '\n'.join(o)


def step_file(group):
    certs = json.load(open(os.path.join(HERE, 'sums3.json')))
    o = [f'''import Base
import ./PressSift.bend as S
import ./PressSums3.bend as U
import ./Timing.bend as T

# The bounds of PressSums3 through the steps of the {dict(Tick="supply, when a tick begins", Press="three presses", Belt="coal belt and its sorter", Lift="unloader", Held="things that move the graphite of press B and C")[group]}.
# Written by explore/graphite/proof/sums3.py: a script found the certificates, the kernel checks them.
''']
    for name in [*steps(), *steps('held')]:
        if not name.startswith(GROUPS[group]): continue
        old, new, cs = look(name)
        (NS, f), (fn, ty) = of(name), (('held_bounds', 'Held') if group == 'Held' else ('bounds', 'Sums'))
        BOUNDS = list(f({k: var(k) for k in NS}))
        atoms = atoms_of(name)
        ns = [LOW.get(k, k) for k in atoms]
        pidx = {k: i for i, k in enumerate(atoms)}
        eidx = {k: i + len(NS) for i, k in enumerate(atoms)}
        n = len(cs)
        shift = lambda i: i - len(BOUNDS) if i >= len(BOUNDS) else i + n
        o.append(f'def {name}_proofs() -> +List<S.Cert>:\n  [' + ',\n    '.join(cert(certs[name][g], shift, atoms) for g in BOUNDS) + ']\n')
        args, got = [], 'h'
        for i, cl in enumerate(cs):
            ls = [f'Nat.is_le({term(low(p))}, {term(low(q))})' for p, q in cl]
            if len(cl) == 1:
                args.append(f'+h{i}: T.Le({term(low(cl[0][0]))}, {term(low(cl[0][1]))})')
            else:
                t = 'False{}'
                for x in reversed(ls): t = f'({x} || {t})'
                args.append(f'+h{i}: S.Yes({t[1:-1]})')
        for i in reversed(range(n)):
            c = cs[i]
            p = f'U.sure(Nat.is_le({term(low(c[0][0]))}, {term(low(c[0][1]))}), h{i})' if len(c) == 1 else f'h{i}'
            got = f'({p}, {got})'
        S = lambda st: f'U.{ty}(' + ', '.join(term(low(st[k])) for k in NS) + ')'
        es = [expr(lf(old[k]), pidx) for k in NS] + [f'T.V{{{i}n}}' for i in range(len(atoms))]
        es2 = [expr(lf(new[k]), pidx) for k in NS]
        o.append(f'''def {name}({", ".join(f"+{k}: Nat" for k in ns)},
  +h: {S(old)}{"".join(", " + chr(10) + "  " + a for a in args)}) ->
    {S(new)}:
  S.keeps(U.{fn}(), {name}_proofs(),
    {" ".join("[" + ", ".join(claim(f, eidx) for f in cl) + "] <>" for cl in cs)} U.{fn}(),
    [{", ".join(es)}],
    [{", ".join(es2)}],
    [{", ".join(ns)}], {{==}},
    {got})
''')
    return '\n'.join(o)


if __name__ == '__main__' and sys.argv[1] == 'bend':
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, '..', '..', '..', 'model')
    for g in GROUPS:
        t = step_file(g) if g else base_file()
        p = os.path.join(out, f'PressSums3{g}.bend')
        if not os.path.exists(p) or open(p).read() != t: open(p, 'w').write(t)
