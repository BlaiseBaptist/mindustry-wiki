"""Looks for lines that every step of a Model keeps. usage: lines.py [-v] [-1] name [item...]     -1: each item by itself
A line is   form <= c   where form is linear in the numbers of model.py; its direction comes from the net, its constant c is what this
program finds: from the constants of guess() it goes up until every step keeps every line. For each step and line it takes the greatest
value the form can have after the step, over all whole-number states that keep all lines so far, and raises c to it. Computed with HiGHS
in floating point, not proved."""
import sys, time, os, json
import numpy as np
from concurrent.futures import ProcessPoolExecutor
import highspy
from scipy.sparse import csr_matrix
from model import *
BIG = 6000

class Line:
    """form <= c when all of `when` (forms that are 0 at most) are 0. l = (item, a, b): only while a <= l_item <= b."""
    def __init__(s, name, form, when=(), l=None, kind='', c=0): s.name, s.form, s.guard, s.l, s.kind, s.c = name, form, tuple(when), l, kind, c
    def after(s):
        r = list(s.guard)
        if s.l: i, a, b = s.l; x = V('l%d' % i); r += ([x - a] if a else []) + ([b - x] if b < 5 else [])
        return r
    def slack(s, BIG=BIG):
        """for the state before a step: what to add so that the line says nothing where it doesn't hold"""
        r = sum((-BIG * g for g in s.guard), E())
        if s.l: i, a, b = s.l; r = r + (BIG * (1 - V('_l%d_%d' % (i, a))) if a else 0) + (BIG * V('_l%d_%d' % (i, b + 1)) if b < 5 else 0)
        return r

def structure(M):
    """what is always true of the heads: (0/1 numbers that tell cases apart, forms >= 0 for the state before, the same as lines for the state after)"""
    bits, pre, post = {}, [], []; one = [(V('x%d' % i) - M.k * M.mul * V('p%d' % i)) for i in range(len(M.I))] + [V('p%d' % (i - 1)) - V('p%d' % i) for i in range(1, len(M.I))]
    one += [V(f) + V(M.last) - 1 for f in M.fs] + [V(H['v'](x)) + V('p%d' % H['i']) - 1 for H in M.H for x in (('h',) if H['kind'] == 'belt' else ('h', 'j'))]
    pre += [-x for x in one]; post += [(x, ()) for x in one]          # turns begin when the supply is in
    for H in M.H:
        v = H['v']; i = H['i']; l, b, t, f = V(v('l')), V(v('b')), V(v('t')), V(v('h')); one = (0, 1, True)
        for a in (4, 5): x = '_l%d_%d' % (i, a); bits[x] = one; pre += [l - a * V(x), a - 1 + (6 - a) * V(x) - l]
        if H['kind'] == 'belt':
            full, some, wet = V('_full%d' % i), V('_some%d' % i), V('_wet%d' % i); bits.update({k: one for x in (full, some, wet) for k in x}); W, Z, G, J, x = H['W'], H['Z'], H['G'], H['J'], V(v('e'))
            pre += [W * b - t, 5 * (b + 1 - f) - l, b - 3 * full, 5 * wet - l, t - f + full + 1 - wet, 3 * some - b, b - some, x - 1 - (J - 1) * (1 - some), t + Z - G * (b - 1) - x + 2 * J * (1 - some)]
            post += [(t - W * b, ()), (l - 5 * (b + 1 - f), ()), (1 - t, (2 - b, l - 1, f - 1)), (x - t - Z + G * (b - 1), (b - 1,)), (J - x, (-b,))]
        else:
            o, f = V(v('o')), V(v('j')); full = V('_full%d' % i); bits['_full%d' % i] = one
            one = sum((V(v('P%d_' % z)) for z in range(len(M.fronts(H)))), E()) - 1; pre += [one, -one]; post += [(one, ()), (-one, ())]
            pre += [o - 10 * full, 5 * (1 - f) + 5 * full - l]; post += [(l, (9 - o, f - 1))]
    return bits, pre, post

def subsets(xs): return [c for r in range(1, len(xs) + 1) for c in itertools.combinations(xs, r)]

