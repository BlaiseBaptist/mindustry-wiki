"""Random runs of the 24-tile print four() with the ghosts of its proof.
Every fact that model/FourAny.bend keeps is checked after every single block
update: any update order, any neighbour that has room may get an item, items
arrive unevenly but keep the guaranteed rate. usage: invariant.py SEED SECONDS"""
import random, sys, time
from fractions import Fraction
ONE, GAP, SIDE, MID, SPEED = 1 << 29, 214748368, 375809632, 268435456, 43003360
W, LACK, WHOLE = (40, 20), (2156, 1176), (2000, 1000)   # coal, sand
HARD = (2157, 1177)

def rounded(s):
    if s < 1 << 24: return s
    bit = 1 << (s.bit_length() - 24)
    q, r = divmod(s, bit)
    return (q + (2 * r > bit or (2 * r == bit and q & 1))) * bit
def above(a, b): return rounded(a - b) if b < a else 0
def roll(load):
    out = 0
    while load:
        a = min(rounded(load[0] + SPEED), ONE)
        if a < ONE:
            new = [a]
            for q in load[1:]: new.append(min(rounded(q + min(above(above(new[-1], GAP), q), SPEED)), ONE))
            return new, min(new), out
        load, out = load[1:], out + 1
    return [], ONE, out

class Pot:
    def __init__(s): s.n = [0, 0]; s.made = 0; s.r = 39; s.did = 0; s.v = 0

