"""The invariant of INVARIANT.md on the short machine (a test, not a proof).
usage: ghost.py runs seed seconds ticks [near]     whole runs; near: both supplies 0 to 6 % over the use, in steps of 1/1000
       ghost.py tick seed seconds                  one tick from made-up states that satisfy the invariant, mostly at its edge
A name of BREAK in the environment spoils one number, to see the test fail: jam, full, base, wait, even."""
import sys, random, time, os
from mini import *
from compare import case, machine
V, W = FAST - 100, SLOW - 100
BREAK = os.environ.get('BREAK', '')
PER = (40, 20); FULL = (1240, 699)
if BREAK == 'full': FULL = (1100, 560)
HOLD = (17, 17, 13)                  # what a silicon waiting in A, C, B counts
EVEN = BREAK == 'even'               # both smelters of belt 4 weigh the same, as a first try had it
class G(P185):
    """Ghosts. cc: per oven, at least so many more steps before the one that ends the craft. es: per belt, the visits each item needs
    at most to the end. far: the last deadline of an outlet belt, which also runs down while the belt is empty. g: the credit of a
    feed in m-ths of a tick's work; the request takes L of them a tick, L <= 3 m."""
    def extra(s):
        s.cc = {i: 39 for i in s.OVENS}; s.g = [0, 0]; s.es = {k: [] for k in (3, 4, 8, 9)}; s.far = {3: 0, 4: 0}; s.D = 0
    def roll(s, k):
        if k not in s.es: return super().roll(k)
        n = len(s.belt[k].b); r = super().roll(k); out = n - len(s.belt[k].b); es = s.es[k]; c = 12 if k in s.far else 5
        nd = []
        for e in es[out:]: nd.append(max(e - 1, 0) if not nd else max(max(e - 1, 0), nd[-1] + c))
        s.es[k] = nd
        if k in s.far: s.far[k] = max(s.far[k] - 1, 0)
        return r
    def put(s, k, item, side):
        ok = super().put(k, item, side)
        if ok and k in s.far:
            e = max(15 if side else 29, s.far[k] + 12); s.es[k].append(e); s.far[k] = e
        return ok
    def cook(s, i, fire):
        o = s.ov[i]; coal = o.coal; super().cook(i, fire)
        if o.coal < coal:
            assert s.cc[i] == 0, 'a craft ended early'
            s.cc[i] = 39
        elif s.worked[i]: s.cc[i] = max(s.cc[i] - 1, 0)
        if not s.worked[i]:
            y = [s.x(f) + sum(s.worked.values()) for f in (0, 1)]
            if not (y[0] * s.m + s.g[0] <= FULL[0] * s.m or y[1] * s.m + s.g[1] <= FULL[1] * s.m): s.bad.append(('idle but rich', i, y, s.g))
    def x(s, f): return PER[f] * (sum(o.coal if f == 0 else o.sand for o in s.ov.values()) + len(s.belt[8 + f].b)) + sum(s.cc.values())
    def fed(s):
        for f in (0, 1):
            k = 8 + f; c = s.placed[f]; g = s.g[f] + s.L; es = s.es[k]
            if c:
                es = [min(e, 8 - 5 * (len(es) - 1 - j)) for j, e in enumerate(es)]
                for _ in range(c): es.append(max(13, es[-1] + 5) if es else 13); g = max(g - s.m * PER[f], 0)
            s.es[k] = es; s.g[f] = min(g, 5 * s.m * PER[f])
    def tick(s):
        s.bad = []; a = [s.x(f) * s.m + s.g[f] for f in (0, 1)]; super().tick(); w = 3 - len(s.idle)
        for f in (0, 1):
            b = s.x(f) * s.m + s.g[f]
            if not (a[f] + s.L <= b + s.m * w or b > FULL[f] * s.m): s.bad.append(('line', f, a[f], b, w))
        s.D = max(0, s.D + s.L - s.m * w)
    def rest(s, f):
        es = s.es[8 + f]; r = max([0] + [es[-1] - 7]) if es else 0; q = s.m * PER[f]
        return s.g[f] <= 5 * q and (s.g[f] + r * s.L <= 5 * q or FULL[f] + 1 + 3 * r <= s.x(f) + 5 * PER[f] - (400 if BREAK == 'jam' else 0))
    def outs(s):
        o = s.ov; bad = []
        for k, own in ((3, (0,)), (4, (1, 2))):
            T = s.far[k]; w = sum(HOLD[i] * o[i].made for i in own); first, second = (s.cc[0], 39) if k == 3 else (s.cc[1], s.cc[2])
            left = 4 * first + 4 * second if EVEN else 5 * first + 3 * second
            if not 8 * (w + T) <= (20 if BREAK == 'base' else 232) + left: bad.append(('out', k, w, T, first, second))
            psi = s.clock % 5
            for i in own:
                if o[i].made and not T + psi >= (0 if BREAK == 'wait' else 8 if i == 2 else 17): bad.append(('wait', i, T, psi))
        return bad
    def check(s):
        bad = s.bad + s.outs()
        for f in (0, 1):
            if not s.rest(f): bad.append(('rest', f, s.es[8 + f], s.g[f] / s.m, s.x(f)))
            if s.g[f] * s.unit[f] > s.m * PER[f] * s.lev[f]: bad.append(('credit', f))
        for k in s.es:
            v, c = (W, 12) if k in s.far else (V, 5); n = len(s.es[k])
            for j, (e, (_, p)) in enumerate(zip(s.es[k], s.belt[k].b)):
                if p + e * v < ONE: bad.append(('pos', k, e, p))
                if j and s.es[k][j] < s.es[k][j - 1] + c: bad.append(('gap', k, s.es[k]))
            if n and k in s.far and s.es[k][-1] > s.far[k]: bad.append(('far', k))
            if n and k in (8, 9) and s.es[k][-1] > 22: bad.append(('roof', k, s.es[k]))
        return bad
