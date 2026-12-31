"""The invariant for a line of blocks (README.md), tested on runs. usage: check.py [-n ticks] [-r runs] [name or file.json...]
Units: steps of work; a tick is k steps (k makers), an item is q = T / n. Each block v of an item's line has
 cap   how many items it can hold       lag   ticks from "a target is open" to "v has room again" once v is ready
 rest  how low its debt can go: rest_w = rest_v - k lag_v for each target w of v, and at least 0 in front of the makers
 debt  k less each tick, down to rest; q more for an item that comes in
Holds at every moment, for each target w of v, with room = cap - items held:
 (1) debt_w + k lag_v <= debt_v + q room
What follows for the first block, and is what the law uses:
 (3) if it refuses with debt < rest + k the stock is at least F: every maker full, every block full, less what the lags let go.
 (4) if a maker starves, the stock is at most low = q (C (k-1) + n-1 + all caps).
 (5) the credit is g + bank. g is the frame's: owed more each tick, q less for an item that comes in, never over 5 q; what it would lack for an item
     the bank pays, and neither goes under 0. What is over 5 q (at most owed a tick, and only if the line refuses) goes to the bank; but if (3)
     applies it is lost and the bank becomes most = top - rest - 5 q - k, where top = rest + the greatest stock + 5 q + k.  Then always
        debt <= rest + stock     g + bank + debt <= top     bank <= most
     So S = stock + g + bank grows by what is owed and falls by what is worked, or it is at least F + 5 q + most; and it is at most
     low + 5 q + most when a maker starves. The print passes if F - low > k. That is the line law of explore/auto/DESIGN.md."""
import argparse, multiprocessing as mp
from margin import *

