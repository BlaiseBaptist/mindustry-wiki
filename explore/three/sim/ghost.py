"""The invariant of INVARIANT.md on runs of the short 6x3 (a test, not a proof).
usage: ghost.py seed cases ticks"""
import sys, random
from mini import *
from compare import case, permute
V = FAST - 100; W = SLOW - 100
PER = (40, 20); CAP = (1121, 581); M = 1121
def slack(es): return max([0] + [e + 5 * (len(es) - 1 - j) - 7 for j, e in enumerate(es)])
class G63(P63):
    """P63 with the ghosts: cc per oven, D smelter-ticks behind the request, per line es (deadline per belt item) and g (credit).
    D, g and the energies are in m-ths of a tick; the request takes L m-ths a tick, L <= 3m."""
    def extra(s):
        s.cc = {i: 39 for i in s.OVENS}; s.D = 0; s.g = [0, 0]; s.es = {8: [], 9: [], 6: [], 10: []}; s.owner = {6: [], 10: []}
    def roll(s, k):
        if k not in s.es: return super().roll(k)
        n = len(s.belt[k].b); r = super().roll(k); out = n - len(s.belt[k].b); step = 5 if k != 10 else 12
        nd = []
        for e in s.es[k][out:]: nd.append(max(e - 1, 0) if not nd else max(max(e - 1, 0), nd[-1] + step))
        s.es[k] = nd
        if k in (6, 10): s.owner[k] = s.owner[k][out:]
        return r
    def put(s, k, item, side):
        ok = super().put(k, item, side)
        if ok and k in (6, 10):
            s.es[k].append(7 if side else 13 if k == 6 else 29); s.owner[k].append(s.now)
        return ok
    def cook(s, i, fire):
        o = s.ov[i]; coal = o.coal; s.now = i
        super().cook(i, fire)
        if o.coal < coal:
            assert s.cc[i] == 0, 'a craft ended early'
            s.cc[i] = 39
        elif s.worked[i]: s.cc[i] = max(s.cc[i] - 1, 0)
    def tick(s):
        super().tick()
        s.D = max(0, s.D + s.L - s.m * (3 - len(s.idle)))
    def energy(s, f):
        item = [o.coal if f == 0 else o.sand for o in s.ov.values()]
        return s.m * (PER[f] * (sum(item) + len(s.belt[8 + f].b)) - sum(39 - c for c in s.cc.values())) + s.g[f]
    # The feeds come first in a tick, before any block updates.
    def fed(s):
        for f in (0, 1):
            k = 8 + f; c = s.placed[f]; g = s.g[f] + s.L; es = s.es[k]
            if c:
                es = [min(e, 8 - 5 * (len(es) - 1 - j)) for j, e in enumerate(es)]
                for _ in range(c): es.append(max(13, es[-1] + 5) if es else 13); g = max(g - s.m * PER[f], 0)
            s.es[k] = es; s.g[f] = min(g, 5 * s.m * PER[f])
    def check(s):
        bad = []
        for f in (0, 1):
            k = 8 + f; P = PER[f]; es = s.es[k]; n = len(es); m = s.m; b = s.belt[k].b; E = s.energy(f); g = s.g[f]
            if n != len(b): bad.append(('n', f))
            for e, (_, p) in zip(es, b):
                if p + e * V < ONE: bad.append(('pos', f, e, p))
            for j, e in enumerate(es, 1):
                if not 5 * (j - 1) <= e <= 23 - 5 * (n - j): bad.append(('range', f, es))
            if g * s.unit[f] > m * P * s.lev[f]: bad.append(('credit', f, g, s.lev[f]))
            r = slack(es)
            if not s.D <= E + m * (M - CAP[f]): bad.append(('J', f, s.D, E))
            if not (g + s.L * r <= 5 * m * P or E >= m * (CAP[f] + 3 * r)): bad.append(('K', f, g, r, E))
        if s.D > M * s.m: bad.append(('D', s.D))
        for i in (0, 3):
            if s.ov[i].made: bad.append(('made', i))
        for k in (6, 10):
            v = V if k == 6 else W
            for e, (_, p), o in zip(s.es[k], s.belt[k].b, s.owner[k]):
                if p + e * v < ONE: bad.append(('pos', k, e, p))
                if e + (10 if k == 10 else 16 if o == 0 else 1) > s.cc[o]: bad.append(('out', k, s.es[k], s.owner[k], s.cc))
        # B's silicon waits only while A's is on the belt
        if s.ov[4].made:
            if s.ov[4].made > 1 or 4 in s.owner[6]: bad.append(('waitB', s.ov[4].made))
            n = max(max(s.es[6], default=0) - 3, 0)
            while (s.clock + 1 + n) % 5: n += 1          # the tick at which the 5-tick timer lets it out
            if n + 10 > s.cc[4] or n + 1 > s.cc[0]: bad.append(('wait', n, s.cc))
        return bad
def run(c):
    near = {i: permute(c['orders'][i], ws) for i, ws in P63.NEAR.items()}
    s = G63(c['float'], c['rates'], c.get('order') or P63.ORDER, near); n = 0
    s.L, s.m = 2 * c['ask'][0], 3 * (c['ask'][1] + 1)
    for t in range(1, c['ticks'] + 1):
        s.tick(); bad = s.check()
        if bad:
            n += 1
            if n <= 2: print('BAD tick', t, bad[:4], 'es', s.es, 'g', s.g, 'D', s.D, 'm', s.m, 'cc', s.cc, 'made', [o.made for o in s.ov.values()], 'rates', c['rates'], 'ask', c['ask'])
    return n, s
if __name__ == '__main__':
    seed, n, ticks = map(int, sys.argv[1:4]); rng = random.Random(seed); bad = 0; D = 0
    for i in range(n):
        b, s = run(case(rng, ticks, False, i % 3 == 0)); bad += b > 0; D = max(D, s.D / s.m)
    print('seed', seed, 'cases', n, 'ticks', ticks, 'cases with a violation', bad, 'most ticks lost', D)
