"""Short machines for the two prints with three smelters (Python, for exploring; not a proof).
A tick is that of B.step in model/Blocks.bend. compare.py checks both against the compiled model, tick for tick.

6x3: ovens A, B, C (parts 0, 4, 3), underflow gates g1 (coal) and g2 (sand), belts coal 8, sand 9, out 6 (A, B), out 10 (C).
9x2: ovens A, B, C (parts 0, 3, 7), sorter g1, inverted sorter g2, unloader 5, belts coal 9, sand 10, out 4 (A), out 11 (B, C)."""
ONE = 536870912; GAP = 214748368; SIDE = 375809632; MID = 268435456
FAST, SLOW = 43003360, 18790482
def nearest(s, half):
    tie = half - 1 if (s & (2 * half)) == 0 else half
    return ((s + tie) & 0xffffffff) & ~(2 * half - 1) & 0xffffffff
def rounded(s):
    if s < 16777216: return s
    n, half, fits = 7, 1, s < 33554432
    while n > 0 and not fits:
        fits = s < half * 67108864; half *= 2; n -= 1
    return nearest(s, half)
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p, v): return min(rounded(p + v), ONE)
def follow(q, ahead, v): return min(rounded(q + min(above(above(ahead, GAP), q), v)), ONE)

class Belt:
    __slots__ = 'b low nap v'.split()
    def __init__(s, v): s.b = []; s.low = ONE; s.nap = 0; s.v = v
class Oven:
    __slots__ = 'coal sand made p turn'.split()
    def __init__(s): s.coal = s.sand = s.made = s.p = s.turn = 0

