"""python3 stress.py SECONDS ORDERS design.json...  runs a design in explore/sim2 with random placement and
neighbour orders and five supplies; prints how many runs are at full speed."""
import json, os, random, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
SIM = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../sim2/target/release/sim2')
SUP = {'exact': (1, 1), '+50%': (1.5, 1.5), 'coal x3': (3, 1), 'sand x1.8': (1, 1.8), '+2%': (1.02, 1.02)}
sec, n = sys.argv[1], int(sys.argv[2])
for f in sys.argv[3:]:
    d = json.load(open(f)); rnd = random.Random(7); jobs = []
    for name, (c, s) in SUP.items():
        for i in range(n):
            e = json.loads(json.dumps(d))
            if i: rnd.shuffle(e['tiles'])
            for q in e['inlets']: q['rate'] *= c if q['item'] == 'coal' else s
            jobs.append((name, i, e))
    def one(j):
        name, i, e = j
        with tempfile.NamedTemporaryFile('w', suffix='.json') as t:
            json.dump(e, t); t.flush()
            r = json.loads(subprocess.run([SIM, 'run', '--json', '--seconds', sec, '--neighbors', 'placed' if i == 0 else str(i), t.name], capture_output=True, text=True).stdout)
        ok = r['rate'] > d['want'] - 0.02 and all(x > 1.49 for x in r['smelters']) and not any('coal or sand' in p or 'no power' in p for p in r['problems'])
        return name, ok, r['status'], r['rate']
    with ThreadPoolExecutor(4) as p: res = list(p.map(one, jobs))
    bad = [r for r in res if not r[1]]
    print(os.path.basename(f), '%dx%d cost %s' % (r_['width'], r_['height'], r_['cost']) if (r_ := json.loads(subprocess.run([SIM, 'run', '--json', '--seconds', '120', f], capture_output=True, text=True).stdout)) else '',
          '%d of %d full speed' % (len(res) - len(bad), len(res)), {k: '%d/%d' % (sum(r[1] for r in res if r[0] == k), n) for k in SUP}, bad[:2])
