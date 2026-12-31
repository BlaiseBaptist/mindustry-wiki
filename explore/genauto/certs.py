"""Works out GenAutoOk.ok for prints of the banks, with the certificates of cert.py. Needs bend on the PATH.
usage: certs.py [name part...]    prints class, print, ok or no; exits 1 if a print of class 1 isn't ok or another one is"""
import tempfile, subprocess, sys, re, os
from concurrent.futures import ThreadPoolExecutor
from classify import *
from cert import RECIPES, HEAD, text
SHOW = '''def show(b: Bool) -> String:
  match b:
    case True{}:
      "ok"
    case False{}:
      "no"

def main() -> IO(Unit):
  do IO<Unit>:
'''
def main(names):
    jobs = []
    for _, n, d in load(names):
        c = study(d)['class_']
        if c in ('1', '1*') and recipe(Print(d))['name'] in RECIPES: jobs.append((c, n, d))
    here = os.path.join(ROOT, 'tests/model')
    def part(js):
        body = HEAD; run = ''
        for i, (c, n, d) in js:
            rec, t = text('p%d' % i, d); body += t + '\n'; run += '    IO.print("%d " ++ show(Ok.ok(Rs.%s(), p%d(), cert_p%d())))\n' % (i, rec, i, i)
        with tempfile.NamedTemporaryFile('w', suffix='.bend', dir=here) as f:
            f.write(body + SHOW + run); f.flush(); r = subprocess.run(['bend', f.name], capture_output=True, text=True, timeout=600, stdin=subprocess.DEVNULL)
        if r.returncode: raise SystemExit(r.stdout[-2000:] + r.stderr[-2000:])
        return re.findall(r'^(\d+) (ok|no)$', r.stdout, re.M)
    with ThreadPoolExecutor(4) as pool: got = {int(i): x for r in pool.map(part, [list(enumerate(jobs))[j::4] for j in range(4) if j < len(jobs)]) for i, x in r}
    for i, (c, n, d) in enumerate(jobs): print('%-3s %-34s %s' % (c, n, got.get(i, '?')))
    late = {"blast/k4-6x4", "tricks/k4-6x4-cost277", "pulver/k5-4x3"}  # DESIGN.md: phase conveyors, a maker beside two outlets
    return any((got.get(i) == "ok") != (c == "1" and n not in late) for i, (c, n, d) in enumerate(jobs))
if __name__ == '__main__': sys.exit(main(sys.argv[1:]))
