"""The short machines against the compiled B.step, whole state, tick for tick.
usage: compare.py drive.mjs seed cases ticks"""
import sys, json, random, subprocess, os
from mini import P63, P92
HERE = os.path.dirname(os.path.abspath(__file__))
def rate(rng, lo, hi=11):
    k = rng.choice(['exact', 'top', 'near', 'any', 'any'])
    if k == 'exact': return lo
    if k == 'top': return (hi, 0)
    if k == 'near': d = rng.choice([7, 100, 997]); return ((lo[0] * d) // (lo[1] + 1) + 1, d - 1)
    d = rng.randint(1, 60); a = -(-lo[0] * d // (lo[1] + 1)); return (rng.randint(a, max(a, hi * d)), d - 1)
def permute(codes, ws):
    ws = list(ws); o = []
    for c in codes:
        if not ws: break
        o.append(ws.pop(min(c, len(ws) - 1)))
    return o + ws
def case(rng, ticks, wide, built=False, full=False):
    P = P92 if wide else P63
    orders = [[rng.randint(0, 5) for _ in range(6)] for _ in range(P.PARTS)]
    used = [[rng.randint(0, 4) for _ in range(4)] for _ in range(P.PARTS)]
    # What is asked, silicon a second: the full 9/2 or less, down to almost nothing. The supply is at least its use.
    ask = (9, 1) if full or rng.random() < .3 else (lambda d: (rng.randint(1, max(1, 9 * d // 2)), d - 1))(rng.choice([1, 2, 3, 7, 10, 60, 100]))
    if ask[0] * 2 > 9 * (ask[1] + 1): ask = (9, 1)
    c = dict(wide=wide, ask=ask, float=rng.random() < .5, rates=[rate(rng, ask), rate(rng, (2 * ask[0], ask[1]))], orders=orders, used=used, ticks=ticks)
    if built: c['order'] = rng.sample(P.ORDER, len(P.ORDER))
    return c
def machine(c):
    P = P92 if c['wide'] else P63
    near = {i: permute(c['orders'][i], ws) for i, ws in P.NEAR.items()}
    s = P(c['float'], c['rates'], c.get('order') or P.ORDER, near)
    if c['wide']:
        u = c['used'][5][:3]; s.used = [sum(v < x for v in u) for x in u]
    return s
if __name__ == '__main__':
    drive, seed, n, ticks = sys.argv[1], *map(int, sys.argv[2:5])
    rng = random.Random(seed); total = 0
    cs = [case(rng, ticks, bool(i % 2), i % 3 == 0) for i in range(n)]
    p = subprocess.Popen(['node', os.path.join(HERE, 'trace.mjs'), drive], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    import threading
    threading.Thread(target=lambda: (p.stdin.write('\n'.join(map(json.dumps, cs)) + '\n'), p.stdin.close())).start()
    for c in cs:
        s = machine(c)
        for t in range(1, ticks + 1):
            s.tick(); want = json.loads(p.stdout.readline()); got = json.loads(json.dumps(s.state())); total += 1
            if want != got:
                print('DIFFERS at tick', t, 'case', json.dumps(c))
                for a, b in zip(want, got):
                    if a != b: print(' model', a, '\n short', b)
                p.kill(); sys.exit(1)
    print('seed', seed, 'cases', n, 'ticks compared', total, 'all equal')