def wrong_way(M, i, S, j):
    """flips of the gates beside unloader j that send the next item to a maker outside S although one in S would take it: a form, 1 for each"""
    b = [b for q, b, _ in M.U if q == j][0]; out = E()
    for x, dd in M.p.near[b]:
        if M.p.B[x].b not in GATES: continue
        for z in M.flips.values():
            to = {v: {c[2][0] for c in M.cases(i, x, dd) if c[2] and c[1].get(z) == v} for v in (0, 1)}
            for v in (0, 1):
                if to[v] and to[1 - v] and not to[v] & set(S) and to[1 - v] & set(S): out = out + (V(z) if v else 1 - V(z))
    return out

def above(M, i, H, m):
    """the makers that must be full before the head gives m anything"""
    cs = [c for x in M.front(H) for c in M.cases(i, *x) if c[2] and c[2][0] == m]
    return tuple(sorted(set.intersection(*[{x for x, b in c[0].items() if b} for c in cs]))) if cs else ()

def gated(M, i, m, only=None):
    """the makers behind gates of the unloaders beside m: an unloader takes a gate for empty, so it empties m into them"""
    out = set()
    for j, b, R in M.U:
        if i not in R: continue
        ms, gs = M.partners(i, b)
        if m in ms: out |= {c[2][0] for cs in gs for c in cs if c[2]}
    return out - {m}

def turns_before(M, i, H, m, full=()):
    """how many items the belt gives to others before one of m gets one, when only those in full have no room, as a form in the flips (0 if it isn't one)"""
    k, d = M.front(H)[0]; zs = list(M.flips); rows = []
    for v in itertools.product((0, 1), repeat=len(zs)):
        f = dict(zip(zs, v)); n = 0
        while n < 9:
            r = M.route(i, k, d, list(full), f)
            if r is None: return E()
            if r[0] in m: break
            n += 1; f = {**f, **{z: 1 - f[z] for z in r[1]}}
        rows.append((v, n))
    if all(n == 0 for _, n in rows) or any(n == 9 for _, n in rows): return E()
    A = np.array([(1,) + v for v, _ in rows], float); x, *_ = np.linalg.lstsq(A, np.array([n for _, n in rows], float), rcond=None)
    if abs(A @ x - np.array([n for _, n in rows])).max() > 1e-6: return E()
    return sum((round(float(c), 6) * V(M.flips[z]) for z, c in zip(zs, x[1:])), e(round(float(x[0]), 6)))

