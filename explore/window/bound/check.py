#!/usr/bin/env python3
"""Checks a certificate from make.py with exact fractions and nothing else: python3 check.py bound.cert
Every row says const + sum(coefficient * unknown) >= 0 and every unknown is >= 0. If multipliers m >= 0
make  cost - rho k - sum(m * row)  have no negative coefficient, then area >= rho k + const."""
import sys
from fractions import Fraction as F

left, const, seen = {}, F(0), set()
for line in open(sys.argv[1]):
    word = line.split()
    if not word or word[0] == '#': continue
    pairs = [(p.split('=')[0], F(p.split('=')[1])) for p in word if '=' in p]
    if word[0] == 'bound': rho, claimed = F(word[1]), F(word[2])
    elif word[0] == 'cost': left = dict(pairs); left['k'] -= rho
    elif word[0] == 'row':
        m, c = F(word[2]), F(word[3])
        assert m >= 0 and word[1] not in seen, line
        seen.add(word[1]); const -= m * c
        for v, x in pairs: left[v] = left.get(v, F(0)) - m * x
    else: sys.exit('unknown line: ' + line)
bad = {v: str(x) for v, x in left.items() if x < 0}
if bad or const < claimed: sys.exit(f'REFUSED: negative {bad}, constant {const}')
print(f'OK: area >= {rho} k + {claimed}  ({float(rho):.4f} tiles a smelter)')
