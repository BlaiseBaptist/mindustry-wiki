"""Runs prints of the banks in sim.py and in model/GenBlocks.bend and compares belts, makers and what is sold after every tick.
usage: compare.py [-n ticks] [name part...]    needs bend on the PATH. Dry prints of class 1 and 1*; each one with both
timings, neighbours in placement and reversed order, and three supply rates. exits 1 if anything differs"""
import argparse, os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from cert import *
SIDE = re.search(r'const BEND_SIDE = `(.*?)`;', open(os.path.join(ROOT, 'tests/gen-traces.mjs')).read(), re.S)[1].replace('import ../../model/GenWetRecipes.bend as Wet\n', '')

def cases(jobs):
    out = []
    for i, (n, d) in enumerate(jobs):
        for v, (nominal, rev, load) in enumerate([(True, False, 1), (False, True, 1), (False, False, .7), (True, True, 1.3)]): out.append((i * 4 + v, n, d, nominal, rev, load))
    return out

def rates(p, r, load):
    top = {}
    for h, x in p.feeds: a = next(i['amount'] for i in r['inputItems'] if i['item'] == x); top[x] = min(round(load * 60000 * a * len(p.makers) / r['craftTimeTicks']), 8000 if p.B[h].b == 'conveyor' else 11000)
    return top

def program(cs, ticks):
    runs = ''
    for _, n, d, nominal, rev, load in cs:
        p, r, names, text = design(d, n); top = rates(p, r, load)
        text = re.sub(r'(G\.Inlet\{\d+n, \d+n, Game\.\w+\{\}, (\d+)n, )R\.Rate\{0n, 0n\}', lambda m: '%sR.Rate{%dn, 999n}' % (m[1], top[names[int(m[2])]]), text)
        luck = 'B.Luck{[%s], []}' % ', '.join('B.Row{[%s]}' % ', '.join('%dn' % j for j in range(len(p.near[k]) - 1, -1, -1)) for k in range(len([t for t in d['tiles'] if not t.get('outside')]))) if rev else 'B.no_luck()'
        runs += '    trace(%dn, G.init(G.Job{Rs.%s(), %s, M.%s{}, %s}))\n' % (ticks, RECIPES[r['name']], text.replace('\n', ' '), 'Nominal' if nominal else 'Float', luck)
    return SIDE + runs

def ours(c, ticks):
    """the same lines from sim.py, for the blocks of the print and the belts before inlets"""
    _, n, d, nominal, rev, load = c; p = Print(d); p.flow(); r = recipe(p); names = order(r); sim = Sim(p, nominal); top = rates(p, r, load); size = len([t for t in p.d['tiles'] if not t.get('outside')])
    if rev:
        for k in range(size): sim.near[k].reverse()
    first = p.feeds[0][1]; fs = [i for i, f in enumerate(p.feeds) if f[1] == first] + [i for i, f in enumerate(p.feeds) if f[1] != first]; level = {i: 0 for i in fs}; out = []; unit = 60000
    for _ in range(ticks):
        sim.begin(); sold = sim.sold
        for i in fs: level[i] += top[p.feeds[i][1]]; level[i] = min(level[i] - unit * sim.feed(i, min(6, level[i] // unit)), 5 * unit)
        sim.run(); row = []
        for k in range(size):
            t, b = sim.cells[k], p.B[k].b
            if b in SPEED: row.append('B/%s/%d' % (''.join('%d@%d,' % (names.index(a), q) for a, q in t['load']), t['low']))
            elif b in CRAFT: row.append('C/%s/%d/%d' % (''.join('%d,' % (t['made'] if x == sim.goal else t[x]) for x in names), t['prog'], t['turn']))
            elif b in LINKS: row.append('S/%s/%d' % (''.join('%d,' % t.get(x, 0) for x in names), t['turn']))
            else: row.append('-')
        out.append((sim.sold - sold, row))
    return out

def run(cs, ticks):
    with tempfile.NamedTemporaryFile('w', suffix='.bend', dir=os.path.join(ROOT, 'tests/model')) as f:
        f.write(program(cs, ticks)); f.flush(); r = subprocess.run(['bend', f.name], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    if r.returncode: raise SystemExit(r.stdout[-1500:] + r.stderr[-1500:])
    lines = r.stdout.rstrip().split('\n'); assert len(lines) == ticks * len(cs), (len(lines), lines[:3]); res = []
    for j, c in enumerate(cs):
        bad = ''
        for t, (a, (sold, row)) in enumerate(zip(lines[j * ticks:], ours(c, ticks))):
            s, cells, _, fault = a.split(' '); got = cells.split(';')[:len(row)]
            if int(s) != sold or got != row or fault != '0':
                bad = 'tick %d: sold %s here %d; %s' % (t, s, sold, [(k, x, y) for k, (x, y) in enumerate(zip(got, row)) if x != y][:2]); break
        res.append((c, bad))
    return res

if __name__ == '__main__':
    a = argparse.ArgumentParser(); a.add_argument('-n', type=int, default=700); a.add_argument('names', nargs='*'); a = a.parse_args()
    jobs = [(n, d) for _, n, d in load(a.names) if study(d)['class_'] in ('1', '1*') and recipe(Print(d))['name'] in RECIPES]; cs = cases(jobs)
    with ThreadPoolExecutor(4) as pool: res = sorted((x for r in pool.map(lambda c: run(c, a.n), [cs[i::16] for i in range(16) if i < len(cs)]) for x in r), key=lambda x: x[0][0])
    for (_, n, _, nominal, rev, l), bad in res:
        if bad: print(n, 'nominal' if nominal else 'float', 'reversed' if rev else 'placed', l, bad)
    print('%d prints, %d runs of %d ticks, %d differ' % (len(jobs), len(res), a.n, sum(bool(b) for _, b in res))); sys.exit(any(b for _, b in res))
