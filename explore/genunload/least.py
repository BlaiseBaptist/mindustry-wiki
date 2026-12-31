"""The least constants that every step keeps, from the empty print upwards. usage: least.py [-v] [-1] name [item...]
Raising a constant only allows more states, so there is a least answer, and it lies below any other. If it runs away, lines of these
directions have no constants at all. To get there fast: for each line keep the step and the whole numbers of the state that push it
furthest (its pusher); one LP then lets all lines rise together as far as these pushers carry them; then look for better pushers.
That never goes above the least answer. Floating point, not proved."""
from lines import *

class Rise:
    def __init__(s, M, lines): s.M, s.S, s.L = M, Solver(M, lines), lines; s.n = len(lines)
    def lp(s, push, floor, cap, here=False):
        """push: line -> (step, state). The greatest constants that these pushers carry; a line without one stays at its floor.
        With here: what each pusher gives while all constants are those of floor."""
        S = s.S; n = s.n; h = highspy.Highs(); h.silent(); inf = highspy.kHighsInf; R, B = [], []; k = n; lo, hi = [], []
        for j, (i, x) in push.items():
            at, nv, l0, h0, whole, A, b = S.setups[i]; st = s.M.steps[i]; y = np.array([x[v] for v in at]); w = whole.astype(bool); y[w] = np.round(y[w]); free = np.nonzero(~w)[0]; fix = np.where(w, y, 0.); m = len(free)
            def put(r, g, c=()):                          # r . x >= g, with constants added
                R.append((np.concatenate([[q for q, _ in c], k + free[r[free] != 0] * 0 + np.nonzero(r[free])[0]]).astype(np.int32), np.concatenate([[v for _, v in c], r[free][r[free] != 0]]))); B.append(g - r @ fix)
            LA = S.LA if nv == S.n else np.hstack([S.LA, np.zeros((n, nv - S.n))])
            for q, l in enumerate(s.L):
                if holds(l, x): put(LA[q], -S.off[q] + 1e-6 - (floor[q] if here else 0), () if here else [(q, 1.)])
            for r, g in zip(A, b):
                if r[free].any(): put(r, g)
            for f in s.L[j].after():
                r, g = S.row(S.after(st, f), nv, at)
                if r[free].any(): put(r, g)
            o, cc = S.row(S.after(st, s.L[j].form), nv, at); put(o, cc + 1e-6, [(j, -1.)]); lo += list(l0[free]); hi += list(h0[free]); k += m
        up = np.array([cap * (1 + here) if j in push else floor[j] for j in range(n)]); dn = np.array([-1e6 if j in push else min(floor[j], cap) for j in range(n)])
        lp = highspy.HighsLp(); lp.num_col_, lp.num_row_ = k, len(B); lp.col_cost_ = np.concatenate([np.ones(n), np.zeros(k - n)]); lp.col_lower_ = np.concatenate([dn, lo]); lp.col_upper_ = np.concatenate([up, hi]); lp.row_lower_ = np.array(B, float); lp.row_upper_ = np.full(len(B), inf); lp.sense_ = highspy.ObjSense.kMaximize
        lp.a_matrix_.format_ = highspy.MatrixFormat.kRowwise; lp.a_matrix_.start_ = np.concatenate([[0], np.cumsum([len(i) for i, _ in R])]).astype(np.int32); lp.a_matrix_.index_ = np.concatenate([i for i, _ in R]); lp.a_matrix_.value_ = np.concatenate([v for _, v in R])
        h.passModel(lp); h.run()
        return np.array(h.getSolution().col_value)[:n] if h.getModelStatus() == highspy.HighsModelStatus.kOptimal else None

def holds(l, x): return all(abs(value(g, x)) < 1e-6 for g in l.guard) and (not l.l or l.l[1] <= x['l%d' % l.l[0]] <= l.l[2])

