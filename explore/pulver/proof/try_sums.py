"""Runs the 3x1 with random arrivals and checks the sums of PulvSums on every state: python3 explore/pulver/proof/try_sums.py
A small model of its own: blocks in random order each tick, d as in the proof. Tested, not proved."""
import random, struct, sys
f = lambda x: struct.unpack('f', struct.pack('f', x))[0]
def check(a, w, d, n, l, e, g, k, f0=0, f1=0):
    assert a or w == 39, 'rest'
    assert d + 39*k <= 40*k*(a+n+l) + g + w*k, 'line'
    assert d <= 80*k + (f0*k if a else 0), 'cap'
    if n + l and a < 2: assert d + e*k <= 80*k + (w*k if a else 0) + f1*k, 'due'
def run(seed, flt, S=43003360, ticks=6000):
    r = random.Random(seed); k = 1000; den = r.choice([40, 41, 50, 97]); x = 40*k//den
    a = l = n = d = got = made = 0; owed = 0.0; g = 0; w = 39; e = 29; p = 0.0; belt = []; out = None; worst = 0
    mode = r.choice(['even', 'late', 'lumps', 'random'])
    for t in range(ticks):
        # one scrap = 40k; the guarantee is x a tick, never a whole scrap behind
        need = g + x >= 40*k
        b = need or (mode == 'random' and r.random() < .02) or (mode == 'lumps' and t % 500 < 9) or (mode == 'even' and t % 7 == 0 and g > 20*k)
        g = max(0, g + x - 40*k) if b else g + x
        d += x; l += b
        while l and len(belt) < 3 and (not belt or belt[-1] >= .4*2**29): belt.append(0); l -= 1
        if l >= 5: l = 5; g = 0
        n = len(belt); check(a, w, d, n, l, e, g, k, 1, 1)
        order = [0, 3, 4]; r.shuffle(order); f0 = f1 = 1
        for i in order:
            if i == 0:
                f0 = 0
                if a and t:
                    p = f(p + 13421773/2**29) if flt else p + 1
                    got += 1; d = max(0, d - k)
                    if p >= (1 if flt else 40):
                        assert w == 0 and out is None, 'ends early or blocked'
                        p -= 1 if flt else 40; a -= 1; w = 39; out = 0; made += 1
                    else: w = max(0, w - 1)
            elif i == 3:
                f1 = 0
                if belt:
                    belt[0] += S; e = max(e - 1, 0)
                    if belt[0] >= 2**29:
                        if a < 10: belt.pop(0); a += 1; e = 29
                        else: belt[0] = 2**29; e = 1
                    for j in range(len(belt)):
                        if j or e == 29: belt[j] = min(belt[j] + S, belt[j-1] - .4*2**29 if j else 2**29)
                    e = max(e, 1)
                elif l == 0: pass
            elif out is not None:
                out += 18790482
                if out >= 2**29: out = None
            n = len(belt); check(a, w, d, n, l, e, g, k, f0, f1)
        worst = max(worst, d)
        assert flt or got <= 40*made + 40
    return worst/k
print('largest d in ticks:', max(run(s, s % 2) for s in range(400)), 'over 400 runs of 6000 ticks, no sum broken')
