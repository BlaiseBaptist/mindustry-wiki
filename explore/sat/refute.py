"""Refutes boxes with a checked proof: CNF of encode.Enc with the given rules -> CaDiCaL ->
DRAT -> fast/target/release/rupcheck.   python3 refute.py KEEPDIR K,W,H,RULE+RULE ..."""
import os, subprocess, sys, tempfile
from multiprocessing import Pool
from encode import Enc
HERE = os.path.dirname(os.path.abspath(__file__))
CHECK = os.path.join(HERE, 'fast/target/release/rupcheck')
KEEP = sys.argv[1]


def one(a):
    k, w, h, rules = a.split(',')
    rules = [r for r in rules.split('+') if r]
    with tempfile.TemporaryDirectory() as t:
        cnf, prf = t + '/a.cnf', t + '/a.drat'
        e = Enc(int(w), int(h), int(k), rules=rules)
        e.cnf.to_file(cnf)
        r = subprocess.run(['cadical', '-q', '--binary=false', cnf, prf], capture_output=True).returncode
        c = subprocess.run([CHECK, cnf, prf], capture_output=True, text=True).stdout.strip() if r == 20 else '-'
        base = os.path.join(KEEP, 'k%s_%sx%s_%s' % (k, w, h, '-'.join(rules)))
        if r == 20:
            for f, x in ((cnf, '.cnf.xz'), (prf, '.drat.xz')):
                data = subprocess.run(['xz', '-6', '-c', f], stdout=subprocess.PIPE).stdout
                if len(data) < 400000: open(base + x, 'wb').write(data)
        return '\t'.join([k, w, h, str(int(w) * int(h)), '+'.join(rules), {10: 'SAT', 20: 'UNSAT'}[r], str(os.path.getsize(prf)), c])


if __name__ == '__main__':
    os.makedirs(KEEP, exist_ok=True)
    with Pool(4) as p:
        rows = list(p.imap_unordered(one, sys.argv[2:]))
    rows.sort(key=lambda r: [int(x) for x in r.split('\t')[:3]])
    out = 'k\tw\th\tarea\trules\tcadical\tproof_bytes\tcheck\n' + '\n'.join(rows) + '\n'
    open(os.path.join(KEEP, 'summary.tsv'), 'w').write(out)
    print(out)