def run(rng, ticks):
    nominal = rng.random() < .5
    m = rng.randint(1, 40); l = rng.choice([4 * m, 4 * m, rng.randint(1, 4 * m)])
    # the guaranteed rate num/den of each inlet covers l
    rate = [Fraction(l, w * m) * (1 if rng.random() < .6 else Fraction(rng.randint(100, 130), 100)) for w in W]
    rate = [min(x, Fraction(1)) for x in rate]
    pots = [Pot() for _ in range(4)]            # A, C, D, E: halves are 0,1 and 2,3
    end, link, level, debt, g = [0, 0], [0, 0], [0, 0], [Fraction(0)] * 2, [0, 0]
    count, had, warm, clock = 0, False, False, 0
    belt = [([], ONE), ([], ONE)]; rear = [0, 0]; u = [0, 0]
    burst, style = [0, 0], rng.random()
    work = 0; owedt = 0; worst = 0
    for tick in range(ticks):
        clock = (clock + 1) % 20; fire = clock % 5 == 0; phi1 = (-clock - 1) % 5
        S = lambda o: sum(p.n[o] for p in pots)
        R = lambda: sum(p.r for p in pots)
        B = lambda o: W[o] * (S(o) + end[o] + link[o]) + R()
        Bs = lambda o: W[o] * (S(o) + end[o]) + R()
        held0 = [m * B(o) + g[o] for o in (0, 1)]
        for p in pots: p.did = p.v = 0
        go = warm and had and count == 1
        y = 2 if go or not had else 1
        B0 = [0, 0]
        for o in (0, 1):
            q = W[o] * m; before = B(o)
            if burst[o] <= 0: burst[o] = rng.randint(1, 60) if style > .2 else 1; mode = rng.random(); burst_on = mode < .5; run.on[o] = burst_on
            burst[o] -= 1
            must = debt[o] + rate[o] >= 1
            b = must and level[o] < 5 or run.on[o] or rng.random() < .1
            total = level[o] + b; k = min(total, 10 - link[o], 6)
            oldx = link[o]; link[o] += k; rest = total - k
            level[o] = min(rest, 5)
            debt[o] = 0 if level[o] == 5 else max(debt[o] + rate[o] - b, 0)
            assert debt[o] < 1
            new = max(g[o] + l - k * q, 0); lost = new > 5 * q; g[o] = min(new, 5 * q)
            assert g[o] <= q * (level[o] + debt[o])
            if lost: assert k == 0 and link[o] == 10 and before >= HARD[o] + 4 * y + 4
            B0[o] = B(o)
        idle = [u[h] == 0 and fire and rear[h] == 0 and (5 * u[h] == 0) for h in (0, 1)]
        for h in (0, 1):
            Y0 = 5 * u[h] + (phi1 + 1) % 5
            assert rear[h] <= Y0
            idle[h] = Y0 == 0
            if not idle[h]: u[h] = (Y0 - 1 - phi1) // 5; assert 5 * u[h] + phi1 == Y0 - 1
            else: u[h] = 0; assert phi1 == 4
        fP, fX, fB = [0, 0], [0, 0], [0, 0]; sold = 0; stalled = False
        done0 = 40 * (sum(p.made for p in pots) + sum(len(b[0]) for b in belt)) - R()
        def check():
            nonlocal stalled
            did = sum(p.did for p in pots); v = sum(p.v for p in pots)
            for o in (0, 1):
                q = W[o] * m
                assert B0[o] <= B(o) + did
                assert (go and not fX[o]) or link[o] <= 9 or g[o] + l * y <= 5 * q or HARD[o] + 4 * y + 4 <= B(o) + did, 'F2'
                if go: assert fX[o] or end[o] <= 9 or WHOLE[o] - 4 <= Bs(o) + did, 'F1 go'
                else: assert not fP[o] or end[o] <= 9 or WHOLE[o] <= Bs(o) + did, 'F1'
            assert v <= did or B(0) <= LACK[0] or B(1) <= LACK[1], 'stall'
            for h in (0, 1):
                a, c = pots[2 * h:2 * h + 2]; Y = 5 * u[h] + phi1; M = a.made + c.made; unv = 2 - a.v - c.v
                assert rear[h] <= Y or (rear[h] <= 1 + Y and not fB[h])
                normal = 40 * M + 2 * Y + unv <= 8 + a.r + c.r
                assert normal or (idle[h] and rear[h] == 0 and u[h] == 0 and 40 * M + unv <= 10 + a.r + c.r
                    and (not a.v or a.made == 0) and (not c.v or c.made == 0)), 'half'
                assert len(belt[h][0]) == 0 or rear[h] >= 1
            done = 40 * (sold + sum(p.made for p in pots) + sum(len(b[0]) for b in belt)) - R()
            if nominal: assert done0 + did <= done
        check()
        order = [('s', i) for i in range(4)] + [(k, o) for k in 'px' for o in (0, 1)] + [('b', 0), ('b', 1)]
        if run.fixed: order = run.order
        else: rng.shuffle(order)
        def ship(i):
            h = i // 2; load, low = belt[h]
            if len(load) < 3 and (low > SIDE if i % 2 == 0 else low >= GAP):
                belt[h] = (load + [MID if i % 2 == 0 else 0], low); rear[h] = max(13, rear[h] + 5); u[h] += 3
                return True
            return False
        for kind, i in order:
            if kind == 's':
                p = pots[i]; assert p.made < 10; p.v = 1
                if warm and p.n[0] >= 1 and p.n[1] >= 2:
                    p.did = 1
                    if p.r: p.r -= 1
                    elif nominal or rng.random() < .97:
                        p.r = 39; p.n[0] -= 1; p.n[1] -= 2; p.made += 1
                        if ship(i): p.made -= 1
                if fire and p.made and ship(i): p.made -= 1
            elif kind == 'p':
                fP[i] = 1; room = [p for p in pots if p.n[i] < 10]
                if end[i] and room:
                    end[i] -= 1; (min(room, key=lambda p: p.n[i]) if rng.random() < run.greedy else rng.choice(room)).n[i] += 1
            elif kind == 'x':
                fX[i] = 1
                if go and link[i] and end[i] < 10: link[i] -= 1; end[i] += 1
            else:
                fB[i] = 1; load, low, out = roll(belt[i][0]); belt[i] = (load, low); rear[i] = max(rear[i] - 1, 0) if load else 0; sold += out
            check()
        count = 0 if go or not had else 1; had = True; warm = True
        did = sum(p.did for p in pots)
        for o in (0, 1):
            assert held0[o] + l <= m * B(o) + g[o] + m * did or m * (LACK[o] + 1) + 5 * W[o] * m <= m * B(o) + g[o]
        assert l <= m * did or m * B(0) + g[0] < m * (LACK[0] + 1) + 200 * m or m * B(1) + g[1] < m * (LACK[1] + 1) + 100 * m
        owedt += l; work += m * did; worst = max(worst, (owedt - work) / m)
    return worst
run.on = [False, False]
seed, limit = int(sys.argv[1]), float(sys.argv[2]); rng = random.Random(seed); t0 = time.time(); n = ticks = 0; worst = 0
while time.time() - t0 < limit:
    run.fixed = rng.random() < .3; run.greedy = rng.choice([0, 1, .5])
    run.order = [('s', i) for i in range(4)] + [(k, o) for k in 'px' for o in (0, 1)] + [('b', 0), ('b', 1)]; rng.shuffle(run.order)
    T = rng.choice([500, 3000]); worst = max(worst, run(rng, T)); n += 1; ticks += T
print(f'seed {seed}: {n} runs, {ticks} ticks, every fact held; at most {worst:.0f} smelter ticks behind')
