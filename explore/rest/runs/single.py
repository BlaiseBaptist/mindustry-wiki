#!/usr/bin/env python3
"""Of the views on stdin, those with one coal inlet and one sand inlet. Counts per drawing and kind."""
import sys,re,collections
c=collections.Counter()
for l in sys.stdin:
    ps=[tuple(map(int,p)) for p in re.findall(r'\((\d+), (\d+), (\d+)\)',l.split('|')[-1])]
    one=all(sum(p[2]==v for p in ps)==1 for v in (1,2)); k=l.split('|')[0].strip()
    c[k,'all']+=1
    if one: c[k,'one']+=1; print(l,end='')
for k in sorted(c): print(*k,c[k],file=sys.stderr)