def template(M, cnt=2, gap=-2, eps=.2, joint=True, few=None, shift=0., de=.1, rich=1):
    """The lines and the constants to start from. When an inlet is jammed, what the line for S = all makers behind unloaders allows must lie
    below what the count allows. Each maker less in S gives gap items more. For several items: also sums of one part for each of two or more."""
    L0, k, T, mu = V('L'), M.k, M.T, M.mul; turn = {f: V(f) + V(M.last) for f in M.fs}; L = L0 - mu * sum((turn['f' + m] for m in M.M), E()); x0 = M.start(); R = [Line('top', L, kind='top')]; parts = []
    clock = {j: (V('k%d' % j) - 11 * turn['u%d' % j]) * (1 / 11) for j, _, _ in M.U}; tops = []
    for H in M.H:
        i, v = H['i'], H['v']; q = M.q[i]; tag = ' ' + M.I[i] if len(M.I) > 1 else ''; y = {m: q * V('n%d%s' % (i, m)) + mu * (V('w' + m) - turn['f' + m]) for m in M.M}; allm = sum(y.values(), E())
        full = M.C * q; base = cnt * q; one = k * mu; belt = H['kind'] == 'belt'; h = V(v('h')) + V('p%d' % i); j = None if belt else V(v('j')) + V('p%d' % i); owe = V(v('g')) + V('x%d' % i)
        pi = V(v('b')) + V(v('l')) + (0 if belt else V(v('o'))); t = V(v('t')) - (h if belt else j); D = M.N['direct'][M.I[i]]; only = [m for m in M.M if m not in D]
        near0 = base + q + 4 * one; low = near0 - 5 * one; jam = 8 * q + base - one * (H['W'] + 1) if belt else 10 * q + low
        R.append(Line('count' + tag, L - allm - q * pi - owe, l=(i, 0, 4), c=base + one))
        if belt: R += [Line('count%d' % a + tag, L - allm - q * pi + one * t, l=(i, a, 5), c=base + (q if a == 4 else 0)) for a in (4, 5)]
        else:                                             # what the near end holds counts for more: it can be given at once
            near = L - allm - q * V(v('b')) + one * t; R.append(Line('near' + tag, near, c=near0)); f, w = V(v('h')), V(v('j')); e10 = V(v('b')) - 10
            for n, g in (('1', (-f, w - 1)), ('2', (-f, -V(v('t')))), ('3', (w - 1, -V(v('t'))))): R.append(Line('jam ' + n + tag, near, (e10,) + g, c=low))     # still full after its turn: all behind it were full
        def fed(m, w, ab, name, kind):                    # weights w; the head pays for the turns until m gets something
            w = {x: w.get(x, 0) for x in M.M}; tot = mu * sum(w.values())
            if tot * (H['J'] if belt else 1) > q * 1.6 * max(1, sum(v for v in w.values() if v == 1)): return
            a = -sum((w[x] * y[x] for x in M.M), E()) + (tot * (V(v('e')) - h + (H['J'] - 1) * turns_before(M, i, H, {m}, ab)) if belt else -tot * h); key = (m, ab if belt else (), tuple(sorted(w.items())))
            if key in had: return
            had.add(key); R.append(Line(name + tag, L + a, kind=kind)); parts.append((i, name, a, 0, 0, (m,)))
        had = set()
        for m in D:
            ab = above(M, i, H, m); ga = tuple(sorted({y for x in (m,) + ab for y in gated(M, i, x)} - {m} - set(ab))); near = {x for j, b, r in M.U if i in r and m in M.partners(i, b)[0] for vv in M.N['U'][j]['give'][M.I[i]].values() for x in vv if x in only}
            for S in sorted({(m,), (m,) + ab, (m,) + ab + ga, tuple(dict.fromkeys((m,) + ab + tuple(sorted(near | set(ga))))), tuple(dict.fromkeys((m,) + tuple(sorted(near))))}):
                for ep in ((0, .1, .2) if belt else (.2, .4)) if rich else ((.1,) if belt else (.2, .4)): fed(m, {x: 1 if x in S else ep for x in M.M}, ab, 'D %s%s %.3g' % (m, '+' + ''.join(S[1:]) if S[1:] else '', ep), 'D')
        if not belt:                                      # the end goes round: S is a front and what its unloaders feed
            F = M.fronts(H); to = [{c[2][0] for c in M.cases(i, *f) if c[2]} for f in F]; wait = V(v('t')) - (V(v('j')) + V('p%d' % i))
            for x0_, ms in enumerate(to):
                for m in ms:
                    near = {x for j, b, r in M.U if i in r and m in M.partners(i, b)[0] for vv in M.N['U'][j]['give'][M.I[i]].values() for x in vv if x in only}
                    for S in {(m,), (m,) + tuple(sorted(near - {m}))}:
                        rest = [z for z in range(len(F)) if z != x0_ and not to[z] & set(S)]
                        for r in range(len(rest) + 1):
                            for X in itertools.combinations(rest, r):
                                xs = {z for f in X for z in to[f]} - set(S)
                                if q <= 2 * mu * len(xs): continue
                                ep = 2 * mu * len(S) / (q - 2 * mu * len(xs))
                                if ep > 1: continue
                                w = {z: 1 if z in S else ep if z in xs else 0 for z in M.M}; tot = mu * sum(w.values()); turns = E()
                                for last in range(len(F)): turns = turns + V(v('P%d_' % last)) * sum(1 for d in range(1, len(F)) for z in [(last + d) % len(F)] if d < ((x0_ - last) % len(F) or len(F)) and z in rest and z not in X)
                                a = -sum((w[z] * y[z] for z in M.M), E()) + tot * (2 * turns + wait - h); R.append(Line('R %s%s/%s' % (''.join(S), tag, ''.join(sorted(xs))), L + a, kind='R')); parts.append((i, 'R ' + m, a, 0, 0, (m,)))
        if rich > 1:                                      # every set S: the head pays for what it reaches, the clocks of the unloaders for the rest
            serve = {u: {x for vv in M.N['U'][u]['give'][M.I[i]].values() for x in vv} for u, _, r in M.U if i in r}; oth = {u: r[i] for u, _, r in M.U if i in r}; beside = {m: {u for u, b, r in M.U if i in r and m in M.partners(i, b)[0]} for m in M.M}
            F = None if belt else M.fronts(H); to = None if belt else [{c[2][0] for c in M.cases(i, *f) if c[2]} for f in F]; wait = E() if belt else V(v('t')) - (V(v('j')) + V('p%d' % i)); done = set()
            for S in subsets(M.M):
                ds = [m for m in S if m in D]; us = [m for m in S if m not in D]
                if not ds or few and few < len(S) < k - 1: continue
                near = [m for m in us if any(m in serve[u] for d in ds for u in beside[d])]
                for paid in {tuple(near), ()}:            # those among S that live on what a maker of S gets, and so on the head
                    for ep in (0, .1, .2) if belt else (0, .2, .4):
                        w = {x: 1 if x in S else ep for x in M.M}; tb = mu * (len(ds) + len(paid) + ep * (k - len(S)))
                        if tb * (H['J'] if belt else 1) > 1.3 * q * len(ds): continue
                        if belt: ab = set.intersection(*[set(above(M, i, H, m)) for m in ds]) - set(S); head = tb * (V(v('e')) - h + (H['J'] - 1) * turns_before(M, i, H, set(ds), tuple(sorted(ab))))
                        else:
                            own = [z for z in range(len(F)) if to[z] & set(ds)]; n = len(F); turns = E()
                            for last in range(n):
                                t_ = next(d for d in range(1, n + 1) if (last + d) % n in own) - 1; turns = turns + V(v('P%d_' % last)) * t_
                            head = tb * (2 * turns + wait - h)
                        rest = [m for m in us if m not in paid]
                        for who in itertools.product(*[[u for u in serve if m in serve[u]] for m in rest]):
                            a = -sum((w[m] * y[m] for m in M.M), E()) + head
                            for u in set(who): a = a + who.count(u) * mu * (clock[u] + (60 / 11) * V('r%d_%d' % (u, i)) + (60 / 11) * (1 + oth[u]) * wrong_way(M, i, S, u))
                            R.append(Line('M %s%s%s %.3g' % (''.join(S), '/' + ''.join(rest) if rest else '', tag, ep), L + a, kind='M'))
        tops.append(k * (full + mu * T) - full + (base + q + 2 * H['J'] * mu if belt else near0 + 2 * one))
        serve = {u: {x for vv in M.N['U'][u]['give'][M.I[i]].values() for x in vv} for u, _, r in M.U if i in r}; oth = {u: r[i] for u, _, r in M.U if i in r}
        for S in subsets(only):
            if few and few < len(S) < len(only): continue
            for who in itertools.product(*[[u for u in serve if m in serve[u]] for m in S]):
                for ep in ((0, eps) if eps else (0,)):
                    w = {m: 1 if m in S else ep for m in M.M}; tot = mu * sum(w.values()); share = {u: who.count(u) * tot / len(S) for u in set(who)}
                    a = -sum((w[m] * y[m] for m in M.M), E()) + sum((share[u] * (clock[u] + (60 / 11) * V('r%d_%d' % (u, i)) + (60 / 11) * (1 + oth[u]) * wrong_way(M, i, S, u)) for u in share), E())
                    c = (k - len(S)) * full * (1 - ep) + jam + gap * q * (len(only) - len(S)) + shift * q
                    n = ''.join(S) + tag + (' by ' + ''.join(map(str, who)) if len(serve) > 1 else ''); R.append(Line('S ' + n + (' +%.3g' % ep if ep else ''), L + a, c=c, kind='S'))
                    if not ep: parts.append((i, 'S ' + n, a, c, ep, S))
    R[0].c = max(tops); seen = set(); R = [l for l in R if not ((z := (tuple(sorted((a, round(b, 5)) for a, b in l.form.items() if a)), l.l, len(l.guard) and l.name)) in seen or seen.add(z))]
    if joint and len(M.I) > 1:
        for r in range(2, len(M.I) + 1):
            for its in itertools.combinations(range(len(M.I)), r):
                for ps in itertools.product(*[[p for p in parts if p[0] == i and (few is None or len(p[5]) == 1)] for i in its]):
                    c = min(p[3] for p in ps) + gap * max(M.q[i] for i in its) * (r - 1) * .5; R.append(Line('J ' + ' & '.join(p[1] for p in ps), L + sum((p[2] for p in ps), E()), c=c, kind='J'))
    for l in R: l.c = max(l.c, value(l.form, x0))
    return R

