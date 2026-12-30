#!/usr/bin/env python3
"""Tests the smallest print of every spec in found/ again, harder, and writes the fixtures.
python3 report.py BINARY OUTDIR [TESTS TICKS [PATTERN]]: prints spec, box, tiles, cost, rate, share of tests passed."""
import concurrent.futures as cf, glob, json, os, re, subprocess, sys
binary, out = sys.argv[1:3]
tests, ticks = (sys.argv[3:5] + ['48', '24000'])[:2] if len(sys.argv) > 4 else ('48', '24000')
pattern = sys.argv[5] if len(sys.argv) > 5 else ''
def job(f):
    os.makedirs('target/plain', exist_ok=True)
    t = 'target/plain/' + os.path.basename(f)[:-5] + '.txt'
    open(t, 'w').write(subprocess.run(['python3', 'plain.py', f], capture_output=True, text=True).stdout)
    r = subprocess.run([binary, 'test', t, tests, ticks], capture_output=True, text=True).stdout
    p = json.load(open(f))
    return p['name'], f, p, float(re.search(r'passes ([\d.]+)', r)[1])
best = {}
with cf.ThreadPoolExecutor(4) as ex:
    for name, f, p, ok in ex.map(job, sorted(f for f in glob.glob('found/*.json') + glob.glob('hand/*.json') if re.search(pattern, f))):
        best.setdefault(name, []).append((ok < 1, p['width'] * p['height'], p['cost'], f, p, ok))
for name, v in sorted(best.items()):
    v.sort(key=lambda x: x[:4]); bad, area, cost, f, p, ok = v[0]
    print(name, f"{p['width']}x{p['height']}", area, cost, round(p['want'], 3), round(p['power']), 'passes' if not bad else f'FAILS {ok:.2f}', sep='\t')
    if not bad and out != '-':
        os.makedirs(out, exist_ok=True)
        open(f'{out}/{os.path.basename(f)}', 'w').write(open(f).read())
