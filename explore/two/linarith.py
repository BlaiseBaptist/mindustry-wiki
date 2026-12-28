# From claude/bend-fable-whole (explore/fable-whole/fourruns/linarith.py at 22aa761), with whole weights where they can be had.
# Linear arithmetic for the generator: parse "a + 79 <= c + 40*(x + 1)", render it as a Bend
# type, and build a T.lin call whose hypotheses are repeated as often as the proof needs.
import re
from fractions import Fraction

TOK = re.compile(r'\s*(\d+|[A-Za-z_][A-Za-z_0-9]*|[+*()])')

def parse(s):
    toks = TOK.findall(s)
    if ''.join(toks) != s.replace(' ', ''):
        raise ValueError('cannot read: ' + s)
    pos = [0]
    def peek(): return toks[pos[0]] if pos[0] < len(toks) else None
    def take():
        t = toks[pos[0]]; pos[0] += 1; return t
    def expr():
        e = term()
        while peek() == '+':
            take(); e = ('+', e, term())
        return e
    def term():
        t = take()
        if t == '(':
            e = expr(); assert take() == ')'; return e
        if t.isdigit():
            if peek() == '*':
                take(); return ('*', int(t), term())
            return ('k', int(t))
        return ('v', t)
    e = expr()
    assert pos[0] == len(toks), s
    return e

def nat(e, atoms=None):
    atoms = atoms or {}
    if isinstance(e, str): e = parse(e)
    if e[0] == 'k': return '%dn' % e[1]
    if e[0] == 'v': return atoms.get(e[1], e[1])
    if e[0] == '+': return 'Nat.add(%s, %s)' % (nat(e[1], atoms), nat(e[2], atoms))
    return 'Nat.mul(%dn, %s)' % (e[1], nat(e[2], atoms))

def le(a, b=None, atoms=None):
    if b is None: a, b = a.split('<=')
    return 'Le(%s, %s)' % (nat(a.strip(), atoms), nat(b.strip(), atoms))

def coefs(e, out=None, k=1):
    out = {} if out is None else out
    if e[0] == 'k': out[1] = out.get(1, 0) + k * e[1]
    elif e[0] == 'v': out[e[1]] = out.get(e[1], 0) + k
    elif e[0] == '+': coefs(e[1], out, k); coefs(e[2], out, k)
    else: coefs(e[2], out, k * e[1])
    return out

def names(e, out):
    if e[0] == 'v' and e[1] not in out: out.append(e[1])
    elif e[0] == '+': names(e[1], out); names(e[2], out)
    elif e[0] == '*': names(e[2], out)

def claim(e, idx):
    if e[0] == 'k': return 'T.K{%dn}' % e[1]
    if e[0] == 'v': return 'T.V{%dn}' % idx[e[1]]
    if e[0] == '+': return 'T.Plus{%s, %s}' % (claim(e[1], idx), claim(e[2], idx))
    return 'T.Times{%dn, %s}' % (e[1], claim(e[2], idx))

def solve(rows, rhs):
    # find x >= 0 with rows . x >= rhs (one row per atom), exact, smallest sum; two-phase simplex, Bland's rule
    m, n = len(rows), len(rows[0]) if rows else 0
    A = []; b = []
    for r, g in zip(rows, rhs):
        row = [Fraction(v) for v in r] + [Fraction(0)] * m
        A.append(row); b.append(Fraction(g))
    for i in range(m):
        A[i][n + i] = Fraction(-1)
        if b[i] < 0:
            A[i] = [-v for v in A[i]]; b[i] = -b[i]
    N = n + m
    for i in range(m):
        for k in range(m): A[k].append(Fraction(1 if k == i else 0))
    basis = [N + i for i in range(m)]
    def run(cost, allowed):
        while True:
            red = list(cost)
            for i, bi in enumerate(basis):
                if cost[bi] != 0:
                    c = cost[bi]
                    for j in range(len(red)): red[j] -= c * A[i][j]
            ent = next((j for j in range(allowed) if red[j] < 0 and j not in basis), None)
            if ent is None: return
            best = None
            for i in range(m):
                if A[i][ent] > 0:
                    ratio = b[i] / A[i][ent]
                    if best is None or ratio < best[0] or (ratio == best[0] and basis[i] < basis[best[1]]): best = (ratio, i)
            if best is None: raise ValueError('unbounded')
            i = best[1]; piv = A[i][ent]
            A[i] = [v / piv for v in A[i]]; b[i] /= piv
            for k in range(m):
                if k != i and A[k][ent] != 0:
                    f = A[k][ent]
                    A[k] = [u - f * v for u, v in zip(A[k], A[i])]; b[k] -= f * b[i]
            basis[i] = ent
    run([Fraction(0)] * N + [Fraction(1)] * m, N + m)
    if any(bi >= N and b[i] != 0 for i, bi in enumerate(basis)): return None
    for i, bi in enumerate(basis):
        if bi >= N:
            j = next((j for j in range(N) if A[i][j] != 0), None)
            if j is not None:
                piv = A[i][j]; A[i] = [v / piv for v in A[i]]; b[i] /= piv
                for k in range(m):
                    if k != i and A[k][j] != 0:
                        f = A[k][j]; A[k] = [u - f * v for u, v in zip(A[k], A[i])]; b[k] -= f * b[i]
                basis[i] = j
    run([Fraction(1)] * n + [Fraction(0)] * (m + m), N)
    x = [Fraction(0)] * n
    for i, bi in enumerate(basis):
        if bi < n: x[bi] = b[i]
    return x

