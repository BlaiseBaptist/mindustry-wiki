"""plans.py: for each number of pulverizers the best plan from our prints, copies included, and what the calculator makes (calculator.jsonl).
Sizes of ours: the fixtures k1 to kN in tests/fixtures/banks/pulver. Prints a table; rows with the same two answers are joined."""
import glob, json, os, re
here = os.path.dirname(os.path.abspath(__file__)); bank = os.path.join(here, '../../../tests/fixtures/banks/pulver')
COST = {'pulverizer': 55, 'power-node': 8, 'power-node-large': 18, 'large-power-node': 18, 'sorter': 4, 'inverted-sorter': 4, 'underflow-gate': 6, 'overflow-gate': 6, 'conveyor': 1, 'titanium-conveyor': 3, 'unloader': 55, 'phase-conveyor': 32}
ours = {1: (3, 67), 2: (4, 122), 3: (7, 233), 4: (8, 242)}   # tests/fixtures/banks/pulver/README.md of claude/bend2-pulver
for f in glob.glob(bank + '/k*.json'):
    n, w, h = map(int, re.match(r'k(\d+)-(\d+)x(\d+)', os.path.basename(f)).groups())
    if n > 4: ours[n] = min(ours.get(n, (1e9, 0)), (w * h, sum(COST[t['block']] for t in json.load(open(f))['tiles'])))
calc = {r['n']: r for r in map(json.loads, open(here + '/calculator.jsonl'))}
rows = []
for n in sorted(calc):
    best = min((round(a * c * 1.2 ** (c - 1), 4), c, p * c, k) for k, (a, p) in ours.items() for c in range(1, 60) if k * c >= n)
    s, c, p, k = best; r = calc[n]
    rows.append((n, k, c, ours[k][0], s, p, r['copies'], r['score'], r['cost']))
print('| pulverizers | sand/s up to | ours: copies x machines | tiles each | score | cost | calculator: copies | score | cost | score, ours to theirs |'); print('| ' + ' | '.join(['---'] * 10) + ' |')
i = 0
while i < len(rows):
    j = i
    while j + 1 < len(rows) and rows[j + 1][1:] == rows[i][1:]: j += 1
    n, k, c, a, s, p, cc, cs, cp = rows[i]; m = rows[j][0]
    print(f"| {n if n == m else f'{n} to {m}'} | {m * 1.5:g} | {c} x {k} | {a} | {round(s, 2):g} | {p} | {cc} | {cs:g} | {cp} | {s / cs:.0%} |"); i = j + 1
