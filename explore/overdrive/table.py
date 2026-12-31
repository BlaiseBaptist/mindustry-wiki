#!/usr/bin/env python3
"""python3 table.py BASELINE_RESULTS_JSON: the generator prints of tests/fixtures/power against today's calculator, as Markdown."""
import glob, json, re, sys
base = {}
for r in json.load(open(sys.argv[1]))['recipes']:
    for x in r['rows']:
        if x.get('ok'): base[r['id'].split(':')[0], x['machines']] = x
rows = []
for f in glob.glob('../../tests/fixtures/power/gen-*.json'):
    p = json.load(open(f)); _, name, n, fuel = p['name'].split(':'); rows.append((name, int(n), fuel, p))
print('| Generator | Number | Fuel | Power/s | Print | Tiles | Cost | Calculator: print x copies | Score | Cost |\n|---|--:|---|--:|---|--:|--:|---|--:|--:|')
for name, n, fuel, p in sorted(rows, key=lambda r: r[:3]):
    b = base.get((name, n))
    old = f"{b['width']}x{b['height']} x {b['copies']} | {b['score']:g} | {b['totalCost']}" if b else 'not measured | |'
    print(f"| {name} | {n} | {fuel} | {p['power']:.0f} | {p['width']}x{p['height']} | {p['width'] * p['height']} | {p['cost']} | {old} |")