class Solver:
    def __init__(s, M, lines):
        M.big = 3. * M.k * (M.C + 8) * max(M.q); s.M, s.lines = M, lines; s.bits, s.base, facts = structure(M); s.facts = [Line('fact', f, g) for f, g in facts]
        s.names = list(M.vars) + list(s.bits); at = s.at = {v: k for k, v in enumerate(s.names)}; s.n = len(s.names)
        A = np.zeros((len(lines), s.n)); s.off = np.zeros(len(lines))
        for r, l in enumerate(lines):
            for k, v in (l.slack(M.big) - l.form).items():
                if k: A[r, at[k]] = v
                else: s.off[r] = v
        s.LA = A; s.setups = [s.setup(st) for st in M.steps]; s.never = {}
    def row(s, f, n, at):
        r = np.zeros(n)
        for k, v in f.items():
            if k: r[at[k]] = v
        return r, -f.get('', 0)
    def setup(s, st):
        names = s.names + list(st.aux); at = {v: k for k, v in enumerate(names)}; rng = {**s.M.vars, **s.bits, **st.aux}; n = len(names)
        fs = st.pre + s.base
        for v, f in st.post.items():                  # the new numbers stay in their ranges: they do in the print
            a, b, _ = s.M.vars[v]
            if any(f) and v != 'L' and v[0] not in 'gx': fs = fs + [f - a, b - f]
        rows = [s.row(f, n, at) for f in fs]
        rng['L'] = (rng['L'][0], 3 * s.lines[0].c, False)
        return at, n, np.array([rng[v][0] for v in names], float), np.array([rng[v][1] for v in names], float), np.array([rng[v][2] and (not getattr(s.M, 'frac', 0) or rng[v][1] - rng[v][0] <= s.M.frac) for v in names], int), np.array([r for r, _ in rows]), np.array([b for _, b in rows])
    def after(s, st, f):
        r = E({'': f.get('', 0)})
        for k, v in f.items():
            if k: r = r + v * (e(st.post[k]) if k in st.post else V(k))
        return r
    def model(s, i, c):
        """the states before step i that keep all lines, for HiGHS"""
        at, n, lo, hi, whole, A, b = s.setups[i]; LA = s.LA if n == s.n else np.hstack([s.LA, np.zeros((len(s.lines), n - s.n))]); R = csr_matrix(np.vstack([LA, A])); m = R.shape[0]; h = highspy.Highs(); h.silent(); lp = highspy.HighsLp()
        lp.num_col_, lp.num_row_ = n, m; lp.col_cost_ = np.zeros(n); lp.col_lower_, lp.col_upper_ = lo, hi; lp.row_lower_ = np.concatenate([-c - s.off, b]) - 1e-7; lp.row_upper_ = np.full(m, highspy.kHighsInf); lp.sense_ = highspy.ObjSense.kMaximize
        lp.a_matrix_.format_ = highspy.MatrixFormat.kRowwise; lp.a_matrix_.start_, lp.a_matrix_.index_, lp.a_matrix_.value_ = R.indptr, R.indices, R.data
        h.passModel(lp); h.setOptionValue('time_limit', 1e9); h.setOptionValue('mip_rel_gap', 1e-7); h.setOptionValue('threads', 1); return h
    def fits(s, i, c, x, extra, tol=2e-4):
        at, n, lo, hi, whole, A, b = s.setups[i]; w = whole.astype(bool); y = x.copy(); y[w] = np.round(y[w])
        return np.abs(x - y).max() < 1e-4 and (s.LA @ y[:s.n] >= -c - s.off - tol).all() and (A @ y >= b - tol).all() and all(r @ y >= g - tol for r, g in extra) and (y >= lo - tol).all() and (y <= hi + tol).all()
    def best(s, i, js, c):
        """for each line j of js: j, the greatest value of j after step i, given all lines with the constants c; a state that has it; the lines that
        the bound rests on (None: any)"""
        st = s.M.steps[i]; at, n, lo, hi, whole, A, b = s.setups[i]; lp = s.model(i, c); mip = free = None; idx = np.arange(n, dtype=np.int32); isint = [highspy.HighsVarType.kInteger if w else highspy.HighsVarType.kContinuous for w in whole]; out = []; S = highspy.HighsModelStatus; m = len(s.lines) + len(b)
        def ask(h, o, g):
            h.changeColsCost(n, idx, o)
            for r, x in g: nz = np.nonzero(r)[0].astype(np.int32); h.addRow(x - 1e-7, highspy.kHighsInf, len(nz), nz, r[nz])
            h.run(); r = h.getModelStatus(), np.array(h.getSolution().col_value), np.array(h.getSolution().row_dual)
            if g: h.deleteRows(len(g), np.arange(m, m + len(g), dtype=np.int32))
            return r
        for j in js:
            ln = s.lines[j] if j >= 0 else s.facts[-1 - j]; obj = s.after(st, ln.form); goal = c[j] if j >= 0 else 0.
            o, cc = s.row(obj, n, at); cc = -cc; g = [s.row(s.after(st, f), n, at) for f in ln.after()]
            status, x, dual = ask(lp, o, g)
            if status == S.kInfeasible:                   # for good, if it stays so when no line says anything
                if j not in s.never.setdefault(i, {}):
                    if free is None: free = s.model(i, np.full(len(s.lines), 1.2 * s.M.big))
                    s.never[i][j] = ask(free, o, g)[0] == S.kInfeasible
                out.append((j, -np.inf, None, [] if s.never[i][j] else None)); continue
            soft = o @ x + cc if status == S.kOptimal else np.inf
            if soft <= goal + 1e-5: out.append((j, soft, None, [int(r) for r in np.nonzero(np.abs(dual[:len(s.lines)]) > 1e-9)[0]])); continue
            if status == S.kOptimal and s.fits(i, c, x, g): out.append((j, soft, x, None)); continue        # whole numbers already
            if mip is None: mip = s.model(i, c); mip.changeColsIntegrality(n, idx, np.array(isint))
            for pre in ('choose', 'off'):
                mip.setOptionValue('presolve', pre); status, x, _ = ask(mip, o, g)
                if status == S.kInfeasible or status == S.kOptimal and s.fits(i, c, x, g): break
            if status == S.kInfeasible: out.append((j, -np.inf, None, None))
            elif status == S.kOptimal and s.fits(i, c, x, g): out.append((j, o @ x + cc, x, None))
            else: out.append((j, soft, 'only a bound: %s' % status, None))
        return [(j, v, {k: float(round(x[at[k]])) if whole[at[k]] else round(float(x[at[k]]), 7) for k in at} if isinstance(x, np.ndarray) else x, on) for j, v, x, on in out]