def whole(rows, rhs, x):
    """Whole weights if they can be had: round one up, solve for the rest, and so on."""
    low = [Fraction(0)] * len(x)
    for _ in range(3 * len(x)):
        i = next((i for i, v in enumerate(x) if v.denominator != 1), None)
        if i is None: return x
        low[i] = Fraction(-(-x[i].numerator // x[i].denominator))
        rest = solve(rows, [g - sum(r * v for r, v in zip(row, low)) for row, g in zip(rows, rhs)])
        if rest is None: return x
        x = [a + b for a, b in zip(low, rest)]
    return x

def lin_flat(goal, hyps, atoms=None):
    """goal: 'a <= b'; hyps: list of ('a <= b', proof term). Returns a Bend proof of le(goal)."""
    atoms = atoms or {}
    ga, gb = [parse(t.strip()) for t in goal.split('<=')]
    hs = [([parse(t.strip()) for t in h.split('<=')], p) for h, p in hyps]
    order = []
    names(ga, order); names(gb, order)
    for (a, b), p in hs: names(a, order); names(b, order)
    keys = [1] + order
    g = coefs(ga); coefs(gb, g, -1)
    rows = []
    ds = []
    for (a, b), p in hs:
        d = coefs(b); coefs(a, d, -1); ds.append(d)   # b - a >= 0
    # need: sum x_i * d_i[v] >= g[v] ... goal a <= b follows if a - b <= sum x_i (a_i - b_i) coefficientwise,
    # i.e. sum x_i (b_i - a_i)[v] <= (b - a)[v] for every atom and the constant.
    rows = [[-d.get(k, 0) for d in ds] for k in keys]
    rhs = [g.get(k, 0) for k in keys]
    x = solve(rows, rhs) if hs else ([] if all(v <= 0 for v in rhs) else None)
    if x is None: raise ValueError('lin: does not follow: %s from %s' % (goal, [h for h, p in hyps]))
    x = whole(rows, rhs, x)
    # when folded, every claim once does
    if len(set(x)) > 1 and all(sum(row) >= g0 for row, g0 in zip(rows, rhs)): x = [Fraction(1)] * len(hs)
    if any(v.denominator != 1 for v in x):
        from math import lcm
        k = 1
        for v in x: k = lcm(k, v.denominator)
        x = [v * k for v in x]
        for row, g0 in zip(rows, rhs):
            if sum(r * v for r, v in zip(row, x)) < g0: raise ValueError('lin: fractional weights for ' + goal)
    idx = {v: i for i, v in enumerate(order)}
    used = []
    for ((a, b), p), w in zip(hs, x):
        for _ in range(int(w)): used.append((a, b, p))
    cl = 'T.Claim{%s, %s}' % (claim(ga, idx), claim(gb, idx))
    hl = '[' + ', '.join('T.Claim{%s, %s}' % (claim(a, idx), claim(b, idx)) for a, b, p in used) + ']'
    xs = '[' + ', '.join(atoms.get(v, v) for v in order) + ']'
    fs = 'Unit{}'
    for a, b, p in reversed(used): fs = '(%s, %s)' % (p, fs)
    return 'T.lin(%s, %s, %s, %s, {==})' % (cl, hl, xs, fs)

def tree(d, order):
    e = None
    for k in order:
        c = d.get(k, 0)
        if c <= 0: continue
        t = ('v', k) if c == 1 else ('*', c, ('v', k))
        e = t if e is None else ('+', e, t)
    c = d.get(1, 0)
    if c > 0 or e is None:
        t = ('k', c)
        e = t if e is None else ('+', e, t)
    return e

def show(e):
    if e[0] == 'k': return str(e[1])
    if e[0] == 'v': return e[1]
    if e[0] == '+': return show(e[1]) + ' + ' + show(e[2])
    return '%d*(%s)' % (e[1], show(e[2]))

def lin(goal, hyps, atoms=None, width=3):
    """Like lin_flat, but in steps of at most `width` hypotheses: the kernel runs out of fuel on long ones."""
    atoms = atoms or {}
    ga, gb = [parse(t.strip()) for t in goal.split('<=')]
    hs = [([parse(t.strip()) for t in h.split('<=')], h, p) for h, p in hyps]
    order = []
    names(ga, order); names(gb, order)
    for (a, b), h, p in hs: names(a, order); names(b, order)
    keys = [1] + order
    g = coefs(ga); coefs(gb, g, -1)
    ds = []
    for (a, b), h, p in hs:
        d = coefs(b); coefs(a, d, -1); ds.append(d)
    rows = [[-d.get(k, 0) for d in ds] for k in keys]
    rhs = [g.get(k, 0) for k in keys]
    x = solve(rows, rhs) if hs else ([] if all(v <= 0 for v in rhs) else None)
    if x is None: raise ValueError('lin: does not follow: %s from %s' % (goal, [h for h, p in hyps]))
    x = whole(rows, rhs, x)
    if any(v.denominator != 1 for v in x):
        from math import lcm
        k = 1
        for v in x: k = lcm(k, v.denominator)
        x = [v * k for v in x]
        for row, g0 in zip(rows, rhs):
            if sum(r * v for r, v in zip(row, x)) < g0: raise ValueError('lin: fractional weights for ' + goal)
    used = []
    for ((a, b), h, p), w in zip(hs, x):
        for _ in range(int(w)): used.append((a, b, h, p))
    if len(used) <= width:
        return lin_flat(goal, [(h, p) for a, b, h, p in used], atoms)
    # fold: acc is an inequality (text, proof)
    def sides(a, b):
        l = coefs(a); r = coefs(b)
        for k in set(l) | set(r):
            m = min(l.get(k, 0), r.get(k, 0))
            l[k] = l.get(k, 0) - m; r[k] = r.get(k, 0) - m
        return l, r
    acc_l, acc_r = coefs(used[0][0]), coefs(used[0][1])
    acc_text, acc_proof = used[0][2], used[0][3]
    i = 1
    while i < len(used):
        group = used[i:i + width - 1]
        i += width - 1
        for a, b, h, p in group:
            coefs(a, acc_l); coefs(b, acc_r)
        for k in set(acc_l) | set(acc_r):
            m = min(acc_l.get(k, 0), acc_r.get(k, 0))
            acc_l[k] = acc_l.get(k, 0) - m; acc_r[k] = acc_r.get(k, 0) - m
        new_text = show(tree(acc_l, order)) + ' <= ' + show(tree(acc_r, order))
        if i >= len(used):
            return lin_flat(goal, [(acc_text, acc_proof)] + [(h, p) for a, b, h, p in group], atoms)
        proof = lin_flat(new_text, [(acc_text, acc_proof)] + [(h, p) for a, b, h, p in group], atoms)
        acc_text, acc_proof = new_text, '{%s : %s}' % (proof, le(new_text, atoms=atoms))
    return lin_flat(goal, [(acc_text, acc_proof)], atoms)

if __name__ == '__main__':
    print(le('d1 + 79 <= c + 40*(x + 1)'))
    print(lin('vo <= vq', [('vo <= vp + v1', 'f1'), ('v1 <= v0 + vw', 'f2'), ('vp + vs <= vr + 32', 'f3'),
                           ('vw + 32 <= vs', 'f4'), ('vr + v0 <= vq', 'f5'), ('vo <= 99', 'unused')]))
