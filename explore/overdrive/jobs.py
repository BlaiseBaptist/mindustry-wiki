#!/usr/bin/env python3
"""Searches many boxes, four at a time, smallest first. python3 jobs.py JOBFILE LOG
A line of the job file: SPEC SECONDS START|=SPEC|- WxH WxH ...   A box larger in area than one that worked is skipped."""
import glob, re, sys, subprocess, concurrent.futures as cf, threading
best, lock = {}, threading.Lock()
log = open(sys.argv[2], 'a')
def found(spec):
    """The smallest print found so far for a spec, as plain lines."""
    fs = [(int(re.search(r'-(\d+)x(\d+)\.json$', f)[1]) * int(re.search(r'-(\d+)x(\d+)\.json$', f)[2]), f) for f in glob.glob('found/' + spec.replace(':', '-').replace('+', '-') + '-*.json') if re.fullmatch(re.escape('found/' + spec.replace(':', '-').replace('+', '-')) + r'-\d+x\d+\.json', f)]
    if not fs: return '-'
    out = 'target/' + spec.replace(':', '-') + '.txt'
    open(out, 'w').write(subprocess.run(['python3', 'plain.py', min(fs)[1]], capture_output=True, text=True).stdout)
    return out
def go(job):
    spec, sec, start, box, seed = job
    if start[0] == '=': start = found(start[1:])
    w, h = map(int, box.split('x'))
    with lock:
        if best.get(spec, 10**9) < w * h or (spec, box) in best: return
    r = subprocess.run([sys.argv[3] if len(sys.argv) > 3 else './target/release/overdrive', 'search', spec, box, '1', sec, str(seed)] + ([start] if start != '-' else []), capture_output=True, text=True)
    with lock:
        if r.returncode == 0: best[spec] = min(best.get(spec, 10**9), w * h); best[(spec, box)] = 1
        print(r.stdout if r.returncode == 0 else r.stdout.split('\n')[0] + r.stderr[:200], file=log, flush=True)
jobs = []
for l in open(sys.argv[1]):
    f = l.split()
    if f and f[0][0] != '#': jobs += [(int(b.split('x')[0]) * int(b.split('x')[1]), i, (f[0], f[1], s, b, i)) for b in f[3:] for i, s in enumerate(f[2].split(','))]
jobs.sort(key=lambda j: (j[1], j[0]))
with cf.ThreadPoolExecutor(4) as ex: list(ex.map(go, [j[2] for j in jobs]))
print('END', file=log, flush=True)