class Line:
    """The blocks an item goes through, from the print alone. A bridge that sends is two blocks: its store and its link."""
    def __init__(s, p, item, T, need, C, goal=None):
        s.p = p; s.item = item; s.k = k = len(p.makers); s.q = q = Fr(T, need[item]); s.C = C; s.n = need[item]; head = [h for h, x in p.feeds if x == item]
        assert len(head) == 1, 'two inlets for one item'
        s.to = {}; s.cap = {}; s.lag = {}; s.kind = {}; s.head = (head[0], 0) if p.B[head[0]].b != 'junction' else None; todo = [s.head]
        while todo:
            v = todo.pop()
            if v in s.to: continue
            b = p.B[v[0]].b; w = [] if v[0] in p.makers else sorted({x for x, _ in p.go[v, item]}); s.to[v] = w; todo += w; s.kind[v] = b
        def side(v):
            e = {e for u in s.to for x, e in p.go.get((u, item), []) if x == v}; assert len(e) < 2, 'a belt filled from behind and from the side'; return e == {'side'}
        for v in list(s.to):
            b = s.kind[v]; w = s.to[v]; hub = any(s.kind.get(x) in HUBS or p.B[x[0]].b in HUBS for x in w)
            if v[0] in p.makers: s.cap[v], s.lag[v] = 0, 0
            elif b in SPEED: s.cap[v], s.lag[v] = 2 if side(v) else 3, belt(SPEED[b])['c']  # from the side an item needs room up to 0.7
            elif b in HUBS: s.cap[v], s.lag[v] = 1, 9 if hub else 1
            elif b == 'junction': s.cap[v], s.lag[v] = 6, 1
            elif p.B[v[0]].to and b == 'bridge-conveyor':
                u = (v[0], 'link'); s.to[u] = w; s.to[v] = [u]; s.kind[u] = 'link'; assert 75 * k <= 14 * q, 'a bridge passes 14 items in 74 ticks, %d makers need one every %.1f' % (k, q / k)
                s.cap[u] = 14; s.lag[u] = max(6, 78 - math.floor(13 * q / k))  # full of young items: the oldest came 13 q / k ticks before the debt ends, and leaves at age 74
                s.cap[v], s.lag[v] = 10, 1
            elif p.B[v[0]].to: s.cap[v], s.lag[v] = 10, 2
            else: s.cap[v], s.lag[v] = 10, 1
        # what a block lets go between "it is shut and nothing below is open" and now; a block that also carries the goal waits for that one
        s.slip = {v: s.lag[v] + (1 if b in SPEED or b in ('junction', 'link') else 0 if b in LINKS and p.B[v[0]].to else -1) for v, b in s.kind.items()}; s.shared = set(); s.wait = {}; s.pit = set()
        for v in s.to:
            if v[0] not in p.makers and s.kind[v] in HUBS and goal and (v, goal) in p.go:
                s.shared.add(v); wait = 1 + max(belt(SPEED.get(p.B[x[0]].b, SPEED['conveyor']))['c'] for x, _ in p.go[v, goal]); s.wait[v] = wait; s.lag[v] += wait; s.slip[v] += wait
        s.M = {}; s.under = {}; order = []; state = {}
        def deep(v):
            assert state.get(v) != 1, 'the line goes round in a circle'
            if v in s.M: return
            state[v] = 1; [deep(w) for w in s.to[v]]; state[v] = 2; order.append(v)
            s.under[v] = {v} if v[0] in p.makers else set().union(*[s.under[w] for w in s.to[v]])
            if not s.under[v]: s.pit.add(v)
            s.M[v] = 0 if v[0] in p.makers else max([q] + [k * s.lag[v] + s.M[w] for w in s.to[v] if w[0] not in p.makers and w not in s.pit]) + k * s.wait.get(v, 0)
        deep(s.head); s.rest = {s.head: s.M[s.head] - q}; todo = [s.head]
        while todo:
            v = todo.pop()
            for w in s.to[v]: s.rest[w] = s.rest[v] - k * (s.lag[v] + s.wait.get(v, 0)); todo.append(w)
        assert all(s.rest[v] >= 0 for v in s.to if v[0] not in p.makers and v not in s.pit)
        s.order = order[::-1]; assert len(s.under[s.head]) == k, 'reaches %d of %d makers' % (len(s.under[s.head]), k)
        s.tree = all(sum(v in w for w in s.to.values()) <= 1 for v in s.to if v[0] not in p.makers)
        assert s.tree, 'two blocks of the line hand to a third'
        s.full = {}
        for v in order: s.full[v] = q * C - T if v[0] in p.makers else 0 if v in s.pit else q * s.cap[v] - len(s.under[v]) * s.slip[v] - q * (v in s.shared) + sum(s.full[w] for w in s.to[v])
        caps = sum(s.cap.values()); s.F = s.full[s.head]; s.low = q * (C * (k - 1) + s.n - 1 + caps)
        s.top = s.rest[s.head] + q * (C * k + caps) + 5 * q + k; s.most = s.top - s.rest[s.head] - 5 * q - k
        s.spare = s.F - s.low
    def held(s, sim, v):
        c = sim.cells[v[0]]; it = s.item
        if s.kind[v] == 'link': return sum(i == it for i, _ in c['buf'])
        if v[1] == 0 and s.kind[v] == 'bridge-conveyor': return c[it]
        if s.kind[v] == 'junction': return sum(i == it for i, _ in c['lanes'][v[1]])
        return sim.held(v[0], it)

def p_makers(sim): return sim.p.makers
class Stalled(Lines):
    """Makers that stand still now and then, for up to 400 ticks, as they do when a liquid or their outlet is missing."""
    def __init__(s, *a): super().__init__(*a); s.rng = random.Random(1 if len(a) < 3 else a[2].random()); s.until = {k: 0 for k in s.p.makers}
    def visit(s, i):
        if i in s.until:
            if s.time < s.until[i]: return False
            if s.rng.random() < .002: s.until[i] = s.time + s.rng.choice([15, 60, 400])
        return super().visit(i)

