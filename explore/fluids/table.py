"""Writes tests/fixtures/banks/fluids/README.md's table: python3 explore/fluids/table.py"""
import glob, json, os
top = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
facts = json.load(open(f'{top}/explore/facts/facts.json'))
cost = {b['name']: b['totalBuildCost'] for k in ('crafters', 'transport') for b in facts[k]}
size = {b['name']: b['size'] for k in ('crafters', 'transport') for b in facts[k]}
cost.setdefault('power-node', 8)  # copper 2, lead 6: Blocks.java 2481
size.setdefault('power-node', 1)
MAKER = {'slag': ('melter', 'melter', 12), 'oil': ('spore-press', 'spore-press', 18), 'cryofluid': ('cryofluid-mixer', 'cryofluid-mixer', 12),
         'coal': ('coal-centrifuge', 'coal-centrifuge', 2), 'spores': ('cultivator', 'cultivator', 0.6)}
base = {r['id']: {x['machines']: x for x in r['rows']} for r in json.load(open(f'{top}/explore/baseline/results.json'))['recipes']}
rows = {}
for f in glob.glob(f'{top}/tests/fixtures/banks/fluids/*.json'):
    d = json.load(open(f))
    g, k, box = d['name'].split('-')
    w, h = map(int, box.split('x'))
    x1 = max(t['x'] + size[t['block']] for t in d['tiles']); y1 = max(t['y'] + size[t['block']] for t in d['tiles'])
    assert (x1, y1) == (w, h), f
    rows.setdefault((g, int(k[1:])), []).append((w * h, sum(cost[t['block']] for t in d['tiles']), box))
fmt = lambda v: f'{v:.2f}'.rstrip('0').rstrip('.')
for g, (m, _, rate) in MAKER.items():
    print(f'\n### {g[0].upper() + g[1:]} ({m})\n\n| machines | {g}/s | print | tiles | cost | score | calculator: score | calculator: print, cost |\n| --- | --- | --- | --- | --- | --- | --- | --- |')
    for k in range(1, 7):
        best = sorted(rows.get((g, k), []))
        ours = [(a, c, f'k{k}-{b}') for a, c, b in best[:1]]
        for n in range(2, k + 1):  # n copies of a smaller print
            q = -(-k // n)
            for a, c, b in sorted(rows.get((g, q), []))[:1]:
                ours.append((a * n * 1.2 ** (n - 1), c * n, f'{n} x k{q}-{b}'))
        s, c, name = min(ours)
        r = base[MAKER[g][1]][k]
        print(f"| {k} | {fmt(k * rate)} | {name} | {best[0][0] if best and 'x k' not in name else '-'} | {c} | {fmt(s)} | {fmt(r['score'])} | {r['copies']} x {r['width']}x{r['height']}, {r['totalCost']} |")
