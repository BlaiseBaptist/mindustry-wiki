"""First box area where the static encoding is satisfiable, for each k.
  python3 lowerbound.py K1 K2 [--safe]
Prints, per k, every box tried with SAT/UNSAT and solver time."""
import sys
import time
from pysat.solvers import Solver
from encode import Enc, show
from search import boxes

safe = '--safe' in sys.argv
ks = [int(a) for a in sys.argv[1:] if not a.startswith('--')]
for k in range(ks[0], ks[1] + 1):
    area = 5 * k + 2
    while True:
        hit = None
        for w, h in boxes(area):
            t = time.time()
            e = Enc(w, h, k, safe=safe)
            with Solver(name='cadical153', bootstrap_with=e.cnf.clauses) as s:
                r = s.solve()
                print('k=%d %dx%d area %d %s %.1fs' % (k, w, h, area, 'SAT' if r else 'UNSAT', time.time() - t), flush=True)
                if r and hit is None:
                    hit = (w, h, show(e.decode(s.get_model()), w, h))
        if hit:
            print('k=%d static lower bound %d, e.g. %dx%d:\n%s' % (k, area, hit[0], hit[1], hit[2]), flush=True)
            break
        area += 1
