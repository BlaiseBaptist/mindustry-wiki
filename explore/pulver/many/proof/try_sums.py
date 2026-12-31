"""The sums for m pulverizers behind sorters and gates, on random and hostile arrivals: python3 try_sums.py [RUNS]
A small model of its own: belt, stocks and crafts, blocks in random order each tick. The gate may hand scrap to any machine that isn't full (often the
worst), so nothing here depends on how it shares. Tested, not proved.
  line: d + 39mk <= 40k(A + n + l) + g + Wk      A: scrap in all machines, W: sum of w (39 for one without a craft)
  room: d + mk*e + 39mk <= 40k(A + n + 5) + Wk   e: visits of the belt until its entry has room, at most 5
  cap:  d <= CAP*k + u*k                         u: machines that still have their turn"""
import random, sys
ONE, GAP, S = 2**29, round(.4*2**29), 43003360
CAP = {2: 800, 3: 1200, 4: 1600}
def run(seed, m, ticks=5000):
    r = random.Random(seed); k = 1000; x = r.choice([m*k, m*k, m*k*39//40, m*k*3//4, m*k//2])
    a = [0]*m; w = [39]*m; c = [False]*m; d = g = l = 0; belt = []; e = 5; cap = CAP[m]; worst = 0; least = dict(line=1e9, room=1e9, cap=1e9)
    mode = r.choice(['late', 'early', 'random', 'lumps', 'flood']); pick = r.choice(['any', 'fullest', 'first'])
    def check(u):
        A, W, n = sum(a), sum(w), len(belt)
        for name, room in (('line', 40*k*(A+n+l) + g + W*k - d - 39*m*k), ('room', 40*k*(A+n+5) + W*k - d - m*k*e - 39*m*k), ('cap', cap*k + u*k - d)):
            least[name] = min(least[name], room/k); assert room >= 0, (name, seed, t, a, w, n, l, e, d/k, g/k)
    for t in range(ticks):
        must = g + x >= 40*k
        b = must or mode == 'flood' or mode == 'early' and r.random() < .3 or mode == 'random' and r.random() < .1 or mode == 'lumps' and t % 700 < 60
        g = max(0, g + x - 40*k) if b else g + x
        d += x; l += b
        for _ in range(6):
            if l and len(belt) < 3 and (not belt or belt[-1] >= GAP): belt.append(0); l -= 1; e = 5
        if l >= 5: l = 5; g = 0
        u = m; check(u)
        order = list(range(m+1)); r.shuffle(order)
        for i in order:
            if i < m:
                u -= 1
                if a[i] and t:
                    d = max(0, d-k)
                    if w[i] == 0: a[i] -= 1; w[i] = 39
                    else: w[i] -= 1
            elif belt:
                stuck = False
                belt[0] = min(belt[0]+S, ONE)
                if belt[0] == ONE:
                    can = [j for j in range(m) if a[j] < 10]
                    if can:
                        j = r.choice(can) if pick == 'any' else max(can, key=lambda j: a[j]) if pick == 'fullest' else can[0]
                        a[j] += 1; belt.pop(0)
                        if belt: belt[0] = min(belt[0]+S, ONE)
                        if belt and belt[0] == ONE:
                            can = [j for j in range(m) if a[j] < 10]
                            if can: a[can[0]] += 1; belt.pop(0)
                    else: stuck = True
                for j in range(1, len(belt)): belt[j] = max(belt[j], min(belt[j]+S, belt[j-1]-GAP))
                low = belt[-1] if belt else ONE
                true_e = max(0, -(-(GAP-low)//S))
                # after its turn the count is one less, or five again while all are full
                e = 5 if stuck else max(0, e-1)
                assert true_e <= e, ('visits', seed, t, true_e, e, belt)
            check(u)
        worst = max(worst, d/k)
    return worst, least
if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    for m in (2, 3, 4):
        res = [run(s, m) for s in range(n)]
        print(m, 'machines: largest lag', max(x[0] for x in res), 'ticks; least room', {q: min(x[1][q] for x in res) for q in ('line', 'room', 'cap')})
