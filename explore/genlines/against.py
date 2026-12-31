"""lines.py against explore/sim2 (which is compared with the game): the items in every block of a print at 60 moments of a run,
with supply as given by the rate, the game's floats and the blocks in the order of the file. usage: against.py SIM2 [name...]"""
import subprocess, tempfile, json, argparse
from concurrent.futures import ThreadPoolExecutor
from lines import *
def mine(p, sim, at):
    out = {}; keep = {}; lev = [Fr(0)] * len(p.feeds); q = [Fr(sim.need[x] * len(p.makers), sim.T) for _, x in p.feeds]
    for t in range(1, max(at) + 1):
        sim.begin()
        for i in range(len(lev)):
            lev[i] += q[i]; n = sim.feed(i, min(9, int(lev[i]))); lev[i] = min(lev[i] - n, Fr(5))
        sim.run()
        if t in at: keep[t] = {k: dict(sim.cells[k]) for k in p.makers}; out[t] = {(b.x, b.y): count(sim, k) for k, b in enumerate(p.B) if b.b not in ('sink',) and b.own and sim.cells[k]}
    return out, keep
def count(sim, k):
    t, c = sim.p.B[k], sim.cells[k]
    if t.b in SPEED: return len(c['load'])
    if t.b in CRAFT: return [c[x] for x in sim.items]
    if t.b in LINKS: return [sum(c[i] for i in sim.kinds), len(c['buf'])]
    if t.b in HUBS: return sim.item_no(c['item']) if c['item'] else -1
    if t.b == 'junction': return [len(l) for l in c['lanes']]
    return None
def test(n, d, S, T=6000):
    p = Print(d); p.flow(); sim = Lines(p, False); at = [T * i // 60 for i in range(1, 61)]; a, sim_at = mine(p, sim, at); order = {i: j for j, i in enumerate(sim.items)}
    with tempfile.TemporaryDirectory() as w:
        json.dump(d, open(w + '/a.json', 'w')); c = subprocess.run([S, 'cases', '--ticks', str(T), '--feed', 'exact', '--neighbors', 'placed', 'a.json'], cwd=w, capture_output=True, text=True, check=True).stdout; open(w + '/c', 'w').write(c)
        def show(t): return t, subprocess.run([S, 'show', 'c', 'a.json', str(t)], cwd=w, capture_output=True, text=True, check=True).stdout.split('\n')
        with ThreadPoolExecutor(3) as ex: R = dict(ex.map(show, at))
    kinds = next(l for l in c.split('\n') if l.startswith('I\t')).split('\t')[1].split(',') if '\nI\t' in c else None
    for t in a:
        for k in p.makers: a[t][p.B[k].x, p.B[k].y] = [sim_at[t][k].get(x, 0) if x in sim.need else sim_at[t][k]['made'] if x == sim.goal else 0 for x in kinds]
    return a, R, p, kinds
def same(n, d, S, T=6000):
    """how many blocks differ at how many moments, and the first difference"""
    a, R, p, kinds = test(n, d, S, T); bad = 0; first = ''; seen = 0
    for t in sorted(a):
        for l in R[t][1:]:
            f = l.split()
            if len(f) < 5 or f[1] not in ('conveyor', 'titanium-conveyor', 'armored-conveyor', 'router', 'distributor', 'junction', 'bridge-conveyor', 'phase-conveyor') and f[1] not in CRAFT: continue
            at = tuple(map(int, f[2].split(','))); v = [int(x) if x.lstrip('-').isdigit() else x for x in f[4:]]; b = f[1]
            if at not in a[t]: continue
            w = a[t][at]; seen += 1
            if b in SPEED: v = v[0]
            elif b in CRAFT: v = v[:len(kinds)]
            elif b in HUBS: v = int(v[0] != -1); w = int(w != -1)
            elif b == 'junction':
                q = []; i = 0
                for _ in range(4): q.append(v[i]); i += 1 + 2 * v[i]
                v = q
            else:
                m = len(kinds); v = [sum(v[:m]), v[m + 3] if b == 'bridge-conveyor' else 0]
            if v != w: bad += 1; first = first or 'tick %d %s %s: sim2 %s, here %s' % (t, b, at, v, w)
    return '%-32s %d blocks at 60 moments of %d ticks, %d differ %s' % (n, seen, T, bad, first)
if __name__ == '__main__':
    S = sys.argv[1]; J = list(load(sys.argv[2:])); bad = [print(r, flush=True) for r in ThreadPoolExecutor(3).map(lambda j: same(j[1], j[2], S), J)]