def least(M, lines, pool=None, seconds=60, verbose=False, cap=None, hop=.5):
    t = time.time(); x0 = M.start(); R = Rise(M, lines); S = R.S; n = len(lines); low = -1.2 * M.k * (M.C + 6) * max(M.q); cap = cap or 1.7 * M.k * (M.C + 8) * max(M.q)
    S.lines[0].c = cap; floor = np.array([value(l.form, x0) if holds(l, x0) else low for l in lines], float); c = floor.copy(); push = {}; done = soft = r = 0; note = ''
    every = {(i, j) for i, st in enumerate(M.steps) for j, l in enumerate(lines) if (set(l.form) | {k for w in l.after() for k in w}) & set(st.post)}; todo = set(every); rests = {}; ran = []; at = 0; ns = len(M.steps); part = max(8, ns // 8)
    while True:
        by = {}; found = {}
        wait = {}
        for i, j in todo:
            if c[j] < cap - 1: wait.setdefault(i, []).append(j)
        now = sorted(wait, key=lambda i: (i - at) % ns)[:part]; at = now[-1] + 1 if now else 0; by = {i: wait[i] for i in now}
        todo = {z for z in todo if z[0] not in by}            # a line that ran away says nothing any more
        jobs = [(i, js[a:a + 40], c) for i, js in by.items() for a in range(0, len(js), 40)]; late = False
        for rs in (pool.map(_job_, jobs) if pool else map(lambda a: [(a[0],) + z for z in S.best(*a)], jobs)):
            for i, j, v, arg, on in rs:
                done += 1; rests[i, j] = on
                if v <= c[j] + 1e-3: continue
                if not isinstance(arg, dict): soft += 1; floor[j] = max(floor[j], v if v < cap else c[j] + 1); found.setdefault(j, (floor[j], None, None)); continue
                if j not in found or v > found[j][0]: found[j] = (v, i, arg)
            if time.time() - t > seconds: late = True; break
        out = dict(c=c, rounds=r, seconds=time.time() - t, jobs=done, soft=soft, why={j: (M.steps[i].name, a) for j, (i, a) in push.items()}, ran=ran)
        if late or time.time() - t > hop * seconds:       # near the end it creeps: try a little above, by the plain search
            for up in (.3, 1., .1):
                left = seconds - (time.time() - t)
                if left < 3 or 0 in ran: break
                for j, l in enumerate(lines): l.c = min(cap, c[j] + up * min(M.q) * (j > 0) + (j == 0) * up * max(M.q))
                z = search(M, lines, pool=pool, seconds=left * .6, limit=cap - 2, work=(_job_, S), skip={j for j in range(1, n) if c[j] >= cap - 1})
                if z['ok']: return dict(ok=True, note='(least values: at least top %.1f)' % c[0], **{**out, 'c': z['c'], 'jobs': done + z['jobs'], 'seconds': time.time() - t})
            return dict(ok=None, note='time is up', **out)
        if not found and todo: continue
        if not found:
            if r == 0: return dict(ok=None, note='the start is forbidden: a mistake', **out)
            fs = [z for a in range(len(M.steps)) for z in [(M.steps[a].name, dict(S.facts[-1 - j].form)) for j, v, _, _ in S.best(a, [-1 - f for f in range(len(S.facts))], c) if v > 1e-3]]
            return dict(ok=not fs, note='facts broken %s' % fs[:2] if fs else '', **out)
        for j, (v, i, a) in found.items():
            if i is None: push.pop(j, None)
            else: push[j] = (i, a)
        r += 1; new = np.maximum(c, floor); act = {j: push[j] for j in found if j in push}
        while act:                                        # only lines that rise strictly may move, or lines could lift each other for nothing
            z = R.lp(act, new, cap)
            if z is None: note = 'LP failed'; break
            new = np.maximum(new, z); old = {j: p for j, p in push.items() if new[j] < cap - 1}
            z = R.lp(old, new, cap, here=True) if old else None
            act = {j: old[j] for j in old if z[j] > new[j] + 1e-3} if z is not None else {}
        for j, (v, _, _) in found.items(): new[j] = max(new[j], min(v, cap))
        if verbose: print('  round %d %ds, %d jobs: %d lines pushed %s; top %.1f' % (r, time.time() - t, len(todo), len(found), ', '.join('%s %.1f->%.1f (%s)' % (lines[j].name, c[j], new[j], M.steps[i].name if i is not None else 'bound') for j, (v, i, a) in list(found.items())[:4]), new[0]), flush=True)
        up = {j for j in range(n) if new[j] > c[j] + 1e-6}; c = new; ran = [j for j in range(n) if c[j] >= cap - 1]
        for j in ran: push.pop(j, None); floor[j] = cap
        if 0 in ran: return dict(ok=False, note='no constants', **{**out, 'c': c, 'ran': ran, 'why': {j: (M.steps[i].name, a) for j, (i, a) in push.items()}})
        todo |= {z for z in every if (rests[z] is None if z in rests else False) or set(rests.get(z) or ()) & up}

_S = None
def _init_(M, lines):
    global _S; _S = Solver(M, lines)
def _job_(a): i, js, c = a; return [(i,) + r for r in _S.best(i, js, c)]

if __name__ == '__main__':
    A = [a for a in sys.argv[1:] if a[0] != '-']; vb = '-v' in sys.argv; env = lambda k, d: float(os.environ.get(k, d))
    for b, n, d in load(A[:1]):
        if study(d)['class_'][0] != '3': continue
        its = A[1:] or list(net(d)['need'])
        for i in [[x] for x in its] if '-1' in sys.argv else [its]:
            M = Model(d, i); T = template(M, eps=env('EPS', .2), few=int(env('FEW', 0)) or None, de=env('DE', .1), rich=env('RICH', 1)); print(n, i, '%d steps, %d lines' % (len(M.steps), len(T)), flush=True)
            M.frac = env('FRAC', 5); T[0].c = 1.7 * M.k * (M.C + 8) * max(M.q); cpus = int(env('CPUS', 4))
            with ProcessPoolExecutor(cpus, initializer=_init_, initargs=(M, T)) as pool: r = least(M, T, pool=pool if cpus > 1 else None, verbose=vb, seconds=env('SEC', 50), hop=env('HOP', .5))
            print(n, '+'.join(i), {True: 'KEPT', False: 'NOT KEPT', None: 'OPEN'}[r['ok']], r['note'], 'after %d rounds, %d jobs (%d only bounds), %ds' % (r['rounds'], r['jobs'], r['soft'], r['seconds']))
            for j, l in enumerate(T): print('    %-22s %.1f : %s' % (l.name, r['c'][j], 'dropped' if j in r['ran'] and j else r['why'].get(j, ('start', ''))[0]), r['why'][j][1] if j == 0 and not r['ok'] and j in r['why'] else '')
            sys.stdout.flush()
