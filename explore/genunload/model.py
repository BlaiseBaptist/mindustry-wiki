"""The items of a class 3 print as a system of steps on whole numbers, made from the print.
Every step may do at least what the block does (ties and early arrivals are free), so a line that all steps keep holds in
the print. That claim is tested by trace.py and not proved.

The numbers: L what all makers together are behind, in ticks of work.
Per maker m: w_m ticks its craft still needs (at most), f_m 1 if its turn in this tick is still to come.
All below once for each item, with its number behind the letter: n_m items in maker m, g what the supply owes (work), l items that wait outside.
Belt as head: b items, e visits until the first gets in (at most), t visits until the next one has room; fb.
Phase conveyor as head: o, b items on its two ends, t 1 if it doesn't send at its next visit; fo, fb.
Per unloader u: k_u time until it may act in 1/11 of a visit, r_u moves of other items that may still come before this item; f_u.
z_s: the flip of a gate that both makers behind it make use of."""
import itertools, os, sys
from net import *
from sim import Sim
INF = 10 ** 6

class E(dict):
    """a linear form; '' is the constant"""
    def __add__(s, o):
        o = e(o); return E({k: v for k in {**s, **o} if (v := s.get(k, 0) + o.get(k, 0))})
    __radd__ = __add__
    def __mul__(s, k): return E({x: v * k for x, v in s.items() if v * k})
    __rmul__ = __mul__
    def __neg__(s): return s * -1
    def __sub__(s, o): return s + -e(o)
    def __rsub__(s, o): return e(o) - s
def e(x): return x if isinstance(x, E) else E({'': x} if x else {})
def V(n): return E({n: 1})

class Step:
    def __init__(s, name, pre, post, aux=None): s.name, s.pre, s.post, s.aux = name, pre, post, aux or {}   # pre: forms that are >= 0; post: var -> form; aux: var -> (lo, hi, whole)