_S = None
def _init(M, lines):
    global _S; _S = Solver(M, lines)
def _job(a): i, js, c = a; return [(i,) + r for r in _S.best(i, js, c)]
def value(f, x): return sum(v * (x[k] if k else 1) for k, v in f.items())

def search(M, lines, rounds=200, verbose=False, pool=None, limit=None, seconds=300, work=None, skip=()):
    c = np.array([l.c for l in lines], float); c0 = c.copy(); limit = limit or 2 * c[0] + 1; t = time.time(); why = {}; n = len(M.steps); S = work[1] if work else None if pool else Solver(M, lines); one = work[0] if work and pool else _job if pool else lambda a: [(a[0],) + r for r in S.best(*a)]
    def run(jobs):
        by = {}
        for i, j, cc in jobs: by.setdefault(i, []).append(j)
        js = [(i, v[q:q + 60], cc) for i, v in by.items() for q in range(0, len(v), 60)]
        for r in (pool.map(one, js) if pool else map(one, js)): yield from r
    todo = {(i, j) for i, st in enumerate(M.steps) for j, l in enumerate(lines) if j not in skip and (set(l.form) | {k for w in l.after() for k in w}) & set(st.post)}; every = set(todo); rests = {}; pushed = {}; done = 0
    for r in range(rounds):
        new = c.copy(); pushed = {}; jobs = [(i, j, c) for i, j in sorted(todo)]; late = False
        for i, j, v, arg, on in run(jobs):
            done += 1; rests[i, j] = on
            if v > new[j] + 1e-4: new[j] = v; pushed[j] = (M.steps[i].name, arg)
            if time.time() - t > seconds: late = True; break
        if verbose: print('  round %d, %d jobs, %ds: %s' % (r, len(jobs), time.time() - t, ', '.join('%s %.1f->%.1f (%s)' % (lines[j].name, c[j], new[j], pushed[j][0]) for j in list(pushed)[:6]) + (' and %d more' % (len(pushed) - 6) if len(pushed) > 6 else '')), flush=True)
        why.update(pushed); out = dict(c=c, c0=c0, rounds=r, seconds=time.time() - t, why=why, jobs=done, last=pushed)
        if late: return dict(ok=False, note='time is up', **out)
        if not pushed:
            bad = [(i, j, v) for i, j, v, _, _ in run([(i, -1 - f, c) for i in range(n) for f in range(len(structure(M)[2]))]) if v > 1e-4]
            return dict(ok=not bad, note='facts broken: %s' % [(M.steps[i].name, structure(M)[2][-1 - j]) for i, j, _ in bad[:3]] if bad else '', **out)
        if max(new[j] for j in pushed) > limit: return dict(ok=False, note='%s ran away' % ', '.join(lines[j].name for j in pushed if new[j] > limit), **out)
        grow = new - c; up = {j for j in range(len(c)) if grow[j] > 1e-4}
        c = new + (0 if r < 3 else np.where(grow > 1e-4, np.maximum(1, grow * min(r - 2, 6) * .5), 0)); c[0] += 15 * (grow[0] > 1e-4)
        todo = {x for x in every if rests.get(x) is None or set(rests[x]) & up}        # a bound stays good while the lines it rests on stay
    return dict(ok=False, note='rounds are up', **out)

