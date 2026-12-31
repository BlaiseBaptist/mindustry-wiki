#!/usr/bin/env python3
"""The smallest box in which the game runs a print of the given machines.
search.py OUT_DIR NAME UNIT RATE [key=value for unit-find...]   e.g. search.py build/found mace-1-1 mace 1 smelt=1 press=1
Boxes go up by area; candidates come from unit-find, the game decides (UnitLab). Writes OUT_DIR/NAME.txt with up to KEEP prints that
pass, and prints one line a box. 'complete' means that unit-find listed all its candidates, so nothing in its terms is smaller."""
import subprocess, sys, os, re, tempfile
here = os.path.dirname(os.path.abspath(__file__))
out, name, unit, rate, *opts = sys.argv[1:]
KEEP = 6; LIMIT = int(os.environ.get('LIMIT', 1500)); TOP = int(os.environ.get('TOP', 90)); START = int(os.environ.get('START', 0))
o = dict(x.split('=') for x in opts)
tier2 = unit in 'mace atrax pulsar horizon poly minke oxynoe'.split()
raw = o.get('raw') == '1'
n = lambda k, d: int(o.get(k, d))
body = 9 * n('fac', 1) * (2 if tier2 else 1)
if not raw: body += 4 * (n('smelt', 1) + n('press', 1 if tier2 else 0) + n('kiln', 1 if unit in ('risso', 'minke') else 0))
state = lambda f: 'complete' if 'candidates' in f.stderr and 'stopped' not in f.stderr else 'partial'
os.makedirs(out, exist_ok=True)
lab = ['sh', here + '/lab.sh']
boxes = sorted((w * h, -w, w, h) for w in range(3, 17) for h in range(w, 31) if max(body + 2, START) <= w * h <= TOP)
for area, _, w, h in boxes:
    f = subprocess.run(['timeout', os.environ.get('SECS', '60'), here + '/find/target/release/unit-find', unit, rate, str(w), str(h), f'max={LIMIT}', 'seed=7', *opts], capture_output=True, text=True)
    prints = [p + 'END\n' for p in f.stdout.split('END\n') if p.strip()]
    if not prints:
        print(name, f'{w}x{h}', 0, state(f), flush=True); continue
    good = []
    for k in range(0, len(prints), 150):
        with tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False) as t: t.write(''.join(prints[k:k + 150]))
        r = subprocess.run(lab + ['-Dquick=true', '-Dseeds=1', '-Dticks=45000', t.name], capture_output=True, text=True).stdout
        os.unlink(t.name)
        ok = re.findall(r'^PASS (\S+)', r, re.M)
        good += [p for p in prints[k:k + 150] if p.split()[1] in ok]
        if len(good) >= KEEP: break
    if good:   # again, longer and with more build orders
        with tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False) as t: t.write(''.join(good[:40]))
        r = subprocess.run(lab + ['-Dquick=true', '-Dseeds=8', '-Dticks=216000', t.name], capture_output=True, text=True).stdout
        os.unlink(t.name)
        ok = re.findall(r'^PASS (\S+)', r, re.M)
        good = [p for p in good if p.split()[1] in ok]
    print(name, f'{w}x{h}', len(prints), state(f), 'pass', len(good), flush=True)
    if good:
        open(f'{out}/{name}.txt', 'w').write(''.join(good[:KEEP])); break
