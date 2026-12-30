#!/usr/bin/env python3
"""first_bad.py FILE.bend: the first def at which the check of a file fails, when the
message names no place (stack overflow). Checks cut-off copies next to the file."""
import sys, re, subprocess, os
f = sys.argv[1]; bend = os.path.expanduser('~/tools/bend/bin/bend')
s = open(f).read(); at = [m.start() for m in re.finditer(r'^(def|type) ', s, re.M)] + [len(s)]
def bad(i):
    p = f[:-5] + 'Cut%d.bend' % os.getpid(); open(p, 'w').write(s[:at[i]])
    out = subprocess.run([bend, p, '--check-only'], capture_output=True, text=True); os.unlink(p)
    return 'FAIL' in out.stdout + out.stderr
lo, hi = 0, len(at) - 1
while hi - lo > 1:
    m = (lo + hi) // 2
    if bad(m): hi = m
    else: lo = m
print(s[at[lo]:at[hi]])