class Print:
    """order: the order in which the blocks update. near: per oven, the order of its neighbours."""
    def __init__(s, float_, rates, order, near):
        s.gain, s.full = (13421773, ONE) if float_ else (1, 40)
        s.num = [r[0] for r in rates]; s.unit = [60 * (r[1] + 1) for r in rates]
        s.lev = [0, 0]; s.order = list(order); s.near = near
        s.ov = {i: Oven() for i in s.OVENS}
        s.belt = {i: Belt(v) for i, v in s.BELTS.items()}
        s.flip = {g: [0, 0, 0, 0] for g in s.GATES}       # e n w s
        s.clock = 0; s.warm = False; s.lost = False
        s.sold = 0; s.taken = [0, 0]; s.work = 0; s.idle = set()
        s.extra()
    def extra(s): pass
    def fed(s): pass
    # belts
    def put(s, k, item, side):
        b = s.belt[k]
        if len(b.b) == 3 or not (b.low > SIDE if side else b.low >= GAP): return False
        b.b.append((item, MID if side else 0))            # low changes only when the belt updates
        if b.nap == 60: s.todo.append(k)
        b.nap = 0
        return True
    def roll(s, k):
        "None: the belt fell asleep, so it leaves the order"
        b = s.belt[k]
        if not b.b:
            b.low = ONE; b.nap = min(b.nap + 1, 60)
            return b.nap == 60
        q = b.b; b.nap = 0
        p = lead(q[0][1], b.v)
        while p >= ONE and s.leave(k, q[0][0]):
            q = q[1:]
            if not q: b.b = []; b.low = ONE; return False
            p = lead(q[0][1], b.v)
        out = [(q[0][0], p)]
        for it, y in q[1:]:
            p = follow(y, p, b.v); out.append((it, p))
        b.b = out; b.low = min(y for _, y in out)
        return False
    def eat(s, o, item, really=True):
        o = s.ov[o]
        if item == 'c':
            if o.coal >= 10: return False
            if really: o.coal += 1
            return True
        if item == 's':
            if o.sand >= 10: return False
            if really: o.sand += 1
            return True
        return False
    def turns(s, g, at, first, ok1, second, ok2):
        "a gate or sorter with two sides: alternate if both take"
        if ok1 and ok2:
            f = s.flip[g]; r = second if f[at] else first
            f[at] ^= 1
            return r
        return first if ok1 else second if ok2 else None
    def give_out(s, i, o):
        "offer a silicon to the neighbours, from o.turn on"
        ks = s.near[i]; n = len(ks)
        for k in list(range(min(o.turn, n), n)) + list(range(0, min(o.turn, n))):
            if s.offer(i, ks[k]): o.turn = k + 1; return True
        return False
    def cook(s, i, fire):
        o = s.ov[i]; worked = False
        if s.warm and o.made < 10 and o.coal >= 1 and o.sand >= 2:
            worked = True
            p = rounded(o.p + s.gain)
            if p < s.full: o.p = min(p, ONE)
            else:
                o.coal -= 1; o.sand -= 2; o.p = min(p - s.full, ONE)
                if not s.give_out(i, o): o.made += 1
        if fire and o.made >= 1 and s.give_out(i, o): o.made -= 1
        if worked: s.work += 1
        else: s.idle.add(i)
        s.worked[i] = worked
    def tick(s):
        now = 0 if s.clock >= 19 else s.clock + 1
        s.todo = list(s.order); done = []; s.idle = set(); s.worked = {}; s.why = {}
        s.placed = [0, 0]
        for f, (k, item) in enumerate(s.FEEDS):
            lv = s.lev[f] + s.num[f]
            for _ in range(6):
                if s.unit[f] <= lv and s.put(k, item, False): lv -= s.unit[f]; s.placed[f] += 1
            s.taken[f] += s.placed[f]
            s.lev[f] = min(lv, 5 * s.unit[f])
        s.fed(); fuel = 4 * s.PARTS
        while s.todo:
            if fuel == 0: s.lost = True; break
            fuel -= 1
            i = s.todo.pop(0)
            if i in s.ov: s.cook(i, now % 5 == 0)
            elif i in s.belt:
                if s.roll(i):
                    if s.todo: s.todo.insert(0, s.todo.pop())
                    continue
            else: s.other(i)
            done.append(i)
        s.order = done; s.clock = now; s.warm = True
    def other(s, i): pass
    def state(s):
        return [[[o.coal, o.sand, o.made, o.p, o.turn] for o in (s.ov[i] for i in sorted(s.OVENS))],
                [[[list(x) for x in b.b], b.low, b.nap] for b in (s.belt[i] for i in sorted(s.belt))],
                [s.flip[g] for g in s.GATES], s.tail(), s.order, s.lev, s.clock, s.lost]
    def tail(s): return []

class P63(Print):
    OVENS = (0, 4, 3); GATES = (1, 2, 7); PARTS = 15
    BELTS = {6: FAST, 8: FAST, 9: FAST, 10: SLOW, 11: SLOW, 12: SLOW}
    FEEDS = ((8, 'c'), (9, 's'))
    def leave(s, k, item):
        if k in (6, 10): s.sold += 1; return True
        A, B, C = 0, 4, 3
        ok = {o: s.eat(o, item, False) for o in (A, B, C)}
        if k == 8:            # coal, north into g1: west A, east g2 (then B, else C), else ahead B
            to = s.turns(1, 3, A, ok[A], 'g2', ok[B] or ok[C])
            if to is None: to = B if ok[B] else None
            elif to == 'g2': to = B if ok[B] else C
        else:                 # sand, north into g2: west g1 (then B, else A), east C, else ahead B
            to = s.turns(2, 3, 'g1', ok[B] or ok[A], C, ok[C])
            if to is None: to = B if ok[B] else None
            elif to == 'g1': to = B if ok[B] else A
        return to is not None and s.eat(to, item)
    def offer(s, i, k):
        if (i, k) == (0, 6): return s.put(6, 'i', False)
        if (i, k) == (4, 6): return s.put(6, 'i', True)
        if (i, k) == (3, 7): return s.put(10, 'i', False)
        return False
P63.NEAR = {0: [1, 4, 5, 6], 3: [2, 4, 7], 4: [0, 1, 2, 3, 6, 7]}
P63.ORDER = [0, 3, 4, 6, 8, 9, 10, 11, 12, 13, 14]

