"""A short machine for the 6x3 with three smelters of cost 185 (Python, for tests; not a proof).
A tick is that of B.step in model/Blocks.bend; compare.py checks it against the compiled model, tick for tick.

Ovens A 0 (left), C 1 (right), B 2 (top middle). Belt 8 brings coal up into sorter 6 (set to sand), belt 9 sand up into overflow
gate 5. Belt 3 takes A's silicon, belt 4 that of C (from behind) and B (from the side). The general part is explore/three's."""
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

class P185(Print):
    OVENS = (0, 1, 2); GATES = (5, 6); PARTS = 14
    BELTS = {3: SLOW, 4: SLOW, 8: FAST, 9: FAST, 10: SLOW, 11: SLOW}
    FEEDS = ((8, 'c'), (9, 's'))
    def leave(s, k, item):
        if k in (3, 4): s.sold += 1; return True
        A, C, B = 0, 1, 2
        ok = {o: s.eat(o, item, False) for o in (A, B, C)}
        if k == 8:            # coal, north into the sorter: west gate 5 (ahead A, else B), or east C
            to = s.turns(6, 1, C, ok[C], 'g5', ok[A] or ok[B])
            if to == 'g5': to = A if ok[A] else B
        else:                 # sand, north into gate 5: ahead B, else west A or east through the sorter C
            to = B if ok[B] else s.turns(5, 3, A, ok[A], C, ok[C])
        return to is not None and s.eat(to, item)
    def offer(s, i, k):
        if (i, k) == (0, 3): return s.put(3, 'i', False)
        if (i, k) == (1, 4): return s.put(4, 'i', False)
        if (i, k) == (2, 4): return s.put(4, 'i', True)
        return False
P185.NEAR = {0: [2, 3, 5, 7], 1: [2, 4, 6], 2: [0, 1, 4, 5, 6, 7]}
P185.ORDER = [0, 1, 2, 3, 4, 8, 9, 10, 11, 12, 13]
