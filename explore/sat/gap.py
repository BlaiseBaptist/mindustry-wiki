"""Lists the static solutions of one box under extra P8 rules (see Enc), up to symmetry.

  python3 gap.py K W H SECONDS CAP RULE,RULE... [OUTDIR]
"""
import json
import os
import sys
import time

from pysat.solvers import Solver

from encode import Enc, show
from search import canon, grid_of


def listbox(k, w, h, seconds, cap, rules):
    e = Enc(w, h, k, rules=rules)
    proj, sols, n, t0, status = e.projection(), set(), 0, time.time(), 'complete'
    with Solver(name='cadical153', bootstrap_with=e.cnf.clauses) as s:
        while s.solve():
            n += 1
            m = s.get_model()
            val = set(l for l in m if l > 0)
            s.add_clause([-l for l in proj if l in val])
            sols.add(canon(e.decode(m), w, h))
            if time.time() - t0 > seconds or len(sols) >= cap:
                status = 'stopped'
                break
    grids = sorted('/'.join(show(grid_of(list(c), w, h), w, h).split('\n')) for c in sols)
    return dict(k=k, w=w, h=h, rules=list(rules), status=status, models=n, seconds=round(time.time() - t0, 1), grids=grids)


if __name__ == '__main__':
    k, w, h, sec, cap = map(int, sys.argv[1:6])
    rules = [r for r in sys.argv[6].split(',') if r]
    d = listbox(k, w, h, sec, cap, rules)
    if len(sys.argv) > 7:
        os.makedirs(sys.argv[7], exist_ok=True)
        with open(os.path.join(sys.argv[7], 'k%d_%dx%d_%s.txt' % (k, w, h, '-'.join(rules) or 'none')), 'w') as f:
            f.write('# k=%d %dx%d rules=%s %s, %d solutions up to symmetry (%d models)\n' % (k, w, h, ','.join(rules), d['status'], len(d['grids']), n if (n := d['models']) else 0))
            f.write(''.join(g + '\n' for g in d['grids']))
    print(k, '%dx%d' % (w, h), w * h, ','.join(rules), d['status'], len(d['grids']), 'solutions', d['seconds'], 's', d['grids'][:1], flush=True)