if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if a[0] != '-']; vb = '-v' in sys.argv; env = lambda k, d: float(os.environ.get(k, d))
    for b, n, d in load(A[:1]):
        if study(d)['class_'][0] != '3': continue
        its = A[1:] or list(net(d)['need'])
        for i in [[x] for x in its] if '-1' in sys.argv else [its]:
            M = Model(d, i); T = template(M, env('CNT', 2), env('GAP', 0), env('EPS', .2), few=int(env('FEW', 0)) or None, shift=env('SHIFT', 0), de=env('DE', .1), rich=env('RICH', 1)); print(n, i, '%d steps, %d lines' % (len(M.steps), len(T)), flush=True)
            with ProcessPoolExecutor(int(env('CPUS', 4)), initializer=_init, initargs=(M, T)) as pool: r = search(M, T, verbose=vb, pool=pool, seconds=env('SEC', 50))
            print(n, '+'.join(i), 'KEPT' if r['ok'] else 'NOT KEPT ' + r['note'], 'after %d rounds, %d jobs, %ds' % (r['rounds'], r['jobs'], r['seconds']))
            for j, l in enumerate(T): print('    %-22s %.1f from %.1f' % (l.name, r['c'][j], r['c0'][j]) + (' : %s %s' % r['last'][j] if not r['ok'] and j in r['last'] else ''))
            sys.stdout.flush()