class Model:
    P = 60            # an unloader acts every 60/11 visits; its clock counts 1/11 visits
    def __init__(s, d, items=None):
        N = s.N = net(d); p = s.p = N['p']; s.I = list(items or N['need']); s.k = N['k']; s.T = N['T']
        s.a = [N['need'][i] for i in s.I]; m = max(s.a) if len(s.I) > 1 else 1
        s.mul = next(m for m in range(1, 200) if all(m * s.T % a == 0 for a in s.a)); s.q = [s.mul * s.T // a for a in s.a]     # work is counted in 1/mul ticks
        s.C = int(N['r']['itemCapacity']); s.M = 'ABCDEFGHIJKL'[:s.k]; s.block = dict(zip(s.M, p.makers)); s.name = {b: m for m, b in s.block.items()}
        s.sim = Sim.__new__(Sim); S = s.sim; S.p = p; S.need = N['need']; S.C = s.C; S.goal = N['goal']; S.near = [list(x) for x in p.near]; S.four = [{dd: j for j, dd in x} for x in S.near]
        s.vars = {'L': (-s.T, INF, False)}; s.H = []; s.item = None
        for i, item in enumerate(s.I): s.add_head(i, item)
        for m in s.M: s.vars.update({'w' + m: (1, s.T, True), 'f' + m: (0, 1, True)}); [s.vars.update({'n%d%s' % (i, m): (0, s.C, True)}) for i in range(len(s.I))]
        s.U = []; uls = [q for q, x in enumerate(p.B) if x.b == 'unloader']
        for j, u in enumerate(N['U']):
            its = [i for i, it in enumerate(s.I) if u['item'] in (None, it) and any(u['give'].get(it, {}).values())]
            if not its: continue
            rest = {i: 0 if u['item'] else s.others(uls[j], s.I[i]) for i in its}
            s.U.append((j, uls[j], rest)); s.vars.update({'k%d' % j: (-11, s.P, True), 'u%d' % j: (0, 1, True), **{'r%d_%d' % (j, i): (0, r, True) for i, r in rest.items()}})
        s.flips = {}; s.memo = {}; s.find_flips(); s.vars.update({z: (0, 1, True) for z in s.flips.values()})
        for H in s.H:
            if H['kind'] == 'phase': s.vars.update({H['v']('P%d_' % z): (0, 1, True) for z in range(len(s.fronts(H)))})
        s.steps = s.make_steps()
    def add_head(s, i, item):
        p = s.p; heads = {h for h, it in p.feeds if it == item}; assert len(heads) == 1, 'more than one inlet'
        h = heads.pop(); t = p.B[h]; v = lambda n: '%s%d' % (n, i); s.vars.update({v('g'): (0, s.q[i], False), v('l'): (0, 5, True)}); H = dict(i=i, at=h, v=v)
        if t.b in SPEED:
            x = belt(SPEED[t.b]); H.update(kind='belt', J=x['j'] + 1, W=x['c'] + 1, Z=x['z'], G=x['c'], turn=v('h'))
            s.vars.update({v('b'): (0, 3, True), v('e'): (1, H['J'], True), v('t'): (0, H['W'], True), v('h'): (0, 1, True)})
        elif t.b in LINKS and t.to:
            H.update(kind='phase', end=p.link(h), turn=v('j')); s.vars.update({v('o'): (0, 10, True), v('b'): (0, 10, True), v('t'): (0, 1, True), v('j'): (0, 1, True), v('h'): (0, 1, True)})
        else: raise ValueError('head ' + t.b)
        for (hh, it), o in p.go.items():
            if it == item and p.B[hh[0]].b not in CRAFT and hh[0] not in (h, H.get('end')): raise ValueError('line through ' + p.B[hh[0]].b)
        s.H.append(H)
    def others(s, u, item):
        """items this unset unloader can also move: from a maker beside it to another place"""
        p = s.p; r = 0
        for it in list(s.N['need']) + [s.N['goal']]:
            if it is None or it == item: continue
            src = [j for j, _ in p.near[u] if p.B[j].b in CRAFT]
            if any(p.outs(j, dd, it) for j, dd in p.near[u] if any(q != j for q in src)): r += 1
        return r
    # ---- gates ----
    def world(s, item, full, flips):
        S = s.sim; S.cells = []
        for b, t in enumerate(s.p.B):
            if t.b in CRAFT: S.cells.append({'made': 0, **{i: (s.C if s.name[b] in full and i == item else 0) for i in s.N['need']}})
            elif t.b in SPEED: S.cells.append(dict(load=[], low=ONE, nap=0))
            elif t.b in GATES: S.cells.append(dict(flip=[bool(flips.get((b, x))) for x in range(4)]))
            elif t.b in LINKS: S.cells.append({'take': 0, **{i: 10 for i in s.N['need']}})
            else: S.cells.append({})
        S.watch = lambda *a: None
    def route(s, i, k, d, full, flips):
        """who gets the item, and the flips that turn"""
        S = s.sim; item = s.I[i]; s.world(item, full, flips)
        if not S.ok(k, d, False, False, False, False, item): return None
        old = [list(c.get('flip', [])) for c in S.cells]; n0 = {m: S.cells[b].get(item) for m, b in s.block.items()}
        S.hand(k, d, False, item)
        to = [m for m, b in s.block.items() if S.cells[b][item] != n0[m]]; assert len(to) == 1, (k, d, full)
        return to[0], [(b, x) for b, c in enumerate(S.cells) for x, f in enumerate(c.get('flip', [])) if f != old[b][x]]
    def front(s, H):
        """where the head gives: [(block, direction)]"""
        if H['kind'] == 'phase': return [(j, dd) for j, dd in s.p.near[H['end']] if dd != back(s.p.way(H['at']))]
        d = s.p.B[H['at']].rot; return [(s.p.at(H['at'], d), d)]
    def ways(s): return [(H['i'], k, d) for H in s.H for k, d in s.front(H)] + [(i, *x) for _, b, r in s.U for i in r for x in s.p.near[b] if s.p.B[x[0]].b in GATES]
    def find_flips(s):
        todo = True
        while todo:
            todo = False
            for i, k, d in s.ways():
                if k is None: continue
                for full in s.subsets({s.name[x[0]] for x, _ in s.p.outs(k, d, s.I[i]) if x[0] in s.name}):
                    for v in itertools.product((0, 1), repeat=len(s.flips)):
                        r = s.route(i, k, d, full, dict(zip(s.flips, v)))
                        for x in r[1] if r else []:
                            if x not in s.flips: s.flips[x] = 'z%d' % len(s.flips); todo = True
                        if todo: break
                    if todo: break
                if todo: break
    def subsets(s, ms=None): ms = sorted(s.M if ms is None else ms); return [frozenset(c) for r in range(len(ms) + 1) for c in itertools.combinations(ms, r)]
    def cases(s, i, k, d):
        if (i, k, d) not in s.memo: s.memo[i, k, d] = s.cases_(i, k, d)
        return s.memo[i, k, d]
    def cases_(s, i, k, d):
        """[(makers known to have room, makers known to be full, flips known, target, flips after)], as few as I find by merging"""
        can = {s.name[x[0]] for x, _ in s.p.outs(k, d, s.I[i]) if x[0] in s.name}; near = sorted({m for full in s.subsets(can) for v in itertools.product((0, 1), repeat=len(s.flips)) for r in [s.route(i, k, d, full, dict(zip(s.flips, v)))] if r for m in [r[0]]})
        keys = near + list(s.flips); tab = {}
        for v in itertools.product((0, 1), repeat=len(keys)):
            x = dict(zip(keys, v)); r = s.route(i, k, d, [m for m in near if x[m]], {f: x[f] for f in s.flips})
            tab[v] = None if r is None else (r[0], tuple(sorted(s.flips[y] for y in r[1])))
        def go(fix, rest):
            vs = {tab[v] for v in tab if all(v[keys.index(a)] == b for a, b in fix.items())}
            if len(vs) == 1: return [(fix, vs.pop())]
            best = None
            for a in rest:
                q = [x for b in (0, 1) for x in go({**fix, a: b}, [y for y in rest if y != a])]
                if best is None or len(q) < len(best): best = q
                if len(best) == 2: break
            return best
        return [({m: b for m, b in f.items() if m in near}, {s.flips[z]: b for z, b in f.items() if z not in near}, r) for f, r in go({}, keys)]
    # ---- steps ----
    def given(s, i, c):
        """conditions of a case of cases(), and what it changes"""
        ms, zs, r = c; n = lambda m: 'n%d%s' % (i, m); pre = [V(n(m)) - s.C if b else s.C - 1 - V(n(m)) for m, b in ms.items()] + [V(z) - 1 if b else -V(z) for z, b in zs.items()]
        return pre, None if r is None else {n(r[0]): V(n(r[0])) + 1, **{z: 1 - V(z) for z in r[1]}}
    def fronts(s, H): return [(k, d) for k, d in s.front(H) if any(c[2] for c in s.cases(H['i'], k, d))]
    def make_steps(s):
        """A tick begins with 'tick' (what the makers use falls due) and then one 'supply' for each item. x_i: its share that the supply of i
        doesn't know yet, p_i: 1 until then. The turns of the head of i begin with the supply of i, all others with the last supply."""
        S = []; nI = len(s.I); s.last = 'p%d' % (nI - 1); fs = ['f' + m for m in s.M] + ['u%d' % j for j, _, _ in s.U]; s.fs = fs
        for i in range(nI): s.vars['x%d' % i] = (0, s.k * s.mul, False); s.vars['p%d' % i] = (0, 1, True)
        allf = fs + [H['v'](x) for H in s.H for x in (('h',) if H['kind'] == 'belt' else ('h', 'j'))]
        S.append(Step('tick', [-V(f) for f in allf] + [-V(s.last)], {'L': V('L') + V('_o'), **{'x%d' % i: V('_o') for i in range(nI)}, **{'p%d' % i: e(1) for i in range(nI)}}, {'_o': (0, s.k * s.mul, False)}))
        for H in s.H: S += s.supply(H)
        for x in S: x.free = True
        for H in s.H: S += s.head(H)
        w = s.mul
        for m in s.M:
            f = 'f' + m; got = [V('n%d%s' % (i, m)) - a for i, a in enumerate(s.a)]
            for i, a in enumerate(s.a): S.append(Step(m + ' idle' + (' for ' + s.I[i] if nI > 1 else ''), [V(f) - 1, a - 1 - V('n%d%s' % (i, m))], {f: e(0)}))
            S.append(Step(m + ' works', [V(f) - 1, V('w' + m) - 2] + got, {f: e(0), 'w' + m: V('w' + m) - 1, 'L': V('L') - w}))
            S.append(Step(m + ' ends', [V(f) - 1] + got, {f: e(0), 'w' + m: e(s.T), 'L': V('L') - w * V('w' + m), **{'n%d%s' % (i, m): V('n%d%s' % (i, m)) - a for i, a in enumerate(s.a)}}))
        S.append(Step('ahead', [-V('L')], {'L': e(0)}))
        for j, b, R in s.U: S += s.lift(j, b, R)
        for x in S:
            if not getattr(x, 'free', False): x.pre = x.pre + [-V(s.last)]      # turns come after all supply
        return S
    def supply(s, H):
        """one item's share of the start of a tick: 0 to 4 items come, some go in. The last of these steps lets the turns begin."""
        i, v = H['i'], H['v']; q = s.q[i]; c = V('_c'); S = []; l1 = V(v('l')) + c; owes = V(v('g')) + V('x%d' % i) - q * c; last = i == len(s.I) - 1; on = [V('p%d' % i) - 1] + ([-V('p%d' % (i - 1))] if i else [])
        aux = {'_c': (0, 4, True)}; Y = V('_l'); ax = {**aux, '_l': (0, 5, True)}; l, b, t, o = (v(x) for x in 'lbto')
        base = {'p%d' % i: e(0), 'x%d' % i: e(0), v('h'): e(1), **({} if H['kind'] == 'belt' else {v('j'): e(1)}), **({f: e(1) for f in s.fs} if last else {})}
        top = lambda x, hi: [5 - x, Y - x, x - Y] if not hi else [x - 6, Y - 5]
        for hi in (0, 1):
            n = ' full' * hi
            if H['kind'] == 'belt':
                S.append(Step('kept' + n, top(l1, hi) + [V(t) - 1], {l: Y}, ax))
                if not hi: S.append(Step('none', [-l1, -V(t)], {l: e(0)}, aux))
                S.append(Step('shut' + n, top(l1, hi) + [V(b) - 3], {l: Y}, ax))
                S.append(Step('fed first' + n, top(l1 - 1, hi) + [l1 - 1, -V(t), -V(b)], {l: Y, b: e(1), t: e(H['W']), v('e'): e(H['J'])}, ax))
                S.append(Step('fed' + n, top(l1 - 1, hi) + [l1 - 1, -V(t), V(b) - 1, 2 - V(b)], {l: Y, b: V(b) + 1, t: e(H['W'])}, ax))
            else:
                x = V('_x'); a2 = {**ax, '_x': (0, 10, True)}
                if not hi: S.append(Step('all in', [10 - V(o) - l1], {l: e(0), o: V(o) + l1}, aux))
                S.append(Step('fills' + n, top(l1 - x, hi) + [V(o) + x - 10, 10 - V(o) - x, l1 - x], {l: Y, o: e(10)}, a2))
        return [Step('supply%s %s%s' % (i if len(s.I) > 1 else '', x.name, early), x.pre + on + ([-owes] if early else [owes, q - owes]), {**x.post, **base, v('g'): e(0) if early else owes}, x.aux) for x in S for early in ('', ' early')]
    def head(s, H):
        i, v = H['i'], H['v']; b, t, h, x = v('b'), v('t'), v('h'), v('e'); S = []; tag = str(i) if len(s.I) > 1 else ''
        if H['kind'] == 'belt':
            down = lambda name, pre, post: [Step(name, pre + [V(t) - 1], {**post, t: V(t) - 1}), Step(name + ' 0', pre + [-V(t)], {**post, t: e(0)})]
            S.append(Step('belt%s empty' % tag, [V(h) - 1, -V(b)], {h: e(0), t: e(0)}))
            S += down('belt%s moves' % tag, [V(h) - 1, V(b) - 1, V(x) - 2], {h: e(0), x: V(x) - 1})
            for cs in s.cases(i, *s.front(H)[0]):
                g, ch = s.given(i, cs)
                if ch is None:
                    S += down('belt%s stuck' % tag, [V(h) - 1, V(b) - 1, 2 - V(b)] + g, {h: e(0), x: e(1)})
                    S.append(Step('belt%s stuck 3' % tag, [V(h) - 1, V(b) - 3] + g, {h: e(0), x: e(1)}))   # items never move back, so t stays
                else:
                    n = 'belt%s gives %s %s' % (tag, cs[2][0], ' '.join('%s%d' % y for y in {**cs[0], **cs[1]}.items()))
                    S.append(Step(n + ' last', [V(h) - 1, V(b) - 1, 1 - V(b)] + g, {**ch, h: e(0), b: e(0), x: e(H['J']), t: e(0)}))
                    for c in (2, 3): S.append(Step(n + ' %d' % c, [V(h) - 1, V(b) - c, c - V(b), V(t) + H['Z'] - H['G'] * (c - 2) - V('_e')] + g, {**ch, b: e(c - 1), x: V('_e')}, {'_e': (1, H['J'], True)}))
            return S
        o, j = v('o'), v('j')
        S.append(Step('phase%s waits' % tag, [V(j) - 1, V(t) - 1], {j: e(0), t: e(0)}))
        S.append(Step('phase%s empty' % tag, [V(j) - 1, -V(t), -V(o)], {j: e(0), t: e(1)}))
        S.append(Step('phase%s shut' % tag, [V(j) - 1, -V(t), V(b) - 10], {j: e(0), t: e(1)}))
        S.append(Step('phase%s sends' % tag, [V(j) - 1, -V(t), V(o) - 1, 9 - V(b)], {j: e(0), t: e(1), o: V(o) - 1, b: V(b) + 1}))
        S.append(Step('end%s empty' % tag, [V(h) - 1, -V(b)], {h: e(0)})); F = s.fronts(H); n = len(F); ways = []
        for k, dd in F:                                   # it goes round: the search begins behind the one that got the last item
            cs = [(s.given(i, c), c) for c in s.cases(i, k, dd)]; ways.append(([(g, ch, c[2][0]) for (g, ch), c in cs if ch], [g for (g, ch), c in cs if ch is None]))
        shut = [[]]
        for _, no in ways: shut = [y + g for y in shut for g in no]
        for g in shut: S.append(Step('end%s stuck' % tag, [V(h) - 1, V(b) - 1] + g, {h: e(0)}))
        for last in range(n):
            skipped = [[]]
            for d in range(1, n + 1):
                x = (last + d) % n
                for g, ch, m in ways[x][0]:
                    for y in skipped: S.append(Step('end%s gives %s' % (tag, m), [V(h) - 1, V(b) - 1, V(v('P%d_' % last)) - 1] + y + (g if d < n else [z for z in g if z not in y]), {**ch, h: e(0), b: V(b) - 1, **{v('P%d_' % z): e(int(z == x)) for z in range(n)}}))
                skipped = [y + g for y in skipped for g in ways[x][1]]
        return S
    def partners(s, i, b):
        P = []
        for x, dd in s.p.near[b]:
            if x in s.name: P.append((s.name[x], None))
            elif s.p.B[x].b in GATES:
                cs = s.cases(i, x, dd)
                if any(c[2] for c in cs): P.append(('g%d' % x, cs))
        return [m for m, c in P if c is None], [c for _, c in P if c]
    def idle_ways(s, i, b):
        """conditions under which this unloader has nothing to do for item i: a list of cases"""
        ms, gs = s.partners(i, b); n = lambda m: V('n%d%s' % (i, m)); out = [[-n(m) for m in ms]]                    # nobody has any
        for cs in itertools.product(*gs):
            if any(c[2] for c in cs): continue
            g = [x for c in cs for x in s.given(i, c)[0]]; out.append(g + [n(m) - s.C for m in ms])                   # nobody takes any
            if len(ms) == 1: out.append(g)
        return out
    def lift(s, j, b, R):
        """the turn of an unloader"""
        k, u = 'k%d' % j, 'u%d' % j; r = lambda i: 'r%d_%d' % (j, i); S = [Step('U%d waits' % j, [V(u) - 1, V(k) - 12], {u: e(0), k: V(k) - 11})]
        act = [V(u) - 1, 11 - V(k)]; again = {u: e(0), k: V(k) - 11 + s.P}; rest = {u: e(0), k: e(0)}; own = {i: s.idle_ways(i, b) for i in R}
        def turn(i, name, pre, post):
            """item i has its turn: each other item had one before, or can't move, or loses one of the turns that may come before it"""
            ways = [([], {})]
            for o in R:
                if o == i: continue
                ways = [(p + [V(r(o)) - 1], {**c, r(o): V(r(o)) - 1}) for p, c in ways] + [(p + [-V(r(o))] + x, c) for p, c in ways for x in own[o]]
            return [Step(name, act + pre + p, {**post, **c, **({r(i): e(R[i])} if i is not None else {})}) for p, c in ways]
        for i in R:
            tag = 'U%d %s' % (j, s.I[i] + ' ' if len(s.I) > 1 else ''); n = lambda m: 'n%d%s' % (i, m); ms, gs = s.partners(i, b)
            for cs in itertools.product(*gs):
                g0 = [x for c in cs for x in s.given(i, c)[0]]; open_ = any(c[2] for c in cs)
                for F in ms:
                    for c in cs:                       # a gate that takes: load 0, before every maker that isn't empty
                        if not c[2]: continue
                        _, ch = s.given(i, c); ch = dict(ch); to = n(c[2][0]); pre = g0 + [V(n(F)) - 1] + [V(n(F)) - V(n(m)) for m in ms if m != F]
                        if to == n(F): ch.pop(to)
                        else: ch[n(F)] = V(n(F)) - 1
                        S += turn(i, '%s%s-gate-%s' % (tag, F, c[2][0]), pre, {**ch, **again})
                    for t in ms:
                        if t == F: continue
                        pre = g0 + [V(n(F)) - 1, s.C - 1 - V(n(t)), V(n(F)) - V(n(t)) - 1] + [V(n(F)) - V(n(m)) for m in ms if m not in (F, t)] + [V(n(m)) - V(n(t)) for m in ms if m not in (F, t)] + ([-V(n(t))] if open_ else [])
                        S += turn(i, '%s%s-%s' % (tag, F, t), pre, {n(F): V(n(F)) - 1, n(t): V(n(t)) + 1, **again})
                if not open_ and len(ms) > 1:          # all equally full, and they take: a turn without a move
                    S += turn(i, tag + 'level', g0 + [x for a, c in zip(ms, ms[1:]) for x in (V(n(a)) - V(n(c)), V(n(c)) - V(n(a)))] + [V(n(ms[0])) - 1, s.C - 1 - V(n(ms[0]))], dict(rest))
        S += [Step('U%d nothing' % j, act + [x for c in w for x in c], dict(rest)) for w in itertools.product(*own.values())]
        extra = s.outside(j, b, R)
        if extra:                                      # an item that isn't counted here: the goal, or one left out
            S += [x for post in (again, rest) for x in turn(None, 'U%d other' % j, [], post)]
        return S
    def outside(s, j, b, R): return max(R.values()) > len(R) - 1
    def start(s):
        x = {**{v: 0 for v in s.vars}, **{'w' + m: s.T for m in s.M}, **{'k%d' % j: s.P for j, _, _ in s.U}, **{'r%d_%d' % (j, i): r for j, _, R in s.U for i, r in R.items()}}
        for H in s.H:
            if H['kind'] == 'belt': x[H['v']('e')] = H['J']
            else: x[H['v']('P%d_' % (len(s.fronts(H)) - 1))] = 1
        return x

if __name__ == '__main__':
    for b, n, d in load(sys.argv[1:]):
        if study(d)['class_'][0] != '3': continue
        try: m = Model(d); print(n, m.I, 'q', m.q, 'mul', m.mul, 'steps', len(m.steps), 'vars', len(m.vars), 'flips', len(m.flips), [H['kind'] for H in m.H], 'others', [R for _, _, R in m.U])
        except (ValueError, AssertionError) as x: print(n, type(x).__name__, x)
