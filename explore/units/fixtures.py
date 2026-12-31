#!/usr/bin/env python3
"""Turns the prints that passed (results/prints) into tests/fixtures/units/*.txt, the cheapest of each case, and writes TABLE.md:
what the calculator offers (results/offers12.json, measured by offers.mjs) against the best print here for the same rate.
  python3 explore/units/fixtures.py     (needs build/site, as offers.mjs does)"""
import json, pathlib
here = pathlib.Path(__file__).resolve().parent; root = here.parents[1]
cost = {k: sum(b['req'].values()) for k, b in json.load(open(root / 'build/site/blueprints/data.json'))['blocks'].items()}; out = root / 'tests/fixtures/units'; out.mkdir(parents=True, exist_ok=True)
score = lambda a, n: a * n * 1.2 ** (n - 1)
best = {}
for f in sorted((here / 'results/prints').glob('*.txt')):
    for text in f.read_text().split('END\n'):
        if not text.strip(): continue
        head = text.split('\n')[0].split(); lines = [l.split() for l in text.split('\n')[1:] if l]
        items = {l[1] for l in lines if l[0] == 'I'}
        p = dict(file=f.stem, w=int(head[2]), h=int(head[3]), unit=head[4], rate=float(head[5]), cost=sum(cost[l[1]] for l in lines if l[0] == 'B'),
                 kind='parts' if 'silicon' in items else 'tree', text=text + 'END\n')
        k = (p['unit'], p['kind'], p['rate'], p['w'] * p['h'])
        if f.stem not in best or (p['w'] * p['h'], p['cost']) < (best[f.stem]['w'] * best[f.stem]['h'], best[f.stem]['cost']): best[f.stem] = p
prints = list(best.values())
for old in out.glob('*.txt'): old.unlink()
for p in prints:
    p['name'] = f"{p['unit']}-{p['kind']}-{p['w']}x{p['h']}"
    l = p['text'].split('\n'); h = l[0].split(); h[1] = p['name']; l[0] = ' '.join(h); p['text'] = '\n'.join(l)
faster = {}
for p in prints:
    if p['name'] not in faster or p['rate'] > faster[p['name']]['rate']: faster[p['name']] = p
prints = list(faster.values())
for p in prints: (out / (p['name'] + '.txt')).write_text(p['text'])
rows = []
for o in json.load(open(here / 'results/offers12.json')):
    c = []
    for p in prints:
        if p['unit'] != o['unit'] or p['kind'] != o['kind']: continue
        n = 1
        while p['rate'] * n < o['rate'] * (1 - 1e-9): n += 1
        c.append((round(score(p['w'] * p['h'], n), 2), n, p['cost'] * n, p))
    c.sort(key=lambda x: x[:3]); b = c[0] if c else None
    before = (o['score'], o['copies'], o['cost'] * o['copies'])
    after = b[:3] if b and b[:3] < before else None
    rows.append((o, before, after, b))
units = []
for o, *_ in rows:
    if (o['tier'], o['unit']) not in units: units.append((o['tier'], o['unit']))
t = ['# Unit prints: before and after', '',
 'Before: what the calculator offers (`offers.mjs`). After: the best print of `tests/fixtures/units/` that reaches the rate, in as many copies as it takes.',
 'Score: width x height x copies x 1.2^(copies-1); a dash: nothing better found, the calculator\'s own stays. All of it is tested in the game',
 '(`lab.sh`, uneven supply), none of it proved (what is proved: [REPORT.md](../../REPORT.md)). Bought parts: silicon and the like come from outside.', '']
for kind, title in (('tree', 'Whole trees'), ('parts', 'Bought parts')):
    t += [f'## {title}', '', '| unit | units a minute | before | score | cost | after | score | cost |', '|---|---:|---|---:|---:|---|---:|---:|']
    for _, u in units:
        for o, before, after, b in rows:
            if o['unit'] != u or o['kind'] != kind: continue
            a = f"{b[3]['w']}x{b[3]['h']} x{after[1]} | {after[0]:g} | {after[2]}" if after else '– | |'
            t.append(f"| {u} | {o['rate']} | {o['w']}x{o['h']} x{before[1]} | {before[0]:g} | {before[2]} | {a} |")
    t.append('')
big = json.load(open(root / 'build/offers345.json')) if (root / 'build/offers345.json').exists() else json.load(open(here / 'results/offers345.json'))
if 'tiles' in next(o for o in big if 'w' in o):
    # Kept without the tiles: the area of the factories and reconstructors is all that is used.
    for o in big: o['unitArea'] = sum(t['size'] ** 2 for t in o.pop('tiles', []) if t['block'].endswith(('-factory', '-reconstructor'))); o.pop('ports', None)
    json.dump(big, open(here / 'results/offers345.json', 'w'), separators=(',', ':'))
t += ['## Tiers 3 to 5: only what the calculator offers', '',
 'Used: the share of the box that factories and reconstructors take. No smaller prints were looked for here.', '']
for kind, title in (('tree', 'Whole trees'), ('parts', 'Bought parts')):
    t += [f'{title}:', '', '| tier | unit | units a minute: box, copies, score, used |', '|---|---|---|']
    seen = []
    for o in big:
        if o['unit'] not in seen: seen.append(o['unit'])
    for u in seen:
        c = [o for o in big if o['unit'] == u and o['kind'] == kind]
        t.append(f"| {c[0]['tier']} | {u} | " + '; '.join(f"{o['rate']}: {o['w']}x{o['h']} x{o['copies']}, {o['score']:g}, {100 * o['unitArea'] / (o['w'] * o['h']):.0f}%" if 'w' in o else f"{o['rate']}: nothing" for o in c) + ' |')
    t.append('')
(here / 'TABLE.md').write_text('\n'.join(t))
better = [r for r in rows if r[2]]
print(len(prints), 'prints,', len(rows), 'offers,', len(better), 'beaten,', sum(1 for r in better if r[2][0] < r[1][0]), 'by score')
print('mean score ratio of all offers', round(sum((r[2] or r[1])[0] / r[1][0] for r in rows) / len(rows), 3))
print('not beaten:', ', '.join(f"{r[0]['unit']} {r[0]['kind']} {r[0]['rate']}" for r in rows if not r[2]))
