"""Closes the brackets of long results: python3 bal.py FILE.src... changes only
the run of ')' at the end of a body (a case, or a def without cases)."""
import os
import re
import sys

def words_of(f):
    s = open(f).read()
    w = dict(re.findall(r'^#= (\w+) = (.*)$', s, re.M))
    for i in re.findall(r'^#include (\S+)$', s, re.M):
        w.update(words_of(os.path.join(os.path.dirname(f), i)))
    return w


def net(t, w):
    return t.count('(') - t.count(')') + sum(net(w[n], w) for n in re.findall(r'\$(\w+)', t))


for f in sys.argv[1:]:
    lines = open(f).read().split('\n')
    w = words_of(f)
    out, body = [], []

    def flush():
        if body:
            t = '\n'.join(body)
            d = net(t, w)
            if d:
                t = t.rstrip()
                t = t + ')' * d if d > 0 else t[:d]
                assert net(t, w) == 0, t
            out.append(t)
            body.clear()
    inside = False
    for x in lines:
        if not x.strip() or x.startswith(('#', 'law', 'type', 'import')) or re.match(r'\s*(case|match) ', x):
            flush()
            out.append(x)
            inside = inside and bool(x.strip()) or bool(re.match(r'\s*case ', x))
        elif x.startswith('def'):
            flush()
            out.append(x)
            inside = x.rstrip().endswith(':')
        elif not inside:
            out.append(x)
            inside = x.rstrip().endswith(':') and not x.startswith('  for')
        else:
            body.append(x)
    flush()
    open(f, 'w').write('\n'.join(out))