class P92(Print):
    OVENS = (0, 3, 7); GATES = (1, 2, 6); PARTS = 16
    BELTS = {4: FAST, 9: FAST, 10: FAST, 11: SLOW, 12: SLOW, 13: SLOW}
    FEEDS = ((9, 'c'), (10, 's'))
    NEXT = {'s': 'c', 'c': 'i', 'i': 's'}
    def extra(s):
        s.unit5, s.full5 = (2097152, 11439011) if s.gain > 1 else (11, 60)
        s.timer = 0; s.last = 'i'; s.used = [0, 0, 0]
    def tail(s): return [s.timer, s.last, [[k, u] for k, u in zip(s.near[5], s.used)]]
    def leave(s, k, item):
        if k in (4, 11): s.sold += 1; return True
        ok = {o: s.eat(o, item, False) for o in (0, 3)}
        # coal: g1 east (then ahead B), west A.  sand: g2 east B, west (then ahead A).
        to = s.turns(1, 1, 3, ok[3], 0, ok[0]) if k == 9 else s.turns(2, 1, 3, ok[3], 0, ok[0])
        return to is not None and s.eat(to, item)
    def offer(s, i, k):
        # A: straight into belt 4 from the side, or through g1 from behind. B: through g2 and g1 from behind.
        if (i, k) == (0, 4): return s.put(4, 'i', True)
        if (i, k) in ((0, 1), (3, 2)): return s.put(4, 'i', False)
        return False
    def load(s, k, item):
        if k == 6: return 0
        o = s.ov[k]; return 3 * {'c': o.coal, 's': o.sand, 'i': o.made}[item]
    def takes(s, k, item):
        # The sorter lets silicon straight on, and coal and sand out at its sides: to C or B.
        if k == 6 and item == 'i': return s.belt[11].low >= GAP and len(s.belt[11].b) < 3
        if k == 6: return s.eat(7, item, False) or s.eat(3, item, False)
        return s.eat(k, item, False)
    def other(s, i):
        if i != 5: return
        now = s.timer + s.unit5
        if now < s.full5: s.timer = now; return
        for item in (s.NEXT[s.last], s.NEXT[s.NEXT[s.last]], s.last):
            st = []
            for k, u in zip(s.near[5], s.used):
                l = s.load(k, item); st.append((k, u, l, k != 6 and l > 0, s.takes(k, item)))
            if any(a[3] and b[4] for a in st for b in st if a is not b): break
        else:
            s.timer = min(now, s.full5); return
        st = [(k, u + 1, l, g, t) for k, u, l, g, t in st]
        key = lambda x: (62 * (x[3] and not x[4]) + 31 * (x[3] or not x[4]) + x[2], -x[1])
        so = sorted(st, key=key)                          # stable; the longer unused first
        to = next((x for x in so if x[4]), None); fr = next((x for x in reversed(so) if x[3]), None)
        moved = ()
        if to and fr and (fr[2] != to[2] or not fr[4]):
            moved = (to[0], fr[0]); s.timer = now - s.full5
            if to[0] != 6: s.eat(to[0], item)
            elif item == 'i': s.put(11, 'i', False)
            else: s.eat(s.turns(6, 1, 7, s.eat(7, item, False), 3, s.eat(3, item, False)), item)
            o = s.ov[fr[0]]
            if item == 'c': o.coal -= 1
            elif item == 's': o.sand -= 1
            else: o.made -= 1
        else: s.timer = min(now, s.full5)
        s.last = item
        new = [(k, 0 if k in moved else u) for k, u, *_ in so]
        s.near[5] = [k for k, _ in new]
        s.used = [sum(v < u for _, v in new) for _, u in new]
P92.NEAR = {0: [1, 4], 3: [2, 5, 6, 8], 7: [5, 6], 5: [3, 6, 7]}
P92.ORDER = [0, 3, 4, 5, 7, 9, 10, 11, 12, 13, 14, 15]
