"""The short machine (seven.h) against the compiled B.step: whole state, tick for tick.
usage: compare.py drive.mjs trace seed cases ticks"""
import sys, json, random, subprocess, threading, os, itertools
HERE = os.path.dirname(os.path.abspath(__file__))
def rate(rng, lo, hi):
    k = rng.choice(['exact', 'exact', 'top', 'near', 'any'])
    if k == 'exact': return lo
    if k == 'top': return (hi, 0)
    if k == 'near': d = rng.choice([7, 100, 997]); return ((lo[0] * d) // (lo[1] + 1) + 1, d - 1)
    d = rng.randint(1, 60); a = -(-lo[0] * d // (lo[1] + 1)); return (rng.randint(a, max(a, hi * d)), d - 1)
def case(rng, ticks):
    ask = (21, 1)
    if rng.random() < .6: d = rng.choice([1, 2, 3, 7, 10, 60, 100]); ask = (rng.randint(1, 21 * d // 2), d - 1)
    return dict(float=rng.random() < .5, rates=[rate(rng, ask, 11), rate(rng, (2 * ask[0], ask[1]), 30)], ticks=ticks,
        orders=[[rng.randint(0, 7) for _ in range(8)] for _ in range(28)], used=[[rng.randint(0, 4) for _ in range(4)] for _ in range(28)])
def flat(c):
    v = [int(c['float'])] + [x for n, p in c['rates'] for x in (n, p + 1)] + [c['ticks']]
    return ' '.join(map(str, v + [x for r in c['orders'] + c['used'] for x in r]))
def run(cmd, lines):
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
    threading.Thread(target=lambda: (p.stdin.write('\n'.join(lines) + '\n'), p.stdin.close())).start(); return p
if __name__ == '__main__':
    drive, trace, seed, n, ticks = sys.argv[1], sys.argv[2], *map(int, sys.argv[3:6]); rng = random.Random(seed)
    cs = [case(rng, ticks) for _ in range(n)]
    a = run(['node', os.path.join(HERE, 'trace.mjs'), drive], map(json.dumps, cs)); b = run([trace], map(flat, cs))
    for i, (x, y) in enumerate(itertools.zip_longest(a.stdout, b.stdout)):
        if x != y:
            print('DIFFERS in case', i // ticks, 'at tick', i % ticks + 1, cs[i // ticks]['rates'])
            for u, v in zip(json.loads(x), json.loads(y)):
                if u != v: print(' model', u, '\n short', v)
            a.kill(); b.kill(); sys.exit(1)
    print('seed', seed, 'cases', n, 'ticks compared', n * ticks, 'all equal')