def ghost(c):
    m = machine(c, G); m.L, m.m = 2 * c['ask'][0], 3 * (c['ask'][1] + 1); return m
def near(rng, c):
    a, b = c['ask']; c['rates'] = [(a * f * (1000 + rng.randint(0, 60)), 1000 * (b + 1) - 1) for f in (1, 2)]; return c
def made_up(rng):
    "a state with the invariant, near its edge, or None"
    c = case(rng, 1, True, rng.random() < .5); s = ghost(c); s.warm = True
    hot = lambda lo, hi: rng.choice([lo, hi, rng.randint(lo, hi), min(hi, lo + 1), max(lo, hi - 1)])
    for i, o in s.ov.items():
        o.coal, o.sand, o.turn = hot(0, 10), hot(0, 10), rng.randint(0, 6); s.cc[i] = r = rng.choice([0, 1, 2, 39, 38, 37, 36, 30, rng.randint(0, 39)])
        o.made = rng.choice([0, 0, 1, 1, 2, 3, 4])
        o.p = 39 - r if s.full == 40 else max(0, ONE - (r + 1) * s.gain - rng.choice([0, 1000, 999999]) - 200 * r) if r < 39 else 0
    s.clock = rng.randint(0, 19)
    for k, b in s.belt.items():
        if k not in s.es: continue
        v, g, end = (W, 12, 29) if k in s.far else (V, 5, 13); n = rng.randint(0, 3); es = []
        if n:
            e = rng.randint(0, 6) if n == 3 else rng.randint(0, 12)
            for j in range(n):
                es.append(e); e += g + rng.choice([0, 0, 1, 2, 5])
            if k in (8, 9) and es[-1] > 22: return None
            if k in s.far and es[-1] > 41: return None
        s.es[k] = es; pos = []
        for e in es:
            p = max(0, ONE - e * v + rng.choice([0, 0, 50, v // 2]) if e else ONE)
            pos.append(min(p, ONE if not pos else max(0, pos[-1] - GAP) if pos[-1] - GAP >= ONE - e * v else ONE))
        it = {8: 'c', 9: 's'}.get(k, 'i'); b.b = [(it, p) for p in pos]; b.low = min(pos) if pos else ONE; b.nap = 0 if pos else rng.randint(0, 59)
        if k in s.far: s.far[k] = max(es[-1] if es else 0, rng.choice([0, 5, 9, 17, 18, 29]) if not es else 0)
    for f in (0, 1):
        q = s.m * PER[f]; s.g[f] = rng.choice([0, 5 * q, max(0, 5 * q - s.L), rng.randint(0, 5 * q)])
        if not s.rest(f):
            es = s.es[8 + f]; r = max(0, es[-1] - 7) if es else 0; s.g[f] = 5 * q - r * s.L
            if s.g[f] < 0: return None
        s.lev[f] = -(-s.g[f] * s.unit[f] // q)
        if s.lev[f] > 5 * s.unit[f]: return None
    return s if not s.outs() else None
if __name__ == '__main__':
    mode, seed, secs = sys.argv[1], int(sys.argv[2]), float(sys.argv[3]); rng = random.Random(seed); t0 = time.time(); n = bad = 0; D = 0; tried = 0
    while time.time() - t0 < secs:
        if mode == 'runs':
            c = case(rng, int(sys.argv[4]), n % 2 == 0, n % 3 == 0)
            if len(sys.argv) > 5: near(rng, c)
            s = ghost(c); w = None
            for t in range(c['ticks']):
                s.tick(); w = s.check()
                if w: break
            D = max(D, s.D / s.m)
        else:
            tried += 1; s = made_up(rng)
            if s is None: continue
            before = (dict(s.cc), {k: list(v) for k, v in s.es.items()}, dict(s.far), [g / s.m for g in s.g], [[o.coal, o.sand, o.made] for o in s.ov.values()], s.clock, s.L / s.m, [[p for _, p in b.b] for b in s.belt.values()])
            s.tick(); w = s.check()
        n += 1
        if w:
            bad += 1
            if bad <= 2: print('BAD', w[:3], 'cc', s.cc, 'es', s.es, 'far', s.far, 'g', [g / s.m for g in s.g], 'made', [o.made for o in s.ov.values()], *(('before', before) if mode == 'tick' else ('tick', t)))
    print(mode, 'seed', seed, ('runs' if mode == 'runs' else 'states'), n, 'bad', bad, *(('most behind', round(D)) if mode == 'runs' else ('tried', tried)))
