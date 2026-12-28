"""Runs show.bend's JavaScript build beside mini.py and compares every part of the state after every tick."""
import json, os, random, subprocess, sys
from mini import *
JS = '''
import lib from './show.mjs';
const list = x => { const r = []; while (x.$.endsWith('Con')) { r.push(x.head); x = x.tail; } return r; };
const plain = x => x === null || typeof x !== 'object' ? Number(x) : x.$ && (x.$ === 'Con' || x.$ === 'Nil') ? list(x).map(plain)
  : [x.$.split('.').pop(), ...Object.keys(x).filter(k => k !== '$').map(k => plain(x[k]))];
const [n, ...a] = process.argv.slice(2).map(Number);
let x = lib.begin(...a);
for (let i = 0; i < n; i++) { x = lib.next(x); console.log(JSON.stringify(plain(x.state))); }
'''
def belt(c):
    load = c[1]; return [load[i] for i in range(2, len(load), 2)] if load[0] != 'Empty' else []
# Where the parts of mini.py stand in each print's site: smelters, gates, outlet belt.
AT = ((0, 1, 2, 4, 3), (0, 3, 4, 5, 1))
def view(st, p):
    a, b, g, h, o = AT[p]; back = {a: 0, b: 1, o: 3}
    cells, order, levels, clock = st[1:5]; warm, fault = st[5:7]
    out = [cells[a][1:], cells[b][1:], [max(cells[g][1:]), max(cells[h][1:])]]
    return out + [[belt(cells[k]), cells[k][2], cells[k][3]] for k in (o, 6, 7, 8, 9)] + [[back.get(k, k) for k in order], levels, clock]
def mine(s):
    out = [[s.x[6][i], s.x[7][i], s.m[i], s.pr[i], s.tn[i]] for i in (0, 1)] + [[int(s.f[6]), int(s.f[7])]]
    for k in (3, 6, 7, 8, 9): out.append([s.b.get(k, []), s.lo.get(k, ONE), s.n[k]])
    return out + [s.order, [s.l[6], s.l[7]], s.clock]
def norm(v):
    return json.loads(json.dumps(v).replace('["True"]', '1').replace('["False"]', '0').replace('true', '1').replace('false', '0'))
tmp = sys.argv[1]; open(os.path.join(tmp, 'drive.mjs'), 'w').write(JS)
random.seed(int(sys.argv[2]) if len(sys.argv) > 2 else 1); n = 3000; jobs = []
for p in (0, 1):
    for t in (0, 1):
        for c in (0, 1):
            for r in ((3, 0, 6, 0), (random.randint(3, 11), 0, 6, 0), (random.randint(1, 9), random.randint(0, 4), random.randint(1, 20), random.randint(1, 4))):
                jobs.append((p, t, c) + r)
bad = 0
for j in range(0, len(jobs), 4):
    ps = [(a, subprocess.Popen(['node', '--stack-size=8000', os.path.join(tmp, 'drive.mjs'), str(n), *map(str, a)], stdout=subprocess.PIPE, text=True)) for a in jobs[j:j + 4]]
    for a, q in ps:
        lines = q.communicate()[0].splitlines(); p, t, c, cn, cd, sn, sd = a
        s = Two(('Float', 'Nominal')[t], ('gb', 'bg')[c ^ p], (SLOW, FAST)[p], ('gn', 'ng')[p])
        if p: s.order = [0, 3, 1, 6, 7, 8, 9, 10]
        ok = len(lines) == n
        for i, line in enumerate(lines):
            s.tick((cn, 60 * (cd + 1)), (sn, 60 * (sd + 1)))
            u, v = view(norm(json.loads(line)), p), mine(s); v = norm(v)
            if u != v: print('differs', a, 'tick', i + 1, '\n', u, '\n', v); ok = False; break
        bad += not ok
print(len(jobs), 'runs of', n, 'ticks,', bad, 'differ')
