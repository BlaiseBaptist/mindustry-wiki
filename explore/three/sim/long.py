"""One long run at exactly the use, Float. usage: long.py num pred ticks"""
import sys
from mini import P63
from ghost import run
a, p, t = map(int, sys.argv[1:4])
n, s = run(dict(ask=(a, p), rates=[(a, p), (2 * a, p)], float=True, orders=[[]] * 15, ticks=t))
print('ask', a, '/', p + 1, 'a second, ticks', t, 'violations', n, 'behind', s.D / s.m, 'ticks')