class Watch(Meter):
    def __init__(s, sim, owed, m, lines):
        super().__init__(sim, owed, m, [], 0); s.L = lines; s.due = {x: {v: l.rest[v] for v in l.to} for x, l in lines.items()}; s.sub = {}; s.seen = {}; s.G = {x: Fr(0) for x in lines}; s.B = {x: Fr(0) for x in lines}; s.S = {x: Fr(0) for x in lines}; s.bad = {}; s.paid = 0
        s.where = {}
        for x, l in lines.items():
            for v in l.to:
                if v[1] != 'link': s.where[x, v] = 1
    def fail(s, what, more): s.bad.setdefault(what, (s.t, more))
    def on(s, sim, what, k, *a):
        super().on(sim, what, k, *a)
        if what == 'oven': s.paid += a[1]
        if what == 'got':
            d, x = a; l = s.L.get(x)
            if not l: return
            v = (k, d) if l and sim.p.B[k].b == 'junction' else (k, 0)
            if v in l.to: s.take(x, l, v)
        if what == 'seen' and sim.p.B[k].b == 'bridge-conveyor':
            for x, l in s.L.items():
                if (k, 'link') in l.to:
                    b = sim.cells[k]['buf']
                    if b and b[-1][1] == sim.time and b[-1][0] == x: s.take(x, l, (k, 'link'))
        if what == 'seen': s.look()
    def take(s, x, l, v): D = s.due[x]; D[v] += l.q
    def look(s):
        for x, l in s.L.items():
            D = s.due[x]
            for v in l.to:
                if v[0] in s.sim.p.makers or v in l.pit: continue
                room = l.cap[v] - l.held(s.sim, v); lag = l.k * l.lag[v]
                for w in l.to[v]:
                    if w[0] in s.sim.p.makers or w in l.pit: continue
                    if D[w] + lag > D[v] + l.q * room: s.fail('(1)', (x, v, w))
    def shut(s, l, v):
        c = s.sim.cells[v[0]]; b = l.kind[v]
        if b == 'link': return len(c['buf']) == 14
        if b in SPEED: return len(c['load']) == 3 or c['low'] < GAP
        if b in HUBS: return c['item'] is not None
        if b == 'junction': return len(c['lanes'][v[1]]) == 6
        return sum(c[i] for i in s.sim.kinds) == 10
    def tick(s, come, debt, t):
        s.t = t
        for x, l in s.L.items():
            D = s.due[x]
            for v in D: D[v] = max(D[v] - l.k, l.rest[v])
        sim = s.sim; s.hungry = set(); sim.begin()
        for i, (h, x) in enumerate(sim.p.feeds):
            q = s.Q[x]; s.level[x] += come[x]; want = min(6, int(s.level[x] // q)); n = sim.feed(i, want); s.level[x] = min(s.level[x] - n * q, 5 * q); l = s.L[x]
            g = s.G[x] + Fr(s.owed, s.m) - n * l.q; b = s.B[x]; d = s.due[x][l.head]; v = s.stock(x); jam = False
            if g < 0: b = max(b + g, Fr(0)); g = Fr(0)
            if n < want and d < l.rest[l.head] + l.k:
                s.cut[x] = min(s.cut.get(x) or 10**9, float(v)); b = l.most; jam = True
                if v < l.F: s.fail('(3) %s' % x, 'stock %d under F %d' % (v, l.F))
            if g > 5 * l.q:
                if n == want or g - 5 * l.q > Fr(s.owed, s.m): s.fail('(5) %s' % x, 'over five items with nothing refused')
                if not jam: b += g - 5 * l.q
                g = 5 * l.q
            s.G[x] = g; s.B[x] = b
            if g + b + d > l.top: s.fail('(5) %s' % x, 'credit over top')
            if b > l.most: s.fail('(5) %s' % x, 'bank over most')
            if d > l.rest[l.head] + v: s.fail('(5) %s' % x, 'debt %d over rest and the stock %d' % (d, v))
        s.paid = 0; sim.run()
        for x, l in s.L.items():
            now = s.stock(x) + s.G[x] + s.B[x]
            if now < s.S[x] + Fr(s.owed, s.m) - s.paid and now < l.F + 5 * l.q + l.most - l.k: s.fail('(5) %s' % x, 'S fell to %d' % now)
            if x in s.hungry and now > l.low + 5 * l.q + l.most: s.fail('(5) %s' % x, 'S %d with a starved maker' % now)
            s.S[x] = now
        for x, l in s.L.items():
            D = s.due[x]; own = None
            for v in l.order[::-1]:
                if v[0] in p_makers(sim): s.sub[x, v] = l.q * l.held(sim, v) - sim.cells[v[0]]['step']; continue
                s.sub[x, v] = l.q * l.held(sim, v) + sum(s.sub[x, w] for w in l.to[v])
                if v not in l.pit and D[v] < l.rest[v] + l.k and s.shut(l, v):
                    s.seen[x, v] = min(s.seen.get((x, v), 10**9), float(s.sub[x, v] - l.full[v]))
                    if s.sub[x, v] < l.full[v]: s.fail('(3) %s inside' % x, '%s %s: %d under %d' % (l.kind[v], v, s.sub[x, v], l.full[v]))
        for x in s.hungry:
            v = s.stock(x); s.dry[x] = max(s.dry[x], (float(v), t))
            if v > s.L[x].low: s.fail('(4) %s' % x, 'stock %d' % v)
def one(job):
    n, d, ticks, runs = job; p = Print(d); p.flow(); sim = Lines(p); k = len(p.makers); lines = {}; no = []
    for x in sim.items:
        try: lines[x] = Line(p, x, sim.T, sim.need, sim.C, sim.goal)
        except AssertionError as e: no.append('%s: %s' % (x, e))
    if no: return n, k, 'no', '; '.join(no), ''
    cut = {}; dry = {}; bad = {}; seen = {}
    for s in range(runs):
        w, e = go(p, ticks, s, None, lambda sim, owed, m: Watch(sim, owed, m, lines), Stalled if s % 2 else Lines)
        if e: bad.setdefault('fault', (s, e))
        for a, b in w.bad.items(): bad.setdefault(a, ('seed %d' % s,) + b)
        for a, b in w.seen.items(): seen[a] = min(seen.get(a, b), b)
        for x in lines: cut[x] = min(cut.get(x, 10**9), w.cut[x] or 10**9); dry[x] = max(dry.get(x, -10**9), w.dry[x][0])
    t = '; '.join('%s: q/k %.1f, rest %d, F %d, low %d, spare %d%s (seen: refused %s, starved %.0f)' % (x, l.q / k, l.rest[l.head], l.F, l.low, l.spare, '' if l.spare > k else ' TOO LITTLE', '-' if cut[x] == 10**9 else '%.0f' % cut[x], dry[x]) for x, l in lines.items()) + '; blocks that refused for long: %d of %d' % (len(seen), sum(v[0] not in p.makers and v not in l.pit for l in lines.values() for v in l.to))
    return n, k, 'FAILS' if bad else 'ok' if all(l.spare > k for l in lines.values()) else 'sums', t, '; '.join('%s %s' % (a, b) for a, b in bad.items())
if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=3000); a.add_argument('-r', type=int, default=4); a.add_argument('names', nargs='*'); a = a.parse_args()
    own = [(f, json.load(open(f))) for f in a.names if f.endswith('.json')]; names = [f for f in a.names if not f.endswith('.json')]
    J = [(n, d, a.n, a.r) for n, d in own] + [(n, d, a.n, a.r) for _, n, d in (load(names) if names or not own else [])]
    J = [j for j in J if study(j[1])['class_'][0] in '12']
    with mp.Pool(3) as pool:
        for n, k, v, t, b in pool.imap(one, J): print('%-30s %d  %-5s %s\n%s' % (n, k, v, t, '      ' + b + '\n' if b else ''), end='', flush=True)
