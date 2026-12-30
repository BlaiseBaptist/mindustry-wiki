"""Tests the invariant of model/LinkCraft.bend on random crafters, supplies and receivers.

A crafter needs n[i] of input i a craft (store cap[i]), takes T ticks, and is asked for num/den products a tick.
Each input comes over lanes; lane k is asked for r[k] (the sum is n[i]*num) and is at most L[k] late:
its debt owed += r - den*brought, never below 0, is 0 after a tick that began with a full store, and never passes L.
Claim: the product's own debt D (0 whenever the receiver has no room) never passes B + num*(T+3), if
  den*(n-1) + sum L <= n*B,   n*(B + num*(T+4)) <= den*cap,   num*T <= den,  10 <= T.
"""
import random, sys
random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
worst = 0; runs = 0; ticks = 0
for run in range(6000):
    T = random.choice([10, 15, 20, random.randint(10, 40)]); num = random.randint(1, 5); den = num * T + random.choice([0, 0, random.randint(0, 60)])
    ins = []
    for _ in range(random.randint(1, 3)):
        n = random.randint(1, 4); k = random.randint(1, 3); left = n * num; rs = []
        for j in range(k): r = left if j == k - 1 else random.randint(0, left); rs.append(r); left -= r
        ins.append(dict(n=n, cap=random.randint(2 * n, 20), have=0, r=rs, L=[random.randint(den, 3 * den) for _ in rs], o=[0] * k))
    B = max(-(-(den * (s['n'] - 1) + sum(s['L'])) // s['n']) for s in ins)
    top = B + num * (T + 3)
    if any(s['n'] * (top + num) > den * s['cap'] for s in ins): continue
    runs += 1; q = p = w = D = 0; qcap = random.randint(1, 10); room = 5; lazy = random.random()
    for t in range(2500):
        ticks += 1
        for s in ins:
            for k, r in enumerate(s['r']):
                gap = s['cap'] - s['have']
                must = max(0, -(-(s['o'][k] + r - s['L'][k]) // den))
                b = must if random.random() < lazy else random.randint(must, must + 1)
                if gap == 0: s['o'][k] = 0
                else: b = min(b, gap); s['have'] += b; s['o'][k] = max(0, s['o'][k] + r - den * b)
        if random.random() < 0.02: room = random.choice([0, 0, 1, 2, 9])
        g = 0; full = room == 0
        if q < qcap and all(s['have'] >= s['n'] for s in ins):
            p += 1
            if p == T:
                p = 0
                for s in ins: s['have'] -= s['n']
                if room > 0: g = 1
                else: q += 1
        w += 1
        if w == 5:
            w = 0
            if q > 0 and room > g: q -= 1; g += 1
        D = 0 if full else max(0, D + num - den * g)
        assert D <= top, (run, t, D, top)
        assert D <= B + num * (p + ((w + (5 if p <= w else 0)) if q else 0)), ("shape", run, t)
        for s in ins: assert s['n'] * D <= den * s['have'] + sum(s['o']) + s['n'] * den * q, ("stock", run, t)
        worst = max(worst, D / top)
print(runs, "crafters,", ticks, "ticks, no failure; closest", round(worst, 3), "of the bound")
