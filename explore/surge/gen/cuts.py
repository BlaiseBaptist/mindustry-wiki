# Quick-checks model/NAME.bend cut off before each of the given definitions, three at a time: finds the slow or wrong one.
import sys, subprocess, re, time, os
from concurrent.futures import ThreadPoolExecutor
name, limit, cuts = sys.argv[1], sys.argv[2], sys.argv[3:]
s = open(f'model/{name}.bend').read()
def go(c):
    f = f'model/{name}_cut_{c}.bend'; t = s if c == 'END' else s[:s.index(f'\ndef {c}(')+1]
    open(f, 'w').write(t); a = time.time()
    try:
        r = subprocess.run(['timeout', limit, 'bend', f, '--check-only'], capture_output=True, text=True); o = r.stdout + r.stderr
    finally: os.remove(f)
    ok = 'ALL PROOFS CHECK' in o
    if not ok:
        L = o.split('\n'); a_, b_ = [next((l[13:] for l in L if l.startswith('- ' + w)), '') for w in ('expected', 'observed')]
        n = next((i for i, (x, y) in enumerate(zip(a_, b_)) if x != y), min(len(a_), len(b_)))
        loc = next((i for i, l in enumerate(L) if l.startswith('Location')), 0)
        o = '\n'.join(l[:200] for l in L if l.startswith('- message')) + f'\nEXP ..{a_[max(0,n-150):n+250]}\nOBS ..{b_[max(0,n-150):n+250]}\n\n\n\n\n' + '\n'.join(l[:240] for l in L[loc:loc+7])
    W = int(os.environ.get('WIDE', 600))
    return f'before {c}: {"ok" if ok else "exit %d" % r.returncode} {time.time()-a:.0f} s' + ('' if ok else '\n' + '\n'.join(l[:W] for l in o.split('\n')[:7]) + '\n' + '\n'.join(l[:300] for l in o[o.find('Location:'):].split('\n')[:7]))
with ThreadPoolExecutor(3) as p:
    for r in p.map(go, cuts): print(r)
