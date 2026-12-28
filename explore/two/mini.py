"""The short machine of the two-smelter prints in Python: p_k2_cost127 (outlet a plain conveyor) and
p_k2_6x2 (outlet titanium, the same machine turned by a quarter). For exploring, not a proof."""
ONE = 536870912; GAP = 214748368; MID = 268435456; SIDE = 375809632
M32 = (1 << 32) - 1
SLOW, FAST = 18790482, 43003360
def nearest(s, half):
    bit = 2 * half
    return ((s + (half - 1 if s & bit == 0 else half)) & M32) & ~(bit - 1) & M32
def rounded(s):
    if s < 16777216: return s
    n, half, fits = 7, 1, s < 33554432
    while n > 0 and not fits:
        fits = s < half * 67108864; half *= 2; n -= 1
    return nearest(s, half)
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p, v): return min(rounded(p + v), ONE)
def follow(q, ahead, v): return min(rounded(q + min(above(above(ahead, GAP), q), v)), ONE)

def roll(b, v, give):
    """One visit of a belt that isn't empty: (items after it, items that left)."""
    p, rest, out = lead(b[0], v), b[1:], 0
    while p >= ONE and give():
        out += 1
        if not rest: return [], out
        p, rest = lead(rest[0], v), rest[1:]
    nb = [p]
    for q in rest: nb.append(follow(q, nb[-1], v))
    return nb, out

class Two:
    COAL, SAND, OUT = 6, 7, 3
    def __init__(s, timing='Float', ks=('g', 'b'), out=SLOW, ks2=('g', 'n')):
        s.g, s.fu = (13421773, ONE) if timing == 'Float' else (1, 40)
        s.ks = (ks, ks2); s.v = {3: out, 6: FAST, 7: FAST}
        s.x = {6: [0, 0], 7: [0, 0]}                       # coal and sand of the two smelters
        s.m = [0, 0]; s.pr = [0, 0]; s.tn = [0, 0]
        s.f = {6: False, 7: False}                         # which smelter the gate serves next
        s.b = {3: [], 6: [], 7: []}; s.lo = {3: ONE, 6: ONE, 7: ONE}
        s.n = {k: 0 for k in (3, 6, 7, 8, 9)}
        s.order = [0, 1, 3, 6, 7, 8, 9, 10]; s.l = {6: 0, 7: 0}; s.clock = 0; s.warm = False; s.lost = False
    def push(s, k, y):
        s.b[k].append(y)
        if s.n[k] == 60: s.todo.append(k)
        s.n[k] = 0
    def feed(s, k, r):
        num, unit = r; lv = s.l[k] + num; c = 0
        for _ in range(6):
            if unit <= lv and s.lo[k] >= GAP and len(s.b[k]) < 3: s.push(k, 0); lv -= unit; c += 1
        s.l[k] = min(lv, 5 * unit); return c
    def gate(s, k):
        "an item at the end of supply belt k: to the smelters in turn, or to the one with room"
        x = s.x[k]; ok = [x[0] < 10, x[1] < 10]
        if not any(ok): return False
        if all(ok): i = int(s.f[k]); s.f[k] = not s.f[k]
        else: i = ok.index(True)
        x[i] += 1; s.got.append((k, i)); return True
    def ways(s, i):
        "where smelter i can put a silicon: [(place in its list, entry position)]"
        if len(s.b[3]) == 3: return []
        back, side = s.lo[3] >= GAP, s.lo[3] > SIDE
        r = [(k, 0 if w == 'g' else MID) for k, w in enumerate(s.ks[i]) if {'g': back, 'b': side, 'n': False}[w]]
        return [e for e in r if e[0] >= s.tn[i]] + [e for e in r if e[0] < s.tn[i]]
    def offer(s, i):
        w = s.ways(i)
        if not w: return False
        s.push(3, w[0][1]); s.tn[i] = w[0][0] + 1; s.sent.append((i, w[0][1])); return True
    def smelter(s, i):
        c, d = s.x[6], s.x[7]
        if s.warm and s.m[i] < 10 and c[i] >= 1 and d[i] >= 2:
            p = rounded(s.pr[i] + s.g); s.worked[i] = True
            if p < s.fu: s.pr[i] = p
            else:
                c[i] -= 1; d[i] -= 2; s.pr[i] = p - s.fu; s.made[i] = True
                if not s.offer(i): s.m[i] += 1
        if s.fire and s.m[i] >= 1 and s.offer(i): s.m[i] -= 1
    def visit(s, k):
        "True: the block fell asleep"
        if k < 2: s.smelter(k); return False
        if k == 10: return False
        if k in (8, 9) or not s.b[k]:
            if k < 8: s.lo[k] = ONE
            s.n[k] = min(60, s.n[k] + 1); return s.n[k] == 60
        s.b[k], out = roll(s.b[k], s.v[k], (lambda: True) if k == 3 else (lambda: s.gate(k)))
        s.lo[k] = min(s.b[k], default=ONE); s.n[k] = 0
        if k == 3: s.sold += out
        return False
    def start(s, r1, r2):
        s.clock = 0 if s.clock >= 19 else s.clock + 1; s.fire = s.clock % 5 == 0
        s.todo = list(s.order); s.done = []; s.sold = 0; s.got = []; s.sent = []
        s.worked = [False, False]; s.made = [False, False]
        s.c = (s.feed(6, r1), s.feed(7, r2)); s.fuel = 44
    def next(s):
        s.fuel -= 1; k = s.todo.pop(0)
        if s.visit(k):
            if s.todo: s.todo.insert(0, s.todo.pop())
        else: s.done.append(k)
        return k
    def tick(s, r1, r2):
        s.start(r1, r2)
        while s.todo:
            if s.fuel == 0: s.lost = True; break
            s.next()
        s.order = s.done + s.todo; s.warm = True
