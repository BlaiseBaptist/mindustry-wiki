"""Refute every box below the first static solution for k, with a DRAT proof
checked by drat-trim.

  python3 proofs.py K AREA_LIMIT [--keep DIR]

For each w x h (w <= h) with area < AREA_LIMIT: write the CNF, run
cadical CNF PROOF, then drat-trim CNF PROOF. Prints one line per box and
writes proofs/k{K}.tsv. With --keep, the CNF and the xz-compressed proof are
kept in DIR (they can be regenerated: the encoding is deterministic).
"""
import argparse
import os
import subprocess
import sys
import tempfile
import time

from encode import Enc

HERE = os.path.dirname(os.path.abspath(__file__))
CADICAL = os.environ.get('CADICAL', 'cadical')
DRAT = os.environ.get('DRAT_TRIM', os.path.expanduser('~/tc/drat-trim/drat-trim'))


def boxes_below(limit):
    for area in range(4, limit):
        for w in range(2, area + 1):
            if area % w == 0 and area // w >= w:
                yield w, area // w


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('k', type=int)
    ap.add_argument('limit', type=int)
    ap.add_argument('--keep')
    a = ap.parse_args()
    rows = []
    with tempfile.TemporaryDirectory() as tmp:
        for w, h in boxes_below(a.limit):
            e = Enc(w, h, a.k)
            cnf = os.path.join(tmp, 'k%d_%dx%d.cnf' % (a.k, w, h))
            prf = cnf[:-4] + '.drat'
            e.cnf.to_file(cnf)
            t = time.time()
            r = subprocess.run([CADICAL, '-q', '--binary=false', cnf, prf], capture_output=True, text=True)
            st = r.returncode  # 10 sat, 20 unsat
            ts = time.time() - t
            verdict = {10: 'SAT', 20: 'UNSAT'}.get(st, 'error %d' % st)
            check = '-'
            if st == 20:
                t = time.time()
                d = subprocess.run([DRAT, cnf, prf, '-f'], capture_output=True, text=True)
                check = 'VERIFIED' if 's VERIFIED' in d.stdout else 'NOT VERIFIED'
                if a.keep:
                    os.makedirs(a.keep, exist_ok=True)
                    base = os.path.join(a.keep, os.path.basename(cnf)[:-4])
                    subprocess.run(['xz', '-9', '-c', cnf], stdout=open(base + '.cnf.xz', 'wb'))
                    subprocess.run(['xz', '-9', '-c', prf], stdout=open(base + '.drat.xz', 'wb'))
            size = os.path.getsize(prf) if os.path.exists(prf) else 0
            row = (a.k, w, h, w * h, e.pool.top, len(e.cnf.clauses), verdict, round(ts, 2), size, check)
            rows.append(row)
            print('\t'.join(map(str, row)), flush=True)
    os.makedirs(os.path.join(HERE, 'proofs'), exist_ok=True)
    with open(os.path.join(HERE, 'proofs', 'k%d.tsv' % a.k), 'w') as f:
        f.write('k\tw\th\tarea\tvars\tclauses\tcadical\tseconds\tproof_bytes\tdrat_trim\n')
        for row in rows:
            f.write('\t'.join(map(str, row)) + '\n')


if __name__ == '__main__':
    main()
