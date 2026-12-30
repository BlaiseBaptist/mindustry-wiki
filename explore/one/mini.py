# Python copy of the short machine of model/FourRuns.bend (for exploring invariants; not a proof).
ONE = 536870912; GAP = 214748368; SPEED = 18790482; G = 13421773; FU = ONE
M32 = (1 << 32) - 1
def nearest(s, half):
    bit = 2 * half
    tie = half - 1 if (s & bit) == 0 else half
    return ((s + tie) & M32) & ~(bit - 1) & M32
def rounded(s):
    if s < 16777216: return s
    n, half, fits = 7, 1, s < 33554432
    while n > 0 and not fits:
        fits = s < half * 67108864; half *= 2; n -= 1
    return nearest(s, half)
def within(x): return min(x, ONE)
def above(a, b): return rounded(a - b) if b < a else 0
def lead(p): return within(min(rounded(p + SPEED), ONE))
def follow(q, ahead): return within(min(rounded(q + min(above(above(ahead, GAP), q), SPEED)), ONE))

class S:
    def __init__(s):
        s.a = s.s = s.m = 0; s.pr = 0; s.tn = 0
        s.b = {1: [], 2: [], 3: []}; s.lo = {1: ONE, 2: ONE, 3: ONE}; s.n = {1: 0, 2: 0, 3: 0, 5: 0, 6: 0}
        s.order = [0, 1, 2, 3, 5, 6, 7]; s.l = {1: 0, 2: 0}; s.clock = 0; s.warm = False; s.lost = False
        s.sold = 0
def can3(s, k): return s.lo[k] >= GAP and len(s.b[k]) < 3
def push(s, k, todo):
    s.b[k].append(0)
    if s.n[k] == 60: todo.append(k)
    s.n[k] = 0
def feed(s, k, num, unit, todo):
    lv = s.l[k] + num; cnt = 0
    for _ in range(6):
        if unit <= lv and can3(s, k):
            push(s, k, todo); lv -= unit; cnt += 1
    s.l[k] = min(lv, 5 * unit); return cnt
def belt(s, k):
    """returns number of items that left"""
    b = s.b[k]; out = 0
    def room():
        if k == 3: return True
        return (s.a if k == 1 else s.s) + out < 10
    if not b: return None
    p = lead(b[0]); rest = b[1:]
    while True:
        if p >= ONE and room():
            out += 1
            if not rest:
                nb = []; break
            p = lead(rest[0]); rest = rest[1:]
        else:
            nb = [p]; ahead = p
            for q in rest:
                ahead = follow(q, ahead); nb.append(ahead)
            break
    s.b[k] = nb; s.lo[k] = min(nb) if nb else ONE
    if k == 1: s.a += out
    elif k == 2: s.s += out
    else: s.sold += out
    return out
def smelter(s, fire, todo, order_ok=True):
    worked = False
    opened = s.lo[3] >= GAP
    def offer():
        if opened and len(s.b[3]) < 3:
            push(s, 3, todo); return True
        return False
    if s.warm and s.m < 10 and s.a >= 1 and s.s >= 2:
        p = rounded(s.pr + G); worked = True
        if p < FU: s.pr = within(p)
        else:
            s.a -= 1; s.s -= 2; s.pr = within(p - FU)
            if not offer(): s.m += 1
    if fire and s.m >= 1:
        if offer(): s.m -= 1
    return worked
def tick(s, r1, r2):
    now = 0 if s.clock >= 19 else s.clock + 1
    fire = now % 5 == 0
    todo = list(s.order); done = []
    c1 = feed(s, 1, r1[0], r1[1], todo); c2 = feed(s, 2, r2[0], r2[1], todo)
    worked = False; fuel = 32; ev = {'c1': c1, 'c2': c2, 'in1': 0, 'in2': 0, 'vis': []}
    while todo:
        if fuel == 0: s.lost = True; break
        fuel -= 1
        i = todo.pop(0); ev['vis'].append(i)
        if i == 0:
            worked = smelter(s, fire, todo); done.append(0)
        elif i in (1, 2, 3):
            r = belt(s, i)
            if r is None:
                s.lo[i] = ONE
                if s.n[i] < 60: s.n[i] += 1
                if s.n[i] == 60:
                    if todo: todo.insert(0, todo.pop())
                else: done.append(i)
            else:
                s.n[i] = 0; done.append(i)
                if i == 1: ev['in1'] = r
                if i == 2: ev['in2'] = r
        elif i in (5, 6):
            if s.n[i] < 60: s.n[i] += 1
            if s.n[i] == 60:
                if todo: todo.insert(0, todo.pop())
            else: done.append(i)
        else: done.append(i)
    s.order = done; s.clock = now; s.warm = True
    return worked, ev
if __name__ == '__main__':
    import sys
    cn, cd, sn, sd = [int(x) for x in sys.argv[1:5]]; T = int(sys.argv[5])
    r1 = (cn, 60 * (cd + 1)); r2 = (sn, 60 * (sd + 1))
    s = S(); lost = []
    for t in range(1, T + 1):
        w, ev = tick(s, r1, r2)
        if not w: lost.append(t)
    print('lost', len(lost), lost[:120], 'last', lost[-1] if lost else None)
    print('a', s.a, 's', s.s, 'm', s.m, 'b', s.b, 'order', s.order, 'l', s.l, 'sold', s.sold, 'fault', s.lost)
