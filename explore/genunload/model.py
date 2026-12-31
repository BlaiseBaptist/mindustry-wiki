"""One item of a class 3 print as a system of steps on whole numbers, made from the print.
Every step may do at least what the block does (ties and early arrivals are free), so a line that all steps keep holds in
the print. That claim is tested by trace.py and not proved.

The numbers: L what all makers together are behind, in ticks of work. g what the supply owes (work). l items that wait outside.
Per maker m: n_m items, w_m ticks its craft still needs (at most), f_m 1 if its turn in this tick is still to come.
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
    def __init__(s, d, item=None):
        N = s.N = net(d); p = s.p = N['p']; s.item = i = item or next(iter(N['need'])); s.k = N['k']; s.a = N['need'][i]; s.T = N['T']; s.q = s.T // s.a; assert s.q * s.a == s.T
        s.C = int(N['r']['itemCapacity']); s.M = 'ABCDEFGHIJKL'[:s.k]; s.block = dict(zip(s.M, p.makers)); s.name = {b: m for m, b in s.block.items()}
        s.sim = Sim.__new__(Sim); S = s.sim; S.p = p; S.need = N['need']; S.C = s.C; S.goal = N['goal']; S.near = [list(x) for x in p.near]; S.four = [{dd: j for j, dd in x} for x in S.near]
        heads = {h for h, it in p.feeds if it == i}; assert len(heads) == 1, 'more than one inlet'
        h = s.head = heads.pop(); t = p.B[h]; s.slow = t.b == 'conveyor'
        s.vars = {'L': (-s.T, INF, False), 'g': (0, s.q, False), 'l': (0, 5, True)}
        if t.b in SPEED: s.kind = 'belt'; v = belt(SPEED[t.b]); s.J, s.W, s.Z, s.G = v['j'] + 1, v['c'] + 1, v['z'], v['c']; s.vars.update(b=(0, 3, True), e=(1, s.J, True), t=(0, s.W, True), fb=(0, 1, True))
        elif t.b in LINKS and t.to: s.kind = 'phase'; s.end = p.link(h); s.vars.update(o=(0, 10, True), b=(0, 10, True), t=(0, 1, True), fo=(0, 1, True), fb=(0, 1, True))
        else: raise ValueError('head ' + t.b)
        for (hh, it), o in p.go.items():
            if it == i and p.B[hh[0]].b not in CRAFT and hh[0] not in (h, getattr(s, 'end', None)) : raise ValueError('line through ' + p.B[hh[0]].b)
        for m in s.M: s.vars.update({'n' + m: (0, s.C, True), 'w' + m: (1, s.T, True), 'f' + m: (0, 1, True)})
        s.U = [];
        for j, u in enumerate(N['U']):
            if u['item'] not in (None, i): continue
            if not any(u['give'].get(i, {}).values()): continue
            b = [q for q, x in enumerate(p.B) if x.b == 'unloader'][j]; others = 0 if u['item'] else s.others(b)
            s.U.append((j, b, others)); s.vars.update({'k%d' % j: (-11, s.P, True), 'r%d' % j: (0, others, True), 'u%d' % j: (0, 1, True)})
        s.flips = {}; s.find_flips(); s.vars.update({z: (0, 1, True) for z in s.flips.values()})
        s.steps = s.make_steps()
    def others(s, u):
        """items this unset unloader can also move: from a maker beside it to another place"""
        p = s.p; r = 0
        for it in list(s.N['need']) + [s.N['goal']]:
            if it is None or it == s.item: continue
            src = [j for j, _ in p.near[u] if p.B[j].b in CRAFT]
            if any(p.outs(j, dd, it) for j, dd in p.near[u] if any(q != j for q in src)): r += 1
        return r
    # ---- gates ----
    def world(s, full, flips):
        S = s.sim; S.cells = []
        for b, t in enumerate(s.p.B):
            if t.b in CRAFT: S.cells.append({'made': 0, **{i: (s.C if s.name[b] in full and i == s.item else 0) for i in s.N['need']}})
            elif t.b in SPEED: S.cells.append(dict(load=[], low=ONE, nap=0))
            elif t.b in GATES: S.cells.append(dict(flip=[bool(flips.get((b, x))) for x in range(4)]))
            elif t.b in LINKS: S.cells.append({'take': 0, **{i: 10 for i in s.N['need']}})
            else: S.cells.append({})
        S.watch = lambda *a: None
    def route(s, k, d, full, flips):
        """who gets the item, and the flips that turn"""
        S = s.sim; s.world(full, flips)
        if not S.ok(k, d, s.p.B[k].b not in GATES and False, False, False, False, s.item): return None
        old = [list(c.get('flip', [])) for c in S.cells]; n0 = {m: S.cells[b].get(s.item) for m, b in s.block.items()}
        S.hand(k, d, False, s.item)
        to = [m for m, b in s.block.items() if S.cells[b][s.item] != n0[m]]; assert len(to) == 1, (k, d, full)
        return to[0], [(b, x) for b, c in enumerate(S.cells) for x, f in enumerate(c.get('flip', [])) if f != old[b][x]]
    def ways(s):
        w = [(s.p.near[s.end], None)] if s.kind == 'phase' else [([(s.p.at(s.head, s.p.B[s.head].rot), s.p.B[s.head].rot)], None)]
        return [x for l, _ in w for x in l] + [x for _, b, _ in s.U for x in s.p.near[b] if s.p.B[x[0]].b in GATES]
    def find_flips(s):
        todo = True
        while todo:
            todo = False
            for k, d in s.ways():
                if k is None: continue
                for full in s.subsets():
                    for v in itertools.product((0, 1), repeat=len(s.flips)):
                        r = s.route(k, d, full, dict(zip(s.flips, v)))
                        for x in r[1] if r else []:
                            if x not in s.flips: s.flips[x] = 'z%d' % len(s.flips); todo = True
                        if todo: break
                    if todo: break
                if todo: break
    def subsets(s): return [frozenset(c) for r in range(s.k + 1) for c in itertools.combinations(s.M, r)]
    def cases(s, k, d):
        """[(makers known to have room, makers known to be full, flips known, target, flips after)], as few as I find by merging"""
        near = sorted({m for full in s.subsets() for v in itertools.product((0, 1), repeat=len(s.flips)) for r in [s.route(k, d, full, dict(zip(s.flips, v)))] if r for m in [r[0]]})
        keys = near + list(s.flips); tab = {}
        for v in itertools.product((0, 1), repeat=len(keys)):
            x = dict(zip(keys, v)); r = s.route(k, d, [m for m in near if x[m]], {f: x[f] for f in s.flips})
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
    def room(s, m, full): return [V('n' + m) - s.C] if full else [s.C - 1 - V('n' + m)]
    def given(s, c):
        """conditions of a case of cases(), and what it changes"""
        ms, zs, r = c; pre = [x for m, b in ms.items() for x in s.room(m, b)] + [V(z) - 1 if b else -V(z) for z, b in zs.items()]
        if r is None: return pre, None
        return pre, {'n' + r[0]: V('n' + r[0]) + 1, **{z: 1 - V(z) for z in r[1]}}
    def make_steps(s):
        S = []; fs = ['f' + m for m in s.M] + (['fb'] if s.kind == 'belt' else ['fb', 'fo']) + ['u%d' % j for j, _, _ in s.U]
        idle = [-V(f) for f in fs]; ones = {f: e(1) for f in fs}; q = s.q
        o, c = V('_o'), V('_c'); aux = {'_o': (0, s.k, False), '_c': (0, 4, True)}
        base = {**ones, 'L': V('L') + o, 'g': V('g') + o - q * c}; pre = idle + [q - V('g') - o + q * c]
        l1 = V('l') + c
        if s.kind == 'belt':
            for hi in (0, 1):
                y = V('_l'); ax = {**aux, '_l': (0, 5, True)}; top = lambda x: ([5 - x, y - x, x - y] if not hi else [x - 6, y - 5])
                S.append(Step('tick kept' + ' full' * hi, pre + top(l1) + [V('t') - 1], {**base, 'l': y}, ax))
                if not hi: S.append(Step('tick none', pre + [-l1, -V('t')], {**base, 'l': e(0)}, aux))
                S.append(Step('tick full' + ' full' * hi, pre + top(l1) + [V('b') - 3], {**base, 'l': y}, ax))
                S.append(Step('tick fed first' + ' full' * hi, pre + top(l1 - 1) + [l1 - 1, -V('t'), -V('b')], {**base, 'l': y, 'b': e(1), 't': e(s.W), 'e': e(s.J)}, ax))
                S.append(Step('tick fed' + ' full' * hi, pre + top(l1 - 1) + [l1 - 1, -V('t'), V('b') - 1, 2 - V('b')], {**base, 'l': y, 'b': V('b') + 1, 't': e(s.W)}, ax))
            less = lambda v, x, by=1: [V(x) - v + by, v - V(x)]     # between v - by and v, and not below its range
            down = lambda name, pre, post: [Step(name, pre + [V('t') - 1], {**post, 't': V('t') - 1}), Step(name + ' 0', pre + [-V('t')], {**post, 't': e(0)})]
            S.append(Step('belt empty', [V('fb') - 1, -V('b')], {'fb': e(0), 't': e(0)}))
            S += down('belt moves', [V('fb') - 1, V('b') - 1, V('e') - 2], {'fb': e(0), 'e': V('e') - 1})
            for cs in s.cases(*[(s.p.at(s.head, s.p.B[s.head].rot), s.p.B[s.head].rot)][0]):
                g, ch = s.given(cs)
                if ch is None:
                    S += down('belt stuck', [V('fb') - 1, V('b') - 1, 2 - V('b')] + g, {'fb': e(0), 'e': e(1)})
                    S.append(Step('belt stuck 3', [V('fb') - 1, V('b') - 3] + g, {'fb': e(0), 'e': e(1)}))   # items never move back, so t stays
                else:
                    tag = 'belt gives ' + ''.join(k[1] for k in ch if k[0] == 'n') + ' ' + ' '.join('%s%d' % x for x in {**cs[0], **cs[1]}.items())
                    S.append(Step(tag + ' last', [V('fb') - 1, V('b') - 1, 1 - V('b')] + g, {**ch, 'fb': e(0), 'b': e(0), 'e': e(s.J), 't': e(0)}))
                    for n in (2, 3): S.append(Step(tag + ' %d' % n, [V('fb') - 1, V('b') - n, n - V('b')] + g, {**ch, 'b': e(n - 1), 'e': V('_e')}, {'_e': (1, s.J, True), }))
                    for n in (2, 3): S[-1 if n == 3 else -2].pre += [V('t') + s.Z - s.G * (n - 2) - V('_e')]
        else:
            for hi in (0, 1):
                y = V('_l'); x = V('_x'); ax = {**aux, '_l': (0, 5, True), '_x': (0, 10, True)}; top = [5 - (l1 - x), y - l1 + x, l1 - x - y] if not hi else [l1 - x - 6, y - 5]
                S.append(Step('tick all in', pre + [10 - V('o') - l1], {**base, 'l': e(0), 'o': V('o') + l1}, aux)) if not hi else None
                S.append(Step('tick fills' + ' full' * hi, pre + top + [V('o') + x - 10, l1 - x], {**base, 'l': y, 'o': e(10)}, ax))
            S.append(Step('phase waits', [V('fo') - 1, V('t') - 1], {'fo': e(0), 't': e(0)}))
            S.append(Step('phase empty', [V('fo') - 1, -V('t'), -V('o')], {'fo': e(0), 't': e(1)}))
            S.append(Step('phase shut', [V('fo') - 1, -V('t'), V('b') - 10], {'fo': e(0), 't': e(1)}))
            S.append(Step('phase sends', [V('fo') - 1, -V('t'), V('o') - 1, 9 - V('b')], {'fo': e(0), 't': e(1), 'o': V('o') - 1, 'b': V('b') + 1}))
            S.append(Step('end empty', [V('fb') - 1, -V('b')], {'fb': e(0)}))
            shut = [b for b, _ in s.p.near[s.end]]; full = []
            for j, dd in s.p.near[s.end]:
                if dd == back(s.p.way(s.head)): continue
                for cs in s.cases(j, dd):
                    g, ch = s.given(cs)
                    if ch: S.append(Step('end gives ' + ''.join(k[1] for k in ch if k[0] == 'n'), [V('fb') - 1, V('b') - 1] + g, {**ch, 'fb': e(0), 'b': V('b') - 1}))
                    else: full += [m for m, b in cs[0].items() if b]
            S.append(Step('end stuck', [V('fb') - 1] + [V('n' + m) - s.C for m in sorted(set(full))], {'fb': e(0)}))
        S = [Step(x.name + early, x.pre + [G if not early else -G], x.post if not early else {**x.post, 'g': e(0)}, x.aux) for x in S if x.name[:4] == 'tick' for G in [V('g') + o - q * c] for early in ('', ' early')] + [x for x in S if x.name[:4] != 'tick']
        for m in s.M:
            n, w, f = 'n' + m, 'w' + m, 'f' + m
            S.append(Step(m + ' idle', [V(f) - 1, s.a - 1 - V(n)], {f: e(0)}))
            S.append(Step(m + ' works', [V(f) - 1, V(n) - s.a, V(w) - 2], {f: e(0), w: V(w) - 1, 'L': V('L') - 1}))
            S.append(Step(m + ' ends', [V(f) - 1, V(n) - s.a], {f: e(0), w: e(s.T), n: V(n) - s.a, 'L': V('L') - V(w)}))
        S.append(Step('ahead', [-V('L')], {'L': e(0)}))
        for j, b, R in s.U: S += s.lift(j, b, R)
        return S
    def lift(s, j, b, R):
        """the turn of an unloader, for this item"""
        k, r, u = 'k%d' % j, 'r%d' % j, 'u%d' % j; S = [Step('U%d waits' % j, [V(u) - 1, V(k) - 12], {u: e(0), k: V(k) - 11})]
        act = [V(u) - 1, 11 - V(k)]; again = {u: e(0), k: V(k) - 11 + s.P}; rest = {u: e(0), k: e(0)}
        P = []                                        # partners: makers beside it, and gates
        for x, dd in s.p.near[b]:
            if x in s.name: P.append((s.name[x], None))
            elif s.p.B[x].b in GATES:
                cs = s.cases(x, dd)
                if any(c[2] for c in cs): P.append(('g%d' % x, cs))
        ms = [m for m, c in P if c is None]; gs = [(g, c) for g, c in P if c]
        # one maker gives to another, both of them seen; every gate is shut
        gate_cases = list(itertools.product(*[c for _, c in gs])) or [()]
        for F in ms:
            for cs in gate_cases:
                if any(c[2] for c in cs):
                    for c in cs:                       # a gate takes: load 0, before every maker that isn't empty
                        if c[2]:
                            g, ch = s.given(c); ch = dict(ch); to = [x for x in ch if x[0] == 'n'][0]
                            pre = act + g + [V('n' + F) - 1] + [V('n' + F) - V('n' + m) for m in ms if m != F]
                            if to == 'n' + F: ch.pop(to)
                            else: ch['n' + F] = V('n' + F) - 1
                            S.append(Step('U%d %s-gate-%s' % (j, F, to[1]), pre, {**ch, **again, r: e(R)}))
                for t in ms:
                    if t == F: continue
                    g = [x for c in cs for x in s.given(c)[0]]; open_ = any(c[2] for c in cs)
                    pre = act + g + [V('n' + F) - 1, s.C - 1 - V('n' + t), V('n' + F) - V('n' + t) - 1] + [V('n' + F) - V('n' + m) for m in ms if m not in (F, t)] + [V('n' + m) - V('n' + t) for m in ms if m not in (F, t)]
                    if open_: pre.append(-V('n' + t))     # a gate that takes goes first unless this maker is empty
                    S.append(Step('U%d %s-%s' % (j, F, t), pre, {'n' + F: V('n' + F) - 1, 'n' + t: V('n' + t) + 1, **again, r: e(R)}))
        # nothing to do for this item: all empty, all full, or all equally full
        shut = [cs for cs in gate_cases if not any(c[2] for c in cs)]
        for cs in shut:
            g = [x for c in cs for x in s.given(c)[0]]
            S.append(Step('U%d level' % j, act + g + [x for a, c in zip(ms, ms[1:]) for x in (V('n' + a) - V('n' + c), V('n' + c) - V('n' + a))], {**rest, r: e(R)}))
            for m in ms:                               # only one of them may take, and none that gives is left: only it holds some
                S.append(Step('U%d none' % j, act + g + [-V('n' + x) for x in ms if x != m] + ([V('n' + m)] if len(ms) == 1 else [-V('n' + m)]), {**rest}))
                break
        S.append(Step('U%d empty' % j, act + [-V('n' + m) for m in ms], dict(rest)))
        if R:
            S.append(Step('U%d other' % j, act + [V(r) - 1], {**again, r: V(r) - 1}))
            S.append(Step('U%d other rests' % j, act + [V(r) - 1], {**rest, r: V(r) - 1}))
        return S
    def start(s): return {**{v: 0 for v in s.vars}, **{'w' + m: s.T for m in s.M}, **({'e': s.J} if s.kind == 'belt' else {}), **{'r%d' % j: R for j, _, R in s.U}, **{'k%d' % j: s.P for j, _, _ in s.U}}

if __name__ == '__main__':
    for b, n, d in load(sys.argv[1:]):
        if study(d)['class_'][0] != '3': continue
        for i in net(d)['need']:
            try: m = Model(d, i); print(n, i, 'q', m.q, 'steps', len(m.steps), 'vars', len(m.vars), 'flips', len(m.flips), m.kind, 'others', [R for _, _, R in m.U])
            except Exception as x: print(n, i, type(x).__name__, x)
